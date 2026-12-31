-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_tdmcars_mer_e63.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/tdmcars/mer_e63.mdl
    (Mercedes e63 Taxi G7) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : berline. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Mercedes E63 AMG (taxi G7) : berline de taxi confortable et agréable (15/10) — propulsion douce (couple progressif, pas de survirage brutal), direction légère et précise, freinage sûr, suspension souple et tenue, son de berline. Roues : mode « axe » (le mode « centre » essayé était moins bon), caisse un peu plus basse. 2 sorties d'échappement.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Mercedes e63 Taxi G7"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/tdmcars/mer_e63.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "Wheel_FL", att = "wheel_fl", pos = Vector( 76.22, 49.7, 17.23 ), mz = 19.53, steer = 1 },
    { bone = "Wheel_FR", att = "wheel_fr", pos = Vector( 76.22, -49.66, 17.23 ), mz = 19.53, steer = 1 },
    { bone = "Wheel_RL", att = "wheel_rl", pos = Vector( -62.35, 49.7, 17.23 ), mz = 19.53, steer = 0 },
    { bone = "Wheel_RR", att = "wheel_rr", pos = Vector( -62.35, -49.7, 17.23 ), mz = 19.53, steer = 0 },
}
ENT.LPWheelRadius = 15.2  -- roues abaissées de 2.3 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "axe"
ENT.AngularDrag = Vector( -4, -1, -3 )

if CLIENT then
    ENT.CameraOffset = Vector( -290.55, 0, 120 )

    -- Échappements relevés en jeu (un côté, symétrie)
    ENT.ExhaustOffsets = {
        { pos = Vector( -114.9, 30.35, 17.05 ) },
        { pos = Vector( -114.9, -30.35, 17.05 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 92.53, 0, 41.53 ), angle = Angle(), width = 72 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 82.53, 0, 37.53 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 102.9, 32.2, 34.3 ) },
        { offset = Vector( 102.9, -32.2, 34.3 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 103.9, 35.2, 34.3 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 103.9, -35.2, 34.3 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -111.7, 34.7, 42.1 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -111.7, -34.7, 42.1 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -111.7, 34.7, 42.1 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -111.7, -34.7, 42.1 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -113.5, 26.6, 42.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -113.5, -26.6, 42.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -109.7, 35.6, 44.7 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -109.7, -35.6, 44.7 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 101, 36.8, 38.5 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 101, -36.8, 38.5 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "asea" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1050

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -3.54, 17.17, 18.08 ), ang = Angle( 0, 270, 0 ), exit = Vector( -3.54, 125, 10 ) },
        { pos = Vector( 1.46, -17.17, 18.08 ), ang = Angle( 0, 270, 0 ), exit = Vector( 1.46, -125, 10 ) },
        { pos = Vector( -41.54, 17.17, 19.08 ), ang = Angle( 0, 270, 0 ), exit = Vector( -41.54, 125, 10 ) },
        { pos = Vector( -41.54, -17.17, 19.08 ), ang = Angle( 0, 270, 0 ), exit = Vector( -41.54, -125, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 8,
        SpringStrength = 1050,
        SpringDamper = 3200,
        BrakePower = 4300,
        ForwardTractionMax = 3300,
        SideTractionMultiplier = 21,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4400,
        MaxRPMTorque = 5200,
        DifferentialRatio = 0.62,
        TransmissionEfficiency = 0.8,
        PowerDistribution = -0.5,
        MaxSteerAngle = 36,
        CounterSteer = 0.35,
        MaxRPM = 5800,
        TurboCharged = true,
        SideTractionMin = 1600,
        SteerConeMaxSpeed = 1600,
        SteerConeMaxAngle = 0.3,
        SteerConeChangeRate = 8,
    }
end

