-- oink.industries
-- lua source: addons/content_pr_lbdh/lua/autorun/willy_jeep_simf.lua
local Category = "US Jeep COD"

local IV = {
	Name = "US Jeep",
	Model = "models/jeep_willy_simf/jeep_willy_cod.mdl",
	Class = "gmod_sent_vehicle_fphysics_base",
	Category = Category,
	SpawnOffset = Vector(0,0,20),
	

	Members = {
		Mass = 1500,
		LightsTable = "jeep_us",
		
		CustomWheels = true,
		CustomSuspensionTravel = 20,
				
		CustomWheelModel = "models/jeep_willy_simf/jeep_willy_wheel.mdl",
		CustomWheelPosFL = Vector(-10,65,10),
		CustomWheelPosFR = Vector(36,65,10),
		CustomWheelPosRL = Vector(-10,-15,10),	
		CustomWheelPosRR = Vector(36,-15,10),
		CustomWheelAngleOffset = Angle(0,90,0),
		
		CustomSteerAngle = 30,
		
		SeatOffset = Vector(4,-2,45),
		SeatPitch = 0,
		SeatYaw = 360,
		
		PassengerSeats = {
			{
				pos = Vector(28,13,15),
				ang = Angle(0,360,10)
			},
			{
				pos = Vector(15,-25,15),
				ang = Angle(0,360,10)
			},
		},
		
		ExhaustPositions = {
			{
				pos = Vector(0,-35,5),
				ang = Angle(-180,180,0)
			},
			{
				pos = Vector(0,-35,5),
				ang = Angle(-180,180,0)
			},

		},
		
		FrontWheelRadius = 15,
		FrontHeight = 6.5,
		FrontConstant = 40000,
		FrontDamping = 2200,
		FrontRelativeDamping = 2200,
		
        RearWheelRadius = 15,
		RearHeight = 6.5,
		RearConstant = 40000,
		RearDamping = 2200,
		RearRelativeDamping = 2200,

		TurnSpeed = 9,
		
		
		FastSteeringAngle = 1000,
		SteeringFadeFastSpeed = 535,

		MaxHealth = 2000,
		
		MaxGrip = 37,
		Efficiency = 1.0,
		GripOffset = -2,
		BrakePower = 40,
		
		IdleRPM = 650,
		LimitRPM = 5000,
		PeakTorque = 80,
		Revlimiter = false,
		PowerbandStart = 1000,
		PowerbandEnd = 4500,
		Turbocharged = false,
		
		PowerBias = 0,
		
		EngineSoundPreset = 0,
		
	    Sound_Idle = "simulated_vehicles/jeep/jeep_idle.wav",
		Sound_IdlePitch = 0.8,
		
		Sound_Mid = "simulated_vehicles/jeep/jeep_mid.wav",
		Sound_MidPitch = 0.8,
		Sound_MidVolume = 3,
		Sound_MidFadeOutRPMpercent = 57,		-- at wich percentage of limitrpm the sound fades out
		Sound_MidFadeOutRate = 0.476,                    --how fast it fades out   0 = instant       1 = never
		
		Sound_High = "simulated_vehicles/jeep/jeep_low.wav",
		Sound_HighPitch = 0.6,
		Sound_HighVolume = 7.0,
		Sound_HighFadeInRPMpercent = 30,
		Sound_HighFadeInRate = 0.19,
		
		Sound_Throttle = "",		-- mutes the default throttle sound
		Sound_ThrottlePitch = 0,
		Sound_ThrottleVolume = 0,		
		
		snd_horn = "simulated_vehicles/horn_1.wav",
		
		DifferentialGear = 0.8,
		Gears = {-0.12,0,0.06,0.12,0.21,0.32,0.42}
	}
}
list.Set( "simfphys_vehicles", "sim_fphys_jeep_uscod", IV )

local light_table = {

	L_HeadLampPos = Vector(-3,80,30),
	L_HeadLampAng = Angle(0,90,0),

	R_HeadLampPos = Vector(28,80,30),
	R_HeadLampAng = Angle(0,90,0),

	L_RearLampPos = Vector(-11.5,-40,19.5),
	L_RearLampAng = Angle(0,-90, 0),

	R_RearLampPos = Vector(37,-40,19.5),
	R_RearLampAng = Angle(0,-90,0),
	
	Headlight_sprites = { 
		Vector(-3,80,30),
		Vector(28,80,30),
	},
	Headlamp_sprites = { 
		Vector(-14,72,33),
		Vector(-14,72,33),
	},
	Rearlight_sprites = {
		Vector(-11.5,-40,19.5),
		Vector(37,-40,19.5),
	},
}
list.Set( "simfphys_lights", "jeep_us", light_table)

