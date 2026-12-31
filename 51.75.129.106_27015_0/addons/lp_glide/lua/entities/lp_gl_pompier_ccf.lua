-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_pompier_ccf.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : CCF - Pompier (Glide)
    Reprend la classe Photon « ccf » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_rytrak_rytrak_ccf"
ENT.PrintName = "CCF - Pompier"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_POMPIER"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/rytrak/rytrak_ccf_part1.mdl", pos = Vector( 0, 0, 0 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  }, suitSkin = true }, -- pièces du CCF (pièce séparée, posée à l'apparition par le script d'origine autorun/rytrak_ccf.lua)
    { model = "models/w4nou/panel_control.mdl", pos = Vector( -0.9, 81.5, 65.9 ), ang = Angle( 0, -41, -5 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- W4nou - Control Panel
    { model = "models/w4nou/mercura_gyroled_classic.mdl", pos = Vector( 0.2, 86.5, 96 ), ang = Angle( 0, 90, 0 ), scale = 1, skin = 0, bodygroups = { { 0, 2 }, { 1, 1 } }, submaterials = {  } }, -- W4 - Mercura Gyroled Classic
    { model = "models/w4nou/mercura_gyroled_classic.mdl", pos = Vector( -1.2, -102.6, 73 ), ang = Angle( 0, 90, 0 ), scale = 0.9, skin = 0, bodygroups = { { 1, 1 } }, submaterials = {  } }, -- W4 - Mercura Gyroled Classic
    { model = "models/supermighty/photon/whelen_linz3.mdl", pos = Vector( 23, 101, 47 ), ang = Angle( 0, -90, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Tir3
    { model = "models/supermighty/photon/whelen_linz3.mdl", pos = Vector( -23, 101, 47 ), ang = Angle( 0, -90, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Tir3
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/police_nationale/siren_pompier.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/raytor/sp.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 81.56, 2.97, 67.56 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 81.56, 2.97, 67.56 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 80.32, 1.54, 67.56 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 80.32, 1.54, 67.56 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 79.03, 0.07, 67.56 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 79.03, 0.07, 67.56 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 81.42, 3.09, 65.55 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 81.42, 3.09, 65.55 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 80.18, 1.66, 65.55 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 80.18, 1.66, 65.55 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 78.9, 0.18, 65.55 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 78.9, 0.18, 65.55 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 88.75, -0.2, 97.7 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 88.75, -0.2, 97.7 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 88, 1.3, 97.7 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 88, 1.3, 97.7 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 86.5, 2.05, 97.7 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 86.5, 2.05, 97.7 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 85, 1.3, 97.7 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 85, 1.3, 97.7 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 84.25, -0.2, 97.7 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 84.25, -0.2, 97.7 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 85, -1.7, 97.7 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 85, -1.7, 97.7 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 86.5, -2.45, 97.7 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 86.5, -2.45, 97.7 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 88, -1.7, 97.7 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 88, -1.7, 97.7 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -100.57, 1.2, 74.53 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -100.57, 1.2, 74.53 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -101.25, 2.55, 74.53 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -101.25, 2.55, 74.53 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -102.6, 3.23, 74.53 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -102.6, 3.23, 74.53 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -103.95, 2.55, 74.53 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -103.95, 2.55, 74.53 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -104.62, 1.2, 74.53 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -104.62, 1.2, 74.53 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -103.95, -0.15, 74.53 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -103.95, -0.15, 74.53 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -102.6, -0.82, 74.53 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -102.6, -0.82, 74.53 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -101.25, -0.15, 74.53 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -101.25, -0.15, 74.53 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 101.8, -23, 47 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 101.8, -23, 47 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 101.8, 23, 47 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 101.8, 23, 47 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
    }
end

if SERVER then
    ENT.LPSkin = 1
end

