-- oink.industries
-- lua source: addons/kvn_police/lua/entities/kvn_police_ordinateur/shared.lua



ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Ordinateur du commissaire"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.KvnPoliceRole = "ordinateur"

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Utilisateur")
end

