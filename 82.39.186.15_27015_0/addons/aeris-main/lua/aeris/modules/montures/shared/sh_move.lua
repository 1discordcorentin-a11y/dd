-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/montures/shared/sh_move.lua
local tConfig = Aeris.Montures.Config
local tSwim = tConfig.Swim
local tGround = tConfig.Ground

local UP = Vector(0, 0, 1)
local HALF = 0.5
local MAX_FRICTION_STEP = 0.9
local RUN_SPEED = 150

local cvGravity = GetConVar("sv_gravity")
local cvFriction = GetConVar("sv_friction")
local cvStopSpeed = GetConVar("sv_stopspeed")

local function GetKeyAxis(mv, iPositive, iNegative)
	return (mv:KeyDown(iPositive) and 1 or 0) - (mv:KeyDown(iNegative) and 1 or 0)
end

local function GetWishVelocity(mv, flSpeed)
	local angMove = Angle(0, mv:GetMoveAngles().y, 0)
	local vWish = angMove:Forward() * GetKeyAxis(mv, IN_FORWARD, IN_BACK)
		+ angMove:Right() * GetKeyAxis(mv, IN_MOVERIGHT, IN_MOVELEFT)
	vWish:Normalize()

	return vWish * flSpeed
end

local function ApproachVelocity(vCurrent, vTarget, flStep)
	local vDelta = vTarget - vCurrent
	if vDelta:Length() <= flStep then return vTarget end

	vDelta:Normalize()

	return vCurrent + vDelta * flStep
end

local function ClearWish(mv)
	mv:SetForwardSpeed(0)
	mv:SetSideSpeed(0)
	mv:SetUpSpeed(0)
end

local function CompensateFriction(vVelocity)
	local flSpeed = vVelocity:Length()
	if flSpeed <= 0 then return end

	local flStep = math.min(cvFriction:GetFloat() * engine.TickInterval(), MAX_FRICTION_STEP)
	local flBoosted = flSpeed / (1 - flStep)
	if flBoosted < cvStopSpeed:GetFloat() then
		flBoosted = flSpeed + cvStopSpeed:GetFloat() * flStep
	end

	vVelocity:Mul(flBoosted / flSpeed)
end

local function MoveGround(pPokemon, mv, flSpeed)
	local bGrounded = pPokemon:IsOnGround()
	local vVelocity = mv:GetVelocity()
	local flVertical = vVelocity.z
	vVelocity.z = 0

	local flAccel = bGrounded and tGround.Accel or tGround.AirAccel
	vVelocity = ApproachVelocity(vVelocity, GetWishVelocity(mv, flSpeed), flAccel * engine.TickInterval())

	if bGrounded and mv:KeyDown(IN_JUMP) == false then
		CompensateFriction(vVelocity)
	end

	vVelocity.z = flVertical
	mv:SetVelocity(vVelocity)
	ClearWish(mv)
end

local function GetSurfaceHeight(pPokemon, vPos)
	if bit.band(util.PointContents(vPos), CONTENTS_WATER) == 0 then return end

	local trSurface = util.TraceLine({
		start = vPos + UP * tSwim.SurfaceSearch,
		endpos = vPos,
		mask = MASK_WATER,
		filter = pPokemon
	})

	return trSurface.StartSolid and vPos.z + tSwim.SurfaceSearch or trSurface.HitPos.z
end

local function MoveSwim(pPokemon, mv, flSpeed, flSurface)
	local vVelocity = mv:GetVelocity()
	vVelocity.z = 0
	local vWish = GetWishVelocity(mv, flSpeed)
	local vCurrent = Aeris.Current and Aeris.Current:GetVelocity(mv:GetOrigin())
	if vCurrent then vWish:Add(vCurrent) end
	vVelocity = ApproachVelocity(vVelocity, vWish, tSwim.Accel * engine.TickInterval())

	local flRise = (flSurface - tSwim.Draft - mv:GetOrigin().z) * tSwim.Buoyancy
	vVelocity.z = math.Clamp(flRise, -tSwim.MaxRise, tSwim.MaxRise)
		+ cvGravity:GetFloat() * engine.TickInterval() * HALF

	pPokemon:SetGroundEntity(NULL)
	mv:SetVelocity(vVelocity)
	ClearWish(mv)
end

local function GetSpeed(pPokemon, mv, tMount)
	local bSprint = mv:KeyDown(IN_SPEED)
	local flOwn = bSprint and pPokemon:GetRunSpeed() or pPokemon:GetWalkSpeed()

	return math.max(bSprint and tMount.sprint or tMount.speed, flOwn) * Aeris.Hunger:GetSpeedMultiplier(pPokemon)
end

hook.Add("SetupMove", "Aeris.Montures:Move", function(pPokemon, mv)
	Aeris.Montures:SyncHull(pPokemon)

	local tMount = Aeris.Montures:GetRiddenMount(pPokemon)
	if not tMount or pPokemon:Alive() == false or pPokemon:GetMoveType() ~= MOVETYPE_WALK then return end

	if Aeris.Montures:IsClimbing(Aeris.Montures:GetRider(pPokemon)) then
		mv:SetButtons(0)
		ClearWish(mv)
	end
	if pPokemon:GetIsFlying() then return end

	local flSpeed = GetSpeed(pPokemon, mv, tMount)
	local flSurface = tMount.kind == "swim" and GetSurfaceHeight(pPokemon, mv:GetOrigin())
	if flSurface and flSurface - mv:GetOrigin().z >= tSwim.Draft then
		MoveSwim(pPokemon, mv, flSpeed, flSurface)
	else
		MoveGround(pPokemon, mv, flSpeed * Aeris.Weather.GetSpeedMultiplier(mv:GetOrigin()))
	end

	mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_DUCK)))
	mv:SetMaxSpeed(flSpeed)
	mv:SetMaxClientSpeed(flSpeed)
end)

hook.Add("CalcMainActivity", "Aeris.Montures:Anim", function(ply, vVelocity)
	if ply.seqOverride then return end
	if Aeris.Montures:GetPokemon(ply) then return ACT_MP_STAND_IDLE, -1 end

	local tMount = Aeris.Montures:GetRiddenMount(ply)
	if not tMount or not tMount.runSequence then return end
	if ply:IsOnGround() == false or vVelocity:Length2D() < RUN_SPEED then return end

	return ACT_MP_RUN, ply:LookupSequence(tMount.runSequence)
end)

