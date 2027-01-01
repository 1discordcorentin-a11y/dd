-- oink.industries
-- lua source: lua/entities/koecc802.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Koenigsegg CC8'02"
ENT.GlideCategory = "Koenigsegg"
ENT.ChassisModel = "models/koe/koecc802.mdl"
ENT.ExplosionGibs = { "models/koe/koecc802.mdl" }
ENT.Author = "Turn 10,MoonLight"
ENT.IconOverride = "materials/entities/koe/koecc802.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -215, 0, 55 )
    ENT.CameraAngleOffset = Angle( 7, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-115.889,0,10.82), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -115, 0, 28 ), angle = Angle( -90, 0, 0 ), width = 45 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -65.0089, 0, 41.4035 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 114,37,5 ),color = Color(208,249,255) },
        { offset = Vector( 114,-37,5 ),color = Color(208,249,255) },
        { offset = Vector( 114,31,5 ),color = Color(208,249,255) },
        { offset = Vector( 114,-31,5 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {	
-- reverse lights
        { type = "reverse", offset = Vector( -114.242,44.4892,16.9472 ),color = Color(255,255,255), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "reverse", offset = Vector( -114.242,-44.4892,16.9472 ),color = Color(255,255,255), dir = Vector( -1, 0, 0 ), size = 25 },
-- brake lights 
	{ type = "brake", offset = Vector(-102.366,49.1314,36.387), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
	{ type = "brake", offset = Vector(-102.366,-49.1314,36.387), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
-- rear lights 
	{ type = "taillight", offset = Vector(-104.456,41.5628,37.3292), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
	{ type = "taillight", offset = Vector(-106.462,34.0976,37.3296), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
	{ type = "taillight", offset = Vector(-104.456,-41.5628,37.3292), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
	{ type = "taillight", offset = Vector(-106.462,-34.0976,37.3296), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
-- headlights		
	--low
        { type = "headlight", offset = Vector(103.025,29.8134,22.8073),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(103.025,-29.8134,22.8073),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15  },	
        { type = "headlight", offset = Vector(103.025,29.8134,22.8073),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(103.025,-29.8134,22.8073),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15  },
	--high
        { type = "headlight", offset = Vector(103.025,29.8134,22.8073),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"    },
        { type = "headlight", offset = Vector(103.025,-29.8134,22.8073),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"     },	
        { type = "headlight", offset = Vector(103.025,29.8134,22.8073),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"    },
        { type = "headlight", offset = Vector(103.025,-29.8134,22.8073),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"     },
--signals
	{ type = "signal_left", offset = Vector( 98.7013,44.53,25.1894 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0,100), size = 10 },
        { type = "signal_right", offset = Vector( 98.7013,-44.53,25.1894 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0,100), size = 10 },
	{ type = "signal_left", offset = Vector( -102.366,49.1315,38.0959 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0,100), size = 15 },
        { type = "signal_right", offset = Vector( -102.366,-49.1315,38.0959 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0,100), size = 15 },			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "koecc802" )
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
            targetRPM = self:GetEngineRPM() / (self:GetMaxRPM() or 6000)
        end

        self.rpm = Lerp(0.15, self.rpm, targetRPM)
        self:SetPoseParameter("vehicle_tacho", self.rpm)

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()
    end

if SERVER then
	
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 8, subModelId = 1 },
	{ type = "brake", bodyGroupId = 9, subModelId = 1 },	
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

        self.engineBrakeTorque = 700
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 3500 )

        self:SetDifferentialRatio( 1 )
        self:SetTransmissionEfficiency( 1.2 )
        self:SetPowerDistribution( -0.5 )
        self:SetBrakePower( 5500 )

        self:SetMinRPM( 700 ) 
        self:SetMaxRPM( 14000 ) 
        self:SetMinRPMTorque( 5200 )
        self:SetMaxRPMTorque( 6300 )

        self:SetMaxSteerAngle( 25 )
        self:SetSteerConeChangeRate( 10 )
        self:SetSteerConeMaxSpeed( 1800 )
        self:SetSteerConeMaxAngle( 0.20 )
	self:SetCounterSteer ( 0.8 )

        self:SetForwardTractionMax( 5500 )
        self:SetForwardTractionBias( 0.10 )
        self:SetSideTractionMultiplier( 20 )
        self:SetSideTractionMaxAng( 0 )
        self:SetSideTractionMax( 4500 ) 
        self:SetSideTractionMin( 1500 )

	self:SetTurboCharged( false )
	self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -14,18,6 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )  
        self:CreateSeat( Vector( 5,-18,6 ), Angle( 0, -90, 20 ), Vector( 20.0,80,50 ), true )    

        self:CreateWheel( Vector(71.255,46.4493,16), {
            model = "models/koe/wheel_koecc802.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 19
        } )

        self:CreateWheel( Vector(71.255,-46.4493,16), {
            model = "models/koe/wheel_koecc802.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 19
        } )

        self:CreateWheel( Vector(-80.3802,48.7408,19), {
            model = "models/koe/wheel_koecc802.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
            radius = 20
        } )

        self:CreateWheel( Vector(-80.3802,-48.7408,19), {
            model = "models/koe/wheel_koecc802.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
            radius = 20
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


