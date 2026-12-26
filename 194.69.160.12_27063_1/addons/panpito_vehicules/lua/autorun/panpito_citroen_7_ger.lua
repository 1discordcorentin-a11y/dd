-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_citroen_7_ger.lua
-- Citroen 7 ger (GER) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre car, masse 1100 kg (.def Panpito), 3 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_citroen_7_ger", {
	L_HeadLampPos = Vector(87.7,20.9,39.0), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(87.7,-20.8,39.0), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(87.7,20.9,39.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(87.7,20.9,39.0), size = 38, color = Color(255,235,200,130) }, { pos = Vector(87.7,-20.8,39.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(87.7,-20.8,39.0), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(87.7,20.9,39.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(87.7,20.9,39.0), size = 38, color = Color(255,235,200,130) }, { pos = Vector(87.7,-20.8,39.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(87.7,-20.8,39.0), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-85.4,30.6,26.8), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-85.4,30.6,26.8), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-85.4,-30.6,26.8), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-85.4,-30.6,26.8), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-85.4,30.6,26.8), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-85.4,30.6,26.8), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-85.4,-30.6,26.8), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-85.4,-30.6,26.8), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "Citroen 7 ger (GER)",
	Model = "models/panpito/vehicules/citroen_7_ger.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 1100,
		LightsTable = "panpito_citroen_7_ger",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/citroen_7_ger_roue.mdl",
		CustomWheelPosFL = Vector(74.4,34.0,16.4),
		CustomWheelPosFR = Vector(74.4,-33.9,16.4),
		CustomWheelPosRL = Vector(-60.6,34.0,16.4),
		CustomWheelPosRR = Vector(-60.6,-33.9,16.4),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 25,
		FrontWheelRadius = 16.1,
		RearWheelRadius = 16.1,
		SeatOffset = Vector(-8.1,-10.1,48.1),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-3.2,-10.7,20.1), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-40.7,12.5,21.0), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-40.7,-13.3,21.0), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 24200, FrontDamping = 2530, FrontRelativeDamping = 2530, RearHeight = 5.8, RearConstant = 27829, RearDamping = 2783, RearRelativeDamping = 2783,
		StrengthenSuspension = false,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 750, LimitRPM = 6500, PeakTorque = 42, PowerbandStart = 2200, PowerbandEnd = 6300, DifferentialGear = 0.221, Gears = {-0.12,0,0.1,0.24,0.40}, PowerBias = .5, MaxGrip = 44, GripOffset = 0, BrakePower = 40, TurnSpeed = 8, FastSteeringAngle = 10, SteeringFadeFastSpeed = 535,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 45,
		EnginePos = Vector(57.1,4.9,34.0),
		ExhaustPositions = {
			{ pos = Vector(-94.2,18.5,10.7), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/kubel/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/kubel/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/kubel/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/kubel/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_citroen_7_ger", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/citroen_7_ger.mdl"] = { "winter" }

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_citroen_7_ger"] = Vector(-14.1,10.1,14.1)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_citroen_7_ger", function(ent)
		if ent:GetSpawn_List() ~= "panpito_citroen_7_ger" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

