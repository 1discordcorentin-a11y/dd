-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_dannio_ds7.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/dannio/ds7.mdl
    (DS 7 Crossback 2018) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : suv. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : DS 7 Crossback 2018 (1.6 PureTech ~225 ch, ~1,5 t, traction) : SUV de ville confortable et agréable (15/10). Moteur turbo souple avec de la reprise, direction légère en ville qui se stabilise à vitesse, suspension confortable mais tenue (roulis freiné), freinage sûr, sous-virage léger et rassurant. Roues : rayon 18,5 (pneu visible ; script 17,65).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "DS 7 Crossback 2018"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/dannio/ds7.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 66.67, 49.25, 23.27 ), steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 67.13, -49.25, 23.27 ), steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -71.25, -49.25, 23.27 ), steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -71.72, 49.25, 23.27 ), steer = 0 },
}
ENT.LPWheelRadius = 18.5
ENT.LPWheelMode = "axe"
ENT.AngularDrag = Vector( -5, -1, -3 )

if CLIENT then
    ENT.CameraOffset = Vector( -287.25, 0, 109.96 )

    -- Échappements relevés en jeu (un côté, symétrie)
    ENT.ExhaustOffsets = {
        { pos = Vector( -112.9, 32.2, 22.9 ) },
        { pos = Vector( -112.9, -32.2, 22.9 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 84.92, 0, 45.27 ), angle = Angle(), width = 42.5 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 74.92, 0, 41.27 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 99.9, 27.2, 45.4 ) },
        { offset = Vector( 99.9, -27.2, 45.4 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 100.9, 30.2, 45.4 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 100.9, -30.2, 45.4 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -109.8, 31.9, 54.8 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -109.8, -31.9, 54.8 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -109.8, 31.9, 54.8 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -109.8, -31.9, 54.8 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -114.7, 23.9, 56.7 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -114.7, -23.9, 56.7 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -101.4, 40.4, 56.6 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -101.4, -40.4, 56.6 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 94.9, 41.2, 46.1 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 94.9, -41.2, 46.1 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "asea" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1150

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -10.77, 20.23, 27.81 ), ang = Angle( 0, 270, 0 ), exit = Vector( -10.77, 88.12, 10 ) },
        { pos = Vector( -5.77, -20.23, 27.81 ), ang = Angle( 0, 270, 0 ), exit = Vector( -5.77, -88.12, 10 ) },
        { pos = Vector( -48.77, 20.23, 28.81 ), ang = Angle( 0, 270, 0 ), exit = Vector( -48.77, 88.12, 10 ) },
        { pos = Vector( -48.77, -20.23, 28.81 ), ang = Angle( 0, 270, 0 ), exit = Vector( -48.77, -88.12, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 9,
        SpringStrength = 1150,
        SpringDamper = 3300,
        BrakePower = 4200,
        ForwardTractionMax = 3300,
        SideTractionMultiplier = 20,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4800,
        MaxRPMTorque = 5600,
        DifferentialRatio = 0.62,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.7,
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

