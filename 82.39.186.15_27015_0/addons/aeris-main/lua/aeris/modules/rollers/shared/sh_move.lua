-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/rollers/shared/sh_move.lua
local tConfig = Aeris.Rollers.Config

local MAX_FRICTION_STEP = 0.9
local DEFAULT_FRICTION = 8
local DEFAULT_STOP_SPEED = 100

local NW_BRAKING = "Aeris.Rollers.Braking"

local cvFriction = GetConVar("sv_friction")
local cvStopSpeed = GetConVar("sv_stopspeed")

function Aeris.Rollers:IsBraking(ply)
	if SERVER or ply == LocalPlayer() then
		return ply:GetTable().AerisRollersBraking == true
	end

	return ply:GetNWBool(NW_BRAKING, false)
end

local function SetBraking(ply, plyTable, bBraking)
	if (plyTable.AerisRollersBraking == true) == bBraking then return end

	plyTable.AerisRollersBraking = bBraking
	if SERVER then
		ply:SetNWBool(NW_BRAKING, bBraking)
	end
end

local function GetSlope(ply, mv)
	local vPos = mv:GetOrigin()
	local tr = util.TraceHull({
		start = vPos + Vector(0, 0, 2),
		endpos = vPos - Vector(0, 0, tConfig.SlopeTraceDepth),
		mins = Vector(-8, -8, 0),
		maxs = Vector(8, 8, 1),
		filter = ply,
		mask = MASK_PLAYERSOLID
	})
	if tr.Hit == false then return end

	local vNormal = tr.HitNormal
	local flSin = math.sqrt(math.max(1 - vNormal.z * vNormal.z, 0))
	if flSin < tConfig.SlopeMinSin then return end

	local vDown = Vector(vNormal.x, vNormal.y, 0)
	vDown:Normalize()

	return vDown, flSin
end

local function Approach(flCurrent, flTarget, flStep)
	if flCurrent < flTarget then
		return math.min(flCurrent + flStep, flTarget)
	end

	return math.max(flCurrent - flStep, flTarget)
end

local function CanMove(ply)
	if Aeris.Rollers:IsActive(ply) == false then return false end
	if ply:Alive() == false or ply:InVehicle() then return false end
	if ply:GetMoveType() ~= MOVETYPE_WALK or ply:WaterLevel() > 1 then return false end

	return not (ply.GetIsFlying and ply:GetIsFlying())
end

local function GetWishDir(mv)
	local flForward = (mv:KeyDown(IN_FORWARD) and 1 or 0) - (mv:KeyDown(IN_BACK) and 1 or 0)
	local flSide = (mv:KeyDown(IN_MOVERIGHT) and 1 or 0) - (mv:KeyDown(IN_MOVELEFT) and 1 or 0)
	if flForward == 0 and flSide == 0 then return end

	local angMove = Angle(0, mv:GetMoveAngles().y, 0)
	local vWish = angMove:Forward() * flForward + angMove:Right() * flSide
	vWish.z = 0
	vWish:Normalize()

	return vWish
end

local function UpdateBoost(flBoost, bDuck, bSprint, flDelta)
	local flRun = tConfig.SpeedMultiplier
	local flMax = tConfig.SprintMaxMultiplier
	local flMin = tConfig.CrouchMinMultiplier

	if bDuck then
		return Approach(flBoost, flMin, (flRun - flMin) / tConfig.CrouchDecayTime * flDelta)
	end

	if bSprint then
		return Approach(flBoost, flMax, (flMax - flRun) / tConfig.SprintRampTime * flDelta)
	end

	local flRate = (flMax - flRun) / tConfig.SprintDecayTime
	if flBoost < flRun then
		flRate = (flRun - flMin) / tConfig.RecoverTime
	end

	return Approach(flBoost, flRun, flRate * flDelta)
end

local function CompensateEngineFriction(vHor, flDelta)
	local flSpeed = vHor:Length()
	if flSpeed <= 0 then return end

	local flFriction = cvFriction and cvFriction:GetFloat() or DEFAULT_FRICTION
	local flStop = cvStopSpeed and cvStopSpeed:GetFloat() or DEFAULT_STOP_SPEED
	local flStep = math.min(flFriction * flDelta, MAX_FRICTION_STEP)
	local flBoosted = flSpeed / (1 - flStep)
	if flBoosted < flStop then
		flBoosted = flSpeed + flStop * flStep
	end

	vHor:Mul(flBoosted / flSpeed)
end

