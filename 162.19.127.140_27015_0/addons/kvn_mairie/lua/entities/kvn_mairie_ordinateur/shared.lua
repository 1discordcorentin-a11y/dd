-- oink.industries
-- lua source: addons/kvn_mairie/lua/entities/kvn_mairie_ordinateur/shared.lua



ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Ordinateur de la mairie"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.Model = KvnMairie and KvnMairie.Modeles and KvnMairie.Modeles.Ordinateur or "models/props_lab/monitor01a.mdl"

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Utilisateur")
end

