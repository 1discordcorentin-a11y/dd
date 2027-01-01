-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_peugeot_508_2011.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/crsk_autos/peugeot/508_2011.mdl
    (Peugeot 508 GT 2011) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : berline. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Peugeot 508 GT 2011 (2.2 HDi ~204 ch, ~1,6 t, traction) : berline routière confortable et rapide.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Peugeot 508 GT 2011"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/crsk_autos/peugeot/508_2011.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "Rig_Buggy.Wheel_FL_Rotate", att = "wheel_fl", pos = Vector( 64.75, 42.6, 13.57 ), mz = 15.67, steer = 1 },
    { bone = "Rig_Buggy.Wheel_FR_Rotate", att = "wheel_fr", pos = Vector( 64.54, -42.93, 13.37 ), mz = 15.47, steer = 1 },
    { bone = "Rig_Buggy.Wheel_RL", att = "wheel_rl", pos = Vector( -69.64, 42.92, 13.57 ), mz = 15.67, steer = 0 },
    { bone = "Rig_Buggy.Wheel_RR", att = "wheel_rr", pos = Vector( -69.85, -42.61, 13.37 ), mz = 15.47, steer = 0 },
}
ENT.LPWheelRadius = 15  -- roues abaissées de 2.1 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "pose"

if CLIENT then
    ENT.CameraOffset = Vector( -287.14, 0, 99.27 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -111.2, 23.1, 14.6 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 87.07, 0, 37.57 ), angle = Angle(), width = 39.22 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 77.07, 0, 33.57 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 98.6, 27.69, 30.2 ) },
        { offset = Vector( 98.6, -27.7, 30.2 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 99.6, 30.69, 30.2 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 99.6, -30.7, 30.2 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -112.2, 31.1, 38.9 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -112.2, -31.11, 38.9 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -112.2, 31.1, 38.9 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -112.2, -31.11, 38.9 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -114.1, 28, 39.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -114.1, -28.01, 39.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -108.6, 34.6, 43.5 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -108.6, -34.61, 43.5 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 91, 36.89, 31.4 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 91, -36.9, 31.4 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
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
        { pos = Vector( -5.42, 17.84, 16.94 ), ang = Angle( 0, 270, 0 ), exit = Vector( -5.42, 84.02, 10 ) },
        { pos = Vector( -0.42, -17.85, 16.94 ), ang = Angle( 0, 270, 0 ), exit = Vector( -0.42, -84.03, 10 ) },
        { pos = Vector( -43.42, 17.84, 17.94 ), ang = Angle( 0, 270, 0 ), exit = Vector( -43.42, 84.02, 10 ) },
        { pos = Vector( -43.42, -17.85, 17.94 ), ang = Angle( 0, 270, 0 ), exit = Vector( -43.42, -84.03, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 8,
        SpringStrength = 900,
        SpringDamper = 2800,
        BrakePower = 4300,
        ForwardTractionMax = 3300,
        SideTractionMultiplier = 22,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4800,
        MaxRPMTorque = 5600,
        DifferentialRatio = 0.62,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.65,
        MaxSteerAngle = 34,
        CounterSteer = 0.3,
        MaxRPM = 5200,
        TurboCharged = true,
        SideTractionMax = 4500,
        SideTractionMin = 1800,
    }
end

