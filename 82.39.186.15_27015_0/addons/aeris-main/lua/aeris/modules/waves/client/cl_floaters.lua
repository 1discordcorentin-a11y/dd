-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/waves/client/cl_floaters.lua
local Waves = Aeris.Waves

local BEHIND_MARGIN = 600
local DECK_REACH = 260
local JUMP_ROOM = Vector(0, 0, 80)
local WADING = 1
local SAME_PLACE = 1

local deg, atan = math.deg, math.atan

local function place(floater, lift, pitch, roll)
	floater.entity:SetPos(floater.pos + Vector(0, 0, lift))
	floater.entity:SetAngles(Angle(pitch, floater.ang.y, roll))
end

local function create(floater)
	local entity = ClientsideModel(floater.config.Model)
	if not IsValid(entity) then return end

	entity:SetNoDraw(true)
	floater.entity, floater.isDrawn = entity, false
	floater.forward, floater.left = floater.ang:Forward(), -floater.ang:Right()
	floater.slopeX, floater.slopeY = 0, 0
	floater.mins, floater.maxs = entity:GetModelBounds()
	floater.maxs = floater.maxs + JUMP_ROOM
	place(floater, 0, 0, 0)
end

local function hideOriginal(floater, isHidden)
	for _, name in ipairs(floater.entity:GetMaterials()) do
		local material = Material(Waves.Config.FloaterMaterials .. string.GetFileFromFilename(name))
		if material:IsError() == false then Waves.SetHidden(material, isHidden) end
	end
end

local function setDrawn(floater, isDrawn)
	if floater.isDrawn == isDrawn then return end

	floater.isDrawn = isDrawn
	floater.entity:SetNoDraw(not isDrawn)
end

function Waves.ShowFloaters(isShown)
	for _, floater in ipairs(Waves.Field.floaters) do
		if not IsValid(floater.entity) then create(floater) end
		if not IsValid(floater.entity) then continue end

		hideOriginal(floater, isShown)
		if isShown == false then
			setDrawn(floater, false)
			place(floater, 0, 0, 0)
		end
	end
end

local function move(floater)
	local config, x, y = floater.config, floater.pos.x, floater.pos.y
	local forward, left = floater.forward * config.HalfLength, floater.left * config.HalfWidth
	local ahead, behind = Waves.GetHeight(x + forward.x, y + forward.y), Waves.GetHeight(x - forward.x, y - forward.y)
	local port, starboard = Waves.GetHeight(x + left.x, y + left.y), Waves.GetHeight(x - left.x, y - left.y)
	local slopeAhead = (ahead - behind) / (2 * config.HalfLength) * config.Tilt
	local slopeLeft = (port - starboard) / (2 * config.HalfWidth) * config.Tilt
	floater.slopeX = floater.forward.x * slopeAhead + floater.left.x * slopeLeft
	floater.slopeY = floater.forward.y * slopeAhead + floater.left.y * slopeLeft
	place(floater, (ahead + behind + port + starboard) / 4, -deg(atan(slopeAhead)), deg(atan(slopeLeft)))
end

function Waves.MoveFloaters()
	local eye, forward = EyePos(), EyeAngles():Forward()
	for _, floater in ipairs(Waves.Field.floaters) do
		if not IsValid(floater.entity) then create(floater) end
		if not IsValid(floater.entity) then continue end

		local offset = floater.pos - eye
		local isNear = offset:Length() < floater.config.Distance
		setDrawn(floater, isNear)
		if isNear and offset:Dot(forward) > -BEHIND_MARGIN then move(floater) end
	end
end

function Waves.FindFloater(pos)
	for _, floater in ipairs(Waves.Field.floaters) do
		if floater.pos:DistToSqr(pos) < SAME_PLACE then return floater end
	end
end

function Waves.GetDeck(ply)
	if Waves.IsRunning ~= true or ply:WaterLevel() > WADING then return end

	local pos = ply:GetPos()
	for _, floater in ipairs(Waves.Field.floaters) do
		if not floater.config.HullRadius or floater.pos:DistToSqr(pos) > DECK_REACH ^ 2 then continue end
		if not IsValid(floater.entity) then continue end

		local spot = WorldToLocal(pos, angle_zero, floater.pos, floater.ang)
		if spot:WithinAABox(floater.mins, floater.maxs) then
			return floater.entity:LocalToWorld(spot).z - pos.z, floater.slopeX, floater.slopeY
		end
	end
end

