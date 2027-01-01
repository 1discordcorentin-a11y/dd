-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_rytrak_landgrimp.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/rytrak/landgrimp.mdl
    (VIMP) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : utilitaire. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : VIMP Land Rover Defender (GRIMP BSPP, 4x4, ~2,5 t, haut et court) : 4 roues motrices, suspension de tout-terrain, roulis amorti ; axe du véhicule à y = 0 (boîte décentrée : passager au milieu) ; roues moins sorties (abaissé 3 au lieu de 5,6 auto) (15/10, sans relevé en jeu). 15/10 : 4 places (5 et 6 retirées), conduite plus posée (plus lourd, ressorts fermes, roulis et lacet mieux amortis, 4x4 à dominante arrière, braquage 36°), feux relevés. Places arrière avancées de 6 (on était dans le dossier).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "VIMP"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/rytrak/landgrimp.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 72.36, 45.16, 7.55 ), mz = 10.55, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 72.38, -45.16, 7.55 ), mz = 10.55, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -66.12, -45.16, 7.55 ), mz = 10.55, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -66.09, 45.16, 7.55 ), mz = 10.55, steer = 0 },
}
ENT.LPWheelRadius = 17.8  -- roues abaissées de 3 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "centre"
ENT.AngularDrag = Vector( -8, -0.5, -4 )

if CLIENT then
    ENT.CameraOffset = Vector( -277.73, 0, 140.02 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -106.5, 18.1, 10.2 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 74.02, 0, 32.55 ), angle = Angle(), width = 36.59 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 64.02, 0, 28.55 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 98.9, 20.7, 30.6 ) },
        { offset = Vector( 98.9, -20.7, 30.6 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 99.9, 23.7, 30.6 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 99.9, -23.7, 30.6 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -107.5, 33.2, 24.6 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -107.5, -33.2, 24.6 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -107.5, 33.2, 24.6 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -107.5, -33.2, 24.6 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -107.5, 32.9, 36.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -107.5, -32.9, 36.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -107.5, 32.9, 30.5 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -107.5, -32.9, 30.5 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 102.9, 31.5, 26.3 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 102.9, -31.5, 26.3 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "speedo" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1350

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -2.58, 20.28, 13.25 ), ang = Angle( 0, 270, 0 ), exit = Vector( -2.58, 80.74, 10 ) },
        { pos = Vector( 2.42, -20.28, 13.25 ), ang = Angle( 0, 270, 0 ), exit = Vector( 2.42, -80.74, 10 ) },
        { pos = Vector( -34.58, 20.28, 14.25 ), ang = Angle( 0, 270, 0 ), exit = Vector( -34.58, 80.74, 10 ) },
        { pos = Vector( -34.58, -20.28, 14.25 ), ang = Angle( 0, 270, 0 ), exit = Vector( -34.58, -80.74, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 12,
        SpringStrength = 1350,
        SpringDamper = 3900,
        BrakePower = 4300,
        ForwardTractionMax = 3500,
        SideTractionMultiplier = 16,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4800,
        MaxRPMTorque = 5600,
        DifferentialRatio = 0.68,
        TransmissionEfficiency = 0.8,
        PowerDistribution = -0.2,
        MaxSteerAngle = 36,
        CounterSteer = 0.3,
        MaxRPM = 4500,
        TurboCharged = true,
        SideTractionMax = 3400,
        SideTractionMin = 1300,
    }
end

