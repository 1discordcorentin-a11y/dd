-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_blitz3_6_sanitaire.lua
-- Opel Blitz sanitaire (GER), Kfz. 305 variante B « Luftwaffe 1944 » (sanitaires/opel/build_opel_sanitaire.py) :
-- Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre camion, masse 4100 kg (.def Panpito), 7 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_blitz3_6_sanitaire", {
	L_HeadLampPos = Vector(106.7,26.0,45.6), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(106.7,-26.0,45.6), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(106.7,26.0,45.6), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(106.7,26.0,45.6), size = 38, color = Color(255,235,200,130) }, { pos = Vector(106.7,-26.0,45.6), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(106.7,-26.0,45.6), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(106.7,26.0,45.6), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(106.7,26.0,45.6), size = 38, color = Color(255,235,200,130) }, { pos = Vector(106.7,-26.0,45.6), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(106.7,-26.0,45.6), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-135.1,30.6,24.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-135.1,30.6,24.5), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-136.3,-30.5,37.2), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-136.3,-30.5,37.2), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-135.1,30.6,24.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-135.1,30.6,24.5), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-136.3,-30.5,37.2), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-136.3,-30.5,37.2), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "Opel Blitz sanitaire (GER)",
	Model = "models/panpito/vehicules/blitz3_6_sanitaire.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 4100,
		LightsTable = "panpito_blitz3_6_sanitaire",
		CustomWheels = true,
		CustomSuspensionTravel = 10,
		CustomWheelModel = "models/panpito/vehicules/blitz3_6_sanitaire_roue.mdl",
		CustomWheelPosFL = Vector(84.9,33.6,19.2),
		CustomWheelPosFR = Vector(84.8,-33.6,19.6),
		CustomWheelPosRL = Vector(-70.3,35.0,19.7),
		CustomWheelPosRR = Vector(-70.3,-35.0,19.7),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 30,
		FrontWheelRadius = 19.6,
		RearWheelRadius = 19.6,
		SeatOffset = Vector(30.8,-13.1,78.1),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(38.5,-14.6,48.4), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-17.6,33.2,61.1), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(0.0,33.2,61.1), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-129.1,33.5,53.9), ang = Angle(0,90.0,90), anim = "idle_all_01" },
			{ pos = Vector(-129.1,-33.5,53.9), ang = Angle(0,90.0,90), anim = "idle_all_01" },
			{ pos = Vector(-129.1,33.5,87.7), ang = Angle(0,90.0,90), anim = "idle_all_01" },
			{ pos = Vector(-129.1,-33.5,87.7), ang = Angle(0,90.0,90), anim = "idle_all_01" },
		},
		FrontHeight = 5.8, FrontConstant = 90200, FrontDamping = 9430, FrontRelativeDamping = 9430, RearHeight = 5.8, RearConstant = 103729, RearDamping = 10373, RearRelativeDamping = 10373,
		StrengthenSuspension = true,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 600, LimitRPM = 4000, PeakTorque = 72, PowerbandStart = 1200, PowerbandEnd = 3600, DifferentialGear = 0.198, Gears = {-0.1,0,0.08,0.16,0.26,0.36}, PowerBias = -0.3, MaxGrip = 70, GripOffset = 0, BrakePower = 60, TurnSpeed = 5, FastSteeringAngle = 8, SteeringFadeFastSpeed = 400,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 80,
		EnginePos = Vector(93.2,-0.0,44.7),
		ExhaustPositions = {
			{ pos = Vector(-119.0,-52.5,21.2), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/blitz/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/blitz/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/blitz/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/blitz/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_blitz3_6_sanitaire", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/blitz3_6_sanitaire.mdl"] = { "winter" }

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_blitz3_6_sanitaire", "porte_conducteur", "porte_arriere", { [3] = true, [5] = true, [6] = true, [7] = true, [8] = true }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_blitz3_6_sanitaire", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_blitz3_6_sanitaire", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_blitz3_6_sanitaire"] = Vector(24.8,13.1,44.1)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_blitz3_6_sanitaire", function(ent)
		if ent:GetSpawn_List() ~= "panpito_blitz3_6_sanitaire" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

