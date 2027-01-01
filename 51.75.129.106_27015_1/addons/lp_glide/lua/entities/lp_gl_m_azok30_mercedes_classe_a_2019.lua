-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_azok30_mercedes_classe_a_2019.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/azok30/mercedes_classe_a_2019.mdl
    (Mercedes-Benz Classe A 2019) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : berline. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Mercedes Classe A 2019 (type A35 AMG ~306 ch, ~1,5 t, 4MATIC) : petite sportive compacte, conduite soignée (15/10). Turbo vif et boîte rapide, direction directe et précise qui se stabilise à vitesse, train avant incisif, arrière qui suit sans décrocher, roulis et tangage tenus, gros freinage. Caisse remontée (posée au sol : roues abaissées de 6, rayon 16, ressorts plus fermes).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Mercedes-Benz Classe A 2019"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/azok30/mercedes_classe_a_2019.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 44.23, 41.76, 8.61 ), mz = 14.61, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 44.25, -41.76, 8.61 ), mz = 14.61, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -81.5, -41.76, 8.61 ), mz = 14.61, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -81.47, 41.76, 8.61 ), mz = 14.61, steer = 0 },
}
ENT.LPWheelRadius = 16  -- roues abaissées de 6 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "centre"
ENT.AngularDrag = Vector( -5, -1, -2.5 )
ENT.LPPopsBangs = 1

if CLIENT then
    ENT.CameraOffset = Vector( -272.56, 0, 91.82 )

    -- Échappements relevés en jeu (un côté, symétrie)
    ENT.ExhaustOffsets = {
        { pos = Vector( -113.8, 24.4, 4.8 ) },
        { pos = Vector( -113.8, -24.4, 4.8 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 57.3, 0, 36.61 ), angle = Angle(), width = 36.08 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 47.3, 0, 32.61 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 74.2, 25, 20.2 ) },
        { offset = Vector( 74.2, -25, 20.2 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 75.2, 28, 20.2 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 75.2, -28, 20.2 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -109.9, 29.6, 33.8 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -109.9, -29.6, 33.8 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -109.9, 29.6, 33.8 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -109.9, -29.6, 33.8 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -110.7, 22.8, 32.6 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -110.7, -22.8, 32.6 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -111.2, 29.7, 29.5 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -111.2, -29.7, 29.5 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 72.6, 34.5, 23.9 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 72.6, -34.5, 23.9 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "jb700" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1000

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -27.17, 16.31, 6.96 ), ang = Angle( 0, 270, 0 ), exit = Vector( -27.17, 80.1, 10 ) },
        { pos = Vector( -22.17, -16.31, 6.96 ), ang = Angle( 0, 270, 0 ), exit = Vector( -22.17, -80.1, 10 ) },
        { pos = Vector( -65.17, 16.31, 7.96 ), ang = Angle( 0, 270, 0 ), exit = Vector( -65.17, 80.1, 10 ) },
        { pos = Vector( -65.17, -16.31, 7.96 ), ang = Angle( 0, 270, 0 ), exit = Vector( -65.17, -80.1, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 7,
        SpringStrength = 1150,
        SpringDamper = 3500,
        BrakePower = 4900,
        ForwardTractionMax = 3700,
        SideTractionMultiplier = 23,
        SideTractionMaxAng = 25,
        MinRPMTorque = 5800,
        MaxRPMTorque = 6700,
        DifferentialRatio = 0.6,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.3,
        MaxSteerAngle = 38,
        CounterSteer = 0.35,
        MaxRPM = 6500,
        TurboCharged = true,
        FastTransmission = true,
        SideTractionMaxAng = 24,
        SideTractionMin = 1800,
        SteerConeMaxSpeed = 1800,
        SteerConeMaxAngle = 0.38,
        SteerConeChangeRate = 10,
    }
end

