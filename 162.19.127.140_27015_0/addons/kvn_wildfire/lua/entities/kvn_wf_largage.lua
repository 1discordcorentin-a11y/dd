-- oink.industries
-- lua source: addons/kvn_wildfire/lua/entities/kvn_wf_largage.lua




AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Largage Phénix"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

local CHUTE = 3200
local MODELE = "models/items/item_item_crate.mdl"
local ECHELLE = 2.2

if SERVER then


	function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end

	function ENT:Initialize()
		self:SetModel("models/hunter/blocks/cube025x025x025.mdl")
		self:DrawShadow(false)
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_BBOX)
		self:SetCollisionBounds(Vector(-36, -28, 0), Vector(36, 28, 52))
		self:SetUseType(CONTINUOUS_USE)
	end

	function ENT:Use(ply)
		if KvnWildfire and KvnWildfire.Utiliser and IsValid(ply) and ply:IsPlayer() then KvnWildfire.Utiliser(ply, self) end
	end


	function ENT:OnTakeDamage() end
	ENT.KavenNePasSupprimer = true
	return
end



local RAYON = Material("effects/lamp_beam")
local LUEUR = Material("sprites/light_glow02_add")
local FEU = Color(255, 110, 40)

function ENT:Initialize()


	self:SetRenderBounds(Vector(-260, -260, -10), Vector(260, 260, CHUTE + 600))
end

function ENT:OnRemove()
	if IsValid(self.kvnModele) then self.kvnModele:Remove() end
	if IsValid(self.kvnEmetteur) then self.kvnEmetteur:Finish() end
end

local function modele(ent)
	if IsValid(ent.kvnModele) then return ent.kvnModele end
	local m = ClientsideModel(MODELE, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	m:SetModelScale(ECHELLE, 0)
	ent.kvnModele = m
	return m
end


function ENT:Position()
	local reste = self:GetNW2Float("kvn_atterrit", 0) - CurTime()
	local base = self:GetPos()
	if reste <= 0 then return base, 0 end
	local total = math.max(1, (KvnWildfire.Config.LargageChute or 45))
	local k = math.Clamp(reste / total, 0, 1)

	local h = CHUTE * k * k
	return base + Vector(0, 0, h), reste
end

local braise = 0
function ENT:Draw()
	local pos, reste = self:Position()
	local t = CurTime()
	local m = modele(self)
	if IsValid(m) then
		local ang = Angle(0, self:GetAngles().y, 0)
		if reste > 0 then ang = Angle(math.sin(t * 2) * 6, self:GetAngles().y + t * 25, math.cos(t * 1.7) * 6) end
		m:SetPos(pos)
		m:SetAngles(ang)
		m:SetupBones()
		render.SetColorModulation(1, 0.75, 0.55)
		m:DrawModel()
		render.SetColorModulation(1, 1, 1)
	end

	if reste > 0 and t > braise then
		braise = t + 0.03

		if not IsValid(self.kvnEmetteur) then self.kvnEmetteur = ParticleEmitter(pos, false) end
		if not IsValid(self.kvnEmetteur) then return end
		self.kvnEmetteur:SetPos(pos)
		local p = self.kvnEmetteur:Add("particles/flamelet" .. math.random(1, 5), pos + VectorRand() * 20 + Vector(0, 0, 30))
		if p then
			p:SetVelocity(Vector(0, 0, 220) + VectorRand() * 40)
			p:SetDieTime(0.9)
			p:SetStartAlpha(230)
			p:SetEndAlpha(0)
			p:SetStartSize(48)
			p:SetEndSize(6)
			p:SetRoll(math.Rand(0, 360))
			p:SetColor(255, 170, 90)
		end
	end
end

function ENT:DrawTranslucent()
	local pos, reste = self:Position()
	local base = self:GetPos()

	local ouvert = self:GetNW2Bool("kvn_ouverte", false)
	local a = ouvert and 120 or 220

	local f = KvnWildfire.Mat and KvnWildfire.Mat("faisceau")
	if f and not self.kvnFaisceau then

		local m = CreateMaterial("kvn_wf_faisceau", "UnlitGeneric", { ["$basetexture"] = "vgui/white",
			["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1 })
		local tex = f:GetTexture("$basetexture")
		if tex then m:SetTexture("$basetexture", tex) end
		self.kvnFaisceau = m
	end
	render.SetMaterial(self.kvnFaisceau or RAYON)
	render.DrawBeam(base, base + Vector(0, 0, 6000), 180, 0, 1, Color(FEU.r, FEU.g, FEU.b, a))
	render.SetMaterial(LUEUR)
	render.DrawSprite(pos + Vector(0, 0, 40), 260, 260, Color(255, 140, 60, 200))
	if reste <= 0 then
		render.DrawSprite(base + Vector(0, 0, 10), 420, 140, Color(255, 120, 40, 120))
	end
end

