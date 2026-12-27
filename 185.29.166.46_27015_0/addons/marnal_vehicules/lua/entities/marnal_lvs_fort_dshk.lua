-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_lvs_fort_dshk.lua
if SERVER then AddCSLuaFile() end
ENT.Type = "anim"
ENT.Base = "marnal_lvs_fort_base"
ENT.Spawnable = true
ENT.PrintName = "DShK sur trépied"
ENT.Category = "[LVS] - Armes de fortification"
ENT.VehicleCategory = "Armes de fortification"
ENT.IconOverride = "lvs/weapons/belt.png"
ENT.MDL = "models/marnal/vehicules/rvb_emplacements/dshk_tripod.mdl"
ENT.FortMass = 160
ENT.MaxHealth = 450
ENT.FortSound = "rvb_emplacements/dshk/fire_01.wav"
ENT.FortGunnerModel = "models/marnal/vehicules/rvb_emplacements/dshk_tripod_gunner.mdl"
ENT.FortFollowYaw = true
local SEAT = Vector(-39.86, -0.07, 1.18)
local YAW_PIVOT = Vector(0, 0, 39.92)      
local MOUNT     = Vector(-4.53, 0, 45.55)   
ENT.FortSeat = SEAT
ENT.FortWeapon = {
		seat = { 2, 1 }, name = "DShK 12.7mm",
		yawBone = "emp_yaw", pitchBone = "emp_pitch",
		yawPivot = YAW_PIVOT, pitchPivot = MOUNT,
		muzzle = Vector(33.66, -0.07, 51.19), muzzleAttachment = "muzzle",
		
		eye = Vector(-38, 0.8, 65),
		yawMin = nil, yawMax = nil,             
		pitchMin = -35, pitchMax = 35,
		traverseSpeed = 80, elevationSpeed = 55,
		
		rpm = 500,
		damage = 75, penetration = 25, heavy = true,
		spread = 0.35, force = 12,
		tracer = 5, tracerName = "Tracer",
		belt = 50, belts = 6,                   
		reloadTime = 8.4,                       
		
		sound = "common/null.wav", soundLevel = 60, soundPitch = { 100, 100 }, soundVol = 0,
		fov = 75, zoomFov = 30,
	}

