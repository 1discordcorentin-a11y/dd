-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_cckw_engineer.lua
-- Cckw engineer (USA) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre camion, masse 4160 kg (.def Panpito), 1 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_cckw_engineer", {
	L_HeadLampPos = Vector(112.0,20.5,56.4), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(112.0,-20.5,56.4), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(112.0,20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(112.0,20.5,56.4), size = 38, color = Color(255,235,200,130) }, { pos = Vector(112.0,-20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(112.0,-20.5,56.4), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(112.0,20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(112.0,20.5,56.4), size = 38, color = Color(255,235,200,130) }, { pos = Vector(112.0,-20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(112.0,-20.5,56.4), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-133.9,37.5,56.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-133.9,37.5,56.5), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-133.9,-37.6,56.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-133.9,-37.6,56.5), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-133.9,37.5,56.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-133.9,37.5,56.5), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-133.9,-37.6,56.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-133.9,-37.6,56.5), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "Cckw engineer (USA)",
	Model = "models/panpito/vehicules/cckw_engineer.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 4160,
		LightsTable = "panpito_cckw_engineer",
		CustomWheels = true,
		CustomSuspensionTravel = 10,
		CustomWheelModel = "models/panpito/vehicules/cckw_engineer_roue.mdl",
		CustomWheelPosFL = Vector(91.8,35.5,22.9),
		CustomWheelPosFR = Vector(91.8,-35.5,22.9),
		CustomWheelPosRL = Vector(-94.5,34.2,22.9),
		CustomWheelPosRR = Vector(-94.5,-34.2,22.9),
		CustomWheelPosML = Vector(-46.2,34.2,22.9),
		CustomWheelPosMR = Vector(-46.2,-34.2,22.9),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 30,
		FrontWheelRadius = 21.2,
		RearWheelRadius = 21.5,
		SeatOffset = Vector(14.7,-13.0,81.4),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(17.9,-13.3,51.5), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 91520, FrontDamping = 9568, FrontRelativeDamping = 9568, RearHeight = 5.8, RearConstant = 105247, RearDamping = 10524, RearRelativeDamping = 10524,
		StrengthenSuspension = true,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 600, LimitRPM = 4000, PeakTorque = 87, PowerbandStart = 1200, PowerbandEnd = 3600, DifferentialGear = 0.237, Gears = {-0.1,0,0.08,0.16,0.26,0.36}, PowerBias = -0.3, MaxGrip = 70, GripOffset = 0, BrakePower = 60, TurnSpeed = 5, FastSteeringAngle = 8, SteeringFadeFastSpeed = 400,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 150,
		EnginePos = Vector(84.2,-0.7,48.3),
		ExhaustPositions = {
			{ pos = Vector(-24.9,36.3,35.3), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/wc51/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/wc51/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/wc51/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/wc51/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_cckw_engineer", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/cckw_engineer.mdl"] = { "winter" }

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_cckw_engineer", "porte_conducteur", "porte_arriere", {  }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_cckw_engineer", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_cckw_engineer", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_cckw_engineer"] = Vector(8.7,13.0,47.4)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_cckw_engineer", function(ent)
		if ent:GetSpawn_List() ~= "panpito_cckw_engineer" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

