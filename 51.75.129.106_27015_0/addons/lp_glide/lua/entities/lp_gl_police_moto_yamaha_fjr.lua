-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_police_moto_yamaha_fjr.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Yamaha FJR 1300 - Police Nationale (Glide)
    Reprend la classe Photon « yamaha_-_police_nationale_103075219 » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_dreams_yamaha_fjr1300"
ENT.PrintName = "Yamaha FJR 1300 - Police Nationale"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_POLICE"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/w4nou/federal_signal_lm_400.mdl", pos = Vector( 6.75, -45, 58.7 ), ang = Angle( 0, 0, 0 ), scale = 0.6, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Federal Signal - LM 400
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 9.6, 32.5, 42 ), ang = Angle( 0, 0, 0 ), scale = 0.6, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( -10, 32.5, 42 ), ang = Angle( 0, 0, 0 ), scale = 0.6, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 9.6, 32.5, 40.75 ), ang = Angle( 0, 0, 0 ), scale = 0.6, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( -10, 32.5, 40.75 ), ang = Angle( 0, 0, 0 ), scale = 0.6, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/w4nou/mat_moto.mdl", pos = Vector( 6.75, -45, 40 ), ang = Angle( 0, 0, 0 ), scale = 0.6, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( -42.9, -6.75, 59.9 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Federal Signal - LM 400
        { offset = Vector( -42.9, -6.75, 59.9 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -43.07, -7.59, 59.9 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -43.07, -7.59, 59.9 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -43.52, -8.32, 59.9 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -43.52, -8.32, 59.9 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -44.19, -8.82, 59.9 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -44.19, -8.82, 59.9 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -45, -9, 59.9 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -45, -9, 59.9 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -45.81, -8.82, 59.9 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -45.81, -8.82, 59.9 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -46.48, -8.32, 59.9 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -46.48, -8.32, 59.9 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -46.93, -7.59, 59.9 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -46.93, -7.59, 59.9 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -47.1, -6.75, 59.9 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -47.1, -6.75, 59.9 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -46.93, -5.91, 59.9 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -46.93, -5.91, 59.9 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -46.48, -5.17, 59.9 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -46.48, -5.17, 59.9 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -45.81, -4.68, 59.9 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -45.81, -4.68, 59.9 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -45, -4.5, 59.9 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -45, -4.5, 59.9 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -44.19, -4.68, 59.9 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -44.19, -4.68, 59.9 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -43.52, -5.17, 59.9 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -43.52, -5.17, 59.9 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -43.07, -5.91, 59.9 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( -43.07, -5.91, 59.9 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal - LM 400
        { offset = Vector( 32.8, -10.48, 42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Ion
        { offset = Vector( 32.8, -10.48, 42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Ion
        { offset = Vector( 32.8, -8.72, 42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Ion
        { offset = Vector( 32.8, -8.72, 42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Ion
        { offset = Vector( 32.8, 9.12, 42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Whelen Ion
        { offset = Vector( 32.8, 9.12, 42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Ion
        { offset = Vector( 32.8, 10.88, 42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Ion
        { offset = Vector( 32.8, 10.88, 42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Ion
        { offset = Vector( 32.8, -10.48, 40.75 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 32.8, -10.48, 40.75 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 32.8, -8.72, 40.75 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 32.8, -8.72, 40.75 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 32.8, 9.12, 40.75 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 32.8, 9.12, 40.75 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 32.8, 10.88, 40.75 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 32.8, 10.88, 40.75 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
    }
end

if SERVER then
    ENT.LPSkin = 0
    ENT.LPSubMaterials = { [6] = "models/w4_reskin_yogi/yamaha_fjr1300/skin3" }
    ENT.LPEngineVariante = { MinRPMTorque = 9028, MaxRPMTorque = 10621 }
    ENT.LPGears = { [-1] = 4.71, [0] = 0, [1] = 0.584 } -- rapport unique de la variante
end

