-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/cl_grip.lua
local Phone = Aeris.Phone
local CFG = Phone.Config

Phone.Grip = Phone.Grip or {}

local Grip = Phone.Grip

local HAND = "ValveBiped.Bip01_R_"
local HOLD = CFG.Hold
local BENDS = {
	thumb = {Vector(0.1, 2.3, 0), Vector(0.75, 2.1, 0), Vector(0.75, 1.5, 0)},
	finger = {Vector(-0.75, -2.05, 0), Vector(0.05, -2.35, 0), Vector(0.65, -1.95, 0)},
}
local THUMB_RISE = {0.9, 1.7, 2.6}
local FINGER_RISE = {0.5, 0.8, 1}
local JOINTS = {"", "1", "2"}
local SLANT_COS, SLANT_SIN = math.cos(math.rad(HOLD.Slant)), math.sin(math.rad(HOLD.Slant))
local BLINK_CLOSED = 0.12
local BLINK_HALF = 0.05
local EYES_SUFFIX = {open = "", half = "_half", closed = "_closed"}

local function GetBonePos(ent, sBone)
	local iBone = ent:LookupBone(sBone)
	local mBone = iBone and ent:GetBoneMatrix(iBone)

	return mBone and mBone:GetTranslation()
end

Grip.GetBonePos = GetBonePos

function Grip:HasHand(ent)
	return ent:LookupBone(HAND .. "Hand") ~= nil
end

function Grip:Hold(ent, vecCenter, angPhone, flWeight, vecPole)
	if flWeight <= 0 then return end

	local vecScreen, vecUp = angPhone:Forward(), angPhone:Up()
	local vecRight = -angPhone:Right()
	local vecWrist = vecCenter - vecUp * HOLD.Down + vecRight * HOLD.Right - vecScreen * HOLD.Back
	local vecFingers = vecUp * SLANT_COS - vecRight * SLANT_SIN
	local tIK = Aeris.Healer.IK

	tIK:Reach(ent, "R", vecWrist, flWeight, vecPole)
	if flWeight < 1 then
		local vecNowFingers, vecNowPalm = self:GetHandAxes(ent)
		if not vecNowFingers then return end

		vecFingers = LerpVector(flWeight, vecNowFingers, vecFingers):GetNormalized()
		vecScreen = LerpVector(flWeight, vecNowPalm, vecScreen):GetNormalized()
	end

	tIK:OrientHand(ent, "R", vecFingers, vecScreen)
end

local function AimBone(ent, sBone, vecFrom, vecTo)
	local vecAxis = vecFrom:Cross(vecTo)
	if vecAxis:LengthSqr() < 0.000001 then return end

	vecAxis:Normalize()
	local flAngle = math.deg(math.acos(math.Clamp(vecFrom:Dot(vecTo), -1, 1)))
	Aeris.Healer.IK:Rotate(ent, sBone, vecAxis, flAngle)
end

local function WrapFinger(ent, iFinger, tBends, tRise, vecPhone, angPhone)
	local sFinger = HAND .. "Finger" .. iFinger
	local vecBase = GetBonePos(ent, sFinger)
	if not vecBase then return end

	local flHeight = (vecBase - vecPhone):Dot(angPhone:Up())
	local vecLast
	for i, sJoint in ipairs(JOINTS) do
		local vecJoint = GetBonePos(ent, sFinger .. sJoint)
		local vecNext = i < #JOINTS and GetBonePos(ent, sFinger .. JOINTS[i + 1])
		if not vecJoint then return end

		local vecGoal = Vector(tBends[i])
		vecGoal.z = flHeight + tRise[i]
		vecGoal = LocalToWorld(vecGoal, angle_zero, vecPhone, angPhone)

		local vecNow = vecNext and (vecNext - vecJoint):GetNormalized() or vecLast
		local vecWanted = (vecGoal - vecJoint):GetNormalized()
		AimBone(ent, sFinger .. sJoint, vecNow, vecWanted)
		vecLast = vecWanted
	end
end

local tFingerPoses = {}

local function SavePose(ent, mHand)
	local mInverse = mHand:GetInverse()
	local tPose = {}
	for iFinger = 0, 4 do
		for _, sJoint in ipairs(JOINTS) do
			local iBone = ent:LookupBone(HAND .. "Finger" .. iFinger .. sJoint)
			local mBone = iBone and ent:GetBoneMatrix(iBone)
			if mBone then tPose[iBone] = mInverse * mBone end
		end
	end

	return tPose
