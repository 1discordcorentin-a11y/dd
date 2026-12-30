-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/sh_subjutsu_config.lua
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

SUB_JUTSU_TREE = SUB_JUTSU_TREE or {}

SUB_JUTSU_TREE["sub_crocs_eau"] = {
    -- `nature` : rattache la technique a une gemme elementaire. Sans elle,
    -- seules les techniques des 5 arbres de nature en beneficiaient.
    nature = "Suiton",
    name = "Crocs d'Eau",
    rank = "B",
    max_level = 1,
    skill_point_cost = 2,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_crocs_eau",

    levels = {
        [1] = {
            description = "Scelle une marque aqueuse sous les pieds de tous les ennemis pendant 3 secondes. À la fin, un requin jaillit brusquement du sol sous chaque cible, la transperce et inflige 500 de dégâts jutsu avant de disparaître.",
            chakra_cost = 80,
            cooldown = 60,
            damage = 500,
            bump_force = 550,
            mark_duration = 3,
            shark_playback_rate = 2,
            shark_pitch = -90,
            shark_rise = 200,
            range = 800,
            shark_peak = 140,
            shark_emerge_time = 0.18,
            shark_hit_delay = 0.22,
            shark_life = 0.55
        }
    }
}

SUB_JUTSU_TREE["sub_korameguron"] = {
    name = "Korameguron",
    rank = "B",
    max_level = 3,
    skill_point_cost = 2,
    category = "Invocations",
    icon = "ark_sub_hd/sub_korameguron",

    levels = {
        [1] = {
            description = "Invoque un requin géant et le chevauche. Le requin fonce automatiquement en avant ; orientez-le avec la souris. Les ennemis percutés subissent des dégâts jutsu.",
            chakra_cost = 70,
            cooldown = 45,
            duration = 8,
            speed = 720,
            float_height = 25,
            impact_damage = 85,
            impact_radius = 120,
            passage_hit_cooldown = 0.55,
            shark_scale = 1.0,
        },
        [2] = {
            description = "Le requin devient plus rapide et plus résistant. La durée de chevauchée augmente et les impacts infligent davantage de dégâts.",
            chakra_cost = 80,
            cooldown = 42,
            duration = 10,
            speed = 880,
            float_height = 28,
            impact_damage = 110,
            impact_radius = 130,
            passage_hit_cooldown = 0.5,
            shark_scale = 1.1,
        },
        [3] = {
            description = "Maîtrise du Korameguron : vitesse maximale, longue chevauchée et impacts dévastateurs sur la trajectoire.",
            chakra_cost = 95,
            cooldown = 38,
            duration = 12,
            speed = 1040,
            float_height = 32,
            impact_damage = 140,
            impact_radius = 145,
            passage_hit_cooldown = 0.45,
            shark_scale = 1.2,
        },
    }
}

SUB_JUTSU_TREE["sub_raikiri"] = {
    name = "Raikiri",
    rank = "S",
    max_level = 1,
    skill_point_cost = 2,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_raikiri",

    levels = {
        [1] = {
            description = "Concentre une lame de foudre dans la main pendant un bref instant, puis se rue en avant à grande vitesse. Le premier ennemi transpercé subit 600 de dégâts jutsu et est violemment projeté.",
            chakra_cost = 90,
            cooldown = 45,
            damage = 600,
            cast_time = 0.43,
            duration = 4.0,
            speed = 1000,
            knockback_power = 800,
            knockback_up = 300,
        }
    }
}

SUB_JUTSU_TREE["sub_percee_raiton"] = {
    name = "Raikō Shōgeki",
    rank = "B",
    max_level = 1,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_percee_raiton",

    levels = {
        [1] = {
            description = "Flèche Foudroyante : l'utilisateur compresse son chakra Raiton en une flèche collée à sa main, puis la décoche. À l'impact, la flèche libère une décharge qui étourdit (stun) les ennemis dans une petite zone.",
            chakra_cost      = 70,
            cooldown         = 25,
            cast_time        = 0.9,    -- temps de bandage avant le tir
            damage           = 80,
            stun_duration    = 1.2,
            stun_radius      = 160,    -- petite zone de stun à l'impact
            projectile_speed = 1800,
            max_distance     = 8000,
        }
    }
}

SUB_JUTSU_TREE["sub_hiraishin"] = {
    retiree = true,   -- 08/12/2026 : retiree du jeu, sort du panel
    hide_from_inventory = true,   -- desactivee le 13/11/2026 a la demande du responsable (niveaux gardes en base)
    name = "Hiraishin",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Hiraishin",   -- categorie Hiraishin (26/10/2026), avant : Ninjutsu
    icon = "ark_sub_hd/sub_hiraishin",

    -- Toutes les cles sont des NOMBRES : le panel d'equilibrage n'expose que
    -- les valeurs numeriques (un booleen y serait invisible). Les cles
    -- `player_*` pilotent la marque posee SUR UN JOUEUR ; `max_player_marks`
    -- a 0 coupe la fonction sans toucher aux balises au sol.
    levels = {
        [1] = {
            description = "Place une balise Hiraishin à l'endroit visé. Permet de s'y téléporter instantanément. Un kunai qui touche un adversaire se plante sur lui : la marque le suit, et on peut la rejoindre.",
            chakra_cost = 40,
            place_cooldown = 8,
            tp_cooldown = 15,
            range = 6000,
            pickup_range = 150,  -- portee de recuperation d'un kunai (yeux -> kunai, u)
            max_marks = 1,
            aim_dot_min = 0.95,
            tp_clearance = 64,
            max_player_marks = 1,
            player_mark_duration = 45,
            player_tp_chakra_cost = 80,
            player_tp_cooldown = 25
        },

        [2] = {
            description = "Portée de téléportation augmentée et coût de chakra réduit. Idéal pour surprendre ses adversaires à moyenne distance.",
            chakra_cost = 35,
            place_cooldown = 6,
            tp_cooldown = 12,
            range = 6000,
            pickup_range = 150,
            max_marks = 2,
            aim_dot_min = 0.95,
            tp_clearance = 64,
            max_player_marks = 1,
            player_mark_duration = 60,
            player_tp_chakra_cost = 70,
            player_tp_cooldown = 20
        },

        [3] = {
            description = "Version maîtrisée de l'Hiraishin : longue portée, faible consommation, et deux adversaires marquables en même temps.",
            chakra_cost = 30,
            place_cooldown = 5,
            tp_cooldown = 10,
            range = 6000,
            pickup_range = 150,
            max_marks = 3,
            aim_dot_min = 0.95,
            tp_clearance = 64,
            max_player_marks = 2,
            player_mark_duration = 75,
            player_tp_chakra_cost = 60,
            player_tp_cooldown = 15
        }
    }
}

SUB_JUTSU_TREE["sub_metamorphose_vol_apparence"] = {
    name = "Vol d'apparence",
    rank = "B",
    max_level = 5,
    skill_point_cost = 1,
    category = "Transformations",
    icon = "ark_sub_hd/sub_metamorphose_vol_apparence",
    -- son geste lui est propre : pas de signes ajoutes avant (ark_mudras/sv_signes_partout.lua)
    sans_signes = true,

    -- cooldown, duration, chakra_cost : la transformation. vol_* : la prise du visage (sub_vol_apparence.lua).
    levels = {
        [1] = {
            description = "Touche quelqu'un pour voler son visage, garde jusqu'à trois visages, puis prends l'apparence de ton choix.",
            chakra_cost = 25, cooldown = 80, duration = 300,
            vol_stock = 3, vol_portee_main = 85, vol_recharge_prise = 12
        },
        [2] = {
            description = "Touche quelqu'un pour voler son visage, garde jusqu'à trois visages, puis prends l'apparence de ton choix. Recharges plus courtes.",
            chakra_cost = 25, cooldown = 75, duration = 300,
            vol_stock = 3, vol_portee_main = 85, vol_recharge_prise = 11
        },
        [3] = {
            description = "Touche quelqu'un pour voler son visage, garde jusqu'à trois visages, puis prends l'apparence de ton choix. Recharges plus courtes.",
            chakra_cost = 25, cooldown = 70, duration = 300,
            vol_stock = 3, vol_portee_main = 85, vol_recharge_prise = 10
        },
        [4] = {
            description = "Touche quelqu'un pour voler son visage, garde jusqu'à trois visages, puis prends l'apparence de ton choix. Recharges plus courtes.",
            chakra_cost = 25, cooldown = 65, duration = 300,
            vol_stock = 3, vol_portee_main = 85, vol_recharge_prise = 9
        },
        [5] = {
            description = "Touche quelqu'un pour voler son visage, garde jusqu'à trois visages, puis prends l'apparence de ton choix. Recharges au plus court.",
            chakra_cost = 25, cooldown = 60, duration = 300,
            vol_stock = 3, vol_portee_main = 85, vol_recharge_prise = 8
        }
    }
}

SUB_JUTSU_TREE["sub_dragon_aqueux"] = {
    -- `nature` : rattache la technique a une gemme elementaire. Sans elle,
    -- seules les techniques des 5 arbres de nature en beneficiaient.
    nature = "Suiton",
    name = "Dragon Aqueux",
    rank = "B",
    max_level = 5,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_dragon_aqueux",

    levels = {
        [1] = {
            description = "Invoque un petit dragon d’eau projeté en ligne droite. Inflige des dégâts modérés et récupère du chakra sur les cibles touchées.",
            chakra_cost = 30,
            cooldown = 20,
            damage = 100,
            stun_duration = 1.0,
            chakra_recover = 25,
            range = 1200,
            hitbox_scale = 2.5,
            projectile_delay = 0.95
        },

        [2] = {
            description = "La puissance du Dragon Aqueux augmente. Sa taille et sa portée sont améliorées, tout en absorbant plus de chakra à l'impact.",
            chakra_cost = 26,
            cooldown = 40,
            damage = 150,
            stun_duration = 1.1,
            chakra_recover = 35,
            range = 1500,
            hitbox_scale = 4.2,
            projectile_delay = 0.9
        },

        [3] = {
            description = "Le dragon devient plus rapide et plus destructeur. L'utilisateur récupère une quantité notable de chakra lors de l'impact.",
            chakra_cost = 28,
            cooldown = 60,
            damage = 200,
            stun_duration = 1.2,
            chakra_recover = 45,
            range = 1800,
            hitbox_scale = 4.9,
            projectile_delay = 0.85
        },

        [4] = {
            description = "Version avancée du Dragon Aqueux. Sa masse colossale balaie la zone frontale et draine le chakra de plusieurs adversaires.",
            chakra_cost = 30,
            cooldown = 80,
            damage = 250,
            stun_duration = 1.3,
            chakra_recover = 60,
            range = 2100,
            hitbox_scale = 5.6,
            projectile_delay = 0.8
        },

        [5] = {
            description = "Forme ultime du Dragon Aqueux. Un gigantesque dragon d’eau déferle avec une force écrasante, restaurant massivement le chakra de l'utilisateur.",
            chakra_cost = 40,
            cooldown = 100,
            damage = 300,
            stun_duration = 1.5,
            chakra_recover = 75,
            range = 2400,
            hitbox_scale = 6.0,
            projectile_delay = 0.75
        }
    }
}

SUB_JUTSU_TREE["sub_mode_ermite_crapaud"] = {
    name = "Mode Ermite Crapaud",
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Transformations",
    icon = "ark_sub_hd/sub_mode_ermite_crapaud",

    levels = {
        [1] = {
            description = "Entre partiellement en Mode Ermite Crapaud. Augmente légèrement la force physique et la régénération de chakra. Dure tant que le chakra le permet.",
            chakra_cost = 50,
            cooldown = 30,
            chakra_cost_per_sec = 3,
            damage_bonus = 0.1,
            chakra_regen_bonus = 2,
            damage_resistance = 15
        },

        [2] = {
            description = "Le Mode Ermite Crapaud devient plus stable. Les capacités physiques et la récupération de chakra sont nettement améliorées.",
            chakra_cost = 40,
            cooldown = 55,
            chakra_cost_per_sec = 4,
            damage_bonus = 0.15,
            chakra_regen_bonus = 3,
            damage_resistance = 20
        },

        [3] = {
            description = "Maîtrise intermédiaire du Mode Ermite Crapaud. L’utilisateur gagne une puissance accrue et une résistance renforcée.",
            chakra_cost = 45,
            cooldown = 50,
            chakra_cost_per_sec = 5,
            damage_bonus = 0.2,
            chakra_regen_bonus = 4,
            damage_resistance = 25
        },

        [4] = {
            description = "Mode Ermite Crapaud avancé. La symbiose avec l’énergie naturelle décuple la force et la durabilité du corps.",
            chakra_cost = 50,
            cooldown = 45,
            chakra_cost_per_sec = 6,
            damage_bonus = 0.25,
            chakra_regen_bonus = 5,
            damage_resistance = 30
        },

        [5] = {
            description = "Maîtrise parfaite du Mode Ermite Crapaud. Le corps est entièrement synchronisé avec l’énergie naturelle, offrant une puissance et une endurance exceptionnelles.",
            chakra_cost = 55,
            cooldown = 40,
            chakra_cost_per_sec = 8,
            damage_bonus = 0.3,
            chakra_regen_bonus = 6,
            damage_resistance = 35
        }
    }
}

SUB_JUTSU_TREE["sub_mode_ermite_serpent"] = {
    name = "Mode Ermite Serpent",
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Transformations",
    icon = "ark_sub_hd/sub_mode_ermite_serpent",

    levels = {
        [1] = {
            description = "Entre partiellement en Mode Ermite Serpent. Améliore la vitesse de déplacement et la précision des techniques. Dure tant que le chakra le permet.",
            chakra_cost = 35,
            cooldown = 60,
            chakra_cost_per_sec = 3,
            move_speed_bonus = 0.1,
            damage_resistance = 5
        },

        [2] = {
            description = "Le Mode Ermite Serpent se stabilise. Les mouvements deviennent plus fluides et les techniques plus difficiles à esquiver.",
            chakra_cost = 40,
            cooldown = 55,
            chakra_cost_per_sec = 4,
            move_speed_bonus = 0.15,
            damage_resistance = 8
        },

        [3] = {
            description = "Maîtrise intermédiaire du Mode Ermite Serpent. La rapidité et la létalité des attaques augmentent considérablement.",
            chakra_cost = 45,
            cooldown = 50,
            chakra_cost_per_sec = 5,
            move_speed_bonus = 0.2,
            damage_resistance = 10,
            poison_damage_per_tick = 5,
            poison_duration = 3
        },

        [4] = {
            description = "Mode Ermite Serpent avancé. L’énergie naturelle renforce les réflexes et imprègne les attaques d’un poison naturel.",
            chakra_cost = 50,
            cooldown = 45,
            chakra_cost_per_sec = 6,
            move_speed_bonus = 0.25,
            damage_resistance = 15,
            poison_damage_per_tick = 10,
            poison_duration = 3
        },

        [5] = {
            description = "Maîtrise parfaite du Mode Ermite Serpent. Le corps devient aussi insaisissable qu’un serpent, chaque attaque étant potentiellement mortelle.",
            chakra_cost = 55,
            cooldown = 40,
            chakra_cost_per_sec = 8,
            move_speed_bonus = 0.3,
            damage_resistance = 20,
            poison_damage_per_tick = 15,
            poison_duration = 3
        }
    }
}

SUB_JUTSU_TREE["sub_ermite_serpent_transformation"] = {
    retiree = true,   -- 08/12/2026 : retiree du jeu, sort du panel
    hide_from_inventory = true,   -- desactivee le 13/11/2026 a la demande du responsable (niveaux gardes en base)
    name = "Transformation Serpent Géant",
    rank = "S",
    max_level = 1,
    skill_point_cost = 2,
    category = "Transformations",
    icon = "ark_sub_hd/sub_ermite_serpent_transformation",

    levels = {
        [1] = {
            description = "Technique secrète de l'Ermite Serpent. L'utilisateur prend la forme d'un gigantesque serpent, gagnant une force colossale. Le serpent a ses propres PV : il encaisse les coups à la place du lanceur, et la transformation prend fin quand ils tombent à zéro.",
            chakra_cost = 250,
            cooldown = 250,
            duration = 60,
            model = "models/arkaia/slayn/376/giantsnake.mdl",
            damage_resistance = 50,
            health_bonus = 5000,
            damage_bite = 800,
            damage_zone = 600,

            move_speed_bonus = 1.7,
            cooldown_attack = 1.5
        }
    }
}

SUB_JUTSU_TREE["sub_ermite_crapaud_transformation"] = {
    retiree = true,   -- 08/12/2026 : retiree du jeu, sort du panel
    hide_from_inventory = true,   -- desactivee le 13/11/2026 a la demande du responsable (niveaux gardes en base)
    name = "Transformation Crapaud Géant",
    rank = "S",
    max_level = 1,
    skill_point_cost = 2,
    category = "Transformations",
    icon = "ark_sub_hd/sub_ermite_crapaud_transformation",

    levels = {
        [1] = {
            description = "Technique secrète de l'Ermite Crapaud. L'utilisateur devient Gamabunta, le gigantesque crapaud, et le dirige depuis sa tête : ZQSD pour avancer, clic gauche : enchaînement au sabre, clic droit : balle d'eau, saut : bond, E : reprendre forme. Le crapaud a ses propres PV : il encaisse les coups à la place du lanceur, et la transformation prend fin quand ils tombent à zéro.",
            chakra_cost = 250,
            cooldown = 250,
            duration = 60,
            model = "models/arkaia/slayn/376/gamakichi.mdl",
            damage_resistance = 50,
            health_bonus = 5000,
            damage_punch = 800,
            damage_fire = 600,
            move_speed_bonus = 2.0,
            cooldown_attack = 1.5,
            punch_reach = 150,
            punch_radius = 280,
            punch_height = 60,
            punch_cone = 0.35,
            fire_reach = 220,
            fire_radius = 430,
        }
    }
}

SUB_JUTSU_TREE["sub_mode_ermite_limace"] = {
    name = "Mode Ermite Limace",
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Transformations",
    icon = "ark_sub_hd/sub_mode_ermite_limace",

    levels = {
        [1] = {
            description = "Entre partiellement en Mode Ermite Limace. Améliore la régénération de vie et la résistance naturelle du corps. Dure tant que le chakra le permet.",
            chakra_cost = 35,
            cooldown = 40,
            chakra_cost_per_sec = 3,
            health_regen = 2,
            damage_resistance = 10,
            heal_on_cast = 0
        },

        [2] = {
            description = "Le Mode Ermite Limace se stabilise. La régénération vitale s’accélère et le corps absorbe mieux les impacts.",
            chakra_cost = 40,
            cooldown = 45,
            chakra_cost_per_sec = 4,
            health_regen = 3,
            damage_resistance = 15,
            heal_on_cast = 0
        },

        [3] = {
            description = "Maîtrise intermédiaire du Mode Ermite Limace. L’énergie naturelle permet de soigner progressivement les blessures graves.",
            chakra_cost = 45,
            cooldown = 50,
            chakra_cost_per_sec = 5,
            health_regen = 4,
            damage_resistance = 20,
            heal_on_cast = 20
        },

        [4] = {
            description = "Mode Ermite Limace avancé. Le corps devient extrêmement résilient et diffuse une aura de soin bénéfique.",
            chakra_cost = 50,
            cooldown = 55,
            chakra_cost_per_sec = 6,
            health_regen = 5,
            damage_resistance = 25,
            heal_on_cast = 35
        },

        [5] = {
            description = "Maîtrise parfaite du Mode Ermite Limace. La symbiose avec l’énergie naturelle offre une régénération et une endurance exceptionnelles.",
            chakra_cost = 55,
            cooldown = 60,
            chakra_cost_per_sec = 8,
            health_regen = 6,
            damage_resistance = 30,
            heal_on_cast = 50
        }
    }
}

SUB_JUTSU_TREE["sub_itononome"] = {
    name = "Kujuro Itononome",
    rank = "S",
    max_level = 5,   -- 22/12 : 5 niveaux (regle de Slayn) ; 4 et 5 reprennent le 3 tant que le panel ne les regle pas
    skill_point_cost = 2,
    category = "Genjutsu",
    icon = "ark_sub_hd/sub_itononome",

    levels = {
        [1] = {
            description = "Invoque un cercueil protecteur qui absorbe les dégâts à ta place. Tant que le cercueil tient, tu es intouchable. Si le cercueil casse (HP=0) ou que tu meurs : retour forcé.",
            chakra_cost = 150, cooldown = 180, duration = 30, coffin_hp = 500,
        },
        [2] = {
            description = "Cercueil renforcé, durée prolongée.",
            chakra_cost = 170, cooldown = 170, duration = 40, coffin_hp = 700,
        },
        [3] = {
            description = "Maîtrise : cercueil très résistant, durée prolongée.",
            chakra_cost = 200, cooldown = 160, duration = 50, coffin_hp = 1000,
        },
        [4] = {
            description = "Maîtrise avancée : cercueil très résistant.",
            chakra_cost = 200, cooldown = 160, duration = 50, coffin_hp = 1000,
        },
        [5] = {
            description = "Maîtrise parfaite : cercueil très résistant.",
            chakra_cost = 200, cooldown = 160, duration = 50, coffin_hp = 1000,
        },
    }
}

