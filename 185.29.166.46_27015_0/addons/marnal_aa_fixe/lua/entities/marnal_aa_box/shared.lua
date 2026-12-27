-- oink.industries
-- lua source: addons/marnal_aa_fixe/lua/entities/marnal_aa_box/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Boîtier de protection AA"
ENT.Spawnable = false
ENT.DisableDuplicator = true
function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "BoxHealth")
	self:NetworkVar("Int", 1, "Level")
	self:NetworkVar("Int", 2, "RepairPrice")
	self:NetworkVar("Int", 3, "AmmoCount")
	self:NetworkVar("Int", 4, "Capacity")
	self:NetworkVar("Float", 0, "WorkEnd")
	self:NetworkVar("Bool", 0, "Open")
	self:NetworkVar("Bool", 1, "Repairing")
	self:NetworkVar("String", 0, "Faction")
	if SERVER then self:SetBoxHealth(MarnalFixedAA.BoxHealth) end
end

