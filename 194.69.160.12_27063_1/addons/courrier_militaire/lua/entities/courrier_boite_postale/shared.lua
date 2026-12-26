-- oink.industries
-- lua source: addons/courrier_militaire/lua/entities/courrier_boite_postale/shared.lua
--[[ ENTITÉ — Boîte aux lettres militaire (Poste aux Armées) — partagé ]]--

ENT.Type      = "anim"
ENT.Base      = "base_gmodentity"
ENT.PrintName = "Boîte aux lettres militaire"
ENT.Author    = "Courrier Militaire"
-- Non spawnable au menu Q : remplacée par les deux boîtes dédiées US / ALL
-- (courrier_boite_us, courrier_boite_all). Conservée pour compat : les boîtes
-- déjà placées et la sauvegarde interne par map continuent de fonctionner.
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.Category  = "LBDH"

ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Cote")
end

