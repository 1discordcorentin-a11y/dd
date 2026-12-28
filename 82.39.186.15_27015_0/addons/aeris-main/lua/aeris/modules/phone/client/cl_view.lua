-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/cl_view.lua
local Phone = Aeris.Phone
local CFG = Phone.Config
local POSE = Phone.POSE
local STATE = Phone.CALL_STATE

Phone.View = Phone.View or {}

local View = Phone.View

local HALF_TAN = math.tan(math.rad(27)) * 0.75
local DISPLAY_WIDTH, DISPLAY_HEIGHT = 3.13, 6.38
local DISPLAY_FRONT = 0.268
local NEAR, FAR = 0.5, 200
local VIEWMODEL_DEPTH = 0.1
local FOLLOW_SPEED = 13
local SPIN_TIME = 0.75
local SWAY_LIMIT = 0.9
local SWAY_SCALE = 0.05
local BODY_OFFSET = Vector(2, 0, -64)
local TRAINER_EYES = 53
local HEAD_BONE = "ValveBiped.Bip01_Head1"
local BODY_SEQUENCE = "idle_all_01"
local HIDDEN_SCALE = Vector(0.001, 0.001, 0.001)
local ELBOW_POLE = Vector(-0.2, -0.75, -1)

local STOWED = {pos = Vector(9, -4.6, -12), ang = Angle(35, 0, -14)}
local POSES = {
	[POSE.LOWERED] = {pos = Vector(14, -6.2, -8.6), ang = Angle(26, -16, -14)},
	[POSE.USE] = {pos = Vector(12.2, -3.1, 0.25), ang = Angle()},
	[POSE.PHOTO] = {pos = Vector(12.2, -0.6, 0.25), ang = Angle()},
	[POSE.SELFIE] = {pos = Vector(12.2, -0.6, 0.25), ang = Angle()},
}

View.vecPos = View.vecPos or Vector(STOWED.pos)
View.angOffset = View.angOffset or Angle(STOWED.ang)

local angLast = Angle()
local vecSway = Vector()

local function GetTarget()
	if Phone.bStowing or not Phone:IsHolding() then return STOWED end

	return POSES[Phone.iPose] or STOWED
end

local function UpdateSway(angEye, flBlend)
	local flTurn = math.AngleDifference(angEye.y, angLast.y)
	local flPitch = math.AngleDifference(angEye.p, angLast.p)
	angLast = Angle(angEye)

	local flTime = RealTime()
	local flWalk = math.min(LocalPlayer():GetVelocity():Length2D() / 200, 1)
	local vecGoal = Vector(
		0,
		math.Clamp(-flTurn * SWAY_SCALE * 4, -SWAY_LIMIT, SWAY_LIMIT) + math.sin(flTime * 7) * flWalk * 0.07,
		math.Clamp(flPitch * SWAY_SCALE * 4, -SWAY_LIMIT, SWAY_LIMIT) + math.sin(flTime * 14) * flWalk * 0.05
			+ math.sin(flTime * 1.7) * 0.02
	)
	vecSway = LerpVector(flBlend, vecSway, vecGoal)
end

function View:Update()
	if self.iFrame == FrameNumber() then return end

	self.iFrame = FrameNumber()
	local tTarget = GetTarget()
	local flBlend = 1 - math.exp(-RealFrameTime() * FOLLOW_SPEED)
	self.vecPos = LerpVector(flBlend, self.vecPos, tTarget.pos)
	self.angOffset = LerpAngle(flBlend, self.angOffset, tTarget.ang)
	UpdateSway(EyeAngles(), flBlend * 0.6)
end

function View:GetLocalPose()
	local flSpin = math.Clamp((RealTime() - (self.flSpinStart or 0)) / SPIN_TIME, 0, 1)
	local angPhone = Angle(0, 180, 0)
	angPhone:RotateAroundAxis(Vector(0, 1, 0), self.angOffset.p)
	angPhone:RotateAroundAxis(Vector(1, 0, 0), self.angOffset.r)
	angPhone:RotateAroundAxis(angPhone:Up(), self.angOffset.y + math.ease.InOutCubic(flSpin) * 360)

	return self.vecPos + vecSway, angPhone
end

function View:Spin()
	self.flSpinStart = RealTime()
end

function View:ToScreen(iMouseX, iMouseY)
	local flHalf = ScrH() / 2
	local vecRay = Vector(1, -(iMouseX - ScrW() / 2) / flHalf * HALF_TAN, (flHalf - iMouseY) / flHalf * HALF_TAN)
	local vecPos, angPhone = self:GetLocalPose()
	local vecNormal = angPhone:Forward()
	local flFacing = vecRay:Dot(vecNormal)
	if flFacing > -0.1 then return -1, -1 end

	local vecCenter = vecPos + vecNormal * DISPLAY_FRONT
	local vecHit = vecRay * (vecCenter:Dot(vecNormal) / flFacing) - vecCenter
	local flX = -vecHit:Dot(angPhone:Right()) / DISPLAY_WIDTH + 0.5
	local flY = 0.5 - vecHit:Dot(angPhone:Up()) / DISPLAY_HEIGHT

	return flX * Phone.Screen.W, flY * Phone.Screen.H
end

