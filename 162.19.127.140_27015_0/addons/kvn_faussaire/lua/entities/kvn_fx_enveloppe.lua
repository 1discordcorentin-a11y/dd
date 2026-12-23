-- oink.industries
-- lua source: addons/kvn_faussaire/lua/entities/kvn_fx_enveloppe.lua




AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Enveloppe"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

if SERVER then
	function ENT:Initialize()
		self:SetModel(KvnFx.Config.Enveloppe.modele)
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetUseType(SIMPLE_USE)
		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then phys:Wake() end
	end

	function ENT:Use(ply)
		if not IsValid(ply) or not ply:IsPlayer() then return end
		if (ply.KvnFxUsage or 0) > CurTime() then return end
		ply.KvnFxUsage = CurTime() + 0.5
		KvnFx.PrendreEnveloppe(self, ply)
	end

	function ENT:OnRemove()
		KvnFx.EnveloppeRetiree(self)
	end
end

if CLIENT then
	function ENT:Draw() KvnFx.DessinerEnveloppe(self) end
	function ENT:DrawTranslucent() end
end

