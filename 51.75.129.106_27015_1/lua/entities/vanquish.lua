-- oink.industries
-- lua source: lua/entities/vanquish.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Aston Martin V12 Vanquish"
ENT.GlideCategory = "Aston Martin"
ENT.ChassisModel = "models/astonmartin/vanquish.mdl"
ENT.ExplosionGibs = { "models/astonmartin/vanquish.mdl"}
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/vanquish.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 45 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -107.3691,19.8134,-1.2684 ), scale = 2 },
        { pos = Vector( -107.3691,-19.8134,-1.2684 ), scale = 2 },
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
        { type = "reverse", offset = Vector( -101.5573,24.0687,13.9503 ), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "reverse", offset = Vector( -101.8026,-23.1729,13.9459 ), dir = Vector( -1, 0, 0 ), size = 11 },
--brake
	{ type = "brake", offset = Vector( -102.8075,26.952,18.1872 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "brake", offset = Vector( -98.5776,34.7789,16.942 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
	{ type = "brake", offset = Vector( -102.8075,-26.952,18.1872 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "brake", offset = Vector( -98.5776,-34.7789,16.942 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
-- rear lights 
	{ type = "taillight", offset = Vector( -102.8075,26.952,18.1872 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "taillight", offset = Vector( -98.5776,34.7789,16.942 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
	{ type = "taillight", offset = Vector( -102.8075,-26.952,18.1872 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "taillight", offset = Vector( -98.5776,-34.7789,16.942 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
-- headlights		
        { type = "headlight", offset = Vector(90.7619,25.6151,17.1434),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 25,beamType = "low"},
        { type = "headlight", offset = Vector(90.7619,-25.6151,17.1434),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 25,beamType = "low"},
        { type = "headlight", offset = Vector(88.7619,32.6151,17.1434),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 25,beamType = "low"},
        { type = "headlight", offset = Vector(88.7619,-32.6151,17.1434),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 25,beamType = "low"},
        { type = "headlight", offset = Vector(90.7619,25.6151,17.1434),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 35,beamType = "high"},
        { type = "headlight", offset = Vector(90.7619,-25.6151,17.1434),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 35,beamType = "high"},
        { type = "headlight", offset = Vector(88.6896,32.5594,17.1408),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 35,beamType = "high"},
        { type = "headlight", offset = Vector(88.6896,-32.5594,17.1408),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 35,beamType = "high"},					
-- turn signals			
	{ type = "signal_left", offset = Vector( 96.546,33.91,3.6134 ), dir = Vector( 1, 0, 0 ),size = 15, color = Color(255,93,0) },
	{ type = "signal_left", offset = Vector( -101.4367,30.9187,14.4451 ), dir = Vector( -1, 0, 0 ),size = 15, color = Color(255,93,0) },
	{ type = "signal_left", offset = Vector( -97.1813,35.2094,14.4599 ), dir = Vector( -1, 0, 0 ),size = 15, color = Color(255,93,0) },

	{ type = "signal_right", offset = Vector( 96.546,-33.91,3.6134 ), dir = Vector( 1, 0, 0 ),size = 15, color = Color(255,93,0) },
	{ type = "signal_right", offset = Vector( -101.4367,-30.9187,14.4451 ), dir = Vector( -1, 0, 0 ),size = 15, color = Color(255,93,0) },
	{ type = "signal_right", offset = Vector( -97.1813,-35.2094,14.4599 ), dir = Vector( -1, 0, 0 ),size = 15, color = Color(255,93,0) },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "vanquish" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1300
    ENT.IsHeavyVehicle = true
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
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

		self:CreateSeat( Vector( -22,-16,-5), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -15,16,-5), Angle( 0, -90, 0 ), Vector( 40, -80, 0 ), true )      

        self:CreateWheel( Vector( 63.717,37.6165,9 ), {
            model = "models/astonmartin/wheel_vanquish.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.09, 0.4, 1.09 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( 63.717,-37.6165,9 ), {
            model = "models/astonmartin/wheel_vanquish.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.09, 0.4, 1.09 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( -62.3471,39.0301,9 ), {
            model = "models/astonmartin/wheel_vanquish.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.09, 0.4, 1.09 ),
           useModelSize = false,
			radius = 17
        } )

        self:CreateWheel( Vector( -62.3471,-39.0301,9 ), {
            model = "models/astonmartin/wheel_vanquish.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.09, 0.4, 1.09 ),
           useModelSize = false,
			radius = 17
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


