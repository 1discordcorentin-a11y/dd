-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/client/trainer_turn.lua
local TURN_RATE = 10
local FULL_TURN = 60
local SIDE_ANGLE = 90
local MIN_SPEED = 30
local MIN_TURN = 0.5

local function getTarget(ply, velocity)
	if velocity:Length2D() < MIN_SPEED or Aeris.Phone:GetWeapon(ply) then return 0 end

	local angle = math.AngleDifference(velocity:Angle().y, ply:EyeAngles().y)
	local weight = (SIDE_ANGLE - math.abs(angle)) / (SIDE_ANGLE - FULL_TURN)

	return angle * math.Clamp(weight, 0, 1)
end

local function easeTurn(plyTable, target)
	local now = UnPredictedCurTime()
	local elapsed = now - (plyTable.AerisTurnTime or now)
	plyTable.AerisTurn = Lerp(1 - math.exp(-elapsed * TURN_RATE), plyTable.AerisTurn or 0, target)
	plyTable.AerisTurnTime = now
end

function Aeris.Fight.UpdateTrainerTurn(ply, plyTable, velocity)
	easeTurn(plyTable, getTarget(ply, velocity))
end

function Aeris.Fight.GetTrainerTurn(plyTable)
	if not plyTable.AerisTurn then return 0 end
	if plyTable.AerisTurnTime ~= UnPredictedCurTime() then easeTurn(plyTable, 0) end

	return math.abs(plyTable.AerisTurn) > MIN_TURN and plyTable.AerisTurn or 0
end

