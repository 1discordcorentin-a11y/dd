-- oink.industries
-- lua source: addons/ark_festival/lua/autorun/sh_ark_festival.lua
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

-- LE FESTIVAL D'HIVER : les stands de l'Oasis (20/12/2026).
--
-- Cinq stands tenus par un gérant que le MJ nomme pour la soirée : parcours,
-- labyrinthe, bar d'hiver, studio photo, tir aux boules. Tout est ÉTEINT par défaut
-- (ark_festival_actif 0) : ni entité, ni minuterie, ni crochet de rendu.
-- Le parcours et le labyrinthe sont retirés sur la map sans la salle du labyrinthe (F.RETIRES, sh_festival.lua).
--
-- Les coordonnées viennent de la map (sv_points.lua) ; le code ne dépend d'aucun
-- nom d'entité posé dans Hammer.

ARK_FESTIVAL = ARK_FESTIVAL or {}

local D = "ark_festival/"
local PARTAGES = { "sh_festival" }
local CLIENT_F = { "cl_festival", "cl_dessin", "cl_panneaux", "cl_courses", "cl_bar", "cl_photo", "cl_tir", "cl_sapins", "cl_fete" }
-- L'ordre compte : chaque fichier se sert de ceux d'avant.
local SERVEUR  = { "sv_points", "sv_secours", "sv_festival", "sv_caisse", "sv_entree", "sv_courses", "sv_bar", "sv_photo", "sv_tir", "sv_fete", "sv_reseau" }

for _, f in ipairs(PARTAGES) do
    AddCSLuaFile(D .. f .. ".lua")
    include(D .. f .. ".lua")
end

if SERVER then
    for _, f in ipairs(CLIENT_F) do AddCSLuaFile(D .. f .. ".lua") end
    for _, f in ipairs(SERVEUR) do include(D .. f .. ".lua") end
else
    for _, f in ipairs(CLIENT_F) do include(D .. f .. ".lua") end
end

