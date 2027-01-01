-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_w4nou_pvp_raid.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/w4nou/pvp_raid.mdl
    (PVP) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : lourd. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Panhard PVP (blindé léger ~5 t, diesel, 4x4, ~100 km/h) : lourd mais bien planté au sol (adhérence élevée), lent à accélérer, son diesel ; blindage moyen (balles à 40 %, pneus increvables).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "PVP"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/w4nou/pvp_raid.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 60.7, 46.16, 21.08 ), steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 60, -46.97, 21.08 ), steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -74.56, -45.6, 21.08 ), steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -73.84, 47.54, 21.08 ), steer = 0 },
}
ENT.LPWheelRadius = 17.8
ENT.LPWheelMode = "axe"
ENT.MaxChassisHealth = 2500
ENT.BulletDamageMultiplier = 0.35
ENT.BlastDamageMultiplier = 2.7
ENT.CollisionDamageMultiplier = 0.27
ENT.EngineDamageMultiplier = 0.75
ENT.LPBulletProofWheels = true

if CLIENT then
    ENT.CameraOffset = Vector( -271.52, 0, 130.21 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -96.6, 11, 28.1 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 61.6, -0.05, 43.08 ), angle = Angle(), width = 44.57 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 51.6, -0.05, 39.08 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 81.7, 25, 43.9 ) },
        { offset = Vector( 81.7, -25.1, 43.9 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 82.7, 28, 43.9 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 82.7, -28.1, 43.9 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -104, 30.2, 38.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -104, -30.3, 38.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -104, 30.2, 38.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -104, -30.3, 38.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -104, 34.9, 38.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -104, -35, 38.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -103.3, 38, 38 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -103.3, -38.1, 38 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 82.9, 35.5, 43.3 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 82.9, -35.6, 43.3 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "insurgent" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 2200

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -17.77, 20.84, 30.13 ), ang = Angle( 0, 270, 0 ), exit = Vector( -17.77, 90.66, 10 ) },
        { pos = Vector( -12.77, -20.94, 30.13 ), ang = Angle( 0, 270, 0 ), exit = Vector( -12.77, -90.76, 10 ) },
        { pos = Vector( -55.77, 20.84, 31.13 ), ang = Angle( 0, 180, 0 ), exit = Vector( -55.77, 90.66, 10 ) },
        { pos = Vector( -55.77, -20.94, 31.13 ), ang = Angle( 0, 0, 0 ), exit = Vector( -55.77, -90.76, 10 ) },
        { pos = Vector( -87.77, 20.84, 31.13 ), ang = Angle( 0, 180, 0 ), exit = Vector( -87.77, 90.66, 10 ) },
        { pos = Vector( -87.77, -20.94, 31.13 ), ang = Angle( 0, 0, 0 ), exit = Vector( -87.77, -90.76, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 12,
        SpringStrength = 1600,
        SpringDamper = 4200,
        BrakePower = 5500,
        ForwardTractionMax = 7500,
        SideTractionMultiplier = 28,
        SideTractionMaxAng = 25,
        MinRPMTorque = 6000,
        MaxRPMTorque = 6800,
        DifferentialRatio = 1.1,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.0,
        MaxSteerAngle = 32,
        CounterSteer = 0.45,
        MaxRPM = 4000,
        TurboCharged = true,
        SteerConeMaxSpeed = 900,
        SideTractionMax = 6000,
        SideTractionMin = 2200,
    }
end

