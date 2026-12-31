-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_metrohd_vw_passat_variant.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/metrohd/vw_passat_variant.mdl
    (VW Passat Variant R-Line) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : berline. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : VW Passat B8 Variant (2.0 TDI 190-240 ch, ~1,7 t, souvent 4Motion) : break routier stable, bon freinage, polyvalent. Version BAC puissante (2.0 TSI ~280 ch type « R-Line » préparée) à la demande.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "VW Passat Variant R-Line"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/metrohd/vw_passat_variant.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "Wheel_FL_Rotate", att = "wheel_fl", pos = Vector( 74.89, 44.19, 19.94 ), mz = 21.44, steer = 1 },
    { bone = "Wheel_FR_Rotate", att = "wheel_fr", pos = Vector( 74.89, -44.19, 19.94 ), mz = 21.44, steer = 1 },
    { bone = "Wheel_RL", att = "wheel_rl", pos = Vector( -63.43, 44.18, 18.97 ), mz = 20.47, steer = 0 },
    { bone = "Wheel_RR", att = "wheel_rr", pos = Vector( -63.43, -44.19, 18.97 ), mz = 20.47, steer = 0 },
}
ENT.LPWheelRadius = 16.5  -- roues abaissées de 1.5 (lp_glide_hauteur pour régler)


if CLIENT then
    ENT.CameraOffset = Vector( -288.44, 0, 107.33 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -110.2, 26.5, 18.6 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 87.87, 0, 42.95 ), angle = Angle(), width = 41.9 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 77.87, 0, 38.95 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 106.9, 26.6, 36.1 ) },
        { offset = Vector( 106.9, -26.6, 36.1 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 107.9, 29.6, 36.1 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 107.9, -29.6, 36.1 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -111.4, 33, 46.6 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -111.4, -33, 46.6 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -111.4, 33, 46.6 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -111.4, -33, 46.6 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -114.2, 24.6, 49.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -114.2, -24.6, 49.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -115.2, 25.1, 46.6 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -115.2, -25.1, 46.6 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 102.8, 36.4, 37.3 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 102.8, -36.4, 37.3 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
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
        { pos = Vector( -2.71, 18.04, 16.5 ), ang = Angle( 0, 270, 0 ), exit = Vector( -2.71, 87.37, 10 ) },
        { pos = Vector( 2.29, -18.04, 16.5 ), ang = Angle( 0, 270, 0 ), exit = Vector( 2.29, -87.37, 10 ) },
        { pos = Vector( -40.71, 18.04, 17.5 ), ang = Angle( 0, 270, 0 ), exit = Vector( -40.71, 87.37, 10 ) },
        { pos = Vector( -40.71, -18.04, 17.5 ), ang = Angle( 0, 270, 0 ), exit = Vector( -40.71, -87.37, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 8,
        SpringStrength = 850,
        SpringDamper = 2700,
        BrakePower = 4600,
        ForwardTractionMax = 3700,
        SideTractionMultiplier = 22,
        SideTractionMaxAng = 25,
        MinRPMTorque = 5800,
        MaxRPMTorque = 6600,
        DifferentialRatio = 0.62,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.2,
        MaxSteerAngle = 34,
        CounterSteer = 0.3,
        MaxRPM = 6200,
        TurboCharged = true,
        SideTractionMax = 4600,
        SideTractionMin = 1800,
    }
end

