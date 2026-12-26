-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_panzerwerfer42.lua
-- Panzerwerfer42 (GER) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre semi, masse 8500 kg (.def Panpito), 2 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_panzerwerfer42", {
	L_HeadLampPos = Vector(123.7,39.4,50.9), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(123.7,-39.4,50.9), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(123.7,39.4,50.9), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(123.7,39.4,50.9), size = 38, color = Color(255,235,200,130) }, { pos = Vector(123.7,-39.4,50.9), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(123.7,-39.4,50.9), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(123.7,39.4,50.9), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(123.7,39.4,50.9), size = 38, color = Color(255,235,200,130) }, { pos = Vector(123.7,-39.4,50.9), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(123.7,-39.4,50.9), size = 38, color = Color(255,235,200,130) } },
})

local V = {
	Name = "Panzerwerfer42 (GER)",
	Model = "models/panpito/vehicules/panzerwerfer42.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 8500,
		LightsTable = "panpito_panzerwerfer42",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/panzerwerfer42_roue.mdl",
		CustomWheelPosFL = Vector(92.3,34.4,18.3),
		CustomWheelPosFR = Vector(92.3,-34.4,18.3),
		CustomWheelPosRL = Vector(-113.5,39.4,22.5),
		CustomWheelPosRR = Vector(-113.5,-39.4,22.5),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 28,
		FrontWheelRadius = 21.1,
		RearWheelRadius = 26.0,
		SeatOffset = Vector(25.5,-15.3,72.5), -- meme place que LBDH_SiegesConducteur plus bas : (x + 6, -y, z + 34)
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(1.7,-14.8,42.6), ang = Angle(0,-90.0,0), anim = "idle_all_01" },
			-- assis DANS la caisse, tete dans le socle creux de l'affut (24/12) : a x -96 le torse sortait par la porte arriere fermee
			{ pos = Vector(-70.0,-0.0,43.4), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 187000, FrontDamping = 19550, FrontRelativeDamping = 19550, RearHeight = 5.8, RearConstant = 215049, RearDamping = 21505, RearRelativeDamping = 21505,
		StrengthenSuspension = true,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 600, LimitRPM = 3500, PeakTorque = 76, PowerbandStart = 1000, PowerbandEnd = 3200, DifferentialGear = 0.165, Gears = {-0.08,0,0.07,0.13,0.2,0.28}, PowerBias = -0.6, MaxGrip = 90, GripOffset = 0, BrakePower = 80, TurnSpeed = 4, FastSteeringAngle = 8, SteeringFadeFastSpeed = 350,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 225,
		EnginePos = Vector(91.2,-0.0,53.3),
		ExhaustPositions = {
			{ pos = Vector(-45.6,42.2,22.2), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/sdkfz251/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/sdkfz251/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/sdkfz251/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/sdkfz251/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_panzerwerfer42", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/panzerwerfer42.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_panzerwerfer42"] = {
	Seats = {
	-- 24/12 : volets fermés et aucune pièce pour les ouvrir, le conducteur ne voyait que la caisse. Fente de conduite posée devant le blindage, comme sur le 222
	[0] = { ArcadeMode = { FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,10),
		ViewPort = {
			Model = "models/gredwitch/viewports/viewport_driver.mdl", ModelPosOffset = Vector(5.15,0,-0.25), ModelAngOffset = Angle(0,180,0),
			Pos = Vector(63,15.3,79), Ang = Angle(0,0,0), MinAng = Angle(-7,-7,-90), MaxAng = Angle(7,7,90), FreeView = true,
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
			MinTraverse = -20.0,
			MaxTraverse = 20.0,
			MinElevation = -10.0,
			MaxElevation = 55.0,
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
						Type = "RocketLauncher",
						ModuleID = 0,
						Rocket = "gb_rocket_nebel",
						Muzzles = { "w1_muzzle", "w1_muzzle2", "w1_muzzle3", "w1_muzzle4", "w1_muzzle5", "w1_muzzle6", "w1_muzzle7", "w1_muzzle8", "w1_muzzle9", "w1_muzzle10" },
						Sequential = true,
						FireRate = 12,
						Ammo = 10,
						ReloadTime = 30,
						Spread = 1.5,
						Sounds = {
						},
						MuzzleFlash = "weapon_muzzle_smoke",
						LBDH_Fx = { "flash_cannon_big" },
						LBDH_FxSol = "dust_nebelfire",
					},
			},
			TurretTraverseSpeed = 20,
			TurretElevationSpeed = 25,
			TurretTraverseSound = "panpito/armes/affut/manivelle.wav",
			TurretElevationSound = "panpito/armes/affut/manivelle.wav",
			TurretTraverseSoundPitch = 100, TurretTraverseSoundLevel = 80, TurretElevationSoundPitch = 100, TurretElevationSoundLevel = 80,
			TraverseOffset = 0.0,
			MinTraverse = -30.0,
			MaxTraverse = 30.0,
			MinElevation = -4.0,
			MaxElevation = 40.0,
			PoseParameters = {
				Yaw = { ["w1_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w1_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	},
	-- chenilles : defilement de la texture (proxy TextureTransform, un materiau par cote) + galets sur os tournes par
	-- les poses spin_wheels_left/right, sons tracksounds/ (pack TFA LBDH)
	Tracks = {
		TrackMat = {
			["$basetexture"] = "models/panpito/vehicle_tracks_maultier_tracks_a_c",
			["$bumpmap"] = "models/panpito/vehicle_tracks_maultier_tracks_a_n",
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
		Smoother = 1, Divider = 79,
		LeftTrackMat = "models/panpito/vehicle_tracks_maultier_tracks_a", RightTrackMat = "models/panpito/vehicle_tracks_maultier_tracks_a_r",
		LowTrackSound = "tracksounds/tracks_light_speed_33_1.wav",
		MedTrackSound = "tracksounds/tracks_light_speed_66_1.wav",
		HighTrackSound = "tracksounds/tracks_light_speed_99_1.wav",
		TrackSoundLevel = 65, TrackSoundVolume = 0.65,
	},
	OnCSTick = function(vehicle)
		vehicle:SetPoseParameter("spin_wheels_left", vehicle.trackspin_r * 1.577)
		vehicle:SetPoseParameter("spin_wheels_right", vehicle.trackspin_l * 1.577)
	end,
	Info = { Nation = "Germany", ProductionDate = "1940-1945", NumberProduced = 0, Description = "Panzerwerfer42 (GER)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_panzerwerfer42"].Seats do
	local s = gred.simfphys["panpito_panzerwerfer42"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	hook.Add("simfphysOnSpawn", "panpito_roues_panpito_panzerwerfer42", function(ent)
		if ent:GetSpawn_List() ~= "panpito_panzerwerfer42" then return end
		timer.Simple(0.2, function()
			if not IsValid(ent) then return end
			for _, i in ipairs({3, 4}) do local w = ent.GhostWheels and ent.GhostWheels[i] if IsValid(w) then w:SetNoDraw(true) end end
		end)
	end)
end

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_panzerwerfer42", nil, "porte_arriere", {  }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_panzerwerfer42", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_panzerwerfer42", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	-- 24/12 (sa capture : tete hors du toit, mains a travers le capot) : etait (39.1,15.3,48.2). Cabine : plancher z 38.9,
	-- dessous du toit z 86.8 ; au banc, haut de la casquette z 85.1, semelles z 40.0, rien ne traverse la caisse. Marge de
	-- 1 u environ en x et en z : ne pas le bouger sans refaire la mesure.
	LBDH_SiegesConducteur["panpito_panzerwerfer42"] = Vector(19.5,15.3,38.5)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_panzerwerfer42", function(ent)
		if ent:GetSpawn_List() ~= "panpito_panzerwerfer42" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

