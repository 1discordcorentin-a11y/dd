-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/waves/client/cl_float.lua
local Waves = Aeris.Waves

local FULL_DEPTH, NO_DEPTH = 110, 300
local BLEND_SPEED = 5
local TILT_SMOOTH = 7
local TILT_PART = 0.75
local MIN_LIFT = 0.1
local ROOT_BONE = 0
local UP = Vector()

local deg, atan = math.deg, math.atan
local caches = {}

local function getCarrier(ply)
	local mount = Aeris.Montures and Aeris.Montures:GetPokemon(ply)

	return IsValid(mount) and mount or ply
end

local function measure(ply)
	local pos = ply:GetPos()
	if Aeris.Surf:GetBoard(ply) then return 1, Waves.GetPlane(pos.x, pos.y, Waves.Field.level) end

	local ice = Aeris.IceTrail:GetCellSurface(pos)
	if ice then return 1, Waves.GetPlane(pos.x, pos.y, ice) end

	local deck, deckSlopeX, deckSlopeY = Waves.GetDeck(ply)
	if deck then return 1, deck, deckSlopeX, deckSlopeY end
	if ply:WaterLevel() == 0 or ply:IsOnGround() then return 0 end

	local depth = Waves.Field.level - pos.z
	if depth < 0 or depth > NO_DEPTH then return 0 end

	local weight = 1 - math.Clamp((depth - FULL_DEPTH) / (NO_DEPTH - FULL_DEPTH), 0, 1)

	return weight, Waves.GetPlane(pos.x, pos.y, Waves.Field.level)
end

local function update(ply, cache)
	local frame = RealFrameTime()
	local weight, height, slopeX, slopeY = measure(ply)
	cache.weight = math.Approach(cache.weight, weight, BLEND_SPEED * frame)
	if height then
		local blend = math.min(TILT_SMOOTH * frame, 1)
		cache.height = height
		cache.slopeX = Lerp(blend, cache.slopeX, slopeX)
		cache.slopeY = Lerp(blend, cache.slopeY, slopeY)
	end
	cache.lift = cache.height * cache.weight
end

local function getCache(ply)
	local cache = caches[ply]
	if not cache then
		cache = {weight = 0, height = 0, slopeX = 0, slopeY = 0, lift = 0, frame = 0}
		caches[ply] = cache
	end
	if cache.frame ~= FrameNumber() then
		cache.frame = FrameNumber()
		update(ply, cache)
	end

	return cache
end

function Waves.GetLift(ply)
	if Waves.IsRunning ~= true then return 0 end

	return getCache(getCarrier(ply)).lift
end

local function getTilt(ply, cache)
	if ply:GetCharacterType() ~= "pokemon" then return 0, 0 end

	local forward = Angle(0, ply:GetRenderAngles().y, 0):Forward()
	local part = TILT_PART * cache.weight
	local ahead = cache.slopeX * forward.x + cache.slopeY * forward.y
	local side = cache.slopeX * forward.y - cache.slopeY * forward.x

	return -deg(atan(ahead)) * part, -deg(atan(side)) * part
end

local function setOffset(ply, offset)
	if ply.AerisWaveOffset == nil and offset == vector_origin then return end

	ply.AerisWaveOffset = offset ~= vector_origin and offset or nil
	ply:ManipulateBonePosition(ROOT_BONE, offset, false)
end

function Waves.PoseSwimmer(ply)
	if Waves.IsRunning ~= true or getCarrier(ply) ~= ply or Aeris.Surf:GetBoard(ply) then
		return setOffset(ply, vector_origin)
	end

	local lift = Waves.GetLift(ply)
	local pitch, roll = getTilt(ply, getCache(ply))
	if math.abs(lift) < MIN_LIFT then return setOffset(ply, vector_origin) end

	local angles = Angle(pitch, ply:GetRenderAngles().y, roll)
	if pitch ~= 0 or roll ~= 0 then
		ply.AerisWaveYaw = angles.y
		ply:SetRenderAngles(angles)
	end
	UP:SetUnpacked(0, 0, lift / ply:GetModelScale())
	setOffset(ply, (WorldToLocal(UP, angle_zero, vector_origin, angles)))
	ply:InvalidateBoneCache()
	ply:SetupBones()

	return true
end

function Waves.ResetSwimmer(ply)
	if not ply.AerisWaveYaw then return end

	ply:SetRenderAngles(Angle(0, ply.AerisWaveYaw, 0))
	ply.AerisWaveYaw = nil
end

hook.Add("PrePlayerDraw", "aeris/waves/lift-swimmer", function(ply) Waves.PoseSwimmer(ply) end)
hook.Add("PostPlayerDraw", "aeris/waves/reset-swimmer", function(ply) Waves.ResetSwimmer(ply) end)

hook.Add("EntityRemoved", "aeris/waves/forget-lift", function(ent) caches[ent] = nil end)

