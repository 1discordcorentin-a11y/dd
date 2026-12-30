-- oink.industries
-- lua source: addons/ark_flag_capture/lua/entities/ark_cloche_guerre_konoha/shared.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- La carte des territoires de Konoha, posée dans le village (un parchemin) :
-- E dessus ouvre la carte, et c'est le SEUL moyen de l'ouvrir. On y voit les
-- drapeaux, on y coordonne le village, on y lance ou conteste une opération.
-- Seuls les ninjas de Konoha s'en servent. Posée par le staff depuis le menu
-- des entités (catégorie Drapeaux), puis PermaProps. (La classe garde son nom
-- d'origine, « cloche_guerre ».)

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Carte des territoires — Konoha"
ENT.Author = "Arkaïa"
ENT.Category = "Arkaïa - Drapeaux"
ENT.Spawnable = true
ENT.AdminOnly = true

ENT.ClocheVillage = "Konoha"

