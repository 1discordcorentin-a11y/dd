-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_pompier_duster_vlr.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Duster - VLR - BSPP (Glide)
    Reprend la classe Photon « duster_-_vlr_-_bsp_238419557 » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_dannio_duster18"
ENT.PrintName = "Duster - VLR - BSPP"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_POMPIER"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/schmal/whelen_legacy/legacy_lightbar.mdl", pos = Vector( 0, -20, 83 ), ang = Angle( 2, 90, 0 ), scale = 0.87, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Legacy Blue
    { model = "models/w4nou/panel_control.mdl", pos = Vector( 0, 33.8, 52.5 ), ang = Angle( 0, -15, -10 ), scale = 0.8, skin = 0, bodygroups = {  }, submaterials = {  } }, -- W4nou - Control Panel
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 9.5, 102.32, 40 ), ang = Angle( 0, -5, 10 ), scale = 0.8, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( -9.5, 102.32, 40 ), ang = Angle( 0, 5, 10 ), scale = 0.8, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/tdmcars/emergency/equipment/fedsig_viper_dual.mdl", pos = Vector( 0, 42, 56.5 ), ang = Angle( 0, 90, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Federal Signal Viper Dual
    { model = "models/w4nou/gps_balise.mdl", pos = Vector( 0, -52, 81.2 ), ang = Angle( -2, 90, 0 ), scale = 1.1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
    { model = "models/w4nou/prise_vsav_5_marechal_2.mdl", pos = Vector( -38, 50, 48 ), ang = Angle( -25, 180, 0 ), scale = 0.75, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/police_nationale/siren_pompier.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/raytor/sp.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( -14.62, 4.49, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, 4.49, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, -4.49, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, -4.49, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, 7.18, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, 7.18, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, -7.18, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, -7.18, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, 9.98, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, 9.98, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, -9.98, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, -9.98, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, 12.67, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, 12.67, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, -12.67, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, -12.67, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, 15.44, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, 15.44, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, -15.44, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, -15.44, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, 18.12, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, 18.12, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, -18.12, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, -18.12, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, 20.88, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, 20.88, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, -20.88, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, -20.88, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -15.57, 23.2, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -15.57, 23.2, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -15.57, -23.2, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -15.57, -23.2, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -17.49, 25.06, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -17.49, 25.06, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -17.49, -25.06, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -17.49, -25.06, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -22.43, 25.11, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -22.43, 25.11, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -22.43, -25.11, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -22.43, -25.11, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -24.32, 23.22, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -24.32, 23.22, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -24.32, -23.22, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -24.32, -23.22, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, 20.92, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, 20.92, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, -20.92, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, -20.92, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, 18.16, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, 18.16, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, -18.16, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, -18.16, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, 15.4, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, 15.4, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, -15.4, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, -15.4, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, 12.72, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, 12.72, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, -12.72, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, -12.72, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, 9.94, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, 9.94, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, -9.94, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, -9.94, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, 7.25, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, 7.25, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, -7.25, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, -7.25, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, 4.45, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, 4.45, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, -4.45, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, -4.45, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, 1.77, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, 1.77, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, -1.77, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -25.29, -1.77, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, 1.75, 83.42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, 1.75, 83.42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, -1.75, 83.42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -14.62, -1.75, 83.42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -19.96, 26.11, 83.44 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -19.96, 26.11, 83.44 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -19.96, -26.11, 83.44 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( -19.96, -26.11, 83.44 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Legacy Blue
        { offset = Vector( 33.23, 1.48, 53.91 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 33.23, 1.48, 53.91 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 32.84, 0.02, 53.91 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 32.84, 0.02, 53.91 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 32.43, -1.5, 53.91 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 32.43, -1.5, 53.91 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 32.96, 1.55, 52.32 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 32.96, 1.55, 52.32 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 32.57, 0.09, 52.32 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 32.57, 0.09, 52.32 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 32.16, -1.42, 52.32 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 32.16, -1.42, 52.32 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- W4nou - Control Panel
        { offset = Vector( 102.61, -10.7, 40.07 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 102.61, -10.7, 40.07 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 102.81, -8.37, 40.07 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 102.81, -8.37, 40.07 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 102.81, 8.37, 40.07 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 102.81, 8.37, 40.07 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 102.61, 10.7, 40.07 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 102.61, 10.7, 40.07 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 42.63, 2.1, 57.28 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 42.63, 2.1, 57.28 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 42.63, -2.1, 57.28 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
        { offset = Vector( 42.63, -2.1, 57.28 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Federal Signal Viper Dual
    }
end

if SERVER then
    ENT.LPSkin = 5
    ENT.LPSubMaterials = { [11] = "dannio/duster18/retro" }
end

