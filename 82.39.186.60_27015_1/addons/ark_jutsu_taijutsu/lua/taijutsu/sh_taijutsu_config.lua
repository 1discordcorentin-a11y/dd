-- oink.industries
-- lua source: addons/ark_jutsu_taijutsu/lua/taijutsu/sh_taijutsu_config.lua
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

TAIJUTSU_TREE = TAIJUTSU_TREE or {}

ARK_TAIJUTSU_SOUNDS = {
    hit = {
        "slayn/arkaia/arkaia_taijutsu/hit_1.mp3",
        "slayn/arkaia/arkaia_taijutsu/hit_2.mp3",
        "slayn/arkaia/arkaia_taijutsu/hit_3.mp3",
        "slayn/arkaia/arkaia_taijutsu/hit_4.mp3",
        "slayn/arkaia/arkaia_taijutsu/hit_5.mp3",
        "slayn/arkaia/arkaia_taijutsu/hit_6.mp3"
    },
    miss = {
        "slayn/arkaia/arkaia_taijutsu/miss_1.mp3",
        "slayn/arkaia/arkaia_taijutsu/miss_2.mp3",
        "slayn/arkaia/arkaia_taijutsu/miss_3.mp3",
        "slayn/arkaia/arkaia_taijutsu/miss_4.mp3",
        "slayn/arkaia/arkaia_taijutsu/miss_5.mp3",
        "slayn/arkaia/arkaia_taijutsu/miss_6.mp3"
    }
}

TAIJUTSU_TREE["tai_double_kick"] = {
    name = "Double Frappe",
    rank = "D",  -- report-bug #8 (Kanban #1147), 22/12 : defaut aligne sur le panel (tai_double_kick_rank = D), sans effet en jeu
    max_level = 5,
    skill_point_cost = 1,
    category = "Techniques",
    icon = "ark_arts_hd/tai_double_kick",
    anim = "ark_tai_double_kick",
    prereq_grade = "genin",

    levels = {
        [1] = { description = "Enchaîne deux coups de poing et un coup de pied. Nécessite une cible à 2 m devant vous.", stamina_cost = 10, cooldown = 20, damage = 50, knockback = 500, range = 100 },
        [2] = { description = "Coups plus précis. Cible requise (2 m).", stamina_cost = 11, cooldown = 25, damage = 60, knockback = 550, range = 100 },
        [3] = { description = "Vitesse d'exécution accrue. Cible requise (2 m).", stamina_cost = 12, cooldown = 30, damage = 75, knockback = 600, range = 105 },
        [4] = { description = "Impact renforcé. Cible requise (2 m).", stamina_cost = 13, cooldown = 35, damage = 90, knockback = 650, range = 105 },
        [5] = { description = "Maîtrise du triple enchaînement. Cible requise (2 m).", stamina_cost = 15, cooldown = 40, damage = 110, knockback = 700, range = 110 }
    }
}

TAIJUTSU_TREE["tai_kick"] = {
    name = "Coup de Pied Arrière",
    rank = "D",
    max_level = 5,
    skill_point_cost = 1,
    category = "Techniques",
    icon = "ark_arts_hd/tai_kick",
    anim = "ark_tai_kick",
    prereq_jutsu = "tai_double_kick",
    prereq_grade = "genin",

    levels = {
        [1] = { description = "Double impact sans projection ; étourdit brièvement (ouverture de combo). Vous gardez la mobilité.", stamina_cost = 12, cooldown = 20, damage = 50, range = 110 },
        [2] = { description = "Coup plus net, même schéma : stun court, pas de recul forcé.", stamina_cost = 13, cooldown = 25, damage = 65, range = 110 },
        [3] = { description = "Meilleur équilibre enchaînement corps à corps.", stamina_cost = 14, cooldown = 30, damage = 80, range = 115 },
        [4] = { description = "Impact renforcé, toujours orienté combo.", stamina_cost = 15, cooldown = 35, damage = 95, range = 115 },
        [5] = { description = "Maîtrise du coup arrière en opener.", stamina_cost = 16, cooldown = 40, damage = 115, range = 120 }
    }
}

