-- oink.industries
-- lua source: lua/entities/1m.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW 1M Coupé"
ENT.GlideCategory = "BMW"
ENT.ChassisModel = "models/bmw/1m.mdl"
ENT.ExplosionGibs = { "models/bmw/1m.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/1m.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -185, 0, 47 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-89.5368,16.5038,-4.74351), scale = 2 },
        { pos = Vector(-89.5368,-16.5038,-4.74351), scale = 2 },
        { pos = Vector(-88.9757,20.5043,-4.6564), scale = 2 },
        { pos = Vector(-88.9757,-20.5043,-4.6564), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 101, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 27 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 101, 0, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 96,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 96,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector(-89.9671,22.3255,16.7355), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-89.9671,-22.3255,16.7355), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-80.6941,32.0646,20.4892), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,122), size = 30 },   
	{ type = "brake", offset = Vector(-80.6941,-32.0646,20.4892), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,122), size = 30},	
-- rear lights 
	{ type = "taillight", offset = Vector(-89.4277,25.8133,20.323), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,122), size = 35 },   
	{ type = "taillight", offset = Vector(-89.4277,-25.8133,20.323), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,122), size = 35},	
-- headlights		
	--low
        { type = "headlight", offset = Vector(92.1774,27.1638,10.9616),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(92.1774,-27.1638,10.9616),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },	
	--high
        { type = "headlight", offset = Vector(92.1774,27.1638,10.9616),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"  },
        { type = "headlight", offset = Vector(92.1774,-27.1638,10.9616),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"   },				
-- turn signals			
	--front
	{ type = "signal_left", offset = Vector(88.3754,32.8094,11.6721), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 20 },
        { type = "signal_right", offset = Vector(88.3754,-32.8094,11.6721), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 20 },
	--rear
	{ type = "signal_left", offset = Vector(-86.3971,28.3802,16.6355), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector(-86.3971,-28.3802,16.6355), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "1m" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 4, subModelId = 1 },
        { type = "headlight", bodyGroupId = 5, subModelId = 1 },
        { type = "brake", bodyGroupId = 6, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 9, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 8, subModelId = 1 },
        { type = "reverse", bodyGroupId = 7, subModelId = 1 },
    }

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

        self:CreateSeat( Vector( -7,17,-5 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 7,-17,-5 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector(69.3903,33.5301,7 ), {
            model = "models/bmw/wheel_1m.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.13, 0.5, 1.13 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(69.3903,-33.5301,7 ), {
            model = "models/bmw/wheel_1m.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.13, 0.5, 1.13 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(-53.4941,35.0787,6 ), {
            model = "models/bmw/wheel_1m.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.13, 0.5, 1.13 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector(-53.4941,-35.0787,6 ), {
            model = "models/bmw/wheel_1m.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.13, 0.5, 1.13 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 16 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


