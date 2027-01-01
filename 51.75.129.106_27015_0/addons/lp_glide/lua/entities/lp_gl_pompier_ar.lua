-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_pompier_ar.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Ambulance Réanimation - Pompier (Glide)
    Reprend la classe Photon « renault_ar_pompier » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
    Gyrophares Photon introuvables (non repris) : Mercura MLX4 - Pompier
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_rytrak_renault_master_pompier_rytrak"
ENT.PrintName = "Ambulance Réanimation - Pompier"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_POMPIER"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/w4nou/panel_control.mdl", pos = Vector( -2.8, 54, 51.8 ), ang = Angle( 0, 0, -20 ), scale = 0.9, skin = 0, bodygroups = {  }, submaterials = {  } }, -- W4nou - Control Panel
    { model = "models/w4nou/mercura_vega.mdl", pos = Vector( 1, 18, 90.2 ), ang = Angle( 0, 180, 0 ), scale = 1.1, skin = 0, bodygroups = { { 2, 1 } }, submaterials = {  } }, -- W4 - Mercura Vega
    { model = "models/w4nou/mercura_vega.mdl", pos = Vector( 1, 18, 90.2 ), ang = Angle( 0, 180, 0 ), scale = 1.1, skin = 0, bodygroups = { { 2, 1 } }, submaterials = {  } }, -- W4 - Mercura Vega
    { model = "models/supermighty/photon/whelen_linz3.mdl", pos = Vector( -8, 99.4, 34 ), ang = Angle( 0, -82, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Tir3
    { model = "models/supermighty/photon/whelen_linz3.mdl", pos = Vector( 10, 99.4, 34 ), ang = Angle( 0, -96, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Tir3
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/police_nationale/siren_pompier.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/raytor/sp.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 53.24, 4.24, 53.55 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 53.24, 4.24, 53.55 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 53.24, 2.54, 53.55 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 53.24, 2.54, 53.55 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 53.24, 0.77, 53.55 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 53.24, 0.77, 53.55 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 52.62, 4.24, 51.84 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 52.62, 4.24, 51.84 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 52.62, 2.54, 51.84 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 52.62, 2.54, 51.84 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 52.62, 0.77, 51.84 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 52.62, 0.77, 51.84 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 25.53, 10.48, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- W4 - Mercura Vega
        { offset = Vector( 25.53, 10.48, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.53, -12.48, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- W4 - Mercura Vega
        { offset = Vector( 25.53, -12.48, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.53, 19.39, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.53, 19.39, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.53, -21.39, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.53, -21.39, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.37, 26.23, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.37, 26.23, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.37, -28.23, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.37, -28.23, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, 9.45, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, 9.45, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, -11.45, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, -11.45, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, 19.9, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, 19.9, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, -21.9, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, -21.9, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, 26.23, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, 26.23, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, -28.23, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, -28.23, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 14.75, 30.46, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 14.75, 30.46, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 14.75, -32.46, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 14.75, -32.46, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 23.94, 30.46, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 23.94, 30.46, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 23.94, -32.46, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 23.94, -32.46, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.38, -1, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.38, -1, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.26, 28.65, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.26, 28.65, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.26, -30.65, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.26, -30.65, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.54, 28.65, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.54, 28.65, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.54, -30.65, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.54, -30.65, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.53, 10.48, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.53, 10.48, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.53, -12.48, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.53, -12.48, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.53, 19.39, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.53, 19.39, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.53, -21.39, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.53, -21.39, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.37, 26.23, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.37, 26.23, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.37, -28.23, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.37, -28.23, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, 9.45, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, 9.45, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, -11.45, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, -11.45, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, 19.9, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, 19.9, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, -21.9, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, -21.9, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, 26.23, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, 26.23, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, -28.23, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.43, -28.23, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 14.75, 30.46, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 14.75, 30.46, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 14.75, -32.46, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 14.75, -32.46, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 23.94, 30.46, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 23.94, 30.46, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 23.94, -32.46, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 23.94, -32.46, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.38, -1, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.38, -1, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.26, 28.65, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.26, 28.65, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.26, -30.65, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 25.26, -30.65, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.54, 28.65, 90.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.54, 28.65, 90.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.54, -30.65, 90.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 13.54, -30.65, 90.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 100.19, 8.11, 34 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 100.19, 8.11, 34 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 100.2, -10.08, 34 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 100.2, -10.08, 34 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
    }
end

if SERVER then
    ENT.LPSkin = 1
end

