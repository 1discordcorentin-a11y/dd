-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_m6_gmc.lua
-- M6 gmc (USA) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre camion, masse 3330 kg (.def Panpito), 3 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_m6_gmc", {
	L_HeadLampPos = Vector(71.2,25.0,50.0), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(71.2,-24.8,50.0), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(71.2,25.0,50.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(71.2,25.0,50.0), size = 38, color = Color(255,235,200,130) }, { pos = Vector(71.2,-24.8,50.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(71.2,-24.8,50.0), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(71.2,25.0,50.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(71.2,25.0,50.0), size = 38, color = Color(255,235,200,130) }, { pos = Vector(71.2,-24.8,50.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(71.2,-24.8,50.0), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-94.5,39.1,36.9), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-94.5,39.1,36.9), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-94.5,-39.1,36.9), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-94.5,-39.1,36.9), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-94.5,39.1,36.9), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-94.5,39.1,36.9), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-94.5,-39.1,36.9), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-94.5,-39.1,36.9), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "M6 gmc (USA)",
	Model = "models/panpito/vehicules/m6_gmc.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 3330,
		LightsTable = "panpito_m6_gmc",
		CustomWheels = true,
		CustomSuspensionTravel = 10,
		CustomWheelModel = "models/panpito/vehicules/m6_gmc_roue.mdl",
		CustomWheelPosFL = Vector(48.2,37.6,19.3),
		CustomWheelPosFR = Vector(48.2,-37.6,19.3),
		CustomWheelPosRL = Vector(-54.5,37.6,19.3),
		CustomWheelPosRR = Vector(-54.5,-37.6,19.3),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 30,
		FrontWheelRadius = 19.3,
		RearWheelRadius = 19.3,
		SeatOffset = Vector(-14.3,-11.8,71.5),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-33.5,-17.6,26.7), ang = Angle(0,-270.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-3.8,-11.7,41.8), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-39.0,14.1,24.3), ang = Angle(0,-257.3,0), anim = "idle_all_01" },
		},
		FrontHeight = 5.8, FrontConstant = 73260, FrontDamping = 7658, FrontRelativeDamping = 7658, RearHeight = 5.8, RearConstant = 84249, RearDamping = 8423, RearRelativeDamping = 8423,
		StrengthenSuspension = true,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 600, LimitRPM = 4000, PeakTorque = 107, PowerbandStart = 1200, PowerbandEnd = 3600, DifferentialGear = 0.292, Gears = {-0.1,0,0.08,0.16,0.26,0.36}, PowerBias = -0.3, MaxGrip = 70, GripOffset = 0, BrakePower = 60, TurnSpeed = 5, FastSteeringAngle = 8, SteeringFadeFastSpeed = 400,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 114,
		EnginePos = Vector(-4.7,-0.0,34.4),
		ExhaustPositions = {
			{ pos = Vector(-28.7,-31.2,19.3), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/wc51/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/wc51/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/wc51/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/wc51/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_m6_gmc", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/m6_gmc.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_m6_gmc"] = {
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
			TurretTraverseSpeed = 20,
			TurretElevationSpeed = 25,
			TurretTraverseSound = "panpito/armes/affut/canon_petit_lacet.wav",
			TurretElevationSound = "panpito/armes/affut/canon_petit_hausse.wav",
			TurretTraverseSoundPitch = 100, TurretTraverseSoundLevel = 80, TurretElevationSoundPitch = 100, TurretElevationSoundLevel = 80,
			TraverseOffset = -180.0,
			MinTraverse = -30.0,
			MaxTraverse = 30.0,
			MinElevation = -10.0,
			MaxElevation = 15.0,
			PoseParameters = {
				Yaw = { ["w0_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w0_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	[2] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[3] = { ArcadeMode = { Attachment = "siege_charger", LocalView = false, Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	},
	Info = { Nation = "USA", ProductionDate = "1940-1945", NumberProduced = 0, Description = "M6 gmc (USA)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_m6_gmc"].Seats do
	local s = gred.simfphys["panpito_m6_gmc"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_m6_gmc", nil, "porte_arriere", { [4] = true }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_m6_gmc", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_m6_gmc", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_m6_gmc"] = Vector(-20.3,11.8,37.5)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_m6_gmc", function(ent)
		if ent:GetSpawn_List() ~= "panpito_m6_gmc" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

