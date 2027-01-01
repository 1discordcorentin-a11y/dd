-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_crs_trafic_mo_refl.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Renault Trafic - Maintien de l'ordre (réfléchissant) (Glide)
    Reprend le Renault Trafic MO réfléchissant de PaoloLeDonuts (Workshop 2732280418) :
    livrée (matériaux de l'addon Paolo, requis), accessoires et gyrophares Photon d'origine.
    Feux Ion du pare-chocs : modèle Whelen Ion (schmal) à la place du modèle Sentry absent.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_w4nou_renault_trafic_2015"
ENT.PrintName = "Renault Trafic - Maintien de l'ordre (réfléchissant)"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_CRS"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/schmal/whelen_ion.mdl", pos = Vector( 13.5, 114.8, 34.15 ), ang = Angle( -4, -4, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Ion Police Trafic Paolo
    { model = "models/schmal/whelen_ion.mdl", pos = Vector( -13.5, 114.8, 34.15 ), ang = Angle( 4, 4, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Ion Police Trafic Paolo
    { model = "models/w4nou/mercura_gyroled_classic.mdl", pos = Vector( -30, -81.5, 87.4 ), ang = Angle( 3, 180, -1.5 ), scale = 1, skin = 0, bodygroups = { { 0, 1 } }, submaterials = {  } }, -- W4 - Mercura Gyroled Classic
    { model = "models/w4nou/mercura_gyroled_classic.mdl", pos = Vector( 30, -81.5, 87.4 ), ang = Angle( -3, 180, -1.5 ), scale = 1, skin = 0, bodygroups = { { 0, 1 } }, submaterials = {  } }, -- W4 - Mercura Gyroled Classic
    { model = "models/w4nou/mercura_gyroled_classic.mdl", pos = Vector( 0, 20, 88.65 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 0, bodygroups = { { 0, 1 } }, submaterials = {  } }, -- W4 - Mercura Gyroled Classic
    { model = "models/w4nou/pare_buffle_crs_autoroute.mdl", pos = Vector( 0, 123, 21 ), ang = Angle( 0, 0, 0 ), scale = 0.9, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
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
        { offset = Vector( -81.54, 32.34, 88.98 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -81.54, 32.34, 88.98 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -83.04, 31.58, 88.98 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -83.04, 31.58, 88.98 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -83.79, 30.09, 89.04 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -83.79, 30.09, 89.04 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -83.04, 28.59, 89.14 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -83.04, 28.59, 89.14 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -81.54, 27.84, 89.21 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -81.54, 27.84, 89.21 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -80.05, 28.59, 89.21 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -80.05, 28.59, 89.21 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -79.3, 30.09, 89.16 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -79.3, 30.09, 89.16 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -80.05, 31.59, 89.06 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -80.05, 31.59, 89.06 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -81.54, -27.84, 89.21 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -81.54, -27.84, 89.21 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -83.04, -28.59, 89.14 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -83.04, -28.59, 89.14 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -83.79, -30.09, 89.04 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -83.79, -30.09, 89.04 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -83.04, -31.58, 88.98 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -83.04, -31.58, 88.98 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -81.54, -32.34, 88.98 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -81.54, -32.34, 88.98 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -80.05, -31.59, 89.06 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -80.05, -31.59, 89.06 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -79.3, -30.09, 89.16 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -79.3, -30.09, 89.16 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -80.05, -28.59, 89.21 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -80.05, -28.59, 89.21 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 20, -2.25, 90.35 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 20, -2.25, 90.35 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 21.5, -1.5, 90.35 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 21.5, -1.5, 90.35 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 22.25, 0, 90.35 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 22.25, 0, 90.35 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 21.5, 1.5, 90.35 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 21.5, 1.5, 90.35 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 20, 2.25, 90.35 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 20, 2.25, 90.35 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 18.5, 1.5, 90.35 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 18.5, 1.5, 90.35 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 17.75, 0, 90.35 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 17.75, 0, 90.35 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 18.5, -1.5, 90.35 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 18.5, -1.5, 90.35 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
    }
end

if SERVER then
    ENT.LPSmartSkin = "models/w4nou/renault_trafic_2015/skinpn_refl" -- livrée Photon (matériau « skin »)
    ENT.LPBodygroups = { [3] = 1 }
    ENT.LPSubMaterials = { [15] = "paolo/shared/plate_77_paolo" }
end

