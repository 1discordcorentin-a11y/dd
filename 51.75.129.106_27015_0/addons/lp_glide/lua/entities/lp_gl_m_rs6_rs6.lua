-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_rs6_rs6.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/jm_cars/audi/rs6/rs6.mdl
    (Audi RS6 2020) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : berline. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Audi RS6 Avant C8 2020 (JustMark, Workshop 2187445668 ; requiert DKAddons Base) : V8 4.0 TFSI biturbo 600 ch / 800 Nm, ~2,1 t, quattro 40/60, boîte 8 rapports, suspension pneumatique (06/12). Break sportif premium : très stable, précis, puissant mais maîtrisé. Positions des feux et échappements mesurées sur le maillage (matériaux du modèle), pas en jeu. Réglages calibrés au banc hors jeu (voir claude/glide_rs6.md). Roues « voilées » en jeu (06/12, vidéo) : en mode centre, la moyenne des sommets de la jante est à 0,6 sous l'os (rayons asymétriques) → centre pris sur la boîte englobante (LPWheelCentreBoite, à 0,2 de l'os).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Audi RS6 2020"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/jm_cars/audi/rs6/rs6.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "wh_fl_spin", att = "wheel_fl", pos = Vector( 72.2, 44.2, 23.57 ), steer = 1 },
    { bone = "wh_fr_spin", att = "wheel_fr", pos = Vector( 72.28, -43.75, 23.57 ), steer = 1 },
    { bone = "wh_rl_spin", att = "wheel_rl", pos = Vector( -69.47, 44.2, 23.49 ), steer = 0 },
    { bone = "wh_rr_spin", att = "wheel_rr", pos = Vector( -69.39, -43.75, 23.49 ), steer = 0 },
}
ENT.LPWheelRadius = 17.4
ENT.AngularDrag = Vector( -3.5, -1.5, -4 )
ENT.LPPopsBangs = 1
ENT.LPWheelMode = "centre"
ENT.LPWheelCentreBoite = true
ENT.LPGears = { [-1] = 3.46, [0] = 0, [1] = 5, [2] = 3.2, [3] = 2.14, [4] = 1.72, [5] = 1.31, [6] = 1, [7] = 0.82, [8] = 0.64 }

if CLIENT then
    ENT.CameraOffset = Vector( -290.77, 0, 107.91 )

    -- Échappements relevés en jeu (un côté, symétrie)
    ENT.ExhaustOffsets = {
        { pos = Vector( -121, 29, 22 ) },
        { pos = Vector( -121, -29, 22 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 88.5, 0, 45.53 ), angle = Angle(), width = 40.29 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 78.5, 0, 41.53 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : mesuré sur le maillage ; feux arrière : mesuré sur le maillage ; recul : mesuré sur le maillage ; clignotants : mesuré sur le maillage / mesuré sur le maillage
    ENT.Headlights = {
        { offset = Vector( 108, 31, 41 ) },
        { offset = Vector( 108, -31, 41 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 109, 34, 41 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 109, -34, 41 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -117.5, 28.5, 46.5 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -117.5, -28.5, 46.5 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -117.5, 28.5, 46.5 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -117.5, -28.5, 46.5 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -117.5, 21, 46 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -117.5, -21, 46 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -116.5, 31, 50 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -116.5, -31, 50 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 105, 40, 42 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 105, -40, 42 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "dukes" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1300

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -5.2, 16.34, 25.02 ), ang = Angle( 0, 270, 0 ), exit = Vector( -5.2, 85.36, 10 ) },
        { pos = Vector( -5.2, -16.34, 25.02 ), ang = Angle( 0, 270, 0 ), exit = Vector( -5.2, -85.36, 10 ) },
        { pos = Vector( -52, 17, 27.5 ), ang = Angle( 0, 270, 0 ), exit = Vector( -52, 85.36, 10 ) },
        { pos = Vector( -52, -17, 27.5 ), ang = Angle( 0, 270, 0 ), exit = Vector( -52, -85.36, 10 ) },
        { pos = Vector( -52, 0, 27.5 ), ang = Angle( 0, 270, 0 ), exit = Vector( -52, 85.36, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 8,
        SpringStrength = 1550,
        SpringDamper = 4400,
        BrakePower = 5200,
        ForwardTractionMax = 4800,
        SideTractionMultiplier = 24,
        SideTractionMaxAng = 25,
        MinRPMTorque = 12500,
        MaxRPMTorque = 11600,
        DifferentialRatio = 0.445,
        TransmissionEfficiency = 0.8,
        PowerDistribution = -0.2,
        MaxSteerAngle = 35,
        CounterSteer = 0.2,
        MaxRPM = 6800,
        TurboCharged = true,
        FastTransmission = true,
    }
end

