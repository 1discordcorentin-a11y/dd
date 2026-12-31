-- oink.industries
-- lua source: lua/entities/tts.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Audi TT S-Line"
ENT.GlideCategory = "Audi"
ENT.ChassisModel = "models/audi/tts.mdl"
ENT.ExplosionGibs = { "models/audi/tts.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/tts.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 50 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -90.187,27.6129,-5.05108 ), scale = 2 },
        { pos = Vector( -90.187,-27.6129,-5.05108 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 101, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 101, 0, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 85.5,29.2,20),color = Color(208,249,255) },
        { offset = Vector( 85.5,-29.2,20),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -89.4301,24.2428,19.0697 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "reverse", offset = Vector( -89.4301,-24.2428,19.0697 ), dir = Vector( -1, 0, 0 ), size = 15 },
--brake
	{ type = "brake", offset = Vector( -81.9981,28.047,21.4669 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "brake", offset = Vector( -81.9981,-28.047,21.4669 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
	{ type = "brake", offset = Vector( -77.4579,33.245,20.5663 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "brake", offset = Vector( -77.4579,-33.245,20.5663 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
-- rear lights 
	{ type = "taillight", offset = Vector( -81.9981,28.047,21.4669 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "taillight", offset = Vector( -81.9981,-28.047,21.4669 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
	{ type = "taillight", offset = Vector( -77.4579,33.245,20.5663 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "taillight", offset = Vector( -77.4579,-33.245,20.5663 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
-- headlights		
	--low
        { type = "headlight", offset = Vector(82.7495,27.2365,14.5186),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(82.7495,-27.2365,14.5186),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },	
	--high
        { type = "headlight", offset = Vector(82.7495,27.2365,14.5186),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"  },
        { type = "headlight", offset = Vector(82.7495,-27.2365,14.5186),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"   },				
-- turn signals			
	{ type = "signal_left", offset = Vector( -83.736,32.2588,18.6029 ), dir = Vector( -1, 0, 0 ),color = Color(255,0,0), size = 15 },
        { type = "signal_right", offset = Vector( -83.736,-32.2588,18.6029 ), dir = Vector( -1, 0, 0 ),color = Color(255,0,0), size = 15 },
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
    ENT.ChassisMass = 1300
    ENT.IsHeavyVehicle = false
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
        self:SetPowerDistribution( 0 )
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

		self:CreateSeat( Vector( -15,17,-7), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( 6,-17,-7), Angle( 0, -90, 16 ), Vector( 40, 80, 0 ), true )     

        self:CreateWheel( Vector( 55.4259,36.383,8 ), {
            model = "models/audi/wheel_q7.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.15, 0.5, 1.15 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 55.4259,-36.383,8 ), {
            model = "models/audi/wheel_q7.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.15, 0.5, 1.15 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -59.6312,36.5645,8 ), {
            model = "models/audi/wheel_q7.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.15, 0.5, 1.15 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector( -59.6312,-36.5645,8 ), {
            model = "models/audi/wheel_q7.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.15, 0.5, 1.15 ),
           useModelSize = false,
        } )  
        self:ChangeWheelRadius( 16 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


