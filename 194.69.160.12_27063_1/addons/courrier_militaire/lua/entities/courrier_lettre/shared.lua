-- oink.industries
-- lua source: addons/courrier_militaire/lua/entities/courrier_lettre/shared.lua
--[[ ENTITÉ — Lettre physique (partagé) ]]--

ENT.Type      = "anim"
ENT.Base      = "base_gmodentity"
ENT.PrintName = "Lettre militaire"
ENT.Author    = "Courrier Militaire"
ENT.Spawnable = false
ENT.Category  = "LBDH"

-- Rend à la fois le modèle (opaque) et l'étiquette flottante (translucide).
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "SujetLettre")
	self:NetworkVar("String", 1, "TypeLettre")
end

