-- oink.industries
-- lua source: addons/bspp_bea/lua/entities/bspp_bea_scania.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car"
ENT.PrintName = "BEA Scania P360"
ENT.Author = "Serveur L4P1N3X - 3D"

ENT.GlideCategory = "BSPP"
ENT.ChassisModel = "models/bspp_bea/bea.mdl"
ENT.MaxChassisHealth = 2000
ENT.CanSwitchSiren = false

AddCSLuaFile( "bspp_bea/bras_sh.lua" )
AddCSLuaFile( "bspp_bea/bras_cl.lua" )
include( "bspp_bea/bras_sh.lua" )

if SERVER then
    include( "bspp_bea/bras_sv.lua" )
else
    include( "bspp_bea/bras_cl.lua" )
end

function ENT:GetFirstPersonOffset( seatIndex, localEyePos )
    if seatIndex == 1 then return Vector( 152, 25.8, 30 ) end
    if seatIndex == 2 then return Vector( 152, -25.8, 30 ) end

    return seatIndex > 2 and self.YeuxBras and self:YeuxBras( seatIndex ) or localEyePos
end

if CLIENT then
    ENT.StartSound = "Glide.Engine.TruckStart"
    ENT.ExhaustPopSound = ""
    ENT.StartedSound = "glide/engines/start_tail_truck.wav"
    ENT.StoppedSound = "glide/engines/shut_down_truck_1.wav"
    ENT.HornSound = "bspp_bea/klaxon.wav"

    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.BrakeLoopSound = "glide/wheels/rig_brake_disc_1.wav"
    ENT.BrakeReleaseSound = "glide/wheels/rig_brake_release.wav"
    ENT.BrakeSqueakSound = "Glide.Brakes.Squeak"

    ENT.ExhaustAlpha = 80
    ENT.ExhaustOffsets = {
        { pos = Vector( 116, 48, -42 ), angle = Angle( 0, 90, 0 ) }
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 205, 0, -8 ), width = 60 }
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 198, 0, -4 ), angle = Angle( 90, 0, 0 ) }
    }

    ENT.Headlights = {
        { offset = Vector( 200, 37, -22 ) },
        { offset = Vector( 200, -37, -22 ) }
    }

    local ORANGE = Glide.DEFAULT_TURN_SIGNAL_COLOR
    local AVANT, ARRIERE = Vector( 1, 0, 0 ), Vector( -1, 0, 0 )

    ENT.LightSprites = {}

    for _, cote in ipairs( { 1, -1 } ) do
        local clignotant = cote == 1 and "signal_left" or "signal_right"
        local flanc = Vector( 0, cote, 0 )

        table.Add( ENT.LightSprites, {
            { type = "headlight", offset = Vector( 194, 37 * cote, -22.5 ), dir = AVANT, size = 26 },
            { type = "headlight", offset = Vector( 197, 30.6 * cote, -31 ), dir = AVANT, size = 14 },
            { type = "taillight", offset = Vector( -205, 42.8 * cote, -20.5 ), dir = ARRIERE, size = 14 },
            { type = "brake", offset = Vector( -205, 42.8 * cote, -2.8 ), dir = ARRIERE, size = 22 },
            { type = "reverse", offset = Vector( -205, 42.8 * cote, -14.6 ), dir = ARRIERE, size = 18 },
            { type = clignotant, offset = Vector( -205, 42.8 * cote, -8.7 ), dir = ARRIERE, size = 20, color = ORANGE },
            { type = clignotant, offset = Vector( 191.5, 41.4 * cote, -21.9 ), dir = AVANT, size = 18, color = ORANGE },
            { type = clignotant, offset = Vector( 172.7, 46.6 * cote, -26.9 ), dir = flanc, size = 10, color = ORANGE }
        } )
    end

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 180, 0, -10 )
        stream:LoadPreset( "hauler" )
    end

    local TOURS_VOLANT = 400
    local angleVolant = Angle()

    function ENT:OnUpdateAnimations()
        if not self.osVolant then
            self.osVolant = self:LookupBone( "volant" )
            if not self.osVolant then return end
        end

        angleVolant[2] = -self:GetSteering() * TOURS_VOLANT
        self:ManipulateBoneAngles( self.osVolant, angleVolant, false )
        self:PenserBras()
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 62 )
    ENT.ChassisMass = 6000
    ENT.IsHeavyVehicle = true

    ENT.SuspensionHeavySound = "Glide.Suspension.CompressTruck"
    ENT.SuspensionDownSound = "Glide.Suspension.Stress"

    ENT.BurnoutForce = 10
    ENT.UnflipForce = 4

    ENT.AngularDrag = Vector( -4, -1, -5 )
    ENT.AirControlForce = Vector( 0.1, 0.05, 0.1 )
    ENT.AirMaxAngularVelocity = Vector( 100, 100, 150 )

    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 0, subModelId = 1 },
        { type = "brake", bodyGroupId = 1, subModelId = 1 },
        { type = "reverse", bodyGroupId = 2, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 4, subModelId = 1 }
    }

    function ENT:GetSpawnColor()
        return Color( 255, 255, 255 )
    end

    function ENT:GetGears()
        return {
            [-1] = 10,
            [0] = 0,
            [1] = 12,
            [2] = 7.5,
            [3] = 5.2,
            [4] = 4,
            [5] = 3.3,
            [6] = 2.4
        }
    end

    local HAUTEUR_SOL = 55
    local SOUS_CAMION = Vector( 0, 0, 90 )

    function ENT:DegagerDuSol()
        local pos = self:GetPos()
        local sol = util.TraceLine( {
            start = pos + SOUS_CAMION,
            endpos = pos - SOUS_CAMION,
            mask = MASK_SOLID_BRUSHONLY
        } )

        if not sol.Hit or sol.StartSolid or pos[3] - sol.HitPos[3] >= HAUTEUR_SOL - 5 then return end

        self:SetPos( sol.HitPos + self.SpawnPositionOffset )
    end

    function ENT:CreateFeatures()
        self:DegagerDuSol()
        self.engineBrakeTorque = 5500
        self.switchBaseDelay = 0.7

        self:SetSuspensionLength( 14 )
        self:SetSpringStrength( 2300 )
        self:SetSpringDamper( 9000 )

        self:SetSideTractionMultiplier( 135 )
        self:SetForwardTractionMax( 9000 )
        self:SetSideTractionMax( 6000 )
        self:SetSideTractionMin( 4500 )

        self:SetDifferentialRatio( 0.32 )
        self:SetPowerDistribution( -1 )

        self:SetMinRPM( 600 )
        self:SetMaxRPM( 3800 )
        self:SetMinRPMTorque( 8500 )
        self:SetMaxRPMTorque( 9500 )

        self:SetBrakePower( 8500 )
        self:SetMaxSteerAngle( 42 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.4 )
        self:SetCounterSteer( 0.2 )

        self:CreateSeat( Vector( 142, 26.3, -10 ), Angle( 0, 270, 0 ), Vector( 150, 95, -20 ), true )
        self:CreateSeat( Vector( 142, -25.6, -10 ), Angle( 0, 270, 0 ), Vector( 150, -95, -20 ), true )
        self:CreerBras()

        local HAUTEUR = -25

        for _, cote in ipairs( { 1, -1 } ) do
            local angle = Angle( 0, cote == 1 and 0 or 180, 0 )

            self:CreateWheel( Vector( 149.4, 37.8 * cote, HAUTEUR ), {
                model = "models/bspp_bea/roue_av.mdl",
                modelAngle = angle,
                useModelSize = true,
                steerMultiplier = 1
            } )

            for _, x in ipairs( { -51.2, -104.6 } ) do
                self:CreateWheel( Vector( x, 43.4 * cote, HAUTEUR ), {
                    model = "models/bspp_bea/roue_ar.mdl",
                    modelAngle = angle,
                    useModelSize = true
                } )
            end
        end
    end
end

