-- oink.industries
-- lua source: lua/entities/koeagera11.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Koenigsegg Agera'11"
ENT.GlideCategory = "Koenigsegg"
ENT.ChassisModel = "models/koe/koeagera11.mdl"
ENT.ExplosionGibs = { "models/koe/koeagera11.mdl" }
ENT.Author = "Turn 10,MoonLight"
ENT.IconOverride = "materials/entities/koe/koeagera11.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -215, 0, 55 )
    ENT.CameraAngleOffset = Angle( 7, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-116.849,0,10.6676), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -115, 0, 28 ), angle = Angle( -90, 0, 0 ), width = 45 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -65.0089, 0, 41.4035 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector(117.452,38.2019,11.1607),color = Color(208,249,255) },
        { offset = Vector(117.452,-38.2019,11.1607),color = Color(208,249,255) },
    }

    ENT.LightSprites = {	
-- reverse lights
        { type = "reverse", offset = Vector( -113.635,37.9117,15.7556 ),color = Color(255,255,255), dir = Vector( -1, 0, 0 ), size = 10 },
        { type = "reverse", offset = Vector( -113.635,-37.9117,15.7556 ),color = Color(255,255,255), dir = Vector( -1, 0, 0 ), size = 10 },
-- brake lights 
	{ type = "brake", offset = Vector(-112.053,44.0178,15.9767), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
	{ type = "brake", offset = Vector(-112.053,-44.0178,15.9767), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
-- rear lights 
	{ type = "taillight", offset = Vector(-104.064,47.0157,33.8356), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
	{ type = "taillight", offset = Vector(-104.064,-47.0157,33.8356), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
	{ type = "taillight", offset = Vector(-108.761,31.1072,34.0662), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
	{ type = "taillight", offset = Vector(-108.761,-31.1072,34.0662), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
-- headlights		
	--low
        { type = "headlight", offset = Vector(97.8356,39.27,27.0541),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15 },	
        { type = "headlight", offset = Vector(97.8356,-39.27,27.0541),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15 },
	--high
        { type = "headlight", offset = Vector(97.8356,39.27,27.0541),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"    },	
        { type = "headlight", offset = Vector(97.8356,-39.27,27.0541),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"    },			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "koeagera11" )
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
            targetRPM = self:GetEngineRPM() / (self:GetMaxRPM() or 14000)
        end

        self.rpm = Lerp(0.15, self.rpm, targetRPM)
        self:SetPoseParameter("vehicle_tacho", self.rpm)

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()
    end

if SERVER then
	
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 7, subModelId = 1 },
        { type = "reverse", bodyGroupId = 9, subModelId = 1 },
	{ type = "brake", bodyGroupId = 8, subModelId = 1 },	
        { type = "signal_right", bodyGroupId = 11, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 10, subModelId = 1 },
    }

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1450
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )
	
    function ENT:GetGears()
        return {
		
            [-1] = 2.0,
            [0] = 0,
            [1] = 2.5,
            [2] = 1.7,
            [3] = 1.5,
            [4] = 1.2,
            [5] = 1.0,
            [6] = 0.6,
            [7] = 0.3,
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 700
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 3500 )

        self:SetDifferentialRatio( 1 )
        self:SetTransmissionEfficiency( 0.8 )
        self:SetPowerDistribution( -0.2 )
        self:SetBrakePower( 5500 )

        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 19500 ) 
        self:SetMinRPMTorque( 5200 )
        self:SetMaxRPMTorque( 12300 )

        self:SetMaxSteerAngle( 30 )
        self:SetSteerConeChangeRate( 10 )
        self:SetSteerConeMaxSpeed( 1800 )
        self:SetSteerConeMaxAngle( 0.30 )
	self:SetCounterSteer ( 0.8 )

        self:SetForwardTractionMax( 5500 )
        self:SetForwardTractionBias( 0.10 )
        self:SetSideTractionMultiplier( 25 )
        self:SetSideTractionMaxAng( 0 )
        self:SetSideTractionMax( 4500 ) 
        self:SetSideTractionMin( 1500 )

	self:SetTurboCharged( true )
	self:SetFastTransmission( true ) 

        self:CreateSeat( Vector( -8,17,6 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )  
        self:CreateSeat( Vector( 5,-17,6 ), Angle( 0, -90, 20 ), Vector( 20.0,80,50 ), true )    

        self:CreateWheel( Vector(71.6633,44.3917,18.2815), {
            model = "models/koe/wheel_koeagera11.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 19
        } )

        self:CreateWheel( Vector(71.6633,-44.3917,18.2815), {
            model = "models/koe/wheel_koeagera11.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 19
        } )

        self:CreateWheel( Vector(-76.5247,44.569,18.2815), {
            model = "models/koe/wheel_koeagera11.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            radius = 20
        } )

        self:CreateWheel( Vector(-76.5247,-44.569,18.2815), {
            model = "models/koe/wheel_koeagera11.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            radius = 20
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


