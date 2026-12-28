-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/salon/client/cl_work.lua
local CFG = Aeris.Salon.Config
local STATE = Aeris.Salon.STATE
local STOOL_SEQUENCE = Aeris.Salon.STOOL_SEQUENCE
local WALK_SEQUENCE = "walk_all"
local IDLE_SEQUENCE = "idle_all_01"
local WALK_REFERENCE_SPEED = 80
local BLEND_TIME = 0.6
local HEAD_BONE = "ValveBiped.Bip01_Head1"
local SPINE_BONE = "ValveBiped.Bip01_Spine1"
local PALM = 3.4
local TOOL_MODEL = "models/hunter/plates/plate025x05.mdl"
local TOOL_MATERIAL = "models/debug/debugwhite"
local STEEL = Color(196, 206, 220)
local DARK = Color(38, 40, 52)
local UP = Vector(0, 0, 1)

local CUT_TIME = 1.7
local CUTS = {Vector(-7, 8, 8), Vector(-10, 4, 13), Vector(-9, 0, 10), Vector(-6, 9, 5)}
local COMB_TIME = 1.7
local SNIPS = 13
local SNIP_ANGLE = 12
local SCISSORS_PIVOT = 3.4
local BLADE_OPENING = 0.8
local BLADE_LENGTH = 4.6
local RING_RADIUS = 0.75
local RING_SIDES = 8
local RING_WIDTH = 0.22
local WIPE_PERIOD = 7
local WIPE_TIME = 1.4

local SIDES = {L = -1, R = 1}

local tool

local function drawBox(size, pos, ang, color)
	if not IsValid(tool) then
		tool = ClientsideModel(TOOL_MODEL, RENDERGROUP_OPAQUE)
		tool:SetNoDraw(true)
		tool:SetMaterial(TOOL_MATERIAL)
	end

	local mins, maxs = tool:GetModelBounds()
	local bounds = maxs - mins
	local scale = Matrix()
	scale:Scale(Vector(size.x / bounds.x, size.y / bounds.y, size.z / bounds.z))
	tool:EnableMatrix("RenderMultiply", scale)
	tool:SetPos(pos)
	tool:SetAngles(ang)
	tool:SetupBones()
	render.SetColorModulation(color.r / 255, color.g / 255, color.b / 255)
	tool:DrawModel()
	render.SetColorModulation(1, 1, 1)
end

local function getBonePos(entity, name)
	local bone = entity:LookupBone(name)
	local matrix = bone and entity:GetBoneMatrix(bone)

	return matrix and matrix:GetTranslation()
end

local function placeHand(npc, side, pos, fingers, palm, weight, pole)
	local IK = Aeris.Healer.IK
	fingers:Normalize()
	palm:Normalize()
	IK:Reach(npc, side, pos - fingers * PALM, weight, pole)
	if weight > 0.5 then
		IK:OrientHand(npc, side, fingers, palm)
		IK:Curl(npc, side, 35)
	end
end

local function lookAt(npc, target, forward, right)
	local head = getBonePos(npc, HEAD_BONE)
	if not head then return end

	local look = (target - head):Angle()
	local yaw = math.Clamp(math.AngleDifference(look.y, forward:Angle().y), -45, 45)
	local pitch = math.Clamp(math.NormalizeAngle(look.p), -20, 32)
	Aeris.Healer.IK:Rotate(npc, HEAD_BONE, UP, yaw * npc.salonWeight)
	Aeris.Healer.IK:Rotate(npc, HEAD_BONE, -right, pitch * npc.salonWeight)
end

