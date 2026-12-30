-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/sh_subjutsu_config_2.lua
-- Suite de sh_subjutsu_config.lua (coupe le 02/12/2026 : au-dela de ~64 Ko compresse, le fichier n'arrivait
-- plus chez les joueurs). Charge juste apres la premiere moitie par sh_sub_init.lua ; le traitement de fin
-- (parcours de tout SUB_JUTSU_TREE, enregistrement au panel d'equilibrage) reste ici, donc apres toutes les entrees.
SUB_JUTSU_TREE = SUB_JUTSU_TREE or {}

SUB_JUTSU_TREE["sub_crocs_dores"] = {
    name = "Crocs Dorés",
    rank = "A",
    max_level = 3,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_crocs_dores",

    levels = {
        [1] = {
            description = "Enrobe son poing de sable doré électrifié puis fonce sur l'ennemi à une vitesse fulgurante. L'impact provoque un stun et une explosion de sable.",
            chakra_cost = 50,
            cooldown = 18,
            lock_range = 1000,
            dash_speed = 2500,
            damage = 80,
            stun_duration = 1.0,
            sand_explosion_radius = 150,
            sand_explosion_damage = 30
        },

        [2] = {
            description = "Le sable doré se compresse davantage. Le dash est plus rapide, les dégâts augmentent et l'explosion de sable ralentit les ennemis proches.",
            chakra_cost = 45,
            cooldown = 15,
            lock_range = 1200,
            dash_speed = 3000,
            damage = 120,
            stun_duration = 1.3,
            sand_explosion_radius = 200,
            sand_explosion_damage = 50,
            slow_duration = 2,
            slow_factor = 0.5
        },

        [3] = {
            description = "Maîtrise absolue : le poing doré crépite de foudre. Le dash transperce la distance, l'impact est dévastateur et le sable emprisonne brièvement les ennemis alentour.",
            chakra_cost = 40,
            cooldown = 12,
            lock_range = 1500,
            dash_speed = 3500,
            damage = 160,
            stun_duration = 1.6,
            sand_explosion_radius = 250,
            sand_explosion_damage = 70,
            slow_duration = 3,
            slow_factor = 0.4
        }
    }
}

SUB_JUTSU_TREE["sub_marque_maudite_ciel"] = {
    name = "Marque Maudite du Ciel",
    rank = "A",
    max_level = 3,
    skill_point_cost = 1,
    category = "Transformations",
    icon = "ark_sub_hd/sub_marque_maudite_ciel",

    levels = {
        [1] = {
            description = "Active la marque maudite du ciel. Augmente les dégâts mais réduit votre défense. Drain de vie constant.",
            chakra_cost = 30,
            cooldown = 120,
            duration = 60,
            damage_boost = 0.20,
            speed_boost = 0.15,
            defense_reduction = 0.15,
            hp_drain_per_tick = 3,
            hp_drain_interval = 2
        },
        [2] = {
            description = "La marque se propage davantage. Dégâts augmentés, durée prolongée.",
            chakra_cost = 25,
            cooldown = 100,
            duration = 80,
            damage_boost = 0.30,
            speed_boost = 0.20,
            defense_reduction = 0.12,
            hp_drain_per_tick = 3,
            hp_drain_interval = 2
        },
        [3] = {
            description = "Maîtrise de la marque du ciel. Puissance dévastatrice au prix d'un drain de vie constant.",
            chakra_cost = 20,
            cooldown = 80,
            duration = 100,
            damage_boost = 0.40,
            speed_boost = 0.25,
            defense_reduction = 0.10,
            hp_drain_per_tick = 3,
            hp_drain_interval = 2
        }
    }
}

SUB_JUTSU_TREE["sub_marque_maudite_terre"] = {
    name = "Marque Maudite de la Terre",
    rank = "A",
    max_level = 3,
    skill_point_cost = 1,
    category = "Transformations",
    icon = "ark_sub_hd/sub_marque_maudite_terre",

    levels = {
        [1] = {
            description = "Active la marque maudite de la terre. Augmente la résistance et la vitesse mais drain de vie constant.",
            chakra_cost = 30,
            cooldown = 120,
            duration = 60,
            resistance_boost = 0.15,
            speed_boost = 30,
            damage_boost = 0.10,
            hp_drain_per_tick = 3,
            hp_drain_interval = 2
        },
        [2] = {
            description = "La marque se solidifie. Résistance et vitesse accrues.",
            chakra_cost = 25,
            cooldown = 100,
            duration = 80,
            resistance_boost = 0.20,
            speed_boost = 50,
            damage_boost = 0.15,
            hp_drain_per_tick = 3,
            hp_drain_interval = 2
        },
        [3] = {
            description = "Maîtrise de la marque de la terre. Corps renforcé au maximum, au prix de sa vitalité.",
            chakra_cost = 20,
            cooldown = 80,
            duration = 100,
            resistance_boost = 0.25,
            speed_boost = 70,
            damage_boost = 0.20,
            hp_drain_per_tick = 3,
            hp_drain_interval = 2
        }
    }
}

SUB_JUTSU_TREE["sub_eveil_marque_maudite_ciel"] = {
    name = "Eveil Marque Maudite du Ciel",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Transformations",
    icon = "ark_sub_hd/sub_eveil_marque_maudite_ciel",

    levels = {
        [1] = {
            description = "Eveille la marque maudite du ciel. Fait apparaitre des ailes, booste les degats et la vitesse. Les degats augmentent a chaque coup porte. Drain de vie constant.",
            chakra_cost = 30,
            cooldown = 300,
            duration = 60,
            damage_boost = 0.20,
            speed_boost = 30,
            damage_per_hit = 0.05,
            max_damage_boost = 0.50,
            hp_drain_per_tick = 3,
            hp_drain_interval = 2
        },
        [2] = {
            description = "Maitrise accrue de l'eveil. Duree prolongee, degats et vitesse superieurs.",
            chakra_cost = 25,
            cooldown = 250,
            duration = 80,
            damage_boost = 0.25,
            speed_boost = 45,
            damage_per_hit = 0.05,
            max_damage_boost = 0.55,
            hp_drain_per_tick = 3,
            hp_drain_interval = 2
        },
        [3] = {
            description = "Maitrise totale de l'eveil du ciel. Puissance devastatrice, vitesse extreme. Votre vie est le prix a payer.",
            chakra_cost = 20,
            cooldown = 200,
            duration = 100,
            damage_boost = 0.30,
            speed_boost = 60,
            damage_per_hit = 0.05,
            max_damage_boost = 0.60,
            hp_drain_per_tick = 3,
            hp_drain_interval = 2
        }
    }
}

SUB_JUTSU_TREE["sub_eveil_marque_maudite_terre"] = {
    name = "Éveil Marque Maudite de la Terre",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Transformations",
    icon = "ark_sub_hd/sub_eveil_marque_maudite_terre",

    levels = {
        [1] = {
            description = "Éveille la marque maudite de la terre. De grandes excroissances osseuses noires surgissent du dos. Augmente la résistance et renvoie une partie des dégâts reçus à l'attaquant.",
            chakra_cost = 30,
            cooldown    = 300,
            duration    = 60,
            resistance  = 0.35,
            reflect_pct = 0.75
        },
        [2] = {
            description = "La marque se solidifie davantage. Résistance accrue et renvoi de dégâts augmenté.",
            chakra_cost = 25,
            cooldown    = 250,
            duration    = 80,
            resistance  = 0.42,
            reflect_pct = 0.27
        },
        [3] = {
            description = "Maîtrise de l'éveil de la terre. Résistance maximale, renvoi de dégâts dévastateur.",
            chakra_cost = 20,
            cooldown    = 200,
            duration    = 100,
            resistance  = 0.50,
            reflect_pct = 0.75
        }
    }
}

SUB_JUTSU_TREE["sub_malediction_kyobana"] = {
    name = "Malédiction de Kyobana",
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Genjutsu",
    icon = "ark_sub_hd/sub_malediction_kyobana",

    levels = {
        [1] = {
            description = "La malédiction affaiblit votre chair face aux ennemis mais affûte vos coups : léger bonus de dégâts et de vitesse, vol de vie intégral sur les blessures infligées.",
            chakra_cost = 45,
            cooldown = 60,
            duration = 15,
            damage_taken_bonus = 0,
            damage_boost = 0.05,
            move_speed_pct = 2,
        },
        [2] = {
            description = "La malédiction s'intensifie : bonus de dégâts et de vitesse accrus, vulnérabilité légère aux attaques ennemies.",
            chakra_cost = 55,
            cooldown = 100,
            duration = 25,
            damage_taken_bonus = 0.05,
            damage_boost = 0.10,
            move_speed_pct = 4,
        },
        [3] = {
            description = "La malédiction s'enracine : bonus de dégâts et de vitesse importants, vol de vie intégral, vulnérabilité accrue aux attaques ennemies.",
            chakra_cost = 65,
            cooldown = 140,
            duration = 35,
            damage_taken_bonus = 0.15,
            damage_boost = 0.20,
            move_speed_pct = 6,
        },
        [4] = {
            description = "La malédiction exige son prix : dévastation offensive notable et vol de vie total, vulnérabilité marquée.",
            chakra_cost = 75,
            cooldown = 180,
            duration = 45,
            damage_taken_bonus = 0.20,
            damage_boost = 0.30,
            move_speed_pct = 8,
        },
        [5] = {
            description = "Forme ultime du fléau : bonus de dégâts et de vitesse maximaux, vol de vie intégral ; vous subissez 25% de dégâts supplémentaires des adversaires.",
            chakra_cost = 85,
            cooldown = 240,
            duration = 60,
            damage_taken_bonus = 0.25,
            damage_boost = 0.40,
            move_speed_pct = 10,
        },
    }
}

SUB_JUTSU_TREE["sub_kakuzu_raiton"] = {
    retiree = true,   -- 08/12/2026 : aucun code depuis le 29/05, plus rien a regler au panel
    hide_from_inventory = true,   -- 08/12/2026 : sans code, sortie du jeu (niveaux gardes en base)
    name = "Zonbi de Raiton",
    rank = "B",
    max_level = 3,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_kakuzu_raiton",
    levels = {
        [1] = { description = "Le bras Raiton saisit une cible au corps a corps, la souleve puis la fracasse au sol. Stun a l'impact.", chakra_cost = 150, cooldown = 45, damage = 80, stun_duration = 2, stun_radius = 250, range = 130 },
        [2] = { description = "Prise plus puissante, stun plus long.", chakra_cost = 200, cooldown = 40, damage = 100, stun_duration = 2.5, stun_radius = 250, range = 130 },
        [3] = { description = "Maitrise du bras Raiton. Degats et stun maximum.", chakra_cost = 250, cooldown = 35, damage = 120, stun_duration = 3, stun_radius = 250, range = 130 },
    }
}

SUB_JUTSU_TREE["sub_kakuzu_bras"] = {
    retiree = true,   -- 08/12/2026 : retiree du jeu, sort du panel
    hide_from_inventory = true,   -- desactivee le 13/11/2026 a la demande du responsable (niveaux gardes en base)
    name = "Bras de Kakuzu",
    rank = "C",
    max_level = 3,
    skill_point_cost = 1,
    category = "Taijutsu",
    icon = "ark_sub_hd/sub_kakuzu_bras",
    levels = {
        [1] = {
            description = "Transforme temporairement les bras en bras maudits de Kakuzu. M1 enchaine un combo de 4 coups, le dernier projette et ecrase la cible.",
            chakra_cost = 120,
            cooldown = 35,
            duration = 20,
            combo_interval = 0.42,
            combo_min_delay = 0.30,
            combo_damage = 16,
            finisher_pre_damage = 10,
            finisher_damage = 55,
            lift_height = 110,
            stun_duration = 0.35,
            hit_range = 220,
            hit_half_width = 180,
            hit_half_height = 140,
        },
        [2] = {
            description = "Bras renforces. Coups plus rapides et plus puissants.",
            chakra_cost = 160,
            cooldown = 30,
            duration = 22,
            combo_interval = 0.38,
            combo_min_delay = 0.27,
            combo_damage = 20,
            finisher_pre_damage = 12,
            finisher_damage = 70,
            lift_height = 130,
            stun_duration = 0.45,
            hit_range = 240,
            hit_half_width = 200,
            hit_half_height = 150,
        },
        [3] = {
            description = "Maitrise totale des bras maudits. Combo devastateur.",
            chakra_cost = 200,
            cooldown = 25,
            duration = 25,
            combo_interval = 0.35,
            combo_min_delay = 0.25,
            combo_damage = 24,
            finisher_pre_damage = 15,
            finisher_damage = 90,
            lift_height = 150,
            stun_duration = 0.55,
            hit_range = 260,
            hit_half_width = 220,
            hit_half_height = 160,
        },
    }
}

SUB_JUTSU_TREE["sub_kakuzu_monstre_katon"] = {
    name = "Monstre Katon : Libération de la Flamme",
    rank = "B",
    max_level = 3,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_kakuzu_monstre_katon",
    levels = {
        [1] = { description = "Invoque le Masque Katon : verrouille une cible (E) et fait jaillir un immense pilier de flammes sous ses pieds. Lourds dégâts, victime clouée sur place et brûlure. Zone très visible.", chakra_cost = 150, cooldown = 35, lock_range = 1200, cast_time = 0.6, circle_delay = 1.1, impact_radius = 280, damage = 160, stun_duration = 2.0, burn_duration = 4, burn_tick_rate = 0.5, burn_damage_per_tick = 10, pillar_life = 3 },
        [2] = { description = "Masque renforcé : pilier de feu plus large et brûlure plus intense.", chakra_cost = 200, cooldown = 30, lock_range = 1350, cast_time = 0.6, circle_delay = 1.05, impact_radius = 320, damage = 200, stun_duration = 2.25, burn_duration = 5, burn_tick_rate = 0.5, burn_damage_per_tick = 12, pillar_life = 3 },
        [3] = { description = "Maîtrise du Masque Katon : éruption dévastatrice, zone maximale.", chakra_cost = 250, cooldown = 25, lock_range = 1500, cast_time = 0.55, circle_delay = 1.0, impact_radius = 360, damage = 240, stun_duration = 2.5, burn_duration = 6, burn_tick_rate = 0.5, burn_damage_per_tick = 15, pillar_life = 3.5 },
    }
}

SUB_JUTSU_TREE["sub_kakuzu_monstre_suiton"] = {
    -- `nature` : rattache la technique a une gemme elementaire. Sans elle,
    -- seules les techniques des 5 arbres de nature en beneficiaient.
    nature = "Suiton",
    name = "Monstre Suiton : Masque Aqueux",
    rank = "A",
    max_level = 3,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_kakuzu_monstre_suiton",
    levels = {
        [1] = {
            description = "L'utilisateur fusionne avec le Masque Suiton de Kakuzu. Monte sur le masque (déplacement glissé). M1 = combo aqueux, E = crache une bulle aqueuse qui emprisonne la cible touchée.",
            chakra_cost = 200,
            cooldown = 60,
            duration = 25,

            spawn_time = 1.4,
            float_height = 60,
            move_speed = 1400,

            m1_damage = 18,
            m1_range = 220,
            m1_half_width = 160,
            m1_half_height = 140,
            m1_min_delay = 0.30,
            m1_interval = 0.45,

            bubble_cooldown = 4,
            bubble_speed = 1100,
            bubble_lifetime = 4,
            bubble_radius = 55,
            prison_duration = 3,
            prison_damage_on_hit = 10,
        },
        [2] = {
            description = "Masque renforcé : combo plus rapide, bulles plus longues à emprisonner.",
            chakra_cost = 250,
            cooldown = 55,
            duration = 30,

            spawn_time = 1.3,
            float_height = 60,
            move_speed = 1600,

            m1_damage = 22,
            m1_range = 240,
            m1_half_width = 170,
            m1_half_height = 150,
            m1_min_delay = 0.28,
            m1_interval = 0.42,

            bubble_cooldown = 3.5,
            bubble_speed = 1200,
            bubble_lifetime = 4.5,
            bubble_radius = 60,
            prison_duration = 4,
            prison_damage_on_hit = 12,
        },
        [3] = {
            description = "Maîtrise totale : prise prolongée, déplacement plus rapide.",
            chakra_cost = 300,
            cooldown = 50,
            duration = 35,

            spawn_time = 1.2,
            float_height = 60,
            move_speed = 1800,

            m1_damage = 26,
            m1_range = 260,
            m1_half_width = 180,
            m1_half_height = 160,
            m1_min_delay = 0.26,
            m1_interval = 0.40,

            bubble_cooldown = 3,
            bubble_speed = 1300,
            bubble_lifetime = 5,
            bubble_radius = 65,
            prison_duration = 5,
            prison_damage_on_hit = 15,
        },
    }
}

SUB_JUTSU_TREE["sub_kakuzu_desintegration"] = {
    retiree = true,   -- 08/12/2026 : retiree du jeu, sort du panel
    hide_from_inventory = true,   -- desactivee le 13/11/2026 a la demande du responsable (niveaux gardes en base)
    name           = "Kakuzu : Désintégration",
    rank           = "A",
    max_level      = 3,
    skill_point_cost = 2,
    category = "Ninjutsu",
    icon           = "ark_sub_hd/sub_kakuzu_desintegration",
    levels = {
        [1] = {
            description = "Technique combinée des masques Suiton et Katon. Verrouille une cible : le masque se déplace vers elle, forme une prison aqueuse, puis déclenche un torrent de flammes dévastateur. L'utilisateur reste libre de ses mouvements pendant toute la séquence.",
            chakra_cost             = 250,
            cooldown                = 50,
            lock_range              = 1200,
            cast_time               = 1.0,
            mask_speed              = 500,
            prison_hold_time        = 2.0,
            prison_damage_per_tick  = 8,
            fire_damage             = 180,
            stun_duration           = 3.5,
            burn_duration           = 4,
            burn_tick_rate          = 0.5,
            burn_damage_per_tick    = 12,
        },
        [2] = {
            description = "Masques renforcés : prison plus longue, flammes plus intenses et brûlure prolongée.",
            chakra_cost             = 300,
            cooldown                = 45,
            lock_range              = 1400,
            cast_time               = 0.9,
            mask_speed              = 550,
            prison_hold_time        = 2.5,
            prison_damage_per_tick  = 10,
            fire_damage             = 220,
            stun_duration           = 4.0,
            burn_duration           = 5,
            burn_tick_rate          = 0.5,
            burn_damage_per_tick    = 14,
        },
        [3] = {
            description = "Maîtrise totale de la Désintégration. Prison maximale, torrent de flammes dévastateur et brûlure prolongée.",
            chakra_cost             = 350,
            cooldown                = 40,
            lock_range              = 1600,
            cast_time               = 0.85,
            mask_speed              = 600,
            prison_hold_time        = 3.0,
            prison_damage_per_tick  = 12,
            fire_damage             = 260,
            stun_duration           = 5.0,
            burn_duration           = 6,
            burn_tick_rate          = 0.5,
            burn_damage_per_tick    = 16,
        },
    }
}

-- RETIREES DU JEU (30 septembre 2026), les deux variantes. Outil « fun » du
-- staff : le coup ragdollait la victime et, en version dure, l'expulsait du
-- serveur, sous le seul test IsAdmin — ni permission de kick, ni immunite de
-- rang, ni trace. Le fichier de la technique est supprime ; un kick passe par
-- la commande SAM, qui a tout cela.
--
-- LES ENTREES RESTENT, avec `hide_from_inventory` : une ligne deja en base ne
-- laisse pas la barre de combat pointer dans le vide, et le serveur refuse le tir.
SUB_JUTSU_TREE["sub_shting"] = {
    name = "SHTING !",
    rank = "S",
    max_level = 1,
    skill_point_cost = 2,
    category = "Staff",
    icon = "ark_sub_hd/sub_shting",
    admin_only = true,
    hide_from_inventory = true,
    retiree = true,   -- 08/12/2026 : outil retire (fichier supprime le 30/09), plus rien a regler au panel

    levels = {
        [1] = {
            description = "Utilise le pouvoir du SCHTING ! pour détruire les ennemis... et les kick.",
            chakra_cost = 0,
            cooldown = 5,
            duration = 20,
            swing_hit_time = 0.10,
            hit_range = 140,
            hit_hull = 24,
            push_power = 24960,
            push_up_min = 18,
            fallback_push_forward = 1500,
            ragdoll_velocity_mult = 100,
            ragdoll_force_mult = 220,
            kick_delay = 2,
            soft_recover_delay = 5,
            hit_sound_level = 350,
        },
    },
}

SUB_JUTSU_TREE["sub_shting_soft"] = {
    name = "SCHTING ! (soft)",
    rank = "S",
    max_level = 1,
    skill_point_cost = 2,
    category = "Staff",
    icon = "ark_sub_hd/sub_shting_soft",
    admin_only = true,
    hide_from_inventory = true,
    retiree = true,   -- 08/12/2026 : outil retire (fichier supprime le 30/09), plus rien a regler au panel

    levels = {
        [1] = {
            description = "Utilise le pouvoir du SCHTING ! pour détruire les ennemis !",
            chakra_cost = 0,
            cooldown = 5,
            duration = 20,
            swing_hit_time = 0.10,
            hit_range = 140,
            hit_hull = 24,
            push_power = 24960,
            push_up_min = 18,
            fallback_push_forward = 1500,
            ragdoll_velocity_mult = 100,
            ragdoll_force_mult = 220,
            kick_delay = 2,
            hit_sound_level = 350,
        },
    },
}

SUB_JUTSU_TREE["sub_petale_rose"] = {
    name = "Pétale de Rose",
    rank = "B",
    max_level = 3,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_petale_rose",

    levels = {
        [1] = {
            description = "Verrouille un joueur visé. Allié → soigne (impact + HoT). Ennemi → poison (DoT) + slow. Aucun verrouillage = aucun cast.",
            chakra_cost  = 200,
            cooldown     = 60,

            lock_range          = 3500,
            projectile_speed    = 1500,
            max_range           = 7000,
            projectile_lifetime = 6,
            homing_strength     = 8,
            hitbox              = 60,

            impact_heal        = 200,
            heal_per_tick      = 20,
            heal_duration      = 5,
            heal_tick_interval = 0.5,

            damage              = 60,
            poison_per_tick     = 12,
            poison_duration     = 5,
            poison_tick_interval= 0.5,
            slow_amount         = 0.55,
            slow_duration       = 4,
        },
        [2] = {
            description = "Verrouille un joueur. Heal renforcé / Poison + slow plus longs.",
            chakra_cost  = 250,
            cooldown     = 60,
            lock_range          = 4000,
            projectile_speed    = 1500,
            max_range           = 7500,
            projectile_lifetime = 6,
            homing_strength     = 9,
            hitbox              = 65,
            impact_heal        = 240,
            heal_per_tick      = 25,
            heal_duration      = 6,
            heal_tick_interval = 0.5,
            damage              = 70,
            poison_per_tick     = 15,
            poison_duration     = 6,
            poison_tick_interval= 0.5,
            slow_amount         = 0.50,
            slow_duration       = 5,
        },
        [3] = {
            description = "Maîtrise complète : portée et homing maximaux.",
            chakra_cost  = 300,
            cooldown     = 55,
            lock_range          = 4500,
            projectile_speed    = 1600,
            max_range           = 8000,
            projectile_lifetime = 6,
            homing_strength     = 10,
            hitbox              = 70,
            impact_heal        = 280,
            heal_per_tick      = 30,
            heal_duration      = 7,
            heal_tick_interval = 0.5,
            damage              = 80,
            poison_per_tick     = 18,
            poison_duration     = 7,
            poison_tick_interval= 0.5,
            slow_amount         = 0.45,
            slow_duration       = 6,
        },
    }
}

-- ═══ HERITAGE ERMITE SINGE (rework d'Enma, Roi des Singes, 29/11/2026 — demande d'un joueur relayee par Slayn) ═══
-- Code : addons/ark_ermite_singe (mode, enchainement, rendu) et autorun/server/sub_invocation_enma.lua + entite
-- ark_invocation_enma (invocation). Rangs B et S de l'heritage : Poigne du Singe et Transformation, inchangees.

-- ── E · Genin ─────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_ermite_singe_mode"] = {
    name = "Mode Ermite Singe",
    rank = "E",
    prereq_grade = "genin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Ermite Singe",
    icon = "ark_sub_hd/sub_ermite_singe_mode",

    levels = {
        [1] = {
            description = "Puissance du Roi des Singes : le chakra naturel vous enveloppe de rubans d'or et l'ombre d'Enma se dresse derrière vous. Renforce la vitalité, la puissance et l'agilité, et vous rapproche de la puissance d'Enma : dégâts physiques et jutsu accrus, esquive, soins reçus renforcés. Dure tant que le chakra le permet ; relancez pour quitter le mode.",
            chakra_cost = 50, chakra_cost_per_sec = 20, cooldown = 20,
            singe_bonus_physique = 0.05, singe_bonus_jutsu = 0.05, singe_esquive = 0.04, singe_soins_recus = 0.05,
            singe_regen = 0, singe_regen_duree = 30, singe_regen_cycle = 60,
        },
        [2] = {
            description = "Le chakra du Roi des Singes se stabilise.",
            chakra_cost = 50, chakra_cost_per_sec = 20, cooldown = 20,
            singe_bonus_physique = 0.07, singe_bonus_jutsu = 0.07, singe_esquive = 0.05, singe_soins_recus = 0.07,
            singe_regen = 0, singe_regen_duree = 30, singe_regen_cycle = 60,
        },
        [3] = {
            description = "La puissance d'Enma coule dans vos membres.",
            chakra_cost = 50, chakra_cost_per_sec = 15, cooldown = 20,
            singe_bonus_physique = 0.10, singe_bonus_jutsu = 0.10, singe_esquive = 0.10, singe_soins_recus = 0.10,
            singe_regen = 0, singe_regen_duree = 30, singe_regen_cycle = 60,
        },
        [4] = {
            description = "Mode Ermite Singe avancé.",
            chakra_cost = 50, chakra_cost_per_sec = 15, cooldown = 20,
            singe_bonus_physique = 0.13, singe_bonus_jutsu = 0.10, singe_esquive = 0.10, singe_soins_recus = 0.13,
            singe_regen = 0, singe_regen_duree = 30, singe_regen_cycle = 60,
        },
        [5] = {
            description = "Maîtrise du Mode Ermite Singe : la puissance du Roi des Singes.",
            chakra_cost = 50, chakra_cost_per_sec = 15, cooldown = 20,
            singe_bonus_physique = 0.15, singe_bonus_jutsu = 0.10, singe_esquive = 0.10, singe_soins_recus = 0.15,
            singe_regen = 0, singe_regen_duree = 30, singe_regen_cycle = 60,
        },
    }
}

-- ── D · Genin confirmé ────────────────────────────────────────────────────
-- Cles neuves (enma_*) : les reglages du json sur health / duration / *_damage ne s'appliquent plus, les chiffres
-- de la demande prennent effet. chakra_cost, cooldown, attack_range et leash_radius gardent ceux du panel.
SUB_JUTSU_TREE["sub_invocation_enma"] = {
    name = "Invocation : Enma, Roi des Singes",
    rank = "D",
    max_level = 5,
    skill_point_cost = 1,
    category = "Ermite Singe",
    icon = "ark_sub_hd/sub_invocation_enma",

    levels = {
        [1] = {
            description = "Enma au sommet de sa puissance : invoque le Roi des Singes, qui règne sur le champ de bataille, le bâton Adamantin à la main. E en visant un ennemi : Enma l'attaque d'un combo de trois coups de bâton. Clic droit (relance) : Kongō Rōheki, Enma fait rempart de son corps et se change en cage d'adamantin autour de vous ; tout ce qui vous frappe dans la cage frappe Enma, jusqu'à ce qu'elle tombe. Dans la cage, vous ne lancez aucune technique ; relancez pour la défaire.",
            chakra_cost = 280, cooldown = 140,
            enma_pv = 1000, enma_duree = 10, enma_coup_1 = 40, enma_coup_2 = 70, enma_coup_3 = 110, enma_intervalle = 1.0,
            attack_range = 750, leash_radius = 1500, aim_tolerance_meters = 2, enma_barriere_rayon = 105,
        },
        [2] = {
            description = "Enma résiste mieux et frappe plus fort.",
            chakra_cost = 250, cooldown = 130,
            enma_pv = 1500, enma_duree = 15, enma_coup_1 = 60, enma_coup_2 = 100, enma_coup_3 = 120, enma_intervalle = 0.95,
            attack_range = 850, leash_radius = 1700, aim_tolerance_meters = 2, enma_barriere_rayon = 105,
        },
        [3] = {
            description = "Invocation stabilisée.",
            chakra_cost = 220, cooldown = 120,
            enma_pv = 2000, enma_duree = 20, enma_coup_1 = 75, enma_coup_2 = 110, enma_coup_3 = 140, enma_intervalle = 0.9,
            attack_range = 950, leash_radius = 1900, aim_tolerance_meters = 2, enma_barriere_rayon = 105,
        },
        [4] = {
            description = "Invocation avancée.",
            chakra_cost = 190, cooldown = 110,
            enma_pv = 2500, enma_duree = 25, enma_coup_1 = 90, enma_coup_2 = 120, enma_coup_3 = 160, enma_intervalle = 0.85,
            attack_range = 1050, leash_radius = 2100, aim_tolerance_meters = 2, enma_barriere_rayon = 105,
        },
        [5] = {
            description = "Maîtrise totale : Enma au sommet de sa puissance.",
            chakra_cost = 160, cooldown = 100,
            enma_pv = 3000, enma_duree = 25, enma_coup_1 = 100, enma_coup_2 = 150, enma_coup_3 = 220, enma_intervalle = 0.75,
            attack_range = 1150, leash_radius = 2300, aim_tolerance_meters = 2, enma_barriere_rayon = 105,
        },
    }
}

-- ── C · Chunin ────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_ermite_singe_enchainement"] = {
    name = "Enchaînement du Singe",
    rank = "C",
    prereq_grade = "chunin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Ermite Singe",
    icon = "ark_sub_hd/sub_ermite_singe_enchainement",

    -- v5 (02/12, LOCAL) : un coup de MELEE. Ruee de `singe_ench_portee` u au plus droit devant ; le premier coup doit
    -- toucher un ennemi dans l'arc du baton, sinon l'enchainement s'arrete (part de recharge gardee
    -- `singe_ench_rate_recharge`, part du chakra rendue `singe_ench_rate_chakra`). Degats physiques.
    levels = {
        [1] = {
            description = "Un enchaînement rapide et dévastateur : Enma devient le bâton Adamantin dans vos mains. Vous foncez droit devant et frappez : si le premier coup touche, sept coups rapides s'enchaînent sur l'ennemi (les coups au sol frappent aussi ceux qui sont autour), vous le lancez en l'air, l'enchaînez, puis l'écrasez au sol. Dans le vide, l'enchaînement s'arrête au premier coup.",
            chakra_cost = 300, cooldown = 60,
            singe_ench_degats = 400, singe_ench_etourdissement = 0, singe_ench_portee = 220,
            singe_ench_rate_recharge = 0.15, singe_ench_rate_chakra = 0.5,
        },
        [2] = {
            description = "Les coups de bâton s'alourdissent.",
            chakra_cost = 280, cooldown = 57,
            singe_ench_degats = 500, singe_ench_etourdissement = 0, singe_ench_portee = 220,
            singe_ench_rate_recharge = 0.15, singe_ench_rate_chakra = 0.5,
        },
        [3] = {
            description = "Enchaînement renforcé.",
            chakra_cost = 260, cooldown = 54,
            singe_ench_degats = 650, singe_ench_etourdissement = 0, singe_ench_portee = 240,
            singe_ench_rate_recharge = 0.15, singe_ench_rate_chakra = 0.5,
        },
        [4] = {
            description = "Enchaînement avancé.",
            chakra_cost = 240, cooldown = 51,
            singe_ench_degats = 800, singe_ench_etourdissement = 0, singe_ench_portee = 240,
            singe_ench_rate_recharge = 0.15, singe_ench_rate_chakra = 0.5,
        },
        [5] = {
            description = "Maîtrise de l'Enchaînement du Singe : l'écrasement au sol étourdit la cible.",
            chakra_cost = 220, cooldown = 48,
            singe_ench_degats = 950, singe_ench_etourdissement = 1.5, singe_ench_portee = 260,
            singe_ench_rate_recharge = 0.15, singe_ench_rate_chakra = 0.5,
        },
    }
}

-- ── B · Kakunin ───────────────────────────────────────────────────────────
-- 02/12/2026 (Slayn) : la Poigne du Singe d'origine revient telle quelle au rang B, a la place de l'Allonge du
-- Kongonyoi (v5). L'Allonge reste ecrite dans ark_ermite_singe (ARK_SINGE.Allonge) mais n'est plus branchee.
SUB_JUTSU_TREE["sub_poigne_singe"] = {
    name = "Poigne du Singe",
    rank = "B",
    max_level = 3,
    skill_point_cost = 1,
    category = "Taijutsu",
    icon = "ark_sub_hd/sub_poigne_singe",

    levels = {
        [1] = {
            description = "Invoque une immense main de singe qui attrape la cible par en dessous, l'ecrasant et l'etourdissant.",
            chakra_cost   = 50,
            cooldown      = 60,
            radius        = 200,
            damage        = 100,
            range         = 800,
            stun_duration = 4,
            duration      = 4,
        },
        [2] = {
            description = "Main plus etendue, stun plus long.",
            chakra_cost   = 60,
            cooldown      = 55,
            radius        = 220,
            damage        = 130,
            range         = 900,
            stun_duration = 4,
            duration      = 4,
        },
        [3] = {
            description = "Maitrise complete : portee maximale, stun severe.",
            chakra_cost   = 70,
            cooldown      = 50,
            radius        = 250,
            damage        = 160,
            range         = 1000,
            stun_duration = 4,
            duration      = 4,
        },
    }
}

