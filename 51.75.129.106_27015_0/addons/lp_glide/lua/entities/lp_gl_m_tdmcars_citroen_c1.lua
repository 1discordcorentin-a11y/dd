-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_tdmcars_citroen_c1.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/tdmcars/citroen_c1.mdl
    (Citroen C1) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : berline. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Citroën C1 (1.0 ~68 ch, ~850 kg, traction) : petite citadine (15/10). Petit moteur qui prend ses tours sans brusquer, très maniable (braquage 38°), freins sûrs, suspension souple mais tenue (roulis freiné : voiture haute et étroite), son de petite voiture (« weevil »). Roues : rayon 16 (pneu visible ; script 13,5), caisse un peu plus basse ; mode « axe » (roues de travers en braquant).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Citroen C1"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/tdmcars/citroen_c1.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "Wheel_FL", att = "wheel_fl", pos = Vector( 52.58, 46.32, 18.58 ), mz = 16.58, steer = 1 },
    { bone = "Wheel_FR", att = "wheel_fr", pos = Vector( 52.58, -46.96, 18.6 ), mz = 16.6, steer = 1 },
    { bone = "Wheel_RL", att = "wheel_rl", pos = Vector( -62.28, 46.32, 18.58 ), mz = 16.58, steer = 0 },
    { bone = "Wheel_RR", att = "wheel_rr", pos = Vector( -62.28, -46.96, 18.6 ), mz = 16.6, steer = 0 },
}
ENT.LPWheelRadius = 16  -- roues abaissées de -2 (lp_glide_hauteur pour régler)
ENT.AngularDrag = Vector( -4, -1, -3 )
ENT.LPWheelMode = "axe"

if CLIENT then
    ENT.CameraOffset = Vector( -254.45, 0, 124.05 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -79.4, 26.3, 13.9 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 54.56, 0, 38.59 ), angle = Angle(), width = 72 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 44.56, 0, 34.59 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 65.8, 25.5, 39.3 ) },
        { offset = Vector( 65.8, -25.5, 39.3 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 66.8, 28.5, 39.3 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 66.8, -28.5, 39.3 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -69.7, 29.7, 57 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -69.7, -29.7, 57 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -69.7, 29.7, 57 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -69.7, -29.7, 57 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -72.1, 30.7, 46.8 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -72.1, -30.7, 46.8 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -70.4, 30.9, 49.8 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -70.4, -30.9, 49.8 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 62.6, 34.5, 40.7 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 62.6, -34.5, 40.7 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "weevil" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 800

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -16, 15, 15 ), ang = Angle( 0, 270, 0 ), exit = Vector( -16, 125, 10 ) },
        { pos = Vector( -11, -15, 15 ), ang = Angle( 0, 270, 0 ), exit = Vector( -11, -125, 10 ) },
        { pos = Vector( -54, 15, 16 ), ang = Angle( 0, 270, 0 ), exit = Vector( -54, 125, 10 ) },
        { pos = Vector( -54, -15, 16 ), ang = Angle( 0, 270, 0 ), exit = Vector( -54, -125, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 8,
        SpringStrength = 950,
        SpringDamper = 2800,
        BrakePower = 3300,
        ForwardTractionMax = 2500,
        SideTractionMultiplier = 20,
        SideTractionMaxAng = 25,
        MinRPMTorque = 2900,
        MaxRPMTorque = 3400,
        DifferentialRatio = 0.66,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.8,
        MaxSteerAngle = 38,
        CounterSteer = 0.3,
        MaxRPM = 6000,
        TurboCharged = false,
        SideTractionMin = 1400,
        SteerConeMaxSpeed = 1400,
        SteerConeMaxAngle = 0.32,
        SteerConeChangeRate = 8,
    }
end

