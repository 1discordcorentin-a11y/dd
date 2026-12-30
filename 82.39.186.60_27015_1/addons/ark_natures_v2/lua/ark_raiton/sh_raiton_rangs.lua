-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_raiton/sh_raiton_rangs.lua
-- Rangs, grades et couts du kit Raiton (prototype local, 06/11/2026) : format Arkaia, meme grille que D:\ss_ermite\RANGS_GRADES_ERMITE.md.
-- *** TOUTES LES VALEURS DE JEU SONT PROVISOIRES *** : aucune valeur n'est fixee pour le Raiton ; grille des autres kits, reprise telle quelle.
--   D : degats 100 | zone 150 u | chakra 35 -> 45 | recharge 25 -> 18 s

ARK_RAITON_RANGS = ARK_RAITON_RANGS or {}
ARK_RAITON_RANGS["filet"] = {
    name = "Raiton : Filet électrique",
    kit = "raiton",
    rank = "D",
    prereq_grade = "genin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Raiton",
    provisoire = true,
    puissance = { degats = 100, zone = 150 },
    levels = {
        [1] = { chakra_cost = 35, cooldown = 25, chakra = 35, recharge = 25, degats = 100 },
        [2] = { chakra_cost = 38, cooldown = 23, chakra = 38, recharge = 23, degats = 110 },
        [3] = { chakra_cost = 40, cooldown = 22, chakra = 40, recharge = 22, degats = 120 },
        [4] = { chakra_cost = 42, cooldown = 20, chakra = 42, recharge = 20, degats = 130 },
        [5] = { chakra_cost = 45, cooldown = 18, chakra = 45, recharge = 18, degats = 140 },
    },
}

