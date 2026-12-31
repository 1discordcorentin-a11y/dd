-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_pompier_fa.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : FA - Pompier (Glide)
    Reprend la classe Photon « fa » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_rytrak_fa_yogi"
ENT.PrintName = "FA - Pompier"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_POMPIER"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/w4nou/panel_control.mdl", pos = Vector( -14.8, 119.8, 60.6 ), ang = Angle( -1, -15, -10 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- W4nou - Control Panel
    { model = "models/w4nou/mercura_gyroled_classic.mdl", pos = Vector( 16, 115, 95 ), ang = Angle( 0, 90, 0 ), scale = 0.9, skin = 0, bodygroups = { { 0, 2 }, { 1, 1 } }, submaterials = {  } }, -- W4 - Mercura Gyroled Classic
    { model = "models/w4nou/mercura_gyroled_classic.mdl", pos = Vector( -32.4, 115, 95 ), ang = Angle( 0, 90, 0 ), scale = 0.9, skin = 0, bodygroups = { { 0, 2 }, { 1, 1 } }, submaterials = {  } }, -- W4 - Mercura Gyroled Classic
    { model = "models/supermighty/photon/whelen_linz3.mdl", pos = Vector( -26, 136.8, 44 ), ang = Angle( 0, -87, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Tir3
    { model = "models/supermighty/photon/whelen_linz3.mdl", pos = Vector( 9, 136.8, 44 ), ang = Angle( 0, -93, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Tir3
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/police_nationale/siren_pompier.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/raytor/sp.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 119.1, 16.68, 62.34 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 119.1, 16.68, 62.34 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 118.61, 14.85, 62.37 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 118.61, 14.85, 62.37 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 118.1, 12.96, 62.4 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 118.1, 12.96, 62.4 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 118.75, 16.73, 60.35 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 118.75, 16.73, 60.35 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 118.26, 14.91, 60.39 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 118.26, 14.91, 60.39 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 117.75, 13.02, 60.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 117.75, 13.02, 60.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 117.03, -16, 96.53 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 117.03, -16, 96.53 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 116.35, -14.65, 96.53 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 116.35, -14.65, 96.53 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 115, -13.97, 96.53 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 115, -13.97, 96.53 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 113.65, -14.65, 96.53 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 113.65, -14.65, 96.53 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 112.97, -16, 96.53 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 112.97, -16, 96.53 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 113.65, -17.35, 96.53 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 113.65, -17.35, 96.53 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 115, -18.02, 96.53 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 115, -18.02, 96.53 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 116.35, -17.35, 96.53 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 116.35, -17.35, 96.53 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 117.03, 32.4, 96.53 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 117.03, 32.4, 96.53 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 116.35, 33.75, 96.53 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 116.35, 33.75, 96.53 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 115, 34.43, 96.53 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 115, 34.43, 96.53 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 113.65, 33.75, 96.53 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 113.65, 33.75, 96.53 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 112.97, 32.4, 96.53 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 112.97, 32.4, 96.53 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 113.65, 31.05, 96.53 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 113.65, 31.05, 96.53 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 115, 30.38, 96.53 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 115, 30.38, 96.53 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 116.35, 31.05, 96.53 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 116.35, 31.05, 96.53 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 137.6, 26.04, 44 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 137.6, 26.04, 44 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 137.6, -9.04, 44 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 137.6, -9.04, 44 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
    }
end

if SERVER then
    ENT.LPSkin = 1
end

