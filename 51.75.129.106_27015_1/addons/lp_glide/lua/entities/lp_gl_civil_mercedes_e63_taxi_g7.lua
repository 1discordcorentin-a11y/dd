-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_civil_mercedes_e63_taxi_g7.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Mercedes e63 Taxi G7 (Glide)
    Reprend la classe Photon « Mercedes e63 Taxi G7 » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_tdmcars_mer_e63"
ENT.PrintName = "Mercedes e63 Taxi G7"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_CIVIL"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = false
ENT.LPSansSirene = true -- service : gyrophares seulement, pas de son

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/taxi_prop/taxi_prop.mdl", pos = Vector( 0, 0, 70 ), ang = Angle( 0, 0, 0 ), scale = 0.4, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/raytor/pn_jour.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/raytor/pn_nuit.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {

    }
end

if SERVER then
    ENT.LPSkin = 5
end

