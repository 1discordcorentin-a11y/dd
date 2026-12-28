-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/montures/client/cl_rider.lua
local tConfig = Aeris.Montures.Config

local UP = Vector(0, 0, 1)
local MIN_BEND = 0.5
local STRETCH_MARGIN = 0.05
local MIN_AXIS = 0.000001
local MIN_FINGERS = 0.05
local ELBOW_POLE = Vector(-0.4, 1, -0.6)
local KNEE_OUT = 0.35
local KNEE_UP = 0.4
local PALM_GAP = 0.8
local PALM_LENGTH = 2.5
local THIGH_PART = 0.62
local THIGH_GAP = 3.4
local FINGER_CURL = 14
local HEAD_LIFT = 0.6
local POSE_DELAY = 1 / 60
local FAR_POSE_DELAY = 1 / 15
local FAR_DISTANCE = 1200 ^ 2
local FIRST_BONE_FLAG = 8
local LAST_BONE_FLAG = 18

local BONE = "ValveBiped.Bip01_"
local UNIT = Vector(1, 1, 1)
local SIDES = {L = -1, R = 1}

local Pose = {}
Pose.__index = Pose

local bones = {}
local NO_CHILDREN = {}

local function GetModelBones(sModel)
	bones[sModel] = bones[sModel] or {ids = {}, parents = {}}

	return bones[sModel]
end

local function GetBoneFlags(ply, iBone)
	local iFlags = 0
	for iFlag = FIRST_BONE_FLAG, LAST_BONE_FLAG do
		if ply:BoneHasFlag(iBone, 2 ^ iFlag) then iFlags = iFlags + 2 ^ iFlag end
	end

	return iFlags
end

