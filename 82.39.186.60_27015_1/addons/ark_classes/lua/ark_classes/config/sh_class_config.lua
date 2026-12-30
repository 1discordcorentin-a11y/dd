-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/config/sh_class_config.lua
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

CLASS_SKILL_TREES = {
    ["medecin"] = {
        name = "Médecin",
        description = "Maître de la guérison et du soutien",
        color = Color(100, 255, 100),
        icon = "ark_class/ark_medecin/ark_medic_passif",

        jutsus = {
            ["medecin_passif"] = {
                name = "Régénération Naturelle",
                rank = "E",
                is_passive = true,
                max_level = 5,
                skill_point_cost = 1,
                icon = "ark_classes_hd/medecin_passif",
                description = "Régénération lente et constante de vos points de vie.",
                -- Panel d'equilibrage (18/12/2026) : regen_percent est une FRACTION des PV max, relue a chaque soin
                -- (sv_class_passives.lua). Le libelle brut « regen_percent » ne disait pas l'unite.
                eq_libelles = {
                    regen_percent = "Soin : part des PV max rendue a chaque soin (fraction : 0.01 = 1 %)",
                    regen_interval = "Temps entre deux soins (sec)",
                },
                eq_bornes = {
                    regen_percent = { 0, 1, 0.0025 },
                    regen_interval = { 1, 400, 1 },
                },

                levels = {
                    [1] = {
                        description = "Régénère 0.5% de vos HP max toutes les 40 secondes.",
                        regen_percent = 0.005,
                        regen_interval = 40
                    },
                    [2] = {
                        description = "Régénère 0.75% de vos HP max toutes les 40 secondes.",
                        regen_percent = 0.0075,
                        regen_interval = 40
                    },
                    [3] = {
                        description = "Régénère 1% de vos HP max toutes les 35 secondes.",
                        regen_percent = 0.01,
                        regen_interval = 35
                    },
                    [4] = {
                        description = "Régénère 1.5% de vos HP max toutes les 35 secondes.",
                        regen_percent = 0.015,
                        regen_interval = 35
                    },
                    [5] = {
                        description = "Régénère 2% de vos HP max toutes les 30 secondes.",
                        regen_percent = 0.02,
                        regen_interval = 30
                    }
                }
            },

            ["medecin_shousen"] = {
                name = "Paume Mystique",
                rank = "D",
                max_level = 5,
                skill_point_cost = 1,
                prereq_grade = "genin",
                icon = "ark_classes_hd/medecin_shousen",
                description = "Technique de la Paume Mystique (Shousen no Jutsu). Soigne un allié progressivement.",

                levels = {
                    [1] = {
                        description = "Soigne 50 HP sur 5 secondes (10 HP/s).",
                        heal = 50,
                        duration = 5,
                        chakra_cost = 30,
                        cooldown = 15,
                        range = 300,
                        tick_interval = 1.0,
                        leash_mult = 1.5,
                        aim_dot = 0.5
                    },
                    [2] = {
                        description = "Soigne 100 HP sur 5 secondes (20 HP/s).",
                        heal = 100,
                        duration = 5,
                        chakra_cost = 50,
                        cooldown = 15,
                        range = 350,
                        tick_interval = 1.0,
                        leash_mult = 1.5,
                        aim_dot = 0.5
                    },
                    [3] = {
                        description = "Soigne 150 HP sur 6 secondes (25 HP/s).",
                        heal = 150,
                        duration = 6,
                        chakra_cost = 70,
                        cooldown = 12,
                        range = 400,
                        tick_interval = 1.0,
                        leash_mult = 1.5,
                        aim_dot = 0.5
                    },
                    [4] = {
                        description = "Soigne 200 HP sur 6 secondes (33 HP/s).",
                        heal = 200,
                        duration = 6,
                        chakra_cost = 90,
                        cooldown = 12,
                        range = 450,
                        tick_interval = 1.0,
                        leash_mult = 1.5,
                        aim_dot = 0.5
                    },
                    [5] = {
                        description = "Soigne 300 HP sur 8 secondes (37.5 HP/s).",
                        heal = 300,
                        duration = 8,
                        chakra_cost = 120,
                        cooldown = 10,
                        range = 500,
                        tick_interval = 1.0,
                        leash_mult = 1.5,
                        aim_dot = 0.5
                    }
                }
            },

            ["medecin_scalpel"] = {
                name = "Scalpel de Chakra",
                rank = "C",
                max_level = 5,
                skill_point_cost = 1,
                prereq_jutsu = "medecin_shousen",
                prereq_grade = "chunin",
                icon = "ark_classes_hd/medecin_scalpel",
                description = "Scalpel de Chakra (Chakra no Mesu). Augmente temporairement les soins que vous donnez à vos alliés.",

                levels = {
                    [1] = {
                        description = "Augmente les soins donnés à vos alliés pendant la durée de la technique.",
                        dmg_jutsu = 10,
                        heal_boost = 10,
                        duration = 8,
                        chakra_cost = 40,
                        cooldown = 30
                    },
                    [2] = {
                        description = "Augmente les soins donnés à vos alliés pendant la durée de la technique.",
                        dmg_jutsu = 12,
                        heal_boost = 15,
                        duration = 10,
                        chakra_cost = 50,
                        cooldown = 30
                    },
                    [3] = {
                        description = "Augmente les soins donnés à vos alliés pendant la durée de la technique.",
                        dmg_jutsu = 15,
                        heal_boost = 20,
                        duration = 12,
                        chakra_cost = 60,
                        cooldown = 25
                    },
                    [4] = {
                        description = "Augmente les soins donnés à vos alliés pendant la durée de la technique.",
                        dmg_jutsu = 18,
                        heal_boost = 25,
                        duration = 12,
                        chakra_cost = 70,
                        cooldown = 25
                    },
                    [5] = {
                        description = "Augmente les soins donnés à vos alliés pendant la durée de la technique.",
                        dmg_jutsu = 25,
                        heal_boost = 35,
                        duration = 15,
                        chakra_cost = 90,
                        cooldown = 20
                    }
                }
            },

            ["medecin_chikatsu"] = {
                name = "Résurrection Sanguine",
                rank = "B",
                max_level = 5,
                skill_point_cost = 1,
                prereq_jutsu = "medecin_scalpel",
                prereq_grade = "tokubetsu_jonin",
                icon = "ark_classes_hd/medecin_chikatsu",
                description = "Résurrection Sanguine (Chikatsu Saisei no Jutsu). Soigne instantanément de grosses blessures.",

                levels = {
                    [1] = {
                        description = "Soigne instantanément 100 HP.",
                        heal = 100,
                        chakra_cost = 100,
                        cooldown = 45,
                        range = 300
                    },
                    [2] = {
                        description = "Soigne instantanément 150 HP.",
                        heal = 150,
                        chakra_cost = 130,
                        cooldown = 45,
                        range = 350
                    },
                    [3] = {
                        description = "Soigne instantanément 200 HP.",
                        heal = 200,
                        chakra_cost = 160,
                        cooldown = 40,
                        range = 400
                    },
                    [4] = {
                        description = "Soigne instantanément 280 HP.",
                        heal = 280,
                        chakra_cost = 200,
                        cooldown = 40,
                        range = 450
                    },
                    [5] = {
                        description = "Soigne instantanément 400 HP.",
                        heal = 400,
                        chakra_cost = 250,
                        cooldown = 35,
                        range = 500
                    }
                }
            },

            ["medecin_creation"] = {
                name = "Création et Renouveau",
                rank = "S",
                max_level = 5,
                skill_point_cost = 2,
                prereq_jutsu = "medecin_chikatsu",
                prereq_grade = "jonin",
                icon = "ark_classes_hd/medecin_creation",
                description = "Création et Renouveau (Sōzō Saisei). Technique de régénération ultime qui soigne constamment, puis épuise le chakra.",

                levels = {
                    [1] = {
                        description = "Soigne 15 HP/s pendant 10s. Puis draine 8 chakra/s pendant 30s.",
                        heal_per_tick = 15,
                        heal_duration = 10,
                        drain_per_tick = 8,
                        drain_duration = 30,
                        chakra_cost = 200,
                        cooldown = 180
                    },
                    [2] = {
                        description = "Soigne 20 HP/s pendant 10s. Puis draine 7 chakra/s pendant 30s.",
                        heal_per_tick = 20,
                        heal_duration = 10,
                        drain_per_tick = 7,
                        drain_duration = 30,
                        chakra_cost = 200,
                        cooldown = 170
                    },
                    [3] = {
                        description = "Soigne 25 HP/s pendant 12s. Puis draine 6 chakra/s pendant 30s.",
                        heal_per_tick = 25,
                        heal_duration = 12,
                        drain_per_tick = 6,
                        drain_duration = 30,
                        chakra_cost = 180,
                        cooldown = 160
                    },
                    [4] = {
                        description = "Soigne 30 HP/s pendant 12s. Puis draine 5 chakra/s pendant 30s.",
                        heal_per_tick = 30,
                        heal_duration = 12,
                        drain_per_tick = 5,
                        drain_duration = 30,
                        chakra_cost = 180,
                        cooldown = 150
                    },
                    [5] = {
                        description = "Soigne 40 HP/s pendant 15s. Puis draine 4 chakra/s pendant 30s.",
                        heal_per_tick = 40,
                        heal_duration = 15,
                        drain_per_tick = 4,
                        drain_duration = 30,
                        chakra_cost = 150,
                        cooldown = 140
                    }
                }
            }
        }
    },

    ["combattant"] = {
        name = "Combattant",
        description = "Guerrier de mêlée redoutable",
        color = Color(255, 100, 100),
        icon = "ark_classes/combattant",

        jutsus = {
            ["combattant_passif"] = {
                name = "Rage du Guerrier",
                rank = "E",
                is_passive = true,
                max_level = 5,
                skill_point_cost = 1,
                icon = "ark_classes_hd/combattant_passif",
                description = "Plus vous êtes blessé, plus vos dégâts augmentent. Le multiplicateur de dégâts augmente selon vos HP manquants.",

                levels = {
                    [1] = {
                        description = "Dégâts augmentés jusqu'à +25% à 50% HP ou moins.",
                        damage_multiplier_max = 0.25,
                        hp_threshold = 0.5
                    },
                    [2] = {
                        description = "Dégâts augmentés jusqu'à +40% à 50% HP ou moins.",
                        damage_multiplier_max = 0.40,
                        hp_threshold = 0.5
                    },
                    [3] = {
                        description = "Dégâts augmentés jusqu'à +60% à 50% HP ou moins.",
                        damage_multiplier_max = 0.60,
                        hp_threshold = 0.5
                    },
                    [4] = {
                        description = "Dégâts augmentés jusqu'à +80% à 50% HP ou moins.",
                        damage_multiplier_max = 0.80,
                        hp_threshold = 0.5
                    },
                    [5] = {
                        description = "Dégâts augmentés jusqu'à +100% à 50% HP ou moins.",
                        damage_multiplier_max = 1.00,
                        hp_threshold = 0.5
                    }
                }
            },

            ["combattant_renforcement"] = {
                name = "Charge du Guerrier",
                rank = "D",
                max_level = 5,
                prereq_grade = "genin",
                skill_point_cost = 1,
                icon = "ark_classes_hd/combattant_renforcement",
                description = "Charge vers l'avant et frappe l'ennemi sur le chemin. Inflige des dégâts et repousse la cible.",

                levels = {
                    [1] = {
                        description = "Charge rapide sur 250 unités.",
                        chakra_cost = 15,
                        damage = 40,
                        dash_distance = 250,
                        knockback = 400,
                        cooldown = 15
                    },
                    [2] = {
                        description = "Charge plus puissante.",
                        chakra_cost = 18,
                        damage = 55,
                        dash_distance = 280,
                        knockback = 450,
                        cooldown = 18
                    },
                    [3] = {
                        description = "Impact renforcé.",
                        chakra_cost = 20,
                        damage = 70,
                        dash_distance = 310,
                        knockback = 500,
                        cooldown = 20
                    },
                    [4] = {
                        description = "Charge dévastatrice.",
                        chakra_cost = 22,
                        damage = 85,
                        dash_distance = 340,
                        knockback = 550,
                        cooldown = 22
                    },
                    [5] = {
                        description = "Charge inarrêtable du guerrier.",
                        chakra_cost = 25,
                        damage = 100,
                        dash_distance = 370,
                        knockback = 600,
                        cooldown = 25
                    }
                }
            },

            ["combattant_ruee"] = {
                name = "Ruée Éclair",
                rank = "C",
                max_level = 5,
                prereq_grade = "chunin",
                prereq_jutsu = "combattant_renforcement",
                skill_point_cost = 1,
                icon = "ark_classes_hd/combattant_ruee",
                description = "Dash rapide vers l'avant qui inflige des dégâts et étourdit l'ennemi touché.",

                levels = {
                    [1] = { description = "Dash rapide avec impact.", chakra_cost = 35, damage = 30, dash_distance = 350, stun_duration = 0.8, cooldown = 20 },
                    [2] = { description = "Ruée plus rapide.", chakra_cost = 40, damage = 45, dash_distance = 400, stun_duration = 1.0, cooldown = 18 },
                    [3] = { description = "Impact violent.", chakra_cost = 45, damage = 60, dash_distance = 450, stun_duration = 1.2, cooldown = 16 },
                    [4] = { description = "Ruée dévastatrice.", chakra_cost = 50, damage = 80, dash_distance = 500, stun_duration = 1.4, cooldown = 15 },
                    [5] = { description = "Maîtrise de la ruée.", chakra_cost = 55, damage = 100, dash_distance = 600, stun_duration = 1.5, cooldown = 12 }
                }
            },

            ["combattant_frenesie"] = {
                name = "Frénésie du Berserker",
                rank = "B",
                max_level = 5,
                prereq_grade = "tokubetsu_jonin",
                prereq_jutsu = "combattant_ruee",
                skill_point_cost = 1,
                icon = "ark_classes_hd/combattant_frenesie",
                description = "Entre dans une frénésie : augmente les dégâts et la vitesse, mais vous rend plus vulnérable.",

                levels = {
                    [1] = {
                        description = "+8% dégâts mêlée et jutsu, +5% vitesse d'attaque, +25 vitesse déplacement pendant 6s. +15% dégâts subis.",
                        chakra_cost = 50,
                        duration = 6,
                        cooldown = 40,
                        melee_damage_boost = 0.08,
                        dmg_jutsu = 0.08,
                        attack_speed_boost = 0.05,
                        move_speed_boost = 25,
                        damage_taken_increase = 0.15,
                        hp_drain = 3,
                        hp_floor = 15
                    },
                    [2] = {
                        description = "+10% dégâts mêlée et jutsu, +7% vitesse d'attaque, +30 vitesse déplacement pendant 7s. +15% dégâts subis.",
                        chakra_cost = 55,
                        duration = 7,
                        cooldown = 38,
                        melee_damage_boost = 0.10,
                        dmg_jutsu = 0.10,
                        attack_speed_boost = 0.07,
                        move_speed_boost = 30,
                        damage_taken_increase = 0.15,
                        hp_drain = 3,
                        hp_floor = 15
                    },
                    [3] = {
                        description = "+12% dégâts mêlée et jutsu, +10% vitesse d'attaque, +35 vitesse déplacement pendant 8s. +15% dégâts subis.",
                        chakra_cost = 60,
                        duration = 8,
                        cooldown = 35,
                        melee_damage_boost = 0.12,
                        dmg_jutsu = 0.12,
                        attack_speed_boost = 0.10,
                        move_speed_boost = 35,
                        damage_taken_increase = 0.15,
                        hp_drain = 3,
                        hp_floor = 15
                    },
                    [4] = {
                        description = "+15% dégâts mêlée et jutsu, +12% vitesse d'attaque, +40 vitesse déplacement pendant 9s. +15% dégâts subis.",
                        chakra_cost = 65,
                        duration = 9,
                        cooldown = 32,
                        melee_damage_boost = 0.15,
                        dmg_jutsu = 0.15,
                        attack_speed_boost = 0.12,
                        move_speed_boost = 40,
                        damage_taken_increase = 0.15,
                        hp_drain = 3,
                        hp_floor = 15
                    },
                    [5] = {
                        description = "+20% dégâts mêlée et jutsu, +15% vitesse d'attaque, +45 vitesse déplacement pendant 10s. +15% dégâts subis.",
                        chakra_cost = 70,
                        duration = 10,
                        cooldown = 30,
                        melee_damage_boost = 0.20,
                        dmg_jutsu = 0.20,
                        attack_speed_boost = 0.15,
                        move_speed_boost = 45,
                        damage_taken_increase = 0.15,
                        hp_drain = 3,
                        hp_floor = 15
                    }
                }
            },

            ["combattant_impact"] = {
                name = "Impact Final : Brise-Ciel",
                rank = "S",
                max_level = 5,
                prereq_grade = "jonin",
                prereq_jutsu = "combattant_frenesie",
                skill_point_cost = 2,
                icon = "ark_classes_hd/combattant_impact",
                description = "Une frappe au sol dévastatrice dont la puissance augmente avec vos blessures.",

                levels = {
                    [1] = { description = "Onde de choc puissante. Dégâts x2 si PV ≤ 50%.", chakra_cost = 150, base_damage = 120, radius = 300, stun_duration = 1.0, cooldown = 120, crit_threshold = 0.5, crit_multiplier = 2.0, knockback = 800, knockback_up = 0.5 },
                    [2] = { description = "Impact renforcé. Dégâts x2.5 si PV ≤ 40%.", chakra_cost = 160, base_damage = 150, radius = 320, stun_duration = 1.1, cooldown = 110, crit_threshold = 0.6, crit_multiplier = 2.5, knockback = 800, knockback_up = 0.5 },
                    [3] = { description = "Explosion de rage. Dégâts x3 si PV ≤ 30%.", chakra_cost = 170, base_damage = 180, radius = 350, stun_duration = 1.2, cooldown = 100, crit_threshold = 0.7, crit_multiplier = 3.0, knockback = 800, knockback_up = 0.5 },
                    [4] = { description = "Brise-Ciel déchaîné. Dégâts x3.5 si PV ≤ 25%.", chakra_cost = 180, base_damage = 220, radius = 400, stun_duration = 1.3, cooldown = 90, crit_threshold = 0.75, crit_multiplier = 3.5, knockback = 800, knockback_up = 0.5 },
                    [5] = { description = "Désastre Final. Dégâts x4 si PV ≤ 20%.", chakra_cost = 200, base_damage = 280, radius = 450, stun_duration = 1.5, cooldown = 80, crit_threshold = 0.8, crit_multiplier = 4.0, knockback = 800, knockback_up = 0.5 }
                }
            }
        }
    },

    ["eclaireur"] = {
        name = "Éclaireur",
        description = "Maître de la mobilité et de la reconnaissance",
        color = Color(100, 200, 255),
        icon = "ark_classes/eclaireur",

        jutsus = {
            ["eclaireur_passif"] = {
                name = "Sens Aiguisés",
                rank = "E",
                is_passive = true,
                max_level = 5,
                skill_point_cost = 1,
                icon = "ark_classes_hd/eclaireur_passif",
                description = "Boost de vitesse léger et annulation des bruits de pas. Désactivé en combat, se réactive après un délai hors combat.",

                levels = {
                    [1] = {
                        description = "Vitesse +10%, pas silencieux, +20 de chance de critique hors combat, 20% de pénétration des résistances. Réactivation après 30s hors combat. Premier hit +30% dégâts.",
                        crit_chance_add = 20,
                        res_pen = 0.20,
                        speed_boost = 1.10,
                        reactivation_delay = 30,
                        first_hit_damage_boost = 0.30
                    },
                    [2] = {
                        description = "Vitesse +12.5%, pas silencieux, +20 de chance de critique hors combat, 20% de pénétration des résistances. Réactivation après 25s hors combat. Premier hit +35% dégâts.",
                        crit_chance_add = 20,
                        res_pen = 0.20,
                        speed_boost = 1.125,
                        reactivation_delay = 25,
                        first_hit_damage_boost = 0.35
                    },
                    [3] = {
                        description = "Vitesse +15%, pas silencieux, +20 de chance de critique hors combat, 20% de pénétration des résistances. Réactivation après 20s hors combat. Premier hit +40% dégâts.",
                        crit_chance_add = 20,
                        res_pen = 0.20,
                        speed_boost = 1.15,
                        reactivation_delay = 20,
                        first_hit_damage_boost = 0.40
                    },
                    [4] = {
                        description = "Vitesse +17.5%, pas silencieux, +20 de chance de critique hors combat, 20% de pénétration des résistances. Réactivation après 15s hors combat. Premier hit +45% dégâts.",
                        crit_chance_add = 20,
                        res_pen = 0.20,
                        speed_boost = 1.175,
                        reactivation_delay = 15,
                        first_hit_damage_boost = 0.45
                    },
                    [5] = {
                        description = "Vitesse +20%, pas silencieux, +20 de chance de critique hors combat, 20% de pénétration des résistances. Réactivation après 10s hors combat. Premier hit +50% dégâts.",
                        crit_chance_add = 20,
                        res_pen = 0.20,
                        speed_boost = 1.20,
                        reactivation_delay = 10,
                        first_hit_damage_boost = 0.50
                    }
                }
            },

            ["eclaireur_invisibilite"] = {
                name = "Invisibilité Ninja",
                rank = "D",
                max_level = 5,
                prereq_grade = "genin",
                skill_point_cost = 1,
                icon = "ark_classes_hd/eclaireur_invisibilite",
                description = "Devenez complètement invisible. Annulé si vous attaquez ou lancez une technique.",

                levels = {
                    [1] = { description = "Invisibilité totale pendant 5 secondes.", chakra_cost = 30, duration = 5, cooldown = 45 },
                    [2] = { description = "Invisibilité totale pendant 6 secondes.", chakra_cost = 35, duration = 6, cooldown = 42 },
                    [3] = { description = "Invisibilité totale pendant 8 secondes.", chakra_cost = 40, duration = 8, cooldown = 40 },
                    [4] = { description = "Invisibilité totale pendant 9 secondes.", chakra_cost = 45, duration = 9, cooldown = 38 },
                    [5] = { description = "Invisibilité totale pendant 10 secondes.", chakra_cost = 50, duration = 10, cooldown = 35 }
                }
            },

            ["eclaireur_detection"] = {
                name = "Détection de Points Faibles",
                rank = "C",
                max_level = 5,
                prereq_grade = "chunin",
                prereq_jutsu = "eclaireur_invisibilite",
                skill_point_cost = 1,
                icon = "ark_classes_hd/eclaireur_detection",
                description = "Analyse les points faibles des adversaires : bonus de pénétration pendant la durée.",

                levels = {
                    [1] = { description = "Pendant 4s : bonus offensifs de Points Faibles.", chakra_cost = 40, duration = 4, cooldown = 45, crit_bonus = 20, damage_bonus = 0.20, resist_pen = 0.20 },
                    [2] = { description = "Pendant 5s : bonus offensifs de Points Faibles.", chakra_cost = 45, duration = 5, cooldown = 42, crit_bonus = 20, damage_bonus = 0.20, resist_pen = 0.20 },
                    [3] = { description = "Pendant 6s : bonus offensifs de Points Faibles.", chakra_cost = 50, duration = 6, cooldown = 40, crit_bonus = 20, damage_bonus = 0.20, resist_pen = 0.20 },
                    [4] = { description = "Pendant 7s : bonus offensifs de Points Faibles.", chakra_cost = 55, duration = 7, cooldown = 38, crit_bonus = 20, damage_bonus = 0.20, resist_pen = 0.20 },
                    [5] = { description = "Pendant 8s : bonus offensifs de Points Faibles.", chakra_cost = 60, duration = 8, cooldown = 35, crit_bonus = 20, damage_bonus = 0.20, resist_pen = 0.20 }
                }
            },

            ["eclaireur_fumigene"] = {
                name = "Permutation Rapide",
                rank = "B",
                max_level = 5,
                prereq_grade = "tokubetsu_jonin",
                prereq_jutsu = "eclaireur_detection",
                skill_point_cost = 1,
                icon = "ark_classes_hd/eclaireur_fumigene",
                description = "Téléportation le long du crosshair (portée max). Traverse les joueurs, pas les murs ni le sol. Conserve votre vélocité.",

                levels = {
                    [1] = { description = "Portée ~5 m (260 u).", chakra_cost = 50, teleport_range = 260, cooldown = 30 },
                    [2] = { description = "Portée ~10 m (520 u).", chakra_cost = 55, teleport_range = 520, cooldown = 28 },
                    [3] = { description = "Portée ~15 m (780 u).", chakra_cost = 60, teleport_range = 780, cooldown = 25 },
                    [4] = { description = "Portée ~20 m (1040 u).", chakra_cost = 65, teleport_range = 1040, cooldown = 22 },
                    [5] = { description = "Portée ~25 m (1300 u).", chakra_cost = 70, teleport_range = 1300, cooldown = 20 }
                }
            },

            ["eclaireur_frappe_eclair"] = {
                name = "Frappe Éclair",
                rank = "S",
                max_level = 5,
                prereq_grade = "jonin",
                prereq_jutsu = "eclaireur_fumigene",
                skill_point_cost = 2,
                icon = "ark_classes_hd/eclaireur_frappe_eclair",
                description = "Dash rapide vers un ennemi ciblé avec une attaque critique dévastatrice.",

                levels = {
                    [1] = { description = "Dash 350u + 100 dégâts. 20% critique.", chakra_cost = 140, damage = 100, teleport_range = 350, crit_chance = 0.2, cooldown = 90, crit_multiplier = 2, behind_offset = 80 },
                    [2] = { description = "Dash 400u + 130 dégâts. 25% critique.", chakra_cost = 150, damage = 130, teleport_range = 400, crit_chance = 0.25, cooldown = 85, crit_multiplier = 2, behind_offset = 80 },
                    [3] = { description = "Dash 450u + 160 dégâts. 30% critique.", chakra_cost = 160, damage = 160, teleport_range = 450, crit_chance = 0.3, cooldown = 80, crit_multiplier = 2, behind_offset = 80 },
                    [4] = { description = "Dash 500u + 200 dégâts. 35% critique.", chakra_cost = 170, damage = 200, teleport_range = 500, crit_chance = 0.35, cooldown = 75, crit_multiplier = 2, behind_offset = 80 },
                    [5] = { description = "Dash 600u + 250 dégâts. 40% critique.", chakra_cost = 180, damage = 250, teleport_range = 600, crit_chance = 0.4, cooldown = 60, crit_multiplier = 2, behind_offset = 80 }
                }
            }
        }
    },

    ["defenseur"] = {
        name = "Cuirassé",
        description = "Cuirassé et protecteur d'équipe",
        color = Color(150, 150, 255),
        icon = "ark_class/ark_cuirasse/defenseur_passif",

        jutsus = {
            ["defenseur_passif"] = {
                name = "Cuirasse Vivante",
                rank = "E",
                is_passive = true,
                max_level = 5,
                skill_point_cost = 1,
                icon = "ark_classes_hd/defenseur_passif",
                description = "Génère une cuirasse qui absorbe les dégâts. Se recharge progressivement quand vous êtes à HP max.",

                levels = {
                    [1] = {
                        description = "Cuirasse de 10% des HP max. Recharge 5% toutes les 2s.",
                        armor_percent = 0.10,
                        regen_percent = 0.05,
                        regen_interval = 2
                    },
                    [2] = {
                        description = "Cuirasse de 15% des HP max. Recharge 6% toutes les 2s.",
                        armor_percent = 0.15,
                        regen_percent = 0.06,
                        regen_interval = 2
                    },
                    [3] = {
                        description = "Cuirasse de 20% des HP max. Recharge 7% toutes les 2s.",
                        armor_percent = 0.20,
                        regen_percent = 0.07,
                        regen_interval = 2
                    },
                    [4] = {
                        description = "Cuirasse de 25% des HP max. Recharge 8% toutes les 1.5s.",
                        armor_percent = 0.25,
                        regen_percent = 0.08,
                        regen_interval = 1.5
                    },
                    [5] = {
                        description = "Cuirasse de 30% des HP max. Recharge 10% toutes les 1.5s.",
                        armor_percent = 0.30,
                        regen_percent = 0.10,
                        regen_interval = 1.5
                    }
                }
            },

            ["defenseur_mur"] = {
                name = "Mur Défensif",
                rank = "D",
                max_level = 5,
                prereq_grade = "genin",
                skill_point_cost = 1,
                icon = "ark_classes_hd/defenseur_mur",
                description = "Réduit les dégâts frontaux pendant une durée. Vous ne pouvez pas attaquer.",

                levels = {
                    [1] = { description = "Réduit 20% des dégâts frontaux pendant 4s.", chakra_cost = 30, damage_reduction = 0.2, duration = 4, cooldown = 25 },
                    [2] = { description = "Réduit 25% des dégâts frontaux pendant 5s.", chakra_cost = 35, damage_reduction = 0.25, duration = 5, cooldown = 24 },
                    [3] = { description = "Réduit 30% des dégâts frontaux pendant 6s.", chakra_cost = 40, damage_reduction = 0.3, duration = 6, cooldown = 22 },
                    [4] = { description = "Réduit 35% des dégâts frontaux pendant 7s.", chakra_cost = 45, damage_reduction = 0.35, duration = 7, cooldown = 20 },
                    [5] = { description = "Réduit 40% des dégâts frontaux pendant 8s.", chakra_cost = 55, damage_reduction = 0.4, duration = 8, cooldown = 18 }
                }
            },

            ["defenseur_provocation"] = {
                name = "Provocation",
                rank = "C",
                max_level = 5,
                prereq_grade = "chunin",
                prereq_jutsu = "defenseur_mur",
                skill_point_cost = 1,
                icon = "ark_classes_hd/defenseur_provocation",
                description = "Force les ennemis à vous attaquer. Bonus de résistance pendant l'effet.",

                levels = {
                    [1] = { description = "Taunt 250u pendant 2s. +5% résistance, renvoie 8% des dégâts subis.", chakra_cost = 40, taunt_duration = 2, radius = 250, resistance_bonus = 0.05, reflect_percent = 0.08, cooldown = 35 },
                    [2] = { description = "Taunt 280u pendant 2.5s. +7% résistance, renvoie 10% des dégâts subis.", chakra_cost = 45, taunt_duration = 2.5, radius = 280, resistance_bonus = 0.07, reflect_percent = 0.10, cooldown = 33 },
                    [3] = { description = "Taunt 300u pendant 3s. +8% résistance, renvoie 12% des dégâts subis.", chakra_cost = 50, taunt_duration = 3, radius = 300, resistance_bonus = 0.08, reflect_percent = 0.12, cooldown = 30 },
                    [4] = { description = "Taunt 320u pendant 3.5s. +10% résistance, renvoie 15% des dégâts subis.", chakra_cost = 55, taunt_duration = 3.5, radius = 320, resistance_bonus = 0.10, reflect_percent = 0.15, cooldown = 28 },
                    [5] = { description = "Taunt 350u pendant 4s. +12% résistance, renvoie 18% des dégâts subis.", chakra_cost = 60, taunt_duration = 4, radius = 350, resistance_bonus = 0.12, reflect_percent = 0.18, cooldown = 25 }
                }
            },

            ["defenseur_renvoi"] = {
                name = "Renvoi de Dégâts",
                rank = "B",
                max_level = 5,
                prereq_grade = "tokubetsu_jonin",
                prereq_jutsu = "defenseur_provocation",
                skill_point_cost = 1,
                icon = "ark_classes_hd/defenseur_renvoi",
                description = "Renvoie un pourcentage des dégâts subis à l'attaquant. Réduit aussi les dégâts reçus.",

                levels = {
                    [1] = { description = "Renvoie 15% des dégâts, -5% dégâts reçus, 4s.", chakra_cost = 60, reflect_percent = 0.15, damage_reduction = 0.05, duration = 4, cooldown = 45 },
                    [2] = { description = "Renvoie 20% des dégâts, -8% dégâts reçus, 5s.", chakra_cost = 65, reflect_percent = 0.20, damage_reduction = 0.08, duration = 5, cooldown = 42 },
                    [3] = { description = "Renvoie 25% des dégâts, -10% dégâts reçus, 6s.", chakra_cost = 70, reflect_percent = 0.25, damage_reduction = 0.10, duration = 6, cooldown = 40 },
                    [4] = { description = "Renvoie 30% des dégâts, -12% dégâts reçus, 7s.", chakra_cost = 75, reflect_percent = 0.30, damage_reduction = 0.12, duration = 7, cooldown = 38 },
                    [5] = { description = "Renvoie 35% des dégâts, -15% dégâts reçus, 8s.", chakra_cost = 80, reflect_percent = 0.35, damage_reduction = 0.15, duration = 8, cooldown = 35 }
                }
            },

            ["defenseur_forteresse"] = {
                name = "Forteresse Imprenable",
                rank = "S",
                max_level = 5,
                prereq_grade = "jonin",
                prereq_jutsu = "defenseur_renvoi",
                skill_point_cost = 2,
                icon = "ark_classes_hd/defenseur_forteresse",
                description = "Réduction massive de dégâts + zone qui protège les alliés. Pénalité de mouvement.",

                levels = {
                    [1] = { description = "60% réduction, zone 150u, -120 vitesse, 6s.", chakra_cost = 150, damage_reduction = 0.60, ally_radius = 150, ally_reduction = 0.10, speed_penalty = 120, duration = 6, cooldown = 180 },
                    [2] = { description = "65% réduction, zone 180u, -110 vitesse, 7s.", chakra_cost = 160, damage_reduction = 0.65, ally_radius = 180, ally_reduction = 0.12, speed_penalty = 110, duration = 7, cooldown = 170 },
                    [3] = { description = "70% réduction, zone 200u, -100 vitesse, 8s.", chakra_cost = 170, damage_reduction = 0.70, ally_radius = 200, ally_reduction = 0.15, speed_penalty = 100, duration = 8, cooldown = 160 },
                    [4] = { description = "75% réduction, zone 250u, -90 vitesse, 9s.", chakra_cost = 180, damage_reduction = 0.75, ally_radius = 250, ally_reduction = 0.20, speed_penalty = 90, duration = 9, cooldown = 150 },
                    [5] = { description = "80% réduction, zone 300u, -80 vitesse, 10s.", chakra_cost = 200, damage_reduction = 0.80, ally_radius = 300, ally_reduction = 0.25, speed_penalty = 80, duration = 10, cooldown = 140 }
                }
            }
        }
    },

    ["maitre_chakra"] = {
        -- RETIREE DU JEU. L'entree reste : la commande de remboursement
        -- (ark_retirer_maitre_chakra) lit ses skill_point_cost pour rendre les
        -- points, et tant qu'elle n'est pas passee, les porteurs ouvrent encore
        -- leur arbre. `hidden` ferme la porte joueur, sans rien retirer a ceux
        -- qui l'ont : sv_class_core.lua refuse ARK_Class_SelectClass. (Le
        -- tirage aleatoire, seconde porte, a ete retire avec son receveur :
        -- aucun client ne le demandait.)
        hidden = true,
        name = "Maître du Chakra",
        description = "Expert dans la manipulation et le transfert d'énergie spirituelle",
        color = Color(200, 150, 255),
        icon = "ark_class/ark_maitrechakra/maitre_chakra_passif",

        jutsus = {
            ["maitre_chakra_passif"] = {
                name = "Flux Spirituel",
                rank = "E",
                is_passive = true,
                max_level = 5,
                skill_point_cost = 1,
                icon = "ark_classes_hd/maitre_chakra_passif",
                description = "Régénération constante de votre chakra basée sur votre maximum.",

                levels = {
                    [1] = { description = "Régénère 0.5% de votre chakra max toutes les 15s.", regen_percent = 0.005, regen_interval = 15 },
                    [2] = { description = "Régénère 0.7% de votre chakra max toutes les 15s.", regen_percent = 0.007, regen_interval = 15 },
                    [3] = { description = "Régénère 1% de votre chakra max toutes les 12s.", regen_percent = 0.01, regen_interval = 12 },
                    [4] = { description = "Régénère 1.2% de votre chakra max toutes les 10s.", regen_percent = 0.012, regen_interval = 10 },
                    [5] = { description = "Régénère 1.5% de votre chakra max toutes les 8s.", regen_percent = 0.015, regen_interval = 8 }
                }
            },

            ["maitre_chakra_expansion"] = {
                name = "Expansion du Chakra",
                rank = "D",
                max_level = 5,
                prereq_grade = "genin",
                skill_point_cost = 1,
                icon = "ark_classes_hd/maitre_chakra_expansion",
                description = "Augmente temporairement votre chakra maximum.",

                levels = {
                    [1] = { description = "+30 Max Chakra pendant 20s.", chakra_add = 30, duration = 20, chakra_cost = 30, cooldown = 60 },
                    [2] = { description = "+45 Max Chakra pendant 25s.", chakra_add = 45, duration = 25, chakra_cost = 35, cooldown = 55 },
                    [3] = { description = "+60 Max Chakra pendant 30s.", chakra_add = 60, duration = 30, chakra_cost = 40, cooldown = 50 },
                    [4] = { description = "+80 Max Chakra pendant 35s.", chakra_add = 80, duration = 35, chakra_cost = 45, cooldown = 45 },
                    [5] = { description = "+100 Max Chakra pendant 45s.", chakra_add = 100, duration = 45, chakra_cost = 50, cooldown = 40 }
                }
            },

            ["maitre_chakra_coque"] = {
                name = "Coque de Chakra",
                rank = "C",
                max_level = 5,
                prereq_grade = "chunin",
                prereq_jutsu = "maitre_chakra_expansion",
                skill_point_cost = 1,
                icon = "ark_classes_hd/maitre_chakra_coque",
                description = "Vos dégâts subis sont déduits de votre chakra au lieu de vos PV.",

                levels = {
                    [1] = { description = "Absorbe 15% des dégâts reçus via le chakra (Ratio 1:3). Durée 6s.", absorb_percent = 0.15, ratio = 3, duration = 6, chakra_cost = 60, cooldown = 45 },
                    [2] = { description = "Absorbe 20% des dégâts reçus via le chakra (Ratio 1:2.5). Durée 7s.", absorb_percent = 0.2, ratio = 2.5, duration = 7, chakra_cost = 65, cooldown = 42 },
                    [3] = { description = "Absorbe 25% des dégâts reçus via le chakra (Ratio 1:2.2). Durée 8s.", absorb_percent = 0.25, ratio = 2.2, duration = 8, chakra_cost = 70, cooldown = 40 },
                    [4] = { description = "Absorbe 30% des dégâts reçus via le chakra (Ratio 1:2). Durée 9s.", absorb_percent = 0.3, ratio = 2, duration = 9, chakra_cost = 75, cooldown = 38 },
                    [5] = { description = "Absorbe 40% des dégâts reçus via le chakra (Ratio 1:1.8). Durée 12s.", absorb_percent = 0.4, ratio = 1.8, duration = 12, chakra_cost = 80, cooldown = 35 }
                }
            },

            ["maitre_chakra_transfert"] = {
                name = "Don de Chakra",
                rank = "B",
                max_level = 5,
                prereq_grade = "tokubetsu_jonin",
                prereq_jutsu = "maitre_chakra_coque",
                skill_point_cost = 1,
                icon = "ark_classes_hd/maitre_chakra_transfert",
                description = "Transfère un pourcentage de votre chakra actuel à un allié ciblé.",

                levels = {
                    [1] = { description = "Donne 15% de votre chakra actuel. Portée 400u.", transfer_percent = 0.15, range = 400, cooldown = 20, min_chakra = 20 },
                    [2] = { description = "Donne 20% de votre chakra actuel. Portée 450u.", transfer_percent = 0.20, range = 450, cooldown = 18, min_chakra = 20 },
                    [3] = { description = "Donne 25% de votre chakra actuel. Portée 500u.", transfer_percent = 0.25, range = 500, cooldown = 16, min_chakra = 20 },
                    [4] = { description = "Donne 30% de votre chakra actuel. Portée 550u.", transfer_percent = 0.30, range = 550, cooldown = 14, min_chakra = 20 },
                    [5] = { description = "Donne 40% de votre chakra actuel. Portée 600u.", transfer_percent = 0.40, range = 600, cooldown = 10, min_chakra = 20 }
                }
            },

            ["maitre_chakra_resonance"] = {
                name = "Résonance Spirituelle",
                rank = "S",
                max_level = 5,
                prereq_grade = "jonin",
                prereq_jutsu = "maitre_chakra_transfert",
                skill_point_cost = 2,
                icon = "ark_classes_hd/maitre_chakra_resonance",
                description = "Crée un dôme qui draine le chakra ennemi et le redistribue aux alliés.",

                levels = {
                    [1] = { description = "Dôme 250u: Drain 2/s, Gain alliés 1/s. Durée 6s.", radius = 250, drain_amount = 2, ally_gain = 1, duration = 6, chakra_cost = 180, cooldown = 180 },
                    [2] = { description = "Dôme 280u: Drain 3/s, Gain alliés 2/s. Durée 7s.", radius = 280, drain_amount = 3, ally_gain = 2, duration = 7, chakra_cost = 190, cooldown = 170 },
                    [3] = { description = "Dôme 300u: Drain 4/s, Gain alliés 3/s. Durée 8s.", radius = 300, drain_amount = 4, ally_gain = 3, duration = 8, chakra_cost = 200, cooldown = 160 },
                    [4] = { description = "Dôme 320u: Drain 6/s, Gain alliés 4/s. Durée 9s.", radius = 320, drain_amount = 6, ally_gain = 4, duration = 9, chakra_cost = 210, cooldown = 150 },
                    [5] = { description = "Dôme 350u: Drain 8/s, Gain alliés 6/s. Durée 10s.", radius = 350, drain_amount = 8, ally_gain = 6, duration = 10, chakra_cost = 250, cooldown = 140 }
                }
            }
        }
    }
}

