-- oink.industries
-- lua source: lua/entities/m590.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW M5 e60"
ENT.GlideCategory = "BMW"
ENT.ChassisModel = "models/bmw/m590.mdl"
ENT.ExplosionGibs = { "models/bmw/m590.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/m590.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -190, 0, 48 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-100.614,23.4228,-4.16255), scale = 2 },
        { pos = Vector(-100.614,-23.4228,-4.16255), scale = 2 },
        { pos = Vector(-100.614,19.5592,-4.25568), scale = 2 },
        { pos = Vector(-100.614,-19.5592,-4.25568), scale = 2 },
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
        { type = "reverse", offset = Vector(-95.8915,22.8528,16.8364), dir = Vector( -1, 0, 0 ), size = 5,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-95.8915,-22.8528,16.8364), dir = Vector( -1, 0, 0 ), size = 5,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-91.5768,29.7197,20.0099), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,155), size = 10 },   
	{ type = "brake", offset = Vector(-91.5768,-29.7197,20.0099), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,155), size = 10},
	{ type = "brake", offset = Vector(-91.7751,26.9716,19.8214), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,155), size = 10 },   
	{ type = "brake", offset = Vector(-91.7751,-26.9716,19.8214), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,155), size = 10},		
-- rear lights 
	{ type = "taillight", offset = Vector(-95.8915,23.3701,19.3697), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 30 },   
	{ type = "taillight", offset = Vector(-95.8915,-23.3701,19.3697), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 30},	
-- headlights		
        { type = "headlight", offset = Vector(91.181,28.3215,12.0066),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(95.9204,23.3661,12.0174),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"   },	
        { type = "headlight", offset = Vector(91.181,-28.7985,12.0066),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(95.9204,-23.3661,12.0174),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"   },
        { type = "headlight", offset = Vector(91.181,28.3215,12.0066),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(95.9204,23.3661,12.0174),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(91.181,-28.7985,12.0066),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(95.9204,-23.3661,12.0174),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(91.181,28.3215,12.0066),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(95.9204,23.3661,12.0174),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"   },	
        { type = "headlight", offset = Vector(91.181,-28.7985,12.0066),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(95.9204,-23.3661,12.0174),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"   },
        { type = "headlight", offset = Vector(91.181,28.3215,12.0066),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(95.9204,23.3661,12.0174),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(91.181,-28.7985,12.0066),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(95.9204,-23.3661,12.0174),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
-- turn signals			
        { type = "signal_left", offset = Vector(-94.1299,29.0036,24.0252), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 5 },
        { type = "signal_left", offset = Vector(-94.8156,28.1339,23.8907), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 5 },
        { type = "signal_left", offset = Vector(-95.1717,27.2831,23.7138), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 5 },
        { type = "signal_left", offset = Vector(-95.7375,26.4302,23.5107), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 5 },
        { type = "signal_left", offset = Vector(-96.0208,25.6465,23.3847), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 5 },
        { type = "signal_left", offset = Vector(-96.2698,24.7885,23.175), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 5 },
        { type = "signal_left", offset = Vector(-96.5056,24.00716,22.9093), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 5 },
        { type = "signal_left", offset = Vector(86.5996,32.9366,13.8338), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 5 },
        { type = "signal_right", offset = Vector(-94.1299,-29.0036,24.0252), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 5 },
        { type = "signal_right", offset = Vector(-94.8156,-28.1339,23.8907), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 5 },
        { type = "signal_right", offset = Vector(-95.1717,-27.2831,23.7138), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 5 },
        { type = "signal_right", offset = Vector(-95.7375,-26.4302,23.5107), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 5 },
        { type = "signal_right", offset = Vector(-96.0208,-25.6465,23.3847), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 5 },
        { type = "signal_right", offset = Vector(-96.2698,-24.7885,23.175), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 5 },
        { type = "signal_right", offset = Vector(-96.5056,-24.00716,22.9093), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 5 },
        { type = "signal_right", offset = Vector(86.5996,-32.9366,13.8338), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 5 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "m590" )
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
        self:CreateSeat( Vector( -38,16,-5 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -33,-17,-5 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector(68.0665,30.6107,7), {
            model = "models/bmw/wheel_m590.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(68.0665,-30.6107,7), {
            model = "models/bmw/wheel_m590.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(-56.6444,30.6107,6 ), {
            model = "models/bmw/wheel_m590.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector(-56.6444,-30.6107,6 ), {
            model = "models/bmw/wheel_m590.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 15 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


