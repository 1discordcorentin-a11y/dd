-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_azok30_renault_megane_4_estate_gt.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/azok30/renault_megane_4_estate_gt.mdl
    (Renault Megane 4 Estate) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : berline. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Renault Mégane IV Estate préparée type R.S. Trophy (1.8 TCe 300 ch, ~1,45 t, traction, 4Control) : très puissante, freinage fort, tenue de route sportive. Anti-retournement : roulis amorti, ressorts plus fermes, adhérence latérale un peu réduite.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Renault Megane 4 Estate"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/azok30/renault_megane_4_estate_gt.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 68.36, 43.44, 13.58 ), mz = 17.08, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 68.38, -43.44, 13.58 ), mz = 17.08, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -60.37, -43.44, 13.58 ), mz = 17.08, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -60.34, 43.44, 13.58 ), mz = 17.08, steer = 0 },
}
ENT.LPWheelRadius = 16.8  -- roues abaissées de 3.5 (lp_glide_hauteur pour régler)
ENT.AngularDrag = Vector( -5, -0.5, -3 )

if CLIENT then
    ENT.CameraOffset = Vector( -283.87, 0, 95.36 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -104, 19.3, 10.2 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 86.29, 0, 39.08 ), angle = Angle(), width = 42.53 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 76.29, 0, 35.08 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 100.2, 27.3, 29.5 ) },
        { offset = Vector( 100.2, -27.3, 29.5 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 101.2, 30.3, 29.5 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 101.2, -30.3, 29.5 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -104.9, 25.1, 37.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -104.9, -25.1, 37.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -104.9, 25.1, 37.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -104.9, -25.1, 37.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -105.6, 27.4, 39.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -105.6, -27.4, 39.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -99.2, 33.6, 40.4 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -99.2, -33.6, 40.4 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 91.4, 37.6, 31.3 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 91.4, -37.6, 31.3 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "police_cruiser" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1000

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -3.46, 19.47, 12.22 ), ang = Angle( 0, 270, 0 ), exit = Vector( -3.46, 88.16, 10 ) },
        { pos = Vector( 1.54, -19.47, 12.22 ), ang = Angle( 0, 270, 0 ), exit = Vector( 1.54, -88.16, 10 ) },
        { pos = Vector( -41.46, 19.47, 13.22 ), ang = Angle( 0, 270, 0 ), exit = Vector( -41.46, 88.16, 10 ) },
        { pos = Vector( -41.46, -19.47, 13.22 ), ang = Angle( 0, 270, 0 ), exit = Vector( -41.46, -88.16, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 8,
        SpringStrength = 1150,
        SpringDamper = 3300,
        BrakePower = 5200,
        ForwardTractionMax = 3900,
        SideTractionMultiplier = 21,
        SideTractionMaxAng = 25,
        MinRPMTorque = 6000,
        MaxRPMTorque = 6900,
        DifferentialRatio = 0.6,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.65,
        MaxSteerAngle = 35,
        CounterSteer = 0.3,
        MaxRPM = 6800,
        TurboCharged = true,
        SideTractionMax = 4300,
        SideTractionMin = 1700,
    }
end