local function GetBoneGroups(ply)
	local tModel = GetModelBones(ply:GetModel())
	if tModel.groups then return tModel.groups end

	local tGroups, tByFlags = {}, {}
	for iBone = 0, ply:GetBoneCount() - 1 do
		local iFlags = GetBoneFlags(ply, iBone)
		if not tByFlags[iFlags] then
			tByFlags[iFlags] = {}
			tGroups[#tGroups + 1] = tByFlags[iFlags]
		end
		table.insert(tByFlags[iFlags], iBone)
	end
	tModel.groups = tGroups

	return tGroups
end

local function GetReadyMask(ply, tGroups)
	local iMask = 0
	for iGroup, tGroup in ipairs(tGroups) do
		if ply:GetBoneMatrix(tGroup[1]) then iMask = iMask + 2 ^ (iGroup - 1) end
	end

	return iMask
end

local function HasMask(iMask, iWanted)
	return bit.band(iMask, iWanted) == iWanted
end

local function CreatePose(ply)
	local sModel = ply:GetModel()

	return setmetatable({
		ply = ply,
		sKey = "Aeris.Montures:" .. sModel,
		tBones = GetModelBones(sModel),
		tSources = {},
		tMoves = {}
	}, Pose)
end

function Pose:GetModel()
	return self.sKey
end

function Pose:GetChildBones()
	return NO_CHILDREN
end

function Pose:LookupBone(sBone)
	local tIds = self.tBones.ids
	if tIds[sBone] == nil then tIds[sBone] = self.ply:LookupBone(sBone) or false end

	return tIds[sBone] or nil
end

function Pose:GetSource(iBone)
	local tSources = self.tSources
	if tSources[iBone] == nil then tSources[iBone] = self.ply:GetBoneMatrix(iBone) or false end

	return tSources[iBone]
end

function Pose:GetMove(iBone)
	local tMoves, tParents = self.tMoves, self.tBones.parents
	while iBone >= 0 do
		if tMoves[iBone] then return tMoves[iBone] end

		tParents[iBone] = tParents[iBone] or self.ply:GetBoneParent(iBone)
		iBone = tParents[iBone]
	end

	return self.mRoot
end

function Pose:GetBoneMatrix(iBone)
	local mSource = self:GetSource(iBone)
	if not mSource then return end

	local mMove = self:GetMove(iBone)

	return mMove and mMove * mSource or mSource
end

function Pose:SetBoneMatrix(iBone, mBone)
	local mInverse, mTarget = Matrix(self:GetSource(iBone)), Matrix(mBone)
	mInverse:SetScale(UNIT)
	mInverse:InvertTR()
	mTarget:SetScale(UNIT)
	self.tMoves[iBone] = mTarget * mInverse
end

function Pose:GetResult()
	local tResult = {}
	for iBone = 0, self.ply:GetBoneCount() - 1 do
		tResult[iBone] = self:GetBoneMatrix(iBone)
	end

	return tResult
end

local function GetBonePos(pose, sBone)
	local iBone = pose:LookupBone(BONE .. sBone)
	local mBone = iBone and pose:GetBoneMatrix(iBone)

	return mBone and mBone:GetTranslation()
end

local function Aim(pose, sBone, vFrom, vTo)
	local vA, vB = vFrom:GetNormalized(), vTo:GetNormalized()
	local vAxis = vA:Cross(vB)
	if vAxis:LengthSqr() < MIN_AXIS then return end

	vAxis:Normalize()
	Aeris.Healer.IK:Rotate(pose, BONE .. sBone, vAxis, math.deg(math.acos(math.Clamp(vA:Dot(vB), -1, 1))))
end

local function SolveLimb(pose, sUpper, sLower, sEnd, vTarget, vPole)
	local vRoot, vMiddle, vEnd = GetBonePos(pose, sUpper), GetBonePos(pose, sLower), GetBonePos(pose, sEnd)
	if not vRoot or not vMiddle or not vEnd then return end

	local flUpper, flLower = vRoot:Distance(vMiddle), vMiddle:Distance(vEnd)
	local vDirection = vTarget - vRoot
	local flReach = math.Clamp(
		vDirection:Length(),
		math.abs(flUpper - flLower) + MIN_BEND,
		flUpper + flLower - STRETCH_MARGIN
	)
	vDirection:Normalize()

	local vBend = vPole - vDirection * vPole:Dot(vDirection)
	vBend:Normalize()

	local flAlong = (flUpper ^ 2 - flLower ^ 2 + flReach ^ 2) / (2 * flReach)
	local flOut = math.sqrt(math.max(flUpper ^ 2 - flAlong ^ 2, 0))
	local vNewMiddle = vRoot + vDirection * flAlong + vBend * flOut
	Aim(pose, sUpper, vMiddle - vRoot, vNewMiddle - vRoot)

	vMiddle = GetBonePos(pose, sLower)
	Aim(pose, sLower, GetBonePos(pose, sEnd) - vMiddle, vRoot + vDirection * flReach - vMiddle)
end

local function GetSeatFrame(eMount, tMount)
	local vSeat, angBone = Aeris.Montures:GetSeat(eMount, tMount)
	if not vSeat then return end

	local vBoneUp = LocalToWorld(tMount.up, angle_zero, vector_origin, angBone)
	local vUp = LerpVector(tMount.tilt or tConfig.TiltFollow, UP, vBoneUp)
	vUp:Normalize()

	local vForward = LocalToWorld(tMount.forward, angle_zero, vector_origin, angBone)
	vForward = vForward - vUp * vForward:Dot(vUp)
	vForward:Normalize()

	return vSeat, vForward, vUp
end

local function GetBodyInverse(pose)
	local iPelvis = pose:LookupBone(BONE .. "Pelvis")
	local mPelvis = iPelvis and pose:GetBoneMatrix(iPelvis)
	if not mPelvis then return end

	local vRight = -mPelvis:GetForward()
	vRight.z = 0

	local mBody = Matrix()
	mBody:SetTranslation(mPelvis:GetTranslation())
	mBody:SetAngles(UP:Cross(vRight):AngleEx(UP))
	mBody:InvertTR()

	return mBody
end

local function MoveBody(pose, mOld, vPelvis, vForward, vUp)
	local mMove = Matrix()
	mMove:SetTranslation(vPelvis)
	mMove:SetAngles(vForward:AngleEx(vUp))
	mMove:Mul(mOld)
	pose.mRoot = mMove
end

local function GetStandingFoot(pose, mBody, sSide)
	local vFoot = GetBonePos(pose, sSide .. "_Foot")
	if not vFoot then return vector_origin end

	vFoot = mBody * vFoot

	return Vector(vFoot.x, -vFoot.y, vFoot.z)
end

local function GetPose(pose, eMount, tMount, mBody, vSeat, vForward, vRight, vUp)
	local flClimb = Aeris.Montures:GetClimb(pose.ply, tMount)
	if not flClimb then return Aeris.Montures:GetRidePose(eMount, tMount) end

	local vPelvis = GetBonePos(pose, "Pelvis")
	local vFlatRight = Vector(vRight.x, vRight.y, 0)
	vFlatRight:Normalize()

	local vOrigin = eMount:GetPos() + UP:Cross(vFlatRight) * (tMount.offset or 0)
	local vStand = vOrigin - vFlatRight * Aeris.Montures:GetSide(tMount) - vSeat
	vStand.z = eMount:GetPos().z + vPelvis.z - pose.ply:GetPos().z - vSeat.z

	return Aeris.Montures:GetClimbPose(
		tMount,
		flClimb,
		Vector(vStand:Dot(vForward), vStand:Dot(vRight), vStand:Dot(vUp)),
		{L = GetStandingFoot(pose, mBody, "L"), R = GetStandingFoot(pose, mBody, "R")}
	), flClimb
end

local function GetGrip(pose, eMount, tMount, sSide, vForward, vUp)
	local mBone = eMount.AerisMountGrip
	if mBone then
		local angBone = mBone:GetAngles()
		local vGrip = tMount["grip" .. sSide] * eMount:GetModelScale()
		local vPoint = LocalToWorld(vGrip, angle_zero, mBone:GetTranslation(), angBone)

		return vPoint, LocalToWorld(tMount["palm" .. sSide], angle_zero, vector_origin, angBone), PALM_GAP
	end

	local vHip, vKnee = GetBonePos(pose, sSide .. "_Thigh"), GetBonePos(pose, sSide .. "_Calf")
	if not vHip or not vKnee then return end

	return LerpVector(THIGH_PART, vHip, vKnee), vUp, THIGH_GAP
end

local function PlaceHand(pose, eMount, tMount, sSide, iSide, flWeight, vForward, vRight, vUp)
	local vPoint, vNormal, flGap = GetGrip(pose, eMount, tMount, sSide, vForward, vUp)
	local vHand = GetBonePos(pose, sSide .. "_Hand")
	if not vPoint or not vHand then return end

	local vFingers = vForward - vNormal * vForward:Dot(vNormal)
	if vFingers:LengthSqr() < MIN_FINGERS then
		vFingers = vUp - vNormal * vUp:Dot(vNormal)
	end
	vFingers:Normalize()

	SolveLimb(
		pose,
		sSide .. "_UpperArm",
		sSide .. "_Forearm",
		sSide .. "_Hand",
		LerpVector(flWeight, vHand, vPoint + vNormal * flGap - vFingers * PALM_LENGTH),
		vForward * ELBOW_POLE.x + vRight * (ELBOW_POLE.y * iSide) + vUp * ELBOW_POLE.z
	)
	if flWeight < 1 then return end

	Aeris.Healer.IK:OrientHand(pose, sSide, vFingers, -vNormal)
	Aeris.Healer.IK:Curl(pose, sSide, FINGER_CURL)
end

local function ComputePose(ply, eMount, tMount, vSeat, vForward, vUp)
	local pose = CreatePose(ply)
	local mBody = GetBodyInverse(pose)
	if not mBody then return end

	local vRight = vForward:Cross(vUp)
	local tPose, flClimb = GetPose(pose, eMount, tMount, mBody, vSeat, vForward, vRight, vUp)

	local function ToWorld(vLocal, iSide)
		return vForward * vLocal.x + vRight * vLocal.y * iSide + vUp * vLocal.z
	end

	local flYaw = math.rad(tPose.yaw)
	local vBodyUp = LerpVector(flClimb or 1, UP, vUp)
	vBodyUp:Normalize()

	local vBodyForward = vForward * math.cos(flYaw) + vRight * math.sin(flYaw)
	local vBodyRight = vBodyForward:Cross(vBodyUp)
	MoveBody(pose, mBody, vSeat + ToWorld(tPose.pelvis, 1), vBodyForward, vBodyUp)

	local vLeanAxis = vBodyUp:Cross(vBodyForward)
	Aeris.Healer.IK:Rotate(pose, BONE .. "Spine", vLeanAxis, tPose.lean)
	Aeris.Healer.IK:Rotate(pose, BONE .. "Neck1", vLeanAxis, -tPose.lean * HEAD_LIFT)

	for sSide, iSide in pairs(SIDES) do
		local vHip = GetBonePos(pose, sSide .. "_Thigh")
		local vKnee = vSeat + ToWorld(tMount.knee, iSide)
		local vClimbPole = vBodyForward + vBodyRight * (KNEE_OUT * iSide) + vBodyUp * KNEE_UP
		SolveLimb(
			pose,
			sSide .. "_Thigh",
			sSide .. "_Calf",
			sSide .. "_Foot",
			vSeat + ToWorld(tPose.feet[sSide], 1),
			vHip and LerpVector(tPose.settle, vClimbPole, (vKnee - vHip):GetNormalized())
		)
		PlaceHand(pose, eMount, tMount, sSide, iSide, tPose.grip, vForward, vRight, vUp)
	end

	return pose:GetResult()
end

local function GetPoseDelay(ply)
	return ply:GetPos():DistToSqr(EyePos()) > FAR_DISTANCE and FAR_POSE_DELAY or POSE_DELAY
end

local function GetBones(ply, iMask)
	local tMount = Aeris.Montures:GetMount(ply)
	local eMount = tMount and Aeris.Montures:GetModel(ply)
	if not eMount then return end

	local vSeat, vForward, vUp = GetSeatFrame(eMount, tMount)
	if not vSeat then return end

	local mSeat = Matrix()
	mSeat:SetTranslation(vSeat)
	mSeat:SetAngles(vForward:AngleEx(vUp))

	local tPose = ply.AerisMountPose
	local bClimbing = Aeris.Montures:IsClimbing(ply)
	local bReusable = tPose and tPose.tMount == tMount and bClimbing == false and RealTime() < tPose.flNext
	if bReusable and HasMask(tPose.iMask, iMask) then
		local mMove = mSeat * tPose.mInverse
		local tMoved = {}
		for iBone, mBone in pairs(tPose.tBones) do
			tMoved[iBone] = mMove * mBone
		end

		return tMoved, tPose.iMask
	end

	local tBones = ComputePose(ply, eMount, tMount, vSeat, vForward, vUp)
	if not tBones then return end

	mSeat:InvertTR()
	ply.AerisMountPose = {
		tMount = tMount,
		tBones = tBones,
		iMask = iMask,
		mInverse = mSeat,
		flNext = bClimbing and 0 or RealTime() + GetPoseDelay(ply)
	}

	return tBones, iMask
end

local function PoseRider(ply)
	local tGroups = GetBoneGroups(ply)
	local iMask = GetReadyMask(ply, tGroups)
	local iFrame = FrameNumber()
	if ply.AerisMountBonesFrame ~= iFrame or HasMask(ply.AerisMountBonesMask or 0, iMask) == false then
		ply.AerisMountBonesFrame = iFrame
		ply.AerisMountBones, ply.AerisMountBonesMask = GetBones(ply, iMask)
	end

	local tBones = ply.AerisMountBones
	if not tBones then return end

	for iGroup, tGroup in ipairs(tGroups) do
		if HasMask(iMask, 2 ^ (iGroup - 1)) then
			for _, iBone in ipairs(tGroup) do
				if tBones[iBone] then ply:SetBoneMatrix(iBone, tBones[iBone]) end
			end
		end
	end
end

hook.Add("PrePlayerDraw", "Aeris.Montures:Rider", function(ply)
	local sModel = Aeris.Montures:GetMount(ply) and ply:GetModel()
	if ply.AerisMountCallbackModel == sModel then return end

	if ply.AerisMountCallback then
		ply:RemoveCallback("BuildBonePositions", ply.AerisMountCallback)
		ply.AerisMountCallback = nil
	end

	ply.AerisMountCallbackModel = sModel
	ply.AerisMountBonesFrame = nil
	ply.AerisMountPose = nil
	if sModel then
		ply.AerisMountCallback = ply:AddCallback("BuildBonePositions", PoseRider)
	end
end)

