-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_willys_mb_30cal.lua
-- Willys mb 30cal (USA) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre car, masse 1113 kg (.def Panpito), 2 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_willys_mb_30cal", {
	L_HeadLampPos = Vector(60.5,16.1,39.0), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(60.5,-16.1,39.0), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(60.5,16.1,39.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(60.5,16.1,39.0), size = 38, color = Color(255,235,200,130) }, { pos = Vector(60.5,-16.1,39.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(60.5,-16.1,39.0), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(60.5,16.1,39.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(60.5,16.1,39.0), size = 38, color = Color(255,235,200,130) }, { pos = Vector(60.5,-16.1,39.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(60.5,-16.1,39.0), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-61.8,22.7,29.3), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-61.8,22.7,29.3), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-61.8,-22.9,29.3), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-61.8,-22.9,29.3), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-61.8,22.7,29.3), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-61.8,22.7,29.3), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-61.8,-22.9,29.3), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-61.8,-22.9,29.3), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "Willys mb 30cal (USA)",
	Model = "models/panpito/vehicules/willys_mb_30cal.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 1113,
		LightsTable = "panpito_willys_mb_30cal",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/willys_mb_30cal_roue.mdl",
		CustomWheelPosFL = Vector(50.4,27.4,17.2),
		CustomWheelPosFR = Vector(50.4,-27.4,17.2),
		CustomWheelPosRL = Vector(-36.7,27.4,17.2),
		CustomWheelPosRR = Vector(-36.7,-27.4,17.2),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 25,
		FrontWheelRadius = 16.9,
		RearWheelRadius = 16.9,
		SeatOffset = Vector(-17.0,-15.9,55.9),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-48.2,-1.1,22.8), ang = Angle(0,-90.0,0), anim = "idle_all_01" },
			{ pos = Vector(-10.3,-15.6,29.6), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 24486, FrontDamping = 2559, FrontRelativeDamping = 2559, RearHeight = 5.8, RearConstant = 28158, RearDamping = 2814, RearRelativeDamping = 2814,
		StrengthenSuspension = false,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 750, LimitRPM = 6500, PeakTorque = 40, PowerbandStart = 2200, PowerbandEnd = 6300, DifferentialGear = 0.212, Gears = {-0.12,0,0.1,0.24,0.40}, PowerBias = .5, MaxGrip = 44, GripOffset = 0, BrakePower = 40, TurnSpeed = 8, FastSteeringAngle = 10, SteeringFadeFastSpeed = 535,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 57,
		EnginePos = Vector(41.8,-3.1,28.7),
		ExhaustPositions = {
			{ pos = Vector(-17.3,-31.1,17.4), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/willys_mb/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/willys_mb/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/willys_mb/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/willys_mb/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_willys_mb_30cal", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/willys_mb_30cal.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_willys_mb_30cal"] = {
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
						ExactCaliber = "7.62",
						Sequential = false,
						Muzzles = { "w0_muzzle" },
						FireRate = 450,
						Sounds = {
							Loop = { "PANPITO_BROWNING_M19A4_LOOP" },
							Stop = { "PANPITO_BROWNING_M19A4_STOP_1", "PANPITO_BROWNING_M19A4_STOP_2", "PANPITO_BROWNING_M19A4_STOP_3" },
							Reload = { "GRED_M2HB_RELOAD" },
						},
						Spread = 0.3,
						ReloadTime = 6,
						Ammo = 250,
						MuzzleFlash = "muzzleflash_mg42_3p",
						TracerColor = "red",
						LBDH_Fx = { "flash_gun_big" },
						OnShoot = function(veh) if Panpito_Douille then Panpito_Douille(veh, "w0_douille") end end,
				},
			},
			TurretTraverseSpeed = 40,
			TurretElevationSpeed = 40,
			TraverseOffset = 0.0,
			MinTraverse = -30.0,
			MaxTraverse = 30.0,
			MinElevation = -10.0,
			MaxElevation = 45.0,
			PoseParameters = {
				Yaw = { ["w0_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w0_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	[2] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	},
	Info = { Nation = "USA", ProductionDate = "1940-1945", NumberProduced = 0, Description = "Willys mb 30cal (USA)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_willys_mb_30cal"].Seats do
	local s = gred.simfphys["panpito_willys_mb_30cal"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_willys_mb_30cal"] = Vector(-23.0,15.9,21.9)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_willys_mb_30cal", function(ent)
		if ent:GetSpawn_List() ~= "panpito_willys_mb_30cal" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

