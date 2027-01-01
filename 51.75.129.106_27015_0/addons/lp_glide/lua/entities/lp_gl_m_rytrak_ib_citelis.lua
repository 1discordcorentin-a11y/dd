-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_rytrak_ib_citelis.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base Glide du modèle models/rytrak/ib_citelis.mdl
    (Irisbus Citelis 3 portes) — généré par tools/generer.py depuis lp_glide_scan.txt.
    Profil de conduite : lourd. Non spawnable : les véhicules jouables sont
    les variantes (livrée, gyrophares) basées sur cette classe.
    Phares, feux, sièges et échappement sont ESTIMÉS depuis la taille du
    modèle : à relever en jeu avec lp_glide_pos puis corriger ici.
    Réglages spécifiques : Irisbus Citelis 12 (bus urbain RATP, ~11 t réel, propulsion) : conduite de bus de ville (15/10). Suspension pneumatique souple et amortie (pas de rebond), roulis et tangage bien freinés, couple disponible tout de suite mais vitesse modérée, freins puissants et progressifs, grand braquage (42°) pour tourner aux carrefours, direction plus lente à haute vitesse. Son « airbus » (bus de Glide). Roues : rayon 21. 3 places (conducteur + 2), plus basses. Portes animées : touche J (lua/lp_glide/portes). 15/10 (2) : caisse remontée (abaissé 4, ressorts 2000) ; virages facilités (braquage 50°, adhérence latérale plus forte, volant moins bridé à vitesse, contre-braquage réduit) ; plus de pétarades d'échappement ; portes coulissantes. 15/10 (3) : « savonnette » corrigée — dans Glide l'adhérence ne dépend pas du poids : pour un bus de 2 400 il faut des valeurs de poids lourd (comme le PVP/Titus validés) : adhérence avant 9000, latérale ×30 (max 8500 / min 3500), freins 6500, contre-braquage 0,3, motricité répartie 20/80. 15/10 (4) : tourne mieux — inertie de lacet ×0,45 (LPInertieFacteur), frein de rotation (AngularDrag lacet) -3 → -0,5, volant plus rapide.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "Irisbus Citelis 3 portes"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/rytrak/ib_citelis.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 141.73, 61.47, 16.08 ), mz = 20.08, steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 141.75, -53.94, 16.08 ), mz = 20.08, steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -123.19, -47.07, 16.08 ), mz = 20.08, steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -123.16, 54.6, 16.08 ), mz = 20.08, steer = 0 },
}
ENT.LPWheelRadius = 21  -- roues abaissées de 4 (lp_glide_hauteur pour régler)
ENT.LPWheelMode = "axe"
ENT.AngularDrag = Vector( -8, -2, -0.5 )
ENT.ExhaustPopSound = ""
ENT.LPInertieFacteur = Vector( 1, 1, 0.45 )

if CLIENT then
    ENT.CameraOffset = Vector( -431.34, 0, 157.04 )

    -- Échappement relevé en jeu
    ENT.ExhaustOffsets = {
        { pos = Vector( -258.9, 37.3, 10.8 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 232.5, 4.87, 42.08 ), angle = Angle(), width = 50.69 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 222.5, 4.87, 38.08 ), angle = Angle() },
    }

    -- Estimés : à relever avec lp_glide_pos
    -- Phares : relevé en jeu ; feux arrière : relevé en jeu ; recul : relevé en jeu ; clignotants : relevé en jeu / relevé en jeu
    ENT.Headlights = {
        { offset = Vector( 254.3, 37.95, 23.2 ) },
        { offset = Vector( 254.3, -28.2, 23.2 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 255.3, 40.95, 23.2 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 255.3, -31.2, 23.2 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -259.9, 34.6, 30 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -259.9, -24.85, 30 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -259.9, 34.6, 30 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -259.9, -24.85, 30 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -259.9, 24.9, 29.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -259.9, -15.15, 29.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -259.9, 44.8, 29.8 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -259.9, -35.05, 29.8 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 254.5, 54.05, 35.4 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 254.5, -44.3, 35.4 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "airbus" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 2400

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( 202.25, 35.19, 34.2 ), ang = Angle( 0, 270, 0 ), exit = Vector( 202.25, 103.24, 10 ) },
        { pos = Vector( 164.25, 35.19, 35.2 ), ang = Angle( 0, 270, 0 ), exit = Vector( 164.25, 103.24, 10 ) },
        { pos = Vector( 164.25, -25.44, 35.2 ), ang = Angle( 0, 270, 0 ), exit = Vector( 164.25, -93.49, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 14,
        SpringStrength = 2000,
        SpringDamper = 5200,
        BrakePower = 6500,
        ForwardTractionMax = 9000,
        SideTractionMultiplier = 30,
        SideTractionMaxAng = 25,
        MinRPMTorque = 5800,
        MaxRPMTorque = 6400,
        DifferentialRatio = 0.9,
        TransmissionEfficiency = 0.8,
        PowerDistribution = -0.6,
        MaxSteerAngle = 50,
        CounterSteer = 0.3,
        MaxRPM = 3500,
        TurboCharged = true,
        SideTractionMin = 3500,
        SteerConeMaxSpeed = 1700,
        SteerConeMaxAngle = 0.5,
        SteerConeChangeRate = 10,
        SideTractionMax = 8500,
        SideTractionMaxAng = 30,
    }
end

