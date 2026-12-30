-- oink.industries
-- lua source: addons/ark_chess/lua/autorun/ark_chess_load.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Chargeur manifeste du système d'échecs (ordre explicite, pas de file.Find).
-- Les fichiers sv_chess_* ne sont JAMAIS envoyés aux clients : le moteur de règles reste côté serveur.

ArkChess = ArkChess or {}

local function Load()
    AddCSLuaFile("ark_chess/sh_chess_config.lua")
    AddCSLuaFile("ark_chess/sh_chess_codec.lua")
    AddCSLuaFile("ark_chess/sh_chess_diff.lua")
    AddCSLuaFile("ark_chess/sh_chess_pose.lua")
    include("ark_chess/sh_chess_config.lua")
    include("ark_chess/sh_chess_codec.lua")
    include("ark_chess/sh_chess_diff.lua")
    include("ark_chess/sh_chess_pose.lua")

    -- effets communs (sceau et fumée d'invocation) : déclarés des deux côtés
    for _, f in ipairs(ArkChess.Config.Fx.Particles) do game.AddParticles(f) end

    if SERVER then
        for _, name in pairs(ArkChess.NET) do util.AddNetworkString(name) end

        AddCSLuaFile("ark_chess/cl_chess_net.lua")
        AddCSLuaFile("ark_chess/cl_chess_board.lua")
        AddCSLuaFile("ark_chess/cl_chess_view.lua")
        AddCSLuaFile("ark_chess/cl_chess_panels.lua")
        AddCSLuaFile("ark_chess/cl_chess_gaze.lua")
        AddCSLuaFile("ark_chess/cl_chess_hands.lua")
        AddCSLuaFile("ark_chess/cl_chess_ui.lua")
        AddCSLuaFile("ark_chess/cl_chess_fx.lua")
        AddCSLuaFile("ark_chess/cl_chess_arkaia.lua")
        AddCSLuaFile("ark_chess/cl_chess_elo.lua")

        include("ark_chess/sv_chess_rules.lua")
        include("ark_chess/sv_chess_match.lua")
        include("ark_chess/sv_chess_log.lua")
        include("ark_chess/sv_chess_table.lua")
        include("ark_chess/sv_chess_elo.lua")
        include("ark_chess/sv_chess_summon.lua")
        include("ark_chess/sv_chess_net.lua")
        include("ark_chess/sv_chess_cleanup.lua")
        include("ark_chess/sv_chess_testcmds.lua")
        include("ark_chess/sv_chess_arkaia.lua")        -- integration au serveur (etats, combat, animations, police)
        include("ark_chess/sv_chess_mise.lua")          -- mise en ryos : fixer, bloquer, verser, reprise apres arret
    else
        include("ark_chess/cl_chess_net.lua")
        include("ark_chess/cl_chess_board.lua")
        include("ark_chess/cl_chess_view.lua")
        include("ark_chess/cl_chess_panels.lua")
        include("ark_chess/cl_chess_gaze.lua")
        include("ark_chess/cl_chess_hands.lua")
        include("ark_chess/cl_chess_ui.lua")
        include("ark_chess/cl_chess_fx.lua")
        include("ark_chess/cl_chess_arkaia.lua")        -- touche, camera, touches en pause, precache
        include("ark_chess/cl_chess_elo.lua")           -- classement Elo : rangs, fiche, cotes au-dessus des tables, annonces
    end
end

Load()

