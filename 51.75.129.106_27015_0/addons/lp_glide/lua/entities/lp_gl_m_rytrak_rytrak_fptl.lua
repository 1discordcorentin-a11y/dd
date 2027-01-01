-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_rytrak_rytrak_fptl.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/rytrak/rytrak_fptl.mdl
    (FPTL) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : utilitaire. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : FPTL (Renault Midlum, Rytrak, Workshop 1996569349) : remplace le FA au garage pompier (06/12). Rayon mesuré sur le maillage (centre de roue 16,8 au-dessus du bas du pneu -0,9 -> 17,7). Moteur et suspension repris du FA (porteur chargé, même auteur). Cabine double (toit jusqu'à x 20, caisse derrière) : 5 places, conducteur + passager avant et banquette de 3 (les places estimées derrière x 20 tombaient dans la citerne).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "FPTL"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/rytrak/rytrak_fptl.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 84.28, 59.63, 8.41 ), mz = 16.81, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 84.28, -42.5, 8.41 ), mz = 16.81, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -48.13, -42.5, 8.41 ), mz = 16.81, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -48.13, 59.63, 8.41 ), mz = 16.81, steer = 0 },
}
ENT.LPWheelRadius = 17.7  -- roues abaissées de 8.4 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "centre"

if CLIENT then
    ENT.CameraOffset = Vector( -303.7, 0, 153.68 )

    ENT.ExhaustOffsets = {
        { pos = Vector( -121.62, -19.88, 8.4 ) }, -- estimé
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 107.78, 7.6, 38.81 ), angle = Angle(), width = 43.96 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 97.78, 7.6, 34.81 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : estimé ; feux arrière : estimé ; recul : estimé ; clignotants : estimé / estimé
    ENT.Headlights = {
        { offset = Vector( 133.78, 46.55, 49.02 ) },
        { offset = Vector( 133.78, -31.35, 49.02 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 134.78, 49.55, 49.02 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 134.78, -34.35, 49.02 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -127.62, 49.55, 41.22 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -127.62, -34.35, 41.22 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -127.62, 49.55, 41.22 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -127.62, -34.35, 41.22 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -127.62, 43.55, 38.22 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -127.62, -28.35, 38.22 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -126.62, 52.55, 41.22 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -126.62, -37.35, 41.22 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 131.78, 52.55, 49.02 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 131.78, -37.35, 49.02 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "speedo" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1500

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( 84.17, 32.48, 31.9 ), ang = Angle( 0, 270, 0 ), exit = Vector( 84.17, 97.55, 10 ) },
        { pos = Vector( 84.17, -17.28, 31.9 ), ang = Angle( 0, 270, 0 ), exit = Vector( 84.17, -82.35, 10 ) },
        { pos = Vector( 46.17, 32.48, 32.9 ), ang = Angle( 0, 270, 0 ), exit = Vector( 46.17, 97.55, 10 ) },
        { pos = Vector( 46.17, 7.6, 32.9 ), ang = Angle( 0, 270, 0 ), exit = Vector( 46.17, 97.55, 10 ) },
        { pos = Vector( 46.17, -17.28, 32.9 ), ang = Angle( 0, 270, 0 ), exit = Vector( 46.17, -82.35, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 10,
        SpringStrength = 1500,
        SpringDamper = 4200,
        BrakePower = 3800,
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

