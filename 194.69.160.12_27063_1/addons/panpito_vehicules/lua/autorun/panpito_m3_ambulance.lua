-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_m3_ambulance.lua
-- M3 half-track ambulance (US), bodygroup « bache » : 0 = bache fermee sur arceaux (A), 1 = ouvert, arceaux seuls (B)
-- (sanitaires/m3/build_m3_ambulance.py, choix au parc automobile : RCD.PiecesPanpito.bache) :
-- Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre semi, masse 9100 kg (.def Panpito), 6 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_m3_ambulance", {
	L_HeadLampPos = Vector(105.3,36.3,56.7), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(105.3,-36.2,56.7), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(105.3,36.3,56.7), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(105.3,36.3,56.7), size = 38, color = Color(255,235,200,130) }, { pos = Vector(105.3,-36.2,56.7), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(105.3,-36.2,56.7), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(105.3,36.3,56.7), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(105.3,36.3,56.7), size = 38, color = Color(255,235,200,130) }, { pos = Vector(105.3,-36.2,56.7), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(105.3,-36.2,56.7), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-121.0,39.5,38.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-121.0,39.5,38.0), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-121.0,-39.4,38.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-121.0,-39.4,38.0), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-121.0,39.5,38.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-121.0,39.5,38.0), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-121.0,-39.4,38.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-121.0,-39.4,38.0), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "M3 half-track ambulance (US)",
	Model = "models/panpito/vehicules/m3_ambulance.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 9100,
		LightsTable = "panpito_m3_ambulance",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/m3_ambulance_roue.mdl",
		CustomWheelPosFL = Vector(96.0,37.1,18.1),
		CustomWheelPosFR = Vector(96.0,-37.1,18.1),
		CustomWheelPosRL = Vector(-100.5,36.4,23.4),
		CustomWheelPosRR = Vector(-100.5,-36.4,23.4),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 28,
		FrontWheelRadius = 21.6,
		RearWheelRadius = 26.5,
		SeatOffset = Vector(6.0,-20.5,70.0),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(10.8,-21.2,41.2), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(8.2,-1.5,45.3), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-102.1,19.1,55.9), ang = Angle(0,90.0,90), anim = "idle_all_01" },
			{ pos = Vector(-102.1,19.1,73.4), ang = Angle(0,90.0,90), anim = "idle_all_01" },
			{ pos = Vector(-102.1,-18.9,55.9), ang = Angle(0,90.0,90), anim = "idle_all_01" },
			{ pos = Vector(-102.1,-18.9,73.4), ang = Angle(0,90.0,90), anim = "idle_all_01" },
		},
		FrontHeight = 5.8, FrontConstant = 200200, FrontDamping = 20930, FrontRelativeDamping = 20930, RearHeight = 5.8, RearConstant = 230229, RearDamping = 23023, RearRelativeDamping = 23023,
		StrengthenSuspension = true,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 600, LimitRPM = 3500, PeakTorque = 134, PowerbandStart = 1000, PowerbandEnd = 3200, DifferentialGear = 0.292, Gears = {-0.08,0,0.07,0.13,0.2,0.28}, PowerBias = -0.6, MaxGrip = 91, GripOffset = 0, BrakePower = 80, TurnSpeed = 4, FastSteeringAngle = 8, SteeringFadeFastSpeed = 350,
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
list.Set("simfphys_vehicles", "panpito_m3_ambulance", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/m3_ambulance.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_m3_ambulance"] = {
	Seats = {
	[0] = { ArcadeMode = { FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,10) } },
	[1] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[2] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[3] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[4] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[5] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[6] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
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
		LowTrackSound = "tracksounds/tracks_heavy_speed_33_1.wav",
		MedTrackSound = "tracksounds/tracks_heavy_speed_66_1.wav",
		HighTrackSound = "tracksounds/tracks_heavy_speed_99_1.wav",
		TrackSoundLevel = 65, TrackSoundVolume = 0.65,
	},
	OnCSTick = function(vehicle)
		vehicle:SetPoseParameter("spin_wheels_left", vehicle.trackspin_r * 2.154)
		vehicle:SetPoseParameter("spin_wheels_right", vehicle.trackspin_l * 2.154)
	end,
	Info = { Nation = "USA", ProductionDate = "1940-1945", NumberProduced = 0, Description = "M3 half-track ambulance (US)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_m3_ambulance"].Seats do
	local s = gred.simfphys["panpito_m3_ambulance"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	hook.Add("simfphysOnSpawn", "panpito_roues_panpito_m3_ambulance", function(ent)
		if ent:GetSpawn_List() ~= "panpito_m3_ambulance" then return end
		timer.Simple(0.2, function()
			if not IsValid(ent) then return end
			for _, i in ipairs({3, 4}) do local w = ent.GhostWheels and ent.GhostWheels[i] if IsValid(w) then w:SetNoDraw(true) end end
		end)
	end)
end

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_m3_ambulance", "porte_conducteur", "porte_arriere", { [4] = true, [5] = true, [6] = true, [7] = true }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_m3_ambulance", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_m3_ambulance", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_m3_ambulance"] = Vector(-0.0,20.5,36.0)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_m3_ambulance", function(ent)
		if ent:GetSpawn_List() ~= "panpito_m3_ambulance" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

