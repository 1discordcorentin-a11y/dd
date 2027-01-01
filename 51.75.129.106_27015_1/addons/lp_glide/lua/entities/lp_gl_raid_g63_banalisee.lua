-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_raid_g63_banalisee.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : G63 Banalisée - RAID (Glide)
    Reprend la classe Photon « g63_banalisée_-_raid_238419557 » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_mercedes_benz_g63_amg_2019"
ENT.PrintName = "G63 Banalisée - RAID"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_RAID"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/w4nou/mercura_gyroled_classic.mdl", pos = Vector( 28, 15, 92.5 ), ang = Angle( 0, 90, 5 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- W4 - Mercura Gyroled Classic
    { model = "models/w4nou/panel_control.mdl", pos = Vector( 0, 35, 61 ), ang = Angle( 0, 0, -30 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- W4nou - Control Panel
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( -11.5, 112.9, 43 ), ang = Angle( 0, 0, 0 ), scale = 0.4, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 10.8, 112.9, 43 ), ang = Angle( 0, 0, 0 ), scale = 0.4, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/tdmcars/emergency/equipment/fedsig_viper_dual.mdl", pos = Vector( 0, 40.5, 68 ), ang = Angle( 0, 90, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Federal Signal Viper Dual
    { model = "models/w4nou/cable_gyro_308.mdl", pos = Vector( 8, 8, 28.5 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 17.25, -28.15, 94.19 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 17.25, -28.15, 94.19 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 16.5, -26.65, 94.32 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 16.5, -26.65, 94.32 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 15, -25.91, 94.39 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 15, -25.91, 94.39 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 13.5, -26.65, 94.32 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 13.5, -26.65, 94.32 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 12.75, -28.15, 94.19 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 12.75, -28.15, 94.19 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 13.5, -29.64, 94.06 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 13.5, -29.64, 94.06 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 15, -30.39, 94 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 15, -30.39, 94 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 16.5, -29.64, 94.06 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 16.5, -29.64, 94.06 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 34.51, 1.6, 63.06 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 34.51, 1.6, 63.06 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 34.51, -0.29, 63.06 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 34.51, -0.29, 63.06 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 34.51, -2.25, 63.06 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 34.51, -2.25, 63.06 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 33.5, 1.6, 61.31 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 33.5, 1.6, 61.31 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 33.5, -0.29, 61.31 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 33.5, -0.29, 61.31 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 33.5, -2.25, 61.31 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 33.5, -2.25, 61.31 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 113.1, 10.92, 43 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 113.1, 10.92, 43 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 113.1, 12.08, 43 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 113.1, 12.08, 43 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 113.1, -11.38, 43 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 113.1, -11.38, 43 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 113.1, -10.22, 43 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 113.1, -10.22, 43 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 41.13, 2.1, 68.78 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 41.13, 2.1, 68.78 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 41.13, -2.1, 68.78 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 41.13, -2.1, 68.78 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
    }
end

if SERVER then
    ENT.LPSkin = 0
    ENT.LPBodygroups = { [3] = 1, [4] = 1, [6] = 1, [8] = 1, [9] = 1, [11] = 1, [12] = 2 }
    ENT.LPColor = Color( 32, 32, 32 )
end

