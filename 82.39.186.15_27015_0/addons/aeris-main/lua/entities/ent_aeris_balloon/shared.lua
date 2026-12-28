-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_balloon/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Montgolfière"
ENT.Author = "Aeris"
ENT.Spawnable = false

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Line")
	self:NetworkVar("Int", 1, "Dock")
	self:NetworkVar("Int", 2, "State")
	self:NetworkVar("Int", 3, "PassengerCount")
	self:NetworkVar("Float", 0, "Stamp")
	self:NetworkVar("Float", 1, "Rate")
end

