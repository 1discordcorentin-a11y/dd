-- oink.industries
-- lua source: addons/kvn_mairie/lua/entities/kvn_mairie_coffre/shared.lua



ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Coffre de la mairie"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.Model = KvnMairie and KvnMairie.Modeles and KvnMairie.Modeles.Coffre or "models/props_wasteland/controlroom_storagecloset001a.mdl"


ENT.FERME, ENT.OUVERT, ENT.PERCAGE, ENT.FORCE = 0, 1, 2, 3

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Montant")
	self:NetworkVar("Int", 1, "Etat")
	self:NetworkVar("Int", 2, "OuvrableA")
	self:NetworkVar("Int", 3, "ProchainVersement")
	self:NetworkVar("Float", 0, "FinPercage")
	self:NetworkVar("Entity", 0, "Braqueur")
end

