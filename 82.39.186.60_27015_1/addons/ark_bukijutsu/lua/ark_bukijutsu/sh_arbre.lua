-- oink.industries
-- lua source: addons/ark_bukijutsu/lua/ark_bukijutsu/sh_arbre.lua
-- ark_bukijutsu/sh_arbre.lua : arbre du BUKIJUTSU, troisieme art de combat (ARK_ART.BUKIJUTSU), a cote du Taijutsu et du
-- Kenjutsu. Cinq techniques chainees D -> C -> B -> A -> S, cinq niveaux chacune.
--
-- Rangement : les niveaux appris vivent dans la table du Kenjutsu (ark_kenjutsu, ply.Ark_KenJutsus), comme ceux du
-- Kenjutsu Expert : chargement, synchro, possession a la barre et personnage d'equilibrage viennent avec. L'apprentissage
-- passe par Ark_KenJutsuUpgrade (sv_kenjutsu_handler.lua), qui reconnait l'arbre et reserve l'art Bukijutsu.
--
-- Valeurs PROVISOIRES, a l'echelle des techniques Tai / Ken de meme rang ; elles se reglent au panneau d'equilibrage
-- (categorie « Bukijutsu »). damage = degats d'une arme ; damage_max = degats au plus par cible et par lancer.
-- Champs hors niveaux : sort = rang du kit (ARK_BUKIJUTSU.SORTS), verrou = duree du geste (s) : aucun autre sort de
-- Bukijutsu ne part pendant ce temps.
AddCSLuaFile()

BUKIJUTSU_TREE = BUKIJUTSU_TREE or {}
local T = BUKIJUTSU_TREE

T["buki_d"] = {
    name = "Salve du rouleau",
    rank = "D",
    max_level = 5,
    skill_point_cost = 1,
    category = "Bukijutsu",
    art_combat = "bukijutsu",
    icon = "ark_arts_hd/buki_d",
    prereq_jutsu = nil,
    prereq_grade = "genin",
    sort = "d",
    verrou = 1.5,
    levels = {
        [1] = { description = "Le rouleau s'ouvre et lâche trois salves de kunai droit devant.", chakra_cost = 15, cooldown = 18, damage = 5, damage_max = 50 },
        [2] = { description = "Le rouleau s'ouvre et lâche trois salves de kunai droit devant.", chakra_cost = 16, cooldown = 17, damage = 6, damage_max = 60 },
        [3] = { description = "Le rouleau s'ouvre et lâche trois salves de kunai droit devant.", chakra_cost = 17, cooldown = 16, damage = 7, damage_max = 70 },
        [4] = { description = "Le rouleau s'ouvre et lâche trois salves de kunai droit devant.", chakra_cost = 18, cooldown = 15, damage = 8, damage_max = 80 },
        [5] = { description = "Maîtrise du rouleau : trois salves serrées, plus meurtrières.", chakra_cost = 20, cooldown = 14, damage = 9, damage_max = 90 },
    },
}

T["buki_c"] = {
    name = "Lame aux mille coups",
    rank = "C",
    max_level = 5,
    skill_point_cost = 1,
    category = "Bukijutsu",
    art_combat = "bukijutsu",
    icon = "ark_arts_hd/buki_c",
    prereq_jutsu = "buki_d",
    prereq_grade = "chunin",
    sort = "c",
    verrou = 1.9,
    levels = {
        [1] = { description = "Un tour sur soi, rouleau tendu : une volée d'armes part en éventail.", chakra_cost = 20, cooldown = 22, damage = 6, damage_max = 60 },
        [2] = { description = "Un tour sur soi, rouleau tendu : une volée d'armes part en éventail.", chakra_cost = 22, cooldown = 21, damage = 7, damage_max = 72 },
        [3] = { description = "Un tour sur soi, rouleau tendu : une volée d'armes part en éventail.", chakra_cost = 24, cooldown = 20, damage = 8, damage_max = 84 },
        [4] = { description = "Un tour sur soi, rouleau tendu : une volée d'armes part en éventail.", chakra_cost = 26, cooldown = 19, damage = 9, damage_max = 96 },
        [5] = { description = "Maîtrise de la volée : chaque arme frappe plus fort.", chakra_cost = 28, cooldown = 18, damage = 10, damage_max = 110 },
    },
}

