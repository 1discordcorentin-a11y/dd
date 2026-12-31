-- oink.industries
-- lua source: lua/entities/gtav_ped_cycles_bmx.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_motorcycle"
ENT.PrintName = "PED Cycles BMX"
ENT.GlideCategory = "GTA V - Motorcycles/Cycles"
ENT.ChassisModel = "models/glide/gtav/ped_cycles_bmx/ped_cycles_bmx.mdl"
ENT.ExplosionGibs = { "models/glide/gtav/ped_cycles_bmx/ped_cycles_bmx.mdl" }
ENT.Author = "Rockstar Games, Exidnost"
ENT.IconOverride = "gui/gtav/ped_cycles_bmx.png"
DEFINE_BASECLASS( "base_glide_motorcycle" )

ENT.CanSwitchHeadlights = false
ENT.CanSwitchTurnSignals = false

function ENT:GetFirstPersonOffset( _, localEyePos )
    return localEyePos
end

if CLIENT then
    ENT.CameraOffset = Vector( -170, 0, 55 )
    ENT.StartSound = ""
    ENT.StartedSound = ""
    ENT.StoppedSound = ""
    ENT.HornSound = "glide/horns/cycle_horn_1.wav"
    ENT.BrakeLoopSound = ""
    ENT.BrakeReleaseSound = ""
    ENT.BrakeSqueakSound = ""
    ENT.ExhaustPopSound = ""
    ENT.WheelSkidmarkScale = 0.15

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 5, 0, 0 )
        stream:LoadPreset( "bmx" )
    end

    local POSE_DATA = {
        ["ValveBiped.Bip01_L_Thigh"] = Angle( -5, -25, 0 ),
        ["ValveBiped.Bip01_L_Calf"] = Angle( -8, 30, 25 ),
        ["ValveBiped.Bip01_R_Thigh"] = Angle( 5, -25, 0 ),
        ["ValveBiped.Bip01_R_Calf"] = Angle( 8, 30, -25 )
    }

    local DRIVER_POSE_DATA = {
        ["ValveBiped.Bip01_L_UpperArm"] = Angle( -17, -10, -10 ),
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( 17, -10, 10 ),

        ["ValveBiped.Bip01_L_Forearm"] = Angle( 20, 20, -20 ),
        ["ValveBiped.Bip01_R_Forearm"] = Angle( -20, 20, 20 ),

        ["ValveBiped.Bip01_L_Thigh"] = Angle( -0, 4, 0 ),
        ["ValveBiped.Bip01_L_Calf"] = Angle( -15, 40, -5 ),
        ["ValveBiped.Bip01_L_Foot"] = Angle( 0, -20, 0 ),

        ["ValveBiped.Bip01_R_Thigh"] = Angle( 0, -4, -0 ),
        ["ValveBiped.Bip01_R_Calf"] = Angle( 15, 40, 5 ),
        ["ValveBiped.Bip01_R_Foot"] = Angle( 0, -20, 0 ),
    }

    function ENT:OnActivateMisc()
        BaseClass.OnActivateMisc( self )

        self.frontBoneId = self:LookupBone( "wheel_f" )
        self.rearBoneId = self:LookupBone( "wheel_r" )

        -- Pedals
        self.crankBoneId = self:LookupBone( "crank" )
        self.pedalRBoneId = self:LookupBone( "pedal_r" )
        self.pedalLBoneId = self:LookupBone( "pedal_l" )

        self.crankAngle = 0
        self.lastRearSpin = self:GetWheelSpin( 2 )
    end

    function ENT:OnLocalPlayerEnter( seatIndex )
        BaseClass.OnLocalPlayerEnter( self, seatIndex )

        if seatIndex ~= 1 then return end

        self.crankAngle = 0
        self.lastRearSpin = self:GetWheelSpin( 2 )
    end


    local AngleDifference = math.AngleDifference
    local spinAng = Angle()

    local CRANK_GEAR_RATIO = 0.3

    local THIGH_SWING_AXIS = 2
    local CALF_BEND_AXIS = 2

    local THIGH_0_L = -20
    local THIGH_90_L = -30
    local THIGH_180_L = 10
    local THIGH_270_L = 15
    local THIGH_0_R = -20
    local THIGH_90_R = -30
    local THIGH_180_R = 10
    local THIGH_270_R = 15
    local THIGH_PHASE = 90

    local CALF_0_L = 90
    local CALF_90_L = 60
    local CALF_180_L = 20
    local CALF_270_L = 50
    local CALF_0_R = 90
    local CALF_90_R = 60
    local CALF_180_R = 20
    local CALF_270_R = 50
    local CALF_PHASE = 0

    local function GetCyclicKey( keys, idx )
        return keys[ ( idx % 4 ) + 1 ]
    end

    local function Interpolate4Key( crankAngle, phase, k0, k90, k180, k270 )
        local keys = { k0, k90, k180, k270 }
        local angle = ( crankAngle + phase ) % 360
        local segment = math.floor( angle / 90 )
        local t = ( angle % 90 ) / 90

        local p0 = GetCyclicKey( keys, segment - 1 )
        local p1 = GetCyclicKey( keys, segment )
        local p2 = GetCyclicKey( keys, segment + 1 )
        local p3 = GetCyclicKey( keys, segment + 2 )

        local t2 = t * t
        local t3 = t2 * t

        return 0.5 * (
            ( 2 * p1 ) +
            ( -p0 + p2 ) * t +
            ( 2 * p0 - 5 * p1 + 4 * p2 - p3 ) * t2 +
            ( -p0 + 3 * p1 - 3 * p2 + p3 ) * t3
        )
    end

    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex > 1 then
            return POSE_DATA
        end

        local lThigh = DRIVER_POSE_DATA["ValveBiped.Bip01_L_Thigh"]
        local lCalf = DRIVER_POSE_DATA["ValveBiped.Bip01_L_Calf"]

        local rThigh = DRIVER_POSE_DATA["ValveBiped.Bip01_R_Thigh"]
        local rCalf = DRIVER_POSE_DATA["ValveBiped.Bip01_R_Calf"]

        lThigh[THIGH_SWING_AXIS] = Interpolate4Key( self.crankAngle, THIGH_PHASE, THIGH_0_L, THIGH_90_L, THIGH_180_L, THIGH_270_L )
        lCalf[CALF_BEND_AXIS] = Interpolate4Key( self.crankAngle, CALF_PHASE, CALF_0_L, CALF_90_L, CALF_180_L, CALF_270_L )

        rThigh[THIGH_SWING_AXIS] = Interpolate4Key( self.crankAngle + 180, THIGH_PHASE, THIGH_0_R, THIGH_90_R, THIGH_180_R, THIGH_270_R )
        rCalf[CALF_BEND_AXIS] = Interpolate4Key( self.crankAngle + 180, CALF_PHASE, CALF_0_R, CALF_90_R, CALF_180_R, CALF_270_R )

        return DRIVER_POSE_DATA
    end
	
	    function ENT:OnUpdateAnimations()

        BaseClass.OnUpdateAnimations( self )
        self:InvalidateBoneCache()

        if not self.frontBoneId then return end

        spinAng[3] = self:GetWheelSpin( 1 )
        self:ManipulateBoneAngles( self.frontBoneId, spinAng, false )

        spinAng[3] = self:GetWheelSpin( 2 )
        self:ManipulateBoneAngles( self.rearBoneId, spinAng, false )

        if self.crankBoneId then

            local newRearSpin = self:GetWheelSpin( 2 )
            local delta = AngleDifference( newRearSpin, self.lastRearSpin )
            self.lastRearSpin = newRearSpin

            self.crankAngle = ( self.crankAngle + delta * CRANK_GEAR_RATIO ) % 360

            spinAng[3] = self.crankAngle
            self:ManipulateBoneAngles( self.crankBoneId, spinAng, false )

            if self.pedalRBoneId then
                spinAng[3] = -self.crankAngle
                self:ManipulateBoneAngles( self.pedalRBoneId, spinAng, false )
            end

            if self.pedalLBoneId then
                spinAng[3] = -self.crankAngle + 180
                self:ManipulateBoneAngles( self.pedalLBoneId, spinAng, false )
            end
        end

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()
    end

