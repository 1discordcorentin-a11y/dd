-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_ford_gpa.lua
-- Ford gpa (USA) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre car, masse 1110 kg (.def Panpito), 2 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_ford_gpa", {
	L_HeadLampPos = Vector(87.1,16.8,52.4), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(87.1,-16.8,52.4), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(87.1,16.8,52.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(87.1,16.8,52.4), size = 38, color = Color(255,235,200,130) }, { pos = Vector(87.1,-16.8,52.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(87.1,-16.8,52.4), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(87.1,16.8,52.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(87.1,16.8,52.4), size = 38, color = Color(255,235,200,130) }, { pos = Vector(87.1,-16.8,52.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(87.1,-16.8,52.4), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-94.0,23.4,52.1), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-94.0,23.4,52.1), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-94.0,-23.3,52.1), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-94.0,-23.3,52.1), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-94.0,23.4,52.1), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-94.0,23.4,52.1), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-94.0,-23.3,52.1), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-94.0,-23.3,52.1), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "Ford gpa (USA)",
	Model = "models/panpito/vehicules/ford_gpa.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 1110,
		LightsTable = "panpito_ford_gpa",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/ford_gpa_roue.mdl",
		CustomWheelPosFL = Vector(44.2,30.0,16.9),
		CustomWheelPosFR = Vector(44.2,-30.0,16.9),
		CustomWheelPosRL = Vector(-48.0,30.0,16.9),
		CustomWheelPosRR = Vector(-48.0,-30.0,16.9),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 25,
		FrontWheelRadius = 16.7,
		RearWheelRadius = 16.7,
		SeatOffset = Vector(-28.9,-18.0,63.0),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-49.9,-1.5,24.6), ang = Angle(0,-90.0,0), anim = "idle_all_01" },
			{ pos = Vector(-23.9,-19.0,33.4), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 24420, FrontDamping = 2553, FrontRelativeDamping = 2553, RearHeight = 5.8, RearConstant = 28082, RearDamping = 2808, RearRelativeDamping = 2808,
		StrengthenSuspension = false,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 750, LimitRPM = 6500, PeakTorque = 30, PowerbandStart = 2200, PowerbandEnd = 6300, DifferentialGear = 0.156, Gears = {-0.12,0,0.1,0.24,0.40}, PowerBias = .5, MaxGrip = 44, GripOffset = 0, BrakePower = 40, TurnSpeed = 8, FastSteeringAngle = 10, SteeringFadeFastSpeed = 535,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 60,
		EnginePos = Vector(34.5,-2.1,31.0),
		ExhaustPositions = {
			{ pos = Vector(66.7,-36.5,23.5), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/willys_mb/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/willys_mb/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/willys_mb/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/willys_mb/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_ford_gpa", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/ford_gpa.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_ford_gpa"] = {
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
	Info = { Nation = "USA", ProductionDate = "1940-1945", NumberProduced = 0, Description = "Ford gpa (USA)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_ford_gpa"].Seats do
	local s = gred.simfphys["panpito_ford_gpa"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_ford_gpa"] = Vector(-34.9,18.0,29.0)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_ford_gpa", function(ent)
		if ent:GetSpawn_List() ~= "panpito_ford_gpa" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