T["buki_b"] = {
    name = "Écrasement d'acier",
    rank = "B",
    max_level = 5,
    skill_point_cost = 1,
    category = "Bukijutsu",
    art_combat = "bukijutsu",
    icon = "ark_arts_hd/buki_b",
    prereq_jutsu = "buki_c",
    prereq_grade = "tokubetsu_jonin",
    sort = "b",
    verrou = 4.1,
    levels = {
        [1] = { description = "Une boule de fer géante sort du rouleau et écrase la zone visée ; l'onde renverse autour.", chakra_cost = 30, cooldown = 30, damage = 80, damage_wave = 45, damage_max = 90 },
        [2] = { description = "Une boule de fer géante sort du rouleau et écrase la zone visée ; l'onde renverse autour.", chakra_cost = 32, cooldown = 28, damage = 90, damage_wave = 50, damage_max = 100 },
        [3] = { description = "Une boule de fer géante sort du rouleau et écrase la zone visée ; l'onde renverse autour.", chakra_cost = 35, cooldown = 27, damage = 100, damage_wave = 55, damage_max = 112 },
        [4] = { description = "Une boule de fer géante sort du rouleau et écrase la zone visée ; l'onde renverse autour.", chakra_cost = 37, cooldown = 25, damage = 115, damage_wave = 62, damage_max = 125 },
        [5] = { description = "Maîtrise de la boule de fer : écrasement et onde plus lourds.", chakra_cost = 40, cooldown = 24, damage = 130, damage_wave = 70, damage_max = 140 },
    },
}

T["buki_a"] = {
    name = "Lames ascendantes",
    rank = "A",
    max_level = 5,
    skill_point_cost = 1,
    category = "Bukijutsu",
    art_combat = "bukijutsu",
    icon = "ark_arts_hd/buki_a",
    prereq_jutsu = "buki_b",
    prereq_grade = "jonin",
    sort = "a",
    verrou = 4.5,
    levels = {
        [1] = { description = "Des centaines d'armes encerclent la zone, soulèvent les ennemis très haut puis les écrasent au sol.", chakra_cost = 40, cooldown = 40, damage = 30, damage_air = 20, damage_final = 90, damage_wave = 20, damage_max = 160 },
        [2] = { description = "Des centaines d'armes encerclent la zone, soulèvent les ennemis très haut puis les écrasent au sol.", chakra_cost = 44, cooldown = 38, damage = 34, damage_air = 22, damage_final = 105, damage_wave = 22, damage_max = 180 },
        [3] = { description = "Des centaines d'armes encerclent la zone, soulèvent les ennemis très haut puis les écrasent au sol.", chakra_cost = 47, cooldown = 36, damage = 38, damage_air = 25, damage_final = 120, damage_wave = 25, damage_max = 200 },
        [4] = { description = "Des centaines d'armes encerclent la zone, soulèvent les ennemis très haut puis les écrasent au sol.", chakra_cost = 51, cooldown = 34, damage = 41, damage_air = 27, damage_final = 135, damage_wave = 27, damage_max = 220 },
        [5] = { description = "Maîtrise des lames : la chute écrase tout ce qu'elles ont emporté.", chakra_cost = 55, cooldown = 32, damage = 45, damage_air = 30, damage_final = 150, damage_wave = 30, damage_max = 240 },
    },
}

T["buki_s"] = {
    name = "Ciel d'acier",
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Bukijutsu",
    art_combat = "bukijutsu",
    icon = "ark_arts_hd/buki_s",
    prereq_jutsu = "buki_a",
    prereq_grade = "jonin",
    sort = "s",
    verrou = 2.0,
    levels = {
        [1] = { description = "Le rouleau dessine une arche au-dessus de la zone et y déverse une pluie continue de kunai.", chakra_cost = 60, cooldown = 75, damage = 10, damage_max = 200 },
        [2] = { description = "Le rouleau dessine une arche au-dessus de la zone et y déverse une pluie continue de kunai.", chakra_cost = 65, cooldown = 71, damage = 11, damage_max = 220 },
        [3] = { description = "Le rouleau dessine une arche au-dessus de la zone et y déverse une pluie continue de kunai.", chakra_cost = 70, cooldown = 67, damage = 12, damage_max = 240 },
        [4] = { description = "Le rouleau dessine une arche au-dessus de la zone et y déverse une pluie continue de kunai.", chakra_cost = 75, cooldown = 64, damage = 13, damage_max = 260 },
        [5] = { description = "Maîtrise du ciel d'acier : la pluie la plus dense et la plus lourde.", chakra_cost = 80, cooldown = 60, damage = 14, damage_max = 280 },
    },
}

-- Ordre d'affichage (menu Personnage, panneau) : D, C, B, A, S
ARK_BUKIJUTSU_ORDRE = { "buki_d", "buki_c", "buki_b", "buki_a", "buki_s" }

-- 12/12 : art d'armes, jamais de signes ajoutes (comme taijutsu et kenjutsu : ark_mudras/sv_signes_partout.lua, d.sans_signes)
for _, k in ipairs(ARK_BUKIJUTSU_ORDRE) do T[k].sans_signes = true end

if ARK_EQ and ARK_EQ.RegisterTree and not (ARK_EQ._ArbresEnregistres and ARK_EQ._ArbresEnregistres[T]) then
    ARK_EQ.RegisterTree("Bukijutsu", T, "bukijutsu_tech")
end

