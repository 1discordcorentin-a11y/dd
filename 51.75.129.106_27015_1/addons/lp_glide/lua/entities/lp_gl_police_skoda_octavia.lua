-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_police_skoda_octavia.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : Police - Skoda Octavia 2017 (Glide)
    Modèle converti par nos soins (lp_gl_m_lp_skoda_octavia_2017_pn) : rampe de toit et feux de calandre font partie
    du modèle ; les éclats bleus sont placés sur leurs positions réelles. Sirène deux-tons police (famille Police).
    ÉCRIT À LA MAIN (18/11/2026) : ne fait pas partie des fichiers générés par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_lp_skoda_octavia_2017_pn"
ENT.PrintName = "Police - Skoda Octavia"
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
    -- Rampe : côté gauche (0 et 0,2 s) puis côté droit (0,4 et 0,6 s) ; petits feux arrière de la rampe et calandre en alternance
    ENT.SirenLights = {
        { offset = Vector( -15.7, 20.7, 79 ), time = 0, duration = 0.12, color = BLEU, size = 46, lightRadius = 240 },
        { offset = Vector( -15.7, 20.7, 79 ), time = 0.2, duration = 0.12, color = BLEU, size = 46, lightRadius = 0 },
        { offset = Vector( -15.7, -20.8, 79 ), time = 0.4, duration = 0.12, color = BLEU, size = 46, lightRadius = 240 },
        { offset = Vector( -15.7, -20.8, 79 ), time = 0.6, duration = 0.12, color = BLEU, size = 46, lightRadius = 0 },
        { offset = Vector( -19, 13.2, 78 ), time = 0, duration = 0.12, color = BLEU, size = 22, lightRadius = 0, dir = Vector( -1, 0, 0 ) },
        { offset = Vector( -19, 6.6, 78 ), time = 0.2, duration = 0.12, color = BLEU, size = 22, lightRadius = 0, dir = Vector( -1, 0, 0 ) },
        { offset = Vector( -19, -7.7, 78 ), time = 0.4, duration = 0.12, color = BLEU, size = 22, lightRadius = 0, dir = Vector( -1, 0, 0 ) },
        { offset = Vector( -19, -13.9, 78 ), time = 0.6, duration = 0.12, color = BLEU, size = 22, lightRadius = 0, dir = Vector( -1, 0, 0 ) },
        -- feux de pénétration (calandre et bas de pare-chocs)
        { offset = Vector( 99.5, 25.7, 36.5 ), time = 0.4, duration = 0.12, color = BLEU, size = 26, lightRadius = 180, dir = Vector( 1, 0, 0 ) },
        { offset = Vector( 99.5, 25.7, 36.5 ), time = 0.6, duration = 0.12, color = BLEU, size = 26, lightRadius = 0, dir = Vector( 1, 0, 0 ) },
        { offset = Vector( 99.5, -25.7, 36.5 ), time = 0, duration = 0.12, color = BLEU, size = 26, lightRadius = 0, dir = Vector( 1, 0, 0 ) },
        { offset = Vector( 99.5, -25.7, 36.5 ), time = 0.2, duration = 0.12, color = BLEU, size = 26, lightRadius = 0, dir = Vector( 1, 0, 0 ) },
        { offset = Vector( 104, 35.1, 21.2 ), time = 0, duration = 0.12, color = BLEU, size = 20, lightRadius = 0, dir = Vector( 1, 0, 0 ) },
        { offset = Vector( 104, -35.1, 21.2 ), time = 0.4, duration = 0.12, color = BLEU, size = 20, lightRadius = 0, dir = Vector( 1, 0, 0 ) },
    }
end

