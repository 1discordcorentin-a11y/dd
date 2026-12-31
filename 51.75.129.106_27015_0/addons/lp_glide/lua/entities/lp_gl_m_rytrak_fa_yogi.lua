-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_rytrak_fa_yogi.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/rytrak/fa_yogi.mdl
    (FA) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : utilitaire. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : FA (fourgon d'appui BSPP, Iveco Eurocargo) : rayon du pneu visible (~20, script 17,5), caisse remontée (abaissé 2) et suspension plus ferme pour un porteur chargé (15/10). Arrière remonté de 4 de plus (abaisse_arriere) ; places reculées de 6 (12 : conducteur dans le dossier) (pieds du conducteur sortaient à l'avant).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "FA"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/rytrak/fa_yogi.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 88.8, 55.16, 15 ), mz = 17, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 88.81, -38.16, 15 ), mz = 17, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -46.56, -43.19, 11 ), mz = 17, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -46.53, 60.66, 11 ), mz = 17, steer = 0 },
}
ENT.LPWheelRadius = 20  -- roues abaissées de 2 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "centre"


if CLIENT then
    ENT.CameraOffset = Vector( -323.14, 0, 140.76 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -115, 32.1, 10.2 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 121.71, 8.27, 39 ), angle = Angle(), width = 43.27 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 111.71, 8.27, 35 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 140, 33.53, 19.8 ) },
        { offset = Vector( 140, -17, 19.8 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 141, 36.53, 19.8 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 141, -20, 19.8 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -116.5, 51.1, 57.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -116.5, -34.57, 57.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -116.5, 51.1, 57.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -116.5, -34.57, 57.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -118.5, 46.6, 62.5 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -118.5, -30.07, 62.5 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -118.2, 51.5, 62.2 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -118.2, -34.97, 62.2 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 135.7, 46.33, 20.2 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 135.7, -29.8, 20.2 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "speedo" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1500

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( 87.56, 30.06, 36.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( 87.56, 97.35, 10 ) },
        { pos = Vector( 92.56, -13.53, 36.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( 92.56, -80.82, 10 ) },
        { pos = Vector( 49.56, 30.06, 37.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( 49.56, 97.35, 10 ) },
        { pos = Vector( 49.56, -13.53, 37.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( 49.56, -80.82, 10 ) },
        { pos = Vector( 17.56, 30.06, 37.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( 17.56, 97.35, 10 ) },
        { pos = Vector( 17.56, -13.53, 37.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( 17.56, -80.82, 10 ) },
        { pos = Vector( -14.44, 30.06, 37.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( -14.44, 97.35, 10 ) },
        { pos = Vector( -14.44, -13.53, 37.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( -14.44, -80.82, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 10,
        SpringStrength = 1500,
        SpringDamper = 4200,
        BrakePower = 3800,
        ForwardTractionMax = 3000,
        SideTractionMultiplier = 18,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4200,
        MaxRPMTorque = 5000,
        DifferentialRatio = 0.68,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.5,
        MaxSteerAngle = 33,
        CounterSteer = 0.3,

    }
end

