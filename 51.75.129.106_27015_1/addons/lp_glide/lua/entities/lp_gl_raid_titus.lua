-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_raid_titus.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Titus - RAID (Glide)
    Reprend la classe Photon « titus_raid » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_vehicules_titus"
ENT.PrintName = "Titus - RAID"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_RAID"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 17, 155, 63.7 ), ang = Angle( 0, 0, 0 ), scale = 0.8, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( -17, 155, 63.7 ), ang = Angle( 0, 0, 0 ), scale = 0.8, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( -50, 133, 58 ), ang = Angle( 0, 90, 0 ), scale = 0.8, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 50, 133, 58 ), ang = Angle( 0, 270, 0 ), scale = 0.8, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( -50, -33.7, 67.1 ), ang = Angle( 0, 90, 0 ), scale = 0.8, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( -50, -130, 63.5 ), ang = Angle( 0, 90, 0 ), scale = 0.8, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 50, -33.7, 67.1 ), ang = Angle( 0, 270, 0 ), scale = 0.8, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 50, -130, 63.5 ), ang = Angle( 0, 270, 0 ), scale = 0.8, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 41.4, -132, 70.8 ), ang = Angle( 0, 180, 0 ), scale = 0.8, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( -41.4, -132, 70.8 ), ang = Angle( 0, 180, 0 ), scale = 0.8, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 155.4, -18.17, 63.7 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 155.4, -18.17, 63.7 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 155.4, -15.83, 63.7 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 155.4, -15.83, 63.7 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 155.4, 15.83, 63.7 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 155.4, 15.83, 63.7 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 155.4, 18.17, 63.7 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 155.4, 18.17, 63.7 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 134.17, 50.4, 58 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 134.17, 50.4, 58 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 131.83, 50.4, 58 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Whelen Ion
        { offset = Vector( 131.83, 50.4, 58 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Whelen Ion
        { offset = Vector( 131.83, -50.4, 58 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Whelen Ion
        { offset = Vector( 131.83, -50.4, 58 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Whelen Ion
        { offset = Vector( 134.17, -50.4, 58 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 134.17, -50.4, 58 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -32.53, 50.4, 67.1 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Whelen Ion
        { offset = Vector( -32.53, 50.4, 67.1 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Whelen Ion
        { offset = Vector( -34.87, 50.4, 67.1 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Whelen Ion
        { offset = Vector( -34.87, 50.4, 67.1 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Whelen Ion
        { offset = Vector( -128.83, 50.4, 63.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -128.83, 50.4, 63.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -131.17, 50.4, 63.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -131.17, 50.4, 63.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -34.87, -50.4, 67.1 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Whelen Ion
        { offset = Vector( -34.87, -50.4, 67.1 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Whelen Ion
        { offset = Vector( -32.53, -50.4, 67.1 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Whelen Ion
        { offset = Vector( -32.53, -50.4, 67.1 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Whelen Ion
        { offset = Vector( -131.17, -50.4, 63.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -131.17, -50.4, 63.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -128.83, -50.4, 63.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -128.83, -50.4, 63.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -132.4, -40.23, 70.8 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -132.4, -40.23, 70.8 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -132.4, -42.57, 70.8 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -132.4, -42.57, 70.8 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -132.4, 42.57, 70.8 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -132.4, 42.57, 70.8 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -132.4, 40.23, 70.8 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -132.4, 40.23, 70.8 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
    }
end

if SERVER then
    ENT.LPSkin = 1
end

