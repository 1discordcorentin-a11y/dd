-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/lvs_wheeldrive_chevrolet_tahoe/shared.lua
if SERVER then
	AddCSLuaFile("shared.lua")
	AddCSLuaFile("cl_init.lua")
	AddCSLuaFile("entities/lvs_wheeldrive_chevrolet_tahoe/sh_common.lua")
end

include("entities/lvs_wheeldrive_chevrolet_tahoe/sh_common.lua")

ENT.Base = "lvs_base_wheeldrive"

ENT.PrintName = "[LVS] Chevrolet Tahoe"
ENT.Author = "CodeEcho Factory"
ENT.IconOverride = "entities/lvs_wheeldrive_chevrolet_tahoe.png"
ENT.Information = "Eight-seat Chevrolet Tahoe LVS wheeldrive"
ENT.Category = "Véhicules américains"
ENT.VehicleCategory = "Véhicules américains"
ENT.SubCategory = "Véhicules"
ENT.VehicleSubCategory = "Véhicules"

ENT.Spawnable = true
ENT.AdminSpawnable = false
ENT.MDL = "models/marnal/vehicules/codeecho/tahoe/tahoe.mdl"
ENT.MaxHealth = 1500
ENT.TahoeSpeedometerMax = 160 * 1.609344

ENT.AITEAM = 2

ENT.MaxVelocity = 1300
ENT.EngineCurve = 0.55
ENT.EngineTorque = 220
ENT.EngineIdleRPM = 650
ENT.EngineMaxRPM = 6000
ENT.TransGears = 4
ENT.HornSound = "lvs/horn2.wav"
ENT.HornPos = Vector(104, 0, 42)

ENT.EngineSounds = table.Copy(LVS_TAHOE.EngineSounds)

ENT.Lights = table.Copy(LVS_TAHOE.Lights)