SUB_JUTSU_TREE["sub_invocation_limace"] = {
    name = "Invocation : Katsuyu",
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Katsuyu",   -- categorie Katsuyu (25/10/2026), avant : Invocations
    icon = "ark_sub_hd/sub_invocation_limace",

    levels = {
        [1] = {
            description = "Invoque Katsuyu qui suit le lanceur et soigne ses alliés en zone. Appuie sur E en la regardant pour la renvoyer.",
            chakra_cost = 80, cooldown = 90, duration = 60, heal_percent = 6, radius = 300, heal_interval = 1.2, scale = 1,
        },
        [2] = {
            description = "Katsuyu : soin de zone amélioré.",
            chakra_cost = 90, cooldown = 95, duration = 80, heal_percent = 8, radius = 350, heal_interval = 1.2, scale = 1,
        },
        [3] = {
            description = "Katsuyu confirmée : large zone de soin.",
            chakra_cost = 100, cooldown = 100, duration = 100, heal_percent = 10, radius = 400, heal_interval = 1.2, scale = 1.1,
        },
        [4] = {
            description = "Katsuyu majeure : soin puissant à distance.",
            chakra_cost = 110, cooldown = 105, duration = 120, heal_percent = 12, radius = 450, heal_interval = 1.2, scale = 1.2,
        },
        [5] = {
            description = "Maîtrise parfaite : Katsuyu rayonne d'énergie naturelle, soin massif.",
            chakra_cost = 125, cooldown = 110, duration = 140, heal_percent = 15, radius = 500, heal_interval = 1.2, scale = 1.3,
        },
    }
}

SUB_JUTSU_TREE["sub_mode_ermite_araignee"] = {
    name = "Mode Ermite Araignée",
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Transformations",
    icon = "ark_sub_hd/sub_mode_ermite_araignee",

    levels = {
        [1] = {
            description = "Entre partiellement en Mode Ermite Araignée. Améliore la vitesse et la résistance. Dure tant que le chakra le permet.",
            chakra_cost = 35,
            cooldown = 40,
            chakra_cost_per_sec = 3,
            move_speed_bonus = 0.1,
            damage_resistance = 10,
            slow_chance = 0.15,      -- proba de slow par attaque (0-1)
            slow_amount = 0.80,      -- multiplicateur de vitesse applique (plus bas = plus lent)
            slow_duration = 1.5      -- duree du slow (sec)
        },
        [2] = {
            description = "Le Mode Ermite Araignée se stabilise. Vos mouvements sont plus vifs.",
            chakra_cost = 40,
            cooldown = 45,
            chakra_cost_per_sec = 4,
            move_speed_bonus = 0.15,
            damage_resistance = 15,
            slow_chance = 0.20,
            slow_amount = 0.75,
            slow_duration = 2.0
        },
        [3] = {
            description = "Maîtrise intermédiaire du Mode Ermite Araignée.",
            chakra_cost = 45,
            cooldown = 50,
            chakra_cost_per_sec = 5,
            move_speed_bonus = 0.2,
            damage_resistance = 20,
            slow_chance = 0.25,
            slow_amount = 0.70,
            slow_duration = 2.0
        },
        [4] = {
            description = "Mode Ermite Araignée avancé. L'énergie naturelle renforce vos tissus.",
            chakra_cost = 50,
            cooldown = 55,
            chakra_cost_per_sec = 6,
            move_speed_bonus = 0.25,
            damage_resistance = 25,
            slow_chance = 0.30,
            slow_amount = 0.65,
            slow_duration = 2.5
        },
        [5] = {
            description = "Maîtrise parfaite du Mode Ermite Araignée.",
            chakra_cost = 55,
            cooldown = 60,
            chakra_cost_per_sec = 8,
            move_speed_bonus = 0.3,
            damage_resistance = 30,
            slow_chance = 0.40,
            slow_amount = 0.60,
            slow_duration = 3.0
        }
    }
}

SUB_JUTSU_TREE["sub_mode_ermite_scorpion"] = {
    name = "Mode Ermite Scorpion",
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Transformations",
    icon = "ark_sub_hd/sub_mode_ermite_scorpion",

    levels = {
        [1] = {
            description = "Entre partiellement en Mode Ermite Scorpion. La carapace renforce la résistance et la vitesse augmente légèrement. Dure tant que le chakra le permet.",
            chakra_cost = 35,
            cooldown = 40,
            chakra_cost_per_sec = 3,
            damage_resistance = 10,
            move_speed_bonus = 0.1,
            health_regen = 2,
            poison_chance = 0.15,          -- proba de poison par attaque (0-1)
            poison_damage_per_tick = 4,    -- degats par tick (1s)
            poison_duration = 3            -- nb de ticks
        },
        [2] = {
            description = "Le Mode Ermite Scorpion se stabilise. La carapace absorbe mieux les impacts.",
            chakra_cost = 40,
            cooldown = 45,
            chakra_cost_per_sec = 4,
            damage_resistance = 15,
            move_speed_bonus = 0.15,
            health_regen = 3,
            poison_chance = 0.20,
            poison_damage_per_tick = 5,
            poison_duration = 3
        },
        [3] = {
            description = "Maîtrise intermédiaire du Mode Ermite Scorpion. Le corps devient résistant comme l'exosquelette d'un scorpion.",
            chakra_cost = 45,
            cooldown = 50,
            chakra_cost_per_sec = 5,
            damage_resistance = 20,
            move_speed_bonus = 0.2,
            health_regen = 4,
            poison_chance = 0.25,
            poison_damage_per_tick = 6,
            poison_duration = 4
        },
        [4] = {
            description = "Mode Ermite Scorpion avancé. L'énergie naturelle renforce la carapace et décuple les réflexes.",
            chakra_cost = 50,
            cooldown = 55,
            chakra_cost_per_sec = 6,
            damage_resistance = 25,
            move_speed_bonus = 0.25,
            health_regen = 5,
            poison_chance = 0.30,
            poison_damage_per_tick = 8,
            poison_duration = 4
        },
        [5] = {
            description = "Maîtrise parfaite du Mode Ermite Scorpion. Le corps est recouvert d'une carapace impénétrable, offrant résistance et agilité exceptionnelles.",
            chakra_cost = 55,
            cooldown = 60,
            chakra_cost_per_sec = 8,
            damage_resistance = 30,
            move_speed_bonus = 0.3,
            health_regen = 6,
            poison_chance = 0.40,
            poison_damage_per_tick = 10,
            poison_duration = 5
        }
    }
}

SUB_JUTSU_TREE["sub_marre_raiton"] = {
    name = "Marre de Raiton",
    rank = "B",
    max_level = 5,
    skill_point_cost = 2,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_marre_raiton",
    hidden = false,
    no_scroll = false,

    levels = {
        [1] = {
            description = "Après les mudras, crée une zone de Raiton à tes pieds pendant 5 secondes. Les ennemis à l’intérieur subissent 20 dégâts par tick et sont attirés vers le centre.",
            chakra_cost = 55,
            cooldown = 30,
            duration = 5,
            zone_radius = 500,
            tick_rate = 0.75,
            cast_delay = 0, -- secondes apres les mudras, sans attendre la fin du geste
            initial_damage = 100,
            damage_per_tick = 20,
        },
        [2] = {
            description = "Zone de Raiton plus large et plus durable. Dégâts initiaux et par tick accrus.",
            chakra_cost = 65,
            cooldown = 28,
            duration = 5.5,
            zone_radius = 525,
            tick_rate = 0.70,
            cast_delay = 0,
            initial_damage = 115,
            damage_per_tick = 24,
        },
        [3] = {
            description = "Décharge plus dense : cadence des ticks plus rapide et attraction renforcée.",
            chakra_cost = 75,
            cooldown = 26,
            duration = 6,
            zone_radius = 550,
            tick_rate = 0.65,
            cast_delay = 0,
            initial_damage = 130,
            damage_per_tick = 28,
        },
        [4] = {
            description = "Tempête électrique étendue. Dégâts élevés et zone difficile à fuir.",
            chakra_cost = 85,
            cooldown = 24,
            duration = 6.5,
            zone_radius = 575,
            tick_rate = 0.60,
            cast_delay = 0,
            initial_damage = 145,
            damage_per_tick = 32,
        },
        [5] = {
            description = "Maîtrise de la Marre de Raiton : zone maximale, cadence et dégâts dévastateurs.",
            chakra_cost = 95,
            cooldown = 22,
            duration = 7,
            zone_radius = 600,
            tick_rate = 0.55,
            cast_delay = 0,
            initial_damage = 160,
            damage_per_tick = 36,
        },
    }
}

SUB_JUTSU_TREE["sub_ermite_scorpion_transformation"] = {
    name = "Invocation Scorpion",
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Transformations",
    icon = "ark_sub_hd/sub_ermite_scorpion_transformation",

    levels = {
        [1] = {
            description = "Invoque un petit scorpion compagnon. Attaques de base limitées. Idéal pour l'apprentissage de l'invocation.",
            chakra_cost = 150,
            cooldown = 180,
            duration = 30,
            model = "models/slayn/arkaia/arkaia_scorpion/arkaia_scorpion.mdl",
            model_scale = 0.4,
            damage_resistance = 15,
            health = 1500,
            move_speed_bonus = 1.2,
            damage_claw = 350,
            damage_tail = 250,
            poison_damage_tick = 15,
            poison_duration = 3,
            damage_spit = 150,
            spit_radius = 200,
            cooldown_attack = 1.5,
            cooldown_spit = 15,
            grab_enabled = false,
            grab_duration = 0,
            grab_cooldown = 0
        },

        [2] = {
            description = "Le scorpion grandit en puissance et en taille. Dégâts améliorés et durée augmentée.",
            chakra_cost = 200,
            cooldown = 200,
            duration = 40,
            model = "models/slayn/arkaia/arkaia_scorpion/arkaia_scorpion.mdl",
            model_scale = 0.7,
            damage_resistance = 25,
            health = 2500,
            move_speed_bonus = 1.5,
            damage_claw = 500,
            damage_tail = 380,
            poison_damage_tick = 30,
            poison_duration = 4,
            damage_spit = 250,
            spit_radius = 280,
            cooldown_attack = 1.3,
            cooldown_spit = 13,
            grab_enabled = false,
            grab_duration = 0,
            grab_cooldown = 0
        },

        [3] = {
            description = "Scorpion de taille imposante. Débloque la capacité de saisir un ennemi avec la queue (Touche F).",
            chakra_cost = 250,
            cooldown = 220,
            duration = 50,
            model = "models/slayn/arkaia/arkaia_scorpion/arkaia_scorpion.mdl",
            model_scale = 1.2,
            damage_resistance = 35,
            health = 3500,
            move_speed_bonus = 1.7,
            damage_claw = 650,
            damage_tail = 500,
            poison_damage_tick = 50,
            poison_duration = 5,
            damage_spit = 350,
            spit_radius = 350,
            cooldown_attack = 1.1,
            cooldown_spit = 11,
            grab_enabled = true,
            grab_duration = 5,
            grab_cooldown = 18
        },

        [4] = {
            description = "Le scorpion atteint une taille redoutable. Poison plus virulent et saisie renforcée.",
            chakra_cost = 300,
            cooldown = 240,
            duration = 60,
            model = "models/slayn/arkaia/arkaia_scorpion/arkaia_scorpion.mdl",
            model_scale = 1.8,
            damage_resistance = 45,
            health = 5000,
            move_speed_bonus = 2.0,
            damage_claw = 800,
            damage_tail = 650,
            poison_damage_tick = 70,
            poison_duration = 6,
            damage_spit = 450,
            spit_radius = 420,
            cooldown_attack = 1.0,
            cooldown_spit = 9,
            grab_enabled = true,
            grab_duration = 7,
            grab_cooldown = 14
        },

        [5] = {
            description = "Invocation suprême : scorpion colossal. Dégâts dévastateurs, poison mortel et saisie prolongée. La terreur du champ de bataille.",
            chakra_cost = 350,
            cooldown = 260,
            duration = 75,
            model = "models/slayn/arkaia/arkaia_scorpion/arkaia_scorpion.mdl",
            model_scale = 2.5,
            damage_resistance = 60,
            health = 7000,
            move_speed_bonus = 2.5,
            damage_claw = 1000,
            damage_tail = 800,
            poison_damage_tick = 100,
            poison_duration = 8,
            damage_spit = 650,
            spit_radius = 500,
            cooldown_attack = 0.8,
            cooldown_spit = 7,
            grab_enabled = true,
            grab_duration = 10,
            grab_cooldown = 10
        }
    }
}

SUB_JUTSU_TREE["sub_ermite_araignee_transformation"] = {
    name = "Transformation Araignée",
    rank = "S",
    max_level = 1,
    skill_point_cost = 2,
    category = "Transformations",
    icon = "ark_sub_hd/sub_ermite_araignee_transformation",

    levels = {
        [1] = {
            description = "Technique secrète de l'Ermite Araignée. Transforme l'utilisateur en araignée. 'E' pour poser une toile. L'araignée a ses propres PV : elle encaisse les coups à la place du lanceur, et la transformation prend fin quand ils tombent à zéro.",
            chakra_cost = 250,
            cooldown = 250,
            duration = 60,
            model = "models/arkaia/slayn/376/narutospider.mdl",
            damage_resistance = 40,
            health_bonus = 3000,
            move_speed_bonus = 1.8,
            cooldown_attack = 1.0,
            damage_punch = 700
        }
    }
}

SUB_JUTSU_TREE["sub_invisibilite"] = {
    name = "Jutsu d’Invisibilité",
    rank = "B",
    max_level = 5,
    skill_point_cost = 1,
    category = "Auras / Passifs",
    icon = "ark_sub_hd/sub_invisibilite",
    hors_limite = true,     -- ne prend pas de place de sous-jutsu (Slayn, 25/12/2026) ; reglable au hub

    levels = {
        [1] = {
            description = "Rend l’utilisateur partiellement invisible pendant une courte durée. Les mouvements rapides peuvent trahir sa position.",
            chakra_cost = 25,
            cooldown = 30,
            duration = 15,
        },

        [2] = {
            description = "L’invisibilité devient plus stable. L’utilisateur est plus difficile à détecter même en mouvement.",
            chakra_cost = 28,
            cooldown = 28,
            duration = 20,
        },

        [3] = {
            description = "Maîtrise intermédiaire de l’invisibilité. Les déplacements sont silencieux et les attaques surprennent plus facilement.",
            chakra_cost = 30,
            cooldown = 26,
            duration = 25,
            silent_steps = true
        },

        [4] = {
            description = "Invisibilité avancée. Le corps se fond presque totalement dans l’environnement, même à courte distance.",
            chakra_cost = 32,
            cooldown = 24,
            duration = 30,
            silent_steps = true
        },

        [5] = {
            description = "Maîtrise parfaite du Jutsu d’Invisibilité. L’utilisateur devient quasiment indétectable tant qu’il ne lance pas d’attaque.",
            chakra_cost = 35,
            cooldown = 22,
            duration = 35,
            silent_steps = true
        }
    }
}

SUB_JUTSU_TREE["sub_pression_chakra"] = {
    name = "Pression de Chakra",
    rank = "B",
    max_level = 5,
    skill_point_cost = 1,
    category = "Auras / Passifs",
    icon = "ark_sub_hd/sub_pression_chakra",

    levels = {
        [1] = {
            description = "Libère une pression de chakra oppressante qui perturbe la concentration des ennemis proches.",
            chakra_cost = 30,
            cooldown = 35,
            duration = 15,
            range = 600,
            chakra_drain = 2
        },

        [2] = {
            description = "La pression s’intensifie, ralentissant la récupération de chakra des adversaires affectés.",
            chakra_cost = 32,
            cooldown = 33,
            duration = 18,
            range = 700,
            chakra_drain = 3
        },

        [3] = {
            description = "Maîtrise intermédiaire de la Pression de Chakra. Les ennemis peinent à maintenir leurs techniques sous l’effet oppressant.",
            chakra_cost = 35,
            cooldown = 30,
            duration = 22,
            range = 800,
            chakra_drain = 4,
            cast_slow = 0.1
        },

        [4] = {
            description = "Pression de Chakra avancée. L’aura écrasante affaiblit fortement les flux de chakra ennemis.",
            chakra_cost = 38,
            cooldown = 28,
            duration = 26,
            range = 900,
            chakra_drain = 5,
            cast_slow = 0.15
        },

        [5] = {
            description = "Maîtrise parfaite de la Pression de Chakra. La domination spirituelle perturbe gravement toute utilisation de chakra à proximité.",
            chakra_cost = 40,
            cooldown = 25,
            duration = 30,
            range = 1000,
            chakra_drain = 6,
            cast_slow = 0.2
        }
    }
}

SUB_JUTSU_TREE["sub_rasengan"] = {
    name = "Rasengan",
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_rasengan",

    levels = {
        [1] = {
            description = "Concentre le chakra dans la paume pour former un Rasengan instable. Inflige de bons dégâts en mêlée.",
            chakra_cost = 30,
            cooldown = 180,
            damage = 265,
            range = 120,
            hitbox_scale = 1.2,
            duration = 4.0,
            speed = 300,
            knockback_power = 800,
            knockback_up = 400,
            world_collision = false
        },

        [2] = {
            description = "Le Rasengan gagne en stabilité et en puissance. L’impact est plus violent et repousse la cible.",
            chakra_cost = 32,
            cooldown = 180,
            damage = 300,
            range = 130,
            hitbox_scale = 1.4,
            duration = 4.0,
            speed = 1000,
            knockback_power = 1000,
            knockback_up = 450,
            world_collision = false
        },

        [3] = {
            description = "Maîtrise intermédiaire du Rasengan. La rotation du chakra provoque des dégâts internes accrus.",
            chakra_cost = 35,
            cooldown = 180,
            damage = 455,
            range = 140,
            hitbox_scale = 1.6,
            duration = 4.0,
            speed = 1000,
            knockback_power = 1200,
            knockback_up = 500,
            world_collision = false
        },

        [4] = {
            description = "Rasengan avancé. La sphère de chakra devient plus dense et dévastatrice à l’impact.",
            chakra_cost = 38,
            cooldown = 180,
            damage = 465,
            range = 150,
            hitbox_scale = 1.8,
            duration = 4.0,
            speed = 1000,
            knockback_power = 2000,
            knockback_up = 600,
            world_collision = false
        },

        [5] = {
            description = "Maîtrise parfaite du Rasengan. Une sphère de chakra extrêmement condensée inflige des dégâts massifs en mêlée.",
            chakra_cost = 40,
            cooldown = 180,
            damage = 475,
            range = 160,
            hitbox_scale = 2,
            duration = 4.0,
            speed = 1000,
            knockback_power = 2500,
            knockback_up = 700,
            world_collision = false
        }
    }
}

SUB_JUTSU_TREE["sub_kirin_foudre"] = {
    -- `nature` : rattache la technique a une gemme elementaire. Sans elle,
    -- seules les techniques des 5 arbres de nature en beneficiaient.
    nature = "Raiton",
    name = "Kirin de Foudre",
    rank = "X",
    max_level = 5,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_kirin_foudre",
    admin_only = true,
    hidden = true,

    levels = {
        [1] = {
            description = "Invoque une foudre céleste guidée par le chakra. Un éclair destructeur s’abat sur la zone ciblée.",
            chakra_cost = 45,
            cooldown = 60,
            damage = 800,
            range = 2500,
            hitbox_scale = 10,
            cast_time = 2.0,
            stun_duration = 0.5      -- 08/12 : repli du code rendu visible au panel (avant : cache)
        },

        [2] = {
            description = "La foudre devient plus précise et plus violente, augmentant les dégâts infligés à l’impact.",
            chakra_cost = 48,
            cooldown = 55,
            damage = 900,
            range = 2800,
            hitbox_scale = 11,
            cast_time = 2.0,
            stun_duration = 0.5      -- 08/12 : repli du code rendu visible au panel (avant : cache)
        },

        [3] = {
            description = "Maîtrise intermédiaire du Kirin. L’impact électrifie la zone et paralyse brièvement les ennemis touchés.",
            chakra_cost = 50,
            cooldown = 50,
            damage = 1000,
            range = 3000,
            hitbox_scale = 12,
            cast_time = 2.0,
            stun_duration = 3
        },

        [4] = {
            description = "Kirin avancé. La foudre céleste s’abat avec une violence extrême, ravageant une large zone.",
            chakra_cost = 52,
            cooldown = 45,
            damage = 1100,
            range = 3200,
            hitbox_scale = 13,
            cast_time = 2.0,
            stun_duration = 4
        },

        [5] = {
            description = "Maîtrise parfaite du Kirin de Foudre. Un dragon de foudre titanesque s’écrase depuis le ciel, annihilant la zone ciblée.",
            chakra_cost = 55,
            cooldown = 40,
            damage = 1250,
            range = 3500,
            hitbox_scale = 14,
            cast_time = 2.0,
            stun_duration = 5
        }
    }
}

