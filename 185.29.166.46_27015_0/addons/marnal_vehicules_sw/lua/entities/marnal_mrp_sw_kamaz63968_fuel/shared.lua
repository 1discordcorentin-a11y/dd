-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_kamaz63968_fuel/shared.lua
ENT.VehicleCategory = "Véhicules russes"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
ENT.Base = "lvs_base_wheeldrive"

ENT.PrintName = "[LVS] Kamaz-63968 (Fuel)"

ENT.Category = "Véhicules russes"

ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/f3047942607bb8bcec768a6a.mdl"

ENT.AITEAM = 1

ENT.MaxVelocity = 950
ENT.MaxVelocityReverse = 215
ENT.MaxHealth = 1500
ENT.DSArmorIgnoreForce = 3000

ENT.EngineCurve = 0.45
ENT.EngineTorque = 116
ENT.EngineIdleRPM = 2500
ENT.EngineMaxRPM = 5000

ENT.TransGears = 5
ENT.TransGearsReverse = 1

ENT.HornSound = "lvs/horn2.wav"
ENT.HornPos = Vector(155,0,65)

function ENT:OnSetupDataTables()
	self:AddDT("Entity","User")
	self:AddDT( "Int", "FuelType" , { KeyName = "fueltype",	Edit = { type = "Int",	order = 1, min = 0, max = 3, category = "Misc"} } )
end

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
			{ pos = Vector(163,35.65,44), colorA = 150 },
			{ pos = Vector(163,-35.65,44), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(163,35.65,44), colorA = 150 },
			{ pos = Vector(163,-35.65,44), colorA = 150 },
		},
	},
	{
		Trigger = "high",
		Sprites = {
			{ pos = Vector(165.7,29.8,42), colorA = 150 },
			{ pos = Vector(165.7,-29.8,42), colorA = 150 },
			{ pos = Vector(160,-27.13,38), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(165.7,29.8,42), colorA = 150 },
			{ pos = Vector(165.7,-29.8,42), colorA = 150 },
			{ pos = Vector(160,-27.13,38), colorA = 150 },
		},
	},
	{
		Trigger = "fog",
		Sprites = {
			{ pos = Vector(157,33.7,113.7), colorA = 150 },
			{ pos = Vector(167.6,0,111.9), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(167.6,-3.43,111.9), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(167.6,3.43,111.9), colorG = 150, colorB = 0, colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(157,33.7,113.7), colorA = 150 },
		},
	},
	{
		Trigger = "brake",
		SubMaterialID = 2,
		Sprites = {
			{ pos = Vector(-120.4,-25.5,38.25), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-120.4,25.5,38.25), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-120.4,-35.4,38.25), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-120.4,35.4,38.25), colorG = 0, colorB = 0, colorA = 150 },
		}
	},
	{
		Trigger = "turnright",
		Sprites = {
			{ pos = Vector(-120.4,-38.8,38.25), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(-100.9,-45.35,42.2), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(-9.3,-45.35,42.2), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(85.75,-45.35,42.2), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(165.4,-47.15,48.55), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(165.4,-47.15,48.55), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(165.5,-29.8,43.65), colorG = 150, colorB = 0, colorA = 150 },
		},
	},
	{
		Trigger = "turnleft",
		Sprites = {
			{ pos = Vector(-120.4,38.8,38.25), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(-100.9,45.35,42.2), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(-9.3,45.35,42.2), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(85.75,45.35,42.2), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(165.5,29.8,43.65), colorG = 150, colorB = 0, colorA = 150 },
		},
	},
}
ENT.SteerSpeed = 1.95
ENT.SteerReturnSpeed = 6.0
ENT.FastSteerActiveVelocity = 445
ENT.FastSteerAngleClamp = 8
ENT.ThrottleRate = 2.05
ENT.MarnalDrivingCategory = "Camion"

