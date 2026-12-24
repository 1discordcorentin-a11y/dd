-- oink.industries
-- lua source: lua/entities/hl2b_airextruck.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car"
ENT.PrintName = "Air Exchanger Truck"
ENT.Author = "TCM Group"

ENT.GlideCategory = "TCM_hl2b"
ENT.ChassisModel = "models/hl2/vehicles/airextruck/chassis.mdl"

if CLIENT then
    ENT.CameraOffset = Vector( -330, 0, 85 )

    ENT.StartSound = "Glide.Engine.TruckStart"
    ENT.ExhaustPopSound = ""
    ENT.StartedSound = "glide/engines/start_tail_truck.wav"
    ENT.HornSound = "glide/horns/large_truck_horn_1.wav"

    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.BrakeReleaseSound = "glide/wheels/rig_brake_release.wav"
    ENT.BrakeSqueakSound = "Glide.Brakes.Squeak"

    ENT.ExhaustAlpha = 0

    ENT.EngineSmokeStrips = {
        { offset = Vector( 136.794, 0, 0 ), width = 64 },
        { offset = Vector( 136.794, 0, 6.3253 ), width = 64 },
        { offset = Vector( 136.794, 0, 13.2498 ), width = 64 },
        { offset = Vector( 136.794, 0, 20.3075 ), width = 64 },
        { offset = Vector( 136.794, 0, 27.4984 ), width = 64 },
        { offset = Vector( 136.794, 0, 34.2099 ), width = 64 }
    }

    ENT.EngineSmokeMaxZVel = 250

    ENT.EngineFireOffsets = {
        { offset = Vector( 136.794, 0, 0 ) }
    }

    ENT.Headlights = {
        { offset = Vector( 137.869, 60, 14.8 ), color = Glide.DEFAULT_HEADLIGHT_COLOR },
        { offset = Vector( 137.869, -60, 14.8 ), color = Glide.DEFAULT_HEADLIGHT_COLOR },
    }

    ENT.LightSprites = {
		{ type = "brake", offset = Vector( -144.244, -32.6151, -8.02736 ), dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector( -144.244, 32.6151, -8.02736 ), dir = Vector( -1, 0, 0 ) },
        { type = "headlight", offset = Vector( 137.869, 53.948, 0 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_HEADLIGHT_COLOR },
        { type = "headlight", offset = Vector( 137.869, -53.948, 0 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_HEADLIGHT_COLOR },
        { type = "headlight", offset = Vector( 137.869, 65.1338, 0 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_HEADLIGHT_COLOR },
        { type = "headlight", offset = Vector( 137.869, -65.1338, 0 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_HEADLIGHT_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( -100, 0, 5 )
        stream:LoadPreset( "airbus" )
    end
	
	function ENT:OnUpdateAnimations()
        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 50 )
    ENT.ChassisMass = 1800
    ENT.IsHeavyVehicle = true

    ENT.BurnoutForce = 15
    ENT.UnflipForce = 7
	
    ENT.ExplosionRadius = 5000

    ENT.AirControlForce = Vector( 0.1, 0.05, 0.1 ) -- Roll, pitch, yaw
    ENT.AirMaxAngularVelocity = Vector( 100, 100, 150 ) -- Roll, pitch, yaw

    function ENT:GetGears()
        return {
            [-1] = 5.8, -- Reverse
            [0] = 0, -- Neutral (this number has no effect)
            [1] = 4.4,
            [2] = 3.9,
            [3] = 3.4,
            [4] = 2.8,
            [5] = 2.2,
			[6] = 1.8,
			[7] = 1.3,
			[8] = 1.05,
			[9] = 0.9,
			[10] = 0.4
        }
    end

    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 }, -- Headlights
        { type = "headlight", bodyGroupId = 2, subModelId = 1 },  -- Tail lighs
		{ type = "brake", bodyGroupId = 3, subModelId = 1 },  -- Brake lighs
    }

    function ENT:GetSpawnColor()
        return Color( 255, 255, 255, 255 )
    end

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 5, 0, -15 ) )
    end

    function ENT:CreateFeatures()
        self:SetSpringStrength( 6300 )
        self:SetSpringDamper( 6000 )

        self:SetSuspensionLength( 13 )
        self:SetDifferentialRatio( 1.6 )
        self:SetPowerDistribution( -0.7 )

        self:SetBrakePower( 5500 )
        self:SetMaxSteerAngle( 35 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 600 )
        self:SetSteerConeMaxAngle( 0.18 )

        self:SetForwardTractionMax( 2500 )
        self:SetSideTractionMax( 2500 )
        self:SetSideTractionMin( 3500 )
	
        self:SetPowerDistribution( 0 )

        self:CreateSeat( Vector( 35, 48, 60 ), Angle( 0, 270, -10 ), Vector( 120, 10, 60 ), true )

        -- Front left
        self:CreateWheel( Vector( 85.5, 55, 0 ), {
            model = "models/hl2/vehicles/airextruck/wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.4, 1 ),
            steerMultiplier = 1
        } )

        -- Front right
        self:CreateWheel( Vector( 85.5, -55, 0 ), {
            model = "models/hl2/vehicles/airextruck/wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.4, 1 ),
            steerMultiplier = 1
        } )

        -- Rear left
        self:CreateWheel( Vector( -95, 55, 0 ), {
            model = "models/hl2/vehicles/airextruck/wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.4, 1 ),
            steerMultiplier = -1
        } )

        -- Rear right
        self:CreateWheel( Vector( -95, -55, 0 ), {
            model = "models/hl2/vehicles/airextruck/wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.4, 1 ),
            steerMultiplier = -1
        } )

        self:ChangeWheelRadius( 40 )
    end
end

