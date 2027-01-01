-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_depannage_sprinter_plateau.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Dépanneuse Mercedes Sprinter (Glide)
    Reprend la classe Photon « DEPANNEUSE - Mercedes Sprinter » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_lonewolfie_merc_sprinter_openchassis"
ENT.PrintName = "Dépanneuse Mercedes Sprinter"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_DEPANNAGE"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true
ENT.LPSansSirene = true -- service : gyrophares seulement, pas de son

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/tdmcars/emergency/equipment/whelen_700s.mdl", pos = Vector( -55.02, -134.11, 31.53 ), ang = Angle( 0, -90, 90 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen 700
    { model = "models/tdmcars/emergency/equipment/whelen_700s.mdl", pos = Vector( -55.02, -83.41, 31.53 ), ang = Angle( 0, -90, 90 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen 700
    { model = "models/tdmcars/emergency/equipment/whelen_700s.mdl", pos = Vector( -55.02, -33.41, 31.53 ), ang = Angle( 0, -90, 90 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen 700
    { model = "models/tdmcars/emergency/equipment/whelen_700s.mdl", pos = Vector( 55.02, -134.11, 31.53 ), ang = Angle( 0, 90, 90 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen 700
    { model = "models/tdmcars/emergency/equipment/whelen_700s.mdl", pos = Vector( 55.02, -83.41, 31.53 ), ang = Angle( 0, 90, 90 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen 700
    { model = "models/tdmcars/emergency/equipment/whelen_700s.mdl", pos = Vector( 55.02, -33.41, 31.53 ), ang = Angle( 0, 90, 90 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen 700
    { model = "models/tdmcars/emergency/equipment/whelen_700s.mdl", pos = Vector( -11.63, 176.49, 35.62 ), ang = Angle( 0, 0, -81.09 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen 700
    { model = "models/tdmcars/emergency/equipment/whelen_700s.mdl", pos = Vector( 11.63, 176.49, 35.62 ), ang = Angle( 0, 0, -81.09 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen 700
    { model = "models/azok30_rampe_depannage/azok30_rampe_depannage.mdl", pos = Vector( 0, 70, 115 ), ang = Angle( 0, 0, 0 ), scale = 0.3, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
    { model = "models/azok30_plateau_depanneuse/azok30_plateau_depanneuse.mdl", pos = Vector( 0, -80, 34.5 ), ang = Angle( 0, -90, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/raytor/pn_jour.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/raytor/pn_nuit.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 70.06, 16.08, 116.46 ), time = 0, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 220 }, -- Dome Light Amber
        { offset = Vector( 70.06, 16.08, 116.46 ), time = 0.2, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Dome Light Amber
        { offset = Vector( 70.06, 16.08, 116.46 ), time = 0, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Dome Light Amber
        { offset = Vector( 70.06, 16.08, 116.46 ), time = 0.2, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Dome Light Amber
        { offset = Vector( 70.06, -16.08, 116.46 ), time = 0.4, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 220 }, -- Dome Light Amber
        { offset = Vector( 70.06, -16.08, 116.46 ), time = 0.6, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Dome Light Amber
        { offset = Vector( 70.06, -16.08, 116.46 ), time = 0.4, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Dome Light Amber
        { offset = Vector( 70.06, -16.08, 116.46 ), time = 0.6, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Dome Light Amber
        { offset = Vector( 70.06, 26.9, 116.46 ), time = 0, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Dome Light Amber
        { offset = Vector( 70.06, 26.9, 116.46 ), time = 0.2, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Dome Light Amber
        { offset = Vector( 70.06, 26.9, 116.46 ), time = 0, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Dome Light Amber
        { offset = Vector( 70.06, 26.9, 116.46 ), time = 0.2, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Dome Light Amber
        { offset = Vector( 70.06, -26.9, 116.46 ), time = 0.4, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Dome Light Amber
        { offset = Vector( 70.06, -26.9, 116.46 ), time = 0.6, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Dome Light Amber
        { offset = Vector( 70.06, -26.9, 116.46 ), time = 0.4, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Dome Light Amber
        { offset = Vector( 70.06, -26.9, 116.46 ), time = 0.6, duration = 0.12, color = Color( 255, 150, 20 ), size = 40, lightRadius = 0 }, -- Dome Light Amber
        { offset = Vector( -134.11, 55.5, 31.45 ), time = 0, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen 700
        { offset = Vector( -134.11, 55.5, 31.45 ), time = 0.2, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen 700
        { offset = Vector( -83.41, 55.5, 31.45 ), time = 0, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Whelen 700
        { offset = Vector( -83.41, 55.5, 31.45 ), time = 0.2, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Whelen 700
        { offset = Vector( -33.41, 55.5, 31.45 ), time = 0, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Whelen 700
        { offset = Vector( -33.41, 55.5, 31.45 ), time = 0.2, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 0, dir = Vector( 0, 1, 0 ) }, -- Whelen 700
        { offset = Vector( -134.11, -55.5, 31.45 ), time = 0.4, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen 700
        { offset = Vector( -134.11, -55.5, 31.45 ), time = 0.6, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen 700
        { offset = Vector( -83.41, -55.5, 31.45 ), time = 0.4, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Whelen 700
        { offset = Vector( -83.41, -55.5, 31.45 ), time = 0.6, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Whelen 700
        { offset = Vector( -33.41, -55.5, 31.45 ), time = 0.4, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Whelen 700
        { offset = Vector( -33.41, -55.5, 31.45 ), time = 0.6, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- Whelen 700
        { offset = Vector( 176.95, 11.63, 35.77 ), time = 0, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen 700
        { offset = Vector( 176.95, 11.63, 35.77 ), time = 0.2, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen 700
        { offset = Vector( 176.95, -11.63, 35.77 ), time = 0.4, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen 700
        { offset = Vector( 176.95, -11.63, 35.77 ), time = 0.6, duration = 0.12, color = Color( 255, 150, 20 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen 700
    }
end

if SERVER then
    ENT.LPSkin = 2
    ENT.LPBodygroups = { [0] = 1 }
end

