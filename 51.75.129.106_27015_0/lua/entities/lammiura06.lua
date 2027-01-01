-- oink.industries
-- lua source: lua/entities/lammiura06.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Lamborghini Miura 2006 concept"
ENT.GlideCategory = "Lamborghini"
ENT.ChassisModel = "models/lambo/lammiura06.mdl"
ENT.ExplosionGibs = { "models/lambo/lammiura06.mdl" }
ENT.Author = "Turn 10,MoonLight"
ENT.IconOverride = "materials/entities/lambo/lammiura06.png"
if CLIENT then
    local POSE_DATA = {

        ["ValveBiped.Bip01_L_Forearm"] = Angle( -4, -25, 0 ),			

        ["ValveBiped.Bip01_R_Forearm"] = Angle( -4, -25, 0 ),				

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( 0, 15, 0 ),			
		
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( 0, 15, 0 ),
    }

	
    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex == 1 then
            return POSE_DATA
		else
			return POSE_DATA_PASS
        end
    end
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -175, 0, 50 )
    ENT.CameraAngleOffset = Angle( 7, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-89.1396,16.7053,14.304), angle = Angle( 0, 0, 0 ), scale = 2 },
        { pos = Vector(-89.1694,11.5782,14.301), angle = Angle( 0, 0, 0 ), scale = 2 },
        { pos = Vector(-89.1396,-16.7053,14.304), angle = Angle( 0, 0, 0 ), scale = 2 },
        { pos = Vector(-89.1694,-11.5782,14.301), angle = Angle( 0, 0, 0 ), scale = 2 },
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
-- brake lights 
	{ type = "brake", offset = Vector(-92.2624,19.7429,25.8435), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "brake", offset = Vector(-91.4247,25.1419,25.6202), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "brake", offset = Vector(-90.6154,30.1884,25.36), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "brake", offset = Vector(-92.2624,-19.7429,25.8435), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "brake", offset = Vector(-91.4247,-25.1419,25.6202), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "brake", offset = Vector(-90.6154,-30.1884,25.36), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
-- rear lights 
	{ type = "taillight", offset = Vector(-92.2624,19.7429,25.8435), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "taillight", offset = Vector(-91.4247,25.1419,25.6202), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "taillight", offset = Vector(-90.6154,30.1884,25.36), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "taillight", offset = Vector(-92.2624,-19.7429,25.8435), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "taillight", offset = Vector(-91.4247,-25.1419,25.6202), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "taillight", offset = Vector(-90.6154,-30.1884,25.36), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
-- headlights		
	--low
        { type = "headlight", offset = Vector(81.8643,27.6529,21.2206),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10 },
        { type = "headlight", offset = Vector(81.8643,-27.6529,21.2206),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10  },	
	--high
        { type = "headlight", offset = Vector(81.8643,27.6529,21.2206),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"    },
        { type = "headlight", offset = Vector(81.8643,-27.6529,21.2206),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"     },		
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "lammiura06" )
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

    end

if SERVER then
	
    ENT.LightBodygroups = {
	{ type = "brake_or_taillight", bodyGroupId = 7, subModelId = 1 },	
	{ type = "headlight", bodyGroupId = 6, subModelId = 1 },	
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

        self:CreateSeat( Vector( -16,15,-2 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )  
        self:CreateSeat( Vector( 5,-15,-2 ), Angle( 0, -90, 20 ), Vector( 20.0,80,50 ), true )    

        self:CreateWheel( Vector(55.4686,32.9273,15), {
            model = "models/lambo/wheel_lammiura06.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.23, 0.5, 1.23 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16.5
        } )

        self:CreateWheel( Vector(55.4686,-32.9273,15), {
            model = "models/lambo/wheel_lammiura06.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.23, 0.5, 1.23 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16.5
        } )

        self:CreateWheel( Vector(-58.4277,32.9273,15), {
            model = "models/lambo/wheel_lammiura06.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.23, 0.5, 1.23 ),
           useModelSize = false,
            radius = 16.5
        } )

        self:CreateWheel( Vector(-58.4277,-32.9273,15), {
            model = "models/lambo/wheel_lammiura06.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.23, 0.5, 1.23 ),
           useModelSize = false,
            radius = 16.5
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


