-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_lvs_fort_mk19.lua
if SERVER then AddCSLuaFile() end
ENT.Type = "anim"
ENT.Base = "marnal_lvs_fort_base"
ENT.Spawnable = true
ENT.PrintName = "Mk 19"
ENT.Category = "[LVS] - Armes de fortification"
ENT.VehicleCategory = "Armes de fortification"
ENT.IconOverride = "lvs/weapons/belt.png"
ENT.MDL = "models/marnal/vehicules/rvb_emplacements/mk19_tripod.mdl"
ENT.FortMass = 140
ENT.MaxHealth = 450
ENT.FortSound = "rvb_emplacements/mk19/fire_01.wav"
ENT.FortGunnerModel = "models/marnal/vehicules/rvb_emplacements/mk19_tripod_gunner.mdl"
local SEAT  = Vector(-34, 0, 1.39)
local MOUNT = Vector(-0.56, 0, 20.97)     
ENT.FortSeat = SEAT
ENT.FortProjectile = {
	mode = "lob", speed = 9450, gravity = 0.643,
	model = "models/items/ar2_grenade.mdl", modelScale = 0.7, trail = 2,
	explosive = { damage = 120, radius = 220, fx = 1.2 },
	direct = 60, penetration = 50, arm = 590,
	
	spread = 2.5, speedSpread = 0.04,
}
ENT.FortWeapon = {
		seat = { 2, 1 }, name = "MK19 40mm",
		yawBone = "emp_yaw", pitchBone = "emp_pitch",
		yawPivot = MOUNT, pitchPivot = MOUNT,
		muzzle = MOUNT + Vector(24.48, 0, -0.33), muzzleAttachment = "muzzle",
		eye = Vector(-29, 1, 31),
		yawMin = -85, yawMax = 85,
		pitchMin = -35, pitchMax = 20,
		traverseSpeed = 80, elevationSpeed = 50,
		rpm = 350,
		damage = 60, penetration = 50, heavy = true,
		spread = 0.4, force = 10,
		tracer = 0,
		belt = 48, belts = 4,
		reloadTime = 9.9,
		flashScale = 1.4,
		sound = "common/null.wav", soundLevel = 60, soundPitch = { 100, 100 }, soundVol = 0,
		fov = 75, zoomFov = 35,
	}

