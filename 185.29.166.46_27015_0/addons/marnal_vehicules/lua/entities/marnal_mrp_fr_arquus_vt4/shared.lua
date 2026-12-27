-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_fr_arquus_vt4/shared.lua
ENT.VehicleCategory = "Véhicules français"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
ENT.Type = "anim"
ENT.Base = "lvs_base_wheeldrive"
ENT.PrintName = "Arquus VT4"
ENT.Category = "Véhicules français"
ENT.Spawnable = true
ENT.MDL = "models/marnal/vehicules/mrp/5ea794597a735c018d28341f.mdl"
ENT.MaxHealth = 1000
ENT.AITEAM = 2
ENT.SpawnNormalOffset = 60
ENT.MaxVelocity = 1280
ENT.EngineTorque = 168
ENT.TransGears = 5
ENT.EngineSounds = {
    {
        sound = "lvs/vehicles/222/eng_idle_loop.wav",
        SoundType = LVS.SOUNDTYPE_IDLE_ONLY,
        SoundLevel = 75,
        Volume = 0.55,
        Pitch = 88,
        PitchMul = 22,
    },
    {
        sound = "lvs/vehicles/222/eng_loop.wav",
        SoundLevel = 78,
        Volume = 0.65,
        Pitch = 79,
        PitchMul = 45,
    },
}

ENT.MarnalConfig = {
	seats = {
		{
			pos = Vector(-3.5, 17.31, 23.94),
			ang = Angle(0, 270, 0),
			exit = Vector(5.3, 86.1, 0.0)
		},
		{
			pos = Vector(0.53, -18.69, 24.99),
			ang = Angle(0, 270, 0),
			exit = Vector(5.3, -86.1, 0.0)
		},
		{
			pos = Vector(-34.65, 15.23, 26.04),
			ang = Angle(0, 270, 0),
			exit = Vector(-29.4, 86.1, 0.0)
		},
		{
			pos = Vector(-34.65, -15.86, 26.04),
			ang = Angle(0, 270, 0),
			exit = Vector(-29.4, -86.1, 0.0)
		},
		{
			pos = Vector(-34.65, -0.32, 26.04),
			ang = Angle(0, 270, 0),
			exit = Vector(-29.4, 86.1, 0.0)
		}
	},
	-- Hardpoints scaled by 1.05, matching the source VT4 model.
	axles = {
		{
			steer = 35,
			rearSteer = false,
			wheels = {
				{
					pos = Vector(70.35, 30.87, 24.99),
					mdl = "models/marnal/vehicules/mrp/d0647a7256710f71586c0b8c.mdl",
					mdl_ang = Angle(0, 90, 0),
					radius = 16.065
				},
				{
					pos = Vector(70.35, -33.915, 24.99),
					mdl = "models/marnal/vehicules/mrp/d0647a7256710f71586c0b8c.mdl",
					mdl_ang = Angle(0, 270, 0),
					radius = 16.065
				}
			}
		},
		{
			steer = 0,
			rearSteer = false,
			suspension = {Height=11, MaxTravel=14, ControlArmLength=25, SpringConstant=40000, SpringDamping=2500, SpringRelativeDamping=2500},
			wheels = {
				{
					pos = Vector(-47.67, 30.87, 24.99),
					mdl = "models/marnal/vehicules/mrp/d0647a7256710f71586c0b8c.mdl",
					mdl_ang = Angle(0, 90, 0),
					radius = 16.065
				},
				{
					pos = Vector(-47.67, -33.915, 24.99),
					mdl = "models/marnal/vehicules/mrp/d0647a7256710f71586c0b8c.mdl",
					mdl_ang = Angle(0, 270, 0),
					radius = 16.065
				}
			}
		}
	},
	suspension = {
		Height = 8,
		MaxTravel = 12,
		ControlArmLength = 25,
		SpringConstant = 40000,
		SpringDamping = 2500,
		SpringRelativeDamping = 2500
	},
	weapons = {},
}

include("marnal_glide/sh_vehicle.lua")
ENT.MaxVelocityReverse = 345
ENT.SteerSpeed = 3.65
ENT.SteerReturnSpeed = 9.0
ENT.FastSteerActiveVelocity = 600
ENT.FastSteerAngleClamp = 13
ENT.ThrottleRate = 3.7
ENT.MarnalDrivingCategory = "Véhicule léger de reconnaissance"

