-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_doton/sh_doton_rangs.lua
-- Rangs, grades et couts du kit Doton (prototype local, 05/11/2026) : format Arkaia (rank, prereq_grade, max_level, skill_point_cost,
-- levels[].chakra_cost / cooldown), meme grille que D:\ss_ermite\RANGS_GRADES_ERMITE.md.
-- *** TOUTES LES VALEURS DE JEU SONT PROVISOIRES *** (decision Core 05/11 : aucune valeur n'est fixee pour le Doton ; ce sont les valeurs de la
-- grille des autres kits, rang D niveau 1 -> 5, reprises telles quelles, sans equilibrage supplementaire) :
--   D : degats 100 | zone 150 u | duree ~6 s | chakra 35 -> 45 | recharge 25 -> 18 s
-- A decider par l'user : degats, zone d'impact, chakra, recharge, touche, niveaux, grade requis.

ARK_DOTON_RANGS = ARK_DOTON_RANGS or {}
ARK_DOTON_RANGS["garde"] = {
    name = "Doton : Garde de pierre",
    kit = "doton",
    rank = "D",
    prereq_grade = "genin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Doton",
    provisoire = true,                                   -- PROVISOIRE : valeurs de la grille D des autres kits
    -- cible niveau 1 : degats totaux (1 cible), zone (u), duree de l'effet (s)
    puissance = { degats = 100, zone = 150, duree = 2.3 },
    -- APPLIQUE dans techniques/garde.lua : 5 rochers d'Onoki (donnees du jeu), une seule touche de degats par cible et par cast,
    -- zone d'impact (adaptation AOE, PROVISOIRE), sans recul, reaction de chute du jeu sur la victime.
    levels = {
        [1] = { chakra_cost = 35, cooldown = 25, chakra = 35, recharge = 25, degats = 100 },
        [2] = { chakra_cost = 38, cooldown = 23, chakra = 38, recharge = 23, degats = 110 },
        [3] = { chakra_cost = 40, cooldown = 22, chakra = 40, recharge = 22, degats = 120 },
        [4] = { chakra_cost = 42, cooldown = 20, chakra = 42, recharge = 20, degats = 130 },
        [5] = { chakra_cost = 45, cooldown = 18, chakra = 45, recharge = 18, degats = 140 },
    },
}

