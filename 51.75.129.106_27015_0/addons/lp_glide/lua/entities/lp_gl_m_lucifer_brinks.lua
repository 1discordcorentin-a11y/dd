-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_lucifer_brinks.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/dannio/lucifer/brinks.mdl
    (2003 Mercedes Brinks Van) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : utilitaire. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Mercedes Brinks (fourgon de transport de fonds) : conduite validée telle quelle (15/10). Blindage léger : caisse plus solide (santé 1600), balles à 60 %, moteur un peu protégé ; pneus normaux (crevables).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "2003 Mercedes Brinks Van"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/dannio/lucifer/brinks.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 71.04, 44.15, 21.11 ), steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 71.06, -44.58, 21.11 ), steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -70.44, -44.58, 21.11 ), steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -70.4, 44.15, 21.11 ), steer = 0 },
}
ENT.LPWheelRadius = 14.8
ENT.MaxChassisHealth = 1600
ENT.BulletDamageMultiplier = 0.6
ENT.EngineDamageMultiplier = 0.85
ENT.CollisionDamageMultiplier = 0.8

if CLIENT then
    ENT.CameraOffset = Vector( -284.88, 0, 174.02 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -97.9, 19.8, 18.6 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 79.48, -0.19, 43.11 ), angle = Angle(), width = 42.32 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 69.48, -0.19, 39.11 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 102.8, 29.22, 39.6 ) },
        { offset = Vector( 102.8, -29.6, 39.6 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 103.8, 32.22, 39.6 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 103.8, -32.6, 39.6 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -120.3, 28.7, 22.7 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -120.3, -29.08, 22.7 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -120.3, 28.7, 22.7 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -120.3, -29.08, 22.7 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -120.3, 34.7, 22.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -120.3, -35.08, 22.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -120.3, 40.6, 22.1 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -120.3, -40.98, 22.1 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 105, 34.92, 45 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 105, -35.3, 45 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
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
        { pos = Vector( 36.03, 24.95, 37.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( 36.03, 87.71, 10 ) },
        { pos = Vector( 41.03, -25.33, 37.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( 41.03, -88.09, 10 ) },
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

