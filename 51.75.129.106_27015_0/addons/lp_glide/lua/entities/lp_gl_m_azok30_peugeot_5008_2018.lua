-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_azok30_peugeot_5008_2018.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/azok30/peugeot_5008_2018.mdl
    (5008) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : suv. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Peugeot 5008 II (2.0 BlueHDi ~180 ch, ~1,6 t, traction) : SUV familial, confortable, plus haut qu'une berline ; roulis amorti.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "5008"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/azok30/peugeot_5008_2018.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 70.11, 49.04, 17.88 ), steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 70.13, -49.04, 17.88 ), steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -74.69, -49.04, 17.88 ), steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -74.66, 49.04, 17.88 ), steer = 0 },
}
ENT.LPWheelRadius = 17.1
ENT.AngularDrag = Vector( -5, -0.5, -3 )
ENT.LPWheelMode = "axe"

if CLIENT then
    ENT.CameraOffset = Vector( -289.36, 0, 104.2 )

    ENT.ExhaustOffsets = {
        { pos = Vector( -110.01, -24.53, 8.94 ) }, -- estimé
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 90.7, 0, 39.88 ), angle = Angle(), width = 39.25 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 80.7, 0, 35.88 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : estimé ; feux arrière : estimé ; recul : estimé ; clignotants : estimé / estimé
    ENT.Headlights = {
        { offset = Vector( 116.7, 33.06, 36.47 ) },
        { offset = Vector( 116.7, -33.06, 36.47 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 117.7, 36.06, 36.47 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 117.7, -36.06, 36.47 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -116.01, 36.06, 46.05 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -116.01, -36.06, 46.05 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -116.01, 36.06, 46.05 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -116.01, -36.06, 46.05 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -116.01, 30.06, 43.05 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -116.01, -30.06, 43.05 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -115.01, 39.06, 46.05 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -115.01, -39.06, 46.05 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 114.7, 39.06, 36.47 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 114.7, -39.06, 36.47 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "police_cruiser" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1100

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -7.27, 21.48, 20.97 ), ang = Angle( 0, 270, 0 ), exit = Vector( -7.27, 84.06, 10 ) },
        { pos = Vector( -2.27, -21.48, 20.97 ), ang = Angle( 0, 270, 0 ), exit = Vector( -2.27, -84.06, 10 ) },
        { pos = Vector( -45.27, 21.48, 21.97 ), ang = Angle( 0, 270, 0 ), exit = Vector( -45.27, 84.06, 10 ) },
        { pos = Vector( -45.27, -21.48, 21.97 ), ang = Angle( 0, 270, 0 ), exit = Vector( -45.27, -84.06, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 9,
        SpringStrength = 950,
        SpringDamper = 2900,
        BrakePower = 4200,
        ForwardTractionMax = 3200,
        SideTractionMultiplier = 20,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4500,
        MaxRPMTorque = 5300,
        DifferentialRatio = 0.62,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.65,
        MaxSteerAngle = 35,
        CounterSteer = 0.3,
        MaxRPM = 5000,
        TurboCharged = true,
        SideTractionMax = 4200,
        SideTractionMin = 1700,
    }
end

