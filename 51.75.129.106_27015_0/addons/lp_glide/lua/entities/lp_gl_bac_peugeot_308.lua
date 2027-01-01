-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_bac_peugeot_308.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Peugeort 308 2 - BAC (Glide)
    Reprend la classe Photon « peugeot_308_bac » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_azok30_peugeot_308_2"
ENT.PrintName = "Peugeort 308 2 - BAC"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_BAC"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true
ENT.LPPropsSiActif = true -- banalisé : gyros/accessoires visibles seulement gyrophares allumés

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/c3/fed_sig_fireball/fedsig_fireball.mdl", pos = Vector( 18, 0, 60 ), ang = Angle( -10, 270, -5 ), scale = 1, skin = 1, bodygroups = { { 1, 1 } }, submaterials = {  } }, -- FireBall Blue W4nou
    { model = "models/c3/fed_sig_fireball/fedsig_fireball.mdl", pos = Vector( 0, 33, 40 ), ang = Angle( 5, 270, 0 ), scale = 1, skin = 1, bodygroups = { { 1, 1 } }, submaterials = {  } }, -- FireBall Blue W4nou
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 1.55, -17.91, 58.72 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- FireBall Blue W4nou
        { offset = Vector( 1.55, -17.91, 58.72 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- FireBall Blue W4nou
        { offset = Vector( 1.55, -17.91, 58.72 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- FireBall Blue W4nou
        { offset = Vector( 1.55, -17.91, 58.72 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- FireBall Blue W4nou
        { offset = Vector( 34.83, 0, 39.16 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- FireBall Blue W4nou
        { offset = Vector( 34.83, 0, 39.16 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- FireBall Blue W4nou
        { offset = Vector( 34.83, 0, 39.16 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- FireBall Blue W4nou
        { offset = Vector( 34.83, 0, 39.16 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- FireBall Blue W4nou
    }
end

if SERVER then
    ENT.LPSkin = 0
end