SUB_JUTSU_TREE["sub_chidori"] = {
    name = "Chidori",
    rank = "A",
    max_level = 5,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_chidori",

    levels = {
        [1] = {
            description = "Charge immobile, puis course perforante dirigeable. Le premier ennemi traverse encaisse l'impact, un burst court et une perturbation nerveuse.",
            chakra_cost = 200,
            cooldown    = 45,
            charge_time = 1.1,
            duration    = 3.2,
            run_speed_add = 720,
            hitbox      = 95,
            damage      = 200,
            explosion_damage = 90,
            explosion_radius = 120,
            knockback_power  = 300,
            knockback_up     = 110,
            stun_duration    = 1.5,
            post_hit_slow_mult     = 0.78,
            post_hit_slow_duration = 1.1,
            fatigue_slow_mult      = 0.85,
            fatigue_duration       = 2.0,
            impact_frame_range     = 1200,
        },
        [2] = {
            description = "Charge plus rapide, course plus longue et perforation accrue.",
            chakra_cost = 180,
            cooldown    = 40,
            charge_time = 1.05,
            duration    = 3.3,
            run_speed_add = 760,
            hitbox      = 97,
            damage      = 260,
            explosion_damage = 115,
            explosion_radius = 125,
            knockback_power  = 320,
            knockback_up     = 115,
            stun_duration    = 1.7,
            post_hit_slow_mult     = 0.75,
            post_hit_slow_duration = 1.2,
            fatigue_slow_mult      = 0.84,
            fatigue_duration       = 1.95,
            impact_frame_range     = 1200,
        },
        [3] = {
            description = "Maitrise : chakra reduit, course plus vive, degats et burst augmentes.",
            chakra_cost = 160,
            cooldown    = 35,
            charge_time = 1.0,
            duration    = 3.4,
            run_speed_add = 800,
            hitbox      = 100,
            damage      = 320,
            explosion_damage = 145,
            explosion_radius = 130,
            knockback_power  = 340,
            knockback_up     = 120,
            stun_duration    = 1.9,
            post_hit_slow_mult     = 0.72,
            post_hit_slow_duration = 1.3,
            fatigue_slow_mult      = 0.82,
            fatigue_duration       = 1.9,
            impact_frame_range     = 1200,
        },
        [4] = {
            description = "Course fulgurante, impact lourd et jambes coupees plus longtemps.",
            chakra_cost = 140,
            cooldown    = 30,
            charge_time = 0.95,
            duration    = 3.5,
            run_speed_add = 840,
            hitbox      = 102,
            damage      = 380,
            explosion_damage = 170,
            explosion_radius = 135,
            knockback_power  = 360,
            knockback_up     = 125,
            stun_duration    = 2.1,
            post_hit_slow_mult     = 0.70,
            post_hit_slow_duration = 1.4,
            fatigue_slow_mult      = 0.81,
            fatigue_duration       = 1.85,
            impact_frame_range     = 1200,
        },
        [5] = {
            description = "Maitrise ultime. Charge eclair, course la plus rapide, degats et decharge maximaux.",
            chakra_cost = 120,
            cooldown    = 25,
            charge_time = 0.9,
            duration    = 3.6,
            run_speed_add = 880,
            hitbox      = 105,
            damage      = 450,
            explosion_damage = 200,
            explosion_radius = 140,
            knockback_power  = 380,
            knockback_up     = 130,
            stun_duration    = 2.3,
            post_hit_slow_mult     = 0.68,
            post_hit_slow_duration = 1.5,
            fatigue_slow_mult      = 0.80,
            fatigue_duration       = 1.8,
            impact_frame_range     = 1200,
        },
    },
}

SUB_JUTSU_TREE["sub_chidori_ketsumei"] = {
    name = "Chidori Ketsumei",
    rank = "A",
    max_level = 3,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_chidori_ketsumei",

    levels = {
        [1] = {
            description = "Course perforante de type Chidori infusee au sang. Impact unique avec burst court et perturbation nerveuse.",
            chakra_cost = 320,
            cooldown = 55,
            charge_time = 1.0,
            duration = 3.2,
            speed_bonus = 720,
            hitbox = 95,
            damage = 140,
            explosion_damage = 65,
            explosion_radius = 120,
            knockback_power = 300,
            knockback_up = 110,
            stun_duration = 1.8,
            post_hit_slow_mult = 0.78,
            post_hit_slow_duration = 1.1,
            fatigue_slow_mult = 0.85,
            fatigue_duration = 2.0,
            impact_frame_range = 1200,
        },
        [2] = {
            description = "Version stabilisee : vitesse et perforation accrues, burst plus net et fatigue reduite.",
            chakra_cost = 340,
            cooldown = 52,
            charge_time = 0.95,
            duration = 3.4,
            speed_bonus = 800,
            hitbox = 100,
            damage = 165,
            explosion_damage = 78,
            explosion_radius = 130,
            knockback_power = 340,
            knockback_up = 120,
            stun_duration = 2.1,
            post_hit_slow_mult = 0.72,
            post_hit_slow_duration = 1.3,
            fatigue_slow_mult = 0.82,
            fatigue_duration = 1.9,
            impact_frame_range = 1200,
        },
        [3] = {
            description = "Maitrise du Ketsumei : dash fulgurant, decharge interne violente et burst precis au point d'impact.",
            chakra_cost = 360,
            cooldown = 48,
            charge_time = 0.9,
            duration = 3.6,
            speed_bonus = 880,
            hitbox = 105,
            damage = 190,
            explosion_damage = 92,
            explosion_radius = 140,
            knockback_power = 380,
            knockback_up = 130,
            stun_duration = 2.4,
            post_hit_slow_mult = 0.68,
            post_hit_slow_duration = 1.5,
            fatigue_slow_mult = 0.8,
            fatigue_duration = 1.8,
            impact_frame_range = 1200,
        },
    }
}

SUB_JUTSU_TREE["sub_aura_demoniaque"] = {
    name = "Aura Demoniaque",
    rank = "A",
    max_level = 3,
    skill_point_cost = 1,
    category = "Auras / Passifs",
    icon = "ark_sub_hd/sub_aura_demoniaque",

    levels = {
        [1] = {
            description = "Enveloppe le lanceur d'une aura demoniaque : plus rapide, plus resistant et plus fort tant qu'elle dure.",
            chakra_cost = 80,
            cooldown = 85,
            duration = 20,
            move_speed_bonus = 0.15,
            damage_resistance = 15,
            damage_bonus = 0.15,
        },
        [2] = {
            description = "Aura demoniaque intensifiee : vitesse, resistance et degats accrus, plus longtemps.",
            chakra_cost = 95,
            cooldown = 80,
            duration = 25,
            move_speed_bonus = 0.25,
            damage_resistance = 25,
            damage_bonus = 0.25,
        },
        [3] = {
            description = "Maitrise de l'aura demoniaque : vitesse, resistance et degats au plus haut.",
            chakra_cost = 110,
            cooldown = 75,
            duration = 30,
            move_speed_bonus = 0.35,
            damage_resistance = 35,
            damage_bonus = 0.35,
        },
    }
}

SUB_JUTSU_TREE["sub_boule_feu_electrifiee"] = {
    name = "Boule de Feu Electrifiee",
    rank = "A",
    max_level = 3,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_boule_feu_electrifiee",

    levels = {
        [1] = {
            description = "Lance une boule de feu electrifiee avec l'enchainement Uchiha Supreme. L'impact inflige des degats de zone et stun 1s.",
            chakra_cost = 95,
            cooldown = 24,
            damage = 170,
            zone_radius = 330,
            projectile_speed = 105,
            stun_duration = 1.0,
            hitbox_scale = 100,
        },
        [2] = {
            description = "Version amelioree : projectile plus rapide et explosion plus puissante. Stun 1s conserve.",
            chakra_cost = 105,
            cooldown = 22,
            damage = 210,
            zone_radius = 360,
            projectile_speed = 115,
            stun_duration = 1.0,
            hitbox_scale = 100,
        },
        [3] = {
            description = "Maitrise de la boule de feu electrifiee : impact devastateur en zone et etourdissement court de 1s.",
            chakra_cost = 120,
            cooldown = 20,
            damage = 250,
            zone_radius = 400,
            projectile_speed = 125,
            stun_duration = 1.0,
            hitbox_scale = 100,
        },
    }
}

SUB_JUTSU_TREE["sub_yagai_activation"] = {
    name = "YAGAI : ACTIVATION",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Taijutsu",
    icon = "ark_sub_hd/sub_yagai_activation",

    levels = {
        [1] = {
            description = "Transformation Yagai au sol: avance automatique, percute et traverse les cibles. Drain de 5% des PV max/s.",
            chakra_cost = 160,
            cooldown = 70,
            duration = 10,
            speed = 950,
            impact_damage = 180,
            impact_radius = 130,
            passage_hit_cooldown = 0.6,
            hp_drain_pct_per_sec = 0.05,
        },
        [2] = {
            description = "Yagai accelere et impact plus violent. Toujours 5% des PV max/s de drain.",
            chakra_cost = 180,
            cooldown = 65,
            duration = 10,
            speed = 1050,
            impact_damage = 230,
            impact_radius = 140,
            passage_hit_cooldown = 0.55,
            hp_drain_pct_per_sec = 0.05,
        },
        [3] = {
            description = "Maitrise de Yagai: vitesse maximale et impacts devastateurs. Drain de 5% des PV max/s.",
            chakra_cost = 200,
            cooldown = 60,
            duration = 10,
            speed = 1150,
            impact_damage = 280,
            impact_radius = 150,
            passage_hit_cooldown = 0.5,
            hp_drain_pct_per_sec = 0.05,
        },
    }
}

SUB_JUTSU_TREE["sub_suiton_maelstrom_aquatique"] = {
    -- `nature` : rattache la technique a une gemme elementaire. Sans elle,
    -- seules les techniques des 5 arbres de nature en beneficiaient.
    nature = "Suiton",
    name = "Maelström Aquatique",
    rank = "X",
    max_level = 3,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_suiton_maelstrom_aquatique",
    -- Rang X : cachee du CATALOGUE comme les autres techniques de ce rang. Son
    -- porteur la voit quand meme, le menu montre toujours ce qu'on possede
    -- (cl_combat_interface.lua, Visible). `hidden = false` la garde obtenable
    -- par parchemin.
    admin_only = true,
    hidden = false,

    levels = {
        [1] = {
            description = "Projette un maelström dévastateur : dégâts massifs en zone et vol de chakra (% max).",
            chakra_cost = 2240,
            cooldown = 200,
            projectile_speed = 880,
            hit_damage = 520,
            chakra_steal_pct_max = 5,
            max_dist = 2100,
            splash_radius = 165,
        },
        [2] = {
            description = "Courant plus rapide et aspiration renforcée.",
            chakra_cost = 1680,
            cooldown = 150,
            projectile_speed = 960,
            hit_damage = 640,
            chakra_steal_pct_max = 6,
            max_dist = 2280,
            splash_radius = 185,
        },
        [3] = {
            description = "Tempête aquatique maximale.",
            chakra_cost = 1120,
            cooldown = 100,
            projectile_speed = 1040,
            hit_damage = 780,
            chakra_steal_pct_max = 7,
            max_dist = 2460,
            splash_radius = 205,
        },
    },
}

SUB_JUTSU_TREE["sub_futon_oeil_cyclone"] = {
    -- `nature` : rattache la technique a une gemme elementaire. Sans elle,
    -- seules les techniques des 5 arbres de nature en beneficiaient.
    nature = "Futon",
    name = "Œil du Cyclone",
    rank = "X",
    max_level = 3,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_futon_oeil_cyclone",
    admin_only = true,
    hidden = true,
    -- Cachee de l arbre mais OBTENABLE PAR PARCHEMIN (demande Slayn 01/08/2026) :
    -- sans ce drapeau, ARK_Scroll_InitRegistry saute la technique et elle ne peut etre
    -- donnee QUE par givesubjutsu. Les pupilles (no_scroll) restent exclues.
    force_scroll = true,

    levels = {
        [1] = {
            description = "Crée un tourbillon de Fûton autour de soi : aspire les ennemis dans le vortex, inflige des dégâts périodiques, puis les projette violemment.",
            chakra_cost = 600,
            cooldown = 50,
            pull_radius = 400,
            pull_duration = 5.0,
            pull_force = 1000,
            spin_force = 1600,
            lift_force = 800,
            max_height = 1400,
            damage_per_tick = 80,
            damage_tick_rate = 0.4,
            eject_force = 1800,
            eject_up_force = 700,
            damage = 400,
        },
        [2] = {
            description = "Le vortex s'intensifie : rayon et forces accrues, dégâts périodiques augmentés, éjection plus violente.",
            chakra_cost = 700,
            cooldown = 45,
            pull_radius = 450,
            pull_duration = 7.0,
            pull_force = 1100,
            spin_force = 1700,
            lift_force = 850,
            max_height = 1500,
            damage_per_tick = 110,
            damage_tick_rate = 0.4,
            eject_force = 2200,
            eject_up_force = 850,
            damage = 550,
        },
        [3] = {
            description = "Maîtrise absolue : un cyclone dévastateur aspire tout dans son rayon, inflige des dégâts continus dévastateurs, puis éjecte les cibles avec une force colossale.",
            chakra_cost = 800,
            cooldown = 40,
            pull_radius = 500,
            pull_duration = 10.0,
            pull_force = 1200,
            spin_force = 1800,
            lift_force = 900,
            max_height = 1600,
            damage_per_tick = 140,
            damage_tick_rate = 0.4,
            eject_force = 2600,
            eject_up_force = 1000,
            damage = 700,
        },
    },
}

SUB_JUTSU_TREE["sub_doton_prison_roche"] = {
    -- `nature` : rattache la technique a une gemme elementaire. Sans elle,
    -- seules les techniques des 5 arbres de nature en beneficiaient.
    nature = "Doton",
    name = "Prison de Roche",
    rank = "X",
    max_level = 3,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_doton_prison_roche",
    admin_only = true,
    hidden = true,
    -- Cachee de l arbre mais OBTENABLE PAR PARCHEMIN (demande Slayn 01/08/2026) :
    -- sans ce drapeau, ARK_Scroll_InitRegistry saute la technique et elle ne peut etre
    -- donnee QUE par givesubjutsu. Les pupilles (no_scroll) restent exclues.
    force_scroll = true,

    levels = {
        [1] = {
            description = "Élève une prison de roche au point visé, emprisonne et draine le chakra des cibles proches.",
            chakra_cost = 1460,
            cooldown = 180,
            range = 550,
            damage_per_tick = 120,
            chakra_steal_per_tick = 40,
            tick_rate = 0.6,
            duration = 6,
        },
        [2] = {
            description = "Prison plus vaste et drain renforcé.",
            chakra_cost = 1265,
            cooldown = 135,
            range = 620,
            damage_per_tick = 155,
            chakra_steal_per_tick = 55,
            tick_rate = 0.55,
            duration = 7,
        },
        [3] = {
            description = "Prison colossale de Doton, drain maximal.",
            chakra_cost = 973,
            cooldown = 95,
            range = 700,
            damage_per_tick = 195,
            chakra_steal_per_tick = 70,
            tick_rate = 0.5,
            duration = 8,
        },
    },
}

SUB_JUTSU_TREE["sub_inton_zone"] = {
    name = "Zone d'Inton",
    rank = "A",
    max_level = 3,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_inton_zone",

    levels = {
        [1] = {
            description = "Fait surgir une mare fantomatique au sol : dégâts périodiques, aspiration vers le centre et ralentissement des intrus.",
            chakra_cost = 95,
            cooldown = 52,
            trace_distance = 880,
            duration_sec = 7,
            tick_rate = 0.55,
            zone_radius = 340,
            damage_per_tick = 26,
            pull_force = 380,
            slow_mult = 0.58,
            slow_apply_duration = 0.95,
        },
        [2] = {
            description = "Zone plus étendue, tourbillon plus tenace et dégâts accrus.",
            chakra_cost = 85,
            cooldown = 44,
            trace_distance = 980,
            duration_sec = 8,
            tick_rate = 0.5,
            zone_radius = 400,
            damage_per_tick = 34,
            pull_force = 460,
            slow_mult = 0.52,
            slow_apply_duration = 1.05,
        },
        [3] = {
            description = "Inton dévastateur : large bassin spectral qui broie et ralentit durablement.",
            chakra_cost = 75,
            cooldown = 38,
            trace_distance = 1100,
            duration_sec = 9,
            tick_rate = 0.48,
            zone_radius = 460,
            damage_per_tick = 42,
            pull_force = 540,
            slow_mult = 0.48,
            slow_apply_duration = 1.15,
        },
    },
}

SUB_JUTSU_TREE["sub_substitution_preparee"] = {
    name = "Substitution préparée",
    rank = "B",
    max_level = 3,
    skill_point_cost = 1,
    category = "Soin / Support",
    icon = "ark_sub_hd/sub_substitution_preparee",

    levels = {
        [1] = {
            description = "Prépare une substitution : pendant quelques secondes, le tout premier dégât subi (sauf chute / noyade) est annulé — vous réapparaissez en reculant dans un nuage de fumée ; si l'assaillant est un joueur, il est brièvement sonné.",
            chakra_cost = 52,
            cooldown = 42,
            buff_duration_sec = 12,
            blink_distance = 240,
            stun_attacker_sec = 0.42,
        },
        [2] = {
            description = "Fenêtre plus longue, recul plus marqué et étourdissement prolongé.",
            chakra_cost = 46,
            cooldown = 36,
            buff_duration_sec = 14,
            blink_distance = 280,
            stun_attacker_sec = 0.52,
        },
        [3] = {
            description = "Maîtrise du piège de substitution : fenêtre étendue, éclipse brutale et stun renforcé.",
            chakra_cost = 40,
            cooldown = 30,
            buff_duration_sec = 16,
            blink_distance = 320,
            stun_attacker_sec = 0.62,
        },
    },
}

SUB_JUTSU_TREE["sub_meteore_volcanique"] = {
    -- `nature` : rattache la technique a une gemme elementaire. Sans elle,
    -- seules les techniques des 5 arbres de nature en beneficiaient.
    nature = "Katon",
    name = "Météore Volcanique",
    rank = "X",
    max_level = 3,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_meteore_volcanique",
    admin_only = true,
    hidden = true,
    -- Cachee de l arbre mais OBTENABLE PAR PARCHEMIN (demande Slayn 01/08/2026) :
    -- sans ce drapeau, ARK_Scroll_InitRegistry saute la technique et elle ne peut etre
    -- donnee QUE par givesubjutsu. Les pupilles (no_scroll) restent exclues.
    force_scroll = true,

    levels = {
        [1] = {
            description = "Invoque un météore en altitude : maintenez le clic droit pour charger la puissance, relâchez pour frapper. Dégâts de zone et brûlure.",
            chakra_cost = 4250,
            cooldown = 400,
            max_charge_seconds = 5,
            max_distance = 1000,
            meteor_speed = 2000,
            impact_radius = 400,
            base_damage = 101,
            burn_duration = 4,
            burn_tick_rate = 0.5,
            burn_damage_per_tick = 12,
            dmg_charge_mult = 1,
        },
        [2] = {
            description = "Météore plus rapide et zone d'impact plus meurtrière.",
            chakra_cost = 3188,
            cooldown = 300,
            max_charge_seconds = 5,
            max_distance = 1000,
            meteor_speed = 3000,
            impact_radius = 400,
            base_damage = 126,
            burn_duration = 4.5,
            burn_tick_rate = 0.45,
            burn_damage_per_tick = 14,
            dmg_charge_mult = 1,
        },
        [3] = {
            description = "Chute céleste maximale : dégâts et vitesse de chute augmentés.",
            chakra_cost = 2125,
            cooldown = 200,
            max_charge_seconds = 5,
            max_distance = 1000,
            meteor_speed = 4000,
            impact_radius = 400,
            base_damage = 167,
            burn_duration = 5,
            burn_tick_rate = 0.4,
            burn_damage_per_tick = 16,
            dmg_charge_mult = 1,
        },
    },
}

SUB_JUTSU_TREE["sub_hozuki_corne_sang_pur"] = {
    name = "Corne de Sang Pure",
    rank = "A",
    max_level = 3,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_hozuki_corne_sang_pur",

    levels = {
        [1] = {
            description = "[Hozuki] Technique de la lignée : une aura de chakra vous enveloppe tandis que vous puisez dans un sang plus pur pour vous durcir au combat.",
            chakra_cost = 45,
            cooldown = 75,
            chakra_drain = 9,
            hp_bonus_percent = 10,
            damage_resistance = 10,
            move_speed_bonus = 0.08,
            damage_bonus_physical = 0.08,
            damage_bonus_jutsu = 0.08,
        },
        [2] = {
            description = "Forme intermédiaire de la Corne de Sang Pure : le corps devient une arme plus résistante et plus meurtrière, sous une aura plus dense.",
            chakra_cost = 55,
            cooldown = 90,
            chakra_drain = 11,
            hp_bonus_percent = 18,
            damage_resistance = 18,
            move_speed_bonus = 0.15,
            damage_bonus_physical = 0.15,
            damage_bonus_jutsu = 0.15,
        },
        [3] = {
            description = "Maîtrise de la lignée : la Corne de Sang Pure atteint son apogée ; tant que votre chakra suffit, puissance et endurance frôlent l’état idéal sous une aura éclatante.",
            chakra_cost = 65,
            cooldown = 105,
            chakra_drain = 14,
            hp_bonus_percent = 30,
            damage_resistance = 30,
            move_speed_bonus = 0.22,
            damage_bonus_physical = 0.22,
            damage_bonus_jutsu = 0.22,
        },
    },
}

SUB_JUTSU_TREE["sub_chinoike_golem_sang"] = {
    name = "Golem de Sang",
    rank = "X",
    max_level = 1,
    skill_point_cost = 2,
    category = "Invocations",
    icon = "ark_sub_hd/sub_chinoike_golem_sang",

    levels = {
        [1] = {
            description = "[Chinoike] Phase de charge sanguine puis apparition d'un colosse de sang. M1 lame de sang life-steal, M2 frappe au sol AoE, E invoque trois marées sanguines autour du golem. Passif : armure de sang réduisant les dégâts, explosion en fin de transformation.",

            chakra_cost = 400,
            cooldown = 150,
            duration = 25,
            charge_duration = 2.5,
            model = "models/arkaia/slayn/83/golemlave_fix.mdl",

            m1_damage = 180,
            m1_lifesteal_pct = 0.35,
            m1_attack_cd = 1.1,
            m1_range = 320,
            m1_hitbox_radius = 220,
            m1_progressive_damage = 18,
            m1_progressive_ticks = 3,
            m1_progressive_interval = 1.0,

            m2_damage = 280,
            m2_attack_cd = 2.2,
            m2_hit_delay = 0.45,
            m2_range = 220,
            m2_radius = 280,

            e_cooldown = 22,
            mare_count = 3,
            mare_spread = 240,
            mare_duration = 6,
            mare_radius = 450,
            mare_slow = 25,
            mare_pull = 35,
            mare_bleed = 14,
            mare_heal = 4,

            resistance_physical = 0.30,
            resistance_jutsu = 0.30,
            armor_break_radius = 280,
            armor_break_damage = 220,
        },
    },
}

SUB_JUTSU_TREE["sub_lien_ame"] = {
    name             = "Lien d'Âme",
    rank             = "WL",
    max_level        = 1,
    skill_point_cost = 0,
    category = "Soin / Support",
    icon             = "ark_sub_hd/sub_lien_ame",
    wl_only          = true,

    levels = {
        [1] = {
            description = "[WL Jumeaux] Lien spirituel permanent unissant deux âmes. Le Jumeau Offensif reçoit un bonus de dégâts et une aura noire. Le Jumeau Défensif reçoit une résistance accrue et une aura blanche. [I] Transposition Spirituelle : échange instantané des positions. [T] Rejoindre son jumeau. Les deux partagent une seule recharge, commune aux deux jumeaux, et coûtent du chakra. Âme partagée : si l'un tombe, l'autre aussi.",

            chakra_cost = 300,
            cooldown    = 0,

            damage_bonus    = 0.25,
            resistance_bonus = 0.25,

            transpose_chakra_cost = 500,
            transpose_cooldown    = 120,

            -- 07/11/2026 (Slayn) : rejoindre son jumeau coute du chakra, regle au panel
            teleport_chakra_cost  = 200,
            teleport_cooldown     = 15,
        },
    },
}

SUB_JUTSU_TREE["sub_poing_hache_destructeur"] = {
    name             = "Poing Hache Destructeur",
    rank             = "S",
    max_level        = 3,
    skill_point_cost = 2,
    category = "Taijutsu",
    icon             = "ark_sub_hd/sub_poing_hache_destructeur",
    wl_only          = true,

    levels = {
        [1] = {
            description           = "Transforme le bras droit en une gigantesque hache organique. Augmente les dégâts physiques et la vitesse de déplacement. Consomme du chakra par seconde tant qu'active.",
            chakra_cost           = 60,
            chakra_per_second     = 15,
            damage_bonus_physical = 0.25,
            move_speed_bonus      = 0.10,
            hit_range             = 180,
            hit_hull              = 55,
            bleed_damage          = 6,
            bleed_ticks           = 4,
            bleed_interval        = 1,
        },
        [2] = {
            description           = "La hache organique gagne en puissance. L'énergie naturelle renforce chaque impact et décuple la mobilité.",
            chakra_cost           = 75,
            chakra_per_second     = 18,
            damage_bonus_physical = 0.35,
            move_speed_bonus      = 0.15,
            hit_range             = 200,
            hit_hull              = 60,
            bleed_damage          = 10,
            bleed_ticks           = 4,
            bleed_interval        = 1,
        },
        [3] = {
            description           = "Maîtrise absolue de la transformation. La hache devient une arme de destruction massive au corps à corps, portée par une vitesse bestiale.",
            chakra_cost           = 90,
            chakra_per_second     = 22,
            damage_bonus_physical = 0.45,
            move_speed_bonus      = 0.20,
            hit_range             = 220,
            hit_hull              = 65,
            bleed_damage          = 14,
            bleed_ticks           = 4,
            bleed_interval        = 1,
        },
    },
}

SUB_JUTSU_TREE["sub_propulseurs_chakra"] = {
    name             = "Propulseurs de Chakra",
    rank             = "S",
    max_level        = 3,
    skill_point_cost = 2,
    category = "Transformations",
    icon             = "ark_sub_hd/sub_propulseurs_chakra",
    wl_only          = true,

    levels = {
        [1] = {
            description          = "Active des propulseurs de chakra sur les mains. Le lanceur s'élance vers une cible verrouillée et enchaîne un combo aérien dévastateur.",
            chakra_cost          = 70,
            cooldown             = 45,
            -- Dégâts (physiques)
            damage1              = 55,    -- uppercut
            damage2              = 45,    -- second impact aérien
            damage3              = 110,   -- écrasement au sol
            -- Déplacement
            dash_speed           = 1200,
            lock_range           = 1200,
            uppercut_velocity    = 550,   -- vitesse d'envoi vers le haut (uppercut)
            finisher_velocity    = 2800,  -- vitesse d'écrasement au sol
            -- Timings
            suspension_duration  = 1.5,   -- durée de la suspension aérienne (s)
            combo_freeze_duration = 2,    -- durée du freeze input cible pendant le combo (s)
            ground_stun_duration = 3,     -- durée du stun sol après l'atterrissage (s)
        },
        [2] = {
            description          = "Les propulseurs gagnent en puissance. La vitesse de charge et les dégâts du combo aérien augmentent considérablement.",
            chakra_cost          = 65,
            cooldown             = 40,
            damage1              = 80,
            damage2              = 65,
            damage3              = 160,
            dash_speed           = 1400,
            lock_range           = 1400,
            uppercut_velocity    = 650,
            finisher_velocity    = 3000,
            suspension_duration  = 1.5,
            combo_freeze_duration = 2,
            ground_stun_duration = 3,
        },
        [3] = {
            description          = "Maîtrise absolue des Propulseurs de Chakra. La charge est percutante et le combo aérien d'une violence extrême.",
            chakra_cost          = 60,
            cooldown             = 35,
            damage1              = 110,
            damage2              = 90,
            damage3              = 220,
            dash_speed           = 1600,
            lock_range           = 1600,
            uppercut_velocity    = 750,
            finisher_velocity    = 3200,
            suspension_duration  = 1.5,
            combo_freeze_duration = 2,
            ground_stun_duration = 3,
        },
    },
}

-- ── TENSEIGAN — 転生眼 ───────────────────────────────────────────────────────
-- Evolution du Byakugan. Elle en REPREND tout le socle (jûken, fermeture des
-- tenketsu, perception) en levant le meme drapeau interne, puis y ajoute ses
-- propres techniques.
--
-- UNE SEULE ENTREE, PLUSIEURS TECHNIQUES : le slot se parcourt a la touche E,
-- comme les Petales de Rose. La premiere position ouvre et ferme la pupille,
-- les suivantes sont ses techniques.
--
-- La portee de perception est VOLONTAIREMENT COURTE face au Byakugan (dont la
-- portee effective monte a 4000) : demande de Slayn, pour que le Tenseigan
-- reste une pupille de combat et ne devienne pas un radar de carte.
SUB_JUTSU_TREE["sub_tenseigan"] = {
    -- Pupille : jamais de parchemin, elle s'obtient par le RP.
    no_scroll = true,
    name = "Tenseigan",
    rank = "S",
    max_level = 3,
    skill_point_cost = 2,
    category = "Dojutsu",
    icon = "ark_sub_hd/sub_tenseigan",

    levels = {
        [1] = {
            description = "Éveil du Tenseigan : perception du chakra céleste, jûken renforcé.\n[E] change de technique : Pupille / Prison gravitationnelle / Bouclier céleste / Vision accrue.\nChaque coup de mêlée repousse la cible.\nLe puits aspire une seconde avant de se refermer : on peut encore en sortir.\nUn captif n'appartient qu'à toi : personne d'autre ne peut le toucher, et ses tenketsu se ferment deux fois plus vite sous tes coups.\nVision accrue : les joueurs cachés derrière les murs apparaissent en entier et tu bouges librement, pour trois fois plus de chakra. [T] projette ton regard à travers les murs.",
            chakra_cost = 30,
            chakra_per_second = 6,
            cooldown = 25,
            speed_bonus = 55,

            -- Jûken. Repris du Byakugan pour que la fermeture des tenketsu se
            -- comporte pareil : c'est la meme ecole de combat.
            tenketsu_close_left = 15,
            bonus_damage_per_tenketsu = 0.15,
            reset_delay = 45,

            -- Recul pose par CHAQUE coup de melee pupille ouverte. Le M1 de base
            -- n'en a aucun : c'est un ajout net, pas un remplacement. A plat
            -- (melee_push_up = 0) pour ne pas decoller la victime hors de portee.
            melee_push = 180,
            melee_push_up = 0,

            -- Prison gravitationnelle. 20 m de portee, 3,5 m de zone.
            -- Un SLOW FORT, jamais une immobilisation : un stun de 3 s a 20 m
            -- serait iningerable en duel.
            prison_range = 1050,
            prison_radius = 185,
            prison_slow = 0.72,      -- 72 % de vitesse en moins
            prison_duration = 2.5,
            prison_cooldown = 42,
            prison_chakra = 90,
            -- Amorce : le temps que dure l'aspiration AVANT la fermeture.
            -- C'est la fenetre pendant laquelle la cible peut encore fuir.
            prison_windup = 0.9,
            prison_pull = 260,
            -- Recharge quand le puits n'attrape personne. Rater ne doit pas
            -- couter le meme prix que reussir.
            prison_cooldown_rate = 8,
            -- Tenketsu fermes en frappant un captif, en multiple du normal.
            prison_juken_mult = 2,

            -- Bouclier celeste. Reduit fortement, ne nie jamais.
            shield_duration = 2.5,
            shield_cooldown = 30,
            shield_chakra = 70,
            shield_reduction = 0.70, -- 70 % des degats absorbes
            shield_knockback = 320,
            -- Rayon du dome : il ecarte tout seul qui entre dedans.
            shield_radius = 130,
            -- Projectiles devies avant que la coque ne laisse passer.
            shield_deflects = 2,
            -- Vision accrue (4e position du E) et projection du regard (T) :
            -- les memes que le Byakugan (sub_byakugan.lua). La projection porte
            -- aussi loin que la vision du Tenseigan, bien en deca du Byakugan.
            vision_drain_mult = 3,
            vision_portee_mult = 3,
            regard_range = 1600,
            regard_speed = 900,
            regard_drain_mult = 4,
        },
        [2] = {
            description = "Maîtrise : perception élargie, puits plus large et plus avide.\nLe dôme écarte de lui-même qui s'approche et dévie trois projectiles.\nVision accrue : les joueurs cachés derrière les murs apparaissent en entier et tu bouges librement, pour trois fois plus de chakra. [T] projette ton regard à travers les murs.",
            chakra_cost = 30,
            chakra_per_second = 5,
            cooldown = 22,
            speed_bonus = 65,
            tenketsu_close_left = 18,
            bonus_damage_per_tenketsu = 0.18,
            reset_delay = 45,
            melee_push = 220,
            melee_push_up = 0,
            prison_range = 1050,
            prison_radius = 205,
            prison_slow = 0.78,
            prison_duration = 2.8,
            prison_cooldown = 38,
            prison_chakra = 85,
            -- Amorce : le temps que dure l'aspiration AVANT la fermeture.
            -- C'est la fenetre pendant laquelle la cible peut encore fuir.
            prison_windup = 0.85,
            prison_pull = 300,
            -- Recharge quand le puits n'attrape personne. Rater ne doit pas
            -- couter le meme prix que reussir.
            prison_cooldown_rate = 8,
            -- Tenketsu fermes en frappant un captif, en multiple du normal.
            prison_juken_mult = 2.5,
            shield_duration = 2.8,
            shield_cooldown = 27,
            shield_chakra = 65,
            shield_reduction = 0.78,
            shield_knockback = 380,
            -- Rayon du dome : il ecarte tout seul qui entre dedans.
            shield_radius = 145,
            -- Projectiles devies avant que la coque ne laisse passer.
            shield_deflects = 3,
            vision_drain_mult = 3,
            vision_portee_mult = 3,
            regard_range = 1800,
            regard_speed = 900,
            regard_drain_mult = 4,
        },
        [3] = {
            description = "Tenseigan accompli : le puits happe de plus loin et retient plus longtemps.\nLe dôme dévie quatre projectiles, et un captif perd le triple de tenketsu.\nVision accrue : les joueurs cachés derrière les murs apparaissent en entier et tu bouges librement, pour trois fois plus de chakra. [T] projette ton regard à travers les murs.",
            chakra_cost = 30,
            chakra_per_second = 4,
            cooldown = 20,
            speed_bonus = 75,
            tenketsu_close_left = 20,
            bonus_damage_per_tenketsu = 0.20,
            reset_delay = 45,
            melee_push = 260,
            melee_push_up = 0,
            prison_range = 1050,
            prison_radius = 225,
            prison_slow = 0.84,
            prison_duration = 3,
            prison_cooldown = 35,
            prison_chakra = 80,
            -- Amorce : le temps que dure l'aspiration AVANT la fermeture.
            -- C'est la fenetre pendant laquelle la cible peut encore fuir.
            prison_windup = 0.8,
            prison_pull = 340,
            -- Recharge quand le puits n'attrape personne. Rater ne doit pas
            -- couter le meme prix que reussir.
            prison_cooldown_rate = 7,
            -- Tenketsu fermes en frappant un captif, en multiple du normal.
            prison_juken_mult = 3,
            shield_duration = 3,
            shield_cooldown = 24,
            shield_chakra = 60,
            shield_reduction = 0.85,
            shield_knockback = 440,
            -- Rayon du dome : il ecarte tout seul qui entre dedans.
            shield_radius = 160,
            -- Projectiles devies avant que la coque ne laisse passer.
            shield_deflects = 4,
            vision_drain_mult = 3,
            vision_portee_mult = 3,
            regard_range = 2000,
            regard_speed = 900,
            regard_drain_mult = 4,
        },
    }
}

