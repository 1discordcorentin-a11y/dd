-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_police_citroen_berlingo.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Citroën Berlingo - Police nationale (Glide)
    Reprend la classe Photon « citroen_berlingo_-_police_nationale_103075219 » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_w4nou_citroen_berlingo_2011"
ENT.PrintName = "Citroën Berlingo - Police nationale"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_POLICE"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/w4nou/mercura_mlx4.mdl", pos = Vector( 0, -15, 74.25 ), ang = Angle( 3, 90, 0 ), scale = 0.74, skin = 0, bodygroups = {  }, submaterials = { [5] = "models/w4nou/shared_texture/grey_rim", [8] = "models/w4nou/shared_texture/blue_glass" } }, -- Mercura MLX4
    { model = "models/w4nou/gps_balise.mdl", pos = Vector( 0, -40, 77.25 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = { [0] = "models/w4nou/shared_texture/skin" } }, -- accessoire
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( -16.48, -24.23, 81.65 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Mercura MLX4
        { offset = Vector( -16.48, -24.23, 81.65 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16, -23.09, 81.65 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16, -23.09, 81.65 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, -22.64, 81.65 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, -22.64, 81.65 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.82, -23.09, 81.65 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.82, -23.09, 81.65 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.37, -24.2, 81.65 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.37, -24.2, 81.65 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.82, -25.31, 81.65 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.82, -25.31, 81.65 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, -25.79, 81.65 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, -25.79, 81.65 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16.04, -25.31, 81.65 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16.04, -25.31, 81.65 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16.48, -14.8, 81.65 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16.48, -14.8, 81.65 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16, -13.65, 81.65 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16, -13.65, 81.65 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, -13.21, 81.65 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, -13.21, 81.65 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.82, -13.65, 81.65 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.82, -13.65, 81.65 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.37, -14.76, 81.65 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.37, -14.76, 81.65 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.82, -15.87, 81.65 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.82, -15.87, 81.65 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, -16.35, 81.65 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, -16.35, 81.65 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16.04, -15.87, 81.65 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16.04, -15.87, 81.65 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16.48, 14.8, 81.65 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Mercura MLX4
        { offset = Vector( -16.48, 14.8, 81.65 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16, 13.65, 81.65 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16, 13.65, 81.65 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, 13.21, 81.65 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, 13.21, 81.65 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.82, 13.65, 81.65 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.82, 13.65, 81.65 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.37, 14.84, 81.65 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.37, 14.84, 81.65 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.82, 15.95, 81.65 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.82, 15.95, 81.65 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, 16.43, 81.65 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, 16.43, 81.65 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16.04, 15.95, 81.65 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16.04, 15.95, 81.65 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16.48, 24.38, 81.65 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16.48, 24.38, 81.65 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16, 23.24, 81.65 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16, 23.24, 81.65 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, 22.79, 81.65 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, 22.79, 81.65 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.82, 23.24, 81.65 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.82, 23.24, 81.65 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.37, 24.35, 81.65 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.37, 24.35, 81.65 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.82, 25.46, 81.65 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -13.82, 25.46, 81.65 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, 25.94, 81.65 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, 25.94, 81.65 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16.04, 25.46, 81.65 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -16.04, 25.46, 81.65 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -18.81, -12.03, 79.98 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -18.81, -12.03, 79.98 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -18.81, -7.21, 79.98 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -18.81, -7.21, 79.98 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -18.81, -2.4, 79.98 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -18.81, -2.4, 79.98 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -18.81, 2.4, 79.98 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -18.81, 2.4, 79.98 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -18.81, 7.21, 79.98 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -18.81, 7.21, 79.98 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -18.81, 12.03, 79.98 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -18.81, 12.03, 79.98 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, 25.31, 77.39 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, 25.31, 77.39 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, -25.31, 77.39 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
        { offset = Vector( -14.93, -25.31, 77.39 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura MLX4
    }
end

if SERVER then
    ENT.LPSkin = 2
    ENT.LPBodygroups = { [3] = 1 }
end