SUB_JUTSU_TREE["sub_genjutsu"] = {
    name = "Genjutsu",
    rank = "B",
    max_level = 5,
    skill_point_cost = 1,
    category = "Genjutsu",
    icon = "ark_sub_hd/sub_genjutsu",
    hors_limite = true,     -- ne prend aucune des 2 places d'un membre de clan ou d'un heritier (sv_scroll_logic.lua)

    levels = {
        [1] = {
            description = "Plonge une personne dans une illusion où il ne reste que vous deux. Vous voyez tous les deux le même monde, celui de votre clan. Technique RP : impossible en combat, et le moindre coup brise l'illusion. Réutilisez le jutsu pour la lever.",
            chakra_cost = 60,
            cooldown = 3,
            range = 500,
            genjutsu_duree = 120,
            genjutsu_rupture = 1200
        },
        [2] = {
            description = "Maîtrise du Genjutsu. L'illusion porte plus loin et tient plus longtemps.",
            chakra_cost = 55,
            cooldown = 3,
            range = 550,
            genjutsu_duree = 150,
            genjutsu_rupture = 1200
        },
        [3] = {
            description = "Le Genjutsu prend racine plus profondément. Portée et durée améliorées, coût en chakra réduit.",
            chakra_cost = 50,
            cooldown = 3,
            range = 600,
            genjutsu_duree = 180,
            genjutsu_rupture = 1200
        },
        [4] = {
            description = "Genjutsu avancé. Portée, durée et efficacité accrues.",
            chakra_cost = 45,
            cooldown = 3,
            range = 650,
            genjutsu_duree = 240,
            genjutsu_rupture = 1200
        },
        [5] = {
            description = "Maîtrise absolue du Genjutsu. Portée et durée maximales, consommation réduite.",
            chakra_cost = 40,
            cooldown = 3,
            range = 700,
            genjutsu_duree = 300,
            genjutsu_rupture = 1200
        }
    }
}

SUB_JUTSU_TREE["sub_aura_rp"] = {
    name = "Pression de chakra",
    rank = "B",
    max_level = 5,
    skill_point_cost = 1,
    category = "Auras / Passifs",
    icon = "ark_sub_hd/sub_aura_rp",
    hors_limite = true,     -- ne prend aucune des 2 places d'un membre de clan ou d'un heritier (sv_scroll_logic.lua)

    levels = {
        [1] = {
            description = "Libère votre pression de chakra : une aura aux couleurs de votre clan vous enveloppe, et ceux qui vous approchent en sentent le poids. Technique RP : aucun effet de jeu, impossible en combat, elle retombe au premier coup. Relancez pour la retirer.",
            chakra_cost = 30,
            cooldown = 3,
            aura_duree = 30
        },
        [2] = {
            description = "Pression de chakra affermie, coût réduit.",
            chakra_cost = 28,
            cooldown = 3,
            aura_duree = 30
        },
        [3] = {
            description = "Pression de chakra maîtrisée, coût réduit.",
            chakra_cost = 25,
            cooldown = 3,
            aura_duree = 30
        },
        [4] = {
            description = "Pression de chakra avancée.",
            chakra_cost = 22,
            cooldown = 3,
            aura_duree = 30
        },
        [5] = {
            description = "Pression de chakra absolue : celle des plus grands ninjas.",
            chakra_cost = 20,
            cooldown = 3,
            aura_duree = 30
        }
    }
}

SUB_JUTSU_TREE["sub_zone_soin"] = {
    name = "Paume Régénératrice : Zone",
    rank = "B",
    max_level = 5,
    skill_point_cost = 1,
    category = "Soin / Support",
    icon = "ark_sub_hd/sub_zone_soin",

    levels = {
        [1] = {
            description = "Crée une petite zone de soin au sol qui régénère les alliés proches.",
            chakra_cost = 40,
            cooldown = 180,
            duration = 6,
            radius = 200,
            heal_percent = 3
        },
        [2] = {
            description = "La zone de soin est plus large et la régénération est plus efficace.",
            chakra_cost = 45,
            cooldown = 180,
            duration = 6,
            radius = 250,
            heal_percent = 4
        },
        [3] = {
            description = "Maîtrise intermédiaire de la zone de soin. Guérit les blessures plus rapidement.",
            chakra_cost = 50,
            cooldown = 180,
            duration = 6,
            radius = 300,
            heal_percent = 5
        },
        [4] = {
            description = "Zone de soin avancée. L'énergie curative est plus dense et durable.",
            chakra_cost = 55,
            cooldown = 180,
            duration = 6,
            radius = 350,
            heal_percent = 6
        },
        [5] = {
            description = "Maîtrise parfaite de la zone de soin. Une oasis de régénération capable de soigner même les blessures les plus graves.",
            chakra_cost = 60,
            cooldown = 180,
            duration = 6,
            radius = 400,
            heal_percent = 8
        }
    }
}

SUB_JUTSU_TREE["sub_invocation_clone_medecin"] = {
    name = "Invocation : Clones Médecins",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Soin / Support",
    icon = "ark_sub_hd/sub_invocation_clone_medecin",

    levels = {
        [1] = {
            description = "Invoque 3 clones médicaux fixes qui soignent automatiquement les alliés blessés à proximité. Chaque clone a 300 PV et une réserve de soin limitée.",
            chakra_cost = 100, cooldown = 180, duration = 20,
            heal_pool = 600, heal_radius = 250, heal_per_tick = 10,
            tick_interval = 0.5, max_targets = 2, max_caster_dist = 1200,
        },
        [2] = {
            description = "Clones renforcés : rayon de soin étendu, réserve et soin par tick augmentés.",
            chakra_cost = 115, cooldown = 175, duration = 25,
            heal_pool = 800, heal_radius = 300, heal_per_tick = 12,
            tick_interval = 0.5, max_targets = 2, max_caster_dist = 1300,
        },
        [3] = {
            description = "Maîtrise des clones médicaux : large rayon, réserve maximale, soin massif par tick.",
            chakra_cost = 130, cooldown = 170, duration = 30,
            heal_pool = 1100, heal_radius = 350, heal_per_tick = 15,
            tick_interval = 0.45, max_targets = 2, max_caster_dist = 1400,
        },
    }
}

SUB_JUTSU_TREE["sub_kamui"] = {
    name = "Kamui",
    rank = "S",
    max_level = 1,
    skill_point_cost = 2,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_kamui",

    levels = {
        [1] = {
            description = "Technique d'espace-temps permettant de devenir intangible. Pendant l'activation, vous passez à travers les attaques et les joueurs.",
            chakra_cost = 100,
            cooldown = 15
        }
    }
}

SUB_JUTSU_TREE["sub_kamui_intangibility"] = {
    name = "Intangibilité Kamui",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_kamui_intangibility",

    levels = {
        [1] = {
            description = "Entrez dans la dimension de Kamui pendant 1 minute. Activez ou désactivez l'intangibilité à volonté en recliquant. Invisible et insensible aux dégâts lorsqu'intangible.",
            chakra_cost = 80,
            cooldown    = 60,
            duration    = 60,
            toggle_cooldown = 0.5,
        },
        [2] = {
            description = "Maîtrise du Kamui dimensionnel. Mode actif 1 minute, rechargement réduit.",
            chakra_cost = 100,
            cooldown    = 55,
            duration    = 60,
            toggle_cooldown = 0.5,
        },
        [3] = {
            description = "Intangibilité parfaite. La dimension de Kamui vous accueille pendant 1 minute entière avec un rechargement minimal.",
            chakra_cost = 120,
            cooldown    = 50,
            duration    = 60,
            toggle_cooldown = 0.5,
        },
    }
}

SUB_JUTSU_TREE["sub_kurama_chakra_sup"] = {
    name = "Chakra Supplémentaire",
    rank = "C",
    max_level = 5,
    skill_point_cost = 1,
    category = "Auras / Passifs",
    icon = "ark_sub_hd/sub_kurama_chakra_sup",
    hidden = true,

    levels = {
        [1] = {
            description = "Un surplus de chakra démoniaque commence à circuler. Régénère lentement le chakra et affiche une aura.",
            chakra_cost = 0,
            cooldown = 30,
            chakra_regen = 5,
            duration = 60
        },
        [2] = {
            description = "Le flux de chakra démoniaque s'intensifie.",
            chakra_cost = 0,
            cooldown = 60,
            chakra_regen = 10,
            duration = 70
        },
        [3] = {
            description = "Maîtrise intermédiaire du chakra de Kurama.",
            chakra_cost = 0,
            cooldown = 80,
            chakra_regen = 15,
            duration = 80
        },
        [4] = {
            description = "Le chakra démoniaque bouillonne en vous.",
            chakra_cost = 0,
            cooldown = 100,
            chakra_regen = 20,
            duration = 90
        },
        [5] = {
            description = "Maîtrise parfaite du chakra supplémentaire de Kurama.",
            chakra_cost = 0,
            cooldown = 120,
            chakra_regen = 25,
            duration = 100
        }
    }
}

SUB_JUTSU_TREE["sub_kurama_transformation"] = {
    name = "Transformation Kurama",
    rank = "S",
    max_level = 1,
    skill_point_cost = 2,
    category = "Transformations",
    icon = "ark_sub_hd/sub_kurama_transformation",

    levels = {
        [1] = {
            description = "Prenez la forme du Renard à Neuf Queues. Force dévastatrice (Clic G/D), rayon d'attaque augmenté et Bijuu Dama (Touche E). Touche R pour reprendre forme humaine.",
            chakra_cost = 400,
            cooldown = 0,
            duration = 120,
            model = "models/arkaia/slayn/360/kurama.mdl",
            -- Reserve de PV propre a la forme, comme les autres invocations
            -- majeures : les PV du personnage sont mis de cote et rendus
            -- intacts a la sortie. Tomber a zero met fin a la transformation,
            -- il ne tue pas le joueur.
            health = 45000,
            resistance = 0.55,
            damage_physical = 1200,
            damage_bijuu_dama = 1500,
            physical_radius = 600,
            move_speed_bonus = 2.0,
            cooldown_bijuu_dama = 5
        }
    }
}

SUB_JUTSU_TREE["sub_transformation_enma"] = {
    name = "Transformation Singe Enma",
    rank = "S",
    max_level = 1,
    skill_point_cost = 2,
    category = "Transformations",
    icon = "ark_sub_hd/sub_transformation_enma",

    levels = {
        [1] = {
            description = "Invoque la puissance du Roi des Singes : votre corps se métamorphose en un singe immense. Vous conservez toutes vos techniques et combos de combat, mais avec une force, une résistance et une endurance décuplées. Relancez la technique (ou touche E) pour reprendre forme humaine.",
            chakra_cost            = 250,
            cooldown               = 180,
            duration               = 30,
            resistance             = 0.80,
            move_speed_bonus       = 0.80,
            damage_bonus_physical  = 0.40,
            damage_bonus_jutsu     = 0.15,
            health                 = 60000,   -- reserve de PV de la forme (barre de boss visible par tout le serveur)
            knockback_power        = 1100,    -- repulsion de chaque coup
            knockback_up           = 420,
        }
    }
}

SUB_JUTSU_TREE["sub_multiclonage"] = {
    name = "Multi-Clonage",
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_multiclonage",

    levels = {
        [1] = {
            description = "Cree un clone a votre position. Vous pouvez vous deplacer librement pendant que le clone reste sur place. Le clone disparait au premier coup recu.",
            chakra_cost = 120,
            cooldown = 30,
            duration = 20,
            clone_hp = 300,
            range = 6000,
        },

        [2] = {
            description = "Clone ameliore avec une duree prolongee.",
            chakra_cost = 120,
            cooldown = 35,
            duration = 30,
            clone_hp = 300,
            range = 6000,
        },

        [3] = {
            description = "Maitrise intermediaire du multiclonage.",
            chakra_cost = 120,
            cooldown = 40,
            duration = 40,
            clone_hp = 300,
            range = 6000,
        },

        [4] = {
            description = "Clone capable de tromper l'adversaire plus longtemps.",
            chakra_cost = 120,
            cooldown = 45,
            duration = 50,
            clone_hp = 300,
            range = 6000,
        },

        [5] = {
            description = "Multi-Clonage Supra : Clone parfait avec une duree maximale.",
            chakra_cost = 120,
            cooldown = 50,
            duration = 60,
            clone_hp = 300,
            range = 6000,
        }
    }
}

SUB_JUTSU_TREE["sub_narutocat_transformation"] = {
    name = "Métamorphose Chat",
    rank = "B",
    max_level = 1,
    skill_point_cost = 1,
    category = "Transformations",
    icon = "ark_sub_hd/sub_narutocat_transformation",

    levels = {
        [1] = {
            description = "Métamorphose en chat. Click gauche pour griffer (petits dégâts), click droit pour miauler. Appuyez sur E pour reprendre forme humaine.",
            chakra_cost = 20,
            cooldown = 10,
            model = "models/slayn/arkaia/arkaia_narutocat/arkaia_narutocat.mdl",
            speed_bonus = 200,
            claw_damage = 10,
            claw_cooldown = 0.8,
            meow_cooldown = 1.5,
        }
    }
}

SUB_JUTSU_TREE["sub_metamorphose_oiseau"] = {
    name = "Métamorphose en Oiseau",
    rank = "B",
    max_level = 1,
    skill_point_cost = 1,
    category = "Transformations",
    icon = "ark_sub_hd/sub_metamorphose_oiseau",

    levels = {
        [1] = {
            description = "Un seul rang. Après mudras : forme aigle en mode vol (MOVETYPE_FLY, sans gravité). Maintenir SHIFT : +30 % de vitesse. [E] : piqué — fin de forme à l’atterrissage. Relancer le sort annule si tu n’es pas en piqué.",
            chakra_cost = 35,
            cooldown = 28,
            model = "models/slayn/arkaia/arkaia_aigleninja7/arkaia_aigleninja7.mdl",
            -- Vitesse de vol de base (ajoutée via SpeedLayers.bird_morph)
            speed_bonus = 120,
            -- Vitesse initiale du piqué (IN_USE) en unités/s
            dive_speed = 1650,
            -- Multiplicateur de vitesse en vol quand SHIFT est maintenu
            sprint_speed_mult = 1.3,
            -- Accélération en vol libre (SetupMove)
            fly_accel = 38,
            -- Freinage en vol libre quand aucune direction n’est pressée
            fly_drag = 9,
            -- Échelle du modèle oiseau (rendu client)
            model_scale = 0.5,
            -- Durée max d’un piqué avant retour forcé en forme humaine (s)
            dive_timeout = 12,
            -- Délai après le début du piqué avant que l’atterrissage soit détecté (s)
            dive_warmup = 0.18,
            -- Durée max de la forme oiseau avant retour automatique en humain (s)
            duration = 30,
        }
    }
}

SUB_JUTSU_TREE["sub_invocation_palourde"] = {
    name = "Invocation de Palourde",
    rank = "S",
    max_level = 1,
    skill_point_cost = 2,
    category = "Invocations",
    icon = "ark_sub_hd/sub_invocation_palourde",

    levels = {
        [1] = {
            description = "Invoque la Palourde Géante qui vous protège dans une brume mystique. À l'intérieur, vous devenez invisible et régénérez vos HP.",
            chakra_cost = 150,
            cooldown = 180,
            duration = 60,
            model = "models/arkaia/slayn/83/palourde.mdl",
            health_regen_per_tick = 5,
            -- Plus de `chakra_drain` : la palourde ne consomme plus rien une
            -- fois posee, elle tient sa duree (Slayn, 12 septembre).
            particle = "arkaia_pinksmoke_zone_player"
        }
    }
}

-- INVOCATION : MEGALODONS (`sub_hoshigaki_requin_bleu`) : sortie des sub-jutsus le
-- 13/11/2026. Elle s'apprend desormais dans l'arbre du clan Hoshigaki (rang A,
-- tokubetsu_jonin), en points de competence, et n'est plus ouverte hors du clan.
-- Sa configuration vit dans ark_jutsu_clans/lua/config/sh_clans_config.lua. Les
-- vieux rouleaux sont refuses avec un message (sh_scroll_config.lua,
-- sv_scroll_logic.lua) ; les porteurs sont repris au chargement du personnage.

SUB_JUTSU_TREE["sub_berserker_transformation"] = {
    name = "Transformation Berserker",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Transformations",
    icon = "ark_sub_hd/sub_berserker_transformation",

    levels = {
        [1] = {
            description = "Libère une énergie explosive et entre en état berserker. Projette et blesse les ennemis proches à l'activation. Augmente les dégâts taïjutsu, ninjutsu et la vitesse de déplacement.",
            chakra_cost = 80,
            cooldown = 90,
            duration = 20,
            blast_radius = 250,
            blast_damage = 150,
            blast_knockback = 500,
            blast_knockback_up = 250,
            damage_bonus_physical = 0.20,
            damage_bonus_jutsu = 0.15,
            move_speed_bonus = 0.20
        },

        [2] = {
            description = "L'explosion d'activation est plus puissante. Les capacités de combat sont décuplées et la durée de la transformation augmente.",
            chakra_cost = 100,
            cooldown = 100,
            duration = 30,
            blast_radius = 300,
            blast_damage = 200,
            blast_knockback = 650,
            blast_knockback_up = 300,
            damage_bonus_physical = 0.30,
            damage_bonus_jutsu = 0.25,
            move_speed_bonus = 0.30
        },

        [3] = {
            description = "Maîtrise parfaite de la Transformation Berserker. L'onde de choc dévaste les alliés proches, les bonus de combat sont extrêmes et la vitesse de déplacement atteint son pic.",
            chakra_cost = 120,
            cooldown = 120,
            duration = 40,
            blast_radius = 350,
            blast_damage = 250,
            blast_knockback = 800,
            blast_knockback_up = 350,
            damage_bonus_physical = 0.40,
            damage_bonus_jutsu = 0.35,
            move_speed_bonus = 0.40
        }
    }
}

SUB_JUTSU_TREE["sub_aura_soin"] = {
    name = "Oasis du Désert",
    rank = "B",
    max_level = 5,
    skill_point_cost = 1,
    category = "Soin / Support",
    icon = "ark_sub_hd/sub_aura_soin",

    levels = {
        [1] = {
            description = "Canalise une aura curative autour de soi. Soigne en continu soi-même et les alliés proches en % de PV max, avec une légère résistance et vitesse. Consomme du chakra en continu. Réactivable après un cooldown.",
            chakra_cost = 30,
            cooldown = 180,
            duration = 45,
            chakra_drain = 15,
            radius = 250,
            heal_percent = 2,
            damage_resistance = 5,
            move_speed_bonus = 0.05
        },
        [2] = {
            description = "L'aura curative s'intensifie. Le rayon de soin augmente et la régénération est plus efficace.",
            chakra_cost = 25,
            cooldown = 180,
            duration = 50,
            chakra_drain = 13,
            radius = 300,
            heal_percent = 2.5,
            damage_resistance = 7,
            move_speed_bonus = 0.07
        },
        [3] = {
            description = "Maîtrise intermédiaire de l'Oasis du Désert. La zone de soin couvre une plus grande surface et les blessures se referment plus vite.",
            chakra_cost = 25,
            cooldown = 180,
            duration = 55,
            chakra_drain = 12,
            radius = 350,
            heal_percent = 3,
            damage_resistance = 10,
            move_speed_bonus = 0.10
        },
        [4] = {
            description = "L'énergie curative devient plus dense. La résistance du soigneur augmente et la zone de soin s'étend considérablement.",
            chakra_cost = 20,
            cooldown = 180,
            duration = 60,
            chakra_drain = 10,
            radius = 400,
            heal_percent = 3.5,
            damage_resistance = 12,
            move_speed_bonus = 0.12
        },
        [5] = {
            description = "Maîtrise parfaite de l'Oasis du Désert. Une aura curative puissante enveloppe la zone, régénérant efficacement tous les alliés. Le soigneur bénéficie d'une résistance et d'une vitesse remarquables.",
            chakra_cost = 20,
            cooldown = 180,
            duration = 65,
            chakra_drain = 8,
            radius = 450,
            heal_percent = 4,
            damage_resistance = 15,
            move_speed_bonus = 0.15
        }
    }
}

