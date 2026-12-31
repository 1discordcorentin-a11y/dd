-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_w4nou_renault_master_2020.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/w4nou/renault_master_2020.mdl
    (Renault Master 2020) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : utilitaire. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Renault Master IV (W4nou, 2020) : mêmes réglages de conduite que le Master 2017 W4nou (09/11) ; roues recentrées sur la jante (os décalé de la géométrie). 09/11 : roues « voilées » en roulant en mode centre → mode « axe » (axe et centre réels calculés depuis la géométrie). 09/11 (2) : encore voilées en mode axe (axe 1,1°, centre 5,4 u de l'os) → centre recalé sur la boîte englobante de la roue (LPWheelCentreBoite). 09/11 (3) : toujours voilées avec la boîte → mode « pose » (rotation faite par l'animation du modèle lui-même).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Renault Master 2020"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/w4nou/renault_master_2020.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 75.48, 46.02, 15.54 ), steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 75.5, -45.9, 15.54 ), steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -84.62, -45.9, 15.54 ), steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -84.6, 46.02, 15.55 ), steer = 0 },
}
ENT.LPWheelRadius = 15
ENT.AngularDrag = Vector( -5, -0.5, -3 )
ENT.LPWheelMode = "pose"

if CLIENT then
    ENT.CameraOffset = Vector( -291.62, 0, 135.09 )

    ENT.ExhaustOffsets = {
        { pos = Vector( -121.62, -26.96, 8 ) }, -- estimé
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 83.62, 0.06, 37.54 ), angle = Angle(), width = 43.24 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 73.62, 0.06, 33.54 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : estimé ; feux arrière : estimé ; recul : estimé ; clignotants : estimé / estimé
    ENT.Headlights = {
        { offset = Vector( 109.62, 38.11, 45.21 ) },
        { offset = Vector( 109.62, -37.99, 45.21 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 110.62, 41.11, 45.21 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 110.62, -40.99, 45.21 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -127.62, 41.11, 38.02 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -127.62, -40.99, 38.02 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -127.62, 41.11, 38.02 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -127.62, -40.99, 38.02 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -127.62, 35.11, 35.02 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -127.62, -34.99, 35.02 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -126.62, 44.11, 38.02 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -126.62, -43.99, 38.02 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 107.62, 44.11, 45.21 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 107.62, -43.99, 45.21 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "speedo" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1350

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( 20.92, 22.78, 34.83 ), ang = Angle( 0, 270, 0 ), exit = Vector( 20.92, 89.11, 10 ) },
        { pos = Vector( 25.92, -22.66, 34.83 ), ang = Angle( 0, 270, 0 ), exit = Vector( 25.92, -88.99, 10 ) },
        { pos = Vector( -17.08, 22.78, 35.83 ), ang = Angle( 0, 270, 0 ), exit = Vector( -17.08, 89.11, 10 ) },
        { pos = Vector( -17.08, -22.66, 35.83 ), ang = Angle( 0, 270, 0 ), exit = Vector( -17.08, -88.99, 10 ) },
        { pos = Vector( -49.08, 22.78, 35.83 ), ang = Angle( 0, 270, 0 ), exit = Vector( -49.08, 89.11, 10 ) },
        { pos = Vector( -49.08, -22.66, 35.83 ), ang = Angle( 0, 270, 0 ), exit = Vector( -49.08, -88.99, 10 ) },
        { pos = Vector( -81.08, 22.78, 35.83 ), ang = Angle( 0, 270, 0 ), exit = Vector( -81.08, 89.11, 10 ) },
        { pos = Vector( -81.08, -22.66, 35.83 ), ang = Angle( 0, 270, 0 ), exit = Vector( -81.08, -88.99, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 10,
        SpringStrength = 1150,
        SpringDamper = 3300,
        BrakePower = 3800,
        ForwardTractionMax = 3000,
        SideTractionMultiplier = 16,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4000,
        MaxRPMTorque = 4600,
        DifferentialRatio = 0.7,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.6,
        MaxSteerAngle = 33,
        CounterSteer = 0.3,
        MaxRPM = 4200,
        TurboCharged = true,
        SideTractionMax = 3400,
        SideTractionMin = 1300,
    }
end

