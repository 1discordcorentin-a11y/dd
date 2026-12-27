-- oink.industries
-- lua source: gamemodes/militaryrp/entities/entities/mrp_vehicle_spawner/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Terminal Parc Véhicules"
ENT.Author = "Paradox MilitaryRP"
ENT.Category = "Paradox MilitaryRP"
ENT.Spawnable = false
ENT.AdminOnly = true

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "GarageID")
    self:NetworkVar("String", 1, "GarageFaction")
end

