-- oink.industries
-- lua source: lua/entities/m6.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW M6 e63"
ENT.GlideCategory = "BMW"
ENT.ChassisModel = "models/bmw/m6.mdl"
ENT.ExplosionGibs = { "models/bmw/m6.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/m6.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 50 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-103.222,21.6934,-1.67475), scale = 2 },
        { pos = Vector(-103.222,-21.6934,-1.67475), scale = 2 },
        { pos = Vector(-101.787,25.634,-2.03215), scale = 2 },
        { pos = Vector(-101.787,-25.634,-2.03215), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 101, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 101, 0, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 94,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 94,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector(-102.729,23.145,11.5045), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-102.729,-23.145,11.5045), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-101.163,26.9052,11.6128), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
	{ type = "brake", offset = Vector(-101.163,-26.9052,11.6128), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-93.7303,29.4075,19.7564), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 35},   
	{ type = "brake", offset = Vector(-93.7303,-29.4075,19.7564), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 35},
	{ type = "brake", offset = Vector(-101.163,26.9052,11.6128), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
	{ type = "brake", offset = Vector(-101.163,-26.9052,11.6128), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-93.7303,29.4075,19.7564), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 35},   
	{ type = "brake", offset = Vector(-93.7303,-29.4075,19.7564), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 35},	
-- rear lights 
	{ type = "taillight", offset = Vector(-93.7303,29.4075,19.7564), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },   
	{ type = "taillight", offset = Vector(-93.7303,-29.4075,19.7564), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "taillight", offset = Vector(-93.7303,29.4075,19.7564), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },   
	{ type = "taillight", offset = Vector(-93.7303,-29.4075,19.7564), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},	
-- headlights		
	--low
        { type = "headlight", offset = Vector(95.6268,25.9979,11.0023),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25 },
        { type = "headlight", offset = Vector(95.6268,-25.9979,11.0023),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25  },	
        { type = "headlight", offset = Vector(95.6268,25.9979,11.0023),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25 },
        { type = "headlight", offset = Vector(95.6268,-25.9979,11.0023),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25  },
        { type = "headlight", offset = Vector(92.7519,30.5871,10.5443),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25 },
        { type = "headlight", offset = Vector(92.7519,-30.5871,10.5443),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25  },	
        { type = "headlight", offset = Vector(92.7519,30.5871,10.5443),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25 },
        { type = "headlight", offset = Vector(92.7519,-30.5871,10.5443),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25  },
	--high
        { type = "headlight", offset = Vector(95.6268,25.9979,11.0023),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 35, beamType = "high"   },
        { type = "headlight", offset = Vector(95.6268,-25.9979,11.0023),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 35, beamType = "high"   },	
        { type = "headlight", offset = Vector(95.6268,25.9979,11.0023),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 35, beamType = "high"   },
        { type = "headlight", offset = Vector(95.6268,-25.9979,11.0023),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 35, beamType = "high"   },
        { type = "headlight", offset = Vector(92.7519,30.5871,10.5443),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 35, beamType = "high"   },
        { type = "headlight", offset = Vector(92.7519,-30.5871,10.5443),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 35, beamType = "high"   },	
        { type = "headlight", offset = Vector(92.7519,30.5871,10.5443),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 35, beamType = "high"   },
        { type = "headlight", offset = Vector(92.7519,-30.5871,10.5443),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 35, beamType = "high"   },			
-- turn signals			
	{ type = "signal_left", offset = Vector(-98.6317,31.0596,11.3725), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector(-98.6317,-31.0596,11.3725), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "m6" )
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

        self:CreateSeat( Vector( -18,16,-6 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -1,-17,-6 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector(66.245,30.9743,9 ), {
            model = "models/bmw/wheel_m6.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.16, 0.5, 1.16 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(66.245,-30.9743,9 ), {
            model = "models/bmw/wheel_m6.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.16, 0.5, 1.16 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(-57.2318,33.3363,8 ), {
            model = "models/bmw/wheel_m6.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.16, 0.5, 1.16 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector(-57.2318,-33.3363,8 ), {
            model = "models/bmw/wheel_m6.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.16, 0.5, 1.16 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 16 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


