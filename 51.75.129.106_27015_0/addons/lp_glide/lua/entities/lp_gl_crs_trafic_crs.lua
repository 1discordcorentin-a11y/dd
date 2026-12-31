-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_crs_trafic_crs.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Renault Trafic - CRS (Glide)
    Reprend le Renault Trafic CRS de PaoloLeDonuts (Workshop 2732280418) :
    livrée (matériaux de l'addon Paolo, requis), accessoires et gyrophares Photon d'origine.
    Feux Ion du pare-chocs : modèle Whelen Ion (schmal) à la place du modèle Sentry absent.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_w4nou_renault_trafic_2015"
ENT.PrintName = "Renault Trafic - CRS"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_CRS"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true
ENT.LPFlu = true -- flèche lumineuse de toit relevable (lua/lp_glide/flu)

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/w4nou/flu_police.mdl", pos = Vector( 0, -85, 92.5 ), ang = Angle( 0, 90, 0 ), scale = 1.05, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Flu Police Nationale
    { model = "models/w4nou/mercura_gyroled_classic.mdl", pos = Vector( -37.9, -90, 93.75 ), ang = Angle( 0, 180, 0 ), scale = 1, skin = 0, bodygroups = { { 0, 1 } }, submaterials = {  } }, -- W4 - Mercura Gyroled Classic
    { model = "models/w4nou/mercura_gyroled_classic.mdl", pos = Vector( 37.9, -90, 93.75 ), ang = Angle( 0, 180, 0 ), scale = 1, skin = 0, bodygroups = { { 0, 1 } }, submaterials = {  } }, -- W4 - Mercura Gyroled Classic
    { model = "models/w4nou/mercura_gyroled_classic.mdl", pos = Vector( 0, 20, 90 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 0, bodygroups = { { 1, 3 } }, submaterials = {  } }, -- W4 - Mercura Gyroled Classic
    { model = "models/schmal/whelen_ion.mdl", pos = Vector( 13.5, 114.8, 34.15 ), ang = Angle( -4, -4, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Ion Police Trafic Paolo
    { model = "models/schmal/whelen_ion.mdl", pos = Vector( -13.5, 114.8, 34.15 ), ang = Angle( 4, 4, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Ion Police Trafic Paolo
    { model = "models/w4nou/pare_buffle_crs_autoroute.mdl", pos = Vector( 0, 123, 21 ), ang = Angle( 0, 0, 0 ), scale = 0.9, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
    { model = "models/w4nou/support_gyroled.mdl", pos = Vector( 37.5, -90, 90.4 ), ang = Angle( 0, 0, 0 ), scale = Vector( 0.9, 0.9, 1 ), skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
    { model = "models/w4nou/support_gyroled.mdl", pos = Vector( -37.5, -90, 90.4 ), ang = Angle( 0, 180, 0 ), scale = Vector( 0.9, 0.9, 1 ), skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
    { model = "models/w4nou/gps_balise.mdl", pos = Vector( -26, 25, 88.75 ), ang = Angle( 0, 90, -3 ), scale = 1.5, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
    { model = "models/w4nou/deux_ton_vsav.mdl", pos = Vector( 0, -1, 93 ), ang = Angle( 0, 0, 0 ), scale = Vector( 1, 1, 1.3 ), skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( -90, 40.15, 95.45 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -90, 40.15, 95.45 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -91.5, 39.4, 95.45 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -91.5, 39.4, 95.45 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -92.25, 37.9, 95.45 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -92.25, 37.9, 95.45 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -91.5, 36.4, 95.45 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -91.5, 36.4, 95.45 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -90, 35.65, 95.45 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -90, 35.65, 95.45 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -88.5, 36.4, 95.45 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -88.5, 36.4, 95.45 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -87.75, 37.9, 95.45 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -87.75, 37.9, 95.45 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -88.5, 39.4, 95.45 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -88.5, 39.4, 95.45 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -90, -35.65, 95.45 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -90, -35.65, 95.45 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -91.5, -36.4, 95.45 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -91.5, -36.4, 95.45 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -92.25, -37.9, 95.45 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -92.25, -37.9, 95.45 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -91.5, -39.4, 95.45 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -91.5, -39.4, 95.45 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -90, -40.15, 95.45 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -90, -40.15, 95.45 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -88.5, -39.4, 95.45 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -88.5, -39.4, 95.45 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -87.75, -37.9, 95.45 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -87.75, -37.9, 95.45 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -88.5, -36.4, 95.45 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( -88.5, -36.4, 95.45 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 20, -2.25, 91.7 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 20, -2.25, 91.7 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 21.5, -1.5, 91.7 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 21.5, -1.5, 91.7 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 22.25, 0, 91.7 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 22.25, 0, 91.7 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 21.5, 1.5, 91.7 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 21.5, 1.5, 91.7 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 20, 2.25, 91.7 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 20, 2.25, 91.7 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 18.5, 1.5, 91.7 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 18.5, 1.5, 91.7 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 17.75, 0, 91.7 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 17.75, 0, 91.7 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 18.5, -1.5, 91.7 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 18.5, -1.5, 91.7 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4 - Mercura Gyroled Classic
        { offset = Vector( 115.2, -14.99, 34.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Ion Police Trafic Paolo
        { offset = Vector( 115.2, -14.99, 34.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Ion Police Trafic Paolo
        { offset = Vector( 115.4, -12.08, 34.05 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Ion Police Trafic Paolo
        { offset = Vector( 115.4, -12.08, 34.05 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Ion Police Trafic Paolo
        { offset = Vector( 115.4, 12.08, 34.05 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Ion Police Trafic Paolo
        { offset = Vector( 115.4, 12.08, 34.05 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Ion Police Trafic Paolo
        { offset = Vector( 115.2, 14.99, 34.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Ion Police Trafic Paolo
        { offset = Vector( 115.2, 14.99, 34.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Ion Police Trafic Paolo
    }
end

if SERVER then
    ENT.LPSmartSkin = "models/w4nou/renault_trafic_2015/skincrs" -- livrée Photon (matériau « skin »)
    ENT.LPBodygroups = { [3] = 1 }
    ENT.LPSubMaterials = { [15] = "paolo/shared/plate_77_paolo" }
end

