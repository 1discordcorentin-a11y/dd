-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_azok30_renault_zoe.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/azok30/renault_zoe.mdl
    (Renault Zoe) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : berline. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Renault Zoé (électrique ~135 ch, ~1,5 t, traction) : citadine électrique (15/10). Un seul rapport (pas de passage de vitesses), couple maximal dès le départ qui baisse avec la vitesse (démarrages vifs au feu, reprises franches jusqu'à ~90 km/h, plafond ~140 km/h), pas de turbo, pas d'échappement ni de pétarades, sifflement électrique au lieu d'un moteur thermique. Lourde (batterie basse) : roulis faible, très stable ; direction vive et légère en ville (braquage 40°) ; freinage franc. Caisse remontée (roues abaissées de 6, rayon 15,5). Roues en mode os (modèle Azok30).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Renault Zoe"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/azok30/renault_zoe.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 56.74, 36.58, 8.29 ), mz = 14.29, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 56.75, -36.58, 8.29 ), mz = 14.29, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -52.56, -36.58, 8.29 ), mz = 14.29, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -52.54, 36.58, 8.29 ), mz = 14.29, steer = 0 },
}
ENT.LPWheelRadius = 15.5  -- roues abaissées de 6 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "centre"
ENT.AngularDrag = Vector( -6, -1.5, -2 )
-- Électrique : un seul rapport (pas de passage de vitesses), pas de démarreur,
-- d'échappement ni de pétarades ; son de moteur électrique (LPGlide.SON_ELECTRIQUE)
ENT.LPGears = { [-1] = 1.6, [0] = 0, [1] = 1.0 }
ENT.StartSound = ""
ENT.StoppedSound = ""
ENT.ExhaustPopSound = ""
ENT.InternalGearSwitchSound = ""
ENT.ExternalGearSwitchSound = ""


if CLIENT then
    ENT.CameraOffset = Vector( -263.56, 0, 99.79 )

    ENT.ExhaustOffsets = {} -- électrique : pas d'échappement

    ENT.EngineSmokeStrips = {
        { offset = Vector( 62.39, 0, 36.29 ), angle = Angle(), width = 32.68 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 52.39, 0, 32.29 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 78.9, 20.7, 28.4 ) },
        { offset = Vector( 78.9, -20.7, 28.4 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 79.9, 23.7, 28.4 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 79.9, -23.7, 28.4 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -66.3, 28.5, 35.5 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -66.3, -28.5, 35.5 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -66.3, 28.5, 35.5 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -66.3, -28.5, 35.5 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -64.7, 30.4, 38.5 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -64.7, -30.4, 38.5 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -68.6, 28.3, 33.6 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -68.6, -28.3, 33.6 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 74.2, 28, 30.3 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 74.2, -28, 30.3 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadJSON( LPGlide.SON_ELECTRIQUE )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1000

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -3.62, 14.07, 13.32 ), ang = Angle( 0, 270, 0 ), exit = Vector( -3.62, 75.85, 10 ) },
        { pos = Vector( 1.38, -14.07, 13.32 ), ang = Angle( 0, 270, 0 ), exit = Vector( 1.38, -75.85, 10 ) },
        { pos = Vector( -41.62, 14.07, 14.32 ), ang = Angle( 0, 270, 0 ), exit = Vector( -41.62, 75.85, 10 ) },
        { pos = Vector( -41.62, -14.07, 14.32 ), ang = Angle( 0, 270, 0 ), exit = Vector( -41.62, -75.85, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 8,
        SpringStrength = 1150,
        SpringDamper = 3400,
        BrakePower = 4400,
        ForwardTractionMax = 3200,
        SideTractionMultiplier = 22,
        SideTractionMaxAng = 25,
        MinRPMTorque = 7000,
        MaxRPMTorque = 4000,
        DifferentialRatio = 1.0,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.8,
        MaxSteerAngle = 40,
        CounterSteer = 0.3,
        MaxRPM = 10000,
        TurboCharged = false,
        SideTractionMaxAng = 26,
        SideTractionMax = 3600,
        SideTractionMin = 1700,
        SteerConeMaxSpeed = 1600,
        SteerConeMaxAngle = 0.36,
        SteerConeChangeRate = 11,
    }
end

