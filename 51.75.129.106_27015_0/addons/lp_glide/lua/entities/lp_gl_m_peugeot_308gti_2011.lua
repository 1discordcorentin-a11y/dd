-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_peugeot_308gti_2011.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/crsk_autos/peugeot/308gti_2011.mdl
    (AUTO ECOLE) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : berline. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Peugeot 308 (CrSk, base 308 GTi 2011) : rayon du pneu visible 16,8 (script 15 : roues dans le sol), suspension raffermie (affaissement), feux relevés (15/10). Conduite par variante : auto-école en citadine, GTi à faire en sportive.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "AUTO ECOLE"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/crsk_autos/peugeot/308gti_2011.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "Rig_Buggy.Wheel_FL_Rotate", att = "wheel_fl", pos = Vector( 57.36, 42.62, 14.5 ), steer = 1 },
    { bone = "Rig_Buggy.Wheel_FR_Rotate", att = "wheel_fr", pos = Vector( 57.16, -42.9, 14.3 ), steer = 1 },
    { bone = "Rig_Buggy.Wheel_RL", att = "wheel_rl", pos = Vector( -72.35, 42.94, 14.5 ), steer = 0 },
    { bone = "Rig_Buggy.Wheel_RR", att = "wheel_rr", pos = Vector( -72.55, -42.59, 14.3 ), steer = 0 },
}
ENT.LPWheelRadius = 16.8
ENT.LPWheelMode = "centre"


if CLIENT then
    ENT.CameraOffset = Vector( -278.3, 0, 119.99 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -109.7, 23.9, 13.8 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 76.08, 0, 36.4 ), angle = Angle(), width = 41.19 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 66.08, 0, 32.4 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 91.4, 24.9, 32.8 ) },
        { offset = Vector( 91.4, -24.9, 32.8 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 92.4, 27.9, 32.8 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 92.4, -27.9, 32.8 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -102, 34.1, 42.7 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -102, -34.1, 42.7 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -102, 34.1, 42.7 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -102, -34.1, 42.7 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -105.2, 31.4, 36.9 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -105.2, -31.4, 36.9 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -100.4, 38.8, 39 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -100.4, -38.8, 39 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 77.3, 38.9, 38.2 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 77.3, -38.9, 38.2 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "police_cruiser" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 900

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -15.76, 16.98, 19.8 ), ang = Angle( 0, 270, 0 ), exit = Vector( -15.76, 86.49, 10 ) },
        { pos = Vector( -10.76, -16.98, 19.8 ), ang = Angle( 0, 270, 0 ), exit = Vector( -10.76, -86.49, 10 ) },
        { pos = Vector( -53.76, 16.98, 20.8 ), ang = Angle( 0, 270, 0 ), exit = Vector( -53.76, 86.49, 10 ) },
        { pos = Vector( -53.76, -16.98, 20.8 ), ang = Angle( 0, 270, 0 ), exit = Vector( -53.76, -86.49, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 8,
        SpringStrength = 1000,
        SpringDamper = 3000,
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

