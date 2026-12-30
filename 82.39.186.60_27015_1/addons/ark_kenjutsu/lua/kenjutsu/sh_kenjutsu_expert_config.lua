-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/sh_kenjutsu_expert_config.lua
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

KENJUTSU_EXPERT_TREE = KENJUTSU_EXPERT_TREE or {}

function ARK_KenjutsuGetTreeEntry(key)
    if not key then return nil end
    if KENJUTSU_TREE and KENJUTSU_TREE[key] then return KENJUTSU_TREE[key] end
    if KENJUTSU_EXPERT_TREE and KENJUTSU_EXPERT_TREE[key] then return KENJUTSU_EXPERT_TREE[key] end
    return nil
end

function ARK_IsKenjutsuJutsuKey(key)
    return ARK_KenjutsuGetTreeEntry(key) ~= nil
end

-- `expert = true` : la technique ne s'apprend qu'avec la voie de l'expert,
-- ouverte personnage par personnage (sh_kenjutsu_expert.lua). C'est le seul
-- marquage : aucune autre liste ne doit le recopier.
KENJUTSU_EXPERT_TREE["ken_expert_ligne_tranchante"] = {
    name = "Ligne Tranchante",
    rank = "E",
    max_level = 3,
    skill_point_cost = 2,
    category = "Kenjutsu Expert",
    icon = "ark_arts_hd/ken_expert_ligne_tranchante",
    anim = "ark_ken_percee",
    prereq_jutsu = "kenjutsu_03",
    prereq_grade = "jonin",
    -- RETIREE DU JEU (28 septembre 2026). Les trois premieres techniques
    -- expertes laissent la place aux cinq de l'arbre actuel. Elles ne sont
    -- ni visibles ni apprenables (`hide_from_inventory`), mais leur entree
    -- reste : la supprimer effacerait la progression de ceux qui les ont.
    retiree = true,   -- 08/12/2026 : retiree du jeu, sort du panel
    hide_from_inventory = true,
    expert = true,

    levels = {
        [1] = { description = "Une ligne de coupe chakra devant vous.", stamina_cost = 22, cooldown = 28, damage = 55, range = 280, width = 72 },
        [2] = { description = "Ligne plus longue et plus nette.", stamina_cost = 26, cooldown = 26, damage = 72, range = 320, width = 80 },
        [3] = { description = "Maîtrise de la ligne tranchante.", stamina_cost = 30, cooldown = 24, damage = 95, range = 360, width = 88 },
    }
}

KENJUTSU_EXPERT_TREE["ken_expert_carre_iris"] = {
    name = "Carré d'Iris",
    rank = "D",
    max_level = 3,
    skill_point_cost = 2,
    category = "Kenjutsu Expert",
    icon = "ark_arts_hd/ken_expert_carre_iris",
    anim = "ark_ken_voie_start",
    prereq_jutsu = "ken_expert_ligne_tranchante",
    prereq_grade = "jonin",
    -- RETIREE DU JEU (28 septembre 2026). Les trois premieres techniques
    -- expertes laissent la place aux cinq de l'arbre actuel. Elles ne sont
    -- ni visibles ni apprenables (`hide_from_inventory`), mais leur entree
    -- reste : la supprimer effacerait la progression de ceux qui les ont.
    retiree = true,   -- 08/12/2026 : retiree du jeu, sort du panel
    hide_from_inventory = true,
    expert = true,

    levels = {
        [1] = { description = "Projection courte de lames autour de vous.", stamina_cost = 28, cooldown = 35, damage = 45, radius = 220 },
        [2] = { description = "Zone élargie.", stamina_cost = 32, cooldown = 32, damage = 58, radius = 260 },
        [3] = { description = "Maîtrise du carré d'iris.", stamina_cost = 38, cooldown = 28, damage = 75, radius = 300 },
    }
}

KENJUTSU_EXPERT_TREE["ken_expert_finisseur"] = {
    name = "Le Finisseur",
    rank = "C",
    max_level = 3,
    skill_point_cost = 3,
    category = "Kenjutsu Expert",
    icon = "ark_arts_hd/ken_expert_finisseur",
    anim = "ark_ken_tempete",
    prereq_jutsu = "ken_expert_carre_iris",
    prereq_grade = "jonin",
    -- RETIREE DU JEU (28 septembre 2026). Les trois premieres techniques
    -- expertes laissent la place aux cinq de l'arbre actuel. Elles ne sont
    -- ni visibles ni apprenables (`hide_from_inventory`), mais leur entree
    -- reste : la supprimer effacerait la progression de ceux qui les ont.
    retiree = true,   -- 08/12/2026 : retiree du jeu, sort du panel
    hide_from_inventory = true,
    expert = true,

    levels = {
        [1] = { description = "Impact au sol : onde tranchante.", stamina_cost = 40, cooldown = 42, damage = 85, radius = 240 },
        [2] = { description = "Onde plus large.", stamina_cost = 46, cooldown = 38, damage = 105, radius = 280 },
        [3] = { description = "Maîtrise du finisseur.", stamina_cost = 52, cooldown = 34, damage = 130, radius = 320 },
    }
}

