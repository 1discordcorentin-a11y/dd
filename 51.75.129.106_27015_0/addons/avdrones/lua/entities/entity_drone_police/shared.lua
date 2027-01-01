-- oink.industries
-- lua source: addons/avdrones/lua/entities/entity_drone_police/shared.lua
-- Author: Vyn
-- Created: 2020-02-10 01:03
-- Modified: 2020-02-17 06:29

ENT.Base = "entity_drone_base"
DEFINE_BASECLASS("entity_drone_base")

ENT.Author			= "Vyn & Anthon"
ENT.Instructions	= "I wanna fly awaaaay" 
ENT.Spawnable		= true
ENT.AutomaticFrameAdvance = true
ENT.PrintName = "Police Drone"
ENT.Category = "Drone"

function ENT:SetupDataTables()
	BaseClass.SetupDataTables(self)
	self:AddNetworkVar("Int", "StunDuration")
end

-- Drone specific settings

ENT.Skin = 3
ENT.BodygroupId = 1
ENT.BodygroupValue = 1

-- Police Drone specific settings

ENT.Properties = ENT.Properties or {}
ENT.Properties.StunDuration = 10

ENT.Help = AVDrones.Lang.PoliceDroneDescription
