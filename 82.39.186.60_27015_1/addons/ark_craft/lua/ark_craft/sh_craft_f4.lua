-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/sh_craft_f4.lua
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
--  ARK_CRAFT — LES RESSOURCES DANS L'INVENTAIRE F4
--
--  UN SEUL INVENTAIRE. `ark_craft_inv` tenait un stock séparé, plafonné à 400,
--  que le joueur ne voyait pas dans son sac. Deux inventaires pour un même
--  personnage, c'est deux vérités qui divergent — et c'est ce qui a produit le
--  refus « Ton sac de ressources est plein » sur un stock qui affichait 396.
--
--  Ici : la correspondance identifiant d'artisanat -> identifiant F4, et les
--  entrées `ArkItemConfig` qui manquaient pour que ces ressources soient de
--  vrais objets du sac.
--
--  DEUX ESPACES DE NOMS, TOUJOURS. L'artisanat dit `fer`, le sac dit `ark_fer`.
--  On ne renomme rien : `ark_craft_connu.recette` et le JSON de `ark_inventory`
--  sont déjà écrits en base sous ces deux formes. On traduit, on ne migre pas
--  les identifiants.
--
--  SEPT RESSOURCES EXISTAIENT DEJA dans le sac sous un autre identifiant.
--  On les REUTILISE au lieu d'en créer des jumelles : sans ça le joueur aurait
--  deux « Pierre taillée » différentes, l'une empilable avec ses anciennes,
--  l'autre non — et deux minerais de fer qui ne se rangent pas ensemble.
--
--  `or` EST UN MOT-CLE LUA. Sa clé se crochète (`["or"]`), ici comme dans
--  `sh_craft_ids.lua`. Une table qui l'écrirait nu ne compilerait pas.
-- ============================================================================

ARK_CRAFT = ARK_CRAFT or {}

--- identifiant d'artisanat -> identifiant d'inventaire F4
ARK_CRAFT.RES_VERS_F4 = {
    ["acier_argente"] = "ark_acier_argente",
    ["acier_renforce"] = "ark_acier_renforce",
    ["ambre"] = "ark_ambre",
    ["anneau_argent"] = "ark_anneau_argent",
    ["anneau_cuivre"] = "ark_anneau_cuivre",
    ["anneau_or"] = "ark_anneau_or",
    ["anneau_titane"] = "ark_anneau_titane",
    ["antidote"] = "ark_antidote",
    ["argent"] = "ark_argent",
    ["baume_purificateur"] = "ark_baume_purificateur",
    ["bois_traite"] = "ark_ressource_bois_up",
    ["branche"] = "ark_branche",
    ["bronze_renforce"] = "ark_bronze_renforce",
    ["catalyseur_vital"] = "ark_catalyseur_vital",
    ["charbon"] = "ark_charbon",
    ["coeur_nocturne"] = "ark_coeur_nocturne",
    ["corde_renforcee"] = "ark_ressource_corde_up",
    ["corde_vegetale"] = "ark_corde_vegetale",
    ["corne"] = "ark_corne",
    ["cristal"] = "ark_cristal",
    ["cristal_focalise"] = "ark_cristal_focalise",
    ["cuivre"] = "ark_ressource_cuivre",
    ["eau_pure"] = "ark_eau_pure",
    ["ebauche_de_lame"] = "ark_ebauche_de_lame",
    ["eclat_nocturne"] = "ark_eclat_nocturne",
    ["electrum"] = "ark_electrum",
    ["elixir_de_fortification"] = "ark_elixir_de_fortification",
    ["encre_de_chakra"] = "ark_encre_de_chakra",
    ["encre_nocturne"] = "ark_encre_nocturne",
    ["essence_de_celerite"] = "ark_essence_de_celerite",
    ["etain"] = "ark_etain",
    ["extrait_medicinal"] = "ark_extrait_medicinal",
    ["fer"] = "ark_ressource_fer",
    ["fibre_tressee"] = "ark_fibre_tressee",
    ["fibre_vegetale"] = "ark_fibre_vegetale",
    ["fiole_empoisonnee"] = "ark_fiole_empoisonnee",
    ["fleur_de_celerite"] = "ark_fleur_de_celerite",
    ["fleur_nocturne"] = "ark_fleur_nocturne",
    ["herbe_medicinale"] = "ark_herbe_medicinale",
    ["huile_de_forge"] = "ark_huile_de_forge",
    ["manche_renforce"] = "ark_manche_renforce",
    ["obsidienne"] = "ark_obsidienne",
    ["or"] = "ark_ressource_or",
    ["os"] = "ark_os",
    ["piece_argent"] = "ark_piece_argent",
    ["piece_cuivre"] = "ark_piece_cuivre",
    ["piece_fer"] = "ark_piece_fer",
    ["piece_metallique"] = "ark_piece_metallique",
    ["piece_or"] = "ark_piece_or",
    ["piece_titane"] = "ark_piece_titane",
    ["pierre"] = "ark_ressource_pierre",
    ["pierre_taillee"] = "ark_ressource_pierre_up",
    ["plaque_armure"] = "ark_plaque_armure",
    ["plaque_osseuse"] = "ark_plaque_osseuse",
    ["poison_nocturne"] = "ark_poison_nocturne",
    ["potion_chakra_mineure"] = "ark_potion_chakra_mineure",
    ["potion_chakra_superieure"] = "ark_potion_chakra_superieure",
    ["potion_de_vision_nocturne"] = "ark_potion_de_vision_nocturne",
    ["potion_purificatrice"] = "ark_potion_purificatrice",
    ["potion_soin_mineure"] = "ark_potion_soin_mineure",
    ["potion_soin_superieure"] = "ark_potion_soin_superieure",
    ["poudre_de_corne"] = "ark_poudre_de_corne",
    ["resine_vegetale"] = "ark_resine_vegetale",
    ["seve_brute"] = "ark_seve_brute",
    ["spores_brutes"] = "ark_spores_brutes",
    ["spores_lumineuses"] = "ark_spores_lumineuses",
    ["support_bijou"] = "ark_support_bijou",
    ["tissu"] = "ark_tissu",
    ["tissu_renforce"] = "ark_tissu_renforce",
    ["titane"] = "ark_titane",
    ["titane_noir"] = "ark_titane_noir",
    ["tonique_de_celerite"] = "ark_tonique_de_celerite",
    ["toxine_concentree"] = "ark_toxine_concentree",
    ["venin"] = "ark_venin",
}

