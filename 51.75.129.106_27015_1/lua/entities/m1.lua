-- oink.industries
-- lua source: lua/entities/m1.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW M1"
ENT.GlideCategory = "BMW"
ENT.ChassisModel = "models/bmw/m1.mdl"
ENT.ExplosionGibs = { "models/bmw/m1.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/m1.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 47 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-98.8211,32.8084,0.191849), scale = 2 },
        { pos = Vector(-98.8211,29.2583,-0.159471), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 73, 0, 17 ), angle = Angle( -20, 0, 0 ), width = 23 },
        { offset = Vector( 78, 0, 17 ), angle = Angle( -20, 0, 0 ), width = 23 },
        { offset = Vector( 83, 0, 17 ), angle = Angle( -20, 0, 0 ), width = 23 },
        { offset = Vector( 106, 0, 2 ), angle = Angle( -20, 0, 0 ), width = 10 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 73, 0, 17 ), angle = Angle( -20, 0, 0 ), width = 23 },
        { offset = Vector( 78, 0, 17 ), angle = Angle( -20, 0, 0 ), width = 23 },
        { offset = Vector( 83, 0, 17 ), angle = Angle( -20, 0, 0 ), width = 23 },
        { offset = Vector( 106, 0, 2 ), angle = Angle( -20, 0, 0 ), width = 10 }, 
    }

    ENT.Headlights = {
        { offset = Vector( 96,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 96,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector(-96.1069,20.0408,15.5415), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-96.1069,-20.0408,15.5415), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-94.4574,31.1437,18.5407), dir = Vector( -1, 0, 0 ),color = Color(255,0,0,155), size = 20 },   
	{ type = "brake", offset = Vector(-94.4574,-31.1437,18.5407), dir = Vector( -1, 0, 0 ),color = Color(255,0,0,155), size = 20},	
-- rear lights 
	{ type = "taillight", offset = Vector(-95.1441,29.4686,15.5616), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 20 },   
	{ type = "taillight", offset = Vector(-95.1441,-29.4686,15.5616), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 20},	
-- headlights		
	--low
        { type = "headlight", offset = Vector(98.9079,27.1418,12.4918), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(98.9079,-27.1418,12.4918), dir = Vector( 1, 0, 0 ), size = 35  },	
	--high
        { type = "headlight", offset = Vector(98.9079,27.1418,12.4918), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector(98.9079,-27.1418,12.4918), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },				
-- turn signals			
	--rear
	{ type = "signal_left", offset = Vector(-93.3364,36.1395,16.7045), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector(-93.3364,-36.1395,16.7045), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "m1" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 2, subModelId = 1 },
        { type = "headlight", bodyGroupId = 3, subModelId = 1 },
        { type = "brake", bodyGroupId = 4, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 7, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 6, subModelId = 1 },
        { type = "reverse", bodyGroupId = 5, subModelId = 1 },
    }

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1800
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
        self:SetPowerDistribution( -0.6 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 2600 )
        self:SetMaxRPMTorque( 3400 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 14000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3500 )
        self:SetSideTractionMultiplier( 35 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 3800 )
        self:SetSideTractionMin( 2400 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false )

        self:CreateSeat( Vector( -4,17,-9 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 6,-17,-9 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector(59.2459,36.4009,8 ), {
            model = "models/bmw/wheel_m1.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(59.2459,-36.4009,8 ), {
            model = "models/bmw/wheel_m1.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(-61.9529,36.6458,8 ), {
            model = "models/bmw/wheel_m1.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector(-61.9529,-36.6458,8 ), {
            model = "models/bmw/wheel_m1.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 15 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


