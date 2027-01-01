-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_raid_volkswagen_multivan.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Volkswagen - Multivan - RAID (Glide)
    Reprend la classe Photon « vw_multivan_raid » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_metrohd_vw_multivan"
ENT.PrintName = "Volkswagen - Multivan - RAID"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_RAID"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/c3/fed_sig_fireball/fedsig_fireball.mdl", pos = Vector( 25, 20, 95.5 ), ang = Angle( -4, -70, -3 ), scale = 1, skin = 1, bodygroups = { { 1, 1 } }, submaterials = {  } }, -- FireBall Blue W4nou
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 21.56, -24.38, 94.38 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- FireBall Blue W4nou
        { offset = Vector( 21.56, -24.38, 94.38 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- FireBall Blue W4nou
        { offset = Vector( 21.56, -24.38, 94.38 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- FireBall Blue W4nou
        { offset = Vector( 21.56, -24.38, 94.38 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 0, -1, 0 ) }, -- FireBall Blue W4nou
    }
end

if SERVER then
    ENT.LPSkin = 0
    ENT.LPBodygroups = { [11] = 1, [12] = 1, [17] = 1 }
    ENT.LPColor = Color( 30, 30, 30 ) -- teinte des réglages
end