SUB_JUTSU_TREE["sub_rasenshuriken"] = {
    name = "Rasenshuriken",
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_rasenshuriken",

    levels = {
        [1] = {
            description = "Concentre le chakra Futon dans un Rasengan, créant un shuriken de vent dévastateur. S'élève dans les airs et le projette au sol.",
            chakra_cost = 50,
            cooldown = 180,
            damage = 500,
            radius = 250,
            ascent_height = 600,
            cast_time = 3.0,
            knockback_power = 800,
            knockback_up = 400
        },
        [2] = {
            description = "Rasenshuriken renforcé. Le shuriken de vent est plus large et plus puissant, et se forme plus vite.",
            chakra_cost = 55,
            cooldown = 180,
            damage = 600,
            radius = 300,
            ascent_height = 650,
            cast_time = 2.8,
            knockback_power = 900,
            knockback_up = 450
        },
        [3] = {
            description = "Maîtrise intermédiaire du Rasenshuriken. Le vent tranchant inflige des dégâts cellulaires accrus à l'impact.",
            chakra_cost = 60,
            cooldown = 180,
            damage = 700,
            radius = 350,
            ascent_height = 700,
            cast_time = 2.5,
            knockback_power = 1000,
            knockback_up = 500
        },
        [4] = {
            description = "Rasenshuriken avancé. La sphère de vent est plus dense et l'explosion couvre une zone massive.",
            chakra_cost = 65,
            cooldown = 180,
            damage = 800,
            radius = 400,
            ascent_height = 750,
            cast_time = 2.2,
            knockback_power = 1100,
            knockback_up = 550
        },
        [5] = {
            description = "Maîtrise parfaite du Rasenshuriken. Un shuriken de vent colossal s'abat depuis les cieux, annihilant tout dans sa zone d'impact.",
            chakra_cost = 70,
            cooldown = 180,
            damage = 900,
            radius = 450,
            ascent_height = 800,
            cast_time = 2.0,
            knockback_power = 1200,
            knockback_up = 600
        }
    }
}

SUB_JUTSU_TREE["sub_invocation_salamandre"] = {
    name = "Invocation Salamandre",
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Invocations",
    icon = "ark_sub_hd/sub_invocation_salamandre",

    levels = {
        [1] = {
            description = "Invoque une petite salamandre compagnon. Attaque basique en mêlée. Approchez-vous et appuyez sur E pour monter.",
            chakra_cost       = 150,
            cooldown          = 180,
            duration          = 30,
            model             = "models/slayn/arkaia/arkaia_salamandre/arkaia_salamandre.mdl",
            model_scale       = 0.5,
            -- PV propres : montee, elle encaisse a la place du cavalier
            health            = 1500,
            -- Mêlée
            damage_attack     = 300,
            cooldown_attack   = 1.5,
            -- Monture
            move_speed_bonus  = 100,
            -- Balle de poison (clic gauche monté)
            balle_cooldown        = 2,
            balle_damage          = 80,
            balle_poison_damage   = 15,
            balle_poison_ticks    = 4,
            balle_poison_interval = 1,
            -- Crachat de poison (clic droit monté)
            crachat_cooldown      = 8,
            crachat_damage        = 100,
            crachat_aoe_radius    = 200,
            crachat_aoe_damage    = 50,
            -- Souffle (E monté)
            souffle_cooldown      = 12,
            souffle_duration      = 3,
            souffle_cone_length   = 275,
            souffle_tick_interval = 0.5,
            souffle_tick_damage   = 10,
            souffle_slow_amount   = 0.5,
            souffle_slow_duration = 1.5,
            -- Zone de poison (laissée au sol par crachat/balle)
            zone_radius           = 150,
            zone_duration         = 6,
            zone_tick_interval    = 1,
            zone_tick_damage      = 10,
            zone_slow_amount      = 0.7,
            zone_slow_duration    = 2,
        },

        [2] = {
            description = "La salamandre grandit. Dégâts et durée améliorés.",
            chakra_cost       = 200,
            cooldown          = 200,
            duration          = 40,
            model             = "models/slayn/arkaia/arkaia_salamandre/arkaia_salamandre.mdl",
            model_scale       = 0.7,
            -- PV propres : montee, elle encaisse a la place du cavalier
            health            = 2500,
            -- Mêlée
            damage_attack     = 450,
            cooldown_attack   = 1.3,
            -- Monture
            move_speed_bonus  = 140,
            -- Balle de poison
            balle_cooldown        = 2,
            balle_damage          = 120,
            balle_poison_damage   = 22,
            balle_poison_ticks    = 4,
            balle_poison_interval = 1,
            -- Crachat de poison
            crachat_cooldown      = 8,
            crachat_damage        = 150,
            crachat_aoe_radius    = 215,
            crachat_aoe_damage    = 75,
            -- Souffle
            souffle_cooldown      = 12,
            souffle_duration      = 3.5,
            souffle_cone_length   = 300,
            souffle_tick_interval = 0.5,
            souffle_tick_damage   = 15,
            souffle_slow_amount   = 0.5,
            souffle_slow_duration = 1.5,
            -- Zone de poison
            zone_radius           = 165,
            zone_duration         = 7,
            zone_tick_interval    = 1,
            zone_tick_damage      = 15,
            zone_slow_amount      = 0.7,
            zone_slow_duration    = 2,
        },

        [3] = {
            description = "Salamandre de taille imposante. Dégâts renforcés et vitesse accrue.",
            chakra_cost       = 250,
            cooldown          = 220,
            duration          = 50,
            model             = "models/slayn/arkaia/arkaia_salamandre/arkaia_salamandre.mdl",
            model_scale       = 1.0,
            -- PV propres : montee, elle encaisse a la place du cavalier
            health            = 3500,
            -- Mêlée
            damage_attack     = 600,
            cooldown_attack   = 1.1,
            -- Monture
            move_speed_bonus  = 180,
            -- Balle de poison
            balle_cooldown        = 1.8,
            balle_damage          = 160,
            balle_poison_damage   = 30,
            balle_poison_ticks    = 5,
            balle_poison_interval = 1,
            -- Crachat de poison
            crachat_cooldown      = 7,
            crachat_damage        = 200,
            crachat_aoe_radius    = 230,
            crachat_aoe_damage    = 100,
            -- Souffle
            souffle_cooldown      = 11,
            souffle_duration      = 4,
            souffle_cone_length   = 325,
            souffle_tick_interval = 0.5,
            souffle_tick_damage   = 20,
            souffle_slow_amount   = 0.45,
            souffle_slow_duration = 2,
            -- Zone de poison
            zone_radius           = 175,
            zone_duration         = 7,
            zone_tick_interval    = 1,
            zone_tick_damage      = 20,
            zone_slow_amount      = 0.65,
            zone_slow_duration    = 2.5,
        },

        [4] = {
            description = "La salamandre atteint une taille redoutable. Puissance de frappe dévastatrice.",
            chakra_cost       = 300,
            cooldown          = 240,
            duration          = 60,
            model             = "models/slayn/arkaia/arkaia_salamandre/arkaia_salamandre.mdl",
            model_scale       = 1.3,
            -- PV propres : montee, elle encaisse a la place du cavalier
            health            = 5000,
            -- Mêlée
            damage_attack     = 800,
            cooldown_attack   = 1.0,
            -- Monture
            move_speed_bonus  = 220,
            -- Balle de poison
            balle_cooldown        = 1.6,
            balle_damage          = 210,
            balle_poison_damage   = 40,
            balle_poison_ticks    = 5,
            balle_poison_interval = 1,
            -- Crachat de poison
            crachat_cooldown      = 7,
            crachat_damage        = 267,
            crachat_aoe_radius    = 250,
            crachat_aoe_damage    = 133,
            -- Souffle
            souffle_cooldown      = 10,
            souffle_duration      = 4.5,
            souffle_cone_length   = 350,
            souffle_tick_interval = 0.5,
            souffle_tick_damage   = 27,
            souffle_slow_amount   = 0.4,
            souffle_slow_duration = 2,
            -- Zone de poison
            zone_radius           = 190,
            zone_duration         = 8,
            zone_tick_interval    = 1,
            zone_tick_damage      = 27,
            zone_slow_amount      = 0.65,
            zone_slow_duration    = 2.5,
        },

        [5] = {
            description = "Invocation suprême : salamandre colossale. Dégâts massifs et endurance maximale.",
            chakra_cost       = 350,
            cooldown          = 260,
            duration          = 75,
            model             = "models/slayn/arkaia/arkaia_salamandre/arkaia_salamandre.mdl",
            model_scale       = 1.6,
            -- PV propres : montee, elle encaisse a la place du cavalier
            health            = 7000,
            -- Mêlée
            damage_attack     = 1000,
            cooldown_attack   = 0.8,
            -- Monture
            move_speed_bonus  = 260,
            -- Balle de poison
            balle_cooldown        = 1.5,
            balle_damage          = 267,
            balle_poison_damage   = 50,
            balle_poison_ticks    = 6,
            balle_poison_interval = 1,
            -- Crachat de poison
            crachat_cooldown      = 6,
            crachat_damage        = 333,
            crachat_aoe_radius    = 270,
            crachat_aoe_damage    = 167,
            -- Souffle
            souffle_cooldown      = 9,
            souffle_duration      = 5,
            souffle_cone_length   = 375,
            souffle_tick_interval = 0.5,
            souffle_tick_damage   = 33,
            souffle_slow_amount   = 0.35,
            souffle_slow_duration = 2.5,
            -- Zone de poison
            zone_radius           = 200,
            zone_duration         = 9,
            zone_tick_interval    = 1,
            zone_tick_damage      = 33,
            zone_slow_amount      = 0.6,
            zone_slow_duration    = 3,
        }
    }
}

SUB_JUTSU_TREE["sub_invocation_taureau"] = {
    name             = "Invocation Taureau",
    rank             = "S",
    max_level        = 5,
    skill_point_cost = 2,
    category = "Invocations",
    icon             = "ark_sub_hd/sub_invocation_taureau",

    levels = {
        [1] = {
            description          = "Se transforme en taureau de combat. Clic gauche : frappe. E : séisme. R : ruée dévastatrice (vitesse x2.2, grosse hitbox, 2 s).",
            chakra_cost          = 150,
            cooldown             = 180,
            duration             = 30,
            model                = "models/fire_model/arkaia/kohaku/fuma_inv.mdl",
            model_scale          = 0.70,
            health               = 1500,
            damage_attack        = 80,
            cooldown_attack      = 1.2,
            move_speed_bonus     = 1.3,
            seisme_damage        = 40,
            seisme_radius        = 350,
            seisme_stun_duration = 2.5,
            seisme_cooldown      = 20,
            ruee_damage          = 150,
            ruee_duration        = 2.0,
            ruee_speed_mult      = 2.2,
            ruee_hitbox_radius   = 150,
            ruee_cooldown        = 22,
        },

        [2] = {
            description          = "Le taureau gagne en puissance. Dégâts et durée améliorés. Ruée plus rapide (x2.4, 2.2 s).",
            chakra_cost          = 200,
            cooldown             = 200,
            duration             = 40,
            model                = "models/fire_model/arkaia/kohaku/fuma_inv.mdl",
            model_scale          = 0.80,
            health               = 2500,
            damage_attack        = 110,
            cooldown_attack      = 1.1,
            move_speed_bonus     = 1.4,
            seisme_damage        = 55,
            seisme_radius        = 380,
            seisme_stun_duration = 2.8,
            seisme_cooldown      = 18,
            ruee_damage          = 190,
            ruee_duration        = 2.2,
            ruee_speed_mult      = 2.4,
            ruee_hitbox_radius   = 155,
            ruee_cooldown        = 20,
        },

        [3] = {
            description          = "Taureau imposant. Frappe dévastatrice, séisme étendu. Ruée percutante (x2.6, 2.5 s).",
            chakra_cost          = 250,
            cooldown             = 220,
            duration             = 50,
            model                = "models/fire_model/arkaia/kohaku/fuma_inv.mdl",
            model_scale          = 0.90,
            health               = 3500,
            damage_attack        = 140,
            cooldown_attack      = 1.0,
            move_speed_bonus     = 1.5,
            seisme_damage        = 70,
            seisme_radius        = 410,
            seisme_stun_duration = 3.0,
            seisme_cooldown      = 16,
            ruee_damage          = 230,
            ruee_duration        = 2.5,
            ruee_speed_mult      = 2.6,
            ruee_hitbox_radius   = 160,
            ruee_cooldown        = 18,
        },

        [4] = {
            description          = "Puissance brute colossale. Séisme qui renverse tout. Ruée fulgurante (x2.8, 2.7 s).",
            chakra_cost          = 300,
            cooldown             = 240,
            duration             = 60,
            model                = "models/fire_model/arkaia/kohaku/fuma_inv.mdl",
            model_scale          = 1.00,
            health               = 5000,
            damage_attack        = 170,
            cooldown_attack      = 0.9,
            move_speed_bonus     = 1.6,
            seisme_damage        = 85,
            seisme_radius        = 440,
            seisme_stun_duration = 3.3,
            seisme_cooldown      = 15,
            ruee_damage          = 270,
            ruee_duration        = 2.7,
            ruee_speed_mult      = 2.8,
            ruee_hitbox_radius   = 170,
            ruee_cooldown        = 17,
        },

        [5] = {
            description          = "Invocation suprême : le Grand Taureau. Séisme dévastateur, dégâts massifs. Ruée suprême (x3.0, 3 s, zone écrasante).",
            chakra_cost          = 350,
            cooldown             = 260,
            duration             = 75,
            model                = "models/fire_model/arkaia/kohaku/fuma_inv.mdl",
            model_scale          = 1.15,
            health               = 7000,
            damage_attack        = 200,
            cooldown_attack      = 0.8,
            move_speed_bonus     = 1.8,
            seisme_damage        = 100,
            seisme_radius        = 480,
            seisme_stun_duration = 3.5,
            seisme_cooldown      = 14,
            ruee_damage          = 310,
            ruee_duration        = 3.0,
            ruee_speed_mult      = 3.0,
            ruee_hitbox_radius   = 180,
            ruee_cooldown        = 15,
        },
    }
}

SUB_JUTSU_TREE["sub_demon_poisson"] = {
    name = "Démon Poisson",
    rank = "S",
    max_level = 1,
    skill_point_cost = 2,
    category = "Invocations",
    icon = "ark_sub_hd/sub_demon_poisson",

    levels = {
        [1] = {
            description = "Transformation en Démon Poisson géant. Le joueur fusionne avec une créature aquatique colossale. Clic G : Morsure. Clic D : Éclaboussure aérienne. E : Tornades Suiton. Invincible dans l'eau.",
            chakra_cost = 300,
            cooldown = 200,
            duration = 90,
            chakra_drain = 8,
            model = "models/slayn/arkaia/arkaia_jutsu_suigetsu_blob/arkaia_jutsu_suigetsu_blob.mdl",
            model_scale = 4.0,
            damage_bite = 350,
            damage_splash = 300,
            damage_tornado = 150,
            splash_height = 1000,
            tornado_count = 14,
            resistance_physical = 70,
            resistance_jutsu = 70,
            move_speed_bonus = 1.8,
            cooldown_attack = 1.5,
            cooldown_splash = 3.0,
            cooldown_tornado = 6.0
        }
    }
}

SUB_JUTSU_TREE["sub_chute_foudroyante"] = {
    name = "Foudre Cryogénique",
    rank = "A",
    max_level = 3,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_chute_foudroyante",

    levels = {
        [1] = {
            description = "L'utilisateur se couvre de son Mode Chakra Raiton puis saisit son adversaire et l'envoie dans les airs. En utilisant sa force extrême, il fracasse ensuite sa tête sur le sol.",
            chakra_cost = 60,
            cooldown = 30,
            damage = 100,
            damage2 = 200,
            dash_speed = 2000,
            stun_duration = 2,
            slow_duration = 2,
            slow_factor = 0.4,
            down_velocity = 2500,
            down_forward_velocity = 1000
        },

        [2] = {
            description = "La charge Raiton est plus rapide et l'impact au sol inflige des dégâts accrus. Le stun de l'impact est prolongé.",
            chakra_cost = 55,
            cooldown = 28,
            damage = 150,
            damage2 = 300,
            dash_speed = 2300,
            stun_duration = 2.5,
            slow_duration = 3,
            slow_factor = 0.3,
            down_velocity = 2800,
            down_forward_velocity = 1200
        },

        [3] = {
            description = "Maîtrise parfaite de la Foudre Cryogénique. La vitesse de charge et la puissance de l'impact sont dévastatrices.",
            chakra_cost = 50,
            cooldown = 25,
            damage = 200,
            damage2 = 400,
            dash_speed = 2600,
            stun_duration = 3,
            slow_duration = 4,
            slow_factor = 0.2,
            down_velocity = 3000,
            down_forward_velocity = 1400
        }
    }
}

SUB_JUTSU_TREE["sub_loup_feu"] = {
    name = "Loup de Feu",
    rank = "S",
    max_level = 1,
    skill_point_cost = 2,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_loup_feu",

    levels = {
        [1] = {
            description = "Invoque un loup de feu qui traque automatiquement la cible située en face de soi. À l'impact, il inflige de lourds dégâts et étourdit la cible.",
            chakra_cost = 80,
            cooldown = 45,
            damage = 318,
            stun_duration = 6,
            range = 3000,
            track_speed = 1200,
            track_turn_rate = 5
        }
    }
}

SUB_JUTSU_TREE["sub_shukaku_aura_bestiale"] = {
    name = "Aura de Chakra Bestial",
    rank = "D",
    max_level = 3,
    skill_point_cost = 1,
    category = "Auras / Passifs",
    eq_category = "aura_shukaku_rp",
    icon = "ark_sub_hd/sub_shukaku_aura_bestiale",
    hors_limite = true,     -- ne prend pas de place de sous-jutsu (Slayn, 25/12/2026) ; reglable au hub

    levels = {
        [1] = {
            description = "Le Bijū libère une petite aura de chakra : légers bonus de dégâts et de vitesse. Les ninjas de rang faible (Genin / Chunin) subissent une pression similaire à la Pression de Chakra.",
            chakra_cost = 35,
            cooldown = 28,
            duration = 12,
            speed_bonus = 35,
            dmg_bonus_pct = 0.06,
            pressure_range = 420,
            pressure_chakra_drain = 1,
        },
        [2] = {
            description = "Aura plus dense : bonus accrus, rayon de pression élargi.",
            chakra_cost = 42,
            cooldown = 26,
            duration = 14,
            speed_bonus = 45,
            dmg_bonus_pct = 0.08,
            pressure_range = 480,
            pressure_chakra_drain = 1,
        },
        [3] = {
            description = "Aura bestiale maîtrisée : domination chakra et combat renforcés.",
            chakra_cost = 50,
            cooldown = 24,
            duration = 16,
            speed_bonus = 55,
            dmg_bonus_pct = 0.10,
            pressure_range = 540,
            pressure_chakra_drain = 2,
        },
    }
}

SUB_JUTSU_TREE["sub_shukaku_aura_bestiale_pvp"] = {
    name = "Aura de Chakra Bestial (PVP)",
    rank = "D",
    max_level = 3,
    skill_point_cost = 1,
    category = "Auras / Passifs",
    eq_category = "aura_shukaku_pvp",
    icon = "ark_sub_hd/sub_shukaku_aura_bestiale_pvp",
    hors_limite = true,     -- ne prend pas de place de sous-jutsu (Slayn, 25/12/2026) ; reglable au hub

    levels = {
        [1] = {
            description = "Version PVP : aura sable pure. Boost de dégâts et de vitesse sans pression sur les bas-rangs. Drain chakra continu, toggle on/off.",
            chakra_cost      = 35,
            cooldown         = 28,
            duration         = 20,
            speed_bonus      = 45,
            dmg_bonus_pct    = 0.06,
            drain_per_second = 40,
        },
        [2] = {
            description = "Buffs accrus, drain réduit.",
            chakra_cost      = 42,
            cooldown         = 26,
            duration         = 24,
            speed_bonus      = 60,
            dmg_bonus_pct    = 0.08,
            drain_per_second = 35,
        },
        [3] = {
            description = "Maîtrise PVP : vitesse et dégâts au max, drain minimal.",
            chakra_cost      = 50,
            cooldown         = 24,
            duration         = 30,
            speed_bonus      = 75,
            dmg_bonus_pct    = 0.10,
            drain_per_second = 30,
        },
    }
}

