-- oink.industries
-- lua source: addons/ark_mannequins/lua/autorun/ark_mannequins_load.lua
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

-- Mannequins d'entrainement : un fixe et un coureur, frappables par tout ce
-- qui sait frapper une entite (voir ark_mannequins/sv_mannequins.lua).
--   mannequin_demo [metres]   pose la paire devant soi (piste de 10 a 100 m, 100 par defaut)
--   mannequin_demo_stop       retire sa paire
-- Les entites vivent dans lua/entities/ark_mannequin_fixe et ark_mannequin_coureur.

ARK_MANNEQUINS = ARK_MANNEQUINS or {}

AddCSLuaFile("ark_mannequins/sh_mannequins.lua")
include("ark_mannequins/sh_mannequins.lua")

if SERVER then
    include("ark_mannequins/sv_mannequins.lua")
end

