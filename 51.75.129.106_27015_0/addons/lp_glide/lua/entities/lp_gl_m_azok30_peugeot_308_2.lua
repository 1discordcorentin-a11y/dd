-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_azok30_peugeot_308_2.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/azok30/peugeot_308_2.mdl
    (Peugeot 308 2) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : berline. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Peugeot 308 II (1.6 THP ~200 ch, ~1,3 t, traction) : compacte vive et agile, freinage court. Anti-retournement : roulis amorti, ressorts plus fermes, adhérence latérale réduite.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Peugeot 308 2"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/azok30/peugeot_308_2.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 57.23, 43.25, 7.29 ), mz = 14.29, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 57.25, -43.25, 7.29 ), mz = 14.29, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -57.69, -43.25, 7.29 ), mz = 14.29, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -57.66, 43.25, 7.29 ), mz = 14.29, steer = 0 },
}
ENT.LPWheelRadius = 14  -- roues abaissées de 7 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "centre"
ENT.AngularDrag = Vector( -5, -0.5, -3 )

if CLIENT then
    ENT.CameraOffset = Vector( -273.2, 0, 104.97 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -90.4, 17.8, 7.1 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 64.96, -0.1, 36.29 ), angle = Angle(), width = 37.66 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 54.96, -0.1, 32.29 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 84.8, 23.4, 21.4 ) },
        { offset = Vector( 84.8, -23.6, 21.4 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 85.8, 26.4, 21.4 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 85.8, -26.6, 21.4 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -82.4, 33, 34.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -82.4, -33.2, 34.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -82.4, 33, 34.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -82.4, -33.2, 34.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -88.2, 25, 34.5 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -88.2, -25.2, 34.5 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -82.6, 32.2, 38.3 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -82.6, -32.4, 38.3 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 81.7, 33.1, 24.1 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 81.7, -33.3, 24.1 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "police_cruiser" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 950

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -9.39, 15.82, 5.63 ), ang = Angle( 0, 270, 0 ), exit = Vector( -9.39, 81.97, 10 ) },
        { pos = Vector( -4.39, -16.02, 5.63 ), ang = Angle( 0, 270, 0 ), exit = Vector( -4.39, -82.17, 10 ) },
        { pos = Vector( -47.39, 15.82, 6.63 ), ang = Angle( 0, 270, 0 ), exit = Vector( -47.39, 81.97, 10 ) },
        { pos = Vector( -47.39, -16.02, 6.63 ), ang = Angle( 0, 270, 0 ), exit = Vector( -47.39, -82.17, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 7,
        SpringStrength = 1100,
        SpringDamper = 3200,
        BrakePower = 4200,
        ForwardTractionMax = 3000,
        SideTractionMultiplier = 19,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4300,
        MaxRPMTorque = 5000,
        DifferentialRatio = 0.6,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.7,
        MaxSteerAngle = 36,
        CounterSteer = 0.3,
        MaxRPM = 5500,
        TurboCharged = true,
        SideTractionMax = 3800,
        SideTractionMin = 1500,
    }
end

