-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_merydianlfs_bo105_gunpod/shared.lua
ENT.VehicleCategory = "Véhicules allemands"
ENT.VehicleSubCategory = "Hélicoptères"
ENT.SubCategory = "Hélicoptères"
ENT.Type = "anim"
ENT.Base = "lvs_base_helicopter"
ENT.PrintName = "BO-105 PAH-1A1 Unguided"
ENT.Category = "Véhicules allemands"
ENT.Spawnable = true
ENT.MDL = "models/marnal/vehicules/mrp/23b9bf7772f8302e724b4bca.mdl"
ENT.MaxHealth = 2070
ENT.AITEAM = 2
ENT.SpawnNormalOffset = 140
ENT.MaxVelocity = 1500
ENT.EngineTorque = 250
ENT.TransGears = 5
ENT.MarnalConfig = {
	seats = {
		{
			pos = Vector(45, -14, -15),
			ang = Angle(0, -90, 10)
		},
		{
			pos = Vector(45, 14, -15)
		}
	},
	rotors = {
		{
			pos = Vector(33, 0, 70),
			ang = Angle(2, 0, 0),
			radius = 250,
			speed = -4000
		}
	},
	rotorBones = {
		{
			id = 26,
			rate = 1
		},
		{
			id = 27,
			rate = 2.5
		}
	},
	bodygroups = {
		[14] = 1,
		[15] = 1,
		[16] = 1
	},
	weapons = {
		{
			kind = "gun",
			positions = {Vector(28, 64, -25), Vector(28, -64, -25)},
			ammo = 1000,
			delay = 0.03,
			damage = 32
		},
		{
			kind = "rocket",
			positions = {Vector(28, 64, -37), Vector(28, -64, -37)},
			ammo = 6,
			delay = 0.2,
			damage = 450
		}
	},
}

include("marnal_convert/sh_vehicle.lua")
ENT.EngineSounds = {
	{
		sound = "lvs/vehicles/helicopter/loop_near.wav",
		sound_int = "lvs/vehicles/helicopter/loop_interior.wav",
		Pitch = 0,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 100,
		Volume = 1,
		VolumeMin = 0,
		VolumeMax = 1,
		SoundLevel = 100,
		UseDoppler = true,
	}
}

ENT.MarnalHelicopterHUD = true

