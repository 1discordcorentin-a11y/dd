-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_lonewolfie_merc_sprinter_openchassis.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/lonewolfie/merc_sprinter_openchassis.mdl
    (DEPANNEUSE) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : utilitaire. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Mercedes Sprinter châssis-cabine + plateau de dépannage (Azok30, 909572879) — 23/10 : réglages du SWB, plus lourd (plateau ≈ 600 kg), empattement plus long (206 u) donc un peu moins vif en virage. Cabine 44 u plus en avant que le SWB (feux avant décalés d'autant) ; feux arrière ESTIMÉS sous le plateau : à relever en jeu avec lp_glide_pos.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "DEPANNEUSE"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/lonewolfie/merc_sprinter_openchassis.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "Bone_WFL", att = "wheel_fl", pos = Vector( 137.81, 38.06, 15.86 ), mz = 19.06, steer = 1 },
    { bone = "Bone_WFR", att = "wheel_fr", pos = Vector( 137.81, -38.34, 15.86 ), mz = 19.06, steer = 1 },
    { bone = "Bone_WRL", att = "wheel_rl", pos = Vector( -68.35, 40.08, 15.85 ), mz = 19.05, steer = 0 },
    { bone = "Bone_WRR", att = "wheel_rr", pos = Vector( -68.35, -40.36, 15.85 ), mz = 19.05, steer = 0 },
}
ENT.LPWheelRadius = 16  -- roues abaissées de 3.2 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "axe"
ENT.AngularDrag = Vector( -5, -0.5, -1.5 )
ENT.LPInertieFacteur = Vector( 1, 1, 0.6 )

if CLIENT then
    ENT.CameraOffset = Vector( -326.46, 0, 159.21 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -120, 27.1, 16.2 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 150.08, 0, 41.05 ), angle = Angle(), width = 46.85 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 140.08, 0, 37.05 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 171.9, 27.8, 39.6 ) },
        { offset = Vector( 171.9, -27.8, 39.6 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 172.9, 30.8, 39.6 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 172.9, -30.8, 39.6 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -132, 44, 28 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -132, -44, 28 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -132, 44, 28 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -132, -44, 28 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -132, 32, 28 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -132, -32, 28 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -132, 38, 28 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -132, -38, 28 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 168.7, 34.9, 44.6 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 168.7, -34.9, 44.6 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "speedo" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1700

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( 81.62, 21.49, 37.29 ), ang = Angle( 0, 270, 0 ), exit = Vector( 81.62, 93.56, 10 ) },
        { pos = Vector( 86.62, -21.49, 37.29 ), ang = Angle( 0, 270, 0 ), exit = Vector( 86.62, -93.56, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 10,
        SpringStrength = 1250,
        SpringDamper = 3600,
        BrakePower = 4800,
        ForwardTractionMax = 3500,
        SideTractionMultiplier = 22,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4600,
        MaxRPMTorque = 5000,
        DifferentialRatio = 0.68,
        TransmissionEfficiency = 0.8,
        PowerDistribution = -0.6,
        MaxSteerAngle = 40,
        CounterSteer = 0.3,
        MaxRPM = 4500,
        TurboCharged = true,
        FastTransmission = true,
        SideTractionMax = 4800,
        SideTractionMin = 2000,
        SteerConeMaxSpeed = 1900,
        SteerConeMaxAngle = 0.45,
        SteerConeChangeRate = 12,
        SideTractionMaxAng = 28,
    }
end

