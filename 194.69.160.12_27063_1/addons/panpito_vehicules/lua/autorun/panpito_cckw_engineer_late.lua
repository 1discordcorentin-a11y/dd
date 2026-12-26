-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_cckw_engineer_late.lua
-- Cckw engineer late (USA) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre camion, masse 4160 kg (.def Panpito), 1 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_cckw_engineer_late", {
	L_HeadLampPos = Vector(112.0,20.5,56.4), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(112.0,-20.5,56.4), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(112.0,20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(112.0,20.5,56.4), size = 38, color = Color(255,235,200,130) }, { pos = Vector(112.0,-20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(112.0,-20.5,56.4), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(112.0,20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(112.0,20.5,56.4), size = 38, color = Color(255,235,200,130) }, { pos = Vector(112.0,-20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(112.0,-20.5,56.4), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-133.9,37.5,56.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-133.9,37.5,56.5), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-133.9,-37.6,56.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-133.9,-37.6,56.5), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-133.9,37.5,56.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-133.9,37.5,56.5), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-133.9,-37.6,56.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-133.9,-37.6,56.5), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "Cckw engineer late (USA)",
	Model = "models/panpito/vehicules/cckw_engineer_late.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 4160,
		LightsTable = "panpito_cckw_engineer_late",
		CustomWheels = true,
		CustomSuspensionTravel = 10,
		CustomWheelModel = "models/panpito/vehicules/cckw_engineer_late_roue.mdl",
		CustomWheelPosFL = Vector(91.8,35.5,22.9),
		CustomWheelPosFR = Vector(91.8,-35.5,22.9),
		CustomWheelPosRL = Vector(-94.5,34.2,22.9),
		CustomWheelPosRR = Vector(-94.5,-34.2,22.9),
		CustomWheelPosML = Vector(-46.2,34.2,22.9),
		CustomWheelPosMR = Vector(-46.2,-34.2,22.9),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 30,
		FrontWheelRadius = 21.2,
		RearWheelRadius = 21.5,
		SeatOffset = Vector(14.7,-13.0,81.4),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(19.2,-11.1,52.5), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 91520, FrontDamping = 9568, FrontRelativeDamping = 9568, RearHeight = 5.8, RearConstant = 105247, RearDamping = 10524, RearRelativeDamping = 10524,
		StrengthenSuspension = true,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 600, LimitRPM = 4000, PeakTorque = 87, PowerbandStart = 1200, PowerbandEnd = 3600, DifferentialGear = 0.237, Gears = {-0.1,0,0.08,0.16,0.26,0.36}, PowerBias = -0.3, MaxGrip = 70, GripOffset = 0, BrakePower = 60, TurnSpeed = 5, FastSteeringAngle = 8, SteeringFadeFastSpeed = 400,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 150,
		EnginePos = Vector(84.2,-0.7,48.3),
		ExhaustPositions = {
			{ pos = Vector(-24.9,36.3,35.3), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/wc51/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/wc51/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/wc51/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/wc51/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_cckw_engineer_late", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/cckw_engineer_late.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_cckw_engineer_late"] = {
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
			MinTraverse = -180.0,
			MaxTraverse = 180.0,
			MinElevation = -10.0,
			MaxElevation = 30.0,
			PoseParameters = {
				Yaw = { ["w0_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w0_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	},
	Info = { Nation = "USA", ProductionDate = "1940-1945", NumberProduced = 0, Description = "Cckw engineer late (USA)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_cckw_engineer_late"].Seats do
	local s = gred.simfphys["panpito_cckw_engineer_late"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_cckw_engineer_late", "porte_conducteur", "porte_arriere", {  }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_cckw_engineer_late", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_cckw_engineer_late", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_cckw_engineer_late"] = Vector(8.7,13.0,47.4)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_cckw_engineer_late", function(ent)
		if ent:GetSpawn_List() ~= "panpito_cckw_engineer_late" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

