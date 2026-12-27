-- oink.industries
-- lua source: gamemodes/militaryrp/entities/entities/mrp_armorer/shared.lua
ENT.Type = "ai"
ENT.Base = "base_ai"
ENT.PrintName = "Armurerie (PNJ)"
ENT.Author = "Paradox MilitaryRP"
ENT.Category = "Paradox MilitaryRP"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "PointID")
    self:NetworkVar("String", 1, "ArmorerLabel")
end