-- Portee de vision (halo) des pupilles, par niveau. La valeur EFFECTIVE en jeu = base * 2
-- (voir ARK_GetDojutsuVisionRange). Toute cle ici est auto-exposee au panel d'equilibrage
-- (<jutsuId>_vision_range_lv<n>, defaut base*2) via sh_equilibrage.lua.
ARK_DOJUTSU_VISION_BY_LEVEL = {
    sub_pupille_izuno       = {1300, 1550, 1800},
    sub_pupille_kibutsuji   = {2800, 3400, 4000},   -- *2 = 5600/6800/8000 (valeurs reelles Kibutsuji)
    sub_byakugan            = {1500, 1750, 2000},   -- Hyuga
    -- *2 = 1600/1800/2000 unites, soit ~30/34/38 m. Deliberement bien en deca
    -- du Byakugan : le Tenseigan voit mieux le chakra, pas plus loin.
    sub_tenseigan           = {800, 900, 1000},
    sub_sharingan           = {1000, 1150, 1300, 1450},   -- Uchiha
    sub_mangekyo_sharingan_sasuke = {1350, 1500, 1650},
    sub_mangekyo_sharingan_itachi  = {1350, 1500, 1650},
    sub_mangekyo_sharingan_indra   = {1350, 1500, 1650},
    sub_mangekyo_sharingan_shisui  = {1350, 1425, 1500, 1575, 1650},
    sub_mangekyo_sharingan_obito   = {1300, 1300, 1300},   -- *2 = 2600 (etait un fallback hardcode)
    sub_mangekyo_sharingan_sarada  = {1300, 1300, 1300},   -- *2 = 2600
    sub_ketsuryugan       = {1500, 1800, 2100},
    sub_kirisogan         = {900, 1050, 1200},    -- Karatachi : *2 = 1800/2100/2400
    sub_soryugan          = {1400, 1700, 2000},
    mugen_pupils          = {1400, 1400, 1400},   -- *2 = 2800 (voie clan Mugen, etait un fallback)
    komyoton_pas_de_lumiere = {1400, 1700, 2000}, -- *2 = 2800/3400/4000 (decouple de Kibutsuji)
    -- Mode ermite, detection senjutsu (ark_ermite_commun, sv_ermite_sens.lua) :
    -- des lueurs, pas des corps. *2 = 1200 a 1600 unites selon le niveau du
    -- mode, deliberement en deca du Sharingan (2000+) et du Byakugan (3000+).
    mode_ermite           = {600, 650, 700, 750, 800},
}

function ARK_GetDojutsuVisionRange(jutsuId, level)
    local t = ARK_DOJUTSU_VISION_BY_LEVEL[jutsuId]
    if not t or #t == 0 then return nil end
    -- 19/12 : le niveau reel (1 a 5) choisit le reglage du panel ; seule la table de base est bornee a sa taille.
    -- Avant, le niveau etait borne a #t (3 ou 4) d'abord : les portees posees au panel aux niveaux 4 et 5 n'etaient
    -- jamais lues (le panel prime sur le code).
    level = math.Clamp(math.floor(tonumber(level) or 1), 1, 5)
    local base = math.min(level, #t)

    if ARK_EQ and ARK_EQ.Values then
        local outlineKey = jutsuId .. "_outline_radius_lv" .. level
        local outlineOv = ARK_EQ.Values[outlineKey]
        if outlineOv ~= nil then
            local v = tonumber(outlineOv)
            if v and v > 0 then return v end
        end

        local eqKey = jutsuId .. "_vision_range_lv" .. level
        local override = ARK_EQ.Values[eqKey]
        if override ~= nil then
            local v = tonumber(override)
            if v and v > 0 then return v end
        end
    end

    return t[base] * 2
end

-- Helper GLOBAL : resout ET applique la portee de vision d'une pupille en un seul appel.
-- Evite de repeter, dans chaque fichier de pupille, le trio
--   local r = ARK_GetDojutsuVisionRange and ARK_GetDojutsuVisionRange(id, lvl) or fallback
--   ply:SetNWFloat("<X>_VisionRange", r)
-- Chaque pupille GARDE son propre NWFloat (le rendu client reste inchange) ; seule la
-- resolution serveur est centralisee. Retourne la portee (le caller construit son rangeSqr).
function ARK_ApplyDojutsuVision(ply, jutsuId, nwName, level, fallback)
    local r = (ARK_GetDojutsuVisionRange and ARK_GetDojutsuVisionRange(jutsuId, level)) or fallback
    if IsValid(ply) and nwName then ply:SetNWFloat(nwName, r) end
    return r
end

SUB_JUTSU_TREE["sub_vignes"] = {
    name = "Vignes",
    rank = "B",
    max_level = 3,
    skill_point_cost = 1,
    category = "Genjutsu",
    icon = "ark_sub_hd/sub_vignes",

    levels = {
        [1] = {
            description = "Fait jaillir des ronces du sol sous la cible, l'immobilisant et l'empoisonnant.",
            chakra_cost    = 50,
            cooldown       = 30,
            range          = 3000,
            damage         = 150,
            poison_per_tick = 10,
            lock_duration  = 2,
        },
        [2] = {
            description = "Ronces plus denses, immobilisation plus longue.",
            chakra_cost    = 60,
            cooldown       = 30,
            range          = 3000,
            damage         = 200,
            poison_per_tick = 10,
            lock_duration  = 3,
        },
        [3] = {
            description = "Maitrise complete : immobilisation severe et venin concentre.",
            chakra_cost    = 70,
            cooldown       = 30,
            range          = 3000,
            damage         = 250,
            poison_per_tick = 10,
            lock_duration  = 4,
        },
    }
}

SUB_JUTSU_TREE["sub_parade_mugen"] = {
    name           = "Parade Mugen",
    rank           = "S",
    max_level      = 1,
    skill_point_cost = 2,
    category = "Taijutsu",
    icon           = "ark_sub_hd/sub_parade_mugen",

    levels = {
        [1] = {
            description      = "Absorbe 80% des dégâts reçus et les restitue sous forme d'une onde répulsive dévastatrice.",
            chakra_cost      = 40,
            cooldown         = 90,
            duration         = 20,
            absorption_ratio    = 0.8,
            release_radius      = 600,
            max_stored          = 4000,
            release_dmg_mult    = 1.5,
        },
    }
}

SUB_JUTSU_TREE["sub_transfert_cellules_regen"] = {
    name             = "Transfert de Cellules de Régénération",
    rank             = "A",
    max_level        = 3,
    skill_point_cost = 2,
    category = "Soin / Support",
    icon             = "ark_sub_hd/sub_transfert_cellules_regen",
    levels = {
        [1] = {
            description  = "Transfère des cellules de régénération dans son propre corps ou vers un allié visé. Régénère 25% des PV max sur 5 secondes.",
            chakra_cost  = 60,
            cooldown     = 90,
            heal_percent = 25,
            cast_range   = 350,
        },
        [2] = {
            description  = "La maîtrise du transfert cellulaire s'affine. La régénération est plus puissante et la portée augmente.",
            chakra_cost  = 55,
            cooldown     = 75,
            heal_percent = 35,
            cast_range   = 400,
        },
        [3] = {
            description  = "Maîtrise complète du transfert de cellules. Les cellules de régénération circulent librement sur une grande portée et régénèrent massivement les tissus sur 5 secondes.",
            chakra_cost  = 50,
            cooldown     = 60,
            heal_percent = 45,
            cast_range   = 450,
        },
    },
}

-- RETIREE DU JEU (28 septembre 2026). Le Kenjutsu Expert a sa propre Voie du
-- Fer (`ken_expert_voie_fer`) : deux techniques du meme nom dans deux arbres
-- differents, c'etait une de trop. Celle-ci ne se montre plus, ne s'apprend
-- plus et ne se lance plus.
--
-- L'ENTREE RESTE. La supprimer effacerait la progression de ceux qui l'ont
-- payee, et laisserait leur barre de combat pointer dans le vide.
--
-- `retiree` LA SORT DU SITE D'EQUILIBRAGE (16 octobre 2026). Elle y restait
-- avec ses 3 niveaux, sous le meme nom que la vraie Voie du Fer (1 niveau) :
-- « sur le panel il y a 3 lvl alors que ig il y en a 1 » (Matheoz).
SUB_JUTSU_TREE["sub_voie_du_fer"] = {
    name             = "Voie du Fer",
    rank             = "D",
    max_level        = 3,
    skill_point_cost = 1,
    category = "Kenjutsu",
    icon             = "ark_sub_hd/sub_voie_du_fer",
    hide_from_inventory = true,
    retiree          = true,
    levels = {
        [1] = {
            description       = "Canalise le chakra dans la lame, augmentant légèrement les dégâts, la portée et la vitesse. Consomme 5 chakra/s.",
            chakra_cost       = 30,
            cooldown          = 0,
            chakra_per_second = 5,
            damage_bonus      = 0.15,
            speed_bonus       = 40,
            range_bonus       = 20,
            hull_bonus        = 6,
        },
        [2] = {
            description       = "Maîtrise intermédiaire : le chakra imprègne plus profondément l'acier. Dégâts, portée et vitesse améliorés. Consomme 4 chakra/s.",
            chakra_cost       = 35,
            cooldown          = 0,
            chakra_per_second = 4,
            damage_bonus      = 0.22,
            speed_bonus       = 65,
            range_bonus       = 30,
            hull_bonus        = 9,
        },
        [3] = {
            description       = "Maîtrise complète : l'épée devient une extension du chakra du porteur. Dégâts, portée et mobilité au maximum. Consomme 3 chakra/s.",
            chakra_cost       = 40,
            cooldown          = 0,
            chakra_per_second = 3,
            damage_bonus      = 0.30,
            speed_bonus       = 90,
            range_bonus       = 40,
            hull_bonus        = 12,
        },
    },
}

SUB_JUTSU_TREE["sub_prison_fuinjutsu"] = {
    name             = "Prison de Fuinjutsu",
    rank             = "S",
    max_level        = 5,
    skill_point_cost = 3,
    category = "Fuinjutsu",
    icon             = "ark_sub_hd/sub_prison_fuinjutsu",
    levels = {
        [1] = {
            description      = "Emprisonne une cible dans un cube de fuinjutsu. Un type d'aura aléatoire (Force / Soin / Résistance) améliore les alliés présents à l'intérieur. Durée : 15s.",
            chakra_cost      = 80,
            cooldown         = 60,
            range            = 600,
            duration         = 15,
            damage_bonus     = 0.20,
            heal_percent     = 5,
            damage_reduction = 0.20,
        },
        [2] = {
            description      = "Durée augmentée à 18s. Effets d'aura légèrement renforcés.",
            chakra_cost      = 80,
            cooldown         = 55,
            range            = 650,
            duration         = 18,
            damage_bonus     = 0.22,
            heal_percent     = 6,
            damage_reduction = 0.22,
        },
        [3] = {
            description      = "Durée de 22s. Maîtrise intermédiaire du sceau de confinement.",
            chakra_cost      = 75,
            cooldown         = 50,
            range            = 700,
            duration         = 22,
            damage_bonus     = 0.25,
            heal_percent     = 7,
            damage_reduction = 0.25,
        },
        [4] = {
            description      = "Durée de 26s. Le sceau s'étend, les auras deviennent plus puissantes.",
            chakra_cost      = 75,
            cooldown         = 45,
            range            = 750,
            duration         = 26,
            damage_bonus     = 0.27,
            heal_percent     = 8,
            damage_reduction = 0.27,
        },
        [5] = {
            description      = "Durée de 30s. Maîtrise complète du sceau de prison. Auras maximisées.",
            chakra_cost      = 70,
            cooldown         = 40,
            range            = 800,
            duration         = 30,
            damage_bonus     = 0.30,
            heal_percent     = 10,
            damage_reduction = 0.30,
        },
    },
}

SUB_JUTSU_TREE["sub_lance_raiton"] = {
    name             = "Lance de Raiton",
    rank             = "A",
    max_level        = 1,
    skill_point_cost = 2,
    category = "Ninjutsu",
    icon             = "ark_sub_hd/sub_lance_raiton",

    levels = {
        [1] = {
            description      = "Invoque une lance de foudre projetée vers l'avant. À l'impact sur un ennemi, le lanceur se téléporte sur lui, l'étourdit et déclenche une hémorragie.",
            chakra_cost      = 60,
            cooldown         = 25,
            damage           = 70,
            ProjectileSpeed  = 2200,
            HitboxScale      = 28,
            MaxDistance      = 2500,
            projectile_delay = 0.35,
            stun_duration    = 1.8,
            bleed_damage     = 10,
            bleed_tick_rate  = 1.0,
            bleed_duration   = 5,
        }
    }
}

-- Miriade des Paumes Authentiques (ex-KG Mokuton rang S) deplacee en sub-jutsu.
-- Handler dans ark_kekkei_genkai/lua/autorun/mokuton_miriade.lua (lit cette
-- config via ARK_SUBJUTSU_SV.GetJutsuConfig + ARK_GetSubJutsuLevel).
SUB_JUTSU_TREE["mokuton_miriade"] = {
    name = "Mokuton : Miriade des Paumes Authentiques",
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Ninjutsu",
    icon = "ark_sub_hd/mokuton_miriade",

    levels = {
        [1] = { description = "La technique ultime : Une statue aux mille mains.\n[PvP] Frappes dévastatrices et résistance extrême (75%).", chakra_cost = 300, hand_damage = 150, duration = 60, resistance = 0.75, cooldown = 180 },
        [2] = { description = "Les mains frappent avec la colère divine.\n[PvP] Dégâts par coup augmentés.", chakra_cost = 350, hand_damage = 190, duration = 75, resistance = 0.82, cooldown = 170 },
        [3] = { description = "Rien ne résiste au Bouddha de bois.\n[PvP] Résistance 88% et domination du champ de bataille.", chakra_cost = 400, hand_damage = 240, duration = 90, resistance = 0.88, cooldown = 160 },
        [4] = { description = "Une puissance capable de remodeler les cartes.\n[PvP] Durée et dégâts colossaux.", chakra_cost = 450, hand_damage = 320, duration = 110, resistance = 0.92, cooldown = 150 },
        [5] = { description = "L'illumination destructrice du Mokuton.\n[PvP] L'arme ultime : 95% Résistance, dégâts max.", chakra_cost = 500, hand_damage = 450, duration = 150, resistance = 0.95, cooldown = 120 },
    }
}

-- Bogoss Impact : saut vertical enorme, pause en l'air (visee libre a la souris),
-- puis plongeon au sol = explosion de zone. Technique de taijutsu pur (0 chakra).
-- Le timing est cale sur les deux sons : ark_jawa1 a l'apex (pause de hover_duration),
-- puis ark_jawa2 pendant la descente avec l'impact pile a fall_lead_duration secondes.
-- Le grade requis monte avec le niveau (required_grade_index) : un joueur qui n'a pas
-- encore le grade utilise la technique bridee au meilleur palier auquel il a droit.
-- L'index pointe dans ARK_GRADES_ORDERED, et reste un NOMBRE pour rester reglable
-- depuis le panel d'equilibrage (le panel n'expose que les valeurs numeriques) :
--   1 genin  2 genin_confirme  3 chunin  4 kakunin  5 tokubetsu_jonin
--   6 jonin  7 commandant_jonin  8 kage  9 sannin
SUB_JUTSU_TREE["sub_bogoss_impact"] = {
    name = "Bogoss Impact",
    rank = "A",
    max_level = 3,
    skill_point_cost = 2,
    category = "Taijutsu",
    icon = "ark_sub_hd/sub_bogoss_impact",
    prereq_grade = "kakunin",

    levels = {
        [1] = {
            description = "Détente monstrueuse : tu t'arraches du sol, marques un temps d'arrêt en l'air, puis tu t'écrases là où tu vises. L'onde de choc balaie tout autour du point d'impact.\n[Requis] Kakunin.",
            required_grade_index = 4,
            chakra_cost         = 0,
            cooldown            = 100,
            damage              = 120,
            radius              = 700,
            range               = 4000,
            edge_damage_percent = 0.35,
            degats_degressifs   = 0,    -- 0 = degats fixes partout dans la zone ; 1 = baisse vers le bord
            -- gravite reduite = montee plus haute et plus longue.
            -- hauteur ~= v^2 / (2 * 600 * gravite), duree montee ~= v / (600 * gravite).
            -- Ici : ~1220 unites atteintes en ~2.1s. rise_max_duration n'est qu'un
            -- garde-fou : l'apex est detecte des que la vitesse verticale passe a 0
            -- (utile si le joueur tape le plafond de la map).
            star_height         = 600,
            jump_velocity       = 1150,
            jump_gravity        = 0.90,
            rise_max_duration   = 2.5,
            hover_duration      = 1,
            fall_lead_duration  = 7,
            dive_duration       = 1,
            descent_gravity     = 0.06,
            dive_speed_min      = 1600,
            stun_duration       = 1.5,
            knockback_power     = 700,
            knockback_up        = 350,
            shake_amplitude     = 22,
            shake_radius        = 2200,
        },

        [2] = {
            description = "Le saut monte plus haut et la chute frappe plus large : la zone d'impact et les dégâts augmentent nettement.\n[Requis] Tokubetsu Jônin.",
            required_grade_index = 5,
            chakra_cost         = 0,
            cooldown            = 80,
            damage              = 180,
            radius              = 850,
            range               = 5000,
            edge_damage_percent = 0.40,
            degats_degressifs   = 0,    -- 0 = degats fixes partout dans la zone ; 1 = baisse vers le bord
            star_height         = 600,
            jump_velocity       = 1250,
            jump_gravity        = 0.85,
            rise_max_duration   = 3,
            hover_duration      = 1,
            fall_lead_duration  = 7,
            dive_duration       = 1,
            descent_gravity     = 0.06,
            dive_speed_min      = 1900,
            stun_duration       = 2,
            knockback_power     = 850,
            knockback_up        = 400,
            shake_amplitude     = 26,
            shake_radius        = 2600,
        },

        [3] = {
            description = "Maîtrise totale : le cratère est colossal, personne ne reste debout dans le rayon.\n[Requis] Jônin.",
            required_grade_index = 6,
            chakra_cost         = 0,
            cooldown            = 60,
            damage              = 240,
            radius              = 1000,
            range               = 6000,
            edge_damage_percent = 0.45,
            degats_degressifs   = 0,    -- 0 = degats fixes partout dans la zone ; 1 = baisse vers le bord
            star_height         = 600,
            jump_velocity       = 1350,
            jump_gravity        = 0.80,
            rise_max_duration   = 3.5,
            hover_duration      = 1,
            fall_lead_duration  = 7,
            dive_duration       = 1,
            descent_gravity     = 0.06,
            dive_speed_min      = 2200,
            stun_duration       = 2.5,
            knockback_power     = 1000,
            knockback_up        = 450,
            shake_amplitude     = 30,
            shake_radius        = 3000,
        },
    }
}

SUB_JUTSU_TREE["sub_sceau_barriere"] = {
    name             = "Sceau de Barrière",
    rank             = "B",
    max_level        = 1,
    skill_point_cost = 2,
    category         = "Fuinjutsu",
    icon             = "ark_sub_hd/sub_sceau_barriere",

    levels = {
        [1] = {
            description = "Rituel de pose de barrière. Le lanceur trace un sceau de fuinjutsu au sol, puis déploie au-dessus de lui un dôme de chakra qui s'étend progressivement. Technique de soutien purement rituelle : aucun dégât, aucune entrave, aucune collision.",

            chakra_cost = 60,
            cooldown    = 120,

            -- Phase 1 : anim de lancement, son, et sceau pose au sol
            cast_duration            = 2.0,
            cast_anim_playback_mult  = 1.0,
            seal_duration            = 38.0,
            seal_model_scale         = 3.0,
            seal_model_z_offset      = 4,

            -- Phase 2 : anim enchainee et dome qui grossit
            dome_anim_playback_mult  = 1.0,
            -- Temps pendant lequel le LANCEUR reste tenu par l'animation. Le dome,
            -- lui, vit grow + hold + fade : passe ce delai il n'est plus que du decor
            -- et le joueur a repris la main.
            caster_lock_duration     = 5.0,
            grow_duration            = 5.0,
            grow_speed_mult          = 1.0,
            grow_ease_mult           = 1.0,
            grow_tick_rate           = 0.05,
            sphere_start_model_scale = 0.10,
            -- 26, PAS 260. L'ancien 260 datait du bug de double echelle : le
            -- serveur (0.1) et le client (260) se multipliaient, le rendu reel
            -- valait 26 — c'est CETTE taille qui a ete validee en jeu. Le bug
            -- corrige, 260 s'appliquait plein pot et le dome depassait la map.
            sphere_model_scale       = 26.0,
            sphere_model_z_offset    = 40,
            -- Duree de maintien du dome une fois monte. Peut se compter en HEURES
            -- (le panel monte a 12 h) : une fois la barriere posee, le dome est
            -- DETACHE du lanceur et vit seul — le rituel, lui, se termine des que
            -- le lanceur est libere. Mort, deconnexion ou changement de perso du
            -- lanceur ne font plus tomber une barriere etablie.
            dome_hold_duration       = 3600.0,

            -- Disparition progressive du sceau et du dome
            fade_duration            = 2.5,

            -- Volume des deux sons, diffuses a toute la map
            cast_sound_volume_mult   = 1.0,
            grow_sound_volume_mult   = 1.0,

            -- Plan d'ecran joue au LANCEMENT, en meme temps que le son de cast.
            -- Portee volontairement limitee : seuls ceux qui sont a distance de
            -- voir le sceau le recoivent (le lanceur toujours). Mettre la duree
            -- a 0 desactive le plan.
            screen_plate_radius            = 2500,
            screen_plate_duration          = 2.6,
            screen_plate_fade_in_duration  = 0.6,
            screen_plate_fade_out_duration = 1.0,
        }
    }
}


-- ─────────────────────────────────────────────────────────────────────
-- Susanoo Parfait — l'aboutissement du Susano Complet.
-- Modele propre, 14 sequences, et le seul Susano qui vole.
-- ─────────────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_susano_parfait"] = {
    name             = "Susanoo Parfait",
    rank             = "S",
    max_level        = 3,
    skill_point_cost = 3,
    category         = "Invocations",
    icon             = "ark_sub_hd/sub_susano_parfait",
    prereq_grade     = "jonin",

    levels = {
        [1] = {
            description = "Le Susano acheve. Il tient debout, il vole, et il frappe. Clic gauche pour l'enchainement, E pour les techniques.",
            chakra_cost         = 200,
            chakra_per_second   = 9,
            duration            = 30,
            cooldown            = 90,
            susano_hp           = 4000, -- PV de l'armure elle-meme
            resistance          = 45,   -- %
            dmg_physical        = 35,   -- %
            dmg_jutsu           = 20,   -- %

            -- Vol : multiplicateur sur la vitesse de course du grade.
            fly_speed_mult      = 2.9,
            fly_accel           = 14,
            fly_drag            = 7,
            fly_rise            = 1.25,

            -- Enchainement au clic gauche (4 coups).
            m1_damage           = 260,
            m1_radius           = 340,
            m1_finisher_mult    = 1.7,
            m1_cooldown         = 0.25,
            combo_reset         = 2.5,

            -- Techniques a la touche E (3 en rotation).
            skill_damage        = 700,
            skill_radius        = 520,
            skill_cooldown      = 9,
            skill_knockback     = 620,

            -- Orbe du clic droit : projectile a grosse zone.
            orb_damage          = 1100,
            orb_radius          = 430,
            orb_speed           = 1700,
            orb_cooldown        = 4,
            orb_life            = 5,
            -- Brasier laisse au sol par l'orbe. Il s'eteint, il n'est pas eternel.
            orb_burn_duration   = 6,
            orb_burn_tick       = 0.5,
            orb_burn_damage     = 55,
            orb_burn_radius     = 430,
        },
        [2] = {
            description = "Le Susano acheve, plus dense.",
            chakra_cost = 230, chakra_per_second = 10, duration = 38, cooldown = 85,
            susano_hp = 5500, resistance = 52, dmg_physical = 42, dmg_jutsu = 26,
            fly_speed_mult = 3.1, fly_accel = 14, fly_drag = 7, fly_rise = 1.3,
            m1_damage = 320, m1_radius = 360, m1_finisher_mult = 1.75, m1_cooldown = 0.25, combo_reset = 2.5,
            skill_damage = 850, skill_radius = 560, skill_cooldown = 8, skill_knockback = 700,
            orb_damage = 1350, orb_radius = 460, orb_speed = 1800, orb_cooldown = 3.5, orb_life = 5,
            orb_burn_duration = 7, orb_burn_tick = 0.5, orb_burn_damage = 70, orb_burn_radius = 460,
        },
        [3] = {
            description = "Le Susano acheve, a son sommet.",
            chakra_cost = 260, chakra_per_second = 11, duration = 45, cooldown = 80,
            susano_hp = 7000, resistance = 58, dmg_physical = 50, dmg_jutsu = 32,
            fly_speed_mult = 3.3, fly_accel = 15, fly_drag = 7, fly_rise = 1.35,
            m1_damage = 380, m1_radius = 380, m1_finisher_mult = 1.8, m1_cooldown = 0.25, combo_reset = 2.5,
            skill_damage = 1000, skill_radius = 600, skill_cooldown = 7, skill_knockback = 780,
            orb_damage = 1600, orb_radius = 500, orb_speed = 1900, orb_cooldown = 3, orb_life = 5,
            orb_burn_duration = 8, orb_burn_tick = 0.5, orb_burn_damage = 85, orb_burn_radius = 500,
        },
    }
}

-- Bonten Switch : activation et relance par les slots habituels.
-- Megalodon : technique de clan devenue accessible a tous par parchemin
-- (`ark_scroll_hoshigaki_megalodon`, genere automatiquement). La cle garde son
-- nom d'origine pour que les cooldowns, les icones et les rouleaux deja poses
-- continuent de correspondre.
SUB_JUTSU_TREE["hoshigaki_megalodon"] = {
    name = "Megalodon",
    rank = "C",
    max_level = 3,
    skill_point_cost = 1,
    category = "Invocations",
    icon = "ark_clans_hd/hoshigaki_megalodon",
    prereq_grade = "chunin",

    levels = {
        [1] = { description = "Invoque un megalodon de suiton controlable.",
                chakra_cost = 40, damage = 150, speed = 50, chakra_steal = 50,
                bleed_duration = 3, bleed_damage = 5, duration = 5, cooldown = 20 },
        [2] = { description = "Megalodon plus rapide et puissant.",
                chakra_cost = 55, damage = 200, speed = 60, chakra_steal = 75,
                bleed_duration = 4, bleed_damage = 8, duration = 5, cooldown = 22 },
        [3] = { description = "Megalodon parfait : devastateur.",
                chakra_cost = 70, damage = 250, speed = 70, chakra_steal = 100,
                bleed_duration = 5, bleed_damage = 10, duration = 5, cooldown = 25 },
    },
}

