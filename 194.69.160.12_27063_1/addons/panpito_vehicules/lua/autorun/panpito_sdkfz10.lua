-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_sdkfz10.lua
-- Sd.Kfz. 10 (GER) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre semi, masse 4900 kg (.def Panpito), 7 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_sdkfz10", {
	L_HeadLampPos = Vector(118.6,20.1,44.6), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(118.6,-20.1,44.6), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(118.6,20.1,44.6), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(118.6,20.1,44.6), size = 38, color = Color(255,235,200,130) }, { pos = Vector(118.6,-20.1,44.6), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(118.6,-20.1,44.6), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(118.6,20.1,44.6), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(118.6,20.1,44.6), size = 38, color = Color(255,235,200,130) }, { pos = Vector(118.6,-20.1,44.6), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(118.6,-20.1,44.6), size = 38, color = Color(255,235,200,130) } },
})

local V = {
	Name = "Sd.Kfz. 10 (GER)",
	Model = "models/panpito/vehicules/sdkfz10.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 4900,
		LightsTable = "panpito_sdkfz10",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/sdkfz10_roue.mdl",
		CustomWheelPosFL = Vector(103.9,35.7,19.1),
		CustomWheelPosFR = Vector(103.9,-35.2,19.1),
		CustomWheelPosRL = Vector(-61.1,38.3,19.7),
		CustomWheelPosRR = Vector(-61.1,-38.2,19.7),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 28,
		FrontWheelRadius = 19.4,
		RearWheelRadius = 20.6,
		SeatOffset = Vector(23.9,-17.5,59.7),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(27.6,-17.1,31.0), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-16.4,38.0,39.1), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-16.2,-21.5,30.0), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-60.5,38.3,39.1), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-59.4,-20.9,30.0), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-38.8,38.3,39.1), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-38.4,-20.9,30.0), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 107800, FrontDamping = 11270, FrontRelativeDamping = 11270, RearHeight = 5.8, RearConstant = 123969, RearDamping = 12397, RearRelativeDamping = 12397,
		StrengthenSuspension = true,
		Efficiency = 1,
		IsArmored = true,
		BulletProofTires = true,
		IdleRPM = 600, LimitRPM = 3500, PeakTorque = 151, PowerbandStart = 1000, PowerbandEnd = 3200, DifferentialGear = 0.330, Gears = {-0.08,0,0.07,0.13,0.2,0.28}, PowerBias = -0.6, MaxGrip = 90, GripOffset = 0, BrakePower = 80, TurnSpeed = 4, FastSteeringAngle = 8, SteeringFadeFastSpeed = 350,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 110,
		EnginePos = Vector(86.6,-0.0,36.8),
		ExhaustPositions = {
			{ pos = Vector(64.6,44.0,34.1), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/sdkfz251/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/sdkfz251/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/sdkfz251/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/sdkfz251/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_sdkfz10", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/sdkfz10.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_sdkfz10"] = {
	Seats = {
	[0] = { ArcadeMode = { FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,10) } },
	[1] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[2] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[3] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[4] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[5] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[6] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[7] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	},
	-- chenilles : defilement de la texture (proxy TextureTransform, un materiau par cote) + galets sur os tournes par
	-- les poses spin_wheels_left/right, sons tracksounds/ (pack TFA LBDH)
	Tracks = {
		TrackMat = {
			["$basetexture"] = "models/panpito/vehicle_tracks_tracks_kettenkrad2_a_c",
			["$bumpmap"] = "models/panpito/vehicle_tracks_tracks_kettenkrad2_a_n",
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
		Smoother = 1, Divider = 80,
		LeftTrackMat = "models/panpito/vehicle_tracks_tracks_kettenkrad2_a", RightTrackMat = "models/panpito/vehicle_tracks_tracks_kettenkrad2_a_r",
		LowTrackSound = "tracksounds/tracks_light_speed_33_1.wav",
		MedTrackSound = "tracksounds/tracks_light_speed_66_1.wav",
		HighTrackSound = "tracksounds/tracks_light_speed_99_1.wav",
		TrackSoundLevel = 65, TrackSoundVolume = 0.65,
	},
	OnCSTick = function(vehicle)
		vehicle:SetPoseParameter("spin_wheels_left", vehicle.trackspin_r * 1.038)
		vehicle:SetPoseParameter("spin_wheels_right", vehicle.trackspin_l * 1.038)
	end,
	Info = { Nation = "Germany", ProductionDate = "1940-1945", NumberProduced = 0, Description = "Sd.Kfz. 10 (GER)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_sdkfz10"].Seats do
	local s = gred.simfphys["panpito_sdkfz10"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	hook.Add("simfphysOnSpawn", "panpito_roues_panpito_sdkfz10", function(ent)
		if ent:GetSpawn_List() ~= "panpito_sdkfz10" then return end
		timer.Simple(0.2, function()
			if not IsValid(ent) then return end
			for _, i in ipairs({3, 4}) do local w = ent.GhostWheels and ent.GhostWheels[i] if IsValid(w) then w:SetNoDraw(true) end end
		end)
	end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_sdkfz10"] = Vector(17.9,17.5,25.7)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_sdkfz10", function(ent)
		if ent:GetSpawn_List() ~= "panpito_sdkfz10" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