end

function Grip:Close(ent)
	local iHand = ent:LookupBone(HAND .. "Hand")
	local mHand = iHand and ent:GetBoneMatrix(iHand)
	if not mHand then return end

	local sModel = ent:GetModel()
	if tFingerPoses[sModel] then
		for iBone, mFinger in pairs(tFingerPoses[sModel]) do
			ent:SetBoneMatrix(iBone, mHand * mFinger)
		end

		return
	end

	local vecPhone, angPhone = self:GetPhonePose(ent)
	if not vecPhone then return end

	WrapFinger(ent, 0, BENDS.thumb, THUMB_RISE, vecPhone, angPhone)
	for iFinger = 1, 4 do
		WrapFinger(ent, iFinger, BENDS.finger, FINGER_RISE, vecPhone, angPhone)
	end
	tFingerPoses[sModel] = SavePose(ent, mHand)
end

function Grip:GetHandAxes(ent)
	local vecWrist, vecMiddle = GetBonePos(ent, HAND .. "Hand"), GetBonePos(ent, HAND .. "Finger2")
	local vecIndex, vecPinky = GetBonePos(ent, HAND .. "Finger1"), GetBonePos(ent, HAND .. "Finger4")
	if not vecWrist or not vecMiddle or not vecIndex or not vecPinky then return end

	local vecFingers = (vecMiddle - vecWrist):GetNormalized()

	return vecFingers, vecFingers:Cross(vecPinky - vecIndex):GetNormalized(), vecWrist
end

function Grip:GetPhonePose(ent)
	local vecFingers, vecPalm, vecWrist = self:GetHandAxes(ent)
	if not vecFingers then return end

	local vecSide = vecFingers:Cross(vecPalm)
	local vecUp = vecFingers * SLANT_COS + vecSide * SLANT_SIN
	local vecRight = vecSide * SLANT_COS - vecFingers * SLANT_SIN

	return vecWrist + vecUp * HOLD.Down - vecRight * HOLD.Right + vecPalm * HOLD.Back, vecPalm:AngleEx(vecUp)
end

local function FindMaterial(ent, sName)
	for i, sMaterial in ipairs(ent:GetMaterials()) do
		if sMaterial == sName then return i - 1 end
	end
end

function Phone:CreateModel()
	local ent = ClientsideModel(CFG.Model, RENDERGROUP_OTHER)
	ent:SetNoDraw(true)
	ent:DrawShadow(false)
	ent.iDisplay = FindMaterial(ent, CFG.DisplayMaterial)
	ent.iEyes = FindMaterial(ent, CFG.EyesMaterial)
	ent.flBlinkOffset = math.Rand(0, 4)

	return ent
end

local function GetEyes(ent)
	local flTime = (RealTime() + ent.flBlinkOffset) % 3.7
	if flTime < BLINK_CLOSED then return "closed" end
	if flTime < BLINK_CLOSED + BLINK_HALF or flTime > 3.7 - BLINK_HALF then return "half" end

	return "open"
end

function Phone:DrawPhone(ent, vecPos, angPhone, iCase, bRinging, bScreen)
	local sSequence = bRinging and "ring" or "idle"
	if ent.sSequence ~= sSequence then
		ent.sSequence = sSequence
		ent:ResetSequence(sSequence)
	end

	local sEyes = GetEyes(ent)
	if ent.sEyes ~= sEyes then
		ent.sEyes = sEyes
		ent:SetSubMaterial(ent.iEyes, CFG.EyesMaterial .. EYES_SUFFIX[sEyes])
	end

	local sScreen = bScreen and self.Screen:GetMaterialName() or ""
	if ent.sScreen ~= sScreen then
		ent.sScreen = sScreen
		ent:SetSubMaterial(ent.iDisplay, sScreen)
	end

	if bScreen then self.Screen:MatchExposure() end

	ent:SetSkin(iCase)
	ent:SetCycle(RealTime() / ent:SequenceDuration() % 1)
	ent:SetPos(vecPos)
	ent:SetAngles(angPhone)
	ent:InvalidateBoneCache()
	ent:SetupBones()
	ent:DrawModel()
end

