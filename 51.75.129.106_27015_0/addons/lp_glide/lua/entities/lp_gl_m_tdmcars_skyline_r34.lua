-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_tdmcars_skyline_r34.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/tdmcars/skyline_r34.mdl
    (Nissan Skyline R34) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : berline. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Nissan Skyline R34 (RB26 biturbo ~330 ch préparé, ~1,5 t) : japonaise drifteuse mais maniable (15/10). Propulsion pure pour décrocher l'arrière au gaz, glisse progressive et contrôlable (adhérence latérale qui retombe doucement), gros angle de braquage et contre-braquage assisté pour tenir la dérive, direction peu bridée en vitesse ; en conduite normale reste précise et stable. Turbo, boîte rapide, pops and bangs.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Nissan Skyline R34"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/tdmcars/skyline_r34.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "Wheel_FL", att = "wheel_fl", pos = Vector( 63.12, 45.36, 15.5 ), mz = 19.5, steer = 1 },
    { bone = "Wheel_FR", att = "wheel_fr", pos = Vector( 63.12, -45.35, 15.53 ), mz = 19.53, steer = 1 },
    { bone = "Wheel_RL", att = "wheel_rl", pos = Vector( -62.92, 46.36, 15.5 ), mz = 19.5, steer = 0 },
    { bone = "Wheel_RR", att = "wheel_rr", pos = Vector( -62.92, -46.34, 15.53 ), mz = 19.53, steer = 0 },
}
ENT.LPWheelRadius = 15.5  -- roues abaissées de 4 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "axe"
ENT.AngularDrag = Vector( -3, -1.5, -1.5 )
ENT.LPPopsBangs = 2

if CLIENT then
    ENT.CameraOffset = Vector( -283.19, 0, 115 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -107.1, 18.6, 15.5 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 84.78, 0, 41.52 ), angle = Angle(), width = 72 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 74.78, 0, 37.52 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 100.1, 19.7, 31.8 ) },
        { offset = Vector( 100.1, -19.7, 31.8 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 101.1, 22.7, 31.8 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 101.1, -22.7, 31.8 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -105.1, 32, 41.9 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -105.1, -32, 41.9 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -105.1, 32, 41.9 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -105.1, -32, 41.9 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -108, 22.3, 39.6 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -108, -22.3, 39.6 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -106.3, 22.2, 40.8 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -106.3, -22.2, 40.8 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 94.3, 34.1, 32 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 94.3, -34.1, 32 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "jb700" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1050

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -16.4, -17.04, 14.33 ), ang = Angle( 0, 270, 0 ), exit = Vector( -16.4, 125, 10 ) },
        { pos = Vector( -11.4, 17.04, 14.33 ), ang = Angle( 0, 270, 0 ), exit = Vector( -11.4, -125, 10 ) },
        { pos = Vector( -54.4, -17.04, 15.33 ), ang = Angle( 0, 270, 0 ), exit = Vector( -54.4, 125, 10 ) },
        { pos = Vector( -54.4, 17.04, 15.33 ), ang = Angle( 0, 270, 0 ), exit = Vector( -54.4, -125, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 7,
        SpringStrength = 1350,
        SpringDamper = 3900,
        BrakePower = 4800,
        ForwardTractionMax = 3900,
        SideTractionMultiplier = 20,
        SideTractionMaxAng = 25,
        MinRPMTorque = 6400,
        MaxRPMTorque = 7400,
        DifferentialRatio = 0.65,
        TransmissionEfficiency = 0.8,
        PowerDistribution = -1,
        MaxSteerAngle = 45,
        CounterSteer = 0.6,
        MaxRPM = 7600,
        TurboCharged = true,
        FastTransmission = true,
        SideTractionMaxAng = 30,
        SideTractionMax = 3600,
        SideTractionMin = 1100,
        SteerConeMaxSpeed = 2000,
        SteerConeMaxAngle = 0.5,
        SteerConeChangeRate = 12,
    }
end

