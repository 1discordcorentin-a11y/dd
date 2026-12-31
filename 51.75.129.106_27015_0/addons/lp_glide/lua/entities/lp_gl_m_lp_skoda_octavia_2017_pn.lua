-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_lp_skoda_octavia_2017_pn.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/lp_vehicules/skoda_octavia_2017_pn.mdl
    (Skoda Octavia 2017 Police nationale) — modèle converti par nos soins (pack Workshop « Liberty Paris - Skoda Octavia PN »).
    Modèle d'origine : Kilian | FSM (mod FiveM « Skoda Octavia PN »), conversion autorisée par l'auteur (18/11/2026).
    ÉCRIT À LA MAIN (18/11/2026) : ne fait pas partie des fichiers générés par tools/generer.py.
    Profil de conduite : berline + retouches propres (sv_conduite), moteur et châssis propres (voir LPEngine). Non spawnable : le véhicule jouable est la variante lp_gl_police_skoda_octavia.
    Roues : os wheel_fl / wheel_fr / wheel_rl / wheel_rr au centre de chaque roue (mode « os »).
    Positions des roues, phares, feux et gyrophares : calculées sur la géométrie du modèle (1 m = 47,5 unités).
    Sièges et échappement : ESTIMÉS, à relever en jeu avec lp_glide_pos.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Skoda Octavia 2017"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/lp_vehicules/skoda_octavia_2017_pn.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide : X avant, Y gauche, Z haut)
ENT.LPWheels = {
    { bone = "wheel_fl", att = "wheel_fl", pos = Vector( 66.31, 38.43, 16.79 ), steer = 1 },
    { bone = "wheel_fr", att = "wheel_fr", pos = Vector( 66.22, -39.00, 16.74 ), steer = 1 },
    { bone = "wheel_rl", att = "wheel_rl", pos = Vector( -69.83, 38.29, 16.69 ), steer = 0 },
    { bone = "wheel_rr", att = "wheel_rr", pos = Vector( -69.87, -38.57, 16.60 ), steer = 0 },
}
ENT.LPWheelRadius = 16.8
ENT.AngularDrag = Vector( -5, -1, -3 )

if CLIENT then
    ENT.CameraOffset = Vector( -280, 0, 95 )

    -- Estimé : à relever avec lp_glide_pos
    ENT.ExhaustOffsets = {
        { pos = Vector( -120, 22, 13 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 76, 0, 40 ), angle = Angle(), width = 40 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 70, 0, 36 ), angle = Angle() },
    }

    -- Phares, feux : positions lues sur le modèle
    ENT.Headlights = {
        { offset = Vector( 89, 36, 37 ) },
        { offset = Vector( 89, -36, 37 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 89.3, 36, 37 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 89.3, -36, 37 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 90, 30, 35 ), dir = Vector( 1, 0, 0 ), size = 12 },      -- feux de jour
        { type = "headlight", offset = Vector( 90, -30, 35 ), dir = Vector( 1, 0, 0 ), size = 12 },
        { type = "taillight", offset = Vector( -117.5, 33.8, 44.1 ), dir = Vector( -1, 0, 0 ), size = 16 },
        { type = "taillight", offset = Vector( -117.5, -33.8, 44.1 ), dir = Vector( -1, 0, 0 ), size = 16 },
        { type = "brake", offset = Vector( -117.5, 32.7, 44 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -117.5, -32.7, 44 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -69.8, 0, 68.9 ), dir = Vector( -1, 0, 0 ), size = 12 },       -- troisième feu stop
        { type = "reverse", offset = Vector( -116.5, 30.4, 43.5 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -116.5, -30.4, 43.5 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -113.8, 34.3, 43.5 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -113.8, -34.3, 43.5 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 87, 39.5, 37 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 87, -39.5, 37 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 25.9, 50.5, 51.9 ), dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 8 },   -- répétiteurs des rétroviseurs
        { type = "signal_right", offset = Vector( 25.9, -50.5, 51.9 ), dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 8 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "jb700" )      -- son de 4 cylindres turbo plus rageur que la 508 (« asea »)
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1080

    -- Places ESTIMÉES d'après les os de sièges du modèle d'origine (à régler avec lp_glide_pos) : conducteur à gauche, 5 places
    ENT.LPSeats = {
        { pos = Vector( -3, 18.5, 22 ), ang = Angle( 0, 270, 0 ), exit = Vector( -3, 82, 9 ) },
        { pos = Vector( -3, -18.4, 22 ), ang = Angle( 0, 270, 0 ), exit = Vector( -3, -82, 9 ) },
        { pos = Vector( -44, 17.4, 23 ), ang = Angle( 0, 270, 0 ), exit = Vector( -44, 82, 9 ) },
        { pos = Vector( -44, -17.4, 23 ), ang = Angle( 0, 270, 0 ), exit = Vector( -44, -82, 9 ) },
        { pos = Vector( -44, 0, 23 ), ang = Angle( 0, 270, 0 ), exit = Vector( -44, -82, 9 ) },
    }

    -- Conduite PROPRE à l'Octavia, v2 (18/11, demande : « parfaite, maniable, qui tourne bien, puissante, super agréable »)
    -- Inspirée d'une Octavia RS 4x4 de police : transmission intégrale (60 % avant), gros couple turbo, direction vive.
    -- Banc hors jeu (sim_glide) : 0-100 4,4 s, 0-130 6,6 s, 247 km/h, 100-0 en 22,3 m ; rayon de virage 12 m à 70,
    -- 19 m à 90, 48 m à 130 (508 police : 16 / 25 / 55 m) ; évitement à 140 sans tête-à-queue.
    ENT.LPEngine = {
        SuspensionLength = 8,
        SpringStrength = 1350,
        SpringDamper = 4200,
        BrakePower = 5100,
        ForwardTractionMax = 4400,
        SideTractionMultiplier = 25,
        SideTractionMaxAng = 25,
        MinRPMTorque = 9500,
        MaxRPMTorque = 8200,
        DifferentialRatio = 0.58,
        TransmissionEfficiency = 0.82,
        PowerDistribution = 0.6,
        MaxSteerAngle = 40,
        CounterSteer = 0.38,
        MaxRPM = 6600,
        TurboCharged = true,
        FastTransmission = true,
        SideTractionMin = 2500,
        SteerConeMaxSpeed = 1900,
        SteerConeMaxAngle = 0.38,
        SteerConeChangeRate = 8,
    }
end

