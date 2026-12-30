-- oink.industries
-- lua source: addons/ark_avent/lua/autorun/sh_ark_avent.lua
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

--  CALENDRIER DE L'AVENT EN JEU (décembre 2026, demande de Slayn du 01/12).
--
--  Un seul calendrier pour tous : 24 portes en feutre + un bonus le 25. Une porte
--  par jour de Paris, après 30 min de jeu ; chaque porte donne UN cadeau parmi
--  trois, tiré par le serveur. Les VIP n'attendent pas et choisissent leur cadeau.
--  Un petit HUD de Noël montre le compte à rebours de la porte du jour.
--
--  Chargement : ce fichier, puis la config partagée, puis serveur ou client.
--  Le contenu des cases (sv_contenu.lua) ne part JAMAIS au client : seules les
--  cases déjà ouvertes ou ouvrables aujourd'hui sont envoyées.

ARK_AVENT = ARK_AVENT or {}

if SERVER then
    AddCSLuaFile("ark_avent/sh_config.lua")
    AddCSLuaFile("ark_avent/cl_avent.lua")
    AddCSLuaFile("ark_avent/cl_ecran.lua")
    AddCSLuaFile("ark_avent/cl_portes.lua")
    AddCSLuaFile("ark_avent/cl_tirage.lua")
    AddCSLuaFile("ark_avent/cl_hud.lua")
    include("ark_avent/sh_config.lua")
    include("ark_avent/sv_contenu.lua")
    include("ark_avent/sv_avent.lua")
    include("ark_avent/sv_pont.lua")
else
    include("ark_avent/sh_config.lua")
    include("ark_avent/cl_avent.lua")
    include("ark_avent/cl_ecran.lua")
    include("ark_avent/cl_portes.lua")
    include("ark_avent/cl_tirage.lua")
    include("ark_avent/cl_hud.lua")
end

