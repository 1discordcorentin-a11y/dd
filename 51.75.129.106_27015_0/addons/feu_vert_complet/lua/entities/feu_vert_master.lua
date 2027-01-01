-- oink.industries
-- lua source: addons/feu_vert_complet/lua/entities/feu_vert_master.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "feu_vert_base"
ENT.PrintName = "Assistance Renault Master"
ENT.Author = "Feu Vert"
ENT.GlideCategory = "FEU_VERT"
ENT.ChassisModel = "models/w4nou/renault_master_2020.mdl"
ENT.Spawnable = true
ENT.AdminOnly = false
ENT.CanSwitchSiren = true
ENT.LPSansSirene = true

ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 75.48, 46.02, 15.54 ), steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 75.5, -45.9, 15.54 ), steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -84.62, -45.9, 15.54 ), steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -84.6, 46.02, 15.55 ), steer = 0 },
}
ENT.LPWheelRadius = 15
ENT.LPWheelMode = "pose"
ENT.AngularDrag = Vector( -5, -0.5, -3 )

ENT.LPProps = {

    { model = "models/w4nou/mercura_vega_mini.mdl", pos = Vector( 0, -109, 103 ), ang = Angle( 0, 180, 0 ), scale = 1, skin = 0, bodygroups = { { 1, 1 } }, submaterials = { [2] = "models/w4nou/mercura_vega/orange_glass", [3] = "models/w4nou/mercura_vega/orange_glass", [5] = "models/w4nou/mercura_vega/orange_glass", [6] = "models/w4nou/mercura_vega/orange_glass" } },
    { model = "models/w4nou/mercura_vega_mini.mdl", pos = Vector( 0, 10, 103 ), ang = Angle( 0, 180, 0 ), scale = 1, skin = 0, bodygroups = { { 1, 1 } }, submaterials = { [2] = "models/w4nou/mercura_vega/orange_glass", [3] = "models/w4nou/mercura_vega/orange_glass", [5] = "models/w4nou/mercura_vega/orange_glass", [6] = "models/w4nou/mercura_vega/orange_glass" } },
}

ENT.FeuVertOutils = {
    { nom = "caisse à outils / roue", pos = Vector( -135, 0, 45 ), rayon = 95, outils = { "feu_vert_caisse", "feu_vert_roue" } },
}

if CLIENT then

    ENT.CameraCenterOffset = Vector( 0, 0, 50 )
    ENT.CameraOffset = Vector( -320, 0, 55 )
    ENT.HornSound = "glide/horns/car_horn_med_1.wav"

    ENT.ExhaustOffsets = {
        { pos = Vector( -121.62, -26.96, 8 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 83.62, 0.06, 37.54 ), angle = Angle(), width = 43.24 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 73.62, 0.06, 33.54 ), angle = Angle() },
    }

    ENT.Headlights = {
        { offset = Vector( 109.62, 38.11, 45.21 ) },
        { offset = Vector( 109.62, -37.99, 45.21 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 110.62, 41.11, 45.21 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 110.62, -40.99, 45.21 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -127.62, 41.11, 38.02 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -127.62, -40.99, 38.02 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -127.62, 41.11, 38.02 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -127.62, -40.99, 38.02 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -127.62, 35.11, 35.02 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -127.62, -34.99, 35.02 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -126.62, 44.11, 38.02 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -126.62, -43.99, 38.02 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 107.62, 44.11, 45.21 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 107.62, -43.99, 45.21 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    local ORANGE = Color( 255, 150, 20 )
    ENT.SirenCycle = 0.8

    ENT.SirenLights = {}

    local function Ajouter( offset, dir, t, taille, rayon )
        local l = ENT.SirenLights
        l[#l + 1] = { offset = offset, dir = dir, time = t, duration = 0.12, color = ORANGE, size = taille, lightRadius = rayon or 0 }
    end

    local function Rampe( x0, z0, lumiere )
        for _, cote in ipairs( { 1, -1 } ) do
            local debut = cote == 1 and 0 or 0.4
            for n, t in ipairs( { debut, debut + 0.2 } ) do
                Ajouter( Vector( x0 + 7.2, 8.5 * cote, z0 ), Vector( 1, 0, 0 ), t, 12 )
                Ajouter( Vector( x0 - 4.7, 8.5 * cote, z0 ), Vector( -1, 0, 0 ), t, 12 )
                Ajouter( Vector( x0 + 1, 13 * cote, z0 ), Vector( 0, cote, 0 ), t, 13, lumiere and n == 1 and 200 or 0 )
            end

            Ajouter( Vector( x0 + 7.2, 0, z0 ), Vector( 1, 0, 0 ), debut + 0.1, 11 )
            Ajouter( Vector( x0 - 4.7, 0, z0 ), Vector( -1, 0, 0 ), debut + 0.1, 11 )
        end
    end

    Rampe( 10, 103, true )
    Rampe( -109, 103, false )

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "speedo" )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
    ENT.ChassisMass = 1350

    ENT.LPSkin = 1
    ENT.LPBodygroups = { [3] = 1 }
    ENT.LPSubMaterials = { [9] = "models/w4nou/renault_master_2020/sub_black1" }

    ENT.LPSeats = {
        { pos = Vector( 20.92, 22.78, 34.83 ), ang = Angle( 0, 270, 0 ), exit = Vector( 20.92, 89.11, 10 ) },
        { pos = Vector( 25.92, -22.66, 34.83 ), ang = Angle( 0, 270, 0 ), exit = Vector( 25.92, -88.99, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 10,
        SpringStrength = 1150,
        SpringDamper = 3300,
        BrakePower = 3800,
        ForwardTractionMax = 3000,
        SideTractionMultiplier = 60,
        SideTractionMaxAng = 25,
        MinRPMTorque = 4000,
        MaxRPMTorque = 4600,
        DifferentialRatio = 0.7,
        TransmissionEfficiency = 0.8,
        PowerDistribution = 0.6,
        MaxSteerAngle = 42,
        CounterSteer = 0.3,
        MaxRPM = 4200,
        TurboCharged = true,
        SideTractionMax = 3400,
        SideTractionMin = 1300,
    }
end

