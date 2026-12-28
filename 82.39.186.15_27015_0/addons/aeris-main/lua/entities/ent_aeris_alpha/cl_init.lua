-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_alpha/cl_init.lua
include("shared.lua")

local BaseClass = baseclass.Get("ent_aeris_boss")

local BIRTH_TIME = 0.9
local SHELL_SCALE = 1.025
local AURA_DISTANCE = 3500
local AURA_DELAY = 0.03
local AURA_COLORS = {Color(255, 40, 45), Color(255, 95, 60), Color(190, 15, 60)}
local RING_COLOR = Color(255, 45, 45)
local LIGHT_SIZE = 420
local DEATH_SPARKS = 46
local SMOKE = "particle/smokesprites_0004"
local matShell = CreateMaterial("aeris_alpha_shell", "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$color2"] = "[1 0.08 0.1]",
	["$model"] = 1,
})

local function easeOutBack(flPart)
	local flLeft = flPart - 1

	return 1 + 2.7 * flLeft ^ 3 + 1.7 * flLeft ^ 2
end

function ENT:GetBodySize()
	local vMins, vMaxs = self:GetModelBounds()

	return (vMaxs.x - vMins.x) * 0.5 * self:GetModelScale(), vMaxs.z * self:GetModelScale()
end

function ENT:DrawShell()
	local mShell = Matrix()
	local vCenter = self:OBBCenter()
	mShell:Translate(vCenter)
	mShell:Scale(Vector(SHELL_SCALE, SHELL_SCALE, SHELL_SCALE))
	mShell:Translate(-vCenter)

	self:EnableMatrix("RenderMultiply", mShell)
	self:SetupBones()
	render.MaterialOverride(matShell)
	render.OverrideDepthEnable(true, false)
	self:DrawModel()
	render.OverrideDepthEnable(false, false)
	render.MaterialOverride()
	self:DisableMatrix("RenderMultiply")
	self:SetupBones()
end

function ENT:Draw()
	local flAge = CurTime() - self:GetBornAt()
	if not self:IsStanding() then return BaseClass.Draw(self) end

	if flAge < BIRTH_TIME then
		local mBirth = Matrix()
		local flScale = math.max(easeOutBack(flAge / BIRTH_TIME), 0.02)
		mBirth:Scale(Vector(flScale, flScale, flScale))
		self:EnableMatrix("RenderMultiply", mBirth)
		self:SetupBones()
	else
		self:DrawShell()
	end
	self:DrawModel()
	self:DisableMatrix("RenderMultiply")
end

function ENT:EmitAura(FX)
	local flRadius, flHeight = self:GetBodySize()
	local flAngle = math.Rand(0, math.pi * 2)
	local flWide = flRadius * math.Rand(0.8, 1.25)
	local vAway = Vector(math.cos(flAngle) * flWide, math.sin(flAngle) * flWide, math.Rand(0, flHeight * 0.4))
	local vPos = self:GetPos() + vAway
	local cAura = AURA_COLORS[math.random(#AURA_COLORS)]
	local oFlame = FX.Spawn("particle/particle_glow_04", vPos, math.Rand(0.7, 1.3), 200, math.Rand(10, 20), 2)
	if oFlame then
		oFlame:SetVelocity(Vector(-math.sin(flAngle) * 60, math.cos(flAngle) * 60, math.Rand(80, 170)))
		oFlame:SetStartLength(math.Rand(24, 60))
		oFlame:SetEndLength(10)
		oFlame:SetColor(cAura.r, cAura.g, cAura.b)
	end
	if math.random() > 0.35 then return end

	local oSmoke = FX.Spawn(SMOKE, vPos, 1.6, 90, 16, 60)
	if not oSmoke then return end

	oSmoke:SetVelocity(Vector(0, 0, math.Rand(30, 80)))
	oSmoke:SetColor(60, 8, 14)
	oSmoke:SetRoll(math.Rand(0, 360))
end

function ENT:Think()
	local FX = Aeris.MiniEvents.FX
	if not self.bBornShown and self:GetBornAt() > 0 then
		self.bBornShown = true
		if CurTime() - self:GetBornAt() < 1 then FX.Shockwave(self:GetPos(), 700, RING_COLOR, 30) end
	end
	if not self:IsStanding() then
		if not self.bFallShown then
			self.bFallShown = true
			FX.Shockwave(self:GetPos(), 500, RING_COLOR, 24)
			FX.Burst(self:WorldSpaceCenter(), DEATH_SPARKS, RING_COLOR, 420)
		end

		return
	end

	if EyePos():DistToSqr(self:GetPos()) > AURA_DISTANCE ^ 2 then return end

	FX.Light(self:EntIndex(), self:WorldSpaceCenter(), RING_COLOR, LIGHT_SIZE, 2)
	if CurTime() < (self.flNextAura or 0) then return end

	self.flNextAura = CurTime() + AURA_DELAY
	self:EmitAura(FX)
end

