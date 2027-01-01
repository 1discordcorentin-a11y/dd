-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_sentry_nismor35.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/sentry/nismor35.mdl
    (2017 Nissan GT-R Nismo) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : berline. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Nissan GT-R Nismo 2017 (V6 biturbo ~600 ch, ~1,75 t, transmission intégrale ATTESA à dominante arrière) : sportive équilibrée (15/10). Grosse accélération sans patinage (4 roues motrices, couple réparti 35/65), freins puissants, suspension ferme mais pas sèche, direction précise qui reste vive à haute vitesse, grip latéral élevé avec une glisse progressive (pas de décrochage brutal), contre-braquage léger pour rattraper l'arrière. Son « infernus ».
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "2017 Nissan GT-R Nismo"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/sentry/nismor35.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 64.92, 44.41, 17.46 ), mz = 19.86, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 64.94, -44.41, 17.46 ), mz = 19.86, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -61.81, -44.66, 17.41 ), mz = 19.81, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -61.83, 44.66, 17.41 ), mz = 19.81, steer = 0 },
}
ENT.LPWheelRadius = 15.8  -- roues abaissées de 2.4 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "centre"
ENT.AngularDrag = Vector( -3, -1.5, -3.5 )
ENT.LPPopsBangs = 2

if CLIENT then
    ENT.CameraOffset = Vector( -279.62, 0, 91.21 )

    -- Échappements relevés en jeu (un côté, symétrie)
    ENT.ExhaustOffsets = {
        { pos = Vector( -96.7, 32.1, 16.3 ) },
        { pos = Vector( -96.7, -32.1, 16.3 ) },
        { pos = Vector( -102.5, 26.1, 15.9 ) },
        { pos = Vector( -102.5, -26.1, 15.9 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 77.8, 0, 41.84 ), angle = Angle(), width = 36.41 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 67.8, 0, 37.84 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 93.1, 27.6, 32.1 ) },
        { offset = Vector( 93.1, -27.6, 32.1 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 94.1, 30.6, 32.1 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 94.1, -30.6, 32.1 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -97.1, 31.8, 39.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -97.1, -31.8, 39.3 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -97.1, 31.8, 39.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -97.1, -31.8, 39.3 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -100.6, 22.2, 39.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -100.6, -22.2, 39.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -94.7, 31.7, 41.5 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -94.7, -31.7, 41.5 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 80.3, 35.4, 37 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 80.3, -35.4, 37 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "infernus" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1150

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -13.69, 16.81, 11.22 ), ang = Angle( 0, 270, 0 ), exit = Vector( -13.69, 80.51, 10 ) },
        { pos = Vector( -8.69, -16.81, 11.22 ), ang = Angle( 0, 270, 0 ), exit = Vector( -8.69, -80.51, 10 ) },
        { pos = Vector( -51.69, 16.81, 12.22 ), ang = Angle( 0, 270, 0 ), exit = Vector( -51.69, 80.51, 10 ) },
        { pos = Vector( -51.69, -16.81, 12.22 ), ang = Angle( 0, 270, 0 ), exit = Vector( -51.69, -80.51, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 7,
        SpringStrength = 1450,
        SpringDamper = 4100,
        BrakePower = 5000,
        ForwardTractionMax = 4600,
        SideTractionMultiplier = 24,
        SideTractionMaxAng = 25,
        MinRPMTorque = 7600,
        MaxRPMTorque = 8800,
        DifferentialRatio = 0.6,
        TransmissionEfficiency = 0.8,
        PowerDistribution = -0.3,
        MaxSteerAngle = 35,
        CounterSteer = 0.25,
        MaxRPM = 7100,
        TurboCharged = true,
        FastTransmission = true,
        SideTractionMax = 4200,
        SideTractionMin = 1800,
        SteerConeMaxSpeed = 1800,
        SteerConeMaxAngle = 0.35,
        SteerConeChangeRate = 10,
    }
end

