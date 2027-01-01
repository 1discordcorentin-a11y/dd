-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_rytrak_rytrak_ccf.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/rytrak/rytrak_ccf.mdl
    (CCF) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : utilitaire. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : CCF Renault (camion-citerne feux de forêt) : conduite d'origine validée en jeu (15/10). Roues : rayon du pneu visible (~22) et roues à leur place dans les passages (l'abaissement automatique de 13,6 les sortait sous la caisse : camion trop haut). 15/10 : caisse un peu remontée (abaissé 3) et suspension plus ferme et amortie (piquait fort du nez au freinage).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "CCF"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/rytrak/rytrak_ccf.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 50.05, 38.21, 15.53 ), mz = 18.53, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 50.06, -39.15, 15.53 ), mz = 18.53, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -63.31, -39.15, 15.53 ), mz = 18.53, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -63.28, 38.21, 15.53 ), mz = 18.53, steer = 0 },
}
ENT.LPWheelRadius = 22  -- roues abaissées de 3 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "centre"


if CLIENT then
    ENT.CameraOffset = Vector( -290.48, 0, 146.58 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -130.2, 30.7, 18 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 80.5, -0.18, 40.53 ), angle = Angle(), width = 36.48 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 70.5, -0.18, 36.53 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 101.8, 26.35, 24.3 ) },
        { offset = Vector( 101.8, -26.7, 24.3 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 102.8, 29.35, 24.3 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 102.8, -29.7, 24.3 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -131.2, 28.2, 23.2 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -131.2, -28.55, 23.2 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -131.2, 28.2, 23.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -131.2, -28.55, 23.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -131.2, 24.5, 23.5 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -131.2, -24.85, 23.5 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -131.2, 31.4, 23.1 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -131.2, -31.75, 23.1 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 102.3, 36.75, 25.9 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 102.3, -37.1, 25.9 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "speedo" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1300

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( 53, 22.52, 37.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( 53, 80.43, 10 ) },
        { pos = Vector( 58, -22.87, 37.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( 58, -80.78, 10 ) },
        { pos = Vector( 15, 22.52, 38.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( 15, 80.43, 10 ) },
        { pos = Vector( 15, -22.87, 38.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( 15, -80.78, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 10,
        SpringStrength = 1500,
        SpringDamper = 4200,
        BrakePower = 3200,
        ForwardTractionMax = 3000,
        SideTractionMultiplier = 18,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4200,
        MaxRPMTorque = 5000,
        DifferentialRatio = 0.68,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.5,
        MaxSteerAngle = 33,
        CounterSteer = 0.3,

    }
end

