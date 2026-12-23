-- oink.industries
-- lua source: lua/entities/contagion_rt1200_motorcycle01.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_motorcycle"
ENT.PrintName = "RT1200 Motorcycle"
ENT.GlideCategory = "Contagion"
ENT.ChassisModel = "models/glide/contagion/rt1200_motorcycle01.mdl"
ENT.Author = "Monochrome, Exidnost"
ENT.IconOverride = "gui/glide/contagion/rt1200_motorcycle01.png"
ENT.CanSwitchSiren = true
DEFINE_BASECLASS( "base_glide_motorcycle" )

function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[3] = localEyePos[3] - 5
    return localEyePos
end

if CLIENT then
    ENT.SirenLoopSound = "left4dead/vehicles/vic_police_wail.wav"
    ENT.SirenLoopAltSound = "left4dead/vehicles/vic_police_yelp.wav"
    ENT.SirenInterruptSound = ""
    ENT.HornSound = "left4dead/vehicles/hatch_horn.wav"
    ENT.StoppedSound = "glide/engines/shut_down_2.wav"
    ENT.CameraOffset = Vector( -170, 0, 60 )

    ENT.ExhaustOffsets = {
        { pos = Vector( -41, 7.5, 5 ), angle = Angle( 20, 0, 0 ), scale = 1 },
        { pos = Vector( -41, -7.5, 5 ), angle = Angle( 20, 0, 0 ), scale = 1 }
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 9, 0, 6 ), angle = Angle( 40, 0, 0 ), width = 20 }
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 5, 5, 6 ), angle = Angle( 90, 130, 0 ), scale = 0.4 },
        { offset = Vector( 5, -5, 6 ), angle = Angle( 90, 230, 0 ), scale = 0.4 }
    }

    ENT.LightSprites = {
-- brake lights
        { type = "brake", offset = Vector( -41,0,21 ), dir = Vector( -1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },
-- rear lights 
		{ type = "taillight", offset = Vector( -41,0,21 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },   
-- headlights		
	--low
        { type = "headlight", offset = Vector( 37,5,21 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 37,-5,21 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
	--high
        { type = "headlight", offset = Vector( 37,5,21 ), dir = Vector( 1, 0, 0 ), size = 90, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 37,-5,21 ), dir = Vector( 1, 0, 0 ), size = 90, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 30,14,25 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( 30,-14,25 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
		--rear
		{ type = "signal_left", offset = Vector( -40,6,22 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -40,-6,22 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
    }

    ENT.Headlights = {
        { offset = Vector( 39,0,20 ) }
    }
    ENT.SirenLights = {

        -- (blue) lights
        { offset = Vector( 35,6,13 ), time = 0.0, size = 70, dir = Vector( 1, 0, 0 ), lightRadius = 100, color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 35,6,13 ), time = 0.25, size = 70, dir = Vector( 1, 0, 0 ), lightRadius = 100, color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 35,-6,13 ), time = 0.5, size = 70, dir = Vector( 1, 0, 0 ), lightRadius = 100, color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 35,-6,13 ), time = 0.75, size = 70, dir = Vector( 1, 0, 0 ), lightRadius = 100, color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( -40,5,13.5 ), time = 0.0, size = 70, dir = Vector( -1, 0, 0 ), lightRadius = 100, color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -40,5,13.5 ), time = 0.25, size = 70, dir = Vector( -1, 0, 0 ), lightRadius = 100, color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -40,-5,13.5 ), time = 0.5, size = 70, dir = Vector( -1, 0, 0 ), lightRadius = 100, color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -40,-5,13.5 ), time = 0.75, size = 70, dir = Vector( -1, 0, 0 ), lightRadius = 100, color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },

		}
    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "bati801" )
        stream.offset = Vector( 5, 0, 0 )
    end

    function ENT:OnActivateMisc()
        BaseClass.OnActivateMisc( self )

        self.frontBoneId = self:LookupBone( "wheel_lf" )
        self.rearBoneId = self:LookupBone( "wheel_lr" )
    end

    local Remap = math.Remap
    local spinAng = Angle()

    function ENT:OnUpdateAnimations()

        BaseClass.OnUpdateAnimations( self )

        self:SetPoseParameter( "suspension_front", Remap( self:GetWheelOffset( 1 ), -9, 0, 0, 1.3 ) )
        self:SetPoseParameter( "suspension_rear", Remap( self:GetWheelOffset( 2 ), -9, 0, 0, 1 ) )
        self:InvalidateBoneCache()

        if not self.frontBoneId then return end

        spinAng[3] = self:GetWheelSpin( 1 )
        self:ManipulateBoneAngles( self.frontBoneId, spinAng, false )

        spinAng[3] = self:GetWheelSpin( 2 )
        self:ManipulateBoneAngles( self.rearBoneId, spinAng, false )
    end

    local DRIVER_POSE_DATA = {

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( 0, 0, 0 ),
        ["ValveBiped.Bip01_L_Forearm"] = Angle( -15.5, 27, -42.5 ),
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( 15.5, 0, -23 ),
        ["ValveBiped.Bip01_R_Forearm"] = Angle( 15.5, 30.5, 77.5 ),

        ["ValveBiped.Bip01_L_Thigh"] = Angle( -17, 4, 19 ),
        ["ValveBiped.Bip01_L_Calf"] = Angle( 0, 46, 0 ),
        ["ValveBiped.Bip01_L_Foot"] = Angle( 0, -35, 0 ),
        ["ValveBiped.Bip01_R_Thigh"] = Angle( 17, 4, -19 ),
        ["ValveBiped.Bip01_R_Calf"] = Angle( 0, 46, 0 ),
        ["ValveBiped.Bip01_R_Foot"] = Angle( 0, -35, 0 )
    }

    local FrameTime = FrameTime
    local ExpDecayAngle = Glide.ExpDecayAngle

    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex > 1 then
            return BaseClass.GetSeatBoneManipulations( self, seatIndex )
        end

        local dt = FrameTime()
        local resting = self:GetVelocity():Length() < 50

        local thigh = DRIVER_POSE_DATA["ValveBiped.Bip01_L_Thigh"]
        local calf = DRIVER_POSE_DATA["ValveBiped.Bip01_L_Calf"]
        local foot = DRIVER_POSE_DATA["ValveBiped.Bip01_L_Foot"]

        thigh[1] = ExpDecayAngle( thigh[1], resting and -40 or -15, 5, dt )
        thigh[2] = ExpDecayAngle( thigh[2], resting and 50 or 12, 5, dt )

        calf[2] = ExpDecayAngle( calf[2], resting and -40 or 50, 5, dt )
        foot[2] = ExpDecayAngle( foot[2], resting and -20 or -50, 5, dt )
        foot[1] = ExpDecayAngle( foot[1], resting and 20 or 0, 5, dt )
        foot[3] = ExpDecayAngle( foot[3], resting and -20 or 0, 5, dt )

        return DRIVER_POSE_DATA
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.BurnoutForce = 30
    ENT.TiltForce = 500

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -12 ) )
    end

    function ENT:CreateFeatures()
		self:SetColor( Color( 255, 255, 255, 255 ) )
        self.switchBaseDelay = 0.25
        self:SetHeadlightColor( Vector( 1, 1, 1 ) )

        self:SetMaxSteerAngle( 30 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.5 )
        self:SetForwardTractionMax( 2600 )
        self:SetSideTractionMax( 2700 )
        self:SetSideTractionMultiplier( 30 )
        self:SetSideTractionMaxAng( 30 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 3000 )
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 400 )
        self:SetSpringDamper( 2000 )

        self:SetTransmissionEfficiency( 0.65 )
        self:SetDifferentialRatio( 0.5 )
        self:SetBrakePower( 2000 )

        self:SetMaxRPM( 8000 )
        self:SetMinRPMTorque( 1000 )
        self:SetMaxRPMTorque( 2000 )

        self:CreateSeat( Vector( -20, 0, 17 ), Angle( 0, -90, -20 ), Vector( 0, 60, 0 ), true )

        self:CreateWheel( Vector( 32, 0, 5 ), { steerMultiplier = 1 } )
        self:CreateWheel( Vector( -27, 0, 5 ) )

        for _, w in ipairs( self.wheels ) do
            Glide.HideEntity( w, true )
        end

        self:ChangeWheelRadius( 12 )
    end
end

