-- oink.industries
-- lua source: addons/kvn_ferrailleur/lua/entities/kvn_broyeur/shared.lua

ENT.Base = "base_anim"
ENT.Type = "anim"
ENT.PrintName = "Broyeur (Ferrailleur)"
ENT.Category = "KAVEN"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Etat")
	self:NetworkVar("Int", 1, "Prime")
	self:NetworkVar("Int", 2, "EtatPct")
	self:NetworkVar("Float", 0, "Fin")
	self:NetworkVar("String", 0, "Voiture")
	self:NetworkVar("String", 1, "Classe")
end

