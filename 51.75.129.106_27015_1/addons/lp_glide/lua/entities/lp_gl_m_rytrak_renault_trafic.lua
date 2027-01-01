-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_rytrak_renault_trafic.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/rytrak/renault_trafic.mdl
    (Renault Trafic 3 P) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : utilitaire. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Renault Trafic II (2.0 dCi ~115 ch, ~1,9 t, traction) : fourgon, lent et sous-vireur ; roulis amorti.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Renault Trafic 3 P"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/rytrak/renault_trafic.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 79.55, 50.63, 16.34 ), mz = 19.84, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 79.56, -50.63, 16.34 ), mz = 19.84, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -64.87, -50.63, 16.34 ), mz = 19.84, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -64.84, 50.63, 16.34 ), mz = 19.84, steer = 0 },
}
ENT.LPWheelRadius = 15.5  -- roues abaissées de 3,5 (17/12 : 6 → 3,5, caisse un peu trop haute ; lp_glide_hauteur pour régler)
ENT.LPWheelMode = "centre"
ENT.AngularDrag = Vector( -5, -0.5, -3 )

if CLIENT then
    ENT.CameraOffset = Vector( -287.59, 0, 128.68 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -107.3, 28.4, 10 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 93.55, 0.12, 41.84 ), angle = Angle(), width = 46.19 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 83.55, 0.12, 37.84 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 107.7, 30.53, 39.5 ) },
        { offset = Vector( 107.7, -30.3, 39.5 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 108.7, 33.53, 39.5 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 108.7, -33.3, 39.5 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -104.1, 41.7, 50.8 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -104.1, -41.47, 50.8 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -104.1, 41.7, 50.8 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -104.1, -41.47, 50.8 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -107.3, 42.6, 40.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -107.3, -42.37, 40.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -103.5, 42.1, 59.3 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -103.5, -41.87, 59.3 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 104.4, 41.23, 43.1 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 104.4, -41, 43.1 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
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
        { pos = Vector( 20.47, 23.56, 33.44 ), ang = Angle( 0, 270, 0 ), exit = Vector( 20.47, 92.85, 10 ) },
        { pos = Vector( 25.47, -23.33, 33.44 ), ang = Angle( 0, 270, 0 ), exit = Vector( 25.47, -92.62, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 9,
        SpringStrength = 1000,
        SpringDamper = 3000,
        BrakePower = 3900,
        ForwardTractionMax = 2900,
        SideTractionMultiplier = 17,
        SideTractionMaxAng = 25,
        MinRPMTorque = 3800,
        MaxRPMTorque = 4500,
        DifferentialRatio = 0.7,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.6,
        MaxSteerAngle = 34,
        CounterSteer = 0.3,
        MaxRPM = 4200,
        TurboCharged = true,
        SideTractionMax = 3400,
        SideTractionMin = 1400,
    }
end

