-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_bakuton_araignee/shared.lua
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

-- 09/12 (FPS) : coupe-circuit des explosions lointaines de l'araignee (cl_init.lua) ; 0 = tout est cree comme avant.
CreateConVar("ark_kg_fx_loin", "1", { FCVAR_REPLICATED }, "Kekkei Genkai : effets courts poses au monde, a plus de 3 000 u et derriere la vue, non crees (0 = comme avant)", 0, 1)

ENT.Type      = "anim"
ENT.Base      = "base_anim"
ENT.PrintName = "Bakuton Araignée"
ENT.Author    = "Arkaïa"
ENT.Spawnable = false

