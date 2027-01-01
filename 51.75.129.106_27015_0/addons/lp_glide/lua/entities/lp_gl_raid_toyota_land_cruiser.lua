-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_raid_toyota_land_cruiser.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Toyota - Land Cruiser - RAID (Glide)
    Reprend la classe Photon « toyota_land_cruiser_raid » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_toyota_landcruiser_200_2013_black"
ENT.PrintName = "Toyota - Land Cruiser - RAID"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_RAID"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/c3/fed_sig_fireball/fedsig_fireball.mdl", pos = Vector( 20, 20, 91 ), ang = Angle( -13, -70, 0 ), scale = 1, skin = 1, bodygroups = { { 1, 1 } }, submaterials = {  } }, -- FireBall Blue W4nou
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 21.39, -19.49, 89.63 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- FireBall Blue W4nou
        { offset = Vector( 21.39, -19.49, 89.63 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- FireBall Blue W4nou
        { offset = Vector( 21.39, -19.49, 89.63 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- FireBall Blue W4nou
        { offset = Vector( 21.39, -19.49, 89.63 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- FireBall Blue W4nou
    }
end

if SERVER then
    ENT.LPSkin = 0
    ENT.LPBodygroups = { [3] = 1, [4] = 2, [7] = 1, [9] = 1, [11] = 2, [13] = 1, [14] = 1, [15] = 1, [16] = 1, [17] = 1, [18] = 1 }
    ENT.LPColor = Color( 30, 30, 30 ) -- teinte des réglages
end

