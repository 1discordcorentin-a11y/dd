-- oink.industries
-- lua source: lua/entities/berlingo_button/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName		= "Button"
ENT.Author			= "Marcus, edited by Arkov le Chove & W4nou"
ENT.Spawnable			= false

function ENT:SetupDataTables()
    self:NetworkVar("String",0, "Part")
end
