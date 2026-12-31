-- oink.industries
-- lua source: addons/avdrones/lua/entities/entity_drone_medic/shared.lua
-- Author: Vyn
-- Created: 2020-02-10 04:27
-- Modified: 2020-02-17 06:19

DEFINE_BASECLASS("entity_drone_base")
ENT.Base = "entity_drone_base"

ENT.Instructions	= "I wanna fly awaaaay" 
ENT.Spawnable		= true
ENT.PrintName = "Medic Drone"
ENT.Category = "Drone"

function ENT:SetupDataTables()
	BaseClass.SetupDataTables(self)
	self:AddNetworkVar("Int", "HealingPower")
	self:AddNetworkVar("Int", "HealCooldown")
end

-- Drone specific settings

ENT.Skin = 2
ENT.BodygroupId = 2
ENT.BodygroupValue = 1

-- Medic Drone specific settings

ENT.Properties = ENT.Properties or {}
ENT.Properties.HealingPower = 5
ENT.Properties.HealCooldown = 1 -- seconds

ENT.Help = AVDrones.Lang.MedicDroneDescription