-- ── LES OBJETS HISTORIQUES ──────────────────────────────────────────────────
--
--  Quatre lingots vivent dans le sac depuis l'ancienne Forge. Le nouvel
--  artisanat n'a AUCUNE ressource de type lingot : ils restent donc hors de la
--  correspondance active.
--
--  MAIS ILS NE DOIVENT PAS DEVENIR DES CAILLOUX. Le jour où l'ancienne Forge
--  sera retirée, un objet que plus rien ne consomme et que plus rien ne produit
--  n'est plus un objet : c'est du poids mort dans le sac d'un joueur qui l'a
--  gagné. Cette table existe pour qu'on ne les oublie pas — et pour qu'un
--  `grep` sur « historique » les retrouve.
--
--  RIEN N'EST CONVERTI ICI. `conversion` est une PROPOSITION pour le rapport
--  de migration, pas une règle appliquée : la migration se décide et se lance
--  à part, jamais au chargement d'un fichier.
ARK_CRAFT.OBJETS_HISTORIQUES = {
    ["ark_ressource_fer_up"] = {
        nom        = "Lingot de fer",
        origine    = "ancienne Forge",
        conversion = "piece_fer",       -- proposition : « Pièce de fer »
        decide     = false,
    },
    ["ark_ressource_cuivre_up"] = {
        nom        = "Lingot de cuivre",
        origine    = "ancienne Forge",
        conversion = "piece_cuivre",    -- proposition : « Pièce de cuivre »
        decide     = false,
    },
    ["ark_ressource_or_up"] = {
        nom        = "Lingot d’or",
        origine    = "ancienne Forge",
        conversion = "piece_or",        -- proposition : « Pièce d’or »
        decide     = false,
    },
    -- LE PLASTIQUE N'A PAS D'EQUIVALENT, ET C'EST VOULU : il est retiré du
    -- nouveau système. Aucune conversion automatique — il faut d'abord savoir
    -- combien de joueurs en détiennent et combien, pour décider d'une
    -- compensation. Convertir en aveugle vers une ressource « proche » ferait
    -- apparaître des matériaux que personne n'a fabriqués.
    ["ark_ressource_plastique_up"] = {
        nom        = "Plastique renforcé",
        origine    = "ancienne Forge",
        conversion = nil,               -- AUCUNE : décision en attente
        decide     = false,
        note       = "retire du nouveau systeme ; compensation a decider",
    },
}

--- Cet objet du sac est-il un vestige de l'ancienne Forge ?
function ARK_CRAFT.EstHistorique(itemID)
    return ARK_CRAFT.OBJETS_HISTORIQUES[itemID] ~= nil
end

--- La conversion PROPOSEE pour un objet historique, ou nil s'il n'y en a pas.
---
--- Rend toujours nil tant que `decide` est faux : une proposition n'est pas une
--- décision, et ce garde-fou empêche qu'un appel bien intentionné convertisse
--- des sacs sur la foi d'un commentaire.
function ARK_CRAFT.ConversionHistorique(itemID)
    local h = ARK_CRAFT.OBJETS_HISTORIQUES[itemID]
    if not h or not h.decide then return nil end
    return h.conversion
end

--- L'inverse, construit une fois.
ARK_CRAFT.F4_VERS_RES = {}
for res, f4 in pairs(ARK_CRAFT.RES_VERS_F4) do
    ARK_CRAFT.F4_VERS_RES[f4] = res
end

