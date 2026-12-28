-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_mimic/cl_init.lua
include("shared.lua")

local BaseClass = baseclass.Get("ent_aeris_wild_pokemon")

local FADE_DURATION = 0.5
local LEAP_BOUND = Vector(300, 300, 300)
local BODY_BOUND = Vector(60, 60, 80)
local LID_BONE = "bn_chest_wooden_5"
local LID_ANGLE = -75
local DUCKED = {height = 2, squash = 0.5}
local STANDING = {height = 13, squash = 1}
local STANDING_LID = 0.6
local INSIDE_DEPTH = -3
local MATERIAL_GLOW = Material("sprites/light_glow02_add")
local COLOR_GLOW = Color(255, 40, 20)
local GLOW_SIZE = 26
local EYES = {Vector(8.5, 3.6, 22.3), Vector(8.5, -3.6, 22.3)}
local SHADE = Vector(0.4, 0.22, 0.45)
local FULL = Vector(1, 1, 1)
local LEAP_TIME = 0.2
local LEAP_HOLD_TIME = 0.65
local LEAP_DISTANCE = 38
local LEAP_DROP = 32
local LEAP_SCALE = 1.25
local LEAP_SHAKE = 1.5
local HOP_PITCH_MIN = 94
local HOP_PITCH_MAX = 106
local MOVE_POSES = {
	Run = {rate = 11, height = 16, pitch = 14, lid = 0.75},
	Walk = {rate = 6, height = 7, pitch = 7, lid = 0.4},
}
local BITE_COUNT = 2
local BITE_REACH = 14
local PUFF_COUNT = 24
local PUFF_SPEED = 130
local COLOR_PUFF = Color(110, 70, 150)

function ENT:Initialize()
	BaseClass.Initialize(self)
	self:SetRenderBounds(-LEAP_BOUND, LEAP_BOUND)
end

function ENT:Think()
	if self.bLanded or self:IsRevealing() then return end

	self.bLanded = true
	self:SetRenderBounds(-BODY_BOUND, BODY_BOUND)
end

function ENT:GetBox()
	if IsValid(self.eBox) then return self.eBox end

	self.eBox = ClientsideModel(self:GetBoxModel())
	self.eBox:SetBodygroup(1, self:GetBoxRarity() - 1)
	self.eBox:SetNoDraw(true)

	return self.eBox
end

function ENT:OnRemove()
	SafeRemoveEntity(self.eBox)
end

function ENT:GetLeapPose(fElapsed)
	local pOpener = self:GetOpener()
	local vEye = IsValid(pOpener) and pOpener:EyePos() or self:GetPos() + self:GetForward() * LEAP_DISTANCE
	local aEye = Angle(0, (self:GetPos() - vEye):Angle().y, 0)
	if pOpener == LocalPlayer() then
		vEye, aEye = EyePos(), EyeAngles()
	end

	vEye = vEye + aEye:Forward() * LEAP_DISTANCE
	vEye.z = vEye.z - LEAP_DROP
	aEye = Angle(0, aEye.y + 180, 0)

	local vFace, aFace = WorldToLocal(vEye, aEye, self:GetPos(), self:GetAngles())
	local fLeap = math.ease.OutCubic(math.min(fElapsed / LEAP_TIME, 1))
	local fDuration = Aeris.Chest.Config.Mimic.RevealDuration
	if fElapsed > LEAP_HOLD_TIME then
		fLeap = 1 - math.ease.InQuad(math.min((fElapsed - LEAP_HOLD_TIME) / (fDuration - LEAP_HOLD_TIME), 1))
	end

	local vShake = VectorRand() * LEAP_SHAKE * fLeap

	return vFace * fLeap + vShake, LerpAngle(fLeap, angle_zero, aFace), fLeap, Lerp(fLeap, 1, LEAP_SCALE), fLeap
end

