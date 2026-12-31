-- oink.industries
-- lua source: lua/entities/lamreventon08.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Lamborghini Reventón'08"
ENT.GlideCategory = "Lamborghini"
ENT.ChassisModel = "models/lambo/lamreventon08.mdl"
ENT.ExplosionGibs = { "models/lambo/lamreventon08.mdl" }
ENT.Author = "Turn 10,MoonLight"
ENT.IconOverride = "materials/entities/lambo/lamreventon08.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -175, 0, 50 )
    ENT.CameraAngleOffset = Angle( 7, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-89.623,1.52428,7.94965), angle = Angle( 20, 0, 0 ), scale = 2 },
        { pos = Vector(-89.623,-1.52428,7.94965), angle = Angle( 20, 0, 0 ), scale = 2 },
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
        { type = "reverse", offset = Vector( -99.4641,24.0886,30.5116 ),color = Color(255,255,255), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "reverse", offset = Vector( -99.4641,-24.0886,30.5116 ),color = Color(255,255,255), dir = Vector( -1, 0, 0 ), size = 15 },
-- brake lights 
	{ type = "brake", offset = Vector(-97.8091,26.513,31.9078), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.784,26.9442,31.1995), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.7508,26.7988,30.3751), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.7238,26.2847,29.7677), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.7715,27.77,30.7414), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.7759,28.8076,30.6877), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.7785,29.7972,30.5938), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.348,31.2911,31.5076), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.3212,31.6929,30.8063), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.3035,31.5172,29.9814), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.3019,31.0035,29.373), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.2882,32.5807,30.3489), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.2618,33.5413,30.256), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.2355,34.5141,30.1737), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.9532,36.029,30.6922), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.9115,35.8403,29.3603), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.9094,36.561,29.9732), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.8748,37.4674,29.8924), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.8091,-26.513,31.9078), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.784,-26.9442,31.1995), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.7508,-26.7988,30.3751), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.7238,-26.2847,29.7677), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.7715,-27.77,30.7414), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.7759,-28.8076,30.6877), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.7785,-29.7972,30.5938), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.348,-31.2911,31.5076), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.3212,-31.6929,30.8063), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.3035,-31.5172,29.9814), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.3019,-31.0035,29.373), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.2882,-32.5807,30.3489), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.2618,-33.5413,30.256), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.2355,-34.5141,30.1737), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.9532,-36.029,30.6922), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.9115,-35.8403,29.3603), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.9094,-36.561,29.9732), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.8748,-37.4674,29.8924), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
-- rear lights 
	{ type = "taillight", offset = Vector(-97.8091,26.513,31.9078), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.784,26.9442,31.1995), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.7508,26.7988,30.3751), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.7238,26.2847,29.7677), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.7715,27.77,30.7414), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.7759,28.8076,30.6877), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.7785,29.7972,30.5938), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.348,31.2911,31.5076), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.3212,31.6929,30.8063), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.3035,31.5172,29.9814), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.3019,31.0035,29.373), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.2882,32.5807,30.3489), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.2618,33.5413,30.256), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.2355,34.5141,30.1737), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.9532,36.029,30.6922), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.9115,35.8403,29.3603), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.9094,36.561,29.9732), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.8748,37.4674,29.8924), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.8091,-26.513,31.9078), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.784,-26.9442,31.1995), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.7508,-26.7988,30.3751), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.7238,-26.2847,29.7677), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.7715,-27.77,30.7414), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.7759,-28.8076,30.6877), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.7785,-29.7972,30.5938), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.348,-31.2911,31.5076), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.3212,-31.6929,30.8063), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.3035,-31.5172,29.9814), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.3019,-31.0035,29.373), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.2882,-32.5807,30.3489), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.2618,-33.5413,30.256), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.2355,-34.5141,30.1737), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.9532,-36.029,30.6922), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.9115,-35.8403,29.3603), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.9094,-36.561,29.9732), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.8748,-37.4674,29.8924), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
-- headlights		
	--low
        { type = "headlight", offset = Vector(92.4527,33.6919,21.6777),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(92.4527,-33.6919,21.6777),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15  },	
	--high
        { type = "headlight", offset = Vector(92.4527,33.6919,21.6777),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"    },
        { type = "headlight", offset = Vector(92.4527,-33.6919,21.6777),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"     },			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "lamreventon08" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 5 ) )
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
            [1] = 2.0,
            [2] = 1.6,
            [3] = 1.2,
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
        self:SetMaxRPMTorque( 13500 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 14000 ) 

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

        self:CreateSeat( Vector( -8,19,1 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )  
        self:CreateSeat( Vector( 5,-20,1 ), Angle( 0, -90, 20 ), Vector( 20.0,80,50 ), true )    

        self:CreateWheel( Vector(66.7415,37.8699,15), {
            model = "models/lambo/wheel_lamreventon08.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16.5
        } )

        self:CreateWheel( Vector(66.7415,-37.8699,15), {
            model = "models/lambo/wheel_lamreventon08.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16.5
        } )

        self:CreateWheel( Vector(-62.1723,42.9518,15), {
            model = "models/lambo/wheel_lamreventon08.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            radius = 18
        } )

        self:CreateWheel( Vector(-62.1723,-42.9518,15), {
            model = "models/lambo/wheel_lamreventon08.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            radius = 18
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 36, 36, 36 )
end