--- L'identifiant F4 d'une ressource d'artisanat. Rend nil si inconnue.
function ARK_CRAFT.ResVersF4(res)
    return ARK_CRAFT.RES_VERS_F4[res]
end

--- L'identifiant d'artisanat d'un objet du sac. Rend nil si ce n'est pas une
--- ressource d'artisanat — un katana du sac n'en est pas une.
function ARK_CRAFT.F4VersRes(itemID)
    return ARK_CRAFT.F4_VERS_RES[itemID]
end

-- ── Les entrées d'objet ─────────────────────────────────────────────────────
--
--  Elles ne sont PAS posées au chargement du fichier : `ark_craft` passe avant
--  `ark_items` dans l'ordre alphabétique, et `ArkItemConfig` n'existe pas
--  encore. On les pose quand la table est là, et jamais deux fois.

local NOUVELLES = {
    ["ark_acier_argente"] = {
        name        = "Acier argenté",
        description = "Alliage à travailler.",
        weight      = 0.45,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "alliage",
        icon        = "ark_forge/icons/ark_forge_acier_argente",
    },
    ["ark_acier_renforce"] = {
        name        = "Acier renforcé",
        description = "Alliage à travailler.",
        weight      = 0.45,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "alliage",
        icon        = "ark_forge/icons/ark_forge_acier_renforce",
    },
    ["ark_ambre"] = {
        name        = "Ambre",
        description = "Résine fossile.",
        weight      = 0.30,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "brute",
        icon        = "ark_alchimie/icons/ark_alch_ambre",
    },
    ["ark_anneau_argent"] = {
        name        = "Anneau d’argent",
        description = "Composant pour l’Atelier.",
        weight      = 0.15,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "composant",
        icon        = "ark_forge/icons/ark_forge_anneau_d_argent",
    },
    ["ark_anneau_cuivre"] = {
        name        = "Anneau de cuivre",
        description = "Composant pour l’Atelier.",
        weight      = 0.15,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "composant",
        icon        = "ark_forge/icons/ark_forge_anneau_de_cuivre",
    },
    ["ark_anneau_or"] = {
        name        = "Anneau d’or",
        description = "Composant pour l’Atelier.",
        weight      = 0.15,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "composant",
        icon        = "ark_forge/icons/ark_forge_anneau_d_or",
    },
    ["ark_anneau_titane"] = {
        name        = "Anneau de titane",
        description = "Composant pour l’Atelier.",
        weight      = 0.15,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "composant",
        icon        = "ark_forge/icons/ark_forge_anneau_de_titane",
    },
    ["ark_antidote"] = {
        name        = "Antidote",
        description = "Retire le poison et accorde 60 secondes de résistance au poison..",
        weight      = 0.10,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "consommable",
        icon        = "ark_alchimie/icons/ark_alch_antidote",
    },
    ["ark_argent"] = {
        name        = "Argent",
        description = "Métal précieux.",
        weight      = 0.30,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "brute",
        icon        = "ark_forge/icons/ark_forge_argent",
    },
    ["ark_baume_purificateur"] = {
        name        = "Baume purificateur",
        description = "Base des antidotes et purifications..",
        weight      = 0.05,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "preparation",
        icon        = "ark_alchimie/icons/ark_alch_baume_purificateur",
    },
    ["ark_branche"] = {
        name        = "Branche",
        description = "Bois de base pour matériaux.",
        weight      = 0.30,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "brute",
        icon        = "ark_atelier/icons/res/ark_atelier_branche",
    },
    ["ark_bronze_renforce"] = {
        name        = "Bronze renforcé",
        description = "Alliage à travailler.",
        weight      = 0.45,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "alliage",
        icon        = "ark_forge/icons/ark_forge_bronze_renforce",
    },
    ["ark_catalyseur_vital"] = {
        name        = "Catalyseur vital",
        description = "Amplifie les soins et la résistance..",
        weight      = 0.05,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "preparation",
        icon        = "ark_alchimie/icons/ark_alch_catalyseur_vital",
    },
    ["ark_charbon"] = {
        name        = "Charbon",
        description = "Combustible de forge.",
        weight      = 0.30,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "brute",
        icon        = "ark_forge/icons/ark_forge_charbon",
    },
    ["ark_coeur_nocturne"] = {
        name        = "Cœur nocturne",
        description = "Additif d’amélioration T4.",
        weight      = 0.20,
        rarity      = "epique",
        stackable   = true,
        consommable = false,
        category    = "materiau",
        icon        = "ark_forge/icons/ark_forge_coeur_nocturne",
    },
    ["ark_corde_vegetale"] = {
        name        = "Corde végétale",
        description = "Cordage léger.",
        weight      = 0.20,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "materiau",
        icon        = "ark_atelier/icons/res/ark_atelier_corde_vegetale",
    },
    ["ark_corne"] = {
        name        = "Corne",
        description = "Matière à broyer.",
        weight      = 0.30,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "brute",
        icon        = "ark_alchimie/icons/ark_alch_corne",
    },
    ["ark_cristal"] = {
        name        = "Cristal",
        description = "Catalyseur minéral.",
        weight      = 0.30,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "brute",
        icon        = "ark_alchimie/icons/ark_alch_cristal",
    },
    ["ark_cristal_focalise"] = {
        name        = "Cristal focalisé",
        description = "Catalyseur d’amélioration.",
        weight      = 0.20,
        rarity      = "epique",
        stackable   = true,
        consommable = false,
        category    = "materiau",
        icon        = "ark_forge/icons/ark_forge_cristal_focalise",
    },
    ["ark_eau_pure"] = {
        name        = "Eau pure",
        description = "Base liquide neutre.",
        weight      = 0.30,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "brute",
        icon        = "ark_alchimie/icons/ark_alch_eau_pure",
    },
    ["ark_ebauche_de_lame"] = {
        name        = "Ébauche de lame",
        description = "Composant pour l’Atelier.",
        weight      = 0.15,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "composant",
        icon        = "ark_forge/icons/ark_forge_ebauche_de_lame",
    },
    ["ark_eclat_nocturne"] = {
        name        = "Éclat nocturne",
        description = "Fragment d’ombre.",
        weight      = 0.30,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "brute",
        icon        = "ark_alchimie/icons/ark_alch_eclat_nocturne",
    },
    ["ark_electrum"] = {
        name        = "Électrum",
        description = "Alliage à travailler.",
        weight      = 0.45,
        rarity      = "epique",
        stackable   = true,
        consommable = false,
        category    = "alliage",
        icon        = "ark_forge/icons/ark_forge_electrum",
    },
    ["ark_elixir_de_fortification"] = {
        name        = "Élixir de fortification",
        description = "Augmente la résistance de 10 % pendant 60 secondes..",
        weight      = 0.10,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "consommable",
        icon        = "ark_alchimie/icons/ark_alch_elixir_de_fortification",
    },
    ["ark_encre_de_chakra"] = {
        name        = "Encre de chakra",
        description = "Conduit et conserve le chakra..",
        weight      = 0.05,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "preparation",
        icon        = "ark_alchimie/icons/ark_alch_encre_de_chakra",
    },
    ["ark_encre_nocturne"] = {
        name        = "Encre nocturne",
        description = "Additif nocturne.",
        weight      = 0.20,
        rarity      = "epique",
        stackable   = true,
        consommable = false,
        category    = "materiau",
        icon        = "ark_forge/icons/ark_forge_encre_nocturne",
    },
    ["ark_essence_de_celerite"] = {
        name        = "Essence de célérité",
        description = "Base des stimulants de vitesse..",
        weight      = 0.05,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "preparation",
        icon        = "ark_alchimie/icons/ark_alch_essence_de_celerite",
    },
    ["ark_etain"] = {
        name        = "Étain",
        description = "Métal d’alliage.",
        weight      = 0.30,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "brute",
        icon        = "ark_forge/icons/ark_forge_etain",
    },
    ["ark_extrait_medicinal"] = {
        name        = "Extrait médicinal",
        description = "Concentré servant aux soins..",
        weight      = 0.05,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "preparation",
        icon        = "ark_alchimie/icons/ark_alch_extrait_medicinal",
    },
    ["ark_fibre_tressee"] = {
        name        = "Fibre tressée",
        description = "Textile, cordes et vêtements.",
        weight      = 0.20,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "materiau",
        icon        = "ark_atelier/icons/res/ark_atelier_fibre_tressee",
    },
    ["ark_fibre_vegetale"] = {
        name        = "Fibre végétale",
        description = "Base des textiles.",
        weight      = 0.30,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "brute",
        icon        = "ark_atelier/icons/res/ark_atelier_fibre_vegetale",
    },
    ["ark_fiole_empoisonnee"] = {
        name        = "Fiole empoisonnée",
        description = "Enduit l’arme pour les 5 prochains impacts..",
        weight      = 0.10,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "consommable",
        icon        = "ark_alchimie/icons/ark_alch_fiole_empoisonnee",
    },
    ["ark_fleur_de_celerite"] = {
        name        = "Fleur de célérité",
        description = "Fleur stimulante.",
        weight      = 0.30,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "brute",
        icon        = "ark_alchimie/icons/ark_alch_fleur_de_celerite",
    },
    ["ark_fleur_nocturne"] = {
        name        = "Fleur nocturne",
        description = "Fleur toxique nocturne.",
        weight      = 0.30,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "brute",
        icon        = "ark_alchimie/icons/ark_alch_fleur_nocturne",
    },
    ["ark_herbe_medicinale"] = {
        name        = "Herbe médicinale",
        description = "Plante de soin.",
        weight      = 0.30,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "brute",
        icon        = "ark_alchimie/icons/ark_alch_herbe_medicinale",
    },
    ["ark_huile_de_forge"] = {
        name        = "Huile de forge",
        description = "Booster : +10 % à la prochaine amélioration.",
        weight      = 0.20,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "materiau",
        icon        = "ark_forge/icons/ark_forge_huile_de_forge",
    },
    ["ark_manche_renforce"] = {
        name        = "Manche renforcé",
        description = "Manche du katana.",
        weight      = 0.20,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "materiau",
        icon        = "ark_forge/icons/ark_forge_manche_renforce",
    },
    ["ark_obsidienne"] = {
        name        = "Obsidienne",
        description = "Additif de trempe.",
        weight      = 0.30,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "brute",
        icon        = "ark_forge/icons/ark_forge_obsidienne",
    },
    ["ark_os"] = {
        name        = "Os",
        description = "Renforcement d’équipements.",
        weight      = 0.30,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "brute",
        icon        = "ark_atelier/icons/res/ark_atelier_os",
    },
    ["ark_piece_argent"] = {
        name        = "Pièce d’argent",
        description = "Composant pour l’Atelier.",
        weight      = 0.15,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "composant",
        icon        = "ark_forge/icons/ark_forge_piece_d_argent",
    },
    ["ark_piece_cuivre"] = {
        name        = "Pièce de cuivre",
        description = "Composant pour l’Atelier.",
        weight      = 0.15,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "composant",
        icon        = "ark_forge/icons/ark_forge_piece_de_cuivre",
    },
    ["ark_piece_fer"] = {
        name        = "Pièce de fer",
        description = "Composant pour l’Atelier.",
        weight      = 0.15,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "composant",
        icon        = "ark_forge/icons/ark_forge_piece_de_fer",
    },
    ["ark_piece_metallique"] = {
        name        = "Pièce métallique",
        description = "Composant pour l’Atelier.",
        weight      = 0.15,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "composant",
        icon        = "ark_forge/icons/ark_forge_piece_metallique",
    },
    ["ark_piece_or"] = {
        name        = "Pièce d’or",
        description = "Composant pour l’Atelier.",
        weight      = 0.15,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "composant",
        icon        = "ark_forge/icons/ark_forge_piece_d_or",
    },
    ["ark_piece_titane"] = {
        name        = "Pièce de titane",
        description = "Composant pour l’Atelier.",
        weight      = 0.15,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "composant",
        icon        = "ark_forge/icons/ark_forge_piece_de_titane",
    },
    ["ark_plaque_armure"] = {
        name        = "Plaque d’armure",
        description = "Composant pour l’Atelier.",
        weight      = 0.15,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "composant",
        icon        = "ark_forge/icons/ark_forge_plaque_armure",
    },
    ["ark_plaque_osseuse"] = {
        name        = "Plaque osseuse",
        description = "Matériau d’Atelier.",
        weight      = 0.20,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "materiau",
        icon        = "ark_alchimie/icons/ark_alch_plaque_osseuse",
    },
    ["ark_poison_nocturne"] = {
        name        = "Poison nocturne",
        description = "Inflige un poison renforcé et réduit les soins reçus de 20 % pendant 12 secondes..",
        weight      = 0.10,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "consommable",
        icon        = "ark_alchimie/icons/ark_alch_poison_nocturne",
    },
    ["ark_potion_chakra_mineure"] = {
        name        = "Potion de chakra mineure",
        description = "Rend 20 % du chakra maximum..",
        weight      = 0.10,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "consommable",
        icon        = "ark_alchimie/icons/ark_alch_potion_chakra_mineure",
    },
    ["ark_potion_chakra_superieure"] = {
        name        = "Potion de chakra supérieure",
        description = "Rend 45 % du chakra maximum..",
        weight      = 0.10,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "consommable",
        icon        = "ark_alchimie/icons/ark_alch_potion_chakra_superieure",
    },
    ["ark_potion_de_vision_nocturne"] = {
        name        = "Potion de vision nocturne",
        description = "Accorde la vision nocturne pendant 180 secondes..",
        weight      = 0.10,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "consommable",
        icon        = "ark_alchimie/icons/ark_alch_potion_de_vision_nocturne",
    },
    ["ark_potion_purificatrice"] = {
        name        = "Potion purificatrice",
        description = "Retire un malus dissipable et donne 20 % de résistance aux contrôles pendant 30 secondes..",
        weight      = 0.10,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "consommable",
        icon        = "ark_alchimie/icons/ark_alch_potion_purificatrice",
    },
    ["ark_potion_soin_mineure"] = {
        name        = "Potion de soin mineure",
        description = "Rend 15 % des PV maximum sur 5 secondes..",
        weight      = 0.10,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "consommable",
        icon        = "ark_alchimie/icons/ark_alch_potion_soin_mineure",
    },
    ["ark_potion_soin_superieure"] = {
        name        = "Potion de soin supérieure",
        description = "Rend 35 % des PV maximum sur 8 secondes..",
        weight      = 0.10,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "consommable",
        icon        = "ark_alchimie/icons/ark_alch_potion_soin_superieure",
    },
    ["ark_poudre_de_corne"] = {
        name        = "Poudre de corne",
        description = "Poudre utilisée dans les préparations et la Forge..",
        weight      = 0.05,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "preparation",
        icon        = "ark_alchimie/icons/ark_alch_poudre_de_corne",
    },
    ["ark_resine_vegetale"] = {
        name        = "Résine végétale",
        description = "Liant pour fabrications et huiles..",
        weight      = 0.05,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "preparation",
        icon        = "ark_alchimie/icons/ark_alch_resine_vegetale",
    },
    ["ark_seve_brute"] = {
        name        = "Sève brute",
        description = "Base végétale liante.",
        weight      = 0.30,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "brute",
        icon        = "ark_alchimie/icons/ark_alch_seve_brute",
    },
    ["ark_spores_brutes"] = {
        name        = "Spores brutes",
        description = "Champignon instable.",
        weight      = 0.30,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "brute",
        icon        = "ark_alchimie/icons/ark_alch_spores_brutes",
    },
    ["ark_spores_lumineuses"] = {
        name        = "Spores lumineuses",
        description = "Stabilise les préparations de chakra et de vision..",
        weight      = 0.05,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "preparation",
        icon        = "ark_alchimie/icons/ark_alch_spores_lumineuses",
    },
    ["ark_support_bijou"] = {
        name        = "Support de bijou",
        description = "Base des colliers.",
        weight      = 0.20,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "materiau",
        icon        = "ark_atelier/icons/res/ark_atelier_support_de_bijou",
    },
    ["ark_tissu"] = {
        name        = "Tissu",
        description = "Base des vêtements.",
        weight      = 0.20,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "materiau",
        icon        = "ark_atelier/icons/res/ark_atelier_tissu",
    },
    ["ark_tissu_renforce"] = {
        name        = "Tissu renforcé",
        description = "Doublure d’armure.",
        weight      = 0.20,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "materiau",
        icon        = "ark_forge/icons/ark_forge_tissu_renforce",
    },
    ["ark_titane"] = {
        name        = "Titane",
        description = "Métal rare.",
        weight      = 0.30,
        rarity      = "rare",
        stackable   = true,
        consommable = false,
        category    = "brute",
        icon        = "ark_forge/icons/ark_forge_titane",
    },
    ["ark_titane_noir"] = {
        name        = "Titane noir",
        description = "Alliage à travailler.",
        weight      = 0.45,
        rarity      = "epique",
        stackable   = true,
        consommable = false,
        category    = "alliage",
        icon        = "ark_forge/icons/ark_forge_titane_noir",
    },
    ["ark_tonique_de_celerite"] = {
        name        = "Tonique de célérité",
        description = "Augmente la vitesse de 8 % pendant 60 secondes, non cumulable..",
        weight      = 0.10,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "consommable",
        icon        = "ark_alchimie/icons/ark_alch_tonique_de_celerite",
    },
    ["ark_toxine_concentree"] = {
        name        = "Toxine concentrée",
        description = "Base des poisons et enduits..",
        weight      = 0.05,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "preparation",
        icon        = "ark_alchimie/icons/ark_alch_toxine_concentree",
    },
    ["ark_venin"] = {
        name        = "Venin",
        description = "Toxine animale.",
        weight      = 0.30,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        category    = "brute",
        icon        = "ark_alchimie/icons/ark_alch_venin",
    },
}

