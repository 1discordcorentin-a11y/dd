-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ent_ark_taiyogan_soleil/shared.lua
-- Soleil du Taiyogan (etape 4) : il orbite autour de son porteur, puis file vers la visee quand on le lance.
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Soleil eternel"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Index")
    self:NetworkVar("Int", 1, "Nombre")
    self:NetworkVar("Bool", 0, "Lance")
    self:NetworkVar("Float", 0, "Ne")
    self:NetworkVar("Float", 1, "Explose")
end

