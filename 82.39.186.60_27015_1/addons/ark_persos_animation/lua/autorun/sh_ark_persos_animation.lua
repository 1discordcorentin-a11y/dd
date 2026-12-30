-- oink.industries
-- lua source: addons/ark_persos_animation/lua/autorun/sh_ark_persos_animation.lua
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

-- PERSONNAGES D'ANIMATION : LE KIT VALIDE PAR UN RMJ (12/12/2026).
--
-- A la creation d'un personnage d'animation, l'animateur choisit son kit
-- (tenues, techniques hors kekkei genkai, objets, animaux) dans un menu avec
-- apercu. Le personnage reste « en attente », injouable, jusqu'a ce qu'un RMJ
-- accepte la demande sur le hub. Apres l'acceptation, le hub ajoute ou retire
-- des elements en direct, par le pont (ark_hub_actions).
-- Depuis le 17/12/2026 : un heritage et des articles de boutique dans le kit, et
-- une demande de complement pour un personnage deja valide.
--
--   sh_kit.lua        statuts, types, limites, forme d'un element de kit
--   sv_catalogue.lua  ce qui peut entrer dans un kit, lu dans les registres
--   sv_kit.lua        tables, porte de selection, demandes de l'animateur
--   sv_articles.lua   les articles de boutique pretes : ils ne sortent pas du perso
--   sv_moteur.lua     donner et retirer un element (base, puis joueur en ligne)
--   sv_pont.lua       les actions du hub (accepter, refuser, ajouter, retirer)
--   cl_kit.lua        le menu de l'animateur

local DOSSIER = "ark_persos_animation/"

if SERVER then
    AddCSLuaFile(DOSSIER .. "sh_kit.lua")
    AddCSLuaFile(DOSSIER .. "cl_kit.lua")
end

include(DOSSIER .. "sh_kit.lua")

if SERVER then
    include(DOSSIER .. "sv_catalogue.lua")
    include(DOSSIER .. "sv_kit.lua")
    include(DOSSIER .. "sv_articles.lua")
    include(DOSSIER .. "sv_moteur.lua")
    include(DOSSIER .. "sv_pont.lua")
else
    include(DOSSIER .. "cl_kit.lua")
end