hook.Add("SetupMove", "Aeris.Rollers:Move", function(ply, mv)
	local plyTable = ply:GetTable()
	if CanMove(ply) == false or mv:KeyDown(IN_WALK) then
		plyTable.AerisRollersBoost = nil
		plyTable.AerisRollersJumpMult = nil
		plyTable.AerisRollersSlopeExcess = nil
		SetBraking(ply, plyTable, false)

		return
	end

	local bGround = ply:IsOnGround()
	local bDuck = mv:KeyDown(IN_DUCK)
	local vWish = GetWishDir(mv)
	local vVel = mv:GetVelocity()
	local flSpeed = vVel:Length2D()
	local flDelta = engine.TickInterval()
	local bJump = bGround and mv:KeyDown(IN_JUMP)

	local flJumpMult = bDuck and tConfig.CrouchJumpMultiplier or tConfig.JumpMultiplier
	plyTable.AerisRollersJumpMult = bJump and flJumpMult ~= 1 and flJumpMult or nil

	local bBraking = false
	if bGround and bDuck and bJump == false and mv:KeyDown(IN_BACK) then
		local flMinSpeed = plyTable.AerisRollersBraking and tConfig.BrakeExitSpeed or tConfig.BrakeMinSpeed
		bBraking = flSpeed >= flMinSpeed
	end
	SetBraking(ply, plyTable, bBraking)

	local flBoost = plyTable.AerisRollersBoost or tConfig.SpeedMultiplier
	if bGround and IsFirstTimePredicted() then
		local bSprint = mv:KeyDown(IN_SPEED) and (vWish ~= nil or flSpeed > tConfig.SprintMinSpeed)
		flBoost = UpdateBoost(flBoost, bDuck, bSprint, flDelta)
	end
	plyTable.AerisRollersBoost = flBoost

	local flLimit = ply:GetWalkSpeed() * flBoost * Aeris.Hunger:GetSpeedMultiplier(ply)
		* Aeris.Weather.GetSpeedMultiplier(mv:GetOrigin())
	local vHor = Vector(vVel.x, vVel.y, 0)

	local vSlopeDir, flSlopeSin
	if bGround and bJump == false then
		vSlopeDir, flSlopeSin = GetSlope(ply, mv)
	end

	local flMaxDown = ply:GetWalkSpeed() * tConfig.SlopeMaxMultiplier
	local flClamp = flLimit
	if flSlopeSin and vHor:Dot(vSlopeDir) > 0 then
		plyTable.AerisRollersSlopeExcess = true
		flClamp = flMaxDown
	elseif plyTable.AerisRollersSlopeExcess then
		flClamp = math.Clamp(flSpeed - tConfig.SlopeExcessDecel * flDelta, flLimit, flMaxDown)
		if flSpeed <= flLimit then
			plyTable.AerisRollersSlopeExcess = nil
		end
	end

	if bGround and flSpeed > flClamp then
		vHor:Mul(flClamp / flSpeed)
	end

	if vWish and bBraking == false then
		local flScale = 1
		if bGround == false then
			flScale = tConfig.AirAccelScale
		elseif bDuck then
			flScale = tConfig.CrouchAccelScale
		end

		local flCap = math.max(flLimit, vHor:Length())
		vHor:Add(vWish * tConfig.Accel * flScale * flDelta)

		local flNew = vHor:Length()
		if flNew > flCap then
			vHor:Mul(flCap / flNew)
		end
	elseif bGround then
		local flCurrent = vHor:Length()
		if flCurrent > 0 then
			local flFriction = bDuck and tConfig.CrouchFriction or tConfig.Friction
			local flDecel = 0
			if bBraking then
				flFriction = tConfig.BrakeFriction
				flDecel = tConfig.BrakeDecel
			end

			local flDrop = math.max(flCurrent, tConfig.StopSpeed) * flFriction * flDelta + flDecel * flDelta
			vHor:Mul(math.max(flCurrent - flDrop, 0) / flCurrent)
		end
	end

	if flSlopeSin then
		vHor:Add(vSlopeDir * tConfig.SlopeForce * flSlopeSin * flDelta)

		local flAfter = vHor:Length()
		if flAfter > flMaxDown then
			vHor:Mul(flMaxDown / flAfter)
		end
	end

	if bGround and bJump == false then
		CompensateEngineFriction(vHor, flDelta)
	end

	mv:SetVelocity(Vector(vHor.x, vHor.y, vVel.z))
	mv:SetForwardSpeed(0)
	mv:SetSideSpeed(0)
	mv:SetMaxSpeed(flLimit)
	mv:SetMaxClientSpeed(flLimit)
end)

hook.Add("FinishMove", "Aeris.Rollers:Jump", function(ply, mv)
	local plyTable = ply:GetTable()
	local flMult = plyTable.AerisRollersJumpMult
	if not flMult then return end

	plyTable.AerisRollersJumpMult = nil

	local vVel = mv:GetVelocity()
	if vVel.z < tConfig.JumpDetectSpeed then return end

	vVel.z = vVel.z * flMult
	mv:SetVelocity(vVel)
end)

