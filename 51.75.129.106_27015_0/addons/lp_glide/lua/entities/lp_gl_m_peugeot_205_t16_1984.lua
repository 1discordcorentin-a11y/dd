-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_peugeot_205_t16_1984.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/crsk_autos/peugeot/205_t16_1984.mdl
    (Peugeot 205 Turbo 16 1984) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : berline. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Peugeot 205 Turbo 16 1984 (série 200, moteur central, 1.8 turbo ~200 ch, ~1,15 t, 4x4 à dominante arrière) : ancienne sportive (15/10). Turbo à l'ancienne (creux puis coup de pied, gros régime), boîte classique non rapide, empattement court donc vive et joueuse : l'arrière enroule au lever de pied et se rattrape au contre-braquage ; grip moins élevé qu'une sportive moderne, freinage correct sans plus, suspension plus souple qui laisse un peu de roulis. Crépitements d'échappement façon rallye.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Peugeot 205 Turbo 16 1984"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/crsk_autos/peugeot/205_t16_1984.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "Rig_Buggy.Wheel_FL_Rotate", att = "wheel_fl", pos = Vector( 56.9, 42.61, 15.02 ), mz = 20.12, steer = 1 },
    { bone = "Rig_Buggy.Wheel_FR_Rotate", att = "wheel_fr", pos = Vector( 56.69, -42.91, 14.82 ), mz = 19.92, steer = 1 },
    { bone = "Rig_Buggy.Wheel_RL", att = "wheel_rl", pos = Vector( -67.93, 42.91, 15.02 ), mz = 20.12, steer = 0 },
    { bone = "Rig_Buggy.Wheel_RR", att = "wheel_rr", pos = Vector( -68.14, -42.61, 14.82 ), mz = 19.92, steer = 0 },
}
ENT.LPWheelRadius = 14.7  -- roues abaissées de 5.1 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "axe"
ENT.AngularDrag = Vector( -3, -1, -1.8 )
ENT.LPPopsBangs = 2

if CLIENT then
    ENT.CameraOffset = Vector( -269.68, 0, 95.28 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -97.6, 20.1, 10.9 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 71.21, 0, 42.02 ), angle = Angle(), width = 36.06 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 61.21, 0, 38.02 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 85.6, 22.6, 30.8 ) },
        { offset = Vector( 85.6, -22.6, 30.8 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 86.6, 25.6, 30.8 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 86.6, -25.6, 30.8 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -93.9, 31.8, 32.2 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -93.9, -31.8, 32.2 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -93.9, 31.8, 32.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -93.9, -31.8, 32.2 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -95.7, 30.3, 28.6 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -95.7, -30.3, 28.6 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -92.8, 35.8, 31.3 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -92.8, -35.8, 31.3 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 86.1, 34.3, 30.7 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 86.1, -34.3, 30.7 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "jb700" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 950

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -14.37, 14.51, 13.06 ), ang = Angle( 0, 270, 0 ), exit = Vector( -14.37, 80.07, 10 ) },
        { pos = Vector( -9.37, -14.51, 13.06 ), ang = Angle( 0, 270, 0 ), exit = Vector( -9.37, -80.07, 10 ) },
        { pos = Vector( -52.37, 14.51, 14.06 ), ang = Angle( 0, 270, 0 ), exit = Vector( -52.37, 80.07, 10 ) },
        { pos = Vector( -52.37, -14.51, 14.06 ), ang = Angle( 0, 270, 0 ), exit = Vector( -52.37, -80.07, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 8,
        SpringStrength = 1100,
        SpringDamper = 3200,
        BrakePower = 4000,
        ForwardTractionMax = 3500,
        SideTractionMultiplier = 19,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4600,
        MaxRPMTorque = 7000,
        DifferentialRatio = 0.62,
        TransmissionEfficiency = 0.8,
        PowerDistribution = -0.35,
        MaxSteerAngle = 38,
        CounterSteer = 0.45,
        MaxRPM = 7200,
        TurboCharged = true,
        SideTractionMaxAng = 28,
        SideTractionMax = 3300,
        SideTractionMin = 1300,
        SteerConeMaxSpeed = 1700,
        SteerConeMaxAngle = 0.42,
        SteerConeChangeRate = 10,
    }
end

