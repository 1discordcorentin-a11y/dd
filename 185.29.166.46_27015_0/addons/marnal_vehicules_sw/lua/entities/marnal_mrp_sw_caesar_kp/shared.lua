-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_caesar_kp/shared.lua
ENT.Base="marnal_mrp_sw_caesar"
ENT.Spawnable=true
ENT.PrintName="[LVS] Artillerie 155 — KP"
ENT.Category="Véhicules nord-coréens"
ENT.VehicleCategory=ENT.Category
ENT.SubCategory="Artillerie"
ENT.VehicleSubCategory=ENT.SubCategory
ENT.MarnalNation="kp"
ENT.MarnalSkin=8
ENT.AITEAM=1

ENT.MDL="models/marnal/vehicules/mrp/b359b16b82bcf17c43a4bd04.mdl"
ENT.MarnalSkin=2
ENT.MarnalKamazCab=true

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
ENT.MaxVelocity = 855
ENT.MaxVelocityReverse = 200
ENT.SteerSpeed = 1.7
ENT.SteerReturnSpeed = 5.5
ENT.FastSteerActiveVelocity = 420
ENT.FastSteerAngleClamp = 7
ENT.ThrottleRate = 1.85
ENT.EngineTorque = 105
ENT.MarnalDrivingCategory = "Camion d’artillerie"

