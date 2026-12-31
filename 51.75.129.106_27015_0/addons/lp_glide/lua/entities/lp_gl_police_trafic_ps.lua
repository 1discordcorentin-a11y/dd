-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_police_trafic_ps.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Renault Trafic - Police Secours (Glide)
    Reprend le Renault Trafic PS de PaoloLeDonuts (Workshop 2732280418) :
    livrée (matériaux de l'addon Paolo, requis), accessoires et gyrophares Photon d'origine.
    Feux Ion du pare-chocs : modèle Whelen Ion (schmal) à la place du modèle Sentry absent.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_w4nou_renault_trafic_2015"
ENT.PrintName = "Renault Trafic - Police Secours"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_POLICE"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/schmal/whelen_ion.mdl", pos = Vector( 13.5, 114.8, 34.15 ), ang = Angle( -4, -4, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Ion Police Trafic Paolo
    { model = "models/schmal/whelen_ion.mdl", pos = Vector( -13.5, 114.8, 34.15 ), ang = Angle( 4, 4, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Ion Police Trafic Paolo
    { model = "models/w4nou/mercura_mlx4.mdl", pos = Vector( 0, -28, 82.25 ), ang = Angle( 0, 90, 0 ), scale = 1, skin = 0, bodygroups = { { 0, 1 } }, submaterials = {  } }, -- Mercura MLX4
    { model = "models/w4nou/gps_balise.mdl", pos = Vector( 0, -51.75, 89.1 ), ang = Angle( 0, 0, 0 ), scale = 1.5, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 115.2, -14.99, 34.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Ion Police Trafic Paolo
        { offset = Vector( 115.2, -14.99, 34.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Ion Police Trafic Paolo
        { offset = Vector( 115.4, -12.08, 34.05 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Ion Police Trafic Paolo
        { offset = Vector( 115.4, -12.08, 34.05 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Ion Police Trafic Paolo
        { offset = Vector( 115.4, 12.08, 34.05 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Ion Police Trafic Paolo
        { offset = Vector( 115.4, 12.08, 34.05 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Ion Police Trafic Paolo
        { offset = Vector( 115.2, 14.99, 34.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Ion Police Trafic Paolo
        { offset = Vector( 115.2, 14.99, 34.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Ion Police Trafic Paolo
        { offset = Vector( -30, -32.75, 92.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -30, -32.75, 92.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -29.35, -31.2, 92.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -29.35, -31.2, 92.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, -30.6, 92.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, -30.6, 92.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -26.4, -31.2, 92.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -26.4, -31.2, 92.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -25.8, -32.7, 92.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -25.8, -32.7, 92.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -26.4, -34.2, 92.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -26.4, -34.2, 92.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, -34.85, 92.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, -34.85, 92.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -29.4, -34.2, 92.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -29.4, -34.2, 92.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -30, -20, 92.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -30, -20, 92.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -29.35, -18.45, 92.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -29.35, -18.45, 92.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, -17.85, 92.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, -17.85, 92.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -26.4, -18.45, 92.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -26.4, -18.45, 92.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -25.8, -19.95, 92.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -25.8, -19.95, 92.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -26.4, -21.45, 92.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -26.4, -21.45, 92.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, -22.1, 92.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, -22.1, 92.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -29.4, -21.45, 92.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -29.4, -21.45, 92.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -30, 20, 92.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -30, 20, 92.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -29.35, 18.45, 92.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -29.35, 18.45, 92.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, 17.85, 92.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, 17.85, 92.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -26.4, 18.45, 92.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -26.4, 18.45, 92.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -25.8, 20.05, 92.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -25.8, 20.05, 92.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -26.4, 21.55, 92.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -26.4, 21.55, 92.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, 22.2, 92.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, 22.2, 92.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -29.4, 21.55, 92.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -29.4, 21.55, 92.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -30, 32.95, 92.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -30, 32.95, 92.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -29.35, 31.4, 92.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -29.35, 31.4, 92.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, 30.8, 92.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, 30.8, 92.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -26.4, 31.4, 92.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -26.4, 31.4, 92.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -25.8, 32.9, 92.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -25.8, 32.9, 92.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -26.4, 34.4, 92.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -26.4, 34.4, 92.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, 35.05, 92.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, 35.05, 92.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -29.4, 34.4, 92.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -29.4, 34.4, 92.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -33.15, -16.25, 90 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Mercura MLX4
        { offset = Vector( -33.15, -16.25, 90 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Mercura MLX4
        { offset = Vector( -33.15, -9.75, 90 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Mercura MLX4
        { offset = Vector( -33.15, -9.75, 90 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Mercura MLX4
        { offset = Vector( -33.15, -3.25, 90 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Mercura MLX4
        { offset = Vector( -33.15, -3.25, 90 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Mercura MLX4
        { offset = Vector( -33.15, 3.25, 90 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Mercura MLX4
        { offset = Vector( -33.15, 3.25, 90 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Mercura MLX4
        { offset = Vector( -33.15, 9.75, 90 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Mercura MLX4
        { offset = Vector( -33.15, 9.75, 90 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Mercura MLX4
        { offset = Vector( -33.15, 16.25, 90 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Mercura MLX4
        { offset = Vector( -33.15, 16.25, 90 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, 34.2, 86.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, 34.2, 86.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, -34.2, 86.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
        { offset = Vector( -27.9, -34.2, 86.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Mercura MLX4
    }
end

if SERVER then
    ENT.LPSmartSkin = "models/w4nou/renault_trafic_2015/skinps" -- livrée Photon (matériau « skin »)
    ENT.LPBodygroups = { [3] = 1 }
    ENT.LPSubMaterials = { [15] = "paolo/shared/plate_77_paolo" }
end

