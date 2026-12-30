-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/sh_craft_ids.lua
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
--  ARK_CRAFT — LE REGISTRE DES IDENTIFIANTS
--
--  FICHIER GENERE. Ne pas modifier a la main : il est reecrit depuis les tables
--  livrees par `generer_lua.py`. Une correction se fait a la source, sinon on
--  se retrouve avec deux verites et aucun moyen de savoir laquelle est bonne.
--
--  UN SEUL VOCABULAIRE, ET POURQUOI IL A FALLU LE REFAIRE. La livraison en
--  portait trois : la recolte disait `seve_brute`, l'atelier `seve` dans son
--  stock et `ark_atelier_seve` dans ses recettes. Aucun des trois ne trouvait
--  les autres — les 102 recettes de l'atelier etaient irrealisables, toutes.
--  Les noms de la recolte font foi : ce sont eux qui sortent du sol.
--
--  DEUX ETAGES. Ce qui se CONSOMME (`R`) vit dans l'inventaire d'artisanat, en
--  unites. Ce qui se PORTE (`E`) est un objet `ark_items` ordinaire, verse dans
--  l'inventaire du personnage — equipable, echangeable, rangeable en coffre.
--  Cent des cent quatre equipements produits existaient DEJA en base avec leurs
--  statistiques : `E` dit lequel, pour qu'une recette ne cree jamais un doublon
--  sans effet a cote de l'objet que les joueurs portent.
-- ============================================================================

ARK_CRAFT = ARK_CRAFT or {}

-- ── Ce qui se consomme ──────────────────────────────────────────────────────
ARK_CRAFT.RES = ARK_CRAFT.RES or {}
local R = ARK_CRAFT.RES

