-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/trainer_animations.lua
local GROUND_SPEEDS = {za_walk = 61, za_run = 189, za_cwalk = 66, za_sprint = 290}
local SEQUENCE_NAMES = {
	"za_idle", "za_walk", "za_run", "za_sprint", "za_cidle", "za_cwalk", "za_jump", "za_fall", "za_land"
}
local CONTINUOUS_SEQUENCES = {
	za_idle = true, za_walk = true, za_run = true, za_sprint = true, za_cidle = true, za_cwalk = true,
	za_fall = true, za_btl_wait = true
}
local FREE_HOLD_TYPE = "normal"
local WALK_MAX_SPEED = 110
local RUN_MAX_SPEED = 210
local IDLE_MAX_SPEED = 5
local SPRINT_MIN_FORWARD = 0.7
local DIAGONAL_STRIDE = 0.95
local BACKWARD_WALK_STRIDE = 0.71
local AIR_DELAY = 0.15
local JUMP_MIN_SPEED = 100
local LAND_DURATION = 0.73
local SWIM_LEVEL = 2
local MIN_RATE = 0.3
local MAX_RATE = 2.5

local sequencesByModel = {}

local function getSequences(ply)
	local model = ply:GetModel()
	local sequences = sequencesByModel[model]
	if sequences then return sequences end

	sequences = {}
	for _, name in ipairs(SEQUENCE_NAMES) do
		local sequence = ply:LookupSequence(name)
		if sequence < 0 then return end

		sequences[name] = sequence
	end
	sequencesByModel[model] = sequences

	return sequences
end

local function getSequence(ply, sequences, name)
	if not sequences[name] then sequences[name] = ply:LookupSequence(name) end

	return sequences[name] >= 0 and sequences[name] or nil
end

local function isOnFoot(ply)
	if not Aeris.Fight.IsTrainerPlayer(ply) or not ply:Alive() or ply:InVehicle() then return false end

	return ply:GetMoveType() == MOVETYPE_WALK and ply:WaterLevel() < SWIM_LEVEL
end

local function areHandsFree(ply)
	local weapon = ply:GetActiveWeapon()

	return not IsValid(weapon) or weapon:GetHoldType() == FREE_HOLD_TYPE
end

local function getMoveDirection(ply, velocity)
	local yaw = Angle(0, ply:EyeAngles().y + (ply:GetTable().AerisTurn or 0), 0)

	return velocity:Dot(yaw:Forward()), velocity:Dot(yaw:Right())
end

local function getIdleName(ply, plyTable)
	if CurTime() < (plyTable.AerisLandEnd or 0) then return "za_land" end

	local fidget = CLIENT and Aeris.Fight.GetTrainerFidget(ply, plyTable)
	if fidget then return fidget end

	return ply:InPVP() and "za_btl_wait" or "za_idle"
end

local function getGroundName(ply, plyTable, velocity)
	local speed = velocity:Length2D()
	local isMoving = speed > IDLE_MAX_SPEED
	if ply:Crouching() then return isMoving and "za_cwalk" or "za_cidle" end
	if not isMoving then return getIdleName(ply, plyTable) end
	if speed < WALK_MAX_SPEED then return "za_walk" end
	if speed <= RUN_MAX_SPEED then return "za_run" end

	return getMoveDirection(ply, velocity) / speed > SPRINT_MIN_FORWARD and "za_sprint" or "za_run"
end

local function getName(ply, plyTable, velocity)
	if ply:OnGround() then
		if plyTable.AerisIsAirborne then plyTable.AerisLandEnd = CurTime() + LAND_DURATION end
		plyTable.AerisAirStart, plyTable.AerisIsAirborne = nil, false

		return getGroundName(ply, plyTable, velocity)
	end

	plyTable.AerisAirStart = plyTable.AerisAirStart or CurTime()
	local isJumping = velocity.z > JUMP_MIN_SPEED
	if not isJumping and CurTime() - plyTable.AerisAirStart < AIR_DELAY then
		return getGroundName(ply, plyTable, velocity)
	end
	plyTable.AerisIsAirborne = true

	return isJumping and "za_jump" or "za_fall"
end

local function getActionName(ply, plyTable, velocity)
	local name = Aeris.Fight.GetTrainerActionSequence(ply, plyTable, velocity)
	if name and ply:OnGround() then plyTable.AerisAirStart, plyTable.AerisIsAirborne = nil, false end

	return name
end

function Aeris.Fight.GetTrainerSequence(ply, velocity)
	local plyTable = ply:GetTable()
	local sequences = isOnFoot(ply) and getSequences(ply)
	local name = sequences and getActionName(ply, plyTable, velocity)
	if sequences and not name and areHandsFree(ply) then name = getName(ply, plyTable, velocity) end

	local sequence = name and getSequence(ply, sequences, name)
	if not sequence then
		plyTable.AerisMoveAnim = nil

		return
	end

	if name ~= plyTable.AerisMoveAnim and not CONTINUOUS_SEQUENCES[name] then ply:SetCycle(0) end
	plyTable.AerisMoveAnim = name
	plyTable.AerisMoveSequence = sequence

	return sequence
end

function Aeris.Fight.UpdateTrainerAnimation(ply, velocity)
	local plyTable = ply:GetTable()
	local name = plyTable.AerisMoveAnim
	if not name or ply:GetSequence() ~= plyTable.AerisMoveSequence then return false end
	if CLIENT then Aeris.Fight.UpdateTrainerTurn(ply, plyTable, velocity) end

	local groundSpeed = GROUND_SPEEDS[name]
	if not groundSpeed then
		ply:SetPlaybackRate(1)

		return true
	end

	local forward, right = getMoveDirection(ply, velocity)
	local largest = math.max(math.abs(forward), math.abs(right), 1)
	forward, right = forward / largest, right / largest
	ply:SetPoseParameter("move_x", forward)
	ply:SetPoseParameter("move_y", right)

	if name ~= "za_sprint" then
		groundSpeed = groundSpeed * Lerp(math.min(math.abs(forward), math.abs(right)), 1, DIAGONAL_STRIDE)
	end
	if name == "za_walk" then
		groundSpeed = groundSpeed * Lerp(math.max(-forward, 0), 1, BACKWARD_WALK_STRIDE)
	end
	ply:SetPlaybackRate(math.Clamp(velocity:Length2D() / groundSpeed, MIN_RATE, MAX_RATE))

	return true
end

