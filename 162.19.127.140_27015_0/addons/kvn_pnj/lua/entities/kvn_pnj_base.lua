-- oink.industries
-- lua source: addons/kvn_pnj/lua/entities/kvn_pnj_base.lua


AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "PNJ Kaven"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true

if SERVER then
	function ENT:Initialize()

		if not (self.KvnPnjGenre and KvnPnj and KvnPnj.InitialiserEntite) then
			self:Remove()
			return
		end
		KvnPnj.InitialiserEntite(self)
	end

	function ENT:Use(activator)
		if IsValid(activator) and activator:IsPlayer() then KvnPnj.Utiliser(self, activator) end
	end


	function ENT:OnTakeDamage() end
else
	function ENT:Draw()
		local R = KvnPnj and KvnPnj.Rendu
		if R then R.Dessiner(self) else self:DrawModel() end
	end

	function ENT:OnRemove()
		local R = KvnPnj and KvnPnj.Rendu
		if R then R.Retirer(self) end
	end
end