-- METAMORPHOSE REQUIN : technique de l'arbre du clan Hoshigaki jusqu'au 13/11/2026,
-- devenue sub-jutsu. La cle garde son nom (`hoshigaki_metamorphose`) pour que les
-- cooldowns, les icones, les raccourcis et les reglages du panel
-- (`hoshigaki_metamorphose_<stat>_lvN`) restent valides. TOUJOURS RESERVEE AUX
-- HOSHIGAKI : `clan` est lu par le parchemin, le catalogue du hub et le lanceur, qui
-- refuse aussi sous le grade requis (le grade d'un sub-jutsu n'est verifie nulle
-- part a l'apprentissage). Aucune condition d'arme : Samehada n'est pas requise.
SUB_JUTSU_TREE["hoshigaki_metamorphose"] = {
    name = "Métamorphose Requin",
    rank = "A",
    max_level = 3,
    skill_point_cost = 2,
    category = "Transformations",
    icon = "ark_clans_hd/hoshigaki_metamorphose",
    prereq_grade = "tokubetsu_jonin",
    clan = "Hoshigaki",

    levels = {
        [1] = {
            description = "Fusion avec Samehada : forme de requin. Gros bonus dégâts/résistance, légère vitesse, vision du prédateur et vol de chakra.",
            chakra_cost = 100,
            cooldown = 120,
            duration = 60,  -- 15/12/2026 : forme bornee (secondes, panel ; 0 = sans limite)
            chakra_steal_pct = 0.20,
            model_scale = 1.3,
            transform_sound = "ark_sound/hoshigaki/hoshigakitransform.wav",
            transform_sound_level = 96,
            devour_trace_range = 100,
            damage_bonus_pct = 0.45,
            buffs = {
                speed_bonus = 30,
                resistance_pct = 0.35,
                predator_distance = 2200,
                predator_health_percent = 1.0
            }
        },
        [2] = {
            description = "Forme améliorée : pression offensive accrue et meilleure vision de chasse.",
            chakra_cost = 120,
            cooldown = 100,
            duration = 80,  -- 15/12/2026 : forme bornee (secondes, panel ; 0 = sans limite)
            chakra_steal_pct = 0.20,
            model_scale = 1.3,
            transform_sound = "ark_sound/hoshigaki/hoshigakitransform.wav",
            transform_sound_level = 96,
            devour_trace_range = 100,
            damage_bonus_pct = 0.50,
            buffs = {
                speed_bonus = 36,
                resistance_pct = 0.38,
                predator_distance = 2400,
                predator_health_percent = 1.0
            }
        },
        [3] = {
            description = "Forme parfaite : prédateur absolu sous-marin.",
            chakra_cost = 150,
            cooldown = 80,
            duration = 100,  -- 15/12/2026 : forme bornee (secondes, panel ; 0 = sans limite)
            chakra_steal_pct = 0.20,
            model_scale = 1.3,
            transform_sound = "ark_sound/hoshigaki/hoshigakitransform.wav",
            transform_sound_level = 96,
            devour_trace_range = 100,
            damage_bonus_pct = 0.55,
            buffs = {
                speed_bonus = 44,
                resistance_pct = 0.40,
                predator_distance = 2600,
                predator_health_percent = 1.0
            }
        }
    }
}

SUB_JUTSU_TREE["sub_marque_transposition"] = {
    name = "Bonten Switch",
    rank = "B",
    max_level = 1,
    skill_point_cost = 1,
    category = "Fuinjutsu",
    icon = "ark_sub_hd/sub_marque_transposition",
    levels = {
        [1] = {
            description = "Marque un adversaire visible a 15 m. Relancer sous 30 secondes pour echanger les positions. Cooldown apres echange, expiration ou annulation.",
            chakra_cost = 200,
            cooldown = 30,
            mark_duration = 30,
            mark_range = 590.55, -- 15 metres, convention 39,37 unites/metre
            mark_hitbox = 24,    -- demi-largeur du rayon de visee (0 = rayon fin)
        },
    },

    -- Rendu et reglages moteur : hors de `levels`, donc hors du panel.
    -- Les equilibreurs n'ont rien a regler sur la taille d'un anneau.
    interne = {
        mark_anim = "ark_bonten_mark",
        swap_anim = "ark_bonten_swap",
        anim_rate = 1,
        dash_particle = "arkaia_bonten_dash_up",
        swap_particle = "arkaia_bonten_dash_burst",
        swap_sound = "slayn/arkaia/arkaia_sfx/hiraishin.wav",
        sound_level = 80,
        sound_pitch = 100,
        sound_volume = 1,
        halo_segments = 48,
        halo_radius = 11,
        halo_height = 15,
        halo_bob_speed = 2.5,
        halo_bob_height = 1.2,
        halo_width = 3.5,
        halo_core_width = 1.1,
        halo_color = Color(255,185,30,220),
        halo_core_color = Color(255,235,135,255),
        halo_cull_distance = 2000,
        world_limit = 16384,
    },
}

-- Kurotsuki : meme chronologie que l'apercu valide, deux impacts distincts.
SUB_JUTSU_TREE["sub_kurotsuki"] = {
    name = "Kurotsuki", rank = "S", max_level = 1, skill_point_cost = 1,
    category = "Ninjutsu", icon = "ark_sub_hd/sub_kurotsuki",
    levels = {
        [1] = {
            description = "Bond en hauteur, charge d'une sphere geante, jetee a la visee. 350 degats au contact, puis 350 deux secondes apres, dans un rayon de 500 unites. Disparait si le lanceur disparait.",
            chakra_cost = 300,
            cooldown = 120,
            damage = 350,
            explosion_damage = 350,
            radius = 500,
            jump_duration = 0.55,
            charge_duration = 4.15,
            rise_height = 1000, -- 0 = charge au sol ; un plafond rabote la montee
            flight_max = 4,
            ground_duration = 2,
            burst_duration = 2.2,
            throw_range = 6000,
            throw_speed = 2200,
        },
    },

    -- Rendu et reglages moteur : hors de `levels`, donc hors du panel.
    -- Quatre-vingts curseurs de decor noyaient les cinq valeurs qui comptent.
    interne = {
        rise_duration = 2.4,
        dissipate_duration = 1.3,
        world_limit = 16384,
        sphere_radius = 228,
        initial_radius = 9,
        sphere_offset = 85,
        growth_lift = 45,
        ground_inset = 2,
        collision_radius = 2,
        think_interval = 0.05,
        -- Au-dela, la sphere n'est plus dessinee : doit couvrir un jet complet
        -- (portee + montee), sinon elle s'efface en l'air aux yeux du lanceur.
        visual_distance = 8000,
        jump_anim = "ark_kurotsuki_jump",
        charge_anim = "ark_kurotsuki_charge",
        throw_anim = "ark_kurotsuki_throw",
        anim_rate = 1,
        charge_anim_rate = 0.81,
        sound_charge = "slayn/arkaia/kurotsuki/charge.wav",
        sound_throw = "slayn/arkaia/kurotsuki/lancement.wav",
        sound_contact = "slayn/arkaia/kurotsuki/impact.wav",
        sound_explosion = "slayn/arkaia/kurotsuki/explosion.wav",
        sound_level = 90,
        impact_sound_level = 100,
        sound_pitch = 100,
        sound_volume = 1,
        sound_catchup_window = 0.2,
        fx_small = "arkaia_rasengan_v2_giant_electric_small",
        fx_medium = "arkaia_rasengan_v2_giant_electric_medium",
        fx_large = "arkaia_rasengan_v2_giant_electric_large",
        fx_burst = "arkaia_rasengan_v2_giant_burst",
        electric_count = 18,
        electric_small_radius = 40,
        electric_medium_radius = 100,
        electric_offset = 1.12,
        electric_speed = 0.45,
        ground_spin_multiplier = 4,
        shrink_power = 1.3,
        outline_scale = 1.1,
        halo_scale = 4,
        core_pitch = 15,
        core_roll = 12,
        core_spin = 58,
        ribbon_pitch = 35,
        ribbon_spin = 240,
        ribbon_roll = 31,
        ribbon2_pitch = -48,
        ribbon2_spin = -190,
        ribbon2_roll = 65,
        pulse_amplitude = 0.018,
        pulse_speed = 19,
        flash_radius = 1100,
        flash_duration = 0.28,
        wave_radius = 800,
        wave_start = 25,
        wave_width = 28,
        wave_power = 0.65,
        burst_scale = 5,
        streak_length = 220,
        streak_start = 12,
        streak_width = 7,
        streak_inner = 0.48,
        halo_color = Color(255,180,255,65),
        impact_color = Color(245,125,255),
        shake_contact = 3,
        shake_explosion = 10,
        shake_frequency = 35,
        shake_duration = 1.1,
        screen_radius = 2200,
        screen_contact_duration = 2,
        screen_explosion_duration = 0.9,
        screen_rise = 0.18,
        screen_contact_strength = 0.8,
        screen_red = 0.10,
        screen_blue = 0.22,
        screen_contact_brightness = 0.025,
        screen_burst_brightness = 0.22,
        screen_contrast = 0.45,
        screen_colour = 1.8,
        screen_mul_red = 0.08,
        screen_mul_blue = 0.12,
    },
}

-- Petites limaces de soin collees sur l'epaule (sub_katsuyu_symbiose.lua).
-- Le lanceur en colle une sur un joueur vise, allie ou ennemi : elle soigne son
-- porteur et lui seul, et pompe le chakra du lanceur. A la premiere pose, une
-- limace se colle aussi sur le lanceur. Un joueur ne porte qu'une limace.
SUB_JUTSU_TREE["sub_katsuyu_symbiose"] = {
    name = "Katsuyu — Symbiose Régénératrice",
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Katsuyu",   -- categorie Katsuyu (25/10/2026), avant : Soin / Support
    icon = "ark_sub_hd/sub_katsuyu_symbiose",
    levels = {
        -- Une limace de plus par niveau (1 a 5 sur d'autres joueurs, celle du
        -- lanceur en plus) ; chacune vit `duree_limace` secondes depuis sa pose.
        [1] = {
            description = "Colle une petite limace sur l'épaule du joueur visé, allié ou ennemi : elle le soigne pendant 10 minutes et puise dans ton chakra. Une limace se pose aussi sur toi. Une seule limace posée à la fois : la suivante remplace l'ancienne. Vise un de tes porteurs pour reprendre sa limace.",
            chakra_cost = 80,
            cooldown = 3,
            max_limaces = 1,        -- limaces sur d'AUTRES joueurs (celle du lanceur en plus) ; la suivante fait tomber la plus ancienne
            portee = 600,
            hitbox = 24,            -- demi-largeur du rayon de visee
            intervalle = 1,         -- secondes entre deux soins / prelevements
            chakra_par_limace = 3,  -- par limace posee (celle du lanceur comprise), par intervalle
            soin_porteur = 3,       -- PV rendus a chaque porteur, par intervalle
            duree_limace = 600,     -- secondes de vie d'une limace depuis sa pose (0 = illimitee)
        },
        [2] = {
            description = "Colle une petite limace sur l'épaule du joueur visé, allié ou ennemi : elle le soigne pendant 10 minutes et puise dans ton chakra. Une limace se pose aussi sur toi. Jusqu'à 2 limaces posées à la fois : au-delà, la plus ancienne se détache. Vise un de tes porteurs pour reprendre sa limace.",
            chakra_cost = 80,
            cooldown = 3,
            max_limaces = 2,
            portee = 600,
            hitbox = 24,
            intervalle = 1,
            chakra_par_limace = 3,
            soin_porteur = 3,
            duree_limace = 600,
        },
        [3] = {
            description = "Colle une petite limace sur l'épaule du joueur visé, allié ou ennemi : elle le soigne pendant 10 minutes et puise dans ton chakra. Une limace se pose aussi sur toi. Jusqu'à 3 limaces posées à la fois : au-delà, la plus ancienne se détache. Vise un de tes porteurs pour reprendre sa limace.",
            chakra_cost = 80,
            cooldown = 3,
            max_limaces = 3,
            portee = 600,
            hitbox = 24,
            intervalle = 1,
            chakra_par_limace = 3,
            soin_porteur = 3,
            duree_limace = 600,
        },
        [4] = {
            description = "Colle une petite limace sur l'épaule du joueur visé, allié ou ennemi : elle le soigne pendant 10 minutes et puise dans ton chakra. Une limace se pose aussi sur toi. Jusqu'à 4 limaces posées à la fois : au-delà, la plus ancienne se détache. Vise un de tes porteurs pour reprendre sa limace.",
            chakra_cost = 80,
            cooldown = 3,
            max_limaces = 4,
            portee = 600,
            hitbox = 24,
            intervalle = 1,
            chakra_par_limace = 3,
            soin_porteur = 3,
            duree_limace = 600,
        },
        [5] = {
            description = "Colle une petite limace sur l'épaule du joueur visé, allié ou ennemi : elle le soigne pendant 10 minutes et puise dans ton chakra. Une limace se pose aussi sur toi. Jusqu'à 5 limaces posées à la fois : au-delà, la plus ancienne se détache. Vise un de tes porteurs pour reprendre sa limace.",
            chakra_cost = 80,
            cooldown = 3,
            max_limaces = 5,
            portee = 600,
            hitbox = 24,
            intervalle = 1,
            chakra_par_limace = 3,
            soin_porteur = 3,
            duree_limace = 600,
        },
    },
    -- Rendu et reglages moteur : hors de `levels`, donc hors du panel.
    interne = {
        modele = "models/slayn/arkaia/arkaia_katsuyu/arkaia_katsuyu.mdl",
        -- Nom de sequence tel que compile dans le .mdl (avec son .smd), puis
        -- le nom court : le premier qui resout ET se relit a l'identique gagne.
        sequence_idle = { "Katsuyu_Idle_Loop.smd", "Katsuyu_Idle_Loop" },
        vitesse_anim = 1,
        -- A l'echelle 1 le modele mesure ~180 u de haut et ~328 u de long.
        -- `echelle` vaut pour un porteur de taille standard ; la limace et son
        -- decalage suivent ensuite GetModelScale / taille_reference (meme
        -- reference que les accessoires).
        echelle = 0.12,
        taille_reference = 0.85,
        os = "ValveBiped.Bip01_R_Clavicle",
        -- Listes de nombres, pas Vector/Angle : le client les construit une
        -- fois a la creation du modele (et les bancs n'ont pas a les simuler).
        decalage_pos = { 3, 1.8, -1 },
        decalage_ang = { 80, 90, -20 },
        -- Corps compact, semelle a z=0, tete vers +X. Le placement suit le
        -- dessus de l'epaule et l'orientation du torse, meme accroupi.
        miniature = {
            modele = "models/slayn/arkaia/arkaia_katsuyu_symbiose/arkaia_katsuyu_symbiose.mdl",
            sequence_idle = { "repos" },
            echelle = 0.047,
            os = "ValveBiped.Bip01_R_UpperArm",
            decalage_pos = { 0, 0, 0 }, decalage_ang = { 0, 0, 0 },
            anatomique = true,
        },
        distance_cull = 1732,
        -- Ouverte sans le Mode Ermite Limace depuis le 10/10 (demande de Slayn).
        -- `true` la reserve de nouveau au mode : ne se lance que mode actif, et
        -- tout tombe quand le mode s'arrete.
        mode_requis = false,
        -- Particule de soin sur le porteur quand sa limace apparait (cote
        -- client), coupee au bout de `particule_duree` secondes par securite.
        particule_pose = "arkaia_heal_v2_2",
        particule_duree = 2,
        anim_pose = "ark_senju",
        son_pose = "slayn/arkaia/arkaia_ermites_limace/limace_split.wav",
        son_niveau = 70,
        son_hauteur = 115,
        couleur_hud = Color(200, 160, 200),
    },
}

-- Genjutsu d'Izuna (sub_entrave_izuna.lua) : la victime visee voit son ecran
-- se troubler, des mots qui la provoquent, et reste sous silence. Elle bouge,
-- court et frappe normalement : ce n'est pas un etourdissement.
SUB_JUTSU_TREE["sub_entrave_izuna"] = {
    name = "L'Entrave d'Izuna",
    rank = "B",
    max_level = 1,
    skill_point_cost = 1,
    category = "Genjutsu",
    icon = "ark_sub_hd/sub_entrave_izuna",
    levels = {
        [1] = {
            description = "Genjutsu sur le joueur visé : son écran se trouble et des mots le provoquent, puis il reste sous silence. Il ne peut plus lancer de technique ni se mettre en combat, mais il bouge et frappe normalement.",
            chakra_cost = 60,
            cooldown = 45,
            portee = 800,
            hitbox = 24,         -- demi-largeur du rayon de visee
            duree_flou = 3,      -- les mots qui provoquent (le flou, lui, dure tout le silence)
            duree_silence = 10,  -- silence ARK_CC, ecran trouble et refus du mode combat
        },
    },

    -- Rendu et textes : hors de `levels`, donc hors du panel.
    interne = {
        anim_lanceur = "ark_jutsus_mudras",
        son_victime = "slayn/arkaia/arkaia_genjutsu/genjutsu_cry.wav",
        -- Flou : intensite maximale, montee et retombee (secondes).
        flou_max = 6,
        flou_passes = 3,
        flou_montee = 0.35,
        flou_retombee = 0.6,
        -- Voile sombre par-dessus le flou (alpha max 0-255) : l'ecran s'assombrit
        -- franchement, le monde reste lisible au travers.
        voile_alpha = 160,
        voile_couleur = { 10, 0, 4 },
        -- Les mots s'effacent en fin de `duree_flou` (secondes).
        phrases_retombee = 0.5,
        -- Les phrases : combien a l'ecran, l'entree, le decalage entre deux.
        nb_phrases = 4,
        pop_duree = 0.35,
        decalage_min = 0.05,
        decalage_max = 0.09,
        vibration = 2.5,        -- amplitude en pixels a 1080p
        vibration_vitesse = 38,
        echelle_min = 0.85,
        echelle_max = 1.25,
        texte_couleur = { 230, 30, 40 },
        ombre_couleur = { 0, 0, 0 },
        phrases = {
            "T'es mort.", "Je vais te tuer.", "T'as aucune chance.", "Abandonne.",
            "Tu trembles ?", "Personne viendra t'aider.", "Regarde derrière toi.", "Trop lent.",
        },
        -- Le refus du mode combat, dit a la victime.
        refus_titre = "Entrave d'Izuna",
        refus_texte = "Ton esprit est entravé : impossible de te mettre en combat.",
        refus_duree = 3,
    },
}

-- Spheres gravitationnelles de la pupille (sub_ohirume.lua). Un slot, sept
-- positions (E fait defiler). Quatre spheres dans le dos, munitions qui se
-- rechargent une par une. Valeurs de jeu de DEPART, a regler au panel.
SUB_JUTSU_TREE["sub_ohirume"] = {
    no_scroll = true,
    name = "Ōhirume",
    rank = "S",
    max_level = 1,
    skill_point_cost = 2,
    category = "Dojutsu",
    icon = "ark_sub_hd/sub_ohirume",
    levels = {
        [1] = {
            description = "Ouvrir le Mangekyō fait naître quatre sphères gravitationnelles dans le dos. E change de pouvoir : lancer, attraction, écrasement, répulsion, déviation, vol. Chaque pouvoir (sauf le vol) consomme une sphère, qui revient seule après un temps.",
            spheres_max = 4,
            sphere_recharge = 12,       -- secondes par sphere, une par une
            eveil_chakra = 120,         -- paye quand les spheres naissent, a l'ouverture du Mangekyo
            pouvoir_chakra = 0,         -- 0 : les pouvoirs ne coutent que leur sphere
            vol_chakra_sec = 8,
            portee = 1600,
            lancer_degats = 350,
            lancer_rayon = 340,
            attraction_duree = 1.7,
            ecrasement_degats_pulse = 35,
            ecrasement_degats_final = 180,
            ecrasement_duree = 2.7,
            ecrasement_rayon = 220,
            repulsion_force = 900,
            repulsion_haut = 260,
            repulsion_rayon = 400,
            deviation_fenetre = 2.5,
            deviation_largeur = 260,    -- la boite devant le porteur : tout ce qui y entre est devie
            deviation_profondeur = 240,
            vol_vitesse = 320,
            vol_vitesse_rapide = 650,
            vol_hauteur_max = 600,      -- Espace monte jusqu'ici au-dessus du sol (u)
            vol_vitesse_verticale = 260, -- Espace / Ctrl : vitesse de montee et de descente
        },
    },

    -- Tout le visuel et le temporel du document de l'auteur : hors panel.
    interne = {
        -- Places dans le dos (avant, gauche, hauteur depuis les pieds) : la
        -- sphere 4 est la plus en arriere, c'est elle qui part la premiere.
        places = {
            { -48, -66, 104 }, { -54, 68, 88 }, { -76, -24, 140 }, { -82, 30, 58 },
        },
        places_vol = {
            { -62, -70, 120 }, { -70, 72, 100 }, { -98, -26, 148 }, { -106, 32, 66 },
        },
        -- VUE DU PORTEUR SEUL : dans le dos, a hauteur de tete, les spheres
        -- tombaient pile entre sa camera et son reticule. Chez lui elles
        -- flanquent ses epaules, plus bas et plus petites ; les autres joueurs
        -- les voient toujours aux places ci-dessus. Meme ordre : la 4 derriere.
        places_porteur = {
            { -14, -58, 52 }, { -20, 60, 44 }, { -28, -74, 86 }, { -36, 76, 70 },
        },
        echelle_porteur = 0.6,
        ressort_w = 8, ressort_z = 0.72, ressort_w_vol = 9.5,
        balancement_deg = 6, balancement_u = 5, balancement_vitesse = 1.3,
        -- Eveil (secondes depuis l'appui).
        eveil_effet = 0.22, eveil_flash = 0.35, formation_anim = 0.9,
        naissance_debut = 1.01, naissance_pas = 0.09, naissance_distance = 46,
        naissance_croissance_delai = 0.22, naissance_croissance = 0.30, naissance_depassement = 1.1,
        naissance_son = 0.27, controle_anim = 1.8,
        -- Trajet commun.
        anticipation = 0.07, anticipation_recul = 12, vol_sphere_vitesse = 1300,
        vol_sphere_min = 0.35, vol_sphere_max = 0.95, fleche_haut = 0.10, fleche_cote = 0.07,
        poussee_lancer = 0.32, poussee_attraction = 0.55, poussee_ecrasement = 0.58,
        poussee_deviation = 0.18,
        -- Lancer.
        survol = 0.12, implosion = 0.42, suspension = 0.08,
        detonation_rebond = 0.12, detonation_effondrement = 0.42, dissipation_son = 1.2,
        trace_sol = 420, traces_vie = 9,
        -- Attraction.
        attraction_devant = 95, attraction_hauteur = 50, attraction_arret = 55,
        dissipation_duree = 0.3,
        -- Ecrasement.
        ecrasement_hauteur = 275, ecrasement_charge = 0.28, ecrasement_montee = 22,
        ecrasement_plongee = 0.10, ecrasement_chute_haut = 67, ecrasement_echelle = 1.35,
        ecrasement_pulse = 0.4, ecrasement_chute = 0.14, ecrasement_fin = 0.18,
        -- La victime pendant la pression : "fige" = la fin de sa chute tenue
        -- (plaquee au sol) ; "boucle" = l'animation ecrasee_boucle.
        ecrasee_tenue = "fige", ecrasee_fige_cycle = 0.97,
        -- Repulsion.
        repulsion_devant = 60, repulsion_contraction = 0.12, repulsion_gonfle = 0.10,
        repulsion_disperse = 0.22,
        -- Deviation.
        deviation_hauteur = 110, deviation_avance = 0.15, deviation_encaisse = 0.9,
        deviation_recul = 14, deviation_dissipe = 0.25, deviation_cadence = 0.05,
        deviation_boite_hauteur = 200, deviation_boite_arriere = 20,
        -- Visee assistee : sans cible sous le reticule, la plus proche du
        -- centre dans ce cone (degres), a portee et a vue.
        visee_angle = 12,
        -- Vol du porteur.
        -- Montee et descente calees sur les animations ohirume_vol_decollage
        -- (1 s) et ohirume_vol_atterrissage (1,1 s).
        vol_hauteur = 80, vol_decollage = 1.0, vol_atterrissage = 1.1, vol_osc_amp = 4,
        vol_osc_vitesse = 2.1, vol_rappel = 6, vol_vz_max = 400, vol_sonde = 400,
        -- Decollage franc : sous ~140 u/s de montee, le moteur recolle le joueur
        -- au sol a chaque tick. Impulsion au depart, puis montee minimale.
        vol_impulsion = 260, vol_montee_min = 180,
        vol_decollage_anim_max = 1.2,   -- l'animation de decollage, coupee au plus tard a ceci (s)
        vol_anim_cadence = 0.1,         -- choix de l'animation de vol (direction, sprint, montee)
        vol_cadence = 0.25,
        -- Effets.
        fx = {
            orbe = "arkaia_toshi_ohirume_orbe", eveil = "arkaia_toshi_ohirume_eveil",
            formation = "arkaia_toshi_ohirume_formation", depart = "arkaia_toshi_ohirume_depart",
            implosion = "arkaia_toshi_ohirume_implosion", detonation = "arkaia_toshi_ohirume_detonation",
            attraction = "arkaia_toshi_ohirume_attraction", ecrasement = "arkaia_toshi_ohirume_ecrasement",
            repulsion = "arkaia_toshi_ohirume_repulsion", deviation = "arkaia_toshi_ohirume_deviation",
            dissipation = "arkaia_toshi_ohirume_dissipation", vol = "arkaia_toshi_ohirume_vol",
            emprise = "arkaia_toshi_ohirume_emprise", impact = "arkaia_toshi_ohirume_impact",
        },
        pcf = "particles/arkaia_toshi_ohirume.pcf",
        modeles = { "models/arkaia_toshi_ohirume/noyau.mdl", "models/arkaia_toshi_ohirume/sarada_anims.mdl" },
        orbe_vitesse_trainee = 1100,
        anneau_a = { 62, 9, 0.75 }, anneau_b = { 34, 12, -0.45 },   -- inclinaison, ecart, azimut rad/s
        -- Sons : chemin, volume 0-1, portee (niveau sonore).
        sons = {
            eveil = { "arkaia_toshi_ohirume/eveil.wav", 1, 95 },
            formation = { "arkaia_toshi_ohirume/formation_%d.wav", 0.9, 85, 4 },
            bourdon = { "arkaia_toshi_ohirume/bourdon_boucle.wav", 0.18, 62 },
            lancer = { "arkaia_toshi_ohirume/lancer_%d.wav", 1, 95, 2 },
            implosion = { "arkaia_toshi_ohirume/implosion.wav", 1, 100 },
            detonation = { "arkaia_toshi_ohirume/detonation.wav", 1, 110 },
            attraction = { "arkaia_toshi_ohirume/attraction_boucle.wav", 1, 90 },
            ecrasement_long = { "arkaia_toshi_ohirume/ecrasement_long.wav", 1, 105 },
            ecrasement_boucle = { "arkaia_toshi_ohirume/ecrasement_boucle.wav", 0.75, 95 },
            ecrasement_impact = { "arkaia_toshi_ohirume/ecrasement_impact.wav", 1, 105 },
            repulsion = { "arkaia_toshi_ohirume/repulsion.wav", 1, 105 },
            deviation = { "arkaia_toshi_ohirume/deviation.wav", 1, 105 },
            dissipation = { "arkaia_toshi_ohirume/dissipation.wav", 0.6, 85 },
            impact = { "arkaia_toshi_ohirume/impact_cible_%d.wav", 0.8, 100, 2 },
            vol_decollage = { "arkaia_toshi_ohirume/vol_decollage.wav", 0.9, 100 },
            vol_boucle = { "arkaia_toshi_ohirume/vol_boucle.wav", 0.3, 80 },
            vol_atterrissage = { "arkaia_toshi_ohirume/vol_atterrissage.wav", 0.9, 100 },
        },
        -- Secousses : force, duree, rayon.
        secousses = {
            detonation = { 6, 0.5, 1500 }, ecrasement = { 7, 0.6, 1200 }, chute = { 9, 0.5, 1300 },
            repulsion = { 6, 0.45, 1100 }, deviation = { 3, 0.3, 800 },
        },
        -- Lumieres : couleur, taille, luminosite.
        lumiere_sphere = { 170, 8, 40, 150, 1 },
        lumiere_yeux = { 200, 10, 45, 120, 2.2 },
        lumiere_detonation = { 210, 14, 50, 720, 5, 0.7 },
        lumieres_max = 4,           -- lumieres dynamiques de spheres a la fois, chez un client
        orbe_distance = 1500,       -- au-dela, les spheres des AUTRES ne sont plus simulees
        -- Interface du porteur (pixels a 1080p, bas de l'ecran).
        hud_y_libelle = 240, hud_y_boules = 205, hud_y_timer = 182,
        hud_boule = 16, hud_ecart = 10, hud_jauge_l = 110, hud_jauge_h = 4, hud_pop = 0.25,
    },
}

-- Rituel de Jashin, version RP (22/10/2026) : purement visuel, pour les scenes
-- d'un jashiniste avec ses eleves. Donne par le staff, jamais en vente ni en
-- parchemin. Logique : autorun/sub_jashin_rituel_rp.lua.
SUB_JUTSU_TREE["sub_jashin_rituel_rp"] = {
    name = "Rituel de Jashin (RP)",
    rank = "E",
    max_level = 1,
    skill_point_cost = 0,
    category = "Kenjutsu",
    icon = "ark_sub_hd/sub_sacrifice",
    hidden = true,
    no_scroll = true,

    levels = {
        [1] = {
            description = "Sort RP, sans effet de combat. Pose le sceau de Jashin au sol (il reste tant que le rituel est actif), le pieu en main, le corps noirci. R (hors mode combat) : se planter le pieu. Relancer pour tout retirer.",
            chakra_cost   = 0,
            cooldown      = 2,
            coup_cooldown = 2,
            floor_scale   = 1,
        },
    },
}

-- Hokai no In : sceau appose au contact, charge en maintenant E immobile,
-- detonation au 2e lancer. La recharge n'est posee qu'a la detonation ou a
-- l'expiration du sceau (sinon le 2e lancer serait bloque par la recharge).
SUB_JUTSU_TREE["sub_hokai_no_in"] = {
    name = "Fūinjutsu : Hōkai no In",
    rank = "S",
    max_level = 1,
    skill_point_cost = 2,
    category = "Fuinjutsu",
    icon = "ark_sub_hd/sub_hokai_no_in",
    levels = {
        [1] = {
            description = "Appose au corps-à-corps la Marque de l'Effondrement. Maintenez E sans bouger pour la charger (le chakra s'écoule), puis relancez pour la faire exploser. Plus la charge est longue, plus l'explosion est lourde : cinq paliers. Frappé ou contrôlé pendant la charge, le sceau explose aussitôt au niveau atteint. Contrôlé hors charge, la jauge redescend. Le sceau finit par s'effacer, sans exploser.",
            chakra_cost = 120,            -- apposition
            chakra_par_seconde = 10,      -- pendant la charge
            cooldown = 120,               -- pose a la detonation ou a l'expiration
            portee_contact = 90,          -- apposition : contact direct
            duree_sceau = 30,
            charge_max = 15,
            portee_charge = 1500,         -- au-dela, le canal ne tient pas
            portee_detonation = 3000,
            perte_sous_controle = 1.5,    -- secondes de charge perdues par seconde sous controle
            detonation_si_interrompu = 1, -- 1 : frappe ou controle PENDANT la charge = explosion au niveau atteint
            degats_min_interruption = 1,  -- un coup plus faible ne declenche rien
            palier1_degats = 150,                    -- palier 1 : des la pose, sans charge
            palier2_temps = 4,  palier2_degats = 300,
            palier3_temps = 7,  palier3_degats = 480,
            palier4_temps = 11, palier4_degats = 680,
            palier5_temps = 15, palier5_degats = 900,
            projection = 650,             -- au palier 5 ; proportionnelle au palier
            projection_haut = 260,
        },
    },
    -- Rendu, sons et gestes : hors du panel d'equilibrage.
    interne = {
        anim_apposition = "ark_hokai_apposition",
        anim_charge = "ark_hokai_charge",
        anim_detonation = "ark_hokai_detonation",
        -- un ou deux sons courts par temps, aucun son signature d'une autre technique
        son_apposition = "slayn/arkaia/arkaia_ab_battle/hitse_impact_b.wav",
        son_apposition_2 = "slayn/arkaia/arkaia_papier/cachet_1.wav",
        son_charge = "slayn/arkaia/arkaia_jutsu_kaminari/kaminari_05_loop.wav",
        son_charge_volume = 0.55,
        son_charge_debut = "slayn/arkaia/arkaia_x/fast_mudra.wav",
        son_detonation = "slayn/arkaia/arkaia_sfx/kunai_explosion.wav",
        son_detonation_2 = "slayn/arkaia/arkaia_jutsu/bakuton_explosion.wav",
        son_palier = "slayn/arkaia/arkaia_jutsu_kaminari/kaminari_02_start_02.wav",   -- plus aigu a chaque palier
        noms_paliers = { "Modérés", "Importants", "Massifs", "Dévastateurs", "Colossaux" },
        cine_palier_min = 4,          -- plan de camera du lanceur a la detonation
        rayon_impact_ecran = 600,     -- image d'impact aussi pour les tres proches
    },
}

-- ─────────────────────────────────────────────────────────────────────────
-- CATEGORIE KATSUYU (techniques de la limace : addons ark_ermite_commun + ark_ermite_limace,
-- branchees par autorun/server/sub_ermite_limace.lua). Une technique par grade : genin D, chunin C, kakunin B,
-- jonin S ; la Symbiose (sub_katsuyu_symbiose) et l'Invocation : Katsuyu sont rangees dans la
-- meme categorie. Toutes les valeurs d'equilibrage sont dans levels[n] : la technique les lit au
-- lancement (ARK_KUCHI.Config / ARK_ERMITE.Config, surcharge des valeurs par defaut du code) ;
-- chakra_cost / cooldown = cles standard, les autres portent le nom lu par la technique.
-- ─────────────────────────────────────────────────────────────────────────

-- ── D · Genin ─────────────────────────────────────────────────────────────
-- etourdissement : victime projetee puis a terre (2,4666 = l'enchainement complet, 0 = aucun) ; soin : PV rendus
-- au lanceur si le talon touche (une fois par lancer, 0 = aucun) ; distances en unites, cone en degres.
SUB_JUTSU_TREE["sub_ermite_limace_talon"] = {
    name = "Coup de talon (Tsutenkyaku)",
    rank = "D",
    prereq_grade = "genin",
    max_level = 3,
    skill_point_cost = 1,
    category = "Katsuyu",
    icon = "ark_sub_hd/sub_ermite_limace_talon",

    levels = {
        [1] = {
            description = "Bond puis talon abattu sur la cible visée : le sol se soulève autour de l'impact, les ennemis proches sont projetés puis retombent.",
            chakra_cost = 35, cooldown = 25,
            degats = 100,
            etourdissement = 2.4666, soin = 0,
            portee = 160, cone = 35, bond = 40, avant = 28.69788, rayon = 113.7, hauteur = 81.864,
        },
        [2] = {
            description = "Le talon frappe plus fort.",
            chakra_cost = 40, cooldown = 22,
            degats = 120,
            etourdissement = 2.4666, soin = 0,
            portee = 160, cone = 35, bond = 40, avant = 28.69788, rayon = 113.7, hauteur = 81.864,
        },
        [3] = {
            description = "Maîtrise du coup de talon : dégâts et recharge optimisés.",
            chakra_cost = 45, cooldown = 18,
            degats = 140,
            etourdissement = 2.4666, soin = 0,
            portee = 160, cone = 35, bond = 40, avant = 28.69788, rayon = 113.7, hauteur = 81.864,
        },
    }
}

-- ── C · Chunin ────────────────────────────────────────────────────────────
-- acide_total : acide versé au plus à une victime par lancement (les globes rafraîchissent la durée).
-- centre_* : le globe du centre, mieux guidé que les globes latéraux (induction = part de virage par image).
SUB_JUTSU_TREE["sub_ermite_limace_bave"] = {
    name = "Invocation : Bave acide de Katsuyu",
    rank = "C",
    prereq_grade = "chunin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Katsuyu",
    icon = "ark_sub_hd/sub_ermite_limace_bave",

    levels = {
        [1] = {
            description = "Katsuyu surgit à vos côtés et crache trois globes d'acide guidés vers la cible visée. L'acide reste sur le corps et ronge quelques secondes.",
            chakra_cost = 60, cooldown = 35,
            degats = 40, immobilisation = 0.4,
            acide_degats = 4, acide_periode = 0.5, acide_duree = 3.5, acide_total = 28,
            globes = 3, ecart_globes = 20, vitesse_mult_globes = 1, gravite = 409.32, globe_vie = 1, rayon = 50,
            portee_cible = 800, cone_cible = 40, portee_point = 560, ralenti_lanceur = 0.7,
            induction = 0.1, cone_guidage = 75, induction_vol = 0.05, cone_vol = 90,
            centre_induction = 0.3, centre_cone_guidage = 120, centre_induction_vol = 0.2, centre_cone_vol = 150, centre_vie = 1.5,
        },
        [2] = {
            description = "Un acide plus corrosif.",
            chakra_cost = 64, cooldown = 33,
            degats = 44, immobilisation = 0.4,
            acide_degats = 4, acide_periode = 0.5, acide_duree = 3.5, acide_total = 31,
            globes = 3, ecart_globes = 20, vitesse_mult_globes = 1, gravite = 409.32, globe_vie = 1, rayon = 50,
            portee_cible = 800, cone_cible = 40, portee_point = 560, ralenti_lanceur = 0.7,
            induction = 0.1, cone_guidage = 75, induction_vol = 0.05, cone_vol = 90,
            centre_induction = 0.3, centre_cone_guidage = 120, centre_induction_vol = 0.2, centre_cone_vol = 150, centre_vie = 1.5,
        },
        [3] = {
            description = "Bave acide renforcée.",
            chakra_cost = 68, cooldown = 31,
            degats = 48, immobilisation = 0.4,
            acide_degats = 5, acide_periode = 0.5, acide_duree = 3.5, acide_total = 35,
            globes = 3, ecart_globes = 20, vitesse_mult_globes = 1, gravite = 409.32, globe_vie = 1, rayon = 50,
            portee_cible = 800, cone_cible = 40, portee_point = 560, ralenti_lanceur = 0.7,
            induction = 0.1, cone_guidage = 75, induction_vol = 0.05, cone_vol = 90,
            centre_induction = 0.3, centre_cone_guidage = 120, centre_induction_vol = 0.2, centre_cone_vol = 150, centre_vie = 1.5,
        },
        [4] = {
            description = "Bave acide avancée.",
            chakra_cost = 71, cooldown = 29,
            degats = 52, immobilisation = 0.4,
            acide_degats = 5, acide_periode = 0.5, acide_duree = 3.5, acide_total = 38,
            globes = 3, ecart_globes = 20, vitesse_mult_globes = 1, gravite = 409.32, globe_vie = 1, rayon = 50,
            portee_cible = 800, cone_cible = 40, portee_point = 560, ralenti_lanceur = 0.7,
            induction = 0.1, cone_guidage = 75, induction_vol = 0.05, cone_vol = 90,
            centre_induction = 0.3, centre_cone_guidage = 120, centre_induction_vol = 0.2, centre_cone_vol = 150, centre_vie = 1.5,
        },
        [5] = {
            description = "Maîtrise de la bave acide de Katsuyu.",
            chakra_cost = 75, cooldown = 27,
            degats = 56, immobilisation = 0.4,
            acide_degats = 6, acide_periode = 0.5, acide_duree = 3.5, acide_total = 42,
            globes = 3, ecart_globes = 20, vitesse_mult_globes = 1, gravite = 409.32, globe_vie = 1, rayon = 50,
            portee_cible = 800, cone_cible = 40, portee_point = 560, ralenti_lanceur = 0.7,
            induction = 0.1, cone_guidage = 75, induction_vol = 0.05, cone_vol = 90,
            centre_induction = 0.3, centre_cone_guidage = 120, centre_induction_vol = 0.2, centre_cone_vol = 150, centre_vie = 1.5,
        },
    }
}

-- ── B · Kakunin ───────────────────────────────────────────────────────────
-- Pas de `duration` : le geste du lanceur dure 1,4 s, Katsuyu vit `vie` secondes ; la barre du HUD
-- suit Katsuyu (summonslug.lua). Chaque allié reçoit `part_tic` x `soin` toutes les `tic` secondes.
-- arrivee_* : frappe à l'apparition, éteinte (arrivee_degats = 0).
SUB_JUTSU_TREE["sub_ermite_limace_katsuyu"] = {
    name = "Invocation : Katsuyu (soin de zone)",
    rank = "B",
    prereq_grade = "kakunin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Katsuyu",
    icon = "ark_sub_hd/sub_ermite_limace_katsuyu",

    levels = {
        [1] = {
            description = "Invoque Katsuyu à vos côtés pendant 12 s : chaque allié de votre faction dans sa zone est soigné chaque seconde, tant qu'il y reste, et débarrassé de ses malus. Vous n'êtes pas soigné vous-même.",
            chakra_cost = 90, cooldown = 50,
            soin = 200, vie = 12,
            tic = 1, part_tic = 0.15, rayon = 210, hauteur_zone = 210, pv = 300, ralenti_lanceur = 0.7,
            arrivee_degats = 0, arrivee_rayon = 210, arrivee_silence = 1.5,
        },
        [2] = {
            description = "Katsuyu soigne davantage.",
            chakra_cost = 95, cooldown = 48,
            soin = 220, vie = 12,
            tic = 1, part_tic = 0.15, rayon = 210, hauteur_zone = 210, pv = 300, ralenti_lanceur = 0.7,
            arrivee_degats = 0, arrivee_rayon = 210, arrivee_silence = 1.5,
        },
        [3] = {
            description = "Soin renforcé.",
            chakra_cost = 100, cooldown = 45,
            soin = 240, vie = 12,
            tic = 1, part_tic = 0.15, rayon = 210, hauteur_zone = 210, pv = 300, ralenti_lanceur = 0.7,
            arrivee_degats = 0, arrivee_rayon = 210, arrivee_silence = 1.5,
        },
        [4] = {
            description = "Soin avancé.",
            chakra_cost = 105, cooldown = 42,
            soin = 260, vie = 12,
            tic = 1, part_tic = 0.15, rayon = 210, hauteur_zone = 210, pv = 300, ralenti_lanceur = 0.7,
            arrivee_degats = 0, arrivee_rayon = 210, arrivee_silence = 1.5,
        },
        [5] = {
            description = "Maîtrise de l'invocation de Katsuyu.",
            chakra_cost = 110, cooldown = 40,
            soin = 280, vie = 12,
            tic = 1, part_tic = 0.15, rayon = 210, hauteur_zone = 210, pv = 300, ralenti_lanceur = 0.7,
            arrivee_degats = 0, arrivee_rayon = 210, arrivee_silence = 1.5,
        },
    }
}

-- ── S · Jonin ─────────────────────────────────────────────────────────────
-- duration = barre du HUD, duree = fin de l'invocation (le cadre pilotable lit duree) : meme valeur.
-- pv : reserve qui encaisse les degats du pilote ; plafond : degats au plus par cible et par invocation.
SUB_JUTSU_TREE["sub_ermite_limace_katsuyu_geante"] = {
    name = "Invocation : Katsuyu géante",
    rank = "S",
    prereq_grade = "jonin",
    max_level = 5,
    skill_point_cost = 2,
    category = "Katsuyu",
    icon = "ark_sub_hd/sub_ermite_limace_katsuyu_geante",

    levels = {
        [1] = {
            description = "Invoque Katsuyu géante et montez sur son dos. ZQSD pour la diriger, clic gauche : coups de corps et écrasement, clic droit : boule d'acide, saut : bond, E : renvoyer. Les dégâts reçus sont absorbés par sa réserve.",
            chakra_cost = 160, cooldown = 120,
            duration = 25, duree = 25, plafond = 450, pv = 1600,
            degats = { arrivee = 150, m1_1 = 60, m1_2 = 75, m1_3 = 90, acide = 75, acide_zone = 37, acide_corps = 6, goutte = 15, reception = 30 },
            vitesse = 600, tourne = 200, tourne_coup = 720, cone_visee = 75, recharge_acide = 6, recharge_saut = 1.2,
            rayon_segment = 300, rayon_m1_2 = 140, zone_arrivee = 600, zone_m1_3 = 900, zone_reception = 800, zone_explosion = 850,
            gouttes = 8, goutte_rayon = 16, acide_duree = 3.5, acide_periode = 0.5,
        },
        [2] = {
            description = "Katsuyu géante frappe plus fort.",
            chakra_cost = 167, cooldown = 115,
            duration = 25, duree = 25, plafond = 495, pv = 1600,
            degats = { arrivee = 165, m1_1 = 66, m1_2 = 82, m1_3 = 99, acide = 82, acide_zone = 41, acide_corps = 7, goutte = 16, reception = 33 },
            vitesse = 600, tourne = 200, tourne_coup = 720, cone_visee = 75, recharge_acide = 6, recharge_saut = 1.2,
            rayon_segment = 300, rayon_m1_2 = 140, zone_arrivee = 600, zone_m1_3 = 900, zone_reception = 800, zone_explosion = 850,
            gouttes = 8, goutte_rayon = 16, acide_duree = 3.5, acide_periode = 0.5,
        },
        [3] = {
            description = "Invocation stabilisée.",
            chakra_cost = 175, cooldown = 110,
            duration = 25, duree = 25, plafond = 540, pv = 1600,
            degats = { arrivee = 180, m1_1 = 72, m1_2 = 90, m1_3 = 108, acide = 90, acide_zone = 45, acide_corps = 7, goutte = 18, reception = 36 },
            vitesse = 600, tourne = 200, tourne_coup = 720, cone_visee = 75, recharge_acide = 6, recharge_saut = 1.2,
            rayon_segment = 300, rayon_m1_2 = 140, zone_arrivee = 600, zone_m1_3 = 900, zone_reception = 800, zone_explosion = 850,
            gouttes = 8, goutte_rayon = 16, acide_duree = 3.5, acide_periode = 0.5,
        },
        [4] = {
            description = "Invocation avancée.",
            chakra_cost = 182, cooldown = 105,
            duration = 25, duree = 25, plafond = 585, pv = 1600,
            degats = { arrivee = 195, m1_1 = 78, m1_2 = 97, m1_3 = 117, acide = 97, acide_zone = 48, acide_corps = 8, goutte = 19, reception = 39 },
            vitesse = 600, tourne = 200, tourne_coup = 720, cone_visee = 75, recharge_acide = 6, recharge_saut = 1.2,
            rayon_segment = 300, rayon_m1_2 = 140, zone_arrivee = 600, zone_m1_3 = 900, zone_reception = 800, zone_explosion = 850,
            gouttes = 8, goutte_rayon = 16, acide_duree = 3.5, acide_periode = 0.5,
        },
        [5] = {
            description = "Maîtrise de l'invocation de Katsuyu géante.",
            chakra_cost = 190, cooldown = 100,
            duration = 25, duree = 25, plafond = 630, pv = 1600,
            degats = { arrivee = 210, m1_1 = 84, m1_2 = 105, m1_3 = 126, acide = 105, acide_zone = 52, acide_corps = 8, goutte = 21, reception = 42 },
            vitesse = 600, tourne = 200, tourne_coup = 720, cone_visee = 75, recharge_acide = 6, recharge_saut = 1.2,
            rayon_segment = 300, rayon_m1_2 = 140, zone_arrivee = 600, zone_m1_3 = 900, zone_reception = 800, zone_explosion = 850,
            gouttes = 8, goutte_rayon = 16, acide_duree = 3.5, acide_periode = 0.5,
        },
    }
}

-- ─────────────────────────────────────────────────────────────────────────
-- CATEGORIE HIRAISHIN (techniques du Dieu de la Foudre : addon ark_minato, branchees par
-- autorun/server/sub_minato.lua). Une technique par grade : genin D, chunin C, kakunin B,
-- tokubetsu_jonin A, jonin S ; le rang D a deux entrees (lancer un kunai, se teleporter sur le kunai
-- vise). L'Hiraishin d'origine (sub_hiraishin) est rangee dans la meme categorie. Toutes les valeurs
-- d'equilibrage sont dans levels[n] : la technique les lit au lancement (ARK_MINATO.Config, surcharge
-- des valeurs par defaut du code) ; chakra_cost / cooldown = cles standard, les autres portent le nom
-- lu par la technique.
-- ─────────────────────────────────────────────────────────────────────────

-- ── D · Genin ─────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_minato_kunai"] = {
    name = "Kunai du Dieu de la Foudre",
    rank = "D",
    prereq_grade = "genin",
    max_level = 3,
    skill_point_cost = 1,
    category = "Hiraishin",
    icon = "ark_sub_hd/sub_minato_kunai",

    levels = {
        [1] = {
            description = "Lance un kunai Hiraishin qui se plante au sol, dans un mur ou dans l'adversaire touché, qui est alors marqué. Jusqu'à trois kunai restent posés et vous les voyez à travers tout ; R à côté d'un kunai pour le ramasser.",
            chakra_cost = 0, cooldown = 0.8, degats_marque = 20,
        },
        [2] = {
            description = "Le kunai qui marque frappe plus fort.",
            chakra_cost = 0, cooldown = 0.8, degats_marque = 24,
        },
        [3] = {
            description = "Maîtrise du kunai du Dieu de la Foudre.",
            chakra_cost = 0, cooldown = 0.8, degats_marque = 28,
        },
    }
}

SUB_JUTSU_TREE["sub_minato_kunai_tp"] = {
    name = "Téléportation du Dieu de la Foudre",
    rank = "D",
    prereq_grade = "genin",
    prereq_jutsu = "sub_minato_kunai",
    max_level = 3,
    skill_point_cost = 1,
    category = "Hiraishin",
    icon = "ark_sub_hd/sub_minato_kunai_tp",

    levels = {
        [1] = {
            description = "Téléportation instantanée sur le kunai le plus proche du centre de l'écran, sans limite de distance ; sur un adversaire marqué, vous arrivez à son contact, face à lui. Le kunai reste en place. En mode combat, E téléporte aussi.",
            chakra_cost = 35, cooldown = 30,
        },
        [2] = {
            description = "Téléportation plus fréquente.",
            chakra_cost = 38, cooldown = 27,
        },
        [3] = {
            description = "Maîtrise de la téléportation du Dieu de la Foudre.",
            chakra_cost = 40, cooldown = 24,
        },
    }
}

-- ── C · Chunin ────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_minato_eclair"] = {
    name = "Éclair dans le dos",
    rank = "C",
    prereq_grade = "chunin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Hiraishin",
    icon = "ark_sub_hd/sub_minato_eclair",

    levels = {
        [1] = {
            description = "Téléportation instantanée dans le dos de l'adversaire visé (25 m), suivie d'un coup de poing et d'un coup de pied qui étourdissent un instant. Sans cible : un simple bond.",
            chakra_cost = 60, cooldown = 35, degats_main = 60, degats_pied = 90, stun_duration = 0.35,
        },
        [2] = { description = "Coups plus forts.", chakra_cost = 64, cooldown = 33, degats_main = 66, degats_pied = 99, stun_duration = 0.35 },
        [3] = { description = "Coups plus forts.", chakra_cost = 68, cooldown = 31, degats_main = 72, degats_pied = 108, stun_duration = 0.35 },
        [4] = { description = "Coups plus forts.", chakra_cost = 71, cooldown = 29, degats_main = 78, degats_pied = 117, stun_duration = 0.35 },
        [5] = { description = "Maîtrise de l'éclair dans le dos.", chakra_cost = 75, cooldown = 27, degats_main = 84, degats_pied = 126, stun_duration = 0.35 },
    }
}

-- ── B · Kakunin ───────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_minato_etoile"] = {
    name = "Étoile du Dieu de la Foudre",
    rank = "B",
    prereq_grade = "kakunin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Hiraishin",
    icon = "ark_sub_hd/sub_minato_etoile",

    levels = {
        [1] = {
            description = "Cinq téléportations en étoile autour de vous (5 m) : chaque ennemi de la zone est frappé à chaque passage, puis vous revenez au centre et les ennemis touchés restent étourdis. Intouchable pendant l'étoile.",
            chakra_cost = 90, cooldown = 50, degats = 40, duration = 1.55, stun_duration = 1.0,
        },
        [2] = { description = "Passages plus forts.", chakra_cost = 95, cooldown = 48, degats = 44, duration = 1.55, stun_duration = 1.1 },
        [3] = { description = "Passages plus forts.", chakra_cost = 100, cooldown = 45, degats = 48, duration = 1.55, stun_duration = 1.2 },
        [4] = { description = "Passages plus forts.", chakra_cost = 105, cooldown = 43, degats = 52, duration = 1.55, stun_duration = 1.3 },
        [5] = { description = "Maîtrise de l'étoile du Dieu de la Foudre.", chakra_cost = 110, cooldown = 40, degats = 56, duration = 1.55, stun_duration = 1.5 },
    }
}

-- ── A · Tokubetsu jonin ───────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_minato_ascension"] = {
    name = "Ascension du Dieu de la Foudre",
    rank = "A",
    prereq_grade = "tokubetsu_jonin",
    max_level = 1,
    skill_point_cost = 2,
    category = "Hiraishin",
    icon = "ark_sub_hd/sub_minato_ascension",

    levels = {
        [1] = {
            description = "Un coup projette l'adversaire (4 m, ou jusqu'à 25 m en vous téléportant à son contact) dans les airs ; vous le frappez en vous téléportant autour de lui, palier par palier, puis vous l'écrasez au sol. Intouchable pendant la phase aérienne. Saisie ratée : recharge courte.",
            chakra_cost = 125, cooldown = 80, degats_coup = 20, degats_final = 140,
        },
    }
}

