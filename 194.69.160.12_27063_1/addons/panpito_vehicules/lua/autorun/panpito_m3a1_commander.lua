-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_m3a1_commander.lua
-- M3A1 commander (USA) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre blinde, masse 5670 kg (.def Panpito), 9 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_m3a1_commander", {
	L_HeadLampPos = Vector(89.2,34.1,55.0), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(89.2,-34.2,55.0), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(89.2,34.1,55.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(89.2,34.1,55.0), size = 38, color = Color(255,235,200,130) }, { pos = Vector(89.2,-34.2,55.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(89.2,-34.2,55.0), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(89.2,34.1,55.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(89.2,34.1,55.0), size = 38, color = Color(255,235,200,130) }, { pos = Vector(89.2,-34.2,55.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(89.2,-34.2,55.0), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-123.6,33.6,39.4), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-123.6,33.6,39.4), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-123.6,-33.9,39.4), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-123.6,-33.9,39.4), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-123.6,33.6,39.4), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-123.6,33.6,39.4), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-123.6,-33.9,39.4), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-123.6,-33.9,39.4), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "M3A1 commander (USA)",
	Model = "models/panpito/vehicules/m3a1_commander.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 5670,
		LightsTable = "panpito_m3a1_commander",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/m3a1_commander_roue.mdl",
		CustomWheelPosFL = Vector(77.6,36.8,19.8),
		CustomWheelPosFR = Vector(77.6,-36.9,19.8),
		CustomWheelPosRL = Vector(-66.7,36.8,19.8),
		CustomWheelPosRR = Vector(-66.7,-36.9,19.8),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 28,
		FrontWheelRadius = 21.2,
		RearWheelRadius = 21.2,
		SeatOffset = Vector(-10.1,-20.5,69.3),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-31.4,-5.7,37.1), ang = Angle(0,-90.0,0), anim = "idle_all_01" },
			{ pos = Vector(-81.2,-1.1,26.9), ang = Angle(0,-270.0,0), anim = "idle_all_01" },
			{ pos = Vector(-5.7,-21.2,39.7), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-64.0,31.2,52.6), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-64.0,-31.2,52.6), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-86.0,31.2,52.6), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-86.0,-31.2,52.6), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-101.7,16.0,41.7), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-101.7,-16.0,41.7), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 124740, FrontDamping = 13040, FrontRelativeDamping = 13040, RearHeight = 5.8, RearConstant = 143451, RearDamping = 14344, RearRelativeDamping = 14344,
		StrengthenSuspension = true,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 650, LimitRPM = 4200, PeakTorque = 104, PowerbandStart = 1200, PowerbandEnd = 3800, DifferentialGear = 0.241, Gears = {-0.1,0,0.08,0.15,0.24,0.34}, PowerBias = -0.2, MaxGrip = 80, GripOffset = 0, BrakePower = 70, TurnSpeed = 4, FastSteeringAngle = 8, SteeringFadeFastSpeed = 400,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 110,
		EnginePos = Vector(50.8,-3.1,42.4),
		ExhaustPositions = {
			{ pos = Vector(-35.9,-38.4,20.8), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/m8_greyhound/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/m8_greyhound/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/m8_greyhound/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/m8_greyhound/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_m3a1_commander", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/m3a1_commander.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_m3a1_commander"] = {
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
						Caliber = "wac_base_12mm",
						ModuleID = 0,
						ExactCaliber = "12.7",
						Sequential = false,
						Muzzles = { "w0_muzzle" },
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
						OnShoot = function(veh) if Panpito_Douille then Panpito_Douille(veh, "w0_douille") end end,
				},
			},
			TurretTraverseSpeed = 40,
			TurretElevationSpeed = 40,
			TraverseOffset = 0.0,
			MinTraverse = -20.9,
			MaxTraverse = 20.9,
			MinElevation = -15.0,
			MaxElevation = 35.0,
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
						Caliber = "wac_base_7mm",
						ModuleID = 0,
						ExactCaliber = "7.62",
						Sequential = false,
						Muzzles = { "w1_muzzle" },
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
						OnShoot = function(veh) if Panpito_Douille then Panpito_Douille(veh, "w1_douille") end end,
				},
			},
			TurretTraverseSpeed = 40,
			TurretElevationSpeed = 40,
			TraverseOffset = -180.0,
			MinTraverse = -30.0,
			MaxTraverse = 30.0,
			MinElevation = -15.0,
			MaxElevation = 35.0,
			PoseParameters = {
				Yaw = { ["w1_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w1_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	[3] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[4] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[5] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[6] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[7] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[8] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[9] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	},
	Info = { Nation = "USA", ProductionDate = "1940-1945", NumberProduced = 0, Description = "M3A1 commander (USA)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_m3a1_commander"].Seats do
	local s = gred.simfphys["panpito_m3a1_commander"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_m3a1_commander", "porte_conducteur", nil, { [4] = true, [5] = true, [6] = true, [7] = true, [8] = true, [9] = true, [10] = true }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_m3a1_commander", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_m3a1_commander", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_m3a1_commander"] = Vector(-16.1,20.5,35.3)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_m3a1_commander", function(ent)
		if ent:GetSpawn_List() ~= "panpito_m3a1_commander" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

