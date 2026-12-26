-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_cckw_art_ammo.lua
-- Cckw art ammo (USA) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre camion, masse 4800 kg (.def Panpito), 3 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_cckw_art_ammo", {
	L_HeadLampPos = Vector(128.6,20.5,56.4), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(128.6,-20.5,56.4), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(128.6,20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(128.6,20.5,56.4), size = 38, color = Color(255,235,200,130) }, { pos = Vector(128.6,-20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(128.6,-20.5,56.4), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(128.6,20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(128.6,20.5,56.4), size = 38, color = Color(255,235,200,130) }, { pos = Vector(128.6,-20.5,56.4), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(128.6,-20.5,56.4), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-139.4,37.2,55.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-139.4,37.2,55.5), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-139.4,-37.3,55.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-139.4,-37.3,55.5), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-139.4,37.2,55.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-139.4,37.2,55.5), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-139.4,-37.3,55.5), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-139.4,-37.3,55.5), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "Cckw art ammo (USA)",
	Model = "models/panpito/vehicules/cckw_art_ammo.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 4800,
		LightsTable = "panpito_cckw_art_ammo",
		CustomWheels = true,
		CustomSuspensionTravel = 10,
		CustomWheelModel = "models/panpito/vehicules/cckw_art_ammo_roue.mdl",
		CustomWheelPosFL = Vector(108.2,38.2,23.0),
		CustomWheelPosFR = Vector(108.2,-38.2,23.0),
		CustomWheelPosRL = Vector(-99.3,36.0,23.0),
		CustomWheelPosRR = Vector(-99.3,-36.0,23.0),
		CustomWheelPosML = Vector(-51.1,36.0,23.0),
		CustomWheelPosMR = Vector(-51.1,-36.0,23.0),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 30,
		FrontWheelRadius = 22.0,
		RearWheelRadius = 22.0,
		SeatOffset = Vector(36.0,-18.2,81.9),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(34.6,-17.2,52.4), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-123.3,26.0,76.1), ang = Angle(0,90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-116.3,-26.0,75.4), ang = Angle(0,90.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 105600, FrontDamping = 11040, FrontRelativeDamping = 11040, RearHeight = 5.8, RearConstant = 121439, RearDamping = 12144, RearRelativeDamping = 12144,
		StrengthenSuspension = true,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 600, LimitRPM = 4000, PeakTorque = 84, PowerbandStart = 1200, PowerbandEnd = 3600, DifferentialGear = 0.230, Gears = {-0.1,0,0.08,0.16,0.26,0.36}, PowerBias = -0.3, MaxGrip = 70, GripOffset = 0, BrakePower = 60, TurnSpeed = 5, FastSteeringAngle = 8, SteeringFadeFastSpeed = 400,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 150,
		EnginePos = Vector(103.6,-0.7,50.2),
		ExhaustPositions = {
			{ pos = Vector(-29.0,36.4,35.3), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/wc51/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/wc51/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/wc51/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/wc51/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_cckw_art_ammo", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/cckw_art_ammo.mdl"] = { "winter" }

if SERVER then
	local function porte(ply, pod, sortie) if Panpito_Porte then Panpito_Porte(pod, "panpito_cckw_art_ammo", nil, "porte_arriere", { [3] = true, [4] = true }, ply, sortie) end end
	hook.Add("PlayerEnteredVehicle", "panpito_portes_panpito_cckw_art_ammo", function(ply, pod) porte(ply, pod, false) end)
	hook.Add("PlayerLeaveVehicle", "panpito_portes_panpito_cckw_art_ammo", function(ply, pod) porte(ply, pod, true) end)
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_cckw_art_ammo"] = Vector(30.0,18.2,47.9)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_cckw_art_ammo", function(ent)
		if ent:GetSpawn_List() ~= "panpito_cckw_art_ammo" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

