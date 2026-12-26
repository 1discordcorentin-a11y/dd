-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_kubelwagen.lua
-- Kubelwagen (GER) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre car, masse 1000 kg (.def Panpito), 3 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_kubelwagen", {
	L_HeadLampPos = Vector(70.5,24.9,35.2), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(70.5,-24.9,35.2), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(70.5,24.9,35.2), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(70.5,24.9,35.2), size = 38, color = Color(255,235,200,130) }, { pos = Vector(70.5,-24.9,35.2), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(70.5,-24.9,35.2), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(70.5,24.9,35.2), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(70.5,24.9,35.2), size = 38, color = Color(255,235,200,130) }, { pos = Vector(70.5,-24.9,35.2), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(70.5,-24.9,35.2), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-75.0,24.9,42.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-75.0,24.9,42.0), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-74.9,-24.9,42.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-74.9,-24.9,42.0), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-75.0,24.9,42.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-75.0,24.9,42.0), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-74.9,-24.9,42.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-74.9,-24.9,42.0), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "Kubelwagen (GER)",
	Model = "models/panpito/vehicules/kubelwagen.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 1000,
		LightsTable = "panpito_kubelwagen",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/kubelwagen_roue.mdl",
		CustomWheelPosFL = Vector(53.4,28.8,15.9),
		CustomWheelPosFR = Vector(53.4,-28.8,15.9),
		CustomWheelPosRL = Vector(-49.8,28.9,15.9),
		CustomWheelPosRR = Vector(-49.8,-29.1,15.9),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 25,
		FrontWheelRadius = 15.7,
		RearWheelRadius = 15.7,
		SeatOffset = Vector(-3.7,-10.1,50.2),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(1.8,-10.7,21.3), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-30.9,12.5,22.9), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-30.9,-13.3,22.9), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 22000, FrontDamping = 2300, FrontRelativeDamping = 2300, RearHeight = 5.8, RearConstant = 25299, RearDamping = 2530, RearRelativeDamping = 2530,
		StrengthenSuspension = false,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 750, LimitRPM = 6500, PeakTorque = 36, PowerbandStart = 2200, PowerbandEnd = 6300, DifferentialGear = 0.191, Gears = {-0.12,0,0.1,0.24,0.40}, PowerBias = .5, MaxGrip = 44, GripOffset = 0, BrakePower = 40, TurnSpeed = 8, FastSteeringAngle = 10, SteeringFadeFastSpeed = 535,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 60,
		EnginePos = Vector(-53.9,-0.0,26.5),
		ExhaustPositions = {
			{ pos = Vector(-83.2,25.6,22.5), ang = Angle(-90,0,0) },
			{ pos = Vector(-83.2,-25.6,22.5), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/kubel/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/kubel/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/kubel/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/kubel/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_kubelwagen", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/kubelwagen.mdl"] = { "desert", "winter" }

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_kubelwagen"] = Vector(-9.7,10.1,16.2)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_kubelwagen", function(ent)
		if ent:GetSpawn_List() ~= "panpito_kubelwagen" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

