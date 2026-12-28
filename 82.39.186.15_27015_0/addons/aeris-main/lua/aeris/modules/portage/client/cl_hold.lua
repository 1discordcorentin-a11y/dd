-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/portage/client/cl_hold.lua
local CFG = Aeris.Portage.Config

local BONE = "ValveBiped.Bip01_"
local UP = Vector(0, 0, 1)
local SIDES = {L = -1, R = 1}
local CHEST_GAP = 3
local BODY_DEPTH = 0.65
local CENTER_DROP = 4
local MAX_TOP = 10
local HAND_HEIGHT = 0.3
local MIN_RADIUS, MAX_RADIUS = 5, 20
local BROKEN_BOTTOM = -100
local HAND_SIDE = 0.75
local PALM_LENGTH = 3
local FINGER_CURL = 14
local PICKUP_FORWARD = 30
local WIGGLE_RATE, WIGGLE_ROLL, WIGGLE_YAW = 26, 11, 9
local WIGGLE_FADE = 0.45

local function getBone(ply, sBone)
	local iBone = ply:LookupBone(BONE .. sBone)

	return iBone and ply:GetBoneMatrix(iBone)
end

local function getSize(pPokemon)
	local vMins, vMaxs = pPokemon:GetModelBounds()
	if vMins.z < BROKEN_BOTTOM then return MIN_RADIUS * 2, 0, CFG.HoldHeight end

	local flScale = pPokemon:GetModelScale()
	local flRadius = math.min(-vMins.x, vMaxs.x, -vMins.y, vMaxs.y) * flScale

	return math.Clamp(flRadius, MIN_RADIUS, MAX_RADIUS), vMins.z * flScale, (vMaxs.z - vMins.z) * flScale
end

local function getTakeProgress(pPokemon)
	local flDone = (CurTime() - pPokemon:GetNWFloat(Aeris.Portage.NW_START)) / CFG.TakeTime

	return math.ease.InOutSine(math.Clamp(flDone, 0, 1))
end

local function getBody(pPokemon)
	local flRadius, flBottom, flHeight = getSize(pPokemon)
	local flFit = Lerp(getTakeProgress(pPokemon), 1, math.min(CFG.HoldHeight / flHeight, 1))

	return flRadius * flFit, flBottom * flFit, flHeight * flFit, flFit
end

local function getHold(pTrainer, pPokemon)
	local mChest = getBone(pTrainer, "Spine4")
	if not mChest then return end

	local vForward = Angle(0, pTrainer:GetRenderAngles().y, 0):Forward()
	local flRadius, flBottom, flHeight, flFit = getBody(pPokemon)
	local vChest = mChest:GetTranslation()
	local vOrigin = vChest + vForward * (CHEST_GAP + flRadius * BODY_DEPTH)
	vOrigin.z = vChest.z + math.min(-CENTER_DROP - flHeight / 2, MAX_TOP - flHeight) - flBottom

	local vGround = pTrainer:GetPos() + vForward * PICKUP_FORWARD
	vOrigin = LerpVector(getTakeProgress(pPokemon), vGround, vOrigin)

	return vOrigin, vForward, flRadius, flBottom, flHeight, flFit
end

local function getWiggle(pPokemon)
	local flSince = CurTime() - pPokemon:GetNWFloat(Aeris.Portage.NW_PRESSED)
	local flForce = 1 - math.Clamp(flSince / WIGGLE_FADE, 0, 1)
	local flPhase = CurTime() * WIGGLE_RATE

	return math.sin(flPhase) * WIGGLE_ROLL * flForce, math.sin(flPhase * 0.7) * WIGGLE_YAW * flForce
end

