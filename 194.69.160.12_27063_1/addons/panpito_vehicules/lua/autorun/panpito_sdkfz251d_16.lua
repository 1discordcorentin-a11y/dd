-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_sdkfz251d_16.lua
-- Sd.Kfz. 251d 16 (GER) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre semi, masse 8620 kg (.def Panpito), 5 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_sdkfz251d_16", {
})

local V = {
	Name = "Sd.Kfz. 251d 16 (GER)",
	Model = "models/panpito/vehicules/sdkfz251d_16.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 8620,
		LightsTable = "panpito_sdkfz251d_16",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/sdkfz251d_16_roue.mdl",
		CustomWheelPosFL = Vector(101.7,37.1,15.4),
		CustomWheelPosFR = Vector(101.7,-37.1,15.4),
		CustomWheelPosRL = Vector(-72.9,35.8,15.9),
		CustomWheelPosRR = Vector(-72.9,-35.8,15.8),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 28,
		FrontWheelRadius = 18.5,
		RearWheelRadius = 18.9,
		SeatOffset = Vector(13.7,-15.1,58.3),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-21.3,-0.0,30.1), ang = Angle(0,-90.0,0), anim = "idle_all_01" },
			{ pos = Vector(-46.8,-3.1,29.9), ang = Angle(0,-180.0,0), anim = "idle_all_01" },
			{ pos = Vector(-58.1,3.1,29.9), ang = Angle(0,0.0,0), anim = "idle_all_01" },
			{ pos = Vector(-90.6,-20.6,34.3), ang = Angle(0,-270.0,0), anim = "idle_all_01" },
			{ pos = Vector(18.1,-15.1,32.2), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 189640, FrontDamping = 19826, FrontRelativeDamping = 19826, RearHeight = 5.8, RearConstant = 218085, RearDamping = 21808, RearRelativeDamping = 21808,
		StrengthenSuspension = true,
		Efficiency = 1,
		IsArmored = true,
		BulletProofTires = true,
		IdleRPM = 600, LimitRPM = 3500, PeakTorque = 133, PowerbandStart = 1000, PowerbandEnd = 3200, DifferentialGear = 0.291, Gears = {-0.08,0,0.07,0.13,0.2,0.28}, PowerBias = -0.6, MaxGrip = 90, GripOffset = 0, BrakePower = 80, TurnSpeed = 4, FastSteeringAngle = 8, SteeringFadeFastSpeed = 350,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 160,
		EnginePos = Vector(79.1,-0.0,39.8),
		ExhaustPositions = {
			{ pos = Vector(70.2,44.9,31.5), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/sdkfz251/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/sdkfz251/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/sdkfz251/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/sdkfz251/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_sdkfz251d_16", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/sdkfz251d_16.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_sdkfz251d_16"] = {
	Seats = {
	-- 24/12 : volets fermés et aucune pièce pour les ouvrir, le conducteur ne voyait que la caisse. Fente de conduite posée devant le blindage, comme sur le 222
	[0] = { ArcadeMode = { FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,10),
		ViewPort = {
			Model = "models/gredwitch/viewports/viewport_driver.mdl", ModelPosOffset = Vector(5.15,0,-0.25), ModelAngOffset = Angle(0,180,0),
			Pos = Vector(34,15.1,70), Ang = Angle(0,0,0), MinAng = Angle(-7,-7,-90), MaxAng = Angle(7,7,90), FreeView = true,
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
						Caliber = "wac_base_7mm",
						ModuleID = 0,
						ExactCaliber = "7.92",
						Sequential = false,
						Muzzles = { "w0_muzzle" },
						FireRate = 900,
						Sounds = {
							Loop = { "PANPITO_MG42_LOOP" },
							Stop = { "PANPITO_MG42_STOP_1", "PANPITO_MG42_STOP_2", "PANPITO_MG42_STOP_3" },
							Reload = { "GRED_MG42_RELOAD" },
						},
						Spread = 0.3,
						ReloadTime = 5,
						Ammo = 250,
						MuzzleFlash = "muzzleflash_mg42_3p",
						TracerColor = "green",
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
						Type = "Flamethrower",
						ModuleID = 0,
						Muzzles = { "w1_muzzle" },
						ReloadTime = 4,
						Ammo = 100,
						Effect = "flamethrower",
						FlameRange = 700,
						FlameRate = 0.05,
						RaySize = 20,
						FireBallSize = 60,
					},
			},
			TurretTraverseSpeed = 40,
			TurretElevationSpeed = 40,
			TraverseOffset = 90.0,
			MinTraverse = -30.0,
			MaxTraverse = 30.0,
			MinElevation = -9.0,
			MaxElevation = 20.0,
			PoseParameters = {
				Yaw = { ["w1_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w1_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	[3] = {
		ArcadeMode = {
			FirstPersonViewPos = Vector(0,0,0),
			ThirdPersonViewPos = Vector(0,0,50),
			MuzzleAttachment = "w2_muzzle",
			ViewAttachment = "w2_vue",
			LocalView = false,
			Outside = true,
			Primary = {
				{
						Type = "Flamethrower",
						ModuleID = 0,
						Muzzles = { "w2_muzzle" },
						ReloadTime = 4,
						Ammo = 100,
						Effect = "flamethrower",
						FlameRange = 700,
						FlameRate = 0.05,
						RaySize = 20,
						FireBallSize = 60,
					},
			},
			TurretTraverseSpeed = 40,
			TurretElevationSpeed = 40,
			TraverseOffset = -90.0,
			MinTraverse = -30.0,
			MaxTraverse = 30.0,
			MinElevation = -9.0,
			MaxElevation = 20.0,
			PoseParameters = {
				Yaw = { ["w2_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w2_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	[4] = {
		ArcadeMode = {
			FirstPersonViewPos = Vector(0,0,0),
			ThirdPersonViewPos = Vector(0,0,50),
			MuzzleAttachment = "w3_muzzle",
			ViewAttachment = "w3_vue",
			LocalView = false,
			Outside = true,
			Primary = {
				{
						Type = "MG",
						Caliber = "wac_base_7mm",
						ModuleID = 0,
						ExactCaliber = "7.92",
						Sequential = false,
						Muzzles = { "w3_muzzle" },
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
						OnShoot = function(veh) if Panpito_Douille then Panpito_Douille(veh, "w3_douille") end end,
				},
			},
			TurretTraverseSpeed = 40,
			TurretElevationSpeed = 40,
			TraverseOffset = -180.0,
			MinTraverse = -30.0,
			MaxTraverse = 30.0,
			MinElevation = -10.0,
			MaxElevation = 55.0,
			PoseParameters = {
				Yaw = { ["w3_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w3_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	[5] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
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
		Smoother = 1, Divider = 92,
		LeftTrackMat = "models/panpito/vehicle_tracks_track_sdkfz7_a", RightTrackMat = "models/panpito/vehicle_tracks_track_sdkfz7_a_r",
		LowTrackSound = "tracksounds/tracks_light_speed_33_1.wav",
		MedTrackSound = "tracksounds/tracks_light_speed_66_1.wav",
		HighTrackSound = "tracksounds/tracks_light_speed_99_1.wav",
		TrackSoundLevel = 65, TrackSoundVolume = 0.65,
	},
	OnCSTick = function(vehicle)
		vehicle:SetPoseParameter("spin_wheels_left", vehicle.trackspin_r * 0.879)
		vehicle:SetPoseParameter("spin_wheels_right", vehicle.trackspin_l * 0.879)
	end,
	Info = { Nation = "Germany", ProductionDate = "1940-1945", NumberProduced = 0, Description = "Sd.Kfz. 251d 16 (GER)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_sdkfz251d_16"].Seats do
	local s = gred.simfphys["panpito_sdkfz251d_16"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	hook.Add("simfphysOnSpawn", "panpito_roues_panpito_sdkfz251d_16", function(ent)
		if ent:GetSpawn_List() ~= "panpito_sdkfz251d_16" then return end
		timer.Simple(0.2, function()
			if not IsValid(ent) then return end
			for _, i in ipairs({3, 4}) do local w = ent.GhostWheels and ent.GhostWheels[i] if IsValid(w) then w:SetNoDraw(true) end end
		end)
	end)
end

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_sdkfz251d_16", nil, "porte_arriere", {  }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_sdkfz251d_16", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_sdkfz251d_16", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_sdkfz251d_16"] = Vector(7.7,15.1,24.3)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_sdkfz251d_16", function(ent)
		if ent:GetSpawn_List() ~= "panpito_sdkfz251d_16" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

