-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/travel/client/cl_model.lua
Aeris.Travel.Model = Aeris.Travel.Model or {}

local CFG = Aeris.Travel.Config

local FOV = 40
local SCREEN_FILL = 0.62
local ENTRY_TIME = 0.9
local ENTRY_DEPTH = 0.6
local EXIT_DEPTH = 9
local SPIN_START = 0.6
local SPIN_END = 1.7
local HORIZON = 0.5
local FLOAT_RATIO = 0.05
local FLOAT_SPEED = 2.4
local SUB_MATERIALS = 31
local TRAINER_CENTER = Vector(0, 0, 36)
local TRAINER_RADIUS = 42
local CARRY_CENTER = Vector(0, 0, 4)
local CARRY_RADIUS = 84
local CARRY_SCALE = 0.85
local CARRY_SEQUENCE = "Swim"
local GRAB_START = 0.3
local GRAB_END = 1
local GRAB_OFFSET = Vector(-160, 0, 230)
local JOLT_HEIGHT = 16
local JOLT_SPEED = 9
local JOLT_DAMPING = 4
local ARM_STRETCH = 0.94
local WRIST_DROP = 1
local FINGER_CURL = 55
local SWING_ANGLE = 9
local BONE = "ValveBiped.Bip01_"
local SIDES = {"L", "R"}
local CLAWS = {L = "LToeB1", R = "RToeB1"}
local CAMERA_ANGLE = Angle(0, 180, 0)
local SWIM_ACTIVITIES = {ACT_HL2MP_SWIM_IDLE, ACT_HL2MP_SWIM}
local SWIM_SEQUENCES = {"swim_idle_all", "jump_fist", "idle_all_01"}

local function FindSequence(ent)
	for _, iActivity in ipairs(SWIM_ACTIVITIES) do
		local iSequence = ent:SelectWeightedSequence(iActivity)
		if iSequence >= 0 then return iSequence end
	end

	for _, sName in ipairs(SWIM_SEQUENCES) do
		local iSequence = ent:LookupSequence(sName)
		if iSequence >= 0 then return iSequence end
	end

	return 0
end

local function CopyAppearance(ply, ent)
	ent:SetSkin(ply:GetSkin())
	ent:SetMaterial(ply:GetMaterial())
	ent:SetColor(ply:GetColor())

	for i = 0, ply:GetNumBodyGroups() - 1 do
		ent:SetBodygroup(i, ply:GetBodygroup(i))
	end

	for i = 0, SUB_MATERIALS do
		ent:SetSubMaterial(i, ply:GetSubMaterial(i))
	end
end

local function GetSkeletonBounds(ent)
	ent:SetPos(vector_origin)
	ent:SetAngles(angle_zero)
	ent:SetupBones()

	local vMins, vMaxs
	for i = 0, ent:GetBoneCount() - 1 do
		local mBone = ent:GetBoneMatrix(i)
		if mBone then
			local vBone = mBone:GetTranslation()
			vMins = vMins or Vector(vBone)
			vMaxs = vMaxs or Vector(vBone)
			vMins:SetUnpacked(math.min(vMins.x, vBone.x), math.min(vMins.y, vBone.y), math.min(vMins.z, vBone.z))
			vMaxs:SetUnpacked(math.max(vMaxs.x, vBone.x), math.max(vMaxs.y, vBone.y), math.max(vMaxs.z, vBone.z))
		end
	end

	if not vMins then return ent:GetModelBounds() end

	return vMins, vMaxs
end

local function GetBonePosition(ent, sBone)
	local iBone = ent:LookupBone(sBone)
	local mBone = iBone and ent:GetBoneMatrix(iBone)

	return mBone and mBone:GetTranslation()
end

local function MeasureArms(ent)
	ent:SetPos(vector_origin)
	ent:SetAngles(angle_zero)
	ent:SetupBones()

	local vShoulder = GetBonePosition(ent, BONE .. "L_UpperArm")
	local vElbow = GetBonePosition(ent, BONE .. "L_Forearm")
	local vHand = GetBonePosition(ent, BONE .. "L_Hand")
	if not vShoulder or not vElbow or not vHand then return end

	return {
		height = vShoulder.z,
		width = math.abs(vShoulder.y),
		reach = (vShoulder:Distance(vElbow) + vElbow:Distance(vHand)) * ARM_STRETCH
	}
