-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/target_lock.lua
local MIN_LUNGE_DISTANCE_SQR = 50 ^ 2
local MAX_LUNGE_BOOST = 1.5
local MIN_LUNGE_TIME = 0.05

function Aeris.Fight.GetLockedTarget(pPlayer)
	local eTarget = pPlayer.AerisLockTarget
	if IsValid(eTarget) then return eTarget end
end

function Aeris.Fight.IsWithinReach(pPlayer, eTarget, nDistance)
	local vEye = pPlayer:EyePos()

	return eTarget:NearestPoint(vEye):DistToSqr(vEye) <= nDistance ^ 2
end

function Aeris.Fight.GetMoveAngles(pPlayer, mv)
	return pPlayer.AerisMoveAngles and Angle(pPlayer.AerisMoveAngles) or mv:GetMoveAngles()
end

function Aeris.Fight.GetLungeYaw(pPlayer, mv)
	local eTarget = Aeris.Fight.GetLockedTarget(pPlayer)
	local vPath = eTarget and eTarget:GetPos() - mv:GetOrigin()
	if not vPath or vPath:Length2DSqr() < MIN_LUNGE_DISTANCE_SQR then return mv:GetMoveAngles().y end

	return vPath:Angle().y
end

function Aeris.Fight.GetLungeSpeed(pPlayer, mv, nSpeed)
	local eTarget = Aeris.Fight.GetLockedTarget(pPlayer)
	if not eTarget then return nSpeed end

	local nDistance = (eTarget:GetPos() - mv:GetOrigin()):Length2D()
	local nTimeLeft = math.max(pPlayer.SimulateMovementTable.endTime - CurTime(), MIN_LUNGE_TIME)

	local nNeeded = nDistance / nTimeLeft

	return nNeeded <= nSpeed * MAX_LUNGE_BOOST and math.max(nNeeded, nSpeed) or nSpeed
end

