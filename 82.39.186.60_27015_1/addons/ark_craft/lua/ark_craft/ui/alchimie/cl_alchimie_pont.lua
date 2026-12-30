-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/ui/alchimie/cl_alchimie_pont.lua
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
--  ALCHIMIE — LE PONT
--
--  Voir `cl_pont_slots.lua`. L'alchimie est la forge sans l'équipement ni le
--  bonus : trois emplacements d'ingrédients dont l'ORDRE EST LIBRE, une base,
--  un catalyseur, et deux réglages.
-- ============================================================================

if not CLIENT then return end

ArkAlchimie = ArkAlchimie or {}

ARK_CRAFT.MonterPontSlots("alchimie", ArkAlchimie, {
    champs = { "heat", "duration" },
    listes = { "HEATS", "DURATIONS" },
})

