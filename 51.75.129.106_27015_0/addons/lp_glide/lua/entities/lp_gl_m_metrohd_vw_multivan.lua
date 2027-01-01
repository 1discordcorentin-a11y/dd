-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_metrohd_vw_multivan.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/metrohd/vw_multivan.mdl
    (VW Multivan) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : utilitaire. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : VW T6 Multivan (2.0 TDI ~200 ch, ~2,1 t, traction avant, monospace haut) : confortable, roulis marqué, freinage correct, sous-virage en limite. Anti-retournement : roulis amorti (AngularDrag), ressorts plus fermes, adhérence latérale réduite (glisse avant de basculer).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "VW Multivan"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/metrohd/vw_multivan.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "Wheel_FL_Rotate", att = "wheel_fl", pos = Vector( 69.95, 40.95, 18.52 ), mz = 20.02, steer = 1 },
    { bone = "Wheel_FR_Rotate", att = "wheel_fr", pos = Vector( 69.95, -40.95, 18.52 ), mz = 20.02, steer = 1 },
    { bone = "Wheel_RL", att = "wheel_rl", pos = Vector( -75.86, 40.93, 18.52 ), mz = 20.02, steer = 0 },
    { bone = "Wheel_RR", att = "wheel_rr", pos = Vector( -75.86, -40.95, 18.52 ), mz = 20.02, steer = 0 },
}
ENT.LPWheelRadius = 16.3  -- roues abaissées de 1.5 (lp_glide_hauteur pour régler)
ENT.AngularDrag = Vector( -5, -0.5, -3 )

if CLIENT then
    ENT.CameraOffset = Vector( -290.87, 0, 138.3 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -122.2, -25.8, 18.7 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 84.29, -0.01, 42.02 ), angle = Angle(), width = 45.55 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 74.29, -0.01, 38.02 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 102.1, 28.48, 43.7 ) },
        { offset = Vector( 102.1, -28.5, 43.7 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 103.1, 31.48, 43.7 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 103.1, -31.5, 43.7 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -118.4, 38.5, 46.7 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -118.4, -38.52, 46.7 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -118.4, 38.5, 46.7 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -118.4, -38.52, 46.7 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -118, 40.6, 52.7 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -118, -40.62, 52.7 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -116.3, 43.3, 48.6 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -116.3, -43.32, 48.6 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 104.1, 37.38, 41.2 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 104.1, -37.4, 41.2 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "speedo" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1250

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( 12.36, 21.89, 32.69 ), ang = Angle( 0, 270, 0 ), exit = Vector( 12.36, 91.93, 10 ) },
        { pos = Vector( 17.36, -21.91, 32.69 ), ang = Angle( 0, 270, 0 ), exit = Vector( 17.36, -91.95, 10 ) },
        { pos = Vector( -25.64, 21.89, 33.69 ), ang = Angle( 0, 270, 0 ), exit = Vector( -25.64, 91.93, 10 ) },
        { pos = Vector( -25.64, -21.91, 33.69 ), ang = Angle( 0, 270, 0 ), exit = Vector( -25.64, -91.95, 10 ) },
        { pos = Vector( -57.64, 21.89, 33.69 ), ang = Angle( 0, 270, 0 ), exit = Vector( -57.64, 91.93, 10 ) },
        { pos = Vector( -57.64, -21.91, 33.69 ), ang = Angle( 0, 270, 0 ), exit = Vector( -57.64, -91.95, 10 ) },
        { pos = Vector( -89.64, 21.89, 33.69 ), ang = Angle( 0, 270, 0 ), exit = Vector( -89.64, 91.93, 10 ) },
        { pos = Vector( -89.64, -21.91, 33.69 ), ang = Angle( 0, 270, 0 ), exit = Vector( -89.64, -91.95, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 9,
        SpringStrength = 1100,
        SpringDamper = 3200,
        BrakePower = 4000,
        ForwardTractionMax = 3200,
        SideTractionMultiplier = 17,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4300,
        MaxRPMTorque = 5000,
        DifferentialRatio = 0.65,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.6,
        MaxSteerAngle = 34,
        CounterSteer = 0.3,
        MaxRPM = 4500,
        TurboCharged = true,
        SideTractionMax = 3600,
        SideTractionMin = 1400,
    }
end

