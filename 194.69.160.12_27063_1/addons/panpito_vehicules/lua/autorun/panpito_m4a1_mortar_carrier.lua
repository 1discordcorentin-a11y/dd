-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_m4a1_mortar_carrier.lua
-- M4A1 mortar carrier (USA) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre semi, masse 8200 kg (.def Panpito), 5 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_m4a1_mortar_carrier", {
	L_HeadLampPos = Vector(113.1,23.6,56.9), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(113.1,-23.6,56.9), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(113.1,23.6,56.9), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(113.1,23.6,56.9), size = 38, color = Color(255,235,200,130) }, { pos = Vector(113.1,-23.6,56.9), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(113.1,-23.6,56.9), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(113.1,23.6,56.9), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(113.1,23.6,56.9), size = 38, color = Color(255,235,200,130) }, { pos = Vector(113.1,-23.6,56.9), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(113.1,-23.6,56.9), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-125.1,38.4,43.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-125.1,38.4,43.0), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-125.1,-38.4,43.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-125.1,-38.4,43.0), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-125.1,38.4,43.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-125.1,38.4,43.0), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-125.1,-38.4,43.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-125.1,-38.4,43.0), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "M4A1 mortar carrier (USA)",
	Model = "models/panpito/vehicules/m4a1_mortar_carrier.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 8200,
		LightsTable = "panpito_m4a1_mortar_carrier",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/m4a1_mortar_carrier_roue.mdl",
		CustomWheelPosFL = Vector(96.0,37.1,17.9),
		CustomWheelPosFR = Vector(96.0,-37.1,17.9),
		CustomWheelPosRL = Vector(-100.5,36.4,23.2),
		CustomWheelPosRR = Vector(-100.5,-36.4,23.2),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 28,
		FrontWheelRadius = 21.6,
		RearWheelRadius = 26.5,
		SeatOffset = Vector(6.0,-20.5,70.0),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-15.7,-1.0,38.1), ang = Angle(0,-90.0,0), anim = "idle_all_01" },
			{ pos = Vector(-73.5,-21.6,28.8), ang = Angle(0,-270.0,0), anim = "cidle_all" },
			{ pos = Vector(-32.0,-0.1,47.0), ang = Angle(0,-270.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(10.8,-21.2,41.2), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-76.3,22.5,47.7), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 180400, FrontDamping = 18860, FrontRelativeDamping = 18860, RearHeight = 5.8, RearConstant = 207459, RearDamping = 20746, RearRelativeDamping = 20746,
		StrengthenSuspension = true,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 600, LimitRPM = 3500, PeakTorque = 133, PowerbandStart = 1000, PowerbandEnd = 3200, DifferentialGear = 0.292, Gears = {-0.08,0,0.07,0.13,0.2,0.28}, PowerBias = -0.6, MaxGrip = 90, GripOffset = 0, BrakePower = 80, TurnSpeed = 4, FastSteeringAngle = 8, SteeringFadeFastSpeed = 350,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 225,
		EnginePos = Vector(76.6,-0.6,41.1),
		ExhaustPositions = {
			{ pos = Vector(-52.1,-46.7,29.0), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/m3_halftrack/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/m3_halftrack/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/m3_halftrack/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/m3_halftrack/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_m4a1_mortar_carrier", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/m4a1_mortar_carrier.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_m4a1_mortar_carrier"] = {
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
			MaxElevation = 20.0,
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
						AutoLoader = true,
						Type = "Cannon",
						ExactType = "M1",
						ExactCaliber = "81",
						ReloadTime = 6,
						Sequential = false,
						ModuleID = 0,
						Sounds = {
							Shoot = { "PANPITO_81MM_TIR_1", "PANPITO_81MM_TIR_2", "PANPITO_81MM_TIR_3" },
							ShootInside = { "PANPITO_81MM_TIR_1", "PANPITO_81MM_TIR_2", "PANPITO_81MM_TIR_3" },
							Reload = { "sherman_reload" },
						},
						MuzzleFlash = "gred_arti_muzzle_blast_alt",
						Muzzles = { "w1_muzzle" },
						ShellTypes = { {
							Caliber = 81,
							ShellType = "HE",
							ExactShellType = "HE M43",
							MuzzleVelocity = 100,
							Mass = 3.1,
							TNTEquivalent = 0.6,
							TracerColor = "white",
							ForceDragCoef = true,
						} },
						MaxAmmo = 40,
						RecoilForce = 2000,
					},
			},
			TurretTraverseSpeed = 20,
			TurretElevationSpeed = 25,
			TurretTraverseSound = "panpito/armes/affut/canon_gros_lacet.wav",
			TurretElevationSound = "panpito/armes/affut/canon_gros_hausse.wav",
			TurretTraverseSoundPitch = 100, TurretTraverseSoundLevel = 80, TurretElevationSoundPitch = 100, TurretElevationSoundLevel = 80,
			TraverseOffset = -180.0,
			MinTraverse = -30.0,
			MaxTraverse = 30.0,
			MinElevation = 40.0,
			MaxElevation = 85.0,
			PoseParameters = {
				Yaw = { ["w1_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w1_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	[3] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[4] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[5] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	},
	-- chenilles : defilement de la texture (proxy TextureTransform, un materiau par cote) + galets sur os tournes par
	-- les poses spin_wheels_left/right, sons tracksounds/ (pack TFA LBDH)
	Tracks = {
		TrackMat = {
			["$basetexture"] = "models/panpito/vehicle_tracks_m2_talftrack_tracks_a_c",
			["$bumpmap"] = "models/panpito/vehicle_tracks_m2_talftrack_tracks_a_n",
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
		Smoother = 1, Divider = 75,
		LeftTrackMat = "models/panpito/vehicle_tracks_m2_talftrack_tracks_a", RightTrackMat = "models/panpito/vehicle_tracks_m2_talftrack_tracks_a_r",
		LowTrackSound = "tracksounds/tracks_light_speed_33_1.wav",
		MedTrackSound = "tracksounds/tracks_light_speed_66_1.wav",
		HighTrackSound = "tracksounds/tracks_light_speed_99_1.wav",
		TrackSoundLevel = 65, TrackSoundVolume = 0.65,
	},
	OnCSTick = function(vehicle)
		vehicle:SetPoseParameter("spin_wheels_left", vehicle.trackspin_r * 2.154)
		vehicle:SetPoseParameter("spin_wheels_right", vehicle.trackspin_l * 2.154)
	end,
	Info = { Nation = "USA", ProductionDate = "1940-1945", NumberProduced = 0, Description = "M4A1 mortar carrier (USA)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_m4a1_mortar_carrier"].Seats do
	local s = gred.simfphys["panpito_m4a1_mortar_carrier"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	hook.Add("simfphysOnSpawn", "panpito_roues_panpito_m4a1_mortar_carrier", function(ent)
		if ent:GetSpawn_List() ~= "panpito_m4a1_mortar_carrier" then return end
		timer.Simple(0.2, function()
			if not IsValid(ent) then return end
			for _, i in ipairs({3, 4}) do local w = ent.GhostWheels and ent.GhostWheels[i] if IsValid(w) then w:SetNoDraw(true) end end
		end)
	end)
end

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_m4a1_mortar_carrier", "porte_conducteur", "porte_arriere", { [4] = true, [6] = true }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_m4a1_mortar_carrier", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_m4a1_mortar_carrier", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_m4a1_mortar_carrier"] = Vector(-0.0,20.5,36.0)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_m4a1_mortar_carrier", function(ent)
		if ent:GetSpawn_List() ~= "panpito_m4a1_mortar_carrier" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

