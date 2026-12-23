-- oink.industries
-- lua source: addons/kvn_tueur/lua/entities/kvn_tueur_micro_ent.lua






AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Micro"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}
ENT.KvnTueurMouchard = "micro"

local MODELE = "models/kaven/tueur/micro.mdl"
local REPLI = "models/hunter/misc/sphere025x025.mdl"
local MINS, MAXS = Vector(-2.5, -2.5, -0.8), Vector(2.5, 2.5, 1.5)

if SERVER then
	function ENT:Initialize()
		self:SetModel(util.IsValidModel(MODELE) and MODELE or util.IsValidModel(REPLI) and REPLI or "models/hunter/blocks/cube025x025x025.mdl")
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
local DIODE = Color(70, 255, 120, 120)
local LOIN2 = 500 * 500

function ENT:Initialize()
	local m = Matrix()
	if self:GetModel() == MODELE then
		m:Translate(Vector(0, 0, -0.3))
	else
		m:Scale(Vector(0.26, 0.26, 0.1))
	end
	self:EnableMatrix("RenderMultiply", m)
	self:SetRenderBounds(MINS, MAXS)
	self.KvnPhase = math.Rand(0, 4)
end

function ENT:Draw(flags)
	if EyePos():DistToSqr(self:GetPos()) > LOIN2 then return end
	if self:GetModel() == MODELE then self:DrawModel(flags) return end
	render.MaterialOverride(MAT)
	render.SetColorModulation(0.06, 0.06, 0.065)
	self:DrawModel(flags)
	render.SetColorModulation(1, 1, 1)
	render.MaterialOverride(nil)
end


function ENT:DrawTranslucent()
	if (CurTime() + self.KvnPhase) % 4 > 0.08 then return end
	local pos = self:GetPos()
	if EyePos():DistToSqr(pos) > LOIN2 then return end
	render.SetMaterial(LUEUR)
	local up = self:GetUp()
	pos.x, pos.y, pos.z = pos.x + up.x * 0.8, pos.y + up.y * 0.8, pos.z + up.z * 0.8
	render.DrawSprite(pos, 1.2, 1.2, DIODE)
end

