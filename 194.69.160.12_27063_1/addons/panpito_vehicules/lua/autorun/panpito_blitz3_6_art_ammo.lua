-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_blitz3_6_art_ammo.lua
-- Opel Blitz 3,6 art ammo (GER) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre camion, masse 3600 kg (.def Panpito), 1 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_blitz3_6_art_ammo", {
	L_HeadLampPos = Vector(117.2,25.6,46.1), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(117.2,-26.4,46.1), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(117.2,25.6,46.1), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(117.2,25.6,46.1), size = 38, color = Color(255,235,200,130) }, { pos = Vector(117.2,-26.4,46.1), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(117.2,-26.4,46.1), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(117.2,25.6,46.1), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(117.2,25.6,46.1), size = 38, color = Color(255,235,200,130) }, { pos = Vector(117.2,-26.4,46.1), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(117.2,-26.4,46.1), size = 38, color = Color(255,235,200,130) } },
})

local V = {
	Name = "Opel Blitz 3,6 art ammo (GER)",
	Model = "models/panpito/vehicules/blitz3_6_art_ammo.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 3600,
		LightsTable = "panpito_blitz3_6_art_ammo",
		CustomWheels = true,
		CustomSuspensionTravel = 10,
		CustomWheelModel = "models/panpito/vehicules/blitz3_6_art_ammo_roue.mdl",
		CustomWheelPosFL = Vector(95.3,33.2,19.6),
		CustomWheelPosFR = Vector(95.3,-34.0,19.6),
		CustomWheelPosRL = Vector(-59.8,34.6,19.6),
		CustomWheelPosRR = Vector(-59.8,-35.4,19.6),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 30,
		FrontWheelRadius = 19.6,
		RearWheelRadius = 19.6,
		SeatOffset = Vector(41.3,-12.7,78.6),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(49.0,-15.0,48.9), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 79200, FrontDamping = 8280, FrontRelativeDamping = 8280, RearHeight = 5.8, RearConstant = 91080, RearDamping = 9108, RearRelativeDamping = 9108,
		StrengthenSuspension = true,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 600, LimitRPM = 4000, PeakTorque = 105, PowerbandStart = 1200, PowerbandEnd = 3600, DifferentialGear = 0.287, Gears = {-0.1,0,0.08,0.16,0.26,0.36}, PowerBias = -0.3, MaxGrip = 70, GripOffset = 0, BrakePower = 60, TurnSpeed = 5, FastSteeringAngle = 8, SteeringFadeFastSpeed = 400,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 80,
		EnginePos = Vector(101.5,-0.4,60.5),
		ExhaustPositions = {
			{ pos = Vector(-108.5,-52.9,21.7), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/blitz/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/blitz/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/blitz/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/blitz/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_blitz3_6_art_ammo", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/blitz3_6_art_ammo.mdl"] = { "desert", "winter" }

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_blitz3_6_art_ammo", "porte_conducteur", nil, {  }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_blitz3_6_art_ammo", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_blitz3_6_art_ammo", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_blitz3_6_art_ammo"] = Vector(35.3,12.7,44.6)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_blitz3_6_art_ammo", function(ent)
		if ent:GetSpawn_List() ~= "panpito_blitz3_6_art_ammo" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

