-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_bac_megane_4_estate.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Renault Megane 4 Estate - Banalisé (Glide)
    Reprend la classe Photon « megane_4_banalise » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_azok30_renault_megane_4_estate_gt"
ENT.PrintName = "Renault Megane 4 Estate - Banalisé"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_BAC"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true
ENT.LPPropsSiActif = true -- banalisé : gyros/accessoires visibles seulement gyrophares allumés

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/mrssx/gyroled.mdl", pos = Vector( 0, 48, 45.2 ), ang = Angle( 10, 90, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Gyroled Bleu
    { model = "models/mrssx/gyroled.mdl", pos = Vector( 23.15, 9, 62 ), ang = Angle( 9, 90, 4 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Gyroled Bleu
    { model = "models/tdmcars/emergency/equipment/fedsig_viper_dual.mdl", pos = Vector( 0, 50.08, 45.61 ), ang = Angle( 0, 90, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Federal Signal Viper Dual
    { model = "models/elkayaco/pare_soleil_paris_city.mdl", pos = Vector( 19, 27, 55 ), ang = Angle( 4, -4, 61 ), scale = 0.8, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 49.74, -1.3, 47.23 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Gyroled Bleu
        { offset = Vector( 49.74, -1.3, 47.23 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Gyroled Bleu
        { offset = Vector( 50.27, 0, 47.14 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Gyroled Bleu
        { offset = Vector( 50.27, 0, 47.14 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Gyroled Bleu
        { offset = Vector( 49.68, 1.4, 47.24 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Gyroled Bleu
        { offset = Vector( 49.68, 1.4, 47.24 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Gyroled Bleu
        { offset = Vector( 48.4, 1.9, 47.47 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Gyroled Bleu
        { offset = Vector( 48.4, 1.9, 47.47 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Gyroled Bleu
        { offset = Vector( 47.02, 1.3, 47.71 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Gyroled Bleu
        { offset = Vector( 47.02, 1.3, 47.71 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Gyroled Bleu
        { offset = Vector( 46.53, 0, 47.79 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Gyroled Bleu
        { offset = Vector( 46.53, 0, 47.79 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Gyroled Bleu
        { offset = Vector( 47.12, -1.4, 47.69 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Gyroled Bleu
        { offset = Vector( 47.12, -1.4, 47.69 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Gyroled Bleu
        { offset = Vector( 48.4, -1.9, 47.47 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Gyroled Bleu
        { offset = Vector( 48.4, -1.9, 47.47 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Gyroled Bleu
        { offset = Vector( 10.69, -24.61, 63.96 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Gyroled Bleu
        { offset = Vector( 10.69, -24.61, 63.96 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Gyroled Bleu
        { offset = Vector( 11.24, -23.31, 63.97 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Gyroled Bleu
        { offset = Vector( 11.24, -23.31, 63.97 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Gyroled Bleu
        { offset = Vector( 10.66, -21.91, 64.16 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Gyroled Bleu
        { offset = Vector( 10.66, -21.91, 64.16 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Gyroled Bleu
        { offset = Vector( 9.38, -21.42, 64.4 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Gyroled Bleu
        { offset = Vector( 9.38, -21.42, 64.4 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Gyroled Bleu
        { offset = Vector( 7.99, -22.01, 64.57 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Gyroled Bleu
        { offset = Vector( 7.99, -22.01, 64.57 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Gyroled Bleu
        { offset = Vector( 7.48, -23.31, 64.56 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Gyroled Bleu
        { offset = Vector( 7.48, -23.31, 64.56 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Gyroled Bleu
        { offset = Vector( 8.06, -24.71, 64.37 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Gyroled Bleu
        { offset = Vector( 8.06, -24.71, 64.37 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Gyroled Bleu
        { offset = Vector( 9.34, -25.21, 64.14 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Gyroled Bleu
        { offset = Vector( 9.34, -25.21, 64.14 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Gyroled Bleu
        { offset = Vector( 50.71, 2.1, 46.39 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 50.71, 2.1, 46.39 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 50.71, -2.1, 46.39 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 50.71, -2.1, 46.39 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
    }
end

if SERVER then
    ENT.LPSkin = 0
end

