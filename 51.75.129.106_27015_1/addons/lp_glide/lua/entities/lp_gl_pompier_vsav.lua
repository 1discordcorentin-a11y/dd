-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_pompier_vsav.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : VSAV NEW - Pompier (Glide)
    Reprend la classe Photon « vsav2 » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_rytrak_rmaster2017_vsav"
ENT.PrintName = "VSAV NEW - Pompier"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_POMPIER"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/rytrak/rmaster2017_vsav_part1.mdl", pos = Vector( 0, 0, 0 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  }, suitSkin = true }, -- pièces du VSAV (pièce séparée, posée à l'apparition par le script d'origine autorun/rmaster2017_vsav.lua)
    { model = "models/w4nou/mercura_vega_mini.mdl", pos = Vector( 0, 4, 92.5 ), ang = Angle( 0, 180, 0 ), scale = 1, skin = 0, bodygroups = { { 1, 1 } }, submaterials = {  } }, -- W4 - Mini Mercura Vega
    { model = "models/w4nou/mercura_vega.mdl", pos = Vector( 0, -96, 92.5 ), ang = Angle( 0, 180, 0 ), scale = 1, skin = 0, bodygroups = { { 2, 1 } }, submaterials = {  } }, -- W4 - Mercura Vega
    { model = "models/supermighty/photon/whelen_linz3.mdl", pos = Vector( -9, 103, 21.6 ), ang = Angle( 0, 275, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Tir3
    { model = "models/supermighty/photon/whelen_linz3.mdl", pos = Vector( 9, 103, 21.6 ), ang = Angle( 0, 265, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Tir3
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/police_nationale/siren_pompier.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/raytor/sp.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 10.7, 8.48, 92.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- W4 - Mini Mercura Vega
        { offset = Vector( 10.7, 8.48, 92.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( 10.7, -8.48, 92.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- W4 - Mini Mercura Vega
        { offset = Vector( 10.7, -8.48, 92.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( -0.15, 8.48, 92.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( -0.15, 8.48, 92.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( -0.15, -8.48, 92.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( -0.15, -8.48, 92.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( 1.05, 12.32, 92.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( 1.05, 12.32, 92.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( 1.05, -12.32, 92.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( 1.05, -12.32, 92.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( 9.4, 12.32, 92.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( 9.4, 12.32, 92.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( 9.4, -12.32, 92.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( 9.4, -12.32, 92.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( -0.2, 0, 92.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( -0.2, 0, 92.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( 10.6, 10.68, 92.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( 10.6, 10.68, 92.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( 10.6, -10.68, 92.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( 10.6, -10.68, 92.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( -0.05, 10.68, 92.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( -0.05, 10.68, 92.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( -0.05, -10.68, 92.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( -0.05, -10.68, 92.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mini Mercura Vega
        { offset = Vector( -89.15, 10.44, 92.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -89.15, 10.44, 92.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -89.15, -10.44, 92.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -89.15, -10.44, 92.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -89.15, 18.54, 92.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -89.15, 18.54, 92.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -89.15, -18.54, 92.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -89.15, -18.54, 92.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -89.3, 24.75, 92.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -89.3, 24.75, 92.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -89.3, -24.75, 92.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -89.3, -24.75, 92.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -100.15, 9.5, 92.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -100.15, 9.5, 92.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -100.15, -9.5, 92.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -100.15, -9.5, 92.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -100.15, 19, 92.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -100.15, 19, 92.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -100.15, -19, 92.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -100.15, -19, 92.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -100.15, 24.75, 92.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -100.15, 24.75, 92.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -100.15, -24.75, 92.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -100.15, -24.75, 92.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -98.95, 28.6, 92.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -98.95, 28.6, 92.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -98.95, -28.6, 92.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -98.95, -28.6, 92.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -90.6, 28.6, 92.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -90.6, 28.6, 92.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -90.6, -28.6, 92.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -90.6, -28.6, 92.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -100.2, 0, 92.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -100.2, 0, 92.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -89.4, 26.95, 92.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -89.4, 26.95, 92.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -89.4, -26.95, 92.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -89.4, -26.95, 92.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -100.05, 26.95, 92.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -100.05, 26.95, 92.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -100.05, -26.95, 92.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( -100.05, -26.95, 92.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- W4 - Mercura Vega
        { offset = Vector( 103.8, 9.07, 21.6 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 103.8, 9.07, 21.6 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 103.8, -9.07, 21.6 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 103.8, -9.07, 21.6 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
    }
end

if SERVER then
    ENT.LPSkin = 0
end

