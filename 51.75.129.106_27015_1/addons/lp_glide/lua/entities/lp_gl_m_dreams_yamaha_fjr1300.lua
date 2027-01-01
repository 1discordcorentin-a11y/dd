-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_dreams_yamaha_fjr1300.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/dreams/yamaha_fjr1300.mdl
    (Yamaha FJR 1300) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : moto. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Yamaha FJR 1300 de la Police nationale ; conduite calée sur la Yamaha Xmax (Glide), son de moto de course « bati801 ».
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base_moto"
ENT.PrintName = "Yamaha FJR 1300"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/dreams/yamaha_fjr1300.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "WheelF", att = "wheel_fl", pos = Vector( 32.41, 0.04, 15.19 ), steer = 1 },
    { bone = "WheelR", att = "wheel_rl", pos = Vector( -33.53, 0.01, 15.29 ), steer = 0 },
}
ENT.LPPhysConvex = { -- forme physique : corps + quille (gabarit de la moto)
    Vector( -45.75, -7.74, 35.33 ),
    Vector( -45.75, -7.74, 12.24 ),
    Vector( -45.75, 8.26, 35.33 ),
    Vector( -45.75, 8.26, 12.24 ),
    Vector( 42.08, -7.74, 35.33 ),
    Vector( 42.08, -7.74, 12.24 ),
    Vector( 42.08, 8.26, 35.33 ),
    Vector( 42.08, 8.26, 12.24 ),
    Vector( -25.53, -1.74, 2.97 ),
    Vector( -25.53, 2.26, 2.97 ),
    Vector( 24.41, -1.74, 2.97 ),
    Vector( 24.41, 2.26, 2.97 ),
}
ENT.LPMassCenter = Vector( -0.56, 0.26, 4.97 ) -- centre de gravité : 5 au-dessus du sol (mesuré sur la Xmax)
ENT.LPInertie = Vector( 28.7, 73.1, 68.8 ) -- roulis, tangage, lacet (mesurés sur la Xmax, 300 kg)
ENT.LPWheelRadius = 15.2


if CLIENT then
    ENT.CameraOffset = Vector( -170, 0, 50 )

    ENT.ExhaustOffsets = {
        { pos = Vector( -41.75, -8.95, 8 ) }, -- estimé
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 16.08, 0.26, 37.24 ), angle = Angle(), width = 14.72 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 6.08, 0.26, 33.24 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : estimé ; feux arrière : estimé ; recul : estimé ; clignotants : estimé / estimé
    ENT.Headlights = {
        { offset = Vector( 42.08, 2.66, 28.5 ) },
        { offset = Vector( 42.08, -2.15, 28.5 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 43.08, 5.66, 28.5 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 43.08, -5.15, 28.5 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -47.75, 5.66, 25.28 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -47.75, -5.15, 25.28 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -47.75, 5.66, 25.28 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -47.75, -5.15, 25.28 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -47.75, -0.34, 22.28 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -47.75, 0.85, 22.28 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -46.75, 8.66, 25.28 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -46.75, -8.15, 25.28 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 40.08, 8.66, 28.5 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 40.08, -8.15, 28.5 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "bati801" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 10 )
    ENT.ChassisMass = 300
    ENT.TiltForce = 700

    ENT.LPGears = { [-1] = 5.75, [0] = 0, [1] = 0.645 } -- un seul rapport (comme la Xmax), ~210 km/h

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -13.82, 0.26, 28.65 ), ang = Angle( 0, 270, -15 ), exit = Vector( -13.82, 48.66, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 8,
        SpringStrength = 700,
        SpringDamper = 1500,
        BrakePower = 2700,
        MinRPMTorque = 7380,
        MaxRPMTorque = 8690,
        TransmissionEfficiency = 0.5,
        DifferentialRatio = 1,
        ForwardTractionMax = 3200,
        SideTractionMax = 2700,
        SteerConeMaxAngle = 0.6,
        MaxRPM = 10000,

    }
end

