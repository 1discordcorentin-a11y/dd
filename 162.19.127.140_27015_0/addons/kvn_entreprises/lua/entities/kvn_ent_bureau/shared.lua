-- oink.industries
-- lua source: addons/kvn_entreprises/lua/entities/kvn_ent_bureau/shared.lua



ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Bureau d'entreprise"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Patron")
	self:NetworkVar("Entity", 1, "Utilisateur")
	self:NetworkVar("Int", 0, "Palier")
	self:NetworkVar("Int", 1, "IdEntreprise")
	self:NetworkVar("Bool", 0, "Dore")
	self:NetworkVar("Bool", 1, "Partage")
	self:NetworkVar("String", 0, "NomEntreprise")
	self:NetworkVar("String", 1, "Domaine")
end

