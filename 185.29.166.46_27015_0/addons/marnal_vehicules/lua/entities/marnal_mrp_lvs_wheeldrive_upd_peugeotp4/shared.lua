-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_lvs_wheeldrive_upd_peugeotp4/shared.lua
ENT.VehicleCategory = "Véhicules français"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
ENT.Base = "lvs_base_wheeldrive"

ENT.PrintName = "Peugeot P4"

ENT.Category = "Véhicules français"


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/fce3ce7896cc1f687fe62e8e.mdl"

ENT.PhysicsMass = 2500
ENT.WheelPhysicsMass = 200

ENT.AITEAM = 2

ENT.MaxVelocity = 1160

ENT.EngineCurve = 0.25
ENT.EngineTorque = 255

ENT.SteerSpeed = 3.65
ENT.SteerReturnSpeed = 9.0

ENT.TransGears = 4
ENT.TransGearsReverse = 1

ENT.HornSound = "lvs/horn2.wav"
ENT.HornPos = Vector(40,0,35)

ENT.EngineSounds = {
	{
		sound = "lvs/vehicles/222/eng_idle_loop.wav",
		Volume = 0.5,
		Pitch = 85,
		PitchMul = 25,
		SoundLevel = 75,
		SoundType = LVS.SOUNDTYPE_IDLE_ONLY,
	},
	{
		sound = "lvs/vehicles/222/eng_loop.wav",
		Volume = 0.78,
		Pitch = 75,
		PitchMul = 65,
		SoundLevel = 75,
		UseDoppler = true,
	},
}

ENT.Lights = {
	{
		Trigger = "main",
		SubMaterialID = 2,
		Sprites = {
			[1] = {
				pos = Vector(72.78,-25.24,19.47),
				colorB = 200,
				colorA = 150,
			},
			[2] = {
				pos = Vector(72.78,25.24,19.47),
				colorB = 200,
				colorA = 150,
			},
			[3] = {
				pos = Vector(-82.49,28.4,10.08),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
			[4] = {
				pos = Vector(-82.49,-28.4,10.08),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
		},
		ProjectedTextures = {
			[1] = {
				pos = Vector(72.78,-25.24,19.47),
				ang = Angle(0,0,0),
				colorB = 200,
				colorA = 150,
				shadows = true,
			},
			[2] = {
				pos = Vector(72.78,25.24,19.47),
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
				pos = Vector(72.78,-25.24,19.47),
				colorB = 200,
				colorA = 150,
			},
			[2] = {
				pos = Vector(72.78,25.24,19.47),
				colorB = 200,
				colorA = 150,
			},
		},
		ProjectedTextures = {
			[1] = {
				pos = Vector(72.78,25.24,19.47),
				ang = Angle(0,0,0),
				colorB = 200,
				colorA = 150,
				shadows = true,
			},
			[2] = {
				pos = Vector(72.78,-25.24,19.47),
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
				pos = Vector(-82.49,28.4,10.08),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
			[2] = {
				pos = Vector(-82.49,-28.4,10.08),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
		}
	},
	{
		Trigger = "fog",
		Sprites = {
			[1] = {
				pos = Vector(72.84,-21.83,12.55),
				colorB = 200,
				colorA = 150,
			},
			[2] = {
				pos = Vector(72.84,21.83,12.55),
				colorB = 200,
				colorA = 150,
			},
		},
	},
	{
		Trigger = "reverse",
		Sprites = {
			{ pos = Vector(-82.48,-24.99,10.95), height = 25, width = 25, colorA = 150 },
			{ pos = Vector(-82.48,24.99,10.95), height = 25, width = 25, colorA = 150 },
		}
	},
	{
		Trigger = "turnright",
		Sprites = {
			{ width = 35, height = 35, pos = Vector(72.84,-25.02,12.64), colorG = 100, colorB = 0, colorA = 150 },
			{ width = 40, height = 40, pos = Vector(-82.49,-30.84,9.86), colorG = 100, colorB = 0, colorA = 150 },
		},
	},
	{
		Trigger = "turnleft",
		Sprites = {
			{ width = 35, height = 35, pos = Vector(72.84,25.02,12.64), colorG = 100, colorB = 0, colorA = 150 },
			{ width = 40, height = 40, pos = Vector(-82.49,30.84,9.86), colorG = 100, colorB = 0, colorA = 150 },
		},
	},
}

ENT.ExhaustPositions = {
	{
		pos = Vector(-73.52,-14.46,-1.22),
		ang = Angle(0,180,0),
	},
}
ENT.MaxVelocityReverse = 345
ENT.FastSteerActiveVelocity = 600
ENT.FastSteerAngleClamp = 13
ENT.ThrottleRate = 3.7
ENT.MarnalDrivingCategory = "Véhicule léger de reconnaissance"

