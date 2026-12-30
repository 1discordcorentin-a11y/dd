-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/config/sh_clans_config.lua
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

ARK_CLANS = ARK_CLANS or {}

ARK_CLANS["Uchiha"] = {
    name = "Uchiha",
    description = "Clan du Sharingan.",
    jutsu_tree = {

        ["uchiha_boule_feu_supreme"] = {
            name = "Boule de Feu Supreme",
            rank = "E",
            max_level = 3,
            prereq_jutsu = nil,
            prereq_grade = "genin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/uchiha_boule_feu_supreme",

            levels = {
                [1] = {
                    description = "Boule de feu gigantesque frappant la cible et sa zone.",
                    chakra_cost = 238,
                    damage = 200,
                    zone_radius = 400,
                    projectile_speed = 100,
                    cooldown = 60
                },
                [2] = {
                    description = "Boule de feu renforcée.",
                    chakra_cost = 417,
                    damage = 250,
                    zone_radius = 500,
                    projectile_speed = 100,
                    cooldown = 70
                },
                [3] = {
                    description = "Boule de feu ultime du clan Uchiha.",
                    chakra_cost = 695,
                    damage = 300,
                    zone_radius = 600,
                    projectile_speed = 100,
                    cooldown = 100
                }
            }
        },

        ["uchiha_susano_armure"] = {
            name = "Armure de Susano",
            rank = "D",
            max_level = 5,
            prereq_jutsu = "uchiha_boule_feu_supreme",
            prereq_grade = "chunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/uchiha_susano_armure",

            levels = {
                -- Niveaux 1 a 3 : un seul bras (enchainement droite/droite/lourd
                -- + saisie au clic droit). Niveaux 4 et 5 : buste complet
                -- (enchainement de cinq coups, coup lourd au clic droit).
                [1] = { description = "Un bras spectral, capable de saisir.",      chakra_cost = 120, duration = 10, cooldown = 35, hit_radius = 350, burnDamage = 9,  burnDuration = 3.4, burnTick = 0.5, auraRadius = 135, primaryDamage = 100, resistance = 0.15, m1_cooldown = 0.3, combo_reset = 2.5, finisher_dmg_mult = 1.6, m2_cooldown = 6, m2_dmg_mult = 1.4, grab_range = 160, grab_hold = 2.0, grab_tick = 0.5, grab_damage = 25 },
                [2] = { description = "Bras renforcé.",                            chakra_cost = 145, duration = 15, cooldown = 34, hit_radius = 350, burnDamage = 12, burnDuration = 3.8, burnTick = 0.5, auraRadius = 150, primaryDamage = 120, resistance = 0.20, m1_cooldown = 0.3, combo_reset = 2.5, finisher_dmg_mult = 1.6, m2_cooldown = 6, m2_dmg_mult = 1.4, grab_range = 170, grab_hold = 2.3, grab_tick = 0.5, grab_damage = 30 },
                [3] = { description = "Bras achevé, poigne écrasante.",            chakra_cost = 170, duration = 20, cooldown = 33, hit_radius = 350, burnDamage = 15, burnDuration = 4.2, burnTick = 0.5, auraRadius = 165, primaryDamage = 140, resistance = 0.30, m1_cooldown = 0.3, combo_reset = 2.5, finisher_dmg_mult = 1.6, m2_cooldown = 6, m2_dmg_mult = 1.4, grab_range = 180, grab_hold = 2.6, grab_tick = 0.5, grab_damage = 35 },
                [4] = { description = "Le buste apparaît : cinq coups enchaînés.", chakra_cost = 200, duration = 25, cooldown = 32, hit_radius = 350, burnDamage = 18, burnDuration = 4.6, burnTick = 0.5, auraRadius = 180, primaryDamage = 160, resistance = 0.40, m1_cooldown = 0.3, combo_reset = 2.5, finisher_dmg_mult = 1.8, m2_cooldown = 5, m2_dmg_mult = 1.6 },
                [5] = { description = "Buste achevé.",                             chakra_cost = 240, duration = 30, cooldown = 60, hit_radius = 350, burnDamage = 21, burnDuration = 5.0, burnTick = 0.5, auraRadius = 195, primaryDamage = 200, resistance = 0.50, m1_cooldown = 0.3, combo_reset = 2.5, finisher_dmg_mult = 1.8, m2_cooldown = 5, m2_dmg_mult = 1.6 }
            }
        },

        ["uchiha_amaterasu"] = {
            name = "Amaterasu",
            rank = "C",
            max_level = 5,
            prereq_jutsu = "uchiha_susano_armure",
            prereq_grade = "kakunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/uchiha_amaterasu",

            levels = {
                [1] = {
                    description = "Envoie les flammes noires sur la cible (ciblage jusqu’à 30 m, ±2 m du réticule). Brûlure sur la durée.",
                    chakra_cost = 6,
                    damage = 10,
                    burn_duration = 5,
                    burn_tick = 0.5,
                    cooldown = 20,
                    sasuke_amaterasu_mult = 2.0
                },
                [2] = {
                    description = "Brûlure plus tenace.",
                    chakra_cost = 7,
                    damage = 10,
                    burn_duration = 5.5,
                    burn_tick = 0.5,
                    cooldown = 22,
                    sasuke_amaterasu_mult = 2.0
                },
                [3] = {
                    description = "Persistances améliorées.",
                    chakra_cost = 8,
                    damage = 12,
                    burn_duration = 6,
                    burn_tick = 0.5,
                    cooldown = 23,
                    sasuke_amaterasu_mult = 2.0
                },
                [4] = {
                    description = "Maîtrise avancée.",
                    chakra_cost = 9,
                    damage = 15,
                    burn_duration = 6.5,
                    burn_tick = 0.45,
                    cooldown = 24,
                    sasuke_amaterasu_mult = 2.0
                },
                [5] = {
                    description = "Amaterasu parfait.",
                    chakra_cost = 10,
                    damage = 20,
                    burn_duration = 7,
                    burn_tick = 0.45,
                    cooldown = 28,
                    sasuke_amaterasu_mult = 2.0
                }
            }
        },

        ["uchiha_genjutsu"] = {
            name = "Genjutsu Uchiha",
            rank = "B",
            max_level = 5,
            prereq_jutsu = "uchiha_amaterasu",
            prereq_grade = "kakunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/uchiha_genjutsu",

            levels = {
                [1] = {
                    description = "Petit genjutsu paralysant.",
                    chakra_cost = 60,
                    stun = 1.3,
                    cooldown = 18,
                    range = 1500,
                    aim_tolerance_meters = 2.2
                },
                [2] = {
                    description = "Illusion plus stable.",
                    chakra_cost = 70,
                    stun = 1.5,
                    cooldown = 17,
                    range = 1500,
                    aim_tolerance_meters = 2.2
                },
                [3] = {
                    description = "Contrôle mental brièvement.",
                    chakra_cost = 85,
                    stun = 1.8,
                    cooldown = 16,
                    range = 1500,
                    aim_tolerance_meters = 2.2
                },
                [4] = {
                    description = "Genjutsu complexe.",
                    chakra_cost = 100,
                    stun = 2.2,
                    cooldown = 15,
                    range = 1500,
                    aim_tolerance_meters = 2.2
                },
                [5] = {
                    description = "Maîtrise du genjutsu.",
                    chakra_cost = 120,
                    stun = 2.6,
                    cooldown = 14,
                    range = 1500,
                    aim_tolerance_meters = 2.2
                }
            }
        },

        ["uchiha_susano_complet"] = {
            name = "Susano Complet",
            rank = "S",
            max_level = 5,
            prereq_jutsu = "uchiha_genjutsu",
            prereq_grade = "jonin",
            skill_point_cost = 2,
            icon = "ark_clans_hd/uchiha_susano_complet",

            levels = {
                -- recharge_mult : recharge de chakra (touche R) DANS la forme,
                -- qui ferme le mode combat. 1 = vitesse normale, 2 = double,
                -- 0 = interdite. Lue par ARK_SUSANO.RechargeMult.
                [1] = { description = "Petit bouclier spectral.", chakra_cost = 120, duration = 45, cooldown = 300, hit_radius = 650, burnDamage = 9,  burnDuration = 3.4, burnTick = 0.5, auraRadius = 135, primaryDamage = 200, resistance = 0.40, m1_cooldown = 1.0, m2_cooldown = 1.5, m1_dmg_mult = 1.0, m2_dmg_mult = 1.4, recharge_mult = 1 },
                [2] = { description = "Bouclier renforcé.",       chakra_cost = 145, duration = 45, cooldown = 330, hit_radius = 650, burnDamage = 12, burnDuration = 3.8, burnTick = 0.5, auraRadius = 150, primaryDamage = 250, resistance = 0.50, m1_cooldown = 1.0, m2_cooldown = 1.5, m1_dmg_mult = 1.0, m2_dmg_mult = 1.4, recharge_mult = 1 },
                [3] = { description = "Armure intermédiaire.",    chakra_cost = 170, duration = 50, cooldown = 450, hit_radius = 650, burnDamage = 15, burnDuration = 4.2, burnTick = 0.5, auraRadius = 165, primaryDamage = 300, resistance = 0.55, m1_cooldown = 1.0, m2_cooldown = 1.5, m1_dmg_mult = 1.0, m2_dmg_mult = 1.4, recharge_mult = 1 },
                [4] = { description = "Armure résistante.",       chakra_cost = 200, duration = 55, cooldown = 450, hit_radius = 650, burnDamage = 18, burnDuration = 4.6, burnTick = 0.5, auraRadius = 180, primaryDamage = 350, resistance = 0.60, m1_cooldown = 1.0, m2_cooldown = 1.5, m1_dmg_mult = 1.0, m2_dmg_mult = 1.4, recharge_mult = 1 },
                [5] = { description = "Armure parfaite.",         chakra_cost = 240, duration = 70, cooldown = 450, hit_radius = 650, burnDamage = 21, burnDuration = 5.0, burnTick = 0.5, auraRadius = 195, primaryDamage = 400, resistance = 0.70, m1_cooldown = 1.0, m2_cooldown = 1.5, m1_dmg_mult = 1.0, m2_dmg_mult = 1.4, recharge_mult = 1 }
            }
        },

        ["uchiha_susano_parfait"] = {
            name = "Flèches d'Amaterasu",
            rank = "SS",
            max_level = 1,
            prereq_jutsu = "uchiha_susano_complet",
            prereq_grade = "jonin",
            skill_point_cost = 0,

            icon = "ark_clans_hd/uchiha_susano_parfait",

            levels = {
                [1] = {
                    description      = "Accès restreint.",
                    sp_chakra_cost   = 200,
                    sp_duration      = 60,
                    sp_cooldown      = 30,
                    sp_dmg_air       = 500,
                    sp_dmg_sol       = 350,
                    sp_hit_radius    = 900,
                    sp_resistance    = 0.5,
                    sp_fly_speed     = 280,
                    sp_fleche_dmg    = 300,
                    sp_fleche_radius = 400,
                    sp_fleche_cd     = 8,
                    sp_fleche_burn   = 12,
                }
            }
        },

    }
}

ARK_CLANS["Senju"] = {
    name = "Senju",
    description = "Clan maître de la vitalité, de la force physique et de l’héritage du Sage.",
    jutsu_tree = {

        ["senju_force"] = {
                name = "Renforcement de corps",
                rank = "E",
                max_level = 5,
                prereq_jutsu = nil,
                prereq_grade = "genin",
                skill_point_cost = 1,
                icon = "ark_clans_hd/senju_force",

                levels = {
                    [1] = { description = "Renforcement musculaire léger.", chakra_cost = 25, bonus_melee = 20, bonus_jutsu = 10, speed_bonus = 15, duration = 8, cooldown = 25 },
                    [2] = { description = "Force accrue.", chakra_cost = 35, bonus_melee = 15, bonus_jutsu = 12, speed_bonus = 20, duration = 20, cooldown = 25 },
                    [3] = { description = "Coup renforcé.", chakra_cost = 45, bonus_melee = 20, bonus_jutsu = 15, speed_bonus = 25, duration = 20, cooldown = 24 },
                    [4] = { description = "Puissance avancée.", chakra_cost = 55, bonus_melee = 26, bonus_jutsu = 20, speed_bonus = 35, duration = 20, cooldown = 23 },
                    [5] = { description = "Force totale.", chakra_cost = 70, bonus_melee = 35, bonus_jutsu = 25, speed_bonus = 50, duration = 20, cooldown = 22 }
                }
            },

        ["senju_chakra"] = {
            name = "Coup de pied Séisme",
            rank = "D",
            max_level = 5,
            prereq_jutsu = "senju_force",
            prereq_grade = "chunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/senju_chakra",

            levels = {
                [1] = { description = "Un coup au sol créant une légère secousse.", chakra_cost = 45, cooldown = 15, stun_duration = 1.5, stun_radius = 200, damage = 100 },
                [2] = { description = "L'impact repousse les débris et étourdit plus longtemps.", chakra_cost = 55, cooldown = 20, stun_duration = 2.0, stun_radius = 250, damage = 200 },
                [3] = { description = "Maîtrise de la force Senju pour un séisme localisé.", chakra_cost = 70, cooldown = 25, stun_duration = 2.5, stun_radius = 300, damage = 300 },
                [4] = { description = "Impact dévastateur faisant trembler la terre.", chakra_cost = 90, cooldown = 30, stun_duration = 3.2, stun_radius = 350, damage = 300 },
                [5] = { description = "Le séisme ultime du clan Senju.", chakra_cost = 110, cooldown = 45, stun_duration = 4.5, stun_radius = 450, damage = 300 }
            }
        },

        ["senju_revit"] = {
            name = "Réveil Vital Senju",
            rank = "C",
            max_level = 4,
            prereq_jutsu = "senju_chakra",
            prereq_grade = "kakunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/senju_revit",

            levels = {
                [1] = { description = "Régénération légère.", chakra_cost = 60, heal = 100, duration = 5, cooldown = 30 },
                [2] = { description = "Régénération amplifiée.", chakra_cost = 75, heal = 110, duration = 5, cooldown = 40 },
                [3] = { description = "Régénération continue.", chakra_cost = 90, heal = 115, duration = 5, cooldown = 55 },
                [4] = { description = "Régénération supérieure.", chakra_cost = 110, heal = 120, duration = 5, cooldown = 70 },
                [5] = { description = "Régénération supérieure.", chakra_cost = 150, heal = 150, duration = 5, cooldown = 90 }
            }
        },

        ["senju_cataclysme"] = {
            name = "Cataclysme",
            rank = "B",
            max_level = 3,
            prereq_jutsu = "senju_revit",
            prereq_grade = "tokubetsu_jonin",
            skill_point_cost = 2,
            icon = "ark_clans_hd/senju_cataclysme",

            levels = {
                [1] = {
                    description = "L'utilisateur saute et retombe violemment. Impact + ondes de choc + stun.",
                    chakra_cost = 100,
                    damage = 100,
                    radius = 200,
                    stun_duration = 0.5,
                    shake_count = 4,
                    up_velocity = 1000,
                    dive_speed = 5000,
                    cooldown = 180
                },
                [2] = {
                    description = "Cataclysme renforcé.",
                    chakra_cost = 100,
                    damage = 130,
                    radius = 250,
                    stun_duration = 0.5,
                    shake_count = 4,
                    up_velocity = 1000,
                    dive_speed = 5000,
                    cooldown = 160
                },
                [3] = {
                    description = "Cataclysme ultime.",
                    chakra_cost = 100,
                    damage = 160,
                    radius = 300,
                    stun_duration = 0.5,
                    shake_count = 4,
                    up_velocity = 1000,
                    dive_speed = 5000,
                    cooldown = 120
                }
            }
        },

        ["senju_porte_lumiere"] = {
            name = "Porte de Lumière",
            rank = "S",
            max_level = 1,
            prereq_jutsu = "senju_cataclysme",
            prereq_grade = "jonin",
            skill_point_cost = 3,
            icon = "ark_clans_hd/senju_porte_lumiere",

            levels = {
                [1] = {
                    description = "Lance un parchemin scellé vers l'avant. S'il touche un ennemi, trois Torii de lumière s'abattent du ciel sur sa position, le clouant au sol (stun) et infligeant des dégâts.",
                    chakra_cost = 90,
                    cooldown = 40,
                    damage = 100,
                    ProjectileSpeed = 2200,
                    HitboxScale = 30,
                    MaxDistance = 2500,
                    projectile_delay = 0.45,
                    torii_duration = 3,
                }
            }
        }

    }
}

ARK_CLANS["Hyuga"] = {
    name = "Hyuga",
    description = "Clan du Byakugan.",
    jutsu_tree = {

        ["hyuga_deferlement"] = {
            name = "Déferlement du Hakke",
            rank = "E",
            max_level = 3,
            prereq_jutsu = nil,
            prereq_grade = "genin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/hyuga_deferlement",

            levels = {
                [1] = {
                    description = "Projette un violent déferlement Juken qui ralentit les ninjas touchés.",
                    chakra_cost = 60,
                    damage = 180,
                    slow = 0.75,
                    slow_duration = 10,
                    range = 1000,
                    radius = 40,
                    knockback = 300,
                    cooldown = 50
                },
                [2] = {
                    description = "Déferlement renforcé.",
                    chakra_cost = 50,
                    damage = 220,
                    slow = 0.75,
                    slow_duration = 10,
                    range = 1000,
                    radius = 40,
                    knockback = 300,
                    cooldown = 35
                },
                [3] = {
                    description = "Déferlement maîtrisé du Hakke.",
                    chakra_cost = 40,
                    damage = 250,
                    slow = 0.75,
                    slow_duration = 10,
                    range = 1000,
                    radius = 40,
                    knockback = 300,
                    cooldown = 20
                }
            }
        },

        ["hyuga_64"] = {
            name = "64 Poings du Hakke",
            rank = "D",
            max_level = 3,
            prereq_jutsu = "hyuga_deferlement",
            prereq_grade = "chunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/hyuga_64",

levels = {
    [1] = {
        chakra_cost     = 55,
        cooldown        = 30,
        hit_count       = 64,
        close_tenketsu  = 20,
        damage_per_hit  = 300 / 64,
        chakra_per_hit  = 400 / 64,
        hit_interval    = 0.15,
        range           = 120,
    },
    [2] = {
        chakra_cost     = 70,
        cooldown        = 35,
        hit_count       = 64,
        close_tenketsu  = 38,
        damage_per_hit  = 350 / 64,
        chakra_per_hit  = 425 / 64,
        hit_interval    = 0.15,
        range           = 120,
    },
    [3] = {
        chakra_cost     = 85,
        cooldown        = 45,
        hit_count       = 64,
        close_tenketsu  = 64,
        damage_per_hit  = 400 / 64,
        chakra_per_hit  = 500 / 64,
        hit_interval    = 0.15,
        range           = 120,
    }
}
        },

        ["hyuga_paumes_agiles"] = {
            name = "Paumes Agiles",
            rank = "C",
            max_level = 2,
            prereq_jutsu = "hyuga_64",
            prereq_grade = "kakunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/hyuga_paumes_agiles",

            levels = {
                [1] = {
                    description = "Enveloppe vos mains de chakra. Boost degats melee +75% (cap 260), drain chakra, ferme des tenketsu et bump a chaque coup pendant 10s.",
                    chakra_cost = 60,
                    duration = 10,
                    damage_bonus = 0.75,
                    damage_max = 260,
                    chakra_drain = 50,
                    close_tenketsu_per_hit = 3,
                    vertical_bump = 50,
                    horizontal_bump = 40,
                    cooldown = 30
                },
                [2] = {
                    description = "Paumes Agiles Avancees. Drain de chakra reduit, plus de tenketsu fermes et effet renforce.",
                    chakra_cost = 50,
                    duration = 10,
                    damage_bonus = 0.75,
                    damage_max = 260,
                    chakra_drain = 35,
                    close_tenketsu_per_hit = 5,
                    vertical_bump = 50,
                    horizontal_bump = 40,
                    cooldown = 25
    }
}
        },

["hyuga_tourbillon"] = {
    name = "Tourbillon du Hakke",
    rank = "B",
    max_level = 5,
    prereq_jutsu = "hyuga_paumes_agiles",
    prereq_grade = "tokubetsu_jonin",
    skill_point_cost = 1,
    icon = "ark_clans_hd/hyuga_tourbillon",

    levels = {
        [1] = { chakra_cost = 200, damage = 50, push = 100, cooldown = 60, duration = 2, ticks = 3, reflect_pct = 0.10 , walk_share = 0.55, radius = 300 },
        [2] = { chakra_cost = 190, damage = 50, push = 150, cooldown = 55, duration = 2.5, ticks = 3, reflect_pct = 0.15 , walk_share = 0.55, radius = 300 },
        [3] = { chakra_cost = 180, damage = 50, push = 200, cooldown = 50, duration = 3, ticks = 4, reflect_pct = 0.20 , walk_share = 0.55, radius = 300 },
        [4] = { chakra_cost = 170, damage = 50, push = 250, cooldown = 45, duration = 3.5, ticks = 4, reflect_pct = 0.25 , walk_share = 0.55, radius = 300 },
        [5] = { chakra_cost = 160, damage = 50, push = 300, cooldown = 40, duration = 4, ticks = 5, reflect_pct = 0.30 , walk_share = 0.55, radius = 300 },
    }
},

        ["hyuga_128"] = {
            name = "128 Poings du Hakke",
            rank = "S",
            max_level = 3,
            prereq_jutsu = "hyuga_tourbillon",
            prereq_grade = "jonin",
            skill_point_cost = 2,
            icon = "ark_clans_hd/hyuga_128",

levels = {
    [1] = {
        chakra_cost     = 55,
        cooldown        = 40,
        hit_count       = 128,
        close_tenketsu  = 32,
        damage_per_hit  = 500 / 128,
        chakra_per_hit  = 450 / 128,
        hit_interval    = 0.1,
        range           = 120,
    },
    [2] = {
        chakra_cost     = 70,
        cooldown        = 50,
        hit_count       = 128,
        close_tenketsu  = 62,
        damage_per_hit  = 510 / 128,
        chakra_per_hit  = 470 / 128,
        hit_interval    = 0.1,
        range           = 120,
    },
    [3] = {
        chakra_cost     = 85,
        cooldown        = 60,
        hit_count       = 128,
        close_tenketsu  = 128,
        damage_per_hit  = 550 / 128,
        chakra_per_hit  = 500 / 128,
        hit_interval    = 0.1,
        range           = 120,
    }
}
        }

    }
}

ARK_CLANS["Chinoike"] = {
    name = "Chinoike",
    description = "Clan du Ketsuryûgan, spécialisé dans la manipulation du sang.",
    jutsu_tree = {

["chinoike_pluie_sang"] = {
    name = "Pluie de Sang",
    rank = "E",
    max_level = 4,
    prereq_jutsu = nil,
    prereq_grade = "genin",
    skill_point_cost = 1,
    icon = "ark_clans_hd/chinoike_pluie_sang",

    levels = {
        [1] = {
            description = "Fait tomber une pluie de sang sur une zone. Les victimes subissent un saignement lent.",
            chakra_cost = 20,
            cooldown = 30,
            duration = 5,
            tick_rate = 2,
            -- Rayon REEL de la zone : le handler ne le transmettait pas, l'entite
            -- tombait sur son repli de 1200 et les 2000 affiches n'agissaient pas.
            radius = 1200,
            range = 500,
            damage = 10,
            heal = 4
        },
        [2] = {
            description = "La pluie de sang devient plus dense, augmentant les dégâts.",
            chakra_cost = 30,
            cooldown = 35,
            duration = 8,
            tick_rate = 2,
            radius = 1200,
            range = 550,
            damage = 15,
            heal = 6
        },
        [3] = {
            description = "Intensification du saignement.",
            chakra_cost = 40,
            cooldown = 40,
            duration = 10,
            tick_rate = 1.5,
            radius = 1200,
            range = 600,
            damage = 20,
            heal = 8
        },
        [4] = {
            description = "La pluie de sang atteint sa forme parfaite, infligeant de lourds saignements.",
            chakra_cost = 50,
            cooldown = 45,
            duration = 12,
            tick_rate = 1,
            radius = 1200,
            range = 650,
            damage = 25,
            heal = 10
        }
    }
},

        ["chinoike_marre"] = {
            name = "Marre Sanguine",
            rank = "D",
            max_level = 4,
            prereq_jutsu = "chinoike_pluie_sang",
            prereq_grade = "chunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/chinoike_marre",

levels = {
    [1] = { chakra_cost = 55, slow_percent = 30, duration = 5, cooldown = 25, bleed = 30, pull = 50, heal = 60 },
    [2] = { chakra_cost = 70, slow_percent = 35, duration = 6, cooldown = 35, bleed = 40, pull = 60, heal = 70 },
    [3] = { chakra_cost = 85, slow_percent = 40, duration = 7, cooldown = 45, bleed = 50, pull = 70, heal = 80 },
    [4] = { chakra_cost = 100, slow_percent = 45, duration = 8, cooldown = 55, bleed = 60, pull = 80, heal = 90 }
}
        },

        ["chinoike_explosion_sang"] = {
            name = "Explosion de Sang",
            rank = "C",
            max_level = 4,
            prereq_jutsu = "chinoike_marre",
            prereq_grade = "kakunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/chinoike_explosion_sang",

            levels = {
                [1] = {
                    description = "Marque la cible la plus proche du réticule (~10 m) : pendant 10 s, tous les dégâts qu'elle subit de votre part sont comptés ; à la fin, explosion de sang infligeant un pourcentage de ce total.",
                    chakra_cost = 45,
                    cooldown = 35,
                    mark_duration = 10,
                    target_range = 400,
                    aim_cone = 0.88,
                    damage_percent = 0.10,
                    max_explosion_damage = 800
                },
                [2] = {
                    description = "Même principe, pourcentage et plafond d'explosion un peu plus élevés.",
                    chakra_cost = 55,
                    cooldown = 38,
                    mark_duration = 10,
                    target_range = 420,
                    aim_cone = 0.88,
                    damage_percent = 0.12,
                    max_explosion_damage = 1000
                },
                [3] = {
                    description = "Marque plus tolérante, explosion plus violente.",
                    chakra_cost = 65,
                    cooldown = 42,
                    mark_duration = 10,
                    target_range = 440,
                    aim_cone = 0.86,
                    damage_percent = 0.14,
                    max_explosion_damage = 1200
                },
                [4] = {
                    description = "Maîtrise : portée et rendement maximums.",
                    chakra_cost = 75,
                    cooldown = 48,
                    mark_duration = 10,
                    target_range = 480,
                    aim_cone = 0.85,
                    damage_percent = 0.16,
                    max_explosion_damage = 1500
                }
}
        },

        ["arkaia_chinoike_brouillard"] = {
            name = "Brouillard Sanguin",
            rank = "B",
            max_level = 4,
            prereq_jutsu = "chinoike_explosion_sang",
            prereq_grade = "tokubetsu_jonin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/arkaia_chinoike_brouillard",

    levels = {
        [1] = { chakra_cost = 55, slow_percent = 30, duration = 15, cooldown = 25, bleed =  50, pull = 40, heal = 55 },
        [2] = { chakra_cost = 70, slow_percent = 35, duration = 20, cooldown = 35, bleed =  60, pull = 45, heal = 70 },
        [3] = { chakra_cost = 85, slow_percent = 40, duration = 25, cooldown = 45, bleed =  70, pull = 50, heal = 85 },
        [4] = { chakra_cost = 100, slow_percent = 45, duration = 30, cooldown = 55, bleed = 80, pull = 55, heal = 100 }
    }
},

        ["chinoike_dragon"] = {
            name = "Dragon Sanguin",
            rank = "S",
            max_level = 5,
            prereq_jutsu = "arkaia_chinoike_brouillard",
            prereq_grade = "jonin",
            skill_point_cost = 2,
            icon = "ark_clans_hd/chinoike_dragon",

            levels = {
                [1] = {
                    description = "Invocation d’un dragon de sang contrôlé par le Ketsuryûgan.",
                    chakra_cost = 150,
                    damage = 320,
                    -- aoe = rayon REEL de l'impact au sol (il valait 300 en dur dans
                    -- chinoike_dragon.lua, les 500 affiches au panel n'agissaient pas).
                    -- heal = PV fixes rendus au lanceur par ennemi reellement touche.
                    aoe = 300,
                    heal = 80,
                    duration = 15,
                    cooldown = 80
                },

                [2] = {
                    description = "Le dragon devient plus rapide et plus destructeur.",
                    chakra_cost = 200,
                    damage = 360,
                    aoe = 300,
                    heal = 90,
                    duration = 16,
                    cooldown = 100
                },

                [3] = {
                    description = "Le dragon gagne une puissance explosive accrue.",
                    chakra_cost = 250,
                    damage = 400,
                    aoe = 300,
                    heal = 100,
                    duration = 17,
                    cooldown = 120
                },

                [4] = {
                    description = "La forme draconique augmente en stabilité et en force.",
                    chakra_cost = 300,
                    damage = 440,
                    aoe = 300,
                    heal = 110,
                    duration = 18,
                    cooldown = 140
                },

                [5] = {
                    description = "Forme ultime : le dragon atteint son plein potentiel sanguin.",
                    chakra_cost = 350,
                    damage = 480,
                    aoe = 300,
                    heal = 120,
                    duration = 20,
                    cooldown = 160
                }
            }
        }
    }
}

