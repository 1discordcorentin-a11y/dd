-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_rock/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Aeris Rock"
ENT.Author = "Aeris"
ENT.Spawnable = true
ENT.Category = "Aeris - Farm"
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "RockHP")
    self:NetworkVar("Float", 0, "LastHitTime")
    self:NetworkVar("String", 0, "OreType")
end

