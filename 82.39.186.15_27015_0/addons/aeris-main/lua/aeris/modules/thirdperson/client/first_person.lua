-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/thirdperson/client/first_person.lua
local TP = Aeris.ThirdPerson
local CONFIG = TP.MotionConfig

local CHANNELS = {"pitch", "roll", "forward", "side", "z"}
local TAU = math.pi * 2
local WEIGHT_RATE = 8
local MOVE_RATE = 9
local STEP_RATE = 12
local OUTPUT_RATE = 30
local MAX_PAUSE = 0.25
local JUMP_MIN_SPEED = 100
local SWIM_LEVEL = 2
local FOOT_PLANT = 0.12
local MIN_STEP_TIME = 0.2
local MAX_STEP_TIME = 0.7

local state

local function resetState()
	state = {
		weight = 0, walk = 0, run = 0, strafe = 0, swim = 0, swimSpeed = 0, slide = 0, fall = 0,
		phase = 0, phaseError = 0, stepTime = 0.35, lastStep = 0,
		gestures = {}, output = {}
	}
	for _, channel in ipairs(CHANNELS) do
		state.output[channel] = 0
	end
end

resetState()

local function approach(key, target, rate, delta)
	state[key] = Lerp(1 - math.exp(-rate * delta), state[key], target)
end

local function startGesture(name, start, strength, yaw)
	local keys = CONFIG.Gestures[name]
	if not keys then return end

	local turn = yaw and math.rad(math.AngleDifference(LocalPlayer():EyeAngles().y, yaw)) or 0
	state.gestures[name] = {
		keys = keys, start = start, strength = strength or 1, ahead = math.cos(turn), aside = math.sin(turn)
	}
end

local function canPlay(ply)
	if not ply:Alive() or ply:GetMoveType() ~= MOVETYPE_WALK or TP.IsExternalCamera(ply) then return false end

	return not vgui.CursorVisible() and not gui.IsGameUIVisible()
end

local function watchActions(ply, plyTable)
	local anim = plyTable.AerisActionAnim
	if anim and anim ~= state.lastAction then startGesture(anim.action.name, anim.start, 1, anim.yaw) end
	state.lastAction = anim

	local sequenceTime = plyTable.seqOverride and plyTable.seqCurTime
	if sequenceTime and sequenceTime ~= state.lastSequence then
		startGesture(CONFIG.SequenceGestures[ply:GetAnimName()], sequenceTime)
	end
	state.lastSequence = sequenceTime
end

local function watchStance(ply, isGrounded, isSliding, now)
	if state.isGrounded and not isGrounded and ply:GetVelocity().z > JUMP_MIN_SPEED then startGesture("jump", now) end
	state.isGrounded = isGrounded

	local isCrouched = ply:Crouching()
	if state.isCrouched ~= nil and state.isCrouched ~= isCrouched and not isSliding then
		startGesture("crouch", now, isCrouched and 1 or -1)
	end
	state.isCrouched = isCrouched
end

local function updateMovement(ply, plyTable, delta)
	local velocity = ply:GetVelocity()
	local speed = velocity:Length2D()
	local walkSpeed, runSpeed = ply:GetWalkSpeed(), ply:GetRunSpeed()
	local isSwimming = ply:WaterLevel() >= SWIM_LEVEL
	local isGrounded = ply:OnGround()
	local move = plyTable.AerisActionMove
	local isActing = move ~= nil and CurTime() < move.stop
	local isSliding = isActing and move.action.name == "slide"
	local isWalking = isGrounded and not isSwimming and not isActing and not Aeris.Rollers:IsActive(ply)
	local fall = CONFIG.Fall
	local fallSpeed = isGrounded and 0 or -velocity.z

	approach("walk", isWalking and math.min(speed / walkSpeed, 1) or 0, MOVE_RATE, delta)
	approach("run", math.Clamp((speed - walkSpeed) / math.max(runSpeed - walkSpeed, 1), 0, 1), MOVE_RATE, delta)
	approach("strafe", math.Clamp(velocity:Dot(ply:EyeAngles():Right()) / runSpeed, -1, 1), MOVE_RATE, delta)
	approach("swim", isSwimming and 1 or 0, MOVE_RATE, delta)
	approach("swimSpeed", math.min(speed / walkSpeed, 1), MOVE_RATE, delta)
	approach("slide", isSliding and 1 or 0, MOVE_RATE, delta)
	approach("fall", isSwimming and 0 or math.Clamp(
		math.Remap(fallSpeed, fall.minSpeed, fall.maxSpeed, 0, 1), 0, 1
	), MOVE_RATE, delta)

	return isGrounded, isSliding
end

local function updatePhase(delta)
	local correction = state.phaseError * (1 - math.exp(-STEP_RATE * delta))
	state.phaseError = state.phaseError - correction
	state.phase = (state.phase + correction + delta / state.stepTime) % 2
end

local function addWalk(sum, scale)
	local walk, run = CONFIG.Walk, CONFIG.Run
	local sway = -math.cos(state.phase * math.pi) * scale

	sum.z = sum.z - math.cos((state.phase - FOOT_PLANT) * TAU) * Lerp(state.run, walk.z, run.z) * scale
	sum.side = sum.side + sway * Lerp(state.run, walk.side, run.side)
	sum.roll = sum.roll + sway * Lerp(state.run, walk.roll, run.roll)
end

