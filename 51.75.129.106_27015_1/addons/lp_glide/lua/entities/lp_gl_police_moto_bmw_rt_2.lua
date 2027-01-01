-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_police_moto_bmw_rt_2.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : BMW 1200 RT - Police Nationale 2 (Glide)
    Reprend la classe Photon « bmw_-_police_nationale2_103075219 » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_cardacane_bmw_1200rt"
ENT.PrintName = "BMW 1200 RT - Police Nationale 2"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_POLICE"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/w4nou/federal_signal_lm_400.mdl", pos = Vector( 10, -40, 58.5 ), ang = Angle( 0, 90, 0 ), scale = 0.85, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Federal Signal - LM 400
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( -14, 25, 47.5 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 14, 25, 47.5 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/w4nou/mat_moto.mdl", pos = Vector( 10, -40, 40 ), ang = Angle( 0, 0, 0 ), scale = 0.6, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
    { model = "models/hunter/blocks/cube025x125x025.mdl", pos = Vector( 10, 25, 43.5 ), ang = Angle( 0, 90, -45 ), scale = Vector( 0.05, 0.1, 0.05 ), skin = 0, bodygroups = {  }, submaterials = { [0] = "models/w4nou/shared_texture/black" } }, -- accessoire
    { model = "models/hunter/blocks/cube025x125x025.mdl", pos = Vector( 11.5, 25, 43.5 ), ang = Angle( 0, 90, -45 ), scale = Vector( 0.05, 0.1, 0.05 ), skin = 0, bodygroups = {  }, submaterials = { [0] = "models/w4nou/shared_texture/black" } }, -- accessoire
    { model = "models/hunter/blocks/cube025x125x025.mdl", pos = Vector( -10, 24.5, 43.5 ), ang = Angle( 0, -90, -45 ), scale = Vector( 0.05, 0.1, 0.05 ), skin = 0, bodygroups = {  }, submaterials = { [0] = "models/w4nou/shared_texture/black" } }, -- accessoire
    { model = "models/hunter/blocks/cube025x125x025.mdl", pos = Vector( -11.5, 24.5, 43.5 ), ang = Angle( 0, -90, -45 ), scale = Vector( 0.05, 0.1, 0.05 ), skin = 0, bodygroups = {  }, submaterials = { [0] = "models/w4nou/shared_texture/black" } }, -- accessoire
    { model = "models/props/cs_office/fire_extinguisher.mdl", pos = Vector( 12.5, -23, 17.5 ), ang = Angle( 0, 180, 25 ), scale = 0.65, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( -40, -7.03, 60.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Federal Signal - LM 400
        { offset = Vector( -40, -7.03, 60.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -38.81, -7.26, 60.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -38.81, -7.26, 60.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -37.77, -7.9, 60.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -37.77, -7.9, 60.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -37.07, -8.85, 60.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -37.07, -8.85, 60.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -36.81, -10, 60.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -36.81, -10, 60.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -37.07, -11.15, 60.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -37.07, -11.15, 60.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -37.77, -12.1, 60.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -37.77, -12.1, 60.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -38.81, -12.74, 60.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -38.81, -12.74, 60.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -40, -12.97, 60.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -40, -12.97, 60.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -41.19, -12.74, 60.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -41.19, -12.74, 60.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -42.23, -12.1, 60.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -42.23, -12.1, 60.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -42.93, -11.15, 60.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -42.93, -11.15, 60.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -43.19, -10, 60.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -43.19, -10, 60.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -42.93, -8.85, 60.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -42.93, -8.85, 60.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -42.23, -7.9, 60.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -42.23, -7.9, 60.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -41.19, -7.26, 60.2 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -41.19, -7.26, 60.2 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( 25.5, 12.54, 47.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Whelen Ion
        { offset = Vector( 25.5, 12.54, 47.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Ion
        { offset = Vector( 25.5, 15.46, 47.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Ion
        { offset = Vector( 25.5, 15.46, 47.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Ion
        { offset = Vector( 25.5, -15.46, 47.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Ion
        { offset = Vector( 25.5, -15.46, 47.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Ion
        { offset = Vector( 25.5, -12.54, 47.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Ion
        { offset = Vector( 25.5, -12.54, 47.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Ion
    }
end

if SERVER then
    ENT.LPSkin = 0
    ENT.LPBodygroups = { [4] = 1 }
    ENT.LPSubMaterials = { [0] = "models/w4_reskin_yogi/bmw_1200rt/skin4" }
    ENT.LPEngineVariante = { MinRPMTorque = 7384, MaxRPMTorque = 8687 }
    ENT.LPGears = { [-1] = 5.76, [0] = 0, [1] = 0.645 } -- rapport unique de la variante
end

