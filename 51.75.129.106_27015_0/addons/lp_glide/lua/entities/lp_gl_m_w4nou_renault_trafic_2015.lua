-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_w4nou_renault_trafic_2015.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/w4nou/renault_trafic_2015.mdl
    (Renault Trafic 2015, W4nou) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : utilitaire. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Renault Trafic III phase 2 (W4nou, 2015, 2.0 dCi ~145 ch, ~1,9 t, traction) : fourgon compact, plus vif qu'un Master, sous-vireur rassurant ; roulis amorti. Réglages repris du Trafic III Rytrak (16/12). Roues en mode « pose » comme le Master 2020 W4nou (à repasser en « centre » si les roues ne tournent pas). 16/12 (3) : caisse trop basse (« on dirait qu'il est chargé ») → roues abaissées de 6 (caisse remontée d'autant), ressorts 1000 → 1150, course 9 → 10 (comme le Master W4nou).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Renault Trafic 2015"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/w4nou/renault_trafic_2015.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 80.61, 44.51, 12.95 ), mz = 16.45, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 80.63, -44.7, 12.95 ), mz = 16.45, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -64.06, -43.33, 13.16 ), mz = 16.66, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -64.03, 43.14, 13.16 ), mz = 16.66, steer = 0 },
}
ENT.LPWheelRadius = 15  -- roues abaissées de 3,5 (17/12 : 6 → 3,5, caisse un peu trop haute ; lp_glide_hauteur pour régler)
ENT.AngularDrag = Vector( -5, -0.5, -3 )
ENT.LPWheelMode = "pose"

if CLIENT then
    ENT.CameraOffset = Vector( -285.75, 0, 136.83 )

    ENT.ExhaustOffsets = {
        { pos = Vector( -101.07, -26.31, 8.28 ) }, -- estimé
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 92.44, -0.09, 38.55 ), angle = Angle(), width = 41.95 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 82.44, -0.09, 34.55 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : estimé ; feux arrière : estimé ; recul : estimé ; clignotants : estimé / estimé
    ENT.Headlights = {
        { offset = Vector( 118.44, 36.34, 46.5 ) },
        { offset = Vector( 118.44, -36.53, 46.5 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 119.44, 39.34, 46.5 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 119.44, -39.53, 46.5 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -107.07, 39.34, 39.24 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -107.07, -39.53, 39.24 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -107.07, 39.34, 39.24 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -107.07, -39.53, 39.24 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -107.07, 33.34, 36.24 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -107.07, -33.53, 36.24 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -106.07, 42.34, 39.24 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -106.07, -42.53, 39.24 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 116.44, 42.34, 46.5 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 116.44, -42.53, 46.5 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "speedo" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1200

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( 23.42, 18.45, 32.28 ), ang = Angle( 0, 270, 0 ), exit = Vector( 23.42, 87.34, 10 ) },
        { pos = Vector( 28.42, -18.64, 32.28 ), ang = Angle( 0, 270, 0 ), exit = Vector( 28.42, -87.53, 10 ) },
        { pos = Vector( -14.58, 18.45, 33.28 ), ang = Angle( 0, 270, 0 ), exit = Vector( -14.58, 87.34, 10 ) },
        { pos = Vector( -14.58, -18.64, 33.28 ), ang = Angle( 0, 270, 0 ), exit = Vector( -14.58, -87.53, 10 ) },
        { pos = Vector( -46.58, 18.45, 33.28 ), ang = Angle( 0, 270, 0 ), exit = Vector( -46.58, 87.34, 10 ) },
        { pos = Vector( -46.58, -18.64, 33.28 ), ang = Angle( 0, 270, 0 ), exit = Vector( -46.58, -87.53, 10 ) },
        { pos = Vector( -78.58, 18.45, 33.28 ), ang = Angle( 0, 270, 0 ), exit = Vector( -78.58, 87.34, 10 ) },
        { pos = Vector( -78.58, -18.64, 33.28 ), ang = Angle( 0, 270, 0 ), exit = Vector( -78.58, -87.53, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 10,
        SpringStrength = 1150,
        SpringDamper = 3000,
        BrakePower = 4000,
        ForwardTractionMax = 3000,
        SideTractionMultiplier = 17,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4000,
        MaxRPMTorque = 4700,
        DifferentialRatio = 0.68,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.6,
        MaxSteerAngle = 34,
        CounterSteer = 0.3,
        MaxRPM = 4300,
        TurboCharged = true,
        SideTractionMax = 3500,
        SideTractionMin = 1400,
    }
end

