-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_tdmcars_vw_beetleconv.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/tdmcars/vw_beetleconv.mdl
    (Volkswagen New Beetle Convertible) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : berline. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Volkswagen New Beetle Convertible"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/tdmcars/vw_beetleconv.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "Wheel_FL", att = "wheel_fl", pos = Vector( 61, 45.49, 15.04 ), mz = 19.14, steer = 1 },
    { bone = "Wheel_FR", att = "wheel_fr", pos = Vector( 61, -45.43, 15.04 ), mz = 19.14, steer = 1 },
    { bone = "Wheel_RL", att = "wheel_rl", pos = Vector( -60.98, 45.49, 15.05 ), mz = 19.15, steer = 0 },
    { bone = "Wheel_RR", att = "wheel_rr", pos = Vector( -60.98, -45.52, 15.05 ), mz = 19.15, steer = 0 },
}
ENT.LPWheelRadius = 15  -- roues abaissées de 4.1 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "axe"

if CLIENT then
    ENT.CameraOffset = Vector( -270.75, 0, 115 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -96, 17.5, 13.4 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 74.07, 0, 41.14 ), angle = Angle(), width = 70.4 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 64.07, 0, 37.14 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : estimé ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : estimé / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 100.07, 72, 40.88 ) },
        { offset = Vector( 100.07, -72, 40.88 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 101.07, 75, 40.88 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 101.07, -75, 40.88 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -81.2, 31.1, 39 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -81.2, -31.1, 39 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -81.2, 31.1, 39 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -81.2, -31.1, 39 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -85.3, 32.9, 36.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -85.3, -32.9, 36.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -85.5, 29.2, 36 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -85.5, -29.2, 36 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 98.07, 78, 40.88 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 98.07, -78, 40.88 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "police_cruiser" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 850

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -13.16, 16.56, 18.2 ), ang = Angle( 0, 270, 0 ), exit = Vector( -13.16, 123, 10 ) },
        { pos = Vector( -8.16, -16.56, 18.2 ), ang = Angle( 0, 270, 0 ), exit = Vector( -8.16, -123, 10 ) },
        { pos = Vector( -51.16, 16.56, 19.2 ), ang = Angle( 0, 270, 0 ), exit = Vector( -51.16, 123, 10 ) },
        { pos = Vector( -51.16, -16.56, 19.2 ), ang = Angle( 0, 270, 0 ), exit = Vector( -51.16, -123, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 8,
        SpringStrength = 700,
        SpringDamper = 2500,
        BrakePower = 2800,
        ForwardTractionMax = 2600,
        SideTractionMultiplier = 20,
        SideTractionMaxAng = 25,
        MinRPMTorque = 3600,
        MaxRPMTorque = 4400,
        DifferentialRatio = 0.6,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.4,
        MaxSteerAngle = 35,
        CounterSteer = 0.3,

    }
end

