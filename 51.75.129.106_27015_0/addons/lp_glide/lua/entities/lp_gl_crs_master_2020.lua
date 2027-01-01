-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_crs_master_2020.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Renault Master 2020 - CRS (Glide)
    Reprend la classe Photon « renault_master_2020_-_crs_103075219 » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_w4nou_renault_master_2020"
ENT.PrintName = "Renault Master 2020 - CRS"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_CRS"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/w4nou/mercura_m80.mdl", pos = Vector( 25, 10, 100.4 ), ang = Angle( 0, 90, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Mercura M80
    { model = "models/w4nou/mercura_m80.mdl", pos = Vector( -25, 10, 100.4 ), ang = Angle( 0, 90, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Mercura M80
    { model = "models/w4nou/mercura_m80.mdl", pos = Vector( 25, -110, 100.4 ), ang = Angle( 0, 90, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Mercura M80
    { model = "models/w4nou/mercura_m80.mdl", pos = Vector( -25, -110, 100.4 ), ang = Angle( 0, 90, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Mercura M80
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 15, 111, 38.5 ), ang = Angle( 0, -15, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( -15, 111, 38.5 ), ang = Angle( 0, 15, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 9.83, -27, 103.4 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Mercura M80
        { offset = Vector( 9.83, -27, 103.4 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 8.27, -26.35, 103.4 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 8.27, -26.35, 103.4 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 7.67, -24.9, 103.4 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 7.67, -24.9, 103.4 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 8.27, -23.4, 103.4 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 8.27, -23.4, 103.4 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 9.83, -22.8, 103.4 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 9.83, -22.8, 103.4 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 11.27, -23.4, 103.4 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 11.27, -23.4, 103.4 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 11.92, -24.9, 103.4 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 11.92, -24.9, 103.4 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 11.27, -26.4, 103.4 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 11.27, -26.4, 103.4 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 9.83, 23, 103.4 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Mercura M80
        { offset = Vector( 9.83, 23, 103.4 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 8.27, 23.65, 103.4 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 8.27, 23.65, 103.4 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 7.67, 25.1, 103.4 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 7.67, 25.1, 103.4 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 8.27, 26.6, 103.4 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 8.27, 26.6, 103.4 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 9.83, 27.2, 103.4 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 9.83, 27.2, 103.4 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 11.27, 26.6, 103.4 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 11.27, 26.6, 103.4 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 11.92, 25.1, 103.4 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 11.92, 25.1, 103.4 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 11.27, 23.6, 103.4 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 11.27, 23.6, 103.4 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -110.17, -27, 103.4 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -110.17, -27, 103.4 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -111.73, -26.35, 103.4 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -111.73, -26.35, 103.4 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -112.33, -24.9, 103.4 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -112.33, -24.9, 103.4 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -111.73, -23.4, 103.4 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -111.73, -23.4, 103.4 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -110.17, -22.8, 103.4 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -110.17, -22.8, 103.4 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -108.73, -23.4, 103.4 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -108.73, -23.4, 103.4 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -108.08, -24.9, 103.4 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -108.08, -24.9, 103.4 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -108.73, -26.4, 103.4 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -108.73, -26.4, 103.4 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -110.17, 23, 103.4 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -110.17, 23, 103.4 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -111.73, 23.65, 103.4 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -111.73, 23.65, 103.4 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -112.33, 25.1, 103.4 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -112.33, 25.1, 103.4 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -111.73, 26.6, 103.4 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -111.73, 26.6, 103.4 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -110.17, 27.2, 103.4 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -110.17, 27.2, 103.4 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -108.73, 26.6, 103.4 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -108.73, 26.6, 103.4 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -108.08, 25.1, 103.4 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -108.08, 25.1, 103.4 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -108.73, 23.6, 103.4 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( -108.73, 23.6, 103.4 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura M80
        { offset = Vector( 111.11, -16.54, 38.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 111.11, -16.54, 38.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 111.86, -13.72, 38.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 111.86, -13.72, 38.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 111.86, 13.72, 38.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 111.86, 13.72, 38.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 111.11, 16.54, 38.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 111.11, 16.54, 38.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
    }
end

if SERVER then
    ENT.LPSkin = 9
    ENT.LPBodygroups = { [3] = 1 }
end

