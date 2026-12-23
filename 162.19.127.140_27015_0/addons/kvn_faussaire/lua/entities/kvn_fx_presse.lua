-- oink.industries
-- lua source: addons/kvn_faussaire/lua/entities/kvn_fx_presse.lua



AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Presse"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()

	self:NetworkVar("Entity", 0, "owning_ent")
end

if SERVER then
	function ENT:Initialize()
		local cfg = KvnFx.Config.Presse
		self:SetModel(cfg.modele)
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetUseType(SIMPLE_USE)
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then phys:Wake() end
		self.Vie = cfg.vie
		self:SetNWInt("Papier", cfg.papierDepart)
		self:SetNWInt("Film", cfg.filmDepart)
	end

	function ENT:Use(ply)
		if not IsValid(ply) or not ply:IsPlayer() then return end
		if (ply.KvnFxUsage or 0) > CurTime() then return end
		ply.KvnFxUsage = CurTime() + 0.5
		KvnFx.UtiliserPresse(self, ply)
	end

	function ENT:OnTakeDamage(dmg)
		if self.KvnFxCasse then return end
		self.Vie = (self.Vie or 0) - dmg:GetDamage()
		if self.Vie > 0 then return end
		self.KvnFxCasse = true
		local fx = EffectData()
		fx:SetOrigin(self:WorldSpaceCenter())
		fx:SetMagnitude(3)
		fx:SetScale(2)
		fx:SetRadius(4)
		util.Effect("Sparks", fx)
		self:EmitSound("ambient/energy/spark" .. math.random(1, 6) .. ".wav", 75, 100)
		self:Remove()
	end

	function ENT:OnRemove()
		KvnFx.PresseRetiree(self)
	end
end

if CLIENT then
	function ENT:Draw() KvnFx.DessinerPresse(self) end
	function ENT:DrawTranslucent() end
end

