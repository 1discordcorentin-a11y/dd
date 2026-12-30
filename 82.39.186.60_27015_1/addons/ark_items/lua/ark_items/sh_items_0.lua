-- oink.industries
-- lua source: addons/ark_items/lua/ark_items/sh_items.lua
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

-- Vrai si ce fichier a deja tourne : c'est alors un rechargement (deploiement a
-- chaud, ou seconde inclusion cote client). Voir plus bas.
local RECHARGEMENT = ARK_ITEMS_FICHES_POSEES == true

local FICHES = {
    ["ark_medicament_medical"] = {
        name = "Meth Labo 99%",
        description = "Un pochon préparé au laboratoire.",
        model = "models/props_lab/jar01b.mdl",
        icon = "ark_items/medical/medicament_medical",
        weight = 0.05, rarity = "commun", stackable = true, consommable = true,
        OnUse = function(ply)
            if not SERVER or not ARK_DEPENDANCE or not ARK_DEPENDANCE.Take then return false end
            return ARK_DEPENDANCE.Take(ply)
        end,
    },
    -- Antidote : met fin a la dependance (ARK_DEPENDANCE.Cure). Refuse, donc non
    -- consomme, si le personnage n est pas sous traitement. Pas d icone : le sac
    -- rend le modele (fiole verte).
    ["ark_antidote_medical"] = {
        name = "Antidote",
        description = "Un sérum qui purge l'organisme. Met fin au traitement et à la dépendance.",
        model = "models/healthvial.mdl",
        weight = 0.05, rarity = "rare", stackable = true, consommable = true,
        OnUse = function(ply)
            if not SERVER or not ARK_DEPENDANCE or not ARK_DEPENDANCE.Cure then return false end
            return ARK_DEPENDANCE.Cure(ply)
        end,
    },

    ["ark_carte_labo_1"] = {
        name = "Carte médicale de Konoha — Niveau 1",
        description = "Accès de niveau 1 à l'hôpital et au laboratoire de Konoha. Gardez cette carte dans votre sac et utilisez le bouton de la porte.",
        model = "models/props_lab/clipboard.mdl", icon = "ark_items/cartes/ark_carte_labo_1",
        weight = 0.05, rarity = "commun", stackable = true, consommable = false,
    },
    ["ark_carte_labo_2"] = {
        name = "Carte médicale de Konoha — Niveau 2",
        description = "Accès aux niveaux 1 et 2 de l'hôpital et du laboratoire de Konoha. La carte reste dans votre sac après utilisation.",
        model = "models/props_lab/clipboard.mdl", icon = "ark_items/cartes/ark_carte_labo_2",
        weight = 0.05, rarity = "rare", stackable = true, consommable = false,
    },
    ["ark_carte_labo_3"] = {
        name = "Carte médicale de Konoha — Niveau 3",
        description = "Accès aux niveaux 1, 2 et 3 de l'hôpital et du laboratoire de Konoha. La carte reste dans votre sac après utilisation.",
        model = "models/props_lab/clipboard.mdl", icon = "ark_items/cartes/ark_carte_labo_3",
        weight = 0.05, rarity = "epique", stackable = true, consommable = false,
    },

    ["ark_carte_labo_kiri_1"] = {
        name = "Carte médicale de Kiri — Niveau 1",
        description = "Accès de niveau 1 à l'hôpital et au laboratoire de Kiri uniquement. Gardez cette carte dans votre sac et utilisez le bouton de la porte.",
        model = "models/props_lab/clipboard.mdl", icon = "ark_items/cartes/ark_carte_labo_1",
        weight = 0.05, rarity = "commun", stackable = true, consommable = false,
    },
    ["ark_carte_labo_kiri_2"] = {
        name = "Carte médicale de Kiri — Niveau 2",
        description = "Accès aux niveaux 1 et 2 de l'hôpital et du laboratoire de Kiri uniquement. La carte reste dans votre sac après utilisation.",
        model = "models/props_lab/clipboard.mdl", icon = "ark_items/cartes/ark_carte_labo_2",
        weight = 0.05, rarity = "rare", stackable = true, consommable = false,
    },
    ["ark_carte_labo_kiri_3"] = {
        name = "Carte médicale de Kiri — Niveau 3",
        description = "Accès aux niveaux 1, 2 et 3 de l'hôpital et du laboratoire de Kiri uniquement. La carte reste dans votre sac après utilisation.",
        model = "models/props_lab/clipboard.mdl", icon = "ark_items/cartes/ark_carte_labo_3",
        weight = 0.05, rarity = "epique", stackable = true, consommable = false,
    },

    ["ark_bague_t1"] = {
        name = "Bague T1",
        icon = "ark_atelier/icons/equip/ark_atelier_bague_t1",
        description = "Une simple bague en fer.",
        weight = 0.2, rarity = "commun", equipable = "bague",
        stackable = false, consommable = false,
        price = 1200,
        stats = {
            CRIT_DAMAGE_PERCENT = 5,
            CRIT_CHANCE = 5
        }
    },
    ["ark_bague_t2"] = {
        name = "Bague T2",
        icon = "ark_atelier/icons/equip/ark_atelier_bague_t2",
        description = "Une bague en argent.",
        weight = 0.3, rarity = "rare", equipable = "bague",
        stackable = false, consommable = false,
        price = 4500,
        stats = {
            CRIT_DAMAGE_PERCENT = 10,
            CRIT_CHANCE = 7
        }
    },
    ["ark_bague_t3"] = {
        name = "Bague T3",
        icon = "ark_atelier/icons/equip/ark_atelier_bague_t3",
        description = "Une bague enchantée.",
        weight = 0.4, rarity = "epique", equipable = "bague",
        stackable = false, consommable = false,
        price = 12000,
        stats = {
            CRIT_DAMAGE_PERCENT = 20,
            CRIT_CHANCE = 13
        }
    },
    ["ark_bague_t4"] = {
        name = "Bague T4",
        icon = "ark_atelier/icons/equip/ark_atelier_bague_t4",
        description = "Une bague légendaire aux pouvoirs anciens.",
        weight = 0.5, rarity = "legendaire", equipable = "bague",
        stackable = false, consommable = false,
        price = 45000,
        stats = {
            CRIT_DAMAGE_PERCENT = 35,
            CRIT_CHANCE = 20
        }
    },

    ["ark_basarmure_t1"] = {
        name = "Bas d'armure T1",
        description = "Protège légèrement les jambes.",
        weight = 1.0, rarity = "commun", equipable = "bas",
        stackable = false, consommable = false,
        price = 1000,
        stats = {
            ARMOR = 15
        }
    },
    ["ark_basarmure_t2"] = {
        name = "Bas d'armure T2",
        description = "Offre une meilleure résistance.",
        weight = 1.2, rarity = "rare", equipable = "bas",
        stackable = false, consommable = false,
        price = 3500,
        stats = {
            ARMOR = 30
        }
    },
    ["ark_basarmure_t3"] = {
        name = "Bas d'armure T3",
        description = "Armure renforcée pour les jambes.",
        weight = 1.4, rarity = "epique", equipable = "bas",
        stackable = false, consommable = false,
        price = 10000,
        stats = {
            ARMOR = 45
        }
    },
    ["ark_basarmure_t4"] = {
        name = "Bas d'armure T4",
        description = "Armure légendaire pour jambes.",
        weight = 1.6, rarity = "legendaire", equipable = "bas",
        stackable = false, consommable = false,
        price = 35000,
        stats = {
            ARMOR = 55
        }
    },

    ["ark_basjutsu_t1"] = {
        name = "Bas de jutsu T1",
        icon = "ark_atelier/icons/equip/ark_atelier_bas_de_jutsu_t1",
        description = "Resistance Faible au Jutsu.",
        weight = 0.8, rarity = "commun", equipable = "bas",
        stackable = false, consommable = false,
        price = 1000,
        stats = {
            CHAKRA_POWER = 10
        }
    },
    ["ark_basjutsu_t2"] = {
        name = "Bas de jutsu T2",
        icon = "ark_atelier/icons/equip/ark_atelier_bas_de_jutsu_t2",
        description = "Resistance Moyenne au Jutsu.",
        weight = 1.0, rarity = "rare", equipable = "bas",
        stackable = false, consommable = false,
        price = 3500,
        stats = {
            CHAKRA_POWER = 25
        }
    },
    ["ark_basjutsu_t3"] = {
        name = "Bas de jutsu T3",
        icon = "ark_atelier/icons/equip/ark_atelier_bas_de_jutsu_t3",
        description = "Resistance Puissante au Jutsu.",
        weight = 1.2, rarity = "epique", equipable = "bas",
        stackable = false, consommable = false,
        price = 10000,
        stats = {
            CHAKRA_POWER = 55
        }
    },
    ["ark_basjutsu_t4"] = {
        name = "Bas de jutsu T4",
        icon = "ark_atelier/icons/equip/ark_atelier_bas_de_jutsu_t4",
        description = "Resistance Surpuissante au Jutsu.",
        weight = 1.4, rarity = "legendaire", equipable = "bas",
        stackable = false, consommable = false,
        price = 35000,
        stats = {
            CHAKRA_POWER = 70
        }
    },

    ["ark_basvie_t1"] = {
        name = "Bas de vitalité T1",
        icon = "ark_atelier/icons/equip/ark_atelier_bas_de_vitalite_t1",
        description = "Offre un léger confort vital.",
        weight = 0.9, rarity = "commun", equipable = "bas",
        stackable = false, consommable = false,
        price = 1000,
        stats = {
            VITALITY = 50
        }
    },
    ["ark_basvie_t2"] = {
        name = "Bas de vitalité T2",
        icon = "ark_atelier/icons/equip/ark_atelier_bas_de_vitalite_t2",
        description = "Renforce la vitalité.",
        weight = 1.1, rarity = "rare", equipable = "bas",
        stackable = false, consommable = false,
        price = 3500,
        stats = {
            VITALITY = 100
        }
    },
    ["ark_basvie_t3"] = {
        name = "Bas de vitalité T3",
        icon = "ark_atelier/icons/equip/ark_atelier_bas_de_vitalite_t3",
        description = "Augmente considérablement la vie.",
        weight = 1.3, rarity = "epique", equipable = "bas",
        stackable = false, consommable = false,
        price = 10000,
        stats = {
            VITALITY = 150
        }
    },
    ["ark_basvie_t4"] = {
        name = "Bas de vitalité T4",
        icon = "ark_atelier/icons/equip/ark_atelier_bas_de_vitalite_t4",
        description = "Confère une vitalité légendaire.",
        weight = 1.5, rarity = "legendaire", equipable = "bas",
        stackable = false, consommable = false,
        price = 35000,
        stats = {
            VITALITY = 200
        }
    },

    ["ark_bottescc_t1"] = {
        name = "Bottes de résistance T1",
        icon = "ark_atelier/icons/equip/ark_atelier_bottes_de_resistance_t1",
        description = "Réduit légèrement les effets de contrôle.",
        weight = 1.0, rarity = "commun", equipable = "bottes",
        stackable = false, consommable = false,
        price = 1000,
        stats = {
            TENACITY = 15
        }
    },
    ["ark_bottescc_t2"] = {
        name = "Bottes de résistance T2",
        icon = "ark_atelier/icons/equip/ark_atelier_bottes_de_resistance_t2",
        description = "Réduit modérément les contrôles.",
        weight = 1.2, rarity = "rare", equipable = "bottes",
        stackable = false, consommable = false,
        price = 3500,
        stats = {
            TENACITY = 30
        }
    },
    ["ark_bottescc_t3"] = {
        name = "Bottes de résistance T3",
        icon = "ark_atelier/icons/equip/ark_atelier_bottes_de_resistance_t3",
        description = "Protège efficacement contre les contrôles.",
        weight = 1.4, rarity = "epique", equipable = "bottes",
        stackable = false, consommable = false,
        price = 10000,
        stats = {
            TENACITY = 50
        }
    },
    ["ark_bottescc_t4"] = {
        name = "Bottes de résistance T4",
        icon = "ark_atelier/icons/equip/ark_atelier_bottes_de_resistance_t4",
        description = "Immunité quasi totale aux contrôles.",
        weight = 1.6, rarity = "legendaire", equipable = "bottes",
        stackable = false, consommable = false,
        price = 35000,
        stats = {
            TENACITY = 70,
        }
    },
    ["ark_bottesspeed_t1"] = {
        name = "Bottes de célérité T1",
        icon = "ark_atelier/icons/equip/ark_atelier_bottes_de_celerite_t1",
        description = "Accélèrent légèrement le pas.",
        weight = 0.8, rarity = "commun", equipable = "bottes",
        stackable = false, consommable = false,
        price = 1200,
        stats = {
            SPEED = 15
        }
    },
    ["ark_bottesspeed_t2"] = {
        name = "Bottes de célérité T2",
        icon = "ark_atelier/icons/equip/ark_atelier_bottes_de_celerite_t2",
        description = "Augmentent la rapidité.",
        weight = 1.0, rarity = "rare", equipable = "bottes",
        stackable = false, consommable = false,
        price = 4000,
        stats = {
            SPEED = 30
        }
    },
    ["ark_bottesspeed_t3"] = {
        name = "Bottes de célérité T3",
        icon = "ark_atelier/icons/equip/ark_atelier_bottes_de_celerite_t3",
        description = "Accélèrent grandement les déplacements.",
        weight = 1.2, rarity = "epique", equipable = "bottes",
        stackable = false, consommable = false,
        price = 11000,
        stats = {
            SPEED = 45
        }
    },
    ["ark_bottesspeed_t4"] = {
        name = "Bottes de célérité T4",
        icon = "ark_atelier/icons/equip/ark_atelier_bottes_de_celerite_t4",
        description = "Confèrent une vitesse légendaire.",
        weight = 1.4, rarity = "legendaire", equipable = "bottes",
        stackable = false, consommable = false,
        price = 40000,
        stats = {
            SPEED = 60
        }
    },

    ["ark_collier_t1"] = {
        name = "Collier renforcé T1",
        icon = "ark_atelier/icons/equip/ark_atelier_collier_renforce_t1",
        description = "Un collier simple.",
        weight = 0.3, rarity = "commun", equipable = "collier",
        stackable = false, consommable = false,
        price = 800,
        stats = {
            CHAKRA = 50
        }
    },
    ["ark_collier_t2"] = {
        name = "Collier renforcé T2",
        icon = "ark_atelier/icons/equip/ark_atelier_collier_renforce_t2",
        description = "Collier en perles fines.",
        weight = 0.4, rarity = "rare", equipable = "collier",
        stackable = false, consommable = false,
        price = 3000,
        stats = {
            CHAKRA = 60
        }
    },
    ["ark_collier_t3"] = {
        name = "Collier renforcé T3",
        icon = "ark_atelier/icons/equip/ark_atelier_collier_renforce_t3",
        description = "Collier précieux.",
        weight = 0.5, rarity = "epique", equipable = "collier",
        stackable = false, consommable = false,
        price = 9000,
        stats = {
            CHAKRA = 70
        }
    },
    ["ark_collier_t4"] = {
        name = "Collier renforcé T4",
        icon = "ark_atelier/icons/equip/ark_atelier_collier_renforce_t4",
        description = "Collier sacré légendaire.",
        weight = 0.6, rarity = "legendaire", equipable = "collier",
        stackable = false, consommable = false,
        price = 30000,
        stats = {
            CHAKRA = 100
        }
    },

    -- ── Gemmes de nature ────────────────────────────────────────────────────
    -- Colliers légendaires, portables à TOUT grade : l'id ne finit pas par
    -- "_tN", donc ARK_GetItemTier renvoie nil et ARK_CanEquipTier passe.
    -- Chaque gemme renforce sa nature et ouvre une faiblesse sur une autre.
    -- Les stats NATURE_* sont résolues par ARK_NATURE au moment du coup ;
    -- toutes les valeurs sont modifiables dans le panneau d'équilibrage
    -- (clés equip_<id>_<STAT>_lv1).
    -- Distribution staff uniquement -> price = 0, aucun shop ne les référence.

    ["ark_gemme_suiton"] = {
        name = "Gemme de Suiton",
        description = "Gemme d'eau. Renforce la maîtrise Suiton et endurcit le corps, mais fragilise face au Doton.",
        weight = 0.2, rarity = "legendaire", equipable = "collier",
        stackable = false, consommable = false,
        price = 0,
        icon = "gemmes/collier_suiton",
        stats = {
            NATURE_RES_SUITON = 15,
            NATURE_RES_DOTON  = -10,
            NATURE_DMG_SUITON = 15,
            CHAKRA            = 500,
            ARMOR             = 20,
        }
    },

    ["ark_gemme_katon"] = {
        name = "Gemme de Katon",
        description = "Gemme de feu. Renforce la maîtrise Katon et la vitalité, mais fragilise face au Suiton.",
        weight = 0.2, rarity = "legendaire", equipable = "collier",
        stackable = false, consommable = false,
        price = 0,
        icon = "gemmes/collier_katon",
        stats = {
            NATURE_RES_KATON  = 15,
            NATURE_RES_SUITON = -10,
            NATURE_DMG_KATON  = 15,
            VITALITY          = 500,
            CHAKRA_POWER      = 20,
        }
    },

    ["ark_gemme_doton"] = {
        name = "Gemme de Doton",
        description = "Gemme de terre. Renforce la maîtrise Doton et la stabilité, mais fragilise face au Raiton.",
        weight = 0.2, rarity = "legendaire", equipable = "collier",
        stackable = false, consommable = false,
        price = 0,
        icon = "gemmes/collier_doton",
        stats = {
            NATURE_RES_DOTON  = 15,
            NATURE_RES_RAITON = -10,
            NATURE_DMG_DOTON  = 15,
            TENACITY          = 20,
            ARMOR             = 20,
        }
    },

    ["ark_gemme_raiton"] = {
        name = "Gemme de Raiton",
        description = "Gemme de foudre. Renforce la maîtrise Raiton et accélère les techniques, mais fragilise face au Futon.",
        weight = 0.2, rarity = "legendaire", equipable = "collier",
        stackable = false, consommable = false,
        price = 0,
        icon = "gemmes/collier_raiton",
        stats = {
            NATURE_RES_RAITON  = 15,
            NATURE_RES_FUTON   = -10,
            NATURE_DMG_RAITON  = 15,
            COOLDOWN_REDUCTION = 20,
            CHAKRA_POWER       = 20,
        }
    },

    ["ark_gemme_futon"] = {
        name = "Gemme de Futon",
        description = "Gemme de vent. Renforce la maîtrise Futon et la vitesse, mais fragilise face au Katon.",
        weight = 0.2, rarity = "legendaire", equipable = "collier",
        stackable = false, consommable = false,
        price = 0,
        icon = "gemmes/collier_futon",
        stats = {
            NATURE_RES_FUTON = 15,
            NATURE_RES_KATON = -10,
            NATURE_DMG_FUTON = 15,
            SPEED            = 150,
            CHAKRA_POWER     = 20,
        }
    },

    ["ark_collier_vamp_t1"] = {
        name = "Collier vampirique T1",
        description = "Convertit une part des dégâts infligés en vitalité (physique et jutsu).",
        weight = 0.35, rarity = "commun", equipable = "collier",
        stackable = false, consommable = false,
        price = 1500,
        icon = "ark_atelier/icons/equip/ark_atelier_collier_vampirique_t1",
        stats = { LIFESTEAL = 6 }
    },
    ["ark_collier_vamp_t2"] = {
        name = "Collier vampirique T2",
        description = "Vol de vie accru sur toutes les frappes offensives.",
        weight = 0.4, rarity = "rare", equipable = "collier",
        stackable = false, consommable = false,
        price = 5000,
        icon = "ark_atelier/icons/equip/ark_atelier_collier_vampirique_t2",
        stats = { LIFESTEAL = 9 }
    },
    ["ark_collier_vamp_t3"] = {
        name = "Collier vampirique T3",
        description = "Sang maudit qui réclame sa part sur chaque impact.",
        weight = 0.45, rarity = "epique", equipable = "collier",
        stackable = false, consommable = false,
        price = 14000,
        icon = "ark_atelier/icons/equip/ark_atelier_collier_vampirique_t3",
        stats = { LIFESTEAL = 12 }
    },
    ["ark_collier_vamp_t4"] = {
        name = "Collier vampirique T4",
        description = "Faim insatiable : les blessures infligées nourrissent le porteur.",
        weight = 0.5, rarity = "legendaire", equipable = "collier",
        stackable = false, consommable = false,
        price = 45000,
        icon = "ark_atelier/icons/equip/ark_atelier_collier_vampirique_t4",
        stats = { LIFESTEAL = 15 }
    },

    ["ark_talisman_jashin"] = {
        name = "Talisman Jashin",
        description = "Faveur du dieu Jashin : dégâts et vitesse accrus, vol de vie sur chaque frappe, et un saignement qui ronge la chair bien plus profondément.",
        weight = 0.5, rarity = "legendaire", equipable = "collier",
        stackable = false, consommable = false,
        price = 60000,
        icon = "ark_items/vampiric_necklace_t4",
        model = "models/slayn/arkaia/arkaia_pendentif_jashin/arkaia_pendentif_jashin.mdl",
        keepOnDeath = true,  -- ne se detruit JAMAIS a la mort en combat
        stats = { SPEED = 15, LIFESTEAL = 12, DAMAGE_AMP = 15, BLEED_AMP = 100, CRIT_CHANCE = 15 }
    },

    -- Tenues Jashin (playermodels complets appliques via SetModel, slot vetement).
    ["ark_vetement_man_jashin"] = {
        name = "Tenue Jashin", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_jashin/arkaia_man_jashin.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },
    ["ark_vetement_man_jashindeh"] = {
        name = "Tenue Jashindeh", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_jashindeh/arkaia_man_jashindeh.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },
    ["ark_vetement_man_jashin_2"] = {
        name = "Tenue Jashin 2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_jashin_2/arkaia_man_jashin_2.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },
    ["ark_vetement_man_jashin_3"] = {
        name = "Tenue Jashin 3", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_jashin_3/arkaia_man_jashin_3.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },
    ["ark_vetement_man_jashin_4"] = {
        name = "Tenue Jashin 4", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_jashin_4/arkaia_man_jashin_4.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_collier_soinm_t1"] = {
        name = "Collier du maître-soigneur T1",
        description = "Renforce l’efficacité des soins prodigués aux alliés (hors soins sur soi).",
        weight = 0.35, rarity = "commun", equipable = "collier",
        stackable = false, consommable = false,
        price = 1500,
        icon = "ark_atelier/icons/equip/ark_atelier_collier_maitre_soigneur_t1",
        stats = { ALLY_HEALING = 10 }
    },
    ["ark_collier_soinm_t2"] = {
        name = "Collier du maître-soigneur T2",
        description = "Le chakra guérisseur atteint plus loin ceux qu’on protège.",
        weight = 0.4, rarity = "rare", equipable = "collier",
        stackable = false, consommable = false,
        price = 5000,
        icon = "ark_atelier/icons/equip/ark_atelier_collier_maitre_soigneur_t2",
        stats = { ALLY_HEALING = 15 }
    },
    ["ark_collier_soinm_t3"] = {
        name = "Collier du maître-soigneur T3",
        description = "Don de soi amplifié pour les compagnons d’armes.",
        weight = 0.45, rarity = "epique", equipable = "collier",
        stackable = false, consommable = false,
        price = 14000,
        icon = "ark_atelier/icons/equip/ark_atelier_collier_maitre_soigneur_t3",
        stats = { ALLY_HEALING = 20 }
    },
    ["ark_collier_soinm_t4"] = {
        name = "Collier du maître-soigneur T4",
        description = "Légendaire : chaque goutte d’énergie offerte à un allié compte double presque.",
        weight = 0.5, rarity = "legendaire", equipable = "collier",
        stackable = false, consommable = false,
        price = 45000,
        icon = "ark_atelier/icons/equip/ark_atelier_collier_maitre_soigneur_t4",
        stats = { ALLY_HEALING = 25 }
    },

    ["ark_collier_penarm_t1"] = { name = "Collier de pénétration d’armure T1", description = "Ignore une part des résistances physiques et de l’armure adverse.", weight = 0.35, rarity = "commun", equipable = "collier", stackable = false, consommable = false, price = 2000, icon = "ark_atelier/icons/equip/ark_atelier_collier_penetration_armure_t1", stats = { ARMOR_PENETRATION = 5 } },
    ["ark_collier_penarm_t2"] = { name = "Collier de pénétration d’armure T2", description = "Ignore une part des résistances physiques et de l’armure adverse.", weight = 0.38, rarity = "rare", equipable = "collier", stackable = false, consommable = false, price = 6500, icon = "ark_atelier/icons/equip/ark_atelier_collier_penetration_armure_t2", stats = { ARMOR_PENETRATION = 8 } },
    ["ark_collier_penarm_t3"] = { name = "Collier de pénétration d’armure T3", description = "Ignore une part des résistances physiques et de l’armure adverse.", weight = 0.42, rarity = "epique", equipable = "collier", stackable = false, consommable = false, price = 16000, icon = "ark_atelier/icons/equip/ark_atelier_collier_penetration_armure_t3", stats = { ARMOR_PENETRATION = 12 } },
    ["ark_collier_penarm_t4"] = { name = "Collier de pénétration d’armure T4", description = "Ignore une part des résistances physiques et de l’armure adverse.", weight = 0.45, rarity = "legendaire", equipable = "collier", stackable = false, consommable = false, price = 48000, icon = "ark_atelier/icons/equip/ark_atelier_collier_penetration_armure_t4", stats = { ARMOR_PENETRATION = 16 } },

    ["ark_collier_penjutsu_t1"] = { name = "Collier de pénétration jutsu T1", description = "Ignore une part de la résistance aux jutsu adverse.", weight = 0.35, rarity = "commun", equipable = "collier", stackable = false, consommable = false, price = 2000, icon = "ark_atelier/icons/equip/ark_atelier_collier_penetration_jutsu_t1", stats = { JUTSU_PENETRATION = 5 } },
    ["ark_collier_penjutsu_t2"] = { name = "Collier de pénétration jutsu T2", description = "Ignore une part de la résistance aux jutsu adverse.", weight = 0.38, rarity = "rare", equipable = "collier", stackable = false, consommable = false, price = 6500, icon = "ark_atelier/icons/equip/ark_atelier_collier_penetration_jutsu_t2", stats = { JUTSU_PENETRATION = 8 } },
    ["ark_collier_penjutsu_t3"] = { name = "Collier de pénétration jutsu T3", description = "Ignore une part de la résistance aux jutsu adverse.", weight = 0.42, rarity = "epique", equipable = "collier", stackable = false, consommable = false, price = 16000, icon = "ark_atelier/icons/equip/ark_atelier_collier_penetration_jutsu_t3", stats = { JUTSU_PENETRATION = 12 } },
    ["ark_collier_penjutsu_t4"] = { name = "Collier de pénétration jutsu T4", description = "Ignore une part de la résistance aux jutsu adverse.", weight = 0.45, rarity = "legendaire", equipable = "collier", stackable = false, consommable = false, price = 48000, icon = "ark_atelier/icons/equip/ark_atelier_collier_penetration_jutsu_t4", stats = { JUTSU_PENETRATION = 16 } },

    ["ark_collier_esquive_t1"] = { name = "Collier d’esquive T1", description = "Chance d’esquiver une partie des dégâts (flux CombatDamage).", weight = 0.32, rarity = "commun", equipable = "collier", stackable = false, consommable = false, price = 2200, icon = "ark_atelier/icons/equip/ark_atelier_collier_esquive_t1", stats = { DODGE_CHANCE = 3 } },
    ["ark_collier_esquive_t2"] = { name = "Collier d’esquive T2", description = "Chance d’esquiver une partie des dégâts (flux CombatDamage).", weight = 0.35, rarity = "rare", equipable = "collier", stackable = false, consommable = false, price = 7000, icon = "ark_atelier/icons/equip/ark_atelier_collier_esquive_t2", stats = { DODGE_CHANCE = 5 } },
    ["ark_collier_esquive_t3"] = { name = "Collier d’esquive T3", description = "Chance d’esquiver une partie des dégâts (flux CombatDamage).", weight = 0.38, rarity = "epique", equipable = "collier", stackable = false, consommable = false, price = 17000, icon = "ark_atelier/icons/equip/ark_atelier_collier_esquive_t3", stats = { DODGE_CHANCE = 7 } },
    ["ark_collier_esquive_t4"] = { name = "Collier d’esquive T4", description = "Chance d’esquiver une partie des dégâts (flux CombatDamage).", weight = 0.42, rarity = "legendaire", equipable = "collier", stackable = false, consommable = false, price = 50000, icon = "ark_atelier/icons/equip/ark_atelier_collier_esquive_t4", stats = { DODGE_CHANCE = 10 } },

    ["ark_collier_precision_t1"] = { name = "Collier de précision T1", description = "Réduit l’efficacité de l’esquive adverse (multiplicateur sur sa chance).", weight = 0.33, rarity = "commun", equipable = "collier", stackable = false, consommable = false, price = 2200, icon = "ark_atelier/icons/equip/ark_atelier_collier_precision_t1", stats = { DODGE_PRECISION = 4 } },
    ["ark_collier_precision_t2"] = { name = "Collier de précision T2", description = "Réduit l’efficacité de l’esquive adverse (multiplicateur sur sa chance).", weight = 0.36, rarity = "rare", equipable = "collier", stackable = false, consommable = false, price = 7000, icon = "ark_atelier/icons/equip/ark_atelier_collier_precision_t2", stats = { DODGE_PRECISION = 7 } },
    ["ark_collier_precision_t3"] = { name = "Collier de précision T3", description = "Réduit l’efficacité de l’esquive adverse (multiplicateur sur sa chance).", weight = 0.39, rarity = "epique", equipable = "collier", stackable = false, consommable = false, price = 17000, icon = "ark_atelier/icons/equip/ark_atelier_collier_precision_t3", stats = { DODGE_PRECISION = 10 } },
    ["ark_collier_precision_t4"] = { name = "Collier de précision T4", description = "Réduit l’efficacité de l’esquive adverse (multiplicateur sur sa chance).", weight = 0.43, rarity = "legendaire", equipable = "collier", stackable = false, consommable = false, price = 50000, icon = "ark_atelier/icons/equip/ark_atelier_collier_precision_t4", stats = { DODGE_PRECISION = 14 } },

    ["ark_collier_execution_t1"] = { name = "Collier d’exécution T1", description = "Bonus de dégâts contre une cible à 25 % ou moins de ses PV max.", weight = 0.36, rarity = "commun", equipable = "collier", stackable = false, consommable = false, price = 2400, icon = "ark_atelier/icons/equip/ark_atelier_collier_execution_t1", stats = { EXECUTION_DAMAGE = 8 } },
    ["ark_collier_execution_t2"] = { name = "Collier d’exécution T2", description = "Bonus de dégâts contre une cible à 25 % ou moins de ses PV max.", weight = 0.39, rarity = "rare", equipable = "collier", stackable = false, consommable = false, price = 7500, icon = "ark_atelier/icons/equip/ark_atelier_collier_execution_t2", stats = { EXECUTION_DAMAGE = 12 } },
    ["ark_collier_execution_t3"] = { name = "Collier d’exécution T3", description = "Bonus de dégâts contre une cible à 25 % ou moins de ses PV max.", weight = 0.42, rarity = "epique", equipable = "collier", stackable = false, consommable = false, price = 18000, icon = "ark_atelier/icons/equip/ark_atelier_collier_execution_t3", stats = { EXECUTION_DAMAGE = 16 } },
    ["ark_collier_execution_t4"] = { name = "Collier d’exécution T4", description = "Bonus de dégâts contre une cible à 25 % ou moins de ses PV max.", weight = 0.46, rarity = "legendaire", equipable = "collier", stackable = false, consommable = false, price = 52000, icon = "ark_atelier/icons/equip/ark_atelier_collier_execution_t4", stats = { EXECUTION_DAMAGE = 22 } },

    ["ark_collier_regenpv_t1"] = { name = "Collier de régénération vitale T1", description = "Régénère un pourcentage des PV max toutes les 5 secondes.", weight = 0.34, rarity = "commun", equipable = "collier", stackable = false, consommable = false, price = 1800, icon = "ark_atelier/icons/equip/ark_atelier_collier_regeneration_vitale_t1", stats = { PASSIVE_HP_REGEN = 0.5 } },
    ["ark_collier_regenpv_t2"] = { name = "Collier de régénération vitale T2", description = "Régénère un pourcentage des PV max toutes les 5 secondes.", weight = 0.37, rarity = "rare", equipable = "collier", stackable = false, consommable = false, price = 6000, icon = "ark_atelier/icons/equip/ark_atelier_collier_regeneration_vitale_t2", stats = { PASSIVE_HP_REGEN = 0.75 } },
    ["ark_collier_regenpv_t3"] = { name = "Collier de régénération vitale T3", description = "Régénère un pourcentage des PV max toutes les 5 secondes.", weight = 0.40, rarity = "epique", equipable = "collier", stackable = false, consommable = false, price = 15000, icon = "ark_atelier/icons/equip/ark_atelier_collier_regeneration_vitale_t3", stats = { PASSIVE_HP_REGEN = 1 } },
    ["ark_collier_regenpv_t4"] = { name = "Collier de régénération vitale T4", description = "Régénère un pourcentage des PV max toutes les 5 secondes.", weight = 0.44, rarity = "legendaire", equipable = "collier", stackable = false, consommable = false, price = 46000, icon = "ark_atelier/icons/equip/ark_atelier_collier_regeneration_vitale_t4", stats = { PASSIVE_HP_REGEN = 1.5 } },

    ["ark_collier_regenchakra_t1"] = { name = "Collier de régénération de chakra T1", description = "Régénère un pourcentage du chakra max toutes les 5 secondes.", weight = 0.34, rarity = "commun", equipable = "collier", stackable = false, consommable = false, price = 1800, icon = "ark_atelier/icons/equip/ark_atelier_collier_regeneration_chakra_t1", stats = { PASSIVE_CHAKRA_REGEN = 0.5 } },
    ["ark_collier_regenchakra_t2"] = { name = "Collier de régénération de chakra T2", description = "Régénère un pourcentage du chakra max toutes les 5 secondes.", weight = 0.37, rarity = "rare", equipable = "collier", stackable = false, consommable = false, price = 6000, icon = "ark_atelier/icons/equip/ark_atelier_collier_regeneration_chakra_t2", stats = { PASSIVE_CHAKRA_REGEN = 0.75 } },
    ["ark_collier_regenchakra_t3"] = { name = "Collier de régénération de chakra T3", description = "Régénère un pourcentage du chakra max toutes les 5 secondes.", weight = 0.40, rarity = "epique", equipable = "collier", stackable = false, consommable = false, price = 15000, icon = "ark_atelier/icons/equip/ark_atelier_collier_regeneration_chakra_t3", stats = { PASSIVE_CHAKRA_REGEN = 1 } },
    ["ark_collier_regenchakra_t4"] = { name = "Collier de régénération de chakra T4", description = "Régénère un pourcentage du chakra max toutes les 5 secondes.", weight = 0.44, rarity = "legendaire", equipable = "collier", stackable = false, consommable = false, price = 46000, icon = "ark_atelier/icons/equip/ark_atelier_collier_regeneration_chakra_t4", stats = { PASSIVE_CHAKRA_REGEN = 1.5 } },

    ["ark_collier_rescrit_t1"] = { name = "Collier de résistance critique T1", description = "Réduit la chance de critique subie et la partie « bonus » des dégâts critiques.", weight = 0.35, rarity = "commun", equipable = "collier", stackable = false, consommable = false, price = 2300, icon = "ark_atelier/icons/equip/ark_atelier_collier_resistance_critique_t1", stats = { CRIT_SUPPRESS = 8 } },
    ["ark_collier_rescrit_t2"] = { name = "Collier de résistance critique T2", description = "Réduit la chance de critique subie et la partie « bonus » des dégâts critiques.", weight = 0.38, rarity = "rare", equipable = "collier", stackable = false, consommable = false, price = 7200, icon = "ark_atelier/icons/equip/ark_atelier_collier_resistance_critique_t2", stats = { CRIT_SUPPRESS = 12 } },
    ["ark_collier_rescrit_t3"] = { name = "Collier de résistance critique T3", description = "Réduit la chance de critique subie et la partie « bonus » des dégâts critiques.", weight = 0.41, rarity = "epique", equipable = "collier", stackable = false, consommable = false, price = 17500, icon = "ark_atelier/icons/equip/ark_atelier_collier_resistance_critique_t3", stats = { CRIT_SUPPRESS = 16 } },
    ["ark_collier_rescrit_t4"] = { name = "Collier de résistance critique T4", description = "Réduit la chance de critique subie et la partie « bonus » des dégâts critiques.", weight = 0.45, rarity = "legendaire", equipable = "collier", stackable = false, consommable = false, price = 51000, icon = "ark_atelier/icons/equip/ark_atelier_collier_resistance_critique_t4", stats = { CRIT_SUPPRESS = 22 } },

    ["ark_collier_cdproc_t1"] = { name = "Collier de réinitialisation T1", description = "Très faible chance de ne pas déclencher le cooldown d’un jutsu au lancement.", weight = 0.30, rarity = "commun", equipable = "collier", stackable = false, consommable = false, price = 3500, icon = "ark_atelier/icons/equip/ark_atelier_collier_reinitialisation_t1", stats = { COOLDOWN_RESET_CHANCE = 1 } },
    ["ark_collier_cdproc_t2"] = { name = "Collier de réinitialisation T2", description = "Très faible chance de ne pas déclencher le cooldown d’un jutsu au lancement.", weight = 0.33, rarity = "rare", equipable = "collier", stackable = false, consommable = false, price = 9000, icon = "ark_atelier/icons/equip/ark_atelier_collier_reinitialisation_t2", stats = { COOLDOWN_RESET_CHANCE = 1.5 } },
    ["ark_collier_cdproc_t3"] = { name = "Collier de réinitialisation T3", description = "Très faible chance de ne pas déclencher le cooldown d’un jutsu au lancement.", weight = 0.36, rarity = "epique", equipable = "collier", stackable = false, consommable = false, price = 20000, icon = "ark_atelier/icons/equip/ark_atelier_collier_reinitialisation_t3", stats = { COOLDOWN_RESET_CHANCE = 2 } },
    ["ark_collier_cdproc_t4"] = { name = "Collier de réinitialisation T4", description = "Très faible chance de ne pas déclencher le cooldown d’un jutsu au lancement.", weight = 0.40, rarity = "legendaire", equipable = "collier", stackable = false, consommable = false, price = 55000, icon = "ark_atelier/icons/equip/ark_atelier_collier_reinitialisation_t4", stats = { COOLDOWN_RESET_CHANCE = 2.5 } },

    ["ark_collier_castspd_t1"] = { name = "Collier d’incantation T1", description = "Réduit le temps d’incantation (mudras) des jutsus avec cast.", weight = 0.32, rarity = "commun", equipable = "collier", stackable = false, consommable = false, price = 2100, icon = "ark_atelier/icons/equip/ark_atelier_collier_incantation_t1", stats = { CAST_SPEED = 5 } },
    ["ark_collier_castspd_t2"] = { name = "Collier d’incantation T2", description = "Réduit le temps d’incantation (mudras) des jutsus avec cast.", weight = 0.35, rarity = "rare", equipable = "collier", stackable = false, consommable = false, price = 6800, icon = "ark_atelier/icons/equip/ark_atelier_collier_incantation_t2", stats = { CAST_SPEED = 8 } },
    ["ark_collier_castspd_t3"] = { name = "Collier d’incantation T3", description = "Réduit le temps d’incantation (mudras) des jutsus avec cast.", weight = 0.38, rarity = "epique", equipable = "collier", stackable = false, consommable = false, price = 16500, icon = "ark_atelier/icons/equip/ark_atelier_collier_incantation_t3", stats = { CAST_SPEED = 11 } },
    ["ark_collier_castspd_t4"] = { name = "Collier d’incantation T4", description = "Réduit le temps d’incantation (mudras) des jutsus avec cast.", weight = 0.42, rarity = "legendaire", equipable = "collier", stackable = false, consommable = false, price = 49000, icon = "ark_atelier/icons/equip/ark_atelier_collier_incantation_t4", stats = { CAST_SPEED = 15 } },

    ["ark_collier_slowres_t1"] = { name = "Collier de résistance au ralentissement T1", description = "Atténue la pénalité de vitesse du statut slow.", weight = 0.33, rarity = "commun", equipable = "collier", stackable = false, consommable = false, price = 1900, icon = "ark_atelier/icons/equip/ark_atelier_collier_resistance_ralentissement_t1", stats = { SLOW_RESIST = 10 } },
    ["ark_collier_slowres_t2"] = { name = "Collier de résistance au ralentissement T2", description = "Atténue la pénalité de vitesse du statut slow.", weight = 0.36, rarity = "rare", equipable = "collier", stackable = false, consommable = false, price = 6200, icon = "ark_atelier/icons/equip/ark_atelier_collier_resistance_ralentissement_t2", stats = { SLOW_RESIST = 18 } },
    ["ark_collier_slowres_t3"] = { name = "Collier de résistance au ralentissement T3", description = "Atténue la pénalité de vitesse du statut slow.", weight = 0.39, rarity = "epique", equipable = "collier", stackable = false, consommable = false, price = 15500, icon = "ark_atelier/icons/equip/ark_atelier_collier_resistance_ralentissement_t3", stats = { SLOW_RESIST = 26 } },
    ["ark_collier_slowres_t4"] = { name = "Collier de résistance au ralentissement T4", description = "Atténue la pénalité de vitesse du statut slow.", weight = 0.43, rarity = "legendaire", equipable = "collier", stackable = false, consommable = false, price = 47000, icon = "ark_atelier/icons/equip/ark_atelier_collier_resistance_ralentissement_t4", stats = { SLOW_RESIST = 35 } },

    ["ark_collier_chakraeff_t1"] = { name = "Collier d’efficacité du chakra T1", description = "Réduit le coût en chakra des techniques.", weight = 0.34, rarity = "commun", equipable = "collier", stackable = false, consommable = false, price = 2000, icon = "ark_atelier/icons/equip/ark_atelier_collier_efficacite_chakra_t1", stats = { CHAKRA_EFFICIENCY = 3 } },
    ["ark_collier_chakraeff_t2"] = { name = "Collier d’efficacité du chakra T2", description = "Réduit le coût en chakra des techniques.", weight = 0.37, rarity = "rare", equipable = "collier", stackable = false, consommable = false, price = 6500, icon = "ark_atelier/icons/equip/ark_atelier_collier_efficacite_chakra_t2", stats = { CHAKRA_EFFICIENCY = 5 } },
    ["ark_collier_chakraeff_t3"] = { name = "Collier d’efficacité du chakra T3", description = "Réduit le coût en chakra des techniques.", weight = 0.40, rarity = "epique", equipable = "collier", stackable = false, consommable = false, price = 15800, icon = "ark_atelier/icons/equip/ark_atelier_collier_efficacite_chakra_t3", stats = { CHAKRA_EFFICIENCY = 8 } },
    ["ark_collier_chakraeff_t4"] = { name = "Collier d’efficacité du chakra T4", description = "Réduit le coût en chakra des techniques.", weight = 0.44, rarity = "legendaire", equipable = "collier", stackable = false, consommable = false, price = 47500, icon = "ark_atelier/icons/equip/ark_atelier_collier_efficacite_chakra_t4", stats = { CHAKRA_EFFICIENCY = 12 } },

    ["ark_gants_t1"] = {
        name = "Gants renforcés T1",
        icon = "ark_atelier/icons/equip/ark_atelier_gants_renforces_t1",
        description = "Accélèrent légèrement l'exécution des techniques.",
        weight = 0.5, rarity = "commun", equipable = "gants",
        stackable = false, consommable = false,
        price = 1000,
        stats = {
            COOLDOWN_REDUCTION = 15
        }
    },
    ["ark_gants_t2"] = {
        name = "Gants renforcés T2",
        icon = "ark_atelier/icons/equip/ark_atelier_gants_renforces_t2",
        description = "Améliorent la vitesse des signes.",
        weight = 0.6, rarity = "rare", equipable = "gants",
        stackable = false, consommable = false,
        price = 3500,
        stats = {
            COOLDOWN_REDUCTION = 30
        }
    },
    ["ark_gants_t3"] = {
        name = "Gants renforcés T3",
        icon = "ark_atelier/icons/equip/ark_atelier_gants_renforces_t3",
        description = "Réduisent considérablement les temps de pause.",
        weight = 0.7, rarity = "epique", equipable = "gants",
        stackable = false, consommable = false,
        price = 10000,
        stats = {
            COOLDOWN_REDUCTION = 45
        }
    },
    ["ark_gants_t4"] = {
        name = "Gants renforcés T4",
        icon = "ark_atelier/icons/equip/ark_atelier_gants_renforces_t4",
        description = "Accélère drastiquement l'exécution des techniques.",
        weight = 0.8, rarity = "legendaire", equipable = "gants",
        stackable = false, consommable = false,
        price = 35000,
        stats = {
            COOLDOWN_REDUCTION = 60
        }
    },

    ["ark_hautarmure_t1"] = {
        name = "Haut d'armure T1",
        description = "Protège légèrement le torse.",
        weight = 1.5, rarity = "commun", equipable = "haut",
        stackable = false, consommable = false,
        price = 1500,
        stats = {
            ARMOR = 10
        }
    },
    ["ark_hautarmure_t2"] = {
        name = "Haut d'armure T2",
        description = "Armure plus résistante.",
        weight = 1.7, rarity = "rare", equipable = "haut",
        stackable = false, consommable = false,
        price = 5000,
        stats = {
            ARMOR = 20
        }
    },
    ["ark_hautarmure_t3"] = {
        name = "Haut d'armure T3",
        description = "Armure renforcée.",
        weight = 1.9, rarity = "epique", equipable = "haut",
        stackable = false, consommable = false,
        price = 15000,
        stats = {
            ARMOR = 35
        }
    },
    ["ark_hautarmure_t4"] = {
        name = "Haut d'armure T4",
        description = "Armure légendaire du torse.",
        weight = 2.1, rarity = "legendaire", equipable = "haut",
        stackable = false, consommable = false,
        price = 50000,
        stats = {
            ARMOR = 50
        }
    },
    ["ark_hautjutsu_t1"] = {
        name = "Haut de jutsu T1",
        icon = "ark_atelier/icons/equip/ark_atelier_haut_de_jutsu_t1",
        description = "Favorise le chakra.",
        weight = 1.0, rarity = "commun", equipable = "haut",
        stackable = false, consommable = false,
        price = 1200,
        stats = {
            CHAKRA_POWER = 5
        }
    },
    ["ark_hautjutsu_t2"] = {
        name = "Haut de jutsu T2",
        icon = "ark_atelier/icons/equip/ark_atelier_haut_de_jutsu_t2",
        description = "Augmente le contrôle du chakra.",
        weight = 1.2, rarity = "rare", equipable = "haut",
        stackable = false, consommable = false,
        price = 4500,
        stats = {
            CHAKRA_POWER = 19
        }
    },
    ["ark_hautjutsu_t3"] = {
        name = "Haut de jutsu T3",
        icon = "ark_atelier/icons/equip/ark_atelier_haut_de_jutsu_t3",
        description = "Tissu imprégné de chakra.",
        weight = 1.4, rarity = "epique", equipable = "haut",
        stackable = false, consommable = false,
        price = 12000,
        stats = {
            CHAKRA_POWER = 30
        }
    },
    ["ark_hautjutsu_t4"] = {
        name = "Haut de jutsu T4",
        icon = "ark_atelier/icons/equip/ark_atelier_haut_de_jutsu_t4",
        description = "Augmente puissamment les techniques.",
        weight = 1.6, rarity = "legendaire", equipable = "haut",
        stackable = false, consommable = false,
        price = 45000,
        stats = {
            CHAKRA_POWER = 60
        }
    },
    ["ark_hautvie_t1"] = {
        name = "Haut de vitalité T1",
        icon = "ark_atelier/icons/equip/ark_atelier_haut_de_vitalite_t1",
        description = "Augmente légèrement la vitalité.",
        weight = 1.0, rarity = "commun", equipable = "haut",
        stackable = false, consommable = false,
        price = 1500,
        stats = {
            VITALITY = 50
        }
    },
    ["ark_hautvie_t2"] = {
        name = "Haut de vitalité T2",
        icon = "ark_atelier/icons/equip/ark_atelier_haut_de_vitalite_t2",
        description = "Offre plus de robustesse.",
        weight = 1.2, rarity = "rare", equipable = "haut",
        stackable = false, consommable = false,
        price = 5000,
        stats = {
            VITALITY = 120
        }
    },
    ["ark_hautvie_t3"] = {
        name = "Haut de vitalité T3",
        icon = "ark_atelier/icons/equip/ark_atelier_haut_de_vitalite_t3",
        description = "Augmente considérablement la vie.",
        weight = 1.4, rarity = "epique", equipable = "haut",
        stackable = false, consommable = false,
        price = 15000,
        stats = {
            VITALITY = 300
        }
    },
    ["ark_hautvie_t4"] = {
        name = "Haut de vitalité T4",
        icon = "ark_atelier/icons/equip/ark_atelier_haut_de_vitalite_t4",
        description = "Armure vitale légendaire.",
        weight = 1.6, rarity = "legendaire", equipable = "haut",
        stackable = false, consommable = false,
        price = 50000,
        stats = {
            VITALITY = 400
        }
    },

["ark_ressource_bois"] = {
    name = "Bois brut",
    description = "Du bois non traité.",
    weight = 0.2, rarity = "commun", stackable = true, consommable = false,
    price = 50 },

["ark_ressource_bois_up"] = {
    name = "Bois traité",
    description = "Bois renforcé prêt à l'utilisation.",
    weight = 0.15, rarity = "rare", stackable = true, consommable = false,
    price = 150 },

["ark_ressource_corde"] = {
    name = "Corde",
    description = "Une corde simple.",
    weight = 0.3, rarity = "commun", stackable = true, consommable = false,
    price = 40 },

["ark_ressource_corde_up"] = {
    name = "Corde renforcée",
    description = "Corde solide de meilleure qualité.",
    weight = 0.25, rarity = "rare", stackable = true, consommable = false,
    price = 120 },

["ark_ressource_cuivre"] = {
    name = "Cuivre brut",
    description = "Minerai de cuivre.",
    weight = 0.4, rarity = "commun", stackable = true, consommable = false,
    price = 60 },

["ark_ressource_cuivre_up"] = {
    name = "Lingot de cuivre",
    description = "Cuivre raffiné.",
    weight = 0.35, rarity = "rare", stackable = true, consommable = false,
    price = 200 },

["ark_ressource_fer"] = {
    name = "Fer brut",
    description = "Minerai de fer.",
    weight = 0.5, rarity = "commun", stackable = true, consommable = false,
    price = 80 },

["ark_ressource_fer_up"] = {
    name = "Lingot de fer",
    description = "Fer raffiné prêt à l’usage.",
    weight = 0.45, rarity = "rare", stackable = true, consommable = false,
    price = 250 },

["ark_ressource_or"] = {
    name = "Or brut",
    description = "Minerai d’or précieux.",
    weight = 0.6, rarity = "rare", stackable = true, consommable = false,
    price = 300 },

["ark_ressource_or_up"] = {
    name = "Lingot d’or",
    description = "Or raffiné de haute valeur.",
    weight = 0.55, rarity = "epique", stackable = true, consommable = false,
    price = 1000 },

["ark_ressource_pierre"] = {
    name = "Pierre",
    description = "Bloc de pierre brute.",
    weight = 0.7, rarity = "commun", stackable = true, consommable = false,
    price = 30 },

["ark_ressource_pierre_up"] = {
    name = "Pierre taillée",
    description = "Pierre travaillée.",
    weight = 0.6, rarity = "rare", stackable = true, consommable = false,
    price = 100 },

["ark_ressource_plastique"] = {
    name = "Plastique brut",
    description = "Matériau synthétique.",
    weight = 0.2, rarity = "commun", stackable = true, consommable = false,
    price = 50 },

["ark_ressource_plastique_up"] = {
    name = "Plastique renforcé",
    description = "Plastique de qualité industrielle.",
    weight = 0.15, rarity = "rare", stackable = true, consommable = false,
    price = 150 },

    ["ark_vetement_cats"] = {
        name = "Cats Vetement", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_cursesmodes_1/arkaia_cursesmodes_1.mdl", stats = {} },

    ["ark_vetement_anbublackops_02"] = {
        name = "Vêtement ANBU Black Ops 02", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_anbublackops_02/arkaia_anbublackops_02.mdl", stats = {} },

    ["ark_vetement_armor_01"] = {
        name = "Armure 01", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_armor_01/arkaia_armor_01.mdl", stats = {} },

    ["ark_vetement_man_20thanniv_01"] = {
        name = "Tenue 20th Anniversaire 01", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_20thanniv_01/arkaia_man_20thanniv_01.mdl", boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_man_20thanniv_02"] = {
        name = "Tenue 20th Anniversaire 02", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_20thanniv_02/arkaia_man_20thanniv_02.mdl", boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_man_anniversary2_a"] = {
        name = "Tenue Anniversaire 2A", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_anniversary2_a/arkaia_man_anniversary2_a.mdl", boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_man_apron_07"] = {
        name = "Tablier 07", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_apron_07/arkaia_man_apron_07.mdl", stats = {} },

    ["ark_vetement_man_armor_02"] = {
        name = "Armure 02", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_armor_02/arkaia_man_armor_02.mdl", stats = {} },

    ["ark_vetement_man_armor_03"] = {
        name = "Armure 03", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_armor_03/arkaia_man_armor_03.mdl", stats = {} },

    ["ark_vetement_man_armor_04"] = {
        name = "Armure 04", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_armor_04/arkaia_man_armor_04.mdl", stats = {} },

    ["ark_vetement_man_armor_09"] = {
        name = "Armure 09", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_armor_09/arkaia_man_armor_09.mdl", stats = {} },

    ["ark_vetement_man_beach_01"] = {
        name = "Tenue de Plage 01", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_beach_01/arkaia_man_beach_01.mdl", boutique = true, stats = {},
        price = 1000
    },

    ["ark_vetement_man_beach_02"] = {
        name = "Tenue de Plage 02", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_beach_02/arkaia_man_beach_02.mdl", boutique = true, stats = {},
        price = 1000
    },

    ["ark_vetement_man_cardigan_01_a"] = {
        name = "Cardigan 01A", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_cardigan_01_a/arkaia_man_cardigan_01_a.mdl", stats = {} },

    ["ark_vetement_man_cloak_01_a"] = {
        name = "Cape 01A", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_cloak_01_a/arkaia_man_cloak_01_a.mdl", boutique = true, stats = {},
        price = 500
    },

    ["ark_vetement_man_cloak_01_f"] = {
        name = "Cape 01F", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_cloak_01_f/arkaia_man_cloak_01_f.mdl", boutique = true, stats = {},
        price = 700
    },

    ["ark_vetement_man_coat_03"] = {
        name = "Manteau 03", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_coat_03/arkaia_man_coat_03.mdl", boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_man_coat_04"] = {
        name = "Manteau 04", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_coat_04/arkaia_man_coat_04.mdl", stats = {} },

    ["ark_vetement_man_coat_07"] = {
        name = "Manteau 07", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_coat_07/arkaia_man_coat_07.mdl", stats = {} },

    ["ark_vetement_man_coat_08"] = {
        name = "Manteau 08", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_coat_08/arkaia_man_coat_08.mdl", stats = {} },

    ["ark_vetement_man_coat_09"] = {
        name = "Manteau 09", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_coat_09/arkaia_man_coat_09.mdl", boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_man_coat_11"] = {
        name = "Manteau 11", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_coat_11/arkaia_man_coat_11.mdl", boutique = true, stats = {},
        price = 1000
    },

    ["ark_vetement_man_coat_13"] = {
        name = "Manteau 13", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_coat_13/arkaia_man_coat_13.mdl", boutique = true, stats = {},
        price = 5000
    },

    ["ark_vetement_man_coat_14"] = {
        name = "Manteau 14", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_coat_14/arkaia_man_coat_14.mdl", boutique = false, stats = {} },

    ["ark_vetement_man_coat_15"] = {
        name = "Manteau 15", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_coat_15/arkaia_man_coat_15.mdl", boutique = false, stats = {} },

    ["ark_vetement_man_dress_12"] = {
        name = "Robe 12", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_dress_12/arkaia_man_dress_12.mdl", stats = {} },

    ["ark_vetement_man_enma"] = {
        name = "Tenue Enma", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/models/ark_sp/custom/body_upper/man_enma.mdl", stats = {} },

    ["ark_vetement_man_finalcoat_01"] = {
        name = "Manteau Final 01", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_finalcoat_01/arkaia_man_finalcoat_01.mdl", stats = {} },

    ["ark_vetement_man_guardianarmor_01"] = {
        name = "Armure Gardien 01", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_guardianarmor_01/arkaia_man_guardianarmor_01.mdl", boutique = true, stats = {},
        price = 1000
    },

    ["ark_vetement_man_jacket_02"] = {
        name = "Veste 02", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_jacket_02/arkaia_man_jacket_02.mdl", stats = {} },

    ["ark_vetement_man_jacket_10"] = {
        name = "Veste 10", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_jacket_10/arkaia_man_jacket_10.mdl", boutique = false, stats = {} },

    ["ark_vetement_man_leathercoat_01"] = {
        name = "Manteau Cuir 01", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_leathercoat_01/arkaia_man_leathercoat_01.mdl", boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_man_leathercoat_02"] = {
        name = "Manteau Cuir 02", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_leathercoat_02/arkaia_man_leathercoat_02.mdl", boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_man_longcoat_03"] = {
        name = "Long Manteau 03", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_longcoat_03/arkaia_man_longcoat_03.mdl", boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_man_overall_03"] = {
        name = "Salopette 03", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_overall_03/arkaia_man_overall_03.mdl", stats = {} },

    ["ark_vetement_man_overall_07"] = {
        name = "Salopette 07", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_overall_07/arkaia_man_overall_07.mdl", stats = {} },

    ["ark_vetement_man_robe_01"] = {
        name = "Robe 01", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_robe_01/arkaia_man_robe_01.mdl", stats = {} },

    ["ark_vetement_man_robe_01_a"] = {
        name = "Robe 01A", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_robe_01_a/arkaia_man_robe_01_a.mdl", stats = {} },

    ["ark_vetement_man_robe_01_c"] = {
        name = "Robe 01C", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_robe_01_c/arkaia_man_robe_01_c.mdl", stats = {} },

    ["ark_vetement_man_robe_07"] = {
        name = "Robe 07", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_robe_07/arkaia_man_robe_07.mdl", stats = {} },

    ["ark_vetement_man_robe_09"] = {
        name = "Robe 09", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_robe_09/arkaia_man_robe_09.mdl", stats = {} },

    ["ark_vetement_man_shirt_02"] = {
        name = "Chemise 02", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_shirt_02/arkaia_man_shirt_02.mdl", stats = {} },

    ["ark_vetement_man_shirt_03"] = {
        name = "Chemise 03", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_shirt_03/arkaia_man_shirt_03.mdl", boutique = false, stats = {} },

    ["ark_vetement_man_shirt_05"] = {
        name = "Chemise 05", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_shirt_05/arkaia_man_shirt_05.mdl", stats = {} },

    ["ark_vetement_man_shirt_06"] = {
        name = "Chemise 06", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_shirt_06/arkaia_man_shirt_06.mdl", stats = {} },

    ["ark_vetement_man_shirt_12"] = {
        name = "Chemise 12", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_shirt_12/arkaia_man_shirt_12.mdl", stats = {} },

    ["ark_vetement_man_skirt_01"] = {
        name = "Jupe 01", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_skirt_01/arkaia_man_skirt_01.mdl", boutique = true, stats = {},
        price = 3000
    },

    ["ark_vetement_man_stonevest_02_b"] = {
        name = "Gilet Pierre 02B", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_stonevest_02_b/arkaia_man_stonevest_02_b.mdl", boutique = true, stats = {},
        price = 800
    },

    ["ark_vetement_man_trainer_02"] = {
        name = "Tenue Entraîneur 02", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_trainer_02/arkaia_man_trainer_02.mdl", stats = {} },

    ["ark_vetement_man_trainer_05"] = {
        name = "Tenue Entraîneur 05", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_trainer_05/arkaia_man_trainer_05.mdl", stats = {} },

    ["ark_vetement_man_tuxedo_03"] = {
        name = "Smoking 03", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_tuxedo_03/arkaia_man_tuxedo_03.mdl", boutique = true, stats = {},
        price = 1000
    },

    ["ark_vetement_man_uniform_01"] = {
        name = "Uniforme 01", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_uniform_01/arkaia_man_uniform_01.mdl", stats = {} },

    ["ark_vetement_man_vest_03"] = {
        name = "Gilet 03", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_vest_03/arkaia_man_vest_03.mdl", stats = {} },

    ["ark_vetement_man_vest_03_b"] = {
        name = "Gilet 03B", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_vest_03_b/arkaia_man_vest_03_b.mdl", stats = {} },

    ["ark_vetement_man_vest_03_c"] = {
        name = "Gilet 03C", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_vest_03_c/arkaia_man_vest_03_c.mdl", stats = {} },

    ["ark_vetement_man_vest_04"] = {
        name = "Gilet 04", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_vest_04/arkaia_man_vest_04.mdl", stats = {} },

    ["ark_vetement_man_vest_06"] = {
        name = "Gilet 06", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_vest_06/arkaia_man_vest_06.mdl", stats = {} },

    ["ark_vetement_man_vest_07"] = {
        name = "Gilet 07", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_vest_07/arkaia_man_vest_07.mdl", stats = {} },

    ["ark_vetement_man_vest_07_m"] = {
        name = "Gilet 07M", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_vest_07_2/arkaia_man_vest_07_2.mdl", stats = {} },

    ["ark_vetement_man_vest_07_m_bsi"] = {
        name = "Gilet 07M BSI", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_vest_07_3/arkaia_man_vest_07_3.mdl", stats = {} },

    ["ark_vetement_sandvest_01"] = {
        name = "Gilet Kiri 01", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_sandvest_01/arkaia_sandvest_01.mdl", stats = {} },

    ["ark_vetement_v3_chef_culte_brume"] = {
        name = "Tenue V3 Chef Culte Brume", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_chef_culte_brume/arkaia_chef_culte_brume.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_division_horo"] = {
        name = "Tenue V3 Division Horo", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_division_horo/arkaia_division_horo.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_dreams_outfit_5"] = {
        name = "Tenue V3 Dreams Outfit 5", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_5_2/arkaia_outfit_5_2.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_dreams_playermodel_khey_1"] = {
        name = "Tenue V3 Dreams Playermodel Khey 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_1_3/arkaia_1_3.mdl", isV3 = true, boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_v3_ensho_tkj"] = {
        name = "Tenue V3 Ensho Tkj", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_ensho/arkaia_ensho.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_grizlybg"] = {
        name = "Tenue V3 Grizlybg", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_x/arkaia_x.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_jinchuuriki_soso"] = {
        name = "Tenue V3 Jinchuuriki Soso", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_jinchuuriki/arkaia_jinchuuriki.mdl", isV3 = true, boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_v3_lee"] = {
        name = "Tenue V3 Lee", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_lee/arkaia_lee.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_m_archeologue"] = {
        name = "Tenue V3 M Archeologue", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_archeologue/arkaia_archeologue.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_m_caisse1"] = {
        name = "Tenue V3 M Caisse1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_caisse1/arkaia_caisse1.mdl", isV3 = true, boutique = true, stats = {},
        price = 1000
    },

    ["ark_vetement_v3_m_caisse2"] = {
        name = "Tenue V3 M Caisse2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_caisse2/arkaia_caisse2.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_m_caisse3"] = {
        name = "Tenue V3 M Caisse3", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_caisse3/arkaia_caisse3.mdl", isV3 = true, boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_v3_m_caisse4"] = {
        name = "Tenue V3 M Caisse4", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_caisse4/arkaia_caisse4.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_m_caisse5"] = {
        name = "Tenue V3 M Caisse5", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_caisse5/arkaia_caisse5.mdl", isV3 = true, boutique = true, stats = {},
        price = 1000
    },

    ["ark_vetement_v3_m_caisse6"] = {
        name = "Tenue V3 M Caisse6", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_caisse6/arkaia_caisse6.mdl", isV3 = true, boutique = true, stats = {},
        price = 1000
    },

    ["ark_vetement_v3_m_samourai_chunin"] = {
        name = "Tenue V3 M Samourai Chunin", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_samourai_chunin/arkaia_samourai_chunin.mdl", isV3 = true, boutique = true, stats = {},
        price = 2000
    },

    ["ark_vetement_v3_m_samourai_tkj"] = {
        name = "Tenue V3 M Samourai Tkj", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_samourai/arkaia_samourai.mdl", isV3 = true, boutique = true, stats = {},
        price = 2200
    },

    ["ark_vetement_v3_man_antagonist"] = {
        name = "Tenue V3 Man Antagonist", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_antagonist/arkaia_man_antagonist.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_man_armor_1"] = {
        name = "Tenue V3 Man Armor 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_armor_1/arkaia_man_armor_1.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_armor_2"] = {
        name = "Tenue V3 Man Armor 2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_armor_2/arkaia_man_armor_2.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_armor_2_b"] = {
        name = "Tenue V3 Man Armor 2 B", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_armor_2_b/arkaia_man_armor_2_b.mdl", isV3 = true, boutique = false, stats = {},
        price = 40000
    },

    ["ark_vetement_v3_man_armor_2_c"] = {
        name = "Tenue V3 Man Armor 2 C", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_armor_2_c/arkaia_man_armor_2_c.mdl", isV3 = true, boutique = false, stats = {},
        price = 40000
    },

    ["ark_vetement_v3_man_armor_4"] = {
        name = "Tenue V3 Man Armor 4", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_armor_4/arkaia_man_armor_4.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_man_armor_hyuga"] = {
        name = "Tenue V3 Man Armor Hyuga", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_armor_hyuga/arkaia_man_armor_hyuga.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_man_armor_legendaire_brisee"] = {
        name = "Tenue V3 Man Armor Legendaire Brisee", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_armor_legendaire_brisee/arkaia_man_armor_legendaire_brisee.mdl", isV3 = true, boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_v3_man_billy_grizzly"] = {
        name = "Tenue V3 Man Billy Grizzly", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man/arkaia_man.mdl", isV3 = true, boutique = true, stats = {},
        price = 2000
    },

    ["ark_vetement_v3_man_brise"] = {
        name = "Tenue V3 Man Brise", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_brise/arkaia_man_brise.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_man_camelia_jonin"] = {
        name = "Tenue V3 Man Camelia Jonin", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_camelia_jonin/arkaia_man_camelia_jonin.mdl", isV3 = true, boutique = true, stats = {},
        price = 5000
    },

    ["ark_vetement_v3_man_captain_sr"] = {
        name = "Tenue V3 Man Captain Sr", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_captain_sr/arkaia_man_captain_sr.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_christmas_suit"] = {
        name = "Tenue de Noël", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_christmas_suit/arkaia_man_christmas_suit.mdl", isV3 = true, boutique = true, stats = {},
        price = 1000
    },

    ["ark_vetement_v3_man_coat_04_kiri"] = {
        name = "Tenue V3 Man Coat 04 Kiri", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_coat_04_kiri/arkaia_man_coat_04_kiri.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_coat_04_oto"] = {
        name = "Tenue V3 Man Coat 04 Oto", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_coat_04_oto/arkaia_man_coat_04_oto.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_coat_04_suna"] = {
        name = "Tenue Kazekage - Suna", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_coat_04_suna/arkaia_man_coat_04_suna.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_strategist_suna"] = {
        name = "Tenue Jonin Détente - Suna", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_strategist_suna/arkaia_man_strategist_suna.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_tactic_vest_2_suna"] = {
        name = "Tenue Jonin Militaire - Suna", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_tactic_vest_2_suna/arkaia_man_tactic_vest_2_suna.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_tactic_vest_1_suna"] = {
        name = "Tenue Chunin Détente - Suna", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_tactic_vest_1_suna/arkaia_man_tactic_vest_1_suna.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_outfit_xxxxxx_suna"] = {
        name = "Tenue Chunin Militaire - Suna", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_xxxxxx_suna/arkaia_outfit_xxxxxx_suna.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_billy_suna"] = {
        name = "Tenue Genin Détente - Suna", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_tenuesuna/arkaia_tenuesuna.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_suna_dojo_taijutsu"] = {
        name = "Tenue Genin Taijutsu - Suna", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_suna_dojo_taijutsu/arkaia_man_suna_dojo_taijutsu.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_owen_dojo_suna"] = {
        name = "Tenue Genin Kenjutsu - Suna", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_dojo_suna/arkaia_dojo_suna.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_redressement_suna"] = {
        name = "Tenue Armure War - Suna", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_redressement_suna/arkaia_man_redressement_suna.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_armor_sable"] = {
        name = "Tenue Armure HC - Suna", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_armor_sable/arkaia_armor_sable.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_woman_armor_sable"] = {
        name = "Tenue Genin Femme - Suna", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_leg_sable/arkaia_woman_leg_sable.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_hidden_sand_kazekage"] = {
        name = "Tenue Garde Kazekage - Suna", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_hidden_sand/arkaia_outfit_hidden_sand.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_hidden_sand_2"] = {
        name = "Tenue Assemblée du Vent - Suna", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_hidden_sand_2/arkaia_outfit_hidden_sand_2.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_hidden_sand_woman"] = {
        name = "Tenue Assemblée du Vent Femme - Suna", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_hidden_sand_2_woman/arkaia_outfit_hidden_sand_2_woman.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_sand_tribal"] = {
        name = "Tenue Police - Suna", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_sand_tribal/arkaia_outfit_sand_tribal.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_sand_tribal_woman"] = {
        name = "Tenue Police Femme - Suna", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_sand_tribal_woman/arkaia_outfit_sand_tribal_woman.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_sandvest_longsleeves"] = {
        name = "Tenue Chunin Desert - Suna", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_sandvest_longsleeves/arkaia_sandvest_longsleeves.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_sandvest_00"] = {
        name = "Tenue Chunin Militaire - Suna", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_sandvest_00/arkaia_sandvest_00.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_sandvest_00_woman"] = {
        name = "Tenue Chunin Militaire Woman - Suna", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_sandvest_01/arkaia_woman_sandvest_01.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_coat_1"] = {
        name = "Tenue V3 Man Coat 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_coat_1/arkaia_man_coat_1.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_woman_coat_02"] = {
        name = "Tenue V3 Manteau Femme 02", description = "Un manteau à coupe féminine.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_coat_02/arkaia_woman_coat_02.mdl", skin = 0, isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_man_coat_2"] = {
        name = "Tenue V3 Man Coat 2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_coat_2/arkaia_man_coat_2.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_man_coat_3"] = {
        name = "Tenue V3 Man Coat 3", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_coat_3/arkaia_man_coat_3.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_man_coat_hooded"] = {
        name = "Tenue V3 Man Coat Hooded", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_coat_hooded/arkaia_man_coat_hooded.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_common_1"] = {
        name = "Tenue V3 Man Common 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_common_1/arkaia_man_common_1.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_common_2"] = {
        name = "Tenue V3 Man Common 2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_common_2/arkaia_man_common_2.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_common_3"] = {
        name = "Tenue V3 Man Common 3", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_common_3/arkaia_man_common_3.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_common_4"] = {
        name = "Tenue V3 Man Common 4", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_common_4/arkaia_man_common_4.mdl", isV3 = true, boutique = true, stats = {},
        price = 3000
    },

    ["ark_vetement_v3_man_examiner"] = {
        name = "Tenue V3 Man Examiner", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_examiner/arkaia_man_examiner.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_examiner_chief"] = {
        name = "Tenue V3 Man Examiner Chief", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_examiner_chief/arkaia_man_examiner_chief.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_fs_gerant"] = {
        name = "Tenue V3 Man Fs Gerant", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_fs_gerant/arkaia_man_fs_gerant.mdl", isV3 = true, boutique = true, stats = {},
        price = 1700
    },

    ["ark_vetement_v3_man_guerrier_ronin"] = {
        name = "Tenue V3 Man Guerrier Ronin", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_guerrier_ronin/arkaia_man_guerrier_ronin.mdl", isV3 = true, boutique = true, stats = {},
        price = 3500
    },

    ["ark_vetement_v3_man_jacket_1"] = {
        name = "Tenue V3 Man Jacket 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_jacket_1/arkaia_man_jacket_1.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_jacket_2"] = {
        name = "Tenue V3 Man Jacket 2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_jacket_2/arkaia_man_jacket_2.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_man_jacket_3"] = {
        name = "Tenue V3 Man Jacket 3", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_jacket_3/arkaia_man_jacket_3.mdl", isV3 = true, boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_v3_man_jacket_4"] = {
        name = "Tenue V3 Man Jacket 4", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_jacket_4/arkaia_man_jacket_4.mdl", isV3 = true, boutique = true, stats = {},
        price = 2000
    },

    ["ark_vetement_v3_man_kiri"] = {
        name = "Tenue V3 Man Kiri", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri/arkaia_man_kiri.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_kiri_academy_chef"] = {
        name = "Tenue V3 Man Kiri Academy Chef", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_academy_chef/arkaia_man_kiri_academy_chef.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_kiri_academy_professor"] = {
        name = "Tenue V3 Man Kiri Academy Professor", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_academy_professor/arkaia_man_kiri_academy_professor.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_kiri_basic"] = {
        name = "Tenue V3 Man Kiri Basic", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_basic/arkaia_man_kiri_basic.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_kiri_dojo_chef"] = {
        name = "Tenue V3 Man Kiri Dojo Chef", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_dojo_chef/arkaia_man_kiri_dojo_chef.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_man_kiri_dojo_chef_2"] = {
        name = "Tenue V3 Man Kiri Dojo Chef 2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_dojo_chef_2/arkaia_man_kiri_dojo_chef_2.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_man_kiri_fs_member_1"] = {
        name = "Tenue V3 Man Kiri Fs Member 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_fs_member_1/arkaia_man_kiri_fs_member_1.mdl", isV3 = true, boutique = true, stats = {},
        price = 4500
    },

    ["ark_vetement_v3_man_kiri_fs_member_2"] = {
        name = "Tenue V3 Man Kiri Fs Member 2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_fs_member_2/arkaia_man_kiri_fs_member_2.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_man_kiri_fs_member_3"] = {
        name = "Tenue V3 Man Kiri Fs Member 3", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_fs_member_3/arkaia_man_kiri_fs_member_3.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_man_kiri_fs_member_4"] = {
        name = "Tenue V3 Man Kiri Fs Member 4", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_fs_member_4/arkaia_man_kiri_fs_member_4.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_man_kiri_hozuki_chef"] = {
        name = "Tenue V3 Man Kiri Hozuki Chef", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_hozuki_chef/arkaia_man_kiri_hozuki_chef.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_kiri_hozuki_member"] = {
        name = "Tenue V3 Man Kiri Hozuki Member", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_hozuki_member/arkaia_man_kiri_hozuki_member.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_kiri_mizukage"] = {
        name = "Tenue V3 Man Kiri Mizukage", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_mizukage/arkaia_man_kiri_mizukage.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_kiri_prison_member"] = {
        name = "Tenue V3 Man Kiri Prison Member", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_prison_member/arkaia_man_kiri_prison_member.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_kiri_scientist"] = {
        name = "Tenue V3 Man Kiri Scientist", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_scientist/arkaia_man_kiri_scientist.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_kiri_shinsai"] = {
        name = "Tenue V3 Man Kiri Shinsai", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_shinsai/arkaia_man_kiri_shinsai.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_kiri_yokushin_chef"] = {
        name = "Tenue V3 Man Kiri Yokushin Chef", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_yokushin_chef/arkaia_man_kiri_yokushin_chef.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_kiri_yokushin_chef_2"] = {
        name = "Tenue V3 Man Kiri Yokushin Chef 2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_yokushin_chef_2/arkaia_man_kiri_yokushin_chef_2.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_kiri_yokushin_chef_3"] = {
        name = "Tenue V3 Man Kiri Yokushin Chef 3", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_yokushin_chef_3/arkaia_man_kiri_yokushin_chef_3.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_kiri_yokushin_member"] = {
        name = "Tenue V3 Man Kiri Yokushin Member", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_yokushin_member/arkaia_man_kiri_yokushin_member.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_kiri_karatachi_member_2"] = {
        name = "Tenue V3 Man Kiri Karatachi Member 2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_karatachi_member_2/arkaia_man_kiri_karatachi_member_2.mdl", isV3 = true, boutique = true, stats = {},
        price = 900
    },

    ["ark_vetement_v3_man_kirigakure_big_1"] = {
        name = "Tenue V3 Man Kirigakure Big 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kirigakure_big_1/arkaia_man_kirigakure_big_1.mdl", isV3 = true, boutique = true, stats = {},
        price = 3000
    },

    ["ark_vetement_v3_man_kirigakure_tkj_1"] = {
        name = "Tenue V3 Man Kirigakure Tkj 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kirigakure_1/arkaia_man_kirigakure_1.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_koji_outfit"] = {
        name = "Tenue V3 Man Koji Outfit", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_koji_outfit/arkaia_man_koji_outfit.mdl", isV3 = true, boutique = true, stats = {},
        price = 800
    },

    ["ark_vetement_v3_man_little_cloak"] = {
        name = "Tenue V3 Man Little Cloak", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_little_cloak/arkaia_man_little_cloak.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_longcoat_01"] = {
        name = "Tenue V3 Man Longcoat 01", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_longcoat_01/arkaia_man_longcoat_01.mdl", isV3 = true, boutique = true, stats = {},
        price = 4500
    },

    ["ark_vetement_v3_man_medic_1"] = {
        name = "Tenue V3 Man Medic 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_medic_1/arkaia_man_medic_1.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_merchant_01"] = {
        name = "Tenue V3 Man Merchant 01", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_merchant_01/arkaia_man_merchant_01.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_meute_membre"] = {
        name = "Tenue V3 Man Meute Membre", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_meute_membre/arkaia_man_meute_membre.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_man_mistvest_01"] = {
        name = "Tenue V3 Man Mistvest 01", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_mistvest_01/arkaia_man_mistvest_01.mdl", isV3 = true, boutique = true, stats = {},
        price = 500
    },

    ["ark_vetement_v3_man_noble_depoque"] = {
        name = "Tenue V3 Man Noble Depoque", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_noble_depoque/arkaia_man_noble_depoque.mdl", isV3 = true, boutique = true, stats = {},
        price = 800
    },

    ["ark_vetement_v3_man_oto_kaguya_chef"] = {
        name = "Tenue V3 Man Oto Kaguya Chef", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_oto_kaguya_chef/arkaia_man_oto_kaguya_chef.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_oto_kaguya_chef_2"] = {
        name = "Tenue V3 Man Oto Kaguya Chef 2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_oto_kaguya_chef_2/arkaia_man_oto_kaguya_chef_2.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_outfit_sr"] = {
        name = "Tenue V3 Man Outfit Sr", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_outfit_sr/arkaia_man_outfit_sr.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_p_abarai_partenaire"] = {
        name = "Tenue V3 Man P Abarai Partenaire", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_partenaire/arkaia_man_partenaire.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_man_p_armor_2_kiri"] = {
        name = "Tenue V3 Man P Armor 2 Kiri", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_armor_2_kiri/arkaia_man_armor_2_kiri.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_p_armor_3_kiri"] = {
        name = "Tenue V3 Man P Armor 3 Kiri", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_armor_3_kiri/arkaia_man_armor_3_kiri.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_p_armor_kiri"] = {
        name = "Tenue V3 Man P Armor Kiri", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_armor_kiri/arkaia_man_armor_kiri.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_p_aven_dechire"] = {
        name = "Tenue V3 Man P Aven Dechire", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_aven_dechire/arkaia_man_aven_dechire.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_man_p_boutique1"] = {
        name = "Tenue V3 Man P Boutique1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_boutique1/arkaia_man_boutique1.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_man_p_boutique2"] = {
        name = "Tenue V3 Man P Boutique2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_boutique2/arkaia_man_boutique2.mdl", isV3 = true, boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_v3_man_p_boutique4"] = {
        name = "Tenue V3 Man P Boutique4", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_boutique4/arkaia_man_boutique4.mdl", isV3 = true, boutique = true, stats = {},
        price = 4500
    },

    ["ark_vetement_v3_man_p_boutique5"] = {
        name = "Tenue V3 Man P Boutique5", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_boutique5/arkaia_man_boutique5.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_man_p_boutique6"] = {
        name = "Tenue V3 Man P Boutique6", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_boutique6/arkaia_man_boutique6.mdl", isV3 = true, boutique = true, stats = {},
        price = 3500
    },

    ["ark_vetement_v3_man_p_brume_verte"] = {
        name = "Tenue V3 Man P Brume Verte", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_brume_verte/arkaia_man_brume_verte.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_p_businessman"] = {
        name = "Tenue V3 Man P Businessman", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_businessman/arkaia_man_businessman.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_p_cardi_noir"] = {
        name = "Tenue V3 Man P Cardi Noir", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_cardi_noir/arkaia_man_cardi_noir.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_p_culte_brume"] = {
        name = "Tenue V3 Man P Culte Brume", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_culte_brume/arkaia_man_culte_brume.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_p_culte_brume_member"] = {
        name = "Tenue V3 Man P Culte Brume Member", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_culte_brume_member/arkaia_man_culte_brume_member.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_p_culte_feu"] = {
        name = "Tenue V3 Man P Culte Feu", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_culte_feu/arkaia_man_culte_feu.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_p_culte_feu_chef"] = {
        name = "Tenue V3 Man P Culte Feu Chef", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_culte_feu_chef/arkaia_man_culte_feu_chef.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_p_decontracte_rouge"] = {
        name = "Tenue V3 Man P Decontracte Rouge", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_decontracte_rouge/arkaia_man_decontracte_rouge.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_p_kama"] = {
        name = "Tenue V3 Man P Kama", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kama/arkaia_man_kama.mdl", isV3 = true, boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_v3_man_p_kiri_shinsai"] = {
        name = "Tenue V3 Man P Kiri Shinsai", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kiri_shinsai_2/arkaia_man_kiri_shinsai_2.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_p_kono_eleve_1"] = {
        name = "Tenue V3 Man P Kono Eleve 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_kono_eleve_1/arkaia_man_kono_eleve_1.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_p_ninja_intrepide"] = {
        name = "Tenue V3 Man P Ninja Intrepide", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_ninja_intrepide/arkaia_man_ninja_intrepide.mdl", isV3 = true, boutique = true, stats = {},
        price = 5000
    },

    ["ark_vetement_v3_man_p_nomade_emeraude"] = {
        name = "Tenue V3 Man P Nomade Emeraude", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_nomade_emeraude/arkaia_man_nomade_emeraude.mdl", isV3 = true, boutique = true, stats = {},
        price = 500
    },

    ["ark_vetement_v3_man_p_okuda"] = {
        name = "Tenue V3 Man P Okuda", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_2/arkaia_man_2.mdl", isV3 = true, boutique = true, stats = {},
        price = 500
    },

    ["ark_vetement_v3_man_p_orphelin_kiri"] = {
        name = "Tenue V3 Man P Orphelin Kiri", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_orphelin_kiri/arkaia_man_orphelin_kiri.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_p_partenaire_khadim"] = {
        name = "Tenue V3 Man P Partenaire Khadim", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_partenaire_2/arkaia_man_partenaire_2.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_man_p_partner_rz"] = {
        name = "Tenue V3 Man P Partner Rz", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_partner/arkaia_man_partner.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_p_pnj1"] = {
        name = "Tenue V3 Man P Pnj1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_pnj1/arkaia_man_pnj1.mdl", isV3 = true, boutique = true, stats = {},
        price = 800
    },

    ["ark_vetement_v3_man_p_pnj2"] = {
        name = "Tenue V3 Man P Pnj2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_pnj2/arkaia_man_pnj2.mdl", isV3 = true, boutique = true, stats = {},
        price = 800
    },

    ["ark_vetement_v3_man_p_pnj3"] = {
        name = "Tenue V3 Man P Pnj3", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_pnj3/arkaia_man_pnj3.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_man_p_pnj4"] = {
        name = "Tenue V3 Man P Pnj4", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_pnj4/arkaia_man_pnj4.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_man_p_pnj5"] = {
        name = "Tenue V3 Man P Pnj5", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_pnj5/arkaia_man_pnj5.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_man_p_pyjama"] = {
        name = "Tenue V3 Man P Pyjama", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_pyjama/arkaia_man_pyjama.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_p_serpent_exclu"] = {
        name = "Tenue V3 Man P Serpent Exclu", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_serpent_exclu/arkaia_man_serpent_exclu.mdl", isV3 = true, boutique = true, stats = {},
        price = 4500
    },

    ["ark_vetement_v3_man_p_tenka"] = {
        name = "Tenue V3 Man P Tenka", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_tenka/arkaia_man_tenka.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_man_p_tournoi"] = {
        name = "Tenue V3 Man P Tournoi", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_tournoi/arkaia_man_tournoi.mdl", isV3 = true, boutique = true, stats = {},
        price = 3500
    },

    ["ark_vetement_v3_man_rebel_01"] = {
        name = "Tenue V3 Man Rebel 01", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_rebel_01/arkaia_man_rebel_01.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_samurai_armor"] = {
        name = "Tenue V3 Man Samurai Armor", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_samurai_armor/arkaia_man_samurai_armor.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_man_samurai_armor_2"] = {
        name = "Tenue V3 Man Samurai Armor 2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_samurai_armor_2/arkaia_man_samurai_armor_2.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_man_samurai_metsuke_chef"] = {
        name = "Tenue V3 Man Samurai Metsuke Chef", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_samurai_metsuke_chef/arkaia_man_samurai_metsuke_chef.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_man_sasuke_1"] = {
        name = "Tenue V3 Man Sasuke 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_sasuke_1/arkaia_man_sasuke_1.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_man_scientist"] = {
        name = "Tenue V3 Man Scientist", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_scientist/arkaia_man_scientist.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_shikadai_outfit"] = {
        name = "Tenue V3 Man Shikadai Outfit", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_shikadai_outfit/arkaia_man_shikadai_outfit.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_shirt_1"] = {
        name = "Tenue V3 Man Shirt 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_shirt_1/arkaia_man_shirt_1.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_shirt_2"] = {
        name = "Tenue V3 Man Shirt 2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_shirt_2/arkaia_man_shirt_2.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_shirt_3"] = {
        name = "Tenue V3 Man Shirt 3", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_shirt_3/arkaia_man_shirt_3.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_shizen_zks"] = {
        name = "Tenue V3 Man Shizen Zks", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_shizen/arkaia_man_shizen.mdl", isV3 = true, boutique = true, stats = {},
        price = 4500
    },

    ["ark_vetement_v3_man_shizume_membre"] = {
        name = "Tenue V3 Man Shizume Membre", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_shizume_membre/arkaia_man_shizume_membre.mdl", isV3 = true, boutique = true, stats = {},
        price = 3500
    },

    ["ark_vetement_v3_man_strategist"] = {
        name = "Tenue V3 Man Strategist", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_strategist/arkaia_man_strategist.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_tactic_vest_1_kiri"] = {
        name = "Tenue V3 Man Tactic Vest 1 Kiri", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_tactic_vest_1_kiri/arkaia_man_tactic_vest_1_kiri.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_tactic_vest_1_konoha"] = {
        name = "Tenue V3 Man Tactic Vest 1 Konoha", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_tactic_vest_1_konoha/arkaia_man_tactic_vest_1_konoha.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_tactic_vest_1_variant"] = {
        name = "Tenue V3 Man Tactic Vest 1 Variant", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_tactic_vest_1_variant/arkaia_man_tactic_vest_1_variant.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_tactic_vest_2_kiri"] = {
        name = "Tenue V3 Man Tactic Vest 2 Kiri", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_tactic_vest_2_kiri/arkaia_man_tactic_vest_2_kiri.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_tactic_vest_2_variant"] = {
        name = "Tenue V3 Man Tactic Vest 2 Variant", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_tactic_vest_2_variant/arkaia_man_tactic_vest_2_variant.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_tactic_vest_2_variant_mask"] = {
        name = "Tenue V3 Man Tactic Vest 2 Variant Mask", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_tactic_vest_2_variant_mask/arkaia_man_tactic_vest_2_variant_mask.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_tactic_vest_3_kiri"] = {
        name = "Tenue V3 Man Tactic Vest 3 Kiri", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_tactic_vest_3_kiri/arkaia_man_tactic_vest_3_kiri.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_tactic_vest_4_kiri"] = {
        name = "Tenue V3 Man Tactic Vest 4 Kiri", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_tactic_vest_4_kiri/arkaia_man_tactic_vest_4_kiri.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_man_trainer_03"] = {
        name = "Tenue V3 Man Trainer 03", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_trainer_03/arkaia_man_trainer_03.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_man_vagabond_dechiree"] = {
        name = "Tenue V3 Man Vagabond Dechiree", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_vagabond_dechiree/arkaia_man_vagabond_dechiree.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_man_youthstriker_outfit"] = {
        name = "Tenue V3 Man Youthstriker Outfit", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_youthstriker_outfit/arkaia_man_youthstriker_outfit.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_mizukage_tenue_2"] = {
        name = "Tenue V3 Mizukage Tenue 2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_mizukage_tenue_2/arkaia_mizukage_tenue_2.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_outfit_academy"] = {
        name = "Tenue V3 Outfit Academy", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_academy/arkaia_outfit_academy.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_outfit_armor_hakai"] = {
        name = "Tenue V3 Outfit Armor Hakai", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_armor_hakai/arkaia_outfit_armor_hakai.mdl", isV3 = true, boutique = true, stats = {},
        price = 5000
    },

    ["ark_vetement_v3_outfit_black_cardigan"] = {
        name = "Tenue V3 Outfit Black Cardigan", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_black_cardigan/arkaia_outfit_black_cardigan.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_outfit_cardigan_blanc"] = {
        name = "Tenue V3 Outfit Cardigan Blanc", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_cardigan_blanc/arkaia_outfit_cardigan_blanc.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_outfit_chef_mugen"] = {
        name = "Tenue V3 Outfit Chef Mugen", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_chef_mugen/arkaia_outfit_chef_mugen.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_outfit_classe_noble"] = {
        name = "Tenue V3 Outfit Classe Noble", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_classe_noble/arkaia_outfit_classe_noble.mdl", isV3 = true, boutique = true, stats = {},
        price = 1000
    },

    ["ark_vetement_v3_outfit_combat_col_noir"] = {
        name = "Tenue V3 Outfit Combat Col Noir", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_combat_col_noir/arkaia_outfit_combat_col_noir.mdl", isV3 = true, boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_v3_outfit_custom_kleyyn"] = {
        name = "Tenue V3 Outfit Custom Kleyyn", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit/arkaia_outfit.mdl", isV3 = true, boutique = true, stats = {},
        price = 4500
    },

    ["ark_vetement_v3_outfit_custom_kleyyn_2"] = {
        name = "Tenue V3 Outfit Custom Kleyyn 2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_2/arkaia_outfit_2.mdl", isV3 = true, boutique = true, stats = {},
        price = 4500
    },

    ["ark_vetement_v3_outfit_custom_kleyyn_3"] = {
        name = "Tenue V3 Outfit Custom Kleyyn 3", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_3/arkaia_outfit_3.mdl", isV3 = true, boutique = true, stats = {},
        price = 3500
    },

    ["ark_vetement_v3_outfit_dechiree_col"] = {
        name = "Tenue V3 Outfit Dechiree Col", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_dechiree_col/arkaia_outfit_dechiree_col.mdl", isV3 = true, boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_v3_outfit_doctor"] = {
        name = "Tenue V3 Outfit Doctor", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_doctor/arkaia_outfit_doctor.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_outfit_element_master"] = {
        name = "Tenue V3 Outfit Element Master", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_element_master/arkaia_outfit_element_master.mdl", isV3 = true, boutique = true, stats = {},
        price = 4500
    },

    ["ark_vetement_v3_outfit_gaara"] = {
        name = "Tenue V3 Outfit Gaara", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_gaara/arkaia_outfit_gaara.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_outfit_gotei"] = {
        name = "Tenue V3 Outfit Gotei", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_4/arkaia_outfit_4.mdl", isV3 = true, boutique = true, stats = {},
        price = 3500
    },

    ["ark_vetement_v3_outfit_hakai_partner"] = {
        name = "Tenue V3 Outfit Hakai Partner", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_hakai_partner/arkaia_outfit_hakai_partner.mdl", isV3 = true, boutique = true, stats = {},
        price = 5000
    },

    ["ark_vetement_v3_outfit_hana_member"] = {
        name = "Tenue V3 Outfit Hana Member", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_hana_member/arkaia_outfit_hana_member.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_outfit_heihei"] = {
        name = "Tenue V3 Outfit Heihei", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_6/arkaia_outfit_6.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_outfit_hidden_kaan"] = {
        name = "Tenue V3 Outfit Hidden Kaan", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_hidden_kaan/arkaia_outfit_hidden_kaan.mdl", isV3 = true, boutique = true, stats = {},
        price = 5000
    },

    ["ark_vetement_v3_outfit_hidden_kaan_b"] = {
        name = "Tenue V3 Outfit Hidden Kaan B", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_hidden_kaan_b/arkaia_outfit_hidden_kaan_b.mdl", isV3 = true, boutique = true, stats = {},
        price = 5000
    },

    ["ark_vetement_v3_outfit_hyuga_1"] = {
        name = "Tenue V3 Outfit Hyuga 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_hyuga_1/arkaia_outfit_hyuga_1.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_outfit_hyuga_2"] = {
        name = "Tenue V3 Outfit Hyuga 2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_hyuga_2/arkaia_outfit_hyuga_2.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_outfit_itachi"] = {
        name = "Tenue V3 Outfit Itachi", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_itachi/arkaia_outfit_itachi.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_outfit_iwabe"] = {
        name = "Tenue V3 Outfit Iwabe", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_iwabe/arkaia_outfit_iwabe.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_outfit_jade"] = {
        name = "Tenue V3 Outfit Jade", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_jade/arkaia_outfit_jade.mdl", isV3 = true, boutique = true, stats = {},
        price = 350
    },

    ["ark_vetement_v3_outfit_kaan_bird"] = {
        name = "Tenue V3 Outfit Kaan Bird", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_kaan_bird/arkaia_outfit_kaan_bird.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_outfit_kaguya_chef"] = {
        name = "Tenue V3 Outfit Kaguya Chef", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_kaguya_chef/arkaia_outfit_kaguya_chef.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_outfit_kaguya_member"] = {
        name = "Tenue V3 Outfit Kaguya Member", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_kaguya_member/arkaia_outfit_kaguya_member.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_outfit_kimono_1"] = {
        name = "Tenue V3 Outfit Kimono 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_kimono_1/arkaia_outfit_kimono_1.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_outfit_kimono_2"] = {
        name = "Tenue V3 Outfit Kimono 2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_kimono_2/arkaia_outfit_kimono_2.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_outfit_kimono_sage"] = {
        name = "Tenue V3 Outfit Kimono Sage", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_kimono_sage/arkaia_outfit_kimono_sage.mdl", isV3 = true, boutique = true, stats = {},
        price = 5000
    },

    ["ark_vetement_v3_outfit_member_mugen"] = {
        name = "Tenue V3 Outfit Member Mugen", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_member_mugen/arkaia_outfit_member_mugen.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_outfit_newyear"] = {
        name = "Tenue V3 Outfit Newyear", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_newyear/arkaia_outfit_newyear.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_outfit_ninja_altruiste"] = {
        name = "Tenue V3 Outfit Ninja Altruiste", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_ninja_altruiste/arkaia_outfit_ninja_altruiste.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_outfit_ninja_impulsif"] = {
        name = "Tenue V3 Outfit Ninja Impulsif", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_ninja_impulsif/arkaia_outfit_ninja_impulsif.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_outfit_ninja_reflechi"] = {
        name = "Tenue V3 Outfit Ninja Reflechi", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_ninja_reflechi/arkaia_outfit_ninja_reflechi.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_outfit_nukenin_1"] = {
        name = "Tenue V3 Outfit Nukenin 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_nukenin_1/arkaia_outfit_nukenin_1.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_outfit_otogane_gardien"] = {
        name = "Tenue V3 Outfit Otogane Gardien", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_jash_gardien/arkaia_outfit_jash_gardien.mdl", isV3 = true, boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_v3_outfit_partner_abarai"] = {
        name = "Tenue V3 Outfit Partner Abarai", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_partner/arkaia_outfit_partner.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_outfit_partner_aenot"] = {
        name = "Tenue V3 Outfit Partner Aenot", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_partner_2/arkaia_outfit_partner_2.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_outfit_partner_grizzly"] = {
        name = "Tenue V3 Outfit Partner Grizzly", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_partner_3/arkaia_outfit_partner_3.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_outfit_partner_tayoh"] = {
        name = "Tenue V3 Outfit Partner Tayoh", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_partner_4/arkaia_outfit_partner_4.mdl", isV3 = true, boutique = true, stats = {},
        price = 3500
    },

    ["ark_vetement_v3_outfit_partner_tayoh_2"] = {
        name = "Tenue V3 Outfit Partner Tayoh 2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_partner_2_2/arkaia_outfit_partner_2_2.mdl", isV3 = true, boutique = true, stats = {},
        price = 1000
    },

    ["ark_vetement_v3_outfit_partner_tayoh_3"] = {
        name = "Tenue V3 Outfit Partner Tayoh 3", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_partner_3_2/arkaia_outfit_partner_3_2.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_outfit_partner_tayoh_4"] = {
        name = "Tenue V3 Outfit Partner Tayoh 4", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_partner_4_2/arkaia_outfit_partner_4_2.mdl", isV3 = true, boutique = true, stats = {},
        price = 3500
    },

    ["ark_vetement_v3_outfit_partner_wamoun"] = {
        name = "Tenue V3 Outfit Partner Wamoun", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_partner_5/arkaia_outfit_partner_5.mdl", isV3 = true, boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_v3_outfit_ronin"] = {
        name = "Tenue V3 Outfit Ronin", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_ronin/arkaia_outfit_ronin.mdl", isV3 = true, boutique = true, stats = {},
        price = 500
    },

    ["ark_vetement_v3_outfit_samurai_common"] = {
        name = "Tenue V3 Outfit Samurai Common", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_samurai_common/arkaia_outfit_samurai_common.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_outfit_samurai_common_woman"] = {
        name = "Tenue V3 Outfit Samurai Common Woman", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_samurai_common_woman/arkaia_outfit_samurai_common_woman.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_outfit_scientifique_folle"] = {
        name = "Tenue V3 Outfit Scientifique Folle", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_scientifique_folle/arkaia_outfit_scientifique_folle.mdl", isV3 = true, boutique = true, stats = {},
        price = 3500
    },

    ["ark_vetement_v3_outfit_scientifique_fou"] = {
        name = "Tenue V3 Outfit Scientifique Fou", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_scientifique_fou/arkaia_outfit_scientifique_fou.mdl", isV3 = true, boutique = true, stats = {},
        price = 3500
    },

    ["ark_vetement_v3_outfit_senju_chef"] = {
        name = "Tenue V3 Outfit Senju Chef", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_senju_chef/arkaia_outfit_senju_chef.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_outfit_serpentine_de_combat"] = {
        name = "Tenue V3 Outfit Serpentine De Combat", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_serpentine_de_combat/arkaia_outfit_serpentine_de_combat.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_outfit_serpentine_ouverte"] = {
        name = "Tenue V3 Outfit Serpentine Ouverte", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_serpentine_ouverte/arkaia_outfit_serpentine_ouverte.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_outfit_serpentine_torse_nu"] = {
        name = "Tenue V3 Outfit Serpentine Torse Nu", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_serpentine_torse_nu/arkaia_outfit_serpentine_torse_nu.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_outfit_taijutsu_ciel"] = {
        name = "Tenue V3 Outfit Taijutsu Ciel", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_taijutsu_ciel/arkaia_outfit_taijutsu_ciel.mdl", isV3 = true, boutique = true, stats = {},
        price = 800
    },

    ["ark_vetement_v3_outfit_taijutsu_fantaisiste"] = {
        name = "Tenue V3 Outfit Taijutsu Fantaisiste", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_taijutsu_fantaisiste/arkaia_outfit_taijutsu_fantaisiste.mdl", isV3 = true, boutique = true, stats = {},
        price = 800
    },

    ["ark_vetement_v3_outfit_tensho_chef"] = {
        name = "Tenue V3 Outfit Tensho Chef", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_tensho_chef/arkaia_outfit_tensho_chef.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_outfit_top_naked"] = {
        name = "Tenue V3 Outfit Top Naked", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_top_naked/arkaia_outfit_top_naked.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_outfit_tournoi_chunin"] = {
        name = "Tenue V3 Outfit Tournoi Chunin", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_tournoi_chunin/arkaia_outfit_tournoi_chunin.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_outfit_tournoi_cmj"] = {
        name = "Tenue V3 Outfit Tournoi Cmj", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_tournoi/arkaia_outfit_tournoi.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_outfit_tournoi_jonin"] = {
        name = "Tenue V3 Outfit Tournoi Jonin", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_tournoi_jonin/arkaia_outfit_tournoi_jonin.mdl", isV3 = true, boutique = true, stats = {},
        price = 3500
    },

    ["ark_vetement_v3_outfit_tournoi_tkj"] = {
        name = "Tenue V3 Outfit Tournoi Tkj", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_tournoi_2/arkaia_outfit_tournoi_2.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_outfit_vagabond_excentrique"] = {
        name = "Tenue V3 Outfit Vagabond Excentrique", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_vagabond_excentrique/arkaia_outfit_vagabond_excentrique.mdl", isV3 = true, boutique = true, stats = {},
        price = 350
    },

    ["ark_vetement_v3_outfit_vagabond_silencieux"] = {
        name = "Tenue V3 Outfit Vagabond Silencieux", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_vagabond_silencieux/arkaia_outfit_vagabond_silencieux.mdl", isV3 = true, boutique = true, stats = {},
        price = 800
    },

    ["ark_vetement_v3_outfit_vagabond_solitaire"] = {
        name = "Tenue V3 Outfit Vagabond Solitaire", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_outfit_vagabond_solitaire/arkaia_outfit_vagabond_solitaire.mdl", isV3 = true, boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_v3_owen_azuur_outfit"] = {
        name = "Tenue V3 Owen Azuur Outfit", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_azuur_outfit_2/arkaia_azuur_outfit_2.mdl", isV3 = true, boutique = true, stats = {},
        price = 3500
    },

    ["ark_vetement_v3_owen_halloween_outfit"] = {
        name = "Tenue V3 Owen Halloween Outfit", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_halloween_outfit/arkaia_halloween_outfit.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_owen_jishaku"] = {
        name = "Tenue V3 Owen Jishaku", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_jishaku/arkaia_jishaku.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_owen_somioka_model"] = {
        name = "Tenue V3 Owen Somioka Model", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_x_3/arkaia_x_3.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_policeman_solve_kiri"] = {
        name = "Tenue V3 Policeman Solve Kiri", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/arkaia/slayn/553/policeman_kiri/policeman_kiri.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_policeman_solve_kiri_chef"] = {
        name = "Tenue V3 Policeman Solve Kiri Chef", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/arkaia/slayn/553/policeman_kiri_chef/policeman_kiri_chef.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_serpentine_demoniaque_mida"] = {
        name = "Tenue V3 Serpentine Demoniaque Mida", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_serpentine_demoniaque/arkaia_serpentine_demoniaque.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_sk_chr_man_jonin_armor"] = {
        name = "Tenue V3 Sk Chr Man Jonin Armor", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_jonin_armor/arkaia_man_jonin_armor.mdl", isV3 = true, boutique = true, stats = {},
        price = 3500
    },

    ["ark_vetement_v3_sk_chr_man_kurokaze"] = {
        name = "Tenue V3 Sk Chr Man Kurokaze", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_4/arkaia_man_4.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_sk_chr_man_senju"] = {
        name = "Tenue V3 Sk Chr Man Senju", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_senju/arkaia_man_senju.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_sk_chr_man_yami_yamigawa"] = {
        name = "Tenue V3 Sk Chr Man Yami Yamigawa", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_man_3/arkaia_man_3.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_sk_chr_otogane_gardien_hg"] = {
        name = "Tenue V3 Sk Chr Otogane Gardien Hg", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_jash_gardien/arkaia_jash_gardien.mdl", isV3 = true, boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_v3_sk_chr_woman_guren"] = {
        name = "Tenue V3 Sk Chr Woman Guren", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_guren/arkaia_woman_guren.mdl", isV3 = true, boutique = true, stats = {},
        price = 1000
    },

    ["ark_vetement_v3_sk_chr_woman_robe_senju"] = {
        name = "Tenue V3 Sk Chr Woman Robe Senju", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_robe_senju/arkaia_woman_robe_senju.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_sk_chr_woman_skirt"] = {
        name = "Tenue V3 Sk Chr Woman Skirt", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_skirt/arkaia_woman_skirt.mdl", isV3 = true, boutique = true, stats = {},
        price = 500
    },

    ["ark_vetement_v3_tenue_ayatsuri_hg"] = {
        name = "Tenue V3 Tenue Ayatsuri Hg", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_tenue_ayatsuri_2/arkaia_tenue_ayatsuri_2.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_tenue_ayatsuri_tkj"] = {
        name = "Tenue V3 Tenue Ayatsuri Tkj", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_tenue_ayatsuri/arkaia_tenue_ayatsuri.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_tenue_billydefou"] = {
        name = "Tenue V3 Tenue Billydefou", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_tenue/arkaia_tenue.mdl", isV3 = true, boutique = true, stats = {},
        price = 5000
    },

    ["ark_vetement_v3_tenue_guerrier_ronin_legendaire"] = {
        name = "Tenue V3 Tenue Guerrier Ronin Legendaire", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_tenue_guerrier_ronin_legendaire/arkaia_tenue_guerrier_ronin_legendaire.mdl", isV3 = true, boutique = true, stats = {},
        price = 3500
    },

    ["ark_vetement_v3_tenue_medical_kirigakure_1"] = {
        name = "Tenue V3 Tenue Medical Kirigakure 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_tenue_medical_kirigakure_1/arkaia_tenue_medical_kirigakure_1.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_tenue_woman_hozuki"] = {
        name = "Tenue V3 Tenue Woman Hozuki", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_tenue_woman_hozuki/arkaia_tenue_woman_hozuki.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_tenuehakaiz"] = {
        name = "Tenue V3 Tenuehakaiz", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_tenuehakaiz/arkaia_tenuehakaiz.mdl", isV3 = true, boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_v3_w_archeologue"] = {
        name = "Tenue V3 W Archeologue", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_archeologue_2/arkaia_archeologue_2.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_w_taijutsuka"] = {
        name = "Tenue V3 W Taijutsuka", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_taijutsuka/arkaia_taijutsuka.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_woman_antagonist"] = {
        name = "Tenue V3 Woman Antagonist", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_antagonist/arkaia_woman_antagonist.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_woman_armor_2"] = {
        name = "Tenue V3 Woman Armor 2", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_armor_2/arkaia_woman_armor_2.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_woman_armor_2_b"] = {
        name = "Tenue V3 Woman Armor 2 B", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_armor_2_b/arkaia_woman_armor_2_b.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_woman_armor_2_c"] = {
        name = "Tenue V3 Woman Armor 2 C", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_armor_2_c/arkaia_woman_armor_2_c.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_woman_armor_3"] = {
        name = "Tenue V3 Woman Armor 3", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_armor_3/arkaia_woman_armor_3.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_woman_casaniere"] = {
        name = "Tenue V3 Woman Casaniere", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_casaniere/arkaia_woman_casaniere.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_woman_ceinturee"] = {
        name = "Tenue V3 Woman Ceinturee", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_ceinturee/arkaia_woman_ceinturee.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_woman_chr_raimei"] = {
        name = "Tenue V3 Woman Chr Raimei", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_raimei/arkaia_woman_raimei.mdl", isV3 = true, boutique = true, stats = {},
        price = 800
    },

    ["ark_vetement_v3_woman_common_1"] = {
        name = "Tenue V3 Woman Common 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_common_1/arkaia_woman_common_1.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_woman_demoniaque_serpent"] = {
        name = "Tenue V3 Woman Demoniaque Serpent", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_demoniaque_serpent/arkaia_woman_demoniaque_serpent.mdl", isV3 = true, boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_v3_woman_examiner_outfit"] = {
        name = "Tenue V3 Woman Examiner Outfit", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_examiner_outfit/arkaia_woman_examiner_outfit.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_woman_guerriere_ronin"] = {
        name = "Tenue V3 Woman Guerriere Ronin", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_guerriere_ronin/arkaia_woman_guerriere_ronin.mdl", isV3 = true, boutique = true, stats = {},
        price = 3500
    },

    ["ark_vetement_v3_woman_hyuga"] = {
        name = "Tenue V3 Woman Hyuga", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_hyuga/arkaia_woman_hyuga.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_woman_kimono"] = {
        name = "Tenue V3 Woman Kimono", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_kimono/arkaia_woman_kimono.mdl", isV3 = true, boutique = true, stats = {},
        price = 1000
    },

    ["ark_vetement_v3_woman_kirigakure_chunin_1"] = {
        name = "Tenue V3 Woman Kirigakure Chunin 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_kirigakure_chunin_1/arkaia_woman_kirigakure_chunin_1.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_woman_kirigakure_tkj_1"] = {
        name = "Tenue V3 Woman Kirigakure Tkj 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_kirigakure_1/arkaia_woman_kirigakure_1.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_woman_kunoichi_forte"] = {
        name = "Tenue V3 Woman Kunoichi Forte", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_kunoichi_forte/arkaia_woman_kunoichi_forte.mdl", isV3 = true, boutique = true, stats = {},
        price = 1000
    },

    ["ark_vetement_v3_woman_kurenai_outfit"] = {
        name = "Tenue V3 Woman Kurenai Outfit", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_kurenai_outfit/arkaia_woman_kurenai_outfit.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_woman_medic_1"] = {
        name = "Tenue V3 Woman Medic 1", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_medic_1/arkaia_woman_medic_1.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_woman_p_culte_brume_member"] = {
        name = "Tenue V3 Woman P Culte Brume Member", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_culte_brume_member/arkaia_woman_culte_brume_member.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_woman_p_culte_feu"] = {
        name = "Tenue V3 Woman P Culte Feu", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_culte_feu/arkaia_woman_culte_feu.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_woman_p_ensho_membre"] = {
        name = "Tenue V3 Woman P Ensho Membre", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_ensho_membre/arkaia_woman_ensho_membre.mdl", isV3 = true, boutique = true, stats = {},
        price = 1000
    },

    ["ark_vetement_v3_woman_p_kaguya"] = {
        name = "Tenue V3 Woman P Kaguya", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_kaguya/arkaia_woman_kaguya.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_woman_p_kimono_trad"] = {
        name = "Tenue V3 Woman P Kimono Trad", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_kimono_trad/arkaia_woman_kimono_trad.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_woman_p_kunoichi_debut"] = {
        name = "Tenue V3 Woman P Kunoichi Debut", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_kunoichi_debut/arkaia_woman_kunoichi_debut.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_woman_p_maille_ouverte"] = {
        name = "Tenue V3 Woman P Maille Ouverte", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_maille_ouverte/arkaia_woman_maille_ouverte.mdl", isV3 = true, boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_v3_woman_p_petite_fille"] = {
        name = "Tenue V3 Woman P Petite Fille", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_petite_fille/arkaia_woman_petite_fille.mdl", isV3 = true, boutique = true, stats = {},
        price = 4000
    },

    ["ark_vetement_v3_woman_p_uchiha"] = {
        name = "Tenue V3 Woman P Uchiha", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_uchiha/arkaia_woman_uchiha.mdl", isV3 = true, boutique = false, stats = {} },

    ["ark_vetement_v3_woman_sailor_kiri"] = {
        name = "Tenue V3 Woman Sailor Kiri", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_sailor_kiri/arkaia_woman_sailor_kiri.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_woman_scientist"] = {
        name = "Tenue V3 Woman Scientist", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_scientist/arkaia_woman_scientist.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_woman_tactic_vest_tkj"] = {
        name = "Tenue V3 Woman Tactic Vest Tkj", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_tactic_vest/arkaia_woman_tactic_vest.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_woman_tactic_vest_tkj_mask"] = {
        name = "Tenue V3 Woman Tactic Vest Tkj Mask", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_tactic_vest_mask/arkaia_woman_tactic_vest_mask.mdl", isV3 = true, stats = {} },

    ["ark_vetement_v3_woman_vagabond_solitaire"] = {
        name = "Tenue V3 Woman Vagabond Solitaire", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_vagabond_solitaire/arkaia_woman_vagabond_solitaire.mdl", isV3 = true, boutique = true, stats = {},
        price = 3500
    },

    ["ark_vetement_v3_woman_yokushin"] = {
        name = "Tenue V3 Woman Yokushin", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_yokushin/arkaia_woman_yokushin.mdl", isV3 = true, boutique = false, stats = {}
    },

    ["ark_vetement_woman_anbublackops_02"] = {
        name = "Vêtement ANBU Black Ops Femme 02", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_anbublackops_02/arkaia_woman_anbublackops_02.mdl", stats = {} },

    ["ark_vetement_woman_anniversary2_a"] = {
        name = "Tenue Anniversaire Femme 2A", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_anniversary2_a/arkaia_woman_anniversary2_a.mdl", boutique = true, stats = {},
        price = 1200
    },

    ["ark_vetement_woman_armor_09"] = {
        name = "Armure Femme 09", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_armor_09/arkaia_woman_armor_09.mdl", stats = {} },

    ["ark_vetement_woman_coat_11"] = {
        name = "Manteau Femme 11", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_coat_11/arkaia_woman_coat_11.mdl", boutique = true, stats = {},
        price = 1000
    },

    ["ark_vetement_woman_dress_10"] = {
        name = "Robe Femme 10", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_dress_10/arkaia_woman_dress_10.mdl", boutique = true, stats = {},
        price = 500
    },

    ["ark_vetement_woman_dress_12"] = {
        name = "Robe Femme 12", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_dress_12/arkaia_woman_dress_12.mdl", boutique = true, stats = {},
        price = 1000
    },

    ["ark_vetement_woman_leathercoat_02"] = {
        name = "Manteau Cuir Femme 02", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_leathercoat_02/arkaia_woman_leathercoat_02.mdl", boutique = true, stats = {},
        price = 2500
    },

    ["ark_vetement_woman_longcoat_02"] = {
        name = "Long Manteau Femme 02", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_longcoat_02/arkaia_woman_longcoat_02.mdl", boutique = true, stats = {},
        price = 1500
    },

    ["ark_vetement_woman_overall_08"] = {
        name = "Salopette Femme 08", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_overall_08/arkaia_woman_overall_08.mdl", stats = {} },

    ["ark_vetement_woman_robe_01"] = {
        name = "Robe Femme 01", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_robe_01/arkaia_woman_robe_01.mdl", stats = {} },

    ["ark_vetement_woman_robe_03"] = {
        name = "Robe Femme 03", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_robe_03/arkaia_woman_robe_03.mdl", stats = {} },

    ["ark_vetement_woman_robe_09"] = {
        name = "Robe Femme 09", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_robe_09/arkaia_woman_robe_09.mdl", stats = {} },

    ["ark_vetement_woman_sailor"] = {
        name = "Uniforme Marin Femme", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_sailor/arkaia_woman_sailor.mdl", stats = {} },

    ["ark_vetement_woman_trainer_07"] = {
        name = "Tenue Entraîneur Femme 07", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_trainer_07/arkaia_woman_trainer_07.mdl", stats = {} },

    ["ark_vetement_woman_vest_01"] = {
        name = "Gilet Femme 01", description = "Un vêtement.", weight = 3.0, rarity = "commun", equipable = "vetement", stackable = false, consommable = false, model = "models/slayn/arkaia/arkaia_woman_vest_01/arkaia_woman_vest_01.mdl", stats = {} },

    -- Masque a gaz : protege de la maladie (ark_maladie) tant qu'il est PORTE, et ne
    -- cache pas le nom. Hors boutique, il se donne comme un objet T1 a T4.
    ["ark_masque_gaz"] = {name="Masque a gaz", description="Filtre l'air. Il protege du gaz tant qu'on le porte, mais ne soigne pas.", weight=0.5, rarity="rare", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/966/mask_medic_custom.mdl", stats={}, protege_gaz=true, garde_nom=true},
    ["ark_masque_0"] = {name="Masque", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask.mdl", stats={}, boutique = true, price = 1500},
    ["ark_masque_1"] = {name="Masque 1", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask1.mdl", stats={}, boutique = true, price = 1500},
    ["ark_masque_2"] = {name="Masque 2", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask2.mdl", stats={}, boutique = true, price = 5000},
    ["ark_masque_3"] = {name="Masque 3", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask3.mdl", stats={}, boutique = true, price = 1500},
    ["ark_masque_4"] = {name="Masque 4", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask4.mdl", stats={}, boutique = true, price = 2000},
    ["ark_masque_5"] = {name="Masque 5", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask5.mdl", stats={}, boutique = true, price = 1500},
    ["ark_masque_6"] = {name="Masque 6", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask6.mdl", stats={}, boutique = true, price = 1500},
    ["ark_masque_8"] = {name="Masque 8", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask8.mdl", stats={}, boutique = true, price = 3500},
    ["ark_masque_9"] = {name="Masque 9", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask9.mdl", stats={}, boutique = true, price = 5000},
    ["ark_masque_10"] = {name="Masque 10", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask10.mdl", stats={}, boutique = true, price = 2500},
    ["ark_masque_11"] = {name="Masque 11", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask11.mdl", stats={}, boutique = true, price = 1500},
    ["ark_masque_12"] = {name="Masque 12", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask12.mdl", stats={}, boutique = true, price = 2500},
    ["ark_masque_13"] = {name="Masque 13", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask13.mdl", stats={}, boutique = true, price = 10000},
    ["ark_masque_14"] = {name="Masque 14", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask14.mdl", stats={}, boutique = true, price = 10000},
    ["ark_masque_15"] = {name="Masque 15", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask15.mdl", stats={}, boutique = true, price = 5000},
    ["ark_masque_16"] = {name="Masque 16", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask16.mdl", stats={}, boutique = true, price = 10000},
    ["ark_masque_17"] = {name="Masque 17", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask17.mdl", stats={}, boutique = true, price = 3500},
    ["ark_masque_18"] = {name="Masque 18", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask18.mdl", stats={}, boutique = true, price = 5000},
    ["ark_masque_19"] = {name="Masque 19", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask19.mdl", stats={}, boutique = true, price = 5000},
    ["ark_masque_20"] = {name="Masque 20", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask20.mdl", stats={}, boutique = true, price = 5000},
    ["ark_masque_21"] = {name="Masque 21", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask21.mdl", stats={}, boutique = true, price = 350},
    ["ark_masque_22"] = {name="Masque 22", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask22.mdl", stats={}, boutique = true, price = 1500},
    ["ark_masque_23"] = {name="Masque 23", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask23.mdl", stats={}, boutique = true, price = 2500},
    ["ark_masque_24"] = {name="Masque 24", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask24.mdl", stats={}, boutique = true, price = 1500},
    ["ark_masque_25"] = {name="Masque 25", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask25.mdl", stats={}, boutique = true, price = 1500},
    ["ark_masque_26"] = {name="Masque 26", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask26.mdl", stats={}, boutique = true, price = 2500},
    ["ark_masque_27"] = {name="Masque 27", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask27.mdl", stats={}, boutique = true, price = 1500},
    ["ark_masque_28"] = {name="Masque 28", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask28.mdl", stats={}, boutique = true, price = 10000},
    ["ark_masque_29"] = {name="Masque 29", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask29.mdl", stats={}, boutique = true, price = 500},
    ["ark_masque_30"] = {name="Masque 30", description="Un masque.", weight=0.5, rarity="commun", equipable="masque", stackable=false, consommable=false, model="models/arkaia/slayn/742/mask30.mdl", stats={}, boutique = true, price = 10000},

    ["ark_chapeau_kaze"] = {
        name="Chapeau du Kazekage",
        description="Un chapeau traditionnel porté par le Kazekage du village de Sunagakure.",
        weight=0.3, rarity="legendaire", equipable="chapeau", stackable=false, consommable=false,
        model="models/arkaia/slayn/15/naruto_accessories/kazehat.mdl",
        boutique = false, price = 1,
        hatPos = Vector(5, 2, 0),
        hatAng = Angle(90, 0, 0),

        backModel = "models/arkaia/slayn/553/accessory_hat_kazekage_back/accessory_hat_kazekage_back.mdl",
        backPos = Vector(5, -5, 0),
        backAng = Angle(0, 0, 90)
    },
    ["ark_chapeau_hoka"] = {
        name="Chapeau du Hokage",
        description="Un chapeau traditionnel porté par le Hokage du village de Konohagakure.",
        weight=0.2, rarity="legendaire", equipable="chapeau", stackable=false, consommable=false,
        model="models/arkaia/slayn/15/naruto_accessories/hokagehat.mdl",
        boutique = false, price = 1,
        hatPos = Vector(5, 2, 0),
        hatAng = Angle(90, 0, 0),

        backModel = "models/arkaia/slayn/15/naruto_accessories/chapeauhokagedos.mdl",
        backPos = Vector(5, -5, 0),
        backAng = Angle(0, 0, 90)
    },
    ["ark_chapeau_mizu"] = {
        name="Chapeau du Mizukage",
        description="Un chapeau traditionnel porté par le Mizukage du village de Kirigakure.",
        weight=0.4, rarity="legendaire", equipable="chapeau", stackable=false, consommable=false,
        model="models/arkaia/slayn/15/naruto_accessories/mizuhat.mdl",
        boutique = false, price = 1,
        hatPos = Vector(5, 2, 0),
        hatAng = Angle(90, 0, 0),

        backModel = "models/arkaia/slayn/553/accessory_hat_mizukage_back/accessory_hat_mizukage_back.mdl",
        backPos = Vector(5, -5, 0),
        backAng = Angle(0, 0, 90)
    },
    ["ark_chapeau_nukenin"] = {
        name="Chapeau de Nukenin",
        description="Un chapeau porté par les Déserteur de leur village.",
        weight=0.4, rarity="legendaire", equipable="chapeau", stackable=false, consommable=false,
        model="models/arkaia/slayn/2/naruto_accessories/akatsuki hat.mdl",
        boutique = false, price = 1,
        hatPos = Vector(5, 2, 0),
        hatAng = Angle(90, 0, 0)
    },

    ["katana_1"] = {
        name = "Katana de base",
        description = "Un katana simple mais fiable, porté par de nombreux shinobis.",
        stackable = false,
        equipable = "arme",
        weight = 2,
        isSword = true,
        backModel = "models/slayn/arkaia/arkaia_c_katana/arkaia_c_katana.mdl",
        model = "models/slayn/arkaia/arkaia_c_katana/arkaia_c_katana.mdl",
        swordSWEP = "ark_swep_katana",
        rarity = "rare",
        backPos = Vector(15, -30, -5),
        backAng = Angle(30, 260, 55),
    },

    -- ── RYŪSETSUKA (竜雪華) — LA FLEUR DE NEIGE DU DRAGON ───────────────────
    --
    --  Forgée au Pays du Fer par le père de son porteur, blanche comme la neige
    --  et gravée de kanjis rouges. Elle ne se vend pas : elle se transmet.
    --
    --  PAS DE `price`, ET C'EST VOULU. Une lame qui reconnaît un maître unique
    --  n'a pas à passer par une boutique ; elle se donne à la main.
    --
    --  Le modèle s'appelle `dragontail` dans le pack livré. On garde le nom du
    --  fichier — le renommer voudrait dire réécrire les chemins internes du
    --  .mdl et de ses matériaux.
    ["ark_ryusetsuka"] = {
        name = "Ryūsetsuka",
        description = "« Fleur de Neige du Dragon ». Ses coups couvrent de givre. Plantée dans le sol, elle étend un lac de glace cerné d'aiguilles : qui s'y trouve ralentit et gèle, jusqu'à ce que tout éclate.",
        stackable = false, equipable = "arme", weight = 2, isSword = true,
        backModel = "models/toshi/arkaia/kr/dragontail.mdl",
        model = "models/toshi/arkaia/kr/dragontail.mdl",
        swordSWEP = "ark_swep_ryusetsuka",
        rarity = "legendaire",
        backPos = Vector(15, -30, -5), backAng = Angle(30, 260, 55),
    },

    -- ── Les katanas de forge ────────────────────────────────────────────────
    --
    --  Quatre paliers, forgés puis améliorés à la forge. Ce sont les SEULS
    --  équipements de l'artisanat qui n'existaient pas déjà : les cent autres
    --  (colliers, hauts, bas, bottes, gants, bagues) étaient en base avec leurs
    --  statistiques, et l'artisanat les reprend tels quels plutôt que d'en
    --  créer des jumeaux sans effet.
    --
    --  Même lame et même SWEP aux quatre paliers : ce qui monte, c'est
    --  `SWORD_DAMAGE`, un bonus PLAT ajouté aux dégâts de la lame.
    --
    --  CE N'EST PLUS UN BOOST. Les quatre paliers portaient `DAMAGE_AMP`, qui
    --  amplifie tout ce que son porteur inflige — jutsus compris. Un ninja qui
    --  ne dégainait jamais gagnait donc autant à porter un T4 que l'épéiste
    --  qui l'avait forgé, et l'écart entre les paliers ne se voyait pas : 45
    --  dégâts au T1 contre 50 au T4. `SWORD_DAMAGE` ne sort que par la lame.
    --
    --  Ces chiffres sont repris par le panneau d'équilibrage
    --  (`equip_<id>_SWORD_DAMAGE_lv1`) : ils se règlent en jeu, sans toucher au
    --  fichier.
    ["ark_katana_t1"] = {
        name = "Katana T1",
        icon = "ark_forge/icons/ark_forge_katana_t1",
        description = "Une lame de forge, simple et bien équilibrée.",
        stackable = false, equipable = "arme", weight = 2, isSword = true,
        backModel = "models/slayn/arkaia/arkaia_c_katana/arkaia_c_katana.mdl",
        model = "models/slayn/arkaia/arkaia_c_katana/arkaia_c_katana.mdl",
        swordSWEP = "ark_swep_katana",
        rarity = "commun", price = 3000,
        backPos = Vector(15, -30, -5), backAng = Angle(30, 260, 55),
        stats = { SWORD_DAMAGE = 0 },
    },

    ["ark_katana_t2"] = {
        name = "Katana T2",
        icon = "ark_forge/icons/ark_forge_katana_t2",
        description = "La lame a été repliée : elle tient mieux le fil.",
        stackable = false, equipable = "arme", weight = 2, isSword = true,
        backModel = "models/slayn/arkaia/arkaia_c_katana/arkaia_c_katana.mdl",
        model = "models/slayn/arkaia/arkaia_c_katana/arkaia_c_katana.mdl",
        swordSWEP = "ark_swep_katana",
        rarity = "rare", price = 9000,
        backPos = Vector(15, -30, -5), backAng = Angle(30, 260, 55),
        stats = { SWORD_DAMAGE = 5 },
    },

    ["ark_katana_t3"] = {
        name = "Katana T3",
        icon = "ark_forge/icons/ark_forge_katana_t3",
        description = "Acier argenté, trempe longue. Une arme de vétéran.",
        stackable = false, equipable = "arme", weight = 2, isSword = true,
        backModel = "models/slayn/arkaia/arkaia_c_katana/arkaia_c_katana.mdl",
        model = "models/slayn/arkaia/arkaia_c_katana/arkaia_c_katana.mdl",
        swordSWEP = "ark_swep_katana",
        rarity = "epique", price = 20000,
        backPos = Vector(15, -30, -5), backAng = Angle(30, 260, 55),
        stats = { SWORD_DAMAGE = 12 },
    },

    ["ark_katana_t4"] = {
        name = "Katana T4",
        icon = "ark_forge/icons/ark_forge_katana_t4",
        description = "Titane noir. Peu de forgerons vont jusque-là.",
        stackable = false, equipable = "arme", weight = 2, isSword = true,
        backModel = "models/slayn/arkaia/arkaia_c_katana/arkaia_c_katana.mdl",
        model = "models/slayn/arkaia/arkaia_c_katana/arkaia_c_katana.mdl",
        swordSWEP = "ark_swep_katana",
        rarity = "legendaire", price = 45000,
        backPos = Vector(15, -30, -5), backAng = Angle(30, 260, 55),
        stats = { SWORD_DAMAGE = 20 },
    },

    ["epee_foudre"] = {
        name = "Épée de la Foudre",
        description = "Lame légendaire forgée par la puissance de Raijin. Le porteur peut foudroyer ses ennemis sur sa trajectoire.",
        stackable = false,
        equipable = "arme",
        weight = 2,
        isSword = true,
        backModel = "models/slayn/arkaia/arkaia_dieu_de_la_foudre_1_2/arkaia_dieu_de_la_foudre_1_2.mdl",
        model = "models/slayn/arkaia/arkaia_dieu_de_la_foudre_1_2/arkaia_dieu_de_la_foudre_1_2.mdl",
        swordSWEP = "ark_swep_epee_foudre",
        rarity = "unique",

        backPos = Vector(15, 5, -10),
        backAng = Angle(220, 200, 0),
    },

    ["epee_foudre_rare"] = {
        name = "Épée de Foudre",
        description = "Épée rare projetant une traînée de foudre au sol, étourdissant les cibles touchées.",
        stackable = false,
        equipable = "arme",
        weight = 2,
        isSword = true,
        backModel = "models/arkaia/slayn/686/epee_props/katana_early/katana_early.mdl",
        model = "models/arkaia/slayn/686/epee_props/katana_early/katana_early.mdl",
        swordSWEP = "ark_swep_epee_foudre_rare",
        rarity = "rare",

        backPos = Vector(15, -30, -5),
        backAng = Angle(30, 260, 55),
    },

    ["shuriken_fuma"] = {
        name = "Shuriken Fuma",
        description = "Arme rare des Fuma : en Kenjutsu, lance un shuriken téléportable (E pour se téléporter).",
        stackable = false,
        equipable = "arme",
        weight = 1,
        isSword = true,
        backModel = "models/slayn/arkaia/arkaia_arme_shuriken/arkaia_arme_shuriken.mdl",
        model = "models/slayn/arkaia/arkaia_arme_shuriken/arkaia_arme_shuriken.mdl",
        swordSWEP = "ark_swep_fuma_shuriken",
        rarity = "rare",

        backPos = Vector(-10, 2, 5),
        backAng = Angle(0, 180, 90),
    },

    ["shinobu_no_kata"] = {
        name = "Shinobu No Kata",
        description = "Lame légendaire au tracé précis. Une technique secrète pourrait s'y rattacher un jour.",
        stackable = false,
        equipable = "arme",
        weight = 2,
        isSword = true,
        backModel = "models/slayn/arkaia/arkaia_weapon_sword_1/arkaia_weapon_sword_1.mdl",
        model = "models/slayn/arkaia/arkaia_weapon_sword_1/arkaia_weapon_sword_1.mdl",
        swordSWEP = "ark_swep_shinobu_no_kata",
        rarity = "legendaire",

        backPos = Vector(14, 4, -8),
        backAng = Angle(220, 200, 15),
    },

        ["samehada"] = {
        name = "Samehada",
        description = "Epée de la brume",
        stackable = false,
        equipable = "arme",
        weight = 2,
        isSword = true,
        backModel = "models/arkaia/slayn/23/w_samehada2.mdl",
        model = "models/arkaia/slayn/23/w_samehada2.mdl",
        swordSWEP = "ark_swep_samehada",
        rarity = "legendaire",
        price = 45000,

        backPos = Vector(15, 10, -10),
        backAng = Angle(220, 200, 20) },

["pipe_a_brume"] = {
    name = "Pipe à brume",
    description = "Une pipe ancestrale liée aux brumes. Invoque un nuage toxique autour du porteur.",
    stackable = false,
    equipable = "arme",
    weight = 2,
    isSword = true,
    backModel = "models/slayn/arkaia/arkaia_smoke_pipe/arkaia_smoke_pipe.mdl",
    model = "models/slayn/arkaia/arkaia_smoke_pipe/arkaia_smoke_pipe.mdl",
    swordSWEP = "ark_swep_epee_brume",
    rarity = "legendaire",

    backPos = Vector(15, 5, -10),
    backAng = Angle(220, 200, 0),
},

["epee_flamme"] = {
    name = "Épée de la Flamme",
    description = "Lame légendaire qui émet et manipule une grande quantité de feu, incinérant tout à proximité. La sphère verte au bout de la lame peut lancer des faisceaux lumineux en guise de signal.",
    stackable = false,
    equipable = "arme",
    weight = 2,
    isSword = true,
    backModel = "models/slayn/arkaia/arkaia_cosmetique_sword_10/arkaia_cosmetique_sword_10.mdl",
    model = "models/slayn/arkaia/arkaia_cosmetique_sword_10/arkaia_cosmetique_sword_10.mdl",
    swordSWEP = "ark_swep_epee_flamme",
    rarity = "legendaire",

    backPos = Vector(15, 5, -10),
    backAng = Angle(220, 200, 0),
},

["kubikiribocho"] = {
    name = "Kubikiribocho",
    description = "Épée légendaire de la Brume",
    stackable = false,
    equipable = "arme",
    weight = 3,
    isSword = true,
    backModel = "models/arkaia/slayn/23/w_kubikiribocho.mdl",
    model = "models/arkaia/slayn/23/w_kubikiribocho.mdl",
    swordSWEP = "ark_swep_kubikiribocho",
    rarity = "legendaire",

    backPos = Vector(20, 5, -15),
    backAng = Angle(220, 200, 20) },

["hiramekarei"] = {
    name = "Hiramekarei",
    description = "Épée jumelle de la Brume",
    stackable = false,
    equipable = "arme",
    weight = 2.5,
    isSword = true,
    backModel = "models/arkaia/slayn/23/w_hiramekarei.mdl",
    model = "models/arkaia/slayn/23/w_hiramekarei.mdl",
    swordSWEP = "ark_swep_hiramekarei",
    rarity = "legendaire",

    backPos = Vector(20, 7, -20),
    backAng = Angle(220, 200, 0) },

["jashinblade"] = {
    name = "Lame de Jashin",
    description = "Arme rituelle tranchante",
    stackable = false,
    equipable = "arme",
    weight = 2,
    isSword = true,
    backModel = "models/arkaia/slayn/23/w_jashinblade.mdl",
    model = "models/arkaia/slayn/23/w_jashinblade.mdl",
    swordSWEP = "ark_swep_jashinblade",
    rarity = "epique",

    backPos = Vector(12, 4, -6),
    backAng = Angle(220, 200, 4) },

["jashinblade_bis"] = {
    name = "Lame de Jashin (Bis)",
    description = "Arme rituelle tranchante, forgee dans les flammes.",
    stackable = false,
    equipable = "arme",
    weight = 2,
    isSword = true,
    backModel = "models/fire_model/arkaia/armes/jashin_bis.mdl",
    model = "models/fire_model/arkaia/armes/jashin_bis.mdl",
    swordSWEP = "ark_swep_jashinblade_bis",
    rarity = "epique",

    backPos = Vector(12, 4, -6),
    backAng = Angle(220, 200, 4) },

["yoko_scythe"] = {
    name = "Faux de Yoko",
    description = "Faux a longue lame, libere une vague noire qui stun et tp.",
    stackable = false,
    equipable = "arme",
    weight = 2,
    isSword = true,
    backModel = "models/fire_model/arkaia/armes_perso/yoko_scythe.mdl",
    model = "models/fire_model/arkaia/armes_perso/yoko_scythe.mdl",
    swordSWEP = "ark_swep_yoko_scythe",
    rarity = "epique",
    backPos = Vector(12, 4, -6),
    backAng = Angle(220, 200, 4) },

["lame_couperet"] = {
    name = "Lame Couperet",
    description = "Épée légendaire chargée de foudre raiton.",
    stackable = false,
    equipable = "arme",
    weight = 3,
    isSword = true,
    backModel = "models/slayn/arkaia/arkaia_sword_darui/arkaia_sword_darui.mdl",
    model = "models/slayn/arkaia/arkaia_sword_darui/arkaia_sword_darui.mdl",
    swordSWEP = "ark_swep_lame_couperet",
    rarity = "legendaire",

    backPos = Vector(-24.56, 11.41, 13.16),
    backAng = Angle(144.74, 13.16, -13.16) },

-- Arme personnalisee Enketsu : pas de modele de dos, l'equipage se dessine lui-meme (kenjutsu/lames_ailees).
["lames_ailees"] = {
    name = "Enketsu - Le Sang d'Encre",
    description = "Deux lames d'encre, une blanche et une noire, portées par deux créatures d'encre ailées. Une chaîne d'encre ramène qui l'on veut.",
    stackable = false,
    equipable = "arme",
    weight = 2,
    isSword = true,
    model = "models/slayn/arkaia/arkaia_lame_ailee_blanche/arkaia_lame_ailee_blanche.mdl",
    swordSWEP = "ark_swep_lames_ailees",
    rarity = "legendaire" },

-- Arme unique : la lance flotte aupres du porteur, pas de modele de dos (kenjutsu/chastiefol).
["chastiefol"] = {
    name = "Chastiefol",
    description = "Lance spirituelle d'ivoire et de jade. Elle flotte auprès de son porteur et frappe d'elle-même ; lancée, elle transperce tout sur sa ligne et éclate en croix de lumière. Sa cinquième forme se divise en une volée de lames de jade.",
    stackable = false,
    equipable = "arme",
    weight = 3,
    isSword = true,
    model = "models/slayn/arkaia/arkaia_chastiefol/arkaia_chastiefol.mdl",
    swordSWEP = "ark_swep_chastiefol",
    rarity = "legendaire" },

["rita"] = {
    name = "Rita",
    description = "La hache divine du soleil. Gigantesque et pourtant maniee d'une main, elle garde la chaleur de son porteur et la relache a volonte. Plus le soleil est haut, plus elle frappe fort. Celui qui la porte commande au Soleil cruel, a l'Armure solaire et a la Pression solaire.",
    stackable = false,
    equipable = "arme",
    weight = 6,
    isSword = true,
    -- rangee dans le dos quand elle n'est pas sortie (placement de depart : sh_ark_blade_defaults.lua)
    backModel = "models/slayn/arkaia/arkaia_rita/arkaia_rita.mdl",
    model = "models/slayn/arkaia/arkaia_rita/arkaia_rita.mdl",
    swordSWEP = "ark_swep_rita",
    rarity = "legendaire" },

-- Le pilon de poulet (kenjutsu/pilon) : on tape avec, et on le mange sans fin, au prix de sa silhouette.
["pilon"] = {
    name = "Pilon de poulet",
    description = "Un énorme pilon rôti, doré et fumant, qui ne s'épuise jamais. On peut taper avec, ou mordre dedans : chaque bouchée arrondit le ventre de celui qui le mange. Seul le chirurgien rend la ligne d'avant.",
    stackable = false,
    equipable = "arme",
    weight = 1,
    isSword = true,
    -- range a la ceinture quand il n'est pas sorti (placement de depart : sh_ark_blade_defaults.lua)
    backModel = "models/slayn/arkaia/arkaia_pilon/arkaia_pilon.mdl",
    model = "models/slayn/arkaia/arkaia_pilon/arkaia_pilon.mdl",
    swordSWEP = "ark_swep_pilon",
    rarity = "rare" },

-- Arme unique (commande c5976ec2, 29/11/2026) : deux dagues reliees par une chaine (kenjutsu/dagues). Rangees, elles
-- sont croisees a la ceinture (modele de la paire ; placement de depart : sh_ark_blade_defaults.lua) ; sorties, le rendu
-- les met dans les deux mains et au bout de leur chaine.
["dagues_maudites"] = {
    name = "Les Dagues Maudites",
    description = "Deux dagues surnaturelles aux lames noires et aux tranchants violets, reliées par une chaîne noire imprégnée d'énergie maudite. Leurs symboles gravés s'allument au combat. Celui qui les porte danse avec leurs chaînes, capture ses adversaires et les exécute dans le dos, mais les lames boivent peu à peu son chakra.",
    stackable = false,
    equipable = "arme",
    weight = 2,
    isSword = true,
    backModel = "models/slayn/arkaia/arkaia_dagues_maudites/arkaia_dagues_maudites_paire.mdl",
    model = "models/slayn/arkaia/arkaia_dagues_maudites/arkaia_dagues_maudites_paire.mdl",
    swordSWEP = "ark_swep_dagues_maudites",
    rarity = "legendaire" },

-- Arme personnalisee (ticket 121, 19/12/2026) : deux faucilles reliees par une longue chaine (kenjutsu/kusarigama).
-- Rangees, elles sont croisees au bas du dos (modele de la paire ; placement : sh_ark_blade_defaults.lua) ; sorties,
-- le rendu les met dans les deux mains et au bout de leur chaine.
["kusarigama_salamandre"] = {
    name = "Les faucilles de la salamandre",
    description = "山椒魚の鎖鎌. Deux faucilles aux lames noires parcourues de veines violettes, une salamandre sculptée sur chacune, reliées par une longue chaîne noire. Leur fil suinte un venin vert : chaque coup qui touche empoisonne un peu plus. Celui qui les porte peut faire tournoyer la faucille en un éventail de cinq coups devant lui.",
    stackable = false,
    equipable = "arme",
    weight = 2,
    isSword = true,
    backModel = "models/slayn/arkaia/arkaia_kusarigama/arkaia_kusarigama_paire.mdl",
    model = "models/slayn/arkaia/arkaia_kusarigama/arkaia_kusarigama_paire.mdl",
    swordSWEP = "ark_swep_kusarigama_salamandre",
    rarity = "legendaire" },

["miroir_souverain"] = {
    name = "Miroir du Souverain",
    description = "Le bouclier d'or des Sabaku, frappe du kanji du sable. Porte a la ceinture (place et taille au choix : Modifier la position), il se forme dans le sable quand on le leve et y retourne quand on le range. Tenu au bras, il rend son porteur plus resistant ; sa garde fait face a l'adversaire le plus proche. Celui qui le porte peut se retrancher sous la Couronne Imperiale, un dome de sable qui encaisse les coups a sa place jusqu'a ceder, et relacher en Sable Reflechi tout le sable que ses techniques ont nourri.",
    stackable = false,
    equipable = "arme",
    weight = 5,
    isSword = true,
    model = "models/slayn/arkaia/arkaia_miroir_souverain/arkaia_miroir_souverain.mdl",
    swordSWEP = "ark_swep_miroir",
    rarity = "legendaire" },

["lame_chakra"] = {
    name = "Lame de Chakra",
    description = "Une lame dans laquelle on peut faire circuler son chakra. Rapide et mortelle entre des mains expertes.",
    stackable = false,
    equipable = "arme",
    weight = 1,
    isSword = true,
    backModel = "models/slayn/arkaia/arkaia_ninjapoing_1_2/arkaia_ninjapoing_1_2.mdl",
    model = "models/slayn/arkaia/arkaia_ninjapoing_1_2/arkaia_ninjapoing_1_2.mdl",
    swordSWEP = "ark_swep_lame_chakra",
    rarity = "rare",

    backPos = Vector(10, 5, -5),
    backAng = Angle(220, 200, 0) },

["epee_persee"] = {
    name = "Épée de Kibutsuji",
    description = "Lame maudite imprégnée de flammes noires. Son slash laisse une trainée dévastatrice sur son passage.",
    stackable = false,
    equipable = "arme",
    weight = 2,
    isSword = true,
    backModel = "models/slayn/arkaia/arkaia_sword_persee/arkaia_sword_persee.mdl",
    model = "models/slayn/arkaia/arkaia_sword_persee/arkaia_sword_persee.mdl",
    swordSWEP = "ark_swep_persee",
    rarity = "legendaire",

    backPos = Vector(15, 5, -10),
    backAng = Angle(220, 200, 20) },

["shibuki"] = {
    name = "Shibuki",
    description = "Épée explosive de la Brume",
    stackable = false,
    equipable = "arme",
    weight = 3,
    isSword = true,
    backModel = "models/arkaia/slayn/23/w_shibuki.mdl",
    model = "models/arkaia/slayn/23/w_shibuki.mdl",
    swordSWEP = "ark_swep_shibuki",
    rarity = "legendaire",

    backPos = Vector(15, 5, -10),
    backAng = Angle(230, 200, 0) },

["kotetsu"] = {
    name = "Kotetsu",
    description = "Sabre tranchant au fil aiguisé.",
    stackable = false,
    equipable = "arme",
    weight = 3,
    isSword = true,
    backModel = "models/slayn/arkaia/arkaia_sword_kotetsu_1/arkaia_sword_kotetsu_1.mdl",
    model = "models/slayn/arkaia/arkaia_sword_kotetsu_1/arkaia_sword_kotetsu_1.mdl",
    swordSWEP = "ark_swep_kotetsu",
    rarity = "legendaire",

    backPos = Vector(15, 5, -10),
    backAng = Angle(230, 200, 0),
    backScale = 1.4 },

["corail"] = {
    name = "Gourdin de Corail",
    description = "Gourdin de corail unique. Coup spécial Prison de Corail : invoque un mur de corail qui avance et étourdit les ennemis sur son passage.",
    stackable = false,
    equipable = "arme",
    weight = 3,
    isSword = true,
    backModel = "models/slayn/arkaia/arkaia_claw_1/arkaia_claw_1.mdl",
    model = "models/slayn/arkaia/arkaia_claw_1/arkaia_claw_1.mdl",
    swordSWEP = "ark_swep_corail",
    rarity = "legendaire",

    backPos = Vector(15, 5, -10),
    backAng = Angle(230, 200, 0) },

["enma"] = {
    name = "Bâton d'Enma",
    description = "Bâton légendaire du Troisième Hokage. Coup spécial : le bâton s'allonge et augmente massivement la portée des attaques pendant 20 secondes.",
    stackable = false,
    equipable = "arme",
    weight = 3,
    isSword = true,
    backModel = "models/slayn/arkaia/arkaia_jutsu_hiruzen_baton_henma_worldmodel/arkaia_jutsu_hiruzen_baton_henma_worldmodel.mdl",
    model = "models/slayn/arkaia/arkaia_jutsu_hiruzen_baton_henma_worldmodel/arkaia_jutsu_hiruzen_baton_henma_worldmodel.mdl",
    swordSWEP = "ark_swep_enma",
    rarity = "legendaire",

    backPos = Vector(51.15, -26.14, 16.51),
    backAng = Angle(215.54, 257.83, 388.52) },

["lame_hashira"] = {
    name = "Lame Hashira",
    description = "Lame légendaire des Piliers, capable de provoquer un séisme dévastateur.",
    stackable = false,
    equipable = "arme",
    weight = 3,
    isSword = true,
    backModel = "models/slayn/arkaia/arkaia_sword_18/arkaia_sword_18.mdl",
    model = "models/slayn/arkaia/arkaia_sword_18/arkaia_sword_18.mdl",
    swordSWEP = "ark_swep_lame_hashira",
    rarity = "legendaire",

    backPos = Vector(-1.94, 6.22, -21.47),
    backAng = Angle(6.02, 280, 1.00) },

["scellement_de_feu"] = {
    name = "Scellement du Feu",
    description = "Lame légendaire forgée par les dieux du sable. Chaque coupe libère une flamme ardente ; son élu peut déchaîner des vagues de Sakin pour étourdir ses ennemis.",
    stackable = false,
    equipable = "arme",
    weight = 3,
    isSword = true,
    backModel = "models/fire_model/arkaia/itononome/sword_itononome_land.mdl",
    model     = "models/fire_model/arkaia/itononome/sword_itononome_land.mdl",
    swordSWEP = "ark_swep_scellement_de_feu",
    rarity    = "legendaire",

    backPos = Vector(-1.94, 6.22, -21.47),
    backAng = Angle(6.02, 280, 1.00) },

["nuibari"] = {
    name = "Nuibari",
    description = "Épée fine et perforante de la Brume",
    stackable = false,
    equipable = "arme",
    weight = 1.8,
    isSword = true,
    backModel = "models/arkaia/slayn/23/w_nuibari.mdl",
    model = "models/arkaia/slayn/23/w_nuibari.mdl",
    swordSWEP = "ark_swep_nuibari",
    rarity = "legendaire",

    backPos = Vector(13, 4, -8),
    backAng = Angle(220, 200, 0) },

["kabutowari"] = {
    name = "Kabutowari",
    description = "Épée fendoir de la Brume, capable de briser toute défense.",
    stackable = false,
    equipable = "arme",
    weight = 3.5,
    isSword = true,
    backModel = "models/arkaia/slayn/10/kabutowari 1 part/kabutowari 1 part.mdl",
    backModel2 = "models/arkaia/slayn/10/kabutowari 2 part/kabutowari 2 part.mdl",
    model = "models/arkaia/slayn/10/kabutowari 1 part/kabutowari 1 part.mdl",
    swordSWEP = "ark_swep_kabutowari",
    rarity = "legendaire",

    backPos = Vector(5, 8, 0),
    backAng = Angle(130, 200, -5),

    backPos2 = Vector(5, 8, 0),
    backAng2 = Angle(-20, 20, 20),
},

["kiba"] = {
    name = "Kiba",
    description = "Lames doubles conductrices de foudre",
    stackable = false,
    equipable = "arme",
    weight = 2.2,
    isSword = true,

    backModel = "models/arkaia/slayn/10/kurosuki.mdl",
    backModel2 = "models/arkaia/slayn/10/kurosuki.mdl",
    model = "models/arkaia/slayn/10/kurosuki.mdl",

    swordSWEP = "ark_swep_kiba",
    rarity = "legendaire",

    backPos = Vector(10, 3, -3),
    backAng = Angle(20, 200, 0),

    backPos2 = Vector(10, 3, 3),
    backAng2 = Angle(-15, 200, 0),
},

["gunbai"] = {
    name = "Gunbai",
    description = "Éventail de guerre légendaire",
    stackable = false,
    equipable = "arme",
    weight = 3,
    isSword = true,
    backModel = "models/arkaia/slayn/23/w_gunbai.mdl",
    model = "models/arkaia/slayn/23/w_gunbai.mdl",
    swordSWEP = "ark_swep_gunbai",
    rarity = "legendaire",

    backPos = Vector(12, 5, -8),
    backAng = Angle(220, 200, 0) },

["eventail"] = {
    name = "Éventail",
    description = "Un éventail de combat redoutable, capable de déchaîner des rafales tranchantes.",
    stackable = false,
    equipable = "arme",
    weight = 2.5,
    isSword = true,
    backModel = "models/slayn/arkaia/arkaia_arme_epouventail_close/arkaia_arme_epouventail_close.mdl",
    model = "models/slayn/arkaia/arkaia_arme_epouventail/arkaia_arme_epouventail.mdl",
    swordSWEP = "ark_swep_eventail",
    rarity = "legendaire",

    backPos = Vector(12, 5, -13),
    backAng = Angle(0, 95, -45) },

["bubulle"] = {
    name = "Bubulle",
    description = "Arme rare aquatique : M1 projette des bulles offensives drainant le chakra de la cible. Clic droit invoque une immense bulle dans laquelle le porteur flotte à grande vitesse avec régénération progressive.",
    stackable = false,
    equipable = "arme",
    weight = 1.5,
    isSword = true,
    backModel = "models/fire_model/arkaia/armes_perso/carmel_buble.mdl",
    model     = "models/fire_model/arkaia/armes_perso/carmel_buble.mdl",
    swordSWEP = "ark_swep_bubulle",
    rarity    = "rare",
    backPos   = Vector(25.24, 40.00, 1.63),
    backAng   = Angle(261.62, 214.82, 51.99),
},

-- Arme de la categorie Hiraishin (weapon_ark_minato_kunai, addon ark_minato) : les clics
-- passent par les techniques apprises, seul l'enchainement au corps a corps vient de l'arme.
-- Rangee, elle pend a la cuisse droite (reglage pose au labo sur l'os Spine2).
["kunai_dieu_foudre"] = {
    name = "Kunai du Dieu de la Foudre",
    description = "Kunai à trois branches marqué d'un sceau. Clic gauche : enchaînement au corps à corps. Avec les techniques Hiraishin : clic droit pour lancer un kunai, E pour s'y téléporter, R pour le ramasser.",
    stackable = false,
    equipable = "arme",
    weight = 0.5,
    isSword = true,
    backModel = "models/slayn/arkaia/arkaia_hirai/minato/kunai_hiraishin.mdl",
    model     = "models/slayn/arkaia/arkaia_hirai/minato/kunai_hiraishin.mdl",
    swordSWEP = "weapon_ark_minato_kunai",
    rarity    = "legendaire",
    backScale = 0.46,
    backPos   = Vector(-21.6, 0.3, -9.9),
    backAng   = Angle(-90, -135, 60),
},

["madara_sword"] = {
    name = "Faux",
    description = "La faux legendaire . Une arme redoutable capable de declencher un combo devastateur.",
    stackable = false,
    equipable = "arme",
    weight = 2,
    isSword = true,
    backModel = "models/slayn/arkaia/arkaia_fauxmadara/arkaia_fauxmadara.mdl",
    model = "models/slayn/arkaia/arkaia_fauxmadara/arkaia_fauxmadara.mdl",
    swordSWEP = "ark_swep_madara_sword",
    rarity = "legendaire",

    backPos = Vector(15, 5, -10),
    backAng = Angle(220, 200, 0) },

["faux_saiya"] = {
    name = "Faux Saiya",
    description = "Une faux ancestrale imprégnée de chakra. Chaque coup inflige un saignement et sa technique secrète propulse l'ennemi dans les airs.",
    stackable = false,
    equipable = "arme",
    weight = 2,
    isSword = true,
    backModel = "models/arkaia/slayn/359/fauxtoumtoum.mdl",
    model = "models/arkaia/slayn/359/fauxtoumtoum.mdl",
    swordSWEP = "ark_swep_faux_saiya",
    rarity = "legendaire",

    backPos = Vector(15, 5, -10),
    backAng = Angle(220, 200, 0) },

["kaguya_clematite_sword"] = {
    name = "Danse de la Clématite",
    description = "Une épée faite d'os solides, créée par le clan Kaguya.",
    stackable = false,
    equipable = "arme",
    weight = 0,
    isSword = true,
    backModel = "models/arkaia/slayn/708/ark_go/kim_sword.mdl",
    model = "models/arkaia/slayn/708/ark_go/kim_sword.mdl",
    swordSWEP = "ark_swep_kaguya_sword",
    rarity = "rare",

    backPos = Vector(12, 5, -8),
    backAng = Angle(220, 200, 0) },

    ["griffes"] = {
        name = "Griffes",
        description = "Une paire de griffes redoutables.",
        stackable = false,
        equipable = "arme",
        weight = 2.0,
        isSword = true,

        backModel = "models/slayn/arkaia/arkaia_griffe_2_2/arkaia_griffe_2_2.mdl",
        backModel2 = "models/slayn/arkaia/arkaia_griffe_1/arkaia_griffe_1.mdl",
        model = "models/slayn/arkaia/arkaia_griffe_2_2/arkaia_griffe_2_2.mdl",

        swordSWEP = "ark_swep_griffes",
        rarity = "legendaire",

        backPos = Vector(-5, 5, 8),
        backAng = Angle(90, 0, 0),

        backPos2 = Vector(-5, 5, -8),
        backAng2 = Angle(90, 0, 180),
    },

["ark_ramen"] = {
    name = "Bol de Ramen",
    description = "Un délicieux bol de ramen chaud.",
    weight = 0.5,
    rarity = "commun",
    stackable = true,
    consommable = true,
    model = "models/arkaia/slayn/399/ramen_bowl.mdl",
    price = 50,
    -- MANGER PREND DU TEMPS, ET CA SE VOIT.
    --
    -- Le bol se vidait en un clic silencieux. Il se mange maintenant : une
    -- emote pour les gens autour, l'animation de repas, une barre en bas de
    -- l'ecran, et pas de mode combat tant qu'on a la bouche pleine. On marche
    -- pendant, en revanche.
    --
    -- La faim n'est creditee qu'a la FIN : se faire frapper coupe le repas, et
    -- un repas coupe ne nourrit pas.
    OnUse = function(ply)
        if not ARK_RPACTION or not ARK_RPACTION.Start then
            if Ark_AddHunger then Ark_AddHunger(ply, 100) end
            return
        end

        return ARK_RPACTION.Start(ply, {
            id    = "repas_ramen",
            me    = "mange un bol de ramen",
            label = "Repas",
            duree = 9.3,
            anim  = "arkaia_repas_debout",
            onDone = function(p)
                if Ark_AddHunger then Ark_AddHunger(p, 100) end
            end,
        })
    end
},

-- GOURDE D'EAU : objet de la soif (08/12/2026), soif RETIREE le 14/12/2026 (Slayn : « On peut revert ça, hein…
-- retirer le système de soif »). L'objet reste défini pour les sacs qui en ont encore une : elle se boit sans
-- effet et quitte le sac (un consommable sans OnUse serait refusé par l'inventaire et resterait coincé).
["ark_gourde_eau"] = {
    name = "Gourde d'eau",
    description = "Une gourde d'eau fraîche.",
    weight = 0.4,
    rarity = "commun",
    stackable = true,
    consommable = true,
    model = "models/slayn/arkaia/arkaia_sm_b_012_waterbottle_01a/arkaia_sm_b_012_waterbottle_01a.mdl",
    price = 20,
    OnUse = function(ply) end
},

["ark_marionette_dos"] = {
    name = "Marionette dans le Dos 1",
    description = "Une marionette dans le dos.",
    weight = 1.0,
    rarity = "commun",
    equipable = "sac_a_dos",
    stackable = false,
    consommable = false,
    model = "models/slayn/arkaia/arkaia_backpuppet/arkaia_backpuppet.mdl",
    price = 1,
    backpackPos = Vector(-47, -1, 0),
    backpackAng = Angle(-90, -180, 0),
    scale = 1.0,
    stats = {
        MAX_WEIGHT = 10
    }
},
["ark_marionette_dos_deux"] = {
    name = "Marionette dans le Dos 2",
    description = "Une marionette dans le dos.",
    weight = 1.0,
    rarity = "commun",
    equipable = "sac_a_dos",
    stackable = false,
    consommable = false,
    model = "models/slayn/arkaia/arkaia_backpuppet/arkaia_backpuppet.mdl",
    price = 1,
    backpackPos = Vector(-47, -1, 0),
    backpackAng = Angle(-90, -180, 0),
    scale = 1.0,
    stats = {
        MAX_WEIGHT = 10
    }
},
["ark_marionette_dos_trois"] = {
    name = "Marionette dans le Dos 3",
    description = "Une marionette dans le dos.",
    weight = 1.0,
    rarity = "commun",
    equipable = "sac_a_dos",
    stackable = false,
    consommable = false,
    model = "models/arkaia/slayn/686/backpuppet_kameto.mdl",
    price = 1,
    backpackPos = Vector(-47, -1, 0),
    backpackAng = Angle(-90, -180, 0),
    scale = 1.0,
    stats = {
        MAX_WEIGHT = 10
    }
},
["ark_marionette_dos_quatre"] = {
    name = "Marionette dans le Dos 4",
    description = "Une marionette dans le dos.",
    weight = 1.0,
    rarity = "commun",
    equipable = "sac_a_dos",
    stackable = false,
    consommable = false,
    model = "models/arkaia/slayn/668/kankuro_dos_black.mdl",
    price = 1,
    backpackPos = Vector(-3, -1, 0),
    backpackAng = Angle(-90, -180, 0),
    scale = 1.0,
    stats = {
        MAX_WEIGHT = 10
    }
},
["ark_cape_hokage"] = {
    name = "Cape de Hokage",
    description = "La cape du Hokage de Konohagakure.",
    weight = 1.0,
    rarity = "legendaire",
    equipable = "sac_a_dos",
    stackable = false,
    consommable = false,
    model = "models/slayn/arkaia/arkaia_cap_hokage/arkaia_cap_hokage.mdl",
    price = 1,
    backpackPos = Vector(-57, -10, 0.5),
    backpackAng = Angle(-180, -80, -90),
    scale = 1.2,
    stats = {
        MAX_WEIGHT = 5
    }
},
["ark_cape_mizukage"] = {
    name = "Cape de Mizukage",
    description = "La cape du Mizukage de Kirigakure.",
    weight = 1.0,
    rarity = "legendaire",
    equipable = "sac_a_dos",
    stackable = false,
    consommable = false,
    model = "models/slayn/arkaia/arkaia_cap_mizukage/arkaia_cap_mizukage.mdl",
    price = 1,
    backpackPos = Vector(-57, -10, 0.5),
    backpackAng = Angle(-180, -80, -90),
    scale = 1.2,
    stats = {
        MAX_WEIGHT = 5
    }
},
    ["ark_sac_1"] = {
        name = "Sac 1",
        description = "Un sac.",
        weight = 1.0,
        rarity = "commun",
        equipable = "sac_a_dos",
        stackable = false,
        consommable = false,
        model = "models/arkaia/slayn/376/sacadosnaruto.mdl",
        price = 1,
        backpackPos = Vector(-59, -10, 0),
        backpackAng = Angle(-180, -80, -90),
        scale = 1.2,
        stats = {
            MAX_WEIGHT = 5
        }
    },

    ["ark_jarre_membre"] = {
        name = "Jarre Membre",
        description = "Une jarre portée sur le dos.",
        weight = 1.0,
        rarity = "commun",
        equipable = "sac_a_dos",
        stackable = false,
        consommable = false,
        model = "models/slayn/arkaia/arkaia_hyoutan/arkaia_hyoutan.mdl",
        backpackModel = "models/slayn/arkaia/arkaia_hyoutan/arkaia_hyoutan.mdl",
        price = 1,
        backpackPos = Vector(0, -10, 0),
        backpackAng = Angle(-110, 180, 0),
        scale = 1.0,
        stats = {}
    },
    ["ark_jarre_chef"] = {
        name = "Jarre Chef",
        description = "La jarre grise du chef.",
        weight = 1.0,
        rarity = "rare",
        equipable = "sac_a_dos",
        stackable = false,
        consommable = false,
        model = "models/slayn/arkaia/arkaia_hyoutan_grey/arkaia_hyoutan_grey.mdl",
        backpackModel = "models/slayn/arkaia/arkaia_hyoutan_grey/arkaia_hyoutan_grey.mdl",
        price = 1,
        backpackPos = Vector(0, -10, 0),
        backpackAng = Angle(-110, 180, 0),
        scale = 1.0,
        stats = {}
    },
    ["ark_jarre_sakin"] = {
        name = "Jarre Sakin",
        description = "La jarre du Sakin, contenant de la poussière d'or.",
        weight = 1.0,
        rarity = "legendaire",
        equipable = "sac_a_dos",
        stackable = false,
        consommable = false,
        model = "models/slayn/arkaia/arkaia_hyoutan2/arkaia_hyoutan2.mdl",
        backpackModel = "models/slayn/arkaia/arkaia_hyoutan2/arkaia_hyoutan2.mdl",
        price = 1,
        backpackPos = Vector(0, -10, 0),
        backpackAng = Angle(-110, 180, 0),
        scale = 1.0,
        stats = {}
    },

    ["flute_son"] = {
        name = "Flûte à Son",
        description = "Une flûte en bois capable de canaliser le chakra en ondes sonores dévastatrices.",
        stackable = false,
        equipable = "arme",
        weight = 1.0,
        isSword = true,
        backModel = "models/arkaia/slayn/1124/music/flute/woodflute.mdl",
        model = "models/arkaia/slayn/1124/music/flute/woodflute.mdl",
        swordSWEP = "ark_swep_flute",
        rarity = "legendaire",
        price = 30000,

        backPos = Vector(-10, 0, 9),
        backAng = Angle(0, 135, 0),
        backScale = 1.5,
    },

    -- La piece d'Avarice (kenjutsu/piece) : pile ou face au clic gauche, une piece lancee a quelqu'un au clic droit.
    -- Rangee, elle est dans la poche (pas de backModel : rien au dos).
    ["piece_avarice"] = {
        name = "Pièce d'Avarice",
        description = "Une pièce d'or frappée au buste de son propriétaire, bandeau de Konoha en travers de l'œil. Au revers, un « 1 » et un seul mot : Avarice. On la fait sauter du pouce pour s'en remettre au sort, ou on la lance à qui l'a méritée.",
        stackable = false,
        equipable = "arme",
        weight = 0.1,
        isSword = true,
        model = "models/slayn/arkaia/arkaia_piece_avarice/arkaia_piece_avarice.mdl",
        swordSWEP = "ark_swep_piece_avarice",
        rarity = "legendaire",
    },

    ["ark_pet_akamaru_puppy"] = {
        name = "Chiot",
        description = "Un jeune chiot Inuzuka fidèle.",
        weight = 0.5,
        rarity = "commun",
        equipable = "pet",
        stackable = false,
        consommable = false,
        model = "models/slayn/arkaia/arkaia_akamaru/arkaia_akamaru.mdl",
        price = 0 },
    ["ark_pet_akamaru_adult"] = {
        name = "Chien Adulte",
        description = "Un chien Inuzuka adulte puissant.",
        weight = 1.0,
        rarity = "rare",
        equipable = "pet",
        stackable = false,
        consommable = false,
        model = "models/slayn/arkaia/arkaia_akamaruadulte/arkaia_akamaruadulte.mdl",
        price = 0 },

    ["ark_animal_chat"] = {
        name = "Chat Noir", description = "Un chat noir qui vous suit partout.", weight = 0.5, rarity = "commun",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_narutocat/arkaia_narutocat.mdl", skin = 0, price = 1500
    },
    ["ark_animal_chat_rayure"] = {
        name = "Chat Raye", description = "Un chat raye tres mignon.", weight = 0.5, rarity = "commun",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_narutocat/arkaia_narutocat.mdl", skin = 1, price = 1500
    },
    ["ark_animal_chat_blanc"] = {
        name = "Chat Blanc", description = "Un chat blanc elegant.", weight = 0.5, rarity = "commun",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_narutocat/arkaia_narutocat.mdl", skin = 2, price = 1500
    },
    ["ark_animal_chat_ninja1"] = {
        name = "Chat Ninja", description = "Un chat ninja furtif.", weight = 0.5, rarity = "rare",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_chat1/arkaia_chat1.mdl", skin = 0, price = 2000
    },
    ["ark_animal_chat_ninja2"] = {
        name = "Chat Ninja 2", description = "Un chat ninja aux reflexes affutes.", weight = 0.5, rarity = "rare",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_chat2/arkaia_chat2.mdl", skin = 0, price = 2000
    },

    ["ark_animal_chien_blanc"] = {
        name = "Chien Blanc", description = "Un chien blanc fidele.", weight = 0.5, rarity = "commun",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_narutodog/arkaia_narutodog.mdl", skin = 0, price = 1500
    },
    ["ark_animal_chien_marron"] = {
        name = "Chien Marron", description = "Un chien marron affectueux.", weight = 0.5, rarity = "commun",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_narutodog/arkaia_narutodog.mdl", skin = 1, price = 1500
    },
    ["ark_animal_chien_noir"] = {
        name = "Chien Noir", description = "Un chien noir protecteur.", weight = 0.5, rarity = "commun",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_narutodog/arkaia_narutodog.mdl", skin = 2, price = 1500
    },

    ["ark_animal_cochon"] = {
        name = "Cochon", description = "Un cochon tres mignon.", weight = 0.5, rarity = "commun",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_narutopig/arkaia_narutopig.mdl", skin = 0, price = 1500
    },

    ["ark_animal_ecureuil"] = {
        name = "Ecureuil", description = "Un petit ecureuil agile.", weight = 0.5, rarity = "rare",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_ecureus/arkaia_ecureus.mdl", skin = 0, price = 2000
    },

    ["ark_animal_basilik"] = {
        name = "Basilik", description = "Un serpent venimeux.", weight = 0.5, rarity = "rare",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_serpent3/arkaia_serpent3.mdl", skin = 0, price = 2500
    },
    ["ark_animal_basilik2"] = {
        name = "Basilik 2", description = "Un serpent aux ecailles sombres.", weight = 0.5, rarity = "rare",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_serpent1/arkaia_serpent1.mdl", skin = 0, price = 2500
    },
    ["ark_animal_basilik3"] = {
        name = "Basilik 3", description = "Un serpent aux ecailles claires.", weight = 0.5, rarity = "rare",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_serpent2/arkaia_serpent2.mdl", skin = 0, price = 2500
    },

    ["ark_animal_singe"] = {
        name = "Singe", description = "Un singe malicieux.", weight = 0.5, rarity = "rare",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_eto_monkey/arkaia_eto_monkey.mdl", skin = 0, price = 2500
    },

    ["ark_animal_limace"] = {
        name = "Limace", description = "Une limace invocatrice.", weight = 0.5, rarity = "legendaire",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_katsuyu/arkaia_katsuyu.mdl", skin = 0, price = 3000
    },

    ["ark_animal_scorpion"] = {
        name = "Scorpion", description = "Un scorpion redoutable.", weight = 0.5, rarity = "rare",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_scorpion/arkaia_scorpion.mdl", skin = 0, price = 0, unavailable = true
    },

    ["ark_animal_araignee"] = {
        name = "Araignee", description = "Une araignee geante.", weight = 0.5, rarity = "rare",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_spider/arkaia_spider.mdl", skin = 0, price = 2500
    },

    ["ark_animal_salamandre"] = {
        name = "Salamandre", description = "Une salamandre de feu.", weight = 0.5, rarity = "rare",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_salamandre/arkaia_salamandre.mdl", skin = 0, price = 0, unavailable = true
    },

    ["ark_animal_tapir"] = {
        name = "Tapir", description = "Un tapir mangeur de reves.", weight = 0.5, rarity = "legendaire",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_baku/arkaia_baku.mdl", skin = 0, price = 3000
    },

    ["ark_animal_tortue"] = {
        name = "Tortue", description = "Une tortue sage.", weight = 0.5, rarity = "rare",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_tortue/arkaia_tortue.mdl", skin = 0, price = 2000
    },

    ["ark_animal_aigle"] = {
        name = "Aigle", description = "Un aigle majestueux. Se pose sur votre epaule quand vous etes immobile.", weight = 0.5, rarity = "legendaire",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_hawk_anim/arkaia_hawk_anim.mdl", skin = 0, price = 3500
    },

    ["ark_animal_fantome_rose"] = {
        name = "Fantome Rose", description = "Un fantome rose spectral.", weight = 0.5, rarity = "legendaire",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_ghost_no_hat_s/arkaia_ghost_no_hat_s.mdl", skin = 0, price = 3000
    },
    ["ark_animal_fantome"] = {
        name = "Fantome", description = "Un fantome etheree.", weight = 0.5, rarity = "legendaire",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_ghost_no_hat/arkaia_ghost_no_hat.mdl", skin = 0, price = 3000
    },

    ["ark_animal_poulet"] = {
        name = "Poulet", description = "Un poulet courageux.", weight = 0.5, rarity = "commun",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_chiken_2/arkaia_chiken_2.mdl", skin = 0, price = 1500
    },

    ["ark_animal_lapin"] = {
        name = "Lapin", description = "Un lapin rapide.", weight = 0.5, rarity = "commun",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_rabbit_escape/arkaia_rabbit_escape.mdl", skin = 0, price = 1500
    },

    ["ark_animal_crapaud_guerrier"] = {
        name = "Crapaud Guerrier", description = "Un crapaud arme et pret au combat.", weight = 0.5, rarity = "legendaire",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_gamaken/arkaia_gamaken.mdl", skin = 0, price = 3500
    },
    ["ark_animal_crapaud_normal"] = {
        name = "Crapaud", description = "Un crapaud invocateur.", weight = 0.5, rarity = "rare",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_gamaken_noweapons/arkaia_gamaken_noweapons.mdl", skin = 0, price = 2500
    },
    ["ark_animal_gamabunta"] = {
        name = "Gamabunta", description = "Le chef des crapauds.", weight = 0.5, rarity = "legendaire",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/arkaia/slayn/1/gamabunta/gamabunta.mdl", skin = 0, price = 3500
    },
    ["ark_animal_petit_crapaud"] = {
        name = "Petit Crapaud", description = "Un petit crapaud adorable.", weight = 0.5, rarity = "commun",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_frog2/arkaia_frog2.mdl", skin = 0, price = 1500
    },

    ["ark_animal_serpent_ermite"] = {
        name = "Serpent Ermite", description = "Un serpent sacre des ermites.", weight = 0.5, rarity = "legendaire",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_aoda_white/arkaia_aoda_white.mdl", skin = 0, price = 3500
    },
    ["ark_animal_serpent_ermite2"] = {
        name = "Serpent Ermite 2", description = "Un second serpent sacre.", weight = 0.5, rarity = "legendaire",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_aoda2/arkaia_aoda2.mdl", skin = 0, price = 0, unavailable = true
    },

    ["ark_animal_ningame"] = {
        name = "Ningame", description = "Une tortue ninja legendaire.", weight = 0.5, rarity = "legendaire",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_niingame/arkaia_niingame.mdl", skin = 0, price = 3000
    },

    ["ark_animal_furet"] = {
        name = "Furet Ninja", description = "Un furet rapide et agile.", weight = 0.5, rarity = "rare",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_furet_v2/arkaia_furet_v2.mdl", skin = 0, price = 2000
    },
    ["ark_animal_furet_noir"] = {
        name = "Furet Ninja Noir", description = "Un furet sombre et furtif.", weight = 0.5, rarity = "rare",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_furetprout2/arkaia_furetprout2.mdl", skin = 0, price = 2000
    },

    ["ark_animal_kakuzu1"] = {
        name = "Monstre Kakuzu", description = "Un masque vivant de Kakuzu.", weight = 0.5, rarity = "legendaire",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_kakuzumonstre3_fix/arkaia_kakuzumonstre3_fix.mdl", skin = 0, price = 0, unavailable = true
    },
    ["ark_animal_kakuzu2"] = {
        name = "Monstre Kakuzu 2", description = "Un second masque vivant de Kakuzu.", weight = 0.5, rarity = "legendaire",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_kakuzumonstre2_fix/arkaia_kakuzumonstre2_fix.mdl", skin = 0, price = 0, unavailable = true
    },

    ["ark_animal_golem_mokuton"] = {
        name = "Golem de Mokuton", description = "Un golem de bois invoque par le Mokuton.", weight = 0.5, rarity = "legendaire",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/fire_model/arkaia/pet/zero/fire_zero_mokuton_pet.mdl", skin = 0, price = 3500
    },

    -- Renne de Noël : lot exclusif du calendrier de l'Avent (décembre 2026). PAS DE `price`, c'est voulu :
    -- il ne s'achète pas, il se gagne (la boutique en jeu refuse un prix nul et ne l'affiche qu'à ses
    -- propriétaires). Modèle « Day 6 - Reindeer » de Lilly! (LillyanneTr), Sketchfab, CC BY 4.0 :
    -- le crédit est obligatoire, il est dans la description.
    ["ark_animal_renne"] = {
        name = "Renne de Noël", description = "Un petit renne au collier rouge, gagné dans le calendrier de l'Avent. Modèle : « Day 6 - Reindeer » de Lilly! (Sketchfab, CC BY 4.0).", weight = 0.5, rarity = "legendaire",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_avent_renne/arkaia_avent_renne.mdl", skin = 0
    },

    -- Husky de Noël : lot de la case 24 du calendrier de l'Avent (décembre 2026). Sans `price` comme le Renne (il
    -- se gagne). Modèle fait pour Arkaïa à partir du Chien du jeu (squelette et animations du Chien).
    ["ark_animal_husky_noel"] = {
        name = "Husky de Noël", description = "Un jeune husky à l'écharpe tricotée, grelot doré au cou et paquets-cadeaux sur le dos, gagné dans le calendrier de l'Avent.", weight = 0.5, rarity = "legendaire",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_avent_husky/arkaia_avent_husky.mdl", skin = 0
    },

    -- Harfang des Neiges : compagnon d'hiver qui vole à vos côtés et se pose sur votre épaule à l'arrêt.
    -- Sans `price` comme le Renne (il se gagne). Modèle « Day 20 - Snowy Owl » de Lilly! (LillyanneTr),
    -- Sketchfab, CC BY 4.0 : crédit obligatoire, il est dans la description.
    -- Lanterne chōchin : accessoire de ceinture qui éclaire autour du joueur (fort la nuit). Sans `price` : elle se
    -- gagne. Modèle « Japanese paper lantern » d'Abel Gamero (abelGB), Sketchfab, CC BY 4.0 : crédit dans la
    -- description. Calage dans ark_accessories (tMaskOffsets), lumière dans cl_ark_lanterne_lumiere.lua.
    ["ark_lanterne_chochin"] = {
        name = "Lanterne Chōchin", description = "Une lanterne de papier qui pend à la ceinture et éclaire les nuits d'hiver. Modèle : « Japanese paper lantern » d'Abel Gamero (Sketchfab, CC BY 4.0).", weight = 0.3, rarity = "epique",
        equipable = "accessoire", stackable = false, consommable = false, boutique = false, stats = {},
        model = "models/slayn/arkaia/arkaia_avent_lanterne/arkaia_avent_lanterne.mdl", skin = 0
    },

    -- Boucles d'oreilles Boules de Noël (calendrier de l'Avent, 12/2026) : création maison, une boule laquée à
    -- bande dorée et brin de houx à chaque oreille. Un seul modèle, trois coloris (skins 0 rouge, 1 givre, 2 or).
    -- Sans `price` : elles se gagnent. Calage dans ark_accessories (tMaskOffsets) : modèle fait dans le repère de
    -- l'os de la tête, il tombe sur les lobes sans décalage.
    ["ark_boucles_noel_rouge"] = {
        name = "Boucles Boules de Noël", description = "Une boule de Noël rouge laquée, cerclée d'or et coiffée de houx, à chaque oreille.", weight = 0.1, rarity = "rare",
        equipable = "accessoire", stackable = false, consommable = false, boutique = false, stats = {},
        model = "models/slayn/arkaia/arkaia_avent_boucles/arkaia_avent_boucles.mdl", skin = 0
    },
    ["ark_boucles_noel_givre"] = {
        name = "Boucles Boules de Givre", description = "Une boule de Noël bleu givre, cerclée d'argent et coiffée de houx, à chaque oreille.", weight = 0.1, rarity = "epique",
        equipable = "accessoire", stackable = false, consommable = false, boutique = false, stats = {},
        model = "models/slayn/arkaia/arkaia_avent_boucles/arkaia_avent_boucles.mdl", skin = 1
    },
    ["ark_boucles_noel_or"] = {
        name = "Boucles Boules d'Or", description = "Une boule de Noël dorée, cerclée de rouge et coiffée de houx, à chaque oreille.", weight = 0.1, rarity = "legendaire",
        equipable = "accessoire", stackable = false, consommable = false, boutique = false, stats = {},
        model = "models/slayn/arkaia/arkaia_avent_boucles/arkaia_avent_boucles.mdl", skin = 2
    },

    -- Nouveautés de Noël, 2e vague (calendrier de l'Avent, 12/2026) : créations maison, à gagner dans les coffres
    -- (Accessoires Royaux, Accessoires du Givre). Sans `price`. Modèles faits dans le repère de leur os (tête, ou
    -- haut du torse pour l'écharpe) : calage sans décalage dans ark_accessories (tMaskOffsets), échelle 0,85.
    ["ark_noel_kanzashi_houx"] = {
        name = "Kanzashi de Houx", description = "Une épingle à cheveux d'or ornée de feuilles de houx et de baies rouges.", weight = 0.1, rarity = "epique",
        equipable = "accessoire", stackable = false, consommable = false, boutique = false, stats = {},
        model = "models/slayn/arkaia/arkaia_avent_kanzashi_houx/arkaia_avent_kanzashi_houx.mdl", skin = 0
    },
    ["ark_noel_kanzashi_flocon"] = {
        name = "Kanzashi Flocon de Givre", description = "Une épingle à cheveux d'argent coiffée d'un flocon de cristal de glace.", weight = 0.1, rarity = "epique",
        equipable = "accessoire", stackable = false, consommable = false, boutique = false, stats = {},
        model = "models/slayn/arkaia/arkaia_avent_kanzashi_flocon/arkaia_avent_kanzashi_flocon.mdl", skin = 0
    },
    ["ark_noel_boucles_flocons"] = {
        name = "Boucles Flocons de Givre", description = "Un flocon de glace taillé qui pend à chaque oreille.", weight = 0.1, rarity = "epique",
        equipable = "accessoire", stackable = false, consommable = false, boutique = false, stats = {},
        model = "models/slayn/arkaia/arkaia_avent_boucles_flocons/arkaia_avent_boucles_flocons.mdl", skin = 0
    },
    ["ark_noel_boucles_clochettes"] = {
        name = "Boucles Clochettes d'Or", description = "Une clochette suzu dorée nouée d'un ruban rouge à chaque oreille.", weight = 0.1, rarity = "rare",
        equipable = "accessoire", stackable = false, consommable = false, boutique = false, stats = {},
        model = "models/slayn/arkaia/arkaia_avent_boucles_clochettes/arkaia_avent_boucles_clochettes.mdl", skin = 0
    },
    ["ark_noel_diademe_givre"] = {
        name = "Diadème de Givre", description = "Un diadème d'argent hérissé de cristaux de glace, un flocon en son centre.", weight = 0.1, rarity = "legendaire",
        equipable = "accessoire", stackable = false, consommable = false, boutique = false, stats = {},
        model = "models/slayn/arkaia/arkaia_avent_diademe_givre/arkaia_avent_diademe_givre.mdl", skin = 0
    },
    ["ark_noel_echarpe"] = {
        name = "Écharpe de Noël", description = "Une écharpe de laine rouge et blanche à pompon, nouée sur la poitrine.", weight = 0.2, rarity = "rare",
        equipable = "accessoire", stackable = false, consommable = false, boutique = false, stats = {},
        model = "models/slayn/arkaia/arkaia_avent_echarpe_noel/arkaia_avent_echarpe_noel.mdl", skin = 0
    },

    -- Masques de Noël (2e vague) : maillage d'un masque déjà en jeu, texture repeinte. Débloqués comme les autres
    -- masques (ArkBoutique.AddUnlock avec l'identifiant), placement dans ArkAccessoryDefaults.masks.
    ["arkaia_masque_f826af6fc6"] = {
        name = "Masque du Renard de Noël", description = "Un masque de kitsune blanc aux marques vert sapin et or, coiffé de houx.", weight = 0, rarity = "legendaire",
        equipable = "masque", stackable = false, consommable = false, boutique = false,
        model = "models/slayn/arkaia/arkaia_masque_f826af6fc6/arkaia_masque_f826af6fc6.mdl", skin = 0
    },
    ["arkaia_masque_b919fb2d88"] = {
        name = "Masque du Renard de Givre", description = "Un masque de kitsune blanc aux marques bleu glace, un flocon au front.", weight = 0, rarity = "epique",
        equipable = "masque", stackable = false, consommable = false, boutique = false,
        model = "models/slayn/arkaia/arkaia_masque_b919fb2d88/arkaia_masque_b919fb2d88.mdl", skin = 0
    },
    ["arkaia_masque_93abfd8408"] = {
        name = "Masque du Krampus", description = "Le masque cornu du démon de l'hiver, noir de suie, taché de givre et d'or.", weight = 0, rarity = "epique",
        equipable = "masque", stackable = false, consommable = false, boutique = false,
        model = "models/slayn/arkaia/arkaia_masque_93abfd8408/arkaia_masque_93abfd8408.mdl", skin = 0
    },

    -- Fantôme de Noël (2e vague, coffre Compagnons Mystiques) : maillage et animation du Fantôme, drap rouge semé de
    -- flocons d'or. Config dans ark_animals (sh_ark_animals_config.lua), comme le Fantôme.
    ["ark_animal_fantome_noel"] = {
        name = "Fantôme de Noël", description = "Un fantôme drapé de rouge et semé de flocons d'or, qui flotte à vos côtés.", weight = 0.5, rarity = "legendaire",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_avent_ghost1/arkaia_avent_ghost1.mdl", skin = 0
    },

    ["ark_animal_harfang"] = {
        name = "Harfang des Neiges", description = "Un harfang blanc qui vole à vos côtés et se pose sur votre épaule quand vous vous arrêtez. Modèle : « Day 20 - Snowy Owl » de Lilly! (Sketchfab, CC BY 4.0).", weight = 0.5, rarity = "legendaire",
        equipable = "animal", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_avent_harfang/arkaia_avent_harfang.mdl", skin = 0
    },

    ["ark_kunai_normal"] = {
        name = "Kunai",
        description = "Un kunai de jet standard. Équipez-le dans le slot kunai pour l'utiliser en combat.",
        weight = 0.1, rarity = "commun",
        equipable = "kunai", stackable = true, consommable = false,
        model = "models/slayn/arkaia/arkaia_sakura_s_kunai/arkaia_sakura_s_kunai.mdl",
        price = 7,
    },
    ["ark_kunai_explosif"] = {
        name = "Kunai Explosif",
        description = "Un kunai piégé avec un parchemin explosif. Inflige des dégâts en zone.",
        weight = 0.3, rarity = "rare",
        equipable = "kunai", stackable = true, consommable = false,
        model = "models/arkaia/slayn/398/kunai_explosif.mdl",
        price = 300,
    },

    ["ark_accessoire_gamabunta_epaule"] = {
        name = "Gamabunta d'épaule",
        description = "Une miniature de Gamabunta accroupi, portée sur l'épaule droite.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_gama_epaule/arkaia_gama_epaule.mdl",
        skin = 0, boutique = false, webCollection = true,
        stats = {},
    },

    ["ark_accessoire_katana_engo_crown"] = {
        name = "Katana Engô Couronne",
        description = "Un katana cérémoniel orné d'une couronne. Porté sur le dos comme accessoire cosmétique.",
        weight = 1.5, rarity = "epique",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_engo_crown/arkaia_katana_engo_crown.mdl",
        stats = {},
    },

    -- Emblemes de clan portes dans le dos : un seul modele, un skin par clan.
    -- Declares ici et non laisses aux variantes `_sN` du panneau, qui se
    -- nommeraient « ... - Variante 19 » : un embleme se reconnait a son clan.
    ["ark_accessoire_logo_nara"] = {
        name = "Nara logo",
        description = "L'emblème du clan Nara, porté dans le dos.",
        weight = 0.3, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/arkaia/slayn/553/logo_accessory/logo_accessory.mdl",
        skin = 19,
        stats = {},
    },
    ["ark_accessoire_logo_yamanaka"] = {
        name = "Yamanaka logo",
        description = "L'emblème du clan Yamanaka, porté dans le dos.",
        weight = 0.3, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/arkaia/slayn/553/logo_accessory/logo_accessory.mdl",
        skin = 20,
        stats = {},
    },

    -- Brassards d'equipe ninja : un seul modele, une couleur par equipe appliquee
    -- au rendu (voir ark_accessories/sh_brassard_equipes.lua). Le champ `skin` sert
    -- ici d'INDEX D'EQUIPE, pas de famille de skin : le modele n'en a qu'une.
    ["ark_brassard_equipe_rouge"] = {
        name = "Brassard d'equipe - Rouge",
        description = "Brassard de l'equipe Rouge.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 1,
        stats = {},
    },
    ["ark_brassard_equipe_vermillon"] = {
        name = "Brassard d'equipe - Vermillon",
        description = "Brassard de l'equipe Vermillon.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 2,
        stats = {},
    },
    ["ark_brassard_equipe_orange"] = {
        name = "Brassard d'equipe - Orange",
        description = "Brassard de l'equipe Orange.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 3,
        stats = {},
    },
    ["ark_brassard_equipe_jaune"] = {
        name = "Brassard d'equipe - Jaune",
        description = "Brassard de l'equipe Jaune.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 4,
        stats = {},
    },
    ["ark_brassard_equipe_citron"] = {
        name = "Brassard d'equipe - Citron",
        description = "Brassard de l'equipe Citron.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 5,
        stats = {},
    },
    ["ark_brassard_equipe_chartreuse"] = {
        name = "Brassard d'equipe - Chartreuse",
        description = "Brassard de l'equipe Chartreuse.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 6,
        stats = {},
    },
    ["ark_brassard_equipe_vert_vif"] = {
        name = "Brassard d'equipe - Vert vif",
        description = "Brassard de l'equipe Vert vif.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 7,
        stats = {},
    },
    ["ark_brassard_equipe_vert"] = {
        name = "Brassard d'equipe - Vert",
        description = "Brassard de l'equipe Vert.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 8,
        stats = {},
    },
    ["ark_brassard_equipe_emeraude"] = {
        name = "Brassard d'equipe - Emeraude",
        description = "Brassard de l'equipe Emeraude.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 9,
        stats = {},
    },
    ["ark_brassard_equipe_jade"] = {
        name = "Brassard d'equipe - Jade",
        description = "Brassard de l'equipe Jade.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 10,
        stats = {},
    },
    ["ark_brassard_equipe_cyan"] = {
        name = "Brassard d'equipe - Cyan",
        description = "Brassard de l'equipe Cyan.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 11,
        stats = {},
    },
    ["ark_brassard_equipe_azur"] = {
        name = "Brassard d'equipe - Azur",
        description = "Brassard de l'equipe Azur.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 12,
        stats = {},
    },
    ["ark_brassard_equipe_bleu_roi"] = {
        name = "Brassard d'equipe - Bleu roi",
        description = "Brassard de l'equipe Bleu roi.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 13,
        stats = {},
    },
    ["ark_brassard_equipe_bleu"] = {
        name = "Brassard d'equipe - Bleu",
        description = "Brassard de l'equipe Bleu.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 14,
        stats = {},
    },
    ["ark_brassard_equipe_indigo"] = {
        name = "Brassard d'equipe - Indigo",
        description = "Brassard de l'equipe Indigo.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 15,
        stats = {},
    },
    ["ark_brassard_equipe_violet"] = {
        name = "Brassard d'equipe - Violet",
        description = "Brassard de l'equipe Violet.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 16,
        stats = {},
    },
    ["ark_brassard_equipe_amethyste"] = {
        name = "Brassard d'equipe - Amethyste",
        description = "Brassard de l'equipe Amethyste.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 17,
        stats = {},
    },
    ["ark_brassard_equipe_magenta"] = {
        name = "Brassard d'equipe - Magenta",
        description = "Brassard de l'equipe Magenta.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 18,
        stats = {},
    },
    ["ark_brassard_equipe_fuchsia"] = {
        name = "Brassard d'equipe - Fuchsia",
        description = "Brassard de l'equipe Fuchsia.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 19,
        stats = {},
    },
    ["ark_brassard_equipe_rose"] = {
        name = "Brassard d'equipe - Rose",
        description = "Brassard de l'equipe Rose.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 20,
        stats = {},
    },

    -- Brassard GENERIQUE de l'academie : skin 0, donc blanc par lui-meme. Sa
    -- couleur vient de l'EQUIPE NINJA du personnage qui le porte, choisie au
    -- bureau de l'academie — l'equipement passe par le point de passage
    -- d'ark_academy (sv_academy_brassard.lua) qui pose l'index au vol. Le meme
    -- objet donne a toute une promotion suit les couleurs de chacun.
    ["ark_brassard_equipe"] = {
        name = "Brassard d'equipe",
        description = "Brassard de l'academie. Il prend la couleur de l'equipe "
            .. "ninja de celui qui le porte.",
        weight = 0.2, rarity = "commun",
        equipable = "accessoire", stackable = false, consommable = false,
        model = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl",
        skin = 0,
        stats = {},
    },
}

-- ── UN RECHARGEMENT MET LA TABLE A JOUR, IL NE LA REMPLACE PLUS ────
--
-- Ce fichier faisait `ArkItemConfig = { ... }` : chaque execution jetait la
-- table entiere. Un deploiement a chaud de ce fichier effacait donc tout ce
-- que les autres addons y avaient pose apres lui : les ~400 accessoires
-- generes (chapeau d'Oto, bonnet de nuit, shurikens Fuma portes, hotte...),
-- les variantes de skins, les objets de forge, d'academie, de kenjutsu et du
-- medical. Cote serveur, l'equipement se reappliquait sans trouver leur
-- modele et les retirait chez tout le monde, alors que l'inventaire les
-- montrait encore. Cote client, ce fichier est meme inclus deux fois au
-- demarrage (ark_img_cl.lua, cl_hats_system.lua).
--
-- Les fiches de ce fichier sont reecrites a chaque execution ; celles des
-- autres addons restent. La table garde aussi son identite pour qui l'a
-- mise en cache. Une fiche retiree d'ici reste en memoire jusqu'au
-- prochain redemarrage.
ArkItemConfig = ArkItemConfig or {}
for id, fiche in pairs(FICHES) do ArkItemConfig[id] = fiche end
FICHES = nil

if SUB_JUTSU_TREE and ARK_SCROLL_MODELS then
    local function _ScrollModel(k)
        local h = 0
        for i = 1, #k do h = (h * 31 + string.byte(k, i)) % 2147483647 end
        return ARK_SCROLL_MODELS[(h % #ARK_SCROLL_MODELS) + 1]
    end

    for key, data in pairs(SUB_JUTSU_TREE) do
        -- `force_scroll` : cachee de l'arbre mais obtenable par parchemin (demande du
        -- 01/08). Seule la base des combinaisons le lisait ; sans lui ici, le rouleau
        -- de l'Oeil du Cyclone, de la Prison de Roche et du Meteore n'existait jamais.
        if (not data.hidden or data.force_scroll) and not data.no_scroll then
        local itemID = "ark_scroll_" .. key
        if not ArkItemConfig[itemID] then
            ArkItemConfig[itemID] = {
                name         = "Rouleau - " .. (data.name or key),
                description  = "Un parchemin ancien contenant les secrets du " .. (data.name or key) .. ". Ouvrez-le et entrez la bonne combinaison de mudras pour apprendre cette technique.",
                weight       = 0.5,
                rarity       = "legendaire",
                equipable    = false,
                stackable    = false,
                consommable  = false,
                scroll       = true,
                scroll_jutsu = key,
                -- Insupprimable : cf. ARK_IsScrollItem (ark_jutsu_subs/sh_scroll_config.lua).
                no_drop      = true,
                no_destroy   = true,
                no_sell      = true,
                model        = _ScrollModel(key),
                price        = 0,
            }
        end
        end
    end
end

do
    local katanaSkinModels = {
        [1]  = "models/slayn/arkaia/arkaia_epee_bane/arkaia_epee_bane.mdl",
        [2]  = "models/slayn/arkaia/arkaia_epee_bane_12/arkaia_epee_bane_12.mdl",
        [3]  = "models/slayn/arkaia/arkaia_epee_bane_23/arkaia_epee_bane_23.mdl",
        [4]  = "models/slayn/arkaia/arkaia_epee_bane_34/arkaia_epee_bane_34.mdl",
        [5]  = "models/slayn/arkaia/arkaia_epee_bane_43/arkaia_epee_bane_43.mdl",
        [6]  = "models/slayn/arkaia/arkaia_epee_bane_44/arkaia_epee_bane_44.mdl",
        [7]  = "models/slayn/arkaia/arkaia_epee_bane_45/arkaia_epee_bane_45.mdl",
        [8]  = "models/slayn/arkaia/arkaia_epee_bane_46/arkaia_epee_bane_46.mdl",
        [9]  = "models/slayn/arkaia/arkaia_epee_bane_47/arkaia_epee_bane_47.mdl",
        [10] = "models/slayn/arkaia/arkaia_epee_bane_2/arkaia_epee_bane_2.mdl",
        [11] = "models/slayn/arkaia/arkaia_epee_bane_3/arkaia_epee_bane_3.mdl",
        [12] = "models/slayn/arkaia/arkaia_epee_bane_4/arkaia_epee_bane_4.mdl",
        [13] = "models/slayn/arkaia/arkaia_epee_bane_5/arkaia_epee_bane_5.mdl",
        [14] = "models/slayn/arkaia/arkaia_epee_bane_6/arkaia_epee_bane_6.mdl",
        [15] = "models/slayn/arkaia/arkaia_epee_bane_7/arkaia_epee_bane_7.mdl",
        [16] = "models/slayn/arkaia/arkaia_epee_bane_8/arkaia_epee_bane_8.mdl",
        [17] = "models/slayn/arkaia/arkaia_epee_bane_9/arkaia_epee_bane_9.mdl",
        [18] = "models/slayn/arkaia/arkaia_epee_bane_10/arkaia_epee_bane_10.mdl",
        [19] = "models/slayn/arkaia/arkaia_epee_bane_11/arkaia_epee_bane_11.mdl",
        [20] = "models/slayn/arkaia/arkaia_epee_bane_13/arkaia_epee_bane_13.mdl",
        [21] = "models/slayn/arkaia/arkaia_epee_bane_14/arkaia_epee_bane_14.mdl",
        [22] = "models/slayn/arkaia/arkaia_epee_bane_15/arkaia_epee_bane_15.mdl",
        [23] = "models/slayn/arkaia/arkaia_epee_bane_16/arkaia_epee_bane_16.mdl",
        [24] = "models/slayn/arkaia/arkaia_epee_bane_17/arkaia_epee_bane_17.mdl",
        [25] = "models/slayn/arkaia/arkaia_epee_bane_18/arkaia_epee_bane_18.mdl",
        [26] = "models/slayn/arkaia/arkaia_epee_bane_19/arkaia_epee_bane_19.mdl",
        [27] = "models/slayn/arkaia/arkaia_epee_bane_20/arkaia_epee_bane_20.mdl",
        [28] = "models/slayn/arkaia/arkaia_epee_bane_21/arkaia_epee_bane_21.mdl",
        [29] = "models/slayn/arkaia/arkaia_epee_bane_22/arkaia_epee_bane_22.mdl",
        [30] = "models/slayn/arkaia/arkaia_epee_bane_24/arkaia_epee_bane_24.mdl",
        [31] = "models/slayn/arkaia/arkaia_epee_bane_25/arkaia_epee_bane_25.mdl",
        [32] = "models/slayn/arkaia/arkaia_epee_bane_26/arkaia_epee_bane_26.mdl",
        [33] = "models/slayn/arkaia/arkaia_epee_bane_27/arkaia_epee_bane_27.mdl",
        [34] = "models/slayn/arkaia/arkaia_epee_bane_28/arkaia_epee_bane_28.mdl",
        [35] = "models/slayn/arkaia/arkaia_epee_bane_29/arkaia_epee_bane_29.mdl",
        [36] = "models/slayn/arkaia/arkaia_epee_bane_30/arkaia_epee_bane_30.mdl",
        [37] = "models/slayn/arkaia/arkaia_epee_bane_31/arkaia_epee_bane_31.mdl",
        [38] = "models/slayn/arkaia/arkaia_epee_bane_32/arkaia_epee_bane_32.mdl",
        [39] = "models/slayn/arkaia/arkaia_epee_bane_33/arkaia_epee_bane_33.mdl",
        [40] = "models/slayn/arkaia/arkaia_epee_bane_35/arkaia_epee_bane_35.mdl",
        [41] = "models/slayn/arkaia/arkaia_epee_bane_36/arkaia_epee_bane_36.mdl",
        [42] = "models/slayn/arkaia/arkaia_epee_bane_37/arkaia_epee_bane_37.mdl",
        [43] = "models/slayn/arkaia/arkaia_epee_bane_38/arkaia_epee_bane_38.mdl",
        [44] = "models/slayn/arkaia/arkaia_epee_bane_39/arkaia_epee_bane_39.mdl",
        [45] = "models/slayn/arkaia/arkaia_epee_bane_40/arkaia_epee_bane_40.mdl",
        [46] = "models/slayn/arkaia/arkaia_epee_bane_41/arkaia_epee_bane_41.mdl",
        [47] = "models/slayn/arkaia/arkaia_epee_bane_42/arkaia_epee_bane_42.mdl",
    }

    local function getKatanaPrice(i)
        if i <= 10 then return 300
        elseif i <= 20 then return 450
        elseif i <= 30 then return 600
        elseif i <= 40 then return 800
        else return 1000 end
    end

    local function getKatanaRarity(i)
        if i <= 10 then return "commun"
        elseif i <= 20 then return "rare"
        elseif i <= 30 then return "epique"
        else return "legendaire" end
    end

    for i, mdl in pairs(katanaSkinModels) do
        ArkItemConfig["ark_katana_skin_" .. i] = {
            name        = "Katana Skin " .. i,
            description = "Un skin de katana unique.",
            weight      = 0,
            rarity      = getKatanaRarity(i),
            equipable   = "arme",
            stackable   = false,
            consommable = false,
            boutique    = true,
            price       = getKatanaPrice(i),
            model       = mdl,
        }
    end

    ArkItemConfig["ark_katana_skin_early"] = {
        name        = "Katana Early Access",
        description = "Un skin de katana exclusif Early Access.",
        weight      = 0,
        rarity      = "legendaire",
        equipable   = "arme",
        stackable   = false,
        consommable = false,
        boutique    = true,
        price       = 1500,
        model       = "models/arkaia/slayn/686/epee_props/katana_early/katana_early.mdl",
    }
end

function ArkItem_GetIconStem(itemID)
    if not itemID or itemID == "" then return "ark_entities/unknown" end
    local cfg = ArkItemConfig[itemID]
    if cfg and isstring(cfg.icon) and cfg.icon ~= "" then
        return cfg.icon
    end
    return "ark_entities/" .. itemID
end

-- ───────────────────────────────────────────────────────────────
-- RARETE — source unique
--
-- Les libelles et les couleurs de rarete etaient recopies dans cinq fichiers
-- d'interface (inventaire, hotel des ventes, forge, boutique, reroll), avec
-- des valeurs qui avaient deja diverge : le legendaire n'etait pas du meme
-- orange selon l'ecran ouvert. Cette table est la reference ; les palettes
-- existantes seront ramenees dessus au fur et a mesure.
--
-- Pose ici parce que c'est le seul fichier DEJA partage qui porte la donnee
-- (`rarity` vit dans ArkItemConfig) : serveur et client le lisent tous les deux.
-- ───────────────────────────────────────────────────────────────

ARK_RARITY = ARK_RARITY or {}

-- Ordre croissant de valeur. Sert aussi aux tris cote serveur.
ARK_RARITY.ordre = {
    commun     = 1,
    rare       = 2,
    epique     = 3,
    legendaire = 4,
    unique     = 5,
}

ARK_RARITY.label = {
    commun     = "Commun",
    rare       = "Rare",
    epique     = "Épique",
    legendaire = "Légendaire",
    unique     = "Unique",
}

ARK_RARITY.couleur = {
    commun     = Color(146, 160, 181),
    rare       = Color(86, 152, 230),
    epique     = Color(150, 120, 235),
    legendaire = Color(232, 168, 72),
    -- `unique` existe reellement en config (l'Epee de la Foudre) mais aucune
    -- palette du projet ne la connaissait : elle s'affichait en gris commun,
    -- sur l'objet le plus rare du serveur. Cyan, pour ne se confondre avec
    -- aucune des quatre autres.
    unique     = Color(80, 226, 224),
}

--- Rarete normalisee d'un objet. Toujours une cle valide de ARK_RARITY.
function ARK_GetItemRarity(itemID)
    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    local r = cfg and cfg.rarity
    r = string.lower(tostring(r or ""))
    if ARK_RARITY.label[r] then return r end
    return "commun"
end

--- Libelle affichable ("Légendaire"). Jamais nil.
function ARK_GetRarityLabel(itemID)
    return ARK_RARITY.label[ARK_GetItemRarity(itemID)]
end

--- Couleur de rarete. Jamais nil.
function ARK_GetRarityColor(itemID)
    return ARK_RARITY.couleur[ARK_GetItemRarity(itemID)]
end

-- BEGIN ARKAIA WEB COLLECTION (generated)
-- Enregistrés pour la livraison ; aucune mise en vente en jeu automatique.
ArkItemConfig["arkaia_masque_f2f11da9de"] = { name = "Masque 001", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_f2f11da9de/arkaia_masque_f2f11da9de.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_00a5928a2f"] = { name = "Masque 002", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_00a5928a2f/arkaia_masque_00a5928a2f.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_d3648341de"] = { name = "Masque 003", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_d3648341de/arkaia_masque_d3648341de.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_686afb9011"] = { name = "Masque 004", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_686afb9011/arkaia_masque_686afb9011.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_d5c4b5256b"] = { name = "Masque 005", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_d5c4b5256b/arkaia_masque_d5c4b5256b.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_61b31e4e3d"] = { name = "Masque 006", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_61b31e4e3d/arkaia_masque_61b31e4e3d.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_ebdb81a1c9"] = { name = "Masque 007", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_ebdb81a1c9/arkaia_masque_ebdb81a1c9.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_33eb0714b6"] = { name = "Masque 008", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_33eb0714b6/arkaia_masque_33eb0714b6.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_4678ffb5a1"] = { name = "Masque 009", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_4678ffb5a1/arkaia_masque_4678ffb5a1.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_aad5c71e21"] = { name = "Masque 010", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_aad5c71e21/arkaia_masque_aad5c71e21.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_0251375d89"] = { name = "Masque 011", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_0251375d89/arkaia_masque_0251375d89.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_9136f5447b"] = { name = "Masque 012", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_9136f5447b/arkaia_masque_9136f5447b.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_b52a4d6e36"] = { name = "Masque 013", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_b52a4d6e36/arkaia_masque_b52a4d6e36.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_d3e30e1374"] = { name = "Masque 014", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_d3e30e1374/arkaia_masque_d3e30e1374.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_86d27e002e"] = { name = "Masque 015", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_86d27e002e/arkaia_masque_86d27e002e.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_83cce99102"] = { name = "Masque 016", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_83cce99102/arkaia_masque_83cce99102.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_7fb0c7c053"] = { name = "Masque 017", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_7fb0c7c053/arkaia_masque_7fb0c7c053.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_b730df16e0"] = { name = "Masque 018", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_b730df16e0/arkaia_masque_b730df16e0.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_e6b893869d"] = { name = "Masque 019", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_e6b893869d/arkaia_masque_e6b893869d.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_23576e4fa5"] = { name = "Masque 020", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_23576e4fa5/arkaia_masque_23576e4fa5.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_7909f7de83"] = { name = "Masque 021", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_7909f7de83/arkaia_masque_7909f7de83.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_3d3a9fc57e"] = { name = "Masque 022", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_3d3a9fc57e/arkaia_masque_3d3a9fc57e.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_cc69bc1aa7"] = { name = "Masque 023", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_cc69bc1aa7/arkaia_masque_cc69bc1aa7.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_32f83e688d"] = { name = "Masque 024", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_32f83e688d/arkaia_masque_32f83e688d.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_672db38366"] = { name = "Masque 025", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_672db38366/arkaia_masque_672db38366.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_8c3f3caa6f"] = { name = "Masque 026", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_8c3f3caa6f/arkaia_masque_8c3f3caa6f.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_45d47b7c63"] = { name = "Masque 028", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_45d47b7c63/arkaia_masque_45d47b7c63.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_7ce58f6a45"] = { name = "Masque 029", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_7ce58f6a45/arkaia_masque_7ce58f6a45.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_2deb87de6b"] = { name = "Masque 030", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_2deb87de6b/arkaia_masque_2deb87de6b.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_128af1cc4e"] = { name = "Masque 031", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_128af1cc4e/arkaia_masque_128af1cc4e.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_3e50e6a2b7"] = { name = "Masque 032", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_3e50e6a2b7/arkaia_masque_3e50e6a2b7.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_1d944d05bc"] = { name = "Masque 034", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_1d944d05bc/arkaia_masque_1d944d05bc.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_037fd67312"] = { name = "Masque 035", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_037fd67312/arkaia_masque_037fd67312.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_046f313064"] = { name = "Masque 037", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_046f313064/arkaia_masque_046f313064.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_2800a6b565"] = { name = "Masque 038", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_2800a6b565/arkaia_masque_2800a6b565.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_404ccba5f5"] = { name = "Masque 039", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_404ccba5f5/arkaia_masque_404ccba5f5.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_58a03c404e"] = { name = "Masque 040", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_58a03c404e/arkaia_masque_58a03c404e.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_c267515ec7"] = { name = "Masque 041", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_c267515ec7/arkaia_masque_c267515ec7.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_350a4b5276"] = { name = "Masque 042", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_350a4b5276/arkaia_masque_350a4b5276.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_871ed6cf64"] = { name = "Masque 043", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_871ed6cf64/arkaia_masque_871ed6cf64.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_3413f4e65c"] = { name = "Masque 044", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_3413f4e65c/arkaia_masque_3413f4e65c.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_11a5af37d0"] = { name = "Masque 046", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_11a5af37d0/arkaia_masque_11a5af37d0.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_e7314b5bc3"] = { name = "Masque 047", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_e7314b5bc3/arkaia_masque_e7314b5bc3.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_d4ad2c2f65"] = { name = "Masque 048", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_d4ad2c2f65/arkaia_masque_d4ad2c2f65.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_a3307298fb"] = { name = "Masque 049", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_a3307298fb/arkaia_masque_a3307298fb.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_4abdac35c3"] = { name = "Masque 050", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_4abdac35c3/arkaia_masque_4abdac35c3.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_05a83144ab"] = { name = "Masque 051", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_05a83144ab/arkaia_masque_05a83144ab.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_3876ac0c2a"] = { name = "Masque 052", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_3876ac0c2a/arkaia_masque_3876ac0c2a.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_3876ac0c2a_skin_1"] = { name = "Masque 052 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_3876ac0c2a/arkaia_masque_3876ac0c2a.mdl", skin = 1, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_4649666993"] = { name = "Masque 053", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_4649666993/arkaia_masque_4649666993.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_6722f09df7"] = { name = "Masque 054", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_6722f09df7/arkaia_masque_6722f09df7.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_dca1e993d6"] = { name = "Masque 055", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_dca1e993d6/arkaia_masque_dca1e993d6.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_f712a64315"] = { name = "Masque 056", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_f712a64315/arkaia_masque_f712a64315.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_20d2b950d4"] = { name = "Masque 057", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_20d2b950d4/arkaia_masque_20d2b950d4.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_dffd369ccd"] = { name = "Masque 058", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_dffd369ccd/arkaia_masque_dffd369ccd.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_5f73a5c74b"] = { name = "Masque 059", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_5f73a5c74b/arkaia_masque_5f73a5c74b.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_b1bd9c08c0"] = { name = "Masque 060", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_b1bd9c08c0/arkaia_masque_b1bd9c08c0.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_6ecac0d220"] = { name = "Masque 061", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_6ecac0d220/arkaia_masque_6ecac0d220.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_32f57dc1ad"] = { name = "Masque 062", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_32f57dc1ad/arkaia_masque_32f57dc1ad.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_d1e7ebe17b"] = { name = "Masque 063", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_d1e7ebe17b/arkaia_masque_d1e7ebe17b.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_ff7ae6cd62"] = { name = "Masque 064", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_ff7ae6cd62/arkaia_masque_ff7ae6cd62.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_eb85ec7a11"] = { name = "Masque 065", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_eb85ec7a11/arkaia_masque_eb85ec7a11.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_2d3c14b29b"] = { name = "Masque 067", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_2d3c14b29b/arkaia_masque_2d3c14b29b.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_7541d05461"] = { name = "Masque 070", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_7541d05461/arkaia_masque_7541d05461.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_89f35d914d"] = { name = "Masque 071", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_89f35d914d/arkaia_masque_89f35d914d.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_a4bc2b1c57"] = { name = "Masque 072", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_a4bc2b1c57/arkaia_masque_a4bc2b1c57.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_9d8894bb29"] = { name = "Masque 073", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_9d8894bb29/arkaia_masque_9d8894bb29.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_04ad1e1120"] = { name = "Masque 074", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_04ad1e1120/arkaia_masque_04ad1e1120.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_2ceb68fab1"] = { name = "Masque 075", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_2ceb68fab1/arkaia_masque_2ceb68fab1.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_3aa09555cb"] = { name = "Masque 077", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_3aa09555cb/arkaia_masque_3aa09555cb.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_5cda3fcd55"] = { name = "Masque 078", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_5cda3fcd55/arkaia_masque_5cda3fcd55.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_e790550ee3"] = { name = "Masque 079", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_e790550ee3/arkaia_masque_e790550ee3.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_562511af7c"] = { name = "Masque 080", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_562511af7c/arkaia_masque_562511af7c.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_1a76639bb7"] = { name = "Masque 081", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_1a76639bb7/arkaia_masque_1a76639bb7.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_e245b4fb16"] = { name = "Masque 082", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_e245b4fb16/arkaia_masque_e245b4fb16.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_891aa52fe1"] = { name = "Masque 083", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_891aa52fe1/arkaia_masque_891aa52fe1.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_201f04f0ba"] = { name = "Masque 084", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_201f04f0ba/arkaia_masque_201f04f0ba.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_3aa5016d1c"] = { name = "Masque 085", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_3aa5016d1c/arkaia_masque_3aa5016d1c.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_8829e30106"] = { name = "Masque 086", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_8829e30106/arkaia_masque_8829e30106.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_4250c94f22"] = { name = "Masque 087", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_4250c94f22/arkaia_masque_4250c94f22.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_9bc89dee4e"] = { name = "Masque 089", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_9bc89dee4e/arkaia_masque_9bc89dee4e.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_1fd38898c9"] = { name = "Masque 091", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_1fd38898c9/arkaia_masque_1fd38898c9.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_da1bb8ed21"] = { name = "Masque 092", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_da1bb8ed21/arkaia_masque_da1bb8ed21.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_cb2051f95b"] = { name = "Masque 093", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_cb2051f95b/arkaia_masque_cb2051f95b.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_b350d95742"] = { name = "Masque 094", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_b350d95742/arkaia_masque_b350d95742.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_bc25054a31"] = { name = "Masque 095", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_bc25054a31/arkaia_masque_bc25054a31.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_a4072bbcff"] = { name = "Masque 096", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_a4072bbcff/arkaia_masque_a4072bbcff.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_fcc65c3a98"] = { name = "Masque 097", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_fcc65c3a98/arkaia_masque_fcc65c3a98.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_92ec6b7280"] = { name = "Masque 098", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_92ec6b7280/arkaia_masque_92ec6b7280.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_d1de5a7554"] = { name = "Masque 099", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_d1de5a7554/arkaia_masque_d1de5a7554.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_7ca072d785"] = { name = "Masque 101", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_7ca072d785/arkaia_masque_7ca072d785.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_8e8d0e9ea4"] = { name = "Masque 102", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_8e8d0e9ea4/arkaia_masque_8e8d0e9ea4.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_4dee4f2544"] = { name = "Masque 104", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_4dee4f2544/arkaia_masque_4dee4f2544.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_fb685861ef"] = { name = "Masque 105", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_fb685861ef/arkaia_masque_fb685861ef.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_2aeff9d8cb"] = { name = "Masque 108", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_2aeff9d8cb/arkaia_masque_2aeff9d8cb.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_619ff1bb34"] = { name = "Masque 109", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_619ff1bb34/arkaia_masque_619ff1bb34.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_4a1cf08843"] = { name = "Masque 110", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_4a1cf08843/arkaia_masque_4a1cf08843.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_e8112dcb50"] = { name = "Masque 111", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_e8112dcb50/arkaia_masque_e8112dcb50.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_7a808b9c96"] = { name = "Masque 113", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_7a808b9c96/arkaia_masque_7a808b9c96.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_4f32532547"] = { name = "Masque 115", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_4f32532547/arkaia_masque_4f32532547.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_f7f8f071aa"] = { name = "Masque 116", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_f7f8f071aa/arkaia_masque_f7f8f071aa.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_5b53ecebe1"] = { name = "Masque 117", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_5b53ecebe1/arkaia_masque_5b53ecebe1.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_f32ce1f1c5"] = { name = "Masque 118", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_f32ce1f1c5/arkaia_masque_f32ce1f1c5.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_4d4ebd5b9c"] = { name = "Masque 121", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_4d4ebd5b9c/arkaia_masque_4d4ebd5b9c.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_b5438882a4"] = { name = "Masque 123", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_b5438882a4/arkaia_masque_b5438882a4.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_ea2e9cc534"] = { name = "Masque 124", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_ea2e9cc534/arkaia_masque_ea2e9cc534.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_fb56740e50"] = { name = "Masque 125", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_fb56740e50/arkaia_masque_fb56740e50.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_3edba3691e"] = { name = "Masque 126", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_3edba3691e/arkaia_masque_3edba3691e.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_f7a3e4b4ab"] = { name = "Masque 127", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_f7a3e4b4ab/arkaia_masque_f7a3e4b4ab.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_8729aa6f49"] = { name = "Masque 128", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_8729aa6f49/arkaia_masque_8729aa6f49.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_masque_a4a2b57f58"] = { name = "Masque 129", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_masque_a4a2b57f58/arkaia_masque_a4a2b57f58.mdl", skin = 0, equipable = "masque", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_13d1d4db5a"] = { name = "Accessoire 001", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_13d1d4db5a/arkaia_accessoire_13d1d4db5a.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_151f7f5a04"] = { name = "Accessoire 002", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_151f7f5a04/arkaia_accessoire_151f7f5a04.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_b0678e4c9b"] = { name = "Accessoire 003", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_b0678e4c9b/arkaia_accessoire_b0678e4c9b.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_e2a8b21643"] = { name = "Accessoire 004", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_e2a8b21643/arkaia_accessoire_e2a8b21643.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_7edad73a2b"] = { name = "Accessoire 005", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_7edad73a2b/arkaia_accessoire_7edad73a2b.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_d006a16071"] = { name = "Accessoire 006", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_d006a16071/arkaia_accessoire_d006a16071.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_9cb719ea4d"] = { name = "Accessoire 007", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_9cb719ea4d/arkaia_accessoire_9cb719ea4d.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_4e7df316f7"] = { name = "Accessoire 008", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_4e7df316f7/arkaia_accessoire_4e7df316f7.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_d7454278bf"] = { name = "Accessoire 009", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_d7454278bf/arkaia_accessoire_d7454278bf.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_a3af404850"] = { name = "Accessoire 010", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_a3af404850/arkaia_accessoire_a3af404850.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_44950296a1"] = { name = "Accessoire 011", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_44950296a1/arkaia_accessoire_44950296a1.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_8fa9f9f419"] = { name = "Accessoire 012", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_8fa9f9f419/arkaia_accessoire_8fa9f9f419.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_b1d71704dc"] = { name = "Accessoire 013", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_b1d71704dc/arkaia_accessoire_b1d71704dc.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_ca356173c6"] = { name = "Accessoire 014", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_ca356173c6/arkaia_accessoire_ca356173c6.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_e021277c84"] = { name = "Accessoire 015", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_e021277c84/arkaia_accessoire_e021277c84.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_4d884367d0"] = { name = "Accessoire 016", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_4d884367d0/arkaia_accessoire_4d884367d0.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_e85d6374ee"] = { name = "Accessoire 017", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_e85d6374ee/arkaia_accessoire_e85d6374ee.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_16ff9d90ea"] = { name = "Accessoire 018", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_16ff9d90ea/arkaia_accessoire_16ff9d90ea.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_3944a3ae45"] = { name = "Accessoire 019", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_3944a3ae45/arkaia_accessoire_3944a3ae45.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_03fc073fd9"] = { name = "Accessoire 020", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_03fc073fd9/arkaia_accessoire_03fc073fd9.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_48674cf582"] = { name = "Accessoire 021", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_48674cf582/arkaia_accessoire_48674cf582.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_a802c29060"] = { name = "Accessoire 022", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_a802c29060/arkaia_accessoire_a802c29060.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_581c0c2ba4"] = { name = "Accessoire 023", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_581c0c2ba4/arkaia_accessoire_581c0c2ba4.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_581c0c2ba4_skin_1"] = { name = "Accessoire 023 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_581c0c2ba4/arkaia_accessoire_581c0c2ba4.mdl", skin = 1, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_581c0c2ba4_skin_2"] = { name = "Accessoire 023 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_581c0c2ba4/arkaia_accessoire_581c0c2ba4.mdl", skin = 2, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_581c0c2ba4_skin_3"] = { name = "Accessoire 023 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_581c0c2ba4/arkaia_accessoire_581c0c2ba4.mdl", skin = 3, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_2c267a1371"] = { name = "Accessoire 024", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_2c267a1371/arkaia_accessoire_2c267a1371.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_f081307234"] = { name = "Accessoire 025", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_f081307234/arkaia_accessoire_f081307234.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_d4447f64a7"] = { name = "Accessoire 026", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_d4447f64a7/arkaia_accessoire_d4447f64a7.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_47d1bfbb31"] = { name = "Accessoire 027", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_47d1bfbb31/arkaia_accessoire_47d1bfbb31.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85"] = { name = "Accessoire 028", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_1"] = { name = "Accessoire 028 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 1, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_2"] = { name = "Accessoire 028 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 2, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_3"] = { name = "Accessoire 028 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 3, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_4"] = { name = "Accessoire 028 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 4, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_5"] = { name = "Accessoire 028 · Variante 6", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 5, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_6"] = { name = "Accessoire 028 · Variante 7", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 6, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_7"] = { name = "Accessoire 028 · Variante 8", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 7, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_8"] = { name = "Accessoire 028 · Variante 9", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 8, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_9"] = { name = "Accessoire 028 · Variante 10", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 9, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_10"] = { name = "Accessoire 028 · Variante 11", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 10, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_11"] = { name = "Accessoire 028 · Variante 12", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 11, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_12"] = { name = "Accessoire 028 · Variante 13", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 12, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_13"] = { name = "Accessoire 028 · Variante 14", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 13, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_14"] = { name = "Accessoire 028 · Variante 15", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 14, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_15"] = { name = "Accessoire 028 · Variante 16", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 15, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_16"] = { name = "Accessoire 028 · Variante 17", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 16, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_17"] = { name = "Accessoire 028 · Variante 18", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 17, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_18"] = { name = "Accessoire 028 · Variante 19", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 18, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_19"] = { name = "Accessoire 028 · Variante 20", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 19, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_20"] = { name = "Accessoire 028 · Variante 21", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 20, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_21"] = { name = "Accessoire 028 · Variante 22", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 21, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_22"] = { name = "Accessoire 028 · Variante 23", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 22, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_23"] = { name = "Accessoire 028 · Variante 24", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 23, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_24"] = { name = "Accessoire 028 · Variante 25", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 24, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_25"] = { name = "Accessoire 028 · Variante 26", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 25, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_26"] = { name = "Accessoire 028 · Variante 27", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 26, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_27"] = { name = "Accessoire 028 · Variante 28", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 27, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_28"] = { name = "Accessoire 028 · Variante 29", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 28, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_29"] = { name = "Accessoire 028 · Variante 30", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 29, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_30"] = { name = "Accessoire 028 · Variante 31", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 30, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_de6246ea85_skin_31"] = { name = "Accessoire 028 · Variante 32", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_de6246ea85/arkaia_accessoire_de6246ea85.mdl", skin = 31, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_0cce796bcb"] = { name = "Accessoire 029", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_0cce796bcb/arkaia_accessoire_0cce796bcb.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_0cce796bcb_skin_1"] = { name = "Accessoire 029 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_0cce796bcb/arkaia_accessoire_0cce796bcb.mdl", skin = 1, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_0cce796bcb_skin_2"] = { name = "Accessoire 029 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_0cce796bcb/arkaia_accessoire_0cce796bcb.mdl", skin = 2, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_0cce796bcb_skin_3"] = { name = "Accessoire 029 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_0cce796bcb/arkaia_accessoire_0cce796bcb.mdl", skin = 3, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_a07dc0d87d"] = { name = "Accessoire 030", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_a07dc0d87d/arkaia_accessoire_a07dc0d87d.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_bbe3dc8630"] = { name = "Accessoire 031", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_bbe3dc8630/arkaia_accessoire_bbe3dc8630.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_06ef8cff0e"] = { name = "Accessoire 032", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_06ef8cff0e/arkaia_accessoire_06ef8cff0e.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_06ef8cff0e_skin_1"] = { name = "Accessoire 032 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_06ef8cff0e/arkaia_accessoire_06ef8cff0e.mdl", skin = 1, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_06ef8cff0e_skin_2"] = { name = "Accessoire 032 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_06ef8cff0e/arkaia_accessoire_06ef8cff0e.mdl", skin = 2, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_06ef8cff0e_skin_3"] = { name = "Accessoire 032 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_06ef8cff0e/arkaia_accessoire_06ef8cff0e.mdl", skin = 3, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_06ef8cff0e_skin_4"] = { name = "Accessoire 032 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_06ef8cff0e/arkaia_accessoire_06ef8cff0e.mdl", skin = 4, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_06ef8cff0e_skin_5"] = { name = "Accessoire 032 · Variante 6", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_06ef8cff0e/arkaia_accessoire_06ef8cff0e.mdl", skin = 5, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_06ef8cff0e_skin_6"] = { name = "Accessoire 032 · Variante 7", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_06ef8cff0e/arkaia_accessoire_06ef8cff0e.mdl", skin = 6, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_06ef8cff0e_skin_7"] = { name = "Accessoire 032 · Variante 8", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_06ef8cff0e/arkaia_accessoire_06ef8cff0e.mdl", skin = 7, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_5673267782"] = { name = "Accessoire 033", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_5673267782/arkaia_accessoire_5673267782.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_5673267782_skin_1"] = { name = "Accessoire 033 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_5673267782/arkaia_accessoire_5673267782.mdl", skin = 1, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_5673267782_skin_2"] = { name = "Accessoire 033 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_5673267782/arkaia_accessoire_5673267782.mdl", skin = 2, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_a89773df8e"] = { name = "Accessoire 034", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_a89773df8e/arkaia_accessoire_a89773df8e.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_dc6e20fec4"] = { name = "Accessoire 036", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_dc6e20fec4/arkaia_accessoire_dc6e20fec4.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_6b753e9f41"] = { name = "Accessoire 037", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_6b753e9f41/arkaia_accessoire_6b753e9f41.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_adc9a2a428"] = { name = "Accessoire 038", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_adc9a2a428/arkaia_accessoire_adc9a2a428.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_7601ce0117"] = { name = "Accessoire 039", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_7601ce0117/arkaia_accessoire_7601ce0117.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_c618fc578d"] = { name = "Accessoire 040", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_c618fc578d/arkaia_accessoire_c618fc578d.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_f778fb9dcf"] = { name = "Accessoire 041", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_f778fb9dcf/arkaia_accessoire_f778fb9dcf.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_4e4438c004"] = { name = "Accessoire 042", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_4e4438c004/arkaia_accessoire_4e4438c004.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_0ab9402d50"] = { name = "Accessoire 043", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_0ab9402d50/arkaia_accessoire_0ab9402d50.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_e6ba79811e"] = { name = "Accessoire 044", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_e6ba79811e/arkaia_accessoire_e6ba79811e.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_e6ba79811e_skin_1"] = { name = "Accessoire 044 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_e6ba79811e/arkaia_accessoire_e6ba79811e.mdl", skin = 1, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_6db5e36cff"] = { name = "Accessoire 045", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_6db5e36cff/arkaia_accessoire_6db5e36cff.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_659d036f71"] = { name = "Accessoire 046", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_659d036f71/arkaia_accessoire_659d036f71.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_ed182fe245"] = { name = "Accessoire 047", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_ed182fe245/arkaia_accessoire_ed182fe245.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_ed182fe245_skin_1"] = { name = "Accessoire 047 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_ed182fe245/arkaia_accessoire_ed182fe245.mdl", skin = 1, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_ed182fe245_skin_2"] = { name = "Accessoire 047 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_ed182fe245/arkaia_accessoire_ed182fe245.mdl", skin = 2, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_e66f0ac257"] = { name = "Accessoire 048", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_e66f0ac257/arkaia_accessoire_e66f0ac257.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_a95d55b739"] = { name = "Accessoire 049", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_a95d55b739/arkaia_accessoire_a95d55b739.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_c7519bf25e"] = { name = "Accessoire 050", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_c7519bf25e/arkaia_accessoire_c7519bf25e.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_0a82150555"] = { name = "Accessoire 051", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_0a82150555/arkaia_accessoire_0a82150555.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_551daf8be9"] = { name = "Accessoire 052", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_551daf8be9/arkaia_accessoire_551daf8be9.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_a9843e0d5f"] = { name = "Accessoire 053", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_a9843e0d5f/arkaia_accessoire_a9843e0d5f.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_2e78432f5e"] = { name = "Accessoire 054", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_2e78432f5e/arkaia_accessoire_2e78432f5e.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_6d28f05e86"] = { name = "Accessoire 055", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_6d28f05e86/arkaia_accessoire_6d28f05e86.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_ec2ad9e5ac"] = { name = "Accessoire 056", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_ec2ad9e5ac/arkaia_accessoire_ec2ad9e5ac.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_cb35e9d1b8"] = { name = "Accessoire 057", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_cb35e9d1b8/arkaia_accessoire_cb35e9d1b8.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_ff22a2701d"] = { name = "Accessoire 058", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_ff22a2701d/arkaia_accessoire_ff22a2701d.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_50fa31964e"] = { name = "Accessoire 059", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_50fa31964e/arkaia_accessoire_50fa31964e.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_be5f05ace8"] = { name = "Accessoire 060", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_be5f05ace8/arkaia_accessoire_be5f05ace8.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_f40162f63c"] = { name = "Accessoire 061", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_f40162f63c/arkaia_accessoire_f40162f63c.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_c68f41d085"] = { name = "Accessoire 062", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_c68f41d085/arkaia_accessoire_c68f41d085.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_4d1092787e"] = { name = "Accessoire 063", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_4d1092787e/arkaia_accessoire_4d1092787e.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_ecfa46376e"] = { name = "Accessoire 064", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_ecfa46376e/arkaia_accessoire_ecfa46376e.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_2147cb83e8"] = { name = "Accessoire 065", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_2147cb83e8/arkaia_accessoire_2147cb83e8.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_1ebdc03c32"] = { name = "Accessoire 066", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_1ebdc03c32/arkaia_accessoire_1ebdc03c32.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_b9ff5fa265"] = { name = "Accessoire 067", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_b9ff5fa265/arkaia_accessoire_b9ff5fa265.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_c5b1963c5d"] = { name = "Accessoire 068", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_c5b1963c5d/arkaia_accessoire_c5b1963c5d.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_37afafd6b1"] = { name = "Accessoire 069", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_37afafd6b1/arkaia_accessoire_37afafd6b1.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_8b5cba425a"] = { name = "Accessoire 070", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_8b5cba425a/arkaia_accessoire_8b5cba425a.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_1d1cf46ecf"] = { name = "Accessoire 071", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_1d1cf46ecf/arkaia_accessoire_1d1cf46ecf.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_56181d2503"] = { name = "Accessoire 072", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_56181d2503/arkaia_accessoire_56181d2503.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_7da466dc15"] = { name = "Accessoire 073", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_7da466dc15/arkaia_accessoire_7da466dc15.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_58b6552352"] = { name = "Accessoire 074", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_58b6552352/arkaia_accessoire_58b6552352.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_619de811d7"] = { name = "Accessoire 075", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_619de811d7/arkaia_accessoire_619de811d7.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_98ea1308ef"] = { name = "Accessoire 076", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_98ea1308ef/arkaia_accessoire_98ea1308ef.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_c421d6e9af"] = { name = "Accessoire 077", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_c421d6e9af/arkaia_accessoire_c421d6e9af.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_8147611e82"] = { name = "Accessoire 078", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_8147611e82/arkaia_accessoire_8147611e82.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_09096d47fe"] = { name = "Accessoire 079", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_09096d47fe/arkaia_accessoire_09096d47fe.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_c4e3a4d7eb"] = { name = "Accessoire 080", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_c4e3a4d7eb/arkaia_accessoire_c4e3a4d7eb.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_1022a1f44b"] = { name = "Accessoire 081", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_1022a1f44b/arkaia_accessoire_1022a1f44b.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_c19f9de95d"] = { name = "Accessoire 082", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_c19f9de95d/arkaia_accessoire_c19f9de95d.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_f2fca1b03c"] = { name = "Accessoire 083", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_f2fca1b03c/arkaia_accessoire_f2fca1b03c.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_8aca8d995c"] = { name = "Accessoire 084", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_8aca8d995c/arkaia_accessoire_8aca8d995c.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_33660be594"] = { name = "Accessoire 085", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_33660be594/arkaia_accessoire_33660be594.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_33660be594_skin_1"] = { name = "Accessoire 085 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_33660be594/arkaia_accessoire_33660be594.mdl", skin = 1, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_4fef73cc86"] = { name = "Accessoire 086", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_4fef73cc86/arkaia_accessoire_4fef73cc86.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_406692966d"] = { name = "Accessoire 087", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_406692966d/arkaia_accessoire_406692966d.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_efb3950050"] = { name = "Accessoire 088", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_efb3950050/arkaia_accessoire_efb3950050.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_1926dc062d"] = { name = "Accessoire 089", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_1926dc062d/arkaia_accessoire_1926dc062d.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_e8219babdc"] = { name = "Accessoire 090", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_e8219babdc/arkaia_accessoire_e8219babdc.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_6589f8c811"] = { name = "Accessoire 091", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_6589f8c811/arkaia_accessoire_6589f8c811.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_59e4b8f213"] = { name = "Accessoire 092", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_59e4b8f213/arkaia_accessoire_59e4b8f213.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_c278e37886"] = { name = "Accessoire 093", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_c278e37886/arkaia_accessoire_c278e37886.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_8412c07bc8"] = { name = "Accessoire 094", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_8412c07bc8/arkaia_accessoire_8412c07bc8.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_c4fb09e872"] = { name = "Accessoire 095", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_c4fb09e872/arkaia_accessoire_c4fb09e872.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_7f75cf90b8"] = { name = "Accessoire 096", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_7f75cf90b8/arkaia_accessoire_7f75cf90b8.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_d22ba72c8d"] = { name = "Accessoire 097", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_d22ba72c8d/arkaia_accessoire_d22ba72c8d.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_cd77602736"] = { name = "Accessoire 099", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_cd77602736/arkaia_accessoire_cd77602736.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_084044aa9f"] = { name = "Accessoire 100", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_084044aa9f/arkaia_accessoire_084044aa9f.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_e5b8b18d34"] = { name = "Accessoire 102", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_e5b8b18d34/arkaia_accessoire_e5b8b18d34.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_098f37c0b3"] = { name = "Accessoire 103", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_098f37c0b3/arkaia_accessoire_098f37c0b3.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_ade5244b93"] = { name = "Accessoire 104", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_ade5244b93/arkaia_accessoire_ade5244b93.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_1d8af6a456"] = { name = "Accessoire 105", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_1d8af6a456/arkaia_accessoire_1d8af6a456.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_5f2f912265"] = { name = "Accessoire 106", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_5f2f912265/arkaia_accessoire_5f2f912265.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_c1bcfe15e2"] = { name = "Accessoire 107", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_c1bcfe15e2/arkaia_accessoire_c1bcfe15e2.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_e6742e2817"] = { name = "Accessoire 108", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_e6742e2817/arkaia_accessoire_e6742e2817.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_311db664ce"] = { name = "Accessoire 109", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_311db664ce/arkaia_accessoire_311db664ce.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_ff4efa1187"] = { name = "Accessoire 110", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_ff4efa1187/arkaia_accessoire_ff4efa1187.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_6eb72d4cde"] = { name = "Accessoire 111", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_6eb72d4cde/arkaia_accessoire_6eb72d4cde.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_69207c2ea5"] = { name = "Accessoire 112", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_69207c2ea5/arkaia_accessoire_69207c2ea5.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_a38c1dadfd"] = { name = "Accessoire 113", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_a38c1dadfd/arkaia_accessoire_a38c1dadfd.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_890f6d9c73"] = { name = "Accessoire 114", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_890f6d9c73/arkaia_accessoire_890f6d9c73.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_979e7160f4"] = { name = "Accessoire 117", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_979e7160f4/arkaia_accessoire_979e7160f4.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_acabff1b2a"] = { name = "Accessoire 118", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_acabff1b2a/arkaia_accessoire_acabff1b2a.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_cb498b4ab5"] = { name = "Accessoire 120", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_cb498b4ab5/arkaia_accessoire_cb498b4ab5.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_cb498b4ab5_skin_1"] = { name = "Accessoire 120 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_cb498b4ab5/arkaia_accessoire_cb498b4ab5.mdl", skin = 1, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_cb498b4ab5_skin_2"] = { name = "Accessoire 120 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_cb498b4ab5/arkaia_accessoire_cb498b4ab5.mdl", skin = 2, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_cb498b4ab5_skin_3"] = { name = "Accessoire 120 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_cb498b4ab5/arkaia_accessoire_cb498b4ab5.mdl", skin = 3, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_cb498b4ab5_skin_4"] = { name = "Accessoire 120 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_cb498b4ab5/arkaia_accessoire_cb498b4ab5.mdl", skin = 4, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_cb498b4ab5_skin_5"] = { name = "Accessoire 120 · Variante 6", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_cb498b4ab5/arkaia_accessoire_cb498b4ab5.mdl", skin = 5, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_d5e47ae6ca"] = { name = "Accessoire 121", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_d5e47ae6ca/arkaia_accessoire_d5e47ae6ca.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_b0b0b227ea"] = { name = "Accessoire 123", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_b0b0b227ea/arkaia_accessoire_b0b0b227ea.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_b0aa834977"] = { name = "Accessoire 124", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_b0aa834977/arkaia_accessoire_b0aa834977.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_9f56bf88f2"] = { name = "Accessoire 125", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_9f56bf88f2/arkaia_accessoire_9f56bf88f2.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_29031687f0"] = { name = "Accessoire 126", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_29031687f0/arkaia_accessoire_29031687f0.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_c567e21eeb"] = { name = "Accessoire 127", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_c567e21eeb/arkaia_accessoire_c567e21eeb.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_ccd7a708f7"] = { name = "Accessoire 128", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_ccd7a708f7/arkaia_accessoire_ccd7a708f7.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_a95f8f1a9a"] = { name = "Accessoire 129", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_a95f8f1a9a/arkaia_accessoire_a95f8f1a9a.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_3e4b00a5cb"] = { name = "Accessoire 130", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_3e4b00a5cb/arkaia_accessoire_3e4b00a5cb.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_fd14739d49"] = { name = "Accessoire 131", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_fd14739d49/arkaia_accessoire_fd14739d49.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_fed78bdc5c"] = { name = "Accessoire 132", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_fed78bdc5c/arkaia_accessoire_fed78bdc5c.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_ef365e8655"] = { name = "Accessoire 133", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_ef365e8655/arkaia_accessoire_ef365e8655.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_6b2f125645"] = { name = "Accessoire 134", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_6b2f125645/arkaia_accessoire_6b2f125645.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_8ebcbb9dda"] = { name = "Accessoire 135", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_8ebcbb9dda/arkaia_accessoire_8ebcbb9dda.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_f28bc355ce"] = { name = "Accessoire 136", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_f28bc355ce/arkaia_accessoire_f28bc355ce.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_b347408247"] = { name = "Accessoire 138", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_b347408247/arkaia_accessoire_b347408247.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_b6bb12be60"] = { name = "Accessoire 139", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_b6bb12be60/arkaia_accessoire_b6bb12be60.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_4ed92594f1"] = { name = "Accessoire 140", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_4ed92594f1/arkaia_accessoire_4ed92594f1.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_d9dff98bf5"] = { name = "Accessoire 141", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_d9dff98bf5/arkaia_accessoire_d9dff98bf5.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_97bf724b56"] = { name = "Accessoire 142", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_97bf724b56/arkaia_accessoire_97bf724b56.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_96e6d8ebe4"] = { name = "Accessoire 143", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_96e6d8ebe4/arkaia_accessoire_96e6d8ebe4.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_70c7b6916f"] = { name = "Accessoire 144", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_70c7b6916f/arkaia_accessoire_70c7b6916f.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_4271e3765d"] = { name = "Accessoire 145", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_4271e3765d/arkaia_accessoire_4271e3765d.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_baa40c9a84"] = { name = "Accessoire 146", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_baa40c9a84/arkaia_accessoire_baa40c9a84.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_36a4f6ac92"] = { name = "Accessoire 147", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_36a4f6ac92/arkaia_accessoire_36a4f6ac92.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_f927873f66"] = { name = "Accessoire 148", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_f927873f66/arkaia_accessoire_f927873f66.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_4b8a29e051"] = { name = "Accessoire 149", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_4b8a29e051/arkaia_accessoire_4b8a29e051.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_2bf60c44b6"] = { name = "Accessoire 150", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_2bf60c44b6/arkaia_accessoire_2bf60c44b6.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_b891604acc"] = { name = "Accessoire 151", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_b891604acc/arkaia_accessoire_b891604acc.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_5cc3ac93c4"] = { name = "Accessoire 152", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_5cc3ac93c4/arkaia_accessoire_5cc3ac93c4.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_08da2f7502"] = { name = "Accessoire 153", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_08da2f7502/arkaia_accessoire_08da2f7502.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_7655a1298c"] = { name = "Accessoire 154", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_7655a1298c/arkaia_accessoire_7655a1298c.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_0d831d29e5"] = { name = "Accessoire 155", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_0d831d29e5/arkaia_accessoire_0d831d29e5.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_019ac02d2e"] = { name = "Accessoire 156", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_019ac02d2e/arkaia_accessoire_019ac02d2e.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_d6eee25b9c"] = { name = "Accessoire 157", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_d6eee25b9c/arkaia_accessoire_d6eee25b9c.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_20dfc2042e"] = { name = "Accessoire 158", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_20dfc2042e/arkaia_accessoire_20dfc2042e.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_671ac0c34e"] = { name = "Accessoire 159", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_671ac0c34e/arkaia_accessoire_671ac0c34e.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_26b7834a7e"] = { name = "Accessoire 160", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_26b7834a7e/arkaia_accessoire_26b7834a7e.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_b22157e8b4"] = { name = "Accessoire 161", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_b22157e8b4/arkaia_accessoire_b22157e8b4.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_accessoire_58cbd19e3d"] = { name = "Accessoire 162", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_accessoire_58cbd19e3d/arkaia_accessoire_58cbd19e3d.mdl", skin = 0, equipable = "accessoire", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_5e63a3cef3"] = { name = "Lame 001", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_5e63a3cef3/arkaia_lame_5e63a3cef3.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_3331e8a68d"] = { name = "Lame 002", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_3331e8a68d/arkaia_lame_3331e8a68d.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_b9ca6fd6fa"] = { name = "Lame 003", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_b9ca6fd6fa/arkaia_lame_b9ca6fd6fa.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_1ad52bab6c"] = { name = "Lame 004", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_1ad52bab6c/arkaia_lame_1ad52bab6c.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_142c8c3895"] = { name = "Lame 005", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_142c8c3895/arkaia_lame_142c8c3895.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_d2dcf87c3c"] = { name = "Lame 007", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_d2dcf87c3c/arkaia_lame_d2dcf87c3c.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_c3090c40c2"] = { name = "Lame 008", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_c3090c40c2/arkaia_lame_c3090c40c2.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_b0b15e0b92"] = { name = "Lame 009", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_b0b15e0b92/arkaia_lame_b0b15e0b92.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_6727b8748c"] = { name = "Lame 010", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_6727b8748c/arkaia_lame_6727b8748c.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_a122982631"] = { name = "Lame 011", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_a122982631/arkaia_lame_a122982631.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_a9e2d667b2"] = { name = "Lame 012", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_a9e2d667b2/arkaia_lame_a9e2d667b2.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_2b5f3104cf"] = { name = "Lame 013", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_2b5f3104cf/arkaia_lame_2b5f3104cf.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_25c9c23cee"] = { name = "Lame 014", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_25c9c23cee/arkaia_lame_25c9c23cee.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_c89842e771"] = { name = "Lame 015", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_c89842e771/arkaia_lame_c89842e771.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_53fa8089ca"] = { name = "Lame 016", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_53fa8089ca/arkaia_lame_53fa8089ca.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_c2d95cd4b9"] = { name = "Lame 017", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_c2d95cd4b9/arkaia_lame_c2d95cd4b9.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_8ba592f448"] = { name = "Lame 018", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_8ba592f448/arkaia_lame_8ba592f448.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_69d091d12d"] = { name = "Lame 019", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_69d091d12d/arkaia_lame_69d091d12d.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_5ab8922dcc"] = { name = "Lame 020", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_5ab8922dcc/arkaia_lame_5ab8922dcc.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_b0601bc5cb"] = { name = "Lame 021", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_b0601bc5cb/arkaia_lame_b0601bc5cb.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_b0601bc5cb_skin_1"] = { name = "Lame 021 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_b0601bc5cb/arkaia_lame_b0601bc5cb.mdl", skin = 1, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_b0601bc5cb_skin_2"] = { name = "Lame 021 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_b0601bc5cb/arkaia_lame_b0601bc5cb.mdl", skin = 2, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_b0601bc5cb_skin_3"] = { name = "Lame 021 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_b0601bc5cb/arkaia_lame_b0601bc5cb.mdl", skin = 3, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_b0601bc5cb_skin_4"] = { name = "Lame 021 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_b0601bc5cb/arkaia_lame_b0601bc5cb.mdl", skin = 4, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_0e613c600d"] = { name = "Lame 022", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_0e613c600d/arkaia_lame_0e613c600d.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_a6ac72bb84"] = { name = "Lame 023", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_a6ac72bb84/arkaia_lame_a6ac72bb84.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_fc382b4b48"] = { name = "Lame 024", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_fc382b4b48/arkaia_lame_fc382b4b48.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_b7034fe1ce"] = { name = "Lame 025", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_b7034fe1ce/arkaia_lame_b7034fe1ce.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_612c873e5e"] = { name = "Lame 026", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_612c873e5e/arkaia_lame_612c873e5e.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_1ad9902b0f"] = { name = "Lame 027", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_1ad9902b0f/arkaia_lame_1ad9902b0f.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_4cb8eba919"] = { name = "Lame 031", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_4cb8eba919/arkaia_lame_4cb8eba919.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_053084aec8"] = { name = "Lame 032", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_053084aec8/arkaia_lame_053084aec8.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_733d774580"] = { name = "Lame 033", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_733d774580/arkaia_lame_733d774580.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_2a350efb09"] = { name = "Lame 034", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_2a350efb09/arkaia_lame_2a350efb09.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_55c479819c"] = { name = "Lame 035", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_55c479819c/arkaia_lame_55c479819c.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_c4c88fd05e"] = { name = "Lame 036", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_c4c88fd05e/arkaia_lame_c4c88fd05e.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_b2830d3b2f"] = { name = "Lame 037", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_b2830d3b2f/arkaia_lame_b2830d3b2f.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_a97312444d"] = { name = "Lame 038", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_a97312444d/arkaia_lame_a97312444d.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_5998dfb7b9"] = { name = "Lame 039", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_5998dfb7b9/arkaia_lame_5998dfb7b9.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_70ebb5fcd5"] = { name = "Lame 040", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_70ebb5fcd5/arkaia_lame_70ebb5fcd5.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_24f7baebe6"] = { name = "Lame 041", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_24f7baebe6/arkaia_lame_24f7baebe6.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_c55ba7a180"] = { name = "Lame 042", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_c55ba7a180/arkaia_lame_c55ba7a180.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_b4a63c78d7"] = { name = "Lame 043", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_b4a63c78d7/arkaia_lame_b4a63c78d7.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_d2dbb2d904"] = { name = "Lame 044", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_d2dbb2d904/arkaia_lame_d2dbb2d904.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_f025d8b11c"] = { name = "Lame 045", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_f025d8b11c/arkaia_lame_f025d8b11c.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_eb24a86e54"] = { name = "Lame 046", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_eb24a86e54/arkaia_lame_eb24a86e54.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_c4825c8f1c"] = { name = "Lame 047", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_c4825c8f1c/arkaia_lame_c4825c8f1c.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_2b1c45927f"] = { name = "Lame 048", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_2b1c45927f/arkaia_lame_2b1c45927f.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_ed41644519"] = { name = "Lame 049", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_ed41644519/arkaia_lame_ed41644519.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_2ccc49deb2"] = { name = "Lame 050", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_2ccc49deb2/arkaia_lame_2ccc49deb2.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_d44b943909"] = { name = "Lame 051", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_d44b943909/arkaia_lame_d44b943909.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_7de985a42e"] = { name = "Lame 053", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_7de985a42e/arkaia_lame_7de985a42e.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_c9d41f3fd0"] = { name = "Lame 054", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_c9d41f3fd0/arkaia_lame_c9d41f3fd0.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_059644c31c"] = { name = "Lame 055", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_059644c31c/arkaia_lame_059644c31c.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_14d5a6978a"] = { name = "Lame 056", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_14d5a6978a/arkaia_lame_14d5a6978a.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_2d0b931df6"] = { name = "Lame 057", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_2d0b931df6/arkaia_lame_2d0b931df6.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_cc9dc3931a"] = { name = "Lame 058", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_cc9dc3931a/arkaia_lame_cc9dc3931a.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_526f930b04"] = { name = "Lame 059", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_526f930b04/arkaia_lame_526f930b04.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_1f1fbbcb4d"] = { name = "Lame 060", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_1f1fbbcb4d/arkaia_lame_1f1fbbcb4d.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_18573675ab"] = { name = "Lame 061", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_18573675ab/arkaia_lame_18573675ab.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_fea7a53e45"] = { name = "Lame 062", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_fea7a53e45/arkaia_lame_fea7a53e45.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_be7077e340"] = { name = "Lame 063", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_be7077e340/arkaia_lame_be7077e340.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_af6fea898c"] = { name = "Lame 064", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_af6fea898c/arkaia_lame_af6fea898c.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_f110ea09b5"] = { name = "Lame 065", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_f110ea09b5/arkaia_lame_f110ea09b5.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_8e925a66a0"] = { name = "Lame 067", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_8e925a66a0/arkaia_lame_8e925a66a0.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_3d98cbb909"] = { name = "Lame 069", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_3d98cbb909/arkaia_lame_3d98cbb909.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_83af8539c4"] = { name = "Lame 070", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_83af8539c4/arkaia_lame_83af8539c4.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_b78d05f68a"] = { name = "Lame 071", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_b78d05f68a/arkaia_lame_b78d05f68a.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_c949c7d870"] = { name = "Lame 073", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_c949c7d870/arkaia_lame_c949c7d870.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_23fa7c6e79"] = { name = "Lame 074", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_23fa7c6e79/arkaia_lame_23fa7c6e79.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_1186bb2415"] = { name = "Lame 075", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_1186bb2415/arkaia_lame_1186bb2415.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_1b51d97992"] = { name = "Lame 076", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_1b51d97992/arkaia_lame_1b51d97992.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_1a217684d8"] = { name = "Lame 077", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_1a217684d8/arkaia_lame_1a217684d8.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_422292b8c5"] = { name = "Lame 078", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_422292b8c5/arkaia_lame_422292b8c5.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_91cc3005fc"] = { name = "Lame 079", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_91cc3005fc/arkaia_lame_91cc3005fc.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_0f0721ff78"] = { name = "Lame 080", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_0f0721ff78/arkaia_lame_0f0721ff78.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_1659914ef5"] = { name = "Lame 081", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_1659914ef5/arkaia_lame_1659914ef5.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_9c82b09681"] = { name = "Lame 082", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_9c82b09681/arkaia_lame_9c82b09681.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_ed9bf84539"] = { name = "Lame 083", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_ed9bf84539/arkaia_lame_ed9bf84539.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_35b904a4c0"] = { name = "Lame 084", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_35b904a4c0/arkaia_lame_35b904a4c0.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_a6d853c99f"] = { name = "Lame 085", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_a6d853c99f/arkaia_lame_a6d853c99f.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_818e610b58"] = { name = "Lame 086", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_818e610b58/arkaia_lame_818e610b58.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_b4eed96f0d"] = { name = "Lame 087", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_b4eed96f0d/arkaia_lame_b4eed96f0d.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_e6fdab19e3"] = { name = "Lame 088", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_e6fdab19e3/arkaia_lame_e6fdab19e3.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_b8f8eb4e97"] = { name = "Lame 089", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_b8f8eb4e97/arkaia_lame_b8f8eb4e97.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_7d074dad30"] = { name = "Lame 090", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_7d074dad30/arkaia_lame_7d074dad30.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_24a2fc79b7"] = { name = "Lame 091", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_24a2fc79b7/arkaia_lame_24a2fc79b7.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_f672a935d0"] = { name = "Lame 092", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_f672a935d0/arkaia_lame_f672a935d0.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_da8d194a8e"] = { name = "Lame 093", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_da8d194a8e/arkaia_lame_da8d194a8e.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_ae7bd8cfbe"] = { name = "Lame 094", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_ae7bd8cfbe/arkaia_lame_ae7bd8cfbe.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_a3d7f5891e"] = { name = "Lame 095", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_a3d7f5891e/arkaia_lame_a3d7f5891e.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_5253f59325"] = { name = "Lame 096", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_5253f59325/arkaia_lame_5253f59325.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_f4454f2ec8"] = { name = "Lame 097", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_f4454f2ec8/arkaia_lame_f4454f2ec8.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_57884a1a47"] = { name = "Lame 098", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_57884a1a47/arkaia_lame_57884a1a47.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_b42785b4d2"] = { name = "Lame 099", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_b42785b4d2/arkaia_lame_b42785b4d2.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_c25cbd0d5e"] = { name = "Lame 100", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_c25cbd0d5e/arkaia_lame_c25cbd0d5e.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_57500161ba"] = { name = "Lame 101", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_57500161ba/arkaia_lame_57500161ba.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_11281ad6e8"] = { name = "Lame 102", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_11281ad6e8/arkaia_lame_11281ad6e8.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_715b215616"] = { name = "Lame 103", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_715b215616/arkaia_lame_715b215616.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_29a1c93edb"] = { name = "Lame 105", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_29a1c93edb/arkaia_lame_29a1c93edb.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_d8b8a784a4"] = { name = "Lame 106", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_d8b8a784a4/arkaia_lame_d8b8a784a4.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_785cbc8a12"] = { name = "Lame 107", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_785cbc8a12/arkaia_lame_785cbc8a12.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_314fb71319"] = { name = "Lame 108", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_314fb71319/arkaia_lame_314fb71319.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_da047c9eb1"] = { name = "Lame 110", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_da047c9eb1/arkaia_lame_da047c9eb1.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_da047c9eb1_skin_1"] = { name = "Lame 110 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_da047c9eb1/arkaia_lame_da047c9eb1.mdl", skin = 1, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_da047c9eb1_skin_2"] = { name = "Lame 110 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_da047c9eb1/arkaia_lame_da047c9eb1.mdl", skin = 2, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_da047c9eb1_skin_3"] = { name = "Lame 110 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_da047c9eb1/arkaia_lame_da047c9eb1.mdl", skin = 3, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_2b1095e579"] = { name = "Lame 112", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_2b1095e579/arkaia_lame_2b1095e579.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_c6ced4cf2d"] = { name = "Lame 113", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_c6ced4cf2d/arkaia_lame_c6ced4cf2d.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_c6ced4cf2d_skin_1"] = { name = "Lame 113 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_c6ced4cf2d/arkaia_lame_c6ced4cf2d.mdl", skin = 1, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_c6ced4cf2d_skin_2"] = { name = "Lame 113 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_c6ced4cf2d/arkaia_lame_c6ced4cf2d.mdl", skin = 2, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_c6ced4cf2d_skin_3"] = { name = "Lame 113 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_c6ced4cf2d/arkaia_lame_c6ced4cf2d.mdl", skin = 3, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_d14fb89e77"] = { name = "Lame 114", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_d14fb89e77/arkaia_lame_d14fb89e77.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_f5b12d9e09"] = { name = "Lame 115", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_f5b12d9e09/arkaia_lame_f5b12d9e09.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_fbae15fd2b"] = { name = "Lame 116", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_fbae15fd2b/arkaia_lame_fbae15fd2b.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_ab7ebfc4f0"] = { name = "Lame 117", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_ab7ebfc4f0/arkaia_lame_ab7ebfc4f0.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_4c21682da9"] = { name = "Lame 118", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_4c21682da9/arkaia_lame_4c21682da9.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_d75e4052f4"] = { name = "Lame 119", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_d75e4052f4/arkaia_lame_d75e4052f4.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_a270cf3073"] = { name = "Lame 120", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_a270cf3073/arkaia_lame_a270cf3073.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_790e2ae357"] = { name = "Lame 121", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_790e2ae357/arkaia_lame_790e2ae357.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_30d972b738"] = { name = "Lame 122", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_30d972b738/arkaia_lame_30d972b738.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_a38e80b8d7"] = { name = "Lame 123", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_a38e80b8d7/arkaia_lame_a38e80b8d7.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_33dff06949"] = { name = "Lame 124", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_33dff06949/arkaia_lame_33dff06949.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_06577e20fe"] = { name = "Lame 125", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_06577e20fe/arkaia_lame_06577e20fe.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_dd3e312362"] = { name = "Lame 126", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_dd3e312362/arkaia_lame_dd3e312362.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_6c06784a5c"] = { name = "Lame 127", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_6c06784a5c/arkaia_lame_6c06784a5c.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_e9a0f476b0"] = { name = "Lame 129", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_e9a0f476b0/arkaia_lame_e9a0f476b0.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_64396dbf9c"] = { name = "Lame 130", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_64396dbf9c/arkaia_lame_64396dbf9c.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_dc6fe14b60"] = { name = "Lame 131", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_dc6fe14b60/arkaia_lame_dc6fe14b60.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_301ba16a1d"] = { name = "Lame 132", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_301ba16a1d/arkaia_lame_301ba16a1d.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_f9b651a689"] = { name = "Lame 133", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_f9b651a689/arkaia_lame_f9b651a689.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_c4b1c61898"] = { name = "Lame 134", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_c4b1c61898/arkaia_lame_c4b1c61898.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_6e4ce7c492"] = { name = "Lame 135", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_6e4ce7c492/arkaia_lame_6e4ce7c492.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_b3de581f17"] = { name = "Lame 136", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_b3de581f17/arkaia_lame_b3de581f17.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_54af4a78bf"] = { name = "Lame 137", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_54af4a78bf/arkaia_lame_54af4a78bf.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_16da9601a9"] = { name = "Lame 138", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_16da9601a9/arkaia_lame_16da9601a9.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_929994c7b5"] = { name = "Lame 139", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_929994c7b5/arkaia_lame_929994c7b5.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_1366f68490"] = { name = "Lame 140", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_1366f68490/arkaia_lame_1366f68490.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_94cb89b177"] = { name = "Lame 141", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_94cb89b177/arkaia_lame_94cb89b177.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_2b2dac57c2"] = { name = "Lame 142", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_2b2dac57c2/arkaia_lame_2b2dac57c2.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_355f1ad2b5"] = { name = "Lame 143", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_355f1ad2b5/arkaia_lame_355f1ad2b5.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_6735ab556e"] = { name = "Lame 144", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_6735ab556e/arkaia_lame_6735ab556e.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_238005347e"] = { name = "Lame 145", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_238005347e/arkaia_lame_238005347e.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_8162f64d96"] = { name = "Lame 146", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_8162f64d96/arkaia_lame_8162f64d96.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_2b683a3a78"] = { name = "Lame 147", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_2b683a3a78/arkaia_lame_2b683a3a78.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_54a59e0988"] = { name = "Lame 148", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_54a59e0988/arkaia_lame_54a59e0988.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_f5750a78ec"] = { name = "Lame 149", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_f5750a78ec/arkaia_lame_f5750a78ec.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_200e87f24d"] = { name = "Lame 150", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_200e87f24d/arkaia_lame_200e87f24d.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_925e2d1d0d"] = { name = "Lame 151", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_925e2d1d0d/arkaia_lame_925e2d1d0d.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_f61ed1a6a1"] = { name = "Lame 152", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_f61ed1a6a1/arkaia_lame_f61ed1a6a1.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_ca660db6dd"] = { name = "Lame 153", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_ca660db6dd/arkaia_lame_ca660db6dd.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_82d4196d0c"] = { name = "Lame 154", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_82d4196d0c/arkaia_lame_82d4196d0c.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_e3cd18403f"] = { name = "Lame 155", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_e3cd18403f/arkaia_lame_e3cd18403f.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_90c4a360f0"] = { name = "Lame 156", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_90c4a360f0/arkaia_lame_90c4a360f0.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_ed06b88a4d"] = { name = "Lame 157", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_ed06b88a4d/arkaia_lame_ed06b88a4d.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_25f98502fc"] = { name = "Lame 158", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_25f98502fc/arkaia_lame_25f98502fc.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_c0d19446b5"] = { name = "Lame 159", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_c0d19446b5/arkaia_lame_c0d19446b5.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_fd63144042"] = { name = "Lame 160", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_fd63144042/arkaia_lame_fd63144042.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_4226afac4f"] = { name = "Lame 161", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_4226afac4f/arkaia_lame_4226afac4f.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_8c170dadd0"] = { name = "Lame 162", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_8c170dadd0/arkaia_lame_8c170dadd0.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_ed0c4609d7"] = { name = "Lame 163", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_ed0c4609d7/arkaia_lame_ed0c4609d7.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_758ad01fcd"] = { name = "Lame 164", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_758ad01fcd/arkaia_lame_758ad01fcd.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_82d758ddd5"] = { name = "Lame 165", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_82d758ddd5/arkaia_lame_82d758ddd5.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_3cfb3d8869"] = { name = "Lame 166", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_3cfb3d8869/arkaia_lame_3cfb3d8869.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_a770d8cfd7"] = { name = "Lame 167", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_a770d8cfd7/arkaia_lame_a770d8cfd7.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_49e9b1f385"] = { name = "Lame 168", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_49e9b1f385/arkaia_lame_49e9b1f385.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_ae840b9ad8"] = { name = "Lame 169", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_ae840b9ad8/arkaia_lame_ae840b9ad8.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_1d3d5bcf44"] = { name = "Lame 170", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_1d3d5bcf44/arkaia_lame_1d3d5bcf44.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_f01299f911"] = { name = "Lame 171", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_f01299f911/arkaia_lame_f01299f911.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_75883f7e91"] = { name = "Lame 172", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_75883f7e91/arkaia_lame_75883f7e91.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_e962ac5df2"] = { name = "Lame 173", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_e962ac5df2/arkaia_lame_e962ac5df2.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_5e8d829e86"] = { name = "Lame 174", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_5e8d829e86/arkaia_lame_5e8d829e86.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_a205b9fe5a"] = { name = "Lame 175", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_a205b9fe5a/arkaia_lame_a205b9fe5a.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_1519454d60"] = { name = "Lame 176", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_1519454d60/arkaia_lame_1519454d60.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_0a3d9d566c"] = { name = "Lame 177", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_0a3d9d566c/arkaia_lame_0a3d9d566c.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_35aab57fbb"] = { name = "Lame 178", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_35aab57fbb/arkaia_lame_35aab57fbb.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_ce14bc870c"] = { name = "Lame 179", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_ce14bc870c/arkaia_lame_ce14bc870c.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_9f6cd7484f"] = { name = "Lame 180", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_9f6cd7484f/arkaia_lame_9f6cd7484f.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_82e803ebe2"] = { name = "Lame 181", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_82e803ebe2/arkaia_lame_82e803ebe2.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_be1ab6ec8c"] = { name = "Lame 182", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_be1ab6ec8c/arkaia_lame_be1ab6ec8c.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_bb65793676"] = { name = "Lame 183", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_bb65793676/arkaia_lame_bb65793676.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_def61ad36d"] = { name = "Lame 184", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_def61ad36d/arkaia_lame_def61ad36d.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_029c9d1031"] = { name = "Lame 185", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_029c9d1031/arkaia_lame_029c9d1031.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_59be349554"] = { name = "Lame 186", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_59be349554/arkaia_lame_59be349554.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_7e0edf9687"] = { name = "Lame 187", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_7e0edf9687/arkaia_lame_7e0edf9687.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_a697189071"] = { name = "Lame 188", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_a697189071/arkaia_lame_a697189071.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_c630c373cc"] = { name = "Lame 189", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_c630c373cc/arkaia_lame_c630c373cc.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_a05fb954bf"] = { name = "Lame 190", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_a05fb954bf/arkaia_lame_a05fb954bf.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_8fd28be334"] = { name = "Lame 191", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_8fd28be334/arkaia_lame_8fd28be334.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_39af0e2263"] = { name = "Lame 192", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_39af0e2263/arkaia_lame_39af0e2263.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_7df6fc0239"] = { name = "Lame 193", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_7df6fc0239/arkaia_lame_7df6fc0239.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_47138a1c30"] = { name = "Lame 194", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_47138a1c30/arkaia_lame_47138a1c30.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_670b5ff61c"] = { name = "Lame 195", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_670b5ff61c/arkaia_lame_670b5ff61c.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_cb54add61e"] = { name = "Lame 196", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_cb54add61e/arkaia_lame_cb54add61e.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_98348472e9"] = { name = "Lame 197", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_98348472e9/arkaia_lame_98348472e9.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_07d3aaa4d2"] = { name = "Lame 198", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_07d3aaa4d2/arkaia_lame_07d3aaa4d2.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_7d99e2d67b"] = { name = "Lame 199", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_7d99e2d67b/arkaia_lame_7d99e2d67b.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_52919d2820"] = { name = "Lame 200", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_52919d2820/arkaia_lame_52919d2820.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_1ce019163b"] = { name = "Lame 201", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_1ce019163b/arkaia_lame_1ce019163b.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_99299f75e5"] = { name = "Lame 202", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_99299f75e5/arkaia_lame_99299f75e5.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_679936f461"] = { name = "Lame 203", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_679936f461/arkaia_lame_679936f461.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_8639313ad5"] = { name = "Lame 204", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_8639313ad5/arkaia_lame_8639313ad5.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_0ddfa66d06"] = { name = "Lame 205", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_0ddfa66d06/arkaia_lame_0ddfa66d06.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_ab6adc4603"] = { name = "Lame 206", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_ab6adc4603/arkaia_lame_ab6adc4603.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_lame_1b6bf60ff6"] = { name = "Lame 207", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_lame_1b6bf60ff6/arkaia_lame_1b6bf60ff6.mdl", skin = 0, equipable = "arme", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_b881840233"] = { name = "Tenue 001", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_b881840233/arkaia_tenue_b881840233.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_fb32076a80"] = { name = "Tenue 002", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_fb32076a80/arkaia_tenue_fb32076a80.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_ee4e448801"] = { name = "Tenue 003", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_ee4e448801/arkaia_tenue_ee4e448801.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_ccecb89203"] = { name = "Tenue 004", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_ccecb89203/arkaia_tenue_ccecb89203.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_ccecb89203_skin_1"] = { name = "Tenue 004 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_ccecb89203/arkaia_tenue_ccecb89203.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_475eac2e45"] = { name = "Tenue 005", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_475eac2e45/arkaia_tenue_475eac2e45.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d762a15a71"] = { name = "Tenue 006", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d762a15a71/arkaia_tenue_d762a15a71.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_785b0431f4"] = { name = "Tenue 007", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_785b0431f4/arkaia_tenue_785b0431f4.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_6f010a9cdc"] = { name = "Tenue 008", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_6f010a9cdc/arkaia_tenue_6f010a9cdc.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_a6b489420d"] = { name = "Tenue 009", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_a6b489420d/arkaia_tenue_a6b489420d.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_16f0b8d75e"] = { name = "Tenue 010", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_16f0b8d75e/arkaia_tenue_16f0b8d75e.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_981180ee80"] = { name = "Tenue 011", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_981180ee80/arkaia_tenue_981180ee80.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_b312fd4744"] = { name = "Tenue 012", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_b312fd4744/arkaia_tenue_b312fd4744.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_490dadbaee"] = { name = "Tenue 013", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_490dadbaee/arkaia_tenue_490dadbaee.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_e9c6d13127"] = { name = "Tenue 014", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_e9c6d13127/arkaia_tenue_e9c6d13127.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_4ebb35f4a4"] = { name = "Tenue 015", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_4ebb35f4a4/arkaia_tenue_4ebb35f4a4.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_cc84041383"] = { name = "Tenue 016", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_cc84041383/arkaia_tenue_cc84041383.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_9797ed84e6"] = { name = "Tenue 017", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_9797ed84e6/arkaia_tenue_9797ed84e6.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_84c4065ee0"] = { name = "Tenue 018", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_84c4065ee0/arkaia_tenue_84c4065ee0.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_14b4a8d40e"] = { name = "Tenue 019", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_14b4a8d40e/arkaia_tenue_14b4a8d40e.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_14b4a8d40e_skin_1"] = { name = "Tenue 019 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_14b4a8d40e/arkaia_tenue_14b4a8d40e.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_aff94f12f6"] = { name = "Tenue 020", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_aff94f12f6/arkaia_tenue_aff94f12f6.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_aff94f12f6_skin_1"] = { name = "Tenue 020 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_aff94f12f6/arkaia_tenue_aff94f12f6.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_12d631eedb"] = { name = "Tenue 021", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_12d631eedb/arkaia_tenue_12d631eedb.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_12d631eedb_skin_1"] = { name = "Tenue 021 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_12d631eedb/arkaia_tenue_12d631eedb.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0046a42309"] = { name = "Tenue 022", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0046a42309/arkaia_tenue_0046a42309.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_51f7ab4826"] = { name = "Tenue 023", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_51f7ab4826/arkaia_tenue_51f7ab4826.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_a9fb2cd903"] = { name = "Tenue 024", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_a9fb2cd903/arkaia_tenue_a9fb2cd903.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_05195ac4f6"] = { name = "Tenue 025", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_05195ac4f6/arkaia_tenue_05195ac4f6.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_05195ac4f6_skin_1"] = { name = "Tenue 025 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_05195ac4f6/arkaia_tenue_05195ac4f6.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_05195ac4f6_skin_2"] = { name = "Tenue 025 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_05195ac4f6/arkaia_tenue_05195ac4f6.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_05195ac4f6_skin_3"] = { name = "Tenue 025 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_05195ac4f6/arkaia_tenue_05195ac4f6.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_f6049bb929"] = { name = "Tenue 026", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_f6049bb929/arkaia_tenue_f6049bb929.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_83d08ce6ba"] = { name = "Tenue 027", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_83d08ce6ba/arkaia_tenue_83d08ce6ba.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_11dec21f48"] = { name = "Tenue 028", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_11dec21f48/arkaia_tenue_11dec21f48.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_b0670a1fa4"] = { name = "Tenue 029", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_b0670a1fa4/arkaia_tenue_b0670a1fa4.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0b6a89032e"] = { name = "Tenue 030", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0b6a89032e/arkaia_tenue_0b6a89032e.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_af8b91273a"] = { name = "Tenue 031", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_af8b91273a/arkaia_tenue_af8b91273a.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_ee50b0583e"] = { name = "Tenue 032", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_ee50b0583e/arkaia_tenue_ee50b0583e.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_896bddc06c"] = { name = "Tenue 033", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_896bddc06c/arkaia_tenue_896bddc06c.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_573ab80d1b"] = { name = "Tenue 034", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_573ab80d1b/arkaia_tenue_573ab80d1b.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_1ba73f86ee"] = { name = "Tenue 035", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_1ba73f86ee/arkaia_tenue_1ba73f86ee.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_a3e4774e3c"] = { name = "Tenue 036", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_a3e4774e3c/arkaia_tenue_a3e4774e3c.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_5157ec987d"] = { name = "Tenue 037", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_5157ec987d/arkaia_tenue_5157ec987d.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c13d79b38e"] = { name = "Tenue 038", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c13d79b38e/arkaia_tenue_c13d79b38e.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_55739fe510"] = { name = "Tenue 039", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_55739fe510/arkaia_tenue_55739fe510.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_72375f3bb5"] = { name = "Tenue 040", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_72375f3bb5/arkaia_tenue_72375f3bb5.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_9695205f1d"] = { name = "Tenue 041", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_9695205f1d/arkaia_tenue_9695205f1d.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c70f0d9e4e"] = { name = "Tenue 042", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c70f0d9e4e/arkaia_tenue_c70f0d9e4e.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c70f0d9e4e_skin_1"] = { name = "Tenue 042 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c70f0d9e4e/arkaia_tenue_c70f0d9e4e.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c70f0d9e4e_skin_2"] = { name = "Tenue 042 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c70f0d9e4e/arkaia_tenue_c70f0d9e4e.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c70f0d9e4e_skin_3"] = { name = "Tenue 042 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c70f0d9e4e/arkaia_tenue_c70f0d9e4e.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c70f0d9e4e_skin_4"] = { name = "Tenue 042 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c70f0d9e4e/arkaia_tenue_c70f0d9e4e.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_53a7758024"] = { name = "Tenue 043", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_53a7758024/arkaia_tenue_53a7758024.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_53a7758024_skin_1"] = { name = "Tenue 043 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_53a7758024/arkaia_tenue_53a7758024.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_53a7758024_skin_2"] = { name = "Tenue 043 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_53a7758024/arkaia_tenue_53a7758024.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_53a7758024_skin_3"] = { name = "Tenue 043 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_53a7758024/arkaia_tenue_53a7758024.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_53a7758024_skin_4"] = { name = "Tenue 043 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_53a7758024/arkaia_tenue_53a7758024.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_69afa38d1a"] = { name = "Tenue 044", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_69afa38d1a/arkaia_tenue_69afa38d1a.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c745329f47"] = { name = "Tenue 045", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c745329f47/arkaia_tenue_c745329f47.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_41b7875245"] = { name = "Tenue 046", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_41b7875245/arkaia_tenue_41b7875245.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c540fa071f"] = { name = "Tenue 047", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c540fa071f/arkaia_tenue_c540fa071f.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c540fa071f_skin_1"] = { name = "Tenue 047 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c540fa071f/arkaia_tenue_c540fa071f.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c540fa071f_skin_2"] = { name = "Tenue 047 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c540fa071f/arkaia_tenue_c540fa071f.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c540fa071f_skin_3"] = { name = "Tenue 047 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c540fa071f/arkaia_tenue_c540fa071f.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c540fa071f_skin_4"] = { name = "Tenue 047 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c540fa071f/arkaia_tenue_c540fa071f.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c540fa071f_skin_5"] = { name = "Tenue 047 · Variante 6", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c540fa071f/arkaia_tenue_c540fa071f.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_e5ce2c8841"] = { name = "Tenue 048", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_e5ce2c8841/arkaia_tenue_e5ce2c8841.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_1c82bfaf9f"] = { name = "Tenue 049", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_1c82bfaf9f/arkaia_tenue_1c82bfaf9f.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c3663dcf10"] = { name = "Tenue 050", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c3663dcf10/arkaia_tenue_c3663dcf10.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_16875d325c"] = { name = "Tenue 051", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_16875d325c/arkaia_tenue_16875d325c.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_5734b806a7"] = { name = "Tenue 052", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_5734b806a7/arkaia_tenue_5734b806a7.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_5734b806a7_skin_1"] = { name = "Tenue 052 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_5734b806a7/arkaia_tenue_5734b806a7.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_5734b806a7_skin_2"] = { name = "Tenue 052 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_5734b806a7/arkaia_tenue_5734b806a7.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_5734b806a7_skin_3"] = { name = "Tenue 052 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_5734b806a7/arkaia_tenue_5734b806a7.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_5734b806a7_skin_4"] = { name = "Tenue 052 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_5734b806a7/arkaia_tenue_5734b806a7.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_5734b806a7_skin_5"] = { name = "Tenue 052 · Variante 6", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_5734b806a7/arkaia_tenue_5734b806a7.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_8aeb5ff503"] = { name = "Tenue 053", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_8aeb5ff503/arkaia_tenue_8aeb5ff503.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_8aeb5ff503_skin_1"] = { name = "Tenue 053 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_8aeb5ff503/arkaia_tenue_8aeb5ff503.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_ed84230d1b"] = { name = "Tenue 054", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_ed84230d1b/arkaia_tenue_ed84230d1b.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d0302ade1d"] = { name = "Tenue 055", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d0302ade1d/arkaia_tenue_d0302ade1d.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_1392546d34"] = { name = "Tenue 056", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_1392546d34/arkaia_tenue_1392546d34.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_1392546d34_skin_1"] = { name = "Tenue 056 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_1392546d34/arkaia_tenue_1392546d34.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_2806bf4c66"] = { name = "Tenue 057", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_2806bf4c66/arkaia_tenue_2806bf4c66.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_9e4081d12e"] = { name = "Tenue 058", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_9e4081d12e/arkaia_tenue_9e4081d12e.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d40bbc228b"] = { name = "Tenue 059", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d40bbc228b/arkaia_tenue_d40bbc228b.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_7114d90bdd"] = { name = "Tenue 060", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_7114d90bdd/arkaia_tenue_7114d90bdd.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_19660af963"] = { name = "Tenue 061", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_19660af963/arkaia_tenue_19660af963.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_487204a192"] = { name = "Tenue 062", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_487204a192/arkaia_tenue_487204a192.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_504be93233"] = { name = "Tenue 063", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_504be93233/arkaia_tenue_504be93233.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_f062fb0967"] = { name = "Tenue 064", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_f062fb0967/arkaia_tenue_f062fb0967.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d0dad6bbc2"] = { name = "Tenue 065", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d0dad6bbc2/arkaia_tenue_d0dad6bbc2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_9d1dcfb387"] = { name = "Tenue 066", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_9d1dcfb387/arkaia_tenue_9d1dcfb387.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_05f709dab3"] = { name = "Tenue 067", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_05f709dab3/arkaia_tenue_05f709dab3.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c23da33cf2"] = { name = "Tenue 068", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c23da33cf2/arkaia_tenue_c23da33cf2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_e249b87665"] = { name = "Tenue 069", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_e249b87665/arkaia_tenue_e249b87665.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_660ebbaba9"] = { name = "Tenue 070", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_660ebbaba9/arkaia_tenue_660ebbaba9.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_4af94e6ce3"] = { name = "Tenue 071", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_4af94e6ce3/arkaia_tenue_4af94e6ce3.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_abc55115e5"] = { name = "Tenue 072", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_abc55115e5/arkaia_tenue_abc55115e5.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_bd63237642"] = { name = "Tenue 073", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_bd63237642/arkaia_tenue_bd63237642.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_819a863720"] = { name = "Tenue 074", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_819a863720/arkaia_tenue_819a863720.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_9149b01f50"] = { name = "Tenue 075", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_9149b01f50/arkaia_tenue_9149b01f50.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_46d398b805"] = { name = "Tenue 076", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_46d398b805/arkaia_tenue_46d398b805.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_cc0af10a03"] = { name = "Tenue 077", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_cc0af10a03/arkaia_tenue_cc0af10a03.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_a2c492c76f"] = { name = "Tenue 078", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_a2c492c76f/arkaia_tenue_a2c492c76f.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_a2c492c76f_skin_1"] = { name = "Tenue 078 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_a2c492c76f/arkaia_tenue_a2c492c76f.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_a2c492c76f_skin_2"] = { name = "Tenue 078 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_a2c492c76f/arkaia_tenue_a2c492c76f.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_84eacfbe53"] = { name = "Tenue 079", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_84eacfbe53/arkaia_tenue_84eacfbe53.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_ed7ec8051d"] = { name = "Tenue 080", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_ed7ec8051d/arkaia_tenue_ed7ec8051d.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_ed7ec8051d_skin_1"] = { name = "Tenue 080 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_ed7ec8051d/arkaia_tenue_ed7ec8051d.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_ed7ec8051d_skin_2"] = { name = "Tenue 080 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_ed7ec8051d/arkaia_tenue_ed7ec8051d.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_866963f7d6"] = { name = "Tenue 081", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_866963f7d6/arkaia_tenue_866963f7d6.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_866963f7d6_skin_1"] = { name = "Tenue 081 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_866963f7d6/arkaia_tenue_866963f7d6.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_866963f7d6_skin_2"] = { name = "Tenue 081 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_866963f7d6/arkaia_tenue_866963f7d6.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_48fd9df77c"] = { name = "Tenue 082", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_48fd9df77c/arkaia_tenue_48fd9df77c.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_48fd9df77c_skin_1"] = { name = "Tenue 082 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_48fd9df77c/arkaia_tenue_48fd9df77c.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_48fd9df77c_skin_2"] = { name = "Tenue 082 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_48fd9df77c/arkaia_tenue_48fd9df77c.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c79d479352"] = { name = "Tenue 083", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c79d479352/arkaia_tenue_c79d479352.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c79d479352_skin_1"] = { name = "Tenue 083 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c79d479352/arkaia_tenue_c79d479352.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c79d479352_skin_2"] = { name = "Tenue 083 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c79d479352/arkaia_tenue_c79d479352.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_04abb9a38b"] = { name = "Tenue 084", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_04abb9a38b/arkaia_tenue_04abb9a38b.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_04abb9a38b_skin_1"] = { name = "Tenue 084 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_04abb9a38b/arkaia_tenue_04abb9a38b.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_04abb9a38b_skin_2"] = { name = "Tenue 084 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_04abb9a38b/arkaia_tenue_04abb9a38b.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_e3784de6b2"] = { name = "Tenue 085", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_e3784de6b2/arkaia_tenue_e3784de6b2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d2602a0573"] = { name = "Tenue 086", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d2602a0573/arkaia_tenue_d2602a0573.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d2602a0573_skin_1"] = { name = "Tenue 086 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d2602a0573/arkaia_tenue_d2602a0573.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_f228484315"] = { name = "Tenue 087", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_f228484315/arkaia_tenue_f228484315.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_7112bbe272"] = { name = "Tenue 088", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_7112bbe272/arkaia_tenue_7112bbe272.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0fd70d1acd"] = { name = "Tenue 089", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0fd70d1acd/arkaia_tenue_0fd70d1acd.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_f71c8d7cc8"] = { name = "Tenue 090", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_f71c8d7cc8/arkaia_tenue_f71c8d7cc8.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_8c232ebfe5"] = { name = "Tenue 091", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_8c232ebfe5/arkaia_tenue_8c232ebfe5.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_f1648ea863"] = { name = "Tenue 092", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_f1648ea863/arkaia_tenue_f1648ea863.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_8d331673e9"] = { name = "Tenue 093", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_8d331673e9/arkaia_tenue_8d331673e9.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_eac631b741"] = { name = "Tenue 094", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_eac631b741/arkaia_tenue_eac631b741.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_eac631b741_skin_1"] = { name = "Tenue 094 · Noir et blanc", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_eac631b741/arkaia_tenue_eac631b741.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_9cb85ebcc5"] = { name = "Tenue 095", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_9cb85ebcc5/arkaia_tenue_9cb85ebcc5.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_6e24e99f71"] = { name = "Tenue 096", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_6e24e99f71/arkaia_tenue_6e24e99f71.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_6e24e99f71_skin_1"] = { name = "Tenue 096 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_6e24e99f71/arkaia_tenue_6e24e99f71.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_91445487d7"] = { name = "Tenue 097", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_91445487d7/arkaia_tenue_91445487d7.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_df1aa5847f"] = { name = "Tenue 098", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_df1aa5847f/arkaia_tenue_df1aa5847f.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_5e64d7b87b"] = { name = "Tenue 099", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_5e64d7b87b/arkaia_tenue_5e64d7b87b.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_5e64d7b87b_skin_1"] = { name = "Tenue 099 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_5e64d7b87b/arkaia_tenue_5e64d7b87b.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_3eb06b403b"] = { name = "Tenue 100", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_3eb06b403b/arkaia_tenue_3eb06b403b.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_f63efee9f8"] = { name = "Tenue 101", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_f63efee9f8/arkaia_tenue_f63efee9f8.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_97f904fac1"] = { name = "Tenue 102", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_97f904fac1/arkaia_tenue_97f904fac1.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_58a965a6ce"] = { name = "Tenue 103", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_58a965a6ce/arkaia_tenue_58a965a6ce.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_6a6350bde0"] = { name = "Tenue 104", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_6a6350bde0/arkaia_tenue_6a6350bde0.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_6a6350bde0_skin_2"] = { name = "Manteau à Capuche d'Ivoire · Noir charbon", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_6a6350bde0/arkaia_tenue_6a6350bde0.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_6a6350bde0_skin_3"] = { name = "Manteau à Capuche d'Ivoire · Gris ardoise", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_6a6350bde0/arkaia_tenue_6a6350bde0.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_6a6350bde0_skin_4"] = { name = "Manteau à Capuche d'Ivoire · Brun taupe", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_6a6350bde0/arkaia_tenue_6a6350bde0.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_6a6350bde0_skin_5"] = { name = "Manteau à Capuche d'Ivoire · Bleu nuit", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_6a6350bde0/arkaia_tenue_6a6350bde0.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_6a6350bde0_skin_1"] = { name = "Tenue 104 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_6a6350bde0/arkaia_tenue_6a6350bde0.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_efbe38dd48"] = { name = "Tenue 105", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_efbe38dd48/arkaia_tenue_efbe38dd48.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_99a3156792"] = { name = "Tenue 106", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_99a3156792/arkaia_tenue_99a3156792.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_99a3156792_skin_1"] = { name = "Tenue 106 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_99a3156792/arkaia_tenue_99a3156792.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_99a3156792_skin_2"] = { name = "Tenue 106 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_99a3156792/arkaia_tenue_99a3156792.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_99a3156792_skin_3"] = { name = "Tenue 106 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_99a3156792/arkaia_tenue_99a3156792.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_99a3156792_skin_4"] = { name = "Tenue 106 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_99a3156792/arkaia_tenue_99a3156792.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_99a3156792_skin_5"] = { name = "Tenue 106 · Variante 6", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_99a3156792/arkaia_tenue_99a3156792.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_fb79ef61d6"] = { name = "Tenue 107", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_fb79ef61d6/arkaia_tenue_fb79ef61d6.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_fb79ef61d6_skin_1"] = { name = "Tenue 107 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_fb79ef61d6/arkaia_tenue_fb79ef61d6.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_fb79ef61d6_skin_2"] = { name = "Tenue 107 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_fb79ef61d6/arkaia_tenue_fb79ef61d6.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_fb79ef61d6_skin_3"] = { name = "Tenue 107 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_fb79ef61d6/arkaia_tenue_fb79ef61d6.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_fb79ef61d6_skin_4"] = { name = "Tenue 107 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_fb79ef61d6/arkaia_tenue_fb79ef61d6.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_fb79ef61d6_skin_5"] = { name = "Tenue 107 · Variante 6", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_fb79ef61d6/arkaia_tenue_fb79ef61d6.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0f5074ff53"] = { name = "Tenue 108", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0f5074ff53/arkaia_tenue_0f5074ff53.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_5b3f2b2f0a"] = { name = "Tenue 109", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_5b3f2b2f0a/arkaia_tenue_5b3f2b2f0a.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_9e7f6ede54"] = { name = "Tenue 110", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_9e7f6ede54/arkaia_tenue_9e7f6ede54.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_f354ab4060"] = { name = "Tenue 111", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_f354ab4060/arkaia_tenue_f354ab4060.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_49a5dac6ec"] = { name = "Tenue 112", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_49a5dac6ec/arkaia_tenue_49a5dac6ec.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_642f2a6671"] = { name = "Tenue 113", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_642f2a6671/arkaia_tenue_642f2a6671.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0921260657"] = { name = "Tenue 114", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0921260657/arkaia_tenue_0921260657.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_54c75f3e68"] = { name = "Tenue 115", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_54c75f3e68/arkaia_tenue_54c75f3e68.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_9cbb005e03"] = { name = "Tenue 116", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_9cbb005e03/arkaia_tenue_9cbb005e03.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_9cbb005e03_skin_1"] = { name = "Tenue 116 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_9cbb005e03/arkaia_tenue_9cbb005e03.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_3a3348b866"] = { name = "Tenue 117", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_3a3348b866/arkaia_tenue_3a3348b866.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_3a3348b866_skin_1"] = { name = "Tenue 117 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_3a3348b866/arkaia_tenue_3a3348b866.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_3a3348b866_skin_2"] = { name = "Tenue 117 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_3a3348b866/arkaia_tenue_3a3348b866.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_50ca7667b3"] = { name = "Tenue 118", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_50ca7667b3/arkaia_tenue_50ca7667b3.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_244e1724dc"] = { name = "Tenue 119", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_244e1724dc/arkaia_tenue_244e1724dc.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_9c08a7e9dd"] = { name = "Tenue 120", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_9c08a7e9dd/arkaia_tenue_9c08a7e9dd.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_9c08a7e9dd_skin_1"] = { name = "Tenue 120 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_9c08a7e9dd/arkaia_tenue_9c08a7e9dd.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_9c08a7e9dd_skin_2"] = { name = "Tenue 120 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_9c08a7e9dd/arkaia_tenue_9c08a7e9dd.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_3a4a84710e"] = { name = "Tenue 121", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_3a4a84710e/arkaia_tenue_3a4a84710e.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_f2ce5b9e66"] = { name = "Tenue 122", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_f2ce5b9e66/arkaia_tenue_f2ce5b9e66.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_f2ce5b9e66_skin_1"] = { name = "Tenue 122 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_f2ce5b9e66/arkaia_tenue_f2ce5b9e66.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_f2ce5b9e66_skin_2"] = { name = "Tenue 122 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_f2ce5b9e66/arkaia_tenue_f2ce5b9e66.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d51aad11e0"] = { name = "Tenue 123", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d51aad11e0/arkaia_tenue_d51aad11e0.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d51aad11e0_skin_1"] = { name = "Tenue 123 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d51aad11e0/arkaia_tenue_d51aad11e0.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d71d11226f"] = { name = "Tenue 124", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d71d11226f/arkaia_tenue_d71d11226f.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d71d11226f_skin_1"] = { name = "Tenue 124 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d71d11226f/arkaia_tenue_d71d11226f.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d71d11226f_skin_2"] = { name = "Tenue 124 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d71d11226f/arkaia_tenue_d71d11226f.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d71d11226f_skin_3"] = { name = "Tenue 124 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d71d11226f/arkaia_tenue_d71d11226f.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d71d11226f_skin_4"] = { name = "Tenue 124 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d71d11226f/arkaia_tenue_d71d11226f.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_bd9c411698"] = { name = "Tenue 125", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_bd9c411698/arkaia_tenue_bd9c411698.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_8328445142"] = { name = "Tenue 126", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_8328445142/arkaia_tenue_8328445142.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_400ea909d8"] = { name = "Tenue 127", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_400ea909d8/arkaia_tenue_400ea909d8.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_37b8ffcba2"] = { name = "Tenue 129", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_37b8ffcba2/arkaia_tenue_37b8ffcba2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_bf55e08c46"] = { name = "Tenue 130", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_bf55e08c46/arkaia_tenue_bf55e08c46.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_ec60336d43"] = { name = "Tenue 131", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_ec60336d43/arkaia_tenue_ec60336d43.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_fe3d0c63e8"] = { name = "Tenue 132", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_fe3d0c63e8/arkaia_tenue_fe3d0c63e8.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_576c6c8094"] = { name = "Tenue 133", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_576c6c8094/arkaia_tenue_576c6c8094.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_5ce731bab5"] = { name = "Tenue 134", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_5ce731bab5/arkaia_tenue_5ce731bab5.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_5ce731bab5_skin_1"] = { name = "Tenue 134 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_5ce731bab5/arkaia_tenue_5ce731bab5.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_5ce731bab5_skin_2"] = { name = "Tenue 134 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_5ce731bab5/arkaia_tenue_5ce731bab5.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_5ce731bab5_skin_3"] = { name = "Tenue 134 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_5ce731bab5/arkaia_tenue_5ce731bab5.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_5ce731bab5_skin_4"] = { name = "Tenue 134 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_5ce731bab5/arkaia_tenue_5ce731bab5.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_5ce731bab5_skin_5"] = { name = "Tenue 134 · Variante 6", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_5ce731bab5/arkaia_tenue_5ce731bab5.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_f42a7e0d9a"] = { name = "Tenue 135", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_f42a7e0d9a/arkaia_tenue_f42a7e0d9a.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0fff1e0d52"] = { name = "Tenue 136", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0fff1e0d52/arkaia_tenue_0fff1e0d52.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_cc85065b5b"] = { name = "Tenue 137", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_cc85065b5b/arkaia_tenue_cc85065b5b.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0388cd36fc"] = { name = "Tenue 138", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0388cd36fc/arkaia_tenue_0388cd36fc.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_2eca0e2eb7"] = { name = "Tenue 139", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_2eca0e2eb7/arkaia_tenue_2eca0e2eb7.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_45004a393c"] = { name = "Tenue 140", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_45004a393c/arkaia_tenue_45004a393c.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d419d46207"] = { name = "Tenue 141", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d419d46207/arkaia_tenue_d419d46207.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_fec955de9f"] = { name = "Tenue 142", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_fec955de9f/arkaia_tenue_fec955de9f.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_fd72b26535"] = { name = "Tenue 143", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_fd72b26535/arkaia_tenue_fd72b26535.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_abadd0332c"] = { name = "Tenue 144", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_abadd0332c/arkaia_tenue_abadd0332c.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_e5335a074f"] = { name = "Tenue 145", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_e5335a074f/arkaia_tenue_e5335a074f.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_8084961444"] = { name = "Tenue 146", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_8084961444/arkaia_tenue_8084961444.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_8084961444_skin_1"] = { name = "Tenue 146 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_8084961444/arkaia_tenue_8084961444.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_8084961444_skin_2"] = { name = "Tenue 146 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_8084961444/arkaia_tenue_8084961444.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_b9ab7249f9"] = { name = "Tenue 147", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_b9ab7249f9/arkaia_tenue_b9ab7249f9.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d36f6100b7"] = { name = "Tenue 148", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d36f6100b7/arkaia_tenue_d36f6100b7.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_1b86ca5232"] = { name = "Tenue 149", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_1b86ca5232/arkaia_tenue_1b86ca5232.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0bae566901"] = { name = "Tenue 150", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0bae566901/arkaia_tenue_0bae566901.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0bae566901_skin_1"] = { name = "Tenue 150 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0bae566901/arkaia_tenue_0bae566901.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_b35358f540"] = { name = "Tenue 151", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_b35358f540/arkaia_tenue_b35358f540.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_b35358f540_skin_1"] = { name = "Tenue 151 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_b35358f540/arkaia_tenue_b35358f540.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_1194499104"] = { name = "Tenue 152", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_1194499104/arkaia_tenue_1194499104.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_1194499104_skin_1"] = { name = "Tenue 152 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_1194499104/arkaia_tenue_1194499104.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_1194499104_skin_2"] = { name = "Tenue 152 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_1194499104/arkaia_tenue_1194499104.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_1194499104_skin_3"] = { name = "Tenue 152 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_1194499104/arkaia_tenue_1194499104.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_e3f8969b1b"] = { name = "Tenue 153", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_e3f8969b1b/arkaia_tenue_e3f8969b1b.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_e3f8969b1b_skin_1"] = { name = "Tenue 153 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_e3f8969b1b/arkaia_tenue_e3f8969b1b.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_e3f8969b1b_skin_2"] = { name = "Tenue 153 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_e3f8969b1b/arkaia_tenue_e3f8969b1b.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_e3f8969b1b_skin_3"] = { name = "Tenue 153 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_e3f8969b1b/arkaia_tenue_e3f8969b1b.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_a84f66eef1"] = { name = "Tenue 154", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_a84f66eef1/arkaia_tenue_a84f66eef1.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_1ec9ee160c"] = { name = "Tenue 155", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_1ec9ee160c/arkaia_tenue_1ec9ee160c.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_6e39069b40"] = { name = "Tenue 156", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_6e39069b40/arkaia_tenue_6e39069b40.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_ecaf94411a"] = { name = "Tenue 157", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_ecaf94411a/arkaia_tenue_ecaf94411a.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0b7ba1904a"] = { name = "Tenue 158", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0b7ba1904a/arkaia_tenue_0b7ba1904a.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0b7ba1904a_skin_1"] = { name = "Tenue 158 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0b7ba1904a/arkaia_tenue_0b7ba1904a.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_51e71e3bad"] = { name = "Tenue 159", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_51e71e3bad/arkaia_tenue_51e71e3bad.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_51e71e3bad_skin_1"] = { name = "Tenue 159 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_51e71e3bad/arkaia_tenue_51e71e3bad.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_51e71e3bad_skin_2"] = { name = "Tenue 159 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_51e71e3bad/arkaia_tenue_51e71e3bad.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_90b03369f1"] = { name = "Tenue 160", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_90b03369f1/arkaia_tenue_90b03369f1.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_08fc28ecb1"] = { name = "Tenue 161", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_08fc28ecb1/arkaia_tenue_08fc28ecb1.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_08fc28ecb1_skin_1"] = { name = "Tenue 161 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_08fc28ecb1/arkaia_tenue_08fc28ecb1.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_08fc28ecb1_skin_2"] = { name = "Tenue 161 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_08fc28ecb1/arkaia_tenue_08fc28ecb1.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_08fc28ecb1_skin_3"] = { name = "Tenue 161 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_08fc28ecb1/arkaia_tenue_08fc28ecb1.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0791530ffa"] = { name = "Tenue 162", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0791530ffa/arkaia_tenue_0791530ffa.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0791530ffa_skin_1"] = { name = "Tenue 162 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0791530ffa/arkaia_tenue_0791530ffa.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0791530ffa_skin_2"] = { name = "Tenue 162 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0791530ffa/arkaia_tenue_0791530ffa.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0791530ffa_skin_3"] = { name = "Tenue 162 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0791530ffa/arkaia_tenue_0791530ffa.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0791530ffa_skin_4"] = { name = "Tenue 162 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0791530ffa/arkaia_tenue_0791530ffa.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_6ccec5c76a"] = { name = "Tenue 163", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_6ccec5c76a/arkaia_tenue_6ccec5c76a.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_bd91f2fd93"] = { name = "Tenue 164", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_bd91f2fd93/arkaia_tenue_bd91f2fd93.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_7b3a941dd8"] = { name = "Tenue 165", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_7b3a941dd8/arkaia_tenue_7b3a941dd8.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_ecbd5a57ce"] = { name = "Tenue 166", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_ecbd5a57ce/arkaia_tenue_ecbd5a57ce.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_75ea61648c"] = { name = "Tenue 167", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_75ea61648c/arkaia_tenue_75ea61648c.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_2008a5af6a"] = { name = "Tenue 168", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_2008a5af6a/arkaia_tenue_2008a5af6a.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
-- Coupe féminine de l’armure du festival : un objet distinct par skin.
ArkItemConfig["ark_vetement_woman_festival"] = { name = "Armure du Festival des Flammes Femme · Variante 1", description = "Une armure du festival à coupe féminine.", model = "models/slayn/arkaia/arkaia_woman_festival/arkaia_woman_festival.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["ark_vetement_woman_festival_skin_1"] = { name = "Armure du Festival des Flammes Femme · Variante 2", description = "Une armure du festival à coupe féminine.", model = "models/slayn/arkaia/arkaia_woman_festival/arkaia_woman_festival.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["ark_vetement_woman_festival_skin_2"] = { name = "Armure du Festival des Flammes Femme · Variante 3", description = "Une armure du festival à coupe féminine.", model = "models/slayn/arkaia/arkaia_woman_festival/arkaia_woman_festival.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }

ArkItemConfig["arkaia_tenue_f8c68d8510"] = { name = "Tenue 169", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_f8c68d8510/arkaia_tenue_f8c68d8510.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_f8c68d8510_skin_1"] = { name = "Tenue 169 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_f8c68d8510/arkaia_tenue_f8c68d8510.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_f8c68d8510_skin_2"] = { name = "Tenue 169 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_f8c68d8510/arkaia_tenue_f8c68d8510.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_58738f4b0d"] = { name = "Tenue 170", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_58738f4b0d/arkaia_tenue_58738f4b0d.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_a7e6e1cacd"] = { name = "Tenue 171", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_a7e6e1cacd/arkaia_tenue_a7e6e1cacd.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_1b3eeaa4da"] = { name = "Tenue 172", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_1b3eeaa4da/arkaia_tenue_1b3eeaa4da.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_a088fa222b"] = { name = "Tenue 173", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_a088fa222b/arkaia_tenue_a088fa222b.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_e6031633a8"] = { name = "Tenue 174", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_e6031633a8/arkaia_tenue_e6031633a8.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0deef59fe0"] = { name = "Tenue 175", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0deef59fe0/arkaia_tenue_0deef59fe0.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_eed3b3a23d"] = { name = "Tenue 176", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_eed3b3a23d/arkaia_tenue_eed3b3a23d.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c11ce2e2ce"] = { name = "Tenue 177", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c11ce2e2ce/arkaia_tenue_c11ce2e2ce.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_e4f16d6c61"] = { name = "Tenue 178", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_e4f16d6c61/arkaia_tenue_e4f16d6c61.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_05d92289ac"] = { name = "Tenue 179", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_05d92289ac/arkaia_tenue_05d92289ac.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_05d92289ac_skin_1"] = { name = "Tenue 179 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_05d92289ac/arkaia_tenue_05d92289ac.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_05d92289ac_skin_2"] = { name = "Tenue 179 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_05d92289ac/arkaia_tenue_05d92289ac.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_05d92289ac_skin_3"] = { name = "Tenue 179 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_05d92289ac/arkaia_tenue_05d92289ac.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_05d92289ac_skin_4"] = { name = "Tenue 179 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_05d92289ac/arkaia_tenue_05d92289ac.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_11d1f5048e"] = { name = "Tenue 180", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_11d1f5048e/arkaia_tenue_11d1f5048e.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_bd9f0c5135"] = { name = "Tenue 181", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_bd9f0c5135/arkaia_tenue_bd9f0c5135.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_bd9f0c5135_skin_1"] = { name = "Tenue 181 · Noir et blanc", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_bd9f0c5135/arkaia_tenue_bd9f0c5135.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_692fbd3e7a"] = { name = "Tenue 182", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_692fbd3e7a/arkaia_tenue_692fbd3e7a.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_8f071d314f"] = { name = "Tenue 183", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_8f071d314f/arkaia_tenue_8f071d314f.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_ba8aa2f9e0"] = { name = "Tenue 184", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_ba8aa2f9e0/arkaia_tenue_ba8aa2f9e0.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0e46321a16"] = { name = "Tenue 185", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0e46321a16/arkaia_tenue_0e46321a16.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_24b5f9a46d"] = { name = "Tenue 186", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_24b5f9a46d/arkaia_tenue_24b5f9a46d.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d45dc9e0ca"] = { name = "Tenue 187", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d45dc9e0ca/arkaia_tenue_d45dc9e0ca.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0822c7bc77"] = { name = "Tenue 188", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0822c7bc77/arkaia_tenue_0822c7bc77.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0822c7bc77_skin_1"] = { name = "Tenue 188 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0822c7bc77/arkaia_tenue_0822c7bc77.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0822c7bc77_skin_2"] = { name = "Tenue 188 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0822c7bc77/arkaia_tenue_0822c7bc77.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0822c7bc77_skin_3"] = { name = "Tenue 188 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0822c7bc77/arkaia_tenue_0822c7bc77.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0822c7bc77_skin_4"] = { name = "Tenue 188 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0822c7bc77/arkaia_tenue_0822c7bc77.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0822c7bc77_skin_5"] = { name = "Tenue 188 · Variante 6", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0822c7bc77/arkaia_tenue_0822c7bc77.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_07ed4a0fc5"] = { name = "Tenue 189", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_07ed4a0fc5/arkaia_tenue_07ed4a0fc5.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_07ed4a0fc5_skin_1"] = { name = "Tenue 189 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_07ed4a0fc5/arkaia_tenue_07ed4a0fc5.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_07ed4a0fc5_skin_2"] = { name = "Tenue 189 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_07ed4a0fc5/arkaia_tenue_07ed4a0fc5.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_07ed4a0fc5_skin_3"] = { name = "Tenue 189 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_07ed4a0fc5/arkaia_tenue_07ed4a0fc5.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_07ed4a0fc5_skin_4"] = { name = "Tenue 189 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_07ed4a0fc5/arkaia_tenue_07ed4a0fc5.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_07ed4a0fc5_skin_5"] = { name = "Tenue 189 · Variante 6", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_07ed4a0fc5/arkaia_tenue_07ed4a0fc5.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_b5e6c452f8"] = { name = "Tenue 190", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_b5e6c452f8/arkaia_tenue_b5e6c452f8.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_60fc482521"] = { name = "Tenue 191", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_60fc482521/arkaia_tenue_60fc482521.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_60fc482521_skin_1"] = { name = "Tenue 191 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_60fc482521/arkaia_tenue_60fc482521.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_cee1553afe"] = { name = "Tenue 192", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_cee1553afe/arkaia_tenue_cee1553afe.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_03712976b8"] = { name = "Tenue 193", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_03712976b8/arkaia_tenue_03712976b8.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_ce4e68575e"] = { name = "Tenue 194", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_ce4e68575e/arkaia_tenue_ce4e68575e.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_7b3a5e217c"] = { name = "Tenue 195", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_7b3a5e217c/arkaia_tenue_7b3a5e217c.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_aec7f2fc53"] = { name = "Tenue 196", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_aec7f2fc53/arkaia_tenue_aec7f2fc53.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_b3e175481a"] = { name = "Tenue 197", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_b3e175481a/arkaia_tenue_b3e175481a.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_62355775f2"] = { name = "Tenue 198", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_62355775f2/arkaia_tenue_62355775f2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_62355775f2_skin_1"] = { name = "Tenue 198 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_62355775f2/arkaia_tenue_62355775f2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_62355775f2_skin_2"] = { name = "Tenue 198 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_62355775f2/arkaia_tenue_62355775f2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_62355775f2_skin_3"] = { name = "Tenue 198 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_62355775f2/arkaia_tenue_62355775f2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_62355775f2_skin_4"] = { name = "Tenue 198 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_62355775f2/arkaia_tenue_62355775f2.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_e47aafca8c"] = { name = "Tenue 199", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_e47aafca8c/arkaia_tenue_e47aafca8c.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_6012be00d0"] = { name = "Tenue 200", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_6012be00d0/arkaia_tenue_6012be00d0.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_146a9f7cc7"] = { name = "Tenue 201", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_146a9f7cc7/arkaia_tenue_146a9f7cc7.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_80ce9a67c9"] = { name = "Tenue 202", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_80ce9a67c9/arkaia_tenue_80ce9a67c9.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_8fbb53c2b2"] = { name = "Tenue 203", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_8fbb53c2b2/arkaia_tenue_8fbb53c2b2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_9edacf2690"] = { name = "Tenue 204", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_9edacf2690/arkaia_tenue_9edacf2690.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_9edacf2690_skin_1"] = { name = "Tenue 204 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_9edacf2690/arkaia_tenue_9edacf2690.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_9edacf2690_skin_2"] = { name = "Tenue 204 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_9edacf2690/arkaia_tenue_9edacf2690.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_9edacf2690_skin_3"] = { name = "Tenue 204 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_9edacf2690/arkaia_tenue_9edacf2690.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_9edacf2690_skin_4"] = { name = "Tenue 204 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_9edacf2690/arkaia_tenue_9edacf2690.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_9edacf2690_skin_5"] = { name = "Tenue 204 · Variante 6", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_9edacf2690/arkaia_tenue_9edacf2690.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_1a8913f9d6"] = { name = "Tenue 205", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_1a8913f9d6/arkaia_tenue_1a8913f9d6.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_f222413dad"] = { name = "Tenue 206", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_f222413dad/arkaia_tenue_f222413dad.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_c58cb2409c"] = { name = "Tenue 207", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_c58cb2409c/arkaia_tenue_c58cb2409c.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_8856e28310"] = { name = "Tenue 208", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_8856e28310/arkaia_tenue_8856e28310.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_4f9fcae967"] = { name = "Tenue 209", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_4f9fcae967/arkaia_tenue_4f9fcae967.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_4d66082876"] = { name = "Tenue 210", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_4d66082876/arkaia_tenue_4d66082876.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_4d66082876_skin_1"] = { name = "Tenue 210 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_4d66082876/arkaia_tenue_4d66082876.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_4d66082876_skin_2"] = { name = "Tenue 210 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_4d66082876/arkaia_tenue_4d66082876.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_4d66082876_skin_3"] = { name = "Tenue 210 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_4d66082876/arkaia_tenue_4d66082876.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_4d66082876_skin_4"] = { name = "Tenue 210 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_4d66082876/arkaia_tenue_4d66082876.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_b772a2eec1"] = { name = "Tenue 211", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_b772a2eec1/arkaia_tenue_b772a2eec1.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_b772a2eec1_skin_1"] = { name = "Tenue 211 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_b772a2eec1/arkaia_tenue_b772a2eec1.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_b772a2eec1_skin_2"] = { name = "Tenue 211 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_b772a2eec1/arkaia_tenue_b772a2eec1.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_b772a2eec1_skin_3"] = { name = "Tenue 211 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_b772a2eec1/arkaia_tenue_b772a2eec1.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_50cc5783ed"] = { name = "Tenue 212", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_50cc5783ed/arkaia_tenue_50cc5783ed.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_a10015a0e6"] = { name = "Tenue 213", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_a10015a0e6/arkaia_tenue_a10015a0e6.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_a10015a0e6_skin_1"] = { name = "Tenue 213 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_a10015a0e6/arkaia_tenue_a10015a0e6.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_e57ef963bd"] = { name = "Tenue 214", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_e57ef963bd/arkaia_tenue_e57ef963bd.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0bf6bcf1d6"] = { name = "Tenue 215", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0bf6bcf1d6/arkaia_tenue_0bf6bcf1d6.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_f435581d93"] = { name = "Tenue 216", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_f435581d93/arkaia_tenue_f435581d93.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_e8b4d8af1b"] = { name = "Tenue 217", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_e8b4d8af1b/arkaia_tenue_e8b4d8af1b.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_5fecdeb36c"] = { name = "Tenue 218", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_5fecdeb36c/arkaia_tenue_5fecdeb36c.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d96c77fe79"] = { name = "Tenue 219", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d96c77fe79/arkaia_tenue_d96c77fe79.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_422a17a179"] = { name = "Tenue 220", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_422a17a179/arkaia_tenue_422a17a179.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_aab2596e8d"] = { name = "Tenue 221", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_aab2596e8d/arkaia_tenue_aab2596e8d.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_580488b9c8"] = { name = "Tenue 222", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_580488b9c8/arkaia_tenue_580488b9c8.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_7731e20480"] = { name = "Tenue 223", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_7731e20480/arkaia_tenue_7731e20480.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_3364cfbd9e"] = { name = "Tenue 224", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_3364cfbd9e/arkaia_tenue_3364cfbd9e.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_dad18e407a"] = { name = "Tenue 225", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_dad18e407a/arkaia_tenue_dad18e407a.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_dad18e407a_skin_1"] = { name = "Tenue 225 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_dad18e407a/arkaia_tenue_dad18e407a.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_29fcfbeb42"] = { name = "Tenue 226", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_29fcfbeb42/arkaia_tenue_29fcfbeb42.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_de4d0c7809"] = { name = "Tenue 227", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_de4d0c7809/arkaia_tenue_de4d0c7809.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_142b2ecb31"] = { name = "Tenue 228", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_142b2ecb31/arkaia_tenue_142b2ecb31.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_11c3579a4d"] = { name = "Tenue 229", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_11c3579a4d/arkaia_tenue_11c3579a4d.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d98f3cf565"] = { name = "Tenue 230", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d98f3cf565/arkaia_tenue_d98f3cf565.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d98f3cf565_skin_1"] = { name = "Tenue 230 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d98f3cf565/arkaia_tenue_d98f3cf565.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d98f3cf565_skin_2"] = { name = "Tenue 230 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d98f3cf565/arkaia_tenue_d98f3cf565.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_778f351b3d"] = { name = "Tenue 231", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_778f351b3d/arkaia_tenue_778f351b3d.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_3583837417"] = { name = "Tenue 232", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_3583837417/arkaia_tenue_3583837417.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_3583837417_skin_1"] = { name = "Tenue 232 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_3583837417/arkaia_tenue_3583837417.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_3583837417_skin_2"] = { name = "Tenue 232 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_3583837417/arkaia_tenue_3583837417.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_3583837417_skin_3"] = { name = "Tenue 232 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_3583837417/arkaia_tenue_3583837417.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_3583837417_skin_4"] = { name = "Tenue 232 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_3583837417/arkaia_tenue_3583837417.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_3583837417_skin_5"] = { name = "Tenue 232 · Variante 6", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_3583837417/arkaia_tenue_3583837417.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_6b56d037ff"] = { name = "Tenue 233", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_6b56d037ff/arkaia_tenue_6b56d037ff.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0b2ca0b0f8"] = { name = "Tenue 234", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0b2ca0b0f8/arkaia_tenue_0b2ca0b0f8.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_95fec84a08"] = { name = "Tenue 235", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_95fec84a08/arkaia_tenue_95fec84a08.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_a1bd8dee49"] = { name = "Tenue 236", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_a1bd8dee49/arkaia_tenue_a1bd8dee49.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_a1bd8dee49_skin_1"] = { name = "Tenue 236 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_a1bd8dee49/arkaia_tenue_a1bd8dee49.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_a1bd8dee49_skin_2"] = { name = "Tenue 236 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_a1bd8dee49/arkaia_tenue_a1bd8dee49.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_a1bd8dee49_skin_3"] = { name = "Tenue 236 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_a1bd8dee49/arkaia_tenue_a1bd8dee49.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_a1bd8dee49_skin_4"] = { name = "Tenue 236 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_a1bd8dee49/arkaia_tenue_a1bd8dee49.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_a1bd8dee49_skin_5"] = { name = "Tenue 236 · Variante 6", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_a1bd8dee49/arkaia_tenue_a1bd8dee49.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_4262e9b64f"] = { name = "Tenue 237", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_4262e9b64f/arkaia_tenue_4262e9b64f.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_3da4f5656e"] = { name = "Tenue 238", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_3da4f5656e/arkaia_tenue_3da4f5656e.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_ba66e2b061"] = { name = "Tenue 239", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_ba66e2b061/arkaia_tenue_ba66e2b061.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_42996e6c7b"] = { name = "Tenue 240", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_42996e6c7b/arkaia_tenue_42996e6c7b.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_6bdeef28ae"] = { name = "Tenue 241", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_6bdeef28ae/arkaia_tenue_6bdeef28ae.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_6bdeef28ae_skin_1"] = { name = "Tenue 241 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_6bdeef28ae/arkaia_tenue_6bdeef28ae.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_6bdeef28ae_skin_2"] = { name = "Tenue 241 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_6bdeef28ae/arkaia_tenue_6bdeef28ae.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_6bdeef28ae_skin_3"] = { name = "Tenue 241 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_6bdeef28ae/arkaia_tenue_6bdeef28ae.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_17a0513667"] = { name = "Tenue 242", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_17a0513667/arkaia_tenue_17a0513667.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_094e049693"] = { name = "Tenue 243", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_094e049693/arkaia_tenue_094e049693.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_055a38693e"] = { name = "Tenue 244", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_055a38693e/arkaia_tenue_055a38693e.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_055a38693e_skin_1"] = { name = "Tenue 244 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_055a38693e/arkaia_tenue_055a38693e.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_055a38693e_skin_2"] = { name = "Tenue 244 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_055a38693e/arkaia_tenue_055a38693e.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_055a38693e_skin_3"] = { name = "Tenue 244 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_055a38693e/arkaia_tenue_055a38693e.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_055a38693e_skin_4"] = { name = "Tenue 244 · Variante 5", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_055a38693e/arkaia_tenue_055a38693e.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_319d5510e5"] = { name = "Tenue 245", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_319d5510e5/arkaia_tenue_319d5510e5.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d01db7791b"] = { name = "Tenue 246", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d01db7791b/arkaia_tenue_d01db7791b.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d01db7791b_skin_1"] = { name = "Tenue 246 · Variante 2", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d01db7791b/arkaia_tenue_d01db7791b.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d01db7791b_skin_2"] = { name = "Tenue 246 · Variante 3", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d01db7791b/arkaia_tenue_d01db7791b.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_d01db7791b_skin_3"] = { name = "Tenue 246 · Variante 4", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_d01db7791b/arkaia_tenue_d01db7791b.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_48ff7d3ad2"] = { name = "Tenue 247", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_48ff7d3ad2/arkaia_tenue_48ff7d3ad2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_119c8243dd"] = { name = "Tenue 248", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_119c8243dd/arkaia_tenue_119c8243dd.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_9f79a6abca"] = { name = "Tenue 249", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_9f79a6abca/arkaia_tenue_9f79a6abca.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
ArkItemConfig["arkaia_tenue_0ada7477b0"] = { name = "Tenue 250", description = "Nouvelle collection Arkaia.", model = "models/slayn/arkaia/arkaia_tenue_0ada7477b0/arkaia_tenue_0ada7477b0.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 0, stackable = false, consommable = false, boutique = false, webCollection = true }
function ARK_IsKatanaCosmetic(id)
    return isstring(id) and (string.find(id, "katana_skin", 1, true) ~= nil or (ArkItemConfig[id] and ArkItemConfig[id].webKatanaSkin == true))
end
ArkItemConfig["arkaia_lame_5e63a3cef3"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_3331e8a68d"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_b9ca6fd6fa"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_1ad52bab6c"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_142c8c3895"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_d2dcf87c3c"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_c3090c40c2"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_b0b15e0b92"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_6727b8748c"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_a122982631"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_a9e2d667b2"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_2b5f3104cf"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_25c9c23cee"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_c89842e771"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_53fa8089ca"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_c2d95cd4b9"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_8ba592f448"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_69d091d12d"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_5ab8922dcc"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_b0601bc5cb"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_b0601bc5cb_skin_1"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_b0601bc5cb_skin_2"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_b0601bc5cb_skin_3"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_b0601bc5cb_skin_4"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_0e613c600d"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_a6ac72bb84"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_fc382b4b48"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_b7034fe1ce"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_612c873e5e"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_1ad9902b0f"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_4cb8eba919"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_053084aec8"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_733d774580"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_2a350efb09"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_55c479819c"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_c4c88fd05e"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_b2830d3b2f"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_a97312444d"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_5998dfb7b9"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_70ebb5fcd5"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_24f7baebe6"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_c55ba7a180"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_b4a63c78d7"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_d2dbb2d904"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_f025d8b11c"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_eb24a86e54"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_c4825c8f1c"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_2b1c45927f"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_ed41644519"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_2ccc49deb2"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_d44b943909"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_7de985a42e"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_c9d41f3fd0"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_059644c31c"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_14d5a6978a"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_2d0b931df6"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_cc9dc3931a"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_526f930b04"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_1f1fbbcb4d"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_18573675ab"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_fea7a53e45"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_be7077e340"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_af6fea898c"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_f110ea09b5"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_8e925a66a0"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_3d98cbb909"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_83af8539c4"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_b78d05f68a"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_c949c7d870"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_23fa7c6e79"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_1186bb2415"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_1b51d97992"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_1a217684d8"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_422292b8c5"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_91cc3005fc"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_0f0721ff78"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_1659914ef5"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_9c82b09681"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_ed9bf84539"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_35b904a4c0"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_a6d853c99f"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_818e610b58"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_b4eed96f0d"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_e6fdab19e3"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_b8f8eb4e97"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_7d074dad30"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_24a2fc79b7"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_f672a935d0"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_da8d194a8e"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_ae7bd8cfbe"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_a3d7f5891e"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_5253f59325"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_f4454f2ec8"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_57884a1a47"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_b42785b4d2"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_c25cbd0d5e"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_57500161ba"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_11281ad6e8"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_715b215616"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_29a1c93edb"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_d8b8a784a4"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_785cbc8a12"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_314fb71319"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_da047c9eb1"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_da047c9eb1_skin_1"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_da047c9eb1_skin_2"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_da047c9eb1_skin_3"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_2b1095e579"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_c6ced4cf2d"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_c6ced4cf2d_skin_1"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_c6ced4cf2d_skin_2"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_c6ced4cf2d_skin_3"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_d14fb89e77"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_f5b12d9e09"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_fbae15fd2b"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_ab7ebfc4f0"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_4c21682da9"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_d75e4052f4"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_a270cf3073"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_790e2ae357"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_30d972b738"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_a38e80b8d7"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_33dff06949"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_06577e20fe"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_dd3e312362"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_6c06784a5c"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_e9a0f476b0"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_64396dbf9c"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_dc6fe14b60"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_301ba16a1d"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_f9b651a689"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_c4b1c61898"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_6e4ce7c492"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_b3de581f17"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_54af4a78bf"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_16da9601a9"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_929994c7b5"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_1366f68490"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_94cb89b177"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_2b2dac57c2"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_355f1ad2b5"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_6735ab556e"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_238005347e"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_8162f64d96"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_2b683a3a78"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_54a59e0988"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_f5750a78ec"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_200e87f24d"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_925e2d1d0d"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_f61ed1a6a1"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_ca660db6dd"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_82d4196d0c"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_e3cd18403f"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_90c4a360f0"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_ed06b88a4d"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_25f98502fc"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_c0d19446b5"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_fd63144042"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_4226afac4f"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_8c170dadd0"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_ed0c4609d7"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_758ad01fcd"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_82d758ddd5"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_3cfb3d8869"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_a770d8cfd7"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_49e9b1f385"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_ae840b9ad8"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_1d3d5bcf44"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_f01299f911"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_75883f7e91"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_e962ac5df2"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_5e8d829e86"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_a205b9fe5a"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_1519454d60"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_0a3d9d566c"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_35aab57fbb"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_ce14bc870c"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_9f6cd7484f"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_82e803ebe2"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_be1ab6ec8c"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_bb65793676"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_def61ad36d"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_029c9d1031"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_59be349554"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_7e0edf9687"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_a697189071"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_c630c373cc"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_a05fb954bf"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_8fd28be334"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_39af0e2263"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_7df6fc0239"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_47138a1c30"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_670b5ff61c"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_cb54add61e"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_98348472e9"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_07d3aaa4d2"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_7d99e2d67b"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_52919d2820"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_1ce019163b"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_99299f75e5"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_679936f461"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_8639313ad5"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_0ddfa66d06"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_ab6adc4603"].webKatanaSkin = true
ArkItemConfig["arkaia_lame_1b6bf60ff6"].webKatanaSkin = true
-- END ARKAIA WEB COLLECTION


-- Tenues présentes dans les packs de contenu, disponibles pour attribution.
-- Les variantes sont explicites pour rester utilisables sans réglage de boutique.
ArkItemConfig["ark_vetement_122cfe7b8c36"] = { name = "Tenue complémentaire 001", description = "Un vêtement.", model = "models/arkaia/slayn/1/naruto_bodies/man_shirt_07.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_0e8089a172a7"] = { name = "Tenue complémentaire 002", description = "Un vêtement.", model = "models/arkaia/slayn/418/kisamesharkmode/kisamesharkmode.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_85185bab3700"] = { name = "Tenue complémentaire 003", description = "Un vêtement.", model = "models/fire_pm/arkaia/fire/tenue/homme.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_cfa3ea34c3fd"] = { name = "Tenue complémentaire 004", description = "Un vêtement.", model = "models/fire_pm/arkaia/fire/tenue/homme/fire_hiruzen/fire_hiruzen.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a7c7f11dff21"] = { name = "Tenue complémentaire 005", description = "Un vêtement.", model = "models/fire_pm/arkaia/fire/tenue/homme/fire_kakuzu.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_bb0ac52e91be"] = { name = "Tenue complémentaire 006", description = "Un vêtement.", model = "models/fire_pm/arkaia/fire/tenue/perso/itononome/fire_itononome.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_e3b160590c6d"] = { name = "Tenue complémentaire 007", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_1/arkaia_1.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1013e4dfcade"] = { name = "Tenue complémentaire 008", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_1_2/arkaia_1_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_c8a60f2030f4"] = { name = "Tenue complémentaire 009", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_accessory_hood_1/arkaia_accessory_hood_1.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_f430ce84ee92"] = { name = "Tenue complémentaire 010", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_anbublackops_02_2/arkaia_anbublackops_02_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_f430ce84ee92_skin_1"] = { name = "Tenue complémentaire 010 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_anbublackops_02_2/arkaia_anbublackops_02_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_f430ce84ee92_skin_2"] = { name = "Tenue complémentaire 010 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_anbublackops_02_2/arkaia_anbublackops_02_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_f430ce84ee92_skin_3"] = { name = "Tenue complémentaire 010 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_anbublackops_02_2/arkaia_anbublackops_02_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_574e4c5f4c53"] = { name = "Tenue complémentaire 011", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_archeologue_3/arkaia_archeologue_3.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_574e4c5f4c53_skin_1"] = { name = "Tenue complémentaire 011 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_archeologue_3/arkaia_archeologue_3.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_574e4c5f4c53_skin_2"] = { name = "Tenue complémentaire 011 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_archeologue_3/arkaia_archeologue_3.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_574e4c5f4c53_skin_3"] = { name = "Tenue complémentaire 011 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_archeologue_3/arkaia_archeologue_3.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_574e4c5f4c53_skin_4"] = { name = "Tenue complémentaire 011 · Variante 5", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_archeologue_3/arkaia_archeologue_3.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_574e4c5f4c53_skin_5"] = { name = "Tenue complémentaire 011 · Variante 6", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_archeologue_3/arkaia_archeologue_3.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7b959efdbfdd"] = { name = "Tenue complémentaire 012", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_archeologue_4/arkaia_archeologue_4.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7b959efdbfdd_skin_1"] = { name = "Tenue complémentaire 012 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_archeologue_4/arkaia_archeologue_4.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7b959efdbfdd_skin_2"] = { name = "Tenue complémentaire 012 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_archeologue_4/arkaia_archeologue_4.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7b959efdbfdd_skin_3"] = { name = "Tenue complémentaire 012 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_archeologue_4/arkaia_archeologue_4.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7b959efdbfdd_skin_4"] = { name = "Tenue complémentaire 012 · Variante 5", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_archeologue_4/arkaia_archeologue_4.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7b959efdbfdd_skin_5"] = { name = "Tenue complémentaire 012 · Variante 6", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_archeologue_4/arkaia_archeologue_4.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_564c9c8ba24f"] = { name = "Tenue complémentaire 013", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_armor_01_2/arkaia_armor_01_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_564c9c8ba24f_skin_1"] = { name = "Tenue complémentaire 013 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_armor_01_2/arkaia_armor_01_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_564c9c8ba24f_skin_2"] = { name = "Tenue complémentaire 013 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_armor_01_2/arkaia_armor_01_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_564c9c8ba24f_skin_3"] = { name = "Tenue complémentaire 013 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_armor_01_2/arkaia_armor_01_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_564c9c8ba24f_skin_4"] = { name = "Tenue complémentaire 013 · Variante 5", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_armor_01_2/arkaia_armor_01_2.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_564c9c8ba24f_skin_5"] = { name = "Tenue complémentaire 013 · Variante 6", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_armor_01_2/arkaia_armor_01_2.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_564c9c8ba24f_skin_6"] = { name = "Tenue complémentaire 013 · Variante 7", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_armor_01_2/arkaia_armor_01_2.mdl", skin = 6, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6cd32d821e0e"] = { name = "Tenue complémentaire 014", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_azuur_outfit_2/arkaia_azuur_outfit_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ba30700b4084"] = { name = "Tenue complémentaire 015", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_caisse1_2/arkaia_caisse1_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ba30700b4084_skin_1"] = { name = "Tenue complémentaire 015 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_caisse1_2/arkaia_caisse1_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_317d9813ef39"] = { name = "Tenue complémentaire 016", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_caisse2_2/arkaia_caisse2_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_317d9813ef39_skin_1"] = { name = "Tenue complémentaire 016 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_caisse2_2/arkaia_caisse2_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_d7c8cc15205d"] = { name = "Tenue complémentaire 017", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_caisse3_2/arkaia_caisse3_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_5713fd229d1d"] = { name = "Tenue complémentaire 018", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_caisse4_2/arkaia_caisse4_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7aff422cfec5"] = { name = "Tenue complémentaire 019", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_caisse6_2/arkaia_caisse6_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7aff422cfec5_skin_1"] = { name = "Tenue complémentaire 019 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_caisse6_2/arkaia_caisse6_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_453b38f47dfb"] = { name = "Tenue complémentaire 020", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_cursesmodes_1_2/arkaia_cursesmodes_1_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_78f08e8b80c8"] = { name = "Tenue complémentaire 021", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_division_horo_2/arkaia_division_horo_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_e558ade2b1cd"] = { name = "Tenue complémentaire 022", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_dojo_suna_2/arkaia_dojo_suna_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_408781e0dffa"] = { name = "Tenue complémentaire 023", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_enma/arkaia_enma.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_2efb3dffe783"] = { name = "Tenue complémentaire 024", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_halloween_outfit_2/arkaia_halloween_outfit_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_76632576e784"] = { name = "Tenue complémentaire 025", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_jinchuuriki_2/arkaia_jinchuuriki_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1c3c49baa58d"] = { name = "Tenue complémentaire 026", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_jishaku_2/arkaia_jishaku_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_2fc905bc1480"] = { name = "Tenue complémentaire 027", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_kisamesharkmode/arkaia_hoshigaki_kisamesharkmode.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_f7fdfb818293"] = { name = "Tenue complémentaire 028", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_20thanniv_01_2/arkaia_man_20thanniv_01_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_f7fdfb818293_skin_1"] = { name = "Tenue complémentaire 028 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_20thanniv_01_2/arkaia_man_20thanniv_01_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_f7fdfb818293_skin_2"] = { name = "Tenue complémentaire 028 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_20thanniv_01_2/arkaia_man_20thanniv_01_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_f7fdfb818293_skin_3"] = { name = "Tenue complémentaire 028 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_20thanniv_01_2/arkaia_man_20thanniv_01_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_63116d49ab2d"] = { name = "Tenue complémentaire 029", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_20thanniv_02_2/arkaia_man_20thanniv_02_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_63116d49ab2d_skin_1"] = { name = "Tenue complémentaire 029 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_20thanniv_02_2/arkaia_man_20thanniv_02_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_4a47b5454e6b"] = { name = "Tenue complémentaire 030", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_5/arkaia_man_5.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a02b931030f9"] = { name = "Tenue complémentaire 031", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_anniversary2_a_2/arkaia_man_anniversary2_a_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a02b931030f9_skin_1"] = { name = "Tenue complémentaire 031 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_anniversary2_a_2/arkaia_man_anniversary2_a_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_8a1523774e17"] = { name = "Tenue complémentaire 032", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_apron_07_2/arkaia_man_apron_07_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_8a1523774e17_skin_1"] = { name = "Tenue complémentaire 032 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_apron_07_2/arkaia_man_apron_07_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_8a1523774e17_skin_2"] = { name = "Tenue complémentaire 032 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_apron_07_2/arkaia_man_apron_07_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_8a1523774e17_skin_3"] = { name = "Tenue complémentaire 032 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_apron_07_2/arkaia_man_apron_07_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_b98437a5ea84"] = { name = "Tenue complémentaire 033", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_02_2/arkaia_man_armor_02_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_b98437a5ea84_skin_1"] = { name = "Tenue complémentaire 033 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_02_2/arkaia_man_armor_02_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_b98437a5ea84_skin_2"] = { name = "Tenue complémentaire 033 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_02_2/arkaia_man_armor_02_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7a4f21d65fb2"] = { name = "Tenue complémentaire 034", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_03_2/arkaia_man_armor_03_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7a4f21d65fb2_skin_1"] = { name = "Tenue complémentaire 034 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_03_2/arkaia_man_armor_03_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7a4f21d65fb2_skin_2"] = { name = "Tenue complémentaire 034 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_03_2/arkaia_man_armor_03_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7a4f21d65fb2_skin_3"] = { name = "Tenue complémentaire 034 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_03_2/arkaia_man_armor_03_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_50e1de824bea"] = { name = "Tenue complémentaire 035", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_04_2/arkaia_man_armor_04_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_50e1de824bea_skin_1"] = { name = "Tenue complémentaire 035 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_04_2/arkaia_man_armor_04_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_50e1de824bea_skin_2"] = { name = "Tenue complémentaire 035 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_04_2/arkaia_man_armor_04_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_03b6275969d7"] = { name = "Tenue complémentaire 036", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_09_2/arkaia_man_armor_09_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_31b0f9da0943"] = { name = "Tenue complémentaire 037", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_1_2/arkaia_man_armor_1_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_31b0f9da0943_skin_1"] = { name = "Tenue complémentaire 037 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_1_2/arkaia_man_armor_1_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_31b0f9da0943_skin_2"] = { name = "Tenue complémentaire 037 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_1_2/arkaia_man_armor_1_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_8be6c08f3fc7"] = { name = "Tenue complémentaire 038", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_2_2/arkaia_man_armor_2_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1880bd460808"] = { name = "Tenue complémentaire 039", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_2_b_2/arkaia_man_armor_2_b_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_e3a4688dbf35"] = { name = "Tenue complémentaire 040", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_2_kiri_2/arkaia_man_armor_2_kiri_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6afb36840877"] = { name = "Tenue complémentaire 041", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_3_kiri_2/arkaia_man_armor_3_kiri_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_50ef9dde5619"] = { name = "Tenue complémentaire 042", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_4_2/arkaia_man_armor_4_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_50ef9dde5619_skin_1"] = { name = "Tenue complémentaire 042 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_4_2/arkaia_man_armor_4_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_50ef9dde5619_skin_2"] = { name = "Tenue complémentaire 042 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_4_2/arkaia_man_armor_4_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_50ef9dde5619_skin_3"] = { name = "Tenue complémentaire 042 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_4_2/arkaia_man_armor_4_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_50ef9dde5619_skin_4"] = { name = "Tenue complémentaire 042 · Variante 5", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_4_2/arkaia_man_armor_4_2.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_50ef9dde5619_skin_5"] = { name = "Tenue complémentaire 042 · Variante 6", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_4_2/arkaia_man_armor_4_2.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_50ef9dde5619_skin_6"] = { name = "Tenue complémentaire 042 · Variante 7", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_4_2/arkaia_man_armor_4_2.mdl", skin = 6, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_588fa2dd8134"] = { name = "Tenue complémentaire 043", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_hyuga_2/arkaia_man_armor_hyuga_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_588fa2dd8134_skin_1"] = { name = "Tenue complémentaire 043 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_hyuga_2/arkaia_man_armor_hyuga_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_588fa2dd8134_skin_2"] = { name = "Tenue complémentaire 043 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_hyuga_2/arkaia_man_armor_hyuga_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_da1fb0546adf"] = { name = "Tenue complémentaire 044", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_kiri_2/arkaia_man_armor_kiri_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_8289219a8812"] = { name = "Tenue complémentaire 045", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_armor_legendaire_brisee_2/arkaia_man_armor_legendaire_brisee_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_11a5168236c2"] = { name = "Tenue complémentaire 046", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_beach_01_2/arkaia_man_beach_01_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_2fc45e3bd087"] = { name = "Tenue complémentaire 047", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_boutique1_2/arkaia_man_boutique1_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_187f01634f34"] = { name = "Tenue complémentaire 048", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_boutique4_2/arkaia_man_boutique4_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_138d0dae2e56"] = { name = "Tenue complémentaire 049", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_boutique5_2/arkaia_man_boutique5_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7bd44093b1a0"] = { name = "Tenue complémentaire 050", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_boutique6_2/arkaia_man_boutique6_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_8c809238999c"] = { name = "Tenue complémentaire 051", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_brume_verte_2/arkaia_man_brume_verte_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_c512241c2fbc"] = { name = "Tenue complémentaire 052", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_businessman_2/arkaia_man_businessman_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_11ccbef9b2aa"] = { name = "Tenue complémentaire 053", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_camelia_jonin_2/arkaia_man_camelia_jonin_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1ee751762487"] = { name = "Tenue complémentaire 054", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_captain_sr_2/arkaia_man_captain_sr_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1ee751762487_skin_1"] = { name = "Tenue complémentaire 054 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_captain_sr_2/arkaia_man_captain_sr_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1ee751762487_skin_2"] = { name = "Tenue complémentaire 054 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_captain_sr_2/arkaia_man_captain_sr_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1ee751762487_skin_3"] = { name = "Tenue complémentaire 054 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_captain_sr_2/arkaia_man_captain_sr_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1ee751762487_skin_4"] = { name = "Tenue complémentaire 054 · Variante 5", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_captain_sr_2/arkaia_man_captain_sr_2.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1ee751762487_skin_5"] = { name = "Tenue complémentaire 054 · Variante 6", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_captain_sr_2/arkaia_man_captain_sr_2.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_15fcacdf802d"] = { name = "Tenue complémentaire 055", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_cloak_01_a_2/arkaia_man_cloak_01_a_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_e377f779a193"] = { name = "Tenue complémentaire 056", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_cloak_01_f_2/arkaia_man_cloak_01_f_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_e377f779a193_skin_1"] = { name = "Tenue complémentaire 056 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_cloak_01_f_2/arkaia_man_cloak_01_f_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_e377f779a193_skin_2"] = { name = "Tenue complémentaire 056 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_cloak_01_f_2/arkaia_man_cloak_01_f_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_0a1889ff1ff0"] = { name = "Tenue complémentaire 057", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_03_2/arkaia_man_coat_03_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_0a1889ff1ff0_skin_1"] = { name = "Tenue complémentaire 057 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_03_2/arkaia_man_coat_03_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_d8e9b10cc0cb"] = { name = "Tenue complémentaire 058", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_04_2/arkaia_man_coat_04_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_d8e9b10cc0cb_skin_1"] = { name = "Tenue complémentaire 058 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_04_2/arkaia_man_coat_04_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_d8e9b10cc0cb_skin_2"] = { name = "Tenue complémentaire 058 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_04_2/arkaia_man_coat_04_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_941071b43601"] = { name = "Tenue complémentaire 059", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_04_oto_2/arkaia_man_coat_04_oto_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_cb2bc6acf10d"] = { name = "Tenue complémentaire 060", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_04_suna_2/arkaia_man_coat_04_suna_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_cd06f5bf7145"] = { name = "Tenue complémentaire 061", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_07_2/arkaia_man_coat_07_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_cd06f5bf7145_skin_1"] = { name = "Tenue complémentaire 061 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_07_2/arkaia_man_coat_07_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_cd06f5bf7145_skin_2"] = { name = "Tenue complémentaire 061 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_07_2/arkaia_man_coat_07_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_cd06f5bf7145_skin_3"] = { name = "Tenue complémentaire 061 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_07_2/arkaia_man_coat_07_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_cd06f5bf7145_skin_4"] = { name = "Tenue complémentaire 061 · Variante 5", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_07_2/arkaia_man_coat_07_2.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6cef0e803ccd"] = { name = "Tenue complémentaire 062", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_09_2/arkaia_man_coat_09_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6cef0e803ccd_skin_1"] = { name = "Tenue complémentaire 062 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_09_2/arkaia_man_coat_09_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6cef0e803ccd_skin_2"] = { name = "Tenue complémentaire 062 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_09_2/arkaia_man_coat_09_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6cef0e803ccd_skin_3"] = { name = "Tenue complémentaire 062 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_09_2/arkaia_man_coat_09_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6cef0e803ccd_skin_4"] = { name = "Tenue complémentaire 062 · Variante 5", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_09_2/arkaia_man_coat_09_2.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6cef0e803ccd_skin_5"] = { name = "Tenue complémentaire 062 · Variante 6", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_09_2/arkaia_man_coat_09_2.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6cef0e803ccd_skin_6"] = { name = "Tenue complémentaire 062 · Variante 7", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_09_2/arkaia_man_coat_09_2.mdl", skin = 6, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6cef0e803ccd_skin_7"] = { name = "Tenue complémentaire 062 · Variante 8", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_09_2/arkaia_man_coat_09_2.mdl", skin = 7, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6cef0e803ccd_skin_8"] = { name = "Tenue complémentaire 062 · Variante 9", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_09_2/arkaia_man_coat_09_2.mdl", skin = 8, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6cef0e803ccd_skin_9"] = { name = "Tenue complémentaire 062 · Variante 10", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_09_2/arkaia_man_coat_09_2.mdl", skin = 9, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6cef0e803ccd_skin_10"] = { name = "Tenue complémentaire 062 · Variante 11", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_09_2/arkaia_man_coat_09_2.mdl", skin = 10, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6cef0e803ccd_skin_11"] = { name = "Tenue complémentaire 062 · Variante 12", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_09_2/arkaia_man_coat_09_2.mdl", skin = 11, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_65a17276e975"] = { name = "Tenue complémentaire 063", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_11_2/arkaia_man_coat_11_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_cfc0b5bea068"] = { name = "Tenue complémentaire 064", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_14_2/arkaia_man_coat_14_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_cfc0b5bea068_skin_1"] = { name = "Tenue complémentaire 064 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_14_2/arkaia_man_coat_14_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_612bb2fd0b65"] = { name = "Tenue complémentaire 065", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_15_2/arkaia_man_coat_15_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1ef0a7155bf3"] = { name = "Tenue complémentaire 066", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_2_2/arkaia_man_coat_2_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_2d37799d728e"] = { name = "Tenue complémentaire 067", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_hooded_2/arkaia_man_coat_hooded_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_2d37799d728e_skin_1"] = { name = "Tenue complémentaire 067 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_hooded_2/arkaia_man_coat_hooded_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_2d37799d728e_skin_2"] = { name = "Tenue complémentaire 067 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_coat_hooded_2/arkaia_man_coat_hooded_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_be0bb1cf41f5"] = { name = "Tenue complémentaire 068", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_common_1_2/arkaia_man_common_1_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_be0bb1cf41f5_skin_1"] = { name = "Tenue complémentaire 068 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_common_1_2/arkaia_man_common_1_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_be0bb1cf41f5_skin_2"] = { name = "Tenue complémentaire 068 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_common_1_2/arkaia_man_common_1_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_967e2b76ba9e"] = { name = "Tenue complémentaire 069", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_common_2_2/arkaia_man_common_2_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_afba34661fc1"] = { name = "Tenue complémentaire 070", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_common_3_2/arkaia_man_common_3_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_8c80094ad821"] = { name = "Tenue complémentaire 071", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_common_4_2/arkaia_man_common_4_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_8c80094ad821_skin_1"] = { name = "Tenue complémentaire 071 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_common_4_2/arkaia_man_common_4_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_c1114dd86e81"] = { name = "Tenue complémentaire 072", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_culte_brume_member_2/arkaia_man_culte_brume_member_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_d6d837a3084e"] = { name = "Tenue complémentaire 073", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_culte_feu_2/arkaia_man_culte_feu_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_071619f1041a"] = { name = "Tenue complémentaire 074", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_culte_feu_3/arkaia_man_culte_feu_3.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_b194f7b2b855"] = { name = "Tenue complémentaire 075", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_decontracte_rouge_2/arkaia_man_decontracte_rouge_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_554a40df43d1"] = { name = "Tenue complémentaire 076", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_examiner_2/arkaia_man_examiner_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_554a40df43d1_skin_1"] = { name = "Tenue complémentaire 076 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_examiner_2/arkaia_man_examiner_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_554a40df43d1_skin_2"] = { name = "Tenue complémentaire 076 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_examiner_2/arkaia_man_examiner_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_554a40df43d1_skin_3"] = { name = "Tenue complémentaire 076 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_examiner_2/arkaia_man_examiner_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_e3bc5ee6f69c"] = { name = "Tenue complémentaire 077", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_examiner_chief_2/arkaia_man_examiner_chief_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_e3bc5ee6f69c_skin_1"] = { name = "Tenue complémentaire 077 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_examiner_chief_2/arkaia_man_examiner_chief_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1c60d05a447b"] = { name = "Tenue complémentaire 078", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_finalcoat_01_2/arkaia_man_finalcoat_01_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1c60d05a447b_skin_1"] = { name = "Tenue complémentaire 078 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_finalcoat_01_2/arkaia_man_finalcoat_01_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_182bb2294883"] = { name = "Tenue complémentaire 079", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_fs_gerant_2/arkaia_man_fs_gerant_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_182bb2294883_skin_1"] = { name = "Tenue complémentaire 079 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_fs_gerant_2/arkaia_man_fs_gerant_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_182bb2294883_skin_2"] = { name = "Tenue complémentaire 079 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_fs_gerant_2/arkaia_man_fs_gerant_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_8a5ab9ddcde1"] = { name = "Tenue complémentaire 080", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_guardianarmor_01_2/arkaia_man_guardianarmor_01_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_8a5ab9ddcde1_skin_1"] = { name = "Tenue complémentaire 080 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_guardianarmor_01_2/arkaia_man_guardianarmor_01_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_dfb7bbcb3eb4"] = { name = "Tenue complémentaire 081", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_guerrier_ronin_2/arkaia_man_guerrier_ronin_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_dfb7bbcb3eb4_skin_1"] = { name = "Tenue complémentaire 081 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_guerrier_ronin_2/arkaia_man_guerrier_ronin_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_dfb7bbcb3eb4_skin_2"] = { name = "Tenue complémentaire 081 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_guerrier_ronin_2/arkaia_man_guerrier_ronin_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1f5eb46fd0a7"] = { name = "Tenue complémentaire 082", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_jacket_10_2/arkaia_man_jacket_10_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a1c7b0d11f92"] = { name = "Tenue complémentaire 083", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_jacket_4_2/arkaia_man_jacket_4_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a1c7b0d11f92_skin_1"] = { name = "Tenue complémentaire 083 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_jacket_4_2/arkaia_man_jacket_4_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a1c7b0d11f92_skin_2"] = { name = "Tenue complémentaire 083 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_jacket_4_2/arkaia_man_jacket_4_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a1c7b0d11f92_skin_3"] = { name = "Tenue complémentaire 083 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_jacket_4_2/arkaia_man_jacket_4_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_07dcafe2fd8c"] = { name = "Tenue complémentaire 084", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_jonin_armor_2/arkaia_man_jonin_armor_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_07dcafe2fd8c_skin_1"] = { name = "Tenue complémentaire 084 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_jonin_armor_2/arkaia_man_jonin_armor_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_07dcafe2fd8c_skin_2"] = { name = "Tenue complémentaire 084 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_jonin_armor_2/arkaia_man_jonin_armor_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_8ffd4af2bfd7"] = { name = "Tenue complémentaire 085", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_kiri_2/arkaia_man_kiri_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_fb89817f585a"] = { name = "Tenue complémentaire 086", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_kiri_basic_2/arkaia_man_kiri_basic_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_09f87b912288"] = { name = "Tenue complémentaire 087", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_kiri_dojo_chef_2_2/arkaia_man_kiri_dojo_chef_2_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_4d255c3f72fb"] = { name = "Tenue complémentaire 088", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_kiri_dojo_chef_3/arkaia_man_kiri_dojo_chef_3.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_53ac1553e802"] = { name = "Tenue complémentaire 089", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_kiri_fs_member_1_2/arkaia_man_kiri_fs_member_1_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_4e83cd4f6ee9"] = { name = "Tenue complémentaire 090", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_kiri_fs_member_2_2/arkaia_man_kiri_fs_member_2_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1312d540e20c"] = { name = "Tenue complémentaire 091", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_kiri_hozuki_chef_2/arkaia_man_kiri_hozuki_chef_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_2f72d07be05b"] = { name = "Tenue complémentaire 092", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_kiri_hozuki_member_2/arkaia_man_kiri_hozuki_member_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a881275e4a46"] = { name = "Tenue complémentaire 093", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_kiri_karatachi_member_2_2/arkaia_man_kiri_karatachi_member_2_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a4d731ed65a6"] = { name = "Tenue complémentaire 094", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_kiri_mizukage_2/arkaia_man_kiri_mizukage_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a4816d38f1d9"] = { name = "Tenue complémentaire 095", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_kiri_prison_member_2/arkaia_man_kiri_prison_member_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_8b6e3f494142"] = { name = "Tenue complémentaire 096", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_kiri_shinsai_3/arkaia_man_kiri_shinsai_3.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1a7bd9c9f62a"] = { name = "Tenue complémentaire 097", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_kiri_yokushin_chef_2_2/arkaia_man_kiri_yokushin_chef_2_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_eb6fdd7ec297"] = { name = "Tenue complémentaire 098", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_kiri_yokushin_chef_3_2/arkaia_man_kiri_yokushin_chef_3_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_14f42d2aa477"] = { name = "Tenue complémentaire 099", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_kiri_yokushin_chef_4/arkaia_man_kiri_yokushin_chef_4.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_f7e439b798b3"] = { name = "Tenue complémentaire 100", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_kiri_yokushin_member_2/arkaia_man_kiri_yokushin_member_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_8c07f182e52c"] = { name = "Tenue complémentaire 101", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_kirigakure_1_2/arkaia_man_kirigakure_1_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ae7dfc0112fa"] = { name = "Tenue complémentaire 102", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_kirigakure_big_1_2/arkaia_man_kirigakure_big_1_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_28c47aaa1c8d"] = { name = "Tenue complémentaire 103", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_leathercoat_02_2/arkaia_man_leathercoat_02_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_28c47aaa1c8d_skin_1"] = { name = "Tenue complémentaire 103 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_leathercoat_02_2/arkaia_man_leathercoat_02_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_d2c31009b4fe"] = { name = "Tenue complémentaire 104", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_little_cloak_2/arkaia_man_little_cloak_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a168b483e7b2"] = { name = "Tenue complémentaire 105", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_longcoat_01_2/arkaia_man_longcoat_01_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a168b483e7b2_skin_1"] = { name = "Tenue complémentaire 105 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_longcoat_01_2/arkaia_man_longcoat_01_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7adee344749b"] = { name = "Tenue complémentaire 106", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_longcoat_03_2/arkaia_man_longcoat_03_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7adee344749b_skin_1"] = { name = "Tenue complémentaire 106 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_longcoat_03_2/arkaia_man_longcoat_03_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_3e35d7be2dab"] = { name = "Tenue complémentaire 107", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_merchant_01_2/arkaia_man_merchant_01_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_3e35d7be2dab_skin_1"] = { name = "Tenue complémentaire 107 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_merchant_01_2/arkaia_man_merchant_01_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_640970cc45db"] = { name = "Tenue complémentaire 108", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_meute_membre_2/arkaia_man_meute_membre_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_5ce1fc9d654b"] = { name = "Tenue complémentaire 109", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_mistvest_01_2/arkaia_man_mistvest_01_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_5ce1fc9d654b_skin_1"] = { name = "Tenue complémentaire 109 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_mistvest_01_2/arkaia_man_mistvest_01_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_5ce1fc9d654b_skin_2"] = { name = "Tenue complémentaire 109 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_mistvest_01_2/arkaia_man_mistvest_01_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_93cba9a8024b"] = { name = "Tenue complémentaire 110", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_ninja_intrepide_2/arkaia_man_ninja_intrepide_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_f646d36f6652"] = { name = "Tenue complémentaire 111", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_nomade_emeraude_2/arkaia_man_nomade_emeraude_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_056b3a5fed85"] = { name = "Tenue complémentaire 112", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_orphelin_kiri_2/arkaia_man_orphelin_kiri_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_f58facfdc1f5"] = { name = "Tenue complémentaire 113", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_oto_kaguya_chef_2_2/arkaia_man_oto_kaguya_chef_2_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_482b5cf0d72e"] = { name = "Tenue complémentaire 114", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_outfit_sr_2/arkaia_man_outfit_sr_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_482b5cf0d72e_skin_1"] = { name = "Tenue complémentaire 114 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_outfit_sr_2/arkaia_man_outfit_sr_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_482b5cf0d72e_skin_2"] = { name = "Tenue complémentaire 114 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_outfit_sr_2/arkaia_man_outfit_sr_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_482b5cf0d72e_skin_3"] = { name = "Tenue complémentaire 114 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_outfit_sr_2/arkaia_man_outfit_sr_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_482b5cf0d72e_skin_4"] = { name = "Tenue complémentaire 114 · Variante 5", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_outfit_sr_2/arkaia_man_outfit_sr_2.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_482b5cf0d72e_skin_5"] = { name = "Tenue complémentaire 114 · Variante 6", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_outfit_sr_2/arkaia_man_outfit_sr_2.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_747bd49beb38"] = { name = "Tenue complémentaire 115", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_overall_03_2/arkaia_man_overall_03_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6e0a84012fab"] = { name = "Tenue complémentaire 116", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_overall_07_2/arkaia_man_overall_07_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6e0a84012fab_skin_1"] = { name = "Tenue complémentaire 116 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_overall_07_2/arkaia_man_overall_07_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6e0a84012fab_skin_2"] = { name = "Tenue complémentaire 116 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_overall_07_2/arkaia_man_overall_07_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_df7ee65089b0"] = { name = "Tenue complémentaire 117", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_partenaire_3/arkaia_man_partenaire_3.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_48ef6e336883"] = { name = "Tenue complémentaire 118", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_partner_2/arkaia_man_partner_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_f80fe42c9bcf"] = { name = "Tenue complémentaire 119", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_pnj1_2/arkaia_man_pnj1_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_276565277b1f"] = { name = "Tenue complémentaire 120", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_pnj2_2/arkaia_man_pnj2_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_276565277b1f_skin_1"] = { name = "Tenue complémentaire 120 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_pnj2_2/arkaia_man_pnj2_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_276565277b1f_skin_2"] = { name = "Tenue complémentaire 120 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_pnj2_2/arkaia_man_pnj2_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_04b053336425"] = { name = "Tenue complémentaire 121", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_pnj3_2/arkaia_man_pnj3_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_04b053336425_skin_1"] = { name = "Tenue complémentaire 121 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_pnj3_2/arkaia_man_pnj3_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_04b053336425_skin_2"] = { name = "Tenue complémentaire 121 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_pnj3_2/arkaia_man_pnj3_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_04b053336425_skin_3"] = { name = "Tenue complémentaire 121 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_pnj3_2/arkaia_man_pnj3_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_04b053336425_skin_4"] = { name = "Tenue complémentaire 121 · Variante 5", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_pnj3_2/arkaia_man_pnj3_2.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_e216cd786b76"] = { name = "Tenue complémentaire 122", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_pnj4_2/arkaia_man_pnj4_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ebbdcf41bf15"] = { name = "Tenue complémentaire 123", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_pnj5_2/arkaia_man_pnj5_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ebbdcf41bf15_skin_1"] = { name = "Tenue complémentaire 123 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_pnj5_2/arkaia_man_pnj5_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ebbdcf41bf15_skin_2"] = { name = "Tenue complémentaire 123 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_pnj5_2/arkaia_man_pnj5_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ebbdcf41bf15_skin_3"] = { name = "Tenue complémentaire 123 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_pnj5_2/arkaia_man_pnj5_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_c3af976cb913"] = { name = "Tenue complémentaire 124", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_rebel_01_2/arkaia_man_rebel_01_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_caa483d419ae"] = { name = "Tenue complémentaire 125", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_redressement_suna_2/arkaia_man_redressement_suna_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_82bae45a795a"] = { name = "Tenue complémentaire 126", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_robe_01_2/arkaia_man_robe_01_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_183a084afd27"] = { name = "Tenue complémentaire 127", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_robe_01_a_2/arkaia_man_robe_01_a_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_0d0c1eff6566"] = { name = "Tenue complémentaire 128", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_robe_01_c_2/arkaia_man_robe_01_c_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ab37154c6bdb"] = { name = "Tenue complémentaire 129", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_robe_07_2/arkaia_man_robe_07_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ab37154c6bdb_skin_1"] = { name = "Tenue complémentaire 129 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_robe_07_2/arkaia_man_robe_07_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ab37154c6bdb_skin_2"] = { name = "Tenue complémentaire 129 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_robe_07_2/arkaia_man_robe_07_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ab37154c6bdb_skin_3"] = { name = "Tenue complémentaire 129 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_robe_07_2/arkaia_man_robe_07_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ab37154c6bdb_skin_4"] = { name = "Tenue complémentaire 129 · Variante 5", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_robe_07_2/arkaia_man_robe_07_2.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ab37154c6bdb_skin_5"] = { name = "Tenue complémentaire 129 · Variante 6", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_robe_07_2/arkaia_man_robe_07_2.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_332ee7abd4c9"] = { name = "Tenue complémentaire 130", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_robe_09_2/arkaia_man_robe_09_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_332ee7abd4c9_skin_1"] = { name = "Tenue complémentaire 130 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_robe_09_2/arkaia_man_robe_09_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_332ee7abd4c9_skin_2"] = { name = "Tenue complémentaire 130 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_robe_09_2/arkaia_man_robe_09_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_48fd5b3d57b5"] = { name = "Tenue complémentaire 131", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_samurai_armor_2_2/arkaia_man_samurai_armor_2_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_4e719bee8433"] = { name = "Tenue complémentaire 132", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_samurai_metsuke_chef_2/arkaia_man_samurai_metsuke_chef_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_9c99f279c33d"] = { name = "Tenue complémentaire 133", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_scientist_2/arkaia_man_scientist_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_9c99f279c33d_skin_1"] = { name = "Tenue complémentaire 133 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_scientist_2/arkaia_man_scientist_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_9c99f279c33d_skin_2"] = { name = "Tenue complémentaire 133 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_scientist_2/arkaia_man_scientist_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_9c99f279c33d_skin_3"] = { name = "Tenue complémentaire 133 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_scientist_2/arkaia_man_scientist_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_9c99f279c33d_skin_4"] = { name = "Tenue complémentaire 133 · Variante 5", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_scientist_2/arkaia_man_scientist_2.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_32c8254ef5cc"] = { name = "Tenue complémentaire 134", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_senju_2/arkaia_man_senju_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_d219c7c3260f"] = { name = "Tenue complémentaire 135", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_serpent_exclu_2/arkaia_man_serpent_exclu_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1650407816fb"] = { name = "Tenue complémentaire 136", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_shikadai_outfit_2/arkaia_man_shikadai_outfit_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_22c416a4cf47"] = { name = "Tenue complémentaire 137", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_shirt_05_2/arkaia_man_shirt_05_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_22c416a4cf47_skin_1"] = { name = "Tenue complémentaire 137 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_shirt_05_2/arkaia_man_shirt_05_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_e463575c978e"] = { name = "Tenue complémentaire 138", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_shirt_06_2/arkaia_man_shirt_06_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_e081fbb94c0d"] = { name = "Tenue complémentaire 139", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_shirt_12_2/arkaia_man_shirt_12_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ff12fa003d25"] = { name = "Tenue complémentaire 140", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_shirt_2_2/arkaia_man_shirt_2_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_573fe775221e"] = { name = "Tenue complémentaire 141", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_shizen_2/arkaia_man_shizen_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_3aa9b256ca9d"] = { name = "Tenue complémentaire 142", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_skirt_01_2/arkaia_man_skirt_01_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_3aa9b256ca9d_skin_1"] = { name = "Tenue complémentaire 142 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_skirt_01_2/arkaia_man_skirt_01_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_3aa9b256ca9d_skin_2"] = { name = "Tenue complémentaire 142 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_skirt_01_2/arkaia_man_skirt_01_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ff96a338ce88"] = { name = "Tenue complémentaire 143", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_strategist_2/arkaia_man_strategist_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ff96a338ce88_skin_1"] = { name = "Tenue complémentaire 143 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_strategist_2/arkaia_man_strategist_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ff96a338ce88_skin_2"] = { name = "Tenue complémentaire 143 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_strategist_2/arkaia_man_strategist_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_af2e6b259312"] = { name = "Tenue complémentaire 144", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_suna_dojo_taijutsu_2/arkaia_man_suna_dojo_taijutsu_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_99ad3663ee25"] = { name = "Tenue complémentaire 145", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tactic_vest_1_kiri_2/arkaia_man_tactic_vest_1_kiri_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ca7e31549c95"] = { name = "Tenue complémentaire 146", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tactic_vest_1_konoha_2/arkaia_man_tactic_vest_1_konoha_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_4b1f4565561b"] = { name = "Tenue complémentaire 147", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tactic_vest_1_suna_2/arkaia_man_tactic_vest_1_suna_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6051a4807a59"] = { name = "Tenue complémentaire 148", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tactic_vest_2_kiri_2/arkaia_man_tactic_vest_2_kiri_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_72cd311dd172"] = { name = "Tenue complémentaire 149", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tactic_vest_2_suna_2/arkaia_man_tactic_vest_2_suna_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_4b8eab7d871b"] = { name = "Tenue complémentaire 150", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tactic_vest_2_variant_2/arkaia_man_tactic_vest_2_variant_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_4b8eab7d871b_skin_1"] = { name = "Tenue complémentaire 150 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tactic_vest_2_variant_2/arkaia_man_tactic_vest_2_variant_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_4b8eab7d871b_skin_2"] = { name = "Tenue complémentaire 150 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tactic_vest_2_variant_2/arkaia_man_tactic_vest_2_variant_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_4b8eab7d871b_skin_3"] = { name = "Tenue complémentaire 150 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tactic_vest_2_variant_2/arkaia_man_tactic_vest_2_variant_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_de5e91091f31"] = { name = "Tenue complémentaire 151", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tactic_vest_2_variant_mask_2/arkaia_man_tactic_vest_2_variant_mask_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_de5e91091f31_skin_1"] = { name = "Tenue complémentaire 151 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tactic_vest_2_variant_mask_2/arkaia_man_tactic_vest_2_variant_mask_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_de5e91091f31_skin_2"] = { name = "Tenue complémentaire 151 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tactic_vest_2_variant_mask_2/arkaia_man_tactic_vest_2_variant_mask_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_de5e91091f31_skin_3"] = { name = "Tenue complémentaire 151 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tactic_vest_2_variant_mask_2/arkaia_man_tactic_vest_2_variant_mask_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_bcd75663e1f3"] = { name = "Tenue complémentaire 152", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tactic_vest_3_kiri_2/arkaia_man_tactic_vest_3_kiri_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_821c7fab24ea"] = { name = "Tenue complémentaire 153", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tactic_vest_4_kiri_2/arkaia_man_tactic_vest_4_kiri_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_d8b186422704"] = { name = "Tenue complémentaire 154", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tenka_2/arkaia_man_tenka_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_d8b186422704_skin_1"] = { name = "Tenue complémentaire 154 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tenka_2/arkaia_man_tenka_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_57977cf50724"] = { name = "Tenue complémentaire 155", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tournoi_2/arkaia_man_tournoi_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_57977cf50724_skin_1"] = { name = "Tenue complémentaire 155 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tournoi_2/arkaia_man_tournoi_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_57977cf50724_skin_2"] = { name = "Tenue complémentaire 155 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tournoi_2/arkaia_man_tournoi_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_57977cf50724_skin_3"] = { name = "Tenue complémentaire 155 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tournoi_2/arkaia_man_tournoi_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_57977cf50724_skin_4"] = { name = "Tenue complémentaire 155 · Variante 5", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tournoi_2/arkaia_man_tournoi_2.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_57977cf50724_skin_5"] = { name = "Tenue complémentaire 155 · Variante 6", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tournoi_2/arkaia_man_tournoi_2.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1536282bff1c"] = { name = "Tenue complémentaire 156", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_trainer_02_2/arkaia_man_trainer_02_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1536282bff1c_skin_1"] = { name = "Tenue complémentaire 156 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_trainer_02_2/arkaia_man_trainer_02_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1536282bff1c_skin_2"] = { name = "Tenue complémentaire 156 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_trainer_02_2/arkaia_man_trainer_02_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_cbd56ea30ccb"] = { name = "Tenue complémentaire 157", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_trainer_03_2/arkaia_man_trainer_03_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_cbd56ea30ccb_skin_1"] = { name = "Tenue complémentaire 157 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_trainer_03_2/arkaia_man_trainer_03_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_cbd56ea30ccb_skin_2"] = { name = "Tenue complémentaire 157 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_trainer_03_2/arkaia_man_trainer_03_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_cbd56ea30ccb_skin_3"] = { name = "Tenue complémentaire 157 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_trainer_03_2/arkaia_man_trainer_03_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_8ea65bf6b589"] = { name = "Tenue complémentaire 158", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_trainer_05_2/arkaia_man_trainer_05_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a59366735c86"] = { name = "Tenue complémentaire 159", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tuxedo_03_2/arkaia_man_tuxedo_03_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a59366735c86_skin_1"] = { name = "Tenue complémentaire 159 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tuxedo_03_2/arkaia_man_tuxedo_03_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a59366735c86_skin_2"] = { name = "Tenue complémentaire 159 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_tuxedo_03_2/arkaia_man_tuxedo_03_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_aa41baf9b9a1"] = { name = "Tenue complémentaire 160", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_uniform_01_2/arkaia_man_uniform_01_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_aa41baf9b9a1_skin_1"] = { name = "Tenue complémentaire 160 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_uniform_01_2/arkaia_man_uniform_01_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_aa41baf9b9a1_skin_2"] = { name = "Tenue complémentaire 160 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_uniform_01_2/arkaia_man_uniform_01_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_aa41baf9b9a1_skin_3"] = { name = "Tenue complémentaire 160 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_uniform_01_2/arkaia_man_uniform_01_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a0fcd2ab92d4"] = { name = "Tenue complémentaire 161", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_vagabond_dechiree_2/arkaia_man_vagabond_dechiree_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a0fcd2ab92d4_skin_1"] = { name = "Tenue complémentaire 161 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_vagabond_dechiree_2/arkaia_man_vagabond_dechiree_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a0fcd2ab92d4_skin_2"] = { name = "Tenue complémentaire 161 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_vagabond_dechiree_2/arkaia_man_vagabond_dechiree_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a0fcd2ab92d4_skin_3"] = { name = "Tenue complémentaire 161 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_vagabond_dechiree_2/arkaia_man_vagabond_dechiree_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a0fcd2ab92d4_skin_4"] = { name = "Tenue complémentaire 161 · Variante 5", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_vagabond_dechiree_2/arkaia_man_vagabond_dechiree_2.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7330f4c1665b"] = { name = "Tenue complémentaire 162", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_vest_03_b_2/arkaia_man_vest_03_b_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7330f4c1665b_skin_1"] = { name = "Tenue complémentaire 162 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_vest_03_b_2/arkaia_man_vest_03_b_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_c5f5a56a4e26"] = { name = "Tenue complémentaire 163", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_vest_03_c_2/arkaia_man_vest_03_c_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_c5f5a56a4e26_skin_1"] = { name = "Tenue complémentaire 163 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_vest_03_c_2/arkaia_man_vest_03_c_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_c5f5a56a4e26_skin_2"] = { name = "Tenue complémentaire 163 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_vest_03_c_2/arkaia_man_vest_03_c_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_aaa54df15d79"] = { name = "Tenue complémentaire 164", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_vest_04_2/arkaia_man_vest_04_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_c752c6ba686b"] = { name = "Tenue complémentaire 165", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_vest_06_2/arkaia_man_vest_06_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_c752c6ba686b_skin_1"] = { name = "Tenue complémentaire 165 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_vest_06_2/arkaia_man_vest_06_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_25578c801e18"] = { name = "Tenue complémentaire 166", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_vest_07_4/arkaia_man_vest_07_4.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_25578c801e18_skin_1"] = { name = "Tenue complémentaire 166 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_vest_07_4/arkaia_man_vest_07_4.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_628a7dc5c029"] = { name = "Tenue complémentaire 167", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_vest_07_5/arkaia_man_vest_07_5.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_628a7dc5c029_skin_1"] = { name = "Tenue complémentaire 167 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_vest_07_5/arkaia_man_vest_07_5.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_2c2bc944d983"] = { name = "Tenue complémentaire 168", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_man_vest_07_6/arkaia_man_vest_07_6.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_065650748206"] = { name = "Tenue complémentaire 169", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_mizukage_tenue_2_2/arkaia_mizukage_tenue_2_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_065650748206_skin_1"] = { name = "Tenue complémentaire 169 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_mizukage_tenue_2_2/arkaia_mizukage_tenue_2_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_203f34c80367"] = { name = "Tenue complémentaire 170", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_mode/arkaia_mode.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ba71c3783c47"] = { name = "Tenue complémentaire 171", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_2_2/arkaia_outfit_2_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_9a1a526a19e0"] = { name = "Tenue complémentaire 172", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_3_2/arkaia_outfit_3_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_9a1a526a19e0_skin_1"] = { name = "Tenue complémentaire 172 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_3_2/arkaia_outfit_3_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_9a1a526a19e0_skin_2"] = { name = "Tenue complémentaire 172 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_3_2/arkaia_outfit_3_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_235b36f88b5d"] = { name = "Tenue complémentaire 173", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_3_3/arkaia_outfit_3_3.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_235b36f88b5d_skin_1"] = { name = "Tenue complémentaire 173 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_3_3/arkaia_outfit_3_3.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_235b36f88b5d_skin_2"] = { name = "Tenue complémentaire 173 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_3_3/arkaia_outfit_3_3.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ef0fd11d427d"] = { name = "Tenue complémentaire 174", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_5/arkaia_outfit_5.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_9cf3bf79abbc"] = { name = "Tenue complémentaire 175", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_7/arkaia_outfit_7.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_821bd47caacc"] = { name = "Tenue complémentaire 176", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_academy_2/arkaia_outfit_academy_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_821bd47caacc_skin_1"] = { name = "Tenue complémentaire 176 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_academy_2/arkaia_outfit_academy_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_821bd47caacc_skin_2"] = { name = "Tenue complémentaire 176 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_academy_2/arkaia_outfit_academy_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_821bd47caacc_skin_3"] = { name = "Tenue complémentaire 176 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_academy_2/arkaia_outfit_academy_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_821bd47caacc_skin_4"] = { name = "Tenue complémentaire 176 · Variante 5", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_academy_2/arkaia_outfit_academy_2.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a7e76c9518da"] = { name = "Tenue complémentaire 177", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_armor_hakai_2/arkaia_outfit_armor_hakai_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a7e76c9518da_skin_1"] = { name = "Tenue complémentaire 177 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_armor_hakai_2/arkaia_outfit_armor_hakai_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1e8cb9a31f33"] = { name = "Tenue complémentaire 178", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_black_cardigan_2/arkaia_outfit_black_cardigan_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6454a4948c17"] = { name = "Tenue complémentaire 179", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_cardigan_blanc_2/arkaia_outfit_cardigan_blanc_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_9f14b8fb3a91"] = { name = "Tenue complémentaire 180", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_chef_mugen_2/arkaia_outfit_chef_mugen_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_3bc96cf36cbd"] = { name = "Tenue complémentaire 181", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_dechiree_col_2/arkaia_outfit_dechiree_col_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_d82dc66cbe92"] = { name = "Tenue complémentaire 182", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_doctor_2/arkaia_outfit_doctor_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_d82dc66cbe92_skin_1"] = { name = "Tenue complémentaire 182 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_doctor_2/arkaia_outfit_doctor_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_d82dc66cbe92_skin_2"] = { name = "Tenue complémentaire 182 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_doctor_2/arkaia_outfit_doctor_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_d82dc66cbe92_skin_3"] = { name = "Tenue complémentaire 182 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_doctor_2/arkaia_outfit_doctor_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_28f709a3e7d1"] = { name = "Tenue complémentaire 183", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_element_master_2/arkaia_outfit_element_master_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_28f709a3e7d1_skin_1"] = { name = "Tenue complémentaire 183 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_element_master_2/arkaia_outfit_element_master_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_28f709a3e7d1_skin_2"] = { name = "Tenue complémentaire 183 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_element_master_2/arkaia_outfit_element_master_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_28f709a3e7d1_skin_3"] = { name = "Tenue complémentaire 183 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_element_master_2/arkaia_outfit_element_master_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_28f709a3e7d1_skin_4"] = { name = "Tenue complémentaire 183 · Variante 5", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_element_master_2/arkaia_outfit_element_master_2.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_28f709a3e7d1_skin_5"] = { name = "Tenue complémentaire 183 · Variante 6", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_element_master_2/arkaia_outfit_element_master_2.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_aa9629ed19b5"] = { name = "Tenue complémentaire 184", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_gaara_2/arkaia_outfit_gaara_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_aa9629ed19b5_skin_1"] = { name = "Tenue complémentaire 184 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_gaara_2/arkaia_outfit_gaara_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_e2a12008c1b7"] = { name = "Tenue complémentaire 185", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_hakai_partner_2/arkaia_outfit_hakai_partner_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7182a2093ba9"] = { name = "Tenue complémentaire 186", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_hana_member_2/arkaia_outfit_hana_member_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_4669c1428017"] = { name = "Tenue complémentaire 187", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_hidden_kaan_b_2/arkaia_outfit_hidden_kaan_b_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_cc7cb78d1676"] = { name = "Tenue complémentaire 188", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_hidden_sand_2_2/arkaia_outfit_hidden_sand_2_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_3b71a5509ad9"] = { name = "Tenue complémentaire 189", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_hidden_sand_3/arkaia_outfit_hidden_sand_3.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_0b19cd61b8a2"] = { name = "Tenue complémentaire 190", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_hyuga_1_2/arkaia_outfit_hyuga_1_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_c79647d168b7"] = { name = "Tenue complémentaire 191", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_hyuga_2_2/arkaia_outfit_hyuga_2_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_cbe1516c5eab"] = { name = "Tenue complémentaire 192", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_itachi_2/arkaia_outfit_itachi_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_cbe1516c5eab_skin_1"] = { name = "Tenue complémentaire 192 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_itachi_2/arkaia_outfit_itachi_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1b8ea56599fa"] = { name = "Tenue complémentaire 193", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_iwabe_2/arkaia_outfit_iwabe_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_5e3fc484e2a6"] = { name = "Tenue complémentaire 194", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_jade_2/arkaia_outfit_jade_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_5e3fc484e2a6_skin_1"] = { name = "Tenue complémentaire 194 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_jade_2/arkaia_outfit_jade_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_5e3fc484e2a6_skin_2"] = { name = "Tenue complémentaire 194 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_jade_2/arkaia_outfit_jade_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_5e3fc484e2a6_skin_3"] = { name = "Tenue complémentaire 194 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_jade_2/arkaia_outfit_jade_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_5e3fc484e2a6_skin_4"] = { name = "Tenue complémentaire 194 · Variante 5", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_jade_2/arkaia_outfit_jade_2.mdl", skin = 4, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_5e3fc484e2a6_skin_5"] = { name = "Tenue complémentaire 194 · Variante 6", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_jade_2/arkaia_outfit_jade_2.mdl", skin = 5, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_8964c31a6263"] = { name = "Tenue complémentaire 195", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_jash_gardien_2/arkaia_outfit_jash_gardien_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_8964c31a6263_skin_1"] = { name = "Tenue complémentaire 195 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_jash_gardien_2/arkaia_outfit_jash_gardien_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_852b60307555"] = { name = "Tenue complémentaire 196", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_kaguya_chef_2/arkaia_outfit_kaguya_chef_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6beed1590822"] = { name = "Tenue complémentaire 197", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_kaguya_member_2/arkaia_outfit_kaguya_member_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6beed1590822_skin_1"] = { name = "Tenue complémentaire 197 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_kaguya_member_2/arkaia_outfit_kaguya_member_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_346019782f48"] = { name = "Tenue complémentaire 198", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_kimono_1_2/arkaia_outfit_kimono_1_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_346019782f48_skin_1"] = { name = "Tenue complémentaire 198 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_kimono_1_2/arkaia_outfit_kimono_1_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ccd200b251f5"] = { name = "Tenue complémentaire 199", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_kimono_2_2/arkaia_outfit_kimono_2_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ccd200b251f5_skin_1"] = { name = "Tenue complémentaire 199 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_kimono_2_2/arkaia_outfit_kimono_2_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_03ca239d6ff9"] = { name = "Tenue complémentaire 200", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_kimono_sage_2/arkaia_outfit_kimono_sage_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6e18971bd7b6"] = { name = "Tenue complémentaire 201", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_member_mugen_2/arkaia_outfit_member_mugen_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6fa72c89fb74"] = { name = "Tenue complémentaire 202", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_ninja_altruiste_2/arkaia_outfit_ninja_altruiste_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6fa72c89fb74_skin_1"] = { name = "Tenue complémentaire 202 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_ninja_altruiste_2/arkaia_outfit_ninja_altruiste_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6fa72c89fb74_skin_2"] = { name = "Tenue complémentaire 202 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_ninja_altruiste_2/arkaia_outfit_ninja_altruiste_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6fd305a2c63f"] = { name = "Tenue complémentaire 203", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_ninja_impulsif_2/arkaia_outfit_ninja_impulsif_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_6fd305a2c63f_skin_1"] = { name = "Tenue complémentaire 203 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_ninja_impulsif_2/arkaia_outfit_ninja_impulsif_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_11172c3c0da0"] = { name = "Tenue complémentaire 204", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_ninja_reflechi_2/arkaia_outfit_ninja_reflechi_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_11172c3c0da0_skin_1"] = { name = "Tenue complémentaire 204 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_ninja_reflechi_2/arkaia_outfit_ninja_reflechi_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1d00089b55c8"] = { name = "Tenue complémentaire 205", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_nukenin_1_2/arkaia_outfit_nukenin_1_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1c49b049fcd1"] = { name = "Tenue complémentaire 206", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_partner_10/arkaia_outfit_partner_10.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_bb62028a0800"] = { name = "Tenue complémentaire 207", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_partner_3_3/arkaia_outfit_partner_3_3.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_4aa9dd79bd93"] = { name = "Tenue complémentaire 208", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_partner_4_3/arkaia_outfit_partner_4_3.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a65c024522df"] = { name = "Tenue complémentaire 209", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_partner_6/arkaia_outfit_partner_6.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_9bba0ebe1b60"] = { name = "Tenue complémentaire 210", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_partner_7/arkaia_outfit_partner_7.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_49b7bb102202"] = { name = "Tenue complémentaire 211", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_partner_8/arkaia_outfit_partner_8.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1ee3a1476cc9"] = { name = "Tenue complémentaire 212", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_partner_9/arkaia_outfit_partner_9.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_bd1a58040283"] = { name = "Tenue complémentaire 213", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_ronin_2/arkaia_outfit_ronin_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_675ac4756ac4"] = { name = "Tenue complémentaire 214", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_sand_tribal_2/arkaia_outfit_sand_tribal_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_675ac4756ac4_skin_1"] = { name = "Tenue complémentaire 214 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_sand_tribal_2/arkaia_outfit_sand_tribal_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_675ac4756ac4_skin_2"] = { name = "Tenue complémentaire 214 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_sand_tribal_2/arkaia_outfit_sand_tribal_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a17187f2885d"] = { name = "Tenue complémentaire 215", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_scientifique_folle_2/arkaia_outfit_scientifique_folle_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a17187f2885d_skin_1"] = { name = "Tenue complémentaire 215 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_scientifique_folle_2/arkaia_outfit_scientifique_folle_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_fe4ebef0e2af"] = { name = "Tenue complémentaire 216", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_senju_chef_2/arkaia_outfit_senju_chef_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_fe4ebef0e2af_skin_1"] = { name = "Tenue complémentaire 216 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_senju_chef_2/arkaia_outfit_senju_chef_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_fdbceb3b1e17"] = { name = "Tenue complémentaire 217", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_serpentine_de_combat_2/arkaia_outfit_serpentine_de_combat_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_65fd6c7ff13d"] = { name = "Tenue complémentaire 218", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_serpentine_ouverte_2/arkaia_outfit_serpentine_ouverte_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_8fe8345dfb15"] = { name = "Tenue complémentaire 219", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_serpentine_torse_nu_2/arkaia_outfit_serpentine_torse_nu_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_928c21b54f53"] = { name = "Tenue complémentaire 220", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_tensho_chef_2/arkaia_outfit_tensho_chef_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a22cf8bb3cb9"] = { name = "Tenue complémentaire 221", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_top_naked_2/arkaia_outfit_top_naked_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ceb2e25de9e5"] = { name = "Tenue complémentaire 222", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_tournoi_3/arkaia_outfit_tournoi_3.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_8bfcc2b83d0e"] = { name = "Tenue complémentaire 223", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_tournoi_4/arkaia_outfit_tournoi_4.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_2c73abc8ba07"] = { name = "Tenue complémentaire 224", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_tournoi_chunin_2/arkaia_outfit_tournoi_chunin_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_4c3210f7f021"] = { name = "Tenue complémentaire 225", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_tournoi_jonin_2/arkaia_outfit_tournoi_jonin_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_3ba3d2601d73"] = { name = "Tenue complémentaire 226", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_vagabond_excentrique_2/arkaia_outfit_vagabond_excentrique_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_9005064953d3"] = { name = "Tenue complémentaire 227", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_vagabond_silencieux_2/arkaia_outfit_vagabond_silencieux_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_57d76df07c09"] = { name = "Tenue complémentaire 228", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_outfit_vagabond_solitaire_2/arkaia_outfit_vagabond_solitaire_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_bd782c4c80d2"] = { name = "Tenue complémentaire 229", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_samourai_2/arkaia_samourai_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_bd782c4c80d2_skin_1"] = { name = "Tenue complémentaire 229 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_samourai_2/arkaia_samourai_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_fe2671534b48"] = { name = "Tenue complémentaire 230", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_samourai_chunin_2/arkaia_samourai_chunin_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_b6c923f319fd"] = { name = "Tenue complémentaire 231", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_sandvest_00_2/arkaia_sandvest_00_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_b6c923f319fd_skin_1"] = { name = "Tenue complémentaire 231 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_sandvest_00_2/arkaia_sandvest_00_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_b6c923f319fd_skin_2"] = { name = "Tenue complémentaire 231 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_sandvest_00_2/arkaia_sandvest_00_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_16ef5b59879d"] = { name = "Tenue complémentaire 232", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_sandvest_01_2/arkaia_sandvest_01_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a56b035bd3fc"] = { name = "Tenue complémentaire 233", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_sandvest_longsleeves_2/arkaia_sandvest_longsleeves_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7888d2114aaf"] = { name = "Tenue complémentaire 234", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_taijutsuka_2/arkaia_taijutsuka_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7888d2114aaf_skin_1"] = { name = "Tenue complémentaire 234 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_taijutsuka_2/arkaia_taijutsuka_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7888d2114aaf_skin_2"] = { name = "Tenue complémentaire 234 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_taijutsuka_2/arkaia_taijutsuka_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_7888d2114aaf_skin_3"] = { name = "Tenue complémentaire 234 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_taijutsuka_2/arkaia_taijutsuka_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1b950b69306b"] = { name = "Tenue complémentaire 235", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_tenue_2/arkaia_tenue_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_4a66b01cca53"] = { name = "Tenue complémentaire 236", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_tenue_ayatsuri_3/arkaia_tenue_ayatsuri_3.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_a7251b898aad"] = { name = "Tenue complémentaire 237", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_tenue_ayatsuri_4/arkaia_tenue_ayatsuri_4.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_3781ec05e088"] = { name = "Tenue complémentaire 238", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_tenue_medical_kirigakure_1_2/arkaia_tenue_medical_kirigakure_1_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_89becb3bff61"] = { name = "Tenue complémentaire 239", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_tenuehakaiz_2/arkaia_tenuehakaiz_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_84289cc52755"] = { name = "Tenue complémentaire 240", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_tenuesuna_2/arkaia_tenuesuna_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_173ee7af22e0"] = { name = "Tenue complémentaire 241", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_woman_antagonist_2/arkaia_woman_antagonist_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_ad889379a5d6"] = { name = "Tenue complémentaire 242", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_woman_armor_2_b_2/arkaia_woman_armor_2_b_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_b5a550640f3a"] = { name = "Tenue complémentaire 243", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_woman_hyuga_2/arkaia_woman_hyuga_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1b6dd7049ae6"] = { name = "Tenue complémentaire 244", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_woman_kaguya_2/arkaia_woman_kaguya_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_1e7892d17d78"] = { name = "Tenue complémentaire 245", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_woman_kirigakure_1_2/arkaia_woman_kirigakure_1_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_f681b9b4ee8b"] = { name = "Tenue complémentaire 246", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_woman_kurenai_outfit_2/arkaia_woman_kurenai_outfit_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_80f44e971e39"] = { name = "Tenue complémentaire 247", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_woman_overall_08_2/arkaia_woman_overall_08_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_80f44e971e39_skin_1"] = { name = "Tenue complémentaire 247 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_woman_overall_08_2/arkaia_woman_overall_08_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_80f44e971e39_skin_2"] = { name = "Tenue complémentaire 247 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_woman_overall_08_2/arkaia_woman_overall_08_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_5da865960369"] = { name = "Tenue complémentaire 248", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_woman_tactic_vest_2/arkaia_woman_tactic_vest_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_5da865960369_skin_1"] = { name = "Tenue complémentaire 248 · Variante 2", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_woman_tactic_vest_2/arkaia_woman_tactic_vest_2.mdl", skin = 1, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_5da865960369_skin_2"] = { name = "Tenue complémentaire 248 · Variante 3", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_woman_tactic_vest_2/arkaia_woman_tactic_vest_2.mdl", skin = 2, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_5da865960369_skin_3"] = { name = "Tenue complémentaire 248 · Variante 4", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_woman_tactic_vest_2/arkaia_woman_tactic_vest_2.mdl", skin = 3, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_95f677e2c9c4"] = { name = "Tenue complémentaire 249", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_woman_trainer_07_2/arkaia_woman_trainer_07_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_93a4922fb28d"] = { name = "Tenue complémentaire 250", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_woman_uchiha_2/arkaia_woman_uchiha_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_13feec24c138"] = { name = "Tenue complémentaire 251", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_woman_vest_01_2/arkaia_woman_vest_01_2.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_0f2986fd1d1e"] = { name = "Tenue complémentaire 252", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_x_4/arkaia_x_4.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_d1e8047df01c"] = { name = "Tenue complémentaire 253", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_x_5/arkaia_x_5.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }
ArkItemConfig["ark_vetement_2f9e28e7e260"] = { name = "Tenue complémentaire 254", description = "Un vêtement.", model = "models/slayn/arkaia/arkaia_x_7/arkaia_x_7.mdl", skin = 0, equipable = "vetement", rarity = "commun", weight = 3.0, stackable = false, consommable = false, boutique = false, stats = {} }


-- BEGIN ARKAIA TENUE SKINS
-- Chaque objet correspond à un seul skin ; les anciens identifiants restent valides.
ArkItemConfig["ark_vetement_ea08032f1c79_skin_0"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/arkaia/slayn/553/policeman_kiri/policeman_kiri.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue existante ea08032f", ["skin"] = 0, ["boutique"] = false}
ArkItemConfig["ark_vetement_fca2fd65969d_skin_0"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/arkaia/slayn/553/policeman_kiri_chef/policeman_kiri_chef.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue existante fca2fd65", ["skin"] = 0, ["boutique"] = false}
ArkItemConfig["ark_vetement_fbc80806bb13_skin_0"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_1_3/arkaia_1_3.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue existante fbc80806", ["skin"] = 0, ["boutique"] = false}
ArkItemConfig["ark_vetement_anbublackops_02_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_anbublackops_02/arkaia_anbublackops_02.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Vêtement ANBU Black Ops 02 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_anbublackops_02_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_anbublackops_02/arkaia_anbublackops_02.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Vêtement ANBU Black Ops 02 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_anbublackops_02_s3"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_anbublackops_02/arkaia_anbublackops_02.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Vêtement ANBU Black Ops 02 · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_m_archeologue_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_archeologue/arkaia_archeologue.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 M Archeologue · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_m_archeologue_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_archeologue/arkaia_archeologue.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 M Archeologue · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_m_archeologue_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_archeologue/arkaia_archeologue.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 M Archeologue · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_m_archeologue_s4"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_archeologue/arkaia_archeologue.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 M Archeologue · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_m_archeologue_s5"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_archeologue/arkaia_archeologue.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 M Archeologue · Variante 6", ["skin"] = 5, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_w_archeologue_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_archeologue_2/arkaia_archeologue_2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 W Archeologue · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_w_archeologue_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_archeologue_2/arkaia_archeologue_2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 W Archeologue · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_w_archeologue_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_archeologue_2/arkaia_archeologue_2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 W Archeologue · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_w_archeologue_s4"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_archeologue_2/arkaia_archeologue_2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 W Archeologue · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_w_archeologue_s5"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_archeologue_2/arkaia_archeologue_2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 W Archeologue · Variante 6", ["skin"] = 5, ["boutique"] = false}
ArkItemConfig["ark_vetement_armor_01_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_armor_01/arkaia_armor_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Armure 01 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_armor_01_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_armor_01/arkaia_armor_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Armure 01 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_armor_01_s3"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_armor_01/arkaia_armor_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Armure 01 · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_armor_01_s4"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_armor_01/arkaia_armor_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Armure 01 · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_armor_01_s5"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_armor_01/arkaia_armor_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Armure 01 · Variante 6", ["skin"] = 5, ["boutique"] = false}
ArkItemConfig["ark_vetement_armor_01_s6"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_armor_01/arkaia_armor_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Armure 01 · Variante 7", ["skin"] = 6, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_m_caisse1_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_caisse1/arkaia_caisse1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 M Caisse1 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_m_caisse2_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_caisse2/arkaia_caisse2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 M Caisse2 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_m_caisse5_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_caisse5/arkaia_caisse5.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 M Caisse5 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_m_caisse6_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_caisse6/arkaia_caisse6.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 M Caisse6 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_9b579c704bb5_skin_0"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_jash_gardien/arkaia_jash_gardien.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue existante 9b579c70", ["skin"] = 0, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_lee_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_lee/arkaia_lee.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Lee · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_lee_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_lee/arkaia_lee.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Lee · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_lee_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_lee/arkaia_lee.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Lee · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_6e2280f71bf0_skin_0"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man/arkaia_man.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue existante 6e2280f7", ["skin"] = 0, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_20thanniv_01_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_20thanniv_01/arkaia_man_20thanniv_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue 20th Anniversaire 01 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_20thanniv_01_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_20thanniv_01/arkaia_man_20thanniv_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue 20th Anniversaire 01 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_20thanniv_01_s3"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_20thanniv_01/arkaia_man_20thanniv_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue 20th Anniversaire 01 · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_20thanniv_02_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_20thanniv_02/arkaia_man_20thanniv_02.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue 20th Anniversaire 02 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_sk_chr_man_kurokaze_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_4/arkaia_man_4.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Sk Chr Man Kurokaze · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_anniversary2_a_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_anniversary2_a/arkaia_man_anniversary2_a.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue Anniversaire 2A · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_apron_07_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_apron_07/arkaia_man_apron_07.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tablier 07 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_apron_07_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_apron_07/arkaia_man_apron_07.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tablier 07 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_apron_07_s3"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_apron_07/arkaia_man_apron_07.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tablier 07 · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_armor_02_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_armor_02/arkaia_man_armor_02.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Armure 02 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_armor_02_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_armor_02/arkaia_man_armor_02.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Armure 02 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_armor_03_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_armor_03/arkaia_man_armor_03.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Armure 03 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_armor_03_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_armor_03/arkaia_man_armor_03.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Armure 03 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_armor_03_s3"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_armor_03/arkaia_man_armor_03.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Armure 03 · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_armor_04_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_armor_04/arkaia_man_armor_04.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Armure 04 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_armor_04_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_armor_04/arkaia_man_armor_04.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Armure 04 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_armor_1_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_armor_1/arkaia_man_armor_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Armor 1 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_armor_1_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_armor_1/arkaia_man_armor_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Armor 1 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_armor_4_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_armor_4/arkaia_man_armor_4.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Armor 4 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_armor_4_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_armor_4/arkaia_man_armor_4.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Armor 4 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_armor_4_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_armor_4/arkaia_man_armor_4.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Armor 4 · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_armor_4_s4"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_armor_4/arkaia_man_armor_4.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Armor 4 · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_armor_4_s5"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_armor_4/arkaia_man_armor_4.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Armor 4 · Variante 6", ["skin"] = 5, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_armor_4_s6"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_armor_4/arkaia_man_armor_4.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Armor 4 · Variante 7", ["skin"] = 6, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_armor_hyuga_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_armor_hyuga/arkaia_man_armor_hyuga.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Armor Hyuga · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_armor_hyuga_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_armor_hyuga/arkaia_man_armor_hyuga.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Armor Hyuga · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_armor_hyuga_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_armor_hyuga/arkaia_man_armor_hyuga.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Armor Hyuga · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_captain_sr_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_captain_sr/arkaia_man_captain_sr.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Captain Sr · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_captain_sr_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_captain_sr/arkaia_man_captain_sr.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Captain Sr · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_captain_sr_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_captain_sr/arkaia_man_captain_sr.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Captain Sr · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_captain_sr_s4"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_captain_sr/arkaia_man_captain_sr.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Captain Sr · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_captain_sr_s5"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_captain_sr/arkaia_man_captain_sr.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Captain Sr · Variante 6", ["skin"] = 5, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_christmas_suit_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_christmas_suit/arkaia_man_christmas_suit.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue de Noël · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_cloak_01_f_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_cloak_01_f/arkaia_man_cloak_01_f.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Cape 01F · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_cloak_01_f_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_cloak_01_f/arkaia_man_cloak_01_f.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Cape 01F · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_03_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_03/arkaia_man_coat_03.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 03 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_04_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_04/arkaia_man_coat_04.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 04 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_04_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_04/arkaia_man_coat_04.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 04 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_07_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_07/arkaia_man_coat_07.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 07 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_07_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_07/arkaia_man_coat_07.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 07 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_07_s3"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_07/arkaia_man_coat_07.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 07 · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_07_s4"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_07/arkaia_man_coat_07.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 07 · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_09_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_09/arkaia_man_coat_09.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 09 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_09_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_09/arkaia_man_coat_09.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 09 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_09_s3"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_09/arkaia_man_coat_09.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 09 · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_09_s4"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_09/arkaia_man_coat_09.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 09 · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_09_s5"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_09/arkaia_man_coat_09.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 09 · Variante 6", ["skin"] = 5, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_09_s6"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_09/arkaia_man_coat_09.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 09 · Variante 7", ["skin"] = 6, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_09_s7"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_09/arkaia_man_coat_09.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 09 · Variante 8", ["skin"] = 7, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_09_s8"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_09/arkaia_man_coat_09.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 09 · Variante 9", ["skin"] = 8, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_09_s9"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_09/arkaia_man_coat_09.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 09 · Variante 10", ["skin"] = 9, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_09_s10"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_09/arkaia_man_coat_09.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 09 · Variante 11", ["skin"] = 10, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_09_s11"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_09/arkaia_man_coat_09.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 09 · Variante 12", ["skin"] = 11, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_09_s12"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_09/arkaia_man_coat_09.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 09 · Variante 13", ["skin"] = 12, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_coat_1_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_1/arkaia_man_coat_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Coat 1 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_coat_14_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_14/arkaia_man_coat_14.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau 14 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_coat_3_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_3/arkaia_man_coat_3.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Coat 3 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_coat_3_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_3/arkaia_man_coat_3.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Coat 3 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_coat_hooded_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_hooded/arkaia_man_coat_hooded.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Coat Hooded · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_coat_hooded_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_coat_hooded/arkaia_man_coat_hooded.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Coat Hooded · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_common_1_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_common_1/arkaia_man_common_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Common 1 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_common_1_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_common_1/arkaia_man_common_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Common 1 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_common_4_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_common_4/arkaia_man_common_4.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Common 4 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_dress_12_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_dress_12/arkaia_man_dress_12.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Robe 12 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_dress_12_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_dress_12/arkaia_man_dress_12.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Robe 12 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_examiner_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_examiner/arkaia_man_examiner.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Examiner · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_examiner_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_examiner/arkaia_man_examiner.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Examiner · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_examiner_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_examiner/arkaia_man_examiner.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Examiner · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_examiner_chief_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_examiner_chief/arkaia_man_examiner_chief.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Examiner Chief · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_finalcoat_01_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_finalcoat_01/arkaia_man_finalcoat_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau Final 01 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_fs_gerant_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_fs_gerant/arkaia_man_fs_gerant.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Fs Gerant · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_fs_gerant_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_fs_gerant/arkaia_man_fs_gerant.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Fs Gerant · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_guardianarmor_01_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_guardianarmor_01/arkaia_man_guardianarmor_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Armure Gardien 01 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_guerrier_ronin_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_guerrier_ronin/arkaia_man_guerrier_ronin.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Guerrier Ronin · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_guerrier_ronin_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_guerrier_ronin/arkaia_man_guerrier_ronin.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Guerrier Ronin · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_jacket_1_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_jacket_1/arkaia_man_jacket_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Jacket 1 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_jacket_2_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_jacket_2/arkaia_man_jacket_2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Jacket 2 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_jacket_2_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_jacket_2/arkaia_man_jacket_2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Jacket 2 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_jacket_2_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_jacket_2/arkaia_man_jacket_2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Jacket 2 · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_jacket_3_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_jacket_3/arkaia_man_jacket_3.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Jacket 3 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_jacket_3_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_jacket_3/arkaia_man_jacket_3.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Jacket 3 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_jacket_3_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_jacket_3/arkaia_man_jacket_3.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Jacket 3 · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_jacket_4_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_jacket_4/arkaia_man_jacket_4.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Jacket 4 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_jacket_4_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_jacket_4/arkaia_man_jacket_4.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Jacket 4 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_jacket_4_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_jacket_4/arkaia_man_jacket_4.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Jacket 4 · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_sk_chr_man_jonin_armor_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_jonin_armor/arkaia_man_jonin_armor.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Sk Chr Man Jonin Armor · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_sk_chr_man_jonin_armor_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_jonin_armor/arkaia_man_jonin_armor.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Sk Chr Man Jonin Armor · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_kiri_academy_chef_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_kiri_academy_chef/arkaia_man_kiri_academy_chef.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Kiri Academy Chef · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_kiri_academy_chef_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_kiri_academy_chef/arkaia_man_kiri_academy_chef.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Kiri Academy Chef · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_kiri_academy_chef_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_kiri_academy_chef/arkaia_man_kiri_academy_chef.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Kiri Academy Chef · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_kiri_academy_chef_s4"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_kiri_academy_chef/arkaia_man_kiri_academy_chef.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Kiri Academy Chef · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_kiri_academy_professor_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_kiri_academy_professor/arkaia_man_kiri_academy_professor.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Kiri Academy Professor · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_kiri_academy_professor_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_kiri_academy_professor/arkaia_man_kiri_academy_professor.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Kiri Academy Professor · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_kiri_academy_professor_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_kiri_academy_professor/arkaia_man_kiri_academy_professor.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Kiri Academy Professor · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_kono_eleve_1_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_kono_eleve_1/arkaia_man_kono_eleve_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Kono Eleve 1 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_kono_eleve_1_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_kono_eleve_1/arkaia_man_kono_eleve_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Kono Eleve 1 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_kono_eleve_1_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_kono_eleve_1/arkaia_man_kono_eleve_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Kono Eleve 1 · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_kono_eleve_1_s4"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_kono_eleve_1/arkaia_man_kono_eleve_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Kono Eleve 1 · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_kono_eleve_1_s5"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_kono_eleve_1/arkaia_man_kono_eleve_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Kono Eleve 1 · Variante 6", ["skin"] = 5, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_kono_eleve_1_s6"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_kono_eleve_1/arkaia_man_kono_eleve_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Kono Eleve 1 · Variante 7", ["skin"] = 6, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_kono_eleve_1_s7"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_kono_eleve_1/arkaia_man_kono_eleve_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Kono Eleve 1 · Variante 8", ["skin"] = 7, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_leathercoat_01_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_leathercoat_01/arkaia_man_leathercoat_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau Cuir 01 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_leathercoat_01_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_leathercoat_01/arkaia_man_leathercoat_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau Cuir 01 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_leathercoat_02_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_leathercoat_02/arkaia_man_leathercoat_02.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Manteau Cuir 02 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_longcoat_01_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_longcoat_01/arkaia_man_longcoat_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Longcoat 01 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_longcoat_03_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_longcoat_03/arkaia_man_longcoat_03.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Long Manteau 03 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_medic_1_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_medic_1/arkaia_man_medic_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Medic 1 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_medic_1_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_medic_1/arkaia_man_medic_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Medic 1 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_medic_1_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_medic_1/arkaia_man_medic_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Medic 1 · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_merchant_01_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_merchant_01/arkaia_man_merchant_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Merchant 01 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_mistvest_01_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_mistvest_01/arkaia_man_mistvest_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Mistvest 01 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_mistvest_01_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_mistvest_01/arkaia_man_mistvest_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Mistvest 01 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_oto_kaguya_chef_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_oto_kaguya_chef/arkaia_man_oto_kaguya_chef.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Oto Kaguya Chef · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_outfit_sr_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_outfit_sr/arkaia_man_outfit_sr.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Outfit Sr · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_outfit_sr_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_outfit_sr/arkaia_man_outfit_sr.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Outfit Sr · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_outfit_sr_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_outfit_sr/arkaia_man_outfit_sr.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Outfit Sr · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_outfit_sr_s4"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_outfit_sr/arkaia_man_outfit_sr.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Outfit Sr · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_outfit_sr_s5"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_outfit_sr/arkaia_man_outfit_sr.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Outfit Sr · Variante 6", ["skin"] = 5, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_overall_07_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_overall_07/arkaia_man_overall_07.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Salopette 07 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_overall_07_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_overall_07/arkaia_man_overall_07.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Salopette 07 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_pnj2_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_pnj2/arkaia_man_pnj2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Pnj2 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_pnj2_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_pnj2/arkaia_man_pnj2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Pnj2 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_pnj3_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_pnj3/arkaia_man_pnj3.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Pnj3 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_pnj3_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_pnj3/arkaia_man_pnj3.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Pnj3 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_pnj3_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_pnj3/arkaia_man_pnj3.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Pnj3 · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_pnj3_s4"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_pnj3/arkaia_man_pnj3.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Pnj3 · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_pnj5_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_pnj5/arkaia_man_pnj5.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Pnj5 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_pnj5_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_pnj5/arkaia_man_pnj5.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Pnj5 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_pnj5_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_pnj5/arkaia_man_pnj5.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Pnj5 · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_robe_07_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_robe_07/arkaia_man_robe_07.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Robe 07 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_robe_07_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_robe_07/arkaia_man_robe_07.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Robe 07 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_robe_07_s3"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_robe_07/arkaia_man_robe_07.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Robe 07 · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_robe_07_s4"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_robe_07/arkaia_man_robe_07.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Robe 07 · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_robe_07_s5"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_robe_07/arkaia_man_robe_07.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Robe 07 · Variante 6", ["skin"] = 5, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_robe_09_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_robe_09/arkaia_man_robe_09.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Robe 09 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_robe_09_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_robe_09/arkaia_man_robe_09.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Robe 09 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_samurai_armor_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_samurai_armor/arkaia_man_samurai_armor.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Samurai Armor · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_samurai_armor_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_samurai_armor/arkaia_man_samurai_armor.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Samurai Armor · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_scientist_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_scientist/arkaia_man_scientist.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Scientist · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_scientist_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_scientist/arkaia_man_scientist.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Scientist · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_scientist_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_scientist/arkaia_man_scientist.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Scientist · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_scientist_s4"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_scientist/arkaia_man_scientist.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Scientist · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_shirt_05_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_shirt_05/arkaia_man_shirt_05.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Chemise 05 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_3e33bef990ae_skin_0"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_shizen/arkaia_man_shizen.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue existante 3e33bef9", ["skin"] = 0, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_skirt_01_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_skirt_01/arkaia_man_skirt_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Jupe 01 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_skirt_01_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_skirt_01/arkaia_man_skirt_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Jupe 01 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_stonevest_02_b_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_stonevest_02_b/arkaia_man_stonevest_02_b.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Gilet Pierre 02B · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_stonevest_02_b_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_stonevest_02_b/arkaia_man_stonevest_02_b.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Gilet Pierre 02B · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_stonevest_02_b_s3"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_stonevest_02_b/arkaia_man_stonevest_02_b.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Gilet Pierre 02B · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_stonevest_02_b_s4"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_stonevest_02_b/arkaia_man_stonevest_02_b.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Gilet Pierre 02B · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_stonevest_02_b_s5"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_stonevest_02_b/arkaia_man_stonevest_02_b.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Gilet Pierre 02B · Variante 6", ["skin"] = 5, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_stonevest_02_b_s6"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_stonevest_02_b/arkaia_man_stonevest_02_b.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Gilet Pierre 02B · Variante 7", ["skin"] = 6, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_strategist_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_strategist/arkaia_man_strategist.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Strategist · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_strategist_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_strategist/arkaia_man_strategist.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Strategist · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_tactic_vest_1_variant_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_tactic_vest_1_variant/arkaia_man_tactic_vest_1_variant.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Tactic Vest 1 Variant · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_tactic_vest_2_variant_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_tactic_vest_2_variant/arkaia_man_tactic_vest_2_variant.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Tactic Vest 2 Variant · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_tactic_vest_2_variant_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_tactic_vest_2_variant/arkaia_man_tactic_vest_2_variant.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Tactic Vest 2 Variant · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_tactic_vest_2_variant_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_tactic_vest_2_variant/arkaia_man_tactic_vest_2_variant.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Tactic Vest 2 Variant · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_tactic_vest_2_variant_mask_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_tactic_vest_2_variant_mask/arkaia_man_tactic_vest_2_variant_mask.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Tactic Vest 2 Variant Mask · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_tactic_vest_2_variant_mask_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_tactic_vest_2_variant_mask/arkaia_man_tactic_vest_2_variant_mask.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Tactic Vest 2 Variant Mask · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_tactic_vest_2_variant_mask_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_tactic_vest_2_variant_mask/arkaia_man_tactic_vest_2_variant_mask.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Tactic Vest 2 Variant Mask · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_tenka_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_tenka/arkaia_man_tenka.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Tenka · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_tournoi_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_tournoi/arkaia_man_tournoi.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Tournoi · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_tournoi_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_tournoi/arkaia_man_tournoi.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Tournoi · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_tournoi_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_tournoi/arkaia_man_tournoi.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Tournoi · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_tournoi_s4"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_tournoi/arkaia_man_tournoi.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Tournoi · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_p_tournoi_s5"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_tournoi/arkaia_man_tournoi.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man P Tournoi · Variante 6", ["skin"] = 5, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_trainer_02_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_trainer_02/arkaia_man_trainer_02.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue Entraîneur 02 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_trainer_02_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_trainer_02/arkaia_man_trainer_02.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue Entraîneur 02 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_trainer_03_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_trainer_03/arkaia_man_trainer_03.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Trainer 03 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_trainer_03_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_trainer_03/arkaia_man_trainer_03.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Trainer 03 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_trainer_03_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_trainer_03/arkaia_man_trainer_03.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Trainer 03 · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_tuxedo_03_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_tuxedo_03/arkaia_man_tuxedo_03.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Smoking 03 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_tuxedo_03_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_tuxedo_03/arkaia_man_tuxedo_03.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Smoking 03 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_uniform_01_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_uniform_01/arkaia_man_uniform_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Uniforme 01 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_uniform_01_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_uniform_01/arkaia_man_uniform_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Uniforme 01 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_uniform_01_s3"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_uniform_01/arkaia_man_uniform_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Uniforme 01 · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_uniform_01_s4"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_uniform_01/arkaia_man_uniform_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Uniforme 01 · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_vagabond_dechiree_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_vagabond_dechiree/arkaia_man_vagabond_dechiree.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Vagabond Dechiree · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_vagabond_dechiree_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_vagabond_dechiree/arkaia_man_vagabond_dechiree.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Vagabond Dechiree · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_vagabond_dechiree_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_vagabond_dechiree/arkaia_man_vagabond_dechiree.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Vagabond Dechiree · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_vagabond_dechiree_s4"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_vagabond_dechiree/arkaia_man_vagabond_dechiree.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Vagabond Dechiree · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_vest_03_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_vest_03/arkaia_man_vest_03.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Gilet 03 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_vest_03_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_vest_03/arkaia_man_vest_03.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Gilet 03 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_vest_03_b_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_vest_03_b/arkaia_man_vest_03_b.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Gilet 03B · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_vest_03_c_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_vest_03_c/arkaia_man_vest_03_c.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Gilet 03C · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_vest_03_c_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_vest_03_c/arkaia_man_vest_03_c.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Gilet 03C · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_vest_06_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_vest_06/arkaia_man_vest_06.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Gilet 06 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_vest_07_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_vest_07/arkaia_man_vest_07.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Gilet 07 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_man_vest_07_m_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_vest_07_2/arkaia_man_vest_07_2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Gilet 07M · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_youthstriker_outfit_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_youthstriker_outfit/arkaia_man_youthstriker_outfit.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Youthstriker Outfit · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_youthstriker_outfit_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_youthstriker_outfit/arkaia_man_youthstriker_outfit.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Youthstriker Outfit · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_youthstriker_outfit_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_youthstriker_outfit/arkaia_man_youthstriker_outfit.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Youthstriker Outfit · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_man_youthstriker_outfit_s4"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_man_youthstriker_outfit/arkaia_man_youthstriker_outfit.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Man Youthstriker Outfit · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_mizukage_tenue_2_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_mizukage_tenue_2/arkaia_mizukage_tenue_2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Mizukage Tenue 2 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_e82302df50ee_skin_0"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit/arkaia_outfit.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue existante e82302df", ["skin"] = 0, ["boutique"] = false}
ArkItemConfig["ark_vetement_54552603e544_skin_0"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_2/arkaia_outfit_2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue existante 54552603", ["skin"] = 0, ["boutique"] = false}
ArkItemConfig["ark_vetement_37b8daf73c58_skin_0"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_3/arkaia_outfit_3.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue existante 37b8daf7", ["skin"] = 0, ["boutique"] = false}
ArkItemConfig["ark_vetement_37b8daf73c58_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_3/arkaia_outfit_3.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue existante 37b8daf7 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_37b8daf73c58_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_3/arkaia_outfit_3.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue existante 37b8daf7 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_b9a7cad1dc75_skin_0"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_5_2/arkaia_outfit_5_2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue existante b9a7cad1", ["skin"] = 0, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_academy_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_academy/arkaia_outfit_academy.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Academy · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_academy_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_academy/arkaia_outfit_academy.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Academy · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_academy_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_academy/arkaia_outfit_academy.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Academy · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_academy_s4"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_academy/arkaia_outfit_academy.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Academy · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_armor_hakai_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_armor_hakai/arkaia_outfit_armor_hakai.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Armor Hakai · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_doctor_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_doctor/arkaia_outfit_doctor.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Doctor · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_doctor_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_doctor/arkaia_outfit_doctor.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Doctor · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_doctor_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_doctor/arkaia_outfit_doctor.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Doctor · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_element_master_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_element_master/arkaia_outfit_element_master.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Element Master · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_element_master_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_element_master/arkaia_outfit_element_master.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Element Master · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_element_master_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_element_master/arkaia_outfit_element_master.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Element Master · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_element_master_s4"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_element_master/arkaia_outfit_element_master.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Element Master · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_element_master_s5"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_element_master/arkaia_outfit_element_master.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Element Master · Variante 6", ["skin"] = 5, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_gaara_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_gaara/arkaia_outfit_gaara.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Gaara · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_itachi_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_itachi/arkaia_outfit_itachi.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Itachi · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_jade_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_jade/arkaia_outfit_jade.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Jade · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_jade_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_jade/arkaia_outfit_jade.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Jade · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_jade_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_jade/arkaia_outfit_jade.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Jade · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_jade_s4"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_jade/arkaia_outfit_jade.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Jade · Variante 5", ["skin"] = 4, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_jade_s5"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_jade/arkaia_outfit_jade.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Jade · Variante 6", ["skin"] = 5, ["boutique"] = false}
ArkItemConfig["ark_vetement_2411950a9bc7_skin_0"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_jash_gardien/arkaia_outfit_jash_gardien.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue existante 2411950a", ["skin"] = 0, ["boutique"] = false}
ArkItemConfig["ark_vetement_2411950a9bc7_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_jash_gardien/arkaia_outfit_jash_gardien.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue existante 2411950a · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_kaguya_member_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_kaguya_member/arkaia_outfit_kaguya_member.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Kaguya Member · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_kimono_1_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_kimono_1/arkaia_outfit_kimono_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Kimono 1 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_kimono_2_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_kimono_2/arkaia_outfit_kimono_2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Kimono 2 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_ninja_altruiste_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_ninja_altruiste/arkaia_outfit_ninja_altruiste.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Ninja Altruiste · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_ninja_altruiste_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_ninja_altruiste/arkaia_outfit_ninja_altruiste.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Ninja Altruiste · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_ninja_impulsif_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_ninja_impulsif/arkaia_outfit_ninja_impulsif.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Ninja Impulsif · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_ninja_reflechi_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_ninja_reflechi/arkaia_outfit_ninja_reflechi.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Ninja Reflechi · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_partner_grizzly_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_partner_3/arkaia_outfit_partner_3.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Partner Grizzly · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_samurai_common_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_samurai_common/arkaia_outfit_samurai_common.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Samurai Common · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_samurai_common_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_samurai_common/arkaia_outfit_samurai_common.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Samurai Common · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_samurai_common_woman_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_samurai_common_woman/arkaia_outfit_samurai_common_woman.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Samurai Common Woman · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_samurai_common_woman_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_samurai_common_woman/arkaia_outfit_samurai_common_woman.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Samurai Common Woman · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_sand_tribal_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_sand_tribal/arkaia_outfit_sand_tribal.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue Police - Suna · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_sand_tribal_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_sand_tribal/arkaia_outfit_sand_tribal.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue Police - Suna · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_sand_tribal_woman_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_sand_tribal_woman/arkaia_outfit_sand_tribal_woman.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue Police Femme - Suna · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_sand_tribal_woman_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_sand_tribal_woman/arkaia_outfit_sand_tribal_woman.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue Police Femme - Suna · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_scientifique_folle_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_scientifique_folle/arkaia_outfit_scientifique_folle.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Scientifique Folle · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_scientifique_fou_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_scientifique_fou/arkaia_outfit_scientifique_fou.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Scientifique Fou · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_senju_chef_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_senju_chef/arkaia_outfit_senju_chef.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Senju Chef · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_tournoi_tkj_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_tournoi_2/arkaia_outfit_tournoi_2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Tournoi Tkj · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_outfit_tournoi_tkj_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_outfit_tournoi_2/arkaia_outfit_tournoi_2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Outfit Tournoi Tkj · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_m_samourai_tkj_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_samourai/arkaia_samourai.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 M Samourai Tkj · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_sandvest_00_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_sandvest_00/arkaia_sandvest_00.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue Chunin Militaire - Suna · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_sandvest_00_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_sandvest_00/arkaia_sandvest_00.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue Chunin Militaire - Suna · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_w_taijutsuka_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_taijutsuka/arkaia_taijutsuka.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 W Taijutsuka · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_w_taijutsuka_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_taijutsuka/arkaia_taijutsuka.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 W Taijutsuka · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_w_taijutsuka_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_taijutsuka/arkaia_taijutsuka.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 W Taijutsuka · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_88d8df6d95d1_skin_0"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_tenue/arkaia_tenue.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue existante 88d8df6d", ["skin"] = 0, ["boutique"] = false}
ArkItemConfig["ark_vetement_52fcb3129af2_skin_0"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_tenuesuna/arkaia_tenuesuna.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue Genin Détente - Suna", ["skin"] = 0, ["boutique"] = false}
ArkItemConfig["ark_vetement_woman_anbublackops_02_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_anbublackops_02/arkaia_woman_anbublackops_02.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Vêtement ANBU Black Ops Femme 02 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_woman_armor_2_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_armor_2/arkaia_woman_armor_2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Woman Armor 2 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_woman_armor_2_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_armor_2/arkaia_woman_armor_2.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Woman Armor 2 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_woman_common_1_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_common_1/arkaia_woman_common_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Woman Common 1 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_woman_common_1_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_common_1/arkaia_woman_common_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Woman Common 1 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_woman_examiner_outfit_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_examiner_outfit/arkaia_woman_examiner_outfit.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Woman Examiner Outfit · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_woman_examiner_outfit_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_examiner_outfit/arkaia_woman_examiner_outfit.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Woman Examiner Outfit · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_woman_examiner_outfit_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_examiner_outfit/arkaia_woman_examiner_outfit.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Woman Examiner Outfit · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_woman_guerriere_ronin_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_guerriere_ronin/arkaia_woman_guerriere_ronin.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Woman Guerriere Ronin · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_woman_guerriere_ronin_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_guerriere_ronin/arkaia_woman_guerriere_ronin.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Woman Guerriere Ronin · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_woman_medic_1_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_medic_1/arkaia_woman_medic_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Woman Medic 1 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_woman_medic_1_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_medic_1/arkaia_woman_medic_1.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Woman Medic 1 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_woman_overall_08_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_overall_08/arkaia_woman_overall_08.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Salopette Femme 08 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_woman_overall_08_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_overall_08/arkaia_woman_overall_08.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Salopette Femme 08 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_woman_robe_09_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_robe_09/arkaia_woman_robe_09.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Robe Femme 09 · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_woman_robe_09_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_robe_09/arkaia_woman_robe_09.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Robe Femme 09 · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_woman_sailor_s1"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_sailor/arkaia_woman_sailor.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Uniforme Marin Femme · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_woman_sailor_s2"] = {["equipable"] = "vetement", ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_sailor/arkaia_woman_sailor.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Uniforme Marin Femme · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_sandvest_00_woman_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_sandvest_01/arkaia_woman_sandvest_01.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue Chunin Militaire Woman - Suna · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_woman_scientist_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_scientist/arkaia_woman_scientist.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Woman Scientist · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_woman_scientist_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_scientist/arkaia_woman_scientist.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Woman Scientist · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_sk_chr_woman_skirt_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_skirt/arkaia_woman_skirt.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Sk Chr Woman Skirt · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_sk_chr_woman_skirt_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_skirt/arkaia_woman_skirt.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Sk Chr Woman Skirt · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_sk_chr_woman_skirt_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_skirt/arkaia_woman_skirt.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Sk Chr Woman Skirt · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_woman_tactic_vest_tkj_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_tactic_vest/arkaia_woman_tactic_vest.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Woman Tactic Vest Tkj · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_woman_tactic_vest_tkj_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_tactic_vest/arkaia_woman_tactic_vest.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Woman Tactic Vest Tkj · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_woman_tactic_vest_tkj_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_tactic_vest/arkaia_woman_tactic_vest.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Woman Tactic Vest Tkj · Variante 4", ["skin"] = 3, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_woman_tactic_vest_tkj_mask_s1"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_tactic_vest_mask/arkaia_woman_tactic_vest_mask.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Woman Tactic Vest Tkj Mask · Variante 2", ["skin"] = 1, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_woman_tactic_vest_tkj_mask_s2"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_tactic_vest_mask/arkaia_woman_tactic_vest_mask.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Woman Tactic Vest Tkj Mask · Variante 3", ["skin"] = 2, ["boutique"] = false}
ArkItemConfig["ark_vetement_v3_woman_tactic_vest_tkj_mask_s3"] = {["equipable"] = "vetement", ["isV3"] = true, ["stackable"] = false, ["consommable"] = false, ["stats"] = {}, ["model"] = "models/slayn/arkaia/arkaia_woman_tactic_vest_mask/arkaia_woman_tactic_vest_mask.mdl", ["description"] = "Un vêtement.", ["weight"] = 3, ["rarity"] = "commun", ["name"] = "Tenue V3 Woman Tactic Vest Tkj Mask · Variante 4", ["skin"] = 3, ["boutique"] = false}
-- END ARKAIA TENUE SKINS

-- Tenue d'élite de Kiri : prix et disponibilité gérés depuis la boutique web.
ArkItemConfig["ark_vetement_kiri_elite"] = {
    name = "Tenue d'élite de Kiri", description = "Une tenue d'élite de Kiri avec capuche, écharpe et épaulettes.",
    model = "models/slayn/arkaia/arkaia_tenue_kiri_elite/arkaia_tenue_kiri_elite.mdl", skin = 0,
    equipable = "vetement", isV3 = true, rarity = "commun", weight = 3,
    stackable = false, consommable = false, stats = {},
    boutique = false, webCollection = true,
}

-- Tenue de la Marée de Jade : prix et disponibilité gérés depuis la boutique web.
ArkItemConfig["ark_vetement_maree_jade"] = {
    name = "Tenue de la Marée de Jade",
    description = "Une tenue masculine de jade et de bleu profond, ornée de dragons dorés et de drapés articulés.",
    model = "models/slayn/arkaia/arkaia_maree_jade/arkaia_maree_jade.mdl", skin = 0,
    equipable = "vetement", rarity = "commun", weight = 3,
    stackable = false, consommable = false, stats = {},
    boutique = false, webCollection = true,
}

-- Tenue de Byakuya : vente et affectations PNJ gerees depuis le catalogue web.
ArkItemConfig["ark_vetement_byakuya"] = {
    name = "Tenue de Byakuya",
    description = "Un kimono noir a larges manches, noue d'une ceinture blanche.",
    model = "models/arkaia/byakuya/byakuya.mdl", skin = 0,
    equipable = "vetement", rarity = "commun", weight = 3,
    stackable = false, consommable = false, stats = {},
    boutique = false, webCollection = true,
}

-- Tenues d'Escanor : vente et affectations PNJ gerees depuis le catalogue web.
ArkItemConfig["ark_vetement_escanor_armure"] = {
    name = "Armure d'Escanor",
    description = "Une armure inspiree d'Escanor.",
    model = "models/arkaia/escanor/armure.mdl", skin = 0,
    equipable = "vetement", rarity = "commun", weight = 3,
    stackable = false, consommable = false, stats = {},
    boutique = false, webCollection = true,
}

ArkItemConfig["ark_vetement_escanor"] = {
    name = "Tenue d'Escanor",
    description = "Une tenue inspiree d'Escanor.",
    model = "models/arkaia/escanor/tenue.mdl", skin = 0,
    equipable = "vetement", rarity = "commun", weight = 3,
    stackable = false, consommable = false, stats = {},
    boutique = false, webCollection = true,
}

-- Manteau Lune : vente et affectations PNJ gerees depuis le catalogue web.
ArkItemConfig["ark_vetement_manteau_lune"] = {
    name = "Manteau Lune",
    description = "Un long manteau noir orné de nuages rouges et de croissants de lune.",
    model = "models/slayn/arkaia/arkaia_tenue_manteau_lune/arkaia_tenue_manteau_lune.mdl", skin = 0,
    equipable = "vetement", rarity = "commun", weight = 3,
    stackable = false, consommable = false, stats = {},
    boutique = false, webCollection = true,
}

-- Manteau Lune numerote (Nukenin) : skin N = embleme n°N (le modele n'avait qu'un skin, les
-- emblemes etaient des bodygroups, que les fiches ne savent pas porter). Texture n°2 (luxure) ajoutee
-- le 09/12 au skin 2 ; pas de n°8.
ArkItemConfig["ark_vetement_manteau_lune_s2"] = {
    name = "Manteau Lune n°2",
    description = "Un long manteau noir orné de nuages rouges et de croissants de lune, marqué du numéro 2.",
    model = "models/slayn/arkaia/arkaia_tenue_manteau_lune/arkaia_tenue_manteau_lune.mdl", skin = 2,
    equipable = "vetement", rarity = "commun", weight = 3,
    stackable = false, consommable = false, stats = {},
    boutique = false,
}
ArkItemConfig["ark_vetement_manteau_lune_s3"] = {
    name = "Manteau Lune n°3",
    description = "Un long manteau noir orné de nuages rouges et de croissants de lune, marqué du numéro 3.",
    model = "models/slayn/arkaia/arkaia_tenue_manteau_lune/arkaia_tenue_manteau_lune.mdl", skin = 3,
    equipable = "vetement", rarity = "commun", weight = 3,
    stackable = false, consommable = false, stats = {},
    boutique = false,
}
ArkItemConfig["ark_vetement_manteau_lune_s4"] = {
    name = "Manteau Lune n°4",
    description = "Un long manteau noir orné de nuages rouges et de croissants de lune, marqué du numéro 4.",
    model = "models/slayn/arkaia/arkaia_tenue_manteau_lune/arkaia_tenue_manteau_lune.mdl", skin = 4,
    equipable = "vetement", rarity = "commun", weight = 3,
    stackable = false, consommable = false, stats = {},
    boutique = false,
}
ArkItemConfig["ark_vetement_manteau_lune_s5"] = {
    name = "Manteau Lune n°5",
    description = "Un long manteau noir orné de nuages rouges et de croissants de lune, marqué du numéro 5.",
    model = "models/slayn/arkaia/arkaia_tenue_manteau_lune/arkaia_tenue_manteau_lune.mdl", skin = 5,
    equipable = "vetement", rarity = "commun", weight = 3,
    stackable = false, consommable = false, stats = {},
    boutique = false,
}
ArkItemConfig["ark_vetement_manteau_lune_s6"] = {
    name = "Manteau Lune n°6",
    description = "Un long manteau noir orné de nuages rouges et de croissants de lune, marqué du numéro 6.",
    model = "models/slayn/arkaia/arkaia_tenue_manteau_lune/arkaia_tenue_manteau_lune.mdl", skin = 6,
    equipable = "vetement", rarity = "commun", weight = 3,
    stackable = false, consommable = false, stats = {},
    boutique = false,
}
ArkItemConfig["ark_vetement_manteau_lune_s7"] = {
    name = "Manteau Lune n°7",
    description = "Un long manteau noir orné de nuages rouges et de croissants de lune, marqué du numéro 7.",
    model = "models/slayn/arkaia/arkaia_tenue_manteau_lune/arkaia_tenue_manteau_lune.mdl", skin = 7,
    equipable = "vetement", rarity = "commun", weight = 3,
    stackable = false, consommable = false, stats = {},
    boutique = false,
}

-- Tenue d'avocat et de juge du tribunal de Konoha (22/12/2026). Pas en vente :
-- le staff la remet (giveitem) aux joueurs recus avocats ou juges en RP.
-- Skin 0 = robe d'avocat (noire), skin 1 = robe de juge (rouge du tribunal).
ArkItemConfig["ark_vetement_tenue_avocat"] = {
    name = "Robe d'avocat", description = "Robe noire des avocats du tribunal de Konoha : rabat blanc au col, épitoge à hermine sur l'épaule gauche, colonne de boutons et larges revers aux manches.",
    model = "models/slayn/arkaia/arkaia_tenue_avocat/arkaia_tenue_avocat.mdl", skin = 0,
    equipable = "vetement", rarity = "commun", weight = 3,
    stackable = false, consommable = false, stats = {},
    boutique = false,
}

ArkItemConfig["ark_vetement_tenue_avocat_s1"] = {
    name = "Robe de juge", description = "Robe rouge des juges du tribunal de Konoha : rabat blanc au col, épitoge noire à hermine sur l'épaule gauche et revers noirs aux manches.",
    model = "models/slayn/arkaia/arkaia_tenue_avocat/arkaia_tenue_avocat.mdl", skin = 1,
    equipable = "vetement", rarity = "commun", weight = 3,
    stackable = false, consommable = false, stats = {},
    boutique = false,
}

-- Tenue de detenu de la prison de Konoha (23/12/2026). Pas en vente :
-- le staff la remet (giveitem) aux joueurs incarceres en RP.
-- Skin 0 = rayee noir et blanc, skin 1 = orange ; matricule 4127 poitrine et dos.
ArkItemConfig["ark_vetement_tenue_prison"] = {
    name = "Tenue de détenu", description = "Tenue des détenus de la prison de Konoha : chemise ample et pantalon droit rayés noir et blanc, matricule 4127 cousu sur la poitrine et dans le dos.",
    model = "models/slayn/arkaia/arkaia_tenue_prison/arkaia_tenue_prison.mdl", skin = 0,
    equipable = "vetement", rarity = "commun", weight = 3,
    stackable = false, consommable = false, stats = {},
    boutique = false,
}

ArkItemConfig["ark_vetement_tenue_prison_s1"] = {
    name = "Tenue de détenu (orange)", description = "Tenue orange des détenus de la prison de Konoha : chemise ample et pantalon droit, matricule 4127 cousu sur la poitrine et dans le dos.",
    model = "models/slayn/arkaia/arkaia_tenue_prison/arkaia_tenue_prison.mdl", skin = 1,
    equipable = "vetement", rarity = "commun", weight = 3,
    stackable = false, consommable = false, stats = {},
    boutique = false,
}

-- Tunique du Soleil violet (26/12/2026), demande de Slayn. Pas en vente : remise par le staff (giveitem).
-- Tissu qui bouge : os de tissu dans le modele (declencheurs + jigglebones), aucun Lua. Coupe femme automatique.
ArkItemConfig["ark_vetement_tenue_soleil"] = {
    name = "Tunique du Soleil violet", description = "Longue tunique blanc cassé fendue sur les côtés, brodée d'un grand soleil violet et or sur le ventre et dans le dos : col montant brodé, larges manches, galons violets et or, pantalon ample et chaussures à brides.",
    model = "models/slayn/arkaia/arkaia_tenue_soleil/arkaia_tenue_soleil.mdl", skin = 0,
    equipable = "vetement", rarity = "commun", weight = 3,
    stackable = false, consommable = false, stats = {},
    boutique = false,
}

-- Rechargement : les fiches de ce fichier viennent d'etre reecrites avec
-- leurs valeurs d'origine. Les noms de la boutique et les variantes de skins
-- se reposent sur ce signal. Au premier chargement, ark_img_sv.lua le lance
-- deja apres l'include : on ne le double pas.
if RECHARGEMENT and hook and hook.Run then hook.Run("ARK_ItemConfigLoaded") end
ARK_ITEMS_FICHES_POSEES = true

