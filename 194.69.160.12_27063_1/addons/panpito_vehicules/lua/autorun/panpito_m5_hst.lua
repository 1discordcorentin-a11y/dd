-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_m5_hst.lua
-- M5 hst (USA) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre semi, masse 12960 kg (.def Panpito), 9 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_m5_hst", {
	L_HeadLampPos = Vector(89.7,43.5,63.3), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(89.7,-43.5,63.3), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(89.7,43.5,63.3), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(89.7,43.5,63.3), size = 38, color = Color(255,235,200,130) }, { pos = Vector(89.7,-43.5,63.3), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(89.7,-43.5,63.3), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(89.7,43.5,63.3), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(89.7,43.5,63.3), size = 38, color = Color(255,235,200,130) }, { pos = Vector(89.7,-43.5,63.3), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(89.7,-43.5,63.3), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-97.9,36.7,62.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-97.9,36.7,62.5), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-97.9,-36.7,62.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-97.9,-36.7,62.5), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-97.9,36.7,62.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-97.9,36.7,62.5), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-97.9,-36.7,62.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-97.9,-36.7,62.5), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "M5 hst (USA)",
	Model = "models/panpito/vehicules/m5_hst.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 12960,
		LightsTable = "panpito_m5_hst",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/m5_hst_roue.mdl",
		CustomWheelPosFL = Vector(55.0,42.8,10.4),
		CustomWheelPosFR = Vector(55.0,-42.8,10.4),
		CustomWheelPosRL = Vector(-80.8,43.0,16.8),
		CustomWheelPosRR = Vector(-80.8,-42.8,16.8),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 28,
		FrontWheelRadius = 14.4,
		RearWheelRadius = 21.1,
		SeatOffset = Vector(57.6,-0.0,94.1),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-6.3,-25.4,68.4), ang = Angle(0,-90.0,0), anim = "idle_all_01" },
			{ pos = Vector(70.2,45.4,58.3), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(68.3,-45.6,58.3), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(16.1,44.9,58.3), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(16.4,-45.9,58.3), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-8.1,-46.0,58.3), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-8.2,45.0,58.3), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(43.7,-45.2,59.1), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(42.7,44.9,58.3), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 285120, FrontDamping = 29807, FrontRelativeDamping = 29807, RearHeight = 5.8, RearConstant = 327888, RearDamping = 32787, RearRelativeDamping = 32787,
		StrengthenSuspension = true,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 600, LimitRPM = 3500, PeakTorque = 193, PowerbandStart = 1000, PowerbandEnd = 3200, DifferentialGear = 0.293, Gears = {-0.08,0,0.07,0.13,0.2,0.28}, PowerBias = -0.6, MaxGrip = 130, GripOffset = 0, BrakePower = 80, TurnSpeed = 4, FastSteeringAngle = 8, SteeringFadeFastSpeed = 350,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 380,
		EnginePos = Vector(-61.4,-0.0,53.4),
		ExhaustPositions = {
			{ pos = Vector(-113.4,-11.0,77.3), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/m3_halftrack/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/m3_halftrack/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/m3_halftrack/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/m3_halftrack/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_m5_hst", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/m5_hst.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_m5_hst"] = {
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
			MaxElevation = 60.0,
			PoseParameters = {
				Yaw = { ["w0_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w0_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	[2] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[3] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[4] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[5] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[6] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[7] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[8] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[9] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	},
	-- chenilles : defilement de la texture (proxy TextureTransform, un materiau par cote) + galets sur os tournes par
	-- les poses spin_wheels_left/right, sons tracksounds/ (pack TFA LBDH)
	Tracks = {
		TrackMat = {
			["$basetexture"] = "models/panpito/vehicle_tracks_sherman_track_75_a_c",
			["$bumpmap"] = "models/panpito/vehicle_tracks_sherman_track_75_a_n",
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
		Smoother = 1, Divider = 73,
		LeftTrackMat = "models/panpito/vehicle_tracks_sherman_track_75_a", RightTrackMat = "models/panpito/vehicle_tracks_sherman_track_75_a_r",
		LowTrackSound = "tracksounds/tracks_heavy_speed_33_1.wav",
		MedTrackSound = "tracksounds/tracks_heavy_speed_66_1.wav",
		HighTrackSound = "tracksounds/tracks_heavy_speed_99_1.wav",
		TrackSoundLevel = 65, TrackSoundVolume = 0.65,
	},
	OnCSTick = function(vehicle)
		vehicle:SetPoseParameter("spin_wheels_left", vehicle.trackspin_r * 1.136)
		vehicle:SetPoseParameter("spin_wheels_right", vehicle.trackspin_l * 1.136)
	end,
	Info = { Nation = "USA", ProductionDate = "1940-1945", NumberProduced = 0, Description = "M5 hst (USA)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_m5_hst"].Seats do
	local s = gred.simfphys["panpito_m5_hst"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	hook.Add("simfphysOnSpawn", "panpito_roues_panpito_m5_hst", function(ent)
		if ent:GetSpawn_List() ~= "panpito_m5_hst" then return end
		timer.Simple(0.2, function()
			if not IsValid(ent) then return end
			for _, i in ipairs({3, 4}) do local w = ent.GhostWheels and ent.GhostWheels[i] if IsValid(w) then w:SetNoDraw(true) end end
		end)
	end)
end

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_m5_hst", nil, "porte_arriere", { [7] = true, [8] = true }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_m5_hst", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_m5_hst", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_m5_hst"] = Vector(51.6,0.0,60.1)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_m5_hst", function(ent)
		if ent:GetSpawn_List() ~= "panpito_m5_hst" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