SUB_JUTSU_TREE["sub_shukaku_griffe_chakra"] = {
    name = "Griffe de Chakra",
    rank = "C",
    max_level = 3,
    skill_point_cost = 1,
    category = "Taijutsu",
    icon = "ark_sub_hd/sub_shukaku_griffe_chakra",

    levels = {
        [1] = {
            description = "Concentre le chakra du Bijū dans un membre et frappe : dégâts physiques élevés et projection puissante (même au sol).",
            chakra_cost = 45,
            cooldown = 18,
            damage = 95,
            range = 110,
            knock_horizontal = 920,
            knock_up = 220,
        },
        [2] = {
            description = "Griffe plus lourde : projection et dégâts augmentés.",
            chakra_cost = 52,
            cooldown = 16,
            damage = 130,
            range = 125,
            knock_horizontal = 1050,
            knock_up = 260,
        },
        [3] = {
            description = "Coup dévastateur : envoie valser même les combattants ancrés.",
            chakra_cost = 60,
            cooldown = 14,
            damage = 165,
            range = 140,
            knock_horizontal = 1180,
            knock_up = 300,
        },
    }
}

SUB_JUTSU_TREE["sub_shukaku_rugissement"] = {
    name = "Rugissement Démoniaque",
    rank = "B",
    max_level = 3,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_shukaku_rugissement",

    levels = {
        [1] = {
            description = "Onde de choc circulaire : repousse les ennemis proches et dissipe les techniques lancées par des Genin / Chunin dans la zone (projectiles type jutsu_*).",
            chakra_cost = 70,
            cooldown = 32,
            radius = 380,
            push_force = 720,
            damage = 40,
        },
        [2] = {
            description = "Rugissement plus large et plus brutal.",
            chakra_cost = 85,
            cooldown = 28,
            radius = 440,
            push_force = 880,
            damage = 55,
        },
        [3] = {
            description = "Onde massive : renvoie fortement et purge davantage de techniques faibles.",
            chakra_cost = 100,
            cooldown = 24,
            radius = 500,
            push_force = 1020,
            damage = 70,
        },
    }
}

SUB_JUTSU_TREE["sub_shukaku_bras_biju"] = {
    name = "Bras de Chakra du Bijū",
    rank = "A",
    max_level = 3,
    skill_point_cost = 1,
    category = "Taijutsu",
    icon = "ark_sub_hd/sub_shukaku_bras_biju",

    levels = {
        [1] = {
            description = "Projette un bras de chakra : attrape un ennemi au regard, inflige des dégâts sur la durée, vole vie et chakra. Sans cible ennemie : bouclier de résistance sur soi.",
            chakra_cost = 120,
            cooldown = 42,
            range = 420,
            grab_duration = 2.4,
            tick_damage = 38,
            tick_interval = 0.45,
            heal_per_tick = 18,
            chakra_steal_per_tick = 12,
            shield_duration = 3.5,
            shield_resist_pct = 0.18,
        },
        [2] = {
            description = "Emprise et drain renforcés ; bouclier plus durable.",
            chakra_cost = 140,
            cooldown = 38,
            range = 460,
            grab_duration = 2.8,
            tick_damage = 48,
            tick_interval = 0.4,
            heal_per_tick = 24,
            chakra_steal_per_tick = 16,
            shield_duration = 4.0,
            shield_resist_pct = 0.22,
        },
        [3] = {
            description = "Bras du Bijū à pleine puissance : contrôle total sur la cible ou protection massive.",
            chakra_cost = 165,
            cooldown = 34,
            range = 500,
            grab_duration = 3.2,
            tick_damage = 58,
            tick_interval = 0.38,
            heal_per_tick = 30,
            chakra_steal_per_tick = 20,
            shield_duration = 4.5,
            shield_resist_pct = 0.26,
        },
    }
}

SUB_JUTSU_TREE["sub_shukaku_transformation_partielle"] = {
    name = "Transformation Partielle du Bijū",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Transformations",
    icon = "ark_sub_hd/sub_shukaku_transformation_partielle",

    levels = {
        [1] = {
            description = "Libère une partie de la forme du Bijū (Shukaku : privilégie résistance). Force, vitesse et résistance fortement augmentées ; coût en chakra élevé.",
            chakra_cost = 180,
            cooldown = 95,
            duration = 14,
            drain_per_second = 22,
            speed_bonus = 120,
            dmg_bonus_pct = 0.22,
            resist_bonus_pct = 0.28,
            biju_profile = "shukaku",
        },
        [2] = {
            description = "Transformation plus stable ; endurance du sable renforcée.",
            chakra_cost = 200,
            cooldown = 85,
            duration = 16,
            drain_per_second = 26,
            speed_bonus = 140,
            dmg_bonus_pct = 0.26,
            resist_bonus_pct = 0.32,
            biju_profile = "shukaku",
        },
        [3] = {
            description = "Manifestation majeure du Bijū : puissance terrifiante au prix d’un drain chakra extrême.",
            chakra_cost = 230,
            cooldown = 75,
            duration = 18,
            drain_per_second = 30,
            speed_bonus = 160,
            dmg_bonus_pct = 0.30,
            resist_bonus_pct = 0.36,
            biju_profile = "shukaku",
        },
    }
}

SUB_JUTSU_TREE["sub_shukaku_hand"] = {
    name = "Main de Shukaku",
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_shukaku_hand",

    levels = {
        [1] = { description = "Des mains de sable émergent du sol pour immobiliser la cible.\n[PvP] Stun + dégâts sur la cible visée.", chakra_cost = 200, damage = 100, duration = 2, range = 700, cooldown = 60 },
        [2] = { description = "Étreinte du sable renforcée.\n[PvP] Durée et dégâts augmentés.", chakra_cost = 230, damage = 130, duration = 2.5, range = 750, cooldown = 55 },
        [3] = { description = "Emprise du Ichibi.\n[PvP] Immobilisation prolongée.", chakra_cost = 260, damage = 160, duration = 3, range = 800, cooldown = 50 },
        [4] = { description = "Mâchoire de sable inévitable.\n[PvP] Portée et stun accrus.", chakra_cost = 300, damage = 200, duration = 3.5, range = 850, cooldown = 45 },
        [5] = { description = "Maîtrise de la Main de Shukaku.\n[PvP] Emprise totale — stun dévastateur.", chakra_cost = 350, damage = 250, duration = 4, range = 900, cooldown = 40 },
    }
}

SUB_JUTSU_TREE["sub_shukaku_invoc"] = {
    name = "Invocation : Shukaku",
    rank = "SSS+",
    max_level = 5,
    skill_point_cost = 1,
    category = "Invocations",
    icon = "ark_sub_hd/sub_shukaku_invoc",

    levels = {
        [1] = { description = "Invoque le Ichibi Shukaku.\n[PvP] Transformation complète : attaques AoE + projectiles.", chakra_cost = 500, damage = 2000, health = 40000, duration = 20, resistance = 0.6, speed = 1.3, proj_damage = 1500, proj_radius = 800, proj_cooldown = 6, cooldown = 600 },
        [2] = { description = "Forme du Ichibi renforcée.\n[PvP] Plus de santé et de puissance.", chakra_cost = 600, damage = 2000, health = 40000, duration = 25, resistance = 0.55, speed = 1.4, proj_damage = 1500, proj_radius = 800, proj_cooldown = 5, cooldown = 550 },
        [3] = { description = "Shukaku en rage.\n[PvP] Durée et résistance accrues.", chakra_cost = 700, damage = 2000, health = 40000, duration = 30, resistance = 0.5, speed = 1.5, proj_damage = 1500, proj_radius = 800, proj_cooldown = 5, cooldown = 500 },
        [4] = { description = "Forme quasi parfaite du Bijuu.\n[PvP] Dégâts dévastateurs.", chakra_cost = 850, damage = 2000, health = 40000, duration = 35, resistance = 0.45, speed = 1.6, proj_damage = 1500, proj_radius = 800, proj_cooldown = 4, cooldown = 450 },
        [5] = { description = "Maîtrise ultime : Shukaku Suprême.\n[PvP] Le Bijuu dans toute sa puissance.", chakra_cost = 1000, damage = 2000, health = 40000, duration = 45, resistance = 0.4, speed = 1.8, proj_damage = 1500, proj_radius = 800, proj_cooldown = 3, cooldown = 400 },
    }
}

SUB_JUTSU_TREE["sub_pillule_chakra"] = {
    name = "Pillule de Chakra",
    rank = "D",
    max_level = 3,
    skill_point_cost = 1,
    category = "Soin / Support",
    icon = "ark_sub_hd/sub_pillule_chakra",

    levels = {
        [1] = {
            description = "Cast une pilule en main, la lance en bouche et reçoit un buff aléatoire (1/4) : Dégâts Jutsu, Dégâts Physique, Résistance ou Régénération.",
            chakra_cost            = 50,
            cooldown               = 60,
            duration               = 10,
            bonus_jutsu_dmg_pct    = 0.30,
            bonus_physical_dmg_pct = 0.30,
            bonus_resist_pct       = 0.20,
            bonus_regen_per_tick   = 5,
            regen_tick_rate        = 2.0,
        },
        [2] = {
            description = "Effets renforcés et durée plus longue.",
            chakra_cost            = 50,
            cooldown               = 50,
            duration               = 14,
            bonus_jutsu_dmg_pct    = 0.40,
            bonus_physical_dmg_pct = 0.40,
            bonus_resist_pct       = 0.25,
            bonus_regen_per_tick   = 7,
            regen_tick_rate        = 2.0,
        },
        [3] = {
            description = "Buffs maximum, cooldown réduit.",
            chakra_cost            = 50,
            cooldown               = 40,
            duration               = 18,
            bonus_jutsu_dmg_pct    = 0.50,
            bonus_physical_dmg_pct = 0.50,
            bonus_resist_pct       = 0.30,
            bonus_regen_per_tick   = 10,
            regen_tick_rate        = 2.0,
        },
    },
}

SUB_JUTSU_TREE["sub_isobu_aura_chakra"] = {
    name = "Aura du Chakra Sanbi",
    rank = "D",
    max_level = 3,
    skill_point_cost = 1,
    category = "Auras / Passifs",
    eq_category = "aura_sanbi_rp",
    icon = "ark_sub_hd/sub_isobu_aura_chakra",

    levels = {
        [1] = {
            description = "Le Sanbi libère son aura. Cri puissant, secousse, particules rouges. Buffs : vitesse + dégâts + résistance. Drain chakra continu, toggle on/off.",
            chakra_cost = 35, cooldown = 28, duration = 20,
            speed_bonus = 50, dmg_bonus_pct = 0.06, resist_bonus_pct = 0.20,
            drain_per_second = 40,
            pressure_range = 420, pressure_chakra_drain = 1,
        },
        [2] = {
            description = "Aura plus dense. Buffs étendus, drain chakra réduit.",
            chakra_cost = 42, cooldown = 26, duration = 24,
            speed_bonus = 65, dmg_bonus_pct = 0.08, resist_bonus_pct = 0.25,
            drain_per_second = 35,
            pressure_range = 480, pressure_chakra_drain = 1,
        },
        [3] = {
            description = "Maîtrise totale : vitesse, dégâts et résistance au maximum, drain minimal.",
            chakra_cost = 50, cooldown = 24, duration = 30,
            speed_bonus = 80, dmg_bonus_pct = 0.10, resist_bonus_pct = 0.30,
            drain_per_second = 30,
            pressure_range = 540, pressure_chakra_drain = 2,
        },
    }
}

SUB_JUTSU_TREE["sub_isobu_aura_chakra_pvp"] = {
    name = "Aura du Chakra Sanbi (PVP)",
    rank = "D",
    max_level = 3,
    skill_point_cost = 1,
    category = "Auras / Passifs",
    eq_category = "aura_sanbi_pvp",
    icon = "ark_sub_hd/sub_isobu_aura_chakra_pvp",

    levels = {
        [1] = {
            description = "Version PVP : aura Sanbi pure. Boost de dégâts et de vitesse sans effet de pression de chakra sur les rangs faibles. Drain chakra continu, toggle on/off.",
            chakra_cost      = 35,
            cooldown         = 28,
            duration         = 20,
            speed_bonus      = 50,
            dmg_bonus_pct    = 0.06,
            drain_per_second = 40,
        },
        [2] = {
            description = "Buffs accrus, drain légèrement réduit.",
            chakra_cost      = 42,
            cooldown         = 26,
            duration         = 24,
            speed_bonus      = 65,
            dmg_bonus_pct    = 0.08,
            drain_per_second = 35,
        },
        [3] = {
            description = "Maîtrise PVP : dégâts et vitesse au max, drain minimal.",
            chakra_cost      = 50,
            cooldown         = 24,
            duration         = 30,
            speed_bonus      = 80,
            dmg_bonus_pct    = 0.10,
            drain_per_second = 30,
        },
    }
}

SUB_JUTSU_TREE["sub_isobu_transformation_partielle"] = {
    name = "Transformation Partielle Sanbi",
    rank = "S",
    max_level = 3,
    skill_point_cost = 1,
    category = "Transformations",
    icon = "ark_sub_hd/sub_isobu_transformation_partielle",

    levels = {
        [1] = {
            description = "Le porteur laisse partiellement émerger le chakra du Sanbi : résistance massive et légère hausse des dégâts.",
            chakra_cost = 60, cooldown = 45, duration = 14,
            speed_bonus = 120, dmg_bonus_pct = 0.12, resist_bonus_pct = 0.50,
            drain_per_second = 22,
        },
        [2] = {
            description = "La transformation gagne en profondeur : résistance et puissance accrues.",
            chakra_cost = 75, cooldown = 40, duration = 16,
            speed_bonus = 140, dmg_bonus_pct = 0.15, resist_bonus_pct = 0.60,
            drain_per_second = 28,
        },
        [3] = {
            description = "Maîtrise partielle du Sanbi : le corps est enveloppé d'un chakra écrasant.",
            chakra_cost = 90, cooldown = 35, duration = 18,
            speed_bonus = 160, dmg_bonus_pct = 0.18, resist_bonus_pct = 0.70,
            drain_per_second = 35,
        },
    }
}

SUB_JUTSU_TREE["sub_isobu_invoc"] = {
    name = "Invocation : Isobu",
    rank = "SSS+",
    max_level = 5,
    skill_point_cost = 1,
    category = "Invocations",
    icon = "ark_sub_hd/sub_isobu_invoc",

    levels = {
        [1] = { description = "Invoque le Sanbi Isobu.\n[PvP] Transformation complète : attaques AoE + Bijūdama.", chakra_cost = 500, damage = 300, health = 40000, resistance = 0.6, speed = 1.3, proj_damage = 250, proj_radius = 600, proj_cooldown = 6, cooldown = 600 },
        [2] = { description = "Forme du Sanbi renforcée.\n[PvP] Plus de santé et de puissance.", chakra_cost = 600, damage = 360, health = 45000, resistance = 0.55, speed = 1.4, proj_damage = 300, proj_radius = 630, proj_cooldown = 5, cooldown = 550 },
        [3] = { description = "Isobu en rage.\n[PvP] Durée et résistance accrues.", chakra_cost = 700, damage = 430, health = 50000, resistance = 0.5, speed = 1.5, proj_damage = 360, proj_radius = 660, proj_cooldown = 5, cooldown = 500 },
        [4] = { description = "Forme quasi parfaite du Bijuu.\n[PvP] Dégâts dévastateurs.", chakra_cost = 850, damage = 520, health = 60000, resistance = 0.45, speed = 1.6, proj_damage = 430, proj_radius = 700, proj_cooldown = 4, cooldown = 450 },
        [5] = { description = "Maîtrise ultime : Isobu Suprême.\n[PvP] Le Bijuu dans toute sa puissance.", chakra_cost = 1000, damage = 650, health = 70000, resistance = 0.4, speed = 1.8, proj_damage = 550, proj_radius = 750, proj_cooldown = 3, cooldown = 400 },
    }
}

SUB_JUTSU_TREE["sub_isobu_bulle_protectrice"] = {
    name = "Bulle Protectrice",
    rank = "A",
    max_level = 3,
    skill_point_cost = 1,
    category = "Soin / Support",
    icon = "ark_sub_hd/sub_isobu_bulle_protectrice",

    levels = {
        [1] = {
            description = "Sanbi enveloppe le lanceur d'un grand dôme aqueux.\nAlliés d'escouade : bonus de résistance. Ennemis : malus de résistance.",
            chakra_cost = 380, cooldown = 90, duration = 14,
            dome_radius = 400,
            ally_resist_bonus = 0.20, enemy_resist_malus = 0.15,
            check_freq = 0.6,
        },
        [2] = {
            description = "Dôme plus large et effets renforcés.",
            chakra_cost = 450, cooldown = 80, duration = 16,
            dome_radius = 480,
            ally_resist_bonus = 0.25, enemy_resist_malus = 0.20,
            check_freq = 0.6,
        },
        [3] = {
            description = "Bulle Protectrice maîtrisée : résistances extrêmes à l'intérieur.",
            chakra_cost = 520, cooldown = 70, duration = 18,
            dome_radius = 560,
            ally_resist_bonus = 0.30, enemy_resist_malus = 0.25,
            check_freq = 0.5,
        },
    }
}

SUB_JUTSU_TREE["sub_sanbi_carapace_abyssale"] = {
    name = "Chute de la Carapace Abyssale",
    rank = "A",
    max_level = 3,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_sanbi_carapace_abyssale",

    levels = {
        [1] = {
            description = "La coque du Sanbi chute des cieux et s'écrase au sol.\n[PvP] AoE dégâts + Ralentissement sévère.",
            chakra_cost = 450, cooldown = 90,
            damage = 350, impact_radius = 550,
            slow_mult = 0.40, slow_duration = 4,
            spawn_height = 1600, fall_speed = 5500,
        },
        [2] = {
            description = "Chute plus haute et plus dévastatrice.\n[PvP] Dégâts et rayon accrus.",
            chakra_cost = 520, cooldown = 80,
            damage = 450, impact_radius = 650,
            slow_mult = 0.35, slow_duration = 5,
            spawn_height = 1800, fall_speed = 6500,
        },
        [3] = {
            description = "Maîtrise : la coque abyssale s'abat à pleine puissance.\n[PvP] Destruction maximale.",
            chakra_cost = 600, cooldown = 70,
            damage = 600, impact_radius = 750,
            slow_mult = 0.28, slow_duration = 6,
            spawn_height = 2000, fall_speed = 7500,
        },
    }
}

SUB_JUTSU_TREE["sub_suiton_entravement_vague"] = {
    -- `nature` : rattache la technique a une gemme elementaire. Sans elle,
    -- seules les techniques des 5 arbres de nature en beneficiaient.
    nature = "Suiton",
    name = "Entravement par la Vague",
    rank = "B",
    max_level = 3,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_suiton_entravement_vague",

    levels = {
        [1] = {
            description = "Projette une vague d'eau qui traverse toutes les cibles touchées.\n[PvP] Dégâts + Immobilisation + Absorption de chakra.",
            chakra_cost = 130, cooldown = 35,
            damage = 60,
            wave_speed = 650, wave_radius = 90, wave_duration = 4,
            prison_duration = 4, prison_chakra_drain = 10,
            hit_chakra_drain = 25,
        },
        [2] = {
            description = "Vague plus rapide, prison renforcée.\n[PvP] Dégâts accrus + Immobilisation prolongée + Absorption accrue.",
            chakra_cost = 155, cooldown = 32,
            damage = 80,
            wave_speed = 750, wave_radius = 100, wave_duration = 4.5,
            prison_duration = 5, prison_chakra_drain = 14,
            hit_chakra_drain = 35,
        },
        [3] = {
            description = "Maîtrise : vague dévastatrice et prison de longue durée.\n[PvP] Puissance maximale + Absorption maximale.",
            chakra_cost = 180, cooldown = 28,
            damage = 100,
            wave_speed = 850, wave_radius = 110, wave_duration = 5,
            prison_duration = 6, prison_chakra_drain = 18,
            hit_chakra_drain = 45,
        },
    }
}

SUB_JUTSU_TREE["sub_kirisogan"] = {
    -- PUPILLE / dojutsu : JAMAIS de parchemin (meme regle que les autres
    -- pupilles). S'obtient par le RP / la naissance / le vol de pupille.
    no_scroll = true,
    name = "Kirisogan",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Dojutsu",
    icon = "ark_sub_hd/sub_kirisogan",

    levels = {
        [1] = { description = "Pupille du Karatachi : voit les silhouettes a travers les murs, marque les cibles isolees et frappe plus fort en jutsu. Draine du chakra en continu.",
                chakra_cost = 25, chakra_per_second = 5, cooldown = 10,
                dmg_jutsu = 0.15, speed_bonus = 15,
                isolated_damage = 0.15, alone_radius = 1000,
                isolated_window = 8, isolated_lockout = 12, scan_rate = 0.5 },
        [2] = { description = "La pupille lit plus loin et exploite mieux l'isolement.",
                chakra_cost = 30, chakra_per_second = 6, cooldown = 10,
                dmg_jutsu = 0.20, speed_bonus = 20,
                isolated_damage = 0.20, alone_radius = 1100,
                isolated_window = 9, isolated_lockout = 11, scan_rate = 0.5 },
        [3] = { description = "Kirisogan acheve : rien ne reste seul dans la brume.",
                chakra_cost = 35, chakra_per_second = 7, cooldown = 10,
                dmg_jutsu = 0.25, speed_bonus = 25,
                isolated_damage = 0.25, alone_radius = 1200,
                isolated_window = 10, isolated_lockout = 10, scan_rate = 0.5 },
    }
}