local function placePokemon(pPokemon)
	local pTrainer = Aeris.Portage:GetTrainer(pPokemon)
	if not pTrainer or pTrainer:IsDormant() then return end

	pTrainer:SetupBones()
	local vOrigin, vForward, _, _, _, flFit = getHold(pTrainer, pPokemon)
	if not vOrigin then return end

	local flRoll, flYaw = getWiggle(pPokemon)
	local mMove = Matrix()
	mMove:SetTranslation(vOrigin)
	mMove:SetAngles(Angle(0, vForward:Angle().y + flYaw, flRoll))
	mMove:Scale(Vector(flFit, flFit, flFit))

	local mBase = Matrix()
	mBase:SetTranslation(pPokemon:GetPos())
	mBase:SetAngles(pPokemon:GetRenderAngles())
	mBase:InvertTR()
	mMove:Mul(mBase)

	for iBone = 0, pPokemon:GetBoneCount() - 1 do
		local mBone = pPokemon:GetBoneMatrix(iBone)
		if mBone then pPokemon:SetBoneMatrix(iBone, mMove * mBone) end
	end
end

local function poseArms(pTrainer)
	local pPokemon = Aeris.Portage:GetPokemon(pTrainer)
	if not pPokemon then return end

	local vOrigin, vForward, flRadius, flBottom, flHeight = getHold(pTrainer, pPokemon)
	if not vOrigin then return end

	local IK = Aeris.Healer.IK
	local vRight = vForward:Cross(UP)
	local vBelly = vOrigin + UP * (flBottom + flHeight * HAND_HEIGHT)
	local flWeight = getTakeProgress(pPokemon)
	for sSide, iSide in pairs(SIDES) do
		local vPalm = vRight * -iSide
		local vHand = vBelly - vPalm * (flRadius * HAND_SIDE) - vForward * PALM_LENGTH
		IK:Reach(pTrainer, sSide, vHand, flWeight, vRight * iSide * 0.7 - UP - vForward * 0.4)
		if flWeight == 1 then
			IK:OrientHand(pTrainer, sSide, (vForward + vPalm * 0.35):GetNormalized(), (vPalm + UP * 0.6):GetNormalized())
			IK:Curl(pTrainer, sSide, FINGER_CURL)
		end
	end
end

local function isSamePose(pTrainer, tPose)
	if not tPose or tPose.frame ~= FrameNumber() then return false end
	if tPose.yaw ~= pTrainer:GetRenderAngles().y or tPose.pos ~= pTrainer:GetPos() then return false end

	for _, iBone in ipairs(tPose.missing) do
		if pTrainer:GetBoneMatrix(iBone) then return false end
	end

	return true
end

local function savePose(pTrainer)
	local tPose = {
		frame = FrameNumber(),
		yaw = pTrainer:GetRenderAngles().y,
		pos = pTrainer:GetPos(),
		bones = {},
		missing = {}
	}
	for iBone = 0, pTrainer:GetBoneCount() - 1 do
		local mBone = pTrainer:GetBoneMatrix(iBone)
		if mBone then
			tPose.bones[iBone] = mBone
		else
			table.insert(tPose.missing, iBone)
		end
	end
	pTrainer.tAerisPortagePose = tPose
end

local function holdPokemon(pTrainer)
	local tPose = pTrainer.tAerisPortagePose
	if isSamePose(pTrainer, tPose) == false then
		poseArms(pTrainer)
		savePose(pTrainer)

		return
	end

	for iBone, mBone in pairs(tPose.bones) do
		if pTrainer:GetBoneMatrix(iBone) then pTrainer:SetBoneMatrix(iBone, mBone) end
	end
end

local function getPose(ply)
	if Aeris.Portage:GetPokemon(ply) then return holdPokemon end
	if Aeris.Portage:GetTrainer(ply) then return placePokemon end
end

hook.Add("PrePlayerDraw", "aeris/portage/hold", function(ply)
	local fnPose = getPose(ply)
	local sModel = fnPose and ply:GetModel()
	if ply.sAerisPortageModel == sModel then return end

	if ply.iAerisPortageCallback then
		ply:RemoveCallback("BuildBonePositions", ply.iAerisPortageCallback)
		ply.iAerisPortageCallback = nil
	end

	ply.sAerisPortageModel = sModel
	if fnPose then ply.iAerisPortageCallback = ply:AddCallback("BuildBonePositions", fnPose) end
end)

