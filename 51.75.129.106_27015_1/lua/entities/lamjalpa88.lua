-- oink.industries
-- lua source: lua/entities/lamjalpa88.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Lamborghini Jalpa'88"
ENT.GlideCategory = "Lamborghini"
ENT.ChassisModel = "models/lambo/lamjalpa88.mdl"
ENT.ExplosionGibs = { "models/lambo/lamjalpa88.mdl" }
ENT.Author = "Turn 10,MoonLight"
ENT.IconOverride = "materials/entities/lambo/lamjalpa88.png"
if CLIENT then
    local POSE_DATA = {

        ["ValveBiped.Bip01_L_Forearm"] = Angle( -4, -18, 0 ),			

        ["ValveBiped.Bip01_R_Forearm"] = Angle( -4, -18, 0 ),				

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
        { pos = Vector(-90.7722,20.0831,7.22614), scale = 2 },
        { pos = Vector(-90.7722,-20.0831,7.22614), scale = 2 },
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
        { offset = Vector( 114,31,5 ), },
        { offset = Vector( 114,-31,5 ), },
    }

    ENT.LightSprites = {	
-- reverse lights
        { type = "reverse", offset = Vector( -93.6331,24.3407,15.6628 ),color = Color(255,255,255), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "reverse", offset = Vector( -93.6331,-24.3407,15.6628 ),color = Color(255,255,255), dir = Vector( -1, 0, 0 ), size = 20 },
-- brake lights 
	{ type = "brake", offset = Vector(-91.1115,24.7758,23.3484), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
	{ type = "brake", offset = Vector(-91.1115,-24.7758,23.3484), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
-- rear lights 
	{ type = "taillight", offset = Vector(-91.1115,24.7758,23.3484), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
	{ type = "taillight", offset = Vector(-91.1115,-24.7758,23.3484), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
-- headlights		
	--low
        { type = "headlight", offset = Vector(88.7323,26.7669,23.8929), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(88.7323,26.7669,23.8929), dir = Vector( 1, 0, 0 ), size = 35  },	
        { type = "headlight", offset = Vector(88.7323,-26.7669,23.8929), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(88.7323,-26.7669,23.8929), dir = Vector( 1, 0, 0 ), size = 35  },
	--high
        { type = "headlight", offset = Vector(88.7323,26.7669,23.8929), dir = Vector( 1, 0, 0 ), size = 35, beamType = "high"    },
        { type = "headlight", offset = Vector(88.7323,26.7669,23.8929), dir = Vector( 1, 0, 0 ), size = 35, beamType = "high"     },	
        { type = "headlight", offset = Vector(88.7323,-26.7669,23.8929), dir = Vector( 1, 0, 0 ), size = 35, beamType = "high"    },
        { type = "headlight", offset = Vector(88.7323,-26.7669,23.8929), dir = Vector( 1, 0, 0 ), size = 35, beamType = "high"     },
--signals
	{ type = "signal_left", offset = Vector( -90.9893,30.455,23.3348 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 20 },
        { type = "signal_right", offset = Vector( -90.9893,-30.455,23.3348 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 20 },			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "lamcountach88" )
    end
end

    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()

        -- Headlights

        self.headlightAngle = self.headlightAngle or 0

        local headlightsOn = self:GetHeadlightState() == 1 or self:GetHeadlightState() == 2
        local targetAngle = headlightsOn and 55 or 0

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
		
        self:SetSuspensionLength( 10 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.2 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 10000 )
        self:SetMaxRPMTorque( 12800 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 30 )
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

        self:CreateSeat( Vector( -8,15,-3 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )  
        self:CreateSeat( Vector( 5,-15,-3 ), Angle( 0, -90, 20 ), Vector( 20.0,80,50 ), true )    

        self:CreateWheel( Vector(56.2642,32.6679,13), {
            model = "models/lambo/wheel_lamjalpa88.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 14
        } )

        self:CreateWheel( Vector(56.2642,-32.6679,13), {
            model = "models/lambo/wheel_lamjalpa88.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 14
        } )

        self:CreateWheel( Vector(-54.6347,34.8855,13), {
            model = "models/lambo/wheel_lamjalpa88.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
            radius = 14
        } )

        self:CreateWheel( Vector(-54.6347,-34.8855,13), {
            model = "models/lambo/wheel_lamjalpa88.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
            radius = 14
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


