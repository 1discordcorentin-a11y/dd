-- oink.industries
-- lua source: addons/avdrones/lua/entities/entity_drone_transporter/shared.lua
-- Author: Vyn
-- Created: 2020-02-10 04:43
-- Modified: 2020-02-17 06:40

DEFINE_BASECLASS("entity_drone_base")
ENT.Base = "entity_drone_base"

ENT.Author			= "Vyn & Anthon"
ENT.Instructions	= "I wanna fly awaaaay" 
ENT.Spawnable		= true
ENT.AutomaticFrameAdvance = true
ENT.PrintName = "Transporter Drone"
ENT.Category = "Drone"

function ENT:SetupDataTables()
	BaseClass.SetupDataTables(self)
	self:AddNetworkVar("Bool", "TransporterMode")
	self:AddNetworkVar("Int", "BoostMultiplicator")
end

-- Drone specific settings

ENT.Skin = 4

-- Transporter Drone specific settings

ENT.Properties = ENT.Properties or {}
ENT.Properties.BoostMultiplicator = 2

ENT.Help = AVDrones.Lang.TransporterDroneDescription


