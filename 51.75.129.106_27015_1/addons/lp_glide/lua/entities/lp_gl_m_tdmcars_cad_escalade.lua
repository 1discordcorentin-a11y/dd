-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_tdmcars_cad_escalade.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/tdmcars/cad_escalade.mdl
    (Cadillac Escalade 2012) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : suv. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Cadillac Escalade ESV 2012 (V8 6.2 ~410 ch, ~2,6 t, transmission à dominante arrière) : grand SUV confortable avec de la pêche (15/10). Couple généreux dès les bas régimes, son V8, suspension souple mais tenue (roulis freiné), freinage rassurant, direction douce qui se stabilise à vitesse ; arrière vivant sans être piégeux. Roues : rayon du pneu visible 21 (script 18) et caisse redescendue d'environ 4 (abaissé -2,5 au lieu de 4,6 auto ; ressorts plus fermes = moins d'affaissement). 2 sorties d'échappement. 15/10 : conduite validée ; caisse remontée de 1,5 (abaissé -1) ; roues en mode « axe » (os des roues décentrés : roues de travers en braquant).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Cadillac Escalade 2012"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/tdmcars/cad_escalade.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "Wheel_FL", att = "wheel_fl", pos = Vector( 78.45, 50.92, 23.61 ), mz = 22.61, steer = 1 },
    { bone = "Wheel_FR", att = "wheel_fr", pos = Vector( 78.45, -50.83, 23.61 ), mz = 22.61, steer = 1 },
    { bone = "Wheel_RL", att = "wheel_rl", pos = Vector( -69.97, 50.92, 23.61 ), mz = 22.61, steer = 0 },
    { bone = "Wheel_RR", att = "wheel_rr", pos = Vector( -69.97, -50.83, 23.61 ), mz = 22.61, steer = 0 },
}
ENT.LPWheelRadius = 21  -- roues abaissées de -1 (lp_glide_hauteur pour régler)
ENT.AngularDrag = Vector( -6, -1, -3 )
ENT.LPWheelMode = "axe"

if CLIENT then
    ENT.CameraOffset = Vector( -298.74, 0, 116.41 )

    -- Échappements relevés en jeu (un côté, symétrie)
    ENT.ExhaustOffsets = {
        { pos = Vector( -124.7, 27.1, 19.8 ) },
        { pos = Vector( -124.7, -27.1, 19.8 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 93.47, 0, 44.61 ), angle = Angle(), width = 70.4 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 83.47, 0, 40.61 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 110.4, 31.2, 43 ) },
        { offset = Vector( 110.4, -31.2, 43 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 111.4, 34.2, 43 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 111.4, -34.2, 43 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -123.2, 37.6, 51.4 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -123.2, -37.6, 51.4 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -123.2, 37.6, 51.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -123.2, -37.6, 51.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -122.6, 38, 40.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -122.6, -38, 40.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -120.7, 42.3, 51.9 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -120.7, -42.3, 51.9 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 109.5, 41.4, 42.7 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 109.5, -41.4, 42.7 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "dukes" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1350

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( 12, 20, 30 ), ang = Angle( 0, 270, 0 ), exit = Vector( 12, 123, 10 ) },
        { pos = Vector( 17, -20, 30 ), ang = Angle( 0, 270, 0 ), exit = Vector( 17, -123, 10 ) },
        { pos = Vector( -26, 20, 31 ), ang = Angle( 0, 270, 0 ), exit = Vector( -26, 123, 10 ) },
        { pos = Vector( -26, -20, 31 ), ang = Angle( 0, 270, 0 ), exit = Vector( -26, -123, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 10,
        SpringStrength = 1300,
        SpringDamper = 3700,
        BrakePower = 4300,
        ForwardTractionMax = 3500,
        SideTractionMultiplier = 19,
        SideTractionMaxAng = 25,
        MinRPMTorque = 5600,
        MaxRPMTorque = 6600,
        DifferentialRatio = 0.62,
        TransmissionEfficiency = 0.8,
        PowerDistribution = -0.4,
        MaxSteerAngle = 36,
        CounterSteer = 0.3,
        MaxRPM = 5800,
        TurboCharged = false,
        SideTractionMax = 3600,
        SideTractionMin = 1500,
        SteerConeMaxSpeed = 1500,
        SteerConeMaxAngle = 0.3,
        SteerConeChangeRate = 7,
    }
end

