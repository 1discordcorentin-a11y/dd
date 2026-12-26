-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_schwimmwagen.lua
-- Schwimmwagen (GER) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre car, masse 1345 kg (.def Panpito), 3 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_schwimmwagen", {
})

local V = {
	Name = "Schwimmwagen (GER)",
	Model = "models/panpito/vehicules/schwimmwagen.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 1345,
		LightsTable = "panpito_schwimmwagen",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/schwimmwagen_roue.mdl",
		CustomWheelPosFL = Vector(44.9,27.0,14.8),
		CustomWheelPosFR = Vector(44.9,-27.0,14.8),
		CustomWheelPosRL = Vector(-42.6,27.0,14.8),
		CustomWheelPosRR = Vector(-42.6,-27.0,14.8),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 25,
		FrontWheelRadius = 14.5,
		RearWheelRadius = 14.5,
		SeatOffset = Vector(-3.6,-10.9,46.1),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(0.1,-12.0,16.5), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-27.2,10.9,17.9), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-27.3,-12.0,17.9), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 29590, FrontDamping = 3093, FrontRelativeDamping = 3093, RearHeight = 5.8, RearConstant = 34028, RearDamping = 3402, RearRelativeDamping = 3402,
		StrengthenSuspension = false,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 750, LimitRPM = 6500, PeakTorque = 39, PowerbandStart = 2200, PowerbandEnd = 6300, DifferentialGear = 0.206, Gears = {-0.12,0,0.1,0.24,0.40}, PowerBias = .5, MaxGrip = 44, GripOffset = 0, BrakePower = 40, TurnSpeed = 8, FastSteeringAngle = 10, SteeringFadeFastSpeed = 535,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 60,
		EnginePos = Vector(-59.9,0.2,28.3),
		ExhaustPositions = {
			{ pos = Vector(-56.3,-24.1,45.7), ang = Angle(-90,0,0) },
			{ pos = Vector(-56.3,24.1,45.7), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/kubel/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/kubel/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/kubel/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/kubel/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_schwimmwagen", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/schwimmwagen.mdl"] = { "winter" }

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_schwimmwagen"] = Vector(-9.6,10.9,12.1)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_schwimmwagen", function(ent)
		if ent:GetSpawn_List() ~= "panpito_schwimmwagen" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

