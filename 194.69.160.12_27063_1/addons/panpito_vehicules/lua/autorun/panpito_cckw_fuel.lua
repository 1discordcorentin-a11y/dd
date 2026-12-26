-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_cckw_fuel.lua
-- Cckw fuel (USA) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre camion, masse 4700 kg (.def Panpito), 1 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_cckw_fuel", {
	L_HeadLampPos = Vector(128.6,20.5,56.4), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(128.6,-20.5,56.4), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(128.6,20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(128.6,20.5,56.4), size = 38, color = Color(255,235,200,130) }, { pos = Vector(128.6,-20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(128.6,-20.5,56.4), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(128.6,20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(128.6,20.5,56.4), size = 38, color = Color(255,235,200,130) }, { pos = Vector(128.6,-20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(128.6,-20.5,56.4), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-128.3,38.0,48.4), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-128.3,38.0,48.4), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-128.3,-37.8,48.3), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-128.3,-37.8,48.3), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-128.3,38.0,48.4), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-128.3,38.0,48.4), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-128.3,-37.8,48.3), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-128.3,-37.8,48.3), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "Cckw fuel (USA)",
	Model = "models/panpito/vehicules/cckw_fuel.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 4700,
		LightsTable = "panpito_cckw_fuel",
		CustomWheels = true,
		CustomSuspensionTravel = 10,
		CustomWheelModel = "models/panpito/vehicules/cckw_fuel_roue.mdl",
		CustomWheelPosFL = Vector(108.2,38.2,22.4),
		CustomWheelPosFR = Vector(108.2,-38.2,22.4),
		CustomWheelPosRL = Vector(-99.3,36.0,22.4),
		CustomWheelPosRR = Vector(-99.3,-36.0,22.4),
		CustomWheelPosML = Vector(-51.1,36.0,22.4),
		CustomWheelPosMR = Vector(-51.1,-36.0,22.4),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 30,
		FrontWheelRadius = 21.3,
		RearWheelRadius = 21.3,
		SeatOffset = Vector(38.2,-19.8,82.1),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(34.9,-15.5,52.7), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 103400, FrontDamping = 10810, FrontRelativeDamping = 10810, RearHeight = 5.8, RearConstant = 118909, RearDamping = 11891, RearRelativeDamping = 11891,
		StrengthenSuspension = true,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 600, LimitRPM = 4000, PeakTorque = 87, PowerbandStart = 1200, PowerbandEnd = 3600, DifferentialGear = 0.238, Gears = {-0.1,0,0.08,0.16,0.26,0.36}, PowerBias = -0.3, MaxGrip = 70, GripOffset = 0, BrakePower = 60, TurnSpeed = 5, FastSteeringAngle = 8, SteeringFadeFastSpeed = 400,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 150,
		EnginePos = Vector(103.6,-0.7,50.2),
		ExhaustPositions = {
			{ pos = Vector(-28.9,31.9,35.2), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/wc51/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/wc51/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/wc51/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/wc51/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_cckw_fuel", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/cckw_fuel.mdl"] = { "winter" }

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_cckw_fuel"] = Vector(32.2,19.8,48.1)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_cckw_fuel", function(ent)
		if ent:GetSpawn_List() ~= "panpito_cckw_fuel" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

