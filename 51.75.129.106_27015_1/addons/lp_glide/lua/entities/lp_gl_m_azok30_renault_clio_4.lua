-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_azok30_renault_clio_4.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/azok30/renault_clio_4.mdl
    (Renault Clio 4) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : berline. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Renault Clio IV (TCe 120 ~120 ch, ~1,1 t, traction) : citadine très jouée, conduite soignée (15/10). Turbo souple avec de la reprise, boîte rapide ; direction très vive et légère en ville (braquage 40°, réponse rapide) qui se stabilise progressivement jusqu'à ~100 km/h ; caisse qui pivote facilement ; suspension confortable mais tenue (roulis et plongée freinés) ; freinage franc et sûr ; léger sous-virage rassurant, adhérence latérale conservée en glisse. Caisse remontée (roues abaissées de 6, rayon 15,5, ressorts plus fermes). Roues en mode os (modèle Azok30 : voile en mode axe).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Renault Clio 4"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/azok30/renault_clio_4.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 59.08, 39.41, 9.28 ), mz = 15.28, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 59.09, -39.41, 9.28 ), mz = 15.28, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -64.12, -39.41, 9.28 ), mz = 15.28, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -64.09, 39.41, 9.28 ), mz = 15.28, steer = 0 },
}
ENT.LPWheelRadius = 15.5  -- roues abaissées de 6 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "centre"
ENT.AngularDrag = Vector( -5, -1.5, -2 )
ENT.LPInertieFacteur = Vector( 1, 1, 0.85 )

if CLIENT then
    ENT.CameraOffset = Vector( -276.25, 0, 104.14 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -85.8, 17.4, 3.9 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 71.05, 0, 37.28 ), angle = Angle(), width = 36.96 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 61.05, 0, 33.28 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 85.7, 24.6, 27 ) },
        { offset = Vector( 85.7, -24.6, 27 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 86.7, 27.6, 27 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 86.7, -27.6, 27 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -86.7, 31.4, 36.1 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -86.7, -31.4, 36.1 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -86.7, 31.4, 36.1 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -86.7, -31.4, 36.1 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -90.6, 24.6, 35.9 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -90.6, -24.6, 35.9 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -89.1, 31.1, 32.3 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -89.1, -31.1, 32.3 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 79, 33.4, 33.3 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 79, -33.4, 33.3 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "asea" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 900

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -14.02, 16.61, 9.84 ), ang = Angle( 0, 270, 0 ), exit = Vector( -14.02, 81.2, 10 ) },
        { pos = Vector( -9.02, -16.61, 9.84 ), ang = Angle( 0, 270, 0 ), exit = Vector( -9.02, -81.2, 10 ) },
        { pos = Vector( -52.02, 16.61, 10.84 ), ang = Angle( 0, 270, 0 ), exit = Vector( -52.02, 81.2, 10 ) },
        { pos = Vector( -52.02, -16.61, 10.84 ), ang = Angle( 0, 270, 0 ), exit = Vector( -52.02, -81.2, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 8,
        SpringStrength = 1050,
        SpringDamper = 3200,
        BrakePower = 4300,
        ForwardTractionMax = 3100,
        SideTractionMultiplier = 22,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4300,
        MaxRPMTorque = 5000,
        DifferentialRatio = 0.64,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.8,
        MaxSteerAngle = 40,
        CounterSteer = 0.3,
        MaxRPM = 6000,
        TurboCharged = true,
        FastTransmission = true,
        SideTractionMaxAng = 26,
        SideTractionMax = 3600,
        SideTractionMin = 1700,
        SteerConeMaxSpeed = 1600,
        SteerConeMaxAngle = 0.36,
        SteerConeChangeRate = 11,
    }
end