end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 30 )
    ENT.StartupTime = 0.05
    ENT.ChassisMass = 200
    ENT.BurnoutForce = 10
    ENT.WheelieForce = 800
    ENT.SuspensionHeavySound = ""
    ENT.SuspensionDownSound = ""
    ENT.SuspensionUpSound =    ""
	
    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -10 ) )
    end

    function ENT:OnTakeDamage() end

    function ENT:GetGears()
        return {
            [-1] = 1.5,
            [0] = 0,
            [1] = 1.5,
        }
    end

    function ENT:CreateFeatures()
        local randomSkin = math.random(0, 1)
        self:SetSkin(randomSkin)

        self:SetBrakePower( 1000 )
        self:SetMaxSteerAngle( 30 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 1200 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.5 )

        self:SetTransmissionEfficiency( 0.5 )
        self:SetDifferentialRatio( 0.5 )

        self:SetMinRPM( 1000 )
        self:SetMaxRPM( 2000 )
        self:SetMinRPMTorque( 1000 )
        self:SetMaxRPMTorque( 1000 )

        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 3000 )
        self:SetSuspensionLength( 8 )

        self:CreateSeat( Vector( -21, 0, 16 ), Angle( 0, 270, -29 ), Vector( 0, 60, 0 ), true )

        -- Front
        self:CreateWheel( Vector( 23, 0, 2 ), {
            steerMultiplier = 1
        } )

        -- Rear
        self:CreateWheel( Vector( -23, 0, 2 ) )

        for _, w in ipairs( self.wheels ) do
            Glide.HideEntity( w, true )
        end

        self:ChangeWheelRadius( 12 )
    end
end
