-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_police_peugeot_5008.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Police - Peugeot 5008 (Glide)
    Modèle converti par nos soins (lp_gl_m_lp_peugeot_5008_2024) : rampe de toit et feux de calandre
    font partie du modèle ; les éclats bleus sont placés sur leurs positions réelles.
    Sirène deux-tons police (la même que les autres véhicules de la famille Police).
    ÉCRIT À LA MAIN (11/11/2026) : ne fait pas partie des fichiers générés par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_lp_peugeot_5008_2024"
ENT.PrintName = "Police - Peugeot 5008"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_POLICE"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/french/fr_pn.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    local BLEU = Color( 30, 90, 255 )
    -- Rampe de toit : côté gauche (deux éclats à 0 et 0,2 s), puis côté droit (0,4 et 0,6 s) ; calandre en alternance
    ENT.SirenLights = {
        -- rampe, côté gauche (Y positif)
        { offset = Vector( -14.9, 24.4, 81.9 ), time = 0, duration = 0.12, color = BLEU, size = 46, lightRadius = 240 },
        { offset = Vector( -14.9, 24.4, 81.9 ), time = 0.2, duration = 0.12, color = BLEU, size = 46, lightRadius = 0 },
        { offset = Vector( -14.9, 12.7, 81.9 ), time = 0, duration = 0.12, color = BLEU, size = 34, lightRadius = 0 },
        { offset = Vector( -14.9, 12.7, 81.9 ), time = 0.2, duration = 0.12, color = BLEU, size = 34, lightRadius = 0 },
        -- rampe, côté droit
        { offset = Vector( -14.9, -24.4, 81.9 ), time = 0.4, duration = 0.12, color = BLEU, size = 46, lightRadius = 240 },
        { offset = Vector( -14.9, -24.4, 81.9 ), time = 0.6, duration = 0.12, color = BLEU, size = 46, lightRadius = 0 },
        { offset = Vector( -14.9, -12.7, 81.9 ), time = 0.4, duration = 0.12, color = BLEU, size = 34, lightRadius = 0 },
        { offset = Vector( -14.9, -12.7, 81.9 ), time = 0.6, duration = 0.12, color = BLEU, size = 34, lightRadius = 0 },
        -- feux de pénétration dans la calandre
        { offset = Vector( 105.9, 10.9, 40.7 ), time = 0.4, duration = 0.12, color = BLEU, size = 26, lightRadius = 180, dir = Vector( 1, 0, 0 ) },
        { offset = Vector( 105.9, 10.9, 40.7 ), time = 0.6, duration = 0.12, color = BLEU, size = 26, lightRadius = 0, dir = Vector( 1, 0, 0 ) },
        { offset = Vector( 105.9, -10.9, 40.7 ), time = 0, duration = 0.12, color = BLEU, size = 26, lightRadius = 0, dir = Vector( 1, 0, 0 ) },
        { offset = Vector( 105.9, -10.9, 40.7 ), time = 0.2, duration = 0.12, color = BLEU, size = 26, lightRadius = 0, dir = Vector( 1, 0, 0 ) },
    }
end