TAIJUTSU_TREE["tai_big_punch"] = {
    name = "Frappe Sismique",
    rank = "C",
    max_level = 5,
    skill_point_cost = 1,
    category = "Techniques",
    icon = "ark_arts_hd/tai_big_punch",
    anim = "ark_tai_big_punch",
    prereq_jutsu = "tai_kick",
    prereq_grade = "chunin",

    levels = {
        [1] = { description = "Coup de pied au sol qui étourdit les ennemis proches.", stamina_cost = 20, cooldown = 25, damage = 50, stun_duration = 1.5, radius = 200, range = 90 },
        [2] = { description = "Zone d'effet augmentée.", stamina_cost = 22, cooldown = 30, damage = 65, stun_duration = 2.0, radius = 225, range = 90 },
        [3] = { description = "Étourdissement prolongé.", stamina_cost = 24, cooldown = 40, damage = 80, stun_duration = 2.5, radius = 250, range = 95 },
        [4] = { description = "Impact dévastateur.", stamina_cost = 26, cooldown = 50, damage = 95, stun_duration = 3.0, radius = 275, range = 95 },
        [5] = { description = "Onde de choc sismique ultime.", stamina_cost = 30, cooldown = 60, damage = 115, stun_duration = 3.5, radius = 300, range = 100 }
    }
}

TAIJUTSU_TREE["tai_feet_forward"] = {
    name = "Projection Frontale",
    rank = "A",  -- report-bug #8 (Kanban #1147), 22/12 : defaut aligne sur le panel (tai_feet_forward_rank = A), sans effet en jeu
    max_level = 5,
    skill_point_cost = 1,
    category = "Techniques",
    icon = "ark_arts_hd/tai_feet_forward",
    anim = "ark_tai_feet_forward",
    prereq_jutsu = "tai_big_punch",
    prereq_grade = "tokubetsu_jonin",

    levels = {
        [1] = { description = "Projection pieds en avant.", stamina_cost = 25, cooldown = 25, damage = 40, dist = 300, range = 100 },
        [2] = { description = "Projection plus rapide.", stamina_cost = 27, cooldown = 35, damage = 50, dist = 320, range = 100 },
        [3] = { description = "Impact violent.", stamina_cost = 29, cooldown = 45, damage = 60, dist = 340, range = 105 },
        [4] = { description = "Distance accrue.", stamina_cost = 31, cooldown = 55, damage = 70, dist = 360, range = 105 },
        [5] = { description = "Charge inarrêtable.", stamina_cost = 35, cooldown = 65, damage = 80, dist = 400, range = 110 }
    }
}

TAIJUTSU_TREE["tai_lotus"] = {
    name = "Fleur de Lotus",
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Techniques",
    icon = "ark_arts_hd/tai_lotus",
    anim_start = "ark_tai_lotus_start",
    anim_end = "ark_tai_lotus_end",
    prereq_jutsu = "tai_feet_forward",
    -- report-bug #8 (Kanban #1147), 22/12 : defaut aligne sur le panel (tai_lotus_prereq_grade = commandant_jonin,
    -- rang S = Commandant Jonin du 06/12), sans effet en jeu
    prereq_grade = "commandant_jonin",

    levels = {
        [1] = { description = "Projette et écrase l'ennemi.", stamina_cost = 50, cooldown = 50, damage = 80, range = 80 },
        [2] = { description = "Enchaînement plus fluide.", stamina_cost = 55, cooldown = 60, damage = 90, range = 80 },
        [3] = { description = "Hauteur de projection accrue.", stamina_cost = 60, cooldown = 70, damage = 100, range = 85 },
        [4] = { description = "Impact au sol dévastateur.", stamina_cost = 65, cooldown = 80, damage = 110, range = 85 },
        [5] = { description = "Fleur de Lotus Ultime.", stamina_cost = 70, cooldown = 90, damage = 120, range = 90 }
    }
}