ARK_CRAFT.OBJETS_F4 = NOUVELLES

-- ════════════════════════════════════════════════════════════════════════════
--  LES CONSOMMABLES QUI FONT VRAIMENT QUELQUE CHOSE
-- ════════════════════════════════════════════════════════════════════════════
--
--  ONZE OBJETS ETAIENT RANGES EN CATEGORIE « consommable » ET MARQUES
--  `consommable = false`. La contradiction venait du generateur qui a ecrit ce
--  pont : la categorie decrit ce que l'objet EST, le drapeau decide s'il
--  s'utilise. Aucun n'avait d'`OnUse`, donc aucun ne faisait rien.
--
--  ON N'EN ACTIVE QUE CINQ, ET SEULEMENT CEUX QUI ONT UN VRAI EFFET SERVEUR.
--  Passer les onze a `true` sans effet donnerait onze objets qui disparaissent
--  du sac en echange de rien — pire que le silence actuel.
--
--  MEME CHEMIN QUE LE BOL DE RAMEN. Meme bouton « Consommer », meme message
--  `ArkInventory_ConsumeItem`, meme receveur, meme cadence, meme retrait
--  atomique. Il n'y a rien de nouveau ici : seulement des fonctions posees sur
--  des objets qui n'en avaient pas.
--
--  `false` REFUSE SANS CONSOMMER. Le receveur ne retire l'unite que si `OnUse`
--  n'a pas rendu `false` : une potion bue a pleine vie reste dans le sac. Un
--  effet qui ne rend rien — le ramen, la pharmacie — se consomme comme avant.
--
--  CE QUI RESTE VOLONTAIREMENT INERTE : la fiole empoisonnee et le poison
--  nocturne attendent le katana empoisonne, hors perimetre. La potion
--  purificatrice, le tonique de celerite, la vision nocturne et l'elixir de
--  fortification n'ont pas d'effet serveur ecrit : ils restent inutilisables
--  tant qu'ils n'en ont pas.

