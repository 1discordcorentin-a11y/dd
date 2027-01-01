-- oink.industries
-- lua source: addons/glide_pack_bmw/lua/entities/m510.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW M5 F10"
ENT.GlideCategory = "BMW"
ENT.ChassisModel = "models/bmw/m510.mdl"
ENT.ExplosionGibs = { "models/bmw/m510.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/m510.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -200, 0, 48 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-102.165,23.5949,-2.3567), scale = 2 },
        { pos = Vector(-102.165,-23.5949,-2.3567), scale = 2 },
        { pos = Vector(-103.155,19.5478,-2.34011), scale = 2 },
        { pos = Vector(-103.155,-19.5478,-2.34011), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 88, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 23 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 88, 0, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 94,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 94,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector(-103.372,19.4815,20.6782), dir = Vector( -1, 0, 0 ), size = 5,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-103.372,-19.4815,20.6782), dir = Vector( -1, 0, 0 ), size = 5,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-103.964,19.3858,18.1741), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,155), size = 20 },   
	{ type = "brake", offset = Vector(-103.964,-19.3858,18.1741), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,155), size = 20},	
-- rear lights 
	{ type = "taillight", offset = Vector(-100.854,27.4205,19.5314), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 30 },   
	{ type = "taillight", offset = Vector(-100.854,-27.4205,19.5314), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 30},	
-- headlights		
        { type = "headlight", offset = Vector(84.5873,28.9095,12.0066),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(84.5873,-28.9095,12.0066),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(84.5873,28.9095,12.0066),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(84.5873,-28.9095,12.0066),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(87.6323,23.5265,11.8245),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(87.6323,-23.5265,11.8245),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(87.6323,23.5265,11.8245),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(87.6323,-23.5265,11.8245),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
-- turn signals			
        { type = "signal_left", offset = Vector(-103.368,18.7788,16.5105), dir = Vector( -1, 0, 0 ),color = Color(255,93,0), size = 5 },
        { type = "signal_right", offset = Vector(-103.368,-18.7788,16.5105), dir = Vector( -1, 0, 0 ),color = Color(255,93,0), size = 5 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "q7" )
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
    ENT.AirControlForce = Vector( 0, 0, 0 )
    ENT.AirMaxAngularVelocity = Vector( 0, 0, 0 )

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.2 )
        self:SetBrakePower( 8000 )

        self:SetMinRPMTorque( 12500 )
        self:SetMaxRPMTorque( 15000 )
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

        self:CreateSeat( Vector( -14,16,-5 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 3,-17,-5 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )
        self:CreateSeat( Vector( -48,16,-5 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -43,-17,-5 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector(62.6772,32.6888,7), {
            model = "models/bmw/wheel_m510.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(62.6772,-32.6888,7), {
            model = "models/bmw/wheel_m510.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(-62.5268,32.6888,6 ), {
            model = "models/bmw/wheel_m510.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector(-62.5268,-32.6888,6 ), {
            model = "models/bmw/wheel_m510.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 16 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