local function getStep(points, duration)
	local time = CurTime() / duration
	local index = math.floor(time)
	local blend = math.ease.InOutCubic(math.min(time % 1 * 3, 1))

	return LerpVector(blend, points[index % #points + 1], points[(index + 1) % #points + 1])
end

local function getSnip()
	return (1 + math.sin(CurTime() * SNIPS)) / 2
end

local function getScissors(npc)
	local wrist = getBonePos(npc, "ValveBiped.Bip01_R_Hand")
	local knuckle = getBonePos(npc, "ValveBiped.Bip01_R_Finger2")
	local thumb = getBonePos(npc, "ValveBiped.Bip01_R_Finger02")
	local finger = getBonePos(npc, "ValveBiped.Bip01_R_Finger22")
	if not wrist or not knuckle or not thumb or not finger then return end

	local across = (finger - thumb):GetNormalized()
	local along = knuckle - wrist
	along = (along - across * along:Dot(across)):GetNormalized()

	return {rings = {thumb, finger}, along = along, across = across, normal = along:Cross(across)}
end

local GESTURES = {}

function GESTURES.hair(npc, client, forward, right)
	local head = getBonePos(client, HEAD_BONE)
	if not head then return end

	Aeris.Healer.IK:Rotate(npc, SPINE_BONE, -right, 14 * npc.salonWeight)
	lookAt(npc, head, forward, right)

	local cut = getStep(CUTS, CUT_TIME)
	local rightPos = head + forward * cut.x + right * cut.y + UP * cut.z
	placeHand(npc, "R", rightPos, forward - right * 0.5, -UP - right * 0.4, npc.salonWeight, right - UP)
	local scissors = getScissors(npc)
	if scissors then
		local snip = getSnip() * SNIP_ANGLE * npc.salonWeight
		Aeris.Healer.IK:Rotate(npc, "ValveBiped.Bip01_R_Finger0", scissors.normal, snip)
	end

	local comb = CurTime() / COMB_TIME % 1
	local down = math.ease.InOutQuad(math.min(comb * 1.6, 1))
	local away = math.sin(comb * math.pi) * 1.5
	local leftPos = head - forward * (8 + away) - right * 8 + UP * (13 - down * 9)
	placeHand(npc, "L", leftPos, forward + right * 0.4, right - UP * 0.4, npc.salonWeight, -right - UP)
end

function GESTURES.ink(npc, client, forward, right)
	local elbow = getBonePos(client, "ValveBiped.Bip01_L_Forearm")
	local wrist = getBonePos(client, "ValveBiped.Bip01_L_Hand")
	if not elbow or not wrist then return end

	local wipe = CurTime() % WIPE_PERIOD - (WIPE_PERIOD - WIPE_TIME)
	local lift = wipe > 0 and math.sin(wipe / WIPE_TIME * math.pi) or 0
	local time = CurTime()
	local arm = LerpVector(0.45 + math.sin(time * 0.7) * 0.2, elbow, wrist) + UP * 2
	local buzz = Vector(math.sin(time * 41), math.cos(time * 37), math.sin(time * 53)) * 0.08

	Aeris.Healer.IK:Rotate(npc, SPINE_BONE, -right, 30 * npc.salonWeight)
	lookAt(npc, arm, forward, right)

	npc.salonNeedle = arm

	local needle = arm - forward * (3 + lift * 5) + UP * (4 + lift * 4) + buzz
	placeHand(npc, "R", needle, forward - UP * 0.5, -right - UP * 0.4, npc.salonWeight, right - UP)

	local cloth = arm - right * (7 - lift * 4) - forward + UP * math.sin(time * 9) * lift
	placeHand(npc, "L", cloth, forward + right * 0.2, right - UP * 0.5, npc.salonWeight, -right - UP)
end

local DRAWS = {}

local function getGrip(npc, side, joint)
	local pos = getBonePos(npc, "ValveBiped.Bip01_" .. side .. "_Finger1" .. joint)
	local thumb = getBonePos(npc, "ValveBiped.Bip01_" .. side .. "_Finger0" .. joint)

	return pos and thumb and (pos + thumb) / 2
end

local function drawRing(center, scissors)
	local size = Vector(RING_RADIUS * math.tan(math.pi / RING_SIDES) * 2 + RING_WIDTH / 2, RING_WIDTH, RING_WIDTH)
	for i = 1, RING_SIDES do
		local turn = i / RING_SIDES * math.pi * 2
		local out = scissors.along * math.cos(turn) + scissors.across * math.sin(turn)
		drawBox(size, center + out * RING_RADIUS, out:Cross(scissors.normal):AngleEx(scissors.normal), DARK)
	end
end

local function drawScissors(scissors)
	local pivot = (scissors.rings[1] + scissors.rings[2]) / 2 + scissors.along * SCISSORS_PIVOT
	local opening = (1 - getSnip()) * BLADE_OPENING
	for i, ring in ipairs(scissors.rings) do
		local side = i == 1 and 1 or -1
		local shank = pivot - ring
		local shankLength = shank:Length() - RING_RADIUS
		shank:Normalize()
		local blade = (scissors.along * SCISSORS_PIVOT + scissors.across * side * opening):GetNormalized()
		drawRing(ring, scissors)
		drawBox(
			Vector(shankLength, 0.3, 0.2),
			pivot - shank * shankLength / 2,
			shank:AngleEx(scissors.normal),
			DARK
		)
		drawBox(
			Vector(BLADE_LENGTH, 0.45, 0.12),
			pivot + blade * BLADE_LENGTH / 2,
			blade:AngleEx(scissors.normal),
			STEEL
		)
	end
end

function DRAWS.hair(npc)
	local scissors = getScissors(npc)
	local left = getGrip(npc, "L", "")
	if not scissors or not left then return end

	drawScissors(scissors)

	local comb = Angle(0, npc:GetAngles().y - 60, 0)
	drawBox(Vector(6.5, 0.35, 1.5), left + comb:Forward() * 2, comb, DARK)
end

function DRAWS.ink(npc)
	local grip = getGrip(npc, "R", "2")
	if not grip or not npc.salonNeedle then return end

	local ang = (npc.salonNeedle - grip):Angle()
	drawBox(Vector(2.4, 1.1, 1.7), grip - ang:Forward() * 2.5 + ang:Up() * 0.5, ang, STEEL)
	drawBox(Vector(3.5, 0.8, 0.8), grip + ang:Forward() * 0.2, ang, DARK)
	drawBox(Vector(2.2, 0.25, 0.25), grip + ang:Forward() * 2.6, ang, STEEL)
end

local function pose(npc)
	local client = npc:GetNWEntity("Aeris.Salon.Client")
	if (npc.salonWeight or 0) <= 0 or not IsValid(client) then return end

	local gesture = GESTURES[CFG.Services[npc:GetClass()].gesture]
	gesture(npc, client, npc:GetForward(), npc:GetRight())
end

local function restHands(client)
	local seat = Aeris.Seats.GetPose(client)
	if not seat or not seat.hands then return end

	local ang = Angle(0, client:GetNWFloat(Aeris.Seats.NW_YAW), 0)
	local center = client:GetNWVector(Aeris.Seats.NW_ANCHOR) + ang:Forward() * seat.hands.x + UP * seat.hands.z
	for name, side in pairs(SIDES) do
		local outward = ang:Right() * side
		Aeris.Healer.IK:Reach(client, name, center + outward * seat.hands.y, 1, outward - UP)
		Aeris.Healer.IK:OrientHand(client, name, ang:Forward(), -UP)
	end
end

local function getSequence(npc, state)
	local wanted = state == STATE.WALK and WALK_SEQUENCE or state == STATE.WORK_SEATED and STOOL_SEQUENCE
	local sequence = npc:LookupSequence(wanted or IDLE_SEQUENCE)
	if sequence >= 0 then return sequence end

	for _, name in ipairs(npc:GetSequenceList()) do
		if string.find(string.lower(name), "idle", 1, true) then return npc:LookupSequence(name) end
	end
end

local function animate(npc, state)
	npc.salonState = state
	local sequence = getSequence(npc, state)
	if sequence then npc:ResetSequence(sequence) end

	for i = 0, npc:GetNumPoseParameters() - 1 do
		npc:SetPoseParameter(npc:GetPoseParameterName(i), 0)
	end
	npc:SetPoseParameter("move_x", 1)
	npc:SetPlaybackRate(state == STATE.WALK and CFG.WalkSpeed / WALK_REFERENCE_SPEED or 1)
end

function Aeris.Salon:PrepareWorker(npc)
	local client = npc:GetNWEntity("Aeris.Salon.Client")
	local state = npc:GetNWInt("Aeris.Salon.State")
	local isLost = state ~= STATE.IDLE and npc:GetSequence() == 0
	if isLost or state ~= (npc.salonState or STATE.IDLE) then animate(npc, state) end

	local isWorking = state >= STATE.WORK and IsValid(client)
	if isWorking and not client.salonHands then
		client.salonHands = client:AddCallback("BuildBonePositions", restHands)
	end
	npc.salonWeight = math.Approach(npc.salonWeight or 0, isWorking and 1 or 0, RealFrameTime() / BLEND_TIME)
	if npc.salonWeight > 0 then
		if not npc.salonPose then npc.salonPose = npc:AddCallback("BuildBonePositions", pose) end
		npc:InvalidateBoneCache()
		npc:SetupBones()
		if isWorking then DRAWS[CFG.Services[npc:GetClass()].gesture](npc) end
	end

	return client == LocalPlayer()
end