-- ── LA LISTE DES ACTIFS EST PARTAGEE. L'EFFET NE L'EST PAS. ────────────────
--
--  LE DEFAUT QUE CETTE SEPARATION CORRIGE, ET IL ETAIT ENTIER :
--
--  Le drapeau `consommable` etait pose DANS le bloc `if SERVER`, avec l'effet.
--  Le serveur voyait donc cinq objets consommables et savait quoi en faire ;
--  le client, lui, ne voyait que `consommable = false` — la valeur d'origine de
--  la fiche. Or c'est LUI qui dessine le menu du sac :
--
--      if itemCfg and itemCfg.consommable then          (cl_slot_bag.lua)
--          menu:AddOption("Consommer", ...)
--
--  Aucun bouton n'apparaissait donc sur les potions. Rien ne le signalait : le
--  serveur etait juste, les tests serveur passaient, et le joueur n'avait
--  simplement aucun moyen de demander quoi que ce soit.
--
--  LES DEUX COTES N'ONT PAS BESOIN DES MEMES CHOSES. Le client doit savoir
--  qu'un objet SE CONSOMME — c'est ce qui fait apparaitre la ligne du menu. Il
--  n'a rien a faire de l'effet, qui reste au serveur, comme la pharmacie le
--  fait deja (`OnUse = SERVER and function...`).

