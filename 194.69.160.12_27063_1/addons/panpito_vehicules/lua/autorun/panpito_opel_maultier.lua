-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_opel_maultier.lua
-- Opel maultier (GER) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre semi, masse 3800 kg (.def Panpito), 1 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_opel_maultier", {
	L_HeadLampPos = Vector(120.3,26.0,45.7), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(120.3,-26.0,45.7), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(120.3,26.0,45.7), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(120.3,26.0,45.7), size = 38, color = Color(255,235,200,130) }, { pos = Vector(120.3,-26.0,45.7), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(120.3,-26.0,45.7), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(120.3,26.0,45.7), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(120.3,26.0,45.7), size = 38, color = Color(255,235,200,130) }, { pos = Vector(120.3,-26.0,45.7), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(120.3,-26.0,45.7), size = 38, color = Color(255,235,200,130) } },
})

local V = {
	Name = "Opel maultier (GER)",
	Model = "models/panpito/vehicules/opel_maultier.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 3800,
		LightsTable = "panpito_opel_maultier",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/opel_maultier_roue.mdl",
		CustomWheelPosFL = Vector(97.9,33.4,19.2),
		CustomWheelPosFR = Vector(97.8,-33.4,19.2),
		CustomWheelPosRL = Vector(-101.8,37.4,21.2),
		CustomWheelPosRR = Vector(-101.8,-37.8,21.2),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 28,
		FrontWheelRadius = 18.9,
		RearWheelRadius = 21.5,
		SeatOffset = Vector(43.9,-14.2,78.2),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(52.5,-13.4,48.4), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 83600, FrontDamping = 8740, FrontRelativeDamping = 8740, RearHeight = 5.8, RearConstant = 96139, RearDamping = 9614, RearRelativeDamping = 9614,
		StrengthenSuspension = true,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 600, LimitRPM = 3500, PeakTorque = 90, PowerbandStart = 1000, PowerbandEnd = 3200, DifferentialGear = 0.197, Gears = {-0.08,0,0.07,0.13,0.2,0.28}, PowerBias = -0.6, MaxGrip = 90, GripOffset = 0, BrakePower = 80, TurnSpeed = 4, FastSteeringAngle = 8, SteeringFadeFastSpeed = 350,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 80,
		EnginePos = Vector(105.4,-0.0,48.1),
		ExhaustPositions = {
			{ pos = Vector(40.6,-41.0,25.4), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/sdkfz251/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/sdkfz251/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/sdkfz251/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/sdkfz251/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_opel_maultier", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/opel_maultier.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_opel_maultier"] = {
	Seats = {
	[0] = { ArcadeMode = { FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,10) } },
	[1] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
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
		Smoother = 1, Divider = 94,
		LeftTrackMat = "models/panpito/vehicle_tracks_maultier_tracks_a", RightTrackMat = "models/panpito/vehicle_tracks_maultier_tracks_a_r",
		LowTrackSound = "tracksounds/tracks_light_speed_33_1.wav",
		MedTrackSound = "tracksounds/tracks_light_speed_66_1.wav",
		HighTrackSound = "tracksounds/tracks_light_speed_99_1.wav",
		TrackSoundLevel = 65, TrackSoundVolume = 0.65,
	},
	OnCSTick = function(vehicle)
		vehicle:SetPoseParameter("spin_wheels_left", vehicle.trackspin_r * 0.949)
		vehicle:SetPoseParameter("spin_wheels_right", vehicle.trackspin_l * 0.949)
	end,
	Info = { Nation = "Germany", ProductionDate = "1940-1945", NumberProduced = 0, Description = "Opel maultier (GER)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_opel_maultier"].Seats do
	local s = gred.simfphys["panpito_opel_maultier"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	hook.Add("simfphysOnSpawn", "panpito_roues_panpito_opel_maultier", function(ent)
		if ent:GetSpawn_List() ~= "panpito_opel_maultier" then return end
		timer.Simple(0.2, function()
			if not IsValid(ent) then return end
			for _, i in ipairs({3, 4}) do local w = ent.GhostWheels and ent.GhostWheels[i] if IsValid(w) then w:SetNoDraw(true) end end
		end)
	end)
end

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_opel_maultier", "porte_conducteur", "porte_arriere", {  }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_opel_maultier", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_opel_maultier", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_opel_maultier"] = Vector(37.9,14.2,44.2)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_opel_maultier", function(ent)
		if ent:GetSpawn_List() ~= "panpito_opel_maultier" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

