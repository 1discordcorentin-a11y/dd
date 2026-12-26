-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_kfz15.lua
-- Kfz. 15 (GER) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre camion, masse 2700 kg (.def Panpito), 4 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_kfz15", {
	L_HeadLampPos = Vector(91.8,20.6,48.2), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(91.8,-20.6,48.2), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(91.8,20.6,48.2), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(91.8,20.6,48.2), size = 38, color = Color(255,235,200,130) }, { pos = Vector(91.8,-20.6,48.2), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(91.8,-20.6,48.2), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(91.8,20.6,48.2), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(91.8,20.6,48.2), size = 38, color = Color(255,235,200,130) }, { pos = Vector(91.8,-20.6,48.2), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(91.8,-20.6,48.2), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-105.7,20.5,35.1), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-105.7,20.5,35.1), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-105.7,-20.3,35.1), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-105.7,-20.3,35.1), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-105.7,20.5,35.1), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-105.7,20.5,35.1), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-105.7,-20.3,35.1), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-105.7,-20.3,35.1), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "Kfz. 15 (GER)",
	Model = "models/panpito/vehicules/kfz15.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 2700,
		LightsTable = "panpito_kfz15",
		CustomWheels = true,
		CustomSuspensionTravel = 10,
		CustomWheelModel = "models/panpito/vehicules/kfz15_roue.mdl",
		CustomWheelPosFL = Vector(73.5,36.1,17.6),
		CustomWheelPosFR = Vector(73.5,-36.1,17.6),
		CustomWheelPosRL = Vector(-68.0,36.1,17.6),
		CustomWheelPosRR = Vector(-68.0,-36.1,17.6),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 30,
		FrontWheelRadius = 19.5,
		RearWheelRadius = 19.5,
		SeatOffset = Vector(-5.5,-14.7,69.5),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-47.9,-0.1,39.5), ang = Angle(0,-90.0,0), anim = "idle_all_01" },
			{ pos = Vector(-1.2,-15.6,40.9), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-53.4,13.2,39.3), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-53.4,-14.3,39.2), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 59400, FrontDamping = 6209, FrontRelativeDamping = 6209, RearHeight = 5.8, RearConstant = 68310, RearDamping = 6829, RearRelativeDamping = 6829,
		StrengthenSuspension = false,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 600, LimitRPM = 4000, PeakTorque = 106, PowerbandStart = 1200, PowerbandEnd = 3600, DifferentialGear = 0.289, Gears = {-0.1,0,0.08,0.16,0.26,0.36}, PowerBias = -0.3, MaxGrip = 70, GripOffset = 0, BrakePower = 60, TurnSpeed = 5, FastSteeringAngle = 8, SteeringFadeFastSpeed = 400,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 100,
		EnginePos = Vector(68.7,0.0,43.0),
		ExhaustPositions = {
			{ pos = Vector(-93.4,-30.4,24.4), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/blitz/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/blitz/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/blitz/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/blitz/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_kfz15", V)

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_kfz15"] = {
	Seats = {
	[0] = { ArcadeMode = { FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,10) } },
	[1] = {
		ArcadeMode = {
			FirstPersonViewPos = Vector(0,0,0),
			ThirdPersonViewPos = Vector(0,0,50),
			MuzzleAttachment = "w0_muzzle",
			ViewAttachment = "w0_vue",
			LocalView = false,
			Outside = true,
			Primary = {
				{
						Type = "MG",
						Caliber = "wac_base_7mm",
						ModuleID = 0,
						ExactCaliber = "7.92",
						Sequential = false,
						Muzzles = { "w0_muzzle" },
						FireRate = 600,
						Sounds = {
							Loop = { "PANPITO_MG34_LOOP" },
							Stop = { "PANPITO_MG34_STOP_1", "PANPITO_MG34_STOP_2", "PANPITO_MG34_STOP_3" },
							Reload = { "GRED_M2HB_RELOAD" },
						},
						Spread = 0.3,
						ReloadTime = 5,
						Ammo = 250,
						MuzzleFlash = "muzzleflash_mg42_3p",
						TracerColor = "green",
						LBDH_Fx = { "flash_gun_big" },
						OnShoot = function(veh) if Panpito_Douille then Panpito_Douille(veh, "w0_douille") end end,
				},
			},
			TurretTraverseSpeed = 40,
			TurretElevationSpeed = 40,
			TraverseOffset = 0.0,
			MinTraverse = -25.9,
			MaxTraverse = 25.9,
			MinElevation = -5.0,
			MaxElevation = 55.0,
			PoseParameters = {
				Yaw = { ["w0_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w0_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	[2] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[3] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[4] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	},
	Info = { Nation = "Germany", ProductionDate = "1940-1945", NumberProduced = 0, Description = "Kfz. 15 (GER)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_kfz15"].Seats do
	local s = gred.simfphys["panpito_kfz15"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_kfz15"] = Vector(-11.5,14.7,35.5)
	if not LBDH_PlacerConducteur then
		function LBDH_PlacerConducteur(ent)
			local pos = IsValid(ent) and ent.GetSpawn_List and LBDH_SiegesConducteur[ent:GetSpawn_List()]
			if not pos then return end
			local siege = ent:GetDriverSeat()
			if not IsValid(siege) then return end
			siege:SetParent(nil)
			siege:SetParent(ent, 0)
			siege:SetLocalPos(pos)
			siege:SetLocalAngles(Angle(0, -90, 0))
		end
	end
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_kfz15", function(ent)
		if ent:GetSpawn_List() ~= "panpito_kfz15" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

