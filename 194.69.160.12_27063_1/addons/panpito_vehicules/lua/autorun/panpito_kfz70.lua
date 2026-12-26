-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_kfz70.lua
-- Kfz. 70 (GER) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre camion, masse 2600 kg (.def Panpito), 9 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_kfz70", {
	L_HeadLampPos = Vector(102.7,-21.9,35.3), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(102.7,21.9,35.3), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(102.7,-21.9,35.3), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(102.7,-21.9,35.3), size = 38, color = Color(255,235,200,130) }, { pos = Vector(102.7,21.9,35.3), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(102.7,21.9,35.3), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(102.7,-21.9,35.3), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(102.7,-21.9,35.3), size = 38, color = Color(255,235,200,130) }, { pos = Vector(102.7,21.9,35.3), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(102.7,21.9,35.3), size = 38, color = Color(255,235,200,130) } },
})

local V = {
	Name = "Kfz. 70 (GER)",
	Model = "models/panpito/vehicules/kfz70.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 2600,
		LightsTable = "panpito_kfz70",
		CustomWheels = true,
		CustomSuspensionTravel = 10,
		CustomWheelModel = "models/panpito/vehicules/kfz70_roue.mdl",
		CustomWheelPosFL = Vector(75.4,35.9,17.6),
		CustomWheelPosFR = Vector(75.4,-35.9,17.6),
		CustomWheelPosRL = Vector(-68.9,35.9,17.6),
		CustomWheelPosRR = Vector(-68.9,-35.9,17.6),
		CustomWheelPosML = Vector(-30.3,35.9,17.6),
		CustomWheelPosMR = Vector(-30.3,-35.9,17.6),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 30,
		FrontWheelRadius = 16.3,
		RearWheelRadius = 16.3,
		SeatOffset = Vector(15.3,-15.0,60.2),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(20.0,-14.4,30.4), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-90.4,-28.2,46.4), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-94.1,28.2,46.4), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-62.8,-28.2,46.4), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-68.0,28.9,46.5), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-35.7,-28.2,46.4), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-40.3,28.9,46.5), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-8.9,-28.3,46.4), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-11.1,28.9,46.5), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 57200, FrontDamping = 5979, FrontRelativeDamping = 5979, RearHeight = 5.8, RearConstant = 65780, RearDamping = 6576, RearRelativeDamping = 6576,
		StrengthenSuspension = false,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 600, LimitRPM = 4000, PeakTorque = 111, PowerbandStart = 1200, PowerbandEnd = 3600, DifferentialGear = 0.302, Gears = {-0.1,0,0.08,0.16,0.26,0.36}, PowerBias = -0.3, MaxGrip = 70, GripOffset = 0, BrakePower = 60, TurnSpeed = 5, FastSteeringAngle = 8, SteeringFadeFastSpeed = 400,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 110,
		EnginePos = Vector(81.6,0.1,33.7),
		ExhaustPositions = {
			{ pos = Vector(-94.0,33.2,22.6), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/kfz70/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/kfz70/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/kfz70/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/kfz70/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_kfz70", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/kfz70.mdl"] = { "winter" }

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_kfz70", nil, "porte_arriere", { [3] = true, [4] = true, [5] = true, [6] = true, [7] = true, [8] = true, [9] = true, [10] = true }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_kfz70", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_kfz70", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_kfz70"] = Vector(9.3,15.0,26.2)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_kfz70", function(ent)
		if ent:GetSpawn_List() ~= "panpito_kfz70" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

