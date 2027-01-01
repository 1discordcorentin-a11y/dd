-- oink.industries
-- lua source: lua/entities/lammiura67.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Lamborghini Miura'67"
ENT.GlideCategory = "Lamborghini"
ENT.ChassisModel = "models/lambo/lammiura67.mdl"
ENT.ExplosionGibs = { "models/lambo/lammiura67.mdl" }
ENT.Author = "Turn 10,MoonLight"
ENT.IconOverride = "materials/entities/lambo/lammiura67.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -175, 0, 50 )
    ENT.CameraAngleOffset = Angle( 7, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-90.7882,20.6385,3.4094), angle = Angle( -20, 0, 0 ), scale = 2 },
        { pos = Vector(-90.7882,-20.6385,3.4094), angle = Angle( -20, 0, 0 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -45.7176, 0, 32.4575 ), angle = Angle( -90, 0, 0 ), width = 45 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -45.7176, 0, 32.4575 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 114,37,5 ), },
        { offset = Vector( 114,-37,5 ), },
    }

    ENT.LightSprites = {	
-- brake lights 
	{ type = "brake", offset = Vector(-102.626,29.1379,21.9603), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
	{ type = "brake", offset = Vector(-102.626,25.1419,21.9603), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
	{ type = "brake", offset = Vector(-102.626,32.1884,21.9603), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
	{ type = "brake", offset = Vector(-102.626,-29.1379,21.9603), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
	{ type = "brake", offset = Vector(-102.626,-25.1419,21.9603), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
	{ type = "brake", offset = Vector(-102.626,-32.1884,21.9603), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
-- rear lights 
	{ type = "taillight", offset = Vector(-102.626,29.1379,21.9603), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
	{ type = "taillight", offset = Vector(-102.626,25.1419,21.9603), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
	{ type = "taillight", offset = Vector(-102.626,32.1884,21.9603), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
	{ type = "taillight", offset = Vector(-102.626,-29.1379,21.9603), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
	{ type = "taillight", offset = Vector(-102.626,-25.1419,21.9603), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
	{ type = "taillight", offset = Vector(-102.626,-32.1884,21.9603), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 15},
-- headlights		
	--low
        { type = "headlight", offset = Vector(88.6238,28.4334,22.3148), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(88.6238,-28.4334,22.3148), dir = Vector( 1, 0, 0 ), size = 35  },	
	--high
        { type = "headlight", offset = Vector(88.6238,28.4334,22.3148), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"    },
        { type = "headlight", offset = Vector(88.6238,-28.4334,22.3148), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"     },		
--signals
	{ type = "signal_left", offset = Vector(-102.626,29.1379,19.9603), dir = Vector( -1, 0, 0 ), color = Color(255,93,0,100), size = 15},
	{ type = "signal_left", offset = Vector(-102.626,25.1419,19.9603), dir = Vector( -1, 0, 0 ), color = Color(255,93,0,100), size = 15},
	{ type = "signal_left", offset = Vector(-102.626,32.1884,19.9603), dir = Vector( -1, 0, 0 ), color = Color(255,93,0,100), size = 15},
	{ type = "signal_right", offset = Vector(-102.626,-29.1379,19.9603), dir = Vector( -1, 0, 0 ), color = Color(255,93,0,100), size = 15},
	{ type = "signal_right", offset = Vector(-102.626,-25.1419,19.9603), dir = Vector( -1, 0, 0 ), color = Color(255,93,0,100), size = 15},
	{ type = "signal_right", offset = Vector(-102.626,-32.1884,19.9603), dir = Vector( -1, 0, 0 ), color = Color(255,93,0,100), size = 15},		
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "lammiura67" )
    end
end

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
        local targetAngle = headlightsOn and -7 or 0

        self.headlightAngle = Lerp(0.25, self.headlightAngle, targetAngle)

        local boneId = self:LookupBone("headlights")
        if boneId then
            local bonePos, boneAng = self:GetBonePosition(boneId)
            local newAng = Angle(0, 0, -self.headlightAngle)
            self:ManipulateBoneAngles(boneId, newAng)
        end
    end

if SERVER then
	
    ENT.LightBodygroups = {
	{ type = "brake_or_taillight", bodyGroupId = 8, subModelId = 1 },	
	{ type = "headlight", bodyGroupId = 7, subModelId = 1 },
	{ type = "signal_right", bodyGroupId = 10, subModelId = 1 },	
	{ type = "signal_left", bodyGroupId = 9, subModelId = 1 },	
    }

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

        self:SetMinRPMTorque( 7500 )
        self:SetMaxRPMTorque( 11800 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 10500 ) 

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

        self:CreateSeat( Vector( -23,18.5,-2 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )  
        self:CreateSeat( Vector( -5,-18.5,-2 ), Angle( 0, -90, 20 ), Vector( 20.0,80,50 ), true )    

        self:CreateWheel( Vector(58.2017,34.6563,15), {
            model = "models/lambo/wheel_lammiura67.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16.5
        } )

        self:CreateWheel( Vector(58.2017,-34.6563,15), {
            model = "models/lambo/wheel_lammiura67.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16.5
        } )

        self:CreateWheel( Vector(-62.5956,34.6563,15), {
            model = "models/lambo/wheel_lammiura67.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            radius = 16.5
        } )

        self:CreateWheel( Vector(-62.5956,-34.6563,15), {
            model = "models/lambo/wheel_lammiura67.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            radius = 16.5
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