-- ── S · Jonin ─────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_minato_tempete"] = {
    name = "Tempête de kunai du Dieu de la Foudre",
    rank = "S",
    prereq_grade = "jonin",
    max_level = 5,
    skill_point_cost = 2,
    category = "Hiraishin",
    icon = "ark_sub_hd/sub_minato_tempete",

    levels = {
        [1] = {
            description = "Huit kunai se plantent autour de l'adversaire visé ; vous l'assaillez en vous téléportant de kunai en kunai, puis vous l'écrasez au sol d'un coup de poing avant de revenir à votre position. Intouchable pendant la rafale.",
            chakra_cost = 160, cooldown = 120, degats_passe = 40, degats_final = 130, duration = 4.3,
        },
        [2] = { description = "Rafale plus forte.", chakra_cost = 168, cooldown = 115, degats_passe = 44, degats_final = 143, duration = 4.3 },
        [3] = { description = "Rafale plus forte.", chakra_cost = 175, cooldown = 110, degats_passe = 48, degats_final = 156, duration = 4.3 },
        [4] = { description = "Rafale plus forte.", chakra_cost = 183, cooldown = 105, degats_passe = 52, degats_final = 169, duration = 4.3 },
        [5] = { description = "Maîtrise de la tempête de kunai.", chakra_cost = 190, cooldown = 100, degats_passe = 56, degats_final = 182, duration = 4.3 },
    }
}

-- ─────────────────────────────────────────────────────────────────────────
-- CATEGORIE ERMITE CRAPAUD (addon ark_ermite_crapaud, sur le moteur ark_ermite_commun ; branchement :
-- autorun/server/sub_ermite_crapaud.lua). Une technique par grade : genin D, chunin C, kakunin B,
-- tokubetsu_jonin A, jonin S. Toutes les valeurs d'equilibrage sont dans levels[n] : la technique les lit
-- au lancement (ARK_ERMITE.Config, surcharge des valeurs du code) ; chakra_cost / cooldown = cles standard,
-- les autres portent le nom lu par la technique (degats de Gamabunta : table fusionnee cle par cle).
-- ─────────────────────────────────────────────────────────────────────────

-- ── D · Genin ─────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_ermite_crapaud_huile"] = {
    name = "Huile du crapaud",
    rank = "D",
    prereq_grade = "genin",
    max_level = 3,
    skill_point_cost = 1,
    category = "Ermite Crapaud",
    icon = "ark_sub_hd/sub_ermite_crapaud_huile",

    levels = {
        [1] = {
            description = "Un crapaud surgit à vos côtés et crache une boule d'huile qui suit la cible visée. À l'impact : dégâts en zone, la victime est ralentie et ne peut plus lancer de ninjutsu pendant un court instant.",
            chakra_cost = 35, cooldown = 25,
            degats = 100, rayon_degats = 200,
            ralenti = 0.7, ralenti_duree = 6, sceau = 2.5, huile_duree = 6,
        },
        [2] = {
            description = "L'huile est plus épaisse : dégâts accrus.",
            chakra_cost = 40, cooldown = 22,
            degats = 120, rayon_degats = 200,
            ralenti = 0.7, ralenti_duree = 6, sceau = 2.5, huile_duree = 6,
        },
        [3] = {
            description = "Maîtrise de l'huile du crapaud : dégâts et recharge optimisés.",
            chakra_cost = 45, cooldown = 18,
            degats = 140, rayon_degats = 200,
            ralenti = 0.7, ralenti_duree = 6, sceau = 2.5, huile_duree = 6,
        },
    }
}

-- ── C · Chunin ────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_ermite_crapaud_bain"] = {
    name = "Senpo : Bain d'huile bouillante",
    rank = "C",
    prereq_grade = "chunin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Ermite Crapaud",
    icon = "ark_sub_hd/sub_ermite_crapaud_bain",

    levels = {
        [1] = {
            description = "Les deux crapauds d'épaule apparaissent ; une boule d'huile bouillante s'écrase là où vous visez et laisse une flaque brûlante qui ralentit et blesse ceux qui s'y tiennent.",
            chakra_cost = 60, cooldown = 35,
            degats_fin = 70, boule_rayon_degats = 290,
            zone_degats = 3, zone_tic = 0.25, zone_vie = 10, zone_rayon = 290, zone_ralenti = 0.5,
        },
        [2] = { description = "L'huile brûle plus fort.", chakra_cost = 64, cooldown = 33, degats_fin = 77, boule_rayon_degats = 290,
                zone_degats = 3, zone_tic = 0.25, zone_vie = 10, zone_rayon = 290, zone_ralenti = 0.5 },
        [3] = { description = "La flaque devient plus dangereuse.", chakra_cost = 68, cooldown = 31, degats_fin = 84, boule_rayon_degats = 290,
                zone_degats = 4, zone_tic = 0.25, zone_vie = 10, zone_rayon = 290, zone_ralenti = 0.5 },
        [4] = { description = "Bain d'huile avancé.", chakra_cost = 71, cooldown = 29, degats_fin = 91, boule_rayon_degats = 290,
                zone_degats = 4, zone_tic = 0.25, zone_vie = 10, zone_rayon = 290, zone_ralenti = 0.5 },
        [5] = { description = "Maîtrise du Bain d'huile bouillante.", chakra_cost = 75, cooldown = 27, degats_fin = 98, boule_rayon_degats = 290,
                zone_degats = 4, zone_tic = 0.25, zone_vie = 10, zone_rayon = 290, zone_ralenti = 0.5 },
    }
}

-- ── B · Kakunin ───────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_ermite_crapaud_gamachu"] = {
    name = "Invocation : Gamachu",
    rank = "B",
    prereq_grade = "kakunin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Ermite Crapaud",
    icon = "ark_sub_hd/sub_ermite_crapaud_gamachu",

    levels = {
        [1] = {
            description = "Invoque Gamachu devant vous : son arrivée frappe la zone et scelle les ninjutsus des ennemis touchés, puis il crache des balles d'eau sur l'ennemi le plus proche avant de repartir.",
            chakra_cost = 90, cooldown = 50, duration = 12, health = 1000,
            arrivee_damage = 50, arrivee_radius = 300, arrivee_silence = 1.5,
            tir_damage = 50, tir_interval = 2.5, portee_cible = 1500,
        },
        [2] = { description = "Gamachu résiste mieux et frappe plus fort.", chakra_cost = 95, cooldown = 48, duration = 12, health = 1150,
                arrivee_damage = 55, arrivee_radius = 300, arrivee_silence = 1.75, tir_damage = 55, tir_interval = 2.5, portee_cible = 1500 },
        [3] = { description = "Invocation stabilisée.", chakra_cost = 100, cooldown = 45, duration = 12, health = 1300,
                arrivee_damage = 60, arrivee_radius = 300, arrivee_silence = 2.0, tir_damage = 60, tir_interval = 2.5, portee_cible = 1500 },
        [4] = { description = "Invocation avancée.", chakra_cost = 105, cooldown = 42, duration = 12, health = 1450,
                arrivee_damage = 65, arrivee_radius = 300, arrivee_silence = 2.25, tir_damage = 65, tir_interval = 2.5, portee_cible = 1500 },
        [5] = { description = "Maîtrise de l'invocation de Gamachu.", chakra_cost = 110, cooldown = 40, duration = 12, health = 1600,
                arrivee_damage = 70, arrivee_radius = 300, arrivee_silence = 2.5, tir_damage = 70, tir_interval = 2.5, portee_cible = 1500 },
    }
}

-- ── A · Tokubetsu jonin ───────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_ermite_crapaud_chant"] = {
    name = "Senpo : Chant des grenouilles",
    rank = "A",
    prereq_grade = "tokubetsu_jonin",
    max_level = 1,
    skill_point_cost = 2,
    category = "Ermite Crapaud",
    icon = "ark_sub_hd/sub_ermite_crapaud_chant",

    levels = {
        [1] = {
            description = "Les deux crapauds d'épaule combattent à vos côtés pendant 15 s. Langue (bouton latéral de la souris) : lie la cible. Jet d'eau (second bouton latéral) : jet d'eau. Les deux ensemble : chant combiné qui lie et désoriente, puis met fin à la technique. Touches réglables dans le menu des touches ; les clics restent au combat.",
            chakra_cost = 125, cooldown = 65,
            duration = 15, duree_tache = 15,
            langue_degats = 80, langue_lien = 1,
            jet_degats = 30, jet_touches = 3,
            chant_degats = 130, chant_lien = 2.5, confusion = 4,
        },
    }
}

-- ── S · Jonin ─────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_ermite_crapaud_gamabunta"] = {
    name = "Invocation : Gamabunta",
    rank = "S",
    prereq_grade = "jonin",
    max_level = 5,
    skill_point_cost = 2,
    category = "Ermite Crapaud",
    icon = "ark_sub_hd/sub_ermite_crapaud_gamabunta",

    levels = {
        [1] = {
            description = "Invoque Gamabunta et montez sur sa tête. ZQSD pour le diriger, clic gauche : enchaînement au sabre, clic droit : balle d'eau, saut : bond, E : renvoyer. Les dégâts reçus sont absorbés par sa réserve.",
            chakra_cost = 160, cooldown = 120, duration = 25, duree = 25, plafond = 450, pv = 1600,
            degats = { arrivee = 150, m1_1 = 60, m1_2 = 60, m1_3 = 75, m1_4 = 90, m1_4_zone = 75, teppodama = 75, reception = 30 },
        },
        [2] = { description = "Gamabunta frappe plus fort.", chakra_cost = 167, cooldown = 115, duration = 25, duree = 25, plafond = 495, pv = 1600,
                degats = { arrivee = 165, m1_1 = 66, m1_2 = 66, m1_3 = 82, m1_4 = 99, m1_4_zone = 82, teppodama = 82, reception = 33 } },
        [3] = { description = "Invocation stabilisée.", chakra_cost = 175, cooldown = 110, duration = 25, duree = 25, plafond = 540, pv = 1600,
                degats = { arrivee = 180, m1_1 = 72, m1_2 = 72, m1_3 = 90, m1_4 = 108, m1_4_zone = 90, teppodama = 90, reception = 36 } },
        [4] = { description = "Invocation avancée.", chakra_cost = 182, cooldown = 105, duration = 25, duree = 25, plafond = 585, pv = 1600,
                degats = { arrivee = 195, m1_1 = 78, m1_2 = 78, m1_3 = 97, m1_4 = 117, m1_4_zone = 97, teppodama = 97, reception = 39 } },
        [5] = { description = "Maîtrise de l'invocation de Gamabunta.", chakra_cost = 190, cooldown = 100, duration = 25, duree = 25, plafond = 630, pv = 1600,
                degats = { arrivee = 210, m1_1 = 84, m1_2 = 84, m1_3 = 105, m1_4 = 126, m1_4_zone = 105, teppodama = 105, reception = 42 } },
    }
}

-- ─────────────────────────────────────────────────────────────────────────
-- CATEGORIE ERMITE SERPENT (addon ark_ermite_serpent, sur les moteurs de ark_ermite_commun ; branchement :
-- autorun/server/sub_ermite_serpent.lua ; heritage « Ermite Serpent » : ark_heritages). Une technique par
-- grade : genin D, chunin C, kakunin B, tokubetsu_jonin A, jonin S. Toutes les valeurs d'equilibrage sont
-- dans levels[n] : la technique les lit au lancement (ARK_ERMITE.Config / ARK_KUCHI.Config, surcharge des
-- valeurs du code) ; chakra_cost / cooldown = cles standard, les autres portent le nom lu par la technique
-- (degats du Grand Aoda : la table du niveau remplace celle du code, toutes ses cles sont donc requises).
-- Le Mode Ermite Serpent et la Transformation en serpent geant existaient avant : ils restent des
-- techniques ordinaires, hors de l'heritage.
-- ─────────────────────────────────────────────────────────────────────────

-- ── D · Genin ─────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_ermite_serpent_bras"] = {
    name = "Bras serpentins",
    rank = "D",
    prereq_grade = "genin",
    max_level = 3,
    skill_point_cost = 1,
    category = "Ermite Serpent",
    icon = "ark_sub_hd/sub_ermite_serpent_bras",

    levels = {
        [1] = {
            description = "Vos bras s'allongent en serpents et frappent en ligne droite, jusqu'à 15 m. La cible visée au lancer est suivie et étourdie ; chaque ennemi sur la ligne est touché une fois.",
            chakra_cost = 35, cooldown = 25,
            degats = 100, etourdissement = 0.5,
        },
        [2] = {
            description = "Les serpents frappent plus fort.",
            chakra_cost = 40, cooldown = 22,
            degats = 120, etourdissement = 0.6,
        },
        [3] = {
            description = "Maîtrise des bras serpentins : dégâts et recharge optimisés.",
            chakra_cost = 45, cooldown = 18,
            degats = 140, etourdissement = 0.7,
        },
    }
}

-- ── C · Chunin ────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_ermite_serpent_aoda"] = {
    name = "Invocation : Aoda",
    rank = "C",
    prereq_grade = "chunin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Ermite Serpent",
    icon = "ark_sub_hd/sub_ermite_serpent_aoda",

    levels = {
        [1] = {
            description = "Invoque Aoda à vos côtés : son arrivée frappe la zone, puis il attaque en tournoyant l'ennemi que vous regardez (sinon le plus proche). Regardez un autre ennemi pour le lui désigner. Il épargne votre escouade.",
            chakra_cost = 60, cooldown = 35,
            duration = 10.2, health = 1000,
            arrivee_damage = 30, rot_damage = 30,
        },
        [2] = {
            description = "Aoda résiste mieux et frappe plus fort.",
            chakra_cost = 64, cooldown = 33,
            duration = 10.2, health = 1150,
            arrivee_damage = 33, rot_damage = 33,
        },
        [3] = {
            description = "Invocation stabilisée.",
            chakra_cost = 68, cooldown = 31,
            duration = 10.2, health = 1300,
            arrivee_damage = 36, rot_damage = 36,
        },
        [4] = {
            description = "Invocation avancée.",
            chakra_cost = 71, cooldown = 29,
            duration = 10.2, health = 1450,
            arrivee_damage = 39, rot_damage = 39,
        },
        [5] = {
            description = "Maîtrise de l'invocation d'Aoda.",
            chakra_cost = 75, cooldown = 27,
            duration = 10.2, health = 1600,
            arrivee_damage = 42, rot_damage = 42,
        },
    }
}

-- ── B · Kakunin ───────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_ermite_serpent_puits"] = {
    name = "Senpō : Puits de crocs",
    rank = "B",
    prereq_grade = "kakunin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Ermite Serpent",
    icon = "ark_sub_hd/sub_ermite_serpent_puits",

    levels = {
        [1] = {
            description = "Deux grands serpents blancs jaillissent du sol autour de vous et mordent tout ce qu'ils balaient : chaque morsure blesse et immobilise un court instant. Vous pouvez marcher pendant le geste.",
            chakra_cost = 90, cooldown = 50,
            degats = 100, immobilisation = 0.6,
        },
        [2] = {
            description = "Les morsures sont plus profondes.",
            chakra_cost = 95, cooldown = 48,
            degats = 110, immobilisation = 0.6,
        },
        [3] = {
            description = "Morsures renforcées.",
            chakra_cost = 100, cooldown = 45,
            degats = 120, immobilisation = 0.6,
        },
        [4] = {
            description = "Puits de crocs avancé.",
            chakra_cost = 105, cooldown = 42,
            degats = 130, immobilisation = 0.6,
        },
        [5] = {
            description = "Maîtrise du Puits de crocs.",
            chakra_cost = 110, cooldown = 40,
            degats = 140, immobilisation = 0.6,
        },
    }
}

-- ── A · Tokubetsu Jonin ───────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_ermite_serpent_pluie"] = {
    name = "Senpō : Pluie de crocs",
    rank = "A",
    prereq_grade = "tokubetsu_jonin",
    max_level = 1,
    skill_point_cost = 2,
    category = "Ermite Serpent",
    icon = "ark_sub_hd/sub_ermite_serpent_pluie",

    levels = {
        [1] = {
            description = "Quatre grands serpents blancs se cabrent devant vous puis s'abattent ensemble : la terre explose et les ennemis touchés sont plaqués au sol.",
            chakra_cost = 125, cooldown = 80,
            degats = 300, rayon = 150,
        },
    }
}

-- ── S · Jonin ─────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_ermite_serpent_aoda_geant"] = {
    name = "Invocation : Grand Aoda",
    rank = "S",
    prereq_grade = "jonin",
    max_level = 5,
    skill_point_cost = 2,
    category = "Ermite Serpent",
    icon = "ark_sub_hd/sub_ermite_serpent_aoda_geant",

    levels = {
        [1] = {
            description = "Invoque le Grand Aoda et montez sur sa tête. ZQSD pour le diriger, clic gauche : morsures, balayage et écrasement, clic droit : frappe du grand serpent, saut : bond, E : renvoyer. Les dégâts reçus sont absorbés par sa réserve.",
            chakra_cost = 160, cooldown = 120,
            duration = 25, duree = 25, plafond = 450, pv = 1600,
            degats = { arrivee = 150, m1_1 = 85, m1_2 = 85, m1_3 = 115, m1_3_zone = 95, frappe = 75, reception = 30 },
            -- TOUCHER ET PILOTAGE (18/11/2026, retours de Toshi) : lus par le moteur des
            -- invocations pilotables, les memes a chaque niveau. Distances en unites du modele
            -- (x echelle 2,0 en jeu), angles en degres, rotations en degres par seconde.
            --   rayon_segment : epaisseur de la morsure autour du segment tete-bouche (avant 90)
            --   contact_corps : cible sous le cou, collee au corps (ajoute a la boite)
            --   relief        : ecart de hauteur pilote / cible pris pour du terrain (pente)
            --   cone_visee    : aide a la visee, cone devant le pilote (avant 75)
            --   tourne / tourne_coup : rotation de la bete en marche / pendant un coup (avant 220 / 320)
            --   camera_*      : part du mouvement de la tete que la camera suit (avant 0,9), et son lissage (s)
            rayon_segment = 150, contact_corps = 260, relief = 210, cone_visee = 40, tourne = 300, tourne_coup = 540,
            camera_suivi = 0.3, camera_suivi_z = 0.3, camera_lissage = 0.2,
        },
        [2] = { description = "Le Grand Aoda frappe plus fort.", chakra_cost = 167, cooldown = 115, duration = 25, duree = 25, plafond = 495, pv = 1600,
                degats = { arrivee = 165, m1_1 = 94, m1_2 = 94, m1_3 = 125, m1_3_zone = 104, frappe = 82, reception = 33 },
                rayon_segment = 150, contact_corps = 260, relief = 210, cone_visee = 40, tourne = 300, tourne_coup = 540,
                camera_suivi = 0.3, camera_suivi_z = 0.3, camera_lissage = 0.2 },
        [3] = { description = "Invocation stabilisée.", chakra_cost = 175, cooldown = 110, duration = 25, duree = 25, plafond = 540, pv = 1600,
                degats = { arrivee = 180, m1_1 = 102, m1_2 = 102, m1_3 = 138, m1_3_zone = 114, frappe = 90, reception = 36 },
                rayon_segment = 150, contact_corps = 260, relief = 210, cone_visee = 40, tourne = 300, tourne_coup = 540,
                camera_suivi = 0.3, camera_suivi_z = 0.3, camera_lissage = 0.2 },
        [4] = { description = "Invocation avancée.", chakra_cost = 182, cooldown = 105, duration = 25, duree = 25, plafond = 585, pv = 1600,
                degats = { arrivee = 195, m1_1 = 110, m1_2 = 110, m1_3 = 150, m1_3_zone = 123, frappe = 97, reception = 39 },
                rayon_segment = 150, contact_corps = 260, relief = 210, cone_visee = 40, tourne = 300, tourne_coup = 540,
                camera_suivi = 0.3, camera_suivi_z = 0.3, camera_lissage = 0.2 },
        [5] = { description = "Maîtrise de l'invocation du Grand Aoda.", chakra_cost = 190, cooldown = 100, duration = 25, duree = 25, plafond = 630, pv = 1600,
                degats = { arrivee = 210, m1_1 = 119, m1_2 = 119, m1_3 = 161, m1_3_zone = 133, frappe = 105, reception = 42 },
                rayon_segment = 150, contact_corps = 260, relief = 210, cone_visee = 40, tourne = 300, tourne_coup = 540,
                camera_suivi = 0.3, camera_suivi_z = 0.3, camera_lissage = 0.2 },
    }
}


