-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_metrohd_vw_touran.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/metrohd/vw_touran.mdl
    (VW Touran) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : berline. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : VW Touran II (2.0 TDI ~150 ch, ~1,6 t, traction) : monospace compact, confortable, haut ; roulis amorti.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "VW Touran"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/metrohd/vw_touran.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "Wheel_FL_Rotate", att = "wheel_fl", pos = Vector( 70.56, 43.44, 18.02 ), mz = 20.52, steer = 1 },
    { bone = "Wheel_FR_Rotate", att = "wheel_fr", pos = Vector( 70.56, -43.22, 18.02 ), mz = 20.52, steer = 1 },
    { bone = "Wheel_RL", att = "wheel_rl", pos = Vector( -66.86, 43.42, 18.02 ), mz = 20.52, steer = 0 },
    { bone = "Wheel_RR", att = "wheel_rr", pos = Vector( -66.86, -43.22, 18.02 ), mz = 20.52, steer = 0 },
}
ENT.LPWheelRadius = 16.2  -- roues abaissées de 2.5 (lp_glide_hauteur pour régler)
ENT.AngularDrag = Vector( -5, -0.5, -3 )

if CLIENT then
    ENT.CameraOffset = Vector( -282.93, 0, 122.32 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -108.6, 21.2, 17.7 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 82.78, -0.01, 42.52 ), angle = Angle(), width = 40.86 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 72.78, -0.01, 38.52 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 101.5, 24.78, 38.5 ) },
        { offset = Vector( 101.5, -24.8, 38.5 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 102.5, 27.78, 38.5 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 102.5, -27.8, 38.5 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -104, 34, 51.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -104, -34.02, 51.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -104, 34, 51.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -104, -34.02, 51.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -103.7, 34.7, 48.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -103.7, -34.72, 48.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -106.9, 27.8, 47.7 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -106.9, -27.82, 47.7 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 95.7, 35.08, 39.6 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 95.7, -35.1, 39.6 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "police_cruiser" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1050

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -1.15, 18.79, 20.64 ), ang = Angle( 0, 270, 0 ), exit = Vector( -1.15, 86.07, 10 ) },
        { pos = Vector( 3.85, -18.81, 20.64 ), ang = Angle( 0, 270, 0 ), exit = Vector( 3.85, -86.09, 10 ) },
        { pos = Vector( -39.15, 18.79, 21.64 ), ang = Angle( 0, 270, 0 ), exit = Vector( -39.15, 86.07, 10 ) },
        { pos = Vector( -39.15, -18.81, 21.64 ), ang = Angle( 0, 270, 0 ), exit = Vector( -39.15, -86.09, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 8,
        SpringStrength = 950,
        SpringDamper = 2900,
        BrakePower = 4000,
        ForwardTractionMax = 3000,
        SideTractionMultiplier = 20,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4200,
        MaxRPMTorque = 4900,
        DifferentialRatio = 0.62,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.65,
        MaxSteerAngle = 35,
        CounterSteer = 0.3,
        MaxRPM = 4800,
        TurboCharged = true,
        SideTractionMax = 4000,
        SideTractionMin = 1600,
    }
end

