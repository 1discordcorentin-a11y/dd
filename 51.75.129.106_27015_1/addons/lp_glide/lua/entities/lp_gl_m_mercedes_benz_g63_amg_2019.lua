-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_mercedes_benz_g63_amg_2019.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/crsk_autos/mercedes-benz/g63_amg_2019.mdl
    (Mercedes-AMG G 63 '19) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : suv. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Mercedes-AMG G63 (V8 biturbo 585 ch, 4x4 à dominante arrière) : plus vive, freins renforcés, son V8.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Mercedes-AMG G 63 '19"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/crsk_autos/mercedes-benz/g63_amg_2019.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "Koleso_FL", att = "wheel_fl", pos = Vector( 77.13, 47.2, 24.81 ), steer = 1 },
    { bone = "Koleso_FR", att = "wheel_fr", pos = Vector( 77.36, -46.78, 25.14 ), steer = 1 },
    { bone = "Koleso_RL", att = "wheel_rl", pos = Vector( -57.34, 46.88, 24.81 ), steer = 0 },
    { bone = "Koleso_RR", att = "wheel_rr", pos = Vector( -57.11, -47.11, 25.14 ), steer = 0 },
}
ENT.LPWheelRadius = 19
ENT.LPWheelMode = "pose"

if CLIENT then
    ENT.CameraOffset = Vector( -283.84, 0, 125.35 )

    -- Échappement relevé en jeu : sorties latérales des deux côtés
    ENT.ExhaustOffsets = {
        { pos = Vector( -23.7, 43, 17.1 ), ang = Angle( 0, -90, 0 ) },
        { pos = Vector( -23.7, -43, 17.1 ), ang = Angle( 0, 90, 0 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 89.15, 0, 46.98 ), angle = Angle(), width = 43.53 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 79.15, 0, 42.98 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 111.6, 26.6, 44 ) },
        { offset = Vector( 111.6, -26.6, 44 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 112.6, 29.6, 44 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 112.6, -29.6, 44 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -93.7, 34.8, 36.2 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -93.7, -34.8, 36.2 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -93.7, 34.8, 36.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -93.7, -34.8, 36.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -93.7, 31.7, 36.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -93.7, -31.7, 36.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -93.7, 39.6, 36.2 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -93.7, -39.6, 36.2 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 111.9, 30.8, 48.5 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 111.9, -30.8, 48.5 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "dukes" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1100

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -4.92, 19.64, 36.25 ), ang = Angle( 0, 270, 0 ), exit = Vector( -4.92, 89.41, 10 ) },
        { pos = Vector( 0.08, -19.64, 36.25 ), ang = Angle( 0, 270, 0 ), exit = Vector( 0.08, -89.41, 10 ) },
        { pos = Vector( -42.92, 19.64, 37.25 ), ang = Angle( 0, 270, 0 ), exit = Vector( -42.92, 89.41, 10 ) },
        { pos = Vector( -42.92, -19.64, 37.25 ), ang = Angle( 0, 270, 0 ), exit = Vector( -42.92, -89.41, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 10,
        SpringStrength = 950,
        SpringDamper = 3200,
        BrakePower = 6000,
        ForwardTractionMax = 3400,
        SideTractionMultiplier = 24,
        SideTractionMaxAng = 25,
        MinRPMTorque = 6500,
        MaxRPMTorque = 8200,
        DifferentialRatio = 0.62,
        TransmissionEfficiency = 0.8,
        PowerDistribution = -0.2,
        MaxSteerAngle = 36,
        CounterSteer = 0.3,
        MaxRPM = 6500,
        TurboCharged = true,
        FastTransmission = true,
    }
end

