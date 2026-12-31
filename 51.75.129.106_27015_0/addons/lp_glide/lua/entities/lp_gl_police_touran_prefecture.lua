-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_police_touran_prefecture.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Volkswagen Touran - Préfécture de police (Glide)
    Reprend la classe Photon « p.p._-_volkswagen_toura78175094757 » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_metrohd_vw_touran"
ENT.PrintName = "Volkswagen Touran - Préfécture de police"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_POLICE"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/micka/micka_mercura_vega_mini.mdl", pos = Vector( 0, -8, 85 ), ang = Angle( 0, 180, 4 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Mercura Vega Mini
    { model = "models/tdmcars/emergency/equipment/fedsig_viper_dual.mdl", pos = Vector( 6, 58, 56.5 ), ang = Angle( 0, 90, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Federal Signal Viper Dual
    { model = "models/tdmcars/emergency/equipment/fedsig_viper_dual.mdl", pos = Vector( -6, 58, 56.5 ), ang = Angle( 0, 90, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Federal Signal Viper Dual
    { model = "models/tdmcars/emergency/equipment/fedsig_viper_dual.mdl", pos = Vector( -26, 55.7, 56.5 ), ang = Angle( 0, 100, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Federal Signal Viper Dual
    { model = "models/tdmcars/emergency/equipment/fedsig_viper_dual.mdl", pos = Vector( 26, 55.7, 56.5 ), ang = Angle( 0, 80, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Federal Signal Viper Dual
    { model = "models/supermighty/photon/whelen_linz3.mdl", pos = Vector( -10, 108.5, 36.5 ), ang = Angle( 0, -85, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Tir3
    { model = "models/supermighty/photon/whelen_linz3.mdl", pos = Vector( 10, 108.5, 36.5 ), ang = Angle( 0, -95, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Tir3
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( -2.91, 7.3, 84.64 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Mercura Vega Mini
        { offset = Vector( -2.91, 7.3, 84.64 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega Mini
        { offset = Vector( -2.91, -7.3, 84.64 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Mercura Vega Mini
        { offset = Vector( -2.91, -7.3, 84.64 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega Mini
        { offset = Vector( -11.49, 0, 85.24 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega Mini
        { offset = Vector( -11.49, 0, 85.24 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega Mini
        { offset = Vector( -11.49, -6.5, 85.24 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega Mini
        { offset = Vector( -11.49, -6.5, 85.24 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega Mini
        { offset = Vector( -11.49, 6.5, 85.24 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega Mini
        { offset = Vector( -11.49, 6.5, 85.24 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega Mini
        { offset = Vector( -7.5, 12, 84.97 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega Mini
        { offset = Vector( -7.5, 12, 84.97 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega Mini
        { offset = Vector( -7.6, -11.9, 84.97 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega Mini
        { offset = Vector( -7.6, -11.9, 84.97 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega Mini
        { offset = Vector( 58.63, -3.9, 57.28 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 58.63, -3.9, 57.28 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 58.63, -8.1, 57.28 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 58.63, -8.1, 57.28 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 58.63, 8.1, 57.28 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 58.63, 8.1, 57.28 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 58.63, 3.9, 57.28 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 58.63, 3.9, 57.28 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 55.96, 28.18, 57.28 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 55.96, 28.18, 57.28 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 56.69, 24.04, 57.28 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 56.69, 24.04, 57.28 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 56.69, -24.04, 57.28 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 56.69, -24.04, 57.28 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 55.96, -28.18, 57.28 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 55.96, -28.18, 57.28 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 109.3, 10.07, 36.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 109.3, 10.07, 36.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 109.3, -10.07, 36.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 109.3, -10.07, 36.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
    }
end

if SERVER then
    ENT.LPSmartSkin = "models/metrohd/vw_touran/prefe" -- livrée Photon (matériau « skin »)
    ENT.LPBodygroups = { [18] = 1 }
end

