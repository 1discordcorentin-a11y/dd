-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_police_peugeot_508.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Police - Peugeot 508 (Glide)
    Reprend la classe Photon « BAC N - Peugeot 508 » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_peugeot_508_2011"
ENT.PrintName = "Police - Peugeot 508"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_POLICE"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/tdmcars/emergency/equipment/int_5led.mdl", pos = Vector( 0, 45, 44.5 ), ang = Angle( 0, -90, 0 ), scale = 1.3, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Small Front Interior Trio
    { model = "models/codeandmodeling_mickael_peterson2/mini_gyro.mdl", pos = Vector( 0, 0, 69 ), ang = Angle( 5, 90, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
    { model = "models/codeandmodeling_mickael_peterson/pare_soleil_police.mdl", pos = Vector( 18, 13, 55 ), ang = Angle( 10, 92, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 0, -5, 71.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Dome Light Blue
        { offset = Vector( 0, -5, 71.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Dome Light Blue
        { offset = Vector( 0, -5, 71.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Dome Light Blue
        { offset = Vector( 0, -5, 71.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Dome Light Blue
        { offset = Vector( 0, 5, 71.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Dome Light Blue
        { offset = Vector( 0, 5, 71.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Dome Light Blue
        { offset = Vector( 0, 5, 71.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Dome Light Blue
        { offset = Vector( 0, 5, 71.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Dome Light Blue
        { offset = Vector( 46.82, 0, 45.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Small Front Interior Trio
        { offset = Vector( 46.82, 0, 45.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Small Front Interior Trio
        { offset = Vector( 46.82, -4.84, 45.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Small Front Interior Trio
        { offset = Vector( 46.82, -4.84, 45.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Small Front Interior Trio
        { offset = Vector( 46.82, 4.84, 45.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Small Front Interior Trio
        { offset = Vector( 46.82, 4.84, 45.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Small Front Interior Trio
        { offset = Vector( 46.82, -9.67, 45.25 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Small Front Interior Trio
        { offset = Vector( 46.82, -9.67, 45.25 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Small Front Interior Trio
        { offset = Vector( 46.82, 9.67, 45.25 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Small Front Interior Trio
        { offset = Vector( 46.82, 9.67, 45.25 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Small Front Interior Trio
    }
end

if SERVER then
    ENT.LPSkin = 6
end

