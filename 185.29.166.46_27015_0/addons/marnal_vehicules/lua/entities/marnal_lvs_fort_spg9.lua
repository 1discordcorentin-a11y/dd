-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_lvs_fort_spg9.lua
if SERVER then AddCSLuaFile() end
ENT.Type = "anim"
ENT.Base = "marnal_lvs_fort_base"
ENT.Spawnable = true
ENT.FortMuzzleUp = true
ENT.PrintName = "SPG-9"
ENT.Category = "[LVS] - Armes de fortification"
ENT.VehicleCategory = "Armes de fortification"
ENT.IconOverride = "lvs/weapons/belt.png"
ENT.MDL = "models/marnal/vehicules/rvb_emplacements/spg9_tripod.mdl"
ENT.FortMass = 64
ENT.MaxHealth = 350
ENT.FortSound = "rvb_emplacements/spg9/fire_01.wav"
ENT.FortGunnerModel = "models/marnal/vehicules/rvb_emplacements/spg9_tripod_gunner.mdl"
local SEAT  = Vector(-6.48, 10.62, 0)
local MOUNT = Vector(-10.51, 0, 25.09)
local BACKBLAST = { dist = 150, radius = 150, damage = 60 }
ENT.FortSeat = SEAT
ENT.FortWeapon = {
		seat = { 2, 1 }, name = "SPG-9 73mm",
		yawBone = "emp_yaw", pitchBone = "emp_pitch",
		yawPivot = MOUNT, pitchPivot = MOUNT,
		muzzle = MOUNT + Vector(57.71, -0.16, 5), muzzleAttachment = "muzzle",
		eye = Vector(-3, 7, 36),
		yawMin = -35, yawMax = 35,
		pitchMin = -10, pitchMax = 10,
		traverseSpeed = 40, elevationSpeed = 25,
		rpm = 10,
		damage = 400, penetration = 400, heavy = true,
		spread = 0.15,
		tracer = 0,
		belt = 1, belts = 6,
		reloadTime = 6.4, ammoSwitchTime = 6.4,
		flashScale = 2.5,
		shell = false,                         
		
		
		cannon = true, fxScale = 0.7,
		sound = "common/null.wav", soundLevel = 60, soundPitch = { 100, 100 }, soundVol = 0,
		fov = 70, zoomFov = 20,
		ammo = {
			{ name = "PG-9 HEAT", damage = 400, penetration = 400, heat = true, belt = 1, belts = 4,
			  projectile = { mode = "direct", speed = 17000, gravity = 0.643, trail = 1,
			                 model = "models/weapons/w_missile_closed.mdl", modelScale = 0.8,
			                 direct = 600, heat = true, penetration = 400,
			                 explosive = { damage = 80, radius = 140, fx = 1.4 }, arm = 300,
			                 backblast = BACKBLAST } },
			{ name = "OG-9 FRAG", damage = 160, penetration = 20, belt = 1, belts = 4,
			  explosive = { damage = 160, radius = 380 },
			  projectile = { mode = "direct", speed = 12000, gravity = 0.643, trail = 1,
			                 model = "models/weapons/w_missile_closed.mdl", modelScale = 0.8,
			                 direct = 80, explosive = { damage = 170, radius = 400, fx = 2 }, arm = 300,
			                 backblast = BACKBLAST } },
		},
	}

