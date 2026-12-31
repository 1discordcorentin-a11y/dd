-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_toyota_landcruiser_200_2013_black.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/crsk_autos/toyota/landcruiser_200_2013_black.mdl
    (Toyota Land Cruiser 200 '13 Black Edition) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : suv. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Toyota Land Cruiser 200 (V8 4.5 D-4D ~270 ch, ~2,7 t, 4x4 permanent 40/60, suspension souple) : gros 4x4 confortable, roulis présent mais stable.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Toyota Land Cruiser 200 '13 Black Edition"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/crsk_autos/toyota/landcruiser_200_2013_black.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "Koleso_FL", att = "wheel_fl", pos = Vector( 82.46, 49.82, 21.63 ), mz = 24.63, steer = 1 },
    { bone = "Koleso_FR", att = "wheel_fr", pos = Vector( 82.59, -50.13, 21.77 ), mz = 24.77, steer = 1 },
    { bone = "Koleso_RL", att = "wheel_rl", pos = Vector( -55.59, 49.49, 21.64 ), mz = 24.64, steer = 0 },
    { bone = "Koleso_RR", att = "wheel_rr", pos = Vector( -55.43, -49.65, 21.8 ), mz = 24.8, steer = 0 },
}
ENT.LPWheelRadius = 19.2  -- roues abaissées de 3 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "pose"

if CLIENT then
    ENT.CameraOffset = Vector( -298.19, 0, 124.4 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -108.3, 21.8, 15.5 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 105.14, -0.16, 46.71 ), angle = Angle(), width = 44.44 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 95.14, -0.16, 42.71 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 122.5, 26.09, 49.7 ) },
        { offset = Vector( 122.5, -26.4, 49.7 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 123.5, 29.09, 49.7 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 123.5, -29.4, 49.7 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -114.4, 31.9, 54.2 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -114.4, -32.21, 54.2 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -114.4, 31.9, 54.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -114.4, -32.21, 54.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -112.9, 40.2, 56.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -112.9, -40.51, 56.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -114, 31.7, 50 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -114, -32.01, 50 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 113.1, 45.69, 54.8 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 113.1, -46, 54.8 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "dukes" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1300

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( 4.31, 22.15, 32.7 ), ang = Angle( 0, 270, 0 ), exit = Vector( 4.31, 90.39, 10 ) },
        { pos = Vector( 9.31, -22.46, 32.7 ), ang = Angle( 0, 270, 0 ), exit = Vector( 9.31, -90.7, 10 ) },
        { pos = Vector( -33.69, 22.15, 33.7 ), ang = Angle( 0, 270, 0 ), exit = Vector( -33.69, 90.39, 10 ) },
        { pos = Vector( -33.69, -22.46, 33.7 ), ang = Angle( 0, 270, 0 ), exit = Vector( -33.69, -90.7, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 10,
        SpringStrength = 800,
        SpringDamper = 2600,
        BrakePower = 4500,
        ForwardTractionMax = 3600,
        SideTractionMultiplier = 22,
        SideTractionMaxAng = 25,
        MinRPMTorque = 5200,
        MaxRPMTorque = 6000,
        DifferentialRatio = 0.62,
        TransmissionEfficiency = 0.8,
        PowerDistribution = -0.2,
        MaxSteerAngle = 34,
        CounterSteer = 0.35,
        MaxRPM = 4500,
        TurboCharged = true,
        SideTractionMax = 4800,
        SideTractionMin = 1800,
    }
end

