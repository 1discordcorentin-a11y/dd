-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/surf/shared/sh_move.lua
local Surf = Aeris.Surf
local CFG = Surf.Config

local GROUND_MARGIN = 0.5
local WATER_PROBE = 1
local BLOCKED_KEYS = bit.bnot(bit.bor(IN_JUMP, IN_DUCK))
local HALF = 0.5
local BEACH_MESSAGE = "Votre planche touche le sable, vous descendez."

local cvGravity = GetConVar("sv_gravity")

local start, finish, trace = Vector(), Vector(), {}
local traceData = {start = start, endpos = finish, mask = MASK_PLAYERSOLID_BRUSHONLY, output = trace}

function Surf:GetSeabedDepth(pos, level, limit)
	start:SetUnpacked(pos.x, pos.y, level - WATER_PROBE)
	if bit.band(util.PointContents(start), CONTENTS_WATER) == 0 then return 0 end

	finish:SetUnpacked(pos.x, pos.y, level - limit)
	util.TraceLine(traceData)

	return trace.StartSolid and 0 or level - trace.HitPos.z
end

function Surf:IsAtSea(pos)
	local level = self:GetSeaLevel()

	return level ~= nil and math.abs(pos.z - level) < CFG.SeaReach
end

local function getKeyAxis(mv, positive, negative)
	return (mv:KeyDown(positive) and 1 or 0) - (mv:KeyDown(negative) and 1 or 0)
end

local function getWish(mv)
	local yaw = Angle(0, mv:GetMoveAngles().y, 0)
	local wish = yaw:Forward() * getKeyAxis(mv, IN_FORWARD, IN_BACK)
		+ yaw:Right() * getKeyAxis(mv, IN_MOVERIGHT, IN_MOVELEFT)
	if wish:IsZero() then return end

	return wish:GetNormalized()
end

local function steer(flat, wish, cruise, isAfloat, delta)
	local speed = flat:Length()
	if speed < CFG.SteerSpeed then return isAfloat and flat + wish * CFG.Accel * delta or flat end

	local heading = flat:Angle().y
	local turn = math.AngleDifference(wish:Angle().y, heading)
	if math.abs(turn) > CFG.BrakeAngle then
		local brake = isAfloat and CFG.BrakeDecel * delta or 0

		return flat * (math.max(speed - brake, 0) / speed)
	end

	local limit = Lerp(speed / CFG.MaxSpeed, CFG.TurnSlow, CFG.TurnFast) * delta * (isAfloat and 1 or CFG.TurnAir)
	local step = math.Clamp(turn, -limit, limit)
	if isAfloat then
		local push = CFG.Accel * math.max(math.cos(math.rad(turn)), 0) * delta
		if speed < cruise then speed = math.min(speed + push, cruise) end
		speed = math.max(speed - math.abs(step) * CFG.CarveLoss, 0)
	end

	return Angle(0, heading + step, 0):Forward() * speed
end

local storm, stormSecond = 0, nil
local function getStorm(pos)
	local second = math.floor(CurTime())
	if stormSecond == second then return storm end

	local weather = Aeris.Weather.Config.Types[Aeris.Weather.Get(Aeris.Weather.GetBiome(pos))]
	storm, stormSecond = Aeris.Waves.GetStorm(weather.wind, weather.rain), second

	return storm
end

local function rideWave(flat, pos, delta)
	local speed = flat:Length()
	if speed < CFG.WaveMinSpeed then return end

	local slopeX, slopeY = Aeris.Waves.GetSwellSlope(pos.x, pos.y, getStorm(pos))
	local climb = (slopeX * flat.x + slopeY * flat.y) / speed
	local force = math.Clamp(-climb * CFG.WaveForce, -CFG.WaveMaxBrake, CFG.WaveMaxForce)
	flat:Mul(math.max(speed + force * delta, 0) / speed)
end

local function slowDown(flat, hasWish, cruise, depth, delta)
	local speed = flat:Length()
	if speed == 0 then return end

	local drag = hasWish and math.max(speed - cruise, 0) * CFG.OverDrag or speed * CFG.GlideDrag
	drag = drag + speed * CFG.ShallowDrag * math.max(1 - depth / CFG.ShallowDepth, 0)
	flat:Mul(math.min(math.max(speed - drag * delta, 0), CFG.MaxSpeed) / speed)
end

local function isRiding(ply)
	return Surf:GetBoard(ply) ~= nil and ply:Alive() and ply:GetMoveType() == MOVETYPE_WALK
		and ply:InVehicle() == false
end

local function getRise(depth, delta)
	if depth <= 0 then return 0 end

	return math.min(depth / delta, depth * CFG.RisePull + CFG.SnapHeight, CFG.RiseSpeed)
end

hook.Add("SetupMove", "aeris/surf/ride", function(ply, mv)
	if isRiding(ply) == false then return end

	local pos = mv:GetOrigin()
	if Surf:IsAtSea(pos) == false then return end

	local level, delta = Surf:GetSeaLevel(), engine.TickInterval()
	local rise = level + CFG.DeckHeight - pos.z
	local isAfloat = rise > -GROUND_MARGIN
	if SERVER and isAfloat == false and ply:IsOnGround() then return Surf:Stop(ply, BEACH_MESSAGE) end

	local velocity = mv:GetVelocity()
	local flat = Vector(velocity.x, velocity.y, 0)
	local wish = getWish(mv)
	local cruise = CFG.CruiseSpeed * Aeris.Hunger:GetSpeedMultiplier(ply)
	if wish then flat = steer(flat, wish, cruise, isAfloat, delta) end

	if isAfloat then
		local depth = Surf:GetSeabedDepth(pos, level, CFG.ShallowDepth)
		if SERVER and depth < CFG.BeachDepth then return Surf:Stop(ply, BEACH_MESSAGE) end

		rideWave(flat, pos, delta)
		slowDown(flat, wish ~= nil, cruise, depth, delta)
		velocity.z = getRise(rise, delta) + cvGravity:GetFloat() * delta * HALF
		if ply:KeyPressed(IN_JUMP) and rise < CFG.SnapHeight then velocity.z = CFG.JumpSpeed end
	end

	velocity.x, velocity.y = flat.x, flat.y
	ply:SetGroundEntity(NULL)
	mv:SetVelocity(velocity)
	mv:SetButtons(bit.band(mv:GetButtons(), BLOCKED_KEYS))
	mv:SetForwardSpeed(0)
	mv:SetSideSpeed(0)
	mv:SetUpSpeed(0)
end)

hook.Add("FinishMove", "aeris/surf/float", function(ply, mv)
	if isRiding(ply) == false then return end

	local pos = mv:GetOrigin()
	if Surf:IsAtSea(pos) == false then return end

	local gap = pos.z - Surf:GetSeaLevel() - CFG.DeckHeight
	if gap > 0 or gap < -CFG.SnapHeight then return end

	local velocity = mv:GetVelocity()
	pos.z = pos.z - gap
	velocity.z = 0
	mv:SetOrigin(pos)
	mv:SetVelocity(velocity)
end)

local sequences = {}
hook.Add("CalcMainActivity", "aeris/surf/stance", function(ply)
	if ply.seqOverride or isRiding(ply) == false then return end

	local model = ply:GetModel()
	sequences[model] = sequences[model] or ply:LookupSequence(CFG.Sequence)
	if sequences[model] < 0 then return end

	return ACT_INVALID, sequences[model]
end)

hook.Add("UpdateAnimation", "aeris/surf/stance", function(ply)
	if ply.seqOverride or isRiding(ply) == false then return end

	ply:SetPlaybackRate(1)

	return true
end)

