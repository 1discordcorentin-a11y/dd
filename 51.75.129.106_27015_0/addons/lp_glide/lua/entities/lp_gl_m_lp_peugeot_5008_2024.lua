-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_lp_peugeot_5008_2024.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/lp_vehicules/peugeot_5008_2024.mdl
    (Peugeot 5008 2024) — modèle converti par nos soins (pack Workshop « Liberty Paris - Peugeot 5008 »).
    Modèle d'origine : « Peugeot 5008 - French National Police Car » par bskdisplay (CGTrader).
    ÉCRIT À LA MAIN (11/11/2026) : ne fait pas partie des fichiers générés par tools/generer.py.
    Profil de conduite : suv. Non spawnable : le véhicule jouable est la variante lp_gl_police_peugeot_5008.
    Roues : os wheel_fl / wheel_fr / wheel_rl / wheel_rr placés au centre de chaque roue (mode « os »).
    Positions des roues, phares, feux et gyrophares : calculées sur la géométrie du modèle (1 m = 47,5 unités, comme nos autres véhicules).
    Sièges et échappement : ESTIMÉS, à relever en jeu avec lp_glide_pos.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Peugeot 5008 2024"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/lp_vehicules/peugeot_5008_2024.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide : X avant, Y gauche, Z haut)
ENT.LPWheels = {
    { bone = "wheel_fl", att = "wheel_fl", pos = Vector( 63.38, 37.37, 17.29 ), steer = 1 },
    { bone = "wheel_fr", att = "wheel_fr", pos = Vector( 63.38, -37.30, 17.29 ), steer = 1 },
    { bone = "wheel_rl", att = "wheel_rl", pos = Vector( -71.95, 37.47, 17.29 ), steer = 0 },
    { bone = "wheel_rr", att = "wheel_rr", pos = Vector( -71.95, -37.40, 17.29 ), steer = 0 },
}
ENT.LPWheelRadius = 16.7
ENT.AngularDrag = Vector( -5, -1, -3 )

if CLIENT then
    ENT.CameraOffset = Vector( -271.5, 0, 101.4 )

    -- Estimé : à relever avec lp_glide_pos
    ENT.ExhaustOffsets = {
        { pos = Vector( -108.6, 23.5, 12.7 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 94.1, 0, 39.8 ), angle = Angle(), width = 40 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 83.3, 0, 36.2 ), angle = Angle() },
    }

    -- Phares, feux : positions lues sur le modèle
    ENT.Headlights = {
        { offset = Vector( 90.5, 29.9, 43 ) },
        { offset = Vector( 90.5, -29.9, 43 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 91.4, 30.8, 43 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 91.4, -30.8, 43 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 96.4, 35.3, 34.4 ), dir = Vector( 1, 0, 0 ), size = 14 },     -- griffes de jour
        { type = "headlight", offset = Vector( 96.4, -35.3, 34.4 ), dir = Vector( 1, 0, 0 ), size = 14 },
        { type = "taillight", offset = Vector( -107.7, 25.3, 53.4 ), dir = Vector( -1, 0, 0 ), size = 16 },
        { type = "taillight", offset = Vector( -107.7, -25.3, 53.4 ), dir = Vector( -1, 0, 0 ), size = 16 },
        { type = "taillight", offset = Vector( -101.4, 34.8, 53.4 ), dir = Vector( -0.8, 0.4, 0 ), size = 12 },
        { type = "taillight", offset = Vector( -101.4, -34.8, 53.4 ), dir = Vector( -0.8, -0.4, 0 ), size = 12 },
        { type = "brake", offset = Vector( -107.7, 25.3, 53.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -107.7, -25.3, 53.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -103.6, 0, 70.9 ), dir = Vector( -1, 0, 0 ), size = 14 },        -- troisième feu stop
        { type = "reverse", offset = Vector( -108.1, 19, 53.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -108.1, -19, 53.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -99.5, 36.2, 53.4 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -99.5, -36.2, 53.4 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 86.9, 36.6, 43 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 86.9, -36.6, 43 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "asea" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1200

    -- Places ESTIMÉES (à régler avec lp_glide_pos) : conducteur à gauche, 5 places
    ENT.LPSeats = {
        { pos = Vector( -5.4, 17.6, 24.9 ), ang = Angle( 0, 270, 0 ), exit = Vector( -5.4, 79.6, 9 ) },
        { pos = Vector( -5.4, -17.6, 24.9 ), ang = Angle( 0, 270, 0 ), exit = Vector( -5.4, -79.6, 9 ) },
        { pos = Vector( -45.2, 17.6, 25.8 ), ang = Angle( 0, 270, 0 ), exit = Vector( -45.2, 79.6, 9 ) },
        { pos = Vector( -45.2, -17.6, 25.8 ), ang = Angle( 0, 270, 0 ), exit = Vector( -45.2, -79.6, 9 ) },
        { pos = Vector( -45.2, 0, 25.8 ), ang = Angle( 0, 270, 0 ), exit = Vector( -45.2, -79.6, 9 ) },
    }

    -- Réglages repris du DS 7 Crossback (SUV de gabarit et de puissance proches), validés en jeu sur ce modèle-là ;
    -- v208 (06/12) : traction, motricité et suspension recalées au banc (claude/glide_5008_police.md). Puissance : sh_performances.
    ENT.LPEngine = {
        SuspensionLength = 9,
        SpringStrength = 1250,      -- v208 : 1150 → 1250 (roulis 4,7° → 3,9°, reste confortable)
        SpringDamper = 3600,        -- v208 : 3300 → 3600 (pas de rebond)
        BrakePower = 4200,
        ForwardTractionMax = 4500,  -- v208 : motricité (patinage au départ 2,2 s → 0,5 s)
        SideTractionMultiplier = 20,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4800,
        MaxRPMTorque = 5600,
        DifferentialRatio = 0.62,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 1,      -- v208 : traction pure, comme le vrai 5008 (avant : 85 % avant / 15 % arrière)
        MaxSteerAngle = 37,
        CounterSteer = 0.3,
        MaxRPM = 5500,
        TurboCharged = true,
        SideTractionMin = 1500,
        SteerConeMaxSpeed = 1500,
        SteerConeMaxAngle = 0.3,
        SteerConeChangeRate = 8,
    }
end