R["acier_argente"           ] = { label = "Acier argenté", icone = "ark_forge/icons/ark_forge_acier_argente.png", cat = "alliage", rarete = "Rare", util = "Alliage à travailler" }
R["acier_renforce"          ] = { label = "Acier renforcé", icone = "ark_forge/icons/ark_forge_acier_renforce.png", cat = "alliage", rarete = "Commun", util = "Alliage à travailler" }
R["ambre"                   ] = { label = "Ambre", icone = "ark_alchimie/icons/ark_alch_ambre.png", cat = "brute", rarete = "Rare", util = "Résine fossile", rang = 5 }
R["anneau_argent"           ] = { label = "Anneau d’argent", icone = "ark_forge/icons/ark_forge_anneau_d_argent.png", cat = "composant", rarete = "Rare", util = "Composant pour l’Atelier", rang = 4 }
R["anneau_cuivre"           ] = { label = "Anneau de cuivre", icone = "ark_forge/icons/ark_forge_anneau_de_cuivre.png", cat = "composant", rarete = "Rare", util = "Composant pour l’Atelier", rang = 3 }
R["anneau_or"               ] = { label = "Anneau d’or", icone = "ark_forge/icons/ark_forge_anneau_d_or.png", cat = "composant", rarete = "Rare", util = "Composant pour l’Atelier", rang = 5 }
R["anneau_titane"           ] = { label = "Anneau de titane", icone = "ark_forge/icons/ark_forge_anneau_de_titane.png", cat = "composant", rarete = "Rare", util = "Composant pour l’Atelier", rang = 6 }
R["antidote"                ] = { label = "Antidote", icone = "ark_alchimie/icons/ark_alch_antidote.png", cat = "consommable", rarete = "Rare", util = "Retire le poison et accorde 60 secondes de résistance au poison." }
R["argent"                  ] = { label = "Argent", icone = "ark_forge/icons/ark_forge_argent.png", cat = "brute", rarete = "Rare", util = "Métal précieux" }
R["baume_purificateur"      ] = { label = "Baume purificateur", icone = "ark_alchimie/icons/ark_alch_baume_purificateur.png", cat = "preparation", rarete = "Commun", util = "Base des antidotes et purifications." }
R["bois_traite"             ] = { label = "Bois traité", icone = "ark_atelier/icons/res/ark_atelier_bois_traite.png", cat = "materiau", util = "Manches et structures", rang = 2 }
R["branche"                 ] = { label = "Branche", icone = "ark_atelier/icons/res/ark_atelier_branche.png", cat = "brute", util = "Bois de base pour matériaux", rang = 1 }
R["bronze_renforce"         ] = { label = "Bronze renforcé", icone = "ark_forge/icons/ark_forge_bronze_renforce.png", cat = "alliage", rarete = "Commun", util = "Alliage à travailler" }
R["catalyseur_vital"        ] = { label = "Catalyseur vital", icone = "ark_alchimie/icons/ark_alch_catalyseur_vital.png", cat = "preparation", rarete = "Rare", util = "Amplifie les soins et la résistance." }
R["charbon"                 ] = { label = "Charbon", icone = "ark_forge/icons/ark_forge_charbon.png", cat = "brute", rarete = "Commun", util = "Combustible de forge" }
R["coeur_nocturne"          ] = { label = "Cœur nocturne", icone = "ark_forge/icons/ark_forge_coeur_nocturne.png", cat = "materiau", rarete = "Épique", util = "Additif d’amélioration T4" }
R["corde_renforcee"         ] = { label = "Corde renforcée", icone = "ark_atelier/icons/res/ark_atelier_corde_renforcee.png", cat = "materiau", util = "Cordage solide pour équipements", rang = 3 }
R["corde_vegetale"          ] = { label = "Corde végétale", icone = "ark_atelier/icons/res/ark_atelier_corde_vegetale.png", cat = "materiau", util = "Cordage léger", rang = 2 }
R["corne"                   ] = { label = "Corne", icone = "ark_alchimie/icons/ark_alch_corne.png", cat = "brute", rarete = "Commun", util = "Matière à broyer", rang = 4 }
R["cristal"                 ] = { label = "Cristal", icone = "ark_alchimie/icons/ark_alch_cristal.png", cat = "brute", rarete = "Rare", util = "Catalyseur minéral", rang = 5 }
R["cristal_focalise"        ] = { label = "Cristal focalisé", icone = "ark_forge/icons/ark_forge_cristal_focalise.png", cat = "materiau", rarete = "Épique", util = "Catalyseur d’amélioration" }
R["cuivre"                  ] = { label = "Cuivre", icone = "ark_forge/icons/ark_forge_cuivre.png", cat = "brute", rarete = "Commun", util = "Métal de base" }
R["eau_pure"                ] = { label = "Eau pure", icone = "ark_alchimie/icons/ark_alch_eau_pure.png", cat = "brute", rarete = "Commun", util = "Base liquide neutre" }
R["ebauche_de_lame"         ] = { label = "Ébauche de lame", icone = "ark_forge/icons/ark_forge_ebauche_de_lame.png", cat = "composant", rarete = "Commun", util = "Composant pour l’Atelier" }
R["eclat_nocturne"          ] = { label = "Éclat nocturne", icone = "ark_alchimie/icons/ark_alch_eclat_nocturne.png", cat = "brute", rarete = "Rare", util = "Fragment d’ombre", rang = 6 }
R["electrum"                ] = { label = "Électrum", icone = "ark_forge/icons/ark_forge_electrum.png", cat = "alliage", rarete = "Épique", util = "Alliage à travailler" }
R["elixir_de_fortification" ] = { label = "Élixir de fortification", icone = "ark_alchimie/icons/ark_alch_elixir_de_fortification.png", cat = "consommable", rarete = "Rare", util = "Augmente la résistance de 10 % pendant 60 secondes." }
R["encre_de_chakra"         ] = { label = "Encre de chakra", icone = "ark_alchimie/icons/ark_alch_encre_de_chakra.png", cat = "preparation", rarete = "Commun", util = "Conduit et conserve le chakra." }
R["encre_nocturne"          ] = { label = "Encre nocturne", icone = "ark_forge/icons/ark_forge_encre_nocturne.png", cat = "materiau", rarete = "Épique", util = "Additif nocturne" }
R["essence_de_celerite"     ] = { label = "Essence de célérité", icone = "ark_alchimie/icons/ark_alch_essence_de_celerite.png", cat = "preparation", rarete = "Commun", util = "Base des stimulants de vitesse." }
R["etain"                   ] = { label = "Étain", icone = "ark_forge/icons/ark_forge_etain.png", cat = "brute", rarete = "Commun", util = "Métal d’alliage" }
R["extrait_medicinal"       ] = { label = "Extrait médicinal", icone = "ark_alchimie/icons/ark_alch_extrait_medicinal.png", cat = "preparation", rarete = "Commun", util = "Concentré servant aux soins." }
R["fer"                     ] = { label = "Fer", icone = "ark_forge/icons/ark_forge_fer.png", cat = "brute", rarete = "Commun", util = "Métal de base" }
R["fibre_tressee"           ] = { label = "Fibre tressée", icone = "ark_atelier/icons/res/ark_atelier_fibre_tressee.png", cat = "materiau", util = "Textile, cordes et vêtements", rang = 2 }
R["fibre_vegetale"          ] = { label = "Fibre végétale", icone = "ark_atelier/icons/res/ark_atelier_fibre_vegetale.png", cat = "brute", util = "Base des textiles", rang = 1 }
R["fiole_empoisonnee"       ] = { label = "Fiole empoisonnée", icone = "ark_alchimie/icons/ark_alch_fiole_empoisonnee.png", cat = "consommable", rarete = "Commun", util = "Enduit l’arme pour les 5 prochains impacts." }
R["fleur_de_celerite"       ] = { label = "Fleur de célérité", icone = "ark_alchimie/icons/ark_alch_fleur_de_celerite.png", cat = "brute", rarete = "Rare", util = "Fleur stimulante" }
R["fleur_nocturne"          ] = { label = "Fleur nocturne", icone = "ark_alchimie/icons/ark_alch_fleur_nocturne.png", cat = "brute", rarete = "Rare", util = "Fleur toxique nocturne", rang = 5 }
R["herbe_medicinale"        ] = { label = "Herbe médicinale", icone = "ark_alchimie/icons/ark_alch_herbe_medicinale.png", cat = "brute", rarete = "Commun", util = "Plante de soin", rang = 4 }
R["huile_de_forge"          ] = { label = "Huile de forge", icone = "ark_forge/icons/ark_forge_huile_de_forge.png", cat = "materiau", rarete = "Rare", util = "Booster : +10 % à la prochaine amélioration" }
R["manche_renforce"         ] = { label = "Manche renforcé", icone = "ark_forge/icons/ark_forge_manche_renforce.png", cat = "materiau", rarete = "Commun", util = "Manche du katana", rang = 3 }
R["obsidienne"              ] = { label = "Obsidienne", icone = "ark_forge/icons/ark_forge_obsidienne.png", cat = "brute", rarete = "Commun", util = "Additif de trempe", rang = 4 }
R["or"                      ] = { label = "Or", icone = "ark_forge/icons/ark_forge_or.png", cat = "brute", rarete = "Rare", util = "Métal précieux" }
R["os"                      ] = { label = "Os", icone = "ark_atelier/icons/res/ark_atelier_os.png", cat = "brute", util = "Renforcement d’équipements", rang = 2 }
R["piece_argent"            ] = { label = "Pièce d’argent", icone = "ark_forge/icons/ark_forge_piece_d_argent.png", cat = "composant", rarete = "Commun", util = "Composant pour l’Atelier", rang = 4 }
R["piece_cuivre"            ] = { label = "Pièce de cuivre", icone = "ark_forge/icons/ark_forge_piece_de_cuivre.png", cat = "composant", rarete = "Commun", util = "Composant pour l’Atelier", rang = 3 }
R["piece_fer"               ] = { label = "Pièce de fer", icone = "ark_forge/icons/ark_forge_piece_de_fer.png", cat = "composant", rarete = "Commun", util = "Composant pour l’Atelier", rang = 3 }
R["piece_metallique"        ] = { label = "Pièce métallique", icone = "ark_forge/icons/ark_forge_piece_metallique.png", cat = "composant", rarete = "Commun", util = "Composant pour l’Atelier", rang = 3 }
R["piece_or"                ] = { label = "Pièce d’or", icone = "ark_forge/icons/ark_forge_piece_d_or.png", cat = "composant", rarete = "Commun", util = "Composant pour l’Atelier", rang = 5 }
R["piece_titane"            ] = { label = "Pièce de titane", icone = "ark_forge/icons/ark_forge_piece_de_titane.png", cat = "composant", rarete = "Commun", util = "Composant pour l’Atelier", rang = 6 }
R["pierre"                  ] = { label = "Pierre", icone = "ark_atelier/icons/res/ark_atelier_pierre.png", cat = "brute", util = "Taille et outils", rang = 2 }
R["pierre_taillee"          ] = { label = "Pierre taillée", icone = "ark_forge/icons/ark_forge_pierre_taillee.png", cat = "materiau", rarete = "Commun", util = "Sertissage des anneaux", rang = 2 }
R["plaque_armure"           ] = { label = "Plaque d’armure", icone = "ark_forge/icons/ark_forge_plaque_armure.png", cat = "composant", rarete = "Commun", util = "Composant pour l’Atelier" }
R["plaque_osseuse"          ] = { label = "Plaque osseuse", icone = "ark_alchimie/icons/ark_alch_plaque_osseuse.png", cat = "materiau", rarete = "Rare", util = "Matériau d’Atelier", rang = 3 }
R["poison_nocturne"         ] = { label = "Poison nocturne", icone = "ark_alchimie/icons/ark_alch_poison_nocturne.png", cat = "consommable", rarete = "Rare", util = "Inflige un poison renforcé et réduit les soins reçus de 20 % pendant 12 secondes." }
R["potion_chakra_mineure"   ] = { label = "Potion de chakra mineure", icone = "ark_alchimie/icons/ark_alch_potion_chakra_mineure.png", cat = "consommable", rarete = "Commun", util = "Rend 20 % du chakra maximum." }
R["potion_chakra_superieure"] = { label = "Potion de chakra supérieure", icone = "ark_alchimie/icons/ark_alch_potion_chakra_superieure.png", cat = "consommable", rarete = "Rare", util = "Rend 45 % du chakra maximum." }
R["potion_de_vision_nocturne"] = { label = "Potion de vision nocturne", icone = "ark_alchimie/icons/ark_alch_potion_de_vision_nocturne.png", cat = "consommable", rarete = "Rare", util = "Accorde la vision nocturne pendant 180 secondes." }
R["potion_purificatrice"    ] = { label = "Potion purificatrice", icone = "ark_alchimie/icons/ark_alch_potion_purificatrice.png", cat = "consommable", rarete = "Rare", util = "Retire un malus dissipable et donne 20 % de résistance aux contrôles pendant 30 secondes." }
R["potion_soin_mineure"     ] = { label = "Potion de soin mineure", icone = "ark_alchimie/icons/ark_alch_potion_soin_mineure.png", cat = "consommable", rarete = "Commun", util = "Rend 15 % des PV maximum sur 5 secondes." }
R["potion_soin_superieure"  ] = { label = "Potion de soin supérieure", icone = "ark_alchimie/icons/ark_alch_potion_soin_superieure.png", cat = "consommable", rarete = "Rare", util = "Rend 35 % des PV maximum sur 8 secondes." }
R["poudre_de_corne"         ] = { label = "Poudre de corne", icone = "ark_alchimie/icons/ark_alch_poudre_de_corne.png", cat = "preparation", rarete = "Commun", util = "Poudre utilisée dans les préparations et la Forge." }
R["resine_vegetale"         ] = { label = "Résine végétale", icone = "ark_alchimie/icons/ark_alch_resine_vegetale.png", cat = "preparation", rarete = "Commun", util = "Liant pour fabrications et huiles." }
R["seve_brute"              ] = { label = "Sève brute", icone = "ark_alchimie/icons/ark_alch_seve_brute.png", cat = "brute", rarete = "Commun", util = "Base végétale liante" }
R["spores_brutes"           ] = { label = "Spores brutes", icone = "ark_alchimie/icons/ark_alch_spores_brutes.png", cat = "brute", rarete = "Commun", util = "Champignon instable" }
R["spores_lumineuses"       ] = { label = "Spores lumineuses", icone = "ark_alchimie/icons/ark_alch_spores_lumineuses.png", cat = "preparation", rarete = "Commun", util = "Stabilise les préparations de chakra et de vision." }
R["support_bijou"           ] = { label = "Support de bijou", icone = "ark_atelier/icons/res/ark_atelier_support_de_bijou.png", cat = "materiau", util = "Base des colliers", rang = 3 }
R["tissu"                   ] = { label = "Tissu", icone = "ark_atelier/icons/res/ark_atelier_tissu.png", cat = "materiau", util = "Base des vêtements", rang = 2 }
R["tissu_renforce"          ] = { label = "Tissu renforcé", icone = "ark_forge/icons/ark_forge_tissu_renforce.png", cat = "materiau", rarete = "Commun", util = "Doublure d’armure", rang = 3 }
R["titane"                  ] = { label = "Titane", icone = "ark_forge/icons/ark_forge_titane.png", cat = "brute", rarete = "Rare", util = "Métal rare" }
R["titane_noir"             ] = { label = "Titane noir", icone = "ark_forge/icons/ark_forge_titane_noir.png", cat = "alliage", rarete = "Épique", util = "Alliage à travailler" }
R["tonique_de_celerite"     ] = { label = "Tonique de célérité", icone = "ark_alchimie/icons/ark_alch_tonique_de_celerite.png", cat = "consommable", rarete = "Commun", util = "Augmente la vitesse de 8 % pendant 60 secondes, non cumulable." }
R["toxine_concentree"       ] = { label = "Toxine concentrée", icone = "ark_alchimie/icons/ark_alch_toxine_concentree.png", cat = "preparation", rarete = "Commun", util = "Base des poisons et enduits." }
R["venin"                   ] = { label = "Venin", icone = "ark_alchimie/icons/ark_alch_venin.png", cat = "brute", rarete = "Commun", util = "Toxine animale", rang = 4 }

