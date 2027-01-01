-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_rytrak_rmaster2017_vsav.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/rytrak/rmaster2017_vsav.mdl
    (VSAV NEW) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : utilitaire. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : VSAV Renault Master III (BSPP), véhicule très joué : conduite soignée (15/10). Direction vive à basse vitesse (40°, réponse rapide) qui se stabilise progressivement jusqu'à ~95 km/h ; freinage franc ; boîte rapide ; adhérence latérale conservée en glisse ; suspension ferme et amortie, roulis et tangage freinés (pas de bascule ni de plongée au freinage) ; traction avant. 2 places (passager légèrement avancé). Caisse remontée (abaissé 5). Axe du véhicule à y = 0 (boîte du modèle décentrée).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "VSAV NEW"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/rytrak/rmaster2017_vsav.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 71.61, 45.29, 8.11 ), mz = 13.11, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 71.63, -45.29, 8.11 ), mz = 13.11, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -71.62, -45.29, 8.11 ), mz = 13.11, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -71.59, 45.29, 8.11 ), mz = 13.11, steer = 0 },
}
ENT.LPWheelRadius = 15.5  -- roues abaissées de 5 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "centre"
ENT.AngularDrag = Vector( -7, -1, -3 )

if CLIENT then
    ENT.CameraOffset = Vector( -278.85, 0, 122.58 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -110.1, 22.9, 1.9 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 76.26, 0, 35.11 ), angle = Angle(), width = 40.41 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 66.26, 0, 31.11 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 98.6, 26.7, 27.4 ) },
        { offset = Vector( 98.6, -26.7, 27.4 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 99.6, 29.7, 27.4 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 99.6, -29.7, 27.4 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -110.1, 38.4, 33.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -110.1, -38.4, 33.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -110.1, 38.4, 33.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -110.1, -38.4, 33.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -109.4, 38.1, 26.8 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -109.4, -38.1, 26.8 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -109.2, 38.5, 40.2 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -109.2, -38.5, 40.2 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 87.5, 34.6, 38.4 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 87.5, -34.6, 38.4 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "speedo" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1400

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( 21.34, 21.72, 24.63 ), ang = Angle( 0, 270, 0 ), exit = Vector( 21.34, 85.51, 10 ) },
        { pos = Vector( 25.34, -21.72, 24.63 ), ang = Angle( 0, 270, 0 ), exit = Vector( 25.34, -85.51, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 10,
        SpringStrength = 1500,
        SpringDamper = 4200,
        BrakePower = 4600,
        ForwardTractionMax = 3600,
        SideTractionMultiplier = 17,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4600,
        MaxRPMTorque = 5200,
        DifferentialRatio = 0.7,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.6,
        MaxSteerAngle = 40,
        CounterSteer = 0.35,
        MaxRPM = 4200,
        TurboCharged = true,
        FastTransmission = true,
        SideTractionMax = 3600,
        SideTractionMin = 1500,
        SteerConeMaxSpeed = 1400,
        SteerConeMaxAngle = 0.3,
        SteerConeChangeRate = 8,
    }
end

