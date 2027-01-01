-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_dannio_duster18.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/dannio/duster18.mdl
    (Dacia Duster 2018) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : suv. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Dacia Duster II (VLR BSPP) : feux relevés en jeu (15/10). 15/10 : roues en mode « axe » (roues de travers en braquant).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Dacia Duster 2018"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/dannio/duster18.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 66.05, 48.07, 19.36 ), steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 66.06, -48.07, 19.36 ), steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -68.12, -48.07, 19.36 ), steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -68.09, 48.07, 19.36 ), steer = 0 },
}
ENT.LPWheelRadius = 16.8
ENT.LPWheelMode = "axe"

if CLIENT then
    ENT.CameraOffset = Vector( -281.19, 0, 122.08 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -106.1, 21.1, 19.3 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 80.94, 0, 41.36 ), angle = Angle(), width = 40.54 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 70.94, 0, 37.36 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 97.6, 24.8, 37.5 ) },
        { offset = Vector( 97.6, -24.8, 37.5 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 98.6, 27.8, 37.5 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 98.6, -27.8, 37.5 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -103.2, 31.5, 53.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -103.2, -31.5, 53.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -103.2, 31.5, 53.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -103.2, -31.5, 53.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -103, 33.7, 50.7 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -103, -33.7, 50.7 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -102, 36.1, 50 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -102, -36.1, 50 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 91.8, 34.4, 40.6 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 91.8, -34.4, 40.6 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "police_cruiser" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1050

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -4.62, 16.77, 20.81 ), ang = Angle( 0, 270, 0 ), exit = Vector( -4.62, 85.67, 10 ) },
        { pos = Vector( 0.38, -16.77, 20.81 ), ang = Angle( 0, 270, 0 ), exit = Vector( 0.38, -85.67, 10 ) },
        { pos = Vector( -42.62, 16.77, 21.81 ), ang = Angle( 0, 270, 0 ), exit = Vector( -42.62, 85.67, 10 ) },
        { pos = Vector( -42.62, -16.77, 21.81 ), ang = Angle( 0, 270, 0 ), exit = Vector( -42.62, -85.67, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 10,
        SpringStrength = 850,
        SpringDamper = 2800,
        BrakePower = 3000,
        ForwardTractionMax = 2800,
        SideTractionMultiplier = 20,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4000,
        MaxRPMTorque = 4800,
        DifferentialRatio = 0.62,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.0,
        MaxSteerAngle = 34,
        CounterSteer = 0.3,

    }
end

