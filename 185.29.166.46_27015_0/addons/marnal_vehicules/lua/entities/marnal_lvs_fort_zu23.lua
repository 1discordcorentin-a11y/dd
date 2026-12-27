-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_lvs_fort_zu23.lua
if SERVER then AddCSLuaFile() end
ENT.Type = "anim"
ENT.Base = "marnal_lvs_fort_base"
ENT.Spawnable = true
ENT.FortMuzzleUp = true
ENT.PrintName = "ZU-23-2"
ENT.Category = "[LVS] - Armes de fortification"
ENT.VehicleCategory = "Armes de fortification"
ENT.IconOverride = "lvs/weapons/belt.png"
ENT.MDL = "models/marnal/vehicules/rvb_emplacements/zu23_2.mdl"
ENT.FortMass = 950
ENT.MaxHealth = 900
ENT.FortSound = "rvb_emplacements/zu23/fire_01.wav"
ENT.FortGunnerModel = "models/marnal/vehicules/rvb_emplacements/zu23_2_gunner.mdl"
ENT.FortFollowYaw = true
local SEAT      = Vector(-5.97, 15.13, 24.89)    
local YAW_PIVOT = Vector(0, 0, 15.14)
local CRADLE    = Vector(18.55, -0.08, 36.11)    
ENT.FortSeat = SEAT
ENT.FortWeapon = {
		seat = { 2, 1 }, name = "ZU-23-2 23mm",
		yawBone = "emp_yaw", pitchBone = "emp_pitch",
		yawPivot = YAW_PIVOT, pitchPivot = CRADLE,
		muzzle = Vector(118.74, 0, 37.15), muzzleAttachment = "muzzle",
		barrels = {
			{ muzzle = Vector(118.74, 5.14, 37.15), attachment = "muzzle" },
			{ muzzle = Vector(118.74, -5.25, 37.15), attachment = "muzzle_r" },
		},
		eye = Vector(-12.6, 20.6, 54.4),
		yawMin = nil, yawMax = nil,
		pitchMin = -10, pitchMax = 90,
		traverseSpeed = 70, elevationSpeed = 55,
		rpm = 1000,                            
		damage = 45, penetration = 25, heavy = true,
		explosive = { damage = 30, radius = 80 },
		spread = 0.45, force = 10,
		tracer = 3, tracerName = "Tracer",
		belt = 100, belts = 4,                 
		reloadTime = 12,
		flashScale = 1.6,
		sound = "common/null.wav", soundLevel = 60, soundPitch = { 100, 100 }, soundVol = 0,
		fov = 75, zoomFov = 30,
	}

