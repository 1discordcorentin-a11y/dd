-- oink.industries
-- lua source: lua/entities/3cls.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW 3.0 CSL"
ENT.GlideCategory = "BMW"
ENT.ChassisModel = "models/bmw/3cls.mdl"
ENT.ExplosionGibs = { "models/bmw/3cls.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/3cls.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -185, 0, 47 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-95.4015,24.4228,-2.6937), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 91, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 15 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 91, 0, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 96,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 96,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {	
-- brake lights 
	{ type = "brake", offset = Vector(-93.589,15.2647,8.78745), dir = Vector( -1, 0, 0 ),color = Color(255,0,0,155), size = 20 },   
	{ type = "brake", offset = Vector(-93.589,-15.2647,8.78745), dir = Vector( -1, 0, 0 ),color = Color(255,0,0,155), size = 20},	
-- rear lights 
	{ type = "taillight", offset = Vector(-93.7189,21.0214,8.59735), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 20 },   
	{ type = "taillight", offset = Vector(-93.7189,-21.0214,8.59735), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 20},	
-- headlights		
	--low
        { type = "headlight", offset = Vector(90.5928,18.9561,8.59484), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(90.5928,-18.9561,8.59484), dir = Vector( 1, 0, 0 ), size = 35  },
        { type = "headlight", offset = Vector(88.1708,26.5141,8.56851), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(88.1708,-26.5141,8.56851), dir = Vector( 1, 0, 0 ), size = 35  },	
	--high
        { type = "headlight", offset = Vector(90.5928,18.9561,8.59484), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector(90.5928,-18.9561,8.59484), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },
        { type = "headlight", offset = Vector(88.1708,26.5141,8.56851), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector(88.1708,-26.5141,8.56851), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },
-- turn signals			
	--rear
	{ type = "signal_left", offset = Vector(-92.7205,27.9612,8.7531), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector(-92.7205,-27.9612,8.7531), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },				
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "3cls" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1400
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

        self:CreateSeat( Vector( -18,15,-9 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -26,-15,-9 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )       

        self:CreateWheel( Vector(56.4667,28.5038,7 ), {
            model = "models/bmw/wheel_3cls.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.31, 0.5, 1.31 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(56.4667,-28.5038,7 ), {
            model = "models/bmw/wheel_3cls.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.31, 0.5, 1.31 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(-55.3971,28.5038,7 ), {
            model = "models/bmw/wheel_3cls.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.31, 0.5, 1.31 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector(-55.3971,-28.5038,7 ), {
            model = "models/bmw/wheel_3cls.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.31, 0.5, 1.31 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 14 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


