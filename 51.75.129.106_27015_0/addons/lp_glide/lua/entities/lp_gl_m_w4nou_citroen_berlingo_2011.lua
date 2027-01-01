-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_w4nou_citroen_berlingo_2011.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/w4nou/citroen_berlingo_2011.mdl
    (Citroen Berlingo) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : berline. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Citroën Berlingo II (W4nou) : roues recentrées sur la jante (09/11, roues « mal axées » en mode os). Caisse baissée de 4 (abaisse 6,6 → 2,6) à la demande du 09/11.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Citroen Berlingo"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/w4nou/citroen_berlingo_2011.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 59.83, 42.01, 12.12 ), mz = 14.72, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 59.84, -42.01, 12.12 ), mz = 14.72, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -62, -42.86, 12.13 ), mz = 14.73, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -61.97, 42.86, 12.13 ), mz = 14.73, steer = 0 },
}
ENT.LPWheelRadius = 14  -- roues abaissées de 2.6 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "centre"

if CLIENT then
    ENT.CameraOffset = Vector( -271.29, 0, 112.65 )

    ENT.ExhaustOffsets = {
        { pos = Vector( -92.29, -22.65, 8 ) }, -- estimé
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 72.29, 0, 36.73 ), angle = Angle(), width = 36.23 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 62.29, 0, 32.73 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : estimé ; feux arrière : estimé ; recul : estimé ; clignotants : estimé / estimé
    ENT.Headlights = {
        { offset = Vector( 98.29, 29.28, 35.22 ) },
        { offset = Vector( 98.29, -29.29, 35.22 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 99.29, 32.28, 35.22 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 99.29, -32.29, 35.22 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -98.29, 32.28, 45.77 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -98.29, -32.29, 45.77 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -98.29, 32.28, 45.77 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -98.29, -32.29, 45.77 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -98.29, 26.28, 42.77 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -98.29, -26.29, 42.77 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -97.29, 35.28, 45.77 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -97.29, -35.29, 45.77 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 96.29, 35.28, 35.22 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 96.29, -35.29, 35.22 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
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
        { pos = Vector( -4.17, 14.55, 15.84 ), ang = Angle( 0, 270, 0 ), exit = Vector( -4.17, 80.28, 10 ) },
        { pos = Vector( -4.17, -14.56, 15.84 ), ang = Angle( 0, 270, 0 ), exit = Vector( -4.17, -80.29, 10 ) },
        { pos = Vector( -42.17, 14.55, 16.84 ), ang = Angle( 0, 270, 0 ), exit = Vector( -42.17, 80.28, 10 ) },
        { pos = Vector( -42.17, -14.56, 16.84 ), ang = Angle( 0, 270, 0 ), exit = Vector( -42.17, -80.29, 10 ) },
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

