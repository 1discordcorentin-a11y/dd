-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_m20.lua
-- M20 (USA) : Panpito -> simfphys + Gredwitch (finitions du 25/10, panpito/serie_panpito2.py).
-- Genre blinde, masse 7100 kg (.def Panpito), 10 places + conducteur. Repere du modele : x avant, y gauche, z haut.
list.Set("simfphys_lights", "panpito_m20", {
	L_HeadLampPos = Vector(98.9,24.6,59.1), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(98.9,-24.6,59.1), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = { { pos = Vector(98.9,24.6,59.1), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(98.9,24.6,59.1), size = 38, color = Color(255,235,200,130) }, { pos = Vector(98.9,-24.6,59.1), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(98.9,-24.6,59.1), size = 38, color = Color(255,235,200,130) } },
	Headlamp_sprites = { { pos = Vector(98.9,24.6,59.1), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(98.9,24.6,59.1), size = 38, color = Color(255,235,200,130) }, { pos = Vector(98.9,-24.6,59.1), size = 14, material = "sprites/light_ignorez", color = Color(255,240,215,255) }, { pos = Vector(98.9,-24.6,59.1), size = 38, color = Color(255,235,200,130) } },
	Rearlight_sprites = { { pos = Vector(-108.6,30.7,60.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-108.6,30.7,60.0), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-108.6,-30.8,60.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-108.6,-30.8,60.0), size = 26, color = Color(255,30,20,150) } },
	Brakelight_sprites = { { pos = Vector(-108.6,30.7,60.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-108.6,30.7,60.0), size = 26, color = Color(255,30,20,150) }, { pos = Vector(-108.6,-30.8,60.0), size = 10, material = "sprites/light_ignorez", color = Color(255,40,25,255) }, { pos = Vector(-108.6,-30.8,60.0), size = 26, color = Color(255,30,20,150) } },
})

local V = {
	Name = "M20 (USA)",
	Model = "models/panpito/vehicules/m20.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = "Véhicules Panpito (test)",
	SpawnOffset = Vector(0,0,8),
	Members = {
		Mass = 7100,
		LightsTable = "panpito_m20",
		CustomWheels = true,
		CustomSuspensionTravel = 8,
		CustomWheelModel = "models/panpito/vehicules/m20_roue.mdl",
		CustomWheelPosFL = Vector(70.0,45.4,23.9),
		CustomWheelPosFR = Vector(70.0,-45.4,23.9),
		CustomWheelPosRL = Vector(-79.3,45.4,23.9),
		CustomWheelPosRR = Vector(-79.3,-45.4,23.9),
		CustomWheelPosML = Vector(-23.9,45.4,23.9),
		CustomWheelPosMR = Vector(-23.9,-45.4,23.9),
		CustomWheelAngleOffset = Angle(0,0,0),
		CustomSteerAngle = 28,
		FrontWheelRadius = 24.5,
		RearWheelRadius = 24.5,
		SeatOffset = Vector(45.1,-14.2,57.7),
		SeatPitch = 0,
		SeatYaw = 90,
		PassengerSeats = {
			{ pos = Vector(-24.7,0.1,46.5), ang = Angle(0,-90.0,0), anim = "idle_all_01" },
			{ pos = Vector(56.6,-15.1,29.5), ang = Angle(0,-90.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(30.0,-20.9,44.4), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(22.3,24.8,44.5), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(1.8,-24.6,44.5), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-1.4,24.4,44.5), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-65.5,38.5,63.8), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-60.4,-24.4,70.4), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-95.0,45.5,60.6), ang = Angle(0,0.0,0), anim = "sit_rollercoaster" },
			{ pos = Vector(-102.9,-20.9,60.3), ang = Angle(0,-180.0,0), anim = "sit_rollercoaster" },
		},
		FrontHeight = 5.8, FrontConstant = 156200, FrontDamping = 16329, FrontRelativeDamping = 16329, RearHeight = 5.8, RearConstant = 179630, RearDamping = 17961, RearRelativeDamping = 17961,
		StrengthenSuspension = true,
		Efficiency = 1,
		BulletProofTires = false,
		IdleRPM = 650, LimitRPM = 4200, PeakTorque = 110, PowerbandStart = 1200, PowerbandEnd = 3800, DifferentialGear = 0.255, Gears = {-0.1,0,0.08,0.15,0.24,0.34}, PowerBias = -0.2, MaxGrip = 80, GripOffset = 0, BrakePower = 70, TurnSpeed = 4, FastSteeringAngle = 8, SteeringFadeFastSpeed = 400,
		FuelFillPos = Vector(-20,-30,40),
		FuelType = FUELTYPE_PETROL,
		FuelTankSize = 200,
		EnginePos = Vector(-81.5,-0.0,44.8),
		ExhaustPositions = {
			{ pos = Vector(-108.6,-37.8,54.8), ang = Angle(-90,0,0) },
		},
		EngineSoundPreset = 0,
		Sound_Idle = "panpito/m8_greyhound/idle.wav", Sound_IdleVolume = 1, Sound_IdlePitch = 1,
		Sound_Mid = "panpito/m8_greyhound/full.wav", Sound_MidPitch = 0.8, Sound_MidVolume = 1, Sound_MidFadeOutRPMpercent = 80, Sound_MidFadeOutRate = 0.5,
		Sound_High = "panpito/m8_greyhound/full.wav", Sound_HighPitch = 1.1, Sound_HighVolume = 1, Sound_HighFadeInRPMpercent = 80, Sound_HighFadeInRate = 0.5,
		Sound_Throttle = "panpito/m8_greyhound/exhaust1.wav", Sound_ThrottlePitch = 1, Sound_ThrottleVolume = 0.6,
		snd_horn = "simulated_vehicles/horn_1.wav",
	},
}
list.Set("simfphys_vehicles", "panpito_m20", V)
LBDH_SAISONS = LBDH_SAISONS or {}
LBDH_SAISONS["models/panpito/vehicules/m20.mdl"] = { "winter" }

