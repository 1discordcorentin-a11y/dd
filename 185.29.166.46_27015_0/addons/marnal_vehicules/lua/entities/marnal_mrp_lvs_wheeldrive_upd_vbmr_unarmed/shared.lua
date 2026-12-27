-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_lvs_wheeldrive_upd_vbmr_unarmed/shared.lua
ENT.VehicleCategory = "Véhicules français"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
ENT.Base = "lvs_base_wheeldrive"

ENT.PrintName = "VBMR"

ENT.Category = "Véhicules français"


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/griffon_hornet_t1_base.mdl"

ENT.CannonArmorPenetration = 3000
ENT.CannonArmorPenetration1km = 1000
ENT.ProjectileVelocityArmorPiercing = 30000

ENT.PhysicsMass = 2500
ENT.WheelPhysicsMass = 200

ENT.AITEAM = 2

ENT.MaxVelocity = 1050

ENT.EngineCurve = 0.25
ENT.EngineTorque = 220

ENT.SteerSpeed = 2.35
ENT.SteerReturnSpeed = 7.1

ENT.TransGears = 4
ENT.TransGearsReverse = 1

ENT.HornSound = "lvs/horn2.wav"
ENT.HornPos = Vector(40,0,35)

ENT.EngineSounds = {
	{
		sound = "lvs/vehicles/tom/gifu_idle.wav",
		Volume = 0.68,
		Pitch = 92,
		PitchMul = 13,
		SoundLevel = 75,
		SoundType = LVS.SOUNDTYPE_IDLE_ONLY,
	},
	{
		sound = "lvs/vehicles/tom/gifu_high.wav",
		Volume = 0.76,
		Pitch = 72,
		PitchMul = 48,
		SoundLevel = 75,
		UseDoppler = true,
	},
}

ENT.Lights = {
	{
		Trigger = "main",
		Sprites = {
			[1] = {
				pos = Vector(126.1,36.66,40.64),
				colorB = 200,
				colorA = 150,
			},
			[2] = {
				pos = Vector(126.1,-36.66,40.64),
				colorB = 200,
				colorA = 150,
			},
			[3] = {
				pos = Vector(-131.6,-35.29,36.77),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
			[4] = {
				pos = Vector(-131.6,35.29,36.77),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
		},
		ProjectedTextures = {
			[1] = {
				pos = Vector(126.1,36.66,40.64),
				ang = Angle(0,0,0),
				colorB = 200,
				colorA = 150,
				shadows = true,
			},
			[2] = {
				pos = Vector(126.1,-36.66,40.64),
				ang = Angle(0,0,0),
				colorB = 200,
				colorA = 150,
				shadows = true,
			},
		},
	},
	{
		Trigger = "high",
		Sprites = {
			[1] = {
				pos = Vector(123.4,42.24,45.34),
				colorB = 200,
				colorA = 150,
			},
			[2] = {
				pos = Vector(123.4,-42.24,45.34),
				colorB = 200,
				colorA = 150,
			},
		},
		ProjectedTextures = {
			[1] = {
				pos = Vector(123.4,42.24,45.34),
				ang = Angle(0,0,0),
				colorB = 200,
				colorA = 150,
				shadows = true,
			},
			[2] = {
				pos = Vector(123.4,-42.24,45.34),
				ang = Angle(0,0,0),
				colorB = 200,
				colorA = 150,
				shadows = true,
			},
		},
	},
	{

		Trigger = "brake",
		Sprites = {
			[1] = {
				pos = Vector(-131.6,35.29,36.77),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
			[2] = {
				pos = Vector(-131.6,-35.29,36.77),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
		}
	},
	{
		Trigger = "reverse",
		Sprites = {
			{ pos = Vector(-131.31,40.15,36.45), height = 25, width = 25, colorA = 150 },
			{ pos = Vector(-131.31,-40.15,36.45), height = 25, width = 25, colorA = 150 },
		}
	},
	{
		Trigger = "turnright",
		Sprites = {
			{ width = 35, height = 35, pos = Vector(119.04,-44.82,39.58), colorG = 100, colorB = 0, colorA = 150 },
			{ width = 40, height = 40, pos = Vector(-126.73,-47.16,35.22), colorG = 100, colorB = 0, colorA = 150 },
		},
	},
	{
		Trigger = "turnleft",
		Sprites = {
			{ width = 35, height = 35, pos = Vector(119.04,44.82,39.58), colorG = 100, colorB = 0, colorA = 150 },
			{ width = 40, height = 40, pos = Vector(-126.73,47.16,35.22), colorG = 100, colorB = 0, colorA = 150 },
		},
	},
}
ENT.ExhaustPositions = {
	{
		pos = Vector(-73.52,-14.46,-1.22),
		ang = Angle(0,180,0),
	},
}

ENT.RandomColor = {
	{
		BodyGroups = {
			[1] = 1,
		}
	},
}
ENT.MaxVelocityReverse = 265
ENT.FastSteerActiveVelocity = 480
ENT.FastSteerAngleClamp = 9
ENT.ThrottleRate = 2.45
ENT.MarnalDrivingCategory = "Véhicule blindé de transport de troupe"

