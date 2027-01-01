-- oink.industries
-- lua source: lua/entities/lamdiablosv97.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Lamborghini Diablo SV'97"
ENT.GlideCategory = "Lamborghini"
ENT.ChassisModel = "models/lambo/lamdiablosv97.mdl"
ENT.ExplosionGibs = { "models/lambo/lamdiablosv97.mdl" }
ENT.Author = "Turn 10,MoonLight"
ENT.IconOverride = "materials/entities/lambo/lamdiablosv97.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -175, 0, 50 )
    ENT.CameraAngleOffset = Angle( 7, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-94.2418,15.198,10.0171), scale = 2 },
        { pos = Vector(-94.2418,11.3057,10.0171), scale = 2 },
        { pos = Vector(-94.2418,-15.198,10.0171), scale = 2 },
        { pos = Vector(-94.2418,-11.3057,10.0171), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -45.7176, 0, 32.4575 ), angle = Angle( -90, 0, 0 ), width = 45 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -45.7176, 0, 32.4575 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 114,37,5 ) },
        { offset = Vector( 114,-37,5 ) },
        { offset = Vector( 114,31,5 ) },
        { offset = Vector( 114,-31,5 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -96.0891,-24.3686,14.0217 ),color = Color(255,255,255), dir = Vector( -1, 0, 0 ), size = 20 },	
-- brake lights 
	{ type = "brake", offset = Vector(-94.0401,26.9727,28.3343), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
	{ type = "brake", offset = Vector(-94.0401,-26.9727,28.3343), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
	{ type = "brake", offset = Vector(-94.0401,26.9727,28.3343), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
	{ type = "brake", offset = Vector(-94.0401,-26.9727,28.3343), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
-- rear lights 
	{ type = "taillight", offset = Vector(-94.0401,26.9727,28.3343), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
	{ type = "taillight", offset = Vector(-94.0401,-26.9727,28.3343), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
	{ type = "taillight", offset = Vector(-94.0401,26.9727,28.3343), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
	{ type = "taillight", offset = Vector(-94.0401,-26.9727,28.3343), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
-- headlights		
	--low
        { type = "headlight", offset = Vector(89.0902,23.9023,20.1564), dir = Vector( 1, 0, 0 ), size = 25 },
        { type = "headlight", offset = Vector(89.0902,20.9023,20.1564), dir = Vector( 1, 0, 0 ), size = 25 },
        { type = "headlight", offset = Vector(89.0902,26.9023,20.1564), dir = Vector( 1, 0, 0 ), size = 25 },
        { type = "headlight", offset = Vector(89.0902,-23.9023,20.1564), dir = Vector( 1, 0, 0 ), size = 25  },	
        { type = "headlight", offset = Vector(89.0902,-20.9023,20.1564), dir = Vector( 1, 0, 0 ), size = 25  },	
        { type = "headlight", offset = Vector(89.0902,-26.9023,20.1564), dir = Vector( 1, 0, 0 ), size = 25  },	
	--high
        { type = "headlight", offset = Vector(89.0902,23.9023,20.1564), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"    },
        { type = "headlight", offset = Vector(89.0902,20.9023,20.1564), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"    },
        { type = "headlight", offset = Vector(89.0902,26.9023,20.1564), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"    },
        { type = "headlight", offset = Vector(89.0902,-23.9023,20.1564), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"    },
        { type = "headlight", offset = Vector(89.0902,-20.9023,20.1564), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"    },
        { type = "headlight", offset = Vector(89.0902,-26.9023,20.1564), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"    },
--signals
	{ type = "signal_left", offset = Vector( -93.8143,34.2466,28.3613 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 20 },
        { type = "signal_right", offset = Vector( -93.8143,-34.2466,28.3613 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 20 },	
	{ type = "signal_left", offset = Vector( -93.8143,34.2466,28.3613 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 20 },
        { type = "signal_right", offset = Vector( -93.8143,-34.2466,28.3613 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 20 },			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "lamdiablosv97" )
    end
end
	
    ENT.LightBodygroups = {
	{ type = "brake_or_taillight", bodyGroupId = 10, subModelId = 1 },	
	{ type = "brake", bodyGroupId = 9, subModelId = 1 },	
        { type = "signal_right", bodyGroupId = 12, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 11, subModelId = 1 },
    }

    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

        -- === SPEEDOMETER ===
        local velocity = self:GetVelocity()
        local speed = velocity:Length()
        local targetSpeed = math.Clamp(speed / 3000, 0, 1)

        self._SmoothSpeed = self._SmoothSpeed or 0
        self._SmoothSpeed = Lerp(0.2, self._SmoothSpeed, targetSpeed)
        self:SetPoseParameter("vehicle_gauge", self._SmoothSpeed)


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

        -- Headlights

        self.headlightAngle = self.headlightAngle or 0

        local headlightsOn = self:GetHeadlightState() == 1 or self:GetHeadlightState() == 2
        local targetAngle = headlightsOn and 35 or 0

        self.headlightAngle = Lerp(0.25, self.headlightAngle, targetAngle)

        local boneId = self:LookupBone("headlights")
        if boneId then
            local bonePos, boneAng = self:GetBonePosition(boneId)
            local newAng = Angle(0, 0, -self.headlightAngle)
            self:ManipulateBoneAngles(boneId, newAng)
        end
    end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 2 ) )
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

        self.engineBrakeTorque = 700
		
        self:SetSuspensionLength( 10 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 3500 )

        self:SetDifferentialRatio( 1 )
        self:SetTransmissionEfficiency( 1.2 )
        self:SetPowerDistribution( -0.5 )
        self:SetBrakePower( 5500 )

        self:SetMinRPM( 700 ) 
        self:SetMaxRPM( 10000 ) 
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

        self:CreateSeat( Vector( -8,15,-3 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )  
        self:CreateSeat( Vector( 5,-15,-3 ), Angle( 0, -90, 20 ), Vector( 20.0,80,50 ), true )    

        self:CreateWheel( Vector(58.5231,32.0763,16), {
            model = "models/lambo/wheel_lamdiablosv97.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 14
        } )

        self:CreateWheel( Vector(58.5231,-32.0763,16), {
            model = "models/lambo/wheel_lamdiablosv97.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 14
        } )

        self:CreateWheel( Vector(-61.7463,34.8565,17), {
            model = "models/lambo/wheel_lamdiablosv97.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
           useModelSize = false,
            radius = 16
        } )

        self:CreateWheel( Vector(-61.7463,-34.8565,17), {
            model = "models/lambo/wheel_lamdiablosv97.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
           useModelSize = false,
            radius = 16
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


