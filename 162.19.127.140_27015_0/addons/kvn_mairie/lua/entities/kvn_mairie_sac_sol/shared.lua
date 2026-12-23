-- oink.industries
-- lua source: addons/kvn_mairie/lua/entities/kvn_mairie_sac_sol/shared.lua



ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Sac de billets"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.Model = KvnMairie and KvnMairie.Modeles and KvnMairie.Modeles.Sac or "models/props_c17/suitcase001a.mdl"

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Montant")
	self:NetworkVar("Int", 1, "Origine")
end

