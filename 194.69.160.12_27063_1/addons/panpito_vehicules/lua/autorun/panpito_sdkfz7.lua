-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_sdkfz7.lua
-- Sd.Kfz. 7 (GER) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre semi, masse 9750 kg (.def Panpito), 10 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_sdkfz7", {
	L_HeadLampPos = Vector(133.3,27.0,46.8), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(133.3,-27.0,46.8), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(133.3,27.0,46.8), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(133.3,27.0,46.8), size = 38, color = Color(255,235,200,130) }, { pos = Vector(133.3,-27.0,46.8), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(133.3,-27.0,46.8), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(133.3,27.0,46.8), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(133.3,27.0,46.8), size = 38, color = Color(255,235,200,130) }, { pos = Vector(133.3,-27.0,46.8), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(133.3,-27.0,46.8), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-148.8,32.4,49.8), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-148.8,32.4,49.8), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-148.8,-33.6,51.7), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-148.8,-33.6,51.7), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-148.8,32.4,49.8), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-148.8,32.4,49.8), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-148.8,-33.6,51.7), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-148.8,-33.6,51.7), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "Sd.Kfz. 7 (GER)",
	Model = "models/panpito/vehicules/sdkfz7.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 9750,
		LightsTable = "panpito_sdkfz7",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/sdkfz7_roue.mdl",
		CustomWheelPosFL = Vector(114.8,45.6,18.8),
		CustomWheelPosFR = Vector(114.9,-44.8,18.9),
		CustomWheelPosRL = Vector(-109.7,41.6,22.1),
		CustomWheelPosRR = Vector(-109.7,-40.3,22.5),
		-- LBDH 18/12 (« bloque des que les roues avant ne touchent plus le sol », pont de Pont-Hebert, bosses) : la
		-- collision de la caisse descend jusqu'au bas des chenilles (z 3 a 9, de x -110 a +60) ; seules les roues avant
		-- (x 115) et une paire cachee au bout arriere des chenilles (x -110) portaient et tiraient. Sur une bosse ou un dos
		-- d'ane, l'avant des chenilles se posait dessus, les roues avant decollaient et il ne restait que la paire arriere.
		-- Deux roues motrices cachees sous l'avant des chenilles (barbotin), meme rayon et meme hauteur que l'arriere.
		CustomWheelPosML = Vector(45.0,41.6,22.1),
		CustomWheelPosMR = Vector(45.0,-40.3,22.5),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 28,
		FrontWheelRadius = 22.9,
		RearWheelRadius = 25.0,
		SeatOffset = Vector(20.6,-19.1,94.0),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(23.3,-34.8,64.4), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-36.1,13.4,82.1), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-25.5,-11.4,64.4), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-26.3,33.4,64.4), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-25.7,-36.1,64.4), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-69.1,12.0,64.4), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-80.0,-12.1,82.1), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-68.8,32.8,64.4), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-69.1,-35.2,64.4), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(16.9,-8.2,59.7), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
		},
		-- LBDH 18/12 : PowerBias -0.6 -> -0.5 (avant 75 %, chaque roue de chenille 25 % au lieu de 20 %) et couple 104 -> 83 :
		-- meme poussee totale sur le plat (2,5 parts x 83 = 2 parts x 104), deux fois plus sur les chenilles seules quand
		-- l'avant decolle. -0.5 garde le couple de cabrage simfphys a zero (dt_mul = PowerBias + 0.5), comme -0.6.
		FrontHeight = 5.8, FrontConstant = 214500, FrontDamping = 22425, FrontRelativeDamping = 22425, RearHeight = 5.8, RearConstant = 246674, RearDamping = 24667, RearRelativeDamping = 24667,
		StrengthenSuspension = true,
		Efficiency = 1,
		IsArmored = true,
		BulletProofTires = true,
		IdleRPM = 600, LimitRPM = 3500, PeakTorque = 83, PowerbandStart = 1000, PowerbandEnd = 3200, DifferentialGear = 0.211, Gears = {-0.08,0,0.07,0.13,0.2,0.28}, PowerBias = -0.5, MaxGrip = 98, GripOffset = 0, BrakePower = 80, TurnSpeed = 4, FastSteeringAngle = 8, SteeringFadeFastSpeed = 350,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 203,
		EnginePos = Vector(68.8,-0.0,79.0),
		ExhaustPositions = {
			{ pos = Vector(71.2,43.1,31.6), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/sdkfz251/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/sdkfz251/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/sdkfz251/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/sdkfz251/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_sdkfz7", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/sdkfz7.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_sdkfz7"] = {
	Seats = {
	[0] = { ArcadeMode = { FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,10) } },
	[1] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[2] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[3] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[4] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[5] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[6] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[7] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[8] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[9] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[10] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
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
		Smoother = 1, Divider = 230, -- LBDH 18/12 : 115 -> 230, Gredwitch additionne les roues 3+5 et 4+6
		LeftTrackMat = "models/panpito/vehicle_tracks_track_sdkfz7_a", RightTrackMat = "models/panpito/vehicle_tracks_track_sdkfz7_a_r",
		LowTrackSound = "tracksounds/tracks_heavy_speed_33_1.wav",
		MedTrackSound = "tracksounds/tracks_heavy_speed_66_1.wav",
		HighTrackSound = "tracksounds/tracks_heavy_speed_99_1.wav",
		TrackSoundLevel = 65, TrackSoundVolume = 0.65,
	},
	OnCSTick = function(vehicle)
		-- LBDH 18/12 : 0.848 -> 0.424, trackspin additionne desormais deux roues par cote (arriere + barbotin)
		vehicle:SetPoseParameter("spin_wheels_left", vehicle.trackspin_r * 0.424)
		vehicle:SetPoseParameter("spin_wheels_right", vehicle.trackspin_l * 0.424)
	end,
	Info = { Nation = "Germany", ProductionDate = "1940-1945", NumberProduced = 0, Description = "Sd.Kfz. 7 (GER)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_sdkfz7"].Seats do
	local s = gred.simfphys["panpito_sdkfz7"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	hook.Add("simfphysOnSpawn", "panpito_roues_panpito_sdkfz7", function(ent)
		if ent:GetSpawn_List() ~= "panpito_sdkfz7" then return end
		timer.Simple(0.2, function()
			if not IsValid(ent) then return end
			for _, i in ipairs({3, 4, 5, 6}) do local w = ent.GhostWheels and ent.GhostWheels[i] if IsValid(w) then w:SetNoDraw(true) end end
		end)
	end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_sdkfz7"] = Vector(14.6,19.1,60.0)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_sdkfz7", function(ent)
		if ent:GetSpawn_List() ~= "panpito_sdkfz7" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

