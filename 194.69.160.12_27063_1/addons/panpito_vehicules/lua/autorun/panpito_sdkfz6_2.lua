-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_sdkfz6_2.lua
-- Sd.Kfz. 6 2 (GER) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre semi, masse 9000 kg (.def Panpito), 4 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_sdkfz6_2", {
	L_HeadLampPos = Vector(134.2,22.9,45.7), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(134.2,-22.9,45.7), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(134.2,22.9,45.7), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(134.2,22.9,45.7), size = 38, color = Color(255,235,200,130) }, { pos = Vector(134.2,-22.9,45.7), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(134.2,-22.9,45.7), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(134.2,22.9,45.7), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(134.2,22.9,45.7), size = 38, color = Color(255,235,200,130) }, { pos = Vector(134.2,-22.9,45.7), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(134.2,-22.9,45.7), size = 38, color = Color(255,235,200,130) } },
})

local V = {
	Name = "Sd.Kfz. 6 2 (GER)",
	Model = "models/panpito/vehicules/sdkfz6_2.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 9000,
		LightsTable = "panpito_sdkfz6_2",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/sdkfz6_2_roue.mdl",
		CustomWheelPosFL = Vector(113.4,46.0,18.8),
		CustomWheelPosFR = Vector(113.4,-46.0,18.8),
		CustomWheelPosRL = Vector(-110.7,41.7,21.5),
		CustomWheelPosRR = Vector(-110.7,-39.9,21.5),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 28,
		FrontWheelRadius = 22.9,
		RearWheelRadius = 25.2,
		SeatOffset = Vector(21.4,-19.5,93.3),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-25.6,25.1,85.8), ang = Angle(0,-270.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-14.8,-13.0,89.7), ang = Angle(0,90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-50.1,-32.8,88.4), ang = Angle(0,69.0,0), anim = "idle_all_01" },
			{ pos = Vector(21.2,-22.7,63.7), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 198000, FrontDamping = 20700, FrontRelativeDamping = 20700, RearHeight = 5.8, RearConstant = 227699, RearDamping = 22770, RearRelativeDamping = 22770,
		StrengthenSuspension = true,
		Efficiency = 1,
		IsArmored = true,
		BulletProofTires = true,
		IdleRPM = 600, LimitRPM = 3500, PeakTorque = 96, PowerbandStart = 1000, PowerbandEnd = 3200, DifferentialGear = 0.209, Gears = {-0.08,0,0.07,0.13,0.2,0.28}, PowerBias = -0.6, MaxGrip = 90, GripOffset = 0, BrakePower = 80, TurnSpeed = 4, FastSteeringAngle = 8, SteeringFadeFastSpeed = 350,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 190,
		EnginePos = Vector(99.4,-0.0,57.5),
		ExhaustPositions = {
			{ pos = Vector(68.7,47.9,31.6), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/sdkfz251/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/sdkfz251/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/sdkfz251/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/sdkfz251/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_sdkfz6_2", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/sdkfz6_2.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_sdkfz6_2"] = {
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
						ExactType = "Flak 37",
						ExactCaliber = "37",
						ReloadTime = 0.5,
						Sequential = false,
						ModuleID = 0,
						Sounds = {
							Shoot = { "PANPITO_37MM_FLAK_TIR_1", "PANPITO_37MM_FLAK_TIR_2", "PANPITO_37MM_FLAK_TIR_3" },
							ShootInside = { "PANPITO_37MM_FLAK_INT_1", "PANPITO_37MM_FLAK_INT_2", "PANPITO_37MM_FLAK_INT_3" },
							Reload = { "sherman_reload" },
						},
						MuzzleFlash = "gred_arti_muzzle_blast_alt",
						Muzzles = { "w0_muzzle" },
						ShellTypes = { {
							Caliber = 37,
							ShellType = "HE",
							ExactShellType = "Sprgr. 18",
							MuzzleVelocity = 820,
							Mass = 0.64,
							TNTEquivalent = 0.025,
							TracerColor = "yellow",
							ForceDragCoef = true,
						} },
						MaxAmmo = 120,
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
			MinTraverse = -180.0,
			MaxTraverse = 180.0,
			MinElevation = -5.0,
			MaxElevation = 80.0,
			PoseParameters = {
				Yaw = { ["w0_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w0_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	[2] = { ArcadeMode = { Attachment = "siege_commander", LocalView = false, Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[3] = { ArcadeMode = { Attachment = "siege_charger", LocalView = false, Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[4] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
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
		Smoother = 1, Divider = 114,
		LeftTrackMat = "models/panpito/vehicle_tracks_track_sdkfz7_a", RightTrackMat = "models/panpito/vehicle_tracks_track_sdkfz7_a_r",
		LowTrackSound = "tracksounds/tracks_light_speed_33_1.wav",
		MedTrackSound = "tracksounds/tracks_light_speed_66_1.wav",
		HighTrackSound = "tracksounds/tracks_light_speed_99_1.wav",
		TrackSoundLevel = 65, TrackSoundVolume = 0.65,
	},
	OnCSTick = function(vehicle)
		vehicle:SetPoseParameter("spin_wheels_left", vehicle.trackspin_r * 0.855)
		vehicle:SetPoseParameter("spin_wheels_right", vehicle.trackspin_l * 0.855)
	end,
	Info = { Nation = "Germany", ProductionDate = "1940-1945", NumberProduced = 0, Description = "Sd.Kfz. 6 2 (GER)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_sdkfz6_2"].Seats do
	local s = gred.simfphys["panpito_sdkfz6_2"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	hook.Add("simfphysOnSpawn", "panpito_roues_panpito_sdkfz6_2", function(ent)
		if ent:GetSpawn_List() ~= "panpito_sdkfz6_2" then return end
		timer.Simple(0.2, function()
			if not IsValid(ent) then return end
			for _, i in ipairs({3, 4}) do local w = ent.GhostWheels and ent.GhostWheels[i] if IsValid(w) then w:SetNoDraw(true) end end
		end)
	end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_sdkfz6_2"] = Vector(15.4,19.5,59.3)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_sdkfz6_2", function(ent)
		if ent:GetSpawn_List() ~= "panpito_sdkfz6_2" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

