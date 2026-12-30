-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/sh_kenjutsu_config.lua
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

KENJUTSU_TREE = KENJUTSU_TREE or {}

ARK_KENJUTSU_RANK_ORDER = { E = 1, D = 2, C = 3, B = 4, S = 5 }

function ARK_KenjutsuRankSortIndex(rank)
    return ARK_KENJUTSU_RANK_ORDER[string.upper(tostring(rank or ""))] or 99
end

ARK_KENJUTSU_SOUNDS = {
    hit = {
        "slayn/arkaia/arkaia_taijutsu/hit_1.mp3",
        "slayn/arkaia/arkaia_taijutsu/hit_2.mp3",
        "slayn/arkaia/arkaia_taijutsu/hit_3.mp3"
    },
    miss = {
        "slayn/arkaia/arkaia_taijutsu/miss_1.mp3",
        "slayn/arkaia/arkaia_taijutsu/miss_2.mp3",
        "slayn/arkaia/arkaia_taijutsu/miss_3.mp3"
    }
}






KENJUTSU_TREE["kenjutsu_01"] = {
    name = "Triple Entaille",
    rank = "E",
    max_level = 5,   -- 18/12 : 5 niveaux (regle du 08/12) ; niveaux 4-5 = niveau 3 en jeu, en attendant le panel
    skill_point_cost = 1,
    category = "Kenjutsu",
    icon = "ark_arts_hd/kenjutsu_01",
    anim = "ark_ken_percee",
    prereq_jutsu = nil,
    prereq_grade = "genin",

    levels = {
        [1] = { description = "Trois coupes de chakra projetées devant soi, sans dash.", stamina_cost = 10, cooldown = 50, damage = 50, dash_dist = 500, stun_duration = 1.0, range = 90 },
        [2] = { description = "Trois coupes de chakra projetées devant soi, sans dash.", stamina_cost = 15, cooldown = 45, damage = 70, dash_dist = 550, stun_duration = 1.0, range = 95 },
        [3] = { description = "Trois coupes de chakra projetées devant soi, sans dash.", stamina_cost = 20, cooldown = 40, damage = 100, dash_dist = 650, stun_duration = 1.0, range = 100 },
        [4] = { description = "Trois coupes de chakra projetées devant soi, sans dash.", stamina_cost = 20, cooldown = 25, damage = 280, dash_dist = 650, stun_duration = 0, range = 200 },
        [5] = { description = "Trois coupes de chakra projetées devant soi, sans dash.", stamina_cost = 20, cooldown = 25, damage = 280, dash_dist = 650, stun_duration = 0, range = 200 },
    }
}

KENJUTSU_TREE["kenjutsu_02"] = {
    name = "Percée du Faucon",
    rank = "D",
    max_level = 5,   -- 18/12 : 5 niveaux (regle du 08/12) ; niveaux 4-5 = niveau 3 en jeu, en attendant le panel
    skill_point_cost = 1,
    category = "Kenjutsu",
    icon = "ark_arts_hd/kenjutsu_02",
    anim = "ark_ken_rite",
    prereq_jutsu = "kenjutsu_01",
    prereq_grade = "chunin",

    levels = {
        [1] = { description = "Bond puis plongée avec impact de zone sous le sabreur.", stamina_cost = 10, cooldown = 50, damage_initial = 100, damage_tick = 10, ticks = 5, damage_final = 100, up_velocity = 700, range = 80 },
        [2] = { description = "Bond puis plongée avec impact de zone sous le sabreur.", stamina_cost = 15, cooldown = 45, damage_initial = 120, damage_tick = 15, ticks = 5, damage_final = 120, up_velocity = 750, range = 85 },
        [3] = { description = "Bond puis plongée avec impact de zone sous le sabreur.", stamina_cost = 20, cooldown = 40, damage_initial = 150, damage_tick = 20, ticks = 5, damage_final = 150, up_velocity = 800, range = 90 },
        [4] = { description = "Bond puis plongée avec impact de zone sous le sabreur.", stamina_cost = 20, cooldown = 75, damage_initial = 1000, damage_tick = 20, ticks = 7, damage_final = 1000, up_velocity = 800, range = 130 },
        [5] = { description = "Bond puis plongée avec impact de zone sous le sabreur.", stamina_cost = 20, cooldown = 75, damage_initial = 1000, damage_tick = 20, ticks = 7, damage_final = 1000, up_velocity = 800, range = 130 },
    }
}