ARK_CLANS["Mugen"] = {
    name = "Mugen",
    description = "Clan d'illusion spécialiste des distorsions sensorielles et mentales.",
    jutsu_tree = {

        ["arkaia_aura"] = {
            name = "Aura Néantique",
            rank = "E",
            max_level = 3,
            prereq_jutsu = nil,
            prereq_grade = "genin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/arkaia_aura",

            levels = {
                [1] = {
                    description = "Zone de gaz neurotoxique. Dégâts et ralentissement continus.",
                    chakra_cost = 25,
                    cooldown = 35,
                    duration = 8,
                    tick_damage = 35,
                    slow_percent = 80,
                    radius = 350
                },
                [2] = {
                    description = "Extension de l'aura.",
                    chakra_cost = 35,
                    cooldown = 35,
                    duration = 10,
                    tick_damage = 45,
                    slow_percent = 100,
                    radius = 400
                },
                [3] = {
                    description = "Aura mortelle.",
                    chakra_cost = 50,
                    cooldown = 35,
                    duration = 12,
                    tick_damage = 60,
                    slow_percent = 140,
                    radius = 500
                }
            }
        },

        ["mugen_resonance"] = {
            name = "Mugen – Résonance Obscure",
            rank = "D",
            max_level = 5,
            prereq_jutsu = "arkaia_aura",
            prereq_grade = "chunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/mugen_resonance",

            levels = {
                [1] = {
                    description = "Zone d'illusion qui inverse les mouvements.",
                    chakra_cost = 45,
                    cooldown = 35,
                    duration = 5,
                    damage = 80,
                    max_targets = 3,
                    radius = 350
                },
                [2] = {
                    description = "Inversion renforce.",
                    chakra_cost = 55,
                    cooldown = 35,
                    duration = 6,
                    damage = 95,
                    max_targets = 4,
                    radius = 400
                },
                [3] = {
                    description = "Distorsion sensorielle intense.",
                    chakra_cost = 65,
                    cooldown = 35,
                    duration = 7,
                    damage = 110,
                    max_targets = 6,
                    radius = 450
                },
                [4] = {
                    description = "Résonance étendue.",
                    chakra_cost = 75,
                    cooldown = 35,
                    duration = 8,
                    damage = 130,
                    max_targets = 8,
                    radius = 500
                },
                [5] = {
                    description = "Maîtrise totale.",
                    chakra_cost = 85,
                    cooldown = 35,
                    duration = 10,
                    damage = 150,
                    max_targets = 10,
                    radius = 600
                }
            }
        },

        ["mugen_hypnose"] = {
            name = "Pupils Mugen – Hypnose",
            rank = "C",
            max_level = 5,
            prereq_jutsu = "mugen_resonance",
            prereq_grade = "kakunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/mugen_hypnose",

            levels = {
                [1] = {
                    description = "Force 1 cible à lancer 1 technique. Dégâts mentaux.",
                    chakra_cost = 50,
                    cooldown = 45,
                    radius = 300,
                    max_targets = 1,
                    jutsus_to_cast = 1,
                    damage = 50
                },
                [2] = {
                    description = "Force 2 cibles à lancer 1 technique.",
                    chakra_cost = 60,
                    cooldown = 45,
                    radius = 350,
                    max_targets = 2,
                    jutsus_to_cast = 1,
                    damage = 60
                },
                [3] = {
                    description = "Force 3 cibles à lancer 2 techniques.",
                    chakra_cost = 70,
                    cooldown = 45,
                    radius = 400,
                    max_targets = 3,
                    jutsus_to_cast = 2,
                    damage = 70
                },
                [4] = {
                    description = "Force 4 cibles à lancer 2 techniques.",
                    chakra_cost = 80,
                    cooldown = 45,
                    radius = 450,
                    max_targets = 4,
                    jutsus_to_cast = 2,
                    damage = 80
                },
                [5] = {
                    description = "Hypnose totale. Force 5 cibles. Gros dégâts.",
                    chakra_cost = 90,
                    cooldown = 45,
                    radius = 500,
                    max_targets = 5,
                    jutsus_to_cast = 3,
                    damage = 100
                }
            }
        },

        ["mugen_reclusion"] = {
            name = "Mugen – Réclusion du Vide",
            rank = "B",
            max_level = 1,
            prereq_jutsu = "mugen_hypnose",
            prereq_grade = "tokubetsu_jonin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/mugen_reclusion",

            levels = {
                [1] = {
                    description = "Duel dans le vide. La cible subit la pression du néant.",
                    chakra_cost = 200,
                    cooldown = 180,
                    duration = 20,
                    range = 700,
                    dot_damage = 50
                }
            }
        },

        ["mugen_ailes_buken"] = {
            name = "Ailes de Buken",
            rank = "S",
            max_level = 3,
            prereq_jutsu = "mugen_reclusion",
            prereq_grade = "jonin",
            skill_point_cost = 2,
            icon = "ark_clans_hd/mugen_ailes_buken",

            levels = {
                [1] = {
                    description = "Ailes mystiques permettant le vol libre et le lancer de boules de chakra obscur.",
                    chakra_cost = 200,
                    damage = 25,
                    duration = 10,
                    max_projectiles = 3,
                    max_acceleration = 1,
                    projectile_speed = 2000,
                    max_speed = 1800,
                    dash_velocity = 700,
                    flame_radius = 150,
                    cooldown = 110
                },
                [2] = {
                    description = "Ailes renforcées.",
                    chakra_cost = 250,
                    damage = 50,
                    duration = 15,
                    max_projectiles = 5,
                    max_acceleration = 2,
                    projectile_speed = 2500,
                    max_speed = 1800,
                    dash_velocity = 700,
                    flame_radius = 170,
                    cooldown = 90
                },
                [3] = {
                    description = "Ailes ultimes de Buken.",
                    chakra_cost = 300,
                    damage = 75,
                    duration = 20,
                    max_projectiles = 7,
                    max_acceleration = 3,
                    projectile_speed = 3000,
                    max_speed = 1800,
                    dash_velocity = 700,
                    flame_radius = 190,
                    cooldown = 70
                }
            }
        },
    }
}

ARK_CLANS["Kaguya"] = {
    name = "Kaguya",
    description = "Clan du Shikotsumyaku, maîtrisant la manipulation avancée des os.",
    jutsu_tree = {

["kaguya_finger_bullets"] = {
    name = "Balles d’Os",
    rank = "E",
    max_level = 3,
    prereq_jutsu = nil,
    prereq_grade = "genin",
    skill_point_cost = 1,
    icon = "ark_clans_hd/kaguya_finger_bullets",

    levels = {

        [1] = {
            description =
            "Kimimaro projette des phalanges aiguisées à grande vitesse. Les projectiles tournent et déchirent la peau, provoquant de lourds impacts à distance.",
            chakra_cost = 20,
            damage = 20,
            count = 5,
            spread = 6,
            projectile_speed = 2800,
            cooldown = 15,
            duration = 6,

            hitbox = 15
        },

        [2] = {
            description = "Salves osseuses plus denses et plus rapides.",
            chakra_cost = 30,
            damage = 40,
            count = 7,
            spread = 6,
            projectile_speed = 3000,
            cooldown = 25,
            duration = 7,

            hitbox = 15
        },

        [3] = {
            description =
            "Maîtrise des tirs : pénétration accrue et vitesse maximale.",
            chakra_cost = 40,
            damage = 60,
            count = 10,
            spread = 6,
            projectile_speed = 3000,
            cooldown = 35,
            duration = 8,

            hitbox = 15
        }
    }
},

    ["kaguya_armure"] = {
    name = "Armure Osseuse",
    rank = "D",
    max_level = 4,
    prereq_jutsu = "kaguya_finger_bullets",
    prereq_grade = "chunin",
    skill_point_cost = 1,
    icon = "ark_clans_hd/kaguya_armure",

    levels = {
        [1] = {
            description = "Une armure d’os recouvre le corps, augmentant fortement la résistance.",
            chakra_cost = 40,
            duration = 30,
            resistance = 0.30,
            speed_bonus = 30,
            thorns = 15,
            cooldown = 18
        },
        [2] = {
            description = "Os plus denses, meilleure mobilité.",
            chakra_cost = 50,
            duration = 35,
            resistance = 0.40,
            speed_bonus = 40,
            thorns = 20,
            cooldown = 18
        },
        [3] = {
            description = "Armure complète, défense élevée.",
            chakra_cost = 60,
            duration = 40,
            resistance = 0.50,
            speed_bonus = 55,
            thorns = 25,
            cooldown = 17
        },
        [4] = {
            description = "Forme parfaite : défense maximale et mobilité accrue.",
            chakra_cost = 70,
            duration = 50,
            resistance = 0.65,
            speed_bonus = 70,
            thorns = 35,
            cooldown = 5
        }
    }
},

        ["kaguya_colonne"] = {
            name = "Danse de la Clématite",
            rank = "C",
            max_level = 3,
            prereq_jutsu = "kaguya_armure",
            prereq_grade = "kakunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/kaguya_colonne",

            levels = {
                [1] = {
                    description = "Kimimaro extrait sa colonne vertébrale pour en faire une épée d'os flexible et ultra-résistante. Augmente les dégâts et la vitesse.",
                    chakra_cost = 40,
                    duration = 25,
                    speed_bonus = 15,
                    dmg_bonus = 0.05,
                    cooldown = 45,
                    attack_speed = 0.12,
                },
                [2] = {
                    description = "L'épée d'os devient plus dense et tranchante.",
                    chakra_cost = 60,
                    duration = 30,
                    speed_bonus = 25,
                    dmg_bonus = 0.010,
                    cooldown = 55,
                    attack_speed = 0.16,
                },
                [3] = {
                    description = "Maîtrise totale de la Danse de la Clématite.",
                    chakra_cost = 80,
                    duration = 35,
                    speed_bonus = 50,
                    dmg_bonus = 0.015,
                    cooldown = 70,
                    attack_speed = 0.20,
                }
            }
        },

        ["kaguya_poing_os"] = {
            name = "Poing d'Os",
            rank = "B",
            max_level = 5,
            prereq_jutsu = "kaguya_armure",
            prereq_grade = "tokubetsu_jonin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/kaguya_poing_os",

            levels = {
                [1] = {
                    description =
                    "Transforme la main droite en un poing d'os massif. Force le joueur à charger en avant ; le premier impact inflige de lourds dégâts et étourdit la cible.",
                    chakra_cost = 40,
                    damage = 100,
                    duration = 8,
                    duration_no_hit = 3,
                    speed = 600,
                    stun_duration = 1.0,
                    cooldown = 30
                },
                [2] = {
                    description =
                    "Le poing osseux devient plus dense et rapide.",
                    chakra_cost = 45,
                    damage = 130,
                    duration = 9,
                    duration_no_hit = 3.5,
                    speed = 630,
                    stun_duration = 1.1,
                    cooldown = 29
                },
                [3] = {
                    description =
                    "Charge dévastatrice, vitesse et puissance accrues.",
                    chakra_cost = 50,
                    damage = 160,
                    duration = 10,
                    duration_no_hit = 4,
                    speed = 680,
                    stun_duration = 1.2,
                    cooldown = 28
                },
                [4] = {
                    description =
                    "Poing d'os renforcé, frappe destructrice.",
                    chakra_cost = 55,
                    damage = 190,
                    duration = 11,
                    duration_no_hit = 4.5,
                    speed = 700,
                    stun_duration = 1.3,
                    cooldown = 27
                },
                [5] = {
                    description =
                    "Forme ultime : poing d'os titanesque capable de briser n'importe quelle défense.",
                    chakra_cost = 60,
                    damage = 220,
                    duration = 12,
                    duration_no_hit = 5,
                    speed = 720,
                    stun_duration = 1.5,
                    cooldown = 25
                }
            }
        },

        ["kaguya_fougeres"] = {
            name = "Danse des Jeunes Fougères",
            rank = "S",
            max_level = 5,
            prereq_jutsu = "kaguya_poing_os",
            prereq_grade = "jonin",
            skill_point_cost = 2,
            icon = "ark_clans_hd/kaguya_fougeres",

            levels = {
                [1] = {
                    description =
                    "Des milliers d'os géants surgissent du sol, transperçant toute la zone. Kimimaro peut y disparaître pour réapparaître ailleurs.",
                    chakra_cost   = 120,
                    damage        = 25,
                    aoe           = 1200,
                    duration      = 10,
                    tick_interval = 3,
                    cooldown      = 80,
                    slow_amount   = 0.7,
                    slow_duration = 1.5,
                },
                [2] = {
                    description =
                    "Plus grande densité d'os, zone meurtrière étendue.",
                    chakra_cost   = 140,
                    damage        = 35,
                    aoe           = 1400,
                    duration      = 15,
                    tick_interval = 5,
                    cooldown      = 100,
                    slow_amount   = 0.65,
                    slow_duration = 1.8,
                },
                [3] = {
                    description =
                    "Les os deviennent plus aiguisés et nombreux.",
                    chakra_cost   = 160,
                    damage        = 45,
                    aoe           = 1600,
                    duration      = 20,
                    tick_interval = 7,
                    cooldown      = 120,
                    slow_amount   = 0.6,
                    slow_duration = 2.0,
                },
                [4] = {
                    description =
                    "Forêt d'os dévastatrice, piège mortel étendu.",
                    chakra_cost   = 180,
                    damage        = 55,
                    aoe           = 1800,
                    duration      = 25,
                    tick_interval = 9,
                    cooldown      = 140,
                    slow_amount   = 0.55,
                    slow_duration = 2.2,
                },
                [5] = {
                    description =
                    "Maîtrise ultime : déploiement massif d'os, destruction totale du terrain.",
                    chakra_cost   = 200,
                    damage        = 65,
                    aoe           = 2000,
                    duration      = 30,
                    tick_interval = 12,
                    cooldown      = 160,
                    slow_amount   = 0.5,
                    slow_duration = 2.5,
                }
            }
        }

    }
}

