-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_azok30_peugeot_508_gt_2019.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/azok30/peugeot_508_gt_2019.mdl
    (Peugeot 508 GT 2019) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : berline. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Peugeot 508 GT 2019 (1.6 PureTech ~225 ch, ~1,45 t, traction) : berline sportive confortable (15/10). Turbo souple avec de la reprise, boîte rapide, direction vive et précise (petit volant) qui se stabilise à vitesse, suspension tenue mais confortable, freinage franc, léger sous-virage rassurant. Caisse remontée (roues abaissées de 5,5, rayon 16, ressorts plus fermes). Roues en mode os (voile en mode axe, comme la Classe A Azok30).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Peugeot 508 GT 2019"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/azok30/peugeot_508_gt_2019.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 63.42, 46.5, 10.84 ), mz = 16.34, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 63.44, -46.66, 10.84 ), mz = 16.34, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -72.69, -46.66, 10.84 ), mz = 16.34, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -72.66, 46.5, 10.84 ), mz = 16.34, steer = 0 },
}
ENT.LPWheelRadius = 16  -- roues abaissées de 5.5 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "centre"
ENT.AngularDrag = Vector( -5, -1, -2.5 )

if CLIENT then
    ENT.CameraOffset = Vector( -286.13, 0, 92.78 )

    -- Échappements relevés en jeu (un côté, symétrie)
    ENT.ExhaustOffsets = {
        { pos = Vector( -119.4, 28.15, 8.45 ) },
        { pos = Vector( -119.4, -28.08, 8.45 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 79.75, 0.04, 38.34 ), angle = Angle(), width = 40.39 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 69.75, 0.04, 34.34 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 96.7, 24.97, 25.4 ) },
        { offset = Vector( 96.7, -24.9, 25.4 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 97.7, 27.97, 25.4 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 97.7, -27.9, 25.4 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -114.2, 27.5, 34.6 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -114.2, -27.43, 34.6 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -114.2, 27.5, 34.6 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -114.2, -27.43, 34.6 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -117.9, 19.8, 35.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -117.9, -19.73, 35.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -111.6, 34.9, 34.7 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -111.6, -34.83, 34.7 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 94, 37.57, 27.6 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 94, -37.5, 27.6 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "asea" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1000

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -11.35, 18, 11.06 ), ang = Angle( 0, 270, 0 ), exit = Vector( -11.35, 85.52, 10 ) },
        { pos = Vector( -6.35, -17.93, 11.06 ), ang = Angle( 0, 270, 0 ), exit = Vector( -6.35, -85.45, 10 ) },
        { pos = Vector( -49.35, 18, 12.06 ), ang = Angle( 0, 270, 0 ), exit = Vector( -49.35, 85.52, 10 ) },
        { pos = Vector( -49.35, -17.93, 12.06 ), ang = Angle( 0, 270, 0 ), exit = Vector( -49.35, -85.45, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 8,
        SpringStrength = 1150,
        SpringDamper = 3400,
        BrakePower = 4600,
        ForwardTractionMax = 3500,
        SideTractionMultiplier = 22,
        SideTractionMaxAng = 25,
        MinRPMTorque = 5200,
        MaxRPMTorque = 6000,
        DifferentialRatio = 0.62,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.7,
        MaxSteerAngle = 37,
        CounterSteer = 0.3,
        MaxRPM = 6000,
        TurboCharged = true,
        FastTransmission = true,
        SideTractionMin = 1700,
        SteerConeMaxSpeed = 1700,
        SteerConeMaxAngle = 0.35,
        SteerConeChangeRate = 9,
    }
end

