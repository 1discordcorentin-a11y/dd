-- oink.industries
-- lua source: lua/entities/v12.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Aston Martin v12 Vantage"
ENT.GlideCategory = "Aston Martin"
ENT.ChassisModel = "models/astonmartin/v12.mdl"
ENT.ExplosionGibs = { "models/astonmartin/v12.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/v12.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 45 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -99.3925,29.1759,0.716594 ), scale = 2 },
        { pos = Vector( -99.3925,-29.1759,0.716594 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 115.5,29.2,20),color = Color(208,249,255) },
        { offset = Vector( 115.5,-29.2,20),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
--reverse
        { type = "reverse", offset = Vector( -99.694,22.1948,19.3269 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "reverse", offset = Vector( -99.694,-22.1948,19.3269 ), dir = Vector( -1, 0, 0 ), size = 15 },
--brake
	{ type = "brake", offset = Vector( -98.1852,26.1089,20.1139 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -96.0785,29.1544,19.9017 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -93.9084,31.4858,19.7813 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -98.1852,-26.1089,20.1139 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -96.0785,-29.1544,19.9017 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -93.9084,-31.4858,19.7813 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
--rear lights 
	{ type = "taillight", offset = Vector( -88.5242,34.0703,18.7722 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -87.44,34.473,20.201 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -88.6843,33.1628,21.795 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -90.8652,31.2024,22.316 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -93.1252,28.4177,22.7694 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -94.8417,25.4421,23.039 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -88.5242,-34.0703,18.7722 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -87.44,-34.473,20.201 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -88.6843,-33.1628,21.795 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -90.8652,-31.2024,22.316 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -93.1252,-28.4177,22.7694 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -94.8417,-25.4421,23.039 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
--headlights		
        { type = "headlight", offset = Vector(82.9455,33.4539,12.4186),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "low"},
        { type = "headlight", offset = Vector(82.9455,33.4539,12.4186),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "low"},
        { type = "headlight", offset = Vector(82.9455,-33.4539,12.4186),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "low"},
        { type = "headlight", offset = Vector(82.9455,-33.4539,12.4186),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "low"},
        { type = "headlight", offset = Vector(82.9455,33.4539,12.4186),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "high"},
        { type = "headlight", offset = Vector(82.9455,33.4539,12.4186),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "high"},
        { type = "headlight", offset = Vector(82.9455,-33.4539,12.4186),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "high"},
        { type = "headlight", offset = Vector(82.9455,-33.4539,12.4186),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "high"},
        { type = "headlight", offset = Vector(83.8401,28.1812,12.1163),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 25,beamType = "high"},
        { type = "headlight", offset = Vector(83.8401,28.1812,12.1163),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 25,beamType = "high"},
        { type = "headlight", offset = Vector(83.8401,-28.1812,12.1163),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 25,beamType = "high"},
        { type = "headlight", offset = Vector(83.8401,-28.1812,12.1163),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 25,beamType = "high"},					
--signals			
	{ type = "signal_left", offset = Vector( -98.936,18.2644,19.2721 ), dir = Vector( -1, 0, 0 ),size = 11, color = Color(255,93,0) },

	{ type = "signal_right", offset = Vector( -98.936,-18.2644,19.2721 ), dir = Vector( -1, 0, 0 ),size = 11, color = Color(255,93,0) },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "v12" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1700
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 800
		
        self:SetSuspensionLength( 10 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.2 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 10000 )
        self:SetMaxRPMTorque( 12800 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 5500 )
        self:SetSideTractionMultiplier( 55 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 5800 )
        self:SetSideTractionMin( 1000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

		self:CreateSeat( Vector( -32,-17,-7), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -12,20,-4), Angle( 0, -90, 16 ), Vector( 40, -80, 0 ), true )      

        self:CreateWheel( Vector( 60.5454,36.9565,5 ), {
            model = "models/astonmartin/wheel_v12.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.11, 0.4, 1.11 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 16
        } )

        self:CreateWheel( Vector( 60.5454,-36.9565,5 ), {
            model = "models/astonmartin/wheel_v12.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.11, 0.4, 1.11 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 16
        } )

        self:CreateWheel( Vector( -63.1481,38.2505,6 ), {
            model = "models/astonmartin/wheel_v12.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.11, 0.4, 1.11 ),
           useModelSize = false,
			radius = 17
        } )

        self:CreateWheel( Vector( -63.1481,-38.2505,6 ), {
            model = "models/astonmartin/wheel_v12.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.11, 0.4, 1.11 ),
           useModelSize = false,
			radius = 17
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


