-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/sh_craft_catalogue.lua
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
--  ARK_CRAFT — LE CATALOGUE (PARTAGE)
--
--  FICHIER GENERE. Voir l'en-tete de sh_craft_ids.lua.
--
--  CE QUI EXISTE, PAS COMMENT ON LE FAIT. Le nom, l'icone, le poste, le palier :
--  de quoi ecrire « Katana T3 » a l'ecran. Les combinaisons, elles, vivent dans
--  `sh_craft_recipes.lua` — partage lui aussi depuis le 16 septembre 2026 : le
--  menu montre chaque recette, verrouillee ou non.
--
--  Il descend chez le client pour une seconde raison, moins visible : les deux
--  cotes doivent numeroter les recettes DANS LE MEME ORDRE. Le numero qui
--  voyage sur le fil se lit sur autant de bits qu'il y a de recettes ; deux
--  listes differentes, et c'est tout le protocole qui se decale d'un cran.
-- ============================================================================

ARK_CRAFT = ARK_CRAFT or {}
ARK_CRAFT.CATALOGUE = ARK_CRAFT.CATALOGUE or {}
local C = ARK_CRAFT.CATALOGUE

C["bois_traite"                           ] = { nom = "Bois traité", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/res/ark_atelier_bois_traite.png" }
C["fibre_tressee"                         ] = { nom = "Fibre tressée", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/res/ark_atelier_fibre_tressee.png" }
C["corde_vegetale"                        ] = { nom = "Corde végétale", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/res/ark_atelier_corde_vegetale.png" }
C["corde_renforcee"                       ] = { nom = "Corde renforcée", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Rare", icone = "ark_atelier/icons/res/ark_atelier_corde_renforcee.png" }
C["tissu"                                 ] = { nom = "Tissu", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/res/ark_atelier_tissu.png" }
C["tissu_renforce"                        ] = { nom = "Tissu renforcé", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Rare", icone = "ark_atelier/icons/res/ark_atelier_tissu_renforce.png" }
C["plaque_osseuse"                        ] = { nom = "Plaque osseuse", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/res/ark_atelier_plaque_osseuse.png" }
C["pierre_taillee"                        ] = { nom = "Pierre taillée", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/res/ark_atelier_pierre_taillee.png" }
C["manche_renforce"                       ] = { nom = "Manche renforcé", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Rare", icone = "ark_atelier/icons/res/ark_atelier_manche_renforce.png" }
C["support_bijou"                         ] = { nom = "Support de bijou", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Rare", icone = "ark_atelier/icons/res/ark_atelier_support_de_bijou.png" }
C["haut_jutsu_t1"                         ] = { nom = "Haut de jutsu T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_haut_de_jutsu_t1.png" }
C["haut_jutsu_t2"                         ] = { nom = "Haut de jutsu T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_haut_de_jutsu_t2.png" }
C["haut_jutsu_t3"                         ] = { nom = "Haut de jutsu T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_haut_de_jutsu_t3.png" }
C["haut_jutsu_t4"                         ] = { nom = "Haut de jutsu T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_haut_de_jutsu_t4.png" }
C["bas_jutsu_t1"                          ] = { nom = "Bas de jutsu T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_bas_de_jutsu_t1.png" }
C["bas_jutsu_t2"                          ] = { nom = "Bas de jutsu T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_bas_de_jutsu_t2.png" }
C["bas_jutsu_t3"                          ] = { nom = "Bas de jutsu T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_bas_de_jutsu_t3.png" }
C["bas_jutsu_t4"                          ] = { nom = "Bas de jutsu T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_bas_de_jutsu_t4.png" }
C["haut_vitalite_t1"                      ] = { nom = "Haut de vitalité T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_haut_de_vitalite_t1.png" }
C["haut_vitalite_t2"                      ] = { nom = "Haut de vitalité T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_haut_de_vitalite_t2.png" }
C["haut_vitalite_t3"                      ] = { nom = "Haut de vitalité T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_haut_de_vitalite_t3.png" }
C["haut_vitalite_t4"                      ] = { nom = "Haut de vitalité T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_haut_de_vitalite_t4.png" }
C["bas_vitalite_t1"                       ] = { nom = "Bas de vitalité T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_bas_de_vitalite_t1.png" }
C["bas_vitalite_t2"                       ] = { nom = "Bas de vitalité T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_bas_de_vitalite_t2.png" }
C["bas_vitalite_t3"                       ] = { nom = "Bas de vitalité T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_bas_de_vitalite_t3.png" }
C["bas_vitalite_t4"                       ] = { nom = "Bas de vitalité T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_bas_de_vitalite_t4.png" }
C["bottes_celerite_t1"                    ] = { nom = "Bottes de célérité T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_bottes_de_celerite_t1.png" }
C["bottes_celerite_t2"                    ] = { nom = "Bottes de célérité T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_bottes_de_celerite_t2.png" }
C["bottes_celerite_t3"                    ] = { nom = "Bottes de célérité T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_bottes_de_celerite_t3.png" }
C["bottes_celerite_t4"                    ] = { nom = "Bottes de célérité T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_bottes_de_celerite_t4.png" }
C["bottes_resistance_t1"                  ] = { nom = "Bottes de résistance T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_bottes_de_resistance_t1.png" }
C["bottes_resistance_t2"                  ] = { nom = "Bottes de résistance T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_bottes_de_resistance_t2.png" }
C["bottes_resistance_t3"                  ] = { nom = "Bottes de résistance T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_bottes_de_resistance_t3.png" }
C["bottes_resistance_t4"                  ] = { nom = "Bottes de résistance T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_bottes_de_resistance_t4.png" }
C["gants_t1"                              ] = { nom = "Gants renforcés T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_gants_renforces_t1.png" }
C["gants_t2"                              ] = { nom = "Gants renforcés T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_gants_renforces_t2.png" }
C["gants_t3"                              ] = { nom = "Gants renforcés T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_gants_renforces_t3.png" }
C["gants_t4"                              ] = { nom = "Gants renforcés T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_gants_renforces_t4.png" }
C["bague_t1"                              ] = { nom = "Bague T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_bague_t1.png" }
C["bague_t2"                              ] = { nom = "Bague T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_bague_t2.png" }
C["bague_t3"                              ] = { nom = "Bague T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_bague_t3.png" }
C["bague_t4"                              ] = { nom = "Bague T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_bague_t4.png" }
C["collier_renforce_t1"                   ] = { nom = "Collier renforcé T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_collier_renforce_t1.png" }
C["collier_renforce_t2"                   ] = { nom = "Collier renforcé T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_collier_renforce_t2.png" }
C["collier_renforce_t3"                   ] = { nom = "Collier renforcé T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_collier_renforce_t3.png" }
C["collier_renforce_t4"                   ] = { nom = "Collier renforcé T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_collier_renforce_t4.png" }
C["collier_vampirique_t1"                 ] = { nom = "Collier vampirique T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_collier_vampirique_t1.png" }
C["collier_vampirique_t2"                 ] = { nom = "Collier vampirique T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_collier_vampirique_t2.png" }
C["collier_vampirique_t3"                 ] = { nom = "Collier vampirique T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_collier_vampirique_t3.png" }
C["collier_vampirique_t4"                 ] = { nom = "Collier vampirique T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_collier_vampirique_t4.png" }
C["collier_maitre_soigneur_t1"            ] = { nom = "Collier du maître-soigneur T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_collier_maitre_soigneur_t1.png" }
C["collier_maitre_soigneur_t2"            ] = { nom = "Collier du maître-soigneur T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_collier_maitre_soigneur_t2.png" }
C["collier_maitre_soigneur_t3"            ] = { nom = "Collier du maître-soigneur T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_collier_maitre_soigneur_t3.png" }
C["collier_maitre_soigneur_t4"            ] = { nom = "Collier du maître-soigneur T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_collier_maitre_soigneur_t4.png" }
C["collier_penetration_armure_t1"         ] = { nom = "Collier de pénétration d’armure T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_collier_penetration_armure_t1.png" }
C["collier_penetration_armure_t2"         ] = { nom = "Collier de pénétration d’armure T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_collier_penetration_armure_t2.png" }
C["collier_penetration_armure_t3"         ] = { nom = "Collier de pénétration d’armure T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_collier_penetration_armure_t3.png" }
C["collier_penetration_armure_t4"         ] = { nom = "Collier de pénétration d’armure T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_collier_penetration_armure_t4.png" }
C["collier_penetration_jutsu_t1"          ] = { nom = "Collier de pénétration jutsu T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_collier_penetration_jutsu_t1.png" }
C["collier_penetration_jutsu_t2"          ] = { nom = "Collier de pénétration jutsu T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_collier_penetration_jutsu_t2.png" }
C["collier_penetration_jutsu_t3"          ] = { nom = "Collier de pénétration jutsu T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_collier_penetration_jutsu_t3.png" }
C["collier_penetration_jutsu_t4"          ] = { nom = "Collier de pénétration jutsu T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_collier_penetration_jutsu_t4.png" }
C["collier_esquive_t1"                    ] = { nom = "Collier d’esquive T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_collier_esquive_t1.png" }
C["collier_esquive_t2"                    ] = { nom = "Collier d’esquive T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_collier_esquive_t2.png" }
C["collier_esquive_t3"                    ] = { nom = "Collier d’esquive T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_collier_esquive_t3.png" }
C["collier_esquive_t4"                    ] = { nom = "Collier d’esquive T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_collier_esquive_t4.png" }
C["collier_precision_t1"                  ] = { nom = "Collier de précision T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_collier_precision_t1.png" }
C["collier_precision_t2"                  ] = { nom = "Collier de précision T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_collier_precision_t2.png" }
C["collier_precision_t3"                  ] = { nom = "Collier de précision T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_collier_precision_t3.png" }
C["collier_precision_t4"                  ] = { nom = "Collier de précision T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_collier_precision_t4.png" }
C["collier_execution_t1"                  ] = { nom = "Collier d’exécution T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_collier_execution_t1.png" }
C["collier_execution_t2"                  ] = { nom = "Collier d’exécution T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_collier_execution_t2.png" }
C["collier_execution_t3"                  ] = { nom = "Collier d’exécution T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_collier_execution_t3.png" }
C["collier_execution_t4"                  ] = { nom = "Collier d’exécution T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_collier_execution_t4.png" }
C["collier_regen_vitale_t1"               ] = { nom = "Collier de régénération vitale T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_collier_regeneration_vitale_t1.png" }
C["collier_regen_vitale_t2"               ] = { nom = "Collier de régénération vitale T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_collier_regeneration_vitale_t2.png" }
C["collier_regen_vitale_t3"               ] = { nom = "Collier de régénération vitale T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_collier_regeneration_vitale_t3.png" }
C["collier_regen_vitale_t4"               ] = { nom = "Collier de régénération vitale T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_collier_regeneration_vitale_t4.png" }
C["collier_regen_chakra_t1"               ] = { nom = "Collier de régénération de chakra T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_collier_regeneration_chakra_t1.png" }
C["collier_regen_chakra_t2"               ] = { nom = "Collier de régénération de chakra T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_collier_regeneration_chakra_t2.png" }
C["collier_regen_chakra_t3"               ] = { nom = "Collier de régénération de chakra T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_collier_regeneration_chakra_t3.png" }
C["collier_regen_chakra_t4"               ] = { nom = "Collier de régénération de chakra T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_collier_regeneration_chakra_t4.png" }
C["collier_resistance_critique_t1"        ] = { nom = "Collier de résistance critique T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_collier_resistance_critique_t1.png" }
C["collier_resistance_critique_t2"        ] = { nom = "Collier de résistance critique T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_collier_resistance_critique_t2.png" }
C["collier_resistance_critique_t3"        ] = { nom = "Collier de résistance critique T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_collier_resistance_critique_t3.png" }
C["collier_resistance_critique_t4"        ] = { nom = "Collier de résistance critique T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_collier_resistance_critique_t4.png" }
C["collier_reinitialisation_t1"           ] = { nom = "Collier de réinitialisation T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_collier_reinitialisation_t1.png" }
C["collier_reinitialisation_t2"           ] = { nom = "Collier de réinitialisation T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_collier_reinitialisation_t2.png" }
C["collier_reinitialisation_t3"           ] = { nom = "Collier de réinitialisation T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_collier_reinitialisation_t3.png" }
C["collier_reinitialisation_t4"           ] = { nom = "Collier de réinitialisation T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_collier_reinitialisation_t4.png" }
C["collier_incantation_t1"                ] = { nom = "Collier d’incantation T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_collier_incantation_t1.png" }
C["collier_incantation_t2"                ] = { nom = "Collier d’incantation T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_collier_incantation_t2.png" }
C["collier_incantation_t3"                ] = { nom = "Collier d’incantation T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_collier_incantation_t3.png" }
C["collier_incantation_t4"                ] = { nom = "Collier d’incantation T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_collier_incantation_t4.png" }
C["collier_resistance_ralentissement_t1"  ] = { nom = "Collier de résistance au ralentissement T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_collier_resistance_ralentissement_t1.png" }
C["collier_resistance_ralentissement_t2"  ] = { nom = "Collier de résistance au ralentissement T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_collier_resistance_ralentissement_t2.png" }
C["collier_resistance_ralentissement_t3"  ] = { nom = "Collier de résistance au ralentissement T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_collier_resistance_ralentissement_t3.png" }
C["collier_resistance_ralentissement_t4"  ] = { nom = "Collier de résistance au ralentissement T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_collier_resistance_ralentissement_t4.png" }
C["collier_efficacite_chakra_t1"          ] = { nom = "Collier d’efficacité du chakra T1", poste = "atelier", mode = "fabrication", palier = 1, rarete = "Commun", icone = "ark_atelier/icons/equip/ark_atelier_collier_efficacite_chakra_t1.png" }
C["collier_efficacite_chakra_t2"          ] = { nom = "Collier d’efficacité du chakra T2", poste = "atelier", mode = "amelioration", palier = 2, rarete = "Rare", icone = "ark_atelier/icons/equip/ark_atelier_collier_efficacite_chakra_t2.png" }
C["collier_efficacite_chakra_t3"          ] = { nom = "Collier d’efficacité du chakra T3", poste = "atelier", mode = "amelioration", palier = 3, rarete = "Épique", icone = "ark_atelier/icons/equip/ark_atelier_collier_efficacite_chakra_t3.png" }
C["collier_efficacite_chakra_t4"          ] = { nom = "Collier d’efficacité du chakra T4", poste = "atelier", mode = "amelioration", palier = 4, rarete = "Légendaire", icone = "ark_atelier/icons/equip/ark_atelier_collier_efficacite_chakra_t4.png" }
C["bronze_renforce"                       ] = { nom = "Bronze renforcé", poste = "forge", mode = "fabrication", icone = "ark_forge/icons/ark_forge_bronze_renforce.png" }
C["acier_renforce"                        ] = { nom = "Acier renforcé", poste = "forge", mode = "fabrication", icone = "ark_forge/icons/ark_forge_acier_renforce.png" }
C["acier_argente"                         ] = { nom = "Acier argenté", poste = "forge", mode = "fabrication", icone = "ark_forge/icons/ark_forge_acier_argente.png" }
C["titane_noir"                           ] = { nom = "Titane noir", poste = "forge", mode = "fabrication", icone = "ark_forge/icons/ark_forge_titane_noir.png" }
C["electrum"                              ] = { nom = "Électrum", poste = "forge", mode = "fabrication", icone = "ark_forge/icons/ark_forge_electrum.png" }
C["piece_metallique"                      ] = { nom = "Pièce métallique", poste = "forge", mode = "fabrication", icone = "ark_forge/icons/ark_forge_piece_metallique.png" }
C["piece_cuivre"                          ] = { nom = "Pièce de cuivre", poste = "forge", mode = "fabrication", icone = "ark_forge/icons/ark_forge_piece_de_cuivre.png" }
C["piece_fer"                             ] = { nom = "Pièce de fer", poste = "forge", mode = "fabrication", icone = "ark_forge/icons/ark_forge_piece_de_fer.png" }
C["piece_argent"                          ] = { nom = "Pièce d’argent", poste = "forge", mode = "fabrication", icone = "ark_forge/icons/ark_forge_piece_d_argent.png" }
C["piece_or"                              ] = { nom = "Pièce d’or", poste = "forge", mode = "fabrication", icone = "ark_forge/icons/ark_forge_piece_d_or.png" }
C["piece_titane"                          ] = { nom = "Pièce de titane", poste = "forge", mode = "fabrication", icone = "ark_forge/icons/ark_forge_piece_de_titane.png" }
C["anneau_cuivre"                         ] = { nom = "Anneau de cuivre", poste = "forge", mode = "fabrication", icone = "ark_forge/icons/ark_forge_anneau_de_cuivre.png" }
C["anneau_argent"                         ] = { nom = "Anneau d’argent", poste = "forge", mode = "fabrication", icone = "ark_forge/icons/ark_forge_anneau_d_argent.png" }
C["anneau_or"                             ] = { nom = "Anneau d’or", poste = "forge", mode = "fabrication", icone = "ark_forge/icons/ark_forge_anneau_d_or.png" }
C["anneau_titane"                         ] = { nom = "Anneau de titane", poste = "forge", mode = "fabrication", icone = "ark_forge/icons/ark_forge_anneau_de_titane.png" }
C["ebauche_de_lame"                       ] = { nom = "Ébauche de lame", poste = "forge", mode = "fabrication", icone = "ark_forge/icons/ark_forge_ebauche_de_lame.png" }
C["plaque_armure"                         ] = { nom = "Plaque d’armure", poste = "forge", mode = "fabrication", icone = "ark_forge/icons/ark_forge_plaque_armure.png" }
C["katana_t1"                             ] = { nom = "Katana T1", poste = "forge", mode = "fabrication", palier = 1, icone = "ark_forge/icons/ark_forge_katana_t1.png" }
C["katana_t2"                             ] = { nom = "Katana T2", poste = "forge", mode = "amelioration", palier = 2, icone = "ark_forge/icons/ark_forge_katana_t2.png" }
C["katana_t3"                             ] = { nom = "Katana T3", poste = "forge", mode = "amelioration", palier = 3, icone = "ark_forge/icons/ark_forge_katana_t3.png" }
C["katana_t4"                             ] = { nom = "Katana T4", poste = "forge", mode = "amelioration", palier = 4, icone = "ark_forge/icons/ark_forge_katana_t4.png" }
C["haut_armure_defensive_t1"              ] = { nom = "Haut d’armure défensive T1", poste = "forge", mode = "fabrication", palier = 1, icone = "ark_forge/icons/ark_forge_haut_armure_defensive_t1.png" }
C["haut_armure_defensive_t2"              ] = { nom = "Haut d’armure défensive T2", poste = "forge", mode = "amelioration", palier = 2, icone = "ark_forge/icons/ark_forge_haut_armure_defensive_t2.png" }
C["haut_armure_defensive_t3"              ] = { nom = "Haut d’armure défensive T3", poste = "forge", mode = "amelioration", palier = 3, icone = "ark_forge/icons/ark_forge_haut_armure_defensive_t3.png" }
C["haut_armure_defensive_t4"              ] = { nom = "Haut d’armure défensive T4", poste = "forge", mode = "amelioration", palier = 4, icone = "ark_forge/icons/ark_forge_haut_armure_defensive_t4.png" }
C["bas_armure_defensive_t1"               ] = { nom = "Bas d’armure défensive T1", poste = "forge", mode = "fabrication", palier = 1, icone = "ark_forge/icons/ark_forge_bas_armure_defensive_t1.png" }
C["bas_armure_defensive_t2"               ] = { nom = "Bas d’armure défensive T2", poste = "forge", mode = "amelioration", palier = 2, icone = "ark_forge/icons/ark_forge_bas_armure_defensive_t2.png" }
C["bas_armure_defensive_t3"               ] = { nom = "Bas d’armure défensive T3", poste = "forge", mode = "amelioration", palier = 3, icone = "ark_forge/icons/ark_forge_bas_armure_defensive_t3.png" }
C["bas_armure_defensive_t4"               ] = { nom = "Bas d’armure défensive T4", poste = "forge", mode = "amelioration", palier = 4, icone = "ark_forge/icons/ark_forge_bas_armure_defensive_t4.png" }
C["resine_vegetale"                       ] = { nom = "Résine végétale", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_resine_vegetale.png" }
C["poudre_de_corne"                       ] = { nom = "Poudre de corne", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_poudre_de_corne.png" }
C["extrait_medicinal"                     ] = { nom = "Extrait médicinal", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_extrait_medicinal.png" }
C["spores_lumineuses"                     ] = { nom = "Spores lumineuses", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_spores_lumineuses.png" }
C["toxine_concentree"                     ] = { nom = "Toxine concentrée", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_toxine_concentree.png" }
C["essence_de_celerite"                   ] = { nom = "Essence de célérité", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_essence_de_celerite.png" }
C["encre_de_chakra"                       ] = { nom = "Encre de chakra", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_encre_de_chakra.png" }
C["cristal_focalise"                      ] = { nom = "Cristal focalisé", poste = "alchimie", mode = "fabrication", icone = "ark_forge/icons/ark_forge_cristal_focalise.png" }
C["encre_nocturne"                        ] = { nom = "Encre nocturne", poste = "alchimie", mode = "fabrication", icone = "ark_forge/icons/ark_forge_encre_nocturne.png" }
C["coeur_nocturne"                        ] = { nom = "Cœur nocturne", poste = "alchimie", mode = "fabrication", icone = "ark_forge/icons/ark_forge_coeur_nocturne.png" }
C["catalyseur_vital"                      ] = { nom = "Catalyseur vital", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_catalyseur_vital.png" }
C["baume_purificateur"                    ] = { nom = "Baume purificateur", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_baume_purificateur.png" }
C["potion_soin_mineure"                   ] = { nom = "Potion de soin mineure", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_potion_soin_mineure.png" }
C["potion_soin_superieure"                ] = { nom = "Potion de soin supérieure", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_potion_soin_superieure.png" }
C["potion_chakra_mineure"                 ] = { nom = "Potion de chakra mineure", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_potion_chakra_mineure.png" }
C["potion_chakra_superieure"              ] = { nom = "Potion de chakra supérieure", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_potion_chakra_superieure.png" }
C["antidote"                              ] = { nom = "Antidote", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_antidote.png" }
C["potion_purificatrice"                  ] = { nom = "Potion purificatrice", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_potion_purificatrice.png" }
C["tonique_de_celerite"                   ] = { nom = "Tonique de célérité", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_tonique_de_celerite.png" }
C["potion_de_vision_nocturne"             ] = { nom = "Potion de vision nocturne", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_potion_de_vision_nocturne.png" }
C["fiole_empoisonnee"                     ] = { nom = "Fiole empoisonnée", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_fiole_empoisonnee.png" }
C["poison_nocturne"                       ] = { nom = "Poison nocturne", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_poison_nocturne.png" }
C["elixir_de_fortification"               ] = { nom = "Élixir de fortification", poste = "alchimie", mode = "fabrication", icone = "ark_alchimie/icons/ark_alch_elixir_de_fortification.png" }
C["huile_de_forge"                        ] = { nom = "Huile de forge", poste = "alchimie", mode = "fabrication", icone = "ark_forge/icons/ark_forge_huile_de_forge.png" }

-- Ce qu'on sait faire sans l'avoir cherche. Tout le reste se decouvre en
-- essayant : une recette jamais reussie s'affiche « ???? ».
-- LES RECETTES CONNUES AU DEPART.
--
-- QUATRE, ET TOUTES D'ATELIER. Un personnage neuf n'a pas encore choisi son
-- metier : lui offrir des recettes de Forge et d'Alchimie, c'est lui donner
-- gratuitement le debut de deux metiers qu'il n'exerce pas — et remplir ses
-- ecrans de lignes qu'il ne peut pas utiliser.
--
-- Les huit retirees etaient trois recettes de Forge (acier_renforce,
-- bronze_renforce, piece_metallique) et cinq d'Alchimie (essence_de_celerite,
-- extrait_medicinal, poudre_de_corne, resine_vegetale, toxine_concentree).
--
-- LA LISTE DE DEPART A DEMENAGE. Elle depend desormais du METIER, et vit
-- dans `sv_craft_depart.lua`, cote serveur uniquement : le client n'a pas a
-- tenir une seconde liste, il affiche ce que le serveur lui confirme.

-- Les onglets de l'ecran d'alchimie. De l'affichage pur : quel objet apparait
-- sous quel onglet. Rien ici ne dit comment fabriquer quoi que ce soit.
ARK_CRAFT.FILTRES = ARK_CRAFT.FILTRES or {}
ARK_CRAFT.FILTRES.alchimie = {
  { id = "ressources", label = "Ressources", icone = "ark_alch_filtre_ressources", objets = {  } },
  { id = "recettes_connues", label = "Recettes", icone = "ark_alch_filtre_recettes_connues", objets = {  } },
  { id = "preparations", label = "Préparations", icone = "ark_alch_filtre_preparations", objets = { "resine_vegetale", "poudre_de_corne", "extrait_medicinal", "spores_lumineuses", "toxine_concentree", "essence_de_celerite", "encre_de_chakra", "cristal_focalise", "encre_nocturne", "coeur_nocturne", "catalyseur_vital", "baume_purificateur" } },
  { id = "soins", label = "Soins", icone = "ark_alch_filtre_soins", objets = { "extrait_medicinal", "baume_purificateur", "potion_soin_mineure", "potion_soin_superieure", "antidote", "potion_purificatrice" } },
  { id = "chakra", label = "Chakra", icone = "ark_alch_filtre_chakra", objets = { "encre_de_chakra", "spores_lumineuses", "cristal_focalise", "potion_chakra_mineure", "potion_chakra_superieure" } },
  { id = "stimulants", label = "Stimulants", icone = "ark_alch_filtre_stimulants", objets = { "essence_de_celerite", "tonique_de_celerite", "potion_de_vision_nocturne", "elixir_de_fortification", "huile_de_forge" } },
  { id = "poisons", label = "Poisons", icone = "ark_alch_filtre_poisons", objets = { "toxine_concentree", "encre_nocturne", "fiole_empoisonnee", "poison_nocturne" } },
  { id = "catalyseurs", label = "Catalyseurs", icone = "ark_alch_filtre_catalyseurs", objets = { "spores_lumineuses", "cristal_focalise", "coeur_nocturne", "catalyseur_vital" } },
}

