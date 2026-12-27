-- oink.industries
-- lua source: gamemodes/militaryrp/entities/entities/mrp_computer/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Common Computer"
ENT.Author = "Paradox MilitaryRP"
ENT.Category = "Paradox MilitaryRP"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.Model = "models/marnal/equipements/veeds/computer/computer.mdl"

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "StationLabel")
	self:NetworkVar("String", 1, "FactionID")
end