--- Les objets d'artisanat qui se consomment. Une seule liste, des deux cotes.
ARK_CRAFT.CONSOMMABLES = {
    "ark_potion_soin_mineure",
    "ark_potion_soin_superieure",
    "ark_potion_chakra_mineure",
    "ark_potion_chakra_superieure",
    "ark_antidote",
    -- Les quatre d'alchimie. Leurs effets et leurs valeurs vivent dans
    -- `sh_craft_alchimie.lua` et `sv_craft_alchimie.lua` ; ici on ne declare que
    -- ce que le CLIENT doit savoir pour dessiner le bouton.
    "ark_tonique_de_celerite",
    "ark_elixir_de_fortification",
    "ark_potion_de_vision_nocturne",
    "ark_potion_purificatrice",
}

-- ── CE QUI S'APPLIQUE PLUTOT QUE DE SE BOIRE ──────────────────────────────
--
--  La fiole de poison ne se consomme pas : elle s'enduit sur la lame equipee.
--  « Consommer » laisserait croire qu'on la boit — d'ou une option a elle, avec
--  son libelle et son message.
--
--  ELLE RESTE `consommable = false`. Les deux mecanismes sont distincts : le
--  bouton « Consommer » et celui-ci ne se croisent jamais, et un objet ne peut
--  pas porter les deux par accident.
--
--  DECLARE ICI, PAS DANS L'INVENTAIRE. Le menu du sac pose l'option que l'objet
--  declare et envoie le message qu'il nomme ; il n'a a connaitre ni la fiole,
--  ni le katana, ni l'alchimie.
--  DEUX ENDUITS, UN SEUL MESSAGE. Le poison nocturne s'applique du meme geste
--  que la fiole : c'est l'identifiant de l'objet envoye qui dit lequel des deux
--  part sur la lame. Un second message aurait double le receveur, sa cadence et
--  ses refus, pour un geste identique.
for _, id in ipairs({ "ark_fiole_empoisonnee", "ark_poison_nocturne" }) do
    local o = NOUVELLES[id]
    if o then
        o.action = {
            libelle = "Appliquer à la lame équipée",
            message = "ARK_Craft_EnduireKatana",
        }
    else
        ErrorNoHalt("[ark_craft] enduit introuvable : " .. id .. "\n")
    end
