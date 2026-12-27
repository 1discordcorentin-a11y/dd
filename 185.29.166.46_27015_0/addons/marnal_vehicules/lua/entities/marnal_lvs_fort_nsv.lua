-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_lvs_fort_nsv.lua
if SERVER then AddCSLuaFile() end
ENT.Type = "anim"
ENT.Base = "marnal_lvs_fort_base"
ENT.Spawnable = true
ENT.PrintName = "NSV sur trépied"
ENT.Category = "[LVS] - Armes de fortification"
ENT.VehicleCategory = "Armes de fortification"
ENT.IconOverride = "lvs/weapons/belt.png"
ENT.MDL = "models/marnal/vehicules/rvb_emplacements/nsv_tripod.mdl"
ENT.FortMass = 150
ENT.MaxHealth = 450
ENT.FortSound = "rvb_emplacements/nsv/fire_01.wav"
ENT.FortGunnerModel = "models/marnal/vehicules/rvb_emplacements/nsv_tripod_gunner.mdl"
local SEAT  = Vector(-34, 0, 1.18)
local MOUNT = Vector(0, 0, 19.05)
ENT.FortSeat = SEAT
ENT.FortWeapon = {
		seat = { 2, 1 }, name = "NSV 12.7mm",
		yawBone = "emp_yaw", pitchBone = "emp_pitch",
		yawPivot = MOUNT, pitchPivot = MOUNT,
		muzzle = MOUNT + Vector(42.25, -0.04, 3.61), muzzleAttachment = "muzzle",
		eye = Vector(-33, 3, 29),
		yawMin = -85, yawMax = 85,             
		pitchMin = -10, pitchMax = 10,
		traverseSpeed = 90, elevationSpeed = 50,
		rpm = 705,                             
		damage = 75, penetration = 25, heavy = true,
		spread = 0.3, force = 12,
		tracer = 5, tracerName = "Tracer",
		belt = 50, belts = 6,
		reloadTime = 8.4,
		sound = "common/null.wav", soundLevel = 60, soundPitch = { 100, 100 }, soundVol = 0,
		fov = 75, zoomFov = 30,
	}

