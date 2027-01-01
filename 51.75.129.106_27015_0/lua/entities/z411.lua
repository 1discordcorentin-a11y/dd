-- oink.industries
-- lua source: lua/entities/z411.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW Z4 sDrive35is"
ENT.GlideCategory = "BMW"
ENT.ChassisModel = "models/bmw/z411.mdl"
ENT.ExplosionGibs = { "models/bmw/z411.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/z411.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -185, 0, 49 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-83.4893,21.8091,-3.70927), scale = 2 },
        { pos = Vector(-83.4893,-21.8091,-3.70927), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 89, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 89, 0, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 84,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 84,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector(-77.7552,24.9183,14.9691), dir = Vector( -1, 0, 0 ), size = 10,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-77.7552,-24.9183,14.9691), dir = Vector( -1, 0, 0 ), size = 10,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-80.2778,21.1062,15.084), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 20 },   
	{ type = "brake", offset = Vector(-80.2778,-21.1062,15.084), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 20},	
-- rear lights 
	{ type = "taillight", offset = Vector(-73.6253,30.7104,15.4373), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 30 },   
	{ type = "taillight", offset = Vector(-73.6253,-30.7104,15.4373), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 30},	
-- headlights		
	--low
        { type = "headlight", offset = Vector(72.3057,28.4302,10.6082),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(72.3057,-28.4302,10.6082),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },	
        { type = "headlight", offset = Vector(75.8907,23.3761,9.95952),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(75.8907,-23.3761,9.95952),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },
	--high
        { type = "headlight", offset = Vector(72.3057,28.4302,10.6082),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(72.3057,-28.4302,10.6082),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(75.8907,23.3761,9.95952),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(75.8907,-23.3761,9.95952),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
-- turn signals			
	{ type = "signal_left", offset = Vector(-79.8978,24.672,13.4523), dir = Vector( -1, 1, 0 ), color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector(-79.8978,-24.672,13.4523), dir = Vector( -1, -1, 0 ), color = Color(255,93,0), size = 15 },		
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "z4" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1500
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


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.5 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 2600 )
        self:SetMaxRPMTorque( 3500 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 15000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3600 )
        self:SetSideTractionMultiplier( 35 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 3800 )
        self:SetSideTractionMin( 2400 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -25,16,-11 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -15,-17,-11 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector(52.3552,29.3552,8 ), {
            model = "models/bmw/wheel_z411.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.32, 0.5, 1.32 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(52.3552,-29.3552,8 ), {
            model = "models/bmw/wheel_z411.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.32, 0.5, 1.32 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(-51.1934,30.5788,8 ), {
            model = "models/bmw/wheel_z411.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.32, 0.5, 1.32 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector(-51.1934,-30.5788,8 ), {
            model = "models/bmw/wheel_z411.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.32, 0.5, 1.32 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 14 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


