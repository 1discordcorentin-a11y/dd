-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_civil_audi_rs6.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Audi RS6 Avant (Glide)
    Audi RS6 Avant 2020 (JustMark, Workshop 2187445668 + DKAddons Base : Textures and API).
    Véhicule civil (concession). Conduite : modèle lp_gl_m_rs6_rs6 + sv_conduite (lp_gl_m_rs6_rs6).
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_rs6_rs6"
ENT.PrintName = "Audi RS6 Avant"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_CIVIL"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = false
ENT.LPSansSirene = true -- service : gyrophares seulement, pas de son

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {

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
    -- livrée par défaut du modèle
end

