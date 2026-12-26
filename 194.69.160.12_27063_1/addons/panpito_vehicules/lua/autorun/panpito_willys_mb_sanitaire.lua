-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_willys_mb_sanitaire.lua
-- Jeep Willys sanitaire (USA), bodygroup « brancards » : 0 = cadre sur le capot (A) ; 2 joueurs allonges sur les brancards (30/10)
-- (sanitaires/jeep/build_jeep_sanitaire.py, choix au parc automobile : RCD.PiecesPanpito.brancards) :
-- Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre car, masse 1113 kg (.def Panpito), 5 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_willys_mb_sanitaire", {
	L_HeadLampPos = Vector(60.5,16.1,39.0), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(60.5,-16.1,39.0), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(60.5,16.1,39.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(60.5,16.1,39.0), size = 38, color = Color(255,235,200,130) }, { pos = Vector(60.5,-16.1,39.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(60.5,-16.1,39.0), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(60.5,16.1,39.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(60.5,16.1,39.0), size = 38, color = Color(255,235,200,130) }, { pos = Vector(60.5,-16.1,39.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(60.5,-16.1,39.0), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-61.8,22.7,29.3), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-61.8,22.7,29.3), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-61.8,-22.9,29.3), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-61.8,-22.9,29.3), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-61.8,22.7,29.3), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-61.8,22.7,29.3), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-61.8,-22.9,29.3), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-61.8,-22.9,29.3), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "Jeep Willys sanitaire (USA)",
	Model = "models/panpito/vehicules/willys_mb_sanitaire.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 1113,
		LightsTable = "panpito_willys_mb_sanitaire",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/willys_mb_sanitaire_roue.mdl",
		CustomWheelPosFL = Vector(50.4,27.4,17.2),
		CustomWheelPosFR = Vector(50.4,-27.4,17.2),
		CustomWheelPosRL = Vector(-36.7,27.4,17.2),
		CustomWheelPosRR = Vector(-36.7,-27.4,17.2),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 25,
		FrontWheelRadius = 16.9,
		RearWheelRadius = 16.9,
		SeatOffset = Vector(-17.0,-15.9,55.9),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-10.3,-15.6,29.6), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-49.5,7.5,32.9), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-49.3,-7.5,32.9), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(35.3,43.0,55.1), ang = Angle(0,0.0,90), anim = "idle_all_01" },
			{ pos = Vector(61.5,43.0,55.1), ang = Angle(0,0.0,90), anim = "idle_all_01" },
		},
		FrontHeight = 5.8, FrontConstant = 24486, FrontDamping = 2559, FrontRelativeDamping = 2559, RearHeight = 5.8, RearConstant = 28158, RearDamping = 2814, RearRelativeDamping = 2814,
		StrengthenSuspension = false,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 750, LimitRPM = 6500, PeakTorque = 40, PowerbandStart = 2200, PowerbandEnd = 6300, DifferentialGear = 0.212, Gears = {-0.12,0,0.1,0.24,0.40}, PowerBias = .5, MaxGrip = 44, GripOffset = 0, BrakePower = 40, TurnSpeed = 8, FastSteeringAngle = 10, SteeringFadeFastSpeed = 535,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 57,
		EnginePos = Vector(41.8,-3.1,28.7),
		ExhaustPositions = {
			{ pos = Vector(-17.3,-31.1,17.4), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/willys_mb/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/willys_mb/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/willys_mb/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/willys_mb/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_willys_mb_sanitaire", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/willys_mb_sanitaire.mdl"] = { "winter" }

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_willys_mb_sanitaire"] = Vector(-23.0,15.9,21.9)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_willys_mb_sanitaire", function(ent)
		if ent:GetSpawn_List() ~= "panpito_willys_mb_sanitaire" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

