-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_sdkfz8_flak18.lua
-- Sd.Kfz. 8 flak18 (GER) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre semi, masse 20000 kg (.def Panpito), 4 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_sdkfz8_flak18", {
})

local V = {
	Name = "Sd.Kfz. 8 flak18 (GER)",
	Model = "models/panpito/vehicules/sdkfz8_flak18.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 20000,
		LightsTable = "panpito_sdkfz8_flak18",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/sdkfz8_flak18_roue.mdl",
		CustomWheelPosFL = Vector(128.7,43.0,20.1),
		CustomWheelPosFR = Vector(128.7,-43.0,20.1),
		CustomWheelPosRL = Vector(-129.2,46.0,23.5),
		CustomWheelPosRR = Vector(-129.2,-46.0,23.5),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 28,
		FrontWheelRadius = 25.3,
		RearWheelRadius = 28.2,
		SeatOffset = Vector(31.0,-19.3,94.9),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-56.8,-37.0,75.5), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-102.4,27.8,50.8), ang = Angle(0,-152.0,0), anim = "idle_all_01" },
			{ pos = Vector(-148.1,38.8,48.3), ang = Angle(0,-90.0,0), anim = "idle_all_01" },
			{ pos = Vector(-97.2,-42.6,41.3), ang = Angle(0,-16.6,0), anim = "idle_all_01" },
		},
		FrontHeight = 5.8, FrontConstant = 440000, FrontDamping = 46000, FrontRelativeDamping = 46000, RearHeight = 5.8, RearConstant = 505999, RearDamping = 50600, RearRelativeDamping = 50600,
		StrengthenSuspension = true,
		Efficiency = 1,
		IsArmored = true,
		BulletProofTires = true,
		IdleRPM = 600, LimitRPM = 3500, PeakTorque = 153, PowerbandStart = 1000, PowerbandEnd = 3200, DifferentialGear = 0.150, Gears = {-0.08,0,0.07,0.13,0.2,0.28}, PowerBias = -0.6, MaxGrip = 200, GripOffset = 0, BrakePower = 80, TurnSpeed = 4, FastSteeringAngle = 8, SteeringFadeFastSpeed = 350,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 250,
		EnginePos = Vector(105.1,1.3,55.4),
		ExhaustPositions = {
			{ pos = Vector(-158.1,22.8,29.5), ang = Angle(-90,0,0) },
			{ pos = Vector(-158.1,-22.8,29.5), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/sdkfz251/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/sdkfz251/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/sdkfz251/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/sdkfz251/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_sdkfz8_flak18", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/sdkfz8_flak18.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_sdkfz8_flak18"] = {
	Seats = {
	-- 24/12 : volets fermés et aucune pièce pour les ouvrir, le conducteur ne voyait que la caisse. Fente de conduite posée devant le blindage, comme sur le 222
	[0] = { ArcadeMode = { FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,10),
		ViewPort = {
			Model = "models/gredwitch/viewports/viewport_driver.mdl", ModelPosOffset = Vector(5.15,0,-0.25), ModelAngOffset = Angle(0,180,0),
			Pos = Vector(43,19.3,106), Ang = Angle(0,0,0), MinAng = Angle(-7,-7,-90), MaxAng = Angle(7,7,90), FreeView = true,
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
						AutoLoader = true,
						Type = "Cannon",
						ExactType = "Flak 18",
						ExactCaliber = "88",
						ReloadTime = 6,
						Sequential = false,
						ModuleID = 0,
						Sounds = {
							Shoot = { "PANPITO_88MM_TIR_1", "PANPITO_88MM_TIR_2", "PANPITO_88MM_TIR_3" },
							ShootInside = { "PANPITO_88MM_INT_1", "PANPITO_88MM_INT_2", "PANPITO_88MM_INT_3" },
							Reload = { "sherman_reload" },
						},
						MuzzleFlash = "gred_arti_muzzle_blast_alt",
						Muzzles = { "w0_muzzle" },
						ShellTypes = { {
							Caliber = 88,
							ShellType = "APHE",
							ExactShellType = "Pzgr. 39",
							MuzzleVelocity = 773,
							Mass = 10.2,
							TNTEquivalent = 0.059,
							LinearPenetration = 120,
							TracerColor = "green",
							ForceDragCoef = true,
						}, {
							Caliber = 88,
							ShellType = "HE",
							ExactShellType = "Sprgr. 39",
							MuzzleVelocity = 820,
							Mass = 9.4,
							TNTEquivalent = 0.87,
							TracerColor = "green",
							ForceDragCoef = true,
						} },
						MaxAmmo = 40,
						RecoilForce = 22000,
						ShootAnimation = "tir_w0",
					},
			},
			TurretTraverseSpeed = 20,
			TurretElevationSpeed = 25,
			TurretTraverseSound = "panpito/armes/affut/canon_gros_lacet.wav",
			TurretElevationSound = "panpito/armes/affut/canon_gros_hausse.wav",
			TurretTraverseSoundPitch = 100, TurretTraverseSoundLevel = 80, TurretElevationSoundPitch = 100, TurretElevationSoundLevel = 80,
			TraverseOffset = 0.0,
			MinTraverse = -180.0,
			MaxTraverse = 180.0,
			MinElevation = -3.0,
			MaxElevation = 85.0,
			PoseParameters = {
				Yaw = { ["w0_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w0_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	[2] = { ArcadeMode = { Attachment = "siege_charger", LocalView = false, Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[3] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[4] = { ArcadeMode = { Attachment = "siege_gunner2", LocalView = false, Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	},
	-- chenilles : defilement de la texture (proxy TextureTransform, un materiau par cote) + galets sur os tournes par
	-- les poses spin_wheels_left/right, sons tracksounds/ (pack TFA LBDH)
	Tracks = {
		TrackMat = {
			["$basetexture"] = "models/panpito/vehicle_tracks_track_sdkfz7_a_c",
			["$bumpmap"] = "models/panpito/vehicle_tracks_track_sdkfz7_a_n",
			["$envmap"] = "env_cubemap",
			["$normalmapalphaenvmapmask"] = "1",
			["$envmaptint"] = "[0.12 0.12 0.12]",
			["$phong"] = "1",
			["$phongexponent"] = "12",
			["$phongboost"] = "1.2",
			["$phongfresnelranges"] = "[0.3 0.7 1]",
			["$alphatest"] = "1",
			["$alphatestreference"] = "0.4",
			["$allowalphatocoverage"] = "1",
			["$nocull"] = "1",
			["$halflambert"] = "1",
			["$translate"] = "[0.0 0.0 0.0]",
			["Proxies"] = { ["TextureTransform"] = { ["translateVar"] = "$translate", ["centerVar"] = "$center", ["resultVar"] = "$basetexturetransform" } },
		},
		Smoother = 1, Divider = 97,
		LeftTrackMat = "models/panpito/vehicle_tracks_track_sdkfz7_a", RightTrackMat = "models/panpito/vehicle_tracks_track_sdkfz7_a_r",
		LowTrackSound = "tracksounds/tracks_heavy_speed_33_1.wav",
		MedTrackSound = "tracksounds/tracks_heavy_speed_66_1.wav",
		HighTrackSound = "tracksounds/tracks_heavy_speed_99_1.wav",
		TrackSoundLevel = 65, TrackSoundVolume = 0.65,
	},
	OnCSTick = function(vehicle)
		vehicle:SetPoseParameter("spin_wheels_left", vehicle.trackspin_r * 0.904)
		vehicle:SetPoseParameter("spin_wheels_right", vehicle.trackspin_l * 0.904)
	end,
	Info = { Nation = "Germany", ProductionDate = "1940-1945", NumberProduced = 0, Description = "Sd.Kfz. 8 flak18 (GER)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_sdkfz8_flak18"].Seats do
	local s = gred.simfphys["panpito_sdkfz8_flak18"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	hook.Add("simfphysOnSpawn", "panpito_roues_panpito_sdkfz8_flak18", function(ent)
		if ent:GetSpawn_List() ~= "panpito_sdkfz8_flak18" then return end
		timer.Simple(0.2, function()
			if not IsValid(ent) then return end
			for _, i in ipairs({3, 4}) do local w = ent.GhostWheels and ent.GhostWheels[i] if IsValid(w) then w:SetNoDraw(true) end end
		end)
	end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_sdkfz8_flak18"] = Vector(25.0,19.3,60.9)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_sdkfz8_flak18", function(ent)
		if ent:GetSpawn_List() ~= "panpito_sdkfz8_flak18" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

