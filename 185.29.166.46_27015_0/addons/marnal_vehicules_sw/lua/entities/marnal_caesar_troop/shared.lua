-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_caesar_troop/shared.lua
ENT.VehicleCategory = "Véhicules français"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
ENT.Base = "lvs_base_wheeldrive"

ENT.PrintName = "[LVS] CAESAR châssis — Transport de troupes"

ENT.Category = "Véhicules français"

ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/c25c435d03e15d2237e740a5.mdl"

ENT.AITEAM = 2

ENT.MaxVelocity = 1050
ENT.MaxVelocityReverse = 265
ENT.MaxHealth = 1500

ENT.EngineCurve = 0.45
ENT.EngineTorque = 105
ENT.EngineIdleRPM = 2500
ENT.EngineMaxRPM = 5000

ENT.TransGears = 5
ENT.TransGearsReverse = 1

ENT.HornSound = "lvs/horn2.wav"
ENT.HornPos = Vector(155,0,65)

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
			{ pos = Vector(182.8,32.9,35.1), colorA = 150 },
			{ pos = Vector(182.8,-32.9,35.1), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(182.8,32.9,35.1), colorA = 150 },
			{ pos = Vector(182.8,-32.9,35.1), colorA = 150 },
		},
	},
	{
		Trigger = "high",
		Sprites = {
			{ pos = Vector(182.8,32.9,35.1), colorA = 150 },
			{ pos = Vector(182.8,-32.9,35.1), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(182.8,32.9,35.1), colorA = 150 },
			{ pos = Vector(182.8,-32.9,35.1), colorA = 150 },
		},
	},
	{
		Trigger = "main+brake",
		
		Sprites = {
			{ pos = Vector(-139,-37,37.2), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-139,37,37.2), colorG = 0, colorB = 0, colorA = 150 },
		}
	},
	{
		Trigger = "turnright",
		Sprites = {
			{ pos = Vector(-139,-44.5,37.2), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(181.6,-41,35.4), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(107.2,-45.4,36.85), colorG = 150, colorB = 0, colorA = 150 },
		},
	},
	{
		Trigger = "turnleft",
		Sprites = {
			{ pos = Vector(-139,44.5,37.2), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(181.6,41,35.4), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(107.2,45.4,36.85), colorG = 150, colorB = 0, colorA = 150 },
		},
	},
 { Trigger = "reverse", Sprites = {
  {pos=Vector(-139,-29.5,37.2),colorR=210,colorG=220,colorB=215,colorA=130},
  {pos=Vector(-139,29.5,37.2),colorR=210,colorG=220,colorB=215,colorA=130}
 } },
 { Trigger = "main", Sprites = {
  {pos=Vector(-47,-53.65,47.4),colorR=220,colorG=110,colorB=0,colorA=60},
  {pos=Vector(-47,53.65,47.4),colorR=220,colorG=110,colorB=0,colorA=60}
 } },
}

ENT.RandomColor={{Skin=1}}
ENT.MarnalCaesarTruck=true
ENT.SteerSpeed = 2.35
ENT.SteerReturnSpeed = 7.1
ENT.FastSteerActiveVelocity = 480
ENT.FastSteerAngleClamp = 9
ENT.ThrottleRate = 2.45
ENT.MarnalDrivingCategory = "Véhicule blindé de transport de troupe"

