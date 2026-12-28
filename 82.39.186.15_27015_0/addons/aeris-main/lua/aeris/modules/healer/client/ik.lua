-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/healer/client/ik.lua
Aeris.Healer.IK = Aeris.Healer.IK or {}

local IK = Aeris.Healer.IK

local MIN_ANGLE = 0.01
local MIN_BEND = 0.5
local STRETCH_MARGIN = 0.05

local branches = {}

local function CollectBranch(eModel, iBone, tList)
	tList[#tList + 1] = iBone
	for _, iChild in ipairs(eModel:GetChildBones(iBone)) do
		CollectBranch(eModel, iChild, tList)
	end

	return tList
end

local function GetBranch(eModel, sBone)
	local sKey = eModel:GetModel() .. sBone
	if branches[sKey] then return branches[sKey] end

	local iBone = eModel:LookupBone(sBone)
	if not iBone then return end

	branches[sKey] = CollectBranch(eModel, iBone, {})

	return branches[sKey]
end

local function GetBonePos(eModel, sBone)
	local iBone = eModel:LookupBone(sBone)
	local mBone = iBone and eModel:GetBoneMatrix(iBone)

	return mBone and mBone:GetTranslation()
end

function IK:Rotate(eModel, sBone, vecAxis, flDegrees)
	if math.abs(flDegrees) < MIN_ANGLE then return end

	local tBranch = GetBranch(eModel, sBone)
	local vecOrigin = GetBonePos(eModel, sBone)
	if not tBranch or not vecOrigin then return end

	local angTurn = Angle()
	angTurn:RotateAroundAxis(vecAxis, flDegrees)
	local mTurn = Matrix()
	mTurn:SetAngles(angTurn)

	for _, iBone in ipairs(tBranch) do
		local mBone = eModel:GetBoneMatrix(iBone)
		if not mBone then continue end

		local vecOffset = mBone:GetTranslation() - vecOrigin
		vecOffset:Rotate(angTurn)
		mBone = mTurn * mBone
		mBone:SetTranslation(vecOrigin + vecOffset)
		eModel:SetBoneMatrix(iBone, mBone)
	end
end

local function Aim(eModel, sBone, vecFrom, vecTo)
	local vecA, vecB = vecFrom:GetNormalized(), vecTo:GetNormalized()
	local vecAxis = vecA:Cross(vecB)
	if vecAxis:LengthSqr() < 0.000001 then return end

	vecAxis:Normalize()
	IK:Rotate(eModel, sBone, vecAxis, math.deg(math.acos(math.Clamp(vecA:Dot(vecB), -1, 1))))
end

IK.Aim = Aim

function IK:Reach(eModel, sSide, vecTarget, flWeight, vecPole)
	if flWeight <= 0 then return end

	local sUpper = "ValveBiped.Bip01_" .. sSide .. "_UpperArm"
	local sFore = "ValveBiped.Bip01_" .. sSide .. "_Forearm"
	local sHand = "ValveBiped.Bip01_" .. sSide .. "_Hand"
	local vecShoulder = GetBonePos(eModel, sUpper)
	local vecElbow = GetBonePos(eModel, sFore)
	local vecHand = GetBonePos(eModel, sHand)
	if not vecShoulder or not vecElbow or not vecHand then return end

	local vecGoal = LerpVector(flWeight, vecHand, vecTarget)
	local flUpper, flFore = vecShoulder:Distance(vecElbow), vecElbow:Distance(vecHand)
	local vecDir = vecGoal - vecShoulder
	local flReach = math.Clamp(
		vecDir:Length(),
		math.abs(flUpper - flFore) + MIN_BEND,
		flUpper + flFore - STRETCH_MARGIN
	)
	vecDir:Normalize()

	local vecBend = vecPole - vecDir * vecPole:Dot(vecDir)
	vecBend:Normalize()

	local flAlong = (flUpper ^ 2 - flFore ^ 2 + flReach ^ 2) / (2 * flReach)
	local flOut = math.sqrt(math.max(flUpper ^ 2 - flAlong ^ 2, 0))
	local vecNewElbow = vecShoulder + vecDir * flAlong + vecBend * flOut

	Aim(eModel, sUpper, vecElbow - vecShoulder, vecNewElbow - vecShoulder)

	vecElbow = GetBonePos(eModel, sFore)
	Aim(eModel, sFore, GetBonePos(eModel, sHand) - vecElbow, vecShoulder + vecDir * flReach - vecElbow)
end

local function GetHandAxes(eModel, sSide)
	local sHand = "ValveBiped.Bip01_" .. sSide
	local vecWrist = GetBonePos(eModel, sHand .. "_Hand")
	local vecMiddle = GetBonePos(eModel, sHand .. "_Finger2")
	local vecIndex = GetBonePos(eModel, sHand .. "_Finger1")
	local vecPinky = GetBonePos(eModel, sHand .. "_Finger4")
	if not vecWrist or not vecMiddle or not vecIndex or not vecPinky then return end

	local vecFingers = (vecMiddle - vecWrist):GetNormalized()
	local vecPalm = vecFingers:Cross(vecPinky - vecIndex):GetNormalized()

	return vecFingers, sSide == "R" and vecPalm or -vecPalm
end

function IK:OrientHand(eModel, sSide, vecFingers, vecPalm)
	local vecCurrent = GetHandAxes(eModel, sSide)
	if not vecCurrent then return end

	local sHand = "ValveBiped.Bip01_" .. sSide .. "_Hand"
	Aim(eModel, sHand, vecCurrent, vecFingers)

	local vecAxis, vecFacing = GetHandAxes(eModel, sSide)
	local vecWanted = (vecPalm - vecAxis * vecPalm:Dot(vecAxis)):GetNormalized()
	local flAngle = math.deg(math.atan2(vecFacing:Cross(vecWanted):Dot(vecAxis), vecFacing:Dot(vecWanted)))
	self:Rotate(eModel, sHand, vecAxis, flAngle)
end

function IK:Curl(eModel, sSide, flDegrees)
	local vecFingers, vecPalm = GetHandAxes(eModel, sSide)
	if not vecFingers then return end

	local vecAxis = vecFingers:Cross(vecPalm)
	for iFinger = 1, 4 do
		local sFinger = "ValveBiped.Bip01_" .. sSide .. "_Finger" .. iFinger
		self:Rotate(eModel, sFinger, vecAxis, flDegrees * 0.6)
		self:Rotate(eModel, sFinger .. "1", vecAxis, flDegrees)
		self:Rotate(eModel, sFinger .. "2", vecAxis, flDegrees * 0.7)
	end
end

