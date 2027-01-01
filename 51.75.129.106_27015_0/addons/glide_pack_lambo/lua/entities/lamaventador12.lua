-- oink.industries
-- lua source: addons/glide_pack_lambo/lua/entities/lamaventador12.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Lamborghini Aventador LP700-4'12"
ENT.GlideCategory = "Lamborghini"
ENT.ChassisModel = "models/lambo/lamaventador12.mdl"
ENT.ExplosionGibs = { "models/lambo/lamaventador12.mdl" }
ENT.Author = "Turn 10,MoonLight"
ENT.IconOverride = "materials/entities/lambo/lamaventador12.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -175, 0, 50 )
    ENT.CameraAngleOffset = Angle( 7, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-109.914,6.39681,9.58583), angle = Angle( 20, 0, 0 ), scale = 2 },
        { pos = Vector(-109.914,2.43704,9.58583), angle = Angle( 20, 0, 0 ), scale = 2 },
		{ pos = Vector(-109.914,-6.39681,9.58583), angle = Angle( 20, 0, 0 ), scale = 2 },
        { pos = Vector(-109.914,-2.43704,9.58583), angle = Angle( 20, 0, 0 ), scale = 2 },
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
    { type = "reverse", offset = Vector( -105.556,23.7985,32.4727 ),color = Color(255,255,255,100), dir = Vector( -1, 0, 0 ), size = 10 },
    { type = "reverse", offset = Vector( -105.556,-23.7985,32.4727 ),color = Color(255,255,255,100), dir = Vector( -1, 0, 0 ), size = 10 },
    { type = "reverse", offset = Vector( -105.136,23.6527,30.5991 ),color = Color(255,255,255,100), dir = Vector( -1, 0, 0 ), size = 10 },
    { type = "reverse", offset = Vector( -105.136,-23.6527,30.5991 ),color = Color(255,255,255,100), dir = Vector( -1, 0, 0 ), size = 10 },		
-- brake lights 
	{ type = "brake", offset = Vector(-100.683,36.9335,30.5349), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "brake", offset = Vector(-104.014,31.786,30.8659), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "brake", offset = Vector(-106.842,26.532,31.1834), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "brake", offset = Vector(-100.683,-36.9335,30.5349), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "brake", offset = Vector(-104.014,-31.786,30.8659), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "brake", offset = Vector(-106.842,-26.532,31.1834), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
-- rear lights 
	{ type = "taillight", offset = Vector(-100.683,36.9335,30.5349), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "taillight", offset = Vector(-104.014,31.786,30.8659), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "taillight", offset = Vector(-106.842,26.532,31.1834), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "taillight", offset = Vector(-100.683,-36.9335,30.5349), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "taillight", offset = Vector(-104.014,-31.786,30.8659), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "taillight", offset = Vector(-106.842,-26.532,31.1834), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
-- headlights		
	--low
    { type = "headlight", offset = Vector(86.3027,33.8301,22.5974),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15 },
    { type = "headlight", offset = Vector(86.3027,-33.8301,22.5974),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15  },	
	--high
    { type = "headlight", offset = Vector(86.3027,33.8301,22.5974),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"    },
    { type = "headlight", offset = Vector(86.3027,-33.8301,22.5974),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"     },	
--signals
    { type = "signal_left", offset = Vector( -99.3355,38.5477,31.6537 ),color = Color(255,93,0,100), dir = Vector( -1, 0, 0 ), size = 10 },
    { type = "signal_left", offset = Vector( -102.204,33.6657,32.0344 ),color = Color(255,93,0,100), dir = Vector( -1, 0, 0 ), size = 10 },
    { type = "signal_left", offset = Vector( -105.38,28.2204,32.5598 ),color = Color(255,93,0,100), dir = Vector( -1, 0, 0 ), size = 10 },
	
    { type = "signal_right", offset = Vector( -99.3355,-38.5477,31.6537 ),color = Color(255,93,0,100), dir = Vector( -1, 0, 0 ), size = 10 },
    { type = "signal_right", offset = Vector( -102.204,-33.6657,32.0344 ),color = Color(255,93,0,100), dir = Vector( -1, 0, 0 ), size = 10 },
    { type = "signal_right", offset = Vector( -105.38,-28.2204,32.5598 ),color = Color(255,93,0,100), dir = Vector( -1, 0, 0 ), size = 10 },		
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "lamaventador12" )
    end
end

    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

        -- === TACHOMETER (RPM) ===
        self.rpm = self.rpm or 0

        local targetRPM = 0
        if self:GetEngineState() then
            targetRPM = self:GetEngineRPM() / (self:GetMaxRPM() or 8000)
        end

        self.rpm = Lerp(0.15, self.rpm, targetRPM)
        self:SetPoseParameter("vehicle_tacho", self.rpm)

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()

    end

if SERVER then
	
    ENT.LightBodygroups = {
    { type = "reverse", bodyGroupId = 9, subModelId = 1 },
	{ type = "brake_or_taillight", bodyGroupId = 7, subModelId = 1 },	
	{ type = "brake", bodyGroupId = 8, subModelId = 1 },
	{ type = "headlight", bodyGroupId = 6, subModelId = 1 },	
    { type = "signal_right", bodyGroupId = 11, subModelId = 1 },
    { type = "signal_left", bodyGroupId = 10, subModelId = 1 },
    }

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
		
        self:SetSuspensionLength( 9 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 1 ) 
        self:SetTransmissionEfficiency( 1 )
        self:SetPowerDistribution( 0 )
        self:SetBrakePower( 10000 )

        self:SetMinRPMTorque( 10000 )
        self:SetMaxRPMTorque( 18000 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 35 )
        self:SetSteerConeChangeRate( 10 )
        self:SetSteerConeMaxSpeed( 1200 )
        self:SetSteerConeMaxAngle( 0.30 )
	self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4700 )
        self:SetSideTractionMultiplier( 55 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 5800 )
        self:SetSideTractionMin( 1000 )
		
	self:SetTurboCharged( false )
	self:SetFastTransmission( true )

        self:CreateSeat( Vector( -11,18.6,-1 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )  
        self:CreateSeat( Vector( 5,-18.6,-1 ), Angle( 0, -90, 20 ), Vector( 20.0,80,50 ), true )    

        self:CreateWheel( Vector(58.9201,40.47369,15), {
            model = "models/lambo/wheel_lamaventador12.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16.5
        } )

        self:CreateWheel( Vector(58.9201,-40.4736,15), {
            model = "models/lambo/wheel_lamaventador12.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16.5
        } )

        self:CreateWheel( Vector(-69.5334,41.2417,16), {
            model = "models/lambo/wheel_lamaventador12.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            radius = 18
        } )

        self:CreateWheel( Vector(-69.5334,-41.2417,16), {
            model = "models/lambo/wheel_lamaventador12.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            radius = 18
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


