-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_sdkfz222a.lua
-- Sd.Kfz. 222a (GER) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre blinde, masse 4800 kg (.def Panpito), 2 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_sdkfz222a", {
	L_HeadLampPos = Vector(84.2,24.9,42.5), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(84.2,-24.8,42.5), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(84.2,24.9,42.5), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(84.2,24.9,42.5), size = 38, color = Color(255,235,200,130) }, { pos = Vector(84.2,-24.8,42.5), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(84.2,-24.8,42.5), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(84.2,24.9,42.5), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(84.2,24.9,42.5), size = 38, color = Color(255,235,200,130) }, { pos = Vector(84.2,-24.8,42.5), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(84.2,-24.8,42.5), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-110.8,19.9,37.8), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-110.8,19.9,37.8), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-110.8,19.9,37.8), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-110.8,19.9,37.8), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "Sd.Kfz. 222a (GER)",
	Model = "models/panpito/vehicules/sdkfz222a.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 4800,
		LightsTable = "panpito_sdkfz222a",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/sdkfz222a_roue.mdl",
		CustomWheelPosFL = Vector(61.3,36.2,18.8),
		CustomWheelPosFR = Vector(61.3,-36.3,18.8),
		CustomWheelPosRL = Vector(-61.3,36.2,18.8),
		CustomWheelPosRR = Vector(-61.3,-36.3,18.8),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 28,
		FrontWheelRadius = 19.4,
		RearWheelRadius = 19.4,
		SeatOffset = Vector(27.2,0.0,58.4),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-26.1,-14.4,47.3), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-26.1,16.1,47.4), ang = Angle(0,-115.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 105600, FrontDamping = 11040, FrontRelativeDamping = 11040, RearHeight = 5.8, RearConstant = 121439, RearDamping = 12144, RearRelativeDamping = 12144,
		StrengthenSuspension = true,
		Efficiency = 1,
		IsArmored = true,
		BulletProofTires = true,
		IdleRPM = 650, LimitRPM = 4200, PeakTorque = 111, PowerbandStart = 1200, PowerbandEnd = 3800, DifferentialGear = 0.256, Gears = {-0.1,0,0.08,0.15,0.24,0.34}, PowerBias = -0.2, MaxGrip = 80, GripOffset = 0, BrakePower = 70, TurnSpeed = 4, FastSteeringAngle = 8, SteeringFadeFastSpeed = 400,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 110,
		EnginePos = Vector(32.0,25.2,61.3),
		ExhaustPositions = {
			{ pos = Vector(-82.9,18.2,19.4), ang = Angle(-90,0,0) },
			{ pos = Vector(-83.2,-18.2,19.3), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/sdkfz222/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/sdkfz222/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/sdkfz222/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/sdkfz222/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_sdkfz222a", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/sdkfz222a.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_sdkfz222a"] = {
	Seats = {
	-- 23/12, sa demande : vue des chars (gred_vue_char.lua). Conducteur : fente de conduite, comme sur le Puma, posee devant le blindage
	[0] = { ArcadeMode = { FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,10),
		ViewPort = {
			Model = "models/gredwitch/viewports/viewport_driver.mdl", ModelPosOffset = Vector(5.15,0,-0.25), ModelAngOffset = Angle(0,180,0),
			Pos = Vector(43,0,65), Ang = Angle(0,0,0), MinAng = Angle(-7,-7,-90), MaxAng = Angle(7,7,90), FreeView = true,
		} } },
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
				Secondary = {
						Type = "MG",
						Caliber = "wac_base_7mm",
						ModuleID = 1,
						ExactCaliber = "7.92",
						Sequential = false,
						Muzzles = { "w0_coax" },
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
					},
			TurretTraverseSpeed = 40,
			TurretElevationSpeed = 40,
			TurretTraverseSound = "panpito/armes/affut/canon_petit_lacet.wav",
			TurretElevationSound = "panpito/armes/affut/canon_petit_hausse.wav",
			TurretTraverseSoundPitch = 100, TurretTraverseSoundLevel = 80, TurretElevationSoundPitch = 100, TurretElevationSoundLevel = 80,
			TraverseOffset = 0.0,
			MinTraverse = -180.0,
			MaxTraverse = 180.0,
			MinElevation = -7.0,
			MaxElevation = 85.0,
			PoseParameters = {
				Yaw = { ["w0_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w0_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	-- commandant : seule place qui garde la 3e personne ; a la 1re, tete au-dessus du toit de la tourelle
	[2] = { ArcadeMode = { IsCommander = true, Attachment = "siege_commander", LocalView = false, Outside = true, FirstPersonViewPos = Vector(0,0,14), ThirdPersonViewPos = Vector(0,0,30) } },
	},
	Info = { Nation = "Germany", ProductionDate = "1940-1945", NumberProduced = 0, Description = "Sd.Kfz. 222a (GER)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_sdkfz222a"].Seats do
	local s = gred.simfphys["panpito_sdkfz222a"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_sdkfz222a", "porte_conducteur", nil, { [3] = true }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_sdkfz222a", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_sdkfz222a", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_sdkfz222a"] = Vector(21.2,-0.0,24.4)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_sdkfz222a", function(ent)
		if ent:GetSpawn_List() ~= "panpito_sdkfz222a" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