-- ── LES SEPT TECHNIQUES D'EXPERT ──────────────────────────────────────────
--
-- `expert = true` marque une technique reservee : elle reste DANS l'arbre, a sa
-- place, mais ne s'achete que par ceux a qui le staff a ouvert la voie. Les
-- autres taijutsu ne bougent pas — un ninja sans la voie apprend tout le reste
-- normalement.
--
-- Le drapeau est ICI et nulle part ailleurs : le serveur, les deux menus et la
-- reprise des anciens porteurs le lisent tous a la meme source. Ajouter une
-- huitieme technique d'expert, c'est ajouter cette ligne, rien d'autre.
TAIJUTSU_TREE["tai_bourrasque"] = {
    expert = true,
    name = "Bourrasque Exaltante",
    rank = "D",
    max_level = 5,
    skill_point_cost = 1,
    category = "Techniques",
    icon = "ark_arts_hd/tai_bourrasque",
    anim = "ark_tai_bourrasque",
    prereq_jutsu = "tai_double_kick",
    prereq_grade = "genin",

    levels = {
        [1] = { description = "Impact à 0,70 s : dégâts + étourdissement court (0,3 s). Vous gardez la mobilité.", stamina_cost = 15, cooldown = 18, damage = 57, range = 100 },
        [2] = { description = "Même schéma, dégâts accrus.", stamina_cost = 16, cooldown = 20, damage = 63, range = 105 },
        [3] = { description = "Coup plus net.", stamina_cost = 17, cooldown = 22, damage = 70, range = 105 },
        [4] = { description = "Impact renforcé.", stamina_cost = 18, cooldown = 24, damage = 76, range = 110 },
        [5] = { description = "Maîtrise de la Bourrasque.", stamina_cost = 20, cooldown = 26, damage = 82, range = 110 },
    }
}

TAIJUTSU_TREE["tai_tornade"] = {
    expert = true,
    name = "Tornade de Jade",
    rank = "C",
    max_level = 5,
    skill_point_cost = 1,
    category = "Techniques",
    icon = "ark_arts_hd/tai_tornade",
    anim = "ark_tai_tornade",
    prereq_jutsu = "tai_bourrasque",
    prereq_grade = "chunin",

    levels = {
        [1] = { description = "Un passage du moulin à vent ; trois impacts (0,54 / 0,81 / 0,90 s). Sans projection.", stamina_cost = 20, cooldown = 22, damage = 70, range = 100 },
        [2] = { description = "Enchaînement plus lourd.", stamina_cost = 22, cooldown = 24, damage = 80, range = 105 },
        [3] = { description = "Force de frappe renforcée.", stamina_cost = 24, cooldown = 26, damage = 90, range = 105 },
        [4] = { description = "Impact soutenu.", stamina_cost = 26, cooldown = 28, damage = 100, range = 110 },
        [5] = { description = "Maîtrise de la Tornade de Jade.", stamina_cost = 28, cooldown = 30, damage = 110, range = 110 },
    }
}

TAIJUTSU_TREE["tai_appel_combat"] = {
    expert = true,
    name = "Appel du Combat",
    rank = "A",
    max_level = 5,
    skill_point_cost = 1,
    category = "Techniques",
    icon = "ark_arts_hd/tai_appel_combat",
    anim = "ark_tai_feet_forward",
    prereq_jutsu = "tai_tornade",
    prereq_grade = "tokubetsu_jonin",

    levels = {
        [1] = { description = "Dash sur la cible la plus alignée au viseur.", stamina_cost = 28, cooldown = 34, damage = 90, lock_range = 500, aim_cone_min_dot = 0.55, dash_speed = 2200, max_dash_time = 2.2, stun_duration = 0.5 },
        [2] = { description = "Homing plus stable et impact renforcé.", stamina_cost = 30, cooldown = 32, damage = 105, lock_range = 600, aim_cone_min_dot = 0.53, dash_speed = 2300, max_dash_time = 2.2, stun_duration = 0.5 },
        [3] = { description = "Trajectoire plus tranchante, dégâts accrus.", stamina_cost = 32, cooldown = 30, damage = 120, lock_range = 750, aim_cone_min_dot = 0.51, dash_speed = 2400, max_dash_time = 2.3, stun_duration = 0.5 },
        [4] = { description = "Pression offensive élevée, verrouillage précis.", stamina_cost = 34, cooldown = 28, damage = 135, lock_range = 750, aim_cone_min_dot = 0.49, dash_speed = 2500, max_dash_time = 2.3, stun_duration = 0.5 },
        [5] = { description = "Maîtrise d'Appel du Combat : dash homing maximal et micro-stun garanti.", stamina_cost = 36, cooldown = 26, damage = 150, lock_range = 750, aim_cone_min_dot = 0.47, dash_speed = 2600, max_dash_time = 2.4, stun_duration = 0.5 },
    }
}

