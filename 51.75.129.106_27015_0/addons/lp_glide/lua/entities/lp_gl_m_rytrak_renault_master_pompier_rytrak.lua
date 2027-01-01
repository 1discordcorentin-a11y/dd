-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_rytrak_renault_master_pompier_rytrak.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/rytrak/renault_master_pompier_rytrak.mdl
    (Ambulance Réanimation) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : utilitaire. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Renault Master III ambulance de réanimation BSPP (cellule sanitaire, ~3,5 t, traction, très haut) : réglages du Master validé (RAID), un peu plus lourd et plus amorti en roulis. Roues : rayon du pneu visible (~16) et roues à leur place dans les passages (le rayon 13,5/11,5 du script d'origine et l'abaissement automatique les enfonçaient dans le sol et sous la caisse). Axe du véhicule à y = -1,2 (milieu des roues) : la boîte du modèle est décalée de 13 par une pièce qui dépasse à droite. 15/10 : caisse remontée (roues abaissées de 5, ressorts plus fermes : la cellule chargée tassait la suspension) ; braquage 42° (empattement long).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Ambulance Réanimation"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/rytrak/renault_master_pompier_rytrak.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 69.3, 42.25, 14.3 ), mz = 19.3, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 69.31, -44.72, 14.3 ), mz = 19.3, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -72.5, -45.41, 12.61 ), mz = 17.61, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -72.47, 45.5, 12.61 ), mz = 17.61, steer = 0 },
}
ENT.LPWheelRadius = 16  -- roues abaissées de 5 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "centre"
ENT.AngularDrag = Vector( -6, -0.5, -3 )

if CLIENT then
    ENT.CameraOffset = Vector( -303.79, 0, 131.37 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -130.2, 28.5, 4.9 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 72.14, -1.2, 40.45 ), angle = Angle(), width = 37.38 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 62.14, -1.2, 36.45 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 96, 22.4, 36.6 ) },
        { offset = Vector( 96, -24.8, 36.6 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 97, 25.4, 36.6 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 97, -27.8, 36.6 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -131.2, 37.6, 36.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -131.2, -40, 36.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -131.2, 37.6, 36.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -131.2, -40, 36.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -131.2, 37.6, 31.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -131.2, -40, 31.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -131.2, 37.5, 39.2 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -131.2, -39.9, 39.2 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 88, 29.3, 43.8 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 88, -31.7, 43.8 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "speedo" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1450

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( 19.09, 21.3, 24.53 ), ang = Angle( 0, 270, 0 ), exit = Vector( 19.09, 80.53, 10 ) },
        { pos = Vector( 24.09, -23.7, 24.53 ), ang = Angle( 0, 270, 0 ), exit = Vector( 24.09, -82.93, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 10,
        SpringStrength = 1500,
        SpringDamper = 4000,
        BrakePower = 4000,
        ForwardTractionMax = 3200,
        SideTractionMultiplier = 16,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4000,
        MaxRPMTorque = 4600,
        DifferentialRatio = 0.7,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.6,
        MaxSteerAngle = 42,
        CounterSteer = 0.3,
        MaxRPM = 4200,
        TurboCharged = true,
        SideTractionMax = 3400,
        SideTractionMin = 1300,
    }
end

