-- oink.industries
-- lua source: addons/kvn_faussaire/lua/entities/kvn_fx_ramette.lua


AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Ramette de papier"
ENT.Author = "Kaven RP"
ENT.Spawnable = false

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
end

if SERVER then
	function ENT:Initialize()
		self:SetModel(KvnFx.Config.Ramette.modele)
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then phys:Wake() end
	end


	function ENT:PhysicsCollide(data)
		KvnFx.Ravitailler(self, data.HitEntity)
	end

	function ENT:StartTouch(ent)
		KvnFx.Ravitailler(self, ent)
	end
end

if CLIENT then
	function ENT:Draw() KvnFx.DessinerFourniture(self, "Papier sécurisé", (KvnFx.Config.Ramette.quantite or 5) .. " feuilles") end
end

