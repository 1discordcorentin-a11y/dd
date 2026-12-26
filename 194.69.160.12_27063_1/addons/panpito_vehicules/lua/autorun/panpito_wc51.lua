-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_wc51.lua
-- Wc51 (USA) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre car, masse 2380 kg (.def Panpito), 7 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_wc51", {
	L_HeadLampPos = Vector(71.2,25.0,50.0), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(71.2,-24.8,50.0), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(71.2,25.0,50.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(71.2,25.0,50.0), size = 38, color = Color(255,235,200,130) }, { pos = Vector(71.2,-24.8,50.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(71.2,-24.8,50.0), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(71.2,25.0,50.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(71.2,25.0,50.0), size = 38, color = Color(255,235,200,130) }, { pos = Vector(71.2,-24.8,50.0), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(71.2,-24.8,50.0), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-94.5,39.1,36.9), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-94.5,39.1,36.9), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-94.5,-39.1,36.9), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-94.5,-39.1,36.9), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-94.5,39.1,36.9), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-94.5,39.1,36.9), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-94.5,-39.1,36.9), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-94.5,-39.1,36.9), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "Wc51 (USA)",
	Model = "models/panpito/vehicules/wc51.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 2380,
		LightsTable = "panpito_wc51",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/wc51_roue.mdl",
		CustomWheelPosFL = Vector(48.2,37.6,18.8),
		CustomWheelPosFR = Vector(48.2,-37.6,18.8),
		CustomWheelPosRL = Vector(-54.5,37.6,18.8),
		CustomWheelPosRR = Vector(-54.5,-37.6,18.8),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 25,
		FrontWheelRadius = 19.3,
		RearWheelRadius = 19.3,
		SeatOffset = Vector(-14.3,-11.8,69.5),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-5.8,-11.7,40.0), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-33.0,33.0,43.6), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-34.9,-33.9,43.6), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-81.9,33.9,43.6), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-81.8,-33.9,43.6), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-57.0,-33.6,44.2), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-58.3,33.0,43.6), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 52360, FrontDamping = 5474, FrontRelativeDamping = 5474, RearHeight = 5.8, RearConstant = 60213, RearDamping = 6021, RearRelativeDamping = 6021,
		StrengthenSuspension = false,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 750, LimitRPM = 6500, PeakTorque = 29, PowerbandStart = 2200, PowerbandEnd = 6300, DifferentialGear = 0.155, Gears = {-0.12,0,0.1,0.24,0.40}, PowerBias = .5, MaxGrip = 44, GripOffset = 0, BrakePower = 40, TurnSpeed = 8, FastSteeringAngle = 10, SteeringFadeFastSpeed = 535,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 114,
		EnginePos = Vector(-4.7,-0.0,34.4),
		ExhaustPositions = {
			{ pos = Vector(-28.7,-31.2,19.3), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/wc51/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/wc51/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/wc51/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/wc51/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_wc51", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/wc51.mdl"] = { "winter" }

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_wc51", nil, "porte_arriere", { [3] = true, [4] = true, [5] = true, [6] = true, [7] = true, [8] = true }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_wc51", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_wc51", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_wc51"] = Vector(-20.3,11.8,35.5)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_wc51", function(ent)
		if ent:GetSpawn_List() ~= "panpito_wc51" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

