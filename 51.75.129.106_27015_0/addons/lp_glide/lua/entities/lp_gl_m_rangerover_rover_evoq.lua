-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_rangerover_rover_evoq.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/dk_cars/rangerover/rover_evoq.mdl
    (Land Rover Range Rover Evoque) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : suv. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Range Rover Evoque (Si4 ~240 ch, ~1,6 t, 4x4) : SUV un peu sportif (15/10). Turbo vif, boîte rapide, direction précise, roulis tenu, légère dominante arrière en sortie de virage mais stable. Carrosserie abaissée (auto 11,8 -> 2).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Land Rover Range Rover Evoque"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/dk_cars/rangerover/rover_evoq.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "wh_fl_spin", att = "wheel_fl", pos = Vector( 70.18, 38.06, 20.99 ), mz = 22.99, steer = 1 },
    { bone = "wh_fr_spin", att = "wheel_fr", pos = Vector( 70.18, -40.26, 20.99 ), mz = 22.99, steer = 1 },
    { bone = "wh_rl_spin", att = "wheel_rl", pos = Vector( -64.81, 38.06, 20.99 ), mz = 22.99, steer = 0 },
    { bone = "wh_rr_spin", att = "wheel_rr", pos = Vector( -64.81, -40.26, 20.99 ), mz = 22.99, steer = 0 },
}
ENT.LPWheelRadius = 19  -- roues abaissées de 2 (lp_glide_hauteur pour régler)
ENT.AngularDrag = Vector( -5, -1, -3 )
ENT.LPWheelMode = "os"

if CLIENT then
    ENT.CameraOffset = Vector( -282.97, 0, 117.99 )

    -- Échappements relevés en jeu (un côté, symétrie)
    ENT.ExhaustOffsets = {
        { pos = Vector( -98.55, 27.6, 18.2 ) },
        { pos = Vector( -98.55, -28.69, 18.2 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 87.31, -0.54, 44.99 ), angle = Angle(), width = 43.2 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 77.31, -0.54, 40.99 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 102, 23.31, 44.6 ) },
        { offset = Vector( 102, -24.4, 44.6 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 103, 26.31, 44.6 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 103, -27.4, 44.6 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -97, 39.2, 51.2 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -97, -40.29, 51.2 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -97, 39.2, 51.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -97, -40.29, 51.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -99.4, 34.5, 53.1 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -99.4, -35.59, 53.1 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -92.2, 41, 52.8 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -92.2, -42.09, 52.8 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 94.8, 35.51, 46.4 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 94.8, -36.6, 46.4 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "dukes" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1150

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -11.3, 18.49, 30.22 ), ang = Angle( 0, 270, 0 ), exit = Vector( -11.3, 88.45, 10 ) },
        { pos = Vector( -6.3, -19.58, 30.22 ), ang = Angle( 0, 270, 0 ), exit = Vector( -6.3, -89.54, 10 ) },
        { pos = Vector( -49.3, 18.49, 31.22 ), ang = Angle( 0, 270, 0 ), exit = Vector( -49.3, 88.45, 10 ) },
        { pos = Vector( -49.3, -19.58, 31.22 ), ang = Angle( 0, 270, 0 ), exit = Vector( -49.3, -89.54, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 8,
        SpringStrength = 1300,
        SpringDamper = 3700,
        BrakePower = 4600,
        ForwardTractionMax = 3600,
        SideTractionMultiplier = 22,
        SideTractionMaxAng = 25,
        MinRPMTorque = 5600,
        MaxRPMTorque = 6600,
        DifferentialRatio = 0.62,
        TransmissionEfficiency = 0.8,
        PowerDistribution = -0.2,
        MaxSteerAngle = 36,
        CounterSteer = 0.3,
        MaxRPM = 6200,
        TurboCharged = true,
        FastTransmission = true,
        SideTractionMin = 1700,
        SteerConeMaxSpeed = 1700,
        SteerConeMaxAngle = 0.33,
        SteerConeChangeRate = 9,
    }
end

