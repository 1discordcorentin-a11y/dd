-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_raid_pvp.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : PVP - RAID (Glide)
    Reprend la classe Photon « w4_pvp_raid » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_w4nou_pvp_raid"
ENT.PrintName = "PVP - RAID"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_RAID"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {

}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 82.4, 19, 42 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 26, lightRadius = 180, dir = Vector( 1, 0, 0 ) }, -- feu caché avant
        { offset = Vector( 82.4, 19, 42 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 26, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- feu caché avant
        { offset = Vector( 82.4, -19.1, 42 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 26, lightRadius = 180, dir = Vector( 1, 0, 0 ) }, -- feu caché avant
        { offset = Vector( 82.4, -19.1, 42 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 26, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- feu caché avant
        { offset = Vector( -103.6, 22, 38.3 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 26, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- feu caché arriere
        { offset = Vector( -103.6, 22, 38.3 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 26, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- feu caché arriere
        { offset = Vector( -103.6, -22.1, 38.3 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 26, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- feu caché arriere
        { offset = Vector( -103.6, -22.1, 38.3 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 26, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- feu caché arriere
    }
end

if SERVER then
    -- livrée par défaut du modèle
end

