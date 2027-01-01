-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_rytrak_renaultmaster.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/rytrak/renaultmaster.mdl
    (Renault Master) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : utilitaire. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Renault Master III fourgon (2.3 dCi ~165 ch, ~2,5 t, traction avant, haut) : lent, mou, freinage long, sous-vireur ; roulis amorti pour éviter de se retourner.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Renault Master"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/rytrak/renaultmaster.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 85.67, 56.22, 12.97 ), mz = 15.97, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 85.69, -46.35, 12.97 ), mz = 15.97, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -86.06, -46.35, 12.97 ), mz = 15.97, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -86.03, 56.22, 12.97 ), mz = 15.97, steer = 0 },
}
ENT.LPWheelRadius = 15  -- roues abaissées de 3 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "centre"
ENT.AngularDrag = Vector( -5, -0.5, -3 )

if CLIENT then
    ENT.CameraOffset = Vector( -302.47, 0, 145.12 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -127.7, 31.7, 6.2 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 103.67, 5.21, 37.97 ), angle = Angle(), width = 46.35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 93.67, 5.21, 33.97 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 117.6, 37.73, 39.2 ) },
        { offset = Vector( 117.6, -27.3, 39.2 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 118.6, 40.73, 39.2 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 118.6, -30.3, 39.2 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -128.7, 48.6, 42.1 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -128.7, -38.17, 42.1 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -128.7, 48.6, 42.1 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -128.7, -38.17, 42.1 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -129.3, 48.2, 34.7 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -129.3, -37.77, 34.7 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -125.7, 47.8, 34.6 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -125.7, -37.37, 34.6 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 116.1, 43.83, 43.6 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 116.1, -33.4, 43.6 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "speedo" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1350

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( 33.25, 29.28, 35.63 ), ang = Angle( 0, 270, 0 ), exit = Vector( 33.25, 98.15, 10 ) },
        { pos = Vector( 38.25, -18.85, 35.63 ), ang = Angle( 0, 270, 0 ), exit = Vector( 38.25, -87.72, 10 ) },
        { pos = Vector( -4.75, 29.28, 36.63 ), ang = Angle( 0, 270, 0 ), exit = Vector( -4.75, 98.15, 10 ) },
        { pos = Vector( -4.75, -18.85, 36.63 ), ang = Angle( 0, 270, 0 ), exit = Vector( -4.75, -87.72, 10 ) },
        { pos = Vector( -36.75, 29.28, 36.63 ), ang = Angle( 0, 270, 0 ), exit = Vector( -36.75, 98.15, 10 ) },
        { pos = Vector( -36.75, -18.85, 36.63 ), ang = Angle( 0, 270, 0 ), exit = Vector( -36.75, -87.72, 10 ) },
        { pos = Vector( -68.75, 29.28, 36.63 ), ang = Angle( 0, 270, 0 ), exit = Vector( -68.75, 98.15, 10 ) },
        { pos = Vector( -68.75, -18.85, 36.63 ), ang = Angle( 0, 270, 0 ), exit = Vector( -68.75, -87.72, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 10,
        SpringStrength = 1150,
        SpringDamper = 3300,
        BrakePower = 3800,
        ForwardTractionMax = 3000,
        SideTractionMultiplier = 16,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4000,
        MaxRPMTorque = 4600,
        DifferentialRatio = 0.7,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.6,
        MaxSteerAngle = 33,
        CounterSteer = 0.3,
        MaxRPM = 4200,
        TurboCharged = true,
        SideTractionMax = 3400,
        SideTractionMin = 1300,
    }
end

