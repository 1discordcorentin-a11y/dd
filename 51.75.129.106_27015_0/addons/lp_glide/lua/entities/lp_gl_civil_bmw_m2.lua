-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_civil_bmw_m2.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : BMW M2 Coupé (Glide)
    BMW M2 Coupé 2018 (RitzCars / Mr. Ritzu : addon du modèle + son pack de textures partagées « models/ritzucars/shared »).
    Véhicule civil (concession). Conduite : modèle lp_gl_m_ritzucars_2018_bmw_m2 + sv_conduite (même classe).
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_ritzucars_2018_bmw_m2"
ENT.PrintName = "BMW M2 Coupé"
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

