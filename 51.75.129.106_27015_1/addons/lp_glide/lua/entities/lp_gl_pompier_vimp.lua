-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_pompier_vimp.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : VIMP - Pompier (Glide)
    Reprend la classe Photon « vimp_pompier » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_rytrak_landgrimp"
ENT.PrintName = "VIMP - Pompier"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_POMPIER"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/w4nou/mercura_gyroled_classic.mdl", pos = Vector( 0, 6.1, 70.6 ), ang = Angle( 8, 90, 0 ), scale = 0.8, skin = 0, bodygroups = { { 1, 1 } }, submaterials = {  } }, -- W4 - Mercura Gyroled Classic
    { model = "models/w4nou/mercura_gyroled_classic.mdl", pos = Vector( -33.2, -108, 88.5 ), ang = Angle( 0, 90, 0 ), scale = 0.8, skin = 0, bodygroups = { { 1, 1 } }, submaterials = {  } }, -- W4 - Mercura Gyroled Classic
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/police_nationale/siren_pompier.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/raytor/sp.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 8.07, 0, 71.7 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 8.07, 0, 71.7 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 7.48, 1.2, 71.78 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 7.48, 1.2, 71.78 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 6.29, 1.8, 71.95 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 6.29, 1.8, 71.95 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 5.1, 1.2, 72.11 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 5.1, 1.2, 72.11 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 4.51, 0, 72.2 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 4.51, 0, 72.2 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 5.1, -1.2, 72.11 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 5.1, -1.2, 72.11 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 6.29, -1.8, 71.95 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 6.29, -1.8, 71.95 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 7.48, -1.2, 71.78 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 7.48, -1.2, 71.78 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -106.2, 33.2, 89.86 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -106.2, 33.2, 89.86 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -106.8, 34.4, 89.86 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -106.8, 34.4, 89.86 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -108, 35, 89.86 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -108, 35, 89.86 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -109.2, 34.4, 89.86 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -109.2, 34.4, 89.86 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -109.8, 33.2, 89.86 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -109.8, 33.2, 89.86 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -109.2, 32, 89.86 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -109.2, 32, 89.86 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -108, 31.4, 89.86 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -108, 31.4, 89.86 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -106.8, 32, 89.86 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -106.8, 32, 89.86 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
    }
end

if SERVER then
    ENT.LPSkin = 2
end

