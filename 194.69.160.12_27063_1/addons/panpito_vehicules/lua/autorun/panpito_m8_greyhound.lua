-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_m8_greyhound.lua
-- M8 greyhound (USA) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre blinde, masse 7890 kg (.def Panpito), 10 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_m8_greyhound", {
	L_HeadLampPos = Vector(98.9,27.1,59.0), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(98.9,-22.1,59.0), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(98.9,27.1,59.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(98.9,27.1,59.0), size = 38, color = Color(255,235,200,130) }, { pos = Vector(98.9,-22.1,59.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(98.9,-22.1,59.0), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(98.9,27.1,59.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(98.9,27.1,59.0), size = 38, color = Color(255,235,200,130) }, { pos = Vector(98.9,-22.1,59.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(98.9,-22.1,59.0), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-108.6,33.2,60.6), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-108.6,33.2,60.6), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-108.6,-28.1,60.6), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-108.6,-28.1,60.6), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-108.6,33.2,60.6), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-108.6,33.2,60.6), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-108.6,-28.1,60.6), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-108.6,-28.1,60.6), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "M8 greyhound (USA)",
	Model = "models/panpito/vehicules/m8_greyhound.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 7890,
		LightsTable = "panpito_m8_greyhound",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/m8_greyhound_roue.mdl",
		CustomWheelPosFL = Vector(70.0,48.0,23.1),
		CustomWheelPosFR = Vector(70.0,-42.9,23.1),
		CustomWheelPosRL = Vector(-79.3,48.0,23.1),
		CustomWheelPosRR = Vector(-79.3,-42.9,23.1),
		CustomWheelPosML = Vector(-23.9,48.0,23.1),
		CustomWheelPosMR = Vector(-23.9,-42.9,23.1),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 28,
		FrontWheelRadius = 24.1,
		RearWheelRadius = 24.1,
		SeatOffset = Vector(45.1,-16.8,57.7),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-5.9,18.0,34.5), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-58.5,3.2,61.9), ang = Angle(0,-90.0,0), anim = "idle_all_01" },
			{ pos = Vector(56.6,-12.6,29.5), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-6.3,-9.0,61.2), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-33.5,48.1,63.3), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-26.3,-42.4,63.4), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-65.5,40.1,63.9), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-60.4,-21.9,70.4), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-95.0,48.1,60.6), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-102.9,-18.4,60.3), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 173580, FrontDamping = 18147, FrontRelativeDamping = 18147, RearHeight = 5.8, RearConstant = 199616, RearDamping = 19961, RearRelativeDamping = 19961,
		StrengthenSuspension = true,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 650, LimitRPM = 4200, PeakTorque = 112, PowerbandStart = 1200, PowerbandEnd = 3800, DifferentialGear = 0.258, Gears = {-0.1,0,0.08,0.15,0.24,0.34}, PowerBias = -0.2, MaxGrip = 80, GripOffset = 0, BrakePower = 70, TurnSpeed = 4, FastSteeringAngle = 8, SteeringFadeFastSpeed = 400,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 200,
		EnginePos = Vector(-81.5,2.5,44.8),
		ExhaustPositions = {
			{ pos = Vector(-104.1,-35.4,54.1), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/m8_greyhound/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/m8_greyhound/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/m8_greyhound/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/m8_greyhound/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_m8_greyhound", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/m8_greyhound.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_m8_greyhound"] = {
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
						AutoLoader = true,
						Type = "Cannon",
						ExactType = "M6",
						ExactCaliber = "37",
						ReloadTime = 1.5,
						Sequential = false,
						ModuleID = 0,
						Sounds = {
							Shoot = { "PANPITO_37MM_TIR_1", "PANPITO_37MM_TIR_2", "PANPITO_37MM_TIR_3" },
							ShootInside = { "PANPITO_37MM_INT_1", "PANPITO_37MM_INT_2", "PANPITO_37MM_INT_3" },
							Reload = { "sherman_reload" },
						},
						MuzzleFlash = "gred_arti_muzzle_blast_alt",
						Muzzles = { "w0_muzzle" },
						ShellTypes = { {
							Caliber = 37,
							ShellType = "HE",
							ExactShellType = "HE-T M54",
							MuzzleVelocity = 650,
							Mass = 0.55,
							TNTEquivalent = 0.108,
							DamageAdd = -100,
							TracerColor = "red",
							ForceDragCoef = true,
						}, {
							Caliber = 37,
							ShellType = "APHE",
							ExactShellType = "AP-T M59",
							MuzzleVelocity = 620,
							Mass = 0.62,
							TNTEquivalent = 0.043,
							LinearPenetration = 25,
							DamageAdd = -1116,
							TracerColor = "red",
							ForceDragCoef = true,
						} },
						MaxAmmo = 80,
						RecoilForce = 5000,
						ShootAnimation = "tir_w0",
					},
			},
				Secondary = {
						Type = "MG",
						Caliber = "wac_base_7mm",
						ModuleID = 1,
						ExactCaliber = "7.62",
						Sequential = false,
						Muzzles = { "w0_coax" },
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
					},
			TurretTraverseSpeed = 20,
			TurretElevationSpeed = 25,
			TurretTraverseSound = "panpito/armes/affut/canon_petit_lacet.wav",
			TurretElevationSound = "panpito/armes/affut/canon_petit_hausse.wav",
			TurretTraverseSoundPitch = 100, TurretTraverseSoundLevel = 80, TurretElevationSoundPitch = 100, TurretElevationSoundLevel = 80,
			TraverseOffset = 0.0,
			MinTraverse = -180.0,
			MaxTraverse = 180.0,
			MinElevation = -10.0,
			MaxElevation = 20.0,
			PoseParameters = {
				Yaw = { ["w0_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w0_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	[2] = {
		ArcadeMode = {
			FirstPersonViewPos = Vector(0,0,0),
			ThirdPersonViewPos = Vector(0,0,50),
			MuzzleAttachment = "w1_muzzle",
			ViewAttachment = "w1_vue",
			LocalView = false,
			Outside = true,
			Primary = {
				{
						Type = "MG",
						Caliber = "wac_base_12mm",
						ModuleID = 0,
						ExactCaliber = "12.7",
						Sequential = false,
						Muzzles = { "w1_muzzle" },
						FireRate = 550,
						Sounds = {
							Loop = { "PANPITO_BROWNING_M2_LOOP" },
							Stop = { "PANPITO_BROWNING_M2_STOP_1", "PANPITO_BROWNING_M2_STOP_2", "PANPITO_BROWNING_M2_STOP_3" },
							Reload = { "GRED_M2HB_RELOAD" },
						},
						Spread = 0.3,
						ReloadTime = 10,
						Ammo = 200,
						MuzzleFlash = "muzzleflash_mg42_3p",
						TracerColor = "red",
						LBDH_Fx = { "flash_gun_hmg_m2hb" },
						OnShoot = function(veh) if Panpito_Douille then Panpito_Douille(veh, "w1_douille") end end,
				},
			},
			TurretTraverseSpeed = 40,
			TurretElevationSpeed = 40,
			TraverseOffset = 0.0,
			MinTraverse = -22.4,
			MaxTraverse = 22.4,
			MinElevation = -20.0,
			MaxElevation = 35.0,
			PoseParameters = {
				Yaw = { ["w1_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w1_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	[3] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[4] = { ArcadeMode = { Attachment = "siege_charger", LocalView = false, Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[5] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[6] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[7] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[8] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[9] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[10] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	},
	Info = { Nation = "USA", ProductionDate = "1940-1945", NumberProduced = 0, Description = "M8 greyhound (USA)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_m8_greyhound"].Seats do
	local s = gred.simfphys["panpito_m8_greyhound"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_m8_greyhound"] = Vector(39.1,16.8,23.7)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_m8_greyhound", function(ent)
		if ent:GetSpawn_List() ~= "panpito_m8_greyhound" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