-- ═══════════════════════════════════════════════════════════════════════
-- MATATABI (demon chat a deux queues) : six techniques, categorie Invocations,
-- lancees par l'addon ark_trame (son propre moteur, branche dans sv_trame_jutsus.lua).
-- Valeurs RENFORCEES le 05/11/2026 en attendant l'equipe d'equilibrage.
-- Toutes les valeurs vivent dans levels[n] : tunables au panel.
-- ═══════════════════════════════════════════════════════════════════════
SUB_JUTSU_TREE["sub_trame_souris"] = {
    name = "Souris de Feu Bleu",
    rank = "D",
    prereq_grade = "genin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Invocations",
    icon = "ark_sub_hd/sub_trame_souris",

    levels = {
        [1] = { description = "Une souris de feu bleu jaillit de la main et file vers l'adversaire vise ; elle explose au contact et le brule.",
                chakra_cost = 35, cooldown = 18, degats = 125, brulure_duree = 1.5, portee_max = 2036 },
        [2] = { description = "La souris frappe plus fort et revient plus vite.",
                chakra_cost = 38, cooldown = 16, degats = 138, brulure_duree = 1.5, portee_max = 2036 },
        [3] = { description = "La souris frappe plus fort et revient plus vite.",
                chakra_cost = 40, cooldown = 15, degats = 150, brulure_duree = 1.5, portee_max = 2036 },
        [4] = { description = "La souris frappe plus fort et revient plus vite.",
                chakra_cost = 42, cooldown = 14, degats = 162, brulure_duree = 1.5, portee_max = 2036 },
        [5] = { description = "La souris frappe plus fort et revient plus vite.",
                chakra_cost = 45, cooldown = 13, degats = 175, brulure_duree = 1.5, portee_max = 2036 },
    },
}

SUB_JUTSU_TREE["sub_trame_queue"] = {
    name = "Queue de Chakra",
    rank = "C",
    prereq_grade = "genin_confirme",
    max_level = 5,
    skill_point_cost = 1,
    category = "Invocations",
    icon = "ark_sub_hd/sub_trame_queue",

    levels = {
        [1] = { description = "Une queue de chakra bleu fouette violemment la zone devant soi : ceux qu'elle touche sont etourdis, sans pouvoir ni bouger ni attaquer.",
                chakra_cost = 60, cooldown = 24, degats = 188, etourdi = 2.47 },
        [2] = { description = "La queue frappe plus fort et revient plus vite.",
                chakra_cost = 64, cooldown = 23, degats = 206, etourdi = 2.47 },
        [3] = { description = "La queue frappe plus fort et revient plus vite.",
                chakra_cost = 68, cooldown = 22, degats = 225, etourdi = 2.47 },
        [4] = { description = "La queue frappe plus fort et revient plus vite.",
                chakra_cost = 71, cooldown = 20, degats = 244, etourdi = 2.47 },
        [5] = { description = "La queue frappe plus fort et revient plus vite.",
                chakra_cost = 75, cooldown = 19, degats = 262, etourdi = 2.47 },
    },
}

SUB_JUTSU_TREE["sub_trame_assaut"] = {
    name = "Assaut du Chat",
    rank = "B",
    prereq_grade = "chunin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Invocations",
    icon = "ark_sub_hd/sub_trame_assaut",

    levels = {
        [1] = { description = "Bondit sur l'adversaire vise, le saisit, le projette et retombe derriere lui, face a lui.",
                chakra_cost = 125, cooldown = 56, degats = 375, portee = 130, cone = 45 },
        [2] = { description = "L'assaut frappe plus fort et revient plus vite.",
                chakra_cost = 131, cooldown = 53, degats = 412, portee = 130, cone = 45 },
        [3] = { description = "L'assaut frappe plus fort et revient plus vite.",
                chakra_cost = 137, cooldown = 50, degats = 450, portee = 130, cone = 45 },
        [4] = { description = "L'assaut frappe plus fort et revient plus vite.",
                chakra_cost = 144, cooldown = 48, degats = 488, portee = 130, cone = 45 },
        [5] = { description = "L'assaut frappe plus fort et revient plus vite.",
                chakra_cost = 150, cooldown = 46, degats = 525, portee = 130, cone = 45 },
    },
}

SUB_JUTSU_TREE["sub_trame_chute"] = {
    name = "Chute Écrasante",
    rank = "A",
    prereq_grade = "tokubetsu_jonin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Invocations",
    icon = "ark_sub_hd/sub_trame_chute",

    levels = {
        [1] = { description = "Une forme geante de chakra s'abat devant soi : elle ecrase la zone, projette et etourdit.",
                chakra_cost = 125, cooldown = 56, degats_crash = 325, plafond = 325, rayon = 181, etourdi = 1.4, recul_joueur = 195, haut_joueur = 300 },
        [2] = { description = "La chute frappe plus fort et revient plus vite.",
                chakra_cost = 131, cooldown = 53, degats_crash = 358, plafond = 358, rayon = 181, etourdi = 1.4, recul_joueur = 195, haut_joueur = 300 },
        [3] = { description = "La chute frappe plus fort et revient plus vite.",
                chakra_cost = 137, cooldown = 50, degats_crash = 390, plafond = 390, rayon = 181, etourdi = 1.4, recul_joueur = 195, haut_joueur = 300 },
        [4] = { description = "La chute frappe plus fort et revient plus vite.",
                chakra_cost = 144, cooldown = 48, degats_crash = 422, plafond = 422, rayon = 181, etourdi = 1.4, recul_joueur = 195, haut_joueur = 300 },
        [5] = { description = "La chute frappe plus fort et revient plus vite.",
                chakra_cost = 150, cooldown = 46, degats_crash = 455, plafond = 455, rayon = 181, etourdi = 1.4, recul_joueur = 195, haut_joueur = 300 },
    },
}

SUB_JUTSU_TREE["sub_trame_forme"] = {
    name = "Matatabi : Forme du Démon",
    rank = "S",
    prereq_grade = "jonin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Invocations",
    icon = "ark_sub_hd/sub_trame_forme",

    -- TOUTES LES VALEURS DE LA FORME AU PANEL (13/11/2026) : en plus des degats, l'esquive (en %, nouvelle), la
    -- vitesse de deplacement, la boite de collision (rayon, hauteur), les recharges de la projection et de la
    -- sphere, la portee et la vitesse de la sphere, et les reculs de l'entree. Avant, elles etaient figees dans
    -- le code (ark_trame/techniques/forme.lua), qui garde les memes valeurs en repli.
    -- 06/12/2026, report de Nagi : « faire en sorte quil nest pas de limite juste 50K HP ». `duree` (35 s) devient
    -- `duree_forme` (0 = sans fin, comme la forme de Saiken) et la reserve passe a 50 000 PV : la forme ne finit qu'a 0 PV,
    -- par Recharger, la mort ou le K.O. Barre de la reserve et bandeau en haut comme Shukaku.
    levels = {
        [1] = { description = "Prend une forme geante pilotable, sans limite de duree : clic gauche enchaine, clic droit projette, Utiliser lance une sphere, Recharger rend la forme humaine. Les coups vises sur soi vont dans la reserve de la forme (barre de vie en bas de l'ecran) ; a 0, la forme tombe.",
                chakra_cost = 160, cooldown = 84, duree_forme = 0, pv = 50000, plafond = 562, degats_m1_1 = 65, degats_m1_2 = 65, degats_m1_4 = 65, degats_m1_3b = 65, degats_proj_prise = 49, degats_proj = 65, degats_orbe = 211, entree_degats = 625, entree_zone = 520, entree_etourdi = 1.6, orbe_zone = 160, esquive = 10,
                vitesse = 430, boite_rayon = 40, boite_hauteur = 200, recharge_projection = 5, recharge_orbe = 3,
                rayon_segment = 70, orbe_vitesse = 2600, orbe_rayon = 45.2, orbe_visee = 30000,
                entree_recul = 1400, entree_haut = 520, entree_recul_joueur = 340, entree_haut_joueur = 400 },
        [2] = { description = "La forme frappe plus fort et revient plus vite.",
                chakra_cost = 167, cooldown = 80, duree_forme = 0, pv = 50000, plafond = 619, degats_m1_1 = 71, degats_m1_2 = 71, degats_m1_4 = 71, degats_m1_3b = 71, degats_proj_prise = 54, degats_proj = 71, degats_orbe = 232, entree_degats = 625, entree_zone = 520, entree_etourdi = 1.6, orbe_zone = 160, esquive = 12,
                vitesse = 430, boite_rayon = 40, boite_hauteur = 200, recharge_projection = 5, recharge_orbe = 3,
                rayon_segment = 70, orbe_vitesse = 2600, orbe_rayon = 45.2, orbe_visee = 30000,
                entree_recul = 1400, entree_haut = 520, entree_recul_joueur = 340, entree_haut_joueur = 400 },
        [3] = { description = "La forme frappe plus fort et revient plus vite.",
                chakra_cost = 175, cooldown = 77, duree_forme = 0, pv = 50000, plafond = 675, degats_m1_1 = 78, degats_m1_2 = 78, degats_m1_4 = 78, degats_m1_3b = 78, degats_proj_prise = 59, degats_proj = 78, degats_orbe = 254, entree_degats = 625, entree_zone = 520, entree_etourdi = 1.6, orbe_zone = 160, esquive = 14,
                vitesse = 430, boite_rayon = 40, boite_hauteur = 200, recharge_projection = 5, recharge_orbe = 3,
                rayon_segment = 70, orbe_vitesse = 2600, orbe_rayon = 45.2, orbe_visee = 30000,
                entree_recul = 1400, entree_haut = 520, entree_recul_joueur = 340, entree_haut_joueur = 400 },
        [4] = { description = "La forme frappe plus fort et revient plus vite.",
                chakra_cost = 182, cooldown = 74, duree_forme = 0, pv = 50000, plafond = 731, degats_m1_1 = 85, degats_m1_2 = 85, degats_m1_4 = 85, degats_m1_3b = 85, degats_proj_prise = 64, degats_proj = 85, degats_orbe = 275, entree_degats = 625, entree_zone = 520, entree_etourdi = 1.6, orbe_zone = 160, esquive = 17,
                vitesse = 430, boite_rayon = 40, boite_hauteur = 200, recharge_projection = 5, recharge_orbe = 3,
                rayon_segment = 70, orbe_vitesse = 2600, orbe_rayon = 45.2, orbe_visee = 30000,
                entree_recul = 1400, entree_haut = 520, entree_recul_joueur = 340, entree_haut_joueur = 400 },
        [5] = { description = "La forme frappe plus fort et revient plus vite.",
                chakra_cost = 190, cooldown = 70, duree_forme = 0, pv = 50000, plafond = 788, degats_m1_1 = 91, degats_m1_2 = 91, degats_m1_4 = 91, degats_m1_3b = 91, degats_proj_prise = 69, degats_proj = 91, degats_orbe = 296, entree_degats = 625, entree_zone = 520, entree_etourdi = 1.6, orbe_zone = 160, esquive = 20,
                vitesse = 430, boite_rayon = 40, boite_hauteur = 200, recharge_projection = 5, recharge_orbe = 3,
                rayon_segment = 70, orbe_vitesse = 2600, orbe_rayon = 45.2, orbe_visee = 30000,
                entree_recul = 1400, entree_haut = 520, entree_recul_joueur = 340, entree_haut_joueur = 400 },
    },
}

