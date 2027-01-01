-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_civil_pre_p508.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : PRE - P508 (Glide)
    Reprend la classe Photon « p508gt19_169767209 » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_azok30_peugeot_508_gt_2019"
ENT.PrintName = "PRE - P508"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_CIVIL"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true
ENT.LPSansSirene = true -- service : gyrophares seulement, pas de son

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/tdmcars/emergency/equipment/fedsig_viper_dual.mdl", pos = Vector( 0, 40.5, 41 ), ang = Angle( 0, 90, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Federal Signal Viper Dual
    { model = "models/tdmcars/emergency/equipment/fedsig_viper.mdl", pos = Vector( 28, 35, 41 ), ang = Angle( 0, 75, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Federal Signal Viper
    { model = "models/tdmcars/emergency/equipment/fedsig_viper.mdl", pos = Vector( -28, 35, 41 ), ang = Angle( 0, 115, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Federal Signal Viper
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( -10, 107, 22 ), ang = Angle( 0, 10, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 10, 107, 22 ), ang = Angle( 0, -10, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/tdmcars/emergency/equipment/fedsig_viper.mdl", pos = Vector( 17.5, -74, 50.1 ), ang = Angle( 0, 270, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Federal Signal Viper
    { model = "models/tdmcars/emergency/equipment/fedsig_viper.mdl", pos = Vector( -17.5, -74, 50.1 ), ang = Angle( 0, 270, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Federal Signal Viper
    { model = "models/berkeyz/p5008azok30_drapeaufr/p5008azok30_drapeaufr.mdl", pos = Vector( 7, -45.5, -12 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 1, bodygroups = {  }, submaterials = {  } }, -- accessoire
    { model = "models/berkeyz/p5008azok30_drapeaufr/p5008azok30_drapeaufr.mdl", pos = Vector( -76, -45.5, -12 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 1, bodygroups = {  }, submaterials = {  } }, -- accessoire
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/raytor/pn_jour.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/raytor/pn_nuit.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 41.13, 2.1, 41.78 ), time = 0, duration = 0.12, color = Color( 255, 30, 30 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 41.13, 2.1, 41.78 ), time = 0.2, duration = 0.12, color = Color( 255, 30, 30 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 41.13, -2.1, 41.78 ), time = 0.4, duration = 0.12, color = Color( 255, 30, 30 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 41.13, -2.1, 41.78 ), time = 0.6, duration = 0.12, color = Color( 255, 30, 30 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 35.61, -28.16, 41.78 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Federal Signal Viper
        { offset = Vector( 35.61, -28.16, 41.78 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Federal Signal Viper
        { offset = Vector( 35.57, 28.27, 41.78 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Federal Signal Viper
        { offset = Vector( 35.57, 28.27, 41.78 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Federal Signal Viper
        { offset = Vector( 107.75, 8.65, 22 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 107.75, 8.65, 22 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 107.24, 11.52, 22 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 107.24, 11.52, 22 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 107.24, -11.52, 22 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 107.24, -11.52, 22 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 107.75, -8.65, 22 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 107.75, -8.65, 22 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -74.63, -17.5, 50.88 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Federal Signal Viper
        { offset = Vector( -74.63, -17.5, 50.88 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal Viper
        { offset = Vector( -74.63, 17.5, 50.88 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Federal Signal Viper
        { offset = Vector( -74.63, 17.5, 50.88 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal Viper
    }
end

if SERVER then
    ENT.LPSkin = 0
end

