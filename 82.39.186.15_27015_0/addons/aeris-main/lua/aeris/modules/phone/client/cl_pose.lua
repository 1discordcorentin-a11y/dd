-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/cl_pose.lua
local Phone = Aeris.Phone
local POSE = Phone.POSE

local FOLLOW_SPEED = 9
local HEAD_BONE = "ValveBiped.Bip01_Head1"
local WEIGHT_GONE = 0.01
local EAR = "ear"
local MAX_PITCH = 50

local POSES = {
	[POSE.USE] = {pos = Vector(11, -2.2, -6.5), pitch = 0.25, look = 16},
	[POSE.PHOTO] = {pos = Vector(14.5, -1.5, 1), pitch = 1, look = 0},
	[POSE.SELFIE] = {pos = Vector(20, -6, 5), pitch = 1, look = 0},
	[EAR] = {pos = Vector(-0.4, -5.2, 1.2), pitch = 0, look = 0, ear = true},
}

local function GetPose(ply, eWeapon)
	if eWeapon:GetPose() == POSE.LOWERED and ply:GetNWBool("Aeris:Phone:InCall", false) then return EAR end

	return eWeapon:GetPose()
end

local function UpdateState(ply, eWeapon)
	local tState = ply.AerisPhoneHold
	if tState.frame == FrameNumber() then return tState end

	tState.frame = FrameNumber()
	local tPose = POSES[GetPose(ply, eWeapon)]
	local flBlend = 1 - math.exp(-RealFrameTime() * FOLLOW_SPEED)
	tState.weight = Lerp(flBlend, tState.weight, tPose and 1 or 0)
	if not tPose then return tState end

	if tState.weight < 0.1 then flBlend = 1 end

	tState.pos = LerpVector(flBlend, tState.pos, tPose.pos)
	tState.pitch = Lerp(flBlend, tState.pitch, tPose.pitch)
	tState.look = Lerp(flBlend, tState.look, tPose.look)
	tState.ear = Lerp(flBlend, tState.ear, tPose.ear and 1 or 0)

	return tState
end

local function GetPhoneAngle(tState, vecPhone, vecHead, angAim)
	local vecNormal = (vecHead + vector_up * 3 - vecPhone):GetNormalized()
	local vecUp = angAim:Up()
	if tState.ear > 0 then
		vecNormal = LerpVector(tState.ear, vecNormal, angAim:Right() * -1 + angAim:Forward() * -0.25)
		vecUp = LerpVector(tState.ear, vecUp, angAim:Up() - angAim:Forward() * 0.55)
	end

	return vecNormal:AngleEx(vecUp)
end

local function PoseHolder(ply)
	local eWeapon = Phone:GetWeapon(ply)
	if not eWeapon then return end

	local tState = UpdateState(ply, eWeapon)
	if tState.weight > WEIGHT_GONE then
		local angEye = ply:EyeAngles()
		local angAim = Angle(math.Clamp(angEye.p, -MAX_PITCH, MAX_PITCH) * tState.pitch, angEye.y, 0)
		Aeris.Healer.IK:Rotate(ply, HEAD_BONE, -angAim:Right(), tState.look * tState.weight)

		local vecHead = Phone.Grip.GetBonePos(ply, HEAD_BONE)
		if vecHead then
			local vecPhone = LocalToWorld(tState.pos, angle_zero, vecHead, angAim)
			local angPhone = GetPhoneAngle(tState, vecPhone, vecHead, angAim)
			local vecPole = angAim:Right() * 0.8 - vector_up - angAim:Forward() * 0.3
			Phone.Grip:Hold(ply, vecPhone, angPhone, tState.weight, vecPole)
		end
	end

	Phone.Grip:Close(ply)
end

hook.Add("PrePlayerDraw", "aeris/phone/pose-holder", function(ply)
	local sModel = Phone:GetWeapon(ply) and Phone.Grip:HasHand(ply) and ply:GetModel() or nil
	local tState = ply.AerisPhoneHold
	if (tState and tState.model) == sModel then return end

	if tState then
		ply:RemoveCallback("BuildBonePositions", tState.callback)
		ply.AerisPhoneHold = nil
	end

	if not sModel then return end

	ply.AerisPhoneHold = {
		model = sModel,
		weight = 0,
		pos = Vector(POSES[POSE.USE].pos),
		pitch = 0,
		look = 0,
		ear = 0,
		callback = ply:AddCallback("BuildBonePositions", PoseHolder),
	}
end)

hook.Add("EntityRemoved", "aeris/phone/forget-holder", function(ent)
	if ent:IsPlayer() then ent.AerisPhoneHold = nil end
end)