function ENT:PlayHop(iHop)
	if self.iHop == iHop then return end

	self.iHop = iHop
	local tHops = Aeris.Chest.Config.Sounds.Hops
	local tSound = tHops[math.random(#tHops)]
	self:EmitSound(tSound.path, tSound.level, math.random(HOP_PITCH_MIN, HOP_PITCH_MAX), tSound.volume)
end

function ENT:GetMovePose(tPose)
	local fPhase = CurTime() * tPose.rate
	local fHop = math.abs(math.sin(fPhase))
	self:PlayHop(math.floor(fPhase / math.pi))

	return Vector(0, 0, fHop * tPose.height), Angle(math.cos(fPhase * 2) * tPose.pitch, 0, 0), fHop * tPose.lid
end

function ENT:GetPose()
	if self:IsRevealing() then return self:GetLeapPose(CurTime() - self:GetRevealAt()) end
	if self:GetCastAt() > CurTime() then return VectorRand() * LEAP_SHAKE, Angle(-10, 0, 0), 1 end

	local sSequence = self:GetSequenceName(self:GetSequence())
	if MOVE_POSES[sSequence] then return self:GetMovePose(MOVE_POSES[sSequence]) end

	if sSequence:lower() == "attack_fist" then
		local fLunge = math.sin(self:GetCycle() * math.pi)
		local fBite = math.abs(math.cos(self:GetCycle() * math.pi * BITE_COUNT))

		return Vector(fLunge * BITE_REACH, 0, fLunge * BITE_REACH * 0.5), Angle(fLunge * 25, 0, 0), fBite
	end

	return vector_origin, angle_zero, 0.35 + math.sin(CurTime() * 3) * 0.08
end

function ENT:Puff()
	local oEmitter = ParticleEmitter(self:GetPos())
	if not oEmitter then return end

	for _ = 1, PUFF_COUNT do
		local oParticle = oEmitter:Add("particle/smokesprites_0001", self:WorldSpaceCenter())
		if not oParticle then continue end

		oParticle:SetVelocity(VectorRand() * PUFF_SPEED)
		oParticle:SetAirResistance(PUFF_SPEED)
		oParticle:SetDieTime(math.Rand(0.5, 0.9))
		oParticle:SetStartSize(14)
		oParticle:SetEndSize(34)
		oParticle:SetStartAlpha(200)
		oParticle:SetEndAlpha(0)
		oParticle:SetRoll(math.Rand(0, 360))
		oParticle:SetColor(COLOR_PUFF.r, COLOR_PUFF.g, COLOR_PUFF.b)
	end

	oEmitter:Finish()
end

function ENT:GetFadeScale()
	if self:IsStanding() then return 1 end

	if not self.bPuffed then
		self.bPuffed = true
		self:Puff()
	end

	return math.max(0, 1 - (CurTime() - self:GetFallenAt()) / FADE_DURATION)
end

function ENT:DrawBox(mPose, fLid)
	local eBox = self:GetBox()
	eBox:SetPos(self:GetPos())
	eBox:SetAngles(self:GetAngles())
	eBox:EnableMatrix("RenderMultiply", mPose)

	local iLidBone = eBox:LookupBone(LID_BONE)
	if iLidBone then
		eBox:ManipulateBoneAngles(iLidBone, Angle(0, 0, fLid * LID_ANGLE))
	end

	eBox:SetupBones()
	eBox:DrawModel()
end

function ENT:DrawEyeGlow(mPose, fGlow)
	local mWorld = self:GetWorldTransformMatrix()
	local fSize = GLOW_SIZE * fGlow

	render.SetMaterial(MATERIAL_GLOW)
	for _, vEye in ipairs(EYES) do
		render.DrawSprite(mWorld * (mPose * vEye), fSize, fSize, COLOR_GLOW)
	end
end

function ENT:Draw()
	local fFade = self:GetFadeScale()
	if fFade <= 0 then return end

	local vOffset, aOffset, fLid, fScale, fShade = self:GetPose()
	local mPose = Matrix()
	mPose:Translate(vOffset)
	mPose:Rotate(aOffset)
	mPose:Scale(FULL * fFade * (fScale or 1))

	local vShade = LerpVector(fShade or 0, FULL, SHADE)
	render.SetColorModulation(vShade.x, vShade.y, vShade.z)
	self:DrawBox(mPose, fLid)

	local fRise = math.min(fLid / STANDING_LID, 1)
	mPose:Translate(Vector(INSIDE_DEPTH, 0, Lerp(fRise, DUCKED.height, STANDING.height)))
	mPose:Scale(Vector(1, 1, Lerp(fRise, DUCKED.squash, STANDING.squash)))
	self:EnableMatrix("RenderMultiply", mPose)
	self:DrawModel()
	render.SetColorModulation(1, 1, 1)

	if fShade then
		self:DrawEyeGlow(mPose, fShade)
	end
end

