-- oink.industries
-- lua source: lua/entities/lamhuracan14.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Lamborghini Huracan LP640-4'14"
ENT.GlideCategory = "Lamborghini"
ENT.ChassisModel = "models/lambo/lamhuracan14.mdl"
ENT.ExplosionGibs = { "models/lambo/lamhuracan14.mdl" }
ENT.Author = "Turn 10,MoonLight"
ENT.IconOverride = "materials/entities/lambo/lamhuracan14.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -175, 0, 50 )
    ENT.CameraAngleOffset = Angle( 7, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-104.51,36.503,12.5546), angle = Angle( 20, 0, 0 ), scale = 2 },
        { pos = Vector(-106.89,30.578,12.5915), angle = Angle( 20, 0, 0 ), scale = 2 },
        { pos = Vector(-104.51,-36.503,12.5546), angle = Angle( 20, 0, 0 ), scale = 2 },
        { pos = Vector(-106.89,-30.578,12.5915), angle = Angle( 20, 0, 0 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -45.7176, 0, 32.4575 ), angle = Angle( -90, 0, 0 ), width = 45 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -45.7176, 0, 32.4575 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 114,37,5 ),color = Color(255,255,255), },
        { offset = Vector( 114,-37,5 ),color = Color(255,255,255), },
        { offset = Vector( 114,31,5 ),color = Color(255,255,255), },
        { offset = Vector( 114,-31,5 ),color = Color(255,255,255), },
    }

    ENT.LightSprites = {	
-- reverse lights
    { type = "reverse", offset = Vector( -102.145,27.7831,35.7589 ),color = Color(255,255,255), dir = Vector( -1, 0, 0 ), size = 10 },
    { type = "reverse", offset = Vector( -102.145,-27.7831,35.7589 ),color = Color(255,255,255), dir = Vector( -1, 0, 0 ), size = 10 },		
-- brake lights 
	{ type = "brake", offset = Vector(-97.8982,34.73,33.4016), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "brake", offset = Vector(-98.0855,35.3255,34.4484), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "brake", offset = Vector(-96.2172,36.3547,31.3208), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "brake", offset = Vector(-98.3343,33.8316,33.5247), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "brake", offset = Vector(-99.329,31.9108,33.7722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "brake", offset = Vector(-100.518,29.5434,34.0486), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "brake", offset = Vector(-101.648,27.0756,34.287), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "brake", offset = Vector(-102.697,24.5271,34.4872), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "brake", offset = Vector(-103.691,21.7784,34.6687), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "brake", offset = Vector(-97.8982,-34.73,33.4016), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "brake", offset = Vector(-98.0855,-35.3255,34.4484), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "brake", offset = Vector(-96.2172,-36.3547,31.3208), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "brake", offset = Vector(-98.3343,-33.8316,33.5247), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "brake", offset = Vector(-99.329,-31.9108,33.7722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "brake", offset = Vector(-100.518,-29.5434,34.0486), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "brake", offset = Vector(-101.648,-27.0756,34.287), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "brake", offset = Vector(-102.697,-24.5271,34.4872), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "brake", offset = Vector(-103.691,-21.7784,34.6687), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
-- rear lights 
	{ type = "taillight", offset = Vector(-97.8982,34.73,33.4016), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "taillight", offset = Vector(-98.0855,35.3255,34.4484), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "taillight", offset = Vector(-96.2172,36.3547,31.3208), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "taillight", offset = Vector(-98.3343,33.8316,33.5247), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "taillight", offset = Vector(-99.329,31.9108,33.7722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "taillight", offset = Vector(-100.518,29.5434,34.0486), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "taillight", offset = Vector(-101.648,27.0756,34.287), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "taillight", offset = Vector(-102.697,24.5271,34.4872), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "taillight", offset = Vector(-103.691,21.7784,34.6687), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "taillight", offset = Vector(-97.8982,-34.73,33.4016), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "taillight", offset = Vector(-98.0855,-35.3255,34.4484), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "taillight", offset = Vector(-96.2172,-36.3547,31.3208), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "taillight", offset = Vector(-98.3343,-33.8316,33.5247), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "taillight", offset = Vector(-99.329,-31.9108,33.7722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "taillight", offset = Vector(-100.518,-29.5434,34.0486), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "taillight", offset = Vector(-101.648,-27.0756,34.287), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "taillight", offset = Vector(-102.697,-24.5271,34.4872), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
	{ type = "taillight", offset = Vector(-103.691,-21.7784,34.6687), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 8},
-- headlights		
	--low
    { type = "headlight", offset = Vector(88.2417,34.5611,23.1884),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15 },
    { type = "headlight", offset = Vector(88.2417,-34.5611,23.1884),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15  },	
    { type = "headlight", offset = Vector(94.1295,28.2691,21.2566),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15 },
    { type = "headlight", offset = Vector(94.1295,-28.2691,21.2566),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15  },	
	--high
    { type = "headlight", offset = Vector(88.2417,34.5611,23.1884),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"    },
    { type = "headlight", offset = Vector(88.2417,-34.5611,23.1884),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"     },	
    { type = "headlight", offset = Vector(94.1295,28.2691,21.2566),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high" },
    { type = "headlight", offset = Vector(94.1295,-28.2691,21.2566),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"  },		
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "lamaventador12" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 0 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1500
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )
	
    function ENT:GetGears()
        return {
		
            [-1] = 1.4,
            [0] = 0,
            [1] = 2.5,
            [2] = 1.8,
            [3] = 1.4,
            [4] = 0.8,
            [5] = 0.6,
            [6] = 0.3,
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 10000 )
        self:SetMaxRPMTorque( 14800 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 15500 ) 

        self:SetMaxSteerAngle( 25 )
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

        self:CreateSeat( Vector( -11,18.6,2 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )  
        self:CreateSeat( Vector( 5,-18.6,2 ), Angle( 0, -90, 20 ), Vector( 20.0,80,50 ), true )    

        self:CreateWheel( Vector(59.9839,39.4761,16), {
            model = "models/lambo/wheel_lamhuracan14.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 17
        } )

        self:CreateWheel( Vector(59.9839,-39.4761,16), {
            model = "models/lambo/wheel_lamhuracan14.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 17
        } )

        self:CreateWheel( Vector(-72.978,39.4761,17), {
            model = "models/lambo/wheel_lamhuracan14.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            radius = 18.5
        } )

        self:CreateWheel( Vector(-72.978,-39.4761,17), {
            model = "models/lambo/wheel_lamhuracan14.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            radius = 18.5
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