ARK_CLANS["Hozuki"] = {
    name = "Hozuki",
    description = "Clan du village de Kiri, capable de liquéfier leur corps à volonté.",
    jutsu_tree = {

        ["hozuki_pistolet_eau"] = {
            name = "Pistolet à Eau",
            rank = "E",
            max_level = 3,
            prereq_jutsu = nil,
            prereq_grade = "genin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/hozuki_pistolet_eau",

            levels = {
                [1] = {
                    description = "Tire une balle d'eau comprime rapide.",
                    chakra_cost = 20,
                    chakra_steal = 25,
                    hitbox_world = 5,
                    damage = 40,
                    speed = 1200,
                    hitbox = 30,
                    cooldown = 10
                },
                [2] = {
                    description = "Tir d'eau plus précis et puissant.",
                    chakra_cost = 25,
                    chakra_steal = 50,
                    hitbox_world = 5,
                    damage = 60,
                    speed = 1400,
                    hitbox = 30,
                    cooldown = 15
                },
                [3] = {
                    description = "Pistolet à eau performant.",
                    chakra_cost = 30,
                    chakra_steal = 100,
                    hitbox_world = 5,
                    damage = 120,
                    speed = 1800,
                    hitbox = 30,
                    cooldown = 20
                }
            }
        },

        ["hozuki_liquefaction"] = {
            name = "Liquéfaction du Corps",
            rank = "D",
            max_level = 5,
            prereq_jutsu = "hozuki_pistolet_eau",
            prereq_grade = "chunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/hozuki_liquefaction",

            levels = {
                [1] = {
                    description = "Transforme le corps en eau pour esquiver les coups.",
                    chakra_cost = 30,
                    duration = 5,
                    cooldown = 20,
                    heal_per_tick = 15,
                    heal_tick_rate = 0.5
                },
                [2] = {
                    description = "Forme liquide plus stable.",
                    chakra_cost = 35,
                    duration = 6,
                    cooldown = 30,
                    heal_per_tick = 15,
                    heal_tick_rate = 0.5
                },
                [3] = {
                    description = "Mobilité aquatique accrue.",
                    chakra_cost = 40,
                    duration = 7,
                    cooldown = 40,
                    heal_per_tick = 15,
                    heal_tick_rate = 0.5
                },
                [4] = {
                    description = "Renforcement de la liquéfaction.",
                    chakra_cost = 45,
                    duration = 8,
                    cooldown = 50,
                    heal_per_tick = 15,
                    heal_tick_rate = 0.5
                },
                [5] = {
                    description = "Maîtrise de l'état liquide.",
                    chakra_cost = 50,
                    duration = 10,
                    cooldown = 60,
                    heal_per_tick = 15,
                    heal_tick_rate = 0.5
                }
            }
        },

        ["hozuki_clone_eau"] = {
            name = "Clone d'Eau",
            rank = "C",
            max_level = 4,
            prereq_jutsu = "hozuki_liquefaction",
            prereq_grade = "kakunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/hozuki_clone_eau",

            -- health_clone : valeurs calees sur l'ancienne formule en dur du handler
            -- (200 + niveau * 100) pour ne pas nerfer la technique en passant la lecture
            -- des PV sur la config. Ajustables librement depuis le panel d'equilibrage.
            levels = {
                [1] = {
                    description = "Crée un clone d'eau (Mizu Bunshin) pour semer la confusion. Se dissipe si l'original est frappé.",
                    chakra_cost = 50,
                    duration = 25,
                    health_clone = 300,
                    cancel_on_hit = true,
                    cooldown = 30
                },
                [2] = {
                    description = "Clone plus résistant. Se dissipe si l'original est frappé.",
                    chakra_cost = 60,
                    duration = 30,
                    health_clone = 400,
                    cancel_on_hit = true,
                    cooldown = 40
                },
                [3] = {
                    description = "Le clone peut infliger des dégâts légers. Se dissipe si l'original est frappé.",
                    chakra_cost = 70,
                    duration = 35,
                    health_clone = 500,
                    cancel_on_hit = true,
                    cooldown = 50
                },
                [4] = {
                    description = "Clone d'eau parfait. Se dissipe si l'original est frappé.",
                    chakra_cost = 80,
                    duration = 40,
                    health_clone = 600,
                    cancel_on_hit = true,
                    cooldown = 60
                }
            }
        },

        ["hozuki_armure_eau"] = {
            name = "Armure d'Eau",
            rank = "B",
            max_level = 5,
            prereq_jutsu = "hozuki_clone_eau",
            prereq_grade = "tokubetsu_jonin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/hozuki_armure_eau",

            levels = {
                [1] = {
                    description = "S'entoure d'une couche d'eau dense absorbant les chocs.",
                    chakra_cost = 60,
                    duration = 15,
                    resistance = 0.20,
                    cooldown = 45
                },
                [2] = {
                    description = "Armure plus dense.",
                    chakra_cost = 70,
                    duration = 18,
                    resistance = 0.25,
                    cooldown = 60
                },
                [3] = {
                    description = "Protection renforce.",
                    chakra_cost = 80,
                    duration = 20,
                    resistance = 0.30,
                    cooldown = 80
                },
                [4] = {
                    description = "Armure de haute pression.",
                    chakra_cost = 90,
                    duration = 25,
                    resistance = 0.35,
                    cooldown = 100
                },
                [5] = {
                    description = "Défense Hozuki ultime.",
                    chakra_cost = 100,
                    duration = 30,
                    resistance = 0.40,
                    cooldown = 110
                }
            }
        },

        ["hozuki_sphere_absorption_maree"] = {
            name = "Marée de l'Absorption Infinie",
            rank = "S",
            max_level = 3,
            prereq_jutsu = "hozuki_armure_eau",
            prereq_grade = "jonin",
            skill_point_cost = 2,
            icon = "ark_clans_hd/hozuki_sphere_absorption_maree",

            levels = {
                [1] = {
                    description = "Invoque une sphère d'eau accrochant les ennemis. La pression ralentit les cibles et amplifie les dégâts subis.",
                    chakra_cost = 150,
                    damage = 150,
                    aoe = 400,
                    duration = 10,
                    cooldown = 200,
                    pull_force = 100,
                    stun_duration = 1.5,
                    stun_cooldown = 4.0,
                    slow_amount = 1,   -- mult de vitesse dans la sphere : 1 = aucun ralentissement (jeu d'avant le 08/12)
                },
                [2] = {
                    description = "Le tourbillon de la mare prend en force, rendant la fuite des plus périlleuses.",
                    chakra_cost = 200,
                    damage = 250,
                    aoe = 500,
                    duration = 12,
                    cooldown = 180,
                    pull_force = 150,
                    stun_duration = 2.0,
                    stun_cooldown = 4.0,
                    slow_amount = 1,
                },
                [3] = {
                    description = "Forme ultime de l'absorption Hozuki. Une prison inéluctable où la pression broie les corps et annihile toute résistance.",
                    chakra_cost = 250,
                    damage = 350,
                    aoe = 600,
                    duration = 15,
                    cooldown = 150,
                    pull_force = 200,
                    stun_duration = 2.5,
                    stun_cooldown = 4.0,
                    slow_amount = 1,
                }
            }
        }

    }
}

ARK_CLANS["Uzumaki"] = {
    name = "Uzumaki",
    description = "Clan légendaire maître du Fuinjutsu, possédant une vitalité hors norme et un chakra écrasant. Spécialisé dans l'entrave, la suppression et les sceaux interdits.",
    jutsu_tree = {
        ["uzumaki_chaines"] = {
            name = "Chaînes de Chakra",
            rank = "E",
            max_level = 5,
            prereq_jutsu = nil,
            prereq_grade = "genin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/uzumaki_chaines",
            levels = {
                [1] = {
                    description = "Invoque des chaines de chakra immobilisant la cible.",
                    chakra_cost   = 25,
                    damage        = 20,
                    root_duration = 1.5,
                    max_targets   = 1,
                    range         = 1400,
                    chain_radius  = 220,
                    cooldown      = 20
                },
                [2] = {
                    chakra_cost   = 30,
                    damage        = 30,
                    root_duration = 2,
                    max_targets   = 2,
                    range         = 1450,
                    chain_radius  = 300,
                    cooldown      = 25
                },
                [3] = {
                    chakra_cost   = 35,
                    damage        = 40,
                    root_duration = 2.5,
                    max_targets   = 2,
                    range         = 1500,
                    chain_radius  = 350,
                    cooldown      = 30
                },
                [4] = {
                    chakra_cost   = 40,
                    damage        = 50,
                    root_duration = 3,
                    max_targets   = 3,
                    range         = 1550,
                    chain_radius  = 400,
                    cooldown      = 35
                },
                [5] = {
                    chakra_cost   = 45,
                    damage        = 60,
                    root_duration = 3.5,
                    max_targets   = 3,
                    range         = 1600,
                    chain_radius  = 450,
                    cooldown      = 40
                }
            }
        },

        ["uzumaki_cocon"] = {
            name = "Cocon de Fuinjutsu",
            rank = "D",
            max_level = 5,
            prereq_jutsu = "uzumaki_chaines",
            prereq_grade = "chunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/uzumaki_cocon",

            levels = {
                [1] = {
                    description          = "Crée un cocon de sceaux protecteurs, rendant l'utilisateur invulnérable et lui permettant de se régénérer.",
                    cocon_chakra_cost    = 50,
                    cocon_duration       = 5,
                    cocon_heal_per_tick  = 15,
                    cocon_heal_tick_rate = 0.5,
                    cocon_chakra_regen   = 10,
                    cocon_cooldown       = 25,
                },
                [2] = {
                    description          = "Le cocon se stabilise, la régénération s'accélère légèrement.",
                    cocon_chakra_cost    = 60,
                    cocon_duration       = 7,
                    cocon_heal_per_tick  = 20,
                    cocon_heal_tick_rate = 0.5,
                    cocon_chakra_regen   = 15,
                    cocon_cooldown       = 35,
                },
                [3] = {
                    description          = "Maîtrise intermédiaire du Fuinjutsu — protection totale et régénération soutenue.",
                    cocon_chakra_cost    = 70,
                    cocon_duration       = 9,
                    cocon_heal_per_tick  = 25,
                    cocon_heal_tick_rate = 0.5,
                    cocon_chakra_regen   = 20,
                    cocon_cooldown       = 45,
                },
                [4] = {
                    description          = "Cocon Uzumaki renforcé — la régénération devient redoutable.",
                    cocon_chakra_cost    = 80,
                    cocon_duration       = 11,
                    cocon_heal_per_tick  = 30,
                    cocon_heal_tick_rate = 0.5,
                    cocon_chakra_regen   = 25,
                    cocon_cooldown       = 55,
                },
                [5] = {
                    description          = "Cocon parfait : invulnérabilité totale et régénération maximale.",
                    cocon_chakra_cost    = 90,
                    cocon_duration       = 13,
                    cocon_heal_per_tick  = 40,
                    cocon_heal_tick_rate = 0.5,
                    cocon_chakra_regen   = 35,
                    cocon_cooldown       = 65,
                },
            }
        },

        ["uzumaki_sceau"] = {
            name = "Morsure de Soin",
            rank = "C",
            max_level = 5,
            prereq_jutsu = "uzumaki_cocon",
            prereq_grade = "kakunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/uzumaki_sceau",

            levels = {
                [1] = {
                    description = "Fonce vers un allié et le soigne d’une morsure vitalisante.",
                    chakra_cost = 45,
                    heal_amount = 80,
                    speed = 700,
                    duration_no_hit = 4,
                    cooldown = 40
                },
                [2] = {
                    description = "La ruée est plus vive et le soin plus puissant.",
                    chakra_cost = 55,
                    heal_amount = 110,
                    speed = 750,
                    duration_no_hit = 4,
                    cooldown = 50
                },
                [3] = {
                    description = "Maîtrise intermédiaire de la morsure curative.",
                    chakra_cost = 65,
                    heal_amount = 145,
                    speed = 800,
                    duration_no_hit = 5,
                    cooldown = 60
                },
                [4] = {
                    description = "Morsure profonde, régénération importante.",
                    chakra_cost = 75,
                    heal_amount = 185,
                    speed = 850,
                    duration_no_hit = 5,
                    cooldown = 70
                },
                [5] = {
                    description = "Morsure de soin parfaite, vitalité restaurée en un éclair.",
                    chakra_cost = 85,
                    heal_amount = 230,
                    speed = 900,
                    duration_no_hit = 5,
                    cooldown = 80
                }
            }
        },

        ["uzumaki_effroi"] = {
            name = "Effroi Uzumaki",
            rank = "B",
            max_level = 5,
            prereq_jutsu = "uzumaki_sceau",
            prereq_grade = "tokubetsu_jonin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/uzumaki_effroi",

            levels = {
                [1] = {
                    description        = "Aura de terreur ralentissant les ennemis (50%) et renvoyant 15% des dégâts de jutsus reçus.",
                    effroi_chakra_cost  = 50,
                    effroi_slow_percent = 0.50,
                    effroi_radius       = 300,
                    effroi_duration     = 8,
                    effroi_reflect_pct  = 0.15,
                    effroi_cooldown     = 50,
                },
                [2] = {
                    description        = "L'aura s'intensifie — zone élargie, 20% des dégâts de jutsus renvoyés.",
                    effroi_chakra_cost  = 60,
                    effroi_slow_percent = 0.50,
                    effroi_radius       = 350,
                    effroi_duration     = 10,
                    effroi_reflect_pct  = 0.20,
                    effroi_cooldown     = 55,
                },
                [3] = {
                    description        = "Maîtrise intermédiaire — portée accrue, 25% des dégâts de jutsus renvoyés.",
                    effroi_chakra_cost  = 70,
                    effroi_slow_percent = 0.50,
                    effroi_radius       = 400,
                    effroi_duration     = 12,
                    effroi_reflect_pct  = 0.25,
                    effroi_cooldown     = 65,
                },
                [4] = {
                    description        = "Effroi avancé — aura oppressante et 30% des dégâts de jutsus renvoyés.",
                    effroi_chakra_cost  = 80,
                    effroi_slow_percent = 0.50,
                    effroi_radius       = 450,
                    effroi_duration     = 15,
                    effroi_reflect_pct  = 0.30,
                    effroi_cooldown     = 70,
                },
                [5] = {
                    description        = "Effroi absolu — aura dévastatrice, 40% des dégâts de jutsus renvoyés.",
                    effroi_chakra_cost  = 90,
                    effroi_slow_percent = 0.50,
                    effroi_radius       = 500,
                    effroi_duration     = 18,
                    effroi_reflect_pct  = 0.40,
                    effroi_cooldown     = 75,
                },
            }
        },

        ["uzumaki_shinigami"] = {
            name = "Invocation du Dieu de la Mort",
            rank = "S",
            max_level = 5,
            prereq_jutsu = "uzumaki_effroi",
            prereq_grade = "jonin",
            skill_point_cost = 2,
            icon = "ark_clans_hd/uzumaki_shinigami",

            levels = {
                [1] = {
                    description = "Invoque partiellement le Shinigami pour drainer l'âme de la cible.",
                    chakra_cost = 120,
                    damage = 150,
                    self_damage = 20,
                    seal_duration = 15,
                    stun_duration = 15,
                    cooldown = 80
                },
                [2] = {
                    description = "Le lien avec le Shinigami s'intensifie.",
                    chakra_cost = 140,
                    damage = 200,
                    self_damage = 25,
                    seal_duration = 15,
                    stun_duration = 15,
                    cooldown = 100
                },
                [3] = {
                    description = "Maîtrise intermédiaire du sceau interdit.",
                    chakra_cost = 160,
                    damage = 250,
                    self_damage = 30,
                    seal_duration = 15,
                    stun_duration = 15,
                    cooldown = 120
                },
                [4] = {
                    description = "Invocation avancée du Dieu de la Mort.",
                    chakra_cost = 180,
                    damage = 300,
                    self_damage = 35,
                    seal_duration = 15,
                    stun_duration = 15,
                    cooldown = 140
                },
                [5] = {
                    description = "Rituel ultime Uzumaki. Le Shinigami réclame une lourde offrande.",
                    chakra_cost = 200,
                    damage = 350,
                    self_damage = 40,
                    seal_duration = 15,
                    stun_duration = 15,
                    cooldown = 160
                }
            }
        }
    }
}

ARK_CLANS["Yamanaka"] = {
    name = "Yamanaka",
    description = "Clan spécialisé dans les techniques mentales et le transfert d'esprit.",
    -- L'ARBRE SUIT LA FORME DES AUTRES CLANS (13/12/2026). Slayn : « Vérifie que l'ensemble de
    -- l'arbre compétences des jutsu Yamanaka se suivent bien comme les autres ».
    -- C'etait le seul clan a plusieurs techniques sans AUCUN prereq_jutsu, avec des rangs dans le
    -- desordre (deux C apres un B et un A). Le panel ne propose le champ « Jutsu prerequis » que si
    -- le code en declare un (sh_equilibrage.lua) : l'equilibreur ne pouvait donc pas regler la
    -- chaine. Ordre retenu :
    --   Transposition E genin -> Telepathie D chunin -> Chute de l'Esprit C kakunin
    --   -> Geole de Paille A tokubetsu_jonin -> Deconnexion des Esprits S jonin.
    -- La SONDE MENTALE est une BRANCHE : technique RP, au meme palier que la Chute (C, kakunin),
    -- elle demande la Telepathie comme elle, et rien ne la demande. Slayn (13/12, 17:45) : « j'ai
    -- mis 2 techniques au même rang, parce qu'il y en a une, c'est une technique roleplay, en fait.
    -- Du coup, elle n'a pas vraiment d'impact, donc je l'ai mis au même rang ».
    -- Chaque technique de la voie principale demande la precedente (comme les autres clans) ; le
    -- niveau max est porte a 5 par ARK_EQ (NIVEAUX_MIN). Rangs et grades restent reglables au
    -- panel, qui prime.
    jutsu_tree = {

        -- Transposition (Shintenshin no Jutsu).
        -- L'esprit du lanceur investit le corps de la cible : il le pilote et
        -- puise dans SON chakra, pendant que son propre corps reste inerte et
        -- vulnérable. La cible peut se débattre pour reprendre la main.
        -- Toutes les valeurs ci-dessous sont réglables au panneau d'équilibrage.
        ["yamanaka_transposition"] = {
            name = "Transposition Yamanaka",
            rank = "E",
            max_level = 3,
            prereq_jutsu = nil,
            prereq_grade = "genin",
            skill_point_cost = 3,
            icon = "ark_clans_hd/yamanaka_transposition",

            levels = {
                [1] = {
                    description = "Projette son esprit dans le corps d'une cible pour en prendre le contrôle. Le corps du lanceur reste sans défense.",
                    chakra_cost            = 90,
                    cooldown               = 180,
                    duration               = 8,
                    range                  = 700,
                    -- Visee : la cible sous le reticule, sinon le joueur ennemi le plus proche de la ligne de visee
                    -- dans cette tolerance (report #15/#54 : un clone ou un allie devant arretait le rayon).
                    aim_tolerance_meters   = 1.5,
                    -- Au-delà, l'esprit ne tient plus le lien. Ce plafond garde
                    -- aussi les deux joueurs mutuellement visibles côté réseau.
                    max_link_range         = 1100,
                    -- Chakra brûlé sur la CIBLE, par seconde.
                    drain_per_sec          = 8,
                    drain_tick             = 0.5,
                    -- Un corps trop vide ne peut pas être investi.
                    min_target_chakra      = 25,
                    -- Résistance : la cible reproduit les séquences du QTE pour
                    -- remplir sa jauge de volonté et rompre l'emprise.
                    -- QTE : la cible reproduit une sequence de directions.
                    qte_sequence_length    = 4,
                    qte_min_press_interval = 0.15,
                    -- Grades AU-DESSUS du lanceur toleres (vers le bas : aucune limite).
                    -- 0 = meme grade uniquement ; absent = aucune limite.
                    max_grade_gap          = 1,
                    -- Plan d'ecran du clan au lancement (meme visuel que le sceau).
                    -- Envoye UNIQUEMENT a la cible : c'est son esprit qui est
                    -- envahi. Pas de rayon, donc : il n'y a aucun temoin.
                    screen_plate_duration          = 2.6,
                    screen_plate_fade_in_duration  = 0.6,
                    screen_plate_fade_out_duration = 1.0,
                    body_move_speed        = 400,
                    -- Le corps inerte du lanceur encaisse double.
                    caster_damage_amp      = 2.0,
                    break_damage_threshold = 40,
                    post_break_stun        = 2.5,
                    post_break_stun_target = 1.5,
                    cast_lock              = 1.4,
                },
                [2] = {
                    description = "Emprise plus longue et plus solide sur l'esprit de la cible.",
                    chakra_cost            = 85,
                    cooldown               = 160,
                    duration               = 12,
                    range                  = 900,
                    aim_tolerance_meters   = 1.5,
                    max_link_range         = 1400,
                    drain_per_sec          = 6,
                    drain_tick             = 0.5,
                    min_target_chakra      = 25,
                    qte_sequence_length    = 5,
                    qte_min_press_interval = 0.15,
                    -- Grades AU-DESSUS du lanceur toleres (vers le bas : aucune limite).
                    -- 0 = meme grade uniquement ; absent = aucune limite.
                    max_grade_gap          = 2,
                    screen_plate_duration          = 2.6,
                    screen_plate_fade_in_duration  = 0.6,
                    screen_plate_fade_out_duration = 1.0,
                    body_move_speed        = 400,
                    caster_damage_amp      = 1.75,
                    break_damage_threshold = 60,
                    post_break_stun        = 2.0,
                    post_break_stun_target = 1.5,
                    cast_lock              = 1.2,
                },
                [3] = {
                    description = "Maîtrise totale de la transposition : l'esprit s'impose et ne lâche presque plus.",
                    chakra_cost            = 80,
                    cooldown               = 140,
                    duration               = 16,
                    range                  = 1100,
                    aim_tolerance_meters   = 1.5,
                    max_link_range         = 1700,
                    drain_per_sec          = 5,
                    drain_tick             = 0.5,
                    min_target_chakra      = 25,
                    qte_sequence_length    = 6,
                    qte_min_press_interval = 0.15,
                    -- Grades AU-DESSUS du lanceur toleres (vers le bas : aucune limite).
                    -- 0 = meme grade uniquement ; absent = aucune limite.
                    max_grade_gap          = 3,
                    screen_plate_duration          = 2.6,
                    screen_plate_fade_in_duration  = 0.6,
                    screen_plate_fade_out_duration = 1.0,
                    body_move_speed        = 400,
                    caster_damage_amp      = 1.5,
                    break_damage_threshold = 80,
                    post_break_stun        = 1.5,
                    post_break_stun_target = 1.5,
                    cast_lock              = 1.0,
                },
            }
        },

        -- Télépathie (Shindenshin no Jutsu).
        -- Le Yamanaka relie plusieurs esprits, sans limite de portée : les
        -- membres s'entendent où qu'ils soient et encaissent mieux, l'esprit
        -- partagé anticipant les coups. Mais plus il y a de monde relié, plus
        -- l'attention se dilue : la résistance baisse et le lanceur s'épuise.
        ["yamanaka_telepathie"] = {
            name = "Télépathie Yamanaka",
            rank = "D",
            max_level = 3,
            prereq_jutsu = "yamanaka_transposition",
            prereq_grade = "chunin",
            skill_point_cost = 2,
            icon = "ark_clans_hd/yamanaka_telepathie",

            levels = {
                [1] = {
                    description = "Relie plusieurs esprits, à n'importe quelle distance. Les reliés s'entendent et résistent mieux aux coups. Plus le réseau est large, plus le lien se dilue.",
                    chakra_cost = 60,
                    -- Aucun temps de recharge : la technique s\'ouvre, se modifie et se ferme

                    -- librement. Le cout est ailleurs, dans l\'usure permanente du lanceur.

                    cooldown    = 0,
                    -- Aucune duree : le lien tient tant que le lanceur a du chakra, ou

                    -- jusqu\'a ce qu\'il y mette fin lui-meme.

                    duration    = 0,
                    max_members = 6,

                    -- Résistance accordée a TOUS les relies, sur TOUS les types
                    -- de degats. En pourcentage : le panneau d'equilibrage les
                    -- manipule plus facilement que des fractions.
                    resist_base_percent       = 30,
                    -- Retire par esprit relie AU-DELA du premier.
                    resist_per_member_percent = 3,
                    resist_min_percent        = 5,

                    -- Usure du lanceur : le reseau lui coute, et d'autant plus
                    -- qu'il est large. C'est ce qui empeche de relier tout le
                    -- serveur et de distribuer 30% de resistance gratuitement.
                    strain_tick               = 1,
                    strain_chakra_per_member  = 1.5,
                    -- Au-dela de ce nombre d'esprits, le lanceur saigne.
                    strain_hp_threshold       = 4,
                    strain_hp_per_member      = 1,
                },
                [2] = {
                    description = "Le lien porte plus loin dans l'esprit : plus de monde relié, plus longtemps, et une usure moindre.",
                    chakra_cost = 60,
                    -- Aucun temps de recharge : la technique s\'ouvre, se modifie et se ferme

                    -- librement. Le cout est ailleurs, dans l\'usure permanente du lanceur.

                    cooldown    = 0,
                    -- Aucune duree : le lien tient tant que le lanceur a du chakra, ou

                    -- jusqu\'a ce qu\'il y mette fin lui-meme.

                    duration    = 0,
                    max_members = 9,
                    resist_base_percent       = 35,
                    resist_per_member_percent = 3,
                    resist_min_percent        = 8,
                    strain_tick               = 1,
                    strain_chakra_per_member  = 1.2,
                    strain_hp_threshold       = 6,
                    strain_hp_per_member      = 1,
                },
                [3] = {
                    description = "Maîtrise du clan : le réseau tient une escouade entière sans que l'esprit du lanceur ne cède.",
                    chakra_cost = 60,
                    -- Aucun temps de recharge : la technique s\'ouvre, se modifie et se ferme

                    -- librement. Le cout est ailleurs, dans l\'usure permanente du lanceur.

                    cooldown    = 0,
                    -- Aucune duree : le lien tient tant que le lanceur a du chakra, ou

                    -- jusqu\'a ce qu\'il y mette fin lui-meme.

                    duration    = 0,
                    max_members = 12,
                    resist_base_percent       = 40,
                    resist_per_member_percent = 2,
                    resist_min_percent        = 10,
                    strain_tick               = 1,
                    strain_chakra_per_member  = 1,
                    strain_hp_threshold       = 8,
                    strain_hp_per_member      = 1,
                },
            }
        },

        -- Sonde Mentale.
        -- Le Yamanaka ne prend pas le corps : il descend dans la tete. Les deux
        -- esprits se retrouvent seuls dans un espace clos ou le cerveau de la
        -- cible flotte, ouvert. Le lanceur peut le TOUCHER, region par region :
        -- fouiller un souvenir, delier une langue, reveiller une peur, eteindre
        -- une vue. La cible, elle, ne peut que se debattre — chaque geste du
        -- lanceur la reveille un peu plus.
        --
        -- L'equilibre tient a une seule tension : plus le Yamanaka force, plus
        -- la coherence de la cible remonte, et plus vite il se fait ejecter.
        -- Un interrogatoire reussi est un interrogatoire econome.
        -- Chute de l'Esprit.
        -- Une impulsion breve dans le cortex vestibulaire : la cible ressent
        -- une chute violente et perd ses reperes. Elle garde TOUT — courir,
        -- frapper, lancer ses techniques — elle ne peut simplement plus le
        -- faire droit. C'est une ouverture, pas une execution.
        --
        -- POURQUOI PAS UNE PARALYSIE : un adversaire fige subit et attend ;
        -- un adversaire desoriente continue de jouer, et joue mal. Ca ouvre
        -- une garde plus surement qu'un stun, et ca laisse la partie vivante
        -- des deux cotes. Le contre-jeu est reel : rester immobile annule la
        -- rotation du deplacement.
        -- Geole de Paille.
        -- Le Yamanaka pose un pantin quelque part, a l'avance. Plus tard, il y
        -- descend : sa vue, sa visee et TOUT son arsenal partent de la, pendant
        -- que son corps reste ou il l'a laisse.
        --
        -- POURQUOI IL S'Y TELEPORTE VRAIMENT plutot que de « viser a distance » :
        -- 332 des 385 fichiers de technique lisent leur origine dans un
        -- timer, donc APRES la fin de l'appel du handler. Toute astuce qui
        -- deplacerait le lanceur le temps du cast marcherait sur 40 % des
        -- techniques et raterait les autres en silence. En etant reellement
        -- dans le pantin, il n'y a plus d'astuce : chaque projectile, chaque
        -- zone, chaque timer part du bon endroit, nativement.
        --
        -- Le prix : il est CLOUE la, visible sous la forme du pantin, sans
        -- pouvoir esquiver. Le pantin, lui, est destructible avant meme d'etre
        -- habite — c'est le contre-jeu de ceux qui le trouvent.
        ["yamanaka_geole_paille"] = {
            name = "Geôle de Paille",
            rank = "A",
            max_level = 3,
            prereq_jutsu = "yamanaka_chute_esprit",
            prereq_grade = "tokubetsu_jonin",
            skill_point_cost = 3,
            icon = "ark_clans_hd/yamanaka_geole_paille",

            levels = {
                [1] = {
                    description = "Pose un pantin dans le monde. Relancer la technique y transfere l'esprit du lanceur : il voit, vise et lance ses techniques depuis le pantin, cloue sur place. Son corps reste ou il l'a laisse — le frapper le ramene. Aller et venir est libre tant que le pantin tient.",

                    chakra_cost            = 120,
                    -- Recharge declenchee UNIQUEMENT quand le pantin est PERDU
                    -- (brise ou use), jamais a la pose ni a l'entree. Tant
                    -- qu'il tient, on y va et on en revient a volonte, et on
                    -- peut le deplacer autant qu'on veut.
                    cooldown               = 90,
                    -- Repit apres etre ressorti, avant de pouvoir y retourner.
                    -- Le va-et-vient est LIBRE et illimite tant que le pantin
                    -- tient ; ce delai empeche seulement de ressortir a la
                    -- frame ou un coup arrive pour y revenir juste apres.
                    delai_reentree         = 3,
                    -- Degats a encaisser sur le CORPS laisse derriere avant que
                    -- le fil ne casse. A 1, le moindre coup ramene le lanceur.
                    corps_seuil_rupture    = 1,
                    -- Portee de POSE du pantin.
                    range                  = 1200,
                    -- Combien de temps le pantin attend, pose, avant de
                    -- s'effriter tout seul.
                    pantin_vie             = 240,
                    -- Vitalite du pantin AVANT occupation. Une fois habite, il
                    -- n'encaisse plus rien : c'est le lanceur qui prend.
                    pantin_pv              = 100,
                    -- Distance maximale entre le corps et le pantin.
                    -- ZERO = AUCUNE LIMITE, et c'est le reglage voulu : le fil
                    -- doit tenir d'un bout a l'autre de la carte, sur n'importe
                    -- quel etage. Le curseur reste pour pouvoir en remettre une
                    -- depuis le panneau si besoin.
                    max_link_range         = 0,
                    cast_lock              = 0.8,

                    -- Chakra brule par seconde pendant l'occupation. Avec la
                    -- vie du pantin, c'est le SEUL frein : ni recharge ni cout
                    -- a l'entree, on entre et on sort autant qu'on veut.
                    drain_par_sec          = 4,
                    drain_tick             = 0.5,

                    -- Etourdissement du lanceur au retour, quel que soit le
                    -- motif : revenir dans son corps secoue.
                    retour_stun            = 1.0,
                },
                [2] = {
                    description = "Le pantin tient plus longtemps et l'esprit s'y maintient mieux.",

                    chakra_cost            = 115,
                    cooldown               = 75,
                    delai_reentree         = 2.5,
                    corps_seuil_rupture    = 1,
                    range                  = 1500,
                    pantin_vie             = 360,
                    pantin_pv              = 150,
                    max_link_range         = 0,
                    cast_lock              = 0.7,
                    drain_par_sec          = 3,
                    drain_tick             = 0.5,
                    retour_stun            = 0.8,
                },
                [3] = {
                    description = "Maîtrise du clan : le pantin devient un second corps, posé où l'on veut et habité presque sans effort.",

                    chakra_cost            = 110,
                    cooldown               = 60,
                    delai_reentree         = 2,
                    corps_seuil_rupture    = 1,
                    range                  = 1800,
                    pantin_vie             = 480,
                    pantin_pv              = 200,
                    max_link_range         = 0,
                    cast_lock              = 0.6,
                    drain_par_sec          = 2,
                    drain_tick             = 0.5,
                    retour_stun            = 0.6,
                },
            }
        },

        ["yamanaka_chute_esprit"] = {
            name = "Chute de l'Esprit",
            rank = "C",
            max_level = 3,
            prereq_jutsu = "yamanaka_telepathie",
            prereq_grade = "kakunin",
            skill_point_cost = 2,
            icon = "ark_clans_hd/yamanaka_chute_esprit",

            levels = {
                [1] = {
                    description = "Envoie une impulsion dans le cerveau adverse. Frappe a longue distance. La cible ressent une chute brutale, ses reperes s'inversent et sa visee derape. Elle garde toutes ses actions.",

                    chakra_cost            = 90,
                    cooldown               = 26,
                    -- Duree ressentie du vertige. L'ecran tient a pleine
                    -- intensite jusqu'a 65 % puis se relache : c'est bien cette
                    -- valeur-la que la cible subit, pas un tiers d'elle.
                    duration               = 4.0,
                    -- LONGUE PORTEE, et c'est le point d'identite de la
                    -- technique : le Yamanaka frappe l'esprit d'ou il est, sans
                    -- jamais s'exposer. La telepathie du clan ignore deja la
                    -- distance ; celle-ci se contente de la respecter.
                    -- Reglable au panneau comme tout le reste.
                    range                  = 2200,
                    -- Tolerance de visee en METRES autour du point vise. Sans
                    -- elle il faut toucher le reticule au pixel, ce qui est
                    -- injouable en mouvement (lecon shinobu_regard_oni). Elle
                    -- monte avec la portee : a 2200 unites, une cible occupe
                    -- quelques pixels et 2 m de tolerance ne suffisent plus.
                    aim_tolerance_meters   = 2.4,
                    -- Verrou d'animation du LANCEUR. Court : il enchaine.
                    cast_lock              = 0.4,

                    -- ── Reperes inverses ────────────────────────────────
                    -- Amplitude maximale, en degres, de la rotation appliquee
                    -- au vecteur de deplacement. La cible avance, mais pas ou
                    -- elle croit. Oscille pour qu'on ne puisse pas compenser
                    -- une fois pour toutes.
                    rotation_max_deg       = 55,
                    -- Vitesse d'oscillation de cette rotation, en Hz.
                    rotation_freq          = 0.55,

                    -- ── Visee qui derape ────────────────────────────────
                    -- Derive du lacet, en degres par seconde. A corriger en
                    -- continu ; assez faible pour rester jouable.
                    derive_visee_deg_sec   = 9,

                    -- ── Chute ressentie (purement visuelle) ─────────────
                    chute_profondeur       = 46,
                    chute_tangage_deg      = 24,
                    chute_roulis_deg       = 16,
                    chute_fov_bonus        = 22,
                    -- Cadence de re-emission du tourbillon, en secondes. Plus
                    -- bas = spirale plus dense autour de la victime.
                    particule_intervalle   = 0.7,

                    -- Immunite accordee a la cible APRES l'effet, en secondes.
                    -- A ZERO : l'enchainement par deux Yamanaka est autorise,
                    -- c'est un choix assume. Le curseur reste pour pouvoir le
                    -- fermer depuis le panneau si ca derape en jeu.
                    immunite_apres         = 0,
                },
                [2] = {
                    description = "L'impulsion porte bien plus loin et desoriente plus longtemps.",

                    chakra_cost            = 105,
                    cooldown               = 22,
                    duration               = 5.0,
                    range                  = 2800,
                    aim_tolerance_meters   = 2.8,
                    cast_lock              = 0.35,

                    rotation_max_deg       = 65,
                    rotation_freq          = 0.6,
                    derive_visee_deg_sec   = 11,

                    chute_profondeur       = 54,
                    chute_tangage_deg      = 28,
                    chute_roulis_deg       = 19,
                    chute_fov_bonus        = 26,
                    particule_intervalle   = 0.6,

                    immunite_apres         = 0,
                },
                [3] = {
                    description = "Maitrise du clan : le sol se derobe si franchement que la cible ne sait plus ou est le haut.",

                    chakra_cost            = 125,
                    cooldown               = 18,
                    duration               = 6.0,
                    range                  = 3400,
                    aim_tolerance_meters   = 3.2,
                    cast_lock              = 0.3,

                    rotation_max_deg       = 75,
                    rotation_freq          = 0.65,
                    derive_visee_deg_sec   = 13,

                    chute_profondeur       = 62,
                    chute_tangage_deg      = 32,
                    chute_roulis_deg       = 22,
                    chute_fov_bonus        = 30,
                    particule_intervalle   = 0.5,

                    immunite_apres         = 0,
                },
            }
        },

        ["yamanaka_sonde_mentale"] = {
            name = "Sonde Mentale",
            -- Branche RP au palier de la Chute de l'Esprit (voir l'en-tete du clan).
            rank = "C",
            max_level = 3,
            prereq_jutsu = "yamanaka_telepathie",
            prereq_grade = "kakunin",
            -- 3 points, comme la Transposition. Un rang C qui donne 40 a 70 s
            -- de controle total ne peut pas couter moins cher qu'un rang B qui
            -- en donne 8 a 16.
            skill_point_cost = 3,
            icon = "ark_clans_hd/yamanaka_sonde_mentale",

            levels = {
                [1] = {
                    description = "Plonge dans l'esprit d'une cible. Les deux joueurs se retrouvent face a son cerveau, que le lanceur peut sonder region par region. La cible se debat pour rompre le lien.",

                    chakra_cost            = 70,
                    cooldown               = 150,
                    -- Duree de la plongee. Au-dela, le lien se defait de
                    -- lui-meme et tout le monde revient a la surface.
                    duration               = 40,
                    range                  = 400,
                    -- Les deux corps restent inertes cote a cote : passe cette
                    -- distance (deplacement force, chute, coequipier qui traine
                    -- un corps) le lien casse.
                    max_link_range         = 700,
                    cast_lock              = 1.6,
                    min_target_chakra      = 15,
                    -- Nombre de grades que la cible peut avoir AU-DESSUS du
                    -- lanceur. Vers le bas il n'y a aucune limite : un grade
                    -- superieur entre dans la tete de qui il veut.
                    -- Absent = aucune limite ; 0 = jamais plus haut que soi.
                    --
                    -- Volontairement SERRE. La technique s'ouvre des le grade
                    -- kakunin alors qu'elle donne un controle total pendant
                    -- 40 a 70 s : c'est ce plafond, et non le rang, qui
                    -- empeche un kakunin de descendre dans la tete d'un Kage.
                    max_grade_gap          = 2,

                    -- ── Cinematique ──────────────────────────────────────
                    -- Duree du plan de projection (lanceur) et de
                    -- l'engloutissement (cible). Reglables pour ajuster le
                    -- rythme sans retoucher le code.
                    intro_caster_duration  = 1.5,
                    intro_target_duration  = 1.9,
                    outro_duration         = 1.4,

                    -- ── Ressource mentale du lanceur ─────────────────────
                    -- Une SECONDE reserve, propre a la plongee : elle ne pioche
                    -- pas dans le chakra du monde reel. C'est elle qui limite le
                    -- nombre d'actes, pas le cooldown.
                    mental_pool            = 100,
                    mental_regen_per_sec   = 1.5,

                    -- ── Resistance de la cible ───────────────────────────
                    -- Coherence de depart, en pourcentage. A 100 la cible
                    -- s'arrache et le lanceur encaisse le retour.
                    resist_start           = 0,
                    -- Gagne par sequence de directions reussie.
                    resist_per_sequence    = 14,
                    -- Perdu passivement par seconde : sans ca, une cible qui
                    -- attend gagne autant qu'une cible qui lutte.
                    resist_decay_per_sec   = 1.2,
                    qte_sequence_length    = 4,
                    qte_min_press_interval = 0.14,

                    -- ── Retour de baton ──────────────────────────────────
                    backlash_damage        = 35,
                    -- Degats cumules sur l'un des deux corps inertes avant que
                    -- le fil ne casse. Un seuil et non un point unique : sinon
                    -- un tick de brulure ou une chute romprait l'interrogatoire.
                    break_damage_threshold = 25,
                    post_break_stun        = 2.5,
                    -- ZERO : on ne punit pas d'avoir ete interroge. La cible
                    -- remonte et repart. Le curseur reste, au cas ou.
                    post_break_stun_target = 0,

                    -- ── Actes, region par region ─────────────────────────
                    -- La Sonde est un outil de RENSEIGNEMENT. Aucun acte ne
                    -- blesse, n'aveugle ni ne paralyse : ce serait une autre
                    -- technique, et ca reviendrait a punir la cible d'avoir ete
                    -- prise plutot qu'a lui arracher ce qu'elle sait.
                    --
                    -- Deux familles seulement :
                    --   LIRE    coute de la concentration et REVEILLE la cible
                    --           (elle sent qu'on fouille) -> `_reveil`
                    --   PRESSER coute cher et FAIT TOMBER sa coherence, ce qui
                    --           prolonge l'interrogatoire -> `_pression`
                    --
                    -- La pression a un rendement DECROISSANT : sans ca, on la
                    -- tiendrait indefiniment et sa resistance ne servirait plus
                    -- a rien.
                    acte_cooldown             = 2.5,
                    pression_decroissance     = 0.60,

                    -- LIRE : identite RP complete.
                    acte_frontal_cout         = 8,
                    acte_frontal_reveil       = 4,

                    -- LIRE : question imposee, elle doit repondre dans le delai.
                    acte_hippocampe_cout      = 18,
                    acte_hippocampe_reveil    = 12,
                    acte_hippocampe_delai     = 25,

                    -- PRESSER : elle ne peut plus rassembler sa volonte, et
                    -- tout ce qu'elle dit arrive marque comme arrache.
                    -- COURT : la resistance est sa seule sortie.
                    acte_broca_cout           = 20,
                    acte_broca_reveil         = 6,
                    acte_broca_duree          = 8,

                    -- PRESSER : la peur ronge la volonte.
                    acte_amygdale_cout        = 16,
                    acte_amygdale_pression    = 22,

                    -- LIRE : etat physique et blessures en cours.
                    acte_parietal_cout        = 12,
                    acte_parietal_reveil      = 7,

                    -- LIRE : qui l'accompagne, ce qu'il a sous les yeux.
                    acte_occipital_cout       = 12,
                    acte_occipital_reveil     = 7,
                    -- Rayon de lecture de l'entourage, en unites.
                    acte_occipital_portee     = 1800,

                    -- LIRE : natures de chakra et volume d'arsenal.
                    acte_cervelet_cout        = 14,
                    acte_cervelet_reveil      = 9,

                    -- PRESSER : l'etreinte maximale. Chere, et journalisee.
                    acte_tronc_cout           = 34,
                    acte_tronc_pression       = 40,
                },
                [2] = {
                    description = "La plongee tient plus longtemps et la main est plus sure : les actes coutent moins et reveillent moins la cible.",

                    chakra_cost            = 68,
                    cooldown               = 130,
                    duration               = 55,
                    range                  = 500,
                    max_link_range         = 850,
                    cast_lock              = 1.4,
                    min_target_chakra      = 15,
                    max_grade_gap          = 2,

                    intro_caster_duration  = 1.5,
                    intro_target_duration  = 1.9,
                    outro_duration         = 1.4,

                    mental_pool            = 135,
                    mental_regen_per_sec   = 2.2,

                    resist_start           = 0,
                    resist_per_sequence    = 12,
                    resist_decay_per_sec   = 1.5,
                    qte_sequence_length    = 5,
                    qte_min_press_interval = 0.14,

                    backlash_damage        = 28,
                    break_damage_threshold = 35,
                    post_break_stun        = 2.0,
                    -- ZERO : on ne punit pas d'avoir ete interroge. La cible
                    -- remonte et repart. Le curseur reste, au cas ou.
                    post_break_stun_target = 0,

                    -- ── Actes, region par region ─────────────────────────
                    -- La Sonde est un outil de RENSEIGNEMENT. Aucun acte ne
                    -- blesse, n'aveugle ni ne paralyse : ce serait une autre
                    -- technique, et ca reviendrait a punir la cible d'avoir ete
                    -- prise plutot qu'a lui arracher ce qu'elle sait.
                    --
                    -- Deux familles seulement :
                    --   LIRE    coute de la concentration et REVEILLE la cible
                    --           (elle sent qu'on fouille) -> `_reveil`
                    --   PRESSER coute cher et FAIT TOMBER sa coherence, ce qui
                    --           prolonge l'interrogatoire -> `_pression`
                    --
                    -- La pression a un rendement DECROISSANT : sans ca, on la
                    -- tiendrait indefiniment et sa resistance ne servirait plus
                    -- a rien.
                    acte_cooldown             = 2.0,
                    pression_decroissance     = 0.65,

                    -- LIRE : identite RP complete.
                    acte_frontal_cout         = 7,
                    acte_frontal_reveil       = 3,

                    -- LIRE : question imposee, elle doit repondre dans le delai.
                    acte_hippocampe_cout      = 15,
                    acte_hippocampe_reveil    = 10,
                    acte_hippocampe_delai     = 30,

                    -- PRESSER : elle ne peut plus rassembler sa volonte, et
                    -- tout ce qu'elle dit arrive marque comme arrache.
                    -- COURT : la resistance est sa seule sortie.
                    acte_broca_cout           = 17,
                    acte_broca_reveil         = 5,
                    acte_broca_duree          = 11,

                    -- PRESSER : la peur ronge la volonte.
                    acte_amygdale_cout        = 14,
                    acte_amygdale_pression    = 26,

                    -- LIRE : etat physique et blessures en cours.
                    acte_parietal_cout        = 10,
                    acte_parietal_reveil      = 6,

                    -- LIRE : qui l'accompagne, ce qu'il a sous les yeux.
                    acte_occipital_cout       = 10,
                    acte_occipital_reveil     = 6,
                    -- Rayon de lecture de l'entourage, en unites.
                    acte_occipital_portee     = 1800,

                    -- LIRE : natures de chakra et volume d'arsenal.
                    acte_cervelet_cout        = 12,
                    acte_cervelet_reveil      = 7,

                    -- PRESSER : l'etreinte maximale. Chere, et journalisee.
                    acte_tronc_cout           = 30,
                    acte_tronc_pression       = 48,
                },
                [3] = {
                    description = "Maitrise du clan : l'esprit se laisse ouvrir sans presque se defendre, et le lanceur peut y rester le temps qu'il faut.",

                    chakra_cost            = 65,
                    cooldown               = 110,
                    duration               = 70,
                    range                  = 600,
                    max_link_range         = 1000,
                    cast_lock              = 1.2,
                    min_target_chakra      = 15,
                    max_grade_gap          = 3,

                    intro_caster_duration  = 1.5,
                    intro_target_duration  = 1.9,
                    outro_duration         = 1.4,

                    mental_pool            = 180,
                    mental_regen_per_sec   = 3.0,

                    resist_start           = 0,
                    resist_per_sequence    = 10,
                    resist_decay_per_sec   = 1.8,
                    qte_sequence_length    = 6,
                    qte_min_press_interval = 0.14,

                    backlash_damage        = 20,
                    break_damage_threshold = 50,
                    post_break_stun        = 1.5,
                    -- ZERO : on ne punit pas d'avoir ete interroge. La cible
                    -- remonte et repart. Le curseur reste, au cas ou.
                    post_break_stun_target = 0,

                    -- ── Actes, region par region ─────────────────────────
                    -- La Sonde est un outil de RENSEIGNEMENT. Aucun acte ne
                    -- blesse, n'aveugle ni ne paralyse : ce serait une autre
                    -- technique, et ca reviendrait a punir la cible d'avoir ete
                    -- prise plutot qu'a lui arracher ce qu'elle sait.
                    --
                    -- Deux familles seulement :
                    --   LIRE    coute de la concentration et REVEILLE la cible
                    --           (elle sent qu'on fouille) -> `_reveil`
                    --   PRESSER coute cher et FAIT TOMBER sa coherence, ce qui
                    --           prolonge l'interrogatoire -> `_pression`
                    --
                    -- La pression a un rendement DECROISSANT : sans ca, on la
                    -- tiendrait indefiniment et sa resistance ne servirait plus
                    -- a rien.
                    acte_cooldown             = 1.5,
                    pression_decroissance     = 0.70,

                    -- LIRE : identite RP complete.
                    acte_frontal_cout         = 6,
                    acte_frontal_reveil       = 2,

                    -- LIRE : question imposee, elle doit repondre dans le delai.
                    acte_hippocampe_cout      = 12,
                    acte_hippocampe_reveil    = 8,
                    acte_hippocampe_delai     = 35,

                    -- PRESSER : elle ne peut plus rassembler sa volonte, et
                    -- tout ce qu'elle dit arrive marque comme arrache.
                    -- COURT : la resistance est sa seule sortie.
                    acte_broca_cout           = 14,
                    acte_broca_reveil         = 4,
                    acte_broca_duree          = 14,

                    -- PRESSER : la peur ronge la volonte.
                    acte_amygdale_cout        = 12,
                    acte_amygdale_pression    = 30,

                    -- LIRE : etat physique et blessures en cours.
                    acte_parietal_cout        = 8,
                    acte_parietal_reveil      = 4,

                    -- LIRE : qui l'accompagne, ce qu'il a sous les yeux.
                    acte_occipital_cout       = 8,
                    acte_occipital_reveil     = 4,
                    -- Rayon de lecture de l'entourage, en unites.
                    acte_occipital_portee     = 1800,

                    -- LIRE : natures de chakra et volume d'arsenal.
                    acte_cervelet_cout        = 10,
                    acte_cervelet_reveil      = 5,

                    -- PRESSER : l'etreinte maximale. Chere, et journalisee.
                    acte_tronc_cout           = 26,
                    acte_tronc_pression       = 56,
                },
            }
        },

        -- Deconnexion des Esprits.
        -- Un dome s'ouvre autour du Yamanaka, plus petit et plus bref que celui
        -- de la barriere, et son front tranche le fil qui relie chaque esprit a
        -- son corps. Les corps restent debout, vides : ils ne bougent plus et ne
        -- font plus rien.
        --
        -- POURQUOI CE N'EST PAS UN SIMPLE ETOURDISSEMENT : la douleur ramene
        -- l'esprit (un seuil de degats), la victime se debat (chaque sequence
        -- reussie rapproche son retour), et le dome se partage — plus il coupe
        -- d'esprits, plus chacun revient vite. On achete une fenetre pour un
        -- gros coup ou un repositionnement, pas une execution d'escouade.
        -- L'escouade du lanceur et les esprits relies par sa Telepathie ne sont
        -- jamais coupes ; un mur entre le centre et la cible la protege.
        ["yamanaka_deconnexion"] = {
            name = "Déconnexion des Esprits",
            rank = "S",
            max_level = 3,
            prereq_jutsu = "yamanaka_geole_paille",
            prereq_grade = "jonin",
            skill_point_cost = 3,
            icon = "ark_clans_hd/yamanaka_deconnexion",

            levels = {
                [1] = {
                    description = "Un dôme s'ouvre autour du Yamanaka et coupe l'esprit de ceux qu'il traverse : leurs corps restent debout, vides, sans pouvoir bouger ni agir. Un coup assez fort les ramène, et ils peuvent se débattre pour revenir plus vite. Plus le dôme coupe d'esprits, plus chacun revient vite.",

                    chakra_cost            = 170,
                    cooldown               = 100,
                    -- Rayon final du dome (u) et temps qu'il met a l'atteindre.
                    -- L'onde part vite et s'essouffle : on peut encore en sortir
                    -- par un dash si l'on est au bord.
                    radius                 = 420,
                    expansion_time         = 0.9,
                    -- Coupure d'un esprit SEUL sous le dome (s). Chaque esprit en
                    -- plus retire `dilution_per_mind`, sans descendre sous
                    -- `duration_min`. Le compte se fait au lancer.
                    duration               = 3.0,
                    dilution_per_mind      = 0.35,
                    duration_min           = 1.5,
                    max_targets            = 4,
                    cast_lock              = 0.9,
                    -- Degats cumules qui ramenent l'esprit (les ticks de
                    -- brulure ou de poison ne comptent pas).
                    break_damage_threshold = 120,
                    -- La sequence de reprise apparait apres ce delai ; chaque
                    -- sequence reussie retire `qte_reduction` secondes.
                    qte_delay              = 1.0,
                    qte_sequence_length    = 4,
                    qte_min_press_interval = 0.15,
                    qte_reduction          = 0.7,
                    -- Protection contre une nouvelle Deconnexion apres le retour
                    -- (s) : deux Yamanaka ne l'enchainent pas.
                    immunite_apres         = 8,
                },
                [2] = {
                    description = "Le dôme porte plus loin et tient les esprits plus longtemps. Il faut frapper plus fort pour les ramener.",

                    chakra_cost            = 165,
                    cooldown               = 90,
                    radius                 = 500,
                    expansion_time         = 0.85,
                    duration               = 3.5,
                    dilution_per_mind      = 0.32,
                    duration_min           = 2.0,
                    max_targets            = 5,
                    cast_lock              = 0.85,
                    break_damage_threshold = 150,
                    qte_delay              = 1.0,
                    qte_sequence_length    = 5,
                    qte_min_press_interval = 0.15,
                    qte_reduction          = 0.6,
                    immunite_apres         = 8,
                },
                [3] = {
                    description = "Maîtrise du clan : le dôme s'ouvre vite et large, et les esprits coupés peinent à retrouver leur corps.",

                    chakra_cost            = 160,
                    cooldown               = 80,
                    radius                 = 580,
                    expansion_time         = 0.8,
                    duration               = 4.0,
                    dilution_per_mind      = 0.30,
                    duration_min           = 2.0,
                    max_targets            = 6,
                    cast_lock              = 0.8,
                    break_damage_threshold = 180,
                    qte_delay              = 1.0,
                    qte_sequence_length    = 5,
                    qte_min_press_interval = 0.15,
                    qte_reduction          = 0.5,
                    immunite_apres         = 8,
                },
            }
        },
    }
}

ARK_CLANS["Shikamatsu"] = {
    name = "Shikamatsu",
    description = "Clan de marionnettistes experts.",
    jutsu_tree = {
        ["shikamatsu_genin"] = {
            name = "Danse des Fils Croisés",
            rank = "E",
            max_level = 5,
            prereq_jutsu = nil,
            prereq_grade = "genin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/shikamatsu_genin",
            levels = {
                [1] = { description = "Contrôle les mouvements d'une cible avec des fils de chakra.", chakra_cost = 40, duration = 5, range = 1500, cooldown = 45 },
                [2] = { description = "Contrôle plus long et portée accrue.", chakra_cost = 45, duration = 7, range = 2000, cooldown = 42 },
                [3] = { description = "Contrôle stable.", chakra_cost = 50, duration = 9, range = 2500, cooldown = 40 },
                [4] = { description = "Maîtrise des fils.", chakra_cost = 55, duration = 11, range = 3000, cooldown = 38 },
                [5] = { description = "Marionnettiste expert.", chakra_cost = 65, duration = 12, range = 3500, cooldown = 35 }
            }
        },
        ["shikamatsu_chunin"] = {
            name = "Marionnette Humaine",
            rank = "D",
            max_level = 5,
            prereq_jutsu = "shikamatsu_genin",
            prereq_grade = "chunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/shikamatsu_chunin",
            levels = {
                [1] = { description = "Invoque une marionnette de combat solo.", chakra_cost = 60, puppet_hp = 300, damage = 40, fireball_damage = 60, fireball_cooldown = 10, duration = 20, cooldown = 80 },
                [2] = { description = "Marionnette plus robuste.", chakra_cost = 65, puppet_hp = 400, damage = 50, fireball_damage = 70, fireball_cooldown = 9, duration = 25, cooldown = 80 },
                [3] = { description = "Amélioration des matériaux.", chakra_cost = 70, puppet_hp = 500, damage = 60, fireball_damage = 80, fireball_cooldown = 8, duration = 30, cooldown = 75 },
                [4] = { description = "Marionnette d'élite.", chakra_cost = 75, puppet_hp = 650, damage = 75, fireball_damage = 90, fireball_cooldown = 7, duration = 35, cooldown = 70 },
                [5] = { description = "Maître Marionnettiste.", chakra_cost = 85, puppet_hp = 800, damage = 95, fireball_damage = 110, fireball_cooldown = 6, duration = 40, cooldown = 65 }
            }
        },
        ["shikamatsu_tokubetsu"] = {
            name = "Prison de Marionnette",
            rank = "C",
            max_level = 5,
            prereq_jutsu = "shikamatsu_chunin",
            prereq_grade = "kakunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/shikamatsu_tokubetsu",
            levels = {
                [1] = { description = "Capture une cible et la ramène au lanceur.", chakra_cost = 80, puppet_hp = 500, damage = 30, fireball_damage = 70, fireball_cooldown = 5, duration = 5, range = 800, cooldown = 45 },
                [2] = { description = "Portée et vitesse de capture accrue.", chakra_cost = 85, puppet_hp = 600, damage = 35, fireball_damage = 80, fireball_cooldown = 4.5, duration = 6, range = 1000, cooldown = 45 },
                [3] = { description = "Capture plus longue.", chakra_cost = 90, puppet_hp = 700, damage = 40, fireball_damage = 90, fireball_cooldown = 4, duration = 7, range = 1200, cooldown = 40 },
                [4] = { description = "Fers de chakra renforcés.", chakra_cost = 100, puppet_hp = 850, damage = 50, fireball_damage = 100, fireball_cooldown = 3.5, duration = 8, range = 1400, cooldown = 35 },
                [5] = { description = "Maître de la Capture.", chakra_cost = 120, puppet_hp = 1000, damage = 60, fireball_damage = 120, fireball_cooldown = 3, duration = 10, range = 1600, cooldown = 30 }
            }
        },
        ["shikamatsu_jonin"] = {
            name = "Marionnette Jonin",
            rank = "B",
            max_level = 5,
            prereq_jutsu = "shikamatsu_tokubetsu",
            prereq_grade = "tokubetsu_jonin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/shikamatsu_jonin",
            levels = {
                [1] = { description = "Invoque une marionnette Slasher (E pour Attaque Spéciale).", chakra_cost = 120, puppet_hp = 600, damage = 85, slash_cooldown = 10, duration = 30, cooldown = 90 },
                [2] = { description = "Slasher plus résistant.", chakra_cost = 130, puppet_hp = 700, damage = 90, slash_cooldown = 9, duration = 35, cooldown = 85 },
                [3] = { description = "Attaque spéciale plus fréquente.", chakra_cost = 140, puppet_hp = 800, damage = 95, slash_cooldown = 7, duration = 40, cooldown = 80 },
                [4] = { description = "Marionnette d'élite.", chakra_cost = 150, puppet_hp = 950, damage = 105, slash_cooldown = 6, duration = 45, cooldown = 75 },
                [5] = { description = "Slasher Maître.", chakra_cost = 170, puppet_hp = 1100, damage = 120, slash_cooldown = 5, duration = 50, cooldown = 60 }
            }
        },
        ["shikamatsu_rang_s"] = {
            name = "Armée de Kugutsu",
            rank = "S",
            max_level = 5,
            prereq_jutsu = "shikamatsu_jonin",
            prereq_grade = "jonin",
            skill_point_cost = 2,
            icon = "ark_clans_hd/shikamatsu_rang_s",
            levels = {
                [1] = { description = "Invoque un escadron de 5 marionnettes de combat.", chakra_cost = 250, puppet_count = 5, puppet_hp = 500, damage = 25, fireball_damage = 120, fireball_cooldown = 4, e_launch_interval = 0.25, raiton_stun = false, duration = 30, cooldown = 180 },
                [2] = { description = "Escadron plus robuste (5 marionnettes).", chakra_cost = 270, puppet_count = 5, puppet_hp = 650, damage = 25, fireball_damage = 140, fireball_cooldown = 3.5, e_launch_interval = 0.25, raiton_stun = false, duration = 35, cooldown = 180 },
                [3] = { description = "Amélioration des matériaux (5 marionnettes).", chakra_cost = 300, puppet_count = 5, puppet_hp = 800, damage = 25, fireball_damage = 160, fireball_cooldown = 3, e_launch_interval = 0.25, raiton_stun = false, duration = 45, cooldown = 160 },
                [4] = { description = "Escadron d'élite (5 marionnettes).", chakra_cost = 330, puppet_count = 5, puppet_hp = 1000, damage = 25, fireball_damage = 180, fireball_cooldown = 2.5, e_launch_interval = 0.25, raiton_stun = false, duration = 50, cooldown = 140 },
                [5] = { description = "Armée Légendaire (5 marionnettes).", chakra_cost = 370, puppet_count = 5, puppet_hp = 1200, damage = 25, fireball_damage = 200, fireball_cooldown = 2, e_launch_interval = 0.25, raiton_stun = false, duration = 60, cooldown = 120 }
            }
        },
        -- TECHNIQUE RP, HORS COMBAT. Elle ne s'achete pas : cachee de l'arbre,
        -- elle est offerte d'office des qu'une technique a marionnette est
        -- connue (`offerte_par`, lu par sv_jutsu_clan.lua). Logique et entite :
        -- shikamatsu_marionnette_rp.lua, shika_marionnette_rp.
        ["shikamatsu_marionnette_rp"] = {
            name = "Marionnette de Compagnie",
            rank = "E",
            max_level = 1,
            hidden = true,
            prereq_grade = "genin",
            skill_point_cost = 0,
            icon = "ark_clans_hd/shikamatsu_chunin",
            offerte_par = { "shikamatsu_chunin", "shikamatsu_tokubetsu", "shikamatsu_jonin", "shikamatsu_rang_s" },
            levels = {
                [1] = { description = "Ta marionnette te suit partout, sans limite de temps. Elle ne combat pas. Relance pour la ranger.", chakra_cost = 0, cooldown = 3 }
            }
        }
    }
}

ARK_CLANS["Inuzuka"] = {
    name = "Inuzuka",
    description = "Clan expert en combat synchronisé avec des canidés.",
    jutsu_tree = {
        ["inuzuka_beast_mode"] = {
            name = "Mode Bestial",
            rank = "E",
            max_level = 5,
            prereq_jutsu = nil,
            prereq_grade = "genin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/inuzuka_beast_mode",
            levels = {
                [1] = {
                    description = "Transformation bestiale augmentant la force et la vitesse.",
                    chakra_cost = 20,
                    chakra_per_second = 0,
                    duration = 45,
                    cooldown = 35,
                    buffs = {
                        speed_bonus = 50,
                        dmg_physical = 20,
                        attack_speed_bonus = 0.20
                    }
                },
                [2] = {
                    description = "Synchronisation canine améliorée.",
                    chakra_cost = 25,
                    chakra_per_second = 0,
                    duration = 45,
                    cooldown = 35,
                    buffs = {
                        speed_bonus = 65,
                        dmg_physical = 30,
                        attack_speed_bonus = 0.25
                    }
                },
                [3] = {
                    description = "Puissance bestiale brute.",
                    chakra_cost = 30,
                    chakra_per_second = 0,
                    duration = 50,
                    cooldown = 30,
                    buffs = {
                        speed_bonus = 80,
                        dmg_physical = 40,
                        attack_speed_bonus = 0.30
                    }
                },
                [4] = {
                    description = "Instinct de prédateur.",
                    chakra_cost = 35,
                    chakra_per_second = 0,
                    duration = 50,
                    cooldown = 30,
                    buffs = {
                        speed_bonus = 100,
                        dmg_physical = 50,
                        attack_speed_bonus = 0.35
                    }
                },
                [5] = {
                    description = "Forme bestiale parfaite.",
                    chakra_cost = 40,
                    chakra_per_second = 0,
                    duration = 60,
                    cooldown = 25,
                    buffs = {
                        speed_bonus = 130,
                        dmg_physical = 60,
                        attack_speed_bonus = 0.45
                    }
                }
            }
        },
        ["inuzuka_beast_scent"] = {
            name = "Odorat de la Bête",
            rank = "D",
            max_level = 5,
            prereq_jutsu = "inuzuka_beast_mode",
            prereq_grade = "chunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/inuzuka_beast_scent",
            levels = {
                -- range (08/12) : portee du pistage, lue depuis le 08/12 ; 0 = toute la carte (comportement d'origine,
                -- les anciennes valeurs 1500 a 8000 n'etaient jamais lues). Un reglage du panel > 0 la limite.
                [1] = { description = "Piste les cibles à l'odeur. Traces courtes.", chakra_cost = 25, chakra_per_second = 1, cooldown = 50, range = 0, trace_duration = 15 },
                [2] = { description = "Pistage affiné, traces plus longues.", chakra_cost = 30, chakra_per_second = 1, cooldown = 45, range = 0, trace_duration = 25 },
                [3] = { description = "Traces persistantes.", chakra_cost = 35, chakra_per_second = 2, cooldown = 40, range = 0, trace_duration = 40 },
                [4] = { description = "Pistage avancé, traces durables.", chakra_cost = 40, chakra_per_second = 2, cooldown = 35, range = 0, trace_duration = 60 },
                [5] = { description = "Maître pisteur. Détecte toutes les cibles à perte de vue.", chakra_cost = 45, chakra_per_second = 3, cooldown = 30, range = 0, trace_duration = 90 }
            }
        },
        ["inuzuka_beast_claws"] = {
            name = "Griffes de la Bête",
            rank = "C",
            max_level = 5,
            prereq_jutsu = "inuzuka_beast_scent",
            prereq_grade = "kakunin",
            requirePet = true,
            skill_point_cost = 1,
            icon = "ark_clans_hd/inuzuka_beast_claws",
            levels = {
                [1] = { description = "Frappe l'ennemi avec des griffes. Inflige 175 par coup.", chakra_cost = 70, damage = 175, cooldown = 28 },
                [2] = { description = "Portée et vitesse accrues.", chakra_cost = 75, damage = 200, cooldown = 26 },
                [3] = { description = "Lacération violente.", chakra_cost = 80, damage = 225, cooldown = 24 },
                [4] = { description = "Instinct prédateur.", chakra_cost = 85, damage = 260, cooldown = 22 },
                [5] = { description = "Maîtrise des Griffes de la Bête.", chakra_cost = 90, damage = 300, cooldown = 18 }
            }
        },

        ["inuzuka_double_fang_over_fang"] = {
            name = "arkaia_garuga",
            rank = "B",
            max_level = 5,
            prereq_jutsu = "inuzuka_beast_claws",
            prereq_grade = "tokubetsu_jonin",
            requirePet = true,
            skill_point_cost = 1,
            icon = "ark_clans_hd/inuzuka_double_fang_over_fang",
            levels = {
                [1] = {
                    description = "Attaque tourbillonnante DUO. Toi et ta bête foncez en spirale.",
                    chakra_cost = 90,
                    damage = 260,
                    duration = 1.5,
                    cooldown = 35
                },
                [2] = {
                    description = "Vitesse de rotation accélérée.",
                    chakra_cost = 100,
                    damage = 300,
                    duration = 1.6,
                    cooldown = 32
                },
                [3] = {
                    description = "Force centrifuge dévastatrice.",
                    chakra_cost = 110,
                    damage = 350,
                    duration = 1.7,
                    cooldown = 30
                },
                [4] = {
                    description = "Impact titanesque.",
                    chakra_cost = 125,
                    damage = 390,
                    duration = 1.8,
                    cooldown = 28
                },
                [5] = {
                    description = "Garuga : Tornade Inuzuka Ultime.",
                    chakra_cost = 140,
                    damage = 430,
                    duration = 2.0,
                    cooldown = 25
                }
            }
        },
        ["inuzuka_two_headed_wolf"] = {
            name = "Akamaru Géant",
            rank = "S",
            max_level = 5,
            prereq_jutsu = "inuzuka_double_fang_over_fang",
            prereq_grade = "jonin",
            requirePet = true,
            skill_point_cost = 2,
            icon = "ark_clans_hd/inuzuka_two_headed_wolf",
            levels = {
                [1] = {
                    description = "Akamaru se transforme en bête colossale. Clic G: Morsure | Clic D: Rugissement | R: Charge.",
                    chakra_cost = 220,
                    damage = 520,
                    resistance = 0.55,
                    duration = 75,
                    cooldown = 150
                },
                [2] = {
                    description = "Morsure venimeuse et rugissement renforcé.",
                    chakra_cost = 250,
                    damage = 560,
                    resistance = 0.60,
                    duration = 80,
                    cooldown = 140
                },
                [3] = {
                    description = "Akamaru colossal. Charge dévastatrice.",
                    chakra_cost = 280,
                    damage = 600,
                    resistance = 0.65,
                    duration = 90,
                    cooldown = 130
                },
                [4] = {
                    description = "Terreur du champ de bataille. Aura de peur.",
                    chakra_cost = 310,
                    damage = 680,
                    resistance = 0.70,
                    duration = 100,
                    cooldown = 120
                },
                [5] = {
                    description = "Akamaru Légendaire. Puissance bestiale absolue.",
                    chakra_cost = 350,
                    damage = 780,
                    resistance = 0.80,
                    duration = 120,
                    cooldown = 100
                }
            }
        }
    }
}

ARK_CLANS["Sabaku"] = {
    name = "Sabaku",
    description = "Clan du désert, maître de la manipulation du sable.",
    jutsu_tree = {
        ["sabaku_genin"] = {
            name = "Tornade de Sable",
            rank = "E",
            max_level = 5,
            prereq_jutsu = nil,
            prereq_grade = "genin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/sabaku_genin",
            levels = {
                [1] = { description = "Lance une petite tornade de sable qui attire et ralentit les ennemis.", chakra_cost = 30, damage = 20, radius = 290, duration = 5, cooldown = 23, attraction_force = 230, attraction_balance = 0.25 },
                [2] = { description = "Tornade plus stable et durable.", chakra_cost = 35, damage = 30, radius = 320, duration = 6, cooldown = 22, attraction_force = 260, attraction_balance = 0.28 },
                [3] = { description = "Puissance d'attraction accrue.", chakra_cost = 40, damage = 40, radius = 370, duration = 7, cooldown = 21, attraction_force = 290, attraction_balance = 0.30 },
                [4] = { description = "Large tornade dévastatrice.", chakra_cost = 45, damage = 45, radius = 400, duration = 9, cooldown = 20, attraction_force = 320, attraction_balance = 0.33 },
                [5] = { description = "Tsunami de sable localisé.", chakra_cost = 55, damage = 65, radius = 460, duration = 10, cooldown = 18, attraction_force = 360, attraction_balance = 0.35 }
            }
        },
        ["sabaku_chunin"] = {
            name = "Bouclier de Sable",
            rank = "D",
            max_level = 5,
            prereq_jutsu = "sabaku_genin",
            prereq_grade = "chunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/sabaku_chunin",
            levels = {
                [1] = { description = "Défense automatique légère.", chakra_cost = 50, resistance = 0.15, duration = 12, cooldown = 27 },
                [2] = { description = "Bouclier renforcé.", chakra_cost = 60, resistance = 0.20, duration = 15, cooldown = 25 },
                [3] = { description = "Mur de sable.", chakra_cost = 70, resistance = 0.25, duration = 18, cooldown = 23 },
                [4] = { description = "Défense réactive.", chakra_cost = 85, resistance = 0.30, duration = 25, cooldown = 21 },
                [5] = { description = "Protection ultime.", chakra_cost = 100, resistance = 0.40, duration = 35, cooldown = 18 }
            }
        },
        ["sabaku_tokubetsu"] = {
            name = "Sable Mouvant",
            rank = "C",
            max_level = 5,
            prereq_jutsu = "sabaku_chunin",
            prereq_grade = "kakunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/sabaku_tokubetsu",
            levels = {
                [1] = { description = "Crée une zone de sables mouvants qui ralentit (40%) les ennemis.", chakra_cost = 60, damage = 20, radius = 290, slow = 0.40, duration = 12, cooldown = 32 },
                [2] = { description = "Zone plus large et ralentissante (45%).", chakra_cost = 70, damage = 30, radius = 320, slow = 0.45, duration = 14, cooldown = 30 },
                [3] = { description = "Enlisement profond (50%).", chakra_cost = 85, damage = 40, radius = 360, slow = 0.50, duration = 17, cooldown = 28 },
                [4] = { description = "Prison de sable mouvant (55%).", chakra_cost = 100, damage = 50, radius = 390, slow = 0.55, duration = 21, cooldown = 26 },
                [5] = { description = "Maëlstrom paralysant (60%).", chakra_cost = 120, damage = 70, radius = 440, slow = 0.60, duration = 25, cooldown = 24 }
            }
        },
        ["sabaku_jonin"] = {
            name = "Sarcophage de Sable",
            rank = "B",
            max_level = 5,
            prereq_jutsu = "sabaku_tokubetsu",
            prereq_grade = "tokubetsu_jonin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/sabaku_jonin",
            levels = {
                [1] = { description = "Enserre la cible dans un sarcophage, l'élève dans les airs puis l'écrase dans un cocon de sable.", chakra_cost = 100, damage = 260, cooldown = 50, hitbox = 180 },
                [2] = { description = "Élévation plus rapide et pression accrue.", chakra_cost = 120, damage = 340, cooldown = 47, hitbox = 200 },
                [3] = { description = "Tombeau aérien dévastateur.", chakra_cost = 145, damage = 430, cooldown = 44, hitbox = 225 },
                [4] = { description = "Morsure du désert céleste.", chakra_cost = 175, damage = 560, cooldown = 40, hitbox = 250 },
                [5] = { description = "Sarcophage mortel suprême.", chakra_cost = 210, damage = 680, cooldown = 35, hitbox = 300 }
            }
        },
        ["sabaku_rang_s"] = {
            name = "Tempête de Sable",
            rank = "S",
            max_level = 5,
            prereq_jutsu = "sabaku_jonin",
            prereq_grade = "jonin",
            skill_point_cost = 2,
            icon = "ark_clans_hd/sabaku_rang_s",
            levels = {
                [1] = { description = "Déchaîne une tempête de sable qui ralentit, draine le chakra et brouille la vue.", chakra_cost = 250, damage = 12, radius = 900, duration = 18, slow = 0.20, drain = 20, cooldown = 270, tick_count = 50 },
                [2] = { description = "Vent abrasif et incapacitant.", chakra_cost = 300, damage = 17, radius = 1150, duration = 21, slow = 0.25, drain = 28, cooldown = 250, tick_count = 50 },
                [3] = { description = "Tempête aveuglante et épuisante.", chakra_cost = 350, damage = 21, radius = 1400, duration = 24, slow = 0.30, drain = 35, cooldown = 230, tick_count = 55 },
                [4] = { description = "Colère du désert absolue.", chakra_cost = 420, damage = 25, radius = 1800, duration = 28, slow = 0.35, drain = 50, cooldown = 210, tick_count = 55 },
                [5] = { description = "Apocalypse de sable dévastatrice.", chakra_cost = 500, damage = 32, radius = 2300, duration = 38, slow = 0.40, drain = 70, cooldown = 180, tick_count = 60 }
            }
        },

    }
}

ARK_CLANS[""] = {
    name = "Aucun clan",
    description = "",
    jutsu_tree = {}
}

function ARK_GetClan(clanName)
    return ARK_CLANS[clanName] or ARK_CLANS[""]
end

function ARK_PlayerClan(ply)
    return ply.Ark_Runtime and ply.Ark_Runtime.Clan
end

ARK_CLANS["Kusamaru"] = {
    name = "Kusamaru",
    description = "Clan spécialisé dans la manipulation des plantes, les soins et les pièges environnementaux.",
    jutsu_tree = {
        ["kusamaru_pollen"] = {
            name = "Pollen Narcotique",
            rank = "E",
            max_level = 5,
            prereq_jutsu = nil,
            prereq_grade = "genin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/kusamaru_pollen",
            levels = {
                [1] = { description = "Nuage de pollen qui réduit fortement la vitesse et inflige des dégâts de zone.", chakra_cost = 25, radius = 250, duration = 10, slow = 0.4, damage = 15, cooldown = 15 },
                [2] = { description = "Pollen plus dense, effets accrus.", chakra_cost = 30, radius = 275, duration = 12, slow = 0.5, damage = 20, cooldown = 18 },
                [3] = { description = "Narcotique stable, large zone.", chakra_cost = 35, radius = 300, duration = 14, slow = 0.6, damage = 30, cooldown = 20 },
                [4] = { description = "Pollen incapacitant, durée prolongée.", chakra_cost = 40, radius = 325, duration = 16, slow = 0.7, damage = 38, cooldown = 22 },
                [5] = { description = "Pollen Narcotique parfait.", chakra_cost = 45, radius = 350, duration = 20, slow = 0.8, damage = 45, cooldown = 25 }
            }
        },
        ["kusamaru_seve"] = {
            name = "Sève Régénérante",
            rank = "D",
            max_level = 5,
            prereq_jutsu = "kusamaru_pollen",
            prereq_grade = "chunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/kusamaru_seve",
            levels = {
                [1] = { description = "Invoque une petite plante soignante.", chakra_cost = 40, heal_amount = 5, heal_interval = 2, radius = 300, duration = 15, cooldown = 30 },
                [2] = { description = "Sève plus pure, soins plus fréquents.", chakra_cost = 50, heal_amount = 7, heal_interval = 1.8, radius = 325, duration = 18, cooldown = 35 },
                [3] = { description = "Variété médicinale robuste.", chakra_cost = 60, heal_amount = 10, heal_interval = 1.5, radius = 350, duration = 20, cooldown = 40 },
                [4] = { description = "Plante luxuriante, portée étendue.", chakra_cost = 70, heal_amount = 12, heal_interval = 1.2, radius = 375, duration = 25, cooldown = 45 },
                [5] = { description = "Sève Régénérante suprême.", chakra_cost = 80, heal_amount = 15, heal_interval = 1.0, radius = 400, duration = 30, cooldown = 50 }
            }
        },
        ["kusamaru_ronce"] = {
            name = "Piège de ronce",
            rank = "C",
            max_level = 5,
            prereq_jutsu = "kusamaru_seve",
            prereq_grade = "kakunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/kusamaru_ronce",
            levels = {
                [1] = { description = "Piège invisible qui blesse si la victime bouge.", chakra_cost = 50, base_damage = 5, move_multiplier = 0.5, poison_damage = 2, duration = 10, trap_limit = 2, cooldown = 25 },
                [2] = { description = "Ronces plus acérées, poison plus fort.", chakra_cost = 60, base_damage = 7, move_multiplier = 0.7, poison_damage = 3, duration = 12, trap_limit = 3, cooldown = 30 },
                [3] = { description = "Piège complexe, entrave renforcée.", chakra_cost = 70, base_damage = 10, move_multiplier = 0.9, poison_damage = 4, duration = 15, trap_limit = 4, cooldown = 35 },
                [4] = { description = "Ronces mortelles, poison incapacitant.", chakra_cost = 80, base_damage = 12, move_multiplier = 1.2, poison_damage = 5, duration = 18, trap_limit = 5, cooldown = 40 },
                [5] = { description = "Piège de ronce ultime.", chakra_cost = 100, base_damage = 15, move_multiplier = 1.5, poison_damage = 7, duration = 20, trap_limit = 7, cooldown = 45 }
            }
        },
        ["kusamaru_fleurs"] = {
            name = "Fleurs Carnivores",
            rank = "B",
            max_level = 5,
            prereq_jutsu = "kusamaru_ronce",
            prereq_grade = "tokubetsu_jonin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/kusamaru_fleurs",
            levels = {
                [1] = { description = "Plantes morsure, réduisent chakra/soins.", chakra_cost = 80, damage = 35, health = 800, radius = 250, chakra_regen_mult = 0.5, heal_received_mult = 0.8, duration = 20, cooldown = 40 },
                [2] = { description = "Fleurs agressives, venin plus puissant.", chakra_cost = 100, damage = 45, health = 1200, radius = 275, chakra_regen_mult = 0.4, heal_received_mult = 0.7, duration = 22, cooldown = 45 },
                [3] = { description = "Variété prédatrice, effets cumulés.", chakra_cost = 120, damage = 55, health = 1800, radius = 300, chakra_regen_mult = 0.3, heal_received_mult = 0.6, duration = 25, cooldown = 50 },
                [4] = { description = "Fleurs carnivores voraces.", chakra_cost = 140, damage = 70, health = 2500, radius = 325, chakra_regen_mult = 0.2, heal_received_mult = 0.5, duration = 28, cooldown = 55 },
                [5] = { description = "Écosystème carnivore parfait.", chakra_cost = 160, damage = 85, health = 4000, radius = 350, chakra_regen_mult = 0, heal_received_mult = 0.4, duration = 35, cooldown = 65 }
            }
        },
        ["kusamaru_cycle"] = {
            name = "Cycle de la Vie et de la Mort",
            rank = "S",
            max_level = 5,
            prereq_jutsu = "kusamaru_fleurs",
            prereq_grade = "jonin",
            skill_point_cost = 2,
            icon = "ark_clans_hd/kusamaru_cycle",
            levels = {
                [1] = { description = "Sacrifie 50% de vos HP pour réanimer un allié.", chakra_cost = 200, sacrifice_hp_proc = 0.5, heal_percent = 0.5, cooldown = 300 },
                [2] = { description = "Sacrifice réduit (45%) pour 60% de soin.", chakra_cost = 250, sacrifice_hp_proc = 0.45, heal_percent = 0.6, cooldown = 280 },
                [3] = { description = "Transfusion vitale optimisée (40% sac / 75% soin).", chakra_cost = 300, sacrifice_hp_proc = 0.4, heal_percent = 0.75, cooldown = 260 },
                [4] = { description = "Equilibre vital (35% sac / 90% soin).", chakra_cost = 350, sacrifice_hp_proc = 0.35, heal_percent = 0.9, cooldown = 240 },
                [5] = { description = "Cycle parfait (30% sacrifice / 100% résurrection).", chakra_cost = 400, sacrifice_hp_proc = 0.3, heal_percent = 1.0, cooldown = 200 }
            }
        }
    }
}

ARK_CLANS["Kibutsuji"] = {
    name = "Kibutsuji",
    description = "Clan des flammes noires.",
    jutsu_tree = {

        ["kibutsuji_flamme_noire"] = {
            name = "Flammes Noires",
            rank = "E",
            max_level = 5,
            prereq_jutsu = nil,
            prereq_grade = "genin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/kibutsuji_flamme_noire",

            levels = {
                [1] = { description = "Flammes noires brûlant les ennemis proches.", chakra_cost = 45, tick_damage = 35, radius = 250, duration = 10, cooldown = 30, burn_after = 3, burn_tick = 8 },
                [2] = { description = "Flammes plus intenses, brûlure prolongée.", chakra_cost = 60, tick_damage = 55, radius = 300, duration = 12, cooldown = 28, burn_after = 4, burn_tick = 12 },
                [3] = { description = "Brasier infernal élargi.", chakra_cost = 75, tick_damage = 80, radius = 350, duration = 14, cooldown = 26, burn_after = 5, burn_tick = 15 },
                [4] = { description = "Flammes dévorantes, brûlure extrême.", chakra_cost = 90, tick_damage = 100, radius = 400, duration = 16, cooldown = 24, burn_after = 6, burn_tick = 20 },
                [5] = { description = "Enfer noir absolu — flammes quasi inextinguibles.", chakra_cost = 110, tick_damage = 130, radius = 450, duration = 18, cooldown = 20, burn_after = 8, burn_tick = 25 }
            }
        },

        ["kibutsuji_fleche_amaterasu"] = {
            name = "Flèche de Feu",
            rank = "D",
            max_level = 3,
            prereq_jutsu = "kibutsuji_flamme_noire",
            prereq_grade = "chunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/kibutsuji_fleche_amaterasu",

            levels = {
                [1] = {
                    description = "Lance une flèche de feu explosive : dégâts AoE + stun court + brûlure.",
                    chakra_cost = 55,
                    damage = 60,
                    damage_radius = 200,
                    burn_duration = 3,
                    burn_damage = 12,
                    stun_duration = 1.0,
                    projectile_speed = 55,
                    cooldown = 45
                },
                [2] = {
                    description = "Flèche de feu renforcée : zone élargie, stun accru.",
                    chakra_cost = 70,
                    damage = 90,
                    damage_radius = 250,
                    burn_duration = 4,
                    burn_damage = 18,
                    stun_duration = 1.5,
                    projectile_speed = 60,
                    cooldown = 35
                },
                [3] = {
                    description = "Flèche de feu maîtrisée : explosion dévastatrice.",
                    chakra_cost = 85,
                    damage = 120,
                    damage_radius = 300,
                    burn_duration = 5,
                    burn_damage = 25,
                    stun_duration = 2.0,
                    projectile_speed = 65,
                    cooldown = 28
                }
            }
        },

        ["kibutsuji_sphere_ombres"] = {
            name = "Sphère des Ombres",
            rank = "C",
            max_level = 3,
            prereq_jutsu = "kibutsuji_flamme_noire",
            prereq_grade = "kakunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/kibutsuji_sphere_ombres",

            levels = {
                [1] = {
                    description = "Crée une sphère d'ombres qui enferme les ennemis, bloque leurs jutsu et draine leur chakra.",
                    chakra_cost = 120,
                    damage_tick = 15,
                    radius = 350,
                    duration = 2.0,
                    chakra_drain = 5,
                    burn_tick = 10,
                    cooldown = 120
                },
                [2] = {
                    description = "Sphère agrandie : drain accru, brûlure intense.",
                    chakra_cost = 150,
                    damage_tick = 25,
                    radius = 425,
                    duration = 2.5,
                    chakra_drain = 8,
                    burn_tick = 15,
                    cooldown = 110
                },
                [3] = {
                    description = "Prison d'ombres absolue : blocage total, destruction interne.",
                    chakra_cost = 180,
                    damage_tick = 35,
                    radius = 500,
                    duration = 3.0,
                    chakra_drain = 12,
                    burn_tick = 20,
                    cooldown = 100
                }
            }
        },

        ["kibutsuji_armure_chaos"] = {
            name = "Armure du Chaos",
            rank = "B",
            max_level = 3,
            prereq_jutsu = "kibutsuji_flamme_noire",
            prereq_grade = "tokubetsu_jonin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/kibutsuji_armure_chaos",

            levels = {
                [1] = {
                    description = "S'enveloppe de flammes noires : défense accrue, dégâts au contact, vol de vie.",
                    chakra_cost = 100,
                    resistance = 15,
                    dmg_bonus = 10,
                    contact_damage = 20,
                    contact_radius = 200,
                    slash_damage = 60,
                    slash_speed = 1500,
                    slash_range = 700,
                    slash_hitbox_width = 120,
                    slash_hitbox_height = 120,
                    lifesteal = 10,
                    duration = 15,
                    cooldown = 120
                },
                [2] = {
                    description = "Armure renforcée : brûlure au contact, vol de vie accru.",
                    chakra_cost = 130,
                    resistance = 25,
                    dmg_bonus = 15,
                    contact_damage = 35,
                    contact_radius = 250,
                    slash_damage = 90,
                    slash_speed = 1650,
                    slash_range = 780,
                    slash_hitbox_width = 140,
                    slash_hitbox_height = 130,
                    lifesteal = 15,
                    duration = 18,
                    cooldown = 110
                },
                [3] = {
                    description = "Armure du Chaos absolue : destruction et régénération maximales.",
                    chakra_cost = 160,
                    resistance = 35,
                    dmg_bonus = 20,
                    contact_damage = 50,
                    contact_radius = 300,
                    slash_damage = 120,
                    slash_speed = 1800,
                    slash_range = 860,
                    slash_hitbox_width = 160,
                    slash_hitbox_height = 140,
                    lifesteal = 20,
                    duration = 20,
                    cooldown = 100
                }
            }
        },

        ["kibutsuji_cataclysme"] = {
            name = "Cataclysme : Chute du Soleil Noir",
            rank = "S",
            max_level = 3,
            prereq_jutsu = "kibutsuji_sphere_ombres",
            prereq_grade = "jonin",
            skill_point_cost = 2,
            icon = "ark_clans_hd/kibutsuji_cataclysme",

            levels = {
                [1] = {
                    description = "Invoque un soleil noir qui s'écrase au sol : dégâts massifs, drain, heal, brûlure.",
                    chakra_cost_pct = 35,
                    impact_damage = 200,
                    impact_radius = 500,
                    burn_duration = 6,
                    burn_damage = 20,
                    chakra_drain = 15,
                    lifesteal_pct = 15,
                    slow_pct = 30,
                    cast_time = 3.0,
                    zone_duration = 6,
                    zone_tick_damage = 15,
                    cooldown = 240,
                    execute_threshold = 20,
                    execute_multiplier = 1.5,
                    fatigue_duration = 5,
                    fatigue_speed_penalty = 20,
                    fatigue_defense_penalty = 10
                },
                [2] = {
                    description = "Soleil noir renforcé : zone élargie, drain accru.",
                    chakra_cost_pct = 40,
                    impact_damage = 280,
                    impact_radius = 600,
                    burn_duration = 8,
                    burn_damage = 30,
                    chakra_drain = 20,
                    lifesteal_pct = 20,
                    slow_pct = 40,
                    cast_time = 3.0,
                    zone_duration = 8,
                    zone_tick_damage = 20,
                    cooldown = 210,
                    execute_threshold = 22,
                    execute_multiplier = 1.75,
                    fatigue_duration = 5,
                    fatigue_speed_penalty = 25,
                    fatigue_defense_penalty = 12
                },
                [3] = {
                    description = "Apocalypse noire : dévastation totale, explosion secondaire si multi-cibles.",
                    chakra_cost_pct = 45,
                    impact_damage = 350,
                    impact_radius = 700,
                    burn_duration = 10,
                    burn_damage = 40,
                    chakra_drain = 25,
                    lifesteal_pct = 25,
                    slow_pct = 50,
                    cast_time = 2.5,
                    zone_duration = 10,
                    zone_tick_damage = 25,
                    cooldown = 180,
                    execute_threshold = 25,
                    execute_multiplier = 2.0,
                    secondary_explosion = true,
                    secondary_delay = 3,
                    secondary_damage = 150,
                    fatigue_duration = 6,
                    fatigue_speed_penalty = 30,
                    fatigue_defense_penalty = 15
                }
            }
        }
    }
}

ARK_CLANS["Hoshigaki"] = {
    name = "Hoshigaki",
    description = "Clan du village de Kiri, spécialisé dans les techniques de prédateur aquatique et les attaques de requins.",
    jutsu_tree = {

        ["hoshigaki_instinct_sauvage"] = {
            name = "Instinct Sauvage",
            rank = "E",
            max_level = 3,
            prereq_jutsu = nil,
            prereq_grade = "genin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/hoshigaki_instinct_sauvage",

            -- distance / health_percent : la vision du predateur (barres de vie au-dessus des
            -- ennemis). health_percent = 1 : TOUS les ennemis a portee (13/11/2026, report « on ne
            -- voit pas la vie sur certains ») ; avant, absent, le code prenait 0,5 et ne montrait
            -- que les ennemis sous la moitie de leurs PV. Reglables au panel.
            -- vitesse_pourcent : bonus de vitesse en POURCENT (07/11/2026). L'ancienne cle speed_bonus
            -- etait lue en unites fixes (+50 = +50 u, quel que soit le grade).
            levels = {
                [1] = {
                    description = "Active l'instinct animal : boost de dégâts, vitesse et vol de vie.",
                    chakra_cost = 30,
                    duration = 8,
                    cooldown = 25,
                    jutsu_damage_bonus = 0.15,
                    bleed_tick_damage = 6,
                    bleed_tick_rate = 1,
                    bleed_duration = 4,
                    buffs = {
                        vitesse_pourcent = 13,
                        dmg_physical = 15,
                        dmg_kenjutsu = 15,
                        life_steal = 0.05,
                        distance = 1500,
                        health_percent = 1.0
                    }
                },
                [2] = {
                    description = "Instinct renforcé : perception accrue.",
                    chakra_cost = 40,
                    duration = 10,
                    cooldown = 25,
                    prereq_grade = "chunin",
                    jutsu_damage_bonus = 0.25,
                    bleed_tick_damage = 10,
                    bleed_tick_rate = 1,
                    bleed_duration = 5,
                    buffs = {
                        vitesse_pourcent = 13,
                        dmg_physical = 25,
                        dmg_kenjutsu = 25,
                        life_steal = 0.08,
                        distance = 1500,
                        health_percent = 1.0
                    }
                },
                [3] = {
                    description = "Instinct parfait : prédateur suprême.",
                    chakra_cost = 50,
                    duration = 12,
                    cooldown = 25,
                    prereq_grade = "tokubetsu_jonin",
                    jutsu_damage_bonus = 0.35,
                    bleed_tick_damage = 15,
                    bleed_tick_rate = 1,
                    bleed_duration = 6,
                    buffs = {
                        vitesse_pourcent = 25,
                        dmg_physical = 35,
                        dmg_kenjutsu = 35,
                        life_steal = 0.10,
                        distance = 1500,
                        health_percent = 1.0
                    }
                }
            }
        },

        -- MEGALODON : sorti de l'arbre du clan le 22/09/2026. Il s'apprend
        -- desormais par parchemin, comme n'importe quel sub-jutsu, et n'est plus
        -- reserve aux Hoshigaki. Sa configuration vit dans
        -- ark_jutsu_subs/lua/subjutsu/sh_subjutsu_config.lua.

        ["hoshigaki_traque_aqueuse"] = {
            name = "Traque Aqueuse",
            rank = "C",
            max_level = 3,
            prereq_jutsu = "hoshigaki_instinct_sauvage",
            prereq_grade = "chunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/hoshigaki_traque_aqueuse",

            levels = {
                [1] = { description = "Charge avec un requin autour du corps.", chakra_cost = 60, damage = 150, radius = 100, speed_mult = 2.0, charge_speed = 750, resistance = 0.30, bleed_duration = 3, bleed_damage = 8, duration = 3.5, cooldown = 30 },
                [2] = { description = "Traque renforcée, défenses accrues.", chakra_cost = 75, damage = 200, radius = 120, speed_mult = 2.5, charge_speed = 850, resistance = 0.40, bleed_duration = 4, bleed_damage = 10, duration = 4, cooldown = 35 },
                [3] = { description = "Traque ultime : imparable.", chakra_cost = 90, damage = 250, radius = 140, speed_mult = 3.0, charge_speed = 950, resistance = 0.50, bleed_duration = 5, bleed_damage = 12, duration = 5, cooldown = 40 }
            }
        },

        ["hoshigaki_hamecon"] = {
            name = "Hameçon",
            rank = "B",
            max_level = 3,
            -- Apres la Traque Aqueuse (13/11/2026) : l'arbre est une seule ligne E -> C -> B -> A -> S.
            -- Avec deux techniques sous l'Instinct, le F4 rangeait la Traque en dernier.
            prereq_jutsu = "hoshigaki_traque_aqueuse",
            prereq_grade = "kakunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/hoshigaki_hamecon",

            levels = {
                [1] = { description = "Lance un hameçon : un requin surgit sous la cible.", chakra_cost = 50, damage = 80, stun = 1.0, projectile_speed = 1200, radius = 100, radius_mult = 2.5, duration = 5, cooldown = 25 },
                [2] = { description = "Hameçon renforcé, stun prolongé.", chakra_cost = 65, damage = 100, stun = 1.25, projectile_speed = 1400, radius = 110, radius_mult = 2.5, duration = 6, cooldown = 28 },
                [3] = { description = "Hameçon parfait, piège mortel.", chakra_cost = 80, damage = 120, stun = 1.5, projectile_speed = 1600, radius = 120, radius_mult = 2.5, duration = 7, cooldown = 30 }
            }
        },

        -- INVOCATION : MEGALODONS. Sub-jutsu au parchemin, ouvert a tous, jusqu'au
        -- 13/11/2026 : elle rejoint l'arbre du clan (rang A, apres l'Hameçon). La cle
        -- garde son nom de sub-jutsu pour que les cooldowns, les icones, les raccourcis
        -- et les reglages du panel (`sub_hoshigaki_requin_bleu_<stat>_lvN`) restent
        -- valides. Les anciens porteurs sont repris au chargement du personnage
        -- (autorun/server/sv_hoshigaki_reprise.lua). `nature` la rattache a la gemme
        -- Suiton, comme avant.
        ["sub_hoshigaki_requin_bleu"] = {
            name = "Invocation : Mégalodons",
            rank = "A",
            max_level = 5,
            prereq_jutsu = "hoshigaki_hamecon",
            prereq_grade = "tokubetsu_jonin",
            skill_point_cost = 1,
            icon = "ark_sub_hd/sub_hoshigaki_requin_bleu",
            nature = "Suiton",

            levels = {
                [1] = {
                    description = "Invoque 1 mégalodon de suiton qui fonce automatiquement sur l'ennemi le plus proche. Inflige des dégâts et retire du chakra à l'impact.",
                    chakra_cost = 85,
                    cooldown = 35,
                    damage = 175,
                    chakra_steal = 55,
                    speed = 860,
                    -- Portee d'acquisition de la cible la plus proche, rayon d'impact et
                    -- duree de vie de chaque megalodon : relus au lancer, reglables au panel.
                    target_range = 3500,
                    hit_radius = 85,
                    duration = 8,
                },
                [2] = {
                    description = "Invoque 2 mégalodons de suiton qui foncent automatiquement sur les ennemis les plus proches. Infligent des dégâts et retirent du chakra à l'impact.",
                    chakra_cost = 140,
                    cooldown = 40,
                    damage = 190,
                    chakra_steal = 65,
                    speed = 890,
                    target_range = 3500,
                    hit_radius = 85,
                    duration = 8,
                },
                [3] = {
                    description = "Invoque 3 mégalodons de suiton qui foncent automatiquement sur les ennemis les plus proches. Infligent des dégâts et retirent du chakra à l'impact.",
                    chakra_cost = 200,
                    cooldown = 45,
                    damage = 205,
                    chakra_steal = 75,
                    speed = 920,
                    target_range = 3500,
                    hit_radius = 85,
                    duration = 8,
                },
                [4] = {
                    description = "Invoque 4 mégalodons de suiton qui foncent automatiquement sur les ennemis les plus proches. Infligent des dégâts et retirent du chakra à l'impact.",
                    chakra_cost = 265,
                    cooldown = 50,
                    damage = 220,
                    chakra_steal = 85,
                    speed = 950,
                    target_range = 3500,
                    hit_radius = 85,
                    duration = 8,
                },
                [5] = {
                    description = "Invoque 5 mégalodons de suiton qui foncent automatiquement sur les ennemis les plus proches. Infligent des dégâts et retirent du chakra à l'impact.",
                    chakra_cost = 335,
                    cooldown = 55,
                    damage = 235,
                    chakra_steal = 95,
                    speed = 980,
                    target_range = 3500,
                    hit_radius = 85,
                    duration = 8,
                },
            }
        },

        ["hoshigaki_prison_requin"] = {
            name = "Prison du Requin",
            rank = "S",
            max_level = 2,
            prereq_jutsu = "sub_hoshigaki_requin_bleu",
            prereq_grade = "jonin",
            skill_point_cost = 2,
            icon = "ark_clans_hd/hoshigaki_prison_requin",

            levels = {
                [1] = { description = "Crée une prison d'eau piégeant les cibles.", chakra_cost = 500, damage = 80, radius = 3000, model_scale = 1.5, model_z_offset = -1500, debug_wireframe = 0, duration = 15, damage_cooldown = 0, owner_speed = 80, cooldown = 200 },
                [2] = { description = "Prison agrandie, contrôle total.", chakra_cost = 600, damage = 100, radius = 3000, model_scale = 1.5, model_z_offset = -1500, debug_wireframe = 0, duration = 20, damage_cooldown = 0, owner_speed = 100, cooldown = 450 }
            }
        },

        -- METAMORPHOSE : sortie de l'arbre du clan le 13/11/2026. Elle devient un
        -- sub-jutsu (rang A, tokubetsu_jonin), toujours reserve aux Hoshigaki. Sa
        -- configuration vit dans ark_jutsu_subs/lua/subjutsu/sh_subjutsu_config.lua ;
        -- les niveaux deja appris ici sont rendus dans les sub-jutsus au chargement
        -- du personnage (autorun/server/sv_hoshigaki_reprise.lua).
    }
}

ARK_CLANS["Salamandre"] = {
    name = "Salamandre",
    description = "Clan des invocateurs de salamandres, maitres du poison et des soufles toxiques.",
    jutsu_tree = {

        ["salamandre_souffle"] = {
            name = "Souffle de Poison",
            rank = "E",
            max_level = 5,
            prereq_jutsu = nil,
            prereq_grade = "genin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/salamandre_souffle",

            levels = {
                [1] = {
                    description = "Un cone de souffle toxique qui ralentit et empoisonne les ennemis.",
                    chakra_cost = 60,
                    cooldown = 15,
                    breath_duration = 3,
                    cone_length = 250,
                    cone_angle = 60,
                    slow_amount = 0.5,
                    slow_duration = 1.5,
                    tick_interval = 0.5,
                    tick_damage = 8,
                    effect_duration = 5,
                    effect_tick = 1,
                    effect_damage = 6
                },
                [2] = {
                    description = "Souffle plus large, poison plus virulent.",
                    chakra_cost = 75,
                    cooldown = 14,
                    breath_duration = 3.5,
                    cone_length = 275,
                    cone_angle = 65,
                    slow_amount = 0.5,
                    slow_duration = 1.7,
                    tick_interval = 0.5,
                    tick_damage = 10,
                    effect_duration = 6,
                    effect_tick = 1,
                    effect_damage = 7
                },
                [3] = {
                    description = "Souffle renforce, portee accrue.",
                    chakra_cost = 90,
                    cooldown = 13,
                    breath_duration = 4,
                    cone_length = 300,
                    cone_angle = 70,
                    slow_amount = 0.55,
                    slow_duration = 1.9,
                    tick_interval = 0.5,
                    tick_damage = 12,
                    effect_duration = 7,
                    effect_tick = 1,
                    effect_damage = 8
                },
                [4] = {
                    description = "Souffle massif, poison devastateur.",
                    chakra_cost = 105,
                    cooldown = 12,
                    breath_duration = 4.5,
                    cone_length = 325,
                    cone_angle = 72,
                    slow_amount = 0.6,
                    slow_duration = 2,
                    tick_interval = 0.5,
                    tick_damage = 14,
                    effect_duration = 8,
                    effect_tick = 1,
                    effect_damage = 10
                },
                [5] = {
                    description = "Souffle ultime, tempete de poison.",
                    chakra_cost = 120,
                    cooldown = 11,
                    breath_duration = 5,
                    cone_length = 350,
                    cone_angle = 75,
                    slow_amount = 0.65,
                    slow_duration = 2.2,
                    tick_interval = 0.5,
                    tick_damage = 16,
                    effect_duration = 10,
                    effect_tick = 1,
                    effect_damage = 12
                }
            }
        },

        ["salamandre_enfumoir"] = {
            name = "Enfumoir de Poison",
            rank = "D",
            max_level = 5,
            prereq_jutsu = "salamandre_souffle",
            prereq_grade = "chunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/salamandre_enfumoir",

            levels = {
                [1] = {
                    description = "Active un nuage toxique autour du lanceur, inflige des degats continus.",
                    chakra_cost = 80,
                    cooldown = 50,
                    duration = 30,
                    poison_duration = 10,
                    radius = 250,
                    damage = 10,
                    tick_rate = 0.5
                },
                [2] = {
                    description = "Nuage plus dense et plus durable.",
                    chakra_cost = 95,
                    cooldown = 45,
                    duration = 40,
                    poison_duration = 15,
                    radius = 275,
                    damage = 12,
                    tick_rate = 0.5
                },
                [3] = {
                    description = "Portee et degats accrus.",
                    chakra_cost = 110,
                    cooldown = 40,
                    duration = 50,
                    poison_duration = 20,
                    radius = 300,
                    damage = 14,
                    tick_rate = 0.5
                },
                [4] = {
                    description = "Nuage immense et toxique.",
                    chakra_cost = 125,
                    cooldown = 35,
                    duration = 60,
                    poison_duration = 25,
                    radius = 325,
                    damage = 16,
                    tick_rate = 0.5
                },
                [5] = {
                    description = "Enfumoir ultime : devastation toxique.",
                    chakra_cost = 140,
                    cooldown = 30,
                    duration = 70,
                    poison_duration = 30,
                    radius = 350,
                    damage = 18,
                    tick_rate = 0.5
                }
            }
        },

        ["salamandre_dragon_poison"] = {
            name = "Dragon Troxique",
            rank = "C",
            max_level = 5,
            prereq_jutsu = "salamandre_enfumoir",
            prereq_grade = "kakunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/salamandre_dragon_poison",

            levels = {
                [1] = {
                    description = "Invoque un dragon venimeux projete en ligne droite. Inflige des degats moderes et empoisonne les cibles touchees.",
                    chakra_cost = 100,
                    cooldown = 20,
                    damage = 90,
                    poison_damage_tick = 15,
                    poison_duration = 3,
                    range = 1200,
                    hitbox_scale = 2.5,
                    projectile_delay = 0.95
                },
                [2] = {
                    description = "Le Dragon Troxique gagne en puissance. Sa taille et sa portee augmentent, le poison devient plus virulent.",
                    chakra_cost = 120,
                    cooldown = 40,
                    damage = 140,
                    poison_damage_tick = 25,
                    poison_duration = 4,
                    range = 1500,
                    hitbox_scale = 4.2,
                    projectile_delay = 0.9
                },
                [3] = {
                    description = "Le dragon devient plus rapide et plus destructeur. Le poison inflige des degats significatifs sur la duree.",
                    chakra_cost = 140,
                    cooldown = 60,
                    damage = 190,
                    poison_damage_tick = 40,
                    poison_duration = 5,
                    range = 1800,
                    hitbox_scale = 4.9,
                    projectile_delay = 0.85
                },
                [4] = {
                    description = "Version avancee du Dragon Troxique. Sa masse colossale balaie la zone frontale et empoisonne gravement plusieurs adversaires.",
                    chakra_cost = 160,
                    cooldown = 80,
                    damage = 240,
                    poison_damage_tick = 60,
                    poison_duration = 6,
                    range = 2100,
                    hitbox_scale = 5.6,
                    projectile_delay = 0.8
                },
                [5] = {
                    description = "Forme ultime du Dragon Troxique. Un gigantesque dragon venimeux deferle avec une force ecrasante, empoisonnant mortellement tout sur son passage.",
                    chakra_cost = 180,
                    cooldown = 100,
                    damage = 280,
                    poison_damage_tick = 85,
                    poison_duration = 8,
                    range = 2400,
                    hitbox_scale = 6.0,
                    projectile_delay = 0.75
                }
            }
        },

    }
}

ARK_CLANS["Shinobu"] = {
    name = "Shinobu",
    description = "Clan de samourais maudits, lies a un demon ecarlate. Ils liberent la puissance du Oni rouge a travers leur katana.",
    jutsu_tree = {

        ["shinobu_lame_ecarlate"] = {
            name = "Lame Ecarlate du Demon",
            rank = "E",
            max_level = 3,
            prereq_jutsu = nil,
            prereq_grade = "genin",
            skill_point_cost = 1,
            hidden = true,
            icon = "ark_clans_hd/shinobu_lame_ecarlate",
            levels = {
                [1] = { description = "Vague demoniaque en croissant.", chakra_cost = 60, damage = 90, radius = 180, burn_damage = 8, burn_duration = 5, cooldown = 6 },
                [2] = { description = "Vague renforcee, brulure plus longue.", chakra_cost = 90, damage = 130, radius = 220, burn_damage = 12, burn_duration = 6, cooldown = 6 },
                [3] = { description = "Vague ultime, zone etendue.", chakra_cost = 130, damage = 180, radius = 260, burn_damage = 18, burn_duration = 7, cooldown = 6 },
            }
        },

        ["shinobu_flash_samurai"] = {
            name = "Flash du Samourai",
            rank = "E",
            max_level = 3,
            prereq_jutsu = nil,
            prereq_grade = "genin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/shinobu_flash_samurai",
            levels = {
                [1] = { description = "Dash court + coupe traversante.", chakra_cost = 50, damage = 70, dash_distance = 350, cooldown = 5 },
                [2] = { description = "Dash renforce.", chakra_cost = 70, damage = 100, dash_distance = 420, cooldown = 5 },
                [3] = { description = "Dash ultime.", chakra_cost = 100, damage = 140, dash_distance = 500, cooldown = 5 },
            }
        },

        ["shinobu_souffle_demon"] = {
            name = "Souffle du Demon",
            rank = "D",
            max_level = 3,
            prereq_jutsu = "shinobu_lame_ecarlate",
            prereq_grade = "chunin",
            skill_point_cost = 1,
            hidden = true,
            icon = "ark_clans_hd/shinobu_souffle_demon",
            levels = {
                [1] = { description = "Souffle rouge conique + brulure.", chakra_cost = 120, damage = 50, cone_range = 400, cone_angle = 35, burn_damage = 10, burn_duration = 4, cooldown = 10 },
                [2] = { description = "Souffle renforce.", chakra_cost = 170, damage = 75, cone_range = 500, cone_angle = 40, burn_damage = 15, burn_duration = 5, cooldown = 10 },
                [3] = { description = "Souffle ultime.", chakra_cost = 230, damage = 110, cone_range = 600, cone_angle = 45, burn_damage = 22, burn_duration = 6, cooldown = 10 },
            }
        },

        ["shinobu_regard_oni"] = {
            name = "Regard du Oni",
            rank = "D",
            max_level = 3,
            prereq_jutsu = "shinobu_lame_ecarlate",
            prereq_grade = "chunin",
            skill_point_cost = 1,
            hidden = true,
            icon = "ark_clans_hd/shinobu_regard_oni",
            levels = {
                [1] = { description = "Ralentit et affaiblit la cible visee.", chakra_cost = 100, slow_amount = 80, def_reduction = 0.15, duration = 5, range = 800, cooldown = 12 },
                [2] = { description = "Malediction plus puissante.", chakra_cost = 140, slow_amount = 120, def_reduction = 0.22, duration = 6, range = 900, cooldown = 12 },
                [3] = { description = "Regard paralysant.", chakra_cost = 190, slow_amount = 180, def_reduction = 0.30, duration = 7, range = 1000, cooldown = 12 },
            }
        },

        ["shinobu_coupe_dragon"] = {
            name = "Coupe du Dragon Celeste",
            rank = "C",
            max_level = 3,
            prereq_jutsu = "shinobu_flash_samurai",
            prereq_grade = "kakunin",
            skill_point_cost = 1,
            hidden = true,
            icon = "ark_clans_hd/shinobu_coupe_dragon",
            levels = {
                [1] = { description = "TP court + 3 coupes rapides.", chakra_cost = 180, damage_per_hit = 55, bleed_damage = 8, bleed_duration = 5, range = 700, cooldown = 8 },
                [2] = { description = "TP + 3 coupes renforcees.", chakra_cost = 240, damage_per_hit = 80, bleed_damage = 12, bleed_duration = 6, range = 850, cooldown = 8 },
                [3] = { description = "Coupe ultime du dragon.", chakra_cost = 310, damage_per_hit = 110, bleed_damage = 18, bleed_duration = 7, range = 1000, cooldown = 8 },
            }
        },

        ["shinobu_danse_katana"] = {
            name = "Danse du Katana Maudit",
            rank = "B",
            max_level = 3,
            prereq_jutsu = "shinobu_chute_guerrier",
            prereq_grade = "tokubetsu_jonin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/shinobu_danse_katana",
            levels = {
                [1] = { description = "5 coups rapides ciblés autour de l'ennemi.", chakra_cost = 170, damage_per_hit = 35, hits = 5, range = 1000, cooldown = 7 },
                [2] = { description = "6 animations, 7 coups ciblés.", chakra_cost = 230, damage_per_hit = 50, hits = 7, range = 1250, cooldown = 7 },
                [3] = { description = "7 animations, 10 coups ciblés.", chakra_cost = 300, damage_per_hit = 70, hits = 10, range = 1500, cooldown = 7 },
            }
        },

        ["shinobu_chute_guerrier"] = {
            name = "Chute du Guerrier",
            rank = "C",
            max_level = 3,
            prereq_jutsu = "shinobu_aura_supreme",
            prereq_grade = "kakunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/shinobu_chute_guerrier",
            levels = {
                [1] = { description = "Saut + onde de choc a l'atterrissage.", chakra_cost = 160, launch_force = 750, damage = 180, radius = 320, knockback = 500, cooldown = 11 },
                [2] = { description = "Chute renforcee.", chakra_cost = 220, launch_force = 900, damage = 250, radius = 380, knockback = 600, cooldown = 11 },
                [3] = { description = "Chute ultime.", chakra_cost = 290, launch_force = 1050, damage = 340, radius = 440, knockback = 750, cooldown = 11 },
            }
        },

        ["shinobu_tornade_lames"] = {
            name = "Tornade de Lames",
            rank = "S",
            max_level = 3,
            prereq_jutsu = "shinobu_danse_katana",
            prereq_grade = "jonin",
            skill_point_cost = 2,
            icon = "ark_clans_hd/shinobu_tornade_lames",
            levels = {
                [1] = { description = "Tornade de katana autour du lanceur.", chakra_cost = 220, tick_damage = 40, tick_interval = 0.4, duration = 4, radius = 280, cooldown = 9 },
                [2] = { description = "Tornade renforcee.", chakra_cost = 300, tick_damage = 60, tick_interval = 0.35, duration = 5, radius = 320, cooldown = 9 },
                [3] = { description = "Tornade devastatrice.", chakra_cost = 400, tick_damage = 85, tick_interval = 0.3, duration = 6, radius = 360, cooldown = 9 },
            }
        },

        ["shinobu_aura_supreme"] = {
            name = "Aura du Samourai Supreme",
            rank = "D",
            max_level = 3,
            prereq_jutsu = "shinobu_flash_samurai",
            prereq_grade = "chunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/shinobu_aura_supreme",
            levels = {
                [1] = { description = "Aura rouge : vitesse +5%, degats +5%, resistances +5%.", chakra_cost = 300, duration = 15, speed_mult = 1.05, dmg_bonus = 0.05, resistance = 0.05, cooldown = 25 },
                [2] = { description = "Aura rouge renforcee : vitesse +10%, degats +10%, resistances +10%.", chakra_cost = 420, duration = 18, speed_mult = 1.10, dmg_bonus = 0.10, resistance = 0.10, cooldown = 25 },
                [3] = { description = "Aura suprême : vitesse +15%, degats +15%, resistances +15%.", chakra_cost = 560, duration = 22, speed_mult = 1.15, dmg_bonus = 0.15, resistance = 0.15, cooldown = 25 },
            }
        },

        ["shinobu_mille_ombres"] = {
            name = "Lame des Mille Ombres",
            rank = "A",
            max_level = 3,
            prereq_jutsu = "shinobu_coupe_dragon",
            prereq_grade = "jonin",
            skill_point_cost = 1,
            hidden = true,
            icon = "ark_clans_hd/shinobu_mille_ombres",
            levels = {
                [1] = { description = "Des clones rouges frappent la cible.", chakra_cost = 350, damage_per_hit = 25, hits = 12, range = 700, final_explosion_damage = 150, final_explosion_radius = 300, cooldown = 12 },
                [2] = { description = "Plus de clones, plus de frappes.", chakra_cost = 470, damage_per_hit = 35, hits = 16, range = 800, final_explosion_damage = 220, final_explosion_radius = 350, cooldown = 12 },
                [3] = { description = "Mille ombres supremes.", chakra_cost = 620, damage_per_hit = 48, hits = 20, range = 900, final_explosion_damage = 320, final_explosion_radius = 400, cooldown = 12 },
            }
        },

        ["shinobu_dragon_sang"] = {
            name = "Dragon de Sang",
            rank = "A",
            max_level = 3,
            prereq_jutsu = "shinobu_souffle_demon",
            prereq_grade = "jonin",
            skill_point_cost = 1,
            hidden = true,
            icon = "ark_clans_hd/shinobu_dragon_sang",
            levels = {
                [1] = { description = "Invoque un dragon de sang sur une zone.", chakra_cost = 400, tick_damage = 55, heal = 6, tick_interval = 0.5, duration = 6, radius = 350, range = 900, cooldown = 20 },
                [2] = { description = "Dragon renforce.", chakra_cost = 540, tick_damage = 80, heal = 9, tick_interval = 0.45, duration = 7, radius = 400, range = 1000, cooldown = 20 },
                [3] = { description = "Dragon supreme.", chakra_cost = 710, tick_damage = 115, heal = 12, tick_interval = 0.4, duration = 8, radius = 450, range = 1100, cooldown = 20 },
            }
        },

        ["shinobu_jugement_oni"] = {
            name = "Jugement du Oni Rouge",
            rank = "S",
            max_level = 3,
            prereq_jutsu = "shinobu_aura_supreme",
            prereq_grade = "kage",
            skill_point_cost = 2,
            hidden = true,
            icon = "ark_clans_hd/shinobu_jugement_oni",
            levels = {
                [1] = { description = "Un Oni rouge geant frappe le sol.", chakra_cost = 700, damage = 450, radius = 700, knockback = 800, burn_damage = 25, burn_duration = 6, zone_tick_damage = 25, zone_duration = 5, cooldown = 40 },
                [2] = { description = "Jugement renforce.", chakra_cost = 920, damage = 600, radius = 800, knockback = 950, burn_damage = 35, burn_duration = 7, zone_tick_damage = 35, zone_duration = 6, cooldown = 40 },
                [3] = { description = "Jugement supreme.", chakra_cost = 1200, damage = 800, radius = 900, knockback = 1100, burn_damage = 50, burn_duration = 8, zone_tick_damage = 50, zone_duration = 7, cooldown = 40 },
            }
        },

        ["shinobu_domaine_maudit"] = {
            name = "Domaine du Samourai Maudit",
            rank = "SSS",
            max_level = 3,
            prereq_jutsu = "shinobu_jugement_oni",
            prereq_grade = "kage",
            skill_point_cost = 1,
            hidden = true,
            icon = "ark_clans_hd/shinobu_domaine_maudit",
            levels = {
                [1] = { description = "Fusion demoniaque (actif si HP < 40 pct).", chakra_cost = 600, hp_threshold = 0.4, duration = 12, speed_bonus = 220, dmg_bonus = 0.50, crit_chance = 0.35, resistance = 0.35, fear_radius = 400, fear_duration = 3, final_damage = 500, final_radius = 500, cooldown = 60 },
                [2] = { description = "Domaine renforce.", chakra_cost = 820, hp_threshold = 0.45, duration = 15, speed_bonus = 280, dmg_bonus = 0.65, crit_chance = 0.45, resistance = 0.45, fear_radius = 500, fear_duration = 4, final_damage = 700, final_radius = 600, cooldown = 60 },
                [3] = { description = "Domaine absolu.", chakra_cost = 1080, hp_threshold = 0.5, duration = 18, speed_bonus = 340, dmg_bonus = 0.80, crit_chance = 0.55, resistance = 0.55, fear_radius = 600, fear_duration = 5, final_damage = 1000, final_radius = 700, cooldown = 60 },
            }
        },
    }
}

ARK_CLANS["Fuma"] = {
    name = "Fuma",
    description = "Clan specialise dans le shuriken demon et les techniques filaires.",
    jutsu_tree = {

        ["fuma_shuriken"] = {
            name = "Shuriken demon",
            rank = "E",
            max_level = 3,
            prereq_jutsu = nil,
            prereq_grade = "genin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/fuma_shuriken",
            levels = {
                [1] = { description = "Apres mudras : grand shuriken a la main droite, lancer vers la visee (anim m_throw_windmillshuriken, depart 0,56 s).",
                        chakra_cost = 120, damage = 55, projectile_speed = 2200, cooldown = 22 },
                [2] = { description = "Shuriken plus rapide et plus tranchant.",
                        chakra_cost = 110, damage = 72, projectile_speed = 2500, cooldown = 20 },
                [3] = { description = "Maitrise du lancer.",
                        chakra_cost = 100, damage = 90, projectile_speed = 2800, cooldown = 18 },
            },
        },

        ["fuma_bakuretsu_shuriken"] = {
            name = "Bakuretsu Shuriken no Jutsu",
            rank = "B",
            max_level = 3,
            prereq_jutsu = "fuma_shuriken",
            prereq_grade = "chunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/fuma_bakuretsu_shuriken",
            levels = {
                [1] = { description = "Deux shurikens (cloche exterieure). Impact ennemi : explosion + projectiles secondaires ; paralysie 6 s dans la zone.",
                        chakra_cost = 220, damage_main = 45, damage_shard = 18, shard_count = 12, stun_duration = 6,
                        explosion_radius = 220, projectile_speed = 1750, cooldown = 38 },
                [2] = { description = "Explosion plus violente.",
                        chakra_cost = 240, damage_main = 58, damage_shard = 22, shard_count = 14, stun_duration = 6,
                        explosion_radius = 235, projectile_speed = 1880, cooldown = 35 },
                [3] = { description = "Pluie de shurikens devastatrice.",
                        chakra_cost = 260, damage_main = 72, damage_shard = 26, shard_count = 16, stun_duration = 6,
                        explosion_radius = 250, projectile_speed = 2000, cooldown = 32 },
            },
        },

        ["fuma_etranglement"] = {
            name = "Etranglement filaire",
            rank = "C",
            max_level = 3,
            prereq_jutsu = "fuma_bakuretsu_shuriken",
            prereq_grade = "kakunin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/fuma_etranglement",
            levels = {
                [1] = { description = "Fil lance a courte distance : etranglement ; relachement manuel (utiliser) ou fin du temps ; puis paralysie 3 s.",
                        chakra_cost = 260, damage = 75, strangle_duration_max = 4.0, strangle_stun_margin = 2.0, post_stun_duration = 3.0, range = 200, grip_width = 20, cooldown = 36 },
                [2] = { description = "Etau plus long.",
                        chakra_cost = 280, damage = 95, strangle_duration_max = 5.0, strangle_stun_margin = 2.0, post_stun_duration = 3.0, range = 200, grip_width = 20, cooldown = 33 },
                [3] = { description = "Execution silencieuse.",
                        chakra_cost = 300, damage = 115, strangle_duration_max = 6.0, strangle_stun_margin = 2.0, post_stun_duration = 3.0, range = 200, grip_width = 20, cooldown = 30 },
            },
        },

        ["fuma_aerial_shuriken_rain"] = {
            name = "Pluie de shurikens aerienne",
            rank = "A",
            max_level = 3,
            prereq_jutsu = "fuma_etranglement",
            prereq_grade = "tokubetsu_jonin",
            skill_point_cost = 1,
            icon = "ark_clans_hd/fuma_aerial_shuriken_rain",
            levels = {
                [1] = { description = "Saut + apogee (anim 1 s) : 10 petits shurikens a poursuite sur ennemis proches ; saignement 6 s.",
                        chakra_cost = 380, homing_count = 10, homing_radius = 900, homing_speed = 1400,
                        projectile_damage = 28, bleed_damage = 10, bleed_duration = 6, cooldown = 52,
                        -- Part des shurikens verrouilles sur la cible VISEE.
                        -- 1 = tous, 0 = ancienne repartition sur les alentours.
                        aim_focus_share = 1,
                        -- Portee et cone du point-and-click, independants de
                        -- homing_radius : on vise loin, on ramasse pres.
                        target_range = 3000, target_cone = 32 },
                [2] = { description = "Zone et degats augmentes.",
                        chakra_cost = 410, homing_count = 10, homing_radius = 1000, homing_speed = 1550,
                        projectile_damage = 34, bleed_damage = 12, bleed_duration = 6, cooldown = 48,
                        aim_focus_share = 1, target_range = 3000, target_cone = 32 },
                [3] = { description = "Pluie mortelle.",
                        chakra_cost = 440, homing_count = 10, homing_radius = 1100, homing_speed = 1700,
                        projectile_damage = 40, bleed_damage = 14, bleed_duration = 6, cooldown = 44,
                        aim_focus_share = 1, target_range = 3000, target_cone = 32 },
            },
        },

        ["fuma_shuriken_odama"] = {
            name = "Shuriken demon — Rafale chakra",
            rank = "S",
            max_level = 3,
            prereq_jutsu = "fuma_aerial_shuriken_rain",
            prereq_grade = "jonin",
            skill_point_cost = 2,
            icon = "ark_clans_hd/fuma_shuriken_odama",
            levels = {
                [1] = { description = "Comme le Rasenshuriken : saut, charge aerienne, lancer ; explosion chakra large (grand shuriken x2, sans sons RS).",
                        chakra_cost = 520, damage = 420, radius = 320, knockback_power = 720, knockback_up = 380,
                        cast_time = 2.8, ascent_height = 620, projectile_speed = 1800, cooldown = 72 },
                [2] = { description = "Explosion plus devastatrice.",
                        chakra_cost = 580, damage = 520, radius = 360, knockback_power = 780, knockback_up = 420,
                        cast_time = 2.8, ascent_height = 640, projectile_speed = 1800, cooldown = 68 },
                [3] = { description = "Rafale finale du chef.",
                        chakra_cost = 640, damage = 640, radius = 400, knockback_power = 840, knockback_up = 460,
                        cast_time = 2.75, ascent_height = 660, projectile_speed = 1800, cooldown = 64 },
            },
        },

    }
}

ARK_CLANS["Jugo"] = {
    name        = "Jugo",
    description = "Clan Jûgo — maîtrise des transformations organiques et de la nature.",
    jutsu_tree  = {},
}

-- ═══════════════════════════════════════════════════════════════════════
-- KARATACHI (Kiri) — pupille du Kirisogan, lames fantomes, basilics.
-- Toutes les valeurs vivent dans levels[n] : ARK_EQ.RegisterClans (fin de
-- fichier) enumere chaque cle numerique -> tout est tunable au panel.
-- ═══════════════════════════════════════════════════════════════════════
ARK_CLANS["Karatachi"] = {
    name        = "Karatachi",
    description = "Clan de la brume : pupille du Kirisogan, lames fantomes et basilics.",
    jutsu_tree  = {

    -- ── RANG E — racine (pupille) ───────────────────────────────────────
    ["karatachi_kirisogan"] = {
        name             = "Kirisogan",
        rank             = "E",
        max_level        = 3,
        prereq_jutsu     = nil,
        prereq_grade     = "genin",
        skill_point_cost = 2,
        icon             = "ark_clans_hd/karatachi_kirisogan",
        levels = {
            [1] = { description = "Pupille du Karatachi : voit les silhouettes a travers les murs, marque les cibles isolees et frappe plus fort en jutsu. Draine du chakra en continu.",
                    chakra_cost = 25, chakra_per_second = 5, cooldown = 10,
                    dmg_jutsu = 0.15, speed_bonus = 15,
                    isolated_damage = 0.15, alone_radius = 1000,
                    isolated_window = 8, isolated_lockout = 12, scan_rate = 0.5, crit_chance_bonus = 10, lock_damage = 0.15 },
            [2] = { description = "La pupille lit plus loin et exploite mieux l'isolement.",
                    chakra_cost = 30, chakra_per_second = 6, cooldown = 10,
                    dmg_jutsu = 0.20, speed_bonus = 20,
                    isolated_damage = 0.20, alone_radius = 1100,
                    isolated_window = 9, isolated_lockout = 11, scan_rate = 0.5, crit_chance_bonus = 15, lock_damage = 0.20 },
            [3] = { description = "Kirisogan acheve : rien ne reste seul dans la brume.",
                    chakra_cost = 35, chakra_per_second = 7, cooldown = 10,
                    dmg_jutsu = 0.25, speed_bonus = 25,
                    isolated_damage = 0.25, alone_radius = 1200,
                    isolated_window = 10, isolated_lockout = 10, scan_rate = 0.5, crit_chance_bonus = 20, lock_damage = 0.25 },
        }
    },

    -- ── RANG D ──────────────────────────────────────────────────────────
    ["karatachi_frappe_fantome"] = {
        name             = "Frappe Fantome",
        rank             = "D",
        max_level        = 3,
        prereq_jutsu     = "karatachi_kirisogan",
        prereq_grade     = "chunin",
        skill_point_cost = 2,
        icon             = "ark_clans_hd/karatachi_frappe_fantome",
        levels = {
            [1] = { description = "Se teleporte au contact de la cible visee et la taillade. Pendant la fenetre qui suit, chaque coup au corps a corps ouvre une plaie et ralentit.",
                    chakra_cost = 45, cooldown = 50, damage = 90, range = 1200,
                    blink_gap = 80, window_duration = 20, max_proc = 3,
                    slow_mult = 0.80, slow_duration = 5,
                    bleed_duration = 5, bleed_tick_rate = 0.5, bleed_damage = 6 },
            [2] = { description = "Frappe plus loin, plaies plus profondes.",
                    chakra_cost = 50, cooldown = 40, damage = 110, range = 1350,
                    blink_gap = 80, window_duration = 20, max_proc = 3,
                    slow_mult = 0.78, slow_duration = 5,
                    bleed_duration = 5, bleed_tick_rate = 0.5, bleed_damage = 8 },
            [3] = { description = "Le fantome ne rate plus rien.",
                    chakra_cost = 55, cooldown = 30, damage = 130, range = 1500,
                    blink_gap = 80, window_duration = 20, max_proc = 3,
                    slow_mult = 0.75, slow_duration = 5,
                    bleed_duration = 5, bleed_tick_rate = 0.5, bleed_damage = 10 },
        }
    },

    -- ── RANG C ──────────────────────────────────────────────────────────
    ["karatachi_avancee_spectrale"] = {
        name             = "Avancee Spectrale",
        rank             = "C",
        max_level        = 3,
        prereq_jutsu     = "karatachi_frappe_fantome",
        prereq_grade     = "tokubetsu_jonin",
        skill_point_cost = 2,
        icon             = "ark_clans_hd/karatachi_avancee_spectrale",
        levels = {
            [1] = { description = "Charge droit devant. Au contact, la cible encaisse une rafale de frappes avant d'etre plaquee au sol.",
                    chakra_cost = 70, cooldown = 50, damage = 22, finisher_damage = 60,
                    dash_duration = 0.5, dash_speed = 2000, hitbox_radius = 80,
                    hits = 8, hit_interval = 0.2,
        range           = 80, lock_duration = 2.4,
                    slam_velocity = 900 },
            [2] = { description = "Rafale plus longue, finish plus lourd.",
                    chakra_cost = 78, cooldown = 40, damage = 26, finisher_damage = 70,
                    dash_duration = 0.5, dash_speed = 2100, hitbox_radius = 80,
                    hits = 9, hit_interval = 0.2,
        range           = 80, lock_duration = 2.6,
                    slam_velocity = 950 },
            [3] = { description = "Dix lames au meme instant, puis le sol.",
                    chakra_cost = 85, cooldown = 30, damage = 30, finisher_damage = 80,
                    dash_duration = 0.5, dash_speed = 2200, hitbox_radius = 80,
                    hits = 10, hit_interval = 0.2,
        range           = 80, lock_duration = 2.8,
                    slam_velocity = 1000 },
        }
    },

    ["karatachi_brume"] = {
        name             = "Brume du Karatachi",
        rank             = "C",
        max_level        = 3,
        prereq_jutsu     = "karatachi_avancee_spectrale",
        prereq_grade     = "tokubetsu_jonin",
        skill_point_cost = 2,
        icon             = "ark_clans_hd/karatachi_brume",
        levels = {
            [1] = { description = "Nappe de brume qui suit le lanceur. Le porteur voit clair ; les autres sont noyes dedans.",
                    chakra_cost = 40, cooldown = 50, duration = 10, radius = 850,
                    blind_radius = 850, tick_rate = 0.4, fx_scale = 2.2, sanctuary = 1 },
            [2] = { description = "Brume plus dense et plus longue.",
                    chakra_cost = 45, cooldown = 40, duration = 13, radius = 975,
                    blind_radius = 975, tick_rate = 0.4, fx_scale = 2.5, sanctuary = 1 },
            [3] = { description = "On ne voit plus sa propre main dedans.",
                    chakra_cost = 50, cooldown = 30, duration = 16, radius = 1100,
                    blind_radius = 1100, tick_rate = 0.4, fx_scale = 2.8, sanctuary = 1 },
        }
    },

    -- ── RANG B ──────────────────────────────────────────────────────────
    ["karatachi_petrification_basilic"] = {
        name             = "Petrification du Basilic",
        rank             = "B",
        max_level        = 3,
        prereq_jutsu     = "karatachi_brume",
        prereq_grade     = "jonin",
        skill_point_cost = 2,
        icon             = "ark_clans_hd/karatachi_petrification_basilic",
        levels = {
            [1] = { description = "Un basilic rampe au sol vers l'avant. Le premier ennemi touche est enserre, immobilise, puis broye.",
                    chakra_cost = 70, cooldown = 45, damage = 90,
                    speed = 900, max_distance = 1000, hit_radius = 45,
                    wrap_duration = 2.0, model_scale = 1.0 },
            [2] = { description = "Le basilic va plus loin et serre plus longtemps.",
                    chakra_cost = 80, cooldown = 40, damage = 110,
                    speed = 1000, max_distance = 1200, hit_radius = 48,
                    wrap_duration = 2.5, model_scale = 1.1 },
            [3] = { description = "L'etreinte ne se defait plus.",
                    chakra_cost = 90, cooldown = 35, damage = 130,
                    speed = 1100, max_distance = 1400, hit_radius = 50,
                    wrap_duration = 3.0, model_scale = 1.2 },
        }
    },

    -- ── RANG S ──────────────────────────────────────────────────────────
    ["karatachi_execution_fractale"] = {
        name             = "Execution Fractale",
        rank             = "S",
        max_level        = 3,
        prereq_jutsu     = "karatachi_petrification_basilic",
        prereq_grade     = "commandant_jonin",
        skill_point_cost = 3,
        icon             = "ark_clans_hd/karatachi_execution_fractale",
        levels = {
            [1] = { description = "Bond en arriere dans un nuage de fumee : le lanceur laisse une couronne de shurikens en orbite. E sur un ennemi et toute la couronne fond sur lui.",
                    chakra_cost = 85, cooldown = 50, duration = 5,
                    shuriken_count = 8, shuriken_damage = 20, speed_bonus = 50,
                    dash_forward = 700, dash_up = 250,
                    orbit_radius = 100, orbit_speed = 120, homing_speed = 800,
                    hit_radius = 60, lifetime = 6, lock_range = 2000 },
            [2] = { description = "Plus de lames, plus longtemps.",
                    chakra_cost = 95, cooldown = 42, duration = 6,
                    shuriken_count = 9, shuriken_damage = 24, speed_bonus = 65,
                    dash_forward = 750, dash_up = 260,
                    orbit_radius = 105, orbit_speed = 130, homing_speed = 850,
                    hit_radius = 62, lifetime = 7, lock_range = 2200 },
            [3] = { description = "Dix lames, une seule cible.",
                    chakra_cost = 105, cooldown = 35, duration = 7,
                    shuriken_count = 10, shuriken_damage = 28, speed_bonus = 80,
                    dash_forward = 800, dash_up = 270,
                    orbit_radius = 110, orbit_speed = 140, homing_speed = 900,
                    hit_radius = 64, lifetime = 8, lock_range = 2400 },
        }
    },

    ["karatachi_deplacement_basilic"] = {
        name             = "Deplacement du Basilic",
        rank             = "S",
        max_level        = 3,
        prereq_jutsu     = "karatachi_petrification_basilic",
        prereq_grade     = "commandant_jonin",
        skill_point_cost = 2,
        icon             = "ark_clans_hd/karatachi_deplacement_basilic",
        levels = {
            [1] = { description = "Un basilic sort de la brume et se laisse monter. Il encaisse a la place de son cavalier tant qu'il tient, et pietine ce qu'il traverse. E pour descendre.",
                    chakra_cost = 30, cooldown = 50, duration = 20,
                    mount_hp = 600, mount_speed = 500, model_scale = 1.2,
                    trample_damage = 40, trample_radius = 90, trample_rate = 0.6 },
            [2] = { description = "Bete plus resistante et plus vive.",
                    chakra_cost = 25, cooldown = 40, duration = 25,
                    mount_hp = 850, mount_speed = 560, model_scale = 1.3,
                    trample_damage = 55, trample_radius = 100, trample_rate = 0.55 },
            [3] = { description = "Rien ne passe la gueule du basilic.",
                    chakra_cost = 20, cooldown = 30, duration = 30,
                    mount_hp = 1100, mount_speed = 620, model_scale = 1.4,
                    trample_damage = 70, trample_radius = 110, trample_rate = 0.5 },
        }
    },

    }
}

-- ══════════════════════════════════════════════════════════════════════════
-- CLAN NARA
-- Toutes les valeurs vivent dans levels[n] : ARK_EQ.RegisterClans (fin de
-- fichier) les enumere une par une et les expose au panel d'equilibrage.
-- ══════════════════════════════════════════════════════════════════════════
ARK_CLANS["Nara"] = {
    name        = "Nara",
    description = "Clan de l'ombre : l'ombre s'etire, atteint l'adversaire et lui vole ses gestes.",
    jutsu_tree  = {

    ["nara_kagemane"] = {
        name             = "Kagemane",
        rank             = "C",
        max_level        = 3,
        prereq_jutsu     = nil,
        prereq_grade     = "chunin",
        skill_point_cost = 2,
        icon             = "ark_clans_hd/nara_kagemane",
        levels = {
            [1] = { description = "L'ombre s'etire devant soi et se dirige au regard. Si elle touche un ennemi, il reproduit chaque geste du lanceur et ne peut plus lancer de technique. R annule.",
                    chakra_cost = 60, cooldown = 45, duration = 3,
                    extend_speed = 350, max_length = 1000, hit_radius = 60,
                    min_length = 80, shadow_lifetime = 15, move_speed = 400 },
            [2] = { description = "L'ombre file plus vite et porte plus loin.",
                    chakra_cost = 80, cooldown = 40, duration = 4,
                    extend_speed = 400, max_length = 1200, hit_radius = 60,
                    min_length = 80, shadow_lifetime = 15, move_speed = 400 },
            [3] = { description = "Kagemane acheve : la prise tient le temps qu'il faut.",
                    chakra_cost = 100, cooldown = 35, duration = 5,
                    extend_speed = 450, max_length = 1400, hit_radius = 60,
                    min_length = 80, shadow_lifetime = 15, move_speed = 400 },
        }
    },

    }
}

-- ═══════════════════════════════════════════════════════════════════════
-- KAMI — ancien Kekkei Genkai passe en CLAN le 18/09/2026.
--
-- Le passage est un simple deplacement de table : la structure des six
-- techniques est identique des deux cotes, et les cles du panel
-- d'equilibrage sont batties sur l'identifiant de la technique
-- (kami_mur_papier_chakra_cost_lv1...), pas sur la categorie — les reglages
-- sauvegardes survivent donc au deplacement.
--
-- Kami ne figure NI dans SECURE_KGS (tirage) NI dans ARK_KG_RARITY : il n'a
-- jamais ete tirable, il s'octroyait a la main. Il s'octroie maintenant par
-- /setclan, comme les autres clans.
-- ═══════════════════════════════════════════════════════════════════════
ARK_CLANS["Kami"] = {
    name        = "Kami",
    description = "Clan Kami — maitrise du papier : murs, lances, cocons et ailes de faucheuse.",
    jutsu_tree  = {
        ["kami_mur_papier"] = {
            name = "Kami : Mur de Papier",
            rank = "E",
            prereq_grade = "genin",
            prereq_jutsu = nil,
            max_level = 5,
            skill_point_cost = 1,
            icon = "ark_kg_hd/kami_mur_papier",

            levels = {
                [1] = { description = "Invoque un mur de papier qui avance lentement.\n[PvP] Bloque les joueurs et les projectiles ; une explosion se déclenche devant le mur à chaque impact.", chakra_cost = 55, cooldown = 32, duration = 5.0, wall_speed = 48, half_width = 80, half_height = 120, half_depth = 18, explosion_damage = 40, explosion_radius = 190, blast_cooldown = 0.65 },
                [2] = { description = "Mur plus résistant et persistant.\n[PvP] Durée et dégâts d'explosion augmentés.", chakra_cost = 65, cooldown = 30, duration = 6.25, wall_speed = 52, half_width = 82, half_height = 125, half_depth = 19, explosion_damage = 48, explosion_radius = 200, blast_cooldown = 0.65 },
                [3] = { description = "Rideau de papier épais.\n[PvP] Zone d'explosion élargie.", chakra_cost = 75, cooldown = 28, duration = 7.5, wall_speed = 56, half_width = 85, half_height = 128, half_depth = 20, explosion_damage = 56, explosion_radius = 210, blast_cooldown = 0.6 },
                [4] = { description = "Barrière avancée du fond des archives.\n[PvP] Vitesse du mur et dégâts d'explosion accrus.", chakra_cost = 85, cooldown = 26, duration = 8.75, wall_speed = 60, half_width = 88, half_height = 132, half_depth = 21, explosion_damage = 64, explosion_radius = 220, blast_cooldown = 0.6 },
                [5] = { description = "Maîtrise du mur absolu de Konan.\n[PvP] Tenue prolongée, explosions dévastatrices.", chakra_cost = 95, cooldown = 24, duration = 10.0, wall_speed = 64, half_width = 92, half_height = 136, half_depth = 22, explosion_damage = 72, explosion_radius = 235, blast_cooldown = 0.55 },
            }
        },

        ["kami_papillon"] = {
            name = "Kami : Papillon de Papier",
            rank = "E",
            prereq_grade = "genin",
            prereq_jutsu = "kami_mur_papier",
            max_level = 5,
            skill_point_cost = 1,
            icon = "ark_kg_hd/kami_papillon",

            levels = {
                [1] = { description = "Lance un papillon de papier qui lie l'ennemi.\n[PvP] La cible subit +50% de dégâts du lanceur pendant 6s.", chakra_cost = 200, damage = 30, cooldown = 25, speed = 1400, range = 1400, buff_percent = 0.50, debuff_percent = 0.50, link_duration = 6 },
                [2] = { description = "Papillon plus rapide et lien renforcé.\n[PvP] Buff/debuff à 75%.", chakra_cost = 220, damage = 35, cooldown = 27, speed = 1400, range = 1400, buff_percent = 0.75, debuff_percent = 0.75, link_duration = 6 },
                [3] = { description = "Maîtrise intermédiaire du papillon.\n[PvP] Dégâts d'impact accrus.", chakra_cost = 240, damage = 40, cooldown = 29, speed = 1400, range = 1400, buff_percent = 1.00, debuff_percent = 1.00, link_duration = 6 },
                [4] = { description = "Papillon dévastateur.\n[PvP] Buff/debuff à 125%.", chakra_cost = 260, damage = 45, cooldown = 31, speed = 1400, range = 1400, buff_percent = 1.25, debuff_percent = 1.25, link_duration = 6 },
                [5] = { description = "Maîtrise totale du Papillon de Papier.\n[PvP] Lien de papier absolu.", chakra_cost = 280, damage = 50, cooldown = 33, speed = 1400, range = 1400, buff_percent = 1.50, debuff_percent = 1.50, link_duration = 6 },
            }
        },

        ["kami_lance"] = {
            name = "Kami : Lance de Papier",
            rank = "D",
            prereq_grade = "chunin",
            prereq_jutsu = "kami_papillon",
            max_level = 5,
            skill_point_cost = 1,
            icon = "ark_kg_hd/kami_lance",

            levels = {
                [1] = { description = "Projette une lance de papier immobilisante.\n[PvP] Stun la cible puis explosion.", chakra_cost = 220, damage = 35, cooldown = 28, speed = 1400, range = 1200, stun_duration = 2.0, explosion_damage = 35, explosion_radius = 140 },
                [2] = { description = "Lance plus puissante.\n[PvP] Durée de stun et rayon accrus.", chakra_cost = 230, damage = 40, cooldown = 27, speed = 1400, range = 1300, stun_duration = 2.25, explosion_damage = 45, explosion_radius = 150 },
                [3] = { description = "Maîtrise intermédiaire de la lance.\n[PvP] Explosion dévastatrice.", chakra_cost = 240, damage = 45, cooldown = 26, speed = 1400, range = 1400, stun_duration = 2.5, explosion_damage = 55, explosion_radius = 160 },
                [4] = { description = "Lance transperçante.\n[PvP] Stun prolongé.", chakra_cost = 250, damage = 50, cooldown = 25, speed = 1400, range = 1500, stun_duration = 2.75, explosion_damage = 65, explosion_radius = 170 },
                [5] = { description = "Maîtrise totale de la Lance de Papier.\n[PvP] Immobilisation et destruction.", chakra_cost = 260, damage = 55, cooldown = 24, speed = 1400, range = 1600, stun_duration = 3.0, explosion_damage = 75, explosion_radius = 180 },
            }
        },

        ["kami_roues"] = {
            name = "Kami : Roues de Papier",
            rank = "C",
            prereq_grade = "kakunin",
            prereq_jutsu = "kami_lance",
            max_level = 5,
            skill_point_cost = 1,
            icon = "ark_kg_hd/kami_roues",

            levels = {
                [1] = { description = "Envoie deux roues de papier tranchantes.\n[PvP] Boomerang qui ralentit les cibles touchées. Rappel avec E.", chakra_cost = 300, damage = 40, damage_return = 50, cooldown = 35, speed = 800, return_speed = 1000, range = 1200, slow_percent = 0.40, slow_duration = 1.0 },
                [2] = { description = "Roues plus rapides.\n[PvP] Portée et dégâts accrus.", chakra_cost = 320, damage = 50, damage_return = 60, cooldown = 37, speed = 900, return_speed = 1100, range = 1300, slow_percent = 0.40, slow_duration = 1.2 },
                [3] = { description = "Maîtrise intermédiaire des roues.\n[PvP] Ralentissement amélioré.", chakra_cost = 340, damage = 60, damage_return = 70, cooldown = 39, speed = 1000, return_speed = 1200, range = 1400, slow_percent = 0.50, slow_duration = 1.4 },
                [4] = { description = "Roues de papier dévastatrices.\n[PvP] Dégâts massifs au passage.", chakra_cost = 360, damage = 70, damage_return = 80, cooldown = 41, speed = 1100, return_speed = 1300, range = 1500, slow_percent = 0.50, slow_duration = 1.6 },
                [5] = { description = "Maîtrise totale des Roues de Papier.\n[PvP] Contrôle de zone total.", chakra_cost = 380, damage = 80, damage_return = 90, cooldown = 43, speed = 1200, return_speed = 1400, range = 1600, slow_percent = 0.60, slow_duration = 2.0 },
            }
        },

        ["kami_cocon"] = {
            name = "Kami : Cocon Tourbillonnant",
            rank = "B",
            prereq_grade = "tokubetsu_jonin",
            prereq_jutsu = "kami_roues",
            max_level = 5,
            skill_point_cost = 1,
            icon = "ark_kg_hd/kami_cocon",

            levels = {
                [1] = { description = "S'enveloppe d'un cocon de papier protecteur.\n[PvP] Invulnérable, tornade AoE avec attraction, vol de vie. Release avec E.", chakra_cost = 200, damage_tick = 15, cooldown = 45, duration = 8, radius = 130, heal_percent = 0.30, cocon_hp = 250, pull_strength = 8, flat_heal = 150 },
                [2] = { description = "Cocon renforcé.\n[PvP] Durée et soin accrus.", chakra_cost = 190, damage_tick = 18, cooldown = 43, duration = 8.5, radius = 135, heal_percent = 0.33, cocon_hp = 275, pull_strength = 9, flat_heal = 175 },
                [3] = { description = "Maîtrise intermédiaire du cocon.\n[PvP] Rayon de dégâts élargi.", chakra_cost = 180, damage_tick = 22, cooldown = 40, duration = 9, radius = 140, heal_percent = 0.35, cocon_hp = 300, pull_strength = 10, flat_heal = 200 },
                [4] = { description = "Cocon de papier impénétrable.\n[PvP] PV du cocon augmentés.", chakra_cost = 170, damage_tick = 26, cooldown = 38, duration = 9.5, radius = 145, heal_percent = 0.38, cocon_hp = 325, pull_strength = 11, flat_heal = 225 },
                [5] = { description = "Maîtrise totale du Cocon Tourbillonnant.\n[PvP] Protection et régénération ultimes.", chakra_cost = 150, damage_tick = 30, cooldown = 35, duration = 10, radius = 150, heal_percent = 0.40, cocon_hp = 350, pull_strength = 12, flat_heal = 250 },
            }
        },

        ["kami_faucheuse"] = {
            name = "Kami : La Faucheuse",
            rank = "S",
            prereq_grade = "jonin",
            prereq_jutsu = "kami_cocon",
            max_level = 3,
            skill_point_cost = 3,
            icon = "ark_kg_hd/kami_faucheuse",

            levels = {
                [1] = { description = "Active des ailes de papier et une faux.\n[PvP] Vol libre, combo slash, attaque spéciale F (grab + combo aérien).", chakra_cost = 300, damage = 60, cooldown = 90, duration = 18, fly_speed = 500, resistance = 0.80, air_combo_damage = 50, air_combo_stun = 1.0, dash_force = 2000 },
                [2] = { description = "Faucheuse plus rapide.\n[PvP] Vitesse de vol et dégâts accrus.", chakra_cost = 250, damage = 80, cooldown = 80, duration = 18, fly_speed = 600, resistance = 0.80, air_combo_damage = 65, air_combo_stun = 1.25, dash_force = 2000 },
                [3] = { description = "Maîtrise totale de La Faucheuse.\n[PvP] Ange de papier dévastateur.", chakra_cost = 200, damage = 100, cooldown = 70, duration = 18, fly_speed = 700, resistance = 0.80, air_combo_damage = 80, air_combo_stun = 1.5, dash_force = 2000 },
            }
        },
    },
}

-- ═══════════════════════════════════════════════════════════════════════
-- CLAN ABURAME (Konoha) : trois techniques et un passif, addon ark_clan_aburame
-- (moteur ARK_ERMITE). Valeurs RENFORCEES le 05/11/2026 (durees, recharges,
-- degats) en attendant le reglage de l'equipe d'equilibrage.
-- Toutes les valeurs vivent dans levels[n] : ARK_EQ.RegisterClans (fin de
-- fichier) enumere chaque cle numerique -> tout est tunable au panel.
-- ═══════════════════════════════════════════════════════════════════════
ARK_CLANS["Aburame"] = {
    name        = "Aburame",
    description = "Clan des insectes de Konoha : leurs corps abritent une colonie de kikaichu.",
    jutsu_tree  = {

    -- ── RANG B — racine (l'insecte espion) ──────────────────────────────
    ["aburame_mouchard"] = {
        name             = "Insecte Espion",
        rank             = "B",
        max_level        = 5,
        prereq_jutsu     = nil,
        prereq_grade     = "genin",
        skill_point_cost = 1,
        icon             = "ark_clans_hd/aburame_mouchard",
        levels = {
            [1] = { description = "Son esprit passe dans un kikaichu qui part espionner au loin (Saut monte, Accroupi descend) : il entend ce qui se dit autour et peut parler par lui ; d'un clic, l'insecte se pose sur un adversaire et le revele. Utiliser : retour au corps. Le corps reste sur place, vulnerable.",
                    chakra_cost = 60, cooldown = 45, duration = 180, portee = 5000, portee_ecoute = 800, duree_marque = 60 },
            [2] = { description = "L'espion tient plus longtemps et va plus loin.",
                    chakra_cost = 60, cooldown = 40, duration = 240, portee = 7000, portee_ecoute = 850, duree_marque = 70 },
            [3] = { description = "L'espion peut traverser un village entier.",
                    chakra_cost = 60, cooldown = 35, duration = 300, portee = 10000, portee_ecoute = 900, duree_marque = 80 },
            [4] = { description = "L'espion ne revient plus qu'a la demande.",
                    chakra_cost = 60, cooldown = 30, duration = 420, portee = 12000, portee_ecoute = 950, duree_marque = 90 },
            [5] = { description = "Technique achevee : rien n'echappe a l'espion.",
                    chakra_cost = 60, cooldown = 25, duration = 540, portee = 15000, portee_ecoute = 1000, duree_marque = 120 },
        }
    },

    -- ── RANG B — la colonie parasite (passif + linceul) ────────────────
    ["aburame_parasite"] = {
        name             = "Colonie Parasite",
        rank             = "B",
        max_level        = 5,
        prereq_jutsu     = "aburame_mouchard",
        prereq_grade     = "genin_confirme",
        skill_point_cost = 1,
        icon             = "ark_clans_hd/aburame_parasite",
        -- PANEL D'EQUILIBRAGE (13/12/2026, Slayn : « ya moyent de rajouter dans le pannelle le passif aburamer svp / les
        -- isecte qui se colle a toi apres chaque attaque »). Le passif (ark_aburame/sv_parasites.lua, AB.PARASITE) prend
        -- chaque champ du niveau appris, relu a chaque coup porte (ARK_CLANS_SV.GetJutsuConfig, reglages du panel
        -- compris). Valeurs ecrites = les defauts d'AB.PARASITE : rien ne change en jeu tant qu'on n'y touche pas.
        -- purge_max et purge_par_insecte n'y sont pas : ils ne servaient qu'a l'ancienne purge en QTE, plus jouee
        -- depuis le 18/11 (un insecte arrache toutes les purge_rythme secondes).
        eq_libelles = {
            charges_coup  = "Passif · insectes posés sur la cible à chaque coup (0 = passif coupé)",
            fenetre_coup  = "Passif · délai mini entre deux dépôts sur la même cible (s ; les coups d'un même sort comptent pour un)",
            charges_max   = "Passif · insectes au plus sur une même cible",
            piqure_tic    = "Passif · intervalle entre deux piqûres (s)",
            piqure_degats = "Passif · dégâts par insecte et par piqûre",
            piqure_chakra = "Passif · chakra volé par insecte et par piqûre",
            calme         = "Passif · secondes sans coup échangé avec l'Aburame avant que la cible puisse s'en défaire",
            eloigne       = "Passif · distance mini à l'Aburame pour s'en défaire (u ; 0 = aucune)",
            purge_rythme  = "Passif · purge : un insecte arraché toutes les n secondes",
            purge_ralenti = "Passif · purge : vitesse de la cible pendant qu'elle les arrache (1 = normale)",
            deperissement = "Passif · Aburame mort, parti ou trop loin : un insecte lâche prise toutes les n secondes",
            portee_lien   = "Passif · distance à l'Aburame au-delà de laquelle les insectes ne piquent plus et dépérissent (u)",
        },
        eq_bornes = {
            charges_coup  = { 0, 10, 1 },
            fenetre_coup  = { 0, 3, 0.05 },
            charges_max   = { 1, 63, 1 },
            piqure_tic    = { 0.25, 10, 0.05 },
            piqure_degats = { 0, 50, 0.1 },
            piqure_chakra = { 0, 10, 0.05 },
            calme         = { 0, 30, 0.5 },
            eloigne       = { 0, 3000, 25 },
            purge_rythme  = { 0.1, 10, 0.05 },
            purge_ralenti = { 0.05, 1, 0.05 },
            deperissement = { 0.5, 60, 0.5 },
            portee_lien   = { 500, 20000, 100 },
        },
        levels = {
            [1] = { description = "Passif : chaque coup laisse des kikaichu sur l'adversaire ; ils restent sur lui et le piquent, de plus en plus nombreux. Pour s'en défaire, il doit s'éloigner du combat et les arracher un à un. Lancer : une couche d'insectes coule jusqu'à lui, grimpe des pieds à la tête et l'enferme (plus il en porte, plus elle tient).",
                    chakra_cost = 70, cooldown = 30, charges_max = 12, piqure_degats = 1.5, piqure_chakra = 0.4,
                    charges_coup = 1, fenetre_coup = 0.35, piqure_tic = 1.5, calme = 4, eloigne = 0,
                    purge_rythme = 1.0, purge_ralenti = 0.45, deperissement = 4, portee_lien = 4000,
                    linceul_degats = 14, tenue_max = 3.2, linceul_charges = 3 },
            [2] = { description = "Plus d'insectes tiennent sur lui, ils piquent plus fort.",
                    chakra_cost = 70, cooldown = 28, charges_max = 14, piqure_degats = 1.7, piqure_chakra = 0.45,
                    charges_coup = 1, fenetre_coup = 0.35, piqure_tic = 1.5, calme = 4, eloigne = 0,
                    purge_rythme = 1.0, purge_ralenti = 0.45, deperissement = 4, portee_lien = 4000,
                    linceul_degats = 17, tenue_max = 3.4, linceul_charges = 3 },
            [3] = { description = "Le linceul tient plus longtemps.",
                    chakra_cost = 70, cooldown = 26, charges_max = 16, piqure_degats = 1.9, piqure_chakra = 0.5,
                    charges_coup = 1, fenetre_coup = 0.35, piqure_tic = 1.5, calme = 4, eloigne = 0,
                    purge_rythme = 1.0, purge_ralenti = 0.45, deperissement = 4, portee_lien = 4000,
                    linceul_degats = 20, tenue_max = 3.6, linceul_charges = 4 },
            [4] = { description = "La colonie ne le lâche plus.",
                    chakra_cost = 70, cooldown = 24, charges_max = 18, piqure_degats = 2.1, piqure_chakra = 0.55,
                    charges_coup = 1, fenetre_coup = 0.35, piqure_tic = 1.5, calme = 4, eloigne = 0,
                    purge_rythme = 1.0, purge_ralenti = 0.45, deperissement = 4, portee_lien = 4000,
                    linceul_degats = 23, tenue_max = 3.8, linceul_charges = 4 },
            [5] = { description = "Technique achevée : il devient une ruche vivante.",
                    chakra_cost = 70, cooldown = 22, charges_max = 20, piqure_degats = 2.4, piqure_chakra = 0.6,
                    charges_coup = 1, fenetre_coup = 0.35, piqure_tic = 1.5, calme = 4, eloigne = 0,
                    purge_rythme = 1.0, purge_ralenti = 0.45, deperissement = 4, portee_lien = 4000,
                    linceul_degats = 26, tenue_max = 4.0, linceul_charges = 5 },
        }
    },

    -- ── RANG A ──────────────────────────────────────────────────────────
    ["aburame_essaim"] = {
        name             = "Essaim Vivant",
        rank             = "A",
        max_level        = 5,
        prereq_jutsu     = "aburame_mouchard",
        prereq_grade     = "genin_confirme",
        skill_point_cost = 1,
        icon             = "ark_clans_hd/aburame_essaim",
        levels = {
            [1] = { description = "Son corps se defait en une immense nuee qui se deplace avec lui, plus vite qu'a pied ; aucun coup ne le touche tant qu'il est la nuee. Tout adversaire pris dedans est mordu, empoisonne et ralenti ; un fouet jaillit vers la proie la plus proche. Utiliser : la nuee fond sur l'adversaire vise et le devore.",
                    chakra_cost = 90, cooldown = 40, duration = 14, rayon = 280, degats_tic = 18, poison_tic = 8,
                    degats_fouet = 60, chakra_fouet = 18, degats_ruee = 110 },
            [2] = { description = "La nuee mord plus fort et tient plus longtemps.",
                    chakra_cost = 95, cooldown = 37, duration = 16, rayon = 290, degats_tic = 22, poison_tic = 9,
                    degats_fouet = 70, chakra_fouet = 20, degats_ruee = 130 },
            [3] = { description = "La nuee s'etend et devore plus vite.",
                    chakra_cost = 100, cooldown = 34, duration = 18, rayon = 300, degats_tic = 26, poison_tic = 10,
                    degats_fouet = 80, chakra_fouet = 22, degats_ruee = 150 },
            [4] = { description = "La nuee ne lache plus sa proie.",
                    chakra_cost = 105, cooldown = 31, duration = 20, rayon = 310, degats_tic = 30, poison_tic = 11,
                    degats_fouet = 90, chakra_fouet = 24, degats_ruee = 170 },
            [5] = { description = "Technique achevee : la nuee devore tout ce qu'elle touche.",
                    chakra_cost = 110, cooldown = 28, duration = 22, rayon = 320, degats_tic = 34, poison_tic = 12,
                    degats_fouet = 100, chakra_fouet = 26, degats_ruee = 190 },
        }
    },

    -- ── RANG S ──────────────────────────────────────────────────────────
    ["aburame_ruche"] = {
        name             = "Ruche Forteresse",
        rank             = "S",
        max_level        = 5,
        prereq_jutsu     = "aburame_essaim",
        prereq_grade     = "chunin",
        skill_point_cost = 2,
        icon             = "ark_clans_hd/aburame_ruche",
        levels = {
            [1] = { description = "Il tisse une ruche vivante qui l'emporte en son coeur. Lui et ses allies dans l'enceinte sont a l'abri : tout coup qui les vise est encaisse par la ruche, qui les soigne a chaque battement. Elle finit par se dechirer et repousse les ennemis proches. Utiliser (E) : en sortir quand il le veut. Au sol seulement.",
                    chakra_cost = 150, cooldown = 50, duration = 15, pv = 1500, soin = 120, chakra_tic = 8,
                    degats_eclat = 120, ralenti = 0.55, rayon = 220 },
            [2] = { description = "La ruche tient plus longtemps, encaisse et soigne davantage.",
                    chakra_cost = 150, cooldown = 47, duration = 18, pv = 2000, soin = 160, chakra_tic = 9,
                    degats_eclat = 150, ralenti = 0.5, rayon = 220 },
            [3] = { description = "La ruche devient une veritable forteresse.",
                    chakra_cost = 150, cooldown = 44, duration = 21, pv = 2500, soin = 200, chakra_tic = 10,
                    degats_eclat = 180, ralenti = 0.45, rayon = 220 },
            [4] = { description = "La ruche resiste a presque tout.",
                    chakra_cost = 150, cooldown = 41, duration = 24, pv = 3000, soin = 240, chakra_tic = 11,
                    degats_eclat = 210, ralenti = 0.4, rayon = 220 },
            [5] = { description = "Technique achevee : rien ne passe.",
                    chakra_cost = 150, cooldown = 38, duration = 28, pv = 3600, soin = 280, chakra_tic = 12,
                    degats_eclat = 240, ralenti = 0.35, rayon = 220 },
        }
    },

    -- ── KAKUNIN — la nuee vengeresse (idee des joueurs, 18/11/2026) ──────
    ["aburame_vengeance"] = {
        name             = "Nuée Vengeresse",
        rank             = "S",
        max_level        = 5,
        prereq_jutsu     = "aburame_ruche",
        prereq_grade     = "kakunin",
        skill_point_cost = 2,
        icon             = "ark_clans_hd/aburame_vengeance",
        levels = {
            [1] = { description = "Une fine couche de kikaichu le couvre et guette. Quiconque le frappe, au contact comme à distance, reçoit la riposte : les insectes jaillissent sur lui, le paralysent, le mordent et lui rongent du chakra. Chaque agresseur n'est paralysé qu'une fois.",
                    chakra_cost = 90, cooldown = 40, duration = 6, ripostes = 2, paralysie = 1.4, degats = 25, chakra_ronge = 15, portee = 900 },
            [2] = { description = "La couche tient plus longtemps, la paralysie dure plus.",
                    chakra_cost = 90, cooldown = 38, duration = 7, ripostes = 2, paralysie = 1.6, degats = 30, chakra_ronge = 18, portee = 900 },
            [3] = { description = "Une riposte de plus en réserve.",
                    chakra_cost = 95, cooldown = 36, duration = 7, ripostes = 3, paralysie = 1.8, degats = 35, chakra_ronge = 21, portee = 900 },
            [4] = { description = "Les morsures se font plus profondes.",
                    chakra_cost = 95, cooldown = 34, duration = 8, ripostes = 3, paralysie = 2.0, degats = 40, chakra_ronge = 24, portee = 900 },
            [5] = { description = "Technique achevée : nul ne le touche impunément.",
                    chakra_cost = 100, cooldown = 32, duration = 9, ripostes = 4, paralysie = 2.2, degats = 45, chakra_ronge = 28, portee = 900 },
        }
    },

    -- ── TOKUBETSU JONIN — la tornade de kikaichu (idee des joueurs, 18/11/2026) ──
    ["aburame_tornade"] = {
        name             = "Tornade de Kikaichu",
        rank             = "S",
        max_level        = 5,
        prereq_jutsu     = "aburame_vengeance",
        prereq_grade     = "tokubetsu_jonin",
        skill_point_cost = 2,
        icon             = "ark_clans_hd/aburame_tornade",
        levels = {
            [1] = { description = "Une tornade d'insectes se lève autour de lui et le suit. Elle encaisse une part de chaque coup, rejette, mord et ralentit les adversaires qui y entrent. Il avance plus lentement en son cœur.",
                    chakra_cost = 120, cooldown = 50, duration = 6, reduction = 0.30, degats = 18, rayon = 190 },
            [2] = { description = "La tornade tient plus longtemps et encaisse davantage.",
                    chakra_cost = 120, cooldown = 48, duration = 7, reduction = 0.33, degats = 22, rayon = 190 },
            [3] = { description = "Les insectes mordent plus fort.",
                    chakra_cost = 125, cooldown = 46, duration = 7, reduction = 0.36, degats = 26, rayon = 190 },
            [4] = { description = "Une muraille vivante.",
                    chakra_cost = 125, cooldown = 44, duration = 8, reduction = 0.40, degats = 30, rayon = 190 },
            [5] = { description = "Technique achevée : la tempête le garde.",
                    chakra_cost = 130, cooldown = 42, duration = 9, reduction = 0.45, degats = 35, rayon = 190 },
        }
    },

    },
}

-- CLAN SUIKO (09/12/2026) : declare par ark_clan_suiko (ark_suiko/sh_config.lua) en mode classique seulement.
if ARK_SUIKO and ARK_SUIKO.DeclarerClan then ARK_SUIKO.DeclarerClan() end

if ARK_EQ and ARK_EQ.RegisterClans then
    ARK_EQ.RegisterClans(ARK_CLANS)
    ARK_EQ.ApplyOverrides()
end

