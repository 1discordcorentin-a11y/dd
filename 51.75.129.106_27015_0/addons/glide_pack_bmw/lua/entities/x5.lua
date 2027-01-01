-- oink.industries
-- lua source: addons/glide_pack_bmw/lua/entities/x5.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW X5"
ENT.GlideCategory = "BMW"
ENT.ChassisModel = "models/bmw/x5.mdl"
ENT.ExplosionGibs = { "models/bmw/x5.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/x5.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -200, 0, 48 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-103.85,21.6156,-4.40828), scale = 2 },
        { pos = Vector(-104.396,17.2361,-4.40828), scale = 2 },
        { pos = Vector(-103.85,-21.6156,-4.40828), scale = 2 },
        { pos = Vector(-104.396,-17.2361,-4.40828), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 88, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 23 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 88, 0, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 114,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 114,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector(-96.6768,34.9579,27.2493), dir = Vector( -1, 0, 0 ), size = 10,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-96.6768,-34.9579,27.2493), dir = Vector( -1, 0, 0 ), size = 10,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-102.214,24.7929,24.503), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 35},   
	{ type = "brake", offset = Vector(-102.214,-24.7929,24.503), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 35},	
-- rear lights 
	{ type = "taillight", offset = Vector(-96.138,35.0083,25.1761), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 35},   
	{ type = "taillight", offset = Vector(-96.138,-35.0083,25.1761), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 35},	
-- headlights		
-- headlights		
	--low
        { type = "headlight", offset = Vector(90.2077,31.8968,17.5724),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(90.2077,-31.8968,17.5724),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 35  },
        { type = "headlight", offset = Vector(94.6468,25.2873,17.2835),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(94.6468,-25.2873,17.2835),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 35  },	
	--high
        { type = "headlight", offset = Vector(90.2077,31.8968,17.5724),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector(90.2077,-31.8968,17.5724),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },
        { type = "headlight", offset = Vector(94.6468,25.2873,17.2835),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector(94.6468,-25.2873,17.2835),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },					
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "ttrs" )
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
        self:SetBrakePower( 8000 )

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

        self:CreateSeat( Vector( -8,17,1 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 3,-17,1 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true ) 
        self:CreateSeat( Vector( -38,17,1 ), Angle( 0, -90, 18 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -33,-17,1 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )      

        self:CreateWheel( Vector(68.6141,35.4601,8 ), {
            model = "models/bmw/wheel_x5.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.07, 0.5, 1.07 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(68.6141,-35.4601,8 ), {
            model = "models/bmw/wheel_x5.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.07, 0.5, 1.07 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(-62.8437,36.6274,7 ), {
            model = "models/bmw/wheel_x5.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.07, 0.5, 1.07 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector(-62.8437,-36.6274,7 ), {
            model = "models/bmw/wheel_x5.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.07, 0.5, 1.07 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 17 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


