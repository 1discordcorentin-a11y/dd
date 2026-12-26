-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_blitz3_6_flak30.lua
-- Opel Blitz 3,6 flak30 (GER) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre camion, masse 3200 kg (.def Panpito), 3 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_blitz3_6_flak30", {
	L_HeadLampPos = Vector(117.2,26.0,45.6), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(117.2,-26.0,45.6), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(117.2,26.0,45.6), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(117.2,26.0,45.6), size = 38, color = Color(255,235,200,130) }, { pos = Vector(117.2,-26.0,45.6), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(117.2,-26.0,45.6), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(117.2,26.0,45.6), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(117.2,26.0,45.6), size = 38, color = Color(255,235,200,130) }, { pos = Vector(117.2,-26.0,45.6), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(117.2,-26.0,45.6), size = 38, color = Color(255,235,200,130) } },
})

local V = {
	Name = "Opel Blitz 3,6 flak30 (GER)",
	Model = "models/panpito/vehicules/blitz3_6_flak30.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 3200,
		LightsTable = "panpito_blitz3_6_flak30",
		CustomWheels = true,
		CustomSuspensionTravel = 10,
		CustomWheelModel = "models/panpito/vehicules/blitz3_6_flak30_roue.mdl",
		CustomWheelPosFL = Vector(95.3,33.6,19.3),
		CustomWheelPosFR = Vector(95.3,-33.6,19.7),
		CustomWheelPosRL = Vector(-59.8,35.0,19.8),
		CustomWheelPosRR = Vector(-59.8,-35.0,19.8),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 30,
		FrontWheelRadius = 19.6,
		RearWheelRadius = 19.6,
		SeatOffset = Vector(41.3,-13.1,78.1),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-8.4,-0.4,62.8), ang = Angle(0,-270.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(49.0,-14.6,48.4), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-40.0,-22.0,44.0), ang = Angle(0,0.0,0), anim = "idle_all_01" },
		},
		FrontHeight = 5.8, FrontConstant = 70400, FrontDamping = 7359, FrontRelativeDamping = 7359, RearHeight = 5.8, RearConstant = 80960, RearDamping = 8094, RearRelativeDamping = 8094,
		StrengthenSuspension = true,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 600, LimitRPM = 4000, PeakTorque = 79, PowerbandStart = 1200, PowerbandEnd = 3600, DifferentialGear = 0.216, Gears = {-0.1,0,0.08,0.16,0.26,0.36}, PowerBias = -0.3, MaxGrip = 70, GripOffset = 0, BrakePower = 60, TurnSpeed = 5, FastSteeringAngle = 8, SteeringFadeFastSpeed = 400,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 80,
		EnginePos = Vector(101.5,-0.0,60.0),
		ExhaustPositions = {
			{ pos = Vector(-108.5,-52.5,21.2), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/blitz/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/blitz/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/blitz/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/blitz/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_blitz3_6_flak30", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/blitz3_6_flak30.mdl"] = { "desert", "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_blitz3_6_flak30"] = {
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
						Caliber = "wac_base_20mm",
						ModuleID = 0,
						ExactCaliber = "20",
						Sequential = false,
						Muzzles = { "w0_muzzle" },
						FireRate = 300,
						Sounds = {
							Loop = { "PANPITO_20MM_LOOP" },
							Stop = { "PANPITO_20MM_STOP_1", "PANPITO_20MM_STOP_2", "PANPITO_20MM_STOP_3" },
							Reload = { "gred_emp/flak38/reload.wav" },
						},
						Spread = 0.3,
						ReloadTime = 5,
						Ammo = 20,
						MuzzleFlash = "muzzleflash_bar_3p",
						TracerColor = "yellow",
						LBDH_Fx = { "tank_canon_fire_20_25_auto", "smoke_zenit" },
						LBDH_FxSol = "tank_fire_zenite_dust_ground",
						ShootAnimation = "tir_w0",
					},
			},
			TurretTraverseSpeed = 40,
			TurretElevationSpeed = 40,
			TurretTraverseSound = "panpito/armes/affut/canon_petit_lacet.wav",
			TurretElevationSound = "panpito/armes/affut/canon_petit_hausse.wav",
			TurretTraverseSoundPitch = 100, TurretTraverseSoundLevel = 80, TurretElevationSoundPitch = 100, TurretElevationSoundLevel = 80,
			TraverseOffset = -180.0,
			MinTraverse = -180.0,
			MaxTraverse = 180.0,
			MinElevation = -5.0,
			MaxElevation = 88.0,
			PoseParameters = {
				Yaw = { ["w0_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w0_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	[2] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[3] = { ArcadeMode = { Attachment = "siege_charger", LocalView = false, Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	},
	Info = { Nation = "Germany", ProductionDate = "1940-1945", NumberProduced = 0, Description = "Opel Blitz 3,6 flak30 (GER)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_blitz3_6_flak30"].Seats do
	local s = gred.simfphys["panpito_blitz3_6_flak30"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_blitz3_6_flak30", "porte_conducteur", "porte_arriere", { [4] = true }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_blitz3_6_flak30", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_blitz3_6_flak30", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_blitz3_6_flak30"] = Vector(35.3,13.1,44.1)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_blitz3_6_flak30", function(ent)
		if ent:GetSpawn_List() ~= "panpito_blitz3_6_flak30" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

