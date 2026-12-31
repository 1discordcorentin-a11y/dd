-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_m_ritzucars_2018_bmw_m2.lua
-- BMW M2 Coupé 2018, modèle RitzCars de Mr. Ritzu. Repère Glide, axe médian décalé côté droit.
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_base"
ENT.PrintName = "BMW M2 Coupé 2018"
ENT.Author = "Liberty Paris"
ENT.ChassisModel = "models/ritzucars/2018_bmw_m2.mdl"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Sur cette M2 seule la roue avant gauche est vide à l'indice 0.
ENT.LPBodygroups = { [3] = 1, [4] = 0, [5] = 0, [6] = 0, [7] = 0 }

-- Os des roues du modèle et centre de chaque roue (repère Glide)
ENT.LPWheels = {
    { bone = "Wheel_FL_Rotate", att = "wheel_fl", pos = Vector( 63.93, 33.69, 16.37 ), steer = 1 },
    { bone = "Wheel_FR_Rotate", att = "wheel_fr", pos = Vector( 63.54, -42.81, 16.37 ), steer = 1 },
    { bone = "Wheel_RL", att = "wheel_rl", pos = Vector( -68.13, 34.44, 16.37 ), steer = 0 },
    { bone = "Wheel_RR", att = "wheel_rr", pos = Vector( -68.52, -42.01, 16.37 ), steer = 0 },
}
ENT.LPWheelRadius = 16.25
-- Les quatre paramètres vehicle_wheel_*_spin sont fournis par RitzCars.
-- Évite de reconstruire les axes depuis tout le maillage au premier affichage.
ENT.LPWheelMode = "pose"
ENT.LPAlignWheelHeight = true

-- Profil relevé sur le VVD, en coordonnées Glide. La coque unique évite de
-- charger puis reconstruire toutes les pièces du .phy lors du premier spawn.
ENT.LPPhysConvex = {}
local function profil(x, gauche, droite, z)
    table.insert(ENT.LPPhysConvex, Vector(x, gauche, z))
    table.insert(ENT.LPPhysConvex, Vector(x, droite, z))
end
profil(-115, 24, -32, 18)
profil(-110, 26, -34, 48)
profil(-91, 40, -48, 13)
profil(-89, 39, -47, 45)
profil(-65, 26, -34, 63)
profil(-24, 23, -31, 70)
profil(0, 25, -33, 68)
profil(40, 37, -46, 48)
profil(82, 39, -48, 13)
profil(84, 36, -45, 41)
profil(102, 19, -29, 19)
profil(100, 19, -29, 35)
ENT.LPMassCenter = Vector(1.7, -4.17, 18)
ENT.AngularDrag = Vector(-3, -1.5, -2)
ENT.LPPopsBangs = 1


if CLIENT then
    ENT.CameraOffset = Vector( -279.53, -4.55, 101.29 )

    ENT.ExhaustOffsets = {
        { pos = Vector(-114, 19, 13) }, { pos = Vector(-114, 14, 13) },
        { pos = Vector(-114, -22, 13) }, { pos = Vector(-114, -27, 13) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 73.14, -4.55, 38.37 ), angle = Angle(), width = 39.63 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 63.14, -4.55, 34.37 ), angle = Angle() },
    }

    ENT.Headlights = {}
    ENT.LightSprites = {}
    local white = Color(235, 244, 255)
    for _, side in ipairs({1, -1}) do
        local function light(kind, pos, dir, color)
            table.insert(ENT.LightSprites, { type = kind, offset = pos, dir = dir, color = color })
        end
        local outer = Vector(91, -4.7 + side*33.5, 34.5)
        local inner = Vector(95, -4.7 + side*26.5, 33.5)
        -- Vitres arrière RitzCars : bande de recul intérieure, feu rouge plus haut.
        local rear = Vector(-106, -3.8 + side*30.5, 43.5)
        local reverse = Vector(-108, -3.8 + side*25.5, 41)
        local signal = side == 1 and "signal_left" or "signal_right"
        -- Un seul faisceau par bloc. Glide sélectionne les lentilles selon le mode.
        table.insert(ENT.Headlights, { offset = Vector(96, -4.7 + side*30, 34), color = white })
        local function lens(pos, beam, size)
            table.insert(ENT.LightSprites, {
                type = "headlight", offset = pos, dir = Vector(1, 0, 0),
                color = white, beamType = beam, size = size
            })
        end
        lens(outer, "low", 21)
        lens(outer, "high", 26)
        lens(inner, "high", 26)
        light("taillight", rear, Vector(-1, 0, 0))
        light("brake", rear, Vector(-1, 0, 0))
        light("reverse", reverse, Vector(-1, 0, 0))
        light(signal, Vector(90, -4.7 + side*35, 34), Vector(0.7, side*0.5, 0), Glide.DEFAULT_TURN_SIGNAL_COLOR)
        light(signal, Vector(-104, -3.8 + side*35, 43), Vector(-0.7, side*0.5, 0), Glide.DEFAULT_TURN_SIGNAL_COLOR)
    end

    function ENT:OnCreateEngineStream(stream)
        -- Le pack BMW peut fournir le preset M4 sans les deux boucles audio.
        local m4Complet = file.Exists("data_static/glide/stream_presets/m4.json", "GAME")
            and file.Exists("sound/bmw/m4/idle.wav", "GAME")
            and file.Exists("sound/bmw/m4/mid.wav", "GAME")
        stream:LoadPreset(m4Complet and "m4" or "jb700")
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 6 )
    ENT.ChassisMass = 1050

    -- Conducteur sur l'attache du modèle, autres places estimées (à régler)
    ENT.LPSeats = {
        { pos = Vector( -21.69, 13.32, 18.52 ), ang = Angle( 0, 270, 0 ), exit = Vector( -21.69, 79.99, 10 ) },
        { pos = Vector( -21.69, -22.42, 18.52 ), ang = Angle( 0, 270, 0 ), exit = Vector( -21.69, -89.09, 10 ) },
        { pos = Vector( -59.69, 13.32, 19.52 ), ang = Angle( 0, 270, 0 ), exit = Vector( -59.69, 79.99, 10 ) },
        { pos = Vector( -59.69, -22.42, 19.52 ), ang = Angle( 0, 270, 0 ), exit = Vector( -59.69, -89.09, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 7, SpringStrength = 1350, SpringDamper = 3900,
        BrakePower = 4800, ForwardTractionMax = 3900,
        SideTractionMultiplier = 20, SideTractionMaxAng = 30,
        SideTractionMax = 3600, SideTractionMin = 1100,
        MinRPMTorque = 6200, MaxRPMTorque = 7200, MaxRPM = 7000,
        DifferentialRatio = 0.65, TransmissionEfficiency = 0.8,
        PowerDistribution = -1, TurboCharged = true, FastTransmission = true,
        MaxSteerAngle = 43, CounterSteer = 0.6,
        SteerConeMaxSpeed = 2000, SteerConeMaxAngle = 0.5, SteerConeChangeRate = 12,
    }
end