end

for _, id in ipairs(ARK_CRAFT.CONSOMMABLES) do
    local o = NOUVELLES[id]
    if o then
        o.consommable = true
    else
        ErrorNoHalt("[ark_craft] consommable inconnu : " .. id .. "\n")
    end
end

if SERVER then include("ark_sv_blocs/ark_craft/sh_craft_f4.lua")(NOUVELLES) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/ark_craft/sh_craft_f4.lua, plus envoyee aux joueurs

-- ── LES ICONES DES SEPT REPRISES ────────────────────────────────────────────
--
--  Les sept objets réutilisés viennent d'`ark_items` et n'y déclarent AUCUN
--  champ `icon`. Le rendu du sac retombe alors sur son repli :
--
--      stem = cfg.icon ... or ("ark_entities/" .. itemID)     (cl_item_icon.lua)
--
--  c'est-à-dire sur l'icône d'ENTITE de l'ancien système. Ce n'est donc pas
--  qu'ils « gardent » une ancienne icône : ils n'en ont pas, et le repli en
--  choisit une à leur place.
--
--  ON NE POSE QUE L'ICONE. Le nom, le poids, le prix, la rareté et les stats
--  restent ceux d'`ark_items` — « Fer brut » reste « Fer brut ». Écraser
--  l'entrée entière changerait des valeurs que personne n'a demandé de changer.

