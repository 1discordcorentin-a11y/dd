-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_sdkfz250a_9.lua
-- Sd.Kfz. 250a 9 (GER) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre semi, masse 5900 kg (.def Panpito), 5 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_sdkfz250a_9", {
})

local V = {
	Name = "Sd.Kfz. 250a 9 (GER)",
	Model = "models/panpito/vehicules/sdkfz250a_9.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 5900,
		LightsTable = "panpito_sdkfz250a_9",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/sdkfz250a_9_roue.mdl",
		CustomWheelPosFL = Vector(78.0,37.3,16.0),
		CustomWheelPosFR = Vector(78.0,-36.9,15.9),
		CustomWheelPosRL = Vector(-74.7,38.5,18.8),
		CustomWheelPosRR = Vector(-74.3,-38.4,19.0),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 28,
		FrontWheelRadius = 17.6,
		RearWheelRadius = 20.4,
		SeatOffset = Vector(-7.7,-18.4,59.1),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-52.3,-14.4,49.4), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-52.3,16.1,49.4), ang = Angle(0,-115.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-54.7,-17.1,32.6), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-3.4,-18.4,29.5), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-53.6,21.1,51.6), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 129800, FrontDamping = 13569, FrontRelativeDamping = 13569, RearHeight = 5.8, RearConstant = 149270, RearDamping = 14925, RearRelativeDamping = 14925,
		StrengthenSuspension = true,
		Efficiency = 1,
		IsArmored = true,
		BulletProofTires = true,
		IdleRPM = 600, LimitRPM = 3500, PeakTorque = 143, PowerbandStart = 1000, PowerbandEnd = 3200, DifferentialGear = 0.312, Gears = {-0.08,0,0.07,0.13,0.2,0.28}, PowerBias = -0.6, MaxGrip = 90, GripOffset = 0, BrakePower = 80, TurnSpeed = 4, FastSteeringAngle = 8, SteeringFadeFastSpeed = 350,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 140,
		EnginePos = Vector(66.4,0.0,35.9),
		ExhaustPositions = {
			{ pos = Vector(40.8,43.7,30.1), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/sdkfz251/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/sdkfz251/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/sdkfz251/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/sdkfz251/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_sdkfz250a_9", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/sdkfz250a_9.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_sdkfz250a_9"] = {
	Seats = {
	-- 23/12, sa demande : vue des chars (gred_vue_char.lua). Conducteur : fente de conduite, comme sur le Puma, posee devant le blindage
	[0] = { ArcadeMode = { FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,10),
		ViewPort = {
			Model = "models/gredwitch/viewports/viewport_driver.mdl", ModelPosOffset = Vector(5.15,0,-0.25), ModelAngOffset = Angle(0,180,0),
			Pos = Vector(16,18.4,64), Ang = Angle(0,0,0), MinAng = Angle(-7,-7,-90), MaxAng = Angle(7,7,90), FreeView = true,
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
			MinElevation = -10.0,
			MaxElevation = 85.0,
			PoseParameters = {
				Yaw = { ["w0_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w0_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	-- commandant : seule place qui garde la 3e personne ; a la 1re, tete au-dessus du toit de la tourelle
	[2] = { ArcadeMode = { IsCommander = true, Attachment = "siege_commander", LocalView = false, Outside = true, FirstPersonViewPos = Vector(0,0,14), ThirdPersonViewPos = Vector(0,0,30) } },
	[3] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,30), ThirdPersonViewPos = Vector(0,0,30) } },
	[4] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30),
		ViewPort = {
			Model = "models/gredwitch/viewports/viewport_driver.mdl", ModelPosOffset = Vector(5.15,0,-0.25), ModelAngOffset = Angle(0,180,0),
			Pos = Vector(16,-18.4,64), Ang = Angle(0,0,0), MinAng = Angle(-7,-7,-90), MaxAng = Angle(7,7,90), FreeView = true,
		} } },
	[5] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	},
	-- chenilles : defilement de la texture (proxy TextureTransform, un materiau par cote) + galets sur os tournes par
	-- les poses spin_wheels_left/right, sons tracksounds/ (pack TFA LBDH)
	Tracks = {
		TrackMat = {
			["$basetexture"] = "models/panpito/vehicle_tracks_track_sdkfz250_1_a_c",
			["$bumpmap"] = "models/panpito/vehicle_tracks_track_sdkfz250_1_a_n",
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
		Smoother = 1, Divider = -72,
		LeftTrackMat = "models/panpito/vehicle_tracks_track_sdkfz250_1_a", RightTrackMat = "models/panpito/vehicle_tracks_track_sdkfz250_1_a_r",
		LowTrackSound = "tracksounds/tracks_light_speed_33_1.wav",
		MedTrackSound = "tracksounds/tracks_light_speed_66_1.wav",
		HighTrackSound = "tracksounds/tracks_light_speed_99_1.wav",
		TrackSoundLevel = 65, TrackSoundVolume = 0.65,
	},
	OnCSTick = function(vehicle)
		vehicle:SetPoseParameter("spin_wheels_left", vehicle.trackspin_r * 1.003)
		vehicle:SetPoseParameter("spin_wheels_right", vehicle.trackspin_l * 1.003)
	end,
	Info = { Nation = "Germany", ProductionDate = "1940-1945", NumberProduced = 0, Description = "Sd.Kfz. 250a 9 (GER)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_sdkfz250a_9"].Seats do
	local s = gred.simfphys["panpito_sdkfz250a_9"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	hook.Add("simfphysOnSpawn", "panpito_roues_panpito_sdkfz250a_9", function(ent)
		if ent:GetSpawn_List() ~= "panpito_sdkfz250a_9" then return end
		timer.Simple(0.2, function()
			if not IsValid(ent) then return end
			for _, i in ipairs({3, 4}) do local w = ent.GhostWheels and ent.GhostWheels[i] if IsValid(w) then w:SetNoDraw(true) end end
		end)
	end)
end

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_sdkfz250a_9", nil, "porte_arriere", { [3] = true, [4] = true, [5] = true, [6] = true }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_sdkfz250a_9", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_sdkfz250a_9", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_sdkfz250a_9"] = Vector(-13.7,18.4,25.1)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_sdkfz250a_9", function(ent)
		if ent:GetSpawn_List() ~= "panpito_sdkfz250a_9" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

