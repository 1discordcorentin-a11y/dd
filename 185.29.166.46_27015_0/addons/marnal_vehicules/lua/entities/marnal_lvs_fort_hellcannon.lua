-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_lvs_fort_hellcannon.lua
if SERVER then AddCSLuaFile() end
ENT.Type = "anim"
ENT.Base = "marnal_lvs_fort_base"
ENT.Spawnable = true
ENT.PrintName = "Hell Cannon"
ENT.Category = "[LVS] - Armes de fortification"
ENT.VehicleCategory = "Armes de fortification"
ENT.IconOverride = "lvs/weapons/belt.png"
ENT.MDL = "models/marnal/vehicules/rvb_emplacements/hellcannon.mdl"
ENT.FortMass = 120
ENT.MaxHealth = 400
ENT.FortSound = "rvb_emplacements/hellcannon/fire_01.wav"
local SEAT  = Vector(-26.06, 9.59, 0.31)
local MOUNT = Vector(-25.37, 0, 6.1)
ENT.FortSeat = SEAT
ENT.FortProjectile = {
	mode = "indirect", restElevation = 41.7, gravity = 0.643,
	minSpeed = 600, maxSpeed = 3700, layRate = 20,
	model = "models/marnal/vehicules/rvb_emplacements/hellcannon_projectile.mdl", trail = 2,
	explosive = { damage = 400, radius = 1800, fx = 9 },     
	life = 40,
}
ENT.FortRest = ENT.FortProjectile.restElevation
ENT.FortWeapon = {
		seat = { 2, 1 }, name = "Hell Cannon",
		yawBone = "emp_yaw", pitchBone = "emp_pitch",
		yawPivot = Vector(0, 0, 0), pitchPivot = MOUNT,
		muzzle = MOUNT + Vector(62.75, 0, 52.76), muzzleAttachment = "muzzle",
		eye = Vector(-30, 10, 34),
		yawMin = nil, yawMax = nil,
		
		
		pitchMin = -21.7, pitchMax = 43,
		traverseSpeed = 30, elevationSpeed = 0,
		rpm = 4,
		damage = 400, penetration = 30, heavy = true,
		spread = 0.6,
		tracer = 0,
		belt = 1, belts = 8,
		reloadTime = 14.8,
		flashScale = 3.5,
		shell = false,
		sound = "common/null.wav", soundLevel = 60, soundPitch = { 100, 100 }, soundVol = 0,
		fov = 75, zoomFov = 30,
	}

