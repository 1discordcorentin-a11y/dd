-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_kubelwagen_mg.lua
-- Kubelwagen mg (GER) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre car, masse 1000 kg (.def Panpito), 4 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_kubelwagen_mg", {
	L_HeadLampPos = Vector(70.5,24.9,35.2), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(70.5,-24.9,35.2), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(70.5,24.9,35.2), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(70.5,24.9,35.2), size = 38, color = Color(255,235,200,130) }, { pos = Vector(70.5,-24.9,35.2), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(70.5,-24.9,35.2), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(70.5,24.9,35.2), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(70.5,24.9,35.2), size = 38, color = Color(255,235,200,130) }, { pos = Vector(70.5,-24.9,35.2), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(70.5,-24.9,35.2), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-75.0,24.9,42.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-75.0,24.9,42.0), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-74.9,-24.9,42.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-74.9,-24.9,42.0), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-75.0,24.9,42.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-75.0,24.9,42.0), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-74.9,-24.9,42.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-74.9,-24.9,42.0), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "Kubelwagen mg (GER)",
	Model = "models/panpito/vehicules/kubelwagen_mg.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 1000,
		LightsTable = "panpito_kubelwagen_mg",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/kubelwagen_mg_roue.mdl",
		CustomWheelPosFL = Vector(53.4,28.8,16.0),
		CustomWheelPosFR = Vector(53.4,-28.8,16.0),
		CustomWheelPosRL = Vector(-49.8,28.9,16.0),
		CustomWheelPosRR = Vector(-49.8,-29.1,16.0),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 25,
		FrontWheelRadius = 15.7,
		RearWheelRadius = 15.7,
		SeatOffset = Vector(-3.7,-10.1,50.2),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-32.8,0.0,20.0), ang = Angle(0,-90.0,0), anim = "idle_all_01" },
			{ pos = Vector(1.8,-10.7,21.3), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-30.4,10.7,23.0), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-30.9,-10.6,22.9), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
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
list.Set("simfphys_vehicles", "panpito_kubelwagen_mg", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/kubelwagen_mg.mdl"] = { "desert", "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_kubelwagen_mg"] = {
	Seats = {
	[0] = { ArcadeMode = { FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,10) } },
	[1] = {
		ArcadeMode = {
			FirstPersonViewPos = Vector(0,0,0),
			ThirdPersonViewPos = Vector(0,0,50),
			MuzzleAttachment = "w0_muzzle",
			ViewAttachment = "w0_vue",
			LocalView = false,
			Outside = true,
			Primary = {
				{
						Type = "MG",
						Caliber = "wac_base_7mm",
						ModuleID = 0,
						ExactCaliber = "7.92",
						Sequential = false,
						Muzzles = { "w0_muzzle" },
						FireRate = 600,
						Sounds = {
							Loop = { "PANPITO_MG34_LOOP" },
							Stop = { "PANPITO_MG34_STOP_1", "PANPITO_MG34_STOP_2", "PANPITO_MG34_STOP_3" },
							Reload = { "GRED_M2HB_RELOAD" },
						},
						Spread = 0.3,
						ReloadTime = 5,
						Ammo = 250,
						MuzzleFlash = "muzzleflash_mg42_3p",
						TracerColor = "green",
						LBDH_Fx = { "flash_gun_big" },
						OnShoot = function(veh) if Panpito_Douille then Panpito_Douille(veh, "w0_douille") end end,
				},
			},
			TurretTraverseSpeed = 40,
			TurretElevationSpeed = 40,
			TraverseOffset = 0.0,
			MinTraverse = -30.0,
			MaxTraverse = 30.0,
			MinElevation = -13.0,
			MaxElevation = 55.0,
			PoseParameters = {
				Yaw = { ["w0_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w0_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	[2] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[3] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[4] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	},
	Info = { Nation = "Germany", ProductionDate = "1940-1945", NumberProduced = 0, Description = "Kubelwagen mg (GER)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_kubelwagen_mg"].Seats do
	local s = gred.simfphys["panpito_kubelwagen_mg"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_kubelwagen_mg"] = Vector(-9.7,10.1,16.2)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_kubelwagen_mg", function(ent)
		if ent:GetSpawn_List() ~= "panpito_kubelwagen_mg" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