end

local function HoldClaws(tModel)
	local ent = tModel.ent
	local vForward, vRight, vUp = ent:GetForward(), ent:GetRight(), ent:GetUp()
	local tIK = Aeris.Healer.IK

	for _, sSide in ipairs(SIDES) do
		tIK:Reach(ent, sSide, tModel.claws[sSide], 1, sSide == "R" and vRight or -vRight)
		tIK:OrientHand(ent, sSide, vUp, vForward)
		tIK:Curl(ent, sSide, FINGER_CURL)
	end
end

local function AddCarrier(tModel, bUp)
	local tArms = MeasureArms(tModel.ent)
	local entCarrier = tArms and ClientsideModel(CFG.Carrier, RENDERGROUP_OTHER)
	if not IsValid(entCarrier) then return end

	entCarrier:SetNoDraw(true)
	entCarrier:SetModelScale(CARRY_SCALE)
	entCarrier:ResetSequence(entCarrier:LookupSequence(CARRY_SEQUENCE))

	tModel.carrier = entCarrier
	tModel.arms = tArms
	tModel.claws = {}
	tModel.pose = bUp and CFG.Poses.carryUp or CFG.Poses.carryDown
	tModel.center = CARRY_CENTER
	tModel.radius = CARRY_RADIUS
	tModel.ent:AddCallback("BuildBonePositions", function()
		if tModel.claws.L then HoldClaws(tModel) end
	end)
end

function Aeris.Travel.Model:Create(ply, bUp)
	local ent = ClientsideModel(ply:GetModel(), RENDERGROUP_OTHER)
	if not IsValid(ent) then return end

	ent:SetNoDraw(true)
	CopyAppearance(ply, ent)
	ent:ResetSequence(FindSequence(ent))
	ent:SetPlaybackRate(1)

	local colPlayer = ply:GetColor()
	local tModel = {
		ent = ent,
		pose = CFG.Poses[bUp and "up" or "down"],
		dir = bUp and 1 or -1,
		center = TRAINER_CENTER,
		radius = TRAINER_RADIUS,
		red = colPlayer.r / 255,
		green = colPlayer.g / 255,
		blue = colPlayer.b / 255,
		position = Vector(),
		angle = Angle(),
		camera = Vector(),
		lastFrame = RealTime()
	}

	if ply:GetCharacterType() == "trainer" then
		tModel.draft = ply:GetTrainerDraft()
		AddCarrier(tModel, bUp)
	else
		local vMins, vMaxs = GetSkeletonBounds(ent)
		tModel.center = (vMins + vMaxs) * 0.5
		tModel.radius = math.max((vMaxs - vMins):Length() * 0.5, 1)
	end

	return tModel
end

local function Advance(ent, flDelta)
	ent:FrameAdvance(flDelta)

	if ent:GetCycle() >= 1 then
		ent:SetCycle(ent:GetCycle() % 1)
	end
end

local function Animate(tModel)
	local flNow = RealTime()
	local flDelta = flNow - tModel.lastFrame
	tModel.lastFrame = flNow

	Advance(tModel.ent, flDelta)
	if tModel.carrier then Advance(tModel.carrier, flDelta) end
end

local function PlaceCarried(tModel, flTime, vPos)
	local entCarrier = tModel.carrier
	local flGrab = math.Clamp((flTime - GRAB_START) / (GRAB_END - GRAB_START), 0, 1)
	local flHeld = math.max(flTime - GRAB_END, 0)
	vPos.z = vPos.z - math.sin(flHeld * JOLT_SPEED) * math.exp(-flHeld * JOLT_DAMPING) * JOLT_HEIGHT

	entCarrier:SetPos(vector_origin)
	entCarrier:SetAngles(tModel.angle)
	entCarrier:SetupBones()

	local vLeft = GetBonePosition(entCarrier, CLAWS.L)
	local vRight = GetBonePosition(entCarrier, CLAWS.R)
	local vCarrier = vPos - (vLeft + vRight) * 0.5
	local vWrist = vCarrier - vector_up * WRIST_DROP
	tModel.claws.L = vLeft + vWrist
	tModel.claws.R = vRight + vWrist

	local tArms = tModel.arms
	local flSpread = vLeft:Distance(vRight) * 0.5 - tArms.width
	local flHang = tArms.height + math.sqrt(math.max(tArms.reach ^ 2 - flSpread ^ 2, 0))
	local angHang = Angle(
		math.sin(flTime * FLOAT_SPEED) * SWING_ANGLE,
		tModel.angle.y,
		-tModel.angle.r * 0.5
	)
	tModel.ent:SetAngles(angHang)
	tModel.ent:SetPos(vPos - vector_up * WRIST_DROP - angHang:Up() * flHang)

	local vOffset = GRAB_OFFSET * (1 - math.ease.OutCubic(flGrab))
	vOffset:Rotate(Angle(0, tModel.angle.y, 0))
	entCarrier:SetPos(vCarrier + vOffset)
