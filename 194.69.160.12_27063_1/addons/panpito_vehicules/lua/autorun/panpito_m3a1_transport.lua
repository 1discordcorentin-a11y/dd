-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_m3a1_transport.lua
-- M3A1 transport (USA) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre blinde, masse 5670 kg (.def Panpito), 7 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_m3a1_transport", {
	L_HeadLampPos = Vector(89.2,34.1,55.0), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(89.2,-34.2,55.0), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(89.2,34.1,55.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(89.2,34.1,55.0), size = 38, color = Color(255,235,200,130) }, { pos = Vector(89.2,-34.2,55.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(89.2,-34.2,55.0), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(89.2,34.1,55.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(89.2,34.1,55.0), size = 38, color = Color(255,235,200,130) }, { pos = Vector(89.2,-34.2,55.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(89.2,-34.2,55.0), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-123.6,33.6,39.4), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-123.6,33.6,39.4), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-123.6,-33.9,39.4), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-123.6,-33.9,39.4), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-123.6,33.6,39.4), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-123.6,33.6,39.4), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-123.6,-33.9,39.4), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-123.6,-33.9,39.4), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "M3A1 transport (USA)",
	Model = "models/panpito/vehicules/m3a1_transport.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 5670,
		LightsTable = "panpito_m3a1_transport",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/m3a1_transport_roue.mdl",
		CustomWheelPosFL = Vector(77.6,36.8,19.8),
		CustomWheelPosFR = Vector(77.6,-36.9,19.8),
		CustomWheelPosRL = Vector(-66.7,36.8,19.8),
		CustomWheelPosRR = Vector(-66.7,-36.9,19.8),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 28,
		FrontWheelRadius = 21.2,
		RearWheelRadius = 21.2,
		SeatOffset = Vector(-10.1,-20.5,69.3),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-5.7,-21.2,39.7), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-31.0,13.7,41.1), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-31.0,-12.8,41.7), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-61.5,13.1,41.6), ang = Angle(0,-270.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-60.5,-12.7,41.6), ang = Angle(0,-270.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-101.7,16.0,41.7), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-101.7,-16.0,41.7), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 124740, FrontDamping = 13040, FrontRelativeDamping = 13040, RearHeight = 5.8, RearConstant = 143451, RearDamping = 14344, RearRelativeDamping = 14344,
		StrengthenSuspension = true,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 650, LimitRPM = 4200, PeakTorque = 104, PowerbandStart = 1200, PowerbandEnd = 3800, DifferentialGear = 0.241, Gears = {-0.1,0,0.08,0.15,0.24,0.34}, PowerBias = -0.2, MaxGrip = 80, GripOffset = 0, BrakePower = 70, TurnSpeed = 4, FastSteeringAngle = 8, SteeringFadeFastSpeed = 400,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 110,
		EnginePos = Vector(50.8,-3.1,42.4),
		ExhaustPositions = {
			{ pos = Vector(-36.0,-39.4,20.7), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/m8_greyhound/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/m8_greyhound/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/m8_greyhound/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/m8_greyhound/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_m3a1_transport", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/m3a1_transport.mdl"] = { "winter" }

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_m3a1_transport", "porte_conducteur", nil, { [2] = true, [3] = true, [4] = true, [5] = true, [6] = true, [7] = true, [8] = true }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_m3a1_transport", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_m3a1_transport", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_m3a1_transport"] = Vector(-16.1,20.5,35.3)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_m3a1_transport", function(ent)
		if ent:GetSpawn_List() ~= "panpito_m3a1_transport" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