TAIJUTSU_TREE["tai_devastateur"] = {
    expert = true,
    name = "Pied Dévastateur",
    rank = "A",
    max_level = 5,
    skill_point_cost = 1,
    category = "Techniques",
    icon = "ark_arts_hd/tai_devastateur",
    anim_start = "ark_tai_devastateur_start",
    anim_end = "ark_tai_devastateur_end",
    prereq_jutsu = "tai_tornade",
    prereq_grade = "tokubetsu_jonin",  -- report-bug #8 (Kanban #1147), 22/12 : defaut aligne sur le panel, sans effet en jeu

    levels = {
        [1] = { description = "Recul + uppercut aérien + smash au sol.", stamina_cost = 35, cooldown = 35, damage = 178, aoe_radius = 200, range = 90, stun_duration = 1.0 },
        [2] = { description = "Force d'uppercut accrue.", stamina_cost = 38, cooldown = 38, damage = 197, aoe_radius = 220, range = 92, stun_duration = 1.5 },
        [3] = { description = "Zone d'impact élargie.", stamina_cost = 41, cooldown = 41, damage = 216, aoe_radius = 240, range = 94, stun_duration = 1.75 },
        [4] = { description = "Puissance destructrice.", stamina_cost = 44, cooldown = 44, damage = 235, aoe_radius = 260, range = 96, stun_duration = 2.0 },
        [5] = { description = "Maîtrise du Pied Dévastateur.", stamina_cost = 50, cooldown = 48, damage = 255, aoe_radius = 300, range = 100, stun_duration = 2.5 },
    }
}

TAIJUTSU_TREE["tai_berserker"] = {
    expert = true,
    name = "Berserker",
    rank = "C",
    max_level = 5,
    skill_point_cost = 1,
    category = "Techniques",
    icon = "ark_arts_hd/tai_berserker",
    prereq_grade = "chunin",
    is_passive = true,

    levels = {
        [1] = { description = "Dégâts x1.15 quand vos HP sont sous 50%.", stamina_cost = 0, cooldown = 60, duration = 20, damage_mult = 1.15, hp_threshold = 0.50 },
        [2] = { description = "Dégâts x1.18 sous 50%.", stamina_cost = 0, cooldown = 55, duration = 22, damage_mult = 1.18, hp_threshold = 0.50 },
        [3] = { description = "Dégâts x1.20 sous 55%.", stamina_cost = 0, cooldown = 50, duration = 25, damage_mult = 1.20, hp_threshold = 0.55 },
        [4] = { description = "Dégâts x1.23 sous 55%.", stamina_cost = 0, cooldown = 45, duration = 28, damage_mult = 1.23, hp_threshold = 0.55 },
        [5] = { description = "Dégâts x1.25 sous 60%.", stamina_cost = 0, cooldown = 40, duration = 30, damage_mult = 1.25, hp_threshold = 0.60 },
    }
}

TAIJUTSU_TREE["tai_charge"] = {
    expert = true,
    name = "Charge Guerrière",
    rank = "B",
    max_level = 5,
    skill_point_cost = 1,
    category = "Techniques",
    icon = "ark_arts_hd/tai_charge",
    anim = "ark_tai_charge",
    prereq_jutsu = "tai_berserker",
    prereq_grade = "kakunin",  -- document des voies : Taijutsuman Avance (28/10/2026)

    levels = {
        [1] = { description = "Charge vers l'ennemi et inflige un stun.", stamina_cost = 30, cooldown = 30, damage = 60, dash_force = 2000, stun_duration = 2.0, range = 120 },
        [2] = { description = "Impact accru.", stamina_cost = 32, cooldown = 28, damage = 75, dash_force = 2300, stun_duration = 2.5, range = 125 },
        [3] = { description = "Puissance déchaînée.", stamina_cost = 34, cooldown = 26, damage = 90, dash_force = 2600, stun_duration = 3.0, range = 130 },
        [4] = { description = "Force brutale.", stamina_cost = 36, cooldown = 24, damage = 110, dash_force = 3000, stun_duration = 3.5, range = 135 },
        [5] = { description = "Charge inarrêtable.", stamina_cost = 40, cooldown = 20, damage = 130, dash_force = 3500, stun_duration = 4.0, range = 140 },
    }
}

