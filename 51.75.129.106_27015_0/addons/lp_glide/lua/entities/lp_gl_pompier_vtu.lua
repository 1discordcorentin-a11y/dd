-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_pompier_vtu.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Renault Master VTU - Pompier (Glide)
    Reprend la classe Photon « master_vtu_pompiers » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_azok30_renault_master_2017"
ENT.PrintName = "Renault Master VTU - Pompier"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_POMPIER"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/creator_2013/fedsig_ultrastar/fedsig_ultrastar.mdl", pos = Vector( 1.5, -118, 105 ), ang = Angle( 0, 90, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Federal Signal UltraStar
    { model = "models/creator_2013/fedsig_ultrastar/fedsig_ultrastar.mdl", pos = Vector( 1.5, 1, 104 ), ang = Angle( 0, 90, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Federal Signal UltraStar
    { model = "models/supermighty/photon/whelen_linz3.mdl", pos = Vector( -9.6, 104, 27 ), ang = Angle( 0, 275, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Tir3
    { model = "models/supermighty/photon/whelen_linz3.mdl", pos = Vector( 9.6, 104, 27 ), ang = Angle( 0, 265, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Tir3
    { model = "models/mike/echelle.mdl", pos = Vector( 2, -30, 17 ), ang = Angle( 0, -90, 0 ), scale = 4, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/police_nationale/siren_pompier.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/raytor/sp.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( -118, 0, 107.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Federal Signal UltraStar
        { offset = Vector( -118, 0, 107.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( -119.5, -1.5, 107.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Federal Signal UltraStar
        { offset = Vector( -119.5, -1.5, 107.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( -118, -3, 107.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( -118, -3, 107.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( -116.5, -1.5, 107.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( -116.5, -1.5, 107.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( 1, 0, 106.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( 1, 0, 106.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( -0.5, -1.5, 106.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( -0.5, -1.5, 106.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( 1, -3, 106.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( 1, -3, 106.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( 2.5, -1.5, 106.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( 2.5, -1.5, 106.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Federal Signal UltraStar
        { offset = Vector( 104.8, 9.67, 27 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 104.8, 9.67, 27 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 104.8, -9.67, 27 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
        { offset = Vector( 104.8, -9.67, 27 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Tir3
    }
end

if SERVER then
    ENT.LPSkin = 1
end

