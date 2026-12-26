-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_cckw.lua
-- Cckw (USA) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre camion, masse 4000 kg (.def Panpito), 13 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_cckw", {
	L_HeadLampPos = Vector(128.6,20.5,56.4), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(128.6,-20.5,56.4), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(128.6,20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(128.6,20.5,56.4), size = 38, color = Color(255,235,200,130) }, { pos = Vector(128.6,-20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(128.6,-20.5,56.4), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(128.6,20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(128.6,20.5,56.4), size = 38, color = Color(255,235,200,130) }, { pos = Vector(128.6,-20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(128.6,-20.5,56.4), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-136.0,31.3,43.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-136.0,31.3,43.5), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-136.0,-31.3,43.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-136.0,-31.3,43.5), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-136.0,31.3,43.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-136.0,31.3,43.5), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-136.0,-31.3,43.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-136.0,-31.3,43.5), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "Cckw (USA)",
	Model = "models/panpito/vehicules/cckw.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 4000,
		LightsTable = "panpito_cckw",
		CustomWheels = true,
		CustomSuspensionTravel = 10,
		CustomWheelModel = "models/panpito/vehicules/cckw_roue.mdl",
		CustomWheelPosFL = Vector(108.2,38.2,22.9),
		CustomWheelPosFR = Vector(108.2,-38.2,22.9),
		CustomWheelPosRL = Vector(-99.3,36.0,22.9),
		CustomWheelPosRR = Vector(-99.3,-36.0,22.9),
		CustomWheelPosML = Vector(-51.1,36.0,22.9),
		CustomWheelPosMR = Vector(-51.1,-36.0,22.9),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 30,
		FrontWheelRadius = 21.3,
		RearWheelRadius = 21.4,
		SeatOffset = Vector(31.0,-13.0,81.1),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(33.6,-13.3,51.6), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(1.6,37.5,67.4), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-0.3,-37.5,67.4), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-48.9,37.3,67.4), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-49.6,-37.6,67.4), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-97.4,-38.1,67.4), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-96.8,37.8,67.4), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-22.8,-37.2,67.4), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-23.8,37.4,67.4), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-122.0,-37.3,67.4), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-122.0,37.9,67.4), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-73.3,37.5,67.4), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-73.1,-37.5,67.4), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 88000, FrontDamping = 9200, FrontRelativeDamping = 9200, RearHeight = 5.8, RearConstant = 101199, RearDamping = 10120, RearRelativeDamping = 10120,
		StrengthenSuspension = true,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 600, LimitRPM = 4000, PeakTorque = 87, PowerbandStart = 1200, PowerbandEnd = 3600, DifferentialGear = 0.237, Gears = {-0.1,0,0.08,0.16,0.26,0.36}, PowerBias = -0.3, MaxGrip = 70, GripOffset = 0, BrakePower = 60, TurnSpeed = 5, FastSteeringAngle = 8, SteeringFadeFastSpeed = 400,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 150,
		EnginePos = Vector(103.6,-0.7,50.2),
		ExhaustPositions = {
			{ pos = Vector(-27.8,29.0,32.5), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/wc51/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/wc51/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/wc51/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/wc51/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_cckw", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/cckw.mdl"] = { "winter" }

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_cckw", "porte_conducteur", "porte_arriere", { [5] = true, [6] = true, [7] = true, [8] = true, [9] = true, [10] = true, [11] = true, [12] = true, [13] = true, [14] = true }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_cckw", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_cckw", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_cckw"] = Vector(25.0,13.0,47.1)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_cckw", function(ent)
		if ent:GetSpawn_List() ~= "panpito_cckw" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