SUB_JUTSU_TREE["sub_byakugan"] = {
    -- PUPILLE / dojutsu : JAMAIS de parchemin (decision Slayn 01/08/2026). Une pupille
    -- s'obtient par le RP / la naissance / le vol de pupille, pas en lisant un rouleau.
    no_scroll = true,
    name = "Byakugan",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Dojutsu",
    icon = "ark_sub_hd/sub_byakugan",

    levels = {
        [1] = {
            description = "Activation du Byakugan : vision 360°, perception accrue, détection des tenketsus.\n[E] Vision accrue : tu bouges librement, les joueurs cachés derrière les murs apparaissent en entier et la portée triple, pour trois fois plus de chakra par seconde.\n[T] Projection du regard : ta vue quitte ton corps et traverse les murs, ton corps reste sur place (quatre fois plus de chakra ; un coup reçu te ramène).",
            chakra_cost = 25,
            chakra_per_second = 5,
            duration = 20,
            cooldown = 25,
            speed_bonus = 60,
            tenketsu_close_left = 15,
            bonus_damage_per_tenketsu = 0.15,
            reset_delay = 45,
            outline_radius = 3000,
            -- Vision accrue (E, Byakugan selectionne) : on bouge librement, les
            -- joueurs caches par un mur apparaissent en entier. La detection
            -- porte a vision_portee_mult fois la portee de vision, et la pupille
            -- draine vision_drain_mult fois son chakra/sec.
            vision_drain_mult = 3,
            vision_portee_mult = 3,
            -- Projection du regard (touche T par defaut) : le regard traverse les
            -- murs jusqu'a regard_range des yeux, a regard_speed u/s (x2 en
            -- courant) ; le corps reste sur place et la pupille draine
            -- regard_drain_mult fois son chakra/sec. regard_range 0 la retire.
            regard_range = 3000,
            regard_speed = 900,
            regard_drain_mult = 4,
        },
        [2] = {
            description = "Vision renforcée, meilleure lecture du chakra.\n[E] Vision accrue : tu bouges librement, les joueurs cachés derrière les murs apparaissent en entier et la portée triple, pour trois fois plus de chakra par seconde.\n[T] Projection du regard : ta vue quitte ton corps et traverse les murs, ton corps reste sur place (quatre fois plus de chakra ; un coup reçu te ramène).",
            chakra_cost = 30,
            chakra_per_second = 6,
            duration = 25,
            cooldown = 25,
            speed_bonus = 70,
            tenketsu_close_left = 22,
            bonus_damage_per_tenketsu = 0.2,
            reset_delay = 55,
            outline_radius = 3500,
            vision_drain_mult = 3,
            vision_portee_mult = 3,
            regard_range = 3500,
            regard_speed = 900,
            regard_drain_mult = 4,
        },
        [3] = {
            description = "Byakugan expert : analyse totale.\n[E] Vision accrue : tu bouges librement, les joueurs cachés derrière les murs apparaissent en entier et la portée triple, pour trois fois plus de chakra par seconde.\n[T] Projection du regard : ta vue quitte ton corps et traverse les murs, ton corps reste sur place (quatre fois plus de chakra ; un coup reçu te ramène).",
            chakra_cost = 35,
            chakra_per_second = 7,
            duration = 30,
            cooldown = 25,
            speed_bonus = 80,
            tenketsu_close_left = 30,
            bonus_damage_per_tenketsu = 0.25,
            reset_delay = 65,
            outline_radius = 4000,
            vision_drain_mult = 3,
            vision_portee_mult = 3,
            regard_range = 4000,
            regard_speed = 900,
            regard_drain_mult = 4,
        }
    }
}

SUB_JUTSU_TREE["sub_hyuga_lions_jumeaux"] = {
    name = "Lions Jumeaux du Hakke",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Taijutsu",
    icon = "ark_sub_hd/sub_hyuga_lions_jumeaux",

    levels = {
        [1] = {
            description = "Lions de chakra sur les mains. Tu te déplaces un peu plus vite, tous tes coups de taijutsu (mêlée et techniques) frappent plus fort et te rendent du chakra pris sur la cible. Avec le Byakugan, les tenketsu se ferment plus.",
            chakra_cost = 95,
            cooldown = 48,
            duration = 10,
            damage_bonus = 0.90,
            chakra_steal_ratio = 0.40,
            resist_penetration = 0.35,
            speed_mult = 1.15,
        },
        [2] = {
            description = "Même principe, mais plus long et un peu plus fort : vitesse, coups, vol de chakra, résistances ennemies moins gênantes.",
            chakra_cost = 115,
            cooldown = 42,
            duration = 15,
            damage_bonus = 1.075,
            chakra_steal_ratio = 0.40,
            resist_penetration = 0.50,
            speed_mult = 1.20,
        },
        [3] = {
            description = "Maîtrise : effet le plus long, coups et vol de chakra les plus forts, les défenses adverses comptent moins.",
            chakra_cost = 135,
            cooldown = 36,
            duration = 20,
            damage_bonus = 1.25,
            chakra_steal_ratio = 0.40,
            resist_penetration = 0.65,
            speed_mult = 1.25,
        },
    }
}

-- ─────────────────────────────────────────────────────────────────────────
-- HYUGA : LE TIGRE DU ZENITH (29/11/2026 ; consigne de Slayn : « reprends-le exactement »),
-- juste apres les Lions Jumeaux dans l'arbre Hyuga. Le lanceur s'eleve dans les airs, poings charges de chakra, le
-- ciel s'ouvre au-dessus de lui et le tigre geant a l'encre en sort et tourne sous le
-- vortex ; le lanceur vise le sol et le lache d'un clic gauche (30/11, d'apres la video de reference) :
-- il plonge et s'ecrase sur le point vise. Grosse zone, court etourdissement, puis un tourbillon blanc au point
-- d'impact (petits degats et ralentissement). Avec les Lions Jumeaux actifs, les lions des mains montent au ciel
-- (bonus de degats) et le buff se termine. Reservee aux Hyuga (`clan`).
-- Equilibrage (29/11) : impact plein 560-720 dans la moitie du rayon, 60 % au bord ; tourbillon 6 tics de 28-36 ;
-- +30 % avec les Lions Jumeaux. Au plus ~1 150 sur un Jonin (5 500 PV) : zone forte, jamais un coup fatal. Le lanceur
-- reste fige en l'air ~3 s puis vise (4 s au plus) : un etourdissement l'interrompt ; au lacher, un eclair marque le
-- point vise et le tigre met 1,2 a 1,8 s a tomber : on peut sortir de la zone.
-- Logique : autorun/sub_hyuga_tigre_zenith.lua ; rendu : subjutsu/cl_hyuga_tigre_zenith.lua.
-- ─────────────────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_hyuga_tigre_zenith"] = {
    name = "Tigre du Zénith",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Taijutsu",
    clan = "Hyuga",
    prereq_grade = "jonin",
    icon = "ark_sub_hd/sub_hyuga_tigre_zenith",

    levels = {
        [1] = {
            description = "Tu t'élèves dans les airs, poings chargés de chakra : le ciel s'ouvre au-dessus de toi et un tigre géant fait d'encre en surgit et tourne sous le vortex. Vise le sol et fais un clic gauche pour le lâcher (il part seul au bout de quelques secondes) : il plonge et s'écrase là où tu vises. Tu restes immobile en l'air jusqu'au lâcher (un étourdissement l'interrompt et te rend la moitié de la recharge). L'impact frappe fort, étourdit un instant et soulève ; un tourbillon blanc reste au point d'impact et blesse et ralentit ceux qui y restent.\n[Lions Jumeaux actifs] Les lions de tes mains montent au ciel juste avant le tigre : dégâts accrus, et les Lions Jumeaux se terminent.",
            chakra_cost = 200,
            cooldown = 95,
            zenith_portee = 1600,
            zenith_visee = 4,
            zenith_degats = 560,
            zenith_rayon = 420,
            zenith_rayon_plein = 210,
            zenith_part_bord = 0.6,
            zenith_stun = 0.8,
            zenith_recul = 160,
            zenith_bonus_jumeaux = 0.30,
            zenith_tourbillon_duree = 3,
            zenith_tourbillon_rayon = 280,
            zenith_tourbillon_tic = 0.5,
            zenith_tourbillon_degats = 28,
            zenith_tourbillon_ralenti = 0.2,
            zenith_rate_recharge = 0.5,
        },
        [2] = {
            description = "Le tigre tombe plus fort et plus large ; l'étourdissement dure un peu plus.\n[Lions Jumeaux actifs] Les lions de tes mains montent au ciel juste avant le tigre : dégâts accrus, et les Lions Jumeaux se terminent.",
            chakra_cost = 220,
            cooldown = 90,
            zenith_portee = 1800,
            zenith_visee = 4,
            zenith_degats = 640,
            zenith_rayon = 460,
            zenith_rayon_plein = 230,
            zenith_part_bord = 0.6,
            zenith_stun = 1.0,
            zenith_recul = 170,
            zenith_bonus_jumeaux = 0.30,
            zenith_tourbillon_duree = 3,
            zenith_tourbillon_rayon = 300,
            zenith_tourbillon_tic = 0.5,
            zenith_tourbillon_degats = 32,
            zenith_tourbillon_ralenti = 0.2,
            zenith_rate_recharge = 0.5,
        },
        [3] = {
            description = "Maîtrise : la chute du tigre du zénith couvre la plus grande zone et frappe le plus fort.\n[Lions Jumeaux actifs] Les lions de tes mains montent au ciel juste avant le tigre : dégâts accrus, et les Lions Jumeaux se terminent.",
            chakra_cost = 240,
            cooldown = 85,
            zenith_portee = 2000,
            zenith_visee = 4,
            zenith_degats = 720,
            zenith_rayon = 500,
            zenith_rayon_plein = 250,
            zenith_part_bord = 0.6,
            zenith_stun = 1.2,
            zenith_recul = 180,
            zenith_bonus_jumeaux = 0.30,
            zenith_tourbillon_duree = 3,
            zenith_tourbillon_rayon = 320,
            zenith_tourbillon_tic = 0.5,
            zenith_tourbillon_degats = 36,
            zenith_tourbillon_ralenti = 0.2,
            zenith_rate_recharge = 0.5,
        },
    },
    -- hors du panel d'equilibrage : choregraphie (s depuis le lancement, calee sur la video de reference), modele,
    -- gestes ; modeles ET sons du jeu (chaine de Toshi, 29/11) : le tigre de Gai
    -- (3efb_2guyawa1), ses bruitages (reperes 2guyawa0 / 2guyawaskl1 et SoundEffect du XML du coup) et le lion des
    -- Lions Jumeaux d'Hinata (2jskbod1). <cle>_hauteur = pitch impose (le jeu joue le requin a -800 cents = 63).
    interne = {
        -- 29/11 soir (Slayn : « pas ultra rapide ») : orage 1,2 s avant que le tigre sorte ; 30/11 (visee) : il rejoint
        -- sa ronde sous le vortex, la main passe au lanceur a t_visee ; plongee de plongee_min a plongee_max s
        t_envol = 0.4, t_ouverture = 0.7, t_eclat = 1.7, t_sortie = 1.9, t_orbite = 2.8, t_visee = 3.2, t_flash = 0.8,
        plongee_base = 0.7, plongee_vitesse = 2600, plongee_min = 1.2, plongee_max = 1.8,
        vol_hauteur = 420,        -- u : le lanceur s'eleve (moins sous un plafond, jamais plus haut que mi-vortex)
        descente_delai = 0.45,    -- s apres l'impact avant qu'il redescende (1,3 s de descente)
        geste_vol = "ark_bogoss_hover",               -- en boucle pendant la visee (pose de vol, bras leves)
        geste_lacher = "ark_jiton_throw",             -- lancer aerien au lacher
        son_decollage = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_souffle.wav", son_decollage_hauteur = 92,
        son_sortie = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_elan.wav", son_sortie_hauteur = 100,
        son_lacher = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_chakra.wav", son_lacher_hauteur = 95,
        hauteur_ciel = 1150,      -- u : le vortex au-dessus du lanceur (plus bas sous un plafond, tout rapetisse)
        echelle = 1.2,            -- taille du tigre (fois le tigre du jeu a 49,85 u/m : ~1 100 u de large)
        modele = "models/slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith.mdl",
        modele_lion = "models/slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_lion.mdl",
        geste_appel = "ark_invocation_summoning",     -- le bras leve vers le ciel (vu au banc : le Meteore s'accroupit)
        geste_impact = "ark_jiton_armor_explode",
        son_appel = "slayn/arkaia/arkaia_hyuga/poinghakke_start.wav",
        son_appel_2 = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_chakra.wav",
        son_envol = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_souffle.wav",
        son_ciel = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_eclair_2.wav", son_ciel_hauteur = 90,
        son_ciel_boucle = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_vortex.wav", son_ciel_boucle_vol = 0.8,
        son_eclat_ciel = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_eclat.wav", son_eclat_ciel_hauteur = 100,
        son_rugissement = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_rugissement_1.wav", son_rugissement_hauteur = 63,
        son_rugissement_2 = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_rugissement_2.wav", son_rugissement_2_hauteur = 88,
        son_rugissement_2_vol = 0.75,
        son_plongee = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_plongee.wav", son_plongee_hauteur = 100,
        son_plongee_2 = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_elan.wav", son_plongee_2_hauteur = 100,
        son_arrivee = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_arrivee.wav", son_arrivee_hauteur = 92,
        son_impact = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_impact_1.wav", son_impact_hauteur = 100,
        son_impact_2 = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_impact_2.wav", son_impact_2_hauteur = 100,
        son_impact_3 = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_impact_3.wav", son_impact_3_hauteur = 100,
        son_impact_3_vol = 0.8,
        son_flash = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_flash.wav", son_flash_hauteur = 100,
        son_tourbillon = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_vent.wav",
        -- eclairs de l'orage (joues par le client, au point de chute de chaque eclair)
        sons_eclair = {
            "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_eclair_1.wav",
            "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_eclair_2.wav",
            "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_etincelle.wav",
        },
    },
}

-- Tigre du Zenith, version RP (02/12/2026, Slayn : « une version toute simple, sans degats, sans rien, juste avec un
-- nuage qui est en haut ») : le nuage du Tigre s'ouvre au-dessus du lanceur et reste la, rien d'autre. Donne par le
-- staff, jamais en vente ni en parchemin. Logique : fin de autorun/sub_hyuga_tigre_zenith.lua ; rendu :
-- subjutsu/cl_hyuga_tigre_zenith.lua (le meme vortex).
SUB_JUTSU_TREE["sub_hyuga_tigre_zenith_rp"] = {
    name = "Tigre du Zénith (RP)",
    rank = "E",
    max_level = 1,
    skill_point_cost = 0,
    category = "Taijutsu",
    icon = "ark_sub_hd/sub_hyuga_tigre_zenith",
    hidden = true,
    no_scroll = true,

    levels = {
        [1] = {
            description = "Sort RP, sans effet de combat. Le ciel s'ouvre au-dessus de toi : le nuage du Tigre du Zénith tourne là où tu l'as appelé. Relancer pour le refermer (il se referme seul au bout de 5 minutes).",
            chakra_cost = 0,
            cooldown = 3,
            duree_max = 300,
        },
    },
    interne = {
        hauteur_ciel = 1150,      -- u : comme le Tigre (plus bas sous un plafond, tout rapetisse)
        son_ciel_boucle = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_vortex.wav",
        son_ciel_boucle_vol = 0.6, son_ciel_boucle_niveau = 85,
    },
}

SUB_JUTSU_TREE["sub_juken_parfait"] = {
    name = "Juken Parfait",
    rank = "A",
    max_level = 3,
    skill_point_cost = 1,
    category = "Taijutsu",
    icon = "ark_sub_hd/sub_juken_parfait",

    levels = {
        [1] = {
            description = "[Hyuga] Mode de combat avancé : drain de chakra continu, bonus vitesse et fluidité des enchaînements M1.\nToggle : clic droit pour activer / désactiver. Dash avec la touche E (charges en frappant des joueurs, max 2).\n[Réglages : activation, drain/s, coups par charge dash, dash, portées, stun, bonus stats, M1.]",
            chakra_cost = 42,
            chakra_per_second = 150,
            chakra_cost_dash = 32,
            hits_per_dash_charge = 6,
            dash_cooldown = 0.52,
            dash_range_target = 820,
            dash_range_free = 1350,
            free_dash_distance = 480,
            stun_targeted = 0.36,
            speed_bonus = 52,
            physical_damage_bonus = 0.075,
            m1_playback_mult = 1.28,
        },
        [2] = {
            description = "Version confirmée : dash plus long (touche E), bonus déplacement et M1 plus nets. Clic droit = toggle du mode.",
            chakra_cost = 48,
            chakra_per_second = 150,
            chakra_cost_dash = 28,
            hits_per_dash_charge = 6,
            dash_cooldown = 0.48,
            dash_range_target = 920,
            dash_range_free = 1550,
            free_dash_distance = 540,
            stun_targeted = 0.40,
            speed_bonus = 62,
            physical_damage_bonus = 0.09,
            m1_playback_mult = 1.34,
        },
        [3] = {
            description = "Maîtrise du Juken Parfait : dash très mobile (E), enchaînements M1 les plus rapides. Clic droit pour couper le mode.",
            chakra_cost = 54,
            chakra_per_second = 150,
            chakra_cost_dash = 24,
            hits_per_dash_charge = 5,
            dash_cooldown = 0.44,
            dash_range_target = 1000,
            dash_range_free = 1750,
            free_dash_distance = 600,
            stun_targeted = 0.44,
            speed_bonus = 72,
            physical_damage_bonus = 0.10,
            m1_playback_mult = 1.40,
        },
    },
}

SUB_JUTSU_TREE["sub_sharingan"] = {
    -- PUPILLE / dojutsu : JAMAIS de parchemin (decision Slayn 01/08/2026). Une pupille
    -- s'obtient par le RP / la naissance / le vol de pupille, pas en lisant un rouleau.
    no_scroll = true,
    name = "Sharingan",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Dojutsu",
    icon = "ark_sub_hd/sub_sharingan",

    levels = {

        [1] = {
            description = "Éveil du Sharingan (1 tomoe). Légère anticipation des mouvements adverses. Copie de technique débloquée.",
            chakra_cost = 20,
            duration = 20,
            chakra_per_second = 5,
            cooldown = 28,
            copy_cooldown = 36,
            outline_radius = 2000,
            icon = "ark_clan/uchiha/ark_1tomo",
            buffs = {
                dodge = 12,
                resistance = 8,
                speed_bonus = 22,
                dmg_physical = 8,
                dmg_jutsu = 0,
            }
        },

        [2] = {
            description = "Sharingan 2 tomoe. Prédiction des mouvements, lecture des séquences de combat. Copie plus réactive.",
            chakra_cost = 20,
            duration = 26,
            chakra_per_second = 4,
            cooldown = 26,
            copy_cooldown = 27,
            outline_radius = 2300,
            icon = "ark_clan/uchiha/ark_2tomo",
            buffs = {
                dodge = 24,
                resistance = 19,
                speed_bonus = 38,
                dmg_physical = 19,
                dmg_jutsu = 0,
            }
        },

        [3] = {
            description = "Sharingan 3 tomoe (complet). Analyse totale des techniques adverses, esquive maximale. Copie haute portée.",
            chakra_cost = 20,
            duration = 32,
            chakra_per_second = 4,
            cooldown = 24,
            copy_cooldown = 21,
            outline_radius = 2600,
            icon = "ark_clan/uchiha/ark_4tomo",
            buffs = {
                dodge = 38,
                resistance = 32,
                speed_bonus = 54,
                dmg_physical = 32,
                dmg_jutsu = 0,
            }
        },
    }
}

