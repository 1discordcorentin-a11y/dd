-- oink.industries
-- lua source: addons/ark_clan_aburame/lua/entities/ent_ark_aburame_mouche/shared.lua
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

-- CLAN ABURAME : le mouchard (Shindochu). Entite legere, sans collision : le serveur la deplace selon les commandes
-- de son pilote ; les clients la dessinent en vraie mouche 3D qui bourdonne.
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Kikaichu espion"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

