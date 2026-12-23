-- oink.industries
-- lua source: addons/kvn_tueur/lua/entities/kvn_tueur_balise_ent.lua







AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Balise"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}
ENT.KvnTueurMouchard = "balise"

local MODELE = "models/kaven/tueur/balise.mdl"
local REPLI = "models/hunter/blocks/cube025x025x025.mdl"
local MINS, MAXS = Vector(-3, -4, -1), Vector(3, 4, 1.5)

if SERVER then
	function ENT:Initialize()
		self:SetModel(util.IsValidModel(MODELE) and MODELE or REPLI)
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_BBOX)
		self:SetCollisionBounds(MINS, MAXS)
		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		self:SetUseType(SIMPLE_USE)
		self:DrawShadow(false)
		self:NextThink(CurTime() + 1)
	end

	function ENT:Use(ply)
		if IsValid(ply) and ply:IsPlayer() and KvnTueur.Gadgets then KvnTueur.Gadgets.Arracher(self, ply) end
	end

	function ENT:Think()
		if (self.KvnFin and CurTime() > self.KvnFin) or (self.KvnParent and not IsValid(self:GetParent())) then
			self:Remove()
			return
		end
		self:NextThink(CurTime() + 1)
		return true
	end

	function ENT:OnRemove()
		local G = KvnTueur and KvnTueur.Gadgets
		if G and G.Oublier then G.Oublier(self) end
	end

	function ENT:CanTool() return false end
	return
end

local MAT = Material("models/debug/debugwhite")
local LUEUR = Material("sprites/light_glow02_add")
local DIODE = Color(255, 40, 50, 230)
local LOIN2 = 700 * 700

function ENT:Initialize()
	local m = Matrix()
	if self:GetModel() == MODELE then
		m:Translate(Vector(0, 0, -0.16))
	else
		m:Scale(Vector(0.42, 0.62, 0.13))
	end
	self:EnableMatrix("RenderMultiply", m)
	self:SetRenderBounds(MINS, MAXS)
	self.KvnPhase = math.Rand(0, 2.4)
end

function ENT:Draw(flags)
	if EyePos():DistToSqr(self:GetPos()) > LOIN2 then return end
	if self:GetModel() == MODELE then self:DrawModel(flags) return end
	render.MaterialOverride(MAT)
	render.SetColorModulation(0.05, 0.05, 0.055)
	self:DrawModel(flags)
	render.SetColorModulation(1, 1, 1)
	render.MaterialOverride(nil)
end


function ENT:DrawTranslucent()
	if (CurTime() + self.KvnPhase) % 2.4 > 0.12 then return end
	local pos = self:GetPos()
	if EyePos():DistToSqr(pos) > LOIN2 then return end
	render.SetMaterial(LUEUR)
	local up = self:GetUp()
	pos.x, pos.y, pos.z = pos.x + up.x, pos.y + up.y, pos.z + up.z
	render.DrawSprite(pos, 2.4, 2.4, DIODE)
end

