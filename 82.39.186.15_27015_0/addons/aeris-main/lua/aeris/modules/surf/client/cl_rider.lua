-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/surf/client/cl_rider.lua
local Surf = Aeris.Surf
local CFG = Surf.Config

local REFRESH = 0.25
local LIGHT_INTERVAL = 0.2
local DRAW_DISTANCE_SQR = 7000 * 7000
local HEADING_SPEED = 30
local TURN_SMOOTH, IDLE_TURN_SMOOTH = 12, 2.5
local TILT_SMOOTH, LEAN_SMOOTH = 8, 6
local LEAN_SCALE, LEAN_MAX = 0.055, 30
local AIR_PITCH, AIR_PITCH_MAX = 0.06, 14
local PLANE_PITCH = 3.5
local MIN_FRAME = 0.0001
local MAX_TURN_RATE = 200
local ROOT_BONE = 0
local UNIT = Vector(1, 1, 1)
local HEAD_BONE = "ValveBiped.Bip01_Head1"

local states = {}
local isListening = false

local deg, atan, exp = math.deg, math.atan, math.exp

local function createState(ply)
	return {
		yaw = ply:EyeAngles().y, pitch = 0, roll = 0, lean = 0, rate = 0, speed = 0, frame = 0,
		nextLight = 0, nextEffect = 0, matrix = Matrix(), wasAfloat = true,
	}
end

local function updateHeading(ply, state, velocity, delta)
	local isMoving = state.speed > HEADING_SPEED
	local target = isMoving and velocity:Angle().y or ply:EyeAngles().y
	local smooth = isMoving and TURN_SMOOTH or IDLE_TURN_SMOOTH
	local step = math.AngleDifference(target, state.yaw) * (1 - exp(-smooth * delta))
	state.yaw = math.NormalizeAngle(state.yaw + step)

	local rate = math.Clamp(step / delta, -MAX_TURN_RATE, MAX_TURN_RATE)
	state.rate = Lerp(1 - exp(-LEAN_SMOOTH * delta), state.rate, isMoving and rate or 0)
	state.lean = math.Clamp(-math.rad(state.rate) * state.speed * LEAN_SCALE, -LEAN_MAX, LEAN_MAX)
end

local function getSlope(state, pos)
	if state.isAfloat == false or Aeris.Waves.IsRunning ~= true then return 0, 0 end

	local _, slopeX, slopeY = Aeris.Waves.GetPlane(pos.x, pos.y, Surf:GetSeaLevel())
	local ahead = slopeX * state.forward.x + slopeY * state.forward.y
	local side = slopeX * state.right.x + slopeY * state.right.y

	return -deg(atan(ahead)), -deg(atan(side))
end

local function updateState(ply, state)
	local delta = math.max(RealFrameTime(), MIN_FRAME)
	local pos, velocity = ply:GetPos(), ply:GetVelocity()
	state.speed = velocity:Length2D()
	state.isAfloat = Surf:IsAfloat(ply)
	updateHeading(ply, state, velocity, delta)

	local flat = Angle(0, state.yaw, 0)
	state.forward, state.right = flat:Forward(), flat:Right()
	local pitch, roll = getSlope(state, pos)
	if state.isAfloat then
		pitch = pitch - math.min(state.speed / CFG.MaxSpeed, 1) * PLANE_PITCH
	else
		pitch = math.Clamp(-velocity.z * AIR_PITCH, -AIR_PITCH_MAX, AIR_PITCH_MAX)
	end

	local blend = 1 - exp(-TILT_SMOOTH * delta)
	state.pitch, state.roll = Lerp(blend, state.pitch, pitch), Lerp(blend, state.roll, roll)
	state.lift = Aeris.Waves.GetLift(ply)
	state.pos = pos + vector_up * state.lift
	state.angles = Angle(state.pitch, state.yaw, state.roll + state.lean)
	state.matrix:Identity()
	state.matrix:SetTranslation(state.pos)
	state.matrix:SetAngles(state.angles)
end

local function getState(ply)
	local state = states[ply]
	if not state then return end

	if state.frame ~= FrameNumber() then
		state.frame = FrameNumber()
		updateState(ply, state)
	end

	return state
end

