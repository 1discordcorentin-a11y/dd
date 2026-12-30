-- oink.industries
-- lua source: addons/ark_craft/lua/entities/ark_craft_atelier/shared.lua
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

-- Le poste « Établi ». Tout le comportement vient de `ark_craft_poste` :
-- ici on ne dit que ce qui le distingue des deux autres.
ENT.Type      = "anim"
ENT.Base      = "ark_craft_poste"
ENT.PrintName = "Établi d'artisanat"
ENT.Author    = "Arkaïa"
ENT.Spawnable = true
ENT.Category  = "Arkaïa - Artisanat"

ENT.RenderGroup = RENDERGROUP_OPAQUE

ENT.ArkPoste  = "atelier"
ENT.ArkModele = "models/slayn/arkaia/arkaia_sm_cmn_int_table_01a/arkaia_sm_cmn_int_table_01a.mdl"
ENT.ArkLabel  = "Établi"

