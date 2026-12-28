-- oink.industries
-- lua source: addons/aeris-main/lua/entities/inu_link/shared.lua
ENT.Type = "anim"
ENT.Base = "base_ent_kojin"
ENT.PrintName = "Inu Link"
ENT.Author = "Kojin"
ENT.Spawnable = false
ENT.AdminSpawnable = false

function ENT:SetupDataTables()
    self:NetworkVar("Vector", 0, "StartPos")
    self:NetworkVar("Vector", 1, "EndPos")
    self:NetworkVar("Float", 0, "LifeTime")
    self:NetworkVar("Float", 1, "MaxLifeTime")
    self:NetworkVar("Int", 0, "Damage")
end