SUB_JUTSU_TREE["sub_mangekyo_sharingan_indra"] = {
    name = "MS Madara",
    hidden = true, no_scroll = true, admin_only = true, -- pupille unique : piloté par sub_sharingan via /setms
    setms = "madara", -- ne se donne plus : /setms madara (le module reste, la pupille le pilote)
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Dojutsu",
    icon = "ark_sub_hd/sub_mangekyo_sharingan_indra",

    levels = {
        [1] = {
            description = "Pupille / toggle : enveloppe noire, esquive + résistance + vitesse + dégâts, brûlure sur les agresseurs au contact. Coût d’activation + chakra par seconde tant que le mode est actif (réutiliser le sort pour couper).",
            chakra_cost = 25,
            chakra_per_second = 6,
            cooldown = 0,
            buffs = {
                dodge = 35,
                resistance = 50,
                speed_bonus = 55,
                dmg_physical = 30,
                dmg_jutsu = 10,
            },
            burn_num_ticks = 8,
            burn_tick = 0.5,
            burn_damage_per_tick = 25,
            outline_radius = 2700,

            -- Contre-brûlure : intervalle minimum entre deux déclenchements.
            -- Sans lui, CHAQUE coup reçu relançait la brûlure complète, même
            -- un dégât de miette, même à distance.
            counter_cooldown = 4,

            -- Éclipse (touche E). Zone fixe : le disque ne suit pas le porteur,
            -- il choisit son sol.
            eclipse_chakra      = 60,
            eclipse_cooldown    = 45,
            eclipse_duration    = 14,
            eclipse_radius      = 1400,
            eclipse_slow        = 0.65,  -- multiplicateur de vitesse dans l'ombre
            eclipse_burn_tick   = 1.0,
            eclipse_burn_damage = 6,
            eclipse_resist      = 12,    -- résistance en plus pour le porteur (%)
        },
        [2] = {
            description = "Le chakra noircit davantage ; la réponse du feu noir est plus durable et plus cruelle.",
            chakra_cost = 28,
            chakra_per_second = 7,
            cooldown = 0,
            buffs = {
                dodge = 42,
                resistance = 55,
                speed_bonus = 60,
                dmg_physical = 35,
                dmg_jutsu = 14,
            },
            burn_num_ticks = 11,
            burn_tick = 0.45,
            burn_damage_per_tick = 35,
            outline_radius = 3000,
            -- Eclipse (touche E) : memes valeurs qu'au niveau 1 (elles manquaient aux niveaux 2 et 3 : le panneau
            -- ne les montrait pas, et la resistance du porteur dans l'ombre retombait a 0 au lieu de 12).
            eclipse_chakra      = 60,
            eclipse_cooldown    = 45,
            eclipse_duration    = 14,
            eclipse_radius      = 1400,
            eclipse_slow        = 0.65,
            eclipse_burn_tick   = 1.0,
            eclipse_burn_damage = 6,
            eclipse_resist      = 12,
        },
        [3] = {
            description = "Maîtrise du regard de Madara : réduction maximale, esquive et puissance accrues.",
            chakra_cost = 32,
            chakra_per_second = 8,
            cooldown = 0,
            buffs = {
                dodge = 48,
                resistance = 60,
                speed_bonus = 65,
                dmg_physical = 40,
                dmg_jutsu = 18,
            },
            burn_num_ticks = 15,
            burn_tick = 0.40,
            burn_damage_per_tick = 45,
            outline_radius = 3300,
            -- Eclipse (touche E) : memes valeurs qu'au niveau 1 (elles manquaient aux niveaux 2 et 3 : le panneau
            -- ne les montrait pas, et la resistance du porteur dans l'ombre retombait a 0 au lieu de 12).
            eclipse_chakra      = 60,
            eclipse_cooldown    = 45,
            eclipse_duration    = 14,
            eclipse_radius      = 1400,
            eclipse_slow        = 0.65,
            eclipse_burn_tick   = 1.0,
            eclipse_burn_damage = 6,
            eclipse_resist      = 12,
        },
    },
}

SUB_JUTSU_TREE["sub_mangekyo_sharingan_sasuke"] = {
    name = "MS Sasuke",
    hidden = true, no_scroll = true, admin_only = true, -- pupille unique : piloté par sub_sharingan via /setms
    setms = "sasuke", -- ne se donne plus : /setms sasuke (le module reste, la pupille le pilote)
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Dojutsu",
    icon = "ark_sub_hd/sub_mangekyo_sharingan_sasuke",

    levels = {
        [1] = {
            description = "Toggle : boosts équivalents Sharingan niveau amplifié (profil niveau 4). Drain passif tant que actif ; Amaterasu ×2 tant que ce mode est ON ; permet le Clone d’Amaterasu.",
            chakra_cost = 25,
            chakra_per_second = 6,
            cooldown = 0,
            outline_radius = 2700,
            icon = "ark_clan/uchiha/sasuke",
            buffs = {
                dodge = 42,
                resistance = 37,
                speed_bonus = 58,
                dmg_physical = 37,
                dmg_jutsu = 12,
            },
        },
        [2] = {
            description = "Regard renforcé : perception et puissance accrues.",
            chakra_cost = 28,
            chakra_per_second = 7,
            cooldown = 0,
            outline_radius = 3000,
            icon = "ark_clan/uchiha/sasuke",
            buffs = {
                dodge = 48,
                resistance = 42,
                speed_bonus = 64,
                dmg_physical = 42,
                dmg_jutsu = 15,
            },
        },
        [3] = {
            description = "Maîtrise du Mangekyo : bonus maximaux tant que le mode est maintenu.",
            chakra_cost = 32,
            chakra_per_second = 8,
            cooldown = 0,
            outline_radius = 3300,
            icon = "ark_clan/uchiha/sasuke",
            buffs = {
                dodge = 54,
                resistance = 47,
                speed_bonus = 70,
                dmg_physical = 47,
                dmg_jutsu = 18,
            },
        },
    },
}

SUB_JUTSU_TREE["sub_mangekyo_sharingan_obito"] = {
    name = "MS Obito",
    hidden = true, no_scroll = true, admin_only = true, -- pupille unique : piloté par sub_sharingan via /setms
    setms = "obito", -- ne se donne plus : /setms obito (le module reste, la pupille le pilote)
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Dojutsu",
    icon = "ark_sub_hd/sub_mangekyo_sharingan_obito", -- TODO icône Obito
    levels = {
        [1] = { description = "Toggle : buffs Mangekyou (esquive/résistance/vitesse/dégâts). Drain passif tant que actif.", chakra_cost = 25, chakra_per_second = 6, cooldown = 0, outline_radius = 2600, buffs = { dodge = 42, resistance = 37, speed_bonus = 58, dmg_physical = 37, dmg_jutsu = 12 } },
        [2] = { description = "Regard renforcé : perception et puissance accrues.",                                          chakra_cost = 28, chakra_per_second = 7, cooldown = 0, outline_radius = 2600, buffs = { dodge = 48, resistance = 42, speed_bonus = 64, dmg_physical = 42, dmg_jutsu = 15 } },
        [3] = { description = "Maîtrise du Mangekyou : bonus maximaux tant que le mode est maintenu.",                        chakra_cost = 32, chakra_per_second = 8, cooldown = 0, outline_radius = 2600, buffs = { dodge = 54, resistance = 47, speed_bonus = 70, dmg_physical = 47, dmg_jutsu = 18 } },
    },
}

SUB_JUTSU_TREE["sub_mangekyo_sharingan_sarada"] = {
    name = "MS Sarada",
    hidden = true, no_scroll = true, admin_only = true, -- pupille unique : piloté par sub_sharingan via /setms
    setms = "sarada", -- ne se donne plus : /setms sarada (le module reste, la pupille le pilote)
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Dojutsu",
    icon = "ark_sub_hd/sub_mangekyo_sharingan_sarada", -- TODO icône Sarada
    levels = {
        [1] = { description = "Toggle : buffs Mangekyou (esquive/résistance/vitesse/dégâts). Drain passif tant que actif.", chakra_cost = 25, chakra_per_second = 6, cooldown = 0, outline_radius = 2600, buffs = { dodge = 42, resistance = 37, speed_bonus = 58, dmg_physical = 37, dmg_jutsu = 12 } },
        [2] = { description = "Regard renforcé : perception et puissance accrues.",                                          chakra_cost = 28, chakra_per_second = 7, cooldown = 0, outline_radius = 2600, buffs = { dodge = 48, resistance = 42, speed_bonus = 64, dmg_physical = 42, dmg_jutsu = 15 } },
        [3] = { description = "Maîtrise du Mangekyou : bonus maximaux tant que le mode est maintenu.",                        chakra_cost = 32, chakra_per_second = 8, cooldown = 0, outline_radius = 2600, buffs = { dodge = 54, resistance = 47, speed_bonus = 70, dmg_physical = 47, dmg_jutsu = 18 } },
    },
}

SUB_JUTSU_TREE["sub_uchiha_clone_amaterasu"] = {
    name = "Clone d’Amaterasu",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_uchiha_clone_amaterasu",

    levels = {
        [1] = {
            description = "Crée un clone sombre (comme le clone d’eau). Si un adversaire frappe le clone au corps à corps ou avec un taijutsu, il est embrasé.",
            chakra_cost = 55,
            duration = 25,
            health_clone = 300,
            cancel_on_hit = true,
            cooldown = 36,
            burn_duration = 4,
            burn_tick = 0.5,
            burn_damage_per_tick = 5,
        },
        [2] = {
            description = "Clone plus résistant ; brûlure plus cruelle.",
            chakra_cost = 65,
            duration = 30,
            health_clone = 400,
            cancel_on_hit = true,
            cooldown = 42,
            burn_duration = 5,
            burn_tick = 0.5,
            burn_damage_per_tick = 6,
        },
        [3] = {
            description = "Clone d’Amaterasu maîtrisé : endurance et punition maximales pour quiconque le touche au contact.",
            chakra_cost = 75,
            duration = 35,
            health_clone = 500,
            cancel_on_hit = true,
            cooldown = 48,
            burn_duration = 6,
            burn_tick = 0.45,
            burn_damage_per_tick = 7,
        },
    },
}

SUB_JUTSU_TREE["sub_jugement_fulgurant"] = {
    name = "Jugement Fulgurant",
    rank = "S",
    max_level = 1,
    skill_point_cost = 2,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_jugement_fulgurant",

    levels = {
        [1] = {
            description = "Après les mudras, vous êtes entouré d'une aura de foudre noire pendant 5 secondes. Chaque dégât reçu a une chance d'être esquivé ; à chaque esquive, un éclair frappe l'assaillant et l'étourdit.",
            chakra_cost = 55,
            cooldown = 45,
            duration = 5,
            dodge_chance = 100,
            counter_damage = 400,
            stun_duration = 1.0,
            counter_interval = 0
        },
    }
}

SUB_JUTSU_TREE["sub_mangekyo_sharingan_itachi"] = {
    name = "MS Itachi",
    hidden = true, no_scroll = true, admin_only = true, -- pupille unique : piloté par sub_sharingan via /setms
    setms = "itachi", -- ne se donne plus : /setms itachi (le module reste, la pupille le pilote)
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Dojutsu",
    icon = "ark_sub_hd/sub_mangekyo_sharingan_itachi",

    levels = {
        [1] = {
            description = "Toggle : boosts type Sharingan amplifié (esquive + résistance + vitesse + dégâts) ; M1 : stun périodique + explosion noire ; en slot + E : forme corbeau vol illimité (dure tant que le MS est actif, cap vitesse = grade +20 %).",
            chakra_cost = 25,
            chakra_per_second = 6,
            cooldown = 0,
            buffs = {
                dodge = 42,
                resistance = 37,
                speed_bonus = 58,
                dmg_physical = 37,
                dmg_jutsu = 12,
            },
            m1_stun_cooldown = 12,
            m1_stun_duration = 1.2,
            m1_bonus_damage = 18,
            crow_duration = 20, -- durée de la forme corbeau (s) ; 0 = vol infini
            crow_cooldown = 8,
            crow_flight_speed_mult = 1.2,
            outline_radius = 2700,
        },
        [2] = {
            description = "Regard renforcé ; enchaînement de contrôle plus rapide.",
            chakra_cost = 28,
            chakra_per_second = 7,
            cooldown = 0,
            buffs = {
                dodge = 48,
                resistance = 42,
                speed_bonus = 64,
                dmg_physical = 42,
                dmg_jutsu = 15,
            },
            m1_stun_cooldown = 11,
            m1_stun_duration = 1.35,
            m1_bonus_damage = 22,
            crow_duration = 25, -- durée de la forme corbeau (s) ; 0 = vol infini
            crow_cooldown = 8,
            crow_flight_speed_mult = 1.2,
            outline_radius = 3000,
        },
        [3] = {
            description = "Maîtrise du Mangekyo Itachi ; bonus maximaux.",
            chakra_cost = 32,
            chakra_per_second = 8,
            cooldown = 0,
            buffs = {
                dodge = 54,
                resistance = 47,
                speed_bonus = 70,
                dmg_physical = 47,
                dmg_jutsu = 18,
            },
            m1_stun_cooldown = 10,
            m1_stun_duration = 1.5,
            m1_bonus_damage = 26,
            crow_duration = 30, -- durée de la forme corbeau (s) ; 0 = vol infini
            crow_cooldown = 8,
            crow_flight_speed_mult = 1.2,
            outline_radius = 3300,
        },
    },
}

SUB_JUTSU_TREE["sub_kotoamatsukami"] = {
    -- PUPILLE / dojutsu : JAMAIS de parchemin (decision Slayn 01/08/2026). Une pupille
    -- s'obtient par le RP / la naissance / le vol de pupille, pas en lisant un rouleau.
    no_scroll = true,
    name = "Kotoamatsukami",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Genjutsu",
    icon = "ark_sub_hd/sub_kotoamatsukami",

    levels = {
        [1] = {
            description = "Plonge la cible visée dans un puissant Genjutsu. Nécessite le Mangekyou Shisui actif.",
            chakra_cost = 40,
            cooldown = 20,
            stun_duration = 1.5,
            genjutsu_duration = 5,
            range = 1500,
            aim_tolerance_meters = 2.2,
        },
        [2] = {
            description = "Genjutsu renforcé, durée prolongée.",
            chakra_cost = 50,
            cooldown = 18,
            stun_duration = 2.0,
            genjutsu_duration = 6,
            range = 1600,
            aim_tolerance_meters = 2.4,
        },
        [3] = {
            description = "Maîtrise du Kotoamatsukami.",
            chakra_cost = 60,
            cooldown = 15,
            stun_duration = 2.5,
            genjutsu_duration = 7,
            range = 1700,
            aim_tolerance_meters = 2.6,
        },
    },
}

SUB_JUTSU_TREE["sub_mangekyo_sharingan_shisui"] = {
    name = "MS Shisui",
    hidden = true, no_scroll = true, admin_only = true, -- pupille unique : piloté par sub_sharingan via /setms
    setms = "shisui", -- ne se donne plus : /setms shisui (le module reste, la pupille le pilote)
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Dojutsu",
    icon = "ark_sub_hd/sub_mangekyo_sharingan_shisui",

    levels = {
        [1] = {
            description = "Mangekyou Shisui niv.1 : bonus vitesse/résistance ; slot+E : Nuée de Corbeaux 30 s (retour position sur E, récup. 120 s).",
            chakra_cost = 25,
            chakra_per_second = 6,
            cooldown = 0,
            buffs = {
                dodge = 38,
                resistance = 30,
                speed_bonus = 50,
                dmg_physical = 8,
                dmg_jutsu = 8,
            },
            nuee = {
                speed_bonus = 60,
                resistance = 20,
                duration = 30,
                cooldown = 120,
            },
            outline_radius = 2700,
        },
        [2] = {
            description = "Nuée de Corbeaux 45 s. Bonus renforcés.",
            chakra_cost = 27,
            chakra_per_second = 6,
            cooldown = 0,
            buffs = {
                dodge = 42,
                resistance = 35,
                speed_bonus = 55,
                dmg_physical = 10,
                dmg_jutsu = 10,
            },
            nuee = {
                speed_bonus = 70,
                resistance = 25,
                duration = 45,
                cooldown = 110,
            },
            outline_radius = 2850,
        },
        [3] = {
            description = "Nuée de Corbeaux 60 s.",
            chakra_cost = 29,
            chakra_per_second = 7,
            cooldown = 0,
            buffs = {
                dodge = 46,
                resistance = 38,
                speed_bonus = 60,
                dmg_physical = 12,
                dmg_jutsu = 12,
            },
            nuee = {
                speed_bonus = 80,
                resistance = 30,
                duration = 60,
                cooldown = 100,
            },
            outline_radius = 3000,
        },
        [4] = {
            description = "Nuée de Corbeaux 75 s.",
            chakra_cost = 31,
            chakra_per_second = 7,
            cooldown = 0,
            buffs = {
                dodge = 50,
                resistance = 42,
                speed_bonus = 64,
                dmg_physical = 14,
                dmg_jutsu = 14,
            },
            nuee = {
                speed_bonus = 90,
                resistance = 35,
                duration = 75,
                cooldown = 90,
            },
            outline_radius = 3150,
        },
        [5] = {
            description = "Maîtrise du Mangekyo Shisui ; Nuée de Corbeaux 90 s.",
            chakra_cost = 33,
            chakra_per_second = 8,
            cooldown = 0,
            buffs = {
                dodge = 54,
                resistance = 47,
                speed_bonus = 68,
                dmg_physical = 16,
                dmg_jutsu = 16,
            },
            nuee = {
                speed_bonus = 100,
                resistance = 40,
                duration = 90,
                cooldown = 80,
            },
            outline_radius = 3300,
        },
    },
}

SUB_JUTSU_TREE["sub_soryugan"] = {
    -- PUPILLE / dojutsu : JAMAIS de parchemin (decision Slayn 01/08/2026). Une pupille
    -- s'obtient par le RP / la naissance / le vol de pupille, pas en lisant un rouleau.
    no_scroll = true,
    name = "Pupils Mugen",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Dojutsu",
    icon = "ark_sub_hd/sub_soryugan",

    levels = {
        [1] = {
            description = "Activation des pupilles Mugen. Permet de se téléporter derrière une cible. Boost léger des dégâts et de la vitesse.",
            chakra_cost = 20,
            cooldown = 45,
            tp_cooldown = 6,
            chakra_drain = 5,
            damage_boost = 0.10,
            speed_bonus = 0.08,
            outline_radius = 2800,
        },
        [2] = {
            description = "Pupilles renforcées. Récupération plus rapide, dégâts accrus et vitesse renforcée.",
            chakra_cost = 25,
            cooldown = 40,
            tp_cooldown = 5,
            chakra_drain = 4,
            damage_boost = 0.15,
            speed_bonus = 0.12,
            outline_radius = 3400,
        },
        [3] = {
            description = "Maîtrise totale des pupilles. Dégâts et vitesse au maximum.",
            chakra_cost = 30,
            cooldown = 35,
            tp_cooldown = 4,
            chakra_drain = 3,
            damage_boost = 0.20,
            speed_bonus = 0.16,
            outline_radius = 4000,
        }
    }
}

SUB_JUTSU_TREE["sub_pupille_kibutsuji"] = {
    -- PUPILLE / dojutsu : JAMAIS de parchemin (decision Slayn 01/08/2026). Une pupille
    -- s'obtient par le RP / la naissance / le vol de pupille, pas en lisant un rouleau.
    no_scroll = true,
    name = "Pupille Kibutsuji",
    rank = "A",
    max_level = 3,
    skill_point_cost = 1,
    category = "Dojutsu",
    icon = "ark_sub_hd/sub_pupille_kibutsuji",

    levels = {
        [1] = {
            description = "Active la pupille Kibutsuji : détection des joueurs, vision jutsu, bonus vitesse/dégâts/défense.",
            chakra_cost = 8,
            cooldown = 10,
            chakra_per_second = 2,
            outline_radius = 5600,
            buffs = {
                speed_bonus = 20,
                dmg_physical = 5,
                dmg_jutsu = 5,
                resistance_physical = 5,
                resistance_jutsu = 5,
                chakra_reduction = 10
            }
        },
        [2] = {
            description = "Pupille renforcée : buffs accrus, meilleure anticipation.",
            chakra_cost = 12,
            cooldown = 10,
            chakra_per_second = 3,
            outline_radius = 6800,
            buffs = {
                speed_bonus = 30,
                dmg_physical = 8,
                dmg_jutsu = 8,
                resistance_physical = 10,
                resistance_jutsu = 10,
                chakra_reduction = 15
            }
        },
        [3] = {
            description = "Pupille maîtrisée : vision avancée, anticipation des mouvements, buffs maximaux.",
            chakra_cost = 15,
            cooldown = 10,
            chakra_per_second = 4,
            outline_radius = 8000,
            buffs = {
                speed_bonus = 40,
                dmg_physical = 12,
                dmg_jutsu = 12,
                resistance_physical = 15,
                resistance_jutsu = 15,
                chakra_reduction = 20
            }
        }
    }
}

