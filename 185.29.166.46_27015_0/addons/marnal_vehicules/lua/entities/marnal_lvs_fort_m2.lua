-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_lvs_fort_m2.lua
if SERVER then AddCSLuaFile() end
ENT.Type = "anim"
ENT.Base = "marnal_lvs_fort_base"
ENT.Spawnable = true
ENT.PrintName = "M2 sur trépied"
ENT.Category = "[LVS] - Armes de fortification"
ENT.VehicleCategory = "Armes de fortification"
ENT.IconOverride = "lvs/weapons/belt.png"
ENT.MDL = "models/marnal/vehicules/rvb_emplacements/m2_tripod.mdl"
ENT.FortMass = 150
ENT.MaxHealth = 450
ENT.FortSound = "rvb_emplacements/m2/fire_01.wav"
ENT.FortGunnerModel = "models/marnal/vehicules/rvb_emplacements/m2_tripod_gunner.mdl"
local MOUNT = Vector(-4.63, 0, 20.97)          
ENT.FortWeapon = {
		seat = { 2, 1 }, name = "M2 .50 cal",
		yawBone = "emp_yaw", pitchBone = "emp_pitch",
		yawPivot = MOUNT, pitchPivot = MOUNT,
		muzzle = MOUNT + Vector(44.08, 0, 0), muzzleAttachment = "muzzle",
		
		eye = MOUNT + Vector(-30.43, 0.94, 9.23),
		yawMin = -85, yawMax = 85,             
		pitchMin = -25, pitchMax = 25,
		traverseSpeed = 90, elevationSpeed = 60,
		
		
		rpm = 500,
		damage = 75, penetration = 25, heavy = true,
		spread = 0.3, force = 12,
		tracer = 5, tracerName = "Tracer",
		belt = 100, belts = 4,
		reloadTime = 12.2,                     
		
		sound = "common/null.wav", soundLevel = 60, soundPitch = { 100, 100 }, soundVol = 0,
		fov = 75, zoomFov = 30,
	}

