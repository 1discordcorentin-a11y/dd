-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_azok30_renault_master_2017.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/azok30/renault_master_2017.mdl
    (Renault Master VTU) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : utilitaire. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Renault Master III phase 2 (2.3 dCi ~150 ch, ~2,4 t, traction avant, haut) : utilitaire de service, lent, freinage long, sous-vireur ; roulis amorti (anti-retournement). 15/10 (VTU) : caisse remontée de 4 et ressorts plus fermes (trop bas en charge) ; feux relevés en jeu.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Renault Master VTU"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/azok30/renault_master_2017.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 68.67, 46.75, 12.75 ), mz = 16.75, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 68.69, -46.75, 12.75 ), mz = 16.75, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -92, -46.75, 12.75 ), mz = 16.75, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -91.97, 46.75, 12.75 ), mz = 16.75, steer = 0 },
}
ENT.LPWheelRadius = 15.8  -- roues abaissées de 4 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "centre"
ENT.AngularDrag = Vector( -5, -0.5, -3 )

if CLIENT then
    ENT.CameraOffset = Vector( -291.77, 0, 134.09 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -134.1, 26.6, 6.7 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 76.49, 0, 38.75 ), angle = Angle(), width = 43.02 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 66.49, 0, 34.75 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 98.3, 28.1, 32.3 ) },
        { offset = Vector( 98.3, -28.1, 32.3 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 99.3, 31.1, 32.3 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 99.3, -31.1, 32.3 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -134.5, 41.1, 39.6 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -134.5, -41.1, 39.6 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -134.5, 41.1, 39.6 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -134.5, -41.1, 39.6 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -134.3, 40.4, 33.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -134.3, -40.4, 33.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -133.3, 40.7, 46.6 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -133.3, -40.7, 46.6 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 86.6, 37, 44.9 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 86.6, -37, 44.9 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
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
        { pos = Vector( 11.41, 18.08, 25.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( 11.41, 88.78, 10 ) },
        { pos = Vector( 16.41, -18.08, 25.88 ), ang = Angle( 0, 270, 0 ), exit = Vector( 16.41, -88.78, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 10,
        SpringStrength = 1400,
        SpringDamper = 3800,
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

