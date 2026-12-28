-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/trainer_actions.lua
local ROLL_BUTTON = IN_GRENADE1
local ROLL_SPEEDS = {520, 630, 470, 320, 210, 160, 140, 60}
local ROLL_STEP = 0.1
local ROLL_COOLDOWN = 1.4
local SLIDE_COOLDOWN = 1.4
local SLIDE_BOOST = 1.15
local SLIDE_END_SPEED = 90
local SLIDE_MIN_RATIO = 0.85
local SLIDE_CROUCH_DELAY = 0.4
local STUMBLE_FALL_SPEED = 700
local KNEEL_FALL_SPEED = 950
local STILL_SPEED = 30
local SWIM_LEVEL = 2
local MAX_FRICTION_STEP = 0.9
local ACTION_BITS = 4
local BLOCKED_BUTTONS = bit.bor(IN_JUMP, IN_ATTACK, IN_ATTACK2)
local FREE_HOLD_TYPE = "normal"
local BALL_CLASS = "aeris_pokeball"
local FRICTION = GetConVar("sv_friction")

local ACTIONS = {
	{name = "roll", sequence = "za_roll", lock = 0.75, length = 1.5},
	{name = "crouchRoll", sequence = "za_croll", lock = 0.75, length = 1.17},
	{name = "slide", sequence = "za_slide", lock = 0.9, length = 0.9},
	{name = "stumble", sequence = "za_totter", lock = 0.6, length = 0.97},
	{name = "kneel", sequence = "za_down_start", lock = 2.3, length = 2.73, nextSequence = "za_down_end", nextAt = 1.5},
	{name = "order", sequence = "za_btl_order", lock = 0, length = 1.13},
	{name = "crouchOrder", sequence = "za_corder", lock = 0, length = 0.9, isCrouched = true},
	{name = "victory", sequence = "za_btl_win", lock = 0, length = 4.07},
	{name = "pickupLow", sequence = "za_pickup_low", lock = 0, length = 1.17},
	{name = "pickupMiddle", sequence = "za_pickup_mid", lock = 0, length = 1.17},
	{name = "pickupHigh", sequence = "za_pickup_high", lock = 0, length = 1.17}
}
local ACTIONS_BY_NAME = {}

for id, action in ipairs(ACTIONS) do
	action.id = id
	ACTIONS_BY_NAME[action.name] = action
end

Aeris.Fight.TrainerRollButton = ROLL_BUTTON

local function getSpeedAlong(speeds, elapsed)
	local position = elapsed / ROLL_STEP + 1
	local index = math.min(math.floor(position), #speeds)
	local following = speeds[index + 1] or 0

	return Lerp(position - index, speeds[index], following)
end

local GET_SPEED = {
	roll = function(_, elapsed)
		return getSpeedAlong(ROLL_SPEEDS, elapsed)
	end,
	slide = function(move, elapsed)
		return Lerp(elapsed / move.action.lock, move.speed * SLIDE_BOOST, SLIDE_END_SPEED)
	end,
	stumble = function(move, elapsed)
		return move.speed * (1 - elapsed / move.action.lock)
	end,
	kneel = function()
		return 0
	end
}
GET_SPEED.crouchRoll = GET_SPEED.roll

local function isOnFoot(ply)
	if not Aeris.Fight.IsTrainerPlayer(ply) or not ply:Alive() or ply:InVehicle() then return false end

	return ply:GetMoveType() == MOVETYPE_WALK and ply:WaterLevel() < SWIM_LEVEL
end

local function areHandsFree(ply)
	local weapon = ply:GetActiveWeapon()

	return not IsValid(weapon) or weapon:GetHoldType() == FREE_HOLD_TYPE
end

local function isRestrained(ply)
	if ply:IsFlagSet(FL_FROZEN) or (ply.stunned or 0) > 0 or ply.seqOverride then return true end
	if ply:GetNW2Bool("Aeris:Carried") or ply:GetNW2Bool("Aeris:Carrying") then return true end
	if Aeris.Interaction.IsCuffed(ply) or Aeris.PoliceStun.IsParalyzed(ply) then return true end

	return Aeris.Rollers:IsActive(ply) or Aeris.Montures:GetPokemon(ply) ~= nil
end

local function canMoveFreely(ply)
	if not isOnFoot(ply) or not ply:OnGround() or isRestrained(ply) then return false end

	return not Aeris.Epreuve.IsInTrial(ply)
end

local function canDodge(ply)
	if Aeris.Hunger:IsStarving(ply) or not canMoveFreely(ply) then return false end
	if areHandsFree(ply) then return true end

	return ply:GetActiveWeapon():GetClass() == BALL_CLASS
end

function Aeris.Fight.ShowTrainerAction(ply, id, yaw)
	local plyTable = ply:GetTable()
	plyTable.AerisActionAnim = {action = ACTIONS[id], start = UnPredictedCurTime(), yaw = yaw}
	plyTable.AerisMoveAnim = nil
end

local function sendAction(ply, action, yaw)
	if CLIENT then return end

	net.Start("Aeris.Fight:TrainerAction")
	net.WriteEntity(ply)
	net.WriteUInt(action.id, ACTION_BITS)
	net.WriteBool(yaw ~= nil)
	if yaw then net.WriteFloat(yaw) end
	net.SendPVS(ply:GetPos())
end

function Aeris.Fight.ReadTrainerAction()
	local ply = net.ReadEntity()
	local id = net.ReadUInt(ACTION_BITS)
	local yaw = net.ReadBool() and net.ReadFloat() or nil

	return ply, id, yaw
end

function Aeris.Fight.IsPredictedTrainerAction(id)
	return ACTIONS[id].lock > 0
end

local function startMove(ply, name, direction, speed)
	local action = ACTIONS_BY_NAME[name]
	local now = CurTime()
	ply:GetTable().AerisActionMove = {
		action = action, start = now, stop = now + action.lock, direction = direction, speed = speed
	}
	if CLIENT and not IsFirstTimePredicted() then return end

	local yaw = direction and direction:Angle().y
	Aeris.Fight.ShowTrainerAction(ply, action.id, yaw)
	sendAction(ply, action, yaw)
end

local function getMove(plyTable)
	local move = plyTable.AerisActionMove
	local now = CurTime()
	if not move or now < move.start or now >= move.stop then return end

	return move
end

local function getWishDirection(mv)
	local yaw = Angle(0, mv:GetMoveAngles().y, 0)
	local direction = yaw:Forward() * mv:GetForwardSpeed() + yaw:Right() * mv:GetSideSpeed()
	if direction:IsZero() then return yaw:Forward() end

	return direction:GetNormalized()
end

local function tryRoll(ply, plyTable, mv)
	if not mv:KeyDown(ROLL_BUTTON) then return end

	local now = CurTime()
	local previous = plyTable.AerisLastRoll or 0
	if now ~= previous and now < previous + ROLL_COOLDOWN then return end
	if not canDodge(ply) then return end

	plyTable.AerisLastRoll = now
	startMove(ply, ply:Crouching() and "crouchRoll" or "roll", getWishDirection(mv))
end

local function trySlide(ply, plyTable, mv)
	if not mv:KeyPressed(IN_DUCK) or not mv:KeyDown(IN_SPEED) then return end

	local now = CurTime()
	local previous = plyTable.AerisLastSlide or 0
	if now ~= previous and now < previous + SLIDE_COOLDOWN then return end

	local velocity = mv:GetVelocity()
	velocity.z = 0
	local speed = velocity:Length()
	if speed < ply:GetRunSpeed() * SLIDE_MIN_RATIO or not canDodge(ply) then return end

	plyTable.AerisLastSlide = now
	startMove(ply, "slide", velocity:GetNormalized(), speed)
end

local function compensateFriction(speed)
	return speed / (1 - math.min(FRICTION:GetFloat() * engine.TickInterval(), MAX_FRICTION_STEP))
end

local function applyMove(ply, move, mv)
	mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(BLOCKED_BUTTONS)))
	mv:SetForwardSpeed(0)
	mv:SetSideSpeed(0)
	if not ply:OnGround() then return end

	local speed = GET_SPEED[move.action.name](move, CurTime() - move.start)
	local velocity = (move.direction or vector_origin) * compensateFriction(speed)
	velocity.z = mv:GetVelocity().z
	mv:SetVelocity(velocity)