TAIJUTSU_TREE["tai_focalisation"] = {
    expert = true,
    name = "Focalisation",
    -- report-bug #8 (Kanban #1147), 22/12 : rang A au panel (tai_focalisation_rank) mais grade Jonin dans le code ;
    -- grille du panel : rang A = Tokubetsu Jonin, comme Appel du Combat et Pied Devastateur.
    rank = "A",
    max_level = 5,
    skill_point_cost = 1,
    category = "Techniques",
    icon = "ark_arts_hd/tai_focalisation",
    prereq_jutsu = "tai_charge",
    prereq_grade = "tokubetsu_jonin",

    levels = {
        [1] = { description = "Vos 5 prochains coups infligent +15 dégâts.", stamina_cost = 30, cooldown = 40, bonus_damage = 15, hit_budget = 5 },
        [2] = { description = "6 coups, +18 dégâts.", stamina_cost = 32, cooldown = 38, bonus_damage = 18, hit_budget = 6 },
        [3] = { description = "6 coups, +22 dégâts.", stamina_cost = 34, cooldown = 36, bonus_damage = 22, hit_budget = 6 },
        [4] = { description = "7 coups, +26 dégâts.", stamina_cost = 36, cooldown = 34, bonus_damage = 26, hit_budget = 7 },
        [5] = { description = "7 coups, +30 dégâts.", stamina_cost = 40, cooldown = 30, bonus_damage = 30, hit_budget = 7 },
    }
}

TAIJUTSU_TREE["tai_gate_1"] = {
    name = "Porte de l'Ouverture",
    rank = "D",
    max_level = 1,
    skill_point_cost = 1,
    category = "Portes",
    icon = "ark_arts_hd/tai_gate_1",
    prereq_grade = "genin",

    levels = {
        [1] = {
            description = "Libère les limites mentales du corps. Augmente les dégâts (x1.2).",
            stamina_cost = 0,
            cooldown = 180,
            buffs = { damage_mult = 1.2, speed_bonus = 30, resistance_mult = 1.10, hp_drain = 1 }
        }
    }
}

TAIJUTSU_TREE["tai_gate_2"] = {
    name = "Porte du Repos",
    rank = "D",
    max_level = 1,
    skill_point_cost = 1,
    category = "Portes",
    icon = "ark_arts_hd/tai_gate_2",
    prereq_jutsu = "tai_gate_1",
    prereq_grade = "genin",

    levels = {
        [1] = {
            description = "Restaure la fatigue musculaire. Augmente vitesse et dégâts (x1.3).",
            stamina_cost = 0,
            cooldown = 180,
            buffs = { damage_mult = 1.3, speed_bonus = 55, resistance_mult = 1.15, hp_drain = 2 }
        }
    }
}

TAIJUTSU_TREE["tai_gate_3"] = {
    name = "Porte de la Vie",
    rank = "C",
    max_level = 1,
    skill_point_cost = 1,
    category = "Portes",
    icon = "ark_arts_hd/tai_gate_3",
    prereq_jutsu = "tai_gate_2",
    prereq_grade = "chunin",

    levels = {
        [1] = {
            description = "Augmente l'afflux sanguin. Peau rouge, Dégâts x1.5, Vitesse accrue et burst de soin instantané (60% HP max).",
            stamina_cost = 0,
            cooldown = 200,
            buffs = { damage_mult = 1.5, speed_bonus = 80, resistance_mult = 1.20, hp_drain = 4, hp_burst_pct = 0.60, skin_color = Color(255, 150, 150) }
        }
    }
}

TAIJUTSU_TREE["tai_gate_4"] = {
    name = "Porte de la Douleur",
    rank = "C",
    max_level = 1,
    skill_point_cost = 1,
    category = "Portes",
    icon = "ark_arts_hd/tai_gate_4",
    prereq_jutsu = "tai_gate_3",
    prereq_grade = "chunin",

    levels = {
        [1] = {
            description = "Intensifie la force au prix de douleurs. Dégâts x1.7, Vitesse accrue.",
            stamina_cost = 0,
            cooldown = 200,
            buffs = { damage_mult = 1.7, speed_bonus = 110, resistance_mult = 1.25, hp_drain = 5 }
        }
    }
}

