-- oink.industries
-- lua source: addons/ark_planning/lua/autorun/sh_ark_planning.lua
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

-- Le planning du village : chargement.
--   sh_planning.lua          reglages, categories, semaine a l'heure de Paris, controles
--   sv_planning.lua          base, droits, envoi a l'arrivee, `!planning`
--   cl_planning_grille.lua   la grille de la semaine (dessin commun)
--   cl_planning.lua          l'ecran de l'arrivee (apres le journal) et `!planning`
--   cl_planning_editeur.lua  le remplissage, au bureau du Kage et a l'academie

local DOSSIER = "ark_planning/"

if SERVER then
    AddCSLuaFile(DOSSIER .. "sh_planning.lua")
    AddCSLuaFile(DOSSIER .. "cl_planning_grille.lua")
    AddCSLuaFile(DOSSIER .. "cl_planning.lua")
    AddCSLuaFile(DOSSIER .. "cl_planning_editeur.lua")
end

include(DOSSIER .. "sh_planning.lua")

if SERVER then
    include(DOSSIER .. "sv_planning.lua")
else
    include(DOSSIER .. "cl_planning_grille.lua")
    include(DOSSIER .. "cl_planning.lua")
    include(DOSSIER .. "cl_planning_editeur.lua")
end

