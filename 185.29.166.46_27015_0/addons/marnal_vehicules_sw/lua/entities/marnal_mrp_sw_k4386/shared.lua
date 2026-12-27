-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_k4386/shared.lua
ENT.VehicleCategory = "Véhicules russes"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
ENT.Base = "lvs_base_wheeldrive"

ENT.PrintName = "[LVS] K-4386"

ENT.Category = "Véhicules russes"

ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/95015c4aa4cd8d3aa343053f.mdl"

ENT.AITEAM = 1

--damage system
ENT.DSArmorIgnoreForce = 500

ENT.MaxVelocity = 1170
ENT.MaxVelocityReverse = 305
ENT.MaxHealth = 1000

ENT.EngineCurve = 0.25
ENT.EngineTorque = 100
ENT.EngineIdleRPM = 1500
ENT.EngineMaxRPM = 3000

ENT.TransGears = 5
ENT.TransGearsReverse = 1

ENT.HornSound = "lvs/horn2.wav"
ENT.HornPos = Vector(123.5,0,56.4)

ENT.EngineSounds = {
	{
		sound = "lvs/vehicles/222/eng_idle_loop.wav",
		Volume = 0.5,
		Pitch = 65,
		PitchMul = 25,
		SoundLevel = 75,
		SoundType = LVS.SOUNDTYPE_IDLE_ONLY,
	},
	{
		sound = "lvs/vehicles/222/eng_loop.wav",
		Volume = 1,
		Pitch = 50,
		PitchMul = 100,
		SoundLevel = 75,
		UseDoppler = true,
	},
}

ENT.Lights = {
	{
		Trigger = "main",
		Sprites = {
			{ pos = Vector(114.9,37.6,59.25), colorA = 150 },
			{ pos = Vector(114.9,-37.6,59.25), colorA = 150 },

		},
		ProjectedTextures = {
			{ pos = Vector(114.9,37.6,59.25), colorA = 150 },
			{ pos = Vector(114.9,-37.6,59.25), colorA = 150 },
		},
	},
	{
		Trigger = "high",
		Sprites = {
			{ pos = Vector(119.2,30,58.5), colorA = 150 },
			{ pos = Vector(119.2,-30,58.5), colorA = 150 },
			{ pos = Vector(121.1,34.33,40.5), colorA = 150 },
			{ pos = Vector(121.1,-34.33,40.5), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(119.2,30,58.5), colorA = 150 },
			{ pos = Vector(119.2,-30,58.5), colorA = 150 },
			{ pos = Vector(121.1,34.33,40.5), colorA = 150 },
			{ pos = Vector(121.1,-34.33,40.5), colorA = 150 },
		},
	},
	{
		Trigger = "main+high",
		Sprites = {
			{ pos = Vector(121.1,34.33,40.5), colorA = 150 },
			{ pos = Vector(121.1,-34.33,40.5), colorA = 150 },
			{ pos = Vector(114.9,37.6,59.25), colorA = 150 },
			{ pos = Vector(114.9,-37.6,59.25), colorA = 150 },
			{ pos = Vector(119.2,30,58.5), colorA = 150 },
			{ pos = Vector(119.2,-30,58.5), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(121.1,34.33,40.5), colorA = 150 },
			{ pos = Vector(121.1,-34.33,40.5), colorA = 150 },
			{ pos = Vector(114.9,37.6,59.25), colorA = 150 },
			{ pos = Vector(114.9,-37.6,59.25), colorA = 150 },
			{ pos = Vector(119.2,30,58.5), colorA = 150 },
			{ pos = Vector(119.2,-30,58.5), colorA = 150 },
		},
	},
}
ENT.SteerSpeed = 3.0
ENT.SteerReturnSpeed = 8.1
ENT.FastSteerActiveVelocity = 540
ENT.FastSteerAngleClamp = 11
ENT.ThrottleRate = 3.05
ENT.MarnalDrivingCategory = "Véhicule léger blindé"

