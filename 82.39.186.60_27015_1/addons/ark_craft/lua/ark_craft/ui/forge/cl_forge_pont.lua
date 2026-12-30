-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/ui/forge/cl_forge_pont.lua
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

-- ============================================================================
--  FORGE — LE PONT
--
--  Tout vient de `cl_pont_slots.lua` : la forge et l'alchimie sont le même
--  poste, à un équipement et un bonus près. Ce fichier ne fait que dire quels
--  noms l'écran de la forge donne à ses deux réglages.
--
--  `champs` : les variables que le rendu lit (`L.temperature`, `L.work`).
--  `listes` : les tables d'options qu'il parcourt (`D.TEMPERATURES`, `D.WORKS`).
--  Les deux suivent l'ordre déclaré du poste — température puis travail.
-- ============================================================================

if not CLIENT then return end

ArkForge = ArkForge or {}

ARK_CRAFT.MonterPontSlots("forge", ArkForge, {
    champs = { "temperature", "work" },
    listes = { "TEMPERATURES", "WORKS" },
})

