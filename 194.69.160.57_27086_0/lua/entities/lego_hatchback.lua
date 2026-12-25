-- oink.industries
-- lua source: lua/entities/lego_hatchback.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car"
ENT.PrintName = "Hatchback"
ENT.Author = "-Mafin-"

ENT.GlideCategory = "LEGO"
ENT.ChassisModel = "models/lego/hatchback.mdl"

if CLIENT then
    ENT.CameraOffset = Vector( -270, 0, 50 )

    ENT.ExhaustOffsets = {
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 30, 0, 5 ), angle = Angle(), width = 40 }
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 20, 0, 5 ), angle = Angle() }
    }

    ENT.Headlights = {
        { offset = Vector( 60, 24, 2 ) },
        { offset = Vector( 60, -24, 2 ) }
    }

    ENT.LightSprites = {
        { type = "taillight", offset = Vector( -50, 25, 22 ), dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector( -50, -25, 22 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -56, 25, 14 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -56, -25, 14 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -50, 25, 22 ), dir = Vector( -1, 0, 0 ), signal = "left" },
        { type = "brake", offset = Vector( -50, -25, 22 ), dir = Vector( -1, 0, 0 ), signal = "right" },

        { type = "headlight", offset = Vector( 60, 24, -1 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 60, -24, -1 ), dir = Vector( 1, 0, 0 ) },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "dukes" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 40 )
    function ENT:InitializePhysics()
			self:SetSolid( SOLID_VPHYSICS )
			self:SetMoveType( MOVETYPE_VPHYSICS )
			self:PhysicsInit( SOLID_VPHYSICS, Vector(0, 0, -20) )
	end

    function ENT:CreateFeatures()
        self:SetSuspensionLength( 10 )
        self:SetSpringStrength( 3000 )
        self:SetSpringDamper( 3000 )

		self:SetMinRPM( 1000 )
		self:SetMaxRPM( 10000 )
        self:SetMinRPMTorque( 8000 )
        self:SetMaxRPMTorque( 12000 )

        self:SetDifferentialRatio( 1.0 )
        self:SetTransmissionEfficiency( 0.3 )
        self:SetPowerDistribution( -1 )

        self:SetForwardTractionMax( 3000 )
        self:SetForwardTractionBias( 0 )
		self:SetSideTractionMaxAng( 28 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 1600 )

        self:CreateSeat( Vector( -14, 11, -15 ), Angle( 0, 270, -5 ), Vector( 40, 80, 0 ), true )
        self:CreateSeat( Vector( -2, -11, -15 ), Angle( 0, 270, 5 ), Vector( -40, -80, 0 ), true )

        -- Front left
        self:CreateWheel( Vector( 40, 30, -2 ), {
            model = "models/lego/wheel11x12.mdl",
            modelAngle = Angle( 0, 180, 0 ),
			modelScale = Vector( 1, 0.5, 1 ),
            steerMultiplier = 1
        } )

        -- Front right
        self:CreateWheel( Vector( 40, -30, -2 ), {
            model = "models/lego/wheel11x12.mdl",
            modelAngle = Angle( 0, 0, 0 ),
			modelScale = Vector( 1, 0.5, 1 ),
            steerMultiplier = 1
        } )

        -- Rear left
        self:CreateWheel( Vector( -40, 30, -2 ), {
            model = "models/lego/wheel11x12.mdl",
            modelAngle = Angle( 0, 180, 0 ),
			modelScale = Vector( 1, 0.5, 1 )
        } )

        -- Rear right
        self:CreateWheel( Vector( -40, -30, -2 ), {
            model = "models/lego/wheel11x12.mdl",
            modelAngle = Angle( 0, 0, 0 ),
			modelScale = Vector( 1, 0.5, 1 )
        } )

        self:ChangeWheelRadius( 14 )
    end
end

