-- oink.industries
-- lua source: addons/glide_pack_bmw/lua/entities/m330.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW M3 e30"
ENT.GlideCategory = "BMW"
ENT.ChassisModel = "models/bmw/m330.mdl"
ENT.ExplosionGibs = { "models/bmw/m330.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/m330.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -190, 0, 50 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-92.9362,20.2227,-4.10515), scale = 2 },
        { pos = Vector(-92.9362,17.365,-4.10515), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 91, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 91, 0, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 96,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 96,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector(-90.858,14.2341,17.1903), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-90.858,-14.2341,17.1903), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
        { type = "reverse", offset = Vector(-90.858,14.2341,13.3079), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-90.858,-14.2341,13.3079), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-90.7313,18.134,17.5639), dir = Vector( -1, 0, 0 ),color = Color(255,0,0,155), size = 20 },   
	{ type = "brake", offset = Vector(-90.7313,-18.134,17.5639), dir = Vector( -1, 0, 0 ),color = Color(255,0,0,155), size = 20},
	{ type = "brake", offset = Vector(-90.7313,18.134,13.6531), dir = Vector( -1, 0, 0 ),color = Color(255,0,0,155), size = 20 },   
	{ type = "brake", offset = Vector(-90.7313,-18.134,13.6531), dir = Vector( -1, 0, 0 ),color = Color(255,0,0,155), size = 20},	
-- rear lights 
	{ type = "taillight", offset = Vector(-90.4691,22.9756,17.5683), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 20 },   
	{ type = "taillight", offset = Vector(-90.4691,-22.9756,17.5683), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 20},
	{ type = "taillight", offset = Vector(-90.4691,27.2709,17.5683), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 20 },   
	{ type = "taillight", offset = Vector(-90.46911,-27.2709,17.5683), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 20},
	{ type = "taillight", offset = Vector(-90.4691,22.9756,13.6575), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 20 },   
	{ type = "taillight", offset = Vector(-90.4691,-22.9756,13.6575), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 20},
	{ type = "taillight", offset = Vector(-90.4691,27.2709,13.6575), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 20 },   
	{ type = "taillight", offset = Vector(-90.46911,-27.2709,13.6575), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 20},	
-- headlights		
	--low
        { type = "headlight", offset = Vector(87.5852,25.8901,13.3472), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(87.5852,-25.8901,13.3472), dir = Vector( 1, 0, 0 ), size = 35  },
        { type = "headlight", offset = Vector(88.3804,18.1209,13.3734), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(88.3804,-18.1209,13.3734), dir = Vector( 1, 0, 0 ), size = 35  },	
	--high
        { type = "headlight", offset = Vector(87.5852,25.8901,13.3472), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector(87.5852,-25.8901,13.3472), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },
        { type = "headlight", offset = Vector(88.3804,18.1209,13.3734), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector(88.3804,-18.1209,13.3734), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },				
-- turn signals			
	--rear
	{ type = "signal_left", offset = Vector(-89.4357,31.8154,17.2143), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector(-89.4357,-31.8154,17.2143), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_left", offset = Vector(-89.4357,31.8154,13.6531), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector(-89.4357,-31.8154,13.6531), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "m330" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 7, subModelId = 1 },
        { type = "brake", bodyGroupId = 8, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 11, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 10, subModelId = 1 },
        { type = "reverse", bodyGroupId = 9, subModelId = 1 },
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


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.2 )
        self:SetBrakePower( 8000 )

        self:SetMinRPMTorque( 5000 )
        self:SetMaxRPMTorque( 10000 )
        self:SetMinRPM( 1500 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4000 )
        self:SetSideTractionMultiplier( 40 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 2400 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false )

        self:CreateSeat( Vector( -8,14,-5 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 6,-14,-5 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector(62.1182,30.6202,8 ), {
            model = "models/bmw/wheel_m330.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.27, 0.5, 1.27 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(62.1182,-30.6202,8 ), {
            model = "models/bmw/wheel_m330.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.27, 0.5, 1.27 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(-51.2383,31.1073,6 ), {
            model = "models/bmw/wheel_m330.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.27, 0.5, 1.27 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector(-51.2383,-31.1073,6 ), {
            model = "models/bmw/wheel_m330.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.27, 0.5, 1.27 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 15 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