local function PoseBody(ent)
	local iHead = ent:LookupBone(HEAD_BONE)
	local mHead = iHead and ent:GetBoneMatrix(iHead)
	if mHead then
		mHead:Scale(HIDDEN_SCALE)
		ent:SetBoneMatrix(iHead, mHead)
		for _, iChild in ipairs(ent:GetChildBones(iHead)) do
			local mChild = ent:GetBoneMatrix(iChild)
			if mChild then
				mChild:SetTranslation(mHead:GetTranslation())
				mChild:Scale(HIDDEN_SCALE)
				ent:SetBoneMatrix(iChild, mChild)
			end
		end
	end

	if not View.vecWorld then return end

	local vecPole = Vector(ELBOW_POLE)
	vecPole:Rotate(View.angWorldEye)
	Phone.Grip:Hold(ent, View.vecWorld, View.angWorld, 1, vecPole)
	Phone.Grip:Close(ent)
end

function View:GetBody()
	local ply = LocalPlayer()
	local sModel = ply:GetModel()
	if IsValid(self.eBody) and self.eBody:GetModel() ~= sModel then self:RemoveBody() end

	if not IsValid(self.eBody) then
		self.eBody = ClientsideModel(sModel, RENDERGROUP_OTHER)
		self.eBody:SetNoDraw(true)
		self.eBody:SetIK(false)
		self.eBody.ZaIsHeadless = true
		self.eBody:ResetSequence(BODY_SEQUENCE)
		self.eBody:AddCallback("BuildBonePositions", PoseBody)
	end

	return self.eBody
end

function View:RemoveBody()
	if not IsValid(self.eBody) then return end

	Aeris.CharacterCreator.BodyParts:Clear(self.eBody)
	self.eBody:Remove()
	self.eBody, self.tDraft = nil, nil
end

local tBodyOwner = {AerisTrainerHooked = true}

function tBodyOwner:IsValid()
	local ply = LocalPlayer()

	return IsValid(self.AerisBodyPartsEntity) and ply:GetCharacterType() == "trainer" and ply:GetTrainerDraft() ~= nil
end

local function ApplyDraft(eBody, tDraft)
	local tParts = Aeris.CharacterCreator.BodyParts
	tBodyOwner.AerisBodyPartsEntity = eBody
	tParts.tPlayerModelPanels[tBodyOwner] = true
	tParts:ApplyDraft(eBody, tDraft)
	for _, ePart in pairs(tParts:GetState(eBody).parts) do
		ePart:SetNoDraw(true)
	end
end

local function DrawBody()
	local ply = LocalPlayer()
	if not Phone.Grip:HasHand(ply) then return end

	local eBody = View:GetBody()
	local vecOffset = Vector(BODY_OFFSET)
	if ply:GetTrainerDraft() and not ply:HasCustomTrainerModel() then vecOffset.z = -TRAINER_EYES * ply:GetModelScale() end
	eBody:SetModelScale(ply:GetModelScale())
	eBody:SetPos(LocalToWorld(vecOffset, angle_zero, View.vecWorldEye, View.angWorldEye))
	eBody:SetAngles(View.angWorldEye)
	View.tDraft = ply:GetTrainerDraft() or View.tDraft
	if View.tDraft and not ply:HasCustomTrainerModel() then ApplyDraft(eBody, View.tDraft) end

	Aeris.CharacterCreator.BodyParts:DrawPreviewAssembly(eBody)
end

function View:Draw(eWeapon)
	self:Update()

	local vecEye, angEye = EyePos(), EyeAngles()
	local vecLocal, angLocal = self:GetLocalPose()
	local vecPos, angPhone = LocalToWorld(vecLocal, angLocal, vecEye, angEye)
	self.vecWorldEye, self.angWorldEye = vecEye, angEye

	local flSpin = math.Clamp((RealTime() - (self.flSpinStart or 0)) / SPIN_TIME, 0, 1)
	local _, angHand = LocalToWorld(vecLocal, angLocal, vecEye, angEye)
	angHand:RotateAroundAxis(angHand:Up(), -math.ease.InOutCubic(flSpin) * 360)
	self.vecWorld, self.angWorld = vecPos, angHand

	local flFOV = math.deg(math.atan(HALF_TAN * ScrW() / ScrH())) * 2
	cam.Start3D(vecEye, angEye, flFOV, 0, 0, ScrW(), ScrH(), NEAR, FAR)
	render.DepthRange(0, VIEWMODEL_DEPTH)

	if not IsValid(self.ePhone) then self.ePhone = Phone:CreateModel() end

	DrawBody()
	Phone:DrawPhone(self.ePhone, vecPos, angPhone, eWeapon:GetCase(), Phone.Call.state == STATE.INCOMING, true)

	cam.End3D()
	render.DepthRange(0, VIEWMODEL_DEPTH)
end

hook.Add("Aeris:Phone:HoldChanged", "aeris/phone/reset-view", function(bHolding)
	if bHolding then
		View.vecPos, View.angOffset = Vector(STOWED.pos), Angle(STOWED.ang)
		angLast = EyeAngles()
		return
	end

	View:RemoveBody()
	if IsValid(View.ePhone) then View.ePhone:Remove() end
end)

local iPreviousMode

hook.Add("Aeris:Phone:PoseChanged", "aeris/phone/force-first-person", function(iPose)
	local tThirdPerson = Aeris.ThirdPerson
	if iPose ~= POSE.LOWERED then
		iPreviousMode = iPreviousMode or tThirdPerson.Mode
		tThirdPerson.Mode = 5
	elseif iPreviousMode then
		tThirdPerson.Mode = iPreviousMode
		iPreviousMode = nil
	end
end)