-- ── LA VOIE A DEUX LAMES ──────────────────────────────────────────────────
--
-- Cinq techniques, une par grade, du genin au jonin. Elles se lancent avec
-- n'importe quelle lame, lame degainee (moteur du style classique :
-- classic/sv_expert_*.lua). Toutes leurs valeurs vivent ICI, dans levels[n] :
-- le code ne lit que le niveau, et le panneau d'equilibrage les publie.
-- Couts et cooldowns : valeurs de depart du 28/09, a regler au panneau.

KENJUTSU_EXPERT_TREE["ken_expert_rafale"] = {
    name = "Rafale",
    rank = "E",
    max_level = 1,
    skill_point_cost = 1,
    category = "Kenjutsu Expert",
    icon = "ark_arts_hd/ken_expert_rafale",
    prereq_grade = "genin",
    expert = true,

    levels = {
        [1] = { description = "Huit coupes tournoyantes devant vous ; la dernière frappe plus fort. On se déplace pendant la rafale.",
                stamina_cost = 25, cooldown = 18, damage = 4, final_damage = 8, hits = 8, duration = 2,
                range = 198, width = 95, height = 85, hitstun = 0.08, final_stun = 0.18,
                -- Part de la vitesse gardee pendant la rafale (1 = pleine, 0 = cloue sur place).
                move_speed = 0.45 },
    }
}

KENJUTSU_EXPERT_TREE["ken_expert_voie_fer"] = {
    name = "Voie du Fer",
    rank = "D",
    max_level = 1,
    skill_point_cost = 1,
    category = "Kenjutsu Expert",
    icon = "ark_arts_hd/ken_expert_voie_fer",
    prereq_jutsu = "ken_expert_rafale",
    prereq_grade = "chunin",
    expert = true,

    levels = {
        [1] = { description = "Le chakra durcit les lames et les jambes : dégâts et vitesse accrus tant que le chakra tient. Relancer pour éteindre.",
                stamina_cost = 30, upkeep_per_second = 5, damage_bonus = 0.2, move_speed_bonus = 0.4, cooldown = 3,
                -- Vitesse d'attaque du M1 a deux lames tant que la voie brule
                -- (0.2 = coups 20 % plus rapides, 0 = inchange). Reglee sur le
                -- site (16/10/2026) ; lue par sh_expert_style.lua.
                attack_speed = 0 },
    }
}

KENJUTSU_EXPERT_TREE["ken_expert_kakunin"] = {
    name = "Eclipse",
    rank = "C",
    max_level = 1,
    skill_point_cost = 2,
    category = "Kenjutsu Expert",
    icon = "ark_arts_hd/ken_expert_kakunin",
    prereq_jutsu = "ken_expert_voie_fer",
    prereq_grade = "kakunin",
    expert = true,

    levels = {
        [1] = { description = "Disparaît et réapparaît dans le dos de la cible pour une coupe nette.",
                stamina_cost = 35, cooldown = 25, damage = 30, target_range = 600, behind_distance = 90,
                duration = 0.8, range = 60, width = 90, height = 75 },
    }
}

KENJUTSU_EXPERT_TREE["ken_expert_tkj"] = {
    name = "Enchaînement Aérien",
    rank = "B",
    max_level = 1,
    skill_point_cost = 2,
    category = "Kenjutsu Expert",
    icon = "ark_arts_hd/ken_expert_tkj",
    prereq_jutsu = "ken_expert_kakunin",
    prereq_grade = "tokubetsu_jonin",
    expert = true,

    levels = {
        [1] = { description = "Emporte la cible dans une montée en zigzag, puis la plaque au sol.",
                stamina_cost = 50, cooldown = 40, hit_damage = 3, final_damage = 15, total_damage = 30,
                grab_range = 165, radius = 650, rises = 5, launch_lift = 220, lift = 230, tempo = 1.4 },
    }
}

KENJUTSU_EXPERT_TREE["ken_expert_excalibur"] = {
    name = "Excalibur",
    rank = "S",
    max_level = 1,
    skill_point_cost = 3,
    category = "Kenjutsu Expert",
    icon = "ark_arts_hd/ken_expert_excalibur",
    prereq_jutsu = "ken_expert_tkj",
    prereq_grade = "jonin",
    expert = true,

    levels = {
        -- Rang S : la zone touchee etait etroite pour une lame de 3600 unites —
        -- on voyait passer l'epee a cote sans rien prendre. La demi-largeur et
        -- la hauteur montent ; la longueur, les degats et les instants ne
        -- bougent pas. Tout reste reglable niveau par niveau sur le site.
        [1] = { description = "Rang S : une immense épée de chakra, orientée pendant la charge, s'abat en ligne sur le sol.",
                stamina_cost = 300, cooldown = 120, damage = 700, blade_length = 3600, aoe_half_width = 620,
                aoe_height = 780, knockback_speed = 850, knockback_up = 280, impact_time = 5.8, duration = 10.5,
                -- Recul de la camera du lanceur pendant la technique, pour voir
                -- la lame entiere. 0 = camera inchangee (comportement d'avant).
                cam_pullback = 900 },
    }
}



if CLIENT then
    timer.Simple(0, function()
        hook.Run("Ark_JutsusUpdated")
    end)
end

if ARK_EQ and ARK_EQ.RegisterTree then
    ARK_EQ.RegisterTree("Kenjutsu Expert", KENJUTSU_EXPERT_TREE, "ken_expert")
    ARK_EQ.ApplyOverrides()
end

