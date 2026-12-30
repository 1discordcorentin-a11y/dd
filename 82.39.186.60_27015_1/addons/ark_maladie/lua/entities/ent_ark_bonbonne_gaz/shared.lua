-- oink.industries
-- lua source: addons/ark_maladie/lua/entities/ent_ark_bonbonne_gaz/shared.lua
ENT.Type      = "anim"
ENT.Base      = "base_anim"
ENT.PrintName = "Bonbonne de gaz"
ENT.Spawnable = false
ENT.PhysgunDisabled = true

function ENT:SetupDataTables()
    self:NetworkVar("Int",   0, "Variante")
    self:NetworkVar("Int",   1, "Vague")
    self:NetworkVar("Float", 0, "Debut")
    self:NetworkVar("Float", 1, "Fin")
    self:NetworkVar("Float", 2, "Rayon")
    self:NetworkVar("Float", 3, "DemiHauteur")
end