local function addPostures(sum, now)
	local breath, swim, slide, fall = CONFIG.Breath, CONFIG.Swim, CONFIG.Slide, CONFIG.Fall
	local still = 1 - math.max(state.walk, state.swim, state.slide)
	local swimWave = state.swim * Lerp(state.swimSpeed, swim.idleScale, 1)

	sum.z = sum.z + math.sin(now / breath.period * TAU) * breath.z * still
		+ math.sin(now / swim.period * TAU * 2) * swim.z * swimWave
		+ slide.z * state.slide
	sum.pitch = sum.pitch + slide.pitch * state.slide + fall.pitch * state.fall
	sum.roll = sum.roll + CONFIG.StrafeRoll * state.strafe
		+ math.sin(now / swim.period * TAU) * swim.roll * swimWave
		+ slide.roll * state.slide
		+ math.sin(now / fall.period * TAU) * fall.roll * state.fall
end

local function getGestureKeys(gesture, now)
	local elapsed = now - gesture.start
	local previous, previousTime = {}, 0
	for _, key in ipairs(gesture.keys) do
		if elapsed < key.at then
			local progress = math.Clamp((elapsed - previousTime) / (key.at - previousTime), 0, 1)

			return previous, key, progress * progress * (3 - 2 * progress)
		end
		previous, previousTime = key, key.at
	end
end

local function addGestures(sum, now)
	for name, gesture in pairs(state.gestures) do
		local previous, following, blend = getGestureKeys(gesture, now)
		if not previous then
			state.gestures[name] = nil
			continue
		end

		for _, channel in ipairs(CHANNELS) do
			local value = Lerp(blend, previous[channel] or 0, following[channel] or 0) * gesture.strength
			if channel == "pitch" then
				sum.roll = sum.roll + value * gesture.aside * CONFIG.SideTilt
				value = value * gesture.ahead
			end
			sum[channel] = sum[channel] + value
		end
	end
end

local function updateOutput(ply, delta, now)
	local sum = {pitch = 0, roll = 0, forward = 0, side = 0, z = 0}
	addWalk(sum, state.walk * (ply:Crouching() and CONFIG.CrouchScale or 1))
	addPostures(sum, now)
	addGestures(sum, now)
	sum.z = math.max(sum.z, -ply:GetCurrentViewOffset().z * CONFIG.MaxDrop)

	local output = state.output
	local blend = 1 - math.exp(-OUTPUT_RATE * delta)
	for _, channel in ipairs(CHANNELS) do
		output[channel] = Lerp(blend, output[channel], sum[channel])
	end

	return output
end

local function applyMotion(ply, view)
	local now, delta = UnPredictedCurTime(), FrameTime()
	if now - (state.lastFrame or 0) > MAX_PAUSE then resetState() end
	state.lastFrame = now

	approach("weight", canPlay(ply) and TP.Motion / TP.Config.Motion.max or 0, WEIGHT_RATE, delta)
	local plyTable = ply:GetTable()
	local isGrounded, isSliding = updateMovement(ply, plyTable, delta)
	watchActions(ply, plyTable)
	watchStance(ply, isGrounded, isSliding, now)
	updatePhase(delta)

	local output, weight = updateOutput(ply, delta, now), state.weight
	local flat = Angle(0, view.angles.y, 0)
	local offset = flat:Forward() * output.forward + flat:Right() * output.side
	offset.z = output.z
	state.offset, state.turn = offset * weight, Angle(output.pitch * weight, 0, output.roll * weight)
	state.frame = FrameNumber()
	view.origin = view.origin + state.offset
	view.angles = view.angles + state.turn
end

local function isInFirstPerson(ply)
	if TP.Motion == 0 or ply ~= LocalPlayer() or not Aeris.Fight.IsTrainerPlayer(ply) then return false end

	return not ply:InVehicle() and GetViewEntity() == ply
end

local function installMotion()
	if not GAMEMODE then return end

	TP.BaseCalcView = TP.BaseCalcView or GAMEMODE.CalcView
	TP.BaseCalcViewModelView = TP.BaseCalcViewModelView or GAMEMODE.CalcViewModelView

	function GAMEMODE:CalcView(ply, ...)
		local view = TP.BaseCalcView(self, ply, ...)
		if view and isInFirstPerson(ply) then applyMotion(ply, view) end

		return view
	end

	function GAMEMODE:CalcViewModelView(weapon, viewModel, oldEyePos, oldEyeAng, eyePos, eyeAng)
		if state.frame == FrameNumber() then eyePos, eyeAng = eyePos + state.offset, eyeAng + state.turn end

		return TP.BaseCalcViewModelView(self, weapon, viewModel, oldEyePos, oldEyeAng, eyePos, eyeAng)
	end
end

hook.Add("PostGamemodeLoaded", "aeris/thirdperson/first-person-motion", installMotion)
installMotion()

hook.Add("Aeris:Footsteps:Step", "aeris/thirdperson/step-rhythm", function(ply, foot)
	if ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end

	local now = UnPredictedCurTime()
	local stepTime = now - state.lastStep
	state.lastStep = now
	if stepTime >= MIN_STEP_TIME and stepTime <= MAX_STEP_TIME then state.stepTime = stepTime end
	state.phaseError = (foot - state.phase + 1) % 2 - 1
end)

hook.Add("OnPlayerHitGround", "aeris/thirdperson/landing", function(ply, isInWater, _, fallSpeed)
	local landing = CONFIG.Landing
	if ply ~= LocalPlayer() or isInWater or fallSpeed < landing.minSpeed or not IsFirstTimePredicted() then return end

	local strength = math.Remap(fallSpeed, landing.minSpeed, landing.maxSpeed, landing.minStrength, 1)
	startGesture("land", UnPredictedCurTime(), math.min(strength, 1))
end)

