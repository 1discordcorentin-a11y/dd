-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_lfs_grdn_sa341f/shared.lua
ENT.VehicleCategory = "Véhicules français"
ENT.VehicleSubCategory = "Hélicoptères"
ENT.SubCategory = "Hélicoptères"
ENT.Type = "anim"
ENT.Base = "lvs_base_helicopter"
ENT.PrintName = "Aérospatiale SA 341F Gazelle — France"
ENT.Category = "Véhicules français"
ENT.Spawnable = true
ENT.MDL = "models/marnal/vehicules/mrp/gazelle/fr.mdl"
ENT.MaxHealth = 1500
ENT.AITEAM = 2
ENT.SpawnNormalOffset = 140
ENT.MaxVelocity = 1500
ENT.EngineTorque = 250
ENT.TransGears = 5
ENT.MarnalConfig = {
	seats = {
		{
			pos = Vector(92, -30, 35),
			ang = Angle(0, -90, 0)
		},
		{
			pos = Vector(92, 6, 35)
		}
	},
	rotors = {
		{
			pos = Vector(0, 0, 139.713),
			ang = Angle(2, 0, 0),
			radius = 250,
			speed = -4000
		}
	},
	rotorBones = {
		{
			name = "rotor",
			rate = -1
		},
		{
			name = "rotor2",
			rate = 1
		}
	},
	loadouts = {
		[1] = {
			bodygroups = {
				[1] = 1,
				[2] = 0,
				[3] = 0,
				[4] = 1,
				[5] = 0,
				[6] = 0
			},
			weapons = {
				{
					kind = "gun",
					positions = {Vector(160, -69, 27)},
					ammo = 1000,
					delay = 0.08,
					damage = 50
				},
				{
					kind = "rocket",
					positions = {Vector(-2.73544, 63.9257, 36.0828), Vector(-2.73544, 67.8066, 36.0828), Vector(-2.18786, 65.8876, 32.7604), Vector(-2.18786, 69.7685, 32.7604), Vector(-2.18786, 61.9637, 32.7604), Vector(-1.63792, 63.9257, 29.4237), Vector(-1.63792, 67.8066, 29.4237)},
					ammo = 7,
					delay = 0.5,
					damage = 800
				}
			}
		},
		[2] = {
			bodygroups = {
				[1] = 0,
				[2] = 1,
				[3] = 1,
				[4] = 0,
				[5] = 1,
				[6] = 0
			},
			weapons = {
				{
					kind = "gun",
					positions = {Vector(160, -69, 27)},
					ammo = 1000,
					delay = 0.08,
					damage = 50
				},
				{
					kind = "missile",
					positions = {Vector(8.59367, 56.2817, 52.7341), Vector(8.59367, 69.7678, 52.7341)},
					ammo = 2,
					delay = 0.5,
					damage = 800,
					aim = true
				}
			}
		},
		[3] = {
			bodygroups = {
				[1] = 0,
				[2] = 1,
				[3] = 1,
				[4] = 0,
				[5] = 1,
				[6] = 0
			},
			weapons = {
				{
					kind = "gun",
					positions = {Vector(160, -69, 27)},
					ammo = 1000,
					delay = 0.08,
					damage = 50
				},
				{
					kind = "missile",
					positions = {Vector(8.59367, 56.2817, 52.7341), Vector(8.59367, 69.7678, 52.7341)},
					ammo = 2,
					delay = 0.5,
					damage = 800,
					aim = true
				}
			}
		}
	},
	weapons = {
		{
			kind = "gun",
			positions = {Vector(160, -69, 27)},
			ammo = 1000,
			delay = 0.1,
			damage = 35
		},
		{
			kind = "rocket",
			positions = {Vector(20, 65, 20), Vector(20, -65, 20)},
			ammo = 7,
			delay = 0.6,
			damage = 800,
			aim = true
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