SUB_JUTSU_TREE["sub_trame_eveil"] = {
    name = "Chakra de Matatabi",
    rank = "B",
    prereq_grade = "genin_confirme",
    max_level = 1,
    skill_point_cost = 1,
    category = "Invocations",
    icon = "ark_sub_hd/sub_trame_eveil",

    levels = {
        [1] = { description = "Mode partiel : plus rapide, frappe plus fort, et enchaine des griffes au clic gauche pendant toute sa duree.",
                chakra_cost = 0, cooldown = 63, duration = 35, bonus_vitesse = 0.2, bonus_degats = 0.2, force_m1 = 1,
                -- vitesse de frappe du combo (1 = d'origine) : 13/11/2026, les coups partent 25 % plus vite
                vitesse_coups = 1.25,
                -- 13/11/2026 : esquive pendant le mode (en %), portee des M1 (1 = d'origine), hauteur de
                -- projection des coups montants. Tout est reglable au panel.
                esquive = 10, portee_m1 = 1, haut_rise = 250 },
    },
}

-- ─────────────────────────────────────────────────────────────────────────
-- SCEAU DE LA CENTAINE (rang S, médecins) : bascule. Le chakra amassé dans le losange du front
-- se libère d'un coup ; tant que le sceau tient, les blessures se referment presque aussitôt et
-- les coups portent bien plus. Le corps paie à l'extinction : épuisement du chakra.
-- Logique : autorun/sub_byakugo.lua ; rendu : subjutsu/cl_byakugo_fx.lua.
-- ─────────────────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_byakugo"] = {
    name = "Sceau de la Centaine : Byakugō",
    rank = "S",
    max_level = 5,
    skill_point_cost = 2,
    category = "Soin / Support",
    icon = "ark_sub_hd/sub_byakugo",
    classe = "medecin",              -- apprentissage réservé aux médecins (parchemin)
    levels = {
        [1] = {
            description = "Libère d'un coup le chakra amassé dans le losange du front : les PV et le chakra remontent aussitôt, et tant que le sceau tient, chaque blessure se referme à une vitesse folle. Vos coups frappent bien plus fort, le corps-à-corps surtout, vos techniques aussi. Relancez pour l'éteindre. À l'extinction, le corps paie : le chakra s'écoule un moment et ne se recharge plus. Réservé aux médecins.",
            chakra_cost = 0,
            cooldown = 240,
            duration = 35,                       -- durée maximale du sceau
            soin_pv_activation = 1.0,            -- part des PV max rendue à l'activation (1 = tout)
            soin_chakra_activation = 0.6,        -- part du chakra max rendue à l'activation
            regen_pv_par_seconde = 0.10,         -- part des PV max regagnée par seconde, sceau actif
            damage_bonus_physical = 0.6,         -- corps-à-corps, taijutsu, kenjutsu
            damage_bonus_jutsu = 0.25,
            epuisement_duree = 20,               -- après l'extinction : chakra qui s'écoule, aucune recharge
            epuisement_chakra_par_seconde = 0.03,
        },
        [2] = {
            description = "Le sceau tient plus longtemps et rend davantage : chakra mieux restauré, blessures refermées encore plus vite, coups plus lourds. Le contrecoup à l'extinction est un peu plus court. Réservé aux médecins.",
            chakra_cost = 0,
            cooldown = 230,
            duration = 38,
            soin_pv_activation = 1.0,
            soin_chakra_activation = 0.65,
            regen_pv_par_seconde = 0.11,
            damage_bonus_physical = 0.65,
            damage_bonus_jutsu = 0.28,
            epuisement_duree = 19,
            epuisement_chakra_par_seconde = 0.03,
        },
        [3] = {
            description = "La longue accumulation du losange porte ses fruits : le sceau tient plus longtemps, rend plus de chakra et vos coups frappent encore plus fort. Épuisement plus court. Réservé aux médecins.",
            chakra_cost = 0,
            cooldown = 220,
            duration = 41,
            soin_pv_activation = 1.0,
            soin_chakra_activation = 0.7,
            regen_pv_par_seconde = 0.12,
            damage_bonus_physical = 0.7,
            damage_bonus_jutsu = 0.31,
            epuisement_duree = 18,
            epuisement_chakra_par_seconde = 0.028,
        },
        [4] = {
            description = "Maîtrise avancée du Byakugō : régénération fulgurante, coups dévastateurs et recharge réduite. Le corps encaisse mieux le contrecoup. Réservé aux médecins.",
            chakra_cost = 0,
            cooldown = 210,
            duration = 44,
            soin_pv_activation = 1.0,
            soin_chakra_activation = 0.75,
            regen_pv_par_seconde = 0.13,
            damage_bonus_physical = 0.75,
            damage_bonus_jutsu = 0.34,
            epuisement_duree = 17,
            epuisement_chakra_par_seconde = 0.026,
        },
        [5] = {
            description = "Création et Renouveau Suprêmes : le sceau atteint sa pleine puissance. Les blessures se referment presque aussitôt, chaque coup porte une force immense, et l'épuisement est réduit au minimum. Réservé aux médecins.",
            chakra_cost = 0,
            cooldown = 195,
            duration = 48,
            soin_pv_activation = 1.0,
            soin_chakra_activation = 0.8,
            regen_pv_par_seconde = 0.15,
            damage_bonus_physical = 0.8,
            damage_bonus_jutsu = 0.38,
            epuisement_duree = 15,
            epuisement_chakra_par_seconde = 0.025,
        },
    },
    -- Rendu, sons et gestes : hors du panel d'equilibrage.
    interne = {
        anim = "ark_sacrifice_cast",             -- paumes jointes
        verrou_geste = 0.9,                      -- s d'animation verrouillée au lancer
        delai_eclat = 0.45,                      -- s : charge du losange avant l'éclat (= rendu)
        intervalle_regen = 0.5,
        son_signe = "slayn/arkaia/arkaia_x/fast_mudra.wav",
        son_eclat = "slayn/arkaia/arkaia_miscellaneous/chakra1.wav",
        son_soin = "slayn/arkaia/arkaia_medical/heal_1.wav",
        son_fin = "slayn/arkaia/arkaia_sfx_sounds/souffle4.wav",
    },
}

-- ─────────────────────────────────────────────────────────────────────────
-- TAIYŌGAN : la pupille du soleil (ticket #108). Bascule, 4 étapes : éveil, rayons solaires, couronne
-- lumineuse, soleil éternel. Vitesse, esquive (buffs.dodge en %, lue par sv_damage), dégâts physiques ;
-- étape 4 : [E] fait naître puis lance des soleils (dégâts de zone + brûlure).
-- Logique : autorun/sub_taiyogan.lua ; rendu : subjutsu/cl_taiyogan_fx.lua ; soleil : ent_ark_taiyogan_soleil.
-- ─────────────────────────────────────────────────────────────────────────
-- SHŌTON : TEMPÊTE DE CRISTAL — technique personnalisée RÉSERVÉE (11/11/2026, Slayn). Elle était dans l'arbre
-- du Shōton (sh_kekkei_genkai_config.lua), donc visible et apprenable par tout porteur du KG. Elle est cachée
-- (hidden : invisible tant qu'on ne l'a pas), sans parchemin, et donnée au seul joueur à qui elle appartient
-- (Kiori Fuma #6661). Mêmes valeurs qu'avant ; le lancer est dans ark_kekkei_genkai/lua/autorun/server/
-- shoton_tempete.lua (ent_shoton_tempete).
SUB_JUTSU_TREE["sub_shoton_tempete"] = {
    hidden = true,
    -- PARCHEMIN (Slayn, 03/12/2026 : « quand on crée une technique, il faut aussi créer les parchemins en lien avec cette technique, pour que l'utilisateur puisse la transmettre ») : toujours cachée de l'arbre, mais obtenable par parchemin (force_scroll). Le staff remet le rouleau (hub, Parchemins › À assigner).
    force_scroll = true,
    name = "Shōton : Tempête de Cristal",
    rank = "A",
    max_level = 1,
    skill_point_cost = 2,
    category = "Shōton",
    icon = "ark_kg_hd/shoton_tempete",
    levels = {
        [1] = { description = "Invoque un vortex de cristal violet au sol. Il aspire les ennemis, fait pleuvoir des fragments qui les font saigner et les ralentissent, puis explose et les repousse.\n[PvP] Contrôle de zone : aspiration forte, saignement 15 % des PV max, explosion finale.", chakra_cost = 90, cooldown = 44, duration = 11, radius = 250, range = 800, damage = 85, impact_rate = 2, explosion_damage = 200, bleed_pct = 0.15, bleed_duration = 5, bleed_tick_rate = 1, slow_mult = 0.6, pull_speed = 320, knockback_power = 900, knockback_up = 320 },
    }
}

SUB_JUTSU_TREE["sub_taiyogan"] = {
    -- PUPILLE / dojutsu : jamais de parchemin (decision Slayn 01/08/2026)
    no_scroll = true,
    name = "Taiyōgan",
    rank = "S",
    max_level = 4,
    skill_point_cost = 1,
    category = "Dojutsu",
    icon = "ark_sub_hd/sub_taiyogan",
    levels = {
        [1] = { description = "Éveil : l'iris s'embrase d'or. Vous courez plus vite, esquivez mieux et frappez plus fort au corps-à-corps ; le chakra s'écoule tant que la pupille est ouverte.",
                chakra_cost = 10, cooldown = 8, chakra_per_second = 2,
                buffs = { speed_bonus = 30, dodge = 8, dmg_physical = 12 } },
        [2] = { description = "Rayons solaires : la lumière perce l'iris. Plus vif, plus insaisissable, plus fort.",
                chakra_cost = 12, cooldown = 8, chakra_per_second = 3,
                buffs = { speed_bonus = 45, dodge = 12, dmg_physical = 18 } },
        [3] = { description = "Couronne lumineuse : une couronne d'or entoure la pupille. Le corps suit l'œil.",
                chakra_cost = 14, cooldown = 8, chakra_per_second = 4,
                buffs = { speed_bonus = 60, dodge = 16, dmg_physical = 25 } },
        [4] = { description = "Soleil éternel : l'œil devient un soleil. [E] fait naître des soleils autour de vous ; [E] encore les lance un par un : chacun éclate à l'impact et brûle ceux qu'il touche.",
                chakra_cost = 16, cooldown = 8, chakra_per_second = 5,
                buffs = { speed_bonus = 80, dodge = 22, dmg_physical = 35 },
                soleils_nombre = 3, soleils_duree = 15, soleils_cooldown = 35,
                soleil_degats = 160, soleil_rayon = 130, soleil_vitesse = 1500,
                brulure_duree = 4, brulure_tick = 1, brulure_degats = 16 },
    },
    -- Sons : hors du panel d'equilibrage.
    interne = {
        son_ouverture = "slayn/arkaia/arkaia_miscellaneous/chakra1.wav",
        son_soleils = "slayn/arkaia/arkaia_sfx_sounds/souffle4.wav",
        son_lancer = "ark_sound/uchiha/arkaia_whoosh_02.wav",
        son_impact = "slayn/arkaia/arkaia_sfx/kunai_explosion.wav",
    },
}

-- ─────────────────────────────────────────────────────────────────────────
-- KATON : DRAGON DE FEU (demande d'un joueur relayee par Slayn, refait le 23/11/2026). Le lanceur, s'il maitrise
-- le Katon, fait jaillir du sol derriere lui un immense dragon de feu verrouille sur la cible devant lui : degats +
-- etourdissement a l'impact, sur la cible ET tout le monde dans `impact_rayon` autour (26/11 : `impact_degats_zone`
-- x les degats pour eux), puis un tourbillon de feu a ses pieds qui attire vers son centre et brule (brulure
-- repartie sur 6 s : burn_damage_per_tick = total / 6). Sub-jutsu normal : aucune logique de parchemin.
-- Logique : autorun/sub_katon_ryu.lua ; entites ent_ark_katon_ryu (le dragon) et ent_ark_katon_tourbillon ;
-- rendu du corps : subjutsu/cl_katon_ryu.lua.
-- ─────────────────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_katon_ryu"] = {
    -- `nature` : gemme elementaire Katon ; le lancer exige aussi de maitriser le Katon (autorun/sub_katon_ryu.lua)
    nature = "Katon",
    name = "Katon : Dragon de Feu",
    rank = "B",
    prereq_grade = "chunin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Ninjutsu",
    icon = "ark_sub_hd/sub_katon_ryu",
    levels = {
        [1] = { description = "Un immense dragon de feu jaillit du sol derriere vous, se courbe au-dessus de vous et fond sur la cible devant vous (verrouillage) : en s'ecrasant, il frappe et etourdit tout le monde autour de l'impact, puis un tourbillon de feu s'ouvre aux pieds de la cible, attire vers son centre et brule ceux qu'il prend.",
                chakra_cost = 80, cooldown = 80, damage = 300, stun_duration = 1.5,
                range = 1800, ProjectileSpeed = 1500, impact_rayon = 400, impact_degats_zone = 0.5,
                radius = 220, duration = 6, attraction_force = 240,
                burn_duration = 6, burn_tick_rate = 1, burn_damage_per_tick = 17 },
        [2] = { description = "Un immense dragon de feu jaillit du sol derriere vous, se courbe au-dessus de vous et fond sur la cible devant vous (verrouillage) : en s'ecrasant, il frappe et etourdit tout le monde autour de l'impact, puis un tourbillon de feu s'ouvre aux pieds de la cible, attire vers son centre et brule ceux qu'il prend.",
                chakra_cost = 100, cooldown = 70, damage = 350, stun_duration = 2.0,
                range = 1800, ProjectileSpeed = 1500, impact_rayon = 400, impact_degats_zone = 0.5,
                radius = 220, duration = 6, attraction_force = 240,
                burn_duration = 6, burn_tick_rate = 1, burn_damage_per_tick = 25 },
        [3] = { description = "Un immense dragon de feu jaillit du sol derriere vous, se courbe au-dessus de vous et fond sur la cible devant vous (verrouillage) : en s'ecrasant, il frappe et etourdit tout le monde autour de l'impact, puis un tourbillon de feu s'ouvre aux pieds de la cible, attire vers son centre et brule ceux qu'il prend.",
                chakra_cost = 120, cooldown = 60, damage = 400, stun_duration = 2.25,
                range = 1800, ProjectileSpeed = 1500, impact_rayon = 400, impact_degats_zone = 0.5,
                radius = 220, duration = 6, attraction_force = 240,
                burn_duration = 6, burn_tick_rate = 1, burn_damage_per_tick = 33 },
        [4] = { description = "Un immense dragon de feu jaillit du sol derriere vous, se courbe au-dessus de vous et fond sur la cible devant vous (verrouillage) : en s'ecrasant, il frappe et etourdit tout le monde autour de l'impact, puis un tourbillon de feu s'ouvre aux pieds de la cible, attire vers son centre et brule ceux qu'il prend.",
                chakra_cost = 140, cooldown = 55, damage = 450, stun_duration = 2.5,
                range = 1800, ProjectileSpeed = 1500, impact_rayon = 400, impact_degats_zone = 0.5,
                radius = 220, duration = 6, attraction_force = 240,
                burn_duration = 6, burn_tick_rate = 1, burn_damage_per_tick = 42 },
        [5] = { description = "Un immense dragon de feu jaillit du sol derriere vous, se courbe au-dessus de vous et fond sur la cible devant vous (verrouillage) : en s'ecrasant, il frappe et etourdit tout le monde autour de l'impact, puis un tourbillon de feu s'ouvre aux pieds de la cible, attire vers son centre et brule ceux qu'il prend.",
                chakra_cost = 150, cooldown = 50, damage = 500, stun_duration = 3.0,
                range = 1800, ProjectileSpeed = 1500, impact_rayon = 400, impact_degats_zone = 0.5,
                radius = 220, duration = 6, attraction_force = 240,
                burn_duration = 6, burn_tick_rate = 1, burn_damage_per_tick = 50 },
    },
    -- hors du panel d'equilibrage : choregraphie et sons
    interne = {
        recul = 270,              -- il sort du sol a cette distance derriere le lanceur
        hauteur = 560,            -- hauteur de sa tete au sommet de la sortie
        sortie_duree = 0.9,       -- il jaillit du sol
        dresse_duree = 0.75,      -- il se courbe au-dessus du lanceur vers la cible
        dresse_haut = 260,        -- hauteur du point de controle de la courbe au-dessus du sommet
        dresse_avance = 220,      -- fin de la courbe : en avant du lanceur
        virage = 2.8,             -- rad/s : virage maximal vers la cible pendant la charge (renforce pres du but)
        rayon_visee = 110,        -- verrouillage : la ligne du viseur passe a moins de 110 u du corps de la cible
        cone_visee = 10,          -- ... ou son centre est a moins de 10 degres du viseur
        son_sortie = "slayn/arkaia/arkaia_katon_ryu/sortie.wav",
        son_rugissement = "slayn/arkaia/arkaia_katon_ryu/rugissement.wav",
        son_vol = "slayn/arkaia/arkaia_katon_ryu/vol.wav",
        son_impact = "slayn/arkaia/arkaia_katon_ryu/impact.wav",
        son_tourbillon = "slayn/arkaia/arkaia_katon_ryu/tourbillon.wav",
    },
}

-- ─────────────────────────────────────────────────────────────────────────
-- INKŪTON : SHŌMEI MASSATSU (証明抹殺, l'Effacement du Nom) — technique RÉSERVÉE (Tosen Shen, 23/11/2026).
-- Cachée, sans parchemin, donnée par le staff au seul joueur à qui elle appartient (comme la Tempête de Cristal).
-- Tant qu'il la possède, chaque coup qu'il porte (jutsu, arme, poing, projectile : tout ce que le jeu lui attribue)
-- et chaque tick de ses techniques (brûlure, zone) inscrit une marque d'encre sur la cible (30 s chacune, 50 au
-- plus). Il voit le compte en regardant la cible. Lancée (recharge 90 s), la technique efface la cible visée : un
-- pinceau d'encre géant raye la moitié de son nom d'un trait, les marques implosent en piques d'encre (dégâts par
-- marque) et des mains d'encre l'agrippent (2 % de ralenti par marque, 70 % au plus, 5 s). À 50 marques, le sceau
-- se déclenche seul, même en recharge. Logique : autorun/sub_inkuton_shomei.lua ; rendu : subjutsu/cl_inkuton_shomei.lua.
-- ─────────────────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_inkuton_shomei"] = {
    hidden = true,
    -- PARCHEMIN (Slayn, 03/12/2026 : « quand on crée une technique, il faut aussi créer les parchemins en lien avec cette technique, pour que l'utilisateur puisse la transmettre ») : toujours cachée de l'arbre, mais obtenable par parchemin (force_scroll). Le staff remet le rouleau (hub, Parchemins › À assigner).
    force_scroll = true,
    name = "Inkūton : Shōmei Massatsu",
    rank = "S",
    max_level = 1,
    skill_point_cost = 2,
    category = "Inkūton",
    icon = "ark_kg_hd/inkuton_shomei",
    levels = {
        [1] = { description = "Chaque hit de votre compteur de hits (coups, techniques, ticks de brûlure et de zone) inscrit une marque d'encre sur sa cible (30 s chacune, 50 au plus, plusieurs cibles à la fois) ; vous voyez leur nombre en la regardant. Lancée, la technique efface la cible visée : un pinceau d'encre géant raye son nom, les marques implosent en piques d'encre qui la transpercent et des mains d'encre lui agrippent les pieds. À 50 marques, le sceau se déclenche seul, même en recharge.\n[PvP] Dégâts par marque consommée, ralentissement de 2 % par marque (70 % au plus) pendant 5 s.",
                chakra_cost = 120, cooldown = 90, range = 2500,
                marques_max = 50, marque_duree = 30,
                degats_par_marque = 30,
                ralenti_par_marque = 0.02, ralenti_max = 0.7, ralenti_duree = 5 },
    },
    -- hors du panel d'equilibrage : choregraphie et sons
    interne = {
        impact = 1.55,            -- s entre le declenchement et l'implosion des marques en piques (degats + ralenti)
        cone = 25,                -- degres : cone de visee pour designer la cible marquee
        son_marque_1 = "slayn/arkaia/arkaia_inkuton_shomei/marque_1.wav",
        son_marque_2 = "slayn/arkaia/arkaia_inkuton_shomei/marque_2.wav",
        son_marque_3 = "slayn/arkaia/arkaia_inkuton_shomei/marque_3.wav",
        son_sceau = "slayn/arkaia/arkaia_inkuton_shomei/sceau.wav",
        son_pinceau = "slayn/arkaia/arkaia_inkuton_shomei/pinceau.wav",
        son_effacement = "slayn/arkaia/arkaia_inkuton_shomei/effacement.wav",
        son_encre = "slayn/arkaia/arkaia_inkuton_shomei/encre.wav",
        son_piques = "slayn/arkaia/arkaia_inkuton_shomei/piques.wav",
        son_mains = "slayn/arkaia/arkaia_inkuton_shomei/mains.wav",
    },
}

-- ─────────────────────────────────────────────────────────────────────────
-- INKŪTON : MEIYUN & MEIYIN — les Enfants d'Encre (Tosen Shen, technique réservée, liée à Enketsu)
-- Les deux créatures ailées de son arme sont ses enfants. UN SEUL SORT À DEUX MODES (retours du joueur, 25/11) : le
-- clic molette, Enketsu en main, choisit l'enfant. Une seule manifestation à la fois, relancer la rappelle. L'enfant
-- quitte l'arme, vole au-dessus de la zone, se gorge d'encre, éclôt en géant : Meiyun (noir) aspire les ennemis, les
-- blesse et scelle les jutsus de qui arrive au centre ; Meiyin (blanche) soigne ses alliés (son escouade ; son camp
-- avec lui autour du convoi) et Tosen (moins), et tient les ennemis dehors. Enfant sorti : Enketsu n'a plus qu'une
-- lame (coups ×0,5). Il faut porter Enketsu.
-- Logique : autorun/sub_inkuton_enfants.lua ; rendu : subjutsu/cl_inkuton_enfants.lua.
-- `sub_inkuton_meiyin` = l'ancienne 2e touche : elle lance le même sort (gardée pour qui l'a déjà).
-- ─────────────────────────────────────────────────────────────────────────
local ENFANTS_INTERNE = {
    eclosion = 1.7,           -- s entre le lancer et l'éclosion (la zone agit ensuite pendant `duree`) ; 2,6 avant
    retour = 1.0,             -- s : l'enfant rapetisse et revient sur l'arme
    hauteur_yun = 170,        -- u : hauteur du géant (sa gueule pour Meiyun, son corps pour Meiyin) au-dessus du centre :
    hauteur_yin = 200,        --     bas, pour rester dans la vue de Tosen et sous les ramures et les toits (Kiri)
    echelle_yun = 21,         -- taille du géant (la créature de l'arme est à 1,2 ; maquette : 22)
    echelle_yin = 20,
    geste = "ark_futon_barrier",
    geste_vitesse = 1.5,      -- le geste du lancer, accéléré (retour du joueur)
    prise = 0.3,              -- part de l'écart de vitesse rattrapée à chaque tick (aspiration, barrière)
    sceau_rayon = 120,        -- u : Meiyun claque des dents sur qui arrive à moins de ça du centre
    sceau_rearme = 2.0,       -- s : après un sceau, avant que la même cible puisse être rescellée
    lame_seule = 0.5,         -- coups d'Enketsu pendant qu'un enfant est sorti (il emporte une lame)
    son_sortie = "slayn/arkaia/arkaia_inkuton_enfants/sortie.wav",
    son_gorge = "slayn/arkaia/arkaia_inkuton_enfants/gorge.wav",
    son_retour = "slayn/arkaia/arkaia_inkuton_enfants/retour.wav",
    son_eclosion_yun = "slayn/arkaia/arkaia_inkuton_enfants/eclosion_yun.wav",
    son_boucle_yun = "slayn/arkaia/arkaia_inkuton_enfants/aspiration.wav",
    son_claque = "slayn/arkaia/arkaia_inkuton_enfants/claque.wav",
    son_tick = "slayn/arkaia/arkaia_inkuton_enfants/tache.wav",
    son_eclosion_yin = "slayn/arkaia/arkaia_inkuton_enfants/eclosion_yin.wav",
    son_boucle_yin = "slayn/arkaia/arkaia_inkuton_enfants/abri.wav",
    son_soin = "slayn/arkaia/arkaia_inkuton_enfants/soin.wav",
    son_repousse = "slayn/arkaia/arkaia_inkuton_enfants/repousse.wav",
    son_mode = "slayn/arkaia/arkaia_inkuton_shomei/pinceau.wav",
}
local ENFANTS_NIVEAU = {
    description = "Les Enfants d'Encre. L'un des deux enfants de votre arme Enketsu la quitte, se gorge d'encre et éclôt en géant devant vous. Clic molette (Enketsu en main) : choisir l'enfant.\n• Meiyun, l'enfant noir : sa gueule aspire les ennemis vers le centre de sa zone et les blesse tant qu'ils y restent ; celui qui arrive au centre, il lui claque des dents dessus et scelle ses jutsus quelques secondes (ni le corps-à-corps ni le taijutsu).\n• Meiyin, l'enfant blanche : ses ailes abritent vos alliés (votre escouade ; votre camp avec vous autour du convoi), qu'elle soigne régulièrement, vous aussi (moins), et tiennent les ennemis hors de sa zone.\nUn seul enfant à la fois ; relancez pour le rappeler. Tant qu'il est sorti, Enketsu n'a plus qu'une lame : vos coups font moitié moins de dégâts. Il faut porter Enketsu.\n[PvP] Aucun étourdissement : le seul contrôle est le sceau des jutsus.",
    chakra_cost = 150, cooldown = 75, duree = 10, tick = 0.5,
    -- Meiyun
    rayon_yun = 450, distance_yun = 380, degats_tick = 25, attraction = 480, sceau_duree = 2.5,
    -- Meiyin
    rayon_yin = 380, distance_yin = 220, soin_tick = 35, soin_lanceur = 20, repulsion = 700,
}
local function EnfantsEntree(cle, nom, parchemin)
    local niveau = {}
    for k, v in pairs(ENFANTS_NIVEAU) do niveau[k] = v end
    local interne = {}
    for k, v in pairs(ENFANTS_INTERNE) do interne[k] = v end
    SUB_JUTSU_TREE[cle] = {
        -- parchemin = vrai : cachee de l arbre mais obtenable par parchemin (Slayn 03/12/2026) ;
        -- sinon (Meiyin, l ancienne 2e touche) : aucun parchemin, celui de Meiyun suffit.
        no_scroll = not parchemin or nil,
        force_scroll = parchemin or nil,
        hidden = true,
        name = nom,
        rank = "S",
        max_level = 1,
        skill_point_cost = 2,
        category = "Inkūton",
        icon = "ark_kg_hd/inkuton_enfants",
        levels = { [1] = niveau },
        interne = interne,
    }
end
EnfantsEntree("sub_inkuton_meiyun", "Inkūton : Meiyun & Meiyin", true)
EnfantsEntree("sub_inkuton_meiyin", "Inkūton : Meiyun & Meiyin (2e touche)")

-- ─────────────────────────────────────────────────────────────────────────
-- HIJUTSU ABURAME : LE CALVAIRE DES KIKAICHŪ — genjutsu du clan Aburame (demande de Slayn, 24/11/2026).
-- Caché, sans parchemin, donné par le staff à un Aburame (clan requis). La cible visée plonge quelques secondes dans
-- une illusion : sous un ciel rouge sang envahi d'insectes, elle se voit attachée à une croix et des copies du
-- lanceur faites d'insectes l'y clouent de leurs lances (le Tsukuyomi d'Itachi, en kikaichū). Seule la victime la
-- voit ; les autres la voient figée, un essaim autour de la tête. À la sortie : dégâts et ralentissement.
-- Logique : autorun/sub_aburame_calvaire.lua ; rendu : subjutsu/cl_aburame_calvaire.lua.
-- ─────────────────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_aburame_calvaire"] = {
    hidden = true,
    -- PARCHEMIN (Slayn, 03/12/2026 : « quand on crée une technique, il faut aussi créer les parchemins en lien avec cette technique, pour que l'utilisateur puisse la transmettre ») : toujours cachée de l'arbre, mais obtenable par parchemin (force_scroll). Le staff remet le rouleau (hub, Parchemins › À assigner).
    force_scroll = true,
    name = "Hijutsu Aburame : Calvaire des Kikaichū",
    -- rang B = grade Kakunin (Slayn 24/11/2026 : technique faite pour Shiki Aburame, Kakunin ; en S le hub la
    -- reservait aux Jonin)
    rank = "B",
    max_level = 1,
    skill_point_cost = 2,
    category = "Aburame",
    clan = "Aburame",
    icon = "ark_sub_hd/sub_aburame_calvaire",
    levels = {
        [1] = { description = "Vous plongez la cible visée dans un genjutsu de vos kikaichū : sous un ciel rouge sang envahi d'insectes, elle se voit attachée à une croix et vos doubles d'insectes l'y clouent de leurs lances. Elle ne peut rien faire tant qu'elle y est ; à son réveil, son corps croit avoir été transpercé et sa tête tourne encore quelques secondes.\n[PvP] Étourdie pendant l'illusion, encore étourdie au réveil, puis dégâts et ralentissement.",
                chakra_cost = 150, cooldown = 75, range = 1500,
                cone = 12,        -- degres : cone de visee quand le viseur ne touche personne
                illusion_duree = 2.6, illusion_degats = 220,
                -- 02/12/2026 (Slayn : « on doit être étourdi quelques secondes après être sorti du genjutsu ») : un
                -- vrai etourdissement apres l'image, compte dans le budget d'enchainement
                reveil_etourdi = 2.5,
                illusion_ralenti = 0.35, illusion_ralenti_duree = 3 },
    },
    -- hors du panel d'equilibrage : choregraphie et sons
    interne = {
        geste = "arkaia_06_insect_a_p0011_v00_c00_atkuniqueact01",
        son_debut = "slayn/arkaia/arkaia_ermite_01/aburame_commun/essaim_3.wav",
        son_boucle = "slayn/arkaia/arkaia_ermite_01/aburame_commun/boucle_essaim.wav",
        son_rafale = "slayn/arkaia/arkaia_ermite_01/aburame_commun/rafale_2.wav",
        son_morsure = "slayn/arkaia/arkaia_ermite_01/aburame_commun/morsure.wav",
        son_ailes = "slayn/arkaia/arkaia_ermite_01/aburame_commun/ailes_2.wav",
    },
}

-- ─────────────────────────────────────────────────────────────────────────
-- INKŪTON : BOKUSHIPPŪ (墨疾風) — le Vent d'Encre (Shinryu Chinoike, technique réservée)
-- Lancée comme la Ruée Éclair : couvert d'encre, il fond sur l'ennemi visé et le frappe d'un seul coup de
-- pinceau (dégâts à lui seul ; l'encre l'enferme : étourdi), puis l'encre se répand d'elle-même depuis
-- l'ennemi avant de le relâcher : zone de silence (une fois par ennemi) et d'aveuglement (l'encre couvre
-- l'écran tant qu'on y reste). Logique : autorun/sub_inkuton_bokushippu.lua ;
-- rendu : subjutsu/cl_inkuton_bokushippu.lua.
-- ─────────────────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_inkuton_bokushippu"] = {
    hidden = true,
    -- PARCHEMIN (Slayn, 03/12/2026 : « quand on crée une technique, il faut aussi créer les parchemins en lien avec cette technique, pour que l'utilisateur puisse la transmettre ») : toujours cachée de l'arbre, mais obtenable par parchemin (force_scroll). Le staff remet le rouleau (hub, Parchemins › À assigner).
    force_scroll = true,
    name = "Inkūton : Bokushippū",
    rank = "S",
    max_level = 1,
    skill_point_cost = 2,
    category = "Inkūton",
    icon = "ark_kg_hd/inkuton_bokushippu",
    levels = {
        [1] = { description = "Le Vent d'Encre. Couvert d'encre, vous fondez sur l'ennemi visé, comme la Ruée Éclair, et le frappez d'un seul coup de pinceau : l'encre l'enferme et l'étourdit. Avant de le relâcher, l'encre se répand de lui sur le sol : les ennemis qui s'y trouvent ou y entrent sont réduits au silence, et l'encre leur couvre la vue tant qu'ils y restent. Vous et vos alliés n'êtes pas touchés.\n[PvP] Dégâts à la seule cible de la ruée ; silence une fois par ennemi ; aucun dégât de zone.",
                -- portee 750 (600 avant, +25 % : retour de xwq le 28/11 ; aucun reglage du panel en prod)
                chakra_cost = 350, cooldown = 45, portee = 750, degats = 550, stun = 3,
                zone_delai = 2.5, zone_rayon = 525, zone_duree = 8, silence = 3, aveugle_apres = 1,
                aveugle_opacite = 0.85 },
    },
    -- hors du panel d'equilibrage : choregraphie et sons
    interne = {
        elan = 0.3,               -- s : il se couvre d'encre avant de fondre sur la cible
        coup = 0.55,              -- s apres l'arrivee : le coup de pinceau porte (cale sur le geste, au banc)
        geste_elan = "ark_melee_rush_start",
        -- un seul coup, pinceau et parchemin : bond et grand coup de haut en bas ; on saute la mise en garde
        -- (debut = part du geste sautee) et on l'accelere
        geste_coup = "arkaia_m_attack_ssp_brushscroll_cmb_04", geste_coup_debut = 0.25, geste_coup_vitesse = 1.25,
        pinceau = "models/slayn/arkaia/arkaia_inkuton_pinceau/arkaia_inkuton_pinceau.mdl",   -- celui de Shomei
        -- sons DEJA en jeu (article 8) : l'Inkuton d'origine, le pinceau de Shomei, le dash de Karatachi ;
        -- <cle>_2 = seconde couche jouee en meme temps (<cle>_2_vol)
        son_elan = "slayn/arkaia/arkaia_inkuton/inkuton_start_all.wav",
        son_ruee = "slayn/arkaia/arkaia_karatachi/dash.wav",
        son_ruee_2 = "slayn/arkaia/arkaia_inkuton/inkuton_03_dispawn_02.wav", son_ruee_2_vol = 0.85,
        son_coup = "slayn/arkaia/arkaia_inkuton_shomei/pinceau.wav",
        son_impact = "slayn/arkaia/arkaia_inkuton/inkuton_02_block.wav",
        son_impact_2 = "slayn/arkaia/arkaia_inkuton_shomei/mains.wav", son_impact_2_vol = 0.8,
        son_brise = "slayn/arkaia/arkaia_inkuton/inkuton_02_dispawn.wav",
        son_brise_2 = "slayn/arkaia/arkaia_ab_battle/water_splash_01.wav", son_brise_2_vol = 0.5,
        son_liberation = "slayn/arkaia/arkaia_inkuton/inkuton_01_impact.wav",
        son_liberation_2 = "slayn/arkaia/arkaia_ab_battle/water_splash_01.wav", son_liberation_2_vol = 0.6,
        son_zone = "slayn/arkaia/arkaia_inkuton/inkuton_splash.wav",
        son_aveugle = "slayn/arkaia/arkaia_inkuton/inkuton_splash.wav",
    },
}

-- ─────────────────────────────────────────────────────────────────────────
-- GENJUTSU : LE MIRAGE DU DIEU SOLAIRE (commande boutique du 25/11/2026, Mangetsu Hinode ; cousin des soleils de
-- la hache Rita). Le regard du lanceur plonge la cible visee dans une illusion : un soleil colossal en or se leve
-- au-dessus d'elle, la lumiere avale le monde, le lanceur n'est plus qu'une silhouette lumineuse repetee tout autour
-- d'elle. Etourdie pendant l'illusion, brulee au reveil, puis desorientee (ARK_CC « vertige » : marche de travers,
-- visee qui derive, ralentissement, mirages qui restent). Technique cachee sans parchemin, donnee par le staff.
-- Logique : autorun/sub_mirage_solaire.lua ; rendu : subjutsu/cl_mirage_solaire.lua.
-- ─────────────────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_mirage_solaire"] = {
    hidden = true,
    -- PARCHEMIN (Slayn, 03/12/2026 : « quand on crée une technique, il faut aussi créer les parchemins en lien avec cette technique, pour que l'utilisateur puisse la transmettre ») : toujours cachée de l'arbre, mais obtenable par parchemin (force_scroll). Le staff remet le rouleau (hub, Parchemins › À assigner).
    force_scroll = true,
    name = "Genjutsu : Mirage du Dieu Solaire",
    rank = "S",
    max_level = 1,
    skill_point_cost = 2,
    category = "Genjutsu",
    icon = "ark_sub_hd/sub_mirage_solaire",
    levels = {
        [1] = { description = "Vous concentrez votre chakra solaire dans votre regard : la cible visée plonge dans une illusion où un soleil colossal se lève au-dessus d'elle et où la lumière avale le monde. De vous, elle ne voit plus qu'une silhouette lumineuse, répétée tout autour d'elle. Étourdie le temps de l'illusion, elle se réveille brûlée par la chaleur, puis reste désorientée : ses pas partent de travers, sa visée dérive et vos mirages l'entourent encore.\n[PvP] Étourdissement, dégâts au réveil, puis désorientation et ralentissement.",
                chakra_cost = 160, cooldown = 80, range = 1500, cone = 14,
                mirage_duree = 2.5, chaleur_degats = 250,
                vertige_duree = 4.5, vertige_ralenti = 0.2, vertige_derive_marche = 35, vertige_derive_visee = 22,
                mirages = 3 },
    },
    -- hors du panel d'equilibrage : geste et sons, tous DEJA en jeu (article 8)
    interne = {
        geste = "ark_jutsus_mudras",
        son_regard = "slayn/arkaia/arkaia_jutsu_uchiha/uchiha2.wav",     -- le regard s'allume (tous, au lanceur)
        son_lumiere = "slayn/arkaia/arkaia_rita/soleil_charge.wav",      -- la lumiere monte (la cible seule)
        son_soleil = "slayn/arkaia/arkaia_rita/soleil_boucle.wav",       -- le soleil colossal (la cible seule)
        son_eveil = "slayn/arkaia/arkaia_rita/liberation.wav",           -- le reveil (la cible seule)
    },
}

-- ─────────────────────────────────────────────────────────────────────────
-- INUZUKA : CONTRAINTE INFINIE — technique personnalisée RÉSERVÉE (commande boutique du 02/12/2026, perso « Numéro 3 »).
-- Cachée (donnée par le staff au seul joueur qui l'a commandée), avec son parchemin au catalogue (force_scroll : règle
-- de Slayn du 03/12, une technique livrée a son parchemin). Le lanceur tombe à genoux, son corps se tord et MUTE
-- (Slayn 04/12 : pas de loup-garou, une mini-mutation à la Jûgo) : le sceau « 3 » s'allume dans son dos, des veines de
-- chakra parcourent son corps, la moitié gauche de son visage noircit en blocs (07/12, R00GH : la peau de Jûgo), son
-- œil gauche devient violet, des griffes de chakra sortent de ses doigts, et il se
-- déplace en bête (anims de Nezuko, clés loco_*, branche dans ark_anims/sh_movement_anims.lua). Pendant la
-- forme : clic gauche = griffes vampiriques (vol de vie qui monte quand sa vie baisse : passif « Instinct du
-- prédateur »), relancer la technique = PRÉDATION INFINIE (bond : la cible touchée est plaquée au sol, déchirée par des
-- griffes et des morsures qui lui arrachent sa vie, puis explosion écarlate), maintenir E = fin de la mutation.
-- Toutes les valeurs ci-dessous sont au panel d'équilibrage (clés ci_*). Logique : autorun/sub_inuzuka_contrainte_infinie.lua ;
-- rendu : subjutsu/cl_inuzuka_contrainte_infinie.lua ; matériaux : materials/slayn/arkaia/arkaia_contrainte_infinie/.
SUB_JUTSU_TREE["sub_inuzuka_contrainte_infinie"] = {
    hidden = true,
    force_scroll = true,
    name = "Contrainte Infinie",
    rank = "S",
    max_level = 5,
    skill_point_cost = 0,
    category = "Taijutsu",
    clan = "Inuzuka",
    icon = "ark_sub_hd/sub_inuzuka_contrainte_infinie",
    levels = {
        [1] = {
            description = "« Ton sang sera le remède à ma faim. » Tu tombes à genoux, ton corps se tord et la bête s'éveille en toi : le sceau « 3 » s'allume dans ton dos, son chakra parcourt ton corps, la moitié de ton visage noircit, ton œil devient violet et des griffes de chakra sortent de tes doigts. Tu te déplaces en bête, plus rapide ; chaque griffe vole la vie. Clic gauche : griffes vampiriques (plus ta vie est basse, plus elles soignent). Relance la technique : Prédation infinie, un bond qui plaque la première cible au sol, l'immobilise et lui arrache sa vie à coups de griffes et de crocs, jusqu'à une explosion écarlate. Maintiens E pour apaiser la bête.",
            chakra_cost = 250,
            cooldown = 300,
            ci_duree = 90,
            ci_vitesse = 0.15,
            ci_anti_cc = 0,
            ci_m1_degats = 60,
            ci_m1_cadence = 0.5,
            ci_m1_portee = 130,
            ci_vol_m1 = 0.25,
            ci_vol_m1_mi = 0.35,
            ci_vol_m1_bas = 0.5,
            ci_bond_recharge = 30,
            ci_bond_portee = 650,
            ci_impact_degats = 100,
            ci_tics = 10,
            ci_tic_degats = 50,
            ci_prise_duree = 2.5,
            ci_vol_bond = 0.6,
            ci_bond_soin_rate = 0,
        },
    },
    -- hors du panel : choregraphie (s), gestes du personnage (ARK_ANIM), sons (deja en jeu : articles 5 et 8), seuils
    interne = {
        t_eveil = 3.0,            -- la mutation : le lanceur est fige (a genoux, convulsions, il se redresse et rugit)
        t_convulsion = 0.45,      -- les convulsions commencent (et les marques partent du sceau)
        t_marques = 0.45,         -- debut de la marche des marques sur le corps (client)
        marques_vitesse = 1.0,    -- etirement de la marche des marques (1 = 0,72 s du sceau a la main)
        t_geste_rugir = 1.4,      -- il se redresse, posture de bete
        t_rugit = 1.7,            -- le rugissement (onde, secousse, titre, l'oeil s'allume juste avant)
        seuil_mi = 0.5,           -- passif : sous 50 % de vie, vol de vie ci_vol_m1_mi
        seuil_bas = 0.25,         -- sous 25 %, ci_vol_m1_bas (yeux rouges, coeur audible)
        m1_contact = { 0.2, 0.2, 0.32 },   -- instant du coup dans chaque geste (s)
        m1_reprise = 1.4,         -- le combo revient au 1er coup apres ce silence (s)
        m1_largeur = 80,          -- demi-largeur de la zone des griffes (u)
        bond_prep = 0.35,         -- le loup se ramasse avant de bondir (s)
        bond_duree = 0.5,         -- duree du vol a pleine portee (s)
        bond_rayon = 72,          -- rayon de capture autour du loup en vol (u, a l'horizontale : cylindre)
        bond_cone = 35,           -- (09/12) le bond se verrouille sur la cible la plus proche du viseur dans ce cone (deg)
        bond_suivi = 1.3,         -- (09/12) il la suit tant qu'elle reste a portee x ce facteur (0 = jamais)
        prise_recul = 0.75,       -- dernier arrachement puis le loup se redresse (s)
        rate_reprise = 0.45,      -- reception d'un bond rate (s)
        sortie_maintien = 0.8,    -- maintenir E (s) pour reprendre forme humaine
        -- (04/12, Slayn : « tout le long de cette transformation, un vrai animal ») la BETE : attente, marche, course,
        -- sprint, saut, chute et bond pris dans les animations de Nezuko (lues par ark_anims/sh_movement_anims.lua ;
        -- revue au banc n1 du 04/12) ; l'eveil se fait accroupi, voute
        loco_eveil = "arkaia_06_nezuko_a_p0002_v00_c00_basetired01_1",
        loco_attente = "arkaia_06_nezuko_a_p0002_v00_c00_splbktready01_1",
        loco_marche = "arkaia_06_nezuko_a_p0002_v00_c00_baseguard01_advancing",
        loco_course = "arkaia_06_nezuko_a_p0002_v00_c00_baserun01_1",
        loco_sprint = "arkaia_06_nezuko_a_p0002_v00_c00_basedashf01_1",
        loco_saut = "arkaia_06_nezuko_a_p0002_v00_c00_basejump01_1",
        loco_chute = "arkaia_06_nezuko_a_p0002_v00_c00_basejump01_2",
        loco_bond = "arkaia_06_nezuko_a_p0002_v00_c00_splbktst01_1",
        loco_v_marche = 130,      -- sous cette vitesse au sol : la marche (u/s)
        loco_v_sprint = 300,      -- au-dessus (ou Maj) : le sprint
        geste_eveil = "",
        -- gestes du personnage par-dessus la bete : convulsions, rugissement (Mode Bestial Inuzuka), griffes de
        -- Nezuko, flair avant le bond, acharnement au sol
        geste_convulsion = "ark_stun_electric",
        geste_rugir = "ark_inuzuka_beastmode",
        geste_griffe = { "ark_griffes_atk1", "ark_griffes_atk2", "ark_griffes_spec" },
        geste_bond_prep = "ark_inuzuka_sniff",
        geste_bond = "",
        geste_curee = { "ark_griffes_atk1", "ark_griffes_atk2" },
        geste_curee_fin = "ark_griffes_spec",
        geste_victime = "ark_ko_loop",
        -- pose principale de la victime plaquee : a plat ventre AU SOL (banc 02/12 : la pose du KO est a quatre pattes,
        -- les boucles « knockdown » flottent a 30 u du sol)
        pose_victime = "arkaia_06_enmu_a_p1011_v00_c00_dmgdown02_2",
        son_eveil = "ark_sound/hoshigaki/hoshigakitransform.wav",
        son_convulsion = "ark_sound/fuma/ark_instinct_breath_m.wav",
        son_rugissement = "slayn/arkaia/arkaia_inuzuka/ark_roar.wav",
        son_rugissement_2 = "slayn/arkaia/arkaia_matatabi/nibi/s_rugit_1.wav",
        son_grogne = { "slayn/arkaia/arkaia_matatabi/nibi/s_grogne_1.wav", "slayn/arkaia/arkaia_matatabi/nibi/s_grogne_2.wav",
            "slayn/arkaia/arkaia_matatabi/nibi/s_grogne_3.wav" },
        son_griffe = "slayn/arkaia/arkaia_inuzuka/claw.wav",
        son_elan = "slayn/arkaia/arkaia_taijutsu/swing2.wav",
        son_chair = { "slayn/arkaia/arkaia_physics_flesh/flesh_squishy_impact_hard1.wav",
            "slayn/arkaia/arkaia_physics_flesh/flesh_impact_hard4.wav", "slayn/arkaia/arkaia_kenjutsu/ken03_blood.wav" },
        son_morsure = "slayn/arkaia/arkaia_sfx/bite_uzumaki.wav",
        son_aspire = "slayn/arkaia/arkaia_jutsu_meiton/meiton_absorption_chakra_start.wav",
        son_bond = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_elan.wav",
        son_explosion = "slayn/arkaia/arkaia_physics_flesh/flesh_bloody_break.wav",
        son_explosion_2 = "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_impact_2.wav",
        son_coeur = "slayn/arkaia/arkaia_combat/arkaia_battement.wav",
        son_fin = "ark_sound/komyoton/transform.wav",
    },
}

-- ═══════════════════════════════════════════════════════════════════════
-- SAIKEN (bijū a six queues, 05/12/2026) : six techniques, categorie Invocations, heritage « saiken »
-- (ark_heritages), lancees par l'addon ark_saiken (son propre moteur, branche dans ark_saiken/sv_arkaia.lua).
-- Valeurs PROVISOIRES, calees sur les rangs de Matatabi. Toutes vivent dans levels[n] : tunables au panel.
-- ═══════════════════════════════════════════════════════════════════════

SUB_JUTSU_TREE["sub_saiken_manteau"] = {
    name = "Saiken : Manteau de Bave",
    rank = "B",
    prereq_grade = "genin_confirme",
    max_level = 5,
    skill_point_cost = 1,
    category = "Invocations",
    icon = "ark_sub_hd/sub_saiken_manteau",

    levels = {
        [1] = { description = "Le chakra de Saiken enveloppe le corps d'un manteau de bave : plus rapide, le clic gauche frappe aux six queues (4 coups) et la trainee de bave ralentit les ennemis. Un second appui retire le manteau.",
                chakra_cost = 60, cooldown = 90, degats_coup1 = 35, degats_coup2 = 35, degats_coup3 = 45, degats_coup4 = 70, duration = 30, vitesse = 1.15 },
        [2] = { description = "Les coups de queue frappent plus fort et le manteau revient plus vite.",
                chakra_cost = 62, cooldown = 86, degats_coup1 = 38, degats_coup2 = 38, degats_coup3 = 50, degats_coup4 = 77, duration = 30, vitesse = 1.15 },
        [3] = { description = "Les coups de queue frappent plus fort et le manteau revient plus vite.",
                chakra_cost = 65, cooldown = 82, degats_coup1 = 42, degats_coup2 = 42, degats_coup3 = 54, degats_coup4 = 84, duration = 30, vitesse = 1.15 },
        [4] = { description = "Les coups de queue frappent plus fort et le manteau revient plus vite.",
                chakra_cost = 67, cooldown = 78, degats_coup1 = 46, degats_coup2 = 46, degats_coup3 = 58, degats_coup4 = 91, duration = 30, vitesse = 1.15 },
        [5] = { description = "Les coups de queue frappent plus fort et le manteau revient plus vite.",
                chakra_cost = 70, cooldown = 74, degats_coup1 = 49, degats_coup2 = 49, degats_coup3 = 63, degats_coup4 = 98, duration = 30, vitesse = 1.15 },
    },
}

SUB_JUTSU_TREE["sub_saiken_bulles"] = {
    name = "Saiken : Bulles Explosives",
    rank = "D",
    prereq_grade = "genin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Invocations",
    icon = "ark_sub_hd/sub_saiken_bulles",

    levels = {
        [1] = { description = "Souffle six grosses bulles d'acide : elles ondulent, suivent les cibles visees et eclatent au contact.",
                chakra_cost = 35, cooldown = 18, degats_bulle = 22 },
        [2] = { description = "Les bulles rongent plus fort et reviennent plus vite.",
                chakra_cost = 36, cooldown = 17, degats_bulle = 24 },
        [3] = { description = "Les bulles rongent plus fort et reviennent plus vite.",
                chakra_cost = 38, cooldown = 16, degats_bulle = 26 },
        [4] = { description = "Les bulles rongent plus fort et reviennent plus vite.",
                chakra_cost = 39, cooldown = 16, degats_bulle = 29 },
        [5] = { description = "Les bulles rongent plus fort et reviennent plus vite.",
                chakra_cost = 41, cooldown = 15, degats_bulle = 31 },
    },
}

SUB_JUTSU_TREE["sub_saiken_prison"] = {
    name = "Saiken : Bulle-Prison",
    rank = "C",
    prereq_grade = "chunin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Invocations",
    icon = "ark_sub_hd/sub_saiken_prison",

    levels = {
        [1] = { description = "Une bulle file sur la cible visee et l'enferme : elle flotte a cote de Saiken, rongee par l'acide, puis la bulle eclate. La tenacite raccourcit la prise.",
                chakra_cost = 60, cooldown = 24, degats_acide = 6, degats_eclat = 90, degats_autour = 40, duree = 3.0 },
        [2] = { description = "L'acide ronge plus fort et la prise dure plus longtemps.",
                chakra_cost = 62, cooldown = 23, degats_acide = 7, degats_eclat = 99, degats_autour = 44, duree = 3.3 },
        [3] = { description = "L'acide ronge plus fort et la prise dure plus longtemps.",
                chakra_cost = 65, cooldown = 22, degats_acide = 7, degats_eclat = 108, degats_autour = 48, duree = 3.6 },
        [4] = { description = "L'acide ronge plus fort et la prise dure plus longtemps.",
                chakra_cost = 67, cooldown = 21, degats_acide = 8, degats_eclat = 117, degats_autour = 52, duree = 3.9 },
        [5] = { description = "L'acide ronge plus fort et la prise dure plus longtemps.",
                chakra_cost = 70, cooldown = 20, degats_acide = 8, degats_eclat = 126, degats_autour = 56, duree = 4.2 },
    },
}

SUB_JUTSU_TREE["sub_saiken_liquide"] = {
    name = "Saiken : Corps Liquide",
    rank = "B",
    prereq_grade = "kakunin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Invocations",
    icon = "ark_sub_hd/sub_saiken_liquide",

    levels = {
        [1] = { description = "Le corps fond en flaque de bave intouchable qui glisse sous les gens vers la cible visee, puis les six queues jaillissent sous elle et la projettent. Clic gauche : jaillir tout de suite.",
                chakra_cost = 125, cooldown = 56, degats_cible = 300, degats_autour = 100 },
        [2] = { description = "Le jaillissement frappe plus fort et revient plus vite.",
                chakra_cost = 130, cooldown = 53, degats_cible = 330, degats_autour = 110 },
        [3] = { description = "Le jaillissement frappe plus fort et revient plus vite.",
                chakra_cost = 135, cooldown = 51, degats_cible = 360, degats_autour = 120 },
        [4] = { description = "Le jaillissement frappe plus fort et revient plus vite.",
                chakra_cost = 140, cooldown = 48, degats_cible = 390, degats_autour = 130 },
        [5] = { description = "Le jaillissement frappe plus fort et revient plus vite.",
                chakra_cost = 145, cooldown = 46, degats_cible = 420, degats_autour = 140 },
    },
}

SUB_JUTSU_TREE["sub_saiken_gueule"] = {
    name = "Saiken : Gueule de Saiken",
    rank = "A",
    prereq_grade = "tokubetsu_jonin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Invocations",
    icon = "ark_sub_hd/sub_saiken_gueule",

    levels = {
        [1] = { description = "La tete geante de Saiken surgit du sol, crache un nuage de venin qui ronge et ralentit, puis le nuage explose en chaine.",
                chakra_cost = 125, cooldown = 56, degats_boum = 120, degats_boum_min = 50, degats_gaz = 10 },
        [2] = { description = "Le venin et les explosions frappent plus fort et reviennent plus vite.",
                chakra_cost = 130, cooldown = 53, degats_boum = 132, degats_boum_min = 55, degats_gaz = 11 },
        [3] = { description = "Le venin et les explosions frappent plus fort et reviennent plus vite.",
                chakra_cost = 135, cooldown = 51, degats_boum = 144, degats_boum_min = 60, degats_gaz = 12 },
        [4] = { description = "Le venin et les explosions frappent plus fort et reviennent plus vite.",
                chakra_cost = 140, cooldown = 48, degats_boum = 156, degats_boum_min = 65, degats_gaz = 13 },
        [5] = { description = "Le venin et les explosions frappent plus fort et reviennent plus vite.",
                chakra_cost = 145, cooldown = 46, degats_boum = 168, degats_boum_min = 70, degats_gaz = 14 },
    },
}

SUB_JUTSU_TREE["sub_saiken_forme"] = {
    name = "Saiken : Forme Complète",
    rank = "S",
    prereq_grade = "jonin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Invocations",
    icon = "ark_sub_hd/sub_saiken_forme",

    -- consignes au-dessus de la barre (cl_combat_instructions.lua), comme celles du Susanoo parfait
    consignes = {
        { { "attack", "attack2" }, "Enchaînement / Gaz" },
        { "use", "Orbe démoniaque" },
        { "jump", "Bond" },
        { "reload", "Ranger (2 appuis)" },
    },

    -- 06/12/2026, Slayn : « fait en sorte que saiken et gedo soit infinit en terme de durée et 0 cd et que comme le susano
    -- parfait avec double R ca s'arrete, fait en sorte qu'il ai une l'anti cc le même que susano parfait aussi ».
    -- duree_forme : secondes, 0 = sans fin (R deux fois, mort, K.O., reserve a 0) ; chakra_entretien : chakra par seconde
    -- pour la tenir, 0 = rien (chakra vide = fin, comme le Susanoo parfait). L'anti-CC est celui du Susanoo parfait
    -- (immunite absolue), sans reglage, comme chez lui. Ancienne cle `duree` (40 s) retiree.
    levels = {
        [1] = { description = "Prend la forme geante et pilotable de Saiken, sans limite de duree et insensible aux controles : clic gauche enchaine (queues, crachats, souffle), Espace saute et ecrase, clic droit : gaz corrosif, Utiliser : orbe, R deux fois : forme humaine. Les coups vises sur soi vont dans la reserve de la forme.",
                chakra_cost = 160, cooldown = 0, duree_forme = 0, chakra_entretien = 0, pv = 1400, plafond = 0, degats_m1_1 = 52, degats_m1_2 = 48, degats_m1_3 = 48, degats_m1_4 = 60, degats_orbe = 170, degats_crachat = 30, degats_flaque = 6, degats_onde = 60, degats_gaz = 12, degats_saut = 60 },
        [2] = { description = "La forme frappe plus fort.",
                chakra_cost = 167, cooldown = 0, duree_forme = 0, chakra_entretien = 0, pv = 1400, plafond = 0, degats_m1_1 = 57, degats_m1_2 = 53, degats_m1_3 = 53, degats_m1_4 = 66, degats_orbe = 187, degats_crachat = 33, degats_flaque = 7, degats_onde = 66, degats_gaz = 13, degats_saut = 66 },
        [3] = { description = "La forme frappe plus fort.",
                chakra_cost = 175, cooldown = 0, duree_forme = 0, chakra_entretien = 0, pv = 1400, plafond = 0, degats_m1_1 = 62, degats_m1_2 = 58, degats_m1_3 = 58, degats_m1_4 = 72, degats_orbe = 204, degats_crachat = 36, degats_flaque = 7, degats_onde = 72, degats_gaz = 14, degats_saut = 72 },
        [4] = { description = "La forme frappe plus fort.",
                chakra_cost = 182, cooldown = 0, duree_forme = 0, chakra_entretien = 0, pv = 1400, plafond = 0, degats_m1_1 = 68, degats_m1_2 = 62, degats_m1_3 = 62, degats_m1_4 = 78, degats_orbe = 221, degats_crachat = 39, degats_flaque = 8, degats_onde = 78, degats_gaz = 16, degats_saut = 78 },
        [5] = { description = "La forme frappe plus fort.",
                chakra_cost = 190, cooldown = 0, duree_forme = 0, chakra_entretien = 0, pv = 1400, plafond = 0, degats_m1_1 = 73, degats_m1_2 = 67, degats_m1_3 = 67, degats_m1_4 = 84, degats_orbe = 238, degats_crachat = 42, degats_flaque = 8, degats_onde = 84, degats_gaz = 17, degats_saut = 84 },
    },
}


-- ═══════════════════════════════════════════════════════════════════════
-- FUINJUTSU (05/12/2026) : sceller un bijū, kit de Toshi (addon ark_fuinjutsu, branche dans ark_fuinjutsu/sv_arkaia.lua).
-- Techniques RP de rang S, donnees par le staff (admin_only), 5 niveaux (08/12 ; 2 a 5 = copies du 1). Valeurs PROVISOIRES.
-- ═══════════════════════════════════════════════════════════════════════

SUB_JUTSU_TREE["sub_fuinjutsu_scellement"] = {
    name = "Fuinjutsu : Scellement du Bijū",
    rank = "S",
    prereq_grade = "jonin",
    max_level = 5,          -- 08/12 (Slayn : « toutes les techniques doivent être niveau 5 ») : niveaux 2 a 5 = copies du 1
                            -- (ARK_EQ.CompleterNiveaux), a regler au panel ; plus de niveau_unique
    skill_point_cost = 1,
    category = "Fuinjutsu",
    icon = "ark_sub_hd/sub_fuinjutsu_scellement",
    admin_only = true,

    levels = {
        [1] = { description = "Des chaines de chakra clouent au sol un bijū, puis son ame est arrachee et scellee dans le ventre de l'hote que tu choisis. Un menu liste les bijū a portee (porteurs, bijū libres, joueurs transformes) : choisis lequel sceller, puis qui le recoit, toi ou un joueur proche. Pendant le clash, marteler clic gauche ; si le bijū gagne, il se libere.",
                chakra_cost = 300, cooldown = 600, portee_biju = 3000, portee_hote = 160 },
    },
}

SUB_JUTSU_TREE["sub_fuinjutsu_gedo"] = {
    name = "Fuinjutsu : Statue du Démon Gedō",
    rank = "S",
    prereq_grade = "jonin",
    max_level = 5,          -- 08/12 (Slayn : « toutes les techniques doivent être niveau 5 ») : niveaux 2 a 5 = copies du 1
                            -- (ARK_EQ.CompleterNiveaux), a regler au panel ; plus de niveau_unique
    skill_point_cost = 1,
    category = "Fuinjutsu",
    icon = "ark_sub_hd/sub_fuinjutsu_gedo",
    admin_only = true,

    levels = {
        -- 06/12/2026 (Slayn) : la statue arrache aussi le bijū d'un PORTEUR vise (qui a appris une technique d'un bijū :
        -- Shukaku, Matatabi, Isobu, Saiken, Kurama), et recrache Saiken DANS le joueur vise, qui sort de sa bouche
        -- en forme complete (portee_cible : visee du joueur ; duree_incarnation : s en forme, 0 = sans fin).
        -- 06/12/2026, Slayn : « saiken et gedo soit infinit en terme de durée et 0 cd » : recharge 0, incarnation sans fin
        -- (R deux fois pour reprendre forme humaine, anti-CC du Susanoo parfait : ark_saiken/techniques/_forme_pilotable.lua).
        -- 06/12/2026 (Slayn) : deux modes au choix, E sur le slot : scellement (défaut) et crachat.
        [1] = { description = "Invoque la statue Gedo Mazo. Deux modes, E sur le slot. SCELLEMENT : un menu liste les bijū a portee (porteurs, bijū libres, joueurs transformes) ; choisis lequel elle aspire (un porteur resiste au clash). CRACHAT : choisis dans un menu n'importe quel bijū, puis le joueur qui l'incarnera (ou personne : il sort libre). Le bijū sort de sa bouche dans ce joueur, deja en forme complete, sans limite de duree (R ou R deux fois : forme humaine).",
                chakra_cost = 250, cooldown = 0, portee_biju = 3000, portee_cible = 3000, duree_incarnation = 0 },
    },
}

-- 19/12/2026 (Slayn, relayé : « un pur spell RP avec beaucoup d'aura, avec beaucoup de pression de chakra […] elle apparaît derrière
-- les ennemis […] en surgissant du sol ») : sort 100 % RP de l'organisation qui tient la statue (persos Nukenin), aucun effet de jeu.
-- Code : ark_fuinjutsu/sh_gedo_rp.lua, sv_gedo_rp.lua, cl_gedo_rp.lua, cl_gedo_rp_fx.lua. Pas de parchemin (sort de l'organisation,
-- donné par le hub). Rang A / tokubetsu jōnin : un des trois persos qui tiennent la statue est tokubetsu jōnin.
-- gedo_rp_duree : secondes où elle reste dressée après son cri (la recharge part quand elle rentre sous terre).
SUB_JUTSU_TREE["sub_fuinjutsu_gedo_surgissement"] = {
    name = "Gedō Mazō : le Surgissement",
    rank = "A",
    prereq_grade = "tokubetsu_jonin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Fuinjutsu",
    icon = "ark_sub_hd/sub_fuinjutsu_gedo_surgissement",
    admin_only = true,
    no_scroll = true,

    levels = {
        [1] = { description = "Les paumes au sol, tu appelles la statue Gedō Mazō. Une fissure court sous ceux qui te font face ; derrière eux, le sol crève, deux mains géantes agrippent le bord et la statue se hisse, à genoux, tournée vers toi. Ses neuf yeux s'ouvrent, elle hurle, et sa pression écrase tout autour. Sort de mise en scène : aucun dégât, aucun contrôle. Relance la technique pour la renvoyer sous terre.",
                chakra_cost = 150, cooldown = 120, gedo_rp_duree = 30 },
        [2] = { description = "La statue reste dressée plus longtemps.", chakra_cost = 150, cooldown = 120, gedo_rp_duree = 40 },
        [3] = { description = "La statue reste dressée plus longtemps.", chakra_cost = 150, cooldown = 120, gedo_rp_duree = 50 },
        [4] = { description = "La statue reste dressée plus longtemps.", chakra_cost = 150, cooldown = 120, gedo_rp_duree = 60 },
        [5] = { description = "La statue reste dressée plus longtemps.", chakra_cost = 150, cooldown = 120, gedo_rp_duree = 75 },
    },
}

-- ─────────────────────────────────────────────────────────────────────────
-- FŪINJUTSU : MAKAI JUJUTSU (魔界呪術) — technique personnalisée (commande boutique du 18/12/2026, Noroi Bakuha)
-- Main au sol, un sceau violet grandit tant que le clic droit est tenu ; au relache, une sphere de bandelettes maudites
-- enferme tout ce qu'il couvrait : personne n'entre ni ne sort, rien ne passe du dehors au dedans (mondes separes),
-- la necrose ronge les ennemis et coupe leurs soins. Logique : autorun/sub_makai_jujutsu.lua ; sphere :
-- entities/ark_makai_sphere.lua ; rendu : subjutsu/cl_makai_jujutsu.lua. Fiche : Labo_GMod/makai_jujutsu_lab.
-- ─────────────────────────────────────────────────────────────────────────
SUB_JUTSU_TREE["sub_makai_jujutsu"] = {
    hidden = true,
    -- PARCHEMIN (Slayn, 03/12/2026) : cachee de l'arbre, obtenable par parchemin (force_scroll) ; le hub la donne.
    force_scroll = true,
    name = "Fūinjutsu : Makai Jujutsu",
    -- rang B = grade Kakunin (comme le Calvaire : en S, le hub la reserverait aux Jonin ; Noroi Bakuha est Kakunin)
    rank = "B",
    max_level = 5,          -- Slayn 08/12 : toutes les techniques ont 5 niveaux ; 2 a 5 = copies du 1, a regler au panel
    skill_point_cost = 2,
    category = "Fuinjutsu",
    icon = "ark_sub_hd/sub_makai_jujutsu",
    levels = {
        [1] = { description = "La main au sol, vous ouvrez un sceau maudit qui grandit tant que vous tenez le clic droit (le chakra monte à chaque seconde). Relâchez : une sphère de bandelettes se referme sur tout ce que le sceau couvrait. Personne n'entre ni ne sort, rien ne passe du dehors au dedans. Il y fait noir ; la nécrose ronge lentement vos ennemis et coupe la moitié de leurs soins. Vous et vos alliés êtes enfermés aussi, sans la subir. Si vous tombez ou restez étourdi trop longtemps, la sphère éclate.\n[PvP] Immobile pendant la charge : un étourdissement brise le sceau. Une seule sphère à la fois.",
                chakra_cost = 110, cooldown = 120,
                makai_duree = 10, makai_necrose_min = 2, makai_necrose_max = 8, makai_antisoin = 0.5,
                makai_rayon_min = 240, makai_rayon_max = 560, makai_charge_max = 3,
                makai_chakra_seconde = 25, makai_chakra_hausse = 0.45, makai_etourdi_eclat = 2 },
    },
    -- hors du panel d'equilibrage : geste, temps du rendu et sons (tous deja dans nos articles)
    interne = {
        geste_charge = "ark_invocation_summoning",
        fermeture = 0.8, eclat = 1.2,
        brume_debut = 120, brume_fin = 320,
        -- sons PROPRES au Makai (19/12, Slayn : « Tu as utilisé les mêmes sons que d'autres techniques ») : Storm 4,
        -- inutilisés ailleurs, dans l'article 5 (slayn/arkaia/arkaia_makai/) ; jamais ceux des articles natures V2
        son_charge = "slayn/arkaia/arkaia_makai/mk_sceau_tension.wav",
        son_fermeture = "slayn/arkaia/arkaia_makai/mk_bandelettes.wav",
        son_choc = "slayn/arkaia/arkaia_makai/mk_fermeture_sourde.wav",
        son_murmures = "slayn/arkaia/arkaia_makai/mk_murmures.wav",
        son_eclat = "slayn/arkaia/arkaia_makai/mk_dechirure.wav",
        son_eclat_2 = "slayn/arkaia/arkaia_makai/mk_lambeaux.wav",
    },
}

-- Libelles et bornes au panel des cles propres a la forme de Saiken et a la statue Gedō (06/12/2026). Lus par
-- ARK_EQ.RegisterTree (ARK_EQ.LibellesStats / ARK_EQ.BornesStats), donc poses AVANT l'enregistrement de cet arbre, plus
-- bas. « 0 = sans fin » doit pouvoir se regler : sans bornes propres, `duree_forme` (0 par defaut) n'ouvrait que 0-120 s.
if ARK_EQ then
    ARK_EQ.LibellesStats = ARK_EQ.LibellesStats or {}
    ARK_EQ.BornesStats = ARK_EQ.BornesStats or {}
    ARK_EQ.LibellesStats.duree_forme = "Forme complète : durée (sec ; 0 = sans fin, finit à 0 PV de réserve ou par la sortie volontaire)"
    ARK_EQ.BornesStats.duree_forme = { 0, 3600, 5 }
    ARK_EQ.LibellesStats.chakra_entretien = "Forme complète : chakra par seconde pour la tenir (0 = rien ; chakra vide = fin)"
    ARK_EQ.BornesStats.chakra_entretien = { 0, 100, 1 }
    ARK_EQ.LibellesStats.duree_incarnation = "Saiken recraché par la statue : durée de la forme (sec ; 0 = sans fin)"
    ARK_EQ.BornesStats.duree_incarnation = { 0, 3600, 5 }
end

-- CORNIX, L'ESSAIM GUERISSEUR (sub_medic_cornix_essaim, technique personnalisee, commande du 12/12/2026, 18/12/2026).
-- Signes Oiseau, Serpent, Tigre. Un essaim de corbeaux jaillit dans le dos du lanceur, monte en couronne au-dessus du
-- groupe, puis CHERCHE les blesses : un corbeau se pose sur le lanceur et sur les `cx_porteurs` allies les plus blesses
-- (meme faction) a moins de `cx_rayon`, les SUIT quand ils bougent et les soigne de `cx_soin` PV par seconde. Un allie
-- gueri libere son corbeau, qui part vers le blesse suivant ; un porteur a plus de `cx_laisse` du lanceur le perd ; un
-- coup de `cx_seuil_envol` x ses PV max fait s'envoler le corbeau `cx_envol_duree` s. Lanceur etourdi, a terre ou mort :
-- l'essaim se disperse. Jamais d'ennemi soigne, jamais au-dela des PV max (ARK_AddHP).
-- Logique : autorun/sub_medic_cornix_essaim.lua ; rendu : subjutsu/cl_medic_cornix_essaim.lua (corbeau HL2 de base).
SUB_JUTSU_TREE["sub_medic_cornix_essaim"] = {
    hidden = true,
    force_scroll = true,
    name = "Cornix, l'essaim guérisseur",
    rank = "B",
    max_level = 5,
    skill_point_cost = 1,
    category = "Soin / Support",
    icon = "ark_sub_hd/sub_medic_cornix_essaim",
    levels = {
        [1] = {
            description = "Oiseau, Serpent, Tigre : un essaim de corbeaux imprégnés de chakra médical jaillit dans ton dos et tourne au-dessus de toi. Un corbeau se pose sur toi et sur les 3 alliés les plus blessés autour de toi (6 m), les suit quand ils bougent et les soigne de 10 PV par seconde. Un allié guéri libère son corbeau, qui part vers le blessé suivant. Un gros coup fait s'envoler le corbeau 2 s ; si tu es étourdi ou à terre, l'essaim se disperse. Jamais un ennemi.",
            chakra_cost = 100,
            cooldown = 60,
            duration = 20,
            cx_soin = 10,
            cx_porteurs = 3,
            cx_rayon = 240,
            cx_laisse = 360,
            cx_tic = 1,
            cx_seuil_envol = 0.15,
            cx_envol_duree = 2,
            cx_purge = 0,
        },
        [2] = {
            description = "L'essaim tient plus longtemps (22 s) et soigne davantage (11 PV par seconde), toujours sur toi et 3 alliés.",
            chakra_cost = 105,
            cooldown = 57,
            duration = 22,
            cx_soin = 11,
            cx_porteurs = 3,
            cx_rayon = 240,
            cx_laisse = 360,
            cx_tic = 1,
            cx_seuil_envol = 0.15,
            cx_envol_duree = 2,
            cx_purge = 0,
        },
        [3] = {
            description = "Quatre alliés portent un corbeau (12 PV par seconde, 25 s). En se posant, le corbeau défait les ralentissements de l'allié.",
            chakra_cost = 110,
            cooldown = 54,
            duration = 25,
            cx_soin = 12,
            cx_porteurs = 4,
            cx_rayon = 240,
            cx_laisse = 360,
            cx_tic = 1,
            cx_seuil_envol = 0.15,
            cx_envol_duree = 2,
            cx_purge = 1,
        },
        [4] = {
            description = "Le chakra médical des corbeaux se fait plus dense : 14 PV par seconde pendant 27 s, sur toi et 4 alliés.",
            chakra_cost = 115,
            cooldown = 50,
            duration = 27,
            cx_soin = 14,
            cx_porteurs = 4,
            cx_rayon = 240,
            cx_laisse = 360,
            cx_tic = 1,
            cx_seuil_envol = 0.15,
            cx_envol_duree = 2,
            cx_purge = 1,
        },
        [5] = {
            description = "Maîtrise de l'essaim : 16 PV par seconde pendant 30 s, sur toi et 5 alliés, réactivable après 45 s.",
            chakra_cost = 120,
            cooldown = 45,
            duration = 30,
            cx_soin = 16,
            cx_porteurs = 5,
            cx_rayon = 240,
            cx_laisse = 360,
            cx_tic = 1,
            cx_seuil_envol = 0.15,
            cx_envol_duree = 2,
            cx_purge = 1,
        },
    },
    -- hors du panel : choregraphie (s), tailles du rendu (u), sons (contenu de base du jeu), LOD
    interne = {
        signes = { "coq", "serpent", "tigre" },   -- Oiseau (coq), Serpent, Tigre : ceux de la commande
        scan = 0.2,               -- lecture des porteurs (s) : coups recus, laisse, places libres
        t_montee = 1.2,           -- l'essaim jaillit du dos et monte en spirale jusqu'a la couronne (s)
        t_pique = 0.6,            -- un corbeau pique de la couronne jusqu'a l'epaule du porteur (s)
        t_dispersion = 2.0,       -- fin : l'essaim s'envole et se defait en plumes (s)
        couronne_rayon = 240,     -- rayon de la couronne (u, 6 m)
        couronne_haut = 280,      -- hauteur de la couronne au-dessus du lanceur (u, 7 m)
        couronne_n = 16,          -- corbeaux de la couronne
        montee_n = 30,            -- corbeaux qui jaillissent a la montee
        corbeau_taille = 1.3,     -- echelle du modele (corbeau HL2 : ~0,5 m ; 1,3 = grand corbeau, lisible a 7-9 m)
        lod_proche = 1000,        -- au-dela (u), couronne reduite a `lod_n`
        lod_n = 6,
        lod_loin = 2400,          -- au-dela (u), plus de corbeaux en vol (les poses restent)
        couleur_soin = { 172, 226, 188 },   -- lueur douce de l'atterrissage : vert pale, translucide, jamais neon
        modele = "models/crow.mdl",   -- sequences Fly01, Soar, Idle01, Eat_A (lues dans le modele le 18/12)
        matiere = "slayn/arkaia/arkaia_cornix/corbeau_soin",   -- corbeau soigneur : remiges emeraude (article 5) ; absente = corbeau noir
        -- sons propres a Cornix (Workshop, 19/12 ; wav sans repere de boucle) ; tant qu'ils ne sont pas installes, le rendu
        -- se rabat sur les sons du jeu de base ci-dessous
        son_gerbe = "slayn/arkaia/arkaia_cornix/cornix_gerbe.wav",
        son_ailes = { "slayn/arkaia/arkaia_cornix/cornix_ailes_1.wav", "slayn/arkaia/arkaia_cornix/cornix_ailes_2.wav",
            "slayn/arkaia/arkaia_cornix/cornix_ailes_3.wav" },
        son_rase = "slayn/arkaia/arkaia_cornix/cornix_rasemottes.wav",
        son_cris = { "slayn/arkaia/arkaia_cornix/cornix_cri_1.wav", "slayn/arkaia/arkaia_cornix/cornix_cri_2.wav",
            "slayn/arkaia/arkaia_cornix/cornix_cri_3.wav", "slayn/arkaia/arkaia_cornix/cornix_cri_4.wav",
            "slayn/arkaia/arkaia_cornix/cornix_cri_5.wav" },
        son_pose = "slayn/arkaia/arkaia_cornix/cornix_pose.wav",
        son_soin = "slayn/arkaia/arkaia_cornix/cornix_soin.wav",
        son_dispersion = "slayn/arkaia/arkaia_cornix/cornix_dispersion.wav",
        -- repli : contenu de base (hl2_sound_misc). flap2.wav BOUCLE SANS FIN : joue seulement en CSoundPatch coupe a heure fixe
        son_jaillir = "npc/crow/flap2.wav",
        son_croasse = { "npc/crow/idle1.wav", "npc/crow/idle2.wav", "npc/crow/idle3.wav", "npc/crow/idle4.wav",
            "npc/crow/alert2.wav", "npc/crow/crow2.wav", "npc/crow/crow3.wav" },
    },
}

-- JUGEMENT DE SABLE (sub_jugement_sable, technique personnalisee rang S, commande boutique 5d9caf8c, 23/12/2026).
-- Le lanceur monte sur le sable, une mer de sable s'abat sur la zone, puis le sable tombe explose. Logique :
-- autorun/sub_jugement_sable.lua ; rendu : subjutsu/cl_jugement_sable.lua.
SUB_JUTSU_TREE["sub_jugement_sable"] = {
    hidden = true,
    force_scroll = true,
    hors_limite = true,     -- « Artefact » dans la commande : ne prend pas de place de sous-jutsu ; meme reglage au hub
    name = "Jugement de Sable",
    rank = "S",
    prereq_grade = "commandant_jonin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Ninjutsu",
    eq_bornes = { cooldown = { 30, 600, 1 } },  -- plancher du code : jamais deux vols invulnerables a la suite
    icon = "ark_sub_hd/sub_jugement_sable",
    levels = {
        [1] = {
            description = "Le sable te porte à près de 29 m du sol et se referme en mer au-dessus de la zone (15 m de rayon). 2 s plus tard, ses colonnes s'abattent sur tous les ennemis en combat qui sont dessous : 300 dégâts. Le sable tombé se fissure, puis explose après 2,2 s : 500 dégâts et une projection, sur le cœur de la zone (60 %). Tu es invulnérable en l'air, sans pouvoir rien faire d'autre, et vulnérable dès que tu te reposes. Il faut un ciel dégagé ; un toit protège tes ennemis. Un étourdissement pendant les signes annule tout.",
            chakra_cost = 1000,
            cooldown = 120,
            radius = 600,
            js_impact = 300,
            js_explosion = 500,
            js_plafond = 800,
            js_part_explosion = 0.6,
            js_annonce = 2,
            js_compression = 2.2,
            js_projection = 520,
        },
        [2] = {
            description = "La zone gagne en largeur ; les colonnes font 345 dégâts et l'explosion 580.",
            chakra_cost = 1000,
            cooldown = 120,
            radius = 630,
            js_impact = 345,
            js_explosion = 580,
            js_plafond = 925,
            js_part_explosion = 0.6,
            js_annonce = 2,
            js_compression = 2.2,
            js_projection = 520,
        },
        [3] = {
            description = "Les colonnes font 390 dégâts et l'explosion 660.",
            chakra_cost = 1000,
            cooldown = 120,
            radius = 660,
            js_impact = 390,
            js_explosion = 660,
            js_plafond = 1050,
            js_part_explosion = 0.6,
            js_annonce = 2,
            js_compression = 2.2,
            js_projection = 520,
        },
        [4] = {
            description = "Les colonnes font 435 dégâts et l'explosion 740.",
            chakra_cost = 1000,
            cooldown = 120,
            radius = 690,
            js_impact = 435,
            js_explosion = 740,
            js_plafond = 1175,
            js_part_explosion = 0.6,
            js_annonce = 2,
            js_compression = 2.2,
            js_projection = 520,
        },
        [5] = {
            description = "La mer de sable couvre 18 m de rayon ; les colonnes font 480 dégâts et l'explosion 820.",
            chakra_cost = 1000,
            cooldown = 120,
            radius = 720,
            js_impact = 480,
            js_explosion = 820,
            js_plafond = 1300,
            js_part_explosion = 0.6,
            js_annonce = 2,
            js_compression = 2.2,
            js_projection = 520,
        },
    },
}

-- TRANSFORMATION NUEE PAPILLON (sub_nuee_papillon, technique personnalisee, ticket #124, 25/12/2026).
-- Deplacement hors combat, sans degat ni protection. Logique : autorun/sub_nuee_papillon.lua ; rendu :
-- subjutsu/cl_nuee_papillon.lua.
SUB_JUTSU_TREE["sub_nuee_papillon"] = {
    hidden = true,
    force_scroll = true,
    name = "Transformation : nuée de papillons",
    rank = "C",
    prereq_grade = "chunin",
    max_level = 5,
    skill_point_cost = 1,
    category = "Transformations",
    icon = "ark_sub_hd/sub_nuee_papillon",
    levels = {
        [1] = {
            description = "Ton corps se défait en papillons et la nuée file où tu regardes, à 5 m du sol au plus. Un obstacle plus bas : elle passe par-dessus. Le vol dure 8 s ; E ou clic droit te fait reprendre forme plus tôt. Impossible en combat, et le moindre coup reçu te ramène. Aucun dégât, aucune protection.",
            chakra_cost = 50,
            cooldown = 60,
            duration = 8,
            np_vitesse = 560,
        },
        [2] = {
            description = "La nuée vole 9 s et un peu plus vite.",
            chakra_cost = 50,
            cooldown = 56,
            duration = 9,
            np_vitesse = 590,
        },
        [3] = {
            description = "La nuée vole 10 s, à près de 16 m par seconde.",
            chakra_cost = 50,
            cooldown = 52,
            duration = 10,
            np_vitesse = 620,
        },
        [4] = {
            description = "La nuée vole 11 s et se reforme plus souvent.",
            chakra_cost = 50,
            cooldown = 48,
            duration = 11,
            np_vitesse = 650,
        },
        [5] = {
            description = "La nuée vole 12 s, à 17 m par seconde.",
            chakra_cost = 50,
            cooldown = 45,
            duration = 12,
            np_vitesse = 680,
        },
    },
}

-- ZONE PAPILLON : JARDIN DE SOIN (sub_zone_papillon, technique personnalisee, ticket #122, 22/12/2026).
-- Un jardin fixe : soin, chakra et vitesse aux allies ; poison et ronces aux adversaires. Logique :
-- autorun/sub_zone_papillon.lua ; rendu : subjutsu/cl_zone_papillon.lua.
SUB_JUTSU_TREE["sub_zone_papillon"] = {
    hidden = true,
    force_scroll = true,
    name = "Zone Papillon : jardin de soin",
    rank = "C",
    prereq_grade = "genin_confirme",
    max_level = 5,
    skill_point_cost = 1,
    category = "Soin / Support",
    icon = "ark_sub_hd/sub_zone_papillon",
    levels = {
        [1] = {
            description = "Tu ouvres les mains : un jardin de 12 m de rayon pousse autour de toi et une nuée de papillons s'y répand. Pendant 12 s, tes alliés y récupèrent 5 PV et 2 de chakra par seconde et courent 12 % plus vite ; les ennemis y sont empoisonnés et ralentis de 25 % par les ronces. Chaque ennemi empoisonné nourrit les papillons : +10 % de soin, 3 ennemis au plus. Le jardin ne bouge pas ; un Katon ennemi le brûle et divise par deux le temps qu'il lui reste ; un étourdissement avant l'éclosion le fait faner.",
            chakra_cost = 80,
            cooldown = 75,
            duration = 12,
            radius = 480,
            zp_soin = 5,
            zp_chakra = 2,
            zp_vitesse = 1.12,
            zp_poison = 3,
            zp_poison_duree = 3,
            zp_ralenti = 0.75,
            zp_butinage = 0.1,
            zp_butinage_max = 3,
        },
        [2] = {
            description = "Le jardin tient 13 s et rend 6 PV par seconde ; le poison mord plus fort.",
            chakra_cost = 85,
            cooldown = 72,
            duration = 13,
            radius = 480,
            zp_soin = 6,
            zp_chakra = 2,
            zp_vitesse = 1.14,
            zp_poison = 4,
            zp_poison_duree = 3,
            zp_ralenti = 0.72,
            zp_butinage = 0.1,
            zp_butinage_max = 3,
        },
        [3] = {
            description = "Les fleurs rendent 3 de chakra et 7 PV par seconde pendant 14 s.",
            chakra_cost = 90,
            cooldown = 69,
            duration = 14,
            radius = 480,
            zp_soin = 7,
            zp_chakra = 3,
            zp_vitesse = 1.16,
            zp_poison = 5,
            zp_poison_duree = 3,
            zp_ralenti = 0.69,
            zp_butinage = 0.1,
            zp_butinage_max = 3,
        },
        [4] = {
            description = "Les ronces serrent plus fort : ennemis ralentis de 34 %, 8 PV rendus par seconde pendant 15 s.",
            chakra_cost = 95,
            cooldown = 66,
            duration = 15,
            radius = 480,
            zp_soin = 8,
            zp_chakra = 3,
            zp_vitesse = 1.18,
            zp_poison = 6,
            zp_poison_duree = 3,
            zp_ralenti = 0.66,
            zp_butinage = 0.1,
            zp_butinage_max = 3,
        },
        [5] = {
            description = "Maîtrise du jardin : 9 PV et 4 de chakra par seconde pendant 16 s, alliés 20 % plus rapides, ennemis ralentis de 38 %.",
            chakra_cost = 100,
            cooldown = 63,
            duration = 16,
            radius = 480,
            zp_soin = 9,
            zp_chakra = 4,
            zp_vitesse = 1.2,
            zp_poison = 7,
            zp_poison_duree = 3,
            zp_ralenti = 0.62,
            zp_butinage = 0.1,
            zp_butinage_max = 3,
        },
    },
}

-- MANGEKYOU A CINQ NIVEAUX (08/12/2026, Slayn : « toutes les techniques doivent etre niveau 5 »). Le palier unique du
-- 30/11 (un seul niveau au panel, parce que le jeu ne lisait que le 1) est retire : le MS a maintenant un VRAI niveau,
-- range comme celui de toute technique (ark_sub_jutsu, cle du module), 1 par defaut. ARK_MS_ResolveLevel le lit ;
-- givesubjutsu (staff) et les montees de suivi du hub le donnent, seulement sur le MS que porte le personnage
-- (sv_ark_player_actions.lua). Les niveaux 4 et 5 copient le dernier ecrit (ARK_EQ.CompleterNiveaux) tant que le
-- panel ne les regle pas.

-- CLAN SUIKO (09/12/2026) : ses six techniques sont declarees par ark_clan_suiko (ark_suiko/sh_config.lua, charge avant
-- ce fichier), ICI pour que le panel et le registre des parchemins (sh_scroll_config.lua, charge juste apres) les voient.
if ARK_SUIKO and ARK_SUIKO.Declarer then ARK_SUIKO.Declarer() end

if ARK_EQ and ARK_EQ.RegisterTree then
    ARK_EQ.RegisterTree("Sub-Jutsu", SUB_JUTSU_TREE, "sub_jutsu")
    ARK_EQ.ApplyOverrides()
end