SUB_JUTSU_TREE["sub_pupille_izuno"] = {
    -- PUPILLE / dojutsu : JAMAIS de parchemin (decision Slayn 01/08/2026). Une pupille
    -- s'obtient par le RP / la naissance / le vol de pupille, pas en lisant un rouleau.
    no_scroll = true,
    name = "Pupilles Izuno",
    rank = "A",
    max_level = 3,
    skill_point_cost = 1,
    category = "Dojutsu",
    icon = "ark_sub_hd/sub_pupille_izuno",

    levels = {
        [1] = {
            description = "Vision sensorielle, halo orangé sur les joueurs proches, léger boost de vitesse, esquive accrue ; drain de chakra continu. Effets imprévus chaque minute.",
            chakra_cost = 10,
            cooldown = 12,
            chakra_per_second = 2,
            outline_radius = 2600,
            buffs = { speed_bonus = 12, dodge = 8 },
            roll_persist_chance = 0.22,

            w_bonus_speed_extra = 12, w_bonus_hp_regen = 9, w_bonus_invis = 8,
            w_bonus_resist = 8, w_bonus_damage = 6, w_bonus_mudra_haste = 5,
            w_bonus_chakra_regen = 5, w_bonus_anti_cc = 3, w_bonus_crit = 8,
            w_bonus_armor_pen = 5, w_bonus_godmode = 1,
            w_malus_slow = 5, w_malus_drunk = 4, w_malus_chakra_bleed = 5,
            w_malus_damage = 3, w_malus_mudra_slow = 4, w_malus_invert = 3,
            w_malus_zoom = 3, w_malus_immobilize = 3,

            bonus_speed_extra_mult = 1.1,
            bonus_hp_regen_rate = 0.009, bonus_hp_regen_interval = 3,
            bonus_resist_mult = 0.8,
            bonus_damage_mult = 2.0,
            bonus_mudra_haste_mult = 0.667,
            bonus_chakra_regen_rate = 0.012, bonus_chakra_regen_interval = 2.5,
            bonus_crit_add = 10,
            bonus_armor_pen_add = 0.25,
            bonus_godmode_duration = 30,
            malus_slow_amount = 0.2,
            malus_chakra_bleed_rate = 0.015, malus_chakra_bleed_interval = 1.5,
            malus_damage_mult = 0.7,
            malus_mudra_slow_mult = 1.5,
            malus_invert_duration = 10,
            malus_zoom_duration = 55,
            malus_immobilize_duration = 2.5,
        },
        [2] = {
            description = "Sensorium renforcé : traces au sol sur les cibles suivies ; esquive et mobilité accrues.",
            chakra_cost = 14,
            cooldown = 12,
            chakra_per_second = 3,
            outline_radius = 3100,
            buffs = { speed_bonus = 20, dodge = 16 },
            roll_persist_chance = 0.22,
            w_bonus_speed_extra = 12, w_bonus_hp_regen = 9, w_bonus_invis = 8,
            w_bonus_resist = 8, w_bonus_damage = 6, w_bonus_mudra_haste = 5,
            w_bonus_chakra_regen = 5, w_bonus_anti_cc = 3, w_bonus_crit = 8,
            w_bonus_armor_pen = 5, w_bonus_godmode = 1,
            w_malus_slow = 5, w_malus_drunk = 4, w_malus_chakra_bleed = 5,
            w_malus_damage = 3, w_malus_mudra_slow = 4, w_malus_invert = 3,
            w_malus_zoom = 3, w_malus_immobilize = 3,
            bonus_speed_extra_mult = 1.1,
            bonus_hp_regen_rate = 0.009, bonus_hp_regen_interval = 3,
            bonus_resist_mult = 0.8,
            bonus_damage_mult = 2.0,
            bonus_mudra_haste_mult = 0.667,
            bonus_chakra_regen_rate = 0.012, bonus_chakra_regen_interval = 2.5,
            bonus_crit_add = 10,
            bonus_armor_pen_add = 0.25,
            bonus_godmode_duration = 30,
            malus_slow_amount = 0.2,
            malus_chakra_bleed_rate = 0.015, malus_chakra_bleed_interval = 1.5,
            malus_damage_mult = 0.7,
            malus_mudra_slow_mult = 1.5,
            malus_invert_duration = 10,
            malus_zoom_duration = 55,
            malus_immobilize_duration = 2.5,
        },
        [3] = {
            description = "Maîtrise de l'œil Izuno : vision étendue, forte probabilité d'esquive. Effets aléatoires potentiellement cumulés.",
            chakra_cost = 18,
            cooldown = 12,
            chakra_per_second = 4,
            outline_radius = 3600,
            buffs = { speed_bonus = 28, dodge = 24 },
            roll_persist_chance = 0.26,
            w_bonus_speed_extra = 12, w_bonus_hp_regen = 9, w_bonus_invis = 8,
            w_bonus_resist = 8, w_bonus_damage = 6, w_bonus_mudra_haste = 5,
            w_bonus_chakra_regen = 5, w_bonus_anti_cc = 3, w_bonus_crit = 8,
            w_bonus_armor_pen = 5, w_bonus_godmode = 1,
            w_malus_slow = 5, w_malus_drunk = 4, w_malus_chakra_bleed = 5,
            w_malus_damage = 3, w_malus_mudra_slow = 4, w_malus_invert = 3,
            w_malus_zoom = 3, w_malus_immobilize = 3,
            bonus_speed_extra_mult = 1.1,
            bonus_hp_regen_rate = 0.009, bonus_hp_regen_interval = 3,
            bonus_resist_mult = 0.8,
            bonus_damage_mult = 2.0,
            bonus_mudra_haste_mult = 0.667,
            bonus_chakra_regen_rate = 0.012, bonus_chakra_regen_interval = 2.5,
            bonus_crit_add = 10,
            bonus_armor_pen_add = 0.25,
            bonus_godmode_duration = 30,
            malus_slow_amount = 0.2,
            malus_chakra_bleed_rate = 0.015, malus_chakra_bleed_interval = 1.5,
            malus_damage_mult = 0.7,
            malus_mudra_slow_mult = 1.5,
            malus_invert_duration = 10,
            malus_zoom_duration = 55,
            malus_immobilize_duration = 2.5,
        },
    },
}

SUB_JUTSU_TREE["sub_ketsuryugan"] = {
    name = "Ketsuryûgan",
    rank = "E",
    max_level = 3,
    skill_point_cost = 1,
    category = "Dojutsu",
    no_scroll = true,
    icon = "ark_sub_hd/sub_ketsuryugan",

    levels = {
        [1] = {
            description = "Activation du Ketsuryûgan. Vision sanguine, légère pression mentale.",
            chakra_cost = 25,
            chakra_per_second = 3,
            duration = 20,
            cooldown = 25,
            outline_radius = 3000,
            buffs = {
                perception = 20,
                genjutsu_power = 6,
                damage_boost = 0.08,
                speed_bonus = 30,   -- unites fixes (course et marche), comme les autres pupilles
                chinoike_spell_lifesteal = 0.10
            },
            hemorragie = {
                description = "Micro-hémorragie mentale. Désoriente la cible.",
                chakra_cost = 15,
                cooldown = 7,
                duration = 10,
                range = 2000
            }
        },
        [2] = {
            description = "Perception des flux sanguins améliorée.",
            chakra_cost = 30,
            chakra_per_second = 3,
            duration = 25,
            cooldown = 35,
            outline_radius = 3600,
            buffs = {
                perception = 25,
                genjutsu_power = 8,
                damage_boost = 0.12,
                speed_bonus = 50,   -- unites fixes (course et marche), comme les autres pupilles
                chinoike_spell_lifesteal = 0.10
            },
            hemorragie = {
                description = "Hémorragie mentale renforcée, vision instable.",
                chakra_cost = 18,
                cooldown = 7,
                duration = 10,
                range = 2000
            }
        },
        [3] = {
            description = "Ketsuryûgan maîtrisé.",
            chakra_cost = 35,
            chakra_per_second = 3,
            duration = 30,
            cooldown = 50,
            prereq_grade = "chunin",
            outline_radius = 4200,
            buffs = {
                perception = 35,
                genjutsu_power = 15,
                damage_boost = 0.16,
                speed_bonus = 60,   -- unites fixes (course et marche), comme les autres pupilles
                chinoike_spell_lifesteal = 0.10
            },
            hemorragie = {
                description = "Hémorragie mentale avancée. Désorientation intense.",
                chakra_cost = 20,
                cooldown = 6,
                duration = 10,
                range = 2000
            }
        }
    }
}

SUB_JUTSU_TREE["sub_ermite_senju"] = {
    name = "Mode Ermite Senju",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Transformations",
    icon = "ark_sub_hd/sub_ermite_senju",

    levels = {
        [1] = {
            description = "L'utilisateur puise dans le chakra de la nature pour se renforcer. Augmente vitesse, dégâts et régénération.",
            chakra_cost = 120,
            speed_bonus = 50,
            dmg = 0.15,
            jutsu_damage_bonus = 0.15,
            heal = 15,
            detection_radius = 5000,
            duration = 30,
            cooldown = 60
        },
        [2] = {
            description = "Mode Ermite renforcé.",
            chakra_cost = 150,
            speed_bonus = 70,
            dmg = 0.25,
            jutsu_damage_bonus = 0.25,
            heal = 20,
            detection_radius = 5000,
            duration = 30,
            cooldown = 75
        },
        [3] = {
            description = "Mode Ermite Senju maîtrisé.",
            chakra_cost = 180,
            speed_bonus = 110,
            dmg = 0.30,
            jutsu_damage_bonus = 0.30,
            heal = 30,
            detection_radius = 5000,
            duration = 30,
            cooldown = 90
        }
    }
}

SUB_JUTSU_TREE["sub_chaine_jugement"] = {
    name = "Chaîne de Chakra",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Fuinjutsu",
    icon = "ark_sub_hd/sub_chaine_jugement",

    levels = {
        [1] = {
            description = "L'utilisateur projette des chaînes de chakra depuis ses deux mains. Si elles touchent un ennemi, il est ramené et immobilisé.",
            chakra_cost = 60,
            cooldown = 45,
            chain_damage = 80,
            chain_range = 500,
            pull_duration = 0,   -- 0 = traction rapide d'origine ; > 0 (panel) = la victime arrive en ce nombre de secondes
            stun_duration = 2.5,
        },
        [2] = {
            description = "Les chaînes de chakra gagnent en portée et en puissance. Le stun est prolongé.",
            chakra_cost = 55,
            cooldown = 38,
            chain_damage = 110,
            chain_range = 650,
            pull_duration = 0,   -- 0 = traction rapide d'origine ; > 0 (panel) = la victime arrive en ce nombre de secondes
            stun_duration = 3.5,
        },
        [3] = {
            description = "Maîtrise parfaite des Chaînes de Chakra. Portée maximale, dégâts dévastateurs et immobilisation prolongée.",
            chakra_cost = 50,
            cooldown = 30,
            chain_damage = 140,
            chain_range = 800,
            pull_duration = 0,   -- 0 = traction rapide d'origine ; > 0 (panel) = la victime arrive en ce nombre de secondes
            stun_duration = 4.5,
        }
    }
}

SUB_JUTSU_TREE["sub_suiken"] = {
    name = "Suiken",
    rank = "A",
    max_level = 3,
    skill_point_cost = 2,
    category = "Taijutsu",
    icon = "ark_sub_hd/sub_suiken",

    levels = {
        [1] = {
            description = "Entre en état Suiken : les mouvements imprévisibles de poivrot esquivent une partie des coups à mains nues (ni les armes, ni les jutsus). Confère un bonus de vitesse et une vision trouble.",
            chakra_cost = 70,
            cooldown = 90,
            duration = 15,
            dodge_chance = 60,
            move_speed_bonus = 0.15,
        },
        [2] = {
            description = "Suiken Intermédiaire : la gestuelle erratique est plus prononcée, rendant le pratiquant bien plus difficile à frapper à mains nues (ni les armes, ni les jutsus). Durée et vitesse augmentées.",
            chakra_cost = 85,
            cooldown = 100,
            duration = 20,
            dodge_chance = 75,
            move_speed_bonus = 0.22,
        },
        [3] = {
            description = "Suiken Parfait : en apparence totalement ivre, presque chaque coup à mains nues est esquivé par pur instinct. Les armes et les jutsus touchent toujours. La vitesse est à son pic.",
            chakra_cost = 100,
            cooldown = 120,
            duration = 25,
            dodge_chance = 90,
            move_speed_bonus = 0.30,
        },
    },
}

SUB_JUTSU_TREE["sub_lacher_poids"] = {
    name = "Lâcher de Poids",
    rank = "A",
    max_level = 3,
    skill_point_cost = 2,
    category = "Taijutsu",
    icon = "ark_sub_hd/sub_lacher_poids",

    levels = {
        [1] = {
            description = "Lâche ses poids de combat : la libération soudaine de la résistance physique décuple la vitesse de déplacement et la cadence de frappe. Les poids spawns aux pieds et tombent au sol.",
            chakra_cost = 60,
            cooldown = 90,
            duration = 15,
            move_speed_bonus = 0.20,
            attack_speed_bonus = 0.20,
            melee_damage_bonus = 0.10,
        },
        [2] = {
            description = "Version maîtrisée du Lâcher de Poids. La vitesse de déplacement et la cadence de frappe augmentent davantage. Durée prolongée.",
            chakra_cost = 75,
            cooldown = 100,
            duration = 22,
            move_speed_bonus = 0.30,
            attack_speed_bonus = 0.30,
            melee_damage_bonus = 0.15,
        },
        [3] = {
            description = "Maîtrise absolue : en lâchant les poids, le pratiquant atteint une vitesse et une cadence de frappe extrêmes pendant une longue durée.",
            chakra_cost = 90,
            cooldown = 120,
            duration = 30,
            move_speed_bonus = 0.40,
            attack_speed_bonus = 0.40,
            melee_damage_bonus = 0.20,
        },
    },
}

SUB_JUTSU_TREE["sub_fureur_sanguine"] = {
    name = "Fureur Sanguine",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Auras / Passifs",
    icon = "ark_sub_hd/sub_fureur_sanguine",

    levels = {
        [1] = {
            description = "Libère une fureur sanguinaire. Augmente les dégâts physiques et jutsu, confère une résistance physique et vole la vie des ennemis. Attention : drain constant de HP.",
            chakra_cost = 70,
            cooldown = 90,
            duration = 25,
            damage_bonus_physical = 0.15,
            damage_bonus_jutsu = 0.15,
            damage_resistance = 15,
            lifesteal_percent = 10,
            hp_drain_percent = 2
        },

        [2] = {
            description = "La fureur s'intensifie. Les bonus de combat et le vol de vie augmentent, mais le drain de HP s'accélère. Durée prolongée.",
            chakra_cost = 90,
            cooldown = 100,
            duration = 35,
            damage_bonus_physical = 0.25,
            damage_bonus_jutsu = 0.25,
            damage_resistance = 20,
            lifesteal_percent = 15,
            hp_drain_percent = 3
        },

        [3] = {
            description = "Maîtrise totale de la Fureur Sanguine. Puissance dévastatrice et vol de vie massif, au prix d'un drain de HP extrême. Risque de KO ou de mort.",
            chakra_cost = 110,
            cooldown = 120,
            duration = 45,
            damage_bonus_physical = 0.35,
            damage_bonus_jutsu = 0.35,
            damage_resistance = 25,
            lifesteal_percent = 20,
            hp_drain_percent = 4
        }
    }
}

SUB_JUTSU_TREE["sub_sacrifice"] = {
    name = "Sacrifice",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Soin / Support",
    icon = "ark_sub_hd/sub_sacrifice",

    levels = {
        [1] = {
            description = "Le lanceur sacrifie un % de sa vie max pour soigner un allié du montant sacrifié × multiplicateur.",
            chakra_cost       = 250,
            cooldown          = 90,
            cast_time         = 0.15,
            sacrifice_percent = 25,
            heal_multiplier   = 1.5,
            range             = 600,
        },

        [2] = {
            description = "Le sacrifice s'intensifie. Le lanceur perd un % de sa vie max, et la cible en récupère × multiplicateur.",
            chakra_cost       = 300,
            cooldown          = 80,
            cast_time         = 0.15,
            sacrifice_percent = 30,
            heal_multiplier   = 2.0,
            range             = 700,
        },

        [3] = {
            description = "Sacrifice ultime : % de la vie du lanceur transmis × multiplicateur à la cible. Risque élevé, soin massif.",
            chakra_cost       = 350,
            cooldown          = 70,
            cast_time         = 0.15,
            sacrifice_percent = 35,
            heal_multiplier   = 2.5,
            range             = 800,
        }
    }
}

SUB_JUTSU_TREE["sub_poing_abime"] = {
    name = "Poing de l'Abîme",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Taijutsu",
    icon = "ark_sub_hd/sub_poing_abime",

    levels = {
        [1] = {
            description = "Une aura d'Amaterasu enveloppe les poings. Les attaques taïjutsu et coups M1 drainent la vie, appliquent une brûlure et percent la résistance adverse. Drain de chakra constant.",
            chakra_cost = 50,
            cooldown = 90,
            duration = 20,
            chakra_drain_per_sec = 5,
            damage_bonus_physical = 0,
            lifesteal_percent = 15,
            burn_stacks_per_hit = 2,
            burn_dot_damage = 6,
            burn_dot_duration = 4,
            resist_penetration = 0.20
        },

        [2] = {
            description = "L'aura d'Amaterasu s'intensifie. Bonus de dégâts, vol de vie et pénétration accrus. Les brûlures infligées sont plus puissantes.",
            chakra_cost = 70,
            cooldown = 100,
            duration = 30,
            chakra_drain_per_sec = 6,
            damage_bonus_physical = 0,
            lifesteal_percent = 20,
            burn_stacks_per_hit = 3,
            burn_dot_damage = 9,
            burn_dot_duration = 5,
            resist_penetration = 0.30
        },

        [3] = {
            description = "Maîtrise parfaite du Poing de l'Abîme. Puissance dévastatrice, vol de vie massif et pénétration quasi totale des défenses adverses.",
            chakra_cost = 90,
            cooldown = 120,
            duration = 40,
            chakra_drain_per_sec = 8,
            damage_bonus_physical = 0,
            lifesteal_percent = 30,
            burn_stacks_per_hit = 4,
            burn_dot_damage = 12,
            burn_dot_duration = 6,
            resist_penetration = 0.40
        }
    }
}

SUB_JUTSU_TREE["sub_vol_destructeur"] = {
    name = "Vol du Destructeur",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_vol_destructeur",

    levels = {
        [1] = {
            description = "S'envole puis plonge au sol pour créer une tornade noire dévastatrice qui attire les ennemis. Zone de dégâts continus.",
            chakra_cost = 120,
            cooldown = 60,
            launch_up_force = 800,
            launch_forward_force = 1500,
            flight_duration = 4,
            flight_tick_rate = 0.05,
            flight_turn_rate = 0.20,
            flight_pitch_up_max = 20,
            flight_pitch_down_max = 60,
            dive_force = 900,
            tornado_duration = 10,
            tornado_radius = 400,
            tornado_pull_force = 600,
            tornado_tick_damage = 20,
            fireball_explosion_damage = 80,
            fireball_explosion_radius = 250
        },

        [2] = {
            description = "Tornade plus puissante : rayon d'attraction élargi, dégâts augmentés et durée prolongée.",
            chakra_cost = 100,
            cooldown = 55,
            launch_up_force = 900,
            launch_forward_force = 1600,
            flight_duration = 4.5,
            flight_tick_rate = 0.05,
            flight_turn_rate = 0.25,
            flight_pitch_up_max = 20,
            flight_pitch_down_max = 60,
            dive_force = 1000,
            tornado_duration = 12,
            tornado_radius = 500,
            tornado_pull_force = 750,
            tornado_tick_damage = 30,
            fireball_explosion_damage = 120,
            fireball_explosion_radius = 300
        },

        [3] = {
            description = "Maîtrise absolue : la tornade noire aspire violemment les ennemis et inflige des dégâts dévastateurs sur une vaste zone.",
            chakra_cost = 80,
            cooldown = 50,
            launch_up_force = 1000,
            launch_forward_force = 1800,
            flight_duration = 5,
            flight_tick_rate = 0.05,
            flight_turn_rate = 0.30,
            flight_pitch_up_max = 20,
            flight_pitch_down_max = 60,
            dive_force = 1100,
            tornado_duration = 15,
            tornado_radius = 600,
            tornado_pull_force = 900,
            tornado_tick_damage = 40,
            fireball_explosion_damage = 160,
            fireball_explosion_radius = 350
        }
    }
}

-- 02/12/2026 : suite des entrees dans sh_subjutsu_config_2.lua (charge juste apres celui-ci par sh_sub_init.lua).
-- Un fichier Lua envoye aux joueurs ne doit pas depasser ~64 Ko compresse, sinon le jeu du joueur ne le recoit pas
-- (« Couldn't include file … File not found or is empty »). Garder chaque moitie bien en dessous.

