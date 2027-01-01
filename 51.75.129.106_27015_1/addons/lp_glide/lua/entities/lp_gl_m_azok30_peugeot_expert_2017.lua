-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_azok30_peugeot_expert_2017.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/azok30/peugeot_expert_2017.mdl
    (Peugeot Expert 2017) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : utilitaire. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Peugeot Expert 2017 : conduite d'origine validée en jeu (15/10). Caisse remontée (roues abaissées de 6 : caisse posée trop bas). Feux arrière et échappement relevés en jeu (phares estimés).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Peugeot Expert 2017"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/azok30/peugeot_expert_2017.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 76.48, 42.54, 9.45 ), mz = 15.45, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 76.5, -45.01, 9.45 ), mz = 15.45, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -70.12, -45.01, 9.45 ), mz = 15.45, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -70.1, 42.54, 9.45 ), mz = 15.45, steer = 0 },
}
ENT.LPWheelRadius = 16  -- roues abaissées de 6 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "axe"

if CLIENT then
    ENT.CameraOffset = Vector( -281.12, 0, 108.99 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -104.7, 20, 5.7 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 87.27, -1.21, 37.45 ), angle = Angle(), width = 39.34 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 77.27, -1.21, 33.45 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : estimé ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : estimé / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 113.27, 31.97, 36.42 ) },
        { offset = Vector( 113.27, -34.38, 36.42 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 114.27, 34.97, 36.42 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 114.27, -37.38, 36.42 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -101, 33, 31.8 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -101, -35.41, 31.8 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -101, 33, 31.8 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -101, -35.41, 31.8 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -99.5, 34.1, 36.8 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -99.5, -36.51, 36.8 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -99.9, 34.6, 42.2 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -99.9, -37.01, 42.2 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 111.27, 37.97, 36.42 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 111.27, -40.38, 36.42 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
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
        { pos = Vector( 16.33, 16.67, 20.4 ), ang = Angle( 0, 270, 0 ), exit = Vector( 16.33, 82.97, 10 ) },
        { pos = Vector( 21.33, -19.08, 20.4 ), ang = Angle( 0, 270, 0 ), exit = Vector( 21.33, -85.38, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 10,
        SpringStrength = 950,
        SpringDamper = 3000,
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