--- identifiant F4 -> radical d'icône, sans extension.
---
--- Le sac ajoute lui-même `.vmt` puis `.png` : une valeur qui en porte déjà une
--- le fait chercher « ….png.png ».
ARK_CRAFT.ICONES_REPRISES = {}

do
    local SOURCE = {
        ark_ressource_pierre    = "pierre",
        ark_ressource_pierre_up = "pierre_taillee",
        ark_ressource_bois_up   = "bois_traite",
        ark_ressource_corde_up  = "corde_renforcee",
        ark_ressource_fer       = "fer",
        ark_ressource_cuivre    = "cuivre",
        ark_ressource_or        = "or",
    }
    for f4, res in pairs(SOURCE) do
        local r = ARK_CRAFT.RES and ARK_CRAFT.RES[res]
        local ic = r and r.icone
        if isstring(ic) and ic ~= "" then
            ARK_CRAFT.ICONES_REPRISES[f4] = (ic:gsub("%.png$", ""))
        end
    end
end

--- Pose l'icône manquante sur les sept objets repris.
---
--- N'ECRASE PAS UNE ICONE DEJA POSEE : si `ark_items` finit par en déclarer
--- une, c'est la sienne qui vaut. On ne comble qu'un trou.
---
--- @return number posees, number deja
function ARK_CRAFT.PoserIconesReprises()
    if not istable(ArkItemConfig) then return 0, 0 end

    local posees, deja = 0, 0
    for f4, radical in pairs(ARK_CRAFT.ICONES_REPRISES) do
        local e = ArkItemConfig[f4]
        if istable(e) then
            if isstring(e.icon) and e.icon ~= "" then
                deja = deja + 1
            else
                e.icon = radical
                posees = posees + 1
            end
        end
    end
    return posees, deja
end

--- Pose les entrées manquantes dans `ArkItemConfig`.
---
--- N'ECRASE JAMAIS une entrée existante : si `ark_items` décrit déjà l'objet,
--- c'est sa description qui fait foi. On ne fait qu'ajouter ce qui manque.
---
--- @return number posees, number deja_presentes
function ARK_CRAFT.EnregistrerObjetsF4()
    if not istable(ArkItemConfig) then return 0, 0 end

    local posees, deja = 0, 0
    for id, def in pairs(NOUVELLES) do
        if ArkItemConfig[id] then
            deja = deja + 1
        else
            ArkItemConfig[id] = def
            posees = posees + 1
        end
    end

    -- Et les icônes des sept repris, dans le même mouvement.
    ARK_CRAFT.PoserIconesReprises()

    -- Le registre vient de bouger : les vues déjà fabriquées par les ponts
    -- peuvent porter un « Objet inconnu » résolu avant qu'`ArkItemConfig`
    -- n'existe. On les périme.
    if isfunction(ARK_CRAFT.InvaliderNoms) then ARK_CRAFT.InvaliderNoms() end

    return posees, deja
end

hook.Add("InitPostEntity", "ARK_Craft_ObjetsF4", function()
    local posees, deja = ARK_CRAFT.EnregistrerObjetsF4()
    if SERVER then
        print(string.format("[ark_craft] objets F4 : %d posees, %d deja presentes", posees, deja))
    end
end)

-- `ark_items` peut aussi annoncer lui-même une resynchronisation.
-- `ark_items` declare `ArkItemConfig = { ... }` : un rechargement REMPLACE la
-- table entiere et emporte nos icones avec elle. On les repose a chaque
-- annonce, sinon la premiere resynchronisation ramenerait les anciennes.
hook.Add("ArkItemsLoaded", "ARK_Craft_ObjetsF4_Sync", function()
    ARK_CRAFT.EnregistrerObjetsF4()
end)

-- Si `ark_items` est deja charge (rechargement a chaud), on pose tout de suite.
if istable(ArkItemConfig) then
    ARK_CRAFT.EnregistrerObjetsF4()
else
    -- ORDRE ALPHABETIQUE : `ark_craft` passe avant `ark_items`, donc au moment
    -- où ce fichier est lu le registre n'existe pas. `InitPostEntity` arrive
    -- normalement après, mais on ne PARIE pas là-dessus : un filet à intervalle
    -- court rattrape le cas où l'ordre changerait, et s'arrête dès que c'est
    -- fait. Sans lui, un registre arrivé tard laisserait les écrans afficher
    -- « Objet inconnu » pour le reste de la session.
    local essais = 0
    timer.Create("ARK_Craft_ObjetsF4_Attente", 1, 15, function()
        essais = essais + 1
        if istable(ArkItemConfig) then
            ARK_CRAFT.EnregistrerObjetsF4()
            timer.Remove("ARK_Craft_ObjetsF4_Attente")
        elseif essais >= 15 then
            ErrorNoHalt("[ark_craft] ArkItemConfig absent apres 15 s : les ressources ne seront pas des objets du sac.\n")
        end
    end)
end