TAIJUTSU_TREE["tai_gate_5"] = {
    name = "Porte de la Limite",
    rank = "B",
    max_level = 1,
    skill_point_cost = 1,
    category = "Portes",
    icon = "ark_arts_hd/tai_gate_5",
    prereq_jutsu = "tai_gate_4",
    prereq_grade = "kakunin",  -- report-bug #8 (Kanban #1147), 22/12 : rang B = Kakunin (grille du panel), etait jonin

    levels = {
        [1] = {
            description = "Dépasse les limites physiques. Dégâts x2.0, Vitesse élevée.",
            stamina_cost = 0,
            cooldown = 240,
            buffs = { damage_mult = 2.0, speed_bonus = 160, resistance_mult = 1.30, hp_drain = 7, skin_color = Color(200, 100, 100) }
        }
    }
}

TAIJUTSU_TREE["tai_gate_6"] = {
    name = "Porte de la Vue",
    rank = "B",
    max_level = 1,
    skill_point_cost = 1,
    category = "Portes",
    icon = "ark_arts_hd/tai_gate_6",
    prereq_jutsu = "tai_gate_5",
    prereq_grade = "kakunin",  -- report-bug #8 (Kanban #1147), 22/12 : rang B = Kakunin (grille du panel), etait jonin

    levels = {
        [1] = {
            description = "Améliore réflexes et vitesse. Dégâts x2.3, Vitesse très élevée. Aura verte.",
            stamina_cost = 0,
            cooldown = 300,
            buffs = { damage_mult = 2.3, speed_bonus = 260, resistance_mult = 1.35, hp_drain = 9 }
        }
    }
}

TAIJUTSU_TREE["tai_gate_7"] = {
    name = "Porte de l'Extase",
    rank = "S",
    max_level = 1,
    skill_point_cost = 2,
    category = "Portes",
    icon = "ark_arts_hd/tai_gate_7",
    prereq_jutsu = "tai_gate_6",
    -- « anbu » n'existe pas dans ARK_GRADES_ORDERED, et le controle de grade
    -- est FAIL-OPEN : quand le grade requis est introuvable, son index reste nil
    -- et le test laisse passer TOUT LE MONDE au lieu de refuser tout le monde.
    -- kage s'intercale proprement entre la porte 6 (jonin) et la porte 8 (sannin).
    -- report-bug #8 (Kanban #1147), 22/12 : defaut aligne sur le panel (tai_gate_7_prereq_grade = commandant_jonin,
    -- regle « rang S = Commandant Jonin » du 06/12) ; aucun effet en jeu, le panel primait deja.
    prereq_grade = "commandant_jonin",

    levels = {
        [1] = {
            description = "Puissance surhumaine. Dégâts x2.8, Vitesse extrême. Transpiration bleue.",
            stamina_cost = 0,
            cooldown = 400,
            buffs = { damage_mult = 2.8, speed_bonus = 400, resistance_mult = 1.45, hp_drain = 12, skin_color = Color(100, 100, 255) }
        }
    }
}

TAIJUTSU_TREE["tai_gate_8"] = {
    name = "Porte de la Mort",
    -- report-bug #8 (Kanban #1147), 22/12 : rang et grade alignes sur le panel (tai_gate_8_rank = SS,
    -- tai_gate_8_prereq_grade = commandant_jonin) ; aucun effet en jeu, le panel primait deja.
    rank = "SS",
    max_level = 1,
    skill_point_cost = 2,
    category = "Portes",
    icon = "ark_arts_hd/tai_gate_8",
    prereq_jutsu = "tai_gate_7",
    prereq_grade = "commandant_jonin",

    levels = {
        [1] = {
            description = "Libère 100% de la puissance. Dégâts x4.0, Vitesse maximale. Aura rouge sang.",
            stamina_cost = 0,
            cooldown = 600,
            buffs = { damage_mult = 4.0, speed_bonus = 700, resistance_mult = 1.60, hp_drain = 15, skin_color = Color(255, 50, 50) }
        }
    }
}

if ARK_EQ and ARK_EQ.RegisterTree then
    ARK_EQ.RegisterTree("Taijutsu", TAIJUTSU_TREE, "taijutsu_tech")
    ARK_EQ.ApplyOverrides()
end

