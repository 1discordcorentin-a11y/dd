-- oink.industries
-- lua source: gamemodes/militaryrp/entities/entities/mrp_cardealer/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Concessionnaire"
ENT.Author = "Paradox MilitaryRP"
ENT.Category = "Paradox MilitaryRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DoNotDuplicate = true
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "DealerID")
	self:NetworkVar("String", 0, "DealerLabel")
	self:NetworkVar("String", 1, "DealerFaction")
	-- Type du concessionnaire (infanterie / heliport / blinde), vide = tout le catalogue.
	self:NetworkVar("String", 2, "DealerKind")
	self:NetworkVar("Bool", 0, "HasCustomSpawn")
	self:NetworkVar("Vector", 0, "SpawnZonePos")
	self:NetworkVar("Float", 0, "SpawnZoneYaw")
end

