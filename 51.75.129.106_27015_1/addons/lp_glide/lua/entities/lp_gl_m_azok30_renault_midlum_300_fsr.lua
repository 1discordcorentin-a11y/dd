-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_azok30_renault_midlum_300_fsr.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/azok30/renault_midlum_300_fsr.mdl
    (Renault Midlum 300 FSR) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : lourd. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Renault Midlum 300 FSR (CD2 / secours routier, ~11 t réel) : allégé pour le jeu (moins pataud), plus de couple et de braquage. Roues : rayon du pneu visible (~23) et roues à leur place (l'abaissement automatique de 11,4 les enfonçait dans le sol et rehaussait la caisse). 15/10 : abaissé 0 trop bas, 11,4 trop haut → 5, puis 7,5 (légèrement plus haut).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Renault Midlum 300 FSR"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/azok30/renault_midlum_300_fsr.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 106.29, 57.73, 13.56 ), mz = 21.06, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 106.31, -57.73, 13.56 ), mz = 21.06, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -76.44, -52.76, 9.86 ), mz = 17.36, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -76.4, 52.76, 9.86 ), mz = 17.36, steer = 0 },
}
ENT.LPWheelRadius = 23  -- roues abaissées de 7.5 (lp_glide_hauteur pour régler)


if CLIENT then
    ENT.CameraOffset = Vector( -365.75, 0, 174.47 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -146.2, 33.2, 2 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 139.54, 0.02, 41.21 ), angle = Angle(), width = 53.7 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 129.54, 0.02, 37.21 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 165.3, 35.74, 17.2 ) },
        { offset = Vector( 165.3, -35.7, 17.2 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 166.3, 38.74, 17.2 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 166.3, -38.7, 17.2 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -172.1, 45.1, 82.4 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -172.1, -45.06, 82.4 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -172.1, 45.1, 82.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -172.1, -45.06, 82.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -172.1, 39.6, 82 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -172.1, -39.56, 82 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -172.1, 49.9, 82.2 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -172.1, -49.86, 82.2 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 161.8, 52.34, 17.8 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 161.8, -52.3, 17.8 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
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
        { pos = Vector( 105.44, 28.84, 30.78 ), ang = Angle( 0, 270, 0 ), exit = Vector( 105.44, 102.14, 10 ) },
        { pos = Vector( 110.44, -28.8, 30.78 ), ang = Angle( 0, 270, 0 ), exit = Vector( 110.44, -102.1, 10 ) },
        { pos = Vector( 67.44, 28.84, 31.78 ), ang = Angle( 0, 270, 0 ), exit = Vector( 67.44, 102.14, 10 ) },
        { pos = Vector( 67.44, -28.8, 31.78 ), ang = Angle( 0, 270, 0 ), exit = Vector( 67.44, -102.1, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 12,
        SpringStrength = 1500,
        SpringDamper = 4200,
        BrakePower = 5000,
        ForwardTractionMax = 4600,
        SideTractionMultiplier = 16,
        SideTractionMaxAng = 25,
        MinRPMTorque = 6500,
        MaxRPMTorque = 7600,
        DifferentialRatio = 0.8,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.0,
        MaxSteerAngle = 36,
        CounterSteer = 0.3,

    }
end

