-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_w4nou_renault_master_2017.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/w4nou/renault_master_2017.mdl
    (Renault Master) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : utilitaire. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Renault Master III phase 2 (W4nou, 2.3 dCi ~150 ch, ~2,5 t, traction, haut) : utilitaire lent et sous-vireur ; roulis amorti.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Renault Master"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/w4nou/renault_master_2017.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 76.98, 45.91, 16.67 ), steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 77, -45.91, 16.67 ), steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -81.37, -45.91, 16.67 ), steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -81.34, 45.91, 16.67 ), steer = 0 },
}
ENT.LPWheelRadius = 15
ENT.LPWheelMode = "centre"
ENT.AngularDrag = Vector( -5, -0.5, -3 )

if CLIENT then
    ENT.CameraOffset = Vector( -294.95, 0, 135.56 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -13.6, 8.8, 9.6 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 85.21, 0, 38.67 ), angle = Angle(), width = 42.6 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 75.21, 0, 34.67 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 103, 30.4, 39.9 ) },
        { offset = Vector( 103, -30.4, 39.9 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 104, 33.4, 39.9 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 104, -33.4, 39.9 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -123.2, 39.4, 42.9 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -123.2, -39.4, 42.9 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -123.2, 39.4, 42.9 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -123.2, -39.4, 42.9 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -120.5, 39.3, 35.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -120.5, -39.3, 35.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -119.8, 39.4, 49.1 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -119.8, -39.4, 49.1 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 93.1, 35.6, 48.4 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 93.1, -35.6, 48.4 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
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
        { pos = Vector( 20.56, 22.41, 32.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( 20.56, 88.25, 10 ) },
        { pos = Vector( 25.56, -22.41, 32.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( 25.56, -88.25, 10 ) },
        { pos = Vector( -17.44, 22.41, 33.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( -17.44, 88.25, 10 ) },
        { pos = Vector( -17.44, -22.41, 33.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( -17.44, -88.25, 10 ) },
        { pos = Vector( -49.44, 22.41, 33.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( -49.44, 88.25, 10 ) },
        { pos = Vector( -49.44, -22.41, 33.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( -49.44, -88.25, 10 ) },
        { pos = Vector( -81.44, 22.41, 33.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( -81.44, 88.25, 10 ) },
        { pos = Vector( -81.44, -22.41, 33.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( -81.44, -88.25, 10 ) },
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