local function getRestPose(ply)
	local model = ClientsideModel(ply:GetModel())
	if IsValid(model) == false then return end

	model:SetNoDraw(true)
	model:SetPos(vector_origin)
	model:SetAngles(angle_zero)
	model:ResetSequence(model:LookupSequence(CFG.Sequence))
	model:SetupBones()
	local headBone = model:LookupBone(HEAD_BONE)
	local root, head = model:GetBoneMatrix(ROOT_BONE), headBone and model:GetBoneMatrix(headBone)
	model:Remove()
	if not root or not head then return end

	root:SetScale(UNIT)
	head:SetTranslation(vector_origin)
	head:SetScale(UNIT)

	return {root = root, rootInverse = root:GetInverseTR(), head = head, headBone = headBone}
end

local function bindPose(ply, state)
	if state.model == ply:GetModel() then return end

	state.model = ply:GetModel()
	state.rest = getRestPose(ply)
	if not state.rest then return end

	local turn = Matrix()
	turn:SetAngles(Angle(0, CFG.HeadTurn, 0))
	local angles = (state.rest.head:GetInverseTR() * turn * state.rest.head):GetAngles()
	ply:ManipulateBoneAngles(state.rest.headBone, angles, false)
end

local function unbindPose(ply, state)
	if not state.rest then return end

	ply:ManipulateBoneAngles(state.rest.headBone, angle_zero, false)
	ply:ManipulateBoneAngles(ROOT_BONE, angle_zero, false)
	ply:ManipulateBonePosition(ROOT_BONE, vector_origin, false)
end

local function poseRider(ply, state)
	if not state.rest then return end

	local move = Matrix()
	move:SetTranslation(ply:GetPos())
	move:SetAngles(Angle(0, ply:GetRenderAngles().y, 0))
	move:InvertTR()
	move:Mul(state.matrix)
	move:Rotate(Angle(0, CFG.StanceYaw, 0))

	local moved = move * state.rest.root
	local offset = moved:GetTranslation() - state.rest.root:GetTranslation()
	local turn = state.rest.rootInverse * moved
	ply:ManipulateBonePosition(ROOT_BONE, offset / ply:GetModelScale(), false)
	ply:ManipulateBoneAngles(ROOT_BONE, turn:GetAngles(), false)
end

local function forget(ply)
	Surf:StopEffects(states[ply])
	if IsValid(ply) then unbindPose(ply, states[ply]) end
	states[ply] = nil
end

local function drawBoards(isDepth, isSkybox, isSkybox3D)
	if isDepth or isSkybox or isSkybox3D then return end

	local eye = EyePos()
	for ply in pairs(states) do
		local board = IsValid(ply) and ply:IsDormant() == false and Surf:GetBoard(ply)
		if not board or ply:GetPos():DistToSqr(eye) > DRAW_DISTANCE_SQR then continue end

		local state = getState(ply)
		if RealTime() > state.nextLight then
			state.light, state.nextLight = Surf:SampleLight(state.pos + vector_up * 8), RealTime() + LIGHT_INTERVAL
		end
		Surf:ApplyLight(state.light)
		Surf:DrawBoard(board, state.matrix)
	end
end

local function updateRiders()
	for ply in pairs(states) do
		if IsValid(ply) == false or ply:IsDormant() then continue end

		local state = getState(ply)
		poseRider(ply, state)
		Surf:PlayEffects(ply, state)
	end
end

local function listen(shouldListen)
	if isListening == shouldListen then return end

	isListening = shouldListen
	if shouldListen then
		hook.Add("PreDrawOpaqueRenderables", "aeris/surf/draw-boards", drawBoards)
		hook.Add("Think", "aeris/surf/update-riders", updateRiders)
		hook.Add("HUDPaint", "aeris/surf/hud", Surf.DrawHud)
	else
		hook.Remove("PreDrawOpaqueRenderables", "aeris/surf/draw-boards")
		hook.Remove("Think", "aeris/surf/update-riders")
		hook.Remove("HUDPaint", "aeris/surf/hud")
	end
end

timer.Create("aeris/surf/find-riders", REFRESH, 0, function()
	for ply in pairs(states) do
		if IsValid(ply) == false or not Surf:GetBoard(ply) then forget(ply) end
	end
	for _, ply in player.Iterator() do
		if not states[ply] and Surf:GetBoard(ply) then states[ply] = createState(ply) end
	end
	for ply, state in pairs(states) do bindPose(ply, state) end
	listen(next(states) ~= nil)
end)

