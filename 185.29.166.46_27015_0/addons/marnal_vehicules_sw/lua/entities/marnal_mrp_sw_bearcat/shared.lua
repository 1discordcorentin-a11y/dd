-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_bearcat/shared.lua
ENT.VehicleCategory = "Véhicules américains"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
ENT.Base = "lvs_base_wheeldrive"

ENT.PrintName = "[LVS] Lenco BearCat"

ENT.Category = "Véhicules américains"

ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/8e86f780bd274780d5aba6c5.mdl"

ENT.AITEAM = 2

--damage system
ENT.DSArmorIgnoreForce = 500

ENT.MaxVelocity = 1070
ENT.MaxVelocityReverse = 305
ENT.MaxHealth = 1000

ENT.EngineCurve = 0.25
ENT.EngineTorque = 125
ENT.EngineIdleRPM = 2500
ENT.EngineMaxRPM = 3000

ENT.TransGears = 5
ENT.TransGearsReverse = 1

ENT.HornSound = "sw/bearcat/horn.wav"
ENT.HornPos = Vector(150,0,60)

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
			{ pos = Vector(102,-30.4,50.75), colorA = 150 },
			{ pos = Vector(102,30.4,50.75), colorA = 150 },
			{ pos = Vector(106,-30.6,38.45), colorA = 150 },
			{ pos = Vector(106,30.6,38.45), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(102,-30.4,50.75), colorA = 150 },
			{ pos = Vector(102,30.4,50.75), colorA = 150 },
			{ pos = Vector(106,-30.6,38.45), colorA = 150 },
			{ pos = Vector(106,30.6,38.45), colorA = 150 },
		},
	},
	{
		Trigger = "high",
		Sprites = {
			{ pos = Vector(102,-30.4,50.75), colorA = 150 },
			{ pos = Vector(102,30.4,50.75), colorA = 150 },
			{ pos = Vector(106,-30.6,38.45), colorA = 150 },
			{ pos = Vector(106,30.6,38.45), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(102,-30.4,50.75), colorA = 150 },
			{ pos = Vector(102,30.4,50.75), colorA = 150 },
			{ pos = Vector(106,-30.6,38.45), colorA = 150 },
			{ pos = Vector(106,30.6,38.45), colorA = 150 },
		},
	},
	{
		Trigger = "fog",
		Sprites = {
			{ pos = Vector(39.8,-3.5,85.1), width = 35, height = 20, colorG = 0, colorB = 0, colorA = 200 },
			{ pos = Vector(39.8,-7.95,85.1), width = 35, height = 20, colorG = 0, colorB = 0, colorA = 200 },
			{ pos = Vector(39.8,-12.5,85.1), width = 35, height = 20, colorG = 0, colorB = 0, colorA = 200 },
			{ pos = Vector(39.8,-17,85.1), width = 35, height = 20, colorG = 0, colorB = 0, colorA = 200 },
			{ pos = Vector(39.8,16.6,85.1), width = 35, height = 20, colorG = 0, colorR = 0, colorA = 200 },
			{ pos = Vector(39.8,12.2,85.1), width = 35, height = 20, colorG = 0, colorR = 0, colorA = 200 },
			{ pos = Vector(39.8,7.65,85.1), width = 35, height = 20, colorG = 0, colorR = 0, colorA = 200 },
			{ pos = Vector(39.8,3.1,85.1), width = 35, height = 20, colorG = 0, colorR = 0, colorA = 200 },

			{ pos = Vector(-3.5,-40,83), width = 35, height = 20, colorG = 0, colorB = 0, colorA = 200 },
			{ pos = Vector(-3.5,40,83), width = 35, height = 20, colorG = 0, colorB = 0, colorA = 200 },
			{ pos = Vector(-8.15,-40,83), width = 35, height = 20, colorG = 0, colorB = 0, colorA = 200 },
			{ pos = Vector(-8.15,40,83), width = 35, height = 20, colorG = 0, colorB = 0, colorA = 200 },

			{ pos = Vector(-53.25,-40,83), width = 35, height = 20, colorG = 0, colorB = 0, colorA = 200 },
			{ pos = Vector(-53.25,40,83), width = 35, height = 20, colorG = 0, colorB = 0, colorA = 200 },
			{ pos = Vector(-57.8,-40,83), width = 35, height = 20, colorG = 0, colorB = 0, colorA = 200 },
			{ pos = Vector(-57.8,40,83), width = 35, height = 20, colorG = 0, colorB = 0, colorA = 200 },

			{ pos = Vector(110,-9,54.15), width = 35, height = 20, colorA = 200 },
			{ pos = Vector(110,9,54.15), width = 35, height = 20, colorA = 200 },

			{ pos = Vector(-92.6,-18.6,84.5), width = 35, height = 20, colorA = 200 },
			{ pos = Vector(-92.6,18.6,84.5), width = 35, height = 20, colorA = 200 },
		},
	},
	{
		Trigger = "brake",
		SubMaterialID = 2,
		Sprites = {
			{ pos = Vector(-91.4,30.8,36.7), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-91.4,-30.8,36.7), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-92.6,0,84.4), width = 25, height = 10, colorG = 0, colorB = 0, colorA = 150 },
		}
	},
	{
		Trigger = "turnright",
		Sprites = {
			{ pos = Vector(-91.4,-26.25,36.7), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(91.45,-45.22,46.4), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(102,-30.4,46.25), colorG = 150, colorB = 0, colorA = 150 },
		},
	},
	{
		Trigger = "turnleft",
		Sprites = {
			{ pos = Vector(-91.4,26.25,36.7), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(91.45,45.22,46.4), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(102,30.4,46.25), colorG = 150, colorB = 0, colorA = 150 },
		},
	},
}
ENT.SteerSpeed = 3.0
ENT.SteerReturnSpeed = 8.1
ENT.FastSteerActiveVelocity = 540
ENT.FastSteerAngleClamp = 11
ENT.ThrottleRate = 3.05
ENT.MarnalDrivingCategory = "Véhicule léger blindé"

