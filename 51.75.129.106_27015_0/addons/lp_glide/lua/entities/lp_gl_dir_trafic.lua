-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_dir_trafic.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Renault Trafic - DIR (Glide)
    Reprend la classe Photon « renault_trafic_dir » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_rytrak_renault_trafic"
ENT.PrintName = "Renault Trafic - DIR"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_DIR"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true
ENT.LPDir = true -- triflash relevable + PMV à message libre (lua/lp_glide/dir)
ENT.LPSansSirene = true -- service : gyrophares seulement, pas de son

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/creator_2013/fedsig_ultrastar/fedsig_ultrastar.mdl", pos = Vector( -36, -90, 102.5 ), ang = Angle( 0, 90, 0 ), scale = 1, skin = 2, bodygroups = {  }, submaterials = {  } }, -- Federal Signal UltraStar Amber
    { model = "models/creator_2013/fedsig_ultrastar/fedsig_ultrastar.mdl", pos = Vector( 33.7, -90, 102.5 ), ang = Angle( 0, 90, 0 ), scale = 1, skin = 2, bodygroups = {  }, submaterials = {  } }, -- Federal Signal UltraStar Amber
    { model = "models/creator_2013/fedsig_ultrastar/fedsig_ultrastar.mdl", pos = Vector( 0, 18, 89.2 ), ang = Angle( 2, 90, 0 ), scale = 1, skin = 2, bodygroups = {  }, submaterials = {  } }, -- Federal Signal UltraStar Amber
    { model = "models/supermighty/photon/whelen_linz3.mdl", pos = Vector( -14, 119, 32 ), ang = Angle( 0, -84, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Tir3
    { model = "models/supermighty/photon/whelen_linz3.mdl", pos = Vector( 14, 119, 32 ), ang = Angle( 0, -99, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Tir3
    { model = "models/w4nou/pmv_fr/pmv_fr.mdl", pos = Vector( -7, -95, 87.6 ), ang = Angle( 0, -90, 0 ), scale = 1.94, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/raytor/pn_jour.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/raytor/pn_nuit.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( -90, 37.5, 105 ), time = 0, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 220 }, -- Federal Signal UltraStar Amber
        { offset = Vector( -90, 37.5, 105 ), time = 0.2, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( -91.5, 36, 105 ), time = 0, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( -91.5, 36, 105 ), time = 0.2, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( -90, 34.5, 105 ), time = 0, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( -90, 34.5, 105 ), time = 0.2, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( -88.5, 36, 105 ), time = 0, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( -88.5, 36, 105 ), time = 0.2, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( -90, -32.2, 105 ), time = 0.4, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 220 }, -- Federal Signal UltraStar Amber
        { offset = Vector( -90, -32.2, 105 ), time = 0.6, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( -91.5, -33.7, 105 ), time = 0.4, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( -91.5, -33.7, 105 ), time = 0.6, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( -90, -35.2, 105 ), time = 0.4, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( -90, -35.2, 105 ), time = 0.6, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( -88.5, -33.7, 105 ), time = 0.4, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( -88.5, -33.7, 105 ), time = 0.6, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( 18.09, 1.5, 91.7 ), time = 0, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( 18.09, 1.5, 91.7 ), time = 0.2, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( 16.59, 0, 91.75 ), time = 0, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( 16.59, 0, 91.75 ), time = 0.2, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( 18.09, -1.5, 91.7 ), time = 0.4, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( 18.09, -1.5, 91.7 ), time = 0.6, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( 19.59, 0, 91.65 ), time = 0, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( 19.59, 0, 91.65 ), time = 0.2, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar Amber
        { offset = Vector( 119.8, 14.08, 32 ), time = 0, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 119.8, 14.08, 32 ), time = 0.2, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 119.79, -14.13, 32 ), time = 0.4, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 119.79, -14.13, 32 ), time = 0.6, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
    }
end

if SERVER then
    ENT.LPSkin = 3
end