end

hook.Add("SetupMove", "aeris/fight/trainer-actions", function(ply, mv)
	if not Aeris.Fight.IsTrainerPlayer(ply) then return end

	local plyTable = ply:GetTable()
	if not getMove(plyTable) then
		tryRoll(ply, plyTable, mv)
		trySlide(ply, plyTable, mv)
	end

	local move = getMove(plyTable)
	if not move then return end

	local isSlideReleased = move.action.name == "slide" and not mv:KeyDown(IN_DUCK)
	if isSlideReleased or not isOnFoot(ply) or isRestrained(ply) then
		move.stop = CurTime()

		return
	end

	applyMove(ply, move, mv)
end)

hook.Add("OnPlayerHitGround", "aeris/fight/trainer-hard-landing", function(ply, isInWater, _, fallSpeed)
	if isInWater or fallSpeed < STUMBLE_FALL_SPEED or not isOnFoot(ply) then return end
	if isRestrained(ply) or Aeris.Epreuve.IsInTrial(ply) then return end
	if fallSpeed >= KNEEL_FALL_SPEED then
		startMove(ply, "kneel")

		return
	end

	local velocity = ply:GetVelocity()
	velocity.z = 0
	startMove(ply, "stumble", velocity:GetNormalized(), math.min(velocity:Length(), ply:GetWalkSpeed()))
end)

local function isActionOver(ply, action, elapsed, velocity)
	if elapsed >= action.length then return true end
	if action.name == "slide" and elapsed > SLIDE_CROUCH_DELAY and not ply:Crouching() then return true end
	if elapsed < action.lock then return false end

	return not ply:OnGround() or velocity:Length2D() > STILL_SPEED
end

function Aeris.Fight.GetTrainerActionSequence(ply, plyTable, velocity)
	local anim = plyTable.AerisActionAnim
	if not anim then return end

	local action = anim.action
	local elapsed = UnPredictedCurTime() - anim.start
	if isActionOver(ply, action, elapsed, velocity) then
		plyTable.AerisActionAnim = nil

		return
	end

	return action.nextAt and elapsed >= action.nextAt and action.nextSequence or action.sequence
end

function Aeris.Fight.PlayTrainerGesture(ply, name)
	local action = ACTIONS_BY_NAME[name]
	if not isOnFoot(ply) or not ply:OnGround() or isRestrained(ply) or not areHandsFree(ply) then return end
	if ply:GetVelocity():Length2D() > STILL_SPEED or ply:Crouching() ~= (action.isCrouched or false) then return end

	local plyTable = ply:GetTable()
	if plyTable.AerisActionMove and CurTime() < plyTable.AerisActionMove.stop then return end

	Aeris.Fight.ShowTrainerAction(ply, action.id)
	sendAction(ply, action)
end

