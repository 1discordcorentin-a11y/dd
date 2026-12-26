-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_blitz3_6.lua
-- Opel Blitz 3,6 (GER) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre car, masse 2100 kg (.def Panpito), 13 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_blitz3_6", {
	L_HeadLampPos = Vector(117.2,26.0,46.1), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(117.2,-26.0,46.1), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(117.2,26.0,46.1), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(117.2,26.0,46.1), size = 38, color = Color(255,235,200,130) }, { pos = Vector(117.2,-26.0,46.1), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(117.2,-26.0,46.1), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(117.2,26.0,46.1), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(117.2,26.0,46.1), size = 38, color = Color(255,235,200,130) }, { pos = Vector(117.2,-26.0,46.1), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(117.2,-26.0,46.1), size = 38, color = Color(255,235,200,130) } },
})

local V = {
	Name = "Opel Blitz 3,6 (GER)",
	Model = "models/panpito/vehicules/blitz3_6.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 2100,
		LightsTable = "panpito_blitz3_6",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/blitz3_6_roue.mdl",
		CustomWheelPosFL = Vector(95.3,33.6,19.9),
		CustomWheelPosFR = Vector(95.3,-33.6,19.9),
		CustomWheelPosRL = Vector(-59.8,35.0,19.9),
		CustomWheelPosRR = Vector(-59.8,-35.0,19.9),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 25,
		FrontWheelRadius = 19.8,
		RearWheelRadius = 19.8,
		SeatOffset = Vector(41.3,-13.1,78.6),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(49.0,-14.6,48.9), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(5.5,35.9,64.4), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-13.5,35.9,64.4), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-41.6,35.9,64.4), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-60.1,35.9,64.4), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-84.5,35.9,64.4), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-105.8,35.9,64.4), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(5.5,-36.4,64.4), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-15.8,-35.9,64.4), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-37.0,-35.9,64.4), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-56.2,-35.9,64.4), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-79.5,-35.9,64.4), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-103.2,-35.9,64.4), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 46200, FrontDamping = 4830, FrontRelativeDamping = 4830, RearHeight = 5.8, RearConstant = 53129, RearDamping = 5313, RearRelativeDamping = 5313,
		StrengthenSuspension = false,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 750, LimitRPM = 6500, PeakTorque = 28, PowerbandStart = 2200, PowerbandEnd = 6300, DifferentialGear = 0.151, Gears = {-0.12,0,0.1,0.24,0.40}, PowerBias = .5, MaxGrip = 44, GripOffset = 0, BrakePower = 40, TurnSpeed = 8, FastSteeringAngle = 10, SteeringFadeFastSpeed = 535,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 80,
		EnginePos = Vector(101.5,-0.0,60.5),
		ExhaustPositions = {
			{ pos = Vector(-109.4,-56.1,21.9), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/blitz/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/blitz/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/blitz/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/blitz/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_blitz3_6", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/blitz3_6.mdl"] = { "desert", "winter" }

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_blitz3_6", "porte_conducteur", "porte_arriere", { [3] = true, [4] = true, [5] = true, [6] = true, [7] = true, [8] = true, [9] = true, [10] = true, [11] = true, [12] = true, [13] = true, [14] = true }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_blitz3_6", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_blitz3_6", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_blitz3_6"] = Vector(35.3,13.1,44.6)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_blitz3_6", function(ent)
		if ent:GetSpawn_List() ~= "panpito_blitz3_6" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

