-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_sdkfz251b.lua
-- Sd.Kfz. 251b (GER) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre semi, masse 7810 kg (.def Panpito), 9 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_sdkfz251b", {
})

local V = {
	Name = "Sd.Kfz. 251b (GER)",
	Model = "models/panpito/vehicules/sdkfz251b.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 7810,
		LightsTable = "panpito_sdkfz251b",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/sdkfz251b_roue.mdl",
		CustomWheelPosFL = Vector(102.3,37.4,15.1),
		CustomWheelPosFR = Vector(102.3,-37.4,15.1),
		CustomWheelPosRL = Vector(-76.2,35.6,16.0),
		CustomWheelPosRR = Vector(-76.2,-35.2,16.0),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 28,
		FrontWheelRadius = 18.9,
		RearWheelRadius = 19.1,
		SeatOffset = Vector(11.1,-16.2,63.7),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-19.0,20.1,36.0), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-29.0,-20.1,36.0), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-43.3,20.1,36.0), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-53.3,-20.1,36.0), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-66.0,20.1,36.0), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-76.0,-20.1,36.0), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-88.5,20.1,36.0), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-98.5,-20.1,36.0), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(15.5,-16.2,34.7), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 171820, FrontDamping = 17963, FrontRelativeDamping = 17963, RearHeight = 5.8, RearConstant = 197592, RearDamping = 19759, RearRelativeDamping = 19759,
		StrengthenSuspension = true,
		Efficiency = 1,
		IsArmored = true,
		BulletProofTires = true,
		IdleRPM = 600, LimitRPM = 3500, PeakTorque = 112, PowerbandStart = 1000, PowerbandEnd = 3200, DifferentialGear = 0.244, Gears = {-0.08,0,0.07,0.13,0.2,0.28}, PowerBias = -0.6, MaxGrip = 90, GripOffset = 0, BrakePower = 80, TurnSpeed = 4, FastSteeringAngle = 8, SteeringFadeFastSpeed = 350,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 160,
		EnginePos = Vector(78.0,-0.0,41.3),
		ExhaustPositions = {
			{ pos = Vector(69.5,47.6,31.5), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/sdkfz251/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/sdkfz251/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/sdkfz251/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/sdkfz251/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_sdkfz251b", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/sdkfz251b.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_sdkfz251b"] = {
	Seats = {
	-- 24/12 : volets fermés et aucune pièce pour les ouvrir, le conducteur ne voyait que la caisse. Fente de conduite posée devant le blindage, comme sur le 222
	[0] = { ArcadeMode = { FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,10),
		ViewPort = {
			Model = "models/gredwitch/viewports/viewport_driver.mdl", ModelPosOffset = Vector(5.15,0,-0.25), ModelAngOffset = Angle(0,180,0),
			Pos = Vector(33,16.2,74), Ang = Angle(0,0,0), MinAng = Angle(-7,-7,-90), MaxAng = Angle(7,7,90), FreeView = true,
		} } },
	[1] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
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
		Smoother = 1, Divider = 91,
		LeftTrackMat = "models/panpito/vehicle_tracks_track_sdkfz7_a", RightTrackMat = "models/panpito/vehicle_tracks_track_sdkfz7_a_r",
		LowTrackSound = "tracksounds/tracks_light_speed_33_1.wav",
		MedTrackSound = "tracksounds/tracks_light_speed_66_1.wav",
		HighTrackSound = "tracksounds/tracks_light_speed_99_1.wav",
		TrackSoundLevel = 65, TrackSoundVolume = 0.65,
	},
	OnCSTick = function(vehicle)
		vehicle:SetPoseParameter("spin_wheels_left", vehicle.trackspin_r * 0.802)
		vehicle:SetPoseParameter("spin_wheels_right", vehicle.trackspin_l * 0.802)
	end,
	Info = { Nation = "Germany", ProductionDate = "1940-1945", NumberProduced = 0, Description = "Sd.Kfz. 251b (GER)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_sdkfz251b"].Seats do
	local s = gred.simfphys["panpito_sdkfz251b"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	hook.Add("simfphysOnSpawn", "panpito_roues_panpito_sdkfz251b", function(ent)
		if ent:GetSpawn_List() ~= "panpito_sdkfz251b" then return end
		timer.Simple(0.2, function()
			if not IsValid(ent) then return end
			for _, i in ipairs({3, 4}) do local w = ent.GhostWheels and ent.GhostWheels[i] if IsValid(w) then w:SetNoDraw(true) end end
		end)
	end)
end

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_sdkfz251b", nil, "porte_arriere", { [2] = true, [3] = true, [4] = true, [5] = true, [6] = true, [7] = true, [8] = true, [9] = true }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_sdkfz251b", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_sdkfz251b", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_sdkfz251b"] = Vector(5.1,16.2,29.7)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_sdkfz251b", function(ent)
		if ent:GetSpawn_List() ~= "panpito_sdkfz251b" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

