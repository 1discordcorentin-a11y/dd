-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_camp/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Camp de Pokémon"
ENT.Author = "Aeris"
ENT.Spawnable = false

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Species")
	self:NetworkVar("String", 1, "IconID")
	self:NetworkVar("String", 2, "CampName")
	self:NetworkVar("Int", 0, "MinLevel")
	self:NetworkVar("Int", 1, "MaxLevel")
	self:NetworkVar("Int", 2, "AliveCount")
	self:NetworkVar("Int", 3, "TotalCount")
	self:NetworkVar("Float", 0, "ZoneRadius")
	self:NetworkVar("Float", 1, "NextRespawn")
end