end

local function Place(tModel, flTime, flExit, flDistance, flTan)
	local tPose = tModel.pose
	local flSway = math.sin(flTime * tPose.swaySpeed)
	local flYawSway = math.cos(flTime * tPose.swaySpeed * 0.7)
	local flSpin = math.ease.InOutCubic(math.Clamp((flTime - SPIN_START) / (SPIN_END - SPIN_START), 0, 1))
	local flEntry = 1 - math.ease.OutBack(math.min(flTime / ENTRY_TIME, 1))
	local flDepth = flDistance * (flExit ^ 3 * EXIT_DEPTH - flEntry * ENTRY_DEPTH)
	local flFloat = math.sin(flTime * FLOAT_SPEED) * tModel.radius * FLOAT_RATIO

	tModel.angle:SetUnpacked(
		tPose.pitch,
		tPose.yaw + flYawSway * tPose.yawSway + flSpin * tPose.spin,
		tPose.roll + flSway * tPose.rollSway
	)

	local vPos = tModel.position
	vPos:Set(tModel.center)
	vPos:Rotate(tModel.angle)
	vPos:Mul(-1)
	vPos.x = vPos.x - flDepth
	vPos.z = vPos.z + flFloat
		+ tModel.dir * (flExit * HORIZON - flEntry) * (flDistance + flDepth) * flTan

	if tModel.carrier then
		PlaceCarried(tModel, flTime, vPos)
		return
	end

	tModel.ent:SetPos(vPos)
	tModel.ent:SetAngles(tModel.angle)
end

local function DrawEntity(tModel)
	if not tModel.draft then
		tModel.ent:DrawModel()
		return
	end

	local tBodyParts = Aeris.CharacterCreator.BodyParts
	tBodyParts:ApplyDraft(tModel.ent, tModel.draft)
	tBodyParts:DrawPreviewAssembly(tModel.ent)
end

function Aeris.Travel.Model:Draw(tModel, vPanel, flTime, flExit, w, h)
	if not tModel then return end

	local flTan = math.tan(math.rad(FOV * 0.5)) * h / w
	local flDistance = tModel.radius / (SCREEN_FILL * flTan)
	local x, y = vPanel:LocalToScreen(0, 0)

	Animate(tModel)
	Place(tModel, flTime, flExit, flDistance, flTan)
	tModel.camera.x = flDistance

	local flNear = math.max(1, flDistance * 0.1)
	local flFar = flDistance * (EXIT_DEPTH + 2)

	cam.Start3D(tModel.camera, CAMERA_ANGLE, FOV, x, y, w, h, flNear, flFar)
		render.ClearDepth()
		render.SuppressEngineLighting(true)
		render.SetLightingOrigin(vector_origin)
		render.ResetModelLighting(0.7, 0.74, 0.84)
		render.SetModelLighting(BOX_TOP, 1.1, 1.08, 1.02)
		render.SetModelLighting(BOX_FRONT, 0.85, 0.85, 0.85)
		render.SetColorModulation(tModel.red, tModel.green, tModel.blue)

		DrawEntity(tModel)

		render.SetColorModulation(1, 1, 1)
		if tModel.carrier then tModel.carrier:DrawModel() end
		render.SuppressEngineLighting(false)
	cam.End3D()
end

function Aeris.Travel.Model:Remove(tModel)
	if tModel.draft then
		Aeris.CharacterCreator.BodyParts:Clear(tModel.ent)
	end

	if tModel.carrier then tModel.carrier:Remove() end
	tModel.ent:Remove()
end

