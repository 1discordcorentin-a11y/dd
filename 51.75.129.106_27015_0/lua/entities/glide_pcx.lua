-- oink.industries
-- lua source: lua/entities/glide_pcx.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_motorcycle" 
ENT.PrintName = "Honda Pcx"
ENT.GlideCategory = "Tcars"
ENT.ChassisModel = "models/glide/hondapcx.mdl"
ENT.ExplosionGibs = { "models/glide/hondapcx.mdl" }
ENT.Author = "Travis"
ENT.IconOverride = "materials/gui/glide/pcx/pcx.png"

DEFINE_BASECLASS( "base_glide_motorcycle" )

-- Override the default first person offset for all seats
function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[3] = localEyePos[3] - -1.5
    return localEyePos
end

if CLIENT then

    local speedometerPos = Vector(21.6, 0, 28.8)
    local speedometerAng = Angle(0, -90, 53)


    function ENT:DrawSpeedometer()
        if not self:GetEngineState() or self:GetEngineState() == 0 then return end

        local speed = math.floor(self:GetVelocity():Length() * 0.06858)

        local pos = self:LocalToWorld(speedometerPos)
        local ang = self:LocalToWorldAngles(speedometerAng)

        cam.Start3D2D(pos, ang, 0.03)
            draw.SimpleText(speed .. "", "DermaLarge", 0, 0, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end

    function ENT:DrawTranslucent()
        self:DrawModel()
        self:DrawSpeedometer()
    end

    ENT.CameraOffset = Vector( -170, 0, 50 )

    ENT.EngineSmokeStrips = {
        { offset = Vector( -20, 10, 0 ), angle = Angle( 0, 90, 0 ), width = 15 },
        { offset = Vector( -20, -10, 0 ), angle = Angle( 0, -90, 0 ), width = 15 }

    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -17, 0, 0 ), angle = Angle( -45, 0, 0 ), scale = 0.8 }
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 33, -4, 15 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 33, 4, 15 ), dir = Vector( 1, 0, 0 ) },
        { type = "brake", offset = Vector( -38, 0, 20 ), dir = Vector( -1, 0, 0 ), size = 30 },
        { type = "brake", offset = Vector( -38, -5, 20 ), dir = Vector( -1, 0, 0 ), size = 30 },
        { type = "brake", offset = Vector( -38, 5, 20 ), dir = Vector( -1, 0, 0 ), size = 30 },
        { type = "brake", offset = Vector( -38, 0, 20 ), dir = Vector( -1, 0, 0 ), size = 30 },
        { type = "taillight", offset = Vector( -38, 0, 20 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -38, -5, 20 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -38, 5, 20 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_left", offset = Vector( 24 , 10 , 25 ), dir = Vector( 1, 0, 0 ), color = (Color(255,150,0)), size = 20 },
        { type = "signal_right", offset = Vector( 24 , -10 , 25 ), dir = Vector( 1, 0, 0 ), color = (Color(255,150,0)), size = 20 },
        { type = "signal_left", offset = Vector( -38 , 5 , 18 ), dir = Vector( -1, 0, 0 ), color = (Color(255,150,0)), size = 20 },
        { type = "signal_right", offset = Vector( -38 , -5 , 18 ), dir = Vector( -1, 0, 0 ), color = (Color(255,150,0)), size = 20 }
    }

    ENT.Headlights = {
        { offset = Vector( 33, 0, 13 ) }
    }

    ENT.ExhaustPopSound = ""
    ENT.StoppedSound = "glide/engines/shut_down_2.wav"

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "bati801" )
        stream.offset = Vector( 5, 0, 0 )
    end

    function ENT:OnActivateMisc()
        BaseClass.OnActivateMisc( self )

        self.frontBoneId = self:LookupBone( "wheel_f" )
        self.rearBoneId = self:LookupBone( "wheel_r" )
    end

    local Remap = math.Remap
    local spinAng = Angle()

    function ENT:OnUpdateAnimations()
        -- Call the base class' `OnUpdateAnimations`
        -- to automatically update the steering pose parameter.
        BaseClass.OnUpdateAnimations( self )

        -- Manually update the suspension pose parameters
        self:SetPoseParameter( "suspension_front", Remap( self:GetWheelOffset( 1 ), -9, 0, 0, 1.3 ) )
        self:SetPoseParameter( "suspension_rear", Remap( self:GetWheelOffset( 2 ), -9, 0, 0, 1 ) )
        self:InvalidateBoneCache()

        if not self.frontBoneId then return end

        -- The wheels are part of the model, so we have to
        -- rotate their bones to match the actual wheels.
        spinAng[3] = -self:GetWheelSpin( 1 )
        self:ManipulateBoneAngles( self.frontBoneId, spinAng, false )

        spinAng[3] = -self:GetWheelSpin( 2 )
        self:ManipulateBoneAngles( self.rearBoneId, spinAng, false )
    end

    local DRIVER_POSE_DATA = {
        ["ValveBiped.Bip01_Spine"] = Angle( 0, -10, 0 ),
        ["ValveBiped.Bip01_Spine1"] = Angle( 0, -10, 0 ),
        ["ValveBiped.Bip01_Spine2"] = Angle( 0, -10, 0 ),

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( 0, 20, 0 ),
        ["ValveBiped.Bip01_L_Forearm"] = Angle( 0, 7, -40 ),
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( 0, 20, 0 ),
        ["ValveBiped.Bip01_R_Forearm"] = Angle( 7, 0, 40 ),

        ["ValveBiped.Bip01_L_Thigh"] = Angle( 0, 0, 0 ),
        ["ValveBiped.Bip01_L_Calf"] = Angle( 0, -0, 0 ),
        ["ValveBiped.Bip01_R_Thigh"] = Angle( 0, -10, -15 ),
        ["ValveBiped.Bip01_R_Calf"] = Angle( 0, 10, -10 ),

        ["ValveBiped.Bip01_L_Foot"] = Angle( 0, 10, 0 ),
        ["ValveBiped.Bip01_R_Foot"] = Angle( 0, 10, 0 )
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

        thigh[1] = ExpDecayAngle( thigh[1], resting and -30 or -5, 5, dt )
        thigh[2] = ExpDecayAngle( thigh[2], resting and 50 or -7, 5, dt )
        thigh[3] = ExpDecayAngle( thigh[3], resting and -5 or 0, 5, dt )

        calf[1] = ExpDecayAngle( calf[1], resting and 5 or 0, 5, dt )
        calf[2] = ExpDecayAngle( calf[2], resting and -40 or 0, 5, dt )

        return DRIVER_POSE_DATA
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 0 )
    ENT.StartupTime = 0.3
    ENT.BurnoutForce = 50
    ENT.TiltForce = 700

    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "headlight", bodyGroupId = 6, subModelId = 1 },
        { type = "brake_or_taillight", bodyGroupId = 2, subModelId = 1 },
    }

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end
	
	function ENT:GetGears() -- gears
    return {
	
	-- higher = shorter
	
        [-1] = 800, -- Reverse
        [0] = 0, -- Neutral (this number has no effect)
        [1] = 1.9,
		
        }
    end

    function ENT:CreateFeatures()
        self:SetHeadlightColor( Vector( 1, 1, 1 ) )

        self:SetSteerConeMaxAngle( 0.5 )
        self:SetForwardTractionMax( 2400 )
        self:SetSideTractionMax( 2700 )

        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 700 )
        self:SetSpringDamper( 1500 )

        self:SetTransmissionEfficiency( 0.3 )
        self:SetDifferentialRatio( 1 )
        self:SetBrakePower( 2700 )

        self:SetMaxRPM( 10000 )
        self:SetMinRPMTorque( 1600 )
        self:SetMaxRPMTorque( 2300 )

        self:CreateSeat( Vector( -24, 0, 17 ), Angle( 0, 270, -35 ), Vector( 0, 60, 0 ), true )
        self:CreateSeat( Vector( -33, 0, 17 ), Angle( 0, 270, -5 ), Vector( 0, -60, 0 ), true )

        self:CreateWheel( Vector( 30, -0, 5 ), { steerMultiplier = 1 } ) -- Front
        self:CreateWheel( Vector( -30, 0, 5 ) ) -- Rear

        -- Since the model already has a visual representation
        -- for the wheels, hide the actual wheels.
        for _, w in ipairs( self.wheels ) do
            Glide.HideEntity( w, true )
        end

        self:ChangeWheelRadius( 15 )
    end
end

