-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/sh_craft_paliers.lua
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
--  LES PALIERS DE L'ALCHIMIE
--
--  L'Atelier et la Forge portent leur `palier` dans la recette. L'Alchimie,
--  non : ses vingt-quatre recettes n'en déclarent aucun. Cette table le dit à
--  leur place, SANS TOUCHER AU LIVRE.
--
--  POURQUOI ICI ET PAS DANS LA RECETTE. `sh_craft_recipes.lua` est le livre
--  des combinaisons : chaque ligne qu'on y touche est une ligne à revérifier
--  contre ce que les joueurs ont déjà trouvé. Le palier n'est pas une
--  combinaison, c'est une étiquette de progression — elle vit à côté, et le
--  jour où on veut la replier dans le livre, c'est une passe mécanique.
--
--  CE FICHIER EST PARTAGÉ depuis le 16 septembre 2026 : le menu affiche le
--  tier et le niveau requis de chaque recette, y compris celles que le joueur
--  ne peut pas encore fabriquer.
--
--  LA CHAINE DE DEPENDANCES EST VERIFIEE PAR UN BANC. Aucune recette ne doit
--  dépendre d'un composant fabriqué à un palier supérieur — sinon elle
--  s'ouvre avant ses ingrédients, et reste infabricable. `banc_paliers.lua`
--  parcourt les 155 recettes et refuse.
-- ============================================================================

ARK_CRAFT = ARK_CRAFT or {}

--- Le palier de chaque préparation d'alchimie, par identifiant de recette.
---
--- Répartition arrêtée par Slayn, vérifiée contre la chaîne de dépendances :
---   Encre de chakra T1 → Cristal focalisé T2 → Katana T2
---   Encre nocturne T3 → Katana T3
---   Cœur nocturne T4 → Katana T4
ARK_CRAFT.PALIERS_ALCHIMIE = {

    -- ── T1 : les bases et les premières préparations ────────────────────────
    --
    --  Tout ce dont le reste du livre a besoin. Elles doivent être ouvertes
    --  dès le premier niveau, sinon les paliers au-dessus s'ouvrent sur des
    --  recettes qu'on ne peut pas alimenter.
    resine_vegetale          = 1,
    poudre_de_corne          = 1,
    extrait_medicinal        = 1,
    spores_lumineuses        = 1,
    toxine_concentree        = 1,
    essence_de_celerite      = 1,
    encre_de_chakra          = 1,
    potion_soin_mineure      = 1,
    potion_chakra_mineure    = 1,
    fiole_empoisonnee        = 1,
    huile_de_forge           = 1,

    -- ── T2 : les utilitaires confirmés ──────────────────────────────────────
    --
    --  Le cristal focalisé est ici parce que le Katana T2 le réclame : le
    --  monter plus haut fermerait la forge à un forgeron de niveau 5.
    cristal_focalise         = 2,
    baume_purificateur       = 2,
    antidote                 = 2,
    tonique_de_celerite      = 2,

    -- ── T3 : les préparations avancées ──────────────────────────────────────
    encre_nocturne           = 3,
    catalyseur_vital         = 3,
    potion_soin_superieure   = 3,
    potion_chakra_superieure = 3,
    potion_de_vision_nocturne = 3,
    elixir_de_fortification  = 3,

    -- ── T4 : les rares ──────────────────────────────────────────────────────
    coeur_nocturne           = 4,
    potion_purificatrice     = 4,
    poison_nocturne          = 4,
}

