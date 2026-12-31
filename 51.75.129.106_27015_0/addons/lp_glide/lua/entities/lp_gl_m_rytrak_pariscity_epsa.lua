-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_rytrak_pariscity_epsa.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/rytrak/pariscity_epsa.mdl
    (MAN) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : lourd. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : MAN EPAN : 2 places en cabine (conducteur + passager) + poste de commande de l'échelle (pas de siège en nacelle : on s'y tient debout). Conduite allégée comme le CD2 (15/10), braquage 40° (empattement long). Caisse très légèrement abaissée (abaissé 10 au lieu de 12,6 auto).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "MAN"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/rytrak/pariscity_epsa.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 99.92, 53.22, 8.83 ), mz = 18.83, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 99.94, -53.75, 8.83 ), mz = 18.83, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -69.81, -46, 8.83 ), mz = 18.83, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -69.83, 45.47, 8.83 ), mz = 18.83, steer = 0 },
}
ENT.LPWheelRadius = 16.5  -- roues abaissées de 10 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "centre"
ENT.LPPosesHauteur = "milieu"

if CLIENT then
    ENT.CameraOffset = Vector( -348.75, 0, 170.14 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -129.1, 27.5, 7.3 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 161.3, -0.07, 40.83 ), angle = Angle(), width = 47.18 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 151.3, -0.07, 36.83 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 155.8, 30.47, 15.5 ) },
        { offset = Vector( 155.8, -30.6, 15.5 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 156.8, 33.47, 15.5 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 156.8, -33.6, 15.5 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -130.1, 37.1, 38.1 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -130.1, -37.23, 38.1 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -130.1, 37.1, 38.1 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -130.1, -37.23, 38.1 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -130.1, 39.6, 27.1 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -130.1, -39.73, 27.1 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -130.1, 37.9, 32.8 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -130.1, -38.03, 32.8 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 154.5, 38.87, 8.2 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 154.5, -39, 8.2 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "insurgent" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1800

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( 101.37, 25.73, 36.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( 101.37, 93.91, 10 ) },
        { pos = Vector( 106.37, -25.86, 36.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( 106.37, -94.04, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 12,
        SpringStrength = 1500,
        SpringDamper = 4200,
        BrakePower = 5000,
        ForwardTractionMax = 4600,
        SideTractionMultiplier = 18,
        SideTractionMaxAng = 25,
        MinRPMTorque = 6500,
        MaxRPMTorque = 7600,
        DifferentialRatio = 0.8,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.0,
        MaxSteerAngle = 40,
        CounterSteer = 0.3,

    }
end

