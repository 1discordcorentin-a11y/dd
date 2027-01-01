-- oink.industries
-- lua source: lua/entities/v600.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Aston Martin v8 Vantage V600"
ENT.GlideCategory = "Aston Martin"
ENT.ChassisModel = "models/astonmartin/v600.mdl"
ENT.ExplosionGibs = { "models/astonmartin/v600.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/v600.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -205, 0, 45 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -107.172,25.7079,0.6998 ), scale = 2 },
        { pos = Vector( -107.172,-25.7079,0.6998 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 116,25,8 ) },
        { offset = Vector( 116,-25,8 ) },
    }

    ENT.LightSprites = {
--brake
	{ type = "brake", offset = Vector( -103.28,22.2155,20.1455 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 35 },
        { type = "brake", offset = Vector( -103.28,-22.2155,20.1455 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 35 },
-- rear lights 
	{ type = "taillight", offset = Vector( -103.28,22.2155,20.1455 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 35 },
        { type = "taillight", offset = Vector( -103.28,-22.2155,20.1455 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 35 },
-- headlights		
	--low
        { type = "headlight", offset = Vector(96.6424,26.7146,10.5355), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(96.6424,-26.7146,10.5355), dir = Vector( 1, 0, 0 ), size = 35  },
        { type = "headlight", offset = Vector(96.6424,26.7146,10.5355), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(96.6424,-26.7146,10.5355), dir = Vector( 1, 0, 0 ), size = 35  },		
	--high
        { type = "headlight", offset = Vector(96.6424,26.7146,10.5355), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector(96.6424,-26.7146,10.5355), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },
        { type = "headlight", offset = Vector(94.3417,32.8573,10.5789), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector(94.3417,-32.8573,10.5789), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },	
        { type = "headlight", offset = Vector(94.3417,32.8573,10.5789), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector(94.3417,-32.8573,10.5789), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },					
-- turn signals			
	--front
	{ type = "signal_left", offset = Vector( -100.28,30.2155,19.1455 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0) , size = 35 },
        { type = "signal_right", offset = Vector( -100.28,-30.2155,19.1455 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0) , size = 35 },
	{ type = "signal_left", offset = Vector( -100.28,30.2155,19.1455 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0) , size = 35 },
        { type = "signal_right", offset = Vector( -100.28,-30.2155,19.1455 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0) , size = 35 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "v12" )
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
		
        self:SetSuspensionLength( 5 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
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

		self:CreateSeat( Vector( -19,-20,-7), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -4,20,-7), Angle( 0, -90, 12 ), Vector( 40, -80, 0 ), true )      

        self:CreateWheel( Vector( 58.287,34.6687,-2 ), {
            model = "models/astonmartin/wheel_v600.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.5, 1.1 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 16.5
        } )

        self:CreateWheel( Vector( 58.287,-34.6687,-2 ), {
            model = "models/astonmartin/wheel_v600.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.1, 0.5, 1.1 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 16.5
        } )

        self:CreateWheel( Vector( -58.2944,36.6687,-2 ), {
            model = "models/astonmartin/wheel_v600.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.5, 1.1 ),
           useModelSize = false,
			radius = 16.5
        } )

        self:CreateWheel( Vector( -58.2944,-36.6687,-2 ), {
            model = "models/astonmartin/wheel_v600.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.1, 0.5, 1.1 ),
           useModelSize = false,
			radius = 16.5
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


