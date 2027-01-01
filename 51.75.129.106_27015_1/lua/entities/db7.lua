-- oink.industries
-- lua source: lua/entities/db7.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Aston Martin DB7 Zagato"
ENT.GlideCategory = "Aston Martin"
ENT.ChassisModel = "models/astonmartin/db7.mdl"
ENT.ExplosionGibs = { "models/astonmartin/db7.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/db7.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -205, 0, 45 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -107.172,28.7079,0.6998 ), scale = 2 },
        { pos = Vector( -107.172,-28.7079,0.6998 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 116,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 116,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
--brake
	{ type = "brake", offset = Vector( -105.28,30.2155,18.1455 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 35 },
        { type = "brake", offset = Vector( -105.28,-30.2155,18.1455 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 35 },
--reverse
        { type = "reverse", offset = Vector( -105.28,-2,-1.1455 ),color = Color(255,255,255), dir = Vector( -1, 0, 0 ), size = 25 },
-- rear lights 
	{ type = "taillight", offset = Vector( -105.28,30.2155,18.1455 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 35 },
        { type = "taillight", offset = Vector( -105.28,-30.2155,18.1455 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 35 },
-- headlights		
	--low
        { type = "headlight", offset = Vector(96.6424,26.7146,14.5355),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(96.6424,-26.7146,14.5355),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 35  },
        { type = "headlight", offset = Vector(96.6424,26.7146,14.5355),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(96.6424,-26.7146,14.5355),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 35  },		
	--high
        { type = "headlight", offset = Vector(96.6424,26.7146,14.5355),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector(96.6424,-26.7146,14.5355),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },
        { type = "headlight", offset = Vector(94.3417,32.8573,14.5789),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector(94.3417,-32.8573,14.5789),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },	
        { type = "headlight", offset = Vector(94.3417,32.8573,14.5789),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector(94.3417,-32.8573,14.5789),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },					
-- turn signals			
	--front
	{ type = "signal_left", offset = Vector( -105.28,30.2155,18.1455 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0) , size = 15 },
        { type = "signal_right", offset = Vector( -105.28,-30.2155,18.1455 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0) , size = 15 },
	{ type = "signal_left", offset = Vector( -105.28,30.2155,18.1455 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0) , size = 15 },
        { type = "signal_right", offset = Vector( -105.28,-30.2155,18.1455 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0) , size = 15 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "db7" )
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

		self:CreateSeat( Vector( -19,20,-7), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -4,-20,-7), Angle( 0, -90, 12 ), Vector( 40, -80, 0 ), true )      

        self:CreateWheel( Vector( 62.287,37.6687,-3 ), {
            model = "models/astonmartin/wheel_db7.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( 62.287,-37.6687,-3 ), {
            model = "models/astonmartin/wheel_db7.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( -63.2944,38.6687,-3 ), {
            model = "models/astonmartin/wheel_db7.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
           useModelSize = false,
			radius = 17
        } )

        self:CreateWheel( Vector( -63.2944,-38.6687,-3 ), {
            model = "models/astonmartin/wheel_db7.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
           useModelSize = false,
			radius = 17
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


