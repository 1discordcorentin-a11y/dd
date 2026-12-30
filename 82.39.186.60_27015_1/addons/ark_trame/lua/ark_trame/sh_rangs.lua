-- oink.industries
-- lua source: addons/ark_trame/lua/ark_trame/sh_rangs.lua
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

ARK_MATATABI_RANGS = ARK_MATATABI_RANGS or {}
ARK_MATATABI_RANGS["souris"] = {
    name = "Yugito : souris de feu bleu",
    kit = "matatabi",
    rank = "D",
    prereq_grade = "genin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Matatabi",

    puissance = { degats = 100, zone = 150, duree = 2.7 },

    levels = {
        [1] = { chakra_cost = 35, cooldown = 25, chakra = 35, recharge = 25, degats = 100 },
        [2] = { chakra_cost = 38, cooldown = 23, chakra = 38, recharge = 23, degats = 110 },
        [3] = { chakra_cost = 40, cooldown = 22, chakra = 40, recharge = 22, degats = 120 },
        [4] = { chakra_cost = 42, cooldown = 20, chakra = 42, recharge = 20, degats = 130 },
        [5] = { chakra_cost = 45, cooldown = 18, chakra = 45, recharge = 18, degats = 140 },
    },
}

ARK_MATATABI_RANGS["queue_chakra"] = {
    name = "Yugito : queue de chakra",
    kit = "matatabi",
    rank = "C",
    prereq_grade = "genin_confirme",
    max_level = 5,
    skill_point_cost = 1,
    category = "Matatabi",

    puissance = { degats = 150, zone = 68, duree = 1.3 },

    levels = {
        [1] = { chakra_cost = 60, cooldown = 35, chakra = 60, recharge = 35, degats = 150 },
        [2] = { chakra_cost = 64, cooldown = 33, chakra = 64, recharge = 33, degats = 165 },
        [3] = { chakra_cost = 68, cooldown = 31, chakra = 68, recharge = 31, degats = 180 },
        [4] = { chakra_cost = 71, cooldown = 29, chakra = 71, recharge = 29, degats = 195 },
        [5] = { chakra_cost = 75, cooldown = 27, chakra = 75, recharge = 27, degats = 210 },
    },
}
ARK_MATATABI_RANGS["assaut"] = {
    name = "Yugito : assaut du chat",
    kit = "matatabi",
    rank = "B",
    prereq_grade = "chunin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Matatabi",

    puissance = { degats = 300, zone = 90, duree = 3.7 },

    levels = {
        [1] = { chakra_cost = 125, cooldown = 80, chakra = 125, recharge = 80, degats = 300 },
        [2] = { chakra_cost = 131, cooldown = 76, chakra = 131, recharge = 76, degats = 330 },
        [3] = { chakra_cost = 137, cooldown = 72, chakra = 137, recharge = 72, degats = 360 },
        [4] = { chakra_cost = 144, cooldown = 69, chakra = 144, recharge = 69, degats = 390 },
        [5] = { chakra_cost = 150, cooldown = 65, chakra = 150, recharge = 65, degats = 420 },
    },
}
ARK_MATATABI_RANGS["nibi"] = {
    name = "Yugito : forme du Nibi (pilotable)",
    kit = "matatabi",
    rank = "S",
    prereq_grade = "jonin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Matatabi",

    puissance = { degats = 450, zone = 600, duree = 25 },

    levels = {
        [1] = { chakra_cost = 160, cooldown = 120, chakra = 160, recharge = 120, degats = 450 },
        [2] = { chakra_cost = 167, cooldown = 115, chakra = 167, recharge = 115, degats = 495 },
        [3] = { chakra_cost = 175, cooldown = 110, chakra = 175, recharge = 110, degats = 540 },
        [4] = { chakra_cost = 182, cooldown = 105, chakra = 182, recharge = 105, degats = 585 },
        [5] = { chakra_cost = 190, cooldown = 100, chakra = 190, recharge = 100, degats = 630 },
    },
}

ARK_MATATABI_RANGS_ALIAS = ARK_MATATABI_RANGS_ALIAS or {}
ARK_MATATABI_RANGS_ALIAS["griffe"] = "queue_chakra"

ARK_MATATABI_RANGS["chute_ecrasante"] = {
    name = "Yugito : chute ecrasante (mini-Nibi)",
    kit = "matatabi",
    rank = "A",
    prereq_grade = "tokubetsu_jonin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Matatabi",

    puissance = { degats = 260, zone = 181, duree = 1.9 },
    levels = {
        [1] = { chakra_cost = 125, cooldown = 80, chakra = 125, recharge = 80, degats = 260 },
        [2] = { chakra_cost = 131, cooldown = 76, chakra = 131, recharge = 76, degats = 286 },
        [3] = { chakra_cost = 137, cooldown = 72, chakra = 137, recharge = 72, degats = 312 },
        [4] = { chakra_cost = 144, cooldown = 69, chakra = 144, recharge = 69, degats = 338 },
        [5] = { chakra_cost = 150, cooldown = 65, chakra = 150, recharge = 65, degats = 364 },
    },
}

