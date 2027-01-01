-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_lonewolfie_merc_sprinter_swb.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/lonewolfie/merc_sprinter_swb.mdl
    (Mercedes Sprinter SWB) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : utilitaire. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Mercedes Sprinter SWB (2.1/3.0 CDI ~190 ch, ~2,2 t, propulsion) : utilitaire agréable (15/10). Couple diesel en bas, boîte rapide, direction légère en ville qui se stabilise à vitesse, roulis et tangage freinés, freinage sûr, légèrement sous-vireur. Plus vif que les Master. Feux relevés en jeu. 15/10 : virages facilités (braquage 42°, direction moins bridée en vitesse et plus rapide, plus d'adhérence latérale, inertie en lacet réduite).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Mercedes Sprinter SWB"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/lonewolfie/merc_sprinter_swb.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "Bone_WFL", att = "wheel_fl", pos = Vector( 92.91, 38.18, 15.99 ), mz = 19.49, steer = 1 },
    { bone = "Bone_WFR", att = "wheel_fr", pos = Vector( 92.91, -38.19, 15.99 ), mz = 19.49, steer = 1 },
    { bone = "Bone_WRL", att = "wheel_rl", pos = Vector( -62.28, 38.18, 15.99 ), mz = 19.49, steer = 0 },
    { bone = "Bone_WRR", att = "wheel_rr", pos = Vector( -62.28, -38.19, 15.99 ), mz = 19.49, steer = 0 },
}
ENT.LPWheelRadius = 16  -- roues abaissées de 3.5 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "axe"
ENT.AngularDrag = Vector( -5, -0.5, -1.5 )
ENT.LPInertieFacteur = Vector( 1, 1, 0.6 )

if CLIENT then
    ENT.CameraOffset = Vector( -301.11, 0, 144.07 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -111.6, 27.1, 16.2 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 105.87, 0, 41.49 ), angle = Angle(), width = 41.45 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 95.87, 0, 37.49 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 127.9, 27.8, 39.6 ) },
        { offset = Vector( 127.9, -27.8, 39.6 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 128.9, 30.8, 39.6 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 128.9, -30.8, 39.6 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -112.6, 38.7, 41.4 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -112.6, -38.7, 41.4 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -112.6, 38.7, 41.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -112.6, -38.7, 41.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -112.6, 39.2, 46.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -112.6, -39.2, 46.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -112.6, 35.4, 17.7 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -112.6, -35.4, 17.7 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 124.7, 34.9, 44.6 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 124.7, -34.9, 44.6 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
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
        { pos = Vector( 41.02, 21.89, 37.7 ), ang = Angle( 0, 270, 0 ), exit = Vector( 41.02, 86.81, 10 ) },
        { pos = Vector( 46.02, -21.89, 37.7 ), ang = Angle( 0, 270, 0 ), exit = Vector( 46.02, -86.81, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 10,
        SpringStrength = 1250,
        SpringDamper = 3600,
        BrakePower = 4300,
        ForwardTractionMax = 3500,
        SideTractionMultiplier = 22,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4600,
        MaxRPMTorque = 5000,
        DifferentialRatio = 0.68,
        TransmissionEfficiency = 0.8,
        PowerDistribution = -0.6,
        MaxSteerAngle = 42,
        CounterSteer = 0.3,
        MaxRPM = 4500,
        TurboCharged = true,
        FastTransmission = true,
        SideTractionMax = 4800,
        SideTractionMin = 2000,
        SteerConeMaxSpeed = 1900,
        SteerConeMaxAngle = 0.45,
        SteerConeChangeRate = 12,
        SideTractionMaxAng = 28,
    }
end

