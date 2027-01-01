-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_cardacane_bmw_1200rt.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/cardacane/bmw_1200rt.mdl
    (BMW 1200 RT) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : moto. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : BMW R 1200 RT de la Police nationale ; conduite calée sur la Yamaha Xmax (Glide), son de moto de course « bati801 ».
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base_moto"
ENT.PrintName = "BMW 1200 RT"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/cardacane/bmw_1200rt.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "WheelF", att = "wheel_fl", pos = Vector( 30.37, 0.01, 14.37 ), steer = 1 },
    { bone = "WheelR", att = "wheel_rl", pos = Vector( -29.9, 0.01, 15.85 ), steer = 0 },
}
ENT.LPPhysConvex = { -- forme physique : corps + quille (gabarit de la moto)
    Vector( -44.29, -8, 36.92 ),
    Vector( -44.29, -8, 12.11 ),
    Vector( -44.29, 8, 36.92 ),
    Vector( -44.29, 8, 12.11 ),
    Vector( 40.09, -8, 36.92 ),
    Vector( 40.09, -8, 12.11 ),
    Vector( 40.09, 8, 36.92 ),
    Vector( 40.09, 8, 12.11 ),
    Vector( -21.9, -2, 2.66 ),
    Vector( -21.9, 2, 2.66 ),
    Vector( 22.37, -2, 2.66 ),
    Vector( 22.37, 2, 2.66 ),
}
ENT.LPMassCenter = Vector( 0.24, 0, 4.66 ) -- centre de gravité : 5 au-dessus du sol (mesuré sur la Xmax)
ENT.LPInertie = Vector( 28.7, 73.1, 68.8 ) -- roulis, tangage, lacet (mesurés sur la Xmax, 300 kg)
ENT.LPWheelRadius = 15


if CLIENT then
    ENT.CameraOffset = Vector( -170, 0, 50 )

    ENT.ExhaustOffsets = {
        { pos = Vector( -40.29, -10.18, 8 ) }, -- estimé
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 14.09, 0, 37.11 ), angle = Angle(), width = 16.29 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 4.09, 0, 33.11 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : estimé ; feux arrière : estimé ; recul : estimé ; clignotants : estimé / estimé
    ENT.Headlights = {
        { offset = Vector( 40.09, 4.36, 29.51 ) },
        { offset = Vector( 40.09, -4.36, 29.51 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 41.09, 7.36, 29.51 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 41.09, -7.36, 29.51 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -46.29, 7.36, 26.02 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -46.29, -7.36, 26.02 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -46.29, 7.36, 26.02 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -46.29, -7.36, 26.02 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -46.29, 1.36, 23.02 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -46.29, -1.36, 23.02 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -45.29, 10.36, 26.02 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -45.29, -10.36, 26.02 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 38.09, 10.36, 29.51 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 38.09, -10.36, 29.51 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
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
        { pos = Vector( -18.05, 0, 29.91 ), ang = Angle( 0, 270, -15 ), exit = Vector( -18.05, 50.36, 10 ) },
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