-- ── Ce qui se porte : identifiant d'artisanat -> objet du serveur ───────────
ARK_CRAFT.EQUIP = ARK_CRAFT.EQUIP or {}
local E = ARK_CRAFT.EQUIP

E["bague_t1"                            ] = "ark_bague_t1"
E["bague_t2"                            ] = "ark_bague_t2"
E["bague_t3"                            ] = "ark_bague_t3"
E["bague_t4"                            ] = "ark_bague_t4"
E["bas_armure_defensive_t1"             ] = "ark_basarmure_t1"
E["bas_armure_defensive_t2"             ] = "ark_basarmure_t2"
E["bas_armure_defensive_t3"             ] = "ark_basarmure_t3"
E["bas_armure_defensive_t4"             ] = "ark_basarmure_t4"
E["bas_jutsu_t1"                        ] = "ark_basjutsu_t1"
E["bas_jutsu_t2"                        ] = "ark_basjutsu_t2"
E["bas_jutsu_t3"                        ] = "ark_basjutsu_t3"
E["bas_jutsu_t4"                        ] = "ark_basjutsu_t4"
E["bas_vitalite_t1"                     ] = "ark_basvie_t1"
E["bas_vitalite_t2"                     ] = "ark_basvie_t2"
E["bas_vitalite_t3"                     ] = "ark_basvie_t3"
E["bas_vitalite_t4"                     ] = "ark_basvie_t4"
E["bottes_celerite_t1"                  ] = "ark_bottesspeed_t1"
E["bottes_celerite_t2"                  ] = "ark_bottesspeed_t2"
E["bottes_celerite_t3"                  ] = "ark_bottesspeed_t3"
E["bottes_celerite_t4"                  ] = "ark_bottesspeed_t4"
E["bottes_resistance_t1"                ] = "ark_bottescc_t1"
E["bottes_resistance_t2"                ] = "ark_bottescc_t2"
E["bottes_resistance_t3"                ] = "ark_bottescc_t3"
E["bottes_resistance_t4"                ] = "ark_bottescc_t4"
E["collier_efficacite_chakra_t1"        ] = "ark_collier_chakraeff_t1"
E["collier_efficacite_chakra_t2"        ] = "ark_collier_chakraeff_t2"
E["collier_efficacite_chakra_t3"        ] = "ark_collier_chakraeff_t3"
E["collier_efficacite_chakra_t4"        ] = "ark_collier_chakraeff_t4"
E["collier_esquive_t1"                  ] = "ark_collier_esquive_t1"
E["collier_esquive_t2"                  ] = "ark_collier_esquive_t2"
E["collier_esquive_t3"                  ] = "ark_collier_esquive_t3"
E["collier_esquive_t4"                  ] = "ark_collier_esquive_t4"
E["collier_execution_t1"                ] = "ark_collier_execution_t1"
E["collier_execution_t2"                ] = "ark_collier_execution_t2"
E["collier_execution_t3"                ] = "ark_collier_execution_t3"
E["collier_execution_t4"                ] = "ark_collier_execution_t4"
E["collier_incantation_t1"              ] = "ark_collier_castspd_t1"
E["collier_incantation_t2"              ] = "ark_collier_castspd_t2"
E["collier_incantation_t3"              ] = "ark_collier_castspd_t3"
E["collier_incantation_t4"              ] = "ark_collier_castspd_t4"
E["collier_maitre_soigneur_t1"          ] = "ark_collier_soinm_t1"
E["collier_maitre_soigneur_t2"          ] = "ark_collier_soinm_t2"
E["collier_maitre_soigneur_t3"          ] = "ark_collier_soinm_t3"
E["collier_maitre_soigneur_t4"          ] = "ark_collier_soinm_t4"
E["collier_penetration_armure_t1"       ] = "ark_collier_penarm_t1"
E["collier_penetration_armure_t2"       ] = "ark_collier_penarm_t2"
E["collier_penetration_armure_t3"       ] = "ark_collier_penarm_t3"
E["collier_penetration_armure_t4"       ] = "ark_collier_penarm_t4"
E["collier_penetration_jutsu_t1"        ] = "ark_collier_penjutsu_t1"
E["collier_penetration_jutsu_t2"        ] = "ark_collier_penjutsu_t2"
E["collier_penetration_jutsu_t3"        ] = "ark_collier_penjutsu_t3"
E["collier_penetration_jutsu_t4"        ] = "ark_collier_penjutsu_t4"
E["collier_precision_t1"                ] = "ark_collier_precision_t1"
E["collier_precision_t2"                ] = "ark_collier_precision_t2"
E["collier_precision_t3"                ] = "ark_collier_precision_t3"
E["collier_precision_t4"                ] = "ark_collier_precision_t4"
E["collier_regen_chakra_t1"             ] = "ark_collier_regenchakra_t1"
E["collier_regen_chakra_t2"             ] = "ark_collier_regenchakra_t2"
E["collier_regen_chakra_t3"             ] = "ark_collier_regenchakra_t3"
E["collier_regen_chakra_t4"             ] = "ark_collier_regenchakra_t4"
E["collier_regen_vitale_t1"             ] = "ark_collier_regenpv_t1"
E["collier_regen_vitale_t2"             ] = "ark_collier_regenpv_t2"
E["collier_regen_vitale_t3"             ] = "ark_collier_regenpv_t3"
E["collier_regen_vitale_t4"             ] = "ark_collier_regenpv_t4"
E["collier_reinitialisation_t1"         ] = "ark_collier_cdproc_t1"
E["collier_reinitialisation_t2"         ] = "ark_collier_cdproc_t2"
E["collier_reinitialisation_t3"         ] = "ark_collier_cdproc_t3"
E["collier_reinitialisation_t4"         ] = "ark_collier_cdproc_t4"
E["collier_renforce_t1"                 ] = "ark_collier_t1"
E["collier_renforce_t2"                 ] = "ark_collier_t2"
E["collier_renforce_t3"                 ] = "ark_collier_t3"
E["collier_renforce_t4"                 ] = "ark_collier_t4"
E["collier_resistance_critique_t1"      ] = "ark_collier_rescrit_t1"
E["collier_resistance_critique_t2"      ] = "ark_collier_rescrit_t2"
E["collier_resistance_critique_t3"      ] = "ark_collier_rescrit_t3"
E["collier_resistance_critique_t4"      ] = "ark_collier_rescrit_t4"
E["collier_resistance_ralentissement_t1"] = "ark_collier_slowres_t1"
E["collier_resistance_ralentissement_t2"] = "ark_collier_slowres_t2"
E["collier_resistance_ralentissement_t3"] = "ark_collier_slowres_t3"
E["collier_resistance_ralentissement_t4"] = "ark_collier_slowres_t4"
E["collier_vampirique_t1"               ] = "ark_collier_vamp_t1"
E["collier_vampirique_t2"               ] = "ark_collier_vamp_t2"
E["collier_vampirique_t3"               ] = "ark_collier_vamp_t3"
E["collier_vampirique_t4"               ] = "ark_collier_vamp_t4"
E["gants_t1"                            ] = "ark_gants_t1"
E["gants_t2"                            ] = "ark_gants_t2"
E["gants_t3"                            ] = "ark_gants_t3"
E["gants_t4"                            ] = "ark_gants_t4"
E["haut_armure_defensive_t1"            ] = "ark_hautarmure_t1"
E["haut_armure_defensive_t2"            ] = "ark_hautarmure_t2"
E["haut_armure_defensive_t3"            ] = "ark_hautarmure_t3"
E["haut_armure_defensive_t4"            ] = "ark_hautarmure_t4"
E["haut_jutsu_t1"                       ] = "ark_hautjutsu_t1"
E["haut_jutsu_t2"                       ] = "ark_hautjutsu_t2"
E["haut_jutsu_t3"                       ] = "ark_hautjutsu_t3"
E["haut_jutsu_t4"                       ] = "ark_hautjutsu_t4"
E["haut_vitalite_t1"                    ] = "ark_hautvie_t1"
E["haut_vitalite_t2"                    ] = "ark_hautvie_t2"
E["haut_vitalite_t3"                    ] = "ark_hautvie_t3"
E["haut_vitalite_t4"                    ] = "ark_hautvie_t4"
E["katana_t1"                           ] = "ark_katana_t1"
E["katana_t2"                           ] = "ark_katana_t2"
E["katana_t3"                           ] = "ark_katana_t3"
E["katana_t4"                           ] = "ark_katana_t4"

