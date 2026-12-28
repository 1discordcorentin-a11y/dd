-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_camp_spell/cl_init.lua
include("shared.lua")

local MATERIAL_GLOW = Material("sprites/light_glow02_add")
local CORE_SIZE = 45
local GLOW_SIZE = 110
local TRAIL_STEPS = 6
local TRAIL_LENGTH = 0.02
local BURST_COUNT = 14
local BURST_SPEED = 160

function ENT:Initialize()
	self:SetRenderBounds(Vector(-GLOW_SIZE, -GLOW_SIZE, -GLOW_SIZE), Vector(GLOW_SIZE, GLOW_SIZE, GLOW_SIZE))
end

function ENT:DrawTranslucent()
	local cSpell = Aeris.Fight.Debug.GetTypeColor(self:GetSpellType())
	local vPos = self:GetPos()
	local vStep = self:GetVelocity() * TRAIL_LENGTH

	render.SetMaterial(MATERIAL_GLOW)

	for i = 1, TRAIL_STEPS do
		local iSize = GLOW_SIZE * (1 - i / (TRAIL_STEPS + 1))
		render.DrawSprite(vPos - vStep * i, iSize, iSize, cSpell)
	end

	render.DrawSprite(vPos, GLOW_SIZE, GLOW_SIZE, cSpell)
	render.DrawSprite(vPos, CORE_SIZE, CORE_SIZE, color_white)
end

function ENT:Draw()
	self:DrawTranslucent()
end

function ENT:OnRemove(bFullUpdate)
	if bFullUpdate then return end

	local cSpell = Aeris.Fight.Debug.GetTypeColor(self:GetSpellType())
	local oEmitter = ParticleEmitter(self:GetPos())
	if not oEmitter then return end

	for _ = 1, BURST_COUNT do
		local oParticle = oEmitter:Add("sprites/light_glow02_add", self:GetPos())
		if not oParticle then continue end

		oParticle:SetVelocity(VectorRand() * BURST_SPEED)
		oParticle:SetDieTime(0.4)
		oParticle:SetStartSize(22)
		oParticle:SetEndSize(0)
		oParticle:SetStartAlpha(255)
		oParticle:SetEndAlpha(0)
		oParticle:SetColor(cSpell.r, cSpell.g, cSpell.b)
	end

	oEmitter:Finish()
end

