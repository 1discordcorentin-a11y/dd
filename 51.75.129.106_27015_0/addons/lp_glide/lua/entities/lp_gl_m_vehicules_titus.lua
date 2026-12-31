-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_vehicules_titus.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/tom/vehicules/titus.mdl
    (Titus) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : lourd. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Nexter Titus 6x6 (blindé ~17 t, diesel 440 ch, ~100 km/h) : lourd, 6 roues motrices réparties également, blindé (balles peu efficaces, pneus increvables), braquage élargi.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Titus"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/tom/vehicules/titus.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 102.31, 57.22, 41.92 ), mz = 37.92, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 102.31, -57.25, 41.92 ), mz = 37.92, steer = 1 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -99.37, 57.22, 41.92 ), mz = 37.92, steer = 0 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -99.37, -57.25, 41.92 ), mz = 37.92, steer = 0 },
    { bone = "bl_wheel.001", pos = Vector( 0.57, 57.22, 41.92 ), mz = 37.92, steer = 0 }, -- roue sans attache (essieu supplémentaire)
    { bone = "br_wheel001", pos = Vector( 0.57, -57.25, 41.92 ), mz = 37.92, steer = 0 }, -- roue sans attache (essieu supplémentaire)
}
ENT.LPWheelRadius = 28.5  -- roues abaissées de -4 (lp_glide_hauteur pour régler)
ENT.MaxChassisHealth = 2800
ENT.BulletDamageMultiplier = 0.3
ENT.BlastDamageMultiplier = 2.5
ENT.CollisionDamageMultiplier = 0.25
ENT.EngineDamageMultiplier = 0.7
ENT.LPBulletProofWheels = true

if CLIENT then
    ENT.CameraOffset = Vector( -380, 0, 130 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -126.4, 21, 34 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 127.95, -0.02, 59.92 ), angle = Angle(), width = 48.11 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 117.95, -0.02, 55.92 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 153.6, 29.47, 54.4 ) },
        { offset = Vector( 153.6, -29.5, 54.4 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 154.6, 32.47, 54.4 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 154.6, -32.5, 54.4 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -137, 39, 76.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -137, -39.03, 76.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -137, 39, 76.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -137, -39.03, 76.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -136.8, 41.6, 75.5 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -136.8, -41.63, 75.5 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -136.4, 47.3, 75.4 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -136.4, -47.33, 75.4 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 151.9, 42.47, 54.7 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 151.9, -42.5, 54.7 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "insurgent" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 3000

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( 29.07, 25.79, 66.49 ), ang = Angle( 0, 270, 0 ), exit = Vector( 29.07, 95.12, 10 ) },
        { pos = Vector( 34.07, -25.82, 66.49 ), ang = Angle( 0, 270, 0 ), exit = Vector( 34.07, -95.15, 10 ) },
        { pos = Vector( -8.93, 25.79, 67.49 ), ang = Angle( 0, 180, 0 ), exit = Vector( -8.93, 95.12, 10 ) },
        { pos = Vector( -8.93, -25.82, 67.49 ), ang = Angle( 0, 0, 0 ), exit = Vector( -8.93, -95.15, 10 ) },
        { pos = Vector( -40.93, 25.79, 67.49 ), ang = Angle( 0, 180, 0 ), exit = Vector( -40.93, 95.12, 10 ) },
        { pos = Vector( -40.93, -25.82, 67.49 ), ang = Angle( 0, 0, 0 ), exit = Vector( -40.93, -95.15, 10 ) },
        { pos = Vector( -72.93, 25.79, 67.49 ), ang = Angle( 0, 180, 0 ), exit = Vector( -72.93, 95.12, 10 ) },
        { pos = Vector( -72.93, -25.82, 67.49 ), ang = Angle( 0, 0, 0 ), exit = Vector( -72.93, -95.15, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 14,
        SpringStrength = 2200,
        SpringDamper = 5500,
        BrakePower = 7000,
        ForwardTractionMax = 14000,
        SideTractionMultiplier = 36,
        SideTractionMaxAng = 25,
        MinRPMTorque = 5500,
        MaxRPMTorque = 6500,
        DifferentialRatio = 1.4,
        TransmissionEfficiency = 0.8,
        PowerDistribution = -0.6,
        MaxSteerAngle = 35,
        CounterSteer = 0.45,
        MaxRPM = 3500,
        TurboCharged = true,
        SideTractionMax = 12000,
        SideTractionMin = 5000,
        SteerConeMaxSpeed = 1300,
        SteerConeMaxAngle = 0.32,
        SideTractionMaxAng = 30,
    }
end

