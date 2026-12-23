-- oink.industries
-- lua source: addons/kvn_entreprises/lua/entities/kvn_ent_porte.lua





AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Porte d'entreprise"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

if SERVER then
	function ENT:Initialize()
		self:SetModel(self.KvnModele or "models/anthon/door_new.mdl")
		if self.KvnMateriau then self:SetMaterial(self.KvnMateriau) end
		if IsColor and IsColor(self.KvnCouleur) then self:SetColor(self.KvnCouleur) end


		if self.KvnSansCollision then
			self:SetMoveType(MOVETYPE_NONE)
			self:SetSolid(SOLID_NONE)
			self:DrawShadow(false)
			return
		end
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetUseType(SIMPLE_USE)
		local ph = self:GetPhysicsObject()
		if IsValid(ph) then ph:EnableMotion(false) end
		self:DrawShadow(false)
	end


	function ENT:Use() end


	function ENT:OnTakeDamage() end
end

