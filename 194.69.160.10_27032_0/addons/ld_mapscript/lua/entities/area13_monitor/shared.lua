-- oink.industries
-- lua source: addons/ld_mapscript/lua/entities/area13_monitor/shared.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Monitor"
ENT.Category = "Other"
ENT.Spawnable = false

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Probe" )
    self:NetworkVar("Float", 0, "Data" )
    self:NetworkVar("String", 1, "Label")
    self:NetworkVar("Float", 1, "MinValue")
    self:NetworkVar("Float", 2, "MaxValue")
    self:NetworkVar("String", 2, "Category")

	if SERVER then
        self:NetworkVarNotify("Category", self.TrackingChanged)
        self:NetworkVarNotify("Probe", self.TrackingChanged)
	end
end
