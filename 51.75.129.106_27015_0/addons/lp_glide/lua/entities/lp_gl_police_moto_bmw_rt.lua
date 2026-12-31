-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_police_moto_bmw_rt.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : BMW 1200 RT - Police Nationale (Glide)
    Reprend la classe Photon « bmw_-_police_nationale_103075219 » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_cardacane_bmw_1200rt"
ENT.PrintName = "BMW 1200 RT - Police Nationale"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_POLICE"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/creator_2013/fedsig_ultrastar/fedsig_ultrastar.mdl", pos = Vector( 10, -40, 59 ), ang = Angle( 0, 90, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Federal Signal UltraStar
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 8, -35, 39.25 ), ang = Angle( -10, -90, 0 ), scale = 0.75, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion Split
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( -8, -35, 39.25 ), ang = Angle( 10, 90, 0 ), scale = 0.75, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion Split
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( -14, 25, 47.5 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 14, 25, 47.5 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/w4nou/mat_moto.mdl", pos = Vector( 10, -40, 40 ), ang = Angle( 0, 0, 0 ), scale = 0.6, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
    { model = "models/hunter/blocks/cube025x125x025.mdl", pos = Vector( 10, 25, 43.5 ), ang = Angle( 0, 90, -45 ), scale = Vector( 0.05, 0.1, 0.05 ), skin = 0, bodygroups = {  }, submaterials = { [0] = "models/w4nou/shared_texture/black" } }, -- accessoire
    { model = "models/hunter/blocks/cube025x125x025.mdl", pos = Vector( 11.5, 25, 43.5 ), ang = Angle( 0, 90, -45 ), scale = Vector( 0.05, 0.1, 0.05 ), skin = 0, bodygroups = {  }, submaterials = { [0] = "models/w4nou/shared_texture/black" } }, -- accessoire
    { model = "models/hunter/blocks/cube025x125x025.mdl", pos = Vector( -10, 24.5, 43.5 ), ang = Angle( 0, -90, -45 ), scale = Vector( 0.05, 0.1, 0.05 ), skin = 0, bodygroups = {  }, submaterials = { [0] = "models/w4nou/shared_texture/black" } }, -- accessoire
    { model = "models/hunter/blocks/cube025x125x025.mdl", pos = Vector( -11.5, 24.5, 43.5 ), ang = Angle( 0, -90, -45 ), scale = Vector( 0.05, 0.1, 0.05 ), skin = 0, bodygroups = {  }, submaterials = { [0] = "models/w4nou/shared_texture/black" } }, -- accessoire
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( -40, -8.5, 61.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Federal Signal UltraStar
        { offset = Vector( -40, -8.5, 61.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( -41.5, -10, 61.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( -41.5, -10, 61.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( -40, -11.5, 61.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( -40, -11.5, 61.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( -38.5, -10, 61.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( -38.5, -10, 61.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( -36.08, -8.38, 39.44 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion Split
        { offset = Vector( -36.08, -8.38, 39.44 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion Split
        { offset = Vector( -33.92, -8.38, 39.06 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion Split
        { offset = Vector( -33.92, -8.38, 39.06 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion Split
        { offset = Vector( -33.92, 8.38, 39.06 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion Split
        { offset = Vector( -33.92, 8.38, 39.06 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion Split
        { offset = Vector( -36.08, 8.38, 39.44 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion Split
        { offset = Vector( -36.08, 8.38, 39.44 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion Split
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
    ENT.LPSubMaterials = { [0] = "models/w4_reskin_yogi/bmw_1200rt/skin3" }
    ENT.LPEngineVariante = { MinRPMTorque = 5965, MaxRPMTorque = 7017 }
    ENT.LPGears = { [-1] = 7.13, [0] = 0, [1] = 0.713 } -- rapport unique de la variante
end

