-- oink.industries
-- lua source: lua/entities/m336.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW M3 e36"
ENT.GlideCategory = "BMW"
ENT.ChassisModel = "models/bmw/m336.mdl"
ENT.ExplosionGibs = { "models/bmw/m336.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/m336.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -190, 0, 50 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-98.2947,26.8376,-4.58081), scale = 2 },
        { pos = Vector(-98.2947,22.672,-4.58081), scale = 2 },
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
        { type = "reverse", offset = Vector(-95.6736,22.5312,18.9217), dir = Vector( -1, 0, 0 ), size = 10,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-95.6736,-22.5312,18.9217), dir = Vector( -1, 0, 0 ), size = 10,color = Color(255,255,255,255) },		
-- brake lights 
	{ type = "brake", offset = Vector(-93.9052,27.2762,14.0265), dir = Vector( -1, 0, 0 ),color = Color(255,0,0), size = 15 },   
	{ type = "brake", offset = Vector(-93.9052,-27.2762,14.0265), dir = Vector( -1, 0, 0 ),color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-95.4296,20.893,14.0757), dir = Vector( -1, 0, 0 ),color = Color(255,0,0), size = 15 },   
	{ type = "brake", offset = Vector(-95.4296,-20.893,14.0757), dir = Vector( -1, 0, 0 ),color = Color(255,0,0), size = 15},	
-- rear lights 
	{ type = "taillight", offset = Vector(-93.6922,28.0017,16.4091), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 15 },   
	{ type = "taillight", offset = Vector(-93.6922,-28.0017,16.4091), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 15},
	{ type = "taillight", offset = Vector(-95.2083,21.6138,16.4315), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 15 },   
	{ type = "taillight", offset = Vector(-95.2083,-21.6138,16.4315), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 15},	
-- headlights		
	--low
        { type = "headlight", offset = Vector(91.8833,26.2232,8.80687), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(91.8833,-26.2232,8.80687), dir = Vector( 1, 0, 0 ), size = 35  },
        { type = "headlight", offset = Vector(93.6966,18.8362,8.81711), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(93.6966,-18.8362,8.81711), dir = Vector( 1, 0, 0 ), size = 35  },	
	--high
        { type = "headlight", offset = Vector(91.8833,26.2232,8.80687), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector(91.8833,-26.2232,8.80687), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },
        { type = "headlight", offset = Vector(93.6966,18.8362,8.81711), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector(93.6966,-18.8362,8.81711), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },				
-- turn signals			
	{ type = "signal_left", offset = Vector(-93.4922,30.2462,18.8837), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector(-93.4922,-30.2462,18.8837), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_left", offset = Vector(88.8788,32.1086,8.70088), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector(88.8788,-32.1086,8.70088), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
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

        self:CreateSeat( Vector( -10,15,-7 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 6,-15,-7 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector(67.4866,31.1741,4 ), {
            model = "models/bmw/wheel_m336.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(67.4866,-31.1741,4 ), {
            model = "models/bmw/wheel_m336.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(-57.9263,32.2148,4 ), {
            model = "models/bmw/wheel_m336.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector(-57.9263,-32.2148,4 ), {
            model = "models/bmw/wheel_m336.mdl",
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


