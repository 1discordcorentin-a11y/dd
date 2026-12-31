-- oink.industries
-- lua source: lua/entities/m392.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW M3 e92"
ENT.GlideCategory = "BMW"
ENT.ChassisModel = "models/bmw/m392.mdl"
ENT.ExplosionGibs = { "models/bmw/m392.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/m392.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -190, 0, 48 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-99.4192,14.4194,-2.61466), scale = 2 },
        { pos = Vector(-99.4192,-14.4194,-2.61466), scale = 2 },
        { pos = Vector(-97.9506,10.7732,-2.081), scale = 2 },
        { pos = Vector(-97.9506,-10.7732,-2.081), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 88, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 23 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 88, 0, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 84,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 84,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector(-93.0888,26.8649,21.0574), dir = Vector( -1, 0, 0 ), size = 10,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-93.0888,-26.8649,21.0574), dir = Vector( -1, 0, 0 ), size = 10,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-94.8719,20.5516,22.9419), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 33 },   
	{ type = "brake", offset = Vector(-94.8719,-20.5516,22.9419), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 33},
	{ type = "brake", offset = Vector(-96.0851,18.9272,19.4484), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 33 },   
	{ type = "brake", offset = Vector(-96.0851,-18.9272,19.4484), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 33},		
-- rear lights 
	{ type = "taillight", offset = Vector(-92.3114,27.9436,23.0463), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 35 },   
	{ type = "taillight", offset = Vector(-92.3114,-27.9436,23.0463), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 35},
	{ type = "taillight", offset = Vector(-90.368,30.6209,19.2278), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 35 },   
	{ type = "taillight", offset = Vector(-90.368,-30.6209,19.2278), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 35},	
-- headlights		
	--high
        { type = "headlight", offset = Vector(87.7362,28.3215,12.4053),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"  },
        { type = "headlight", offset = Vector(87.7362,-28.3215,12.4053),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"   },	
        { type = "headlight", offset = Vector(90.5584,22.6575,11.9655),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"  },
        { type = "headlight", offset = Vector(90.5584,-22.6575,11.9655),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"   },
        { type = "headlight", offset = Vector(87.7362,28.3215,12.4053),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"  },
        { type = "headlight", offset = Vector(87.7362,-28.3215,12.4053),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"   },	
        { type = "headlight", offset = Vector(90.5584,22.6575,11.9655),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"  },
        { type = "headlight", offset = Vector(90.5584,-22.6575,11.9655),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"   },					
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "m392" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

	    ENT.LightBodygroups = {
        { type = "brake", bodyGroupId = 8, subModelId = 1 },
        { type = "headlight", bodyGroupId = 7, subModelId = 1 },
        { type = "headlight", bodyGroupId = 6, subModelId = 1 },
        { type = "reverse", bodyGroupId = 9, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 10, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 11, subModelId = 1 },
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

        self:CreateSeat( Vector( -8,16,-5 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 3,-17,-5 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector(66.0397,31.0695,9 ), {
            model = "models/bmw/wheel_m392.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.21, 0.5, 1.21 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(66.0397,-31.0695,9 ), {
            model = "models/bmw/wheel_m392.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.21, 0.5, 1.21 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(-55.6264,32.9233,8 ), {
            model = "models/bmw/wheel_m392.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.21, 0.5, 1.21 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector(-55.6264,-32.9233,8 ), {
            model = "models/bmw/wheel_m392.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.21, 0.5, 1.21 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 15 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


