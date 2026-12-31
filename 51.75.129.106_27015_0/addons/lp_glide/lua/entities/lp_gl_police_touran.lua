-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_police_touran.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Volkswagen Touran - Police (Glide)
    Reprend la classe Photon « p.n._-_vkswagen_touran_175094757 » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_metrohd_vw_touran"
ENT.PrintName = "Volkswagen Touran - Police"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_POLICE"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/creator_2013/mercura_vega.mdl", pos = Vector( 0, -8, 81.2 ), ang = Angle( 0, 180, 2 ), scale = 0.88, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Mercura Vega
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( -2.8, 8.01, 85.07 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Mercura Vega
        { offset = Vector( -2.8, 8.01, 85.07 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -2.84, -7.66, 85.16 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Mercura Vega
        { offset = Vector( -2.84, -7.66, 85.16 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -2.8, 17.42, 85.11 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -2.8, 17.42, 85.11 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -3.11, -16.72, 85.14 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -3.11, -16.72, 85.14 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -2.58, 26.49, 85.15 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -2.58, 26.49, 85.15 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -3.06, -26.14, 85.12 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -3.06, -26.14, 85.12 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -12.94, 8.05, 85.6 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -12.94, 8.05, 85.6 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -13.04, -7.66, 85.51 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -13.04, -7.66, 85.51 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -12.77, 17.12, 85.55 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -12.77, 17.12, 85.55 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -13.04, -17.07, 85.56 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -13.04, -17.07, 85.56 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -12.75, 26.49, 85.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -12.75, 26.49, 85.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -13.22, -26.09, 85.59 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -13.22, -26.09, 85.59 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -7.86, 30.67, 85.29 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -7.86, 30.67, 85.29 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -8.12, -30.5, 85.43 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
        { offset = Vector( -8.12, -30.5, 85.43 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Mercura Vega
    }
end

if SERVER then
    ENT.LPSkin = 8
    ENT.LPBodygroups = { [18] = 1 }
end