KENJUTSU_TREE["kenjutsu_04"] = {
    name = "Danse des Lames",
    rank = "B",
    max_level = 5,   -- 18/12 : 5 niveaux (regle du 08/12) ; niveaux 4-5 = niveau 3 en jeu, en attendant le panel
    skill_point_cost = 1,
    category = "Kenjutsu",
    icon = "ark_arts_hd/kenjutsu_04",
    anim = "ark_ken_voie_start",
    prereq_jutsu = "kenjutsu_05",
    prereq_grade = "tokubetsu_jonin",
    is_buff = false,

    levels = {
        [1] = { description = "Deux passages de coupes dans une zone de 420 unités, jusqu’à six cibles.", stamina_cost = 20, cooldown = 90, duration = 10, speed_boost = 50, cd_reduction = 10, range = 0 },
        [2] = { description = "Deux passages de coupes dans une zone de 420 unités, jusqu’à six cibles.", stamina_cost = 40, cooldown = 80, duration = 10, speed_boost = 100, cd_reduction = 20, range = 0 },
        [3] = { description = "Deux passages de coupes dans une zone de 420 unités, jusqu’à six cibles.", stamina_cost = 60, cooldown = 70, duration = 10, speed_boost = 150, cd_reduction = 30, range = 0 },
        [4] = { description = "Deux passages de coupes dans une zone de 420 unités, jusqu’à six cibles.", stamina_cost = 60, cooldown = 70, duration = 20, speed_boost = 150, cd_reduction = 30, range = 0 },
        [5] = { description = "Deux passages de coupes dans une zone de 420 unités, jusqu’à six cibles.", stamina_cost = 60, cooldown = 70, duration = 20, speed_boost = 150, cd_reduction = 30, range = 0 },
    }
}

KENJUTSU_TREE["kenjutsu_05"] = {
    name = "Tombeau du Sabre",
    rank = "C",
    max_level = 5,
    skill_point_cost = 1,
    category = "Kenjutsu",
    icon = "ark_arts_hd/kenjutsu_05",
    anim = "ark_ken_lame_dragon",
    prereq_jutsu = "kenjutsu_02",
    prereq_grade = "kakunin",

    levels = {
        [1] = { description = "Projection aérienne puis renvoi de la cible dans la direction visée.", stamina_cost = 60, cooldown = 50, damage = 150, airborne_dur = 2.0, lift_force = 200, projectile_speed = 850, range = 100 },
        [2] = { description = "Projection aérienne puis renvoi de la cible dans la direction visée.",                                                      stamina_cost = 65, cooldown = 47, damage = 200, airborne_dur = 2.0, lift_force = 215, projectile_speed = 875, range = 100 },
        [3] = { description = "Projection aérienne puis renvoi de la cible dans la direction visée.",                                                      stamina_cost = 70, cooldown = 44, damage = 250, airborne_dur = 2.0, lift_force = 230, projectile_speed = 900, range = 100 },
        [4] = { description = "Projection aérienne puis renvoi de la cible dans la direction visée.",                                                      stamina_cost = 75, cooldown = 41, damage = 300, airborne_dur = 2.0, lift_force = 245, projectile_speed = 925, range = 100 },
        [5] = { description = "Projection aérienne puis renvoi de la cible dans la direction visée.",                      stamina_cost = 80, cooldown = 38, damage = 350, airborne_dur = 2.0, lift_force = 260, projectile_speed = 950, range = 100 },
    }
}

KENJUTSU_TREE["kenjutsu_03"] = {
    name = "Double Entaille",
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Kenjutsu",
    icon = "ark_arts_hd/kenjutsu_03",
    anim = "ark_ken_tempete",
    prereq_jutsu = "kenjutsu_04",
    prereq_grade = "jonin",

    levels = {
        [1] = { description = "Deux entailles en X projetées, suivies d’une explosion de zone.", stamina_cost = 40, cooldown = 45, damage = 50, max_targets = 3, search_radius = 500, range = 100 },
        [2] = { description = "Deux entailles en X projetées, suivies d’une explosion de zone.", stamina_cost = 45, cooldown = 42, damage = 60, max_targets = 4, search_radius = 550, range = 100 },
        [3] = { description = "Deux entailles en X projetées, suivies d’une explosion de zone.", stamina_cost = 50, cooldown = 39, damage = 70, max_targets = 4, search_radius = 600, range = 105 },
        [4] = { description = "Deux entailles en X projetées, suivies d’une explosion de zone.", stamina_cost = 55, cooldown = 36, damage = 85, max_targets = 5, search_radius = 650, range = 105 },
        [5] = { description = "Deux entailles en X projetées, suivies d’une explosion de zone.", stamina_cost = 65, cooldown = 30, damage = 100, max_targets = 5, search_radius = 700, range = 110 },
    }
}



if CLIENT then
    timer.Simple(0, function()
        hook.Run("Ark_JutsusUpdated")
    end)
end

if ARK_EQ and ARK_EQ.RegisterTree then
    ARK_EQ.RegisterTree("Kenjutsu Tech", KENJUTSU_TREE, "ken_tech")
    ARK_EQ.ApplyOverrides()
end

