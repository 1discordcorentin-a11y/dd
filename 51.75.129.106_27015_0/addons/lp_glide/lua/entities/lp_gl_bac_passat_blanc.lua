-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_bac_passat_blanc.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Bac75N - VW Passat - Blanc (Glide)
    Reprend la classe Photon « Bac75N - VW Passat - Blanc » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_metrohd_vw_passat_variant"
ENT.PrintName = "Bac75N - VW Passat - Blanc"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_BAC"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/creator_2013/mercura_vega.mdl", pos = Vector( 0, -10, 72 ), ang = Angle( 0, 180, 0 ), scale = 0.8, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Mercura Vega
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 10, 115.2, 31.5 ), ang = Angle( 0, -5, 15 ), scale = 0.81, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( -10, 115.2, 31.5 ), ang = Angle( 0, 5, 15 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( -5.4, 7.28, 75.68 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Mercura Vega
        { offset = Vector( -5.4, 7.28, 75.68 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -5.44, -6.96, 75.76 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Mercura Vega
        { offset = Vector( -5.44, -6.96, 75.76 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -5.4, 15.84, 75.72 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -5.4, 15.84, 75.72 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -5.68, -15.2, 75.74 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -5.68, -15.2, 75.74 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -5.2, 24.08, 75.76 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -5.2, 24.08, 75.76 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -5.64, -23.76, 75.72 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -5.64, -23.76, 75.72 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -14.62, 7.32, 75.84 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -14.62, 7.32, 75.84 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -14.72, -6.96, 75.76 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -14.72, -6.96, 75.76 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -14.47, 15.56, 75.8 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -14.47, 15.56, 75.8 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -14.72, -15.52, 75.8 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -14.72, -15.52, 75.8 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -14.46, 24.08, 75.76 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -14.46, 24.08, 75.76 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -14.88, -23.72, 75.82 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -14.88, -23.72, 75.82 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -10, 27.88, 75.72 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -10, 27.88, 75.72 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -10.24, -27.73, 75.84 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -10.24, -27.73, 75.84 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( 115.49, -11.21, 31.6 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 115.49, -11.21, 31.6 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 115.69, -8.86, 31.6 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 115.69, -8.86, 31.6 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 115.81, 8.59, 31.63 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 115.81, 8.59, 31.63 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 115.55, 11.5, 31.63 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 115.55, 11.5, 31.63 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
    }
end

if SERVER then
    ENT.LPSkin = 6
end