-- Postes de tir Gredwitch (affuts Panpito : poses w<k>_yaw / w<k>_pitch, siege fixe, le corps du tireur tourne avec l'affut cote client)
gred = gred or {}
gred.simfphys = gred.simfphys or {}
gred.simfphys["panpito_m20"] = {
	Seats = {
	-- 24/12 : volets fermés et aucune pièce pour les ouvrir, le conducteur ne voyait que la caisse. Fente de conduite posée devant le blindage, comme sur le 222
	[0] = { ArcadeMode = { FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,10),
		ViewPort = {
			Model = "models/gredwitch/viewports/viewport_driver.mdl", ModelPosOffset = Vector(5.15,0,-0.25), ModelAngOffset = Angle(0,180,0),
			Pos = Vector(74,14.2,70), Ang = Angle(0,0,0), MinAng = Angle(-7,-7,-90), MaxAng = Angle(7,7,90), FreeView = true,
		} } },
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
						Caliber = "wac_base_12mm",
						ModuleID = 0,
						ExactCaliber = "12.7",
						Sequential = false,
						Muzzles = { "w0_muzzle" },
						FireRate = 550,
						Sounds = {
							Loop = { "PANPITO_BROWNING_M2_LOOP" },
							Stop = { "PANPITO_BROWNING_M2_STOP_1", "PANPITO_BROWNING_M2_STOP_2", "PANPITO_BROWNING_M2_STOP_3" },
							Reload = { "GRED_M2HB_RELOAD" },
						},
						Spread = 0.3,
						ReloadTime = 10,
						Ammo = 200,
						MuzzleFlash = "muzzleflash_mg42_3p",
						TracerColor = "red",
						LBDH_Fx = { "flash_gun_hmg_m2hb" },
						OnShoot = function(veh) if Panpito_Douille then Panpito_Douille(veh, "w0_douille") end end,
				},
			},
			TurretTraverseSpeed = 40,
			TurretElevationSpeed = 40,
			TraverseOffset = 0.0,
			MinTraverse = -180.0,
			MaxTraverse = 180.0,
			MinElevation = -20.0,
			MaxElevation = 80.0,
			PoseParameters = {
				Yaw = { ["w0_yaw"] = { Offset = 0, Invert = false, ModuleName = "MG", ModuleID = 1 } },
				Pitch = { ["w0_pitch"] = { Offset = 0, Invert = true, ModuleName = "MG", ModuleID = 1 } },
			},
		},
	},
	[2] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[3] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[4] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[5] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[6] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[7] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[8] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[9] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	[10] = { ArcadeMode = { Outside = true, FirstPersonViewPos = Vector(0,0,0), ThirdPersonViewPos = Vector(0,0,30) } },
	},
	Info = { Nation = "USA", ProductionDate = "1940-1945", NumberProduced = 0, Description = "M20 (USA)", BattleRating = 1 },
}
for i = 0, #gred.simfphys["panpito_m20"].Seats do
	local s = gred.simfphys["panpito_m20"].Seats[i]
	if s then s.NormalMode = s.ArcadeMode end
end

if SERVER then
	LBDH_SiegesConducteur = LBDH_SiegesConducteur or {}
	LBDH_SiegesConducteur["panpito_m20"] = Vector(39.1,14.2,23.7)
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
	hook.Add("simfphysOnSpawn", "lbdh_siege_panpito_m20", function(ent)
		if ent:GetSpawn_List() ~= "panpito_m20" then return end
		timer.Simple(0, function() if LBDH_PlacerConducteur then LBDH_PlacerConducteur(ent) end end)
	end)
end

