-- oink.industries
-- lua source: addons/avdrones/lua/entities/entity_drone_base/shared.lua
-- Author: Vyn
-- Created: 2020-02-10 06:06
-- Modified: 2020-02-21 03:10

-- Don't change this

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
 
ENT.Author			= "Vyn & Anthon"
ENT.Instructions	= "I wanna fly awaaaay" 
ENT.Spawnable		= true
ENT.AutomaticFrameAdvance = true
ENT.Category = "Drone"

ENT.NetworkVarType = {
	Int = 0,
	Bool = 0,
	Float = 0,
	String = 0,
	Vector = 0,
	Angle = 0,
	Entity = 0
}

local function FirstToUpper(str)
    return (str:gsub("^%l", string.upper))
end

function ENT:AddNetworkVar(type, name)
	self:NetworkVar(type, self.NetworkVarType[type], name)
	self.NetworkVarType[type] = self.NetworkVarType[type] + 1
	
	--if SERVER then
		--self:AddProperty(name);
	--end
end

function ENT:SetupDataTables()
	self:AddNetworkVar("String", "DroneName")
	self:AddNetworkVar("Float", "Signal")
	self:AddNetworkVar("Int", "MaxRange")
	self:AddNetworkVar("Int", "MaxHeight")
	
	self:AddNetworkVar("Int", "Acceleration")
	self:AddNetworkVar("Int", "MaxSpeed")

	self:AddNetworkVar("Float", "Energy")
	self:AddNetworkVar("Float", "MaxEnergy")

	self:AddNetworkVar("Int", "SoundVolume")
end

-- You can change from this - Config starts here

ENT.PrintName = "Basic Drone"
ENT.Model = "models/anthon/drone_body.mdl"
ENT.BodygroupId = 0
ENT.BodygroupValue = 0
ENT.Skin = 0
ENT.Mass = 5

-- Drone specific settings

ENT.Properties = ENT.Properties or {}
ENT.Properties.Name = "Default Name"
ENT.Properties.Health = 100
ENT.Properties.MaxHealth = 100
ENT.Properties.MaxSpeed = 500 -- Not Used
ENT.Properties.Acceleration = 10 --10,
ENT.Properties.MaxHeight = 100000
ENT.Properties.MaxRange = 10000000
ENT.Properties.SoundVolume = 1
ENT.Properties.Energy = 90
ENT.Properties.MaxEnergy = 100
ENT.Properties.Signal = 0

ENT.PrimaryActionType = AVDrones.ACTIONTYPE_SIMPLE
ENT.SecondaryActionType = AVDrones.ACTIONTYPE_SIMPLE

ENT.Help = AVDrones.Lang.DroneDescription