-- ── La phrase que le joueur lit quand un craft rate ────────────────────────
--
--  Elle nomme la ressource la plus rare effectivement perdue. « Le metal s'est
--  fissure » apres avoir perdu du titane, ca raconte l'echec ; « echec de la
--  fabrication » ne raconte rien.
ARK_CRAFT.RATE = ARK_CRAFT.RATE or {}
local F = ARK_CRAFT.RATE

F["ambre"                   ] = "L’ambre s’est brisé pendant le sertissage."
F["anneau_argent"           ] = "L’anneau d’argent s’est fissuré pendant l’infusion."
F["anneau_cuivre"           ] = "L’anneau de cuivre s’est tordu pendant le sertissage."
F["anneau_or"               ] = "L’anneau d’or s’est déformé sous l’énergie accumulée."
F["anneau_titane"           ] = "L’anneau de titane n’a pas accepté la liaison."
F["bois_traite"             ] = "Le bois traité s’est fendu sous la pression."
F["branche"                 ] = "La branche s’est brisée pendant l’assemblage."
F["corde_renforcee"         ] = "La corde renforcée s’est rompue au mauvais moment."
F["corde_vegetale"          ] = "La corde végétale a cédé sous la tension."
F["corne"                   ] = "La corne s’est fendue pendant le façonnage."
F["cristal"                 ] = "Le cristal s’est fissuré et son chakra s’est dissipé."
F["eclat_nocturne"          ] = "L’éclat nocturne est devenu instable avant de se dissiper."
F["fibre_tressee"           ] = "La fibre tressée s’est défaite pendant l’assemblage."
F["fibre_vegetale"          ] = "Les fibres se sont détachées pendant le tressage."
F["fleur_de_celerite"       ] = "La fleur de célérité s’est fanée durant l’assemblage."
F["fleur_nocturne"          ] = "La fleur nocturne a perdu son énergie."
F["herbe_medicinale"        ] = "Les propriétés de l’herbe médicinale se sont dissipées."
F["manche_renforce"         ] = "Le manche renforcé n’a pas supporté la tension."
F["obsidienne"              ] = "L’obsidienne s’est ébréchée pendant l’assemblage."
F["os"                      ] = "L’os s’est brisé pendant le travail."
F["piece_argent"            ] = "La pièce d’argent n’a pas supporté l’infusion de chakra."
F["piece_cuivre"            ] = "La pièce de cuivre s’est déformée sous la pression."
F["piece_fer"               ] = "La pièce de fer s’est fissurée pendant le travail."
F["piece_metallique"        ] = "La pièce métallique s’est déformée sous la pression."
F["piece_or"                ] = "La pièce d’or s’est déformée pendant le sertissage."
F["piece_titane"            ] = "Le titane a rejeté la liaison de chakra."
F["pierre"                  ] = "La pierre s’est fragmentée sous la pression."
F["pierre_taillee"          ] = "La pierre taillée s’est fendue pendant le sertissage."
F["plaque_osseuse"          ] = "La plaque osseuse s’est fissurée sous l’impact."
F["seve_brute"              ] = "La sève n’a pas réussi à maintenir l’assemblage."
F["spores_brutes"           ] = "Les spores se sont dispersées avant leur fixation."
F["support_bijou"           ] = "Le support du bijou a cédé pendant le sertissage."
F["tissu"                   ] = "Le tissu s’est déchiré pendant la manipulation."
F["tissu_renforce"          ] = "Les coutures du tissu renforcé ont lâché."
F["venin"                   ] = "Le venin a perdu sa concentration."

ARK_CRAFT.RATE_DEFAUT = "L’assemblage n’a pas résisté à l’amélioration."

