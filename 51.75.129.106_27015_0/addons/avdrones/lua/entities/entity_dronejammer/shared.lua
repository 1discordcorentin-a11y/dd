-- oink.industries
-- lua source: addons/avdrones/lua/entities/entity_dronejammer/shared.lua
-- Author: Vyn
-- Created: 2020-02-10 01:03
-- Modified: 2020-02-20 08:52

ENT.Base = "base_gmodentity"

ENT.Author			= "Vyn & Anthon"
ENT.Instructions	= "Restore Health and Energy" 
ENT.Spawnable		= true
ENT.AutomaticFrameAdvance = true
ENT.PrintName = "Drone Jammer"
ENT.Category = "Drone"

-- Gold Drone specific settings

ENT.Help = AVDrones.Lang.GoldDroneDescription

ENT.Model = "models/anthon/drone_jammer.mdl"

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Enabled")
	self:NetworkVar("Float", 0, "Power")
	self:NetworkVar("Float", 1, "Volume")
    
	if SERVER then
		self:SetPower(0.75)
		self:SetVolume(0.10)
		self:SetEnabled(false)
	end
end
