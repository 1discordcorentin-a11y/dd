-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_bac_renault_clio_4.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Renault Clio 4 - BAC (Glide)
    Reprend la classe Photon « tanmo_clio_iv_55896bac » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_azok30_renault_clio_4"
ENT.PrintName = "Renault Clio 4 - BAC"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_BAC"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true
ENT.LPPropsSiActif = true -- banalisé : gyros/accessoires visibles seulement gyrophares allumés

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/w4nou/mercura_m80.mdl", pos = Vector( 20, 6, 59 ), ang = Angle( 10, 60, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Mercura M80
    { model = "models/w4nou/mercura_m80.mdl", pos = Vector( 20, 41.5, 41 ), ang = Angle( 0, 90, 0 ), scale = 0.9, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Mercura M80
    { model = "models/tdmcars/emergency/equipment/fedsig_viper_dual.mdl", pos = Vector( 0, 47, 42 ), ang = Angle( 0, 90, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Federal Signal Viper Dual
    { model = "models/w4nou/cable_gyro_308.mdl", pos = Vector( -1, 0, -4.5 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 2, bodygroups = { { 1, 1 } }, submaterials = {  } }, -- accessoire
    { model = "models/w4nou/cable_gyro_308_2.mdl", pos = Vector( -5, 15, -1 ), ang = Angle( 0, -30, 0 ), scale = 0.9, skin = 2, bodygroups = { { 1, 1 } }, submaterials = {  } }, -- accessoire
    { model = "models/w4nou/pare_soleil.mdl", pos = Vector( 15, 10, 48 ), ang = Angle( 3, 0, 0 ), scale = 0.9, skin = 0, bodygroups = { { 1, 1 } }, submaterials = {  } }, -- accessoire
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 5.3, -21.91, 61.98 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Mercura M80
        { offset = Vector( 5.3, -21.91, 61.98 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 4.3, -20.58, 62.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 4.3, -20.58, 62.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 4.52, -19.03, 62.36 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 4.52, -19.03, 62.36 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 5.78, -18.03, 62.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 5.78, -18.03, 62.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 7.4, -18.27, 61.98 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 7.4, -18.27, 61.98 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 8.34, -19.5, 61.73 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 8.34, -19.5, 61.73 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 8.14, -21.12, 61.62 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 8.14, -21.12, 61.62 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 6.84, -22.1, 61.73 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 6.84, -22.1, 61.73 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 41.34, -21.8, 43.7 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura M80
        { offset = Vector( 41.34, -21.8, 43.7 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura M80
        { offset = Vector( 39.95, -21.22, 43.7 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura M80
        { offset = Vector( 39.95, -21.22, 43.7 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura M80
        { offset = Vector( 39.41, -19.91, 43.7 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura M80
        { offset = Vector( 39.41, -19.91, 43.7 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura M80
        { offset = Vector( 39.95, -18.56, 43.7 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Mercura M80
        { offset = Vector( 39.95, -18.56, 43.7 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Mercura M80
        { offset = Vector( 41.34, -18.02, 43.7 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Mercura M80
        { offset = Vector( 41.34, -18.02, 43.7 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Mercura M80
        { offset = Vector( 42.65, -18.56, 43.7 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Mercura M80
        { offset = Vector( 42.65, -18.56, 43.7 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Mercura M80
        { offset = Vector( 43.23, -19.91, 43.7 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Mercura M80
        { offset = Vector( 43.23, -19.91, 43.7 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Mercura M80
        { offset = Vector( 42.65, -21.26, 43.7 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura M80
        { offset = Vector( 42.65, -21.26, 43.7 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura M80
        { offset = Vector( 47.63, 2.1, 42.78 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 47.63, 2.1, 42.78 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 47.63, -2.1, 42.78 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 47.63, -2.1, 42.78 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
    }
end

if SERVER then
    ENT.LPSkin = 0
end

