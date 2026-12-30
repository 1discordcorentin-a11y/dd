-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/config/sh_kekkei_genkai_config.lua
﻿-- ───────────────────────────────────────────────────────────────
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

ARK_KEKKEI_GENKAI_TREES = ARK_KEKKEI_GENKAI_TREES or {}

-- ── Rareté des Kekkei Genkai, par famille ───────────────────────────────────
-- SOURCE UNIQUE du projet. Les taux de tirage vivent dans ark_reroll
-- (sv_reroll_kg.lua, SECURE_KGS) ; la RARETÉ se lit ici, et le tirage vérifie
-- au démarrage que les deux concordent.
--
-- Elle sert de verrou : une famille Épique ou Légendaire ne s'octroie pas au
-- menu, elle se gagne au tirage. Ajouter une famille sans l'inscrire ici la
-- laisserait donc octroyable en douce — c'est pour ça que le tirage gueule.
ARK_KG_RARITY = {
    Deiton     = "Commun",
    Taiton     = "Commun",
    Meiton     = "Commun",

    Hyoton     = "Rare",
    Ranton     = "Rare",
    Yoton      = "Rare",

    Jikuton    = "Épique",
    Shoton     = "Épique",
    Shakuton   = "Épique",
    Bakuton    = "Épique",
    Inkuton    = "Épique",

    Sokuton    = "Légendaire",
    Komyoton   = "Légendaire",
    Sakin      = "Légendaire",
    Kuton      = "Légendaire",
    Mokuton    = "Légendaire",
}

-- Raretés qu'on ne s'octroie JAMAIS, liste blanche comprise : elles se gagnent
-- au tirage, point.
ARK_KG_RARITY_VERROUILLEE = {
    ["Épique"]     = true,
    ["Légendaire"] = true,
}

-- Raretés qui ne déclenchent PAS la Voix du Monde au tirage. Tout le reste
-- s'annonce au serveur entier.
--
-- C'EST UNE TABLE A PART, ET C'EST VOULU : le verrou du menu de combat (ci-dessus)
-- et l'annonce n'ont plus la même frontière, donc chacune a sa table. On dit ce
-- qui SE TAIT plutôt que ce qui parle : une rareté ajoutée demain s'annonce sans
-- qu'on y pense.
--
-- Aujourd'hui, COMMUN ET RARE SE TAISENT. Slayn a d'abord voulu « Épique et
-- plus » (2 septembre), puis les Rares (11 septembre), puis tout le monde
-- (24/11/2026), puis de nouveau seulement les deux plus hautes, le 27/12/2026 :
-- « Fais en sorte que l'annonce se fasse que si c'est un épique ou un légendaire. »
-- La table ne doit jamais devenir nil : sans elle, ARK_KG_MeriteAnnonce ne fait parler personne.
ARK_KG_RARITY_MUETTE = { ["Commun"] = true, ["Rare"] = true }

-- Famille d'un jutsu KG à partir de sa seule clé (nil si ce n'en est pas un).
function ARK_KG_FamilyOfJutsu(key)
    if not isstring(key) or key == "" then return nil end
    for family, tree in pairs(ARK_KEKKEI_GENKAI_TREES) do
        if istable(tree) and tree[key] then return family end
    end
    return nil
end

-- Ce jutsu appartient-il à une famille dont la rareté interdit tout octroi ?
-- Rend aussi la famille et sa rareté, pour pouvoir le dire au joueur.
function ARK_KG_JutsuVerrouille(key)
    local family = ARK_KG_FamilyOfJutsu(key)
    if not family then return false end

    local rarity = ARK_KG_RARITY[family]
    return (rarity ~= nil and ARK_KG_RARITY_VERROUILLEE[rarity] == true), family, rarity
end

ARK_KEKKEI_GENKAI_TREES["Inkuton"] = {
    ["inkuton_singe"] = {
        name = "Inkuton : Singe d'Encre",
        rank = "E",
        prereq_grade = "genin",
        prereq_jutsu = nil,
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/inkuton_singe",

        levels = {
            [1] = { description = "Donne vie à des singes d'encre agiles.\n[PvP] Invoque des singes qui traquent l'ennemi et le ralentissent.", chakra_cost = 60, damage = 25, cooldown = 22, singe_count = 3, range = 800, entity_speed = 1400, jump_dist = 200, duration = 10, proximity_hit = 115, slow_percent = 0.15 },
            [2] = { description = "Singes plus nombreux et persistants.\n[PvP] Quantité de singes et durée de traque augmentées.", chakra_cost = 65, damage = 25, cooldown = 24, singe_count = 4, range = 900, entity_speed = 1450, jump_dist = 200, duration = 10.5, proximity_hit = 115, slow_percent = 0.15 },
            [3] = { description = "Maîtrise intermédiaire des créatures d'encre.\n[PvP] Vitesse de déplacement accrue.", chakra_cost = 70, damage = 25, cooldown = 26, singe_count = 5, range = 1000, entity_speed = 1500, jump_dist = 220, duration = 11, proximity_hit = 115, slow_percent = 0.15 },
            [4] = { description = "Une véritable meute de singes d'encre.\n[PvP] Pression constante et portée améliorée.", chakra_cost = 75, damage = 25, cooldown = 28, singe_count = 6, range = 1100, entity_speed = 1550, jump_dist = 240, duration = 11.5, proximity_hit = 115, slow_percent = 0.15 },
            [5] = { description = "Maîtrise totale des singes d'encre.\n[PvP] Domination visuelle et contrôle fluide.", chakra_cost = 80, damage = 25, cooldown = 30, singe_count = 7, range = 1200, entity_speed = 1600, jump_dist = 250, duration = 12, proximity_hit = 115, slow_percent = 0.15 },
        }
    },

    ["inkuton_tigre"] = {
        name = "Inkuton : Tigre d'Encre",
        rank = "D",
        prereq_grade = "chunin",
        prereq_jutsu = "inkuton_singe",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/inkuton_tigre",

        levels = {
            [1] = { description = "Projette un tigre d'encre explosif.\n[PvP] Explosion et vortex d'attraction (AoE) barrant la route.", chakra_cost = 80, damage = 40, vortex_damage = 8, cooldown = 30, entity_speed = 1000, life_time = 8, explosion_radius = 150, vortex_radius = 250, vortex_duration = 5, vortex_pull_strength = 400 },
            [2] = { description = "Tigre plus féroce et explosion violente.\n[PvP] Rayon du vortex et dégâts accrus.", chakra_cost = 85, damage = 55, vortex_damage = 12, cooldown = 35, entity_speed = 1100, life_time = 8, explosion_radius = 160, vortex_radius = 260, vortex_duration = 5.5, vortex_pull_strength = 420 },
            [3] = { description = "Le rugissement d'encre gagne en puissance.\n[PvP] Vitesse du projectile et durée du vortex améliorées.", chakra_cost = 90, damage = 70, vortex_damage = 16, cooldown = 40, entity_speed = 1200, life_time = 9, explosion_radius = 170, vortex_radius = 270, vortex_duration = 6, vortex_pull_strength = 450 },
            [4] = { description = "Un prédateur impitoyable créant un néant d'encre.\n[PvP] Dégâts du vortex considérablement augmentés.", chakra_cost = 95, damage = 85, vortex_damage = 20, cooldown = 45, entity_speed = 1300, life_time = 9, explosion_radius = 180, vortex_radius = 280, vortex_duration = 6.5, vortex_pull_strength = 480 },
            [5] = { description = "Maîtrise ultime du Tigre d'Encre.\n[PvP] Vortex dévastateur et contrôle de zone total.", chakra_cost = 100, damage = 100, vortex_damage = 25, cooldown = 50, entity_speed = 1400, life_time = 10, explosion_radius = 200, vortex_radius = 300, vortex_duration = 7, vortex_pull_strength = 500 },
        }
    },

    ["inkuton_moine"] = {
        name = "Inkuton : Moine Colosse",
        rank = "C",
        prereq_grade = "kakunin",
        prereq_jutsu = "inkuton_tigre",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/inkuton_moine",

        levels = {
            [1] = { description = "Invoque un moine colosse qui charge la cible la plus alignée avec ta visée.\n[PvP] Frappes violentes causant un court étourdissement (Stun).", chakra_cost = 60, damage = 90, cooldown = 25, duration = 10, entity_speed = 900, stun_duration = 1.25 },
            [2] = { description = "Moine plus rapide et impacts brutaux.\n[PvP] Durée de stun légèrement améliorée.", chakra_cost = 70, damage = 120, cooldown = 25, duration = 12, entity_speed = 1000, stun_duration = 1.5 },
            [3] = { description = "Maîtrise intermédiaire du gardien d'encre.\n[PvP] Dégâts de charge significatifs.", chakra_cost = 80, damage = 140, cooldown = 22, duration = 15, entity_speed = 1100, stun_duration = 1.75 },
            [4] = { description = "Les coups du moine résonnent sur le champ de bataille.\n[PvP] Vitesse et puissance de frappe accrues.", chakra_cost = 90, damage = 160, cooldown = 22, duration = 18, entity_speed = 1200, stun_duration = 2},
            [5] = { description = "Version ultime : Le courroux du dieu d'encre.\n[PvP] Stun prolongé et dégâts massifs.", chakra_cost = 200, damage = 180, cooldown = 20, duration = 20, entity_speed = 1300, stun_duration = 2 },
        }
    },

    ["inkuton_oiseaux"] = {
        name = "Inkuton : Vol du Dragon d'Encre",
        rank = "B",
        prereq_grade = "tokubetsu_jonin",
        prereq_jutsu = "inkuton_moine",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/inkuton_oiseaux",

        levels = {
            [1] = { description = "L'utilisateur s'envole sur un dragon d'encre.\n[PvP] Mobilité aérienne avec capacité d'attaque explosive .", chakra_cost = 320, damage = 80, cooldown = 80, duration = 20, range = 400, fly_speed = 600, explosion_radius = 200, grab_radius = 180, grab_cooldown = 4, release_push = 600, dive_speed = 1600 },
            [2] = { description = "Dragon plus rapide et stable.\n[PvP] Vitesse de vol et dégâts d'explosion accrus.", chakra_cost = 340, damage = 110, cooldown = 80, duration = 20, range = 450, fly_speed = 700, explosion_radius = 250, grab_radius = 190, grab_cooldown = 4, release_push = 650, dive_speed = 1700 },
            [3] = { description = "Maîtrise intermédiaire du vol d'encre.\n[PvP] Durée de vol étendue.", chakra_cost = 360, damage = 140, cooldown = 80, duration = 20, range = 500, fly_speed = 800, explosion_radius = 300, grab_radius = 200, grab_cooldown = 3.5, release_push = 700, dive_speed = 1800 },
            [4] = { description = "Le dragon fend les cieux avec agilité.\n[PvP] Portée de détection et rayon d'explosion améliorés.", chakra_cost = 380, damage = 170, cooldown = 80, duration = 20, range = 550, fly_speed = 900, explosion_radius = 350, grab_radius = 210, grab_cooldown = 3.5, release_push = 750, dive_speed = 1900 },
            [5] = { description = "Maîtrise totale du vol du dragon d'encre.\n[PvP] Domination aérienne, dégâts massifs sur l'impact.", chakra_cost = 400, damage = 210, cooldown = 80, duration = 20, range = 600, fly_speed = 1000, explosion_radius = 400, grab_radius = 220, grab_cooldown = 3, release_push = 800, dive_speed = 2000 },
        }
    },

    ["inkuton_gardien"] = {
        name = "Inkuton : Gardien d'Encre",
        rank = "S",
        prereq_grade = "jonin",
        prereq_jutsu = "inkuton_oiseaux",
        max_level = 5,
        skill_point_cost = 2,
        icon = "ark_kg_hd/inkuton_gardien",

        levels = {
            [1] = { description = "Invoque un gardien protecteur d'encre.\n[PvP] Absorbe les dégâts reçus (PV Gardien) et contre-attaque (Touche E).", chakra_cost = 120, guardian_hp = 1000, attack_damage = 100, cooldown = 75, duration = 15, move_speed_attack = 600, move_speed_intercept = 500, attack_range = 150, follow_dist = 60, intercept_dist = 50 },
            [2] = { description = "Gardien plus robuste paré au combat.\n[PvP] PV du gardien et dégâts de contre-attaque accrus.", chakra_cost = 140, guardian_hp = 1500, attack_damage = 130, cooldown = 78, duration = 18, move_speed_attack = 650, move_speed_intercept = 550, attack_range = 150, follow_dist = 60, intercept_dist = 50 },
            [3] = { description = "Maîtrise intermédiaire du gardien d'encre.\n[PvP] Durée de protection étendue.", chakra_cost = 160, guardian_hp = 2000, attack_damage = 160, cooldown = 80, duration = 20, move_speed_attack = 700, move_speed_intercept = 600, attack_range = 160, follow_dist = 60, intercept_dist = 50 },
            [4] = { description = "Un rempart vivant capable d'encaisser des chocs colossaux.\n[PvP] PV massifs et mobilité d'interception améliorée.", chakra_cost = 180, guardian_hp = 2500, attack_damage = 190, cooldown = 45, duration = 22, move_speed_attack = 750, move_speed_intercept = 650, attack_range = 160, follow_dist = 60, intercept_dist = 50 },
            [5] = { description = "Maîtrise totale du gardien d'encre.\n[PvP] Protection ultime, défense impénétrable.", chakra_cost = 200, guardian_hp = 3000, attack_damage = 220, cooldown = 85, duration = 25, move_speed_attack = 800, move_speed_intercept = 700, attack_range = 170, follow_dist = 60, intercept_dist = 50 },
        }
    }
}

ARK_KEKKEI_GENKAI_TREES["Mokuton"] = {
    ["mokuton_fleur"] = {
        name = "KG - Mokuton : Fleur d'Enfer",
        rank = "E",
        prereq_grade = "genin",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/mokuton_fleur",
        -- Piège furtif (façon champignon) : visible seulement par l'escouade du
        -- poseur, invulnérable, dure trap_duration s, déclenché par un ennemi qui
        -- marche dessus -> explose en zone de poison (DoT + slow décroissant).
        -- Système de charges (max_charges) qui se rechargent (recharge_time).
        -- Valeurs placeholder — tout est à régler par l'équilibrage.
        levels = {
            [1] = { description = "Pose un piège-fleur furtif au sol, visible seulement par ton escouade. Explose au passage d'un ennemi : poison + ralentissement de zone. Rebondit si lancée sur une autre fleur.", chakra_cost = 60, cooldown = 1, max_charges = 3, recharge_time = 34, trap_duration = 300, arm_delay = 1.0, trigger_radius = 90, aoe_radius = 280, aoe_duration = 4, damage_tick = 50, drain_tick = 0, slow_percent = 0.30, bounce_distance = 220, max_bounces = 4, max_fleurs = 0 },
            [2] = { description = "Pièges plus toxiques.\n[PvP] Dégâts et ralentissement accrus, recharge plus rapide.", chakra_cost = 60, cooldown = 1, max_charges = 3, recharge_time = 30, trap_duration = 300, arm_delay = 1.0, trigger_radius = 95, aoe_radius = 300, aoe_duration = 4, damage_tick = 70, drain_tick = 0, slow_percent = 0.35, bounce_distance = 250, max_bounces = 4, max_fleurs = 0 },
            [3] = { description = "Le pollen devient suffocant.\n[PvP] Poison renforcé, zone élargie.", chakra_cost = 60, cooldown = 1, max_charges = 3, recharge_time = 28, trap_duration = 300, arm_delay = 1.0, trigger_radius = 100, aoe_radius = 320, aoe_duration = 4, damage_tick = 95, drain_tick = 0, slow_percent = 0.40, bounce_distance = 280, max_bounces = 5, max_fleurs = 0 },
            [4] = { description = "Une forêt de pièges toxiques.\n[PvP] Dégâts élevés, recharge rapide.", chakra_cost = 60, cooldown = 1, max_charges = 3, recharge_time = 25, trap_duration = 300, arm_delay = 1.0, trigger_radius = 105, aoe_radius = 340, aoe_duration = 4, damage_tick = 120, drain_tick = 0, slow_percent = 0.45, bounce_distance = 310, max_bounces = 5, max_fleurs = 0 },
            [5] = { description = "L'enfer végétal à son paroxysme.\n[PvP] Poison et contrôle de zone maximaux.", chakra_cost = 60, cooldown = 1, max_charges = 3, recharge_time = 22, trap_duration = 300, arm_delay = 1.0, trigger_radius = 110, aoe_radius = 360, aoe_duration = 4, damage_tick = 150, drain_tick = 0, slow_percent = 0.50, bounce_distance = 340, max_bounces = 6, max_fleurs = 0 },
        }
    },
    ["mokuton_ronces"] = {
        name = "KG - Mokuton : Ronces de Bois",
        rank = "D",
        prereq_grade = "chunin",
        prereq_jutsu = "mokuton_fleur",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/mokuton_ronces",
        -- Trois ronces jaillissent du sol en ligne, en tournant : propulsent
        -- (bump) et ralentissent les ennemis. Valeurs placeholder (ARK_EQ).
        levels = {
            [1] = { description = "Des ronces de bois jaillissent lentement du sol en ligne devant toi, en tournant, puis se rétractent dans le sol.\n[PvP] Propulse les ennemis dans les airs (bump, dégâts) et les ralentit.", chakra_cost = 70, cooldown = 14, ronce_count = 3, ronce_spacing = 300, ronce_delay = 0.45, ronce_damage = 40, bump_radius = 130, knockup = 460, knockback = 240, slow_percent = 0.30, slow_radius = 170, ronce_duration = 3.5, rise_height = 300, rise_speed = 200, rot_speed = 90, embed_depth = 30, retract_time = 0.7, bump_tick = 0.5 },
            [2] = { description = "Ronces plus puissantes.\n[PvP] Bump et ralentissement accrus.", chakra_cost = 75, cooldown = 13, ronce_count = 3, ronce_spacing = 320, ronce_delay = 0.45, ronce_damage = 55, bump_radius = 135, knockup = 480, knockback = 250, slow_percent = 0.35, slow_radius = 180, ronce_duration = 3.5, rise_height = 310, rise_speed = 205, rot_speed = 95, embed_depth = 30, retract_time = 0.7, bump_tick = 0.5 },
            [3] = { description = "La ligne de ronces s'étend.\n[PvP] Portée et dégâts accrus.", chakra_cost = 80, cooldown = 12, ronce_count = 4, ronce_spacing = 340, ronce_delay = 0.40, ronce_damage = 70, bump_radius = 140, knockup = 500, knockback = 260, slow_percent = 0.40, slow_radius = 190, ronce_duration = 4, rise_height = 320, rise_speed = 210, rot_speed = 100, embed_depth = 30, retract_time = 0.7, bump_tick = 0.5 },
            [4] = { description = "Un mur de ronces déchaîné.\n[PvP] Contrôle de zone élevé.", chakra_cost = 85, cooldown = 11, ronce_count = 4, ronce_spacing = 360, ronce_delay = 0.40, ronce_damage = 85, bump_radius = 145, knockup = 520, knockback = 275, slow_percent = 0.45, slow_radius = 200, ronce_duration = 4, rise_height = 330, rise_speed = 215, rot_speed = 105, embed_depth = 30, retract_time = 0.7, bump_tick = 0.5 },
            [5] = { description = "La forêt épineuse engloutit le champ de bataille.\n[PvP] Bump, ralentissement et dégâts maximaux.", chakra_cost = 90, cooldown = 10, ronce_count = 5, ronce_spacing = 380, ronce_delay = 0.35, ronce_damage = 105, bump_radius = 150, knockup = 540, knockback = 290, slow_percent = 0.50, slow_radius = 210, ronce_duration = 4.5, rise_height = 340, rise_speed = 220, rot_speed = 110, embed_depth = 30, retract_time = 0.7, bump_tick = 0.5 },
        }
    },
    ["mokuton_mains"] = {
        name = "KG - Mokuton : Mains de la Forêt",
        rank = "C",
        prereq_grade = "chunin",
        prereq_jutsu = "mokuton_ronces",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/mokuton_mains",
        -- delai_apparition : duree des signes, les mains sortent a leur fin (1,5 s avant le 24/11/2026, 0,6 s avant le 27/11 :
        --                    le geste des signes dure 0,23 s, le reste etait une pose tenue mains jointes)
        -- delai_saisie     : mains sorties -> saisie, le temps d'esquiver (0,7 s avant)
        levels = {
            [1] = { description = "Des mains de bois surgissent du sol pour saisir l'ennemi.\n[PvP] Immobilise (Stun) la cible et inflige des dégâts à l'impact.", chakra_cost = 210, damage = 210, stun_duration = 2, range = 700, cooldown = 32, hitbox_radius = 180, delai_apparition = 0.25, delai_saisie = 0.45 },
            [2] = { description = "Mains plus rapides et plus robustes.\n[PvP] Durée d'étourdissement augmentée.", chakra_cost = 220, damage = 220, stun_duration = 2, range = 800, cooldown = 34, hitbox_radius = 190, delai_apparition = 0.25, delai_saisie = 0.45 },
            [3] = { description = "L'emprise de la forêt se resserre.\n[PvP] Portée et dégâts accrus.", chakra_cost = 230, damage = 230, stun_duration = 2.5, range = 950, cooldown = 36, hitbox_radius = 200, delai_apparition = 0.25, delai_saisie = 0.45 },
            [4] = { description = "Des racines géantes écrasent la cible.\n[PvP] Excellent contrôle à longue portée.", chakra_cost = 240, damage = 240, stun_duration = 3, range = 1100, cooldown = 38, hitbox_radius = 210, delai_apparition = 0.25, delai_saisie = 0.45 },
            [5] = { description = "La poigne inéluctable de la nature.\n[PvP] Stun longue durée et lourds dégâts.", chakra_cost = 250 , damage = 250, stun_duration = 3.5, range = 1250, cooldown = 40, hitbox_radius = 220, delai_apparition = 0.25, delai_saisie = 0.45 },
        }
    },
    ["mokuton_dragon"] = {
        name = "KG - Mokuton : Dragon de Bois",
        rank = "B",
        prereq_grade = "kakunin",
        prereq_jutsu = "mokuton_mains",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/mokuton_dragon",
        levels = {
            [1] = { description = "Crée un dragon de bois qui draine l'énergie vitale.\n[PvP] Projectile qui vole de la Vie et du Chakra à la cible.", chakra_cost = 210, damage_tick = 15, lifesteal_tick = 10, tick_count = 4, speed = 1100, duration = 3, cooldown = 52 },
            [2] = { description = "Dragon plus vorace.\n[PvP] Augmentation du vol de vie et des dégâts.", chakra_cost = 220, damage_tick = 20, lifesteal_tick = 15, tick_count = 5, speed = 1200, duration = 3.5, cooldown = 54 },
            [3] = { description = "Le dragon gagne en taille et en puissance.\n[PvP] Vitesse du projectile accrue.", chakra_cost = 230, damage_tick = 30, lifesteal_tick = 20, tick_count = 6, speed = 1350, duration = 4, cooldown = 56 },
            [4] = { description = "Un prédateur de bois redoutable.\n[PvP] Draine une quantité massive de ressources.", chakra_cost = 240, damage_tick = 40, lifesteal_tick = 30, tick_count = 8, speed = 1500, duration = 4.5, cooldown = 58 },
            [5] = { description = "Le Dragon de Bois légendaire.\n[PvP] Vol de vie/chakra dévastateur.", chakra_cost = 250, damage_tick = 50, lifesteal_tick = 45, tick_count = 10, speed = 1800, duration = 5, cooldown = 60 },
        }
    },
    ["mokuton_golem"] = {
        name = "KG - Mokuton : Golem de Bois",
        rank = "S",
        prereq_grade = "tokubetsu_jonin",
        prereq_jutsu = "mokuton_dragon",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/mokuton_golem",
        -- Champs lus par le handler mokuton_golem.lua (tous éditables dans le panel) :
        --   damage         : dégâts M1 de base
        --   special_damage : dégâts du coup spécial (E) et de chaque ronce
        --   m2_dmg_mult    : multiplicateur dégâts M2 (appliqué sur damage)
        --   m1_delay / m2_delay / special_delay : cooldown entre attaques (s)
        --   hit_range / hit_forward / knockback : zone et propulsion M1/M2
        --   ronce_*        : paramètres des ronces du coup spécial
        --   hp_regen_percent : regen PV par seconde (% PV max)
        levels = {
            [1] = { description = "Invoque un gardien titanesque de bois.\n[PvP] Accorde une Résistance aux dégâts et permet des attaques de zone.", chakra_cost = 420, damage = 200, special_damage = 300, duration = 30, resistance = 0.30, cooldown = 150, hp_regen_percent = 2, m2_dmg_mult = 1.3, m1_delay = 1.0, m2_delay = 1.3, special_delay = 1.8, hit_range = 220, hit_forward = 180, knockback = 900, ronce_count = 8, ronce_spacing = 160, ronce_delay_base = 0.6, ronce_delay_step = 0.15, ronce_radius = 120 },
            [2] = { description = "Golem plus massif et résistant.\n[PvP] Résistance et durée améliorées.", chakra_cost = 440, damage = 220, special_damage = 350, duration = 30, resistance = 0.35, cooldown = 150, hp_regen_percent = 2.5, m2_dmg_mult = 1.3, m1_delay = 1.0, m2_delay = 1.3, special_delay = 1.8, hit_range = 220, hit_forward = 180, knockback = 900, ronce_count = 8, ronce_spacing = 160, ronce_delay_base = 0.6, ronce_delay_step = 0.15, ronce_radius = 120 },
            [3] = { description = "L'avatar de la forêt protège son invocateur.\n[PvP] Protection significative contre tous les dégâts.", chakra_cost = 460, damage = 230, special_damage = 400, duration = 30, resistance = 0.40, cooldown = 150, hp_regen_percent = 3, m2_dmg_mult = 1.3, m1_delay = 1.0, m2_delay = 1.3, special_delay = 1.8, hit_range = 220, hit_forward = 180, knockback = 900, ronce_count = 8, ronce_spacing = 160, ronce_delay_base = 0.6, ronce_delay_step = 0.15, ronce_radius = 120 },
            [4] = { description = "Une forteresse vivante impénétrable.\n[PvP] Dégâts de zone et résistance très élevés.", chakra_cost = 480, damage = 240, special_damage = 450, duration = 30, resistance = 0.45, cooldown = 150, hp_regen_percent = 3.5, m2_dmg_mult = 1.3, m1_delay = 1.0, m2_delay = 1.3, special_delay = 1.8, hit_range = 220, hit_forward = 180, knockback = 900, ronce_count = 8, ronce_spacing = 160, ronce_delay_base = 0.6, ronce_delay_step = 0.15, ronce_radius = 120 },
            [5] = { description = "Le Golem suprême, destructeur d'armées.\n[PvP] Tanking ultime (50% résistance) et dégâts massifs.", chakra_cost = 500, damage = 250, special_damage = 500, duration = 30, resistance = 0.50, cooldown = 150, hp_regen_percent = 4, m2_dmg_mult = 1.3, m1_delay = 1.0, m2_delay = 1.3, special_delay = 1.8, hit_range = 220, hit_forward = 180, knockback = 900, ronce_count = 8, ronce_spacing = 160, ronce_delay_base = 0.6, ronce_delay_step = 0.15, ronce_radius = 120 },
        }
    }
}

ARK_KEKKEI_GENKAI_TREES["Sakin"] = {
    -- Nuage de Sable : reprend la cle de la Main du Desert (25/12/2026). chakra_cost et cooldown portent le meme nom que ceux
    -- de la Main : remettre leurs reglages du panel aux valeurs ci-dessous le jour de la mise en ligne.
    ["sakin_vague"] = {
        name = "Sakin : Nuage de Sable",
        rank = "E",
        prereq_grade = "genin",
        prereq_jutsu = nil,
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/sakin_nuage",
        levels = {
            [1] = { description = "Un nuage de sable se forme sous vos pieds et vous porte dans les airs. E : descendre.", chakra_cost = 140, flight_speed = 500, duration = 18, cooldown = 110 },
            [2] = { description = "Le nuage file plus vite et tient plus longtemps. E : descendre.", chakra_cost = 125, flight_speed = 650, duration = 20, cooldown = 100 },
            [3] = { description = "Vous prenez de la hauteur sans effort. E : descendre.", chakra_cost = 110, flight_speed = 800, duration = 22, cooldown = 90 },
            [4] = { description = "Le sable répond au moindre geste. E : descendre.", chakra_cost = 95, flight_speed = 950, duration = 25, cooldown = 80 },
            [5] = { description = "Maîtrise du Nuage de Sable : le ciel du désert est à vous. E : descendre.", chakra_cost = 80, flight_speed = 1100, duration = 30, cooldown = 70 },
        }
    },
    -- Sablier d'Or : reprend la cle de l'Armure. Les valeurs portent d'autres noms, sauf chakra_cost et
    -- cooldown (relire leurs reglages au panel avant la mise en ligne).
    ["sakin_armure"] = {
        name = "Sakin : Sablier d'Or",
        rank = "D",
        prereq_grade = "chunin",
        prereq_jutsu = "sakin_vague",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/sakin_armure",
        eq_bornes = {
            hourglass_radius = { 150, 1500, 10 },
            heal_share = { 0, 1, 0.01 },
            heal_cap = { 0, 1, 0.01 },
        },
        levels = {
            [1] = { description = "Dresse un sablier d'or de 10 m et un grand cercle de sable. Il prend tous les dégâts que vous et vos alliés recevez dans le cercle. À la fin, chacun est soigné d'une part de ces dégâts et une vague frappe l'ennemi resté dans le cercle. Rien ne peut le briser.", chakra_cost = 210, cooldown = 65, hourglass_duration = 8, hourglass_radius = 560, wave_share = 0.6, wave_cap = 170, heal_share = 0.4, heal_cap = 0, debt_rest = 18 },
            [2] = { description = "Le sablier tient plus longtemps et soigne davantage.", chakra_cost = 215, cooldown = 62, hourglass_duration = 8.5, hourglass_radius = 590, wave_share = 0.65, wave_cap = 205, heal_share = 0.44, heal_cap = 0, debt_rest = 17 },
            [3] = { description = "Cercle plus large, soin plus fort.", chakra_cost = 220, cooldown = 59, hourglass_duration = 9, hourglass_radius = 620, wave_share = 0.7, wave_cap = 240, heal_share = 0.48, heal_cap = 0, debt_rest = 16 },
            [4] = { description = "Une plus grande part des dégâts pris revient en soin.", chakra_cost = 225, cooldown = 56, hourglass_duration = 9.5, hourglass_radius = 660, wave_share = 0.75, wave_cap = 280, heal_share = 0.52, heal_cap = 0, debt_rest = 15 },
            [5] = { description = "Maîtrise du Sablier d'Or : plus de la moitié des dégâts pris revient en soin.", chakra_cost = 230, cooldown = 52, hourglass_duration = 10, hourglass_radius = 700, wave_share = 0.8, wave_cap = 320, heal_share = 0.56, heal_cap = 0, debt_rest = 14 },
        }
    },
    -- Phalange d'Or : reprend la cle du Nuage de Sable. Les valeurs portent d'autres noms, sauf
    -- chakra_cost et cooldown (relire leurs reglages au panel avant la mise en ligne).
    ["sakin_nuage"] = {
        name = "Sakin : Phalange d'Or",
        rank = "C",
        prereq_grade = "kakunin",
        prereq_jutsu = "sakin_armure",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/sakin_phalange_or",
        eq_libelles = {
            rush_speed = "Défenseur : vitesse quand il court s'interposer (u/s)",
            spear_range = "Attaquants : portée de la lance (u)",
            attackers = "Soldats qui attaquent seuls",
            defenders = "Soldats qui défendent le lanceur",
            hit_cap = "Défenseur : PV perdus au plus par coup reçu (le lanceur ne prend rien)",
            control_cost = "Défenseur : PV perdus pour un étourdissement, une poussée ou un ralentissement arrêté",
            guard_distance = "Défenseurs : distance du lanceur (u)",
            attack_distance = "Attaquants : distance du lanceur au repos (u)",
            aggro_range = "Attaquants : distance où ils attaquent seuls (u)",
            leash_distance = "Le lanceur s'éloigne d'un soldat de plus que ça : il le rejoint (défenseurs : 62 %) (u)",
            charge_speed = "Attaquants : vitesse au plus quand ils poursuivent un ennemi (u/s)",
        },
        eq_bornes = {
            rush_speed = { 400, 1800, 50 }, spear_range = { 100, 300, 5 },
            attackers = { 0, 4, 1 },
            defenders = { 0, 4, 1 },
            control_cost = { 0, 300, 5 },
            guard_distance = { 110, 800, 10 },
            attack_distance = { 150, 1200, 10 },
            aggro_range = { 200, 2500, 25 },
            leash_distance = { 250, 1000, 25 },
            charge_speed = { 300, 1400, 25 },
        },
        levels = {
            [1] = { description = "Lève six soldats de sable. Trois attaquent d'eux-mêmes l'ennemi le plus proche ; trois restent près de vous et courent s'interposer dès qu'un coup arrive : tant qu'un défenseur tient debout, ni dégât, ni étourdissement, ni poussée ne vous atteint, il prend tout. E sur un ennemi : l'attaquer. E sur un soldat : changer son rôle. E sur un allié : un soldat le protège.", chakra_cost = 190, cooldown = 62, guard_time = 18, attackers = 3, defenders = 3, soldier_hp = 260, hit_cap = 120, control_cost = 40, guard_distance = 250, attack_distance = 430, aggro_range = 900, march_speed = 440, charge_speed = 750, leash_distance = 650, rush_speed = 1300, spear_range = 118, order_range = 1400, spear_damage = 60, spear_interval = 2, spear_cap = 360, push_damage = 60, knockback = 300, knockback_up = 120 },
            [2] = { description = "Soldats plus solides, lances plus dures. E : donner un ordre.", chakra_cost = 200, cooldown = 60, guard_time = 19, attackers = 3, defenders = 3, soldier_hp = 300, hit_cap = 130, control_cost = 40, guard_distance = 250, attack_distance = 430, aggro_range = 950, march_speed = 460, charge_speed = 750, leash_distance = 650, rush_speed = 1350, spear_range = 122, order_range = 1400, spear_damage = 72, spear_interval = 1.9, spear_cap = 440, push_damage = 75, knockback = 320, knockback_up = 120 },
            [3] = { description = "La garde tient plus longtemps et voit l'ennemi de plus loin. E : donner un ordre.", chakra_cost = 210, cooldown = 57, guard_time = 21, attackers = 3, defenders = 3, soldier_hp = 350, hit_cap = 140, control_cost = 40, guard_distance = 250, attack_distance = 430, aggro_range = 1000, march_speed = 480, charge_speed = 750, leash_distance = 650, rush_speed = 1400, spear_range = 126, order_range = 1500, spear_damage = 84, spear_interval = 1.8, spear_cap = 520, push_damage = 90, knockback = 340, knockback_up = 120 },
            [4] = { description = "Les défenseurs encaissent de plus gros coups. E : donner un ordre.", chakra_cost = 220, cooldown = 54, guard_time = 23, attackers = 3, defenders = 3, soldier_hp = 400, hit_cap = 155, control_cost = 45, guard_distance = 250, attack_distance = 430, aggro_range = 1050, march_speed = 500, charge_speed = 750, leash_distance = 650, rush_speed = 1450, spear_range = 132, order_range = 1500, spear_damage = 96, spear_interval = 1.8, spear_cap = 600, push_damage = 105, knockback = 360, knockback_up = 120 },
            [5] = { description = "Maîtrise de la Phalange d'Or : trois lances, trois boucliers, une seule volonté. E : donner un ordre. L'or répond à l'or.", chakra_cost = 230, cooldown = 50, guard_time = 25, attackers = 3, defenders = 3, soldier_hp = 460, hit_cap = 170, control_cost = 45, guard_distance = 250, attack_distance = 430, aggro_range = 1100, march_speed = 520, charge_speed = 750, leash_distance = 650, rush_speed = 1500, spear_range = 140, order_range = 1600, spear_damage = 110, spear_interval = 1.7, spear_cap = 700, push_damage = 120, knockback = 380, knockback_up = 120 },
        }
    },
    ["sakin_trap"] = {
        name = "Sakin : Cercueil d'Or",
        rank = "B",
        prereq_grade = "tokubetsu_jonin",
        prereq_jutsu = "sakin_nuage",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/sakin_trap",
        eq_libelles = {
            range = "Portée de la visée (u)",
            chase_speed = "Main : vitesse (u/s)",
            chase_turn = "Main : virage au plus (degrés par seconde ; plus bas = plus facile à esquiver)",
            chase_time = "Main : durée de la poursuite (sec)",
            seek_radius = "Main : distance où elle repère un ennemi devant elle (u)",
            grab_radius = "Main : rayon de la prise (u)",
            slow_radius = "Autour de la sphère : rayon du ralentissement (u)",
            slow_amount = "Autour de la sphère : part de vitesse perdue (0,30 = -30 % ; plus haut = plus lent)",
        },
        eq_bornes = {
            range = { 200, 3000, 25 },
            chase_speed = { 300, 3000, 25 },
            chase_turn = { 30, 900, 5 },
            chase_time = { 0.5, 6, 0.1 },
            seek_radius = { 100, 2000, 25 },
            grab_radius = { 40, 400, 4 },
            slow_radius = { 0, 2000, 25 },
            slow_amount = { 0, 0.9, 0.01 },
        },
        levels = {
            [1] = { description = "Une main de sable part devant vous et poursuit l'ennemi visé, sinon le plus proche ; elle le saisit, le soulève et l'enferme, puis la sphère s'écrase d'elle-même. Un mur l'arrête ; une esquive nette au dernier moment y échappe.", chakra_cost = 170, cooldown = 50, range = 1000, chase_speed = 1100, chase_turn = 240, chase_time = 2, seek_radius = 700, grab_radius = 100, hold_duration = 4.5, tick_damage = 16, tick_rate = 1, crush_damage = 200, max_targets = 2, side_radius = 260, slow_radius = 500, slow_amount = 0.3, side_root_duration = 2.6, side_damage = 60, knockback = 450, knockback_up = 260, king_share = 0.35, king_cap = 70, combo_rest = 60 },
            [2] = { description = "La main court plus vite, la prise dure davantage. Un ennemi proche a les jambes prises.", chakra_cost = 180, cooldown = 48, range = 1050, chase_speed = 1150, chase_turn = 255, chase_time = 2.1, seek_radius = 725, grab_radius = 104, hold_duration = 4.7, tick_damage = 19, tick_rate = 1, crush_damage = 230, max_targets = 2, side_radius = 270, slow_radius = 525, slow_amount = 0.33, side_root_duration = 2.7, side_damage = 75, knockback = 470, knockback_up = 260, king_share = 0.35, king_cap = 85, combo_rest = 60 },
            [3] = { description = "L'or tient jusqu'à deux ennemis de plus au sol ; l'éclatement les touche s'ils sont encore pris.", chakra_cost = 190, cooldown = 46, range = 1100, chase_speed = 1200, chase_turn = 270, chase_time = 2.2, seek_radius = 750, grab_radius = 108, hold_duration = 5, tick_damage = 22, tick_rate = 1, crush_damage = 260, max_targets = 3, side_radius = 280, slow_radius = 550, slow_amount = 0.36, side_root_duration = 2.8, side_damage = 90, knockback = 490, knockback_up = 260, king_share = 0.35, king_cap = 100, combo_rest = 60 },
            [4] = { description = "Portée, poursuite et écrasement accrus.", chakra_cost = 200, cooldown = 43, range = 1150, chase_speed = 1275, chase_turn = 285, chase_time = 2.3, seek_radius = 775, grab_radius = 112, hold_duration = 5.2, tick_damage = 26, tick_rate = 1, crush_damage = 295, max_targets = 3, side_radius = 290, slow_radius = 575, slow_amount = 0.4, side_root_duration = 2.9, side_damage = 110, knockback = 510, knockback_up = 260, king_share = 0.35, king_cap = 115, combo_rest = 60 },
            [5] = { description = "Maîtrise du Cercueil d'Or : nul ne sème la main du désert. L'or répond à l'or.", chakra_cost = 210, cooldown = 40, range = 1200, chase_speed = 1350, chase_turn = 300, chase_time = 2.4, seek_radius = 800, grab_radius = 116, hold_duration = 5.5, tick_damage = 30, tick_rate = 1, crush_damage = 330, max_targets = 4, side_radius = 300, slow_radius = 600, slow_amount = 0.45, side_root_duration = 3, side_damage = 130, knockback = 540, knockback_up = 260, king_share = 0.35, king_cap = 130, combo_rest = 60 },
        }
    },
    -- Pyramide du Roi : reprend la cle du Golem Dore. Les valeurs portent d'autres noms, sauf
    -- chakra_cost et cooldown (relire leurs reglages au panel avant la mise en ligne).
    ["sakin_golem"] = {
        name = "Sakin : Pyramide du Roi",
        rank = "S",
        prereq_grade = "commandant_jonin",
        prereq_jutsu = "sakin_trap",
        max_level = 5,
        skill_point_cost = 2,
        icon = "ark_kg_hd/sakin_pyramide_roi",
        eq_libelles = {
            stand_duration = "Durée debout (sec) : le Roi est invulnérable tout ce temps",
            obelisk_hp = "Obélisque : PV",
            obelisk_time = "Obélisque brisé : durée perdue (sec)",
            bubble_radius = "Bulle du sommet : rayon (u)",
            king_range = "Portée des ordres du Roi (u)",
            king_damage = "Poing du Roi : dégâts",
            king_radius = "Poing du Roi : rayon (u)",
            king_delay = "Poing du Roi : temps entre l'ombre et l'impact (sec)",
            king_wave = "Poing du Roi : part des dégâts dans l'onde autour",
            king_wave_radius = "Poing du Roi : rayon de l'onde (u)",
            king_interval = "Poing du Roi : un coup toutes les (sec)",
            king_speed = "Poing du Roi : vitesse de l'ombre sur un marqué (u/s)",
            king_push = "Poing du Roi : poussée",
            sweep_arc = "Revers : angle balayé (degrés)",
            sweep_width = "Revers : demi-largeur du passage (u)",
            sweep_delay = "Revers : annonce avant le passage (sec)",
            lance_count = "Lances du désert : nombre par passage",
            lance_radius = "Lances du désert : rayon (u)",
            lance_delay = "Lances du désert : annonce (sec)",
            storm_damage = "Tempête au pied : dégâts à chaque passage",
            storm_interval = "Tempête au pied : un passage toutes les (sec)",
            storm_radius = "Tempête au pied : rayon (u ; 0 = aucune)",
            storm_slow = "Tempête au pied : part de vitesse perdue (0-0.9)",
            sun_radius = "Soleil final : rayon (u)",
            arm_interval = "Bras de sable automatique : un toutes les (sec)",
            arm_damage = "Bras automatique : dégâts",
            arm_reach = "Bras automatique : rayon de la prise (u)",
            arm_speed = "Bras automatique : vitesse (u/s)",
        },
        eq_bornes = {
            stand_duration = { 5, 90, 1 },
            obelisk_time = { 0, 20, 0.5 },
            bubble_radius = { 200, 1000, 10 },
            king_range = { 600, 8000, 50 },
            king_radius = { 60, 1000, 10 },
            king_delay = { 0.5, 3, 0.05 },
            king_wave = { 0, 1, 0.05 },
            king_wave_radius = { 0, 2000, 10 },
            sweep_arc = { 20, 350, 5 },
            sweep_width = { 40, 1000, 10 },
            sweep_delay = { 0.2, 2, 0.05 },
            mark_max = { 1, 10, 1 },
            lance_count = { 1, 8, 1 },
            lance_radius = { 30, 600, 5 },
            lance_delay = { 0.2, 2, 0.05 },
            storm_damage = { 0, 200, 1 },
            storm_interval = { 0.3, 5, 0.1 },
            storm_radius = { 0, 3000, 10 },
            storm_slow = { 0, 0.9, 0.05 },
            sun_radius = { 100, 1000, 10 },
            arm_reach = { 20, 500, 5 },
            arm_speed = { 300, 5000, 50 },
        },
        levels = {
            [1] = { description = "Une pyramide de 15 m se dresse, et vous êtes son roi. Une bulle de sable vous tient au sommet : rien ne vous y atteint et personne n'y monte. Vous la dirigez de haut dès qu'elle est debout : clic gauche (maintenu), un poing géant s'abat ; clic droit, il balaie ; R marque un ennemi, que tout poursuit ; E, l'avalanche. Une tempête garde son pied, un soleil gonfle et tombe à la fin. Chaque obélisque brisé lui prend du temps.", chakra_cost = 700, cooldown = 180, stand_duration = 20, obelisk_hp = 500, obelisk_time = 4, bubble_radius = 320, zone_radius = 1500, king_range = 2200, target_cap = 1300, king_damage = 260, king_radius = 240, king_delay = 1, king_wave = 0.35, king_wave_radius = 420, king_interval = 1.6, king_speed = 360, king_push = 280, sweep_damage = 180, sweep_push = 520, sweep_cooldown = 7, sweep_arc = 180, sweep_width = 260, sweep_delay = 0.55, mark_duration = 10, mark_max = 2, lance_count = 1, lance_damage = 80, lance_interval = 2, lance_radius = 110, lance_delay = 0.6, storm_damage = 18, storm_interval = 1, storm_radius = 1230, storm_slow = 0.25, sun_damage = 700, sun_speed = 300, sun_radius = 420, avalanche_damage = 480, avalanche_range = 560, bury_duration = 2, ally_resist = 0.16, ally_chakra = 10, arm_interval = 2.6, arm_damage = 75, arm_push = 400, arm_root = 0.6, arm_reach = 130, arm_speed = 1700, tomb_range = 1.25, combo_rest = 60 },
            [2] = { description = "Trois ennemis marqués, des coups plus lourds, un temple plus durable.", chakra_cost = 725, cooldown = 175, stand_duration = 22, obelisk_hp = 560, obelisk_time = 4, bubble_radius = 320, zone_radius = 1525, king_range = 2250, target_cap = 1500, king_damage = 295, king_radius = 250, king_delay = 1, king_wave = 0.35, king_wave_radius = 435, king_interval = 1.5, king_speed = 385, king_push = 300, sweep_damage = 205, sweep_push = 550, sweep_cooldown = 6.75, sweep_arc = 185, sweep_width = 265, sweep_delay = 0.55, mark_duration = 11, mark_max = 3, lance_count = 1, lance_damage = 92, lance_interval = 1.9, lance_radius = 113, lance_delay = 0.6, storm_damage = 21, storm_interval = 1, storm_radius = 1230, storm_slow = 0.25, sun_damage = 800, sun_speed = 320, sun_radius = 435, avalanche_damage = 560, avalanche_range = 590, bury_duration = 2.1, ally_resist = 0.18, ally_chakra = 12, arm_interval = 2.5, arm_damage = 85, arm_push = 430, arm_root = 0.6, arm_reach = 130, arm_speed = 1700, tomb_range = 1.25, combo_rest = 60 },
            [3] = { description = "L'ombre du poing poursuit plus vite ; vos alliés sont mieux protégés.", chakra_cost = 750, cooldown = 170, stand_duration = 24, obelisk_hp = 620, obelisk_time = 4, bubble_radius = 320, zone_radius = 1550, king_range = 2300, target_cap = 1750, king_damage = 330, king_radius = 260, king_delay = 0.95, king_wave = 0.4, king_wave_radius = 450, king_interval = 1.4, king_speed = 410, king_push = 320, sweep_damage = 230, sweep_push = 580, sweep_cooldown = 6.5, sweep_arc = 190, sweep_width = 270, sweep_delay = 0.55, mark_duration = 12, mark_max = 3, lance_count = 1, lance_damage = 104, lance_interval = 1.8, lance_radius = 116, lance_delay = 0.6, storm_damage = 24, storm_interval = 1, storm_radius = 1230, storm_slow = 0.3, sun_damage = 900, sun_speed = 340, sun_radius = 450, avalanche_damage = 640, avalanche_range = 620, bury_duration = 2.2, ally_resist = 0.2, ally_chakra = 14, arm_interval = 2.4, arm_damage = 95, arm_push = 460, arm_root = 0.6, arm_reach = 130, arm_speed = 1700, tomb_range = 1.25, combo_rest = 60 },
            [4] = { description = "Quatre ennemis marqués ; le soleil final brûle davantage.", chakra_cost = 775, cooldown = 165, stand_duration = 26, obelisk_hp = 690, obelisk_time = 4, bubble_radius = 320, zone_radius = 1575, king_range = 2350, target_cap = 2000, king_damage = 370, king_radius = 270, king_delay = 0.95, king_wave = 0.4, king_wave_radius = 465, king_interval = 1.3, king_speed = 435, king_push = 340, sweep_damage = 260, sweep_push = 610, sweep_cooldown = 6.25, sweep_arc = 200, sweep_width = 280, sweep_delay = 0.55, mark_duration = 13, mark_max = 4, lance_count = 1, lance_damage = 117, lance_interval = 1.7, lance_radius = 118, lance_delay = 0.6, storm_damage = 27, storm_interval = 1, storm_radius = 1230, storm_slow = 0.3, sun_damage = 1000, sun_speed = 360, sun_radius = 465, avalanche_damage = 730, avalanche_range = 650, bury_duration = 2.3, ally_resist = 0.22, ally_chakra = 16, arm_interval = 2.3, arm_damage = 108, arm_push = 490, arm_root = 0.6, arm_reach = 130, arm_speed = 1700, tomb_range = 1.25, combo_rest = 60 },
            [5] = { description = "Maîtrise de la Pyramide du Roi : tout ce qui touche ce sable vous appartient. L'or répond à l'or.", chakra_cost = 800, cooldown = 160, stand_duration = 28, obelisk_hp = 760, obelisk_time = 4, bubble_radius = 320, zone_radius = 1600, king_range = 2400, target_cap = 2300, king_damage = 410, king_radius = 280, king_delay = 0.9, king_wave = 0.45, king_wave_radius = 480, king_interval = 1.2, king_speed = 460, king_push = 360, sweep_damage = 290, sweep_push = 640, sweep_cooldown = 6, sweep_arc = 210, sweep_width = 290, sweep_delay = 0.55, mark_duration = 14, mark_max = 4, lance_count = 1, lance_damage = 130, lance_interval = 1.6, lance_radius = 120, lance_delay = 0.6, storm_damage = 30, storm_interval = 1, storm_radius = 1230, storm_slow = 0.35, sun_damage = 1100, sun_speed = 380, sun_radius = 480, avalanche_damage = 820, avalanche_range = 680, bury_duration = 2.5, ally_resist = 0.25, ally_chakra = 18, arm_interval = 2.2, arm_damage = 120, arm_push = 520, arm_root = 0.6, arm_reach = 130, arm_speed = 1700, tomb_range = 1.25, combo_rest = 60 },
        }
    }
}

ARK_KEKKEI_GENKAI_TREES["Meiton"] = {

    ["meiton_bouclier"] = {
        name = "Meiton : Bouclier de Chakra Noir",
        rank = "E",
        prereq_grade = "genin",
        prereq_jutsu = nil,
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/meiton_bouclier",

        levels = {
            [1] = { description = "Génère un bouclier de chakra obscur protégeant de toutes les techniques.\n[PvP] Absorbe jusqu'à 150 dégâts. La protection ne vaut QUE dans le dôme : en sortir la rompt.", chakra_cost = 40, shield_hp = 150, duration = 6,  cooldown = 25, shield_radius = 400 },
            [2] = { description = "Bouclier plus dense et résistant.\n[PvP] Absorbe jusqu'à 220 dégâts.", chakra_cost = 50, shield_hp = 220, duration = 7,  cooldown = 24, shield_radius = 450 },
            [3] = { description = "Protection de chakra renforcée.\n[PvP] Absorbe jusqu'à 320 dégâts, durée accrue.", chakra_cost = 60, shield_hp = 320, duration = 8,  cooldown = 22, shield_radius = 500 },
            [4] = { description = "Rempart obscur quasi indestructible.\n[PvP] Absorbe jusqu'à 450 dégâts.", chakra_cost = 75, shield_hp = 450, duration = 9,  cooldown = 20, shield_radius = 550 },
            [5] = { description = "Maîtrise du Bouclier de Chakra Noir.\n[PvP] Absorbe jusqu'à 650 dégâts — protection maximale.", chakra_cost = 90, shield_hp = 650, duration = 10, cooldown = 18, shield_radius = 600 },
        }
    },

    ["meiton_aspiration"] = {
        name = "Meiton : Aspiration",
        rank = "D",
        prereq_grade = "chunin",
        prereq_jutsu = "meiton_bouclier",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/meiton_aspiration",

        levels = {
            [1] = { description = "Aspire directement le chakra d'une cible proche.\n[PvP] Drain : 60 chakra. Portée : 600 unités.", chakra_cost = 40, drain_amount = 60, range = 600, cooldown = 15 },
            [2] = { description = "Aspiration plus efficace.\n[PvP] Drain : 100 chakra. Portée : 700 unités.", chakra_cost = 50, drain_amount = 100, range = 700, cooldown = 14 },
            [3] = { description = "Maîtrise intermédiaire de l'Aspiration.\n[PvP] Drain : 160 chakra. Portée : 800 unités.", chakra_cost = 60, drain_amount = 160, range = 800, cooldown = 13 },
            [4] = { description = "Drain de chakra massif.\n[PvP] Drain : 240 chakra. Portée : 900 unités.", chakra_cost = 75, drain_amount = 240, range = 900, cooldown = 12 },
            [5] = { description = "Maîtrise totale de l'Aspiration Meiton.\n[PvP] Drain : 350 chakra. Portée maximale : 1000 unités.", chakra_cost = 90, drain_amount = 350, range = 1000, cooldown = 10 },
        }
    },

    ["meiton_vague"] = {
        name = "Meiton : Vague de Chakra Obscur",
        rank = "C",
        prereq_grade = "kakunin",
        prereq_jutsu = "meiton_aspiration",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/meiton_vague",

        levels = {
            [1] = { description = "Déchaîne une grande vague de chakra obscur vers l'avant.\n[PvP] Repousse, endommage et draine le chakra des ennemis.", chakra_cost = 70, damage = 100, push_force = 600, duration = 2.5, speed = 1000, cooldown = 20 },
            [2] = { description = "Vague plus large et dévastatrice.\n[PvP] Dégâts et force de poussée augmentés.", chakra_cost = 85, damage = 160, push_force = 750, duration = 2.7, speed = 1050, cooldown = 19 },
            [3] = { description = "Déferlante de chakra noir inarrêtable.\n[PvP] Vitesse et puissance accrues.", chakra_cost = 100, damage = 250, push_force = 900, duration = 3.0, speed = 1100, cooldown = 17 },
            [4] = { description = "Tsunami de chakra obscur balayant tout.\n[PvP] Repousse violemment les adversaires.", chakra_cost = 115, damage = 350, push_force = 1050, duration = 3.2, speed = 1150, cooldown = 15 },
            [5] = { description = "Maîtrise de la Vague de Chakra Obscur.\n[PvP] Dégâts maximaux et poussée dévastatrice.", chakra_cost = 130, damage = 450, push_force = 1200, duration = 3.5, speed = 1200, cooldown = 13 },
        }
    },

    ["meiton_capture"] = {
        name = "Meiton : Capture — Renvoi des Ténèbres",
        rank = "B",
        prereq_grade = "tokubetsu_jonin",
        prereq_jutsu = "meiton_vague",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/meiton_capture",
        -- report staff 22/12 (Kanban absent) : « on ne peut plus équilibrer cette technique dans le panel ». Le délai pour
        -- relancer la technique volée était 15 s en dur (sv_damage.lua) : réglable au panel, même valeur par défaut.
        eq_libelles = { duration = "Durée de la posture de capture (sec)", fenetre_vol = "Délai pour relancer la technique volée (sec)" },
        eq_bornes = { fenetre_vol = { 3, 60, 1 } },

        levels = {
            [1] = { description = "Entre en posture de capture (4s). La prochaine technique reçue est annulée et volée.\n[PvP] Relancez-la dans les 15s, à son coût en chakra (ni Kekkei Genkai, ni sub-jutsu, ni technique d'un grade supérieur au vôtre).", chakra_cost = 80, duration = 4, cooldown = 40, fenetre_vol = 15 },
            [2] = { description = "Posture de capture plus longue.\n[PvP] Fenêtre étendue : 4.5s.", chakra_cost = 90, duration = 4.5, cooldown = 38, fenetre_vol = 15 },
            [3] = { description = "Posture de capture prolongée.\n[PvP] Fenêtre : 5s. Récupération plus courte.", chakra_cost = 100, duration = 5, cooldown = 35, fenetre_vol = 15 },
            [4] = { description = "Capture rapide.\n[PvP] Fenêtre : 5.5s. Récupération plus courte.", chakra_cost = 115, duration = 5.5, cooldown = 32, fenetre_vol = 15 },
            [5] = { description = "Maîtrise de la Capture.\n[PvP] 6s de posture : la technique captée est volée, à relancer dans les 15s.", chakra_cost = 130, duration = 6, cooldown = 28, fenetre_vol = 15 },
        }
    },

    ["meiton_eclipse"] = {
        name = "Meiton : Éclipse de Ténèbres",
        rank = "S",
        prereq_grade = "jonin",
        prereq_jutsu = "meiton_capture",
        max_level = 5,
        skill_point_cost = 2,
        icon = "ark_kg_hd/meiton_eclipse",

        levels = {
            [1] = { description = "Déclenche une éclipse de ténèbres absolues.\n[PvP] Draine 60% du chakra de tous dans la zone, inflige des dégâts et propulse les ennemis. Restaure le chakra du lanceur.", chakra_cost = 250, radius = 800,  damage = 180, bump_force = 500, cooldown = 120 },
            [2] = { description = "Éclipse plus étendue.\n[PvP] Rayon agrandi : 900u.", chakra_cost = 300, radius = 900,  damage = 240, bump_force = 560, cooldown = 115 },
            [3] = { description = "L'obscurité dévore le chakra de la zone entière.\n[PvP] Rayon : 1000u.", chakra_cost = 350, radius = 1000, damage = 310, bump_force = 620, cooldown = 110 },
            [4] = { description = "Éclipse quasi totale du champ de bataille.\n[PvP] Rayon : 1100u.", chakra_cost = 400, radius = 1100, damage = 390, bump_force = 700, cooldown = 105 },
            [5] = { description = "Maîtrise de l'Éclipse : aucun chakra ne subsiste dans la zone.\n[PvP] Rayon maximal 1200u — domination absolue.", chakra_cost = 450, radius = 1200, damage = 480, bump_force = 800, cooldown = 100 },
        }
    },
}

ARK_KEKKEI_GENKAI_TREES["Deiton"] = {

    ["deiton_boule"] = {
        name = "Deiton : Crachat de Boue",
        rank = "E",
        prereq_grade = "genin",
        prereq_jutsu = nil,
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/deiton_boule",

        levels = {
            [1] = { description = "L'utilisateur lance une boule de boue causant des dégâts, ralentissant l'ennemi et gênant la vue du joueur touché.\n[PvP] Dégâts AoE + ralentissement + splash visuel.", chakra_cost = 396, damage = 113, radius = 200, slow = 0.9, slow_duration = 3, time_boue = 5, cooldown = 50 },
            [2] = { description = "Crachat de boue plus dense et visqueux.\n[PvP] Dégâts augmentés, chakra réduit.", chakra_cost = 346, damage = 127, radius = 200, slow = 0.88, slow_duration = 3, time_boue = 5, cooldown = 50 },
            [3] = { description = "Projectile de boue épais éclaboussant violemment.\n[PvP] Dégâts et ralentissement améliorés.", chakra_cost = 297, damage = 141, radius = 200, slow = 0.85, slow_duration = 4, time_boue = 5, cooldown = 50 },
            [4] = { description = "Crachat de boue lourd impossible à esquiver.\n[PvP] Fort ralentissement et splash prolongé.", chakra_cost = 248, damage = 165, radius = 200, slow = 0.82, slow_duration = 4, time_boue = 6, cooldown = 50 },
            [5] = { description = "Maîtrise du Crachat de Boue.\n[PvP] Dégâts maximaux, splash visuel dévastateur.", chakra_cost = 198, damage = 188, radius = 200, slow = 0.80, slow_duration = 5, time_boue = 6, cooldown = 50 },
        }
    },

    ["deiton_flaque"] = {
        name = "Deiton : Sables Mouvants Boueux",
        rank = "D",
        prereq_grade = "chunin",
        prereq_jutsu = "deiton_boule",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/deiton_flaque",

        levels = {
            [1] = { description = "Crée une zone de sables mouvants qui ralentit et blesse les ennemis.\n[PvP] Zone AoE — dégâts par tick + ralentissement 40%.", chakra_cost = 396, damage = 113, radius = 200, slow = 0.6, tick = 0.5, duration = 5, cooldown = 50 },
            [2] = { description = "Sables mouvants plus denses et dangereux.\n[PvP] Dégâts et zone accrus, ralentissement 50%.",                                  chakra_cost = 347, damage = 127, radius = 210, slow = 0.5, tick = 0.5, duration = 5, cooldown = 45 },
            [3] = { description = "Bourbier profond engloutissant les adversaires.\n[PvP] Dégâts élevés et ralentissement 60%.",                                  chakra_cost = 297, damage = 141, radius = 220, slow = 0.4, tick = 0.5, duration = 5, cooldown = 40 },
            [4] = { description = "Marécage de sable instable et mortel.\n[PvP] Zone étendue, dégâts massifs, ralentissement 70%.",                               chakra_cost = 248, damage = 164, radius = 230, slow = 0.3, tick = 0.5, duration = 5, cooldown = 35 },
            [5] = { description = "Maîtrise des Sables Mouvants Boueux.\n[PvP] Zone maximale, ralentissement quasi total (80%).",                                 chakra_cost = 198, damage = 188, radius = 250, slow = 0.2, tick = 0.5, duration = 5, cooldown = 30 },
        }
    },

    ["deiton_armure"] = {
        name = "Deiton : Armure de Boue",
        rank = "C",
        prereq_grade = "kakunin",
        prereq_jutsu = "deiton_flaque",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/deiton_armure",

        levels = {
            [1] = { description = "Enveloppe le corps d'une couche de boue durcie protectrice.\n[PvP] Réduit les dégâts reçus de 20% pendant la durée.", chakra_cost = 60, resistance = 0.20, duration = 8,  cooldown = 30 },
            [2] = { description = "Armure de boue plus épaisse et solide.\n[PvP] Résistance 25%.", chakra_cost = 70, resistance = 0.25, duration = 9,  cooldown = 28 },
            [3] = { description = "Protection de terre et boue renforcée.\n[PvP] Résistance 30%, durée accrue.", chakra_cost = 80, resistance = 0.30, duration = 11, cooldown = 26 },
            [4] = { description = "Gangue de boue dense quasi indestructible.\n[PvP] Résistance 38%.", chakra_cost = 90, resistance = 0.38, duration = 13, cooldown = 23 },
            [5] = { description = "Maîtrise de l'Armure de Boue.\n[PvP] Résistance maximale 45% — protection absolue.", chakra_cost = 105, resistance = 0.45, duration = 15, cooldown = 20 },
        }
    },

    ["deiton_dragon_terre"] = {
        name = "Deiton : Dragon de Boue",
        rank = "B",
        prereq_grade = "tokubetsu_jonin",
        prereq_jutsu = "deiton_armure",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/deiton_dragon_terre",

        levels = {
            [1] = { description = "Lance un énorme projectile de boue à grande vitesse.\n[PvP] Explosion AoE — dégâts + ralentissement + souillure.", chakra_cost = 200, damage = 200, radius = 300, slow = 0.75, slow_duration = 3, time_boue = 5, cooldown = 40 },
            [2] = { description = "Projectile plus dense et destructeur.\n[PvP] Dégâts et zone accrus.",                                              chakra_cost = 220, damage = 240, radius = 320, slow = 0.7,  slow_duration = 3.5, time_boue = 5, cooldown = 37 },
            [3] = { description = "Boule de boue titanesque.\n[PvP] Impact dévastateur sur large zone.",                                               chakra_cost = 240, damage = 280, radius = 340, slow = 0.65, slow_duration = 4, time_boue = 6, cooldown = 34 },
            [4] = { description = "Masse de boue compressée à haute vélocité.\n[PvP] Dégâts massifs + slow puissant.",                                 chakra_cost = 260, damage = 320, radius = 360, slow = 0.6,  slow_duration = 4.5, time_boue = 6, cooldown = 30 },
            [5] = { description = "Maîtrise du Projectile de Boue.\n[PvP] Destruction totale — zone immense.",                                         chakra_cost = 280, damage = 370, radius = 400, slow = 0.55, slow_duration = 5, time_boue = 7, cooldown = 25 },
        }
    },

    ["deiton_dragon"] = {
        name = "Deiton : Loups de Boue",
        rank = "S",
        prereq_grade = "jonin",
        prereq_jutsu = "deiton_dragon_terre",
        max_level = 5,
        skill_point_cost = 2,
        icon = "ark_kg_hd/deiton_dragon",

        levels = {
            [1] = { description = "L'utilisateur génère une flaque au sol et crée 3 loups de boue qui traquent automatiquement l'ennemi visé.\n[PvP] Dégâts + ralentissement à l'explosion de chaque loup.", chakra_cost = 396, damage = 100, slow = 0.8, slow_duration = 1, wolf_speed = 600, range = 1000, aim_tolerance_meters = 2.4, cooldown = 100 },
            [2] = { description = "Loups plus rapides et plus résistants.\n[PvP] Vitesse des loups augmentée, chakra réduit.", chakra_cost = 347, damage = 110, slow = 0.78, slow_duration = 1.5, wolf_speed = 650, range = 1000, aim_tolerance_meters = 2.4, cooldown = 90 },
            [3] = { description = "Meute de boue imposante infligeant des dégâts lourds.\n[PvP] Dégâts et ralentissement accrus.", chakra_cost = 297, damage = 120, slow = 0.75, slow_duration = 2, wolf_speed = 700, range = 1000, aim_tolerance_meters = 2.4, cooldown = 75 },
            [4] = { description = "Loups de boue dévastateurs quasi inévitables.\n[PvP] Vitesse et puissance maximales.", chakra_cost = 248, damage = 140, slow = 0.72, slow_duration = 2, wolf_speed = 750, range = 1000, aim_tolerance_meters = 2.4, cooldown = 60 },
            [5] = { description = "Maîtrise ultime : Meute de Boue Suprême.\n[PvP] Loups extrêmement rapides — destruction totale.", chakra_cost = 198, damage = 150, slow = 0.70, slow_duration = 2.5, wolf_speed = 800, range = 1000, aim_tolerance_meters = 2.4, cooldown = 50 },
        }
    },
}

ARK_KEKKEI_GENKAI_TREES["Hyoton"] = {

    ["hyoton_petit_dragon"] = {
        name = "Hyoton : Rempart de Glace",
        rank = "E",
        prereq_grade = "genin",
        prereq_jutsu = nil,
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/hyoton_petit_dragon",

        -- hit_radius : distance pique -> victime sous laquelle elle est touchee (u).
        -- bump_lift : part verticale de la projection (0 = a plat). bump_cooldown : une
        -- victime n'est projetee qu'une fois par intervalle, quelle que soit la pique.
        levels = {
            [1] = { description = "Fait surgir un éventail de piques de glace vers la cible visée.\n[PvP] Les victimes touchées sont projetées en arrière.", chakra_cost = 60, damage = 60,  spike_count = 5, range = 500, bump_force = 400, hit_radius = 120, bump_lift = 0.6, bump_cooldown = 0.4, line_count = 3, spread_angle = 25, cooldown = 22 },
            [2] = { description = "Rempart plus large et percutant.\n[PvP] Plus de piques, dégâts augmentés.", chakra_cost = 70, damage = 70,  spike_count = 6, range = 550, bump_force = 440, hit_radius = 120, bump_lift = 0.6, bump_cooldown = 0.4, line_count = 3, spread_angle = 28, cooldown = 24 },
            [3] = { description = "Mur de glace dévastateur en éventail.\n[PvP] Piques massifs à projections puissantes.", chakra_cost = 80, damage = 80,  spike_count = 7, range = 600, bump_force = 480, hit_radius = 120, bump_lift = 0.6, bump_cooldown = 0.4, line_count = 5, spread_angle = 32, cooldown = 26 },
            [4] = { description = "Avalanche de piques infranchissable.\n[PvP] Dégâts importants et bump violent.", chakra_cost = 90, damage = 90, spike_count = 8, range = 650, bump_force = 520, hit_radius = 120, bump_lift = 0.6, bump_cooldown = 0.4, line_count = 5, spread_angle = 36, cooldown = 28 },
            [5] = { description = "Maîtrise du Rempart de Glace.\n[PvP] Tempête de piques — aucun ennemi ne passe.", chakra_cost = 100, damage = 100, spike_count = 9, range = 700, bump_force = 560, hit_radius = 120, bump_lift = 0.6, bump_cooldown = 0.4, line_count = 7, spread_angle = 40, cooldown = 30  },
        }
    },

    ["hyoton_glisse"] = {
        name = "Hyoton : Course de Glace",
        rank = "D",
        prereq_grade = "chunin",
        prereq_jutsu = "hyoton_petit_dragon",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/hyoton_glisse",

        -- speed_mult est un MULTIPLICATEUR de vitesse (1.1 = +10 %), comme partout
        -- ailleurs : ecrit 0.1 (« +10 % »), il ralentissait le joueur a 10 %.
        levels = {
            [1] = { description = "Le lanceur glisse sur une couche de glace à haute vitesse.", chakra_cost = 40, speed_mult = 1.1, duration = 5,  cooldown = 25 },
            [2] = { description = "Vitesse accrue, glissade plus fluide.", chakra_cost = 45, speed_mult = 1.2, duration = 6, cooldown = 26 },
            [3] = { description = "Course sur glace accélérée.", chakra_cost = 50, speed_mult = 1.3, duration = 7,   cooldown = 27 },
            [4] = { description = "Glissade très rapide.", chakra_cost = 55, speed_mult = 1.4, duration = 8, cooldown = 28 },
            [5] = { description = "Glissade maîtrisée.", chakra_cost = 60, speed_mult = 1.5, duration = 9,   cooldown = 29 },
            [6] = { description = "Boost drastique de vitesse.", chakra_cost = 65, speed_mult = 1.6, duration = 10, cooldown = 30 },
            [7] = { description = "Course sur glace quasi-instantanée.", chakra_cost = 70, speed_mult = 1.7, duration = 11, cooldown = 31 },
            [8] = { description = "Glissade inarrêtable.", chakra_cost = 75, speed_mult = 1.8, duration = 12, cooldown = 32 },
            [9] = { description = "Vitesse terrifiante.", chakra_cost = 80, speed_mult = 1.9, duration = 13, cooldown = 33 },
            [10] = { description = "Maîtrise parfaite de la Course de Glace.", chakra_cost = 85, speed_mult = 2.2, duration = 15, cooldown = 35 },
        }
    },

    ["hyoton_patinoire"] = {
        name = "Hyoton : Patinoire de l'Oubli",
        rank = "C",
        prereq_grade = "kakunin",
        prereq_jutsu = "hyoton_glisse",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/hyoton_patinoire",

        -- slow_percent : part de vitesse RETIREE dans la zone (0.7 = -70 %, la victime
        -- avance a 30 %), comme le Dragon de Glace juste en dessous.
        -- radius et duration sont ceux APPLIQUES (27/11/2026) : le handler les multipliait
        -- par 0.6 et 1.5, le panel affichait donc 550 u pour une zone de 330 u. Les valeurs
        -- ci-dessous sont les anciennes, multipliees une fois pour toutes : rien ne change.
        -- glisse_friction : frottement au sol dans la zone (1 = normal, 0.1 = patinoire).
        -- zone_count / spread_radius : nombre max de plaques, semees jusqu'a cette distance
        -- du point vise. tick_interval : cadence des degats (damage par tic).
        levels = {
            [1] = { description = "Crée une zone de glace qui fait glisser les ennemis et les stun une fois.\n[PvP] Stun 1.5s à l'entrée, glissade forcée dans la zone.", chakra_cost = 150, radius = 210, stun_duration = 1.5, slow_percent = 0.7, glisse_friction = 0.1, zone_count = 10, spread_radius = 1000, tick_interval = 0.3, duration = 9,  damage = 6, cooldown = 46 },
            [2] = { description = "Patinoire plus large et stun prolongé.\n[PvP] Stun 2s.", chakra_cost = 175, radius = 240, stun_duration = 2.0, slow_percent = 0.7, glisse_friction = 0.1, zone_count = 10, spread_radius = 1000, tick_interval = 0.3, duration = 10.5,  damage = 7, cooldown = 47 },
            [3] = { description = "Zone de glace étendue et glissade puissante.\n[PvP] Stun 2.5s.", chakra_cost = 200, radius = 270, stun_duration = 2.5, slow_percent = 0.7, glisse_friction = 0.1, zone_count = 10, spread_radius = 1000, tick_interval = 0.3, duration = 12,  damage = 8, cooldown = 48 },
            [4] = { description = "Forteresse de glace — toute présence est piégée.\n[PvP] Stun 3s. Rayon imposant.", chakra_cost = 225, radius = 300, stun_duration = 3.0, slow_percent = 0.7, glisse_friction = 0.1, zone_count = 10, spread_radius = 1000, tick_interval = 0.3, duration = 13.5,  damage = 9, cooldown = 49 },
            [5] = { description = "Maîtrise de la Patinoire.\n[PvP] Stun maximal 3.5s — glissade absolue sur 330u.", chakra_cost = 250, radius = 330, stun_duration = 3.5, slow_percent = 0.7, glisse_friction = 0.1, zone_count = 10, spread_radius = 1000, tick_interval = 0.3, duration = 15, damage = 10, cooldown = 50 },
        }
    },

    ["hyoton_dragon"] = {
        name = "Hyoton : Dragon de Glace",
        rank = "B",
        prereq_grade = "tokubetsu_jonin",
        prereq_jutsu = "hyoton_patinoire",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/hyoton_dragon",

        -- slow_percent : part de vitesse retiree aux victimes du souffle (0.45 = -45 %),
        -- posee avec l'etourdissement et tenue slow_duration secondes apres lui.
        levels = {
            [1] = { description = "Invoque un dragon de glace colossal qui souffle du givre sur les ennemis.\n[PvP] Dégâts par tick dans un cône + ralentissement glacé.", chakra_cost = 180, tick_damage = 22, radius = 600, duration = 10, tick_interval = 0.4, slow_percent = 0.45, slow_duration = 2, stun_time = 3.5, cooldown = 60 },
            [2] = { description = "Dragon plus imposant, souffle plus dense.\n[PvP] Dégâts par tick augmentés.", chakra_cost = 220, tick_damage = 32, radius = 650, duration = 11, tick_interval = 0.4, slow_percent = 0.50, slow_duration = 2, stun_time = 3.5, cooldown = 70 },
            [3] = { description = "Blizzard conal dévastateur.\n[PvP] Portée et puissance accrues.", chakra_cost = 265, tick_damage = 45, radius = 700, duration = 12, tick_interval = 0.4, slow_percent = 0.55, slow_duration = 2, stun_time = 3.5, cooldown = 80 },
            [4] = { description = "Dragon de glace quasi indestructible.\n[PvP] Dégâts et durée dévastateurs.", chakra_cost = 315, tick_damage = 60, radius = 750, duration = 13, tick_interval = 0.4, slow_percent = 0.60, slow_duration = 2, stun_time = 3.5, cooldown = 90 },
            [5] = { description = "Maîtrise du Dragon de Glace.\n[PvP] Destruction totale — givre absolu.", chakra_cost = 370, tick_damage = 78, radius = 800, duration = 15, tick_interval = 0.4, slow_percent = 0.65, slow_duration = 2, stun_time = 3.5, cooldown = 100 },
        }
    },

    ["hyoton_arene"] = {
        name = "Hyoton : Arène Miroir",
        rank = "S",
        prereq_grade = "jonin",
        prereq_jutsu = "hyoton_dragon",
        max_level = 5,
        skill_point_cost = 2,
        icon = "ark_kg_hd/hyoton_arene",

        levels = {
            [1] = { description = "Érige une arène de miroirs de glace emprisonnant les ennemis.\n[PvP] Dégâts par tick dans la zone + stun final à l'expiration.", chakra_cost = 220, damage_tick = 21, radius = 700,  duration = 12,  tick_interval = 0.5, final_damage = 200, cooldown = 120 },
            [2] = { description = "Arène plus grande et dégâts accrus.\n[PvP] Rayon 800u.", chakra_cost = 270, damage_tick = 24, radius = 800,  duration = 12,  tick_interval = 0.5, final_damage = 220, cooldown = 115 },
            [3] = { description = "Prisme de glace titanesque.\n[PvP] Dégâts continus puissants + impact final dévastateur.", chakra_cost = 320, damage_tick = 27, radius = 900,  duration = 12, tick_interval = 0.5, final_damage = 260, cooldown = 110 },
            [4] = { description = "L'arène consume ses prisonniers de l'intérieur.\n[PvP] Rayon 1000u, dégâts maximaux.", chakra_cost = 370, damage_tick = 31, radius = 1000, duration = 12, tick_interval = 0.5, final_damage = 276, cooldown = 105 },
            [5] = { description = "Maîtrise de l'Arène Miroir.\n[PvP] Emprisonnement absolu — aucune échappatoire.", chakra_cost = 430, damage_tick = 37.5, radius = 1100, duration = 12, tick_interval = 0.5, final_damage = 336, cooldown = 100 },
        }
    },
}


ARK_KEKKEI_GENKAI_TREES["Bakuton"] = {

    ["bakuton_oiseaux"] = {
        name = "Bakuton : Oiseaux d'Argile",
        rank = "E",
        prereq_grade = "genin",
        prereq_jutsu = nil,
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/bakuton_oiseaux",

        levels = {
            [1] = { description = "Envoie 3 oiseaux d'argile explosifs vers l'avant.\n[PvP] Chaque oiseau explose à l'impact et inflige des dégâts.", chakra_cost = 50, damage = 60,  bird_count = 3, speed = 900,  explode_radius = 140, cooldown = 20 },
            [2] = { description = "Oiseaux plus puissants et rapides.\n[PvP] Dégâts d'explosion augmentés.", chakra_cost = 60, damage = 70,  bird_count = 3, speed = 1000, explode_radius = 155, cooldown = 22 },
            [3] = { description = "Nuée d'oiseaux dévastatrice.\n[PvP] Rayon d'explosion accru.", chakra_cost = 70, damage = 80,  bird_count = 3, speed = 1100, explode_radius = 170, cooldown = 24 },
            [4] = { description = "Cavalcade explosive incontrôlable.\n[PvP] Dégâts massifs par oiseau.", chakra_cost = 80, damage = 90, bird_count = 3, speed = 1150, explode_radius = 185, cooldown = 26 },
            [5] = { description = "Maîtrise des Oiseaux d'Argile.\n[PvP] Explosion maximale — 3 détonations dévastatrices.", chakra_cost = 90, damage = 100, bird_count = 3, speed = 1200, explode_radius = 200, cooldown = 28 },
        }
    },

    ["bakuton_araignee"] = {
        name = "Bakuton : Araignée d'Argile",
        rank = "D",
        prereq_grade = "chunin",
        prereq_jutsu = "bakuton_oiseaux",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/bakuton_araignee",

        levels = {
            [1] = { description = "Invoque 1 araignée qui traque la cible la plus proche de ton viseur ; explosion au contact.\n[PvP] Mode possession : lancer ACCROUPI — une araignée contrôlable (E = exploser), même cooldown.", chakra_cost = 55, spider_count = 1, max_range = 1200, damage = 200, chakra_drain = 5, move_speed = 300, explode_radius = 200, cooldown = 42 },
            [2] = { description = "Invoque 2 araignées traqueuses.\n[PvP] Mode possession : lancer accroupi.", chakra_cost = 65, spider_count = 2, max_range = 2200, damage = 225, chakra_drain = 5, move_speed = 360, explode_radius = 220, cooldown = 44 },
            [3] = { description = "Invoque 3 araignées traqueuses.\n[PvP] Dégâts et rayon accrus.", chakra_cost = 75, spider_count = 3, max_range = 3200, damage = 250 , chakra_drain = 6, move_speed = 420, explode_radius = 250, cooldown = 46 },
            [4] = { description = "Invoque 4 araignées traqueuses.\n[PvP] Explosion de grande zone.", chakra_cost = 88, spider_count = 4, max_range = 4200, damage = 275, chakra_drain = 6, move_speed = 480, explode_radius = 280, cooldown = 48 },
            [5] = { description = "Invoque 5 araignées traqueuses.\n[PvP] Nuée explosive maximale.", chakra_cost = 100, spider_count = 5, max_range = 5200, damage = 300, chakra_drain = 8, move_speed = 600, explode_radius = 250, cooldown = 50 },
        }
    },

    ["bakuton_golems"] = {
        name = "Bakuton : Golems d'Argile",
        rank = "C",
        prereq_grade = "kakunin",
        prereq_jutsu = "bakuton_araignee",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/bakuton_golems",

        levels = {
            [1] = { description = "Invoque 2 golems d'argile ailés auto-guidés.\n[PvP] Chaque golem fonce sur le plus proche ennemi et explose au contact.", chakra_cost = 150,  damage = 225, hp = 250, speed = 450, explode_radius = 220, cooldown = 32 },
            [2] = { description = "Golems plus rapides et explosifs.\n[PvP] Dégâts et rayon d'explosion augmentés.", chakra_cost = 175, damage = 250, hp = 300, speed = 500, explode_radius = 250, cooldown = 34 },
            [3] = { description = "Bombardiers d'argile dévastateurs.\n[PvP] Vitesse et explosion accrues.", chakra_cost = 200, damage = 275, hp = 350, speed = 560, explode_radius = 280, cooldown = 36 },
            [4] = { description = "Bombes vivantes quasi impossibles à éviter.\n[PvP] Dégâts massifs par golem.", chakra_cost = 225, damage = 300, hp = 400, speed = 620, explode_radius = 310, cooldown = 38 },
            [5] = { description = "Maîtrise des Golems d'Argile.\n[PvP] Deux kamikazes titanesques — destruction garantie.", chakra_cost = 250, damage = 350, hp = 500, speed = 680, explode_radius = 350, cooldown = 40 },
        }
    },

    ["bakuton_vol"] = {
        name = "Bakuton : Oiseau d'Argile Explosif",
        rank = "B",
        prereq_grade = "tokubetsu_jonin",
        prereq_jutsu = "bakuton_golems",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/bakuton_vol",

        levels = {

            [1] = { description = "Invoque un grand oiseau d'argile sur lequel vous pouvez voler.\n[PvP] Si l'oiseau touche le sol, explosion massive.", chakra_cost = 120, speed = 600, explode_damage = 475, explode_radius = 350, cooldown = 80, duration = 35 },
            [2] = { description = "Oiseau plus stable et plus rapide.\n[PvP] Explosion renforcée.", chakra_cost = 145, speed = 700, explode_damage = 500, explode_radius = 380, cooldown = 80, duration = 35 },
            [3] = { description = "Vol plus dur, explosion dévastatrice.\n[PvP] Rayon d'explosion accru.", chakra_cost = 170, speed = 800, explode_damage = 525, explode_radius = 420, cooldown = 80, duration = 35 },
            [4] = { description = "Grand oiseau quasi incontrôlable — explosion titanesque.\n[PvP] Dégâts d'explosion massifs.", chakra_cost = 200, speed = 900, explode_damage = 575, explode_radius = 460, cooldown = 80, duration = 35 },
            [5] = { description = "Maîtrise du Vol sur Grand Oiseau.\n[PvP] Bombe finale dévastatrice — explosion de zone majeure.", chakra_cost = 235, speed = 1000, explode_damage = 600, explode_radius = 500, cooldown = 80, duration = 35 },
        }
    },

    ["bakuton_argile"] = {
        name = "Bakuton : Destruction Finale",
        rank = "S",
        prereq_grade = "jonin",
        prereq_jutsu = "bakuton_vol",
        max_level = 5,
        skill_point_cost = 2,
        icon = "ark_kg_hd/bakuton_argile",

        levels = {
            [1] = { description = "Invoque la statue d'argile ultime qui explose en piliers dévastateurs.\n[PvP] Explosion massive dans toute la zone — dégâts extrêmes.", chakra_cost = 600, damage = 900, radius = 1200,  pilier_count = 4,  cooldown = 100 },
            [2] = { description = "Argile renforcée, piliers plus puissants.\n[PvP] Dégâts et piliers accrus.", chakra_cost = 625, damage = 1000, radius = 1300,  pilier_count = 5,  cooldown = 105 },
            [3] = { description = "Statue colossale — explosion de zone totale.\n[PvP] Piliers dévastateurs.", chakra_cost = 650, damage = 1100, radius = 1400,  pilier_count = 6,  cooldown = 110 },
            [4] = { description = "Argile finale ultime — destruction absolue.\n[PvP] Explosion de zone massive.", chakra_cost = 675, damage = 1200, radius = 1500, pilier_count = 8,  cooldown = 115 },
            [5] = { description = "Maîtrise de l'Argile Finale.\n[PvP] L'explosion ultime — rien ne survit.", chakra_cost = 700, damage = 1300, radius = 1600, pilier_count = 10, cooldown = 120 },
        }
    },
}

-- Yoton (arbre unique). Il a existe une SECONDE table Yoton plus haut dans ce
-- fichier qui ecrasait celle-ci : les jutsus de l'autre table devenaient
-- introuvables cote serveur (jutsu_not_found) et leur achat etait refuse ; a
-- l'epoque, le refus comptait meme comme exploit. Ne JAMAIS redeclarer cette
-- cle : pour ajouter une technique, l'ajouter DANS cette table.
ARK_KEKKEI_GENKAI_TREES["Yoton"] = {
    ["yoton_boule"] = {
        name = "Yoton : Boule de Lave",
        rank = "E",
        prereq_grade = "genin",
        prereq_jutsu = nil,
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/yoton_boule",

        levels = {
            [1] = { description = "Lance trois boules de lave qui explosent à l'impact.\n[PvP] Inflige des dégâts et laisse une flaque de lave au sol.", chakra_cost = 50, damage = 80, cooldown = 35, projectile_count = 3, projectile_speed = 1000, radius = 100, burn_damage = 8, burn_radius = 100, slow = 0.8, slow_duration = 4, puddle_duration = 4 },
            [2] = { description = "Boules de lave plus puissantes.\n[PvP] Dégâts d'impact et de brûlure augmentés.", chakra_cost = 55, damage = 90, cooldown = 32, projectile_count = 3, projectile_speed = 1100, radius = 110, burn_damage = 10, burn_radius = 110, slow = 0.75, slow_duration = 4.5, puddle_duration = 4.5 },
            [3] = { description = "Maîtrise intermédiaire des boules de lave.\n[PvP] Portée et dégâts de zone accrus.", chakra_cost = 60, damage = 100, cooldown = 28, projectile_count = 3, projectile_speed = 1200, radius = 120, burn_damage = 12, burn_radius = 120, slow = 0.7, slow_duration = 5, puddle_duration = 5 },
            [4] = { description = "Boules de lave dévastatrices.\n[PvP] Flaques persistantes et ralentissement renforcé.", chakra_cost = 65, damage = 110, cooldown = 25, projectile_count = 3, projectile_speed = 1300, radius = 130, burn_damage = 14, burn_radius = 130, slow = 0.65, slow_duration = 6, puddle_duration = 6 },
            [5] = { description = "Maîtrise totale des boules de Yoton.\n[PvP] Destruction volcanique maximale.", chakra_cost = 70, damage = 120, cooldown = 21, projectile_count = 3, projectile_speed = 1400, radius = 140, burn_damage = 16, burn_radius = 140, slow = 0.6, slow_duration = 6.5, puddle_duration = 6.5 },
        }
    },

    ["yoton_cendre"] = {
        name = "Yoton : Cendre Explosive",
        rank = "D",
        prereq_grade = "chunin",
        prereq_jutsu = "yoton_boule",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/yoton_cendre",

        levels = {
            [1] = { description = "Crée une zone de cendres brûlantes qui inflige des dégâts continus.\n[PvP] Zone de lave persistante avec brûlure.", chakra_cost = 60, damage = 50, cooldown = 35, range = 1000, zone_radius = 300, zone_duration = 8, burn_damage = 10, tick_rate = 0.8, slow = 0.6, slow_duration = 2 },
            [2] = { description = "Cendres plus denses et brûlantes.\n[PvP] Durée et dégâts de zone accrus.", chakra_cost = 65, damage = 55, cooldown = 32, range = 1100, zone_radius = 320, zone_duration = 9, burn_damage = 12, tick_rate = 0.8, slow = 0.55, slow_duration = 2 },
            [3] = { description = "Maîtrise intermédiaire des cendres explosives.\n[PvP] Zone plus large et plus dévastatrice.", chakra_cost = 70, damage = 60, cooldown = 28, range = 1200, zone_radius = 340, zone_duration = 10, burn_damage = 14, tick_rate = 0.8, slow = 0.5, slow_duration = 2.5 },
            [4] = { description = "Cendres volcaniques concentrées.\n[PvP] Brûlure intense et ralentissement sévère.", chakra_cost = 75, damage = 65, cooldown = 25, range = 1300, zone_radius = 360, zone_duration = 12, burn_damage = 16, tick_rate = 0.8, slow = 0.45, slow_duration = 2.5 },
            [5] = { description = "Maîtrise totale des cendres explosives.\n[PvP] Nuage volcanique ultime.", chakra_cost = 80, damage = 70, cooldown = 21, range = 1400, zone_radius = 380, zone_duration = 13, burn_damage = 18, tick_rate = 0.8, slow = 0.4, slow_duration = 3.5 },
        }
    },

    ["yoton_visage"] = {
        name = "Yoton : Visage de Lave",
        rank = "C",
        prereq_grade = "kakunin",
        prereq_jutsu = "yoton_cendre",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/yoton_visage",

        levels = {
            [1] = { description = "Enferme une cible dans une boule de caoutchouc de lave.\n[PvP] Piège un ennemi ou soigne un allié.", chakra_cost = 70, damage = 0, cooldown = 35, range = 800, duration = 4, heal_percent = 1, silence_after = 0.3, distance = 300, min_distance = 100, move_speed = 12 },
            [2] = { description = "Prison de lave renforcée.\n[PvP] Durée d'emprisonnement augmentée.", chakra_cost = 75, damage = 0, cooldown = 32, range = 900, duration = 4.5, heal_percent = 1.5, silence_after = 0.3, distance = 330, min_distance = 100, move_speed = 12 },
            [3] = { description = "Maîtrise intermédiaire du Visage de Lave.\n[PvP] Portée et soin alliés améliorés.", chakra_cost = 80, damage = 0, cooldown = 28, range = 1000, duration = 5, heal_percent = 2, silence_after = 0.3, distance = 360, min_distance = 100, move_speed = 12 },
            [4] = { description = "Prison volcanique avancée.\n[PvP] Emprisonnement prolongé et soins accrus.", chakra_cost = 85, damage = 0, cooldown = 25, range = 1100, duration = 6, heal_percent = 2.5, silence_after = 0.3, distance = 400, min_distance = 100, move_speed = 12 },
            [5] = { description = "Maîtrise totale du Visage de Lave.\n[PvP] Contrôle absolu sur la cible.", chakra_cost = 90, damage = 0, cooldown = 21, range = 1200, duration = 6.5, heal_percent = 3, silence_after = 0.3, distance = 420, min_distance = 100, move_speed = 12 },
        }
    },

    ["yoton_ruee"] = {
        name = "Yoton : Ruée Volcanique",
        rank = "B",
        prereq_grade = "tokubetsu_jonin",
        prereq_jutsu = "yoton_visage",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/yoton_ruee",

        levels = {
            [1] = { description = "Charge vers un ennemi et le projette dans les airs.\n[PvP] Dash dévastateur avec projection aérienne et stun.", chakra_cost = 80, damage = 80, cooldown = 35, dash_speed = 1500, stun_duration = 2 },
            [2] = { description = "Ruée volcanique renforcée.\n[PvP] Dégâts et durée du stun accrus.", chakra_cost = 90, damage = 95, cooldown = 32, dash_speed = 1600, stun_duration = 2.25 },
            [3] = { description = "Maîtrise intermédiaire de la Ruée Volcanique.\n[PvP] Impact dévastateur.", chakra_cost = 100, damage = 110, cooldown = 28, dash_speed = 1700, stun_duration = 2.5 },
            [4] = { description = "Ruée volcanique dévastatrice.\n[PvP] Combo aérien prolongé.", chakra_cost = 110, damage = 125, cooldown = 25, dash_speed = 1800, stun_duration = 3 },
            [5] = { description = "Maîtrise totale de la Ruée Volcanique.\n[PvP] Éruption de puissance pure.", chakra_cost = 120, damage = 140, cooldown = 21, dash_speed = 1900, stun_duration = 3.25 },
        }
    },

    ["yoton_golem"] = {
        name = "Yoton : Golem de Lave",
        rank = "S",
        prereq_grade = "jonin",
        prereq_jutsu = "yoton_ruee",
        max_level = 5,
        skill_point_cost = 2,
        icon = "ark_kg_hd/yoton_golem",

        levels = {
            [1] = { description = "Invoque un Golem de Lave qui se bat à votre place.\n[PvP] Transformation en golem — défense, regen et auto-attaque.", chakra_cost = 150, damage = 80, cooldown = 56, duration = 10, defense = 0.85, speed_boost = 1.2, hp_regen_percent = 8, golem_size_mult = 1.225, attack2_dmg_mult = 1.5, attack2_interval = 1.2, attack2_radius = 320, attack2_knockback = 800 },
            [2] = { description = "Golem de lave renforcé.\n[PvP] Durée et puissance d'attaque accrues.", chakra_cost = 170, damage = 90, cooldown = 60, duration = 12, defense = 0.82, speed_boost = 1.25, hp_regen_percent = 9, golem_size_mult = 1.275, attack2_dmg_mult = 1.5, attack2_interval = 1.2, attack2_radius = 320, attack2_knockback = 800 },
            [3] = { description = "Maîtrise intermédiaire du Golem de Lave.\n[PvP] Défense et régénération améliorées.", chakra_cost = 190, damage = 100, cooldown = 63, duration = 13, defense = 0.8, speed_boost = 1.3, hp_regen_percent = 10, golem_size_mult = 1.325, attack2_dmg_mult = 1.5, attack2_interval = 1.2, attack2_radius = 320, attack2_knockback = 800 },
            [4] = { description = "Golem de lave colossal.\n[PvP] Transformation ultime — dégâts massifs.", chakra_cost = 210, damage = 115, cooldown = 67, duration = 14, defense = 0.75, speed_boost = 1.35, hp_regen_percent = 11, golem_size_mult = 1.375, attack2_dmg_mult = 1.5, attack2_interval = 1.2, attack2_radius = 320, attack2_knockback = 800 },
            [5] = { description = "Maîtrise totale du Golem de Lave.\n[PvP] Le golem parfait — destruction absolue.", chakra_cost = 230, damage = 130, cooldown = 70, duration = 16, defense = 0.7, speed_boost = 1.4, hp_regen_percent = 12, golem_size_mult = 1.425, attack2_dmg_mult = 1.5, attack2_interval = 1.2, attack2_radius = 320, attack2_knockback = 800 },
        }
    },
}

ARK_KEKKEI_GENKAI_TREES["Shoton"] = {
    ["shoton_cristal"] = {
        name = "Shōton : Aiguille de Cristal",
        rank = "E",
        prereq_grade = "genin",
        prereq_jutsu = nil,
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/shoton_cristal",

        levels = {
            [1] = { description = "Lance une aiguille de cristal guidée qui stun l'ennemi.\n[PvP] Projectile à tête chercheuse avec stun court.", chakra_cost = 80, damage = 123, cooldown = 80, speed = 3000, stun_duration = 3, detect_radius = 200 },
            [2] = { description = "Aiguille plus puissante, stun prolongé.\n[PvP] Dégâts et durée de stun accrus.", chakra_cost = 60, damage = 153, cooldown = 70, speed = 3000, stun_duration = 5, detect_radius = 200 },
            [3] = { description = "Maîtrise de l'Aiguille de Cristal.\n[PvP] Stun dévastateur et dégâts massifs.", chakra_cost = 40, damage = 204, cooldown = 60, speed = 3000, stun_duration = 7, detect_radius = 200 },
        }
    },

    ["shoton_armure"] = {
        name = "Shōton : Armure de Cristal",
        rank = "D",
        prereq_grade = "chunin",
        prereq_jutsu = "shoton_cristal",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/shoton_armure",

        levels = {
            [1] = { description = "S'enveloppe d'une armure de cristal.\n[PvP] Regen HP + bleed offensif + dash (E, coûte 70 HP).", chakra_cost = 120, cooldown = 90, duration = 5, defense = 0.20, hp_regen = 10, bleed_damage = 10, bleed_ticks = 5, dash_range = 1000, dash_hp_cost = 70 },
            [2] = { description = "Armure renforcée.\n[PvP] Regen et bleed accrus, dash plus long.", chakra_cost = 100, cooldown = 80, duration = 7, defense = 0.25, hp_regen = 15, bleed_damage = 15, bleed_ticks = 5, dash_range = 1500, dash_hp_cost = 70 },
            [3] = { description = "Maîtrise de l'Armure de Cristal.\n[PvP] Forteresse cristalline avec dash dévastateur.", chakra_cost = 80, cooldown = 70, duration = 10, defense = 0.30, hp_regen = 20, bleed_damage = 20, bleed_ticks = 5, dash_range = 2000, dash_hp_cost = 70 },
        }
    },

    ["shoton_rockets"] = {
        name = "Shōton : Rockets de Cristal",
        rank = "C",
        prereq_grade = "kakunin",
        prereq_jutsu = "shoton_armure",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/shoton_rockets",

        levels = {
            [1] = { description = "Saute en l'air, tire 4 rockets de cristal puis plonge au sol.\n[PvP] Rockets AoE + impact au sol avec stun.", chakra_cost = 150, damage = 117, cooldown = 120, ground_damage = 150, ground_radius = 300, stun_duration = 0.5 },
            [2] = { description = "Rockets plus puissants.\n[PvP] Dégâts des rockets et AoE accrus.", chakra_cost = 120, damage = 146, cooldown = 110, ground_damage = 150, ground_radius = 300, stun_duration = 0.5 },
            [3] = { description = "Maîtrise des Rockets de Cristal.\n[PvP] Barrage aérien dévastateur.", chakra_cost = 90, damage = 195, cooldown = 100, ground_damage = 150, ground_radius = 300, stun_duration = 0.5 },
        }
    },

    ["shoton_spikes"] = {
        name = "Shōton : Pics de Cristal",
        rank = "B",
        prereq_grade = "tokubetsu_jonin",
        prereq_jutsu = "shoton_rockets",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/shoton_spikes",

        levels = {
            [1] = { description = "Fait jaillir 8 pics de cristal devant vous.\n[PvP] Ligne de pics qui infligent saignement + slow.", chakra_cost = 50, damage = 75, cooldown = 50, duration = 10, spike_count = 8, max_hits = 2, bleed_damage = 10, bleed_duration = 5, slow_mult = 0.8, slow_duration = 3 },
            [2] = { description = "Pics plus dévastateurs.\n[PvP] Cooldown réduit.", chakra_cost = 50, damage = 75, cooldown = 40, duration = 10, spike_count = 8, max_hits = 2, bleed_damage = 10, bleed_duration = 5, slow_mult = 0.8, slow_duration = 3 },
            [3] = { description = "Maîtrise des Pics de Cristal.\n[PvP] Zone de contrôle totale.", chakra_cost = 50, damage = 75, cooldown = 30, duration = 10, spike_count = 8, max_hits = 2, bleed_damage = 10, bleed_duration = 5, slow_mult = 0.8, slow_duration = 3 },
        }
    },

    ["shoton_dragon"] = {
        name = "Shōton : Dragon de Cristal",
        rank = "S",
        prereq_grade = "jonin",
        prereq_jutsu = "shoton_spikes",
        max_level = 5,
        skill_point_cost = 3,
        icon = "ark_kg_hd/shoton_dragon",

        levels = {
            [1] = { description = "Invoque un dragon de cristal montable.\n[PvP] Vol ZQSD, passagers, lancer comme projectile (E).", chakra_cost = 250, damage = 802, cooldown = 400, aoe_radius = 300, speed = 2000, ride_duration = 10 },
            [2] = { description = "Dragon plus puissant et vol prolongé.\n[PvP] Dégâts et durée accrus.", chakra_cost = 200, damage = 1002, cooldown = 300, aoe_radius = 350, speed = 2000, ride_duration = 15 },
            [3] = { description = "Maîtrise du Dragon de Cristal.\n[PvP] Vol prolongé, dégâts dévastateurs.", chakra_cost = 150, damage = 1336, cooldown = 200, aoe_radius = 400, speed = 2000, ride_duration = 20 },
        }
    },
}

ARK_KEKKEI_GENKAI_TREES["Kuton"] = {
    ["kuton_ph_1"] = {
        name = "Kūton : Petite Singularité",
        rank = "E",
        prereq_grade = "genin",
        prereq_jutsu = nil,
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/kuton_ph_1",
        levels = {
            [1] = {
                description = "Envoie une boule de vide. Impact joueur : dégâts + microvortex 5s (ralentissement 50% et marques du néant x2). Impact sol/mur : zone microvortex au sol 5s qui applique le même debuff au premier joueur qui marche dessus.",
                chakra_cost = 140,
                cooldown = 55,
                range = 3000,
                projectile_speed = 2350,
                projectile_life = 5,
                impact_damage = 222,
                ground_trigger_radius = 85,
                debuff_duration = 5.0,
                slow_factor = 0.5,
                marks_on_apply = 10,
                passive_marks_per_step = 20,
                target_dot_min = 0.86,
                homing_strength = 0.22,
            },
            [2] = {
                description = "Boule de vide améliorée : dégâts et vitesse en hausse.",
                chakra_cost = 155,
                cooldown = 53,
                range = 3100,
                projectile_speed = 2450,
                projectile_life = 5,
                impact_damage = 238,
                ground_trigger_radius = 90,
                debuff_duration = 5.0,
                slow_factor = 0.5,
                marks_on_apply = 20,
                passive_marks_per_step = 20,
                target_dot_min = 0.86,
                homing_strength = 0.22,
            },
            [3] = {
                description = "Petite Singularité renforcée : meilleure portée et impact plus brutal.",
                chakra_cost = 170,
                cooldown = 51,
                range = 3200,
                projectile_speed = 2550,
                projectile_life = 5,
                impact_damage = 264,
                ground_trigger_radius = 95,
                debuff_duration = 5.0,
                slow_factor = 0.5,
                marks_on_apply = 30,
                passive_marks_per_step = 20,
                target_dot_min = 0.86,
                homing_strength = 0.22,
            },
            [4] = {
                description = "La singularité devient plus stable et plus létale.",
                chakra_cost = 185,
                cooldown = 49,
                range = 3300,
                projectile_speed = 2650,
                projectile_life = 5,
                impact_damage = 279,
                ground_trigger_radius = 100,
                debuff_duration = 5.0,
                slow_factor = 0.5,
                marks_on_apply = 40,
                passive_marks_per_step = 20,
                target_dot_min = 0.86,
                homing_strength = 0.22,
            },
            [5] = {
                description = "Maîtrise de la Petite Singularité : impact maximal et contrôle du vide optimisé.",
                chakra_cost = 200,
                cooldown = 47,
                range = 3400,
                projectile_speed = 2750,
                projectile_life = 5,
                impact_damage = 300,
                ground_trigger_radius = 105,
                debuff_duration = 5.0,
                slow_factor = 0.5,
                marks_on_apply = 50,
                passive_marks_per_step = 20,
                target_dot_min = 0.86,
                homing_strength = 0.22,
            },
        }
    },

    ["kuton_ph_2"] = {
        name = "Kūton : Rayon du néant",
        rank = "B",
        prereq_grade = "tokubetsu_jonin",
        prereq_jutsu = "kuton_ph_4",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/kuton_ph_2",
        levels = {
            [1] = {
                description = "Laser violet depuis la main droite (viseur). Dégâts continus ; le chakra drainé sur la cible égale les PV perdus. Chaque salve applique une marque du néant.",
                chakra_cost = 22,
                cooldown = 52,
                duration = 3.5,
                tick_interval = 0.12,
                damage_per_tick = 12,
                range = 1250,
                beam_radius = 48,
                anim_tail_after_laser = 1,
                marks_per_tick = 2,
                mark_multiplier_when_micro_singularity = 2,
            },
            [2] = {
                description = "Laser violet depuis la main droite (viseur). Dégâts continus ; drain de chakra = PV retirés ; marques du néant.",
                chakra_cost = 24,
                cooldown = 50,
                duration = 3.5,
                tick_interval = 0.12,
                damage_per_tick = 14,
                range = 1280,
                beam_radius = 48,
                anim_tail_after_laser = 1,
                marks_per_tick = 2,
                mark_multiplier_when_micro_singularity = 2,
            },
            [3] = {
                description = "Laser violet depuis la main droite (viseur). Dégâts continus ; drain de chakra = PV retirés ; marques du néant.",
                chakra_cost = 26,
                cooldown = 48,
                duration = 4.0,
                tick_interval = 0.11,
                damage_per_tick = 16,
                range = 1320,
                beam_radius = 50,
                anim_tail_after_laser = 1,
                marks_per_tick = 2,
                mark_multiplier_when_micro_singularity = 2,
            },
            [4] = {
                description = "Laser violet depuis la main droite (viseur). Dégâts continus ; drain de chakra = PV retirés ; marques du néant.",
                chakra_cost = 28,
                cooldown = 46,
                duration = 4.0,
                tick_interval = 0.11,
                damage_per_tick = 18,
                range = 1360,
                beam_radius = 50,
                anim_tail_after_laser = 1,
                marks_per_tick = 3,
                mark_multiplier_when_micro_singularity = 2,
            },
            [5] = {
                description = "Laser violet depuis la main droite (viseur). Dégâts continus ; drain de chakra = PV retirés ; marques du néant.",
                chakra_cost = 30,
                cooldown = 44,
                duration = 5.0,
                tick_interval = 0.1,
                damage_per_tick = 20,
                range = 1400,
                beam_radius = 52,
                anim_tail_after_laser = 1,
                marks_per_tick = 3,
                mark_multiplier_when_micro_singularity = 2,
            },
        }
    },

    ["kuton_ph_3"] = {
        name = "Kūton : Portail du Vide",
        rank = "D",
        prereq_grade = "chunin",
        prereq_jutsu = "kuton_ph_1",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/kuton_ph_3",
        levels = {
            [1] = {
                description = "Pose un portail vectoriel à distance et un portail d'entrée devant soi. Les traversées conservent l'inertie, réalignée selon la direction du portail de sortie.",
                chakra_cost = 320,
                cooldown = 95,
                range = 1400,
                duration = 8.0,
                portal_radius = 72,
                entry_front_offset = 95,
                proj_pass_dmg_bonus = 1.0,
                proj_dmg_mult_max = 2.0,
                proj_boost_duration = 20,
            },
            [2] = {
                description = "Portail du vide plus stable : portée et durée améliorées.",
                chakra_cost = 360,
                cooldown = 92,
                range = 1500,
                duration = 8.5,
                portal_radius = 74,
                entry_front_offset = 95,
                proj_pass_dmg_bonus = 1.0,
                proj_dmg_mult_max = 2.0,
                proj_boost_duration = 20,
            },
            [3] = {
                description = "Le flux de vide est mieux canalisé, redirection plus permissive.",
                chakra_cost = 400,
                cooldown = 89,
                range = 1600,
                duration = 9.0,
                portal_radius = 76,
                entry_front_offset = 95,
                proj_pass_dmg_bonus = 1.0,
                proj_dmg_mult_max = 2.5,
                proj_boost_duration = 20,
            },
            [4] = {
                description = "Portail maître : ouverture plus large et durée renforcée.",
                chakra_cost = 440,
                cooldown = 86,
                range = 1700,
                duration = 9.5,
                portal_radius = 78,
                entry_front_offset = 100,
                proj_pass_dmg_bonus = 1.0,
                proj_dmg_mult_max = 2.5,
                proj_boost_duration = 20,
            },
            [5] = {
                description = "Maîtrise avancée du Portail du Vide.",
                chakra_cost = 480,
                cooldown = 82,
                range = 1800,
                duration = 10.0,
                portal_radius = 82,
                entry_front_offset = 100,
                proj_pass_dmg_bonus = 1.0,
                proj_dmg_mult_max = 3.0,
                proj_boost_duration = 20,
            },
        }
    },

    ["kuton_ph_4"] = {
        name = "Kūton : Fragmentation de la Réalité",
        rank = "C",
        prereq_grade = "kakunin",
        prereq_jutsu = "kuton_ph_3",
        max_level = 5,
        skill_point_cost = 5,
        icon = "ark_kg_hd/kuton_ph_4",
        levels = {
            [1] = {
                description = "Frappe l'espace et pose un champ de mines de vide : chaque fissure est un piège au sol ; marcher dessus applique un stun et fait disparaître la particule (plusieurs mines possibles). Après un court délai, fermeture brutale pour les victimes ayant piétiné au moins une mine pendant la fenêtre : marques consommées en implosions (1 / 20), debuff résistances, vortex.",
                chakra_cost = 550,
                cooldown = 180,
                range = 1200,
                fragment_count = 40,
                fragment_field_radius = 1500,
                fragment_radius = 260,
                mine_radius = 85,
                mine_visual_lifetime = 120,
                mine_tick_interval = 0.1,
                mine_vertical_tolerance = 96,
                crack_lifetime = 10,
                stun_time = 2.0,
                close_delay = 2.0,
                base_damage = 120,
                missing_hp_damage_scale = 380,
                marks_per_implosion = 20,
                mark_bonus_pct_before_implosion = 0.50,
                implosion_radius = 260,
                implosion_max_spread = 180,
                implosion_interval = 0.22,
                resistance_debuff = 0.22,
                resistance_debuff_duration = 10.0,
                attract_duration = 10.0,
                attract_radius = 300,
                attract_pull = 330,
                attract_fx_pitch = 0,
                attract_fx_yaw_offset = 0,
                attract_fx_roll = 90,
                attract_fx_z_offset = 32,
                tick_interval = 0.10,
            },
        }
    },

    ["kuton_ph_5"] = {
        name = "Kūton : Avènement de l'Horizon des Événements",
        rank = "S",
        prereq_grade = "jonin",
        prereq_jutsu = "kuton_ph_2",
        max_level = 5,
        skill_point_cost = 10,
        icon = "ark_kg_hd/kuton_ph_5",
        levels = {
            [1] = {
                description = "Ouvre un horizon des événements fixe au-dessus du terrain. Les cibles sous la zone verticale perdent progressivement le son ambiant, subissent des dégâts continus, puis sont aspirées avant une explosion qui les expulse.",
                chakra_cost = 2200,
                cooldown = 600,
                duration = 35,
                tick_interval = 0.12,
                sky_height = 3995,
                radius = 1200,
                damage_tick = 25,
                pull_start_ratio = 0.72,
                pull_start_time = 15,
                explosion_time = 20,
                pull_strength = 291,
                explosion_radius = 1500,
                explosion_damage = 1704,
                explosion_push = 1500,
                cast_sound = "ark_sound/horizondesevenements.mp3",
                sound_full_radius = 3500,
                sound_falloff_extra = 10000,
                particle_cleanup_delay = 20,
                particle_cleanup_radius = 60000,
            },
        }
    },
}

ARK_KEKKEI_GENKAI_TREES["Jiton"] = {
    ["sub_jiton_pluie"] = {
        name = "Jiton : Pluie de Limailles",
        rank = "E",
        prereq_grade = "genin",
        prereq_jutsu = nil,
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/sub_jiton_pluie",

        levels = {
            [1] = { description = "Lance un projectile de fer qui crée une zone de pluie de limailles.", chakra_cost = 100, cooldown = 50, damage = 25, rain_duration = 8, rain_radius = 200, rain_damage = 10 },
            [2] = { description = "Dégâts et zone augmentés.", chakra_cost = 120, cooldown = 40, damage = 35, rain_duration = 10, rain_radius = 250, rain_damage = 15 },
            [3] = { description = "Maîtrise de la pluie de fer. Zone maximale.", chakra_cost = 150, cooldown = 30, damage = 50, rain_duration = 12, rain_radius = 300, rain_damage = 20 },
        }
    },

    ["sub_jiton_clone"] = {
        name = "Jiton : Clone de Fer",
        rank = "D",
        prereq_grade = "chunin",
        prereq_jutsu = "sub_jiton_pluie",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/sub_jiton_clone",

        levels = {
            [1] = { description = "Invoque un clone de fer qui suit le regard et inflige des dégâts au contact.", chakra_cost = 120, cooldown = 50, damage = 30, clone_speed = 250, clone_duration = 10, clone_radius = 128 },
            [2] = { description = "Clone plus rapide et plus résistant.", chakra_cost = 150, cooldown = 40, damage = 40, clone_speed = 250, clone_duration = 12, clone_radius = 128 },
            [3] = { description = "Maîtrise du clone de fer. Vitesse et dégâts maximum.", chakra_cost = 180, cooldown = 30, damage = 50, clone_speed = 250, clone_duration = 15, clone_radius = 128 },
        }
    },

    ["sub_jiton_armure"] = {
        name = "Jiton : Armure de Fer",
        rank = "C",
        prereq_grade = "kakunin",
        prereq_jutsu = "sub_jiton_clone",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/sub_jiton_armure",

        levels = {
            [1] = { description = "Recouvre le corps de sable de fer. +15% défense. Explosion de pics à la désactivation.", chakra_cost = 150, cooldown = 60, duration = 15, defense_boost = 0.15, spike_damage = 80, spike_radius = 300, stun = 1 },
            [2] = { description = "Armure renforcée. +20% défense.", chakra_cost = 180, cooldown = 50, duration = 20, defense_boost = 0.20, spike_damage = 120, spike_radius = 350, stun = 1 },
            [3] = { description = "Maîtrise de l'armure de fer. +25% défense, explosion dévastatrice.", chakra_cost = 200, cooldown = 40, duration = 25, defense_boost = 0.25, spike_damage = 160, spike_radius = 400, stun = 1 },
        }
    },

    ["sub_jiton_poings"] = {
        name = "Jiton : Poings de Fer",
        rank = "B",
        prereq_grade = "tokubetsu_jonin",
        prereq_jutsu = "sub_jiton_armure",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/sub_jiton_poings",

        levels = {
            [1] = { description = "Invoque deux poings de fer géants. Attaque pour les lancer vers l'ennemi.", chakra_cost = 180, cooldown = 60, duration = 20, damage = 150, punch_speed = 1500, return_speed = 800, defense_boost = 0.10 },
            [2] = { description = "Poings plus rapides et puissants.", chakra_cost = 200, cooldown = 50, duration = 25, damage = 200, punch_speed = 1800, return_speed = 1000, defense_boost = 0.15 },
            [3] = { description = "Maîtrise des poings de fer. Dégâts dévastateurs.", chakra_cost = 250, cooldown = 40, duration = 30, damage = 250, punch_speed = 2000, return_speed = 1200, defense_boost = 0.20 },
        }
    },

    ["sub_jiton_assaut"] = {
        name = "Jiton : Assaut Aérien",
        rank = "S",
        prereq_grade = "jonin",
        prereq_jutsu = "sub_jiton_poings",
        max_level = 5,
        skill_point_cost = 3,
        icon = "ark_kg_hd/sub_jiton_assaut",

        levels = {
            [1] = { description = "Déploie des ailes de fer. Vol libre + bombardement de projectiles.", chakra_cost = 250, cooldown = 120, duration = 15, damage = 40, flight_speed = 1500, projectile_speed = 2000 },   -- 08/12 : vitesse de vol du jeu (1500), lue au panel
            [2] = { description = "Vol prolongé, projectiles plus puissants.", chakra_cost = 300, cooldown = 100, duration = 20, damage = 55, flight_speed = 1500, projectile_speed = 2500 },
            [3] = { description = "Maîtrise totale de l'assaut aérien.", chakra_cost = 350, cooldown = 80, duration = 25, damage = 70, flight_speed = 1500, projectile_speed = 3000 },
        }
    },
}

ARK_KEKKEI_GENKAI_TREES["Sokuton"] = {
    ["sokuton_1"] = {
        name = "Sokuton : Impulsion Éclat",
        rank = "E",
        prereq_grade = "genin",
        prereq_jutsu = nil,
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/sokuton_1",
        levels = {
            [1] = {
                description = "Visée : marque les ennemis (X rouge), E lancer la rafale plus tôt. Frappes type Frappe Éclair, stun 1 s, retour au point de départ.",
                chakra_cost = 55,
                cooldown = 14,
                select_duration = 3,
                strike_dash_duration = 0.12,
                strike_spacing = 0.026,
                max_marked = 5,
                mark_max_range = 2200,
                hit_damage = 128,
            },
            [2] = {
                description = "Même mécanique ; dash un peu plus long, plus de marques.",
                chakra_cost = 60,
                cooldown = 13,
                select_duration = 3,
                strike_dash_duration = 0.125,
                strike_spacing = 0.025,
                max_marked = 6,
                mark_max_range = 2350,
                hit_damage = 132,
            },
            [3] = {
                description = "Dégâts et portée de marquage augmentés.",
                chakra_cost = 65,
                cooldown = 12,
                select_duration = 3,
                strike_dash_duration = 0.13,
                strike_spacing = 0.024,
                max_marked = 7,
                mark_max_range = 2500,
                hit_damage = 136,
            },
            [4] = {
                description = "Enchaînement plus rapide et plus de cibles.",
                chakra_cost = 70,
                cooldown = 11,
                select_duration = 3,
                strike_dash_duration = 0.135,
                strike_spacing = 0.023,
                max_marked = 8,
                mark_max_range = 2650,
                hit_damage = 140,
            },
            [5] = {
                description = "Maîtrise : rafale maximale, jusqu'à 8 cibles à longue portée.",
                chakra_cost = 75,
                cooldown = 10,
                select_duration = 3,
                strike_dash_duration = 0.14,
                strike_spacing = 0.022,
                max_marked = 8,
                mark_max_range = 2800,
                hit_damage = 145,
            },
        }
    },
    ["sokuton_2"] = {
        name = "Sokuton : Vitesse Éclatante",
        rank = "D",
        prereq_grade = "chunin",
        prereq_jutsu = "sokuton_1",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/sokuton_2",
        levels = {
            [1] = {
                description = "20 s : bonus de vitesse, signes +50 % plus rapides, dégâts de jutsu +50 %. Ombres légères au sol.",
                chakra_cost = 85,
                cooldown = 26,
                buff_duration = 20,
                move_speed_mult = 1.12,
                clone_life = 1,
                remnant_spawn_interval = 0.34,
                max_remnants = 8,
                remnant_full_body = false,
            },
            [2] = {
                description = "Même effet 20 s ; mobilité et chakra ajustés.",
                chakra_cost = 90,
                cooldown = 25,
                buff_duration = 20,
                move_speed_mult = 1.14,
                clone_life = 1,
                remnant_spawn_interval = 0.32,
                max_remnants = 8,
                remnant_full_body = false,
            },
            [3] = {
                description = "Même effet 20 s ; mobilité et chakra ajustés.",
                chakra_cost = 95,
                cooldown = 24,
                buff_duration = 20,
                move_speed_mult = 1.16,
                clone_life = 1,
                remnant_spawn_interval = 0.3,
                max_remnants = 9,
                remnant_full_body = false,
            },
            [4] = {
                description = "Même effet 20 s ; mobilité et chakra ajustés.",
                chakra_cost = 100,
                cooldown = 23,
                buff_duration = 20,
                move_speed_mult = 1.18,
                clone_life = 1.05,
                remnant_spawn_interval = 0.28,
                max_remnants = 9,
                remnant_full_body = false,
            },
            [5] = {
                description = "Maîtrise de la Vitesse Éclatante (effet 20 s).",
                chakra_cost = 105,
                cooldown = 22,
                buff_duration = 20,
                move_speed_mult = 1.2,
                clone_life = 1.1,
                remnant_spawn_interval = 0.26,
                max_remnants = 10,
                remnant_full_body = false,
            },
        }
    },
    ["sokuton_3"] = {
        name = "Sokuton : Ultra Réaction",
        rank = "C",
        prereq_grade = "kakunin",
        prereq_jutsu = "sokuton_2",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/sokuton_3",
        levels = {
            [1] = {
                description = "Concentration extrême 5 s : chaque dégât reçu déclenche téléportation derrière l’attaquant et contre automatique, jusqu’à la fin de l’effet.",
                chakra_cost = 115,
                cooldown = 34,
                reaction_window = 5,
                counter_damage = 185,
                tp_back_offset = 72,
                counter_delay = 0.11,
                counter_knockback = 150,
                bw_duration = 0.32,
            },
            [2] = {
                description = "Contre plus violent.",
                chakra_cost = 120,
                cooldown = 33,
                reaction_window = 5,
                counter_damage = 195,
                tp_back_offset = 74,
                counter_delay = 0.1,
                counter_knockback = 165,
                bw_duration = 0.34,
            },
            [3] = {
                description = "Fenêtre inchangée, dégâts et précision améliorés.",
                chakra_cost = 125,
                cooldown = 32,
                reaction_window = 5,
                counter_damage = 205,
                tp_back_offset = 76,
                counter_delay = 0.095,
                counter_knockback = 180,
                bw_duration = 0.35,
            },
            [4] = {
                description = "Ultra Réaction renforcée.",
                chakra_cost = 130,
                cooldown = 31,
                reaction_window = 5,
                counter_damage = 215,
                tp_back_offset = 78,
                counter_delay = 0.09,
                counter_knockback = 195,
                bw_duration = 0.36,
            },
            [5] = {
                description = "Maîtrise d'Ultra Réaction.",
                chakra_cost = 135,
                cooldown = 30,
                reaction_window = 5,
                counter_damage = 230,
                tp_back_offset = 82,
                counter_delay = 0.085,
                counter_knockback = 210,
                bw_duration = 0.38,
            },
        }
    },
    ["sokuton_4"] = {
        name = "Sokuton : Explosion Radiale",
        rank = "B",
        prereq_grade = "tokubetsu_jonin",
        prereq_jutsu = "sokuton_3",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/sokuton_4",
        levels = {
            [1] = {
                description = "Zone au sol centrée sur toi : invisible et invulnérable (DODGE), stun + dégâts toutes les 0,2 s sur les cibles dans la zone. Fin : pose puis expulsion + dégâts d’explosion à tous ceux qui y étaient ; +30 % de dégâts par cible présente au moment de l’impact.",
                chakra_cost = 200,
                cooldown = 48,
                damage = 172,
                zone_radius = 220,
                strike_window = 2,
                resolve_knockback = 95,
                pulse_damage = 59,
                per_target_damage_mult = 0.30,
                zone_tick_stun = 0.34,
            },
            [2] = {
                description = "Zone plus large, ticks plus violents.",
                chakra_cost = 210,
                cooldown = 46,
                damage = 182,
                zone_radius = 235,
                strike_window = 2,
                resolve_knockback = 100,
                pulse_damage = 60,
                per_target_damage_mult = 0.30,
                zone_tick_stun = 0.34,
            },
            [3] = {
                description = "Explosion plus meurtrière.",
                chakra_cost = 220,
                cooldown = 44,
                damage = 192,
                zone_radius = 250,
                strike_window = 2,
                resolve_knockback = 105,
                pulse_damage = 61,
                per_target_damage_mult = 0.30,
                zone_tick_stun = 0.34,
            },
            [4] = {
                description = "Vitesse divine renforcée.",
                chakra_cost = 230,
                cooldown = 42,
                damage = 202,
                zone_radius = 265,
                strike_window = 2,
                resolve_knockback = 110,
                pulse_damage = 62,
                per_target_damage_mult = 0.30,
                zone_tick_stun = 0.34,
            },
            [5] = {
                description = "Maîtrise de l'Explosion Radiale.",
                chakra_cost = 240,
                cooldown = 40,
                damage = 215,
                zone_radius = 280,
                strike_window = 2,
                resolve_knockback = 120,
                pulse_damage = 63,
                per_target_damage_mult = 0.30,
                zone_tick_stun = 0.34,
            },
        }
    },
    ["sokuton_5"] = {
        name = "Sokuton : Résonance Cinétique",
        rank = "S",
        prereq_grade = "jonin",
        prereq_jutsu = "sokuton_4",
        max_level = 5,
        skill_point_cost = 3,
        icon = "ark_kg_hd/sokuton_5",
        levels = {
            [1] = {
                description = "Éveil 15 s : micro-décharges, vitesse +200 % (×3), cooldowns dash / double saut ÷3. Une barre se remplit en bougeant (course lent, saut, dash fort). [E] au sol : tout libère — dégâts selon la charge (jusqu’à +1000 %), knockback dévastateur devant vous, screenshake zone.",
                chakra_cost = 280,
                cooldown = 85,
                awakening_duration = 15,
                base_damage = 250,
                min_charge_attack = 12,
                run_charge_tick = 2.1,
                walk_charge_tick = 0.65,
                jump_charge = 16,
                dash_charge = 78,
                line_length = 920,
                line_half_width = 88,
                knockback_base = 520,
                shake_radius = 720,
                shake_amplitude = 28,
                shake_frequency = 72,
                shake_duration = 1.35,
            },
            [2] = {
                description = "Éveil renforcé : dégâts de base et onde de choc plus violents.",
                chakra_cost = 300,
                cooldown = 78,
                awakening_duration = 15,
                base_damage = 262,
                min_charge_attack = 12,
                run_charge_tick = 2.4,
                walk_charge_tick = 0.72,
                jump_charge = 18,
                dash_charge = 88,
                line_length = 980,
                line_half_width = 92,
                knockback_base = 580,
                shake_radius = 780,
                shake_amplitude = 32,
                shake_frequency = 76,
                shake_duration = 1.4,
            },
            [3] = {
                description = "Maîtrise de la Résonance Cinétique.",
                chakra_cost = 320,
                cooldown = 70,
                awakening_duration = 15,
                base_damage = 270,
                min_charge_attack = 10,
                run_charge_tick = 2.7,
                walk_charge_tick = 0.8,
                jump_charge = 20,
                dash_charge = 98,
                line_length = 1050,
                line_half_width = 98,
                knockback_base = 640,
                shake_radius = 840,
                shake_amplitude = 36,
                shake_frequency = 80,
                shake_duration = 1.45,
            },
        }
    },
}

ARK_KEKKEI_GENKAI_TREES["Futton"] = {
    ["futton_1"] = {
        name = "Futton : Technique 1",
        rank = "E",
        prereq_grade = "genin",
        prereq_jutsu = nil,
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/futton_1",
        levels = {
            [1] = { description = "Placeholder Futton rang E niveau 1.", chakra_cost = 100, cooldown = 20 },
            [2] = { description = "Placeholder Futton rang E niveau 2.", chakra_cost = 110, cooldown = 19 },
            [3] = { description = "Placeholder Futton rang E niveau 3.", chakra_cost = 120, cooldown = 18 },
            [4] = { description = "Placeholder Futton rang E niveau 4.", chakra_cost = 130, cooldown = 17 },
            [5] = { description = "Placeholder Futton rang E niveau 5.", chakra_cost = 140, cooldown = 16 },
        }
    },
    ["futton_2"] = {
        name = "Futton : Technique 2",
        rank = "D",
        prereq_grade = "chunin",
        prereq_jutsu = "futton_1",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/futton_2",
        levels = {
            [1] = { description = "Placeholder Futton rang D niveau 1.", chakra_cost = 130, cooldown = 28 },
            [2] = { description = "Placeholder Futton rang D niveau 2.", chakra_cost = 140, cooldown = 27 },
            [3] = { description = "Placeholder Futton rang D niveau 3.", chakra_cost = 150, cooldown = 26 },
            [4] = { description = "Placeholder Futton rang D niveau 4.", chakra_cost = 160, cooldown = 25 },
            [5] = { description = "Placeholder Futton rang D niveau 5.", chakra_cost = 170, cooldown = 24 },
        }
    },
    ["futton_3"] = {
        name = "Futton : Technique 3",
        rank = "C",
        prereq_grade = "kakunin",
        prereq_jutsu = "futton_2",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/futton_3",
        levels = {
            [1] = { description = "Placeholder Futton rang C niveau 1.", chakra_cost = 170, cooldown = 36 },
            [2] = { description = "Placeholder Futton rang C niveau 2.", chakra_cost = 180, cooldown = 35 },
            [3] = { description = "Placeholder Futton rang C niveau 3.", chakra_cost = 190, cooldown = 34 },
            [4] = { description = "Placeholder Futton rang C niveau 4.", chakra_cost = 200, cooldown = 33 },
            [5] = { description = "Placeholder Futton rang C niveau 5.", chakra_cost = 210, cooldown = 32 },
        }
    },
    ["futton_4"] = {
        name = "Futton : Technique 4",
        rank = "B",
        prereq_grade = "tokubetsu_jonin",
        prereq_jutsu = "futton_3",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/futton_4",
        levels = {
            [1] = { description = "Placeholder Futton rang B niveau 1.", chakra_cost = 220, cooldown = 48 },
            [2] = { description = "Placeholder Futton rang B niveau 2.", chakra_cost = 230, cooldown = 46 },
            [3] = { description = "Placeholder Futton rang B niveau 3.", chakra_cost = 240, cooldown = 44 },
            [4] = { description = "Placeholder Futton rang B niveau 4.", chakra_cost = 250, cooldown = 42 },
            [5] = { description = "Placeholder Futton rang B niveau 5.", chakra_cost = 260, cooldown = 40 },
        }
    },
    ["futton_5"] = {
        name = "Futton : Technique 5",
        rank = "S",
        prereq_grade = "jonin",
        prereq_jutsu = "futton_4",
        max_level = 5,
        skill_point_cost = 3,
        icon = "ark_kg_hd/futton_5",
        levels = {
            [1] = { description = "Placeholder Futton rang S niveau 1.", chakra_cost = 300, cooldown = 90 },
            [2] = { description = "Placeholder Futton rang S niveau 2.", chakra_cost = 325, cooldown = 80 },
            [3] = { description = "Placeholder Futton rang S niveau 3.", chakra_cost = 350, cooldown = 70 },
        }
    },
}

ARK_KEKKEI_GENKAI_TREES["Ranton"] = {
    ["ranton_1"] = {
        name = "Panthère Orageuse",
        rank = "E",
        prereq_grade = "genin",
        prereq_jutsu = nil,
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/ranton_1",
        levels = {
            [1] = {
                description = "Trois panthères de foudre foncent sur l’ennemi le plus proche de ton viseur ; impact : STATIK (5 = explosion).",
                chakra_cost = 95,
                cooldown = 22,
                mudra_duration = 1.5,
                panther_count = 3,
                panther_speed = 400,
                panther_hit_damage = 22,
                panther_lifetime = 11,
                statik_detonation_radius = 165,
                statik_detonation_damage = 55,
            },
            [2] = {
                description = "Panthères plus rapides ; détonation STATIK plus large.",
                chakra_cost = 105,
                cooldown = 21,
                mudra_duration = 1.5,
                panther_count = 3,
                panther_speed = 420,
                panther_hit_damage = 26,
                panther_lifetime = 11,
                statik_detonation_radius = 175,
                statik_detonation_damage = 62,
            },
            [3] = {
                description = "Meute affûtée ; à 5 charges STATIK, explosion dévastatrice.",
                chakra_cost = 115,
                cooldown = 20,
                mudra_duration = 1.5,
                panther_count = 3,
                panther_speed = 440,
                panther_hit_damage = 30,
                panther_lifetime = 12,
                statik_detonation_radius = 185,
                statik_detonation_damage = 70,
            },
            [4] = {
                description = "Panthères orageuses renforcées.",
                chakra_cost = 125,
                cooldown = 19,
                mudra_duration = 1.5,
                panther_count = 3,
                panther_speed = 455,
                panther_hit_damage = 34,
                panther_lifetime = 12,
                statik_detonation_radius = 195,
                statik_detonation_damage = 78,
            },
            [5] = {
                description = "Invocation parfaite : panthères fulgurantes et explosion STATIK maximale.",
                chakra_cost = 135,
                cooldown = 18,
                mudra_duration = 1.5,
                panther_count = 3,
                panther_speed = 470,
                panther_hit_damage = 38,
                panther_lifetime = 13,
                statik_detonation_radius = 205,
                statik_detonation_damage = 86,
            },
        }
    },
    ["ranton_2"] = {
        name = "Laser Circus",
        rank = "D",
        prereq_grade = "chunin",
        prereq_jutsu = "ranton_1",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/ranton_2",
        levels = {
            [1] = {
                description = "Zone au sol : chaque seconde, foudre en cercle (8 lasers) sur les ennemis piégés, dégâts + stun.",
                chakra_cost = 125,
                cooldown = 30,
                mudra_duration = 1.5,
                zone_duration = 3.5,
                tick_interval = 1,
                zone_radius = 350,
                zone_vertical_half_height = 96,
                zone_particle_name = "arkaia_nnk_ranton_circle",
                laser_count = 8,
                laser_particle_name = "arkaia_raiton_laser_2",
                laser_particle_duration = 0.2,
                laser_ring_radius_frac = 0.92,
                laser_spawn_z = 28,
                strike_damage = 32,
                stun_duration = 1.0,
            },
            [2] = {
                description = "Cercle élargi et éclairs plus tenaces.",
                chakra_cost = 138,
                cooldown = 28,
                mudra_duration = 1.5,
                zone_duration = 4,
                tick_interval = 1,
                zone_radius = 350,
                zone_vertical_half_height = 100,
                zone_particle_name = "arkaia_nnk_ranton_circle",
                laser_count = 8,
                laser_particle_name = "arkaia_raiton_laser_2",
                laser_particle_duration = 0.2,
                laser_ring_radius_frac = 0.92,
                laser_spawn_z = 28,
                strike_damage = 38,
                stun_duration = 1.1,
            },
            [3] = {
                description = "Spectacle électrique prolongé.",
                chakra_cost = 150,
                cooldown = 26,
                mudra_duration = 1.5,
                zone_duration = 4.5,
                tick_interval = 1,
                zone_radius = 350,
                zone_vertical_half_height = 104,
                zone_particle_name = "arkaia_nnk_ranton_circle",
                laser_count = 8,
                laser_particle_name = "arkaia_raiton_laser_2",
                laser_particle_duration = 0.2,
                laser_ring_radius_frac = 0.92,
                laser_spawn_z = 30,
                strike_damage = 44,
                stun_duration = 1.1,
            },
            [4] = {
                description = "Zone dense, rafales plus fréquentes visuellement (même cadence 1 s).",
                chakra_cost = 162,
                cooldown = 24,
                mudra_duration = 1.5,
                zone_duration = 5,
                tick_interval = 1,
                zone_radius = 350,
                zone_vertical_half_height = 108,
                zone_particle_name = "arkaia_nnk_ranton_circle",
                laser_count = 8,
                laser_particle_name = "arkaia_raiton_laser_2",
                laser_particle_duration = 0.2,
                laser_ring_radius_frac = 0.92,
                laser_spawn_z = 30,
                strike_damage = 50,
                stun_duration = 1.1,
            },
            [5] = {
                description = "Laser Circus maîtrisé : arène mortelle.",
                chakra_cost = 175,
                cooldown = 22,
                mudra_duration = 1.5,
                zone_duration = 5.5,
                tick_interval = 1,
                zone_radius = 350,
                zone_vertical_half_height = 112,
                zone_particle_name = "arkaia_nnk_ranton_circle",
                laser_count = 8,
                laser_particle_name = "arkaia_raiton_laser_2",
                laser_particle_duration = 0.2,
                laser_ring_radius_frac = 0.92,
                laser_spawn_z = 32,
                strike_damage = 56,
                stun_duration = 1.2,
            },
        }
    },
    ["ranton_3"] = {
        name = "Invocation du Nuage Noir",
        rank = "C",
        prereq_grade = "kakunin",
        prereq_jutsu = "ranton_2",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/ranton_3",
        levels = {
            [1] = {
                description = "Survol sur un nuage noir (monture, particule) ; foudre sur les ennemis sous le nuage toutes les 0,5 s.",
                chakra_cost = 160,
                cooldown = 38,
                duration = 6,
                mudra_duration = 1.5,
                cloud_radius = 280,
                min_below_owner_z = 72,
                max_below_owner_z = 2200,
                mount_flight_speed = 504,
                mount_follow_offset_z = -20,
                strike_interval = 0.5,
                strike_damage = 18,
                strike_particle_name = "arkaia_raiton_laser_2",
                strike_particle_duration = 0.2,
                laser_start_z_offset = -36,
                cloud_particle_name = "arkaia_nnk_rantoncloud",
                cloud_attach_z = 44,
            },
            [2] = {
                description = "Nuage noir renforcé : survol prolongé et éclairs plus violents.",
                chakra_cost = 175,
                cooldown = 36,
                duration = 7,
                mudra_duration = 1.5,
                cloud_radius = 295,
                min_below_owner_z = 72,
                max_below_owner_z = 2200,
                mount_flight_speed = 518,
                mount_follow_offset_z = -20,
                strike_interval = 0.5,
                strike_damage = 22,
                strike_particle_name = "arkaia_raiton_laser_2",
                strike_particle_duration = 0.2,
                laser_start_z_offset = -36,
                cloud_particle_name = "arkaia_nnk_rantoncloud",
                cloud_attach_z = 44,
            },
            [3] = {
                description = "Contrôle du nuage affiné ; zone de frappe élargie.",
                chakra_cost = 190,
                cooldown = 34,
                duration = 8,
                mudra_duration = 1.5,
                cloud_radius = 310,
                min_below_owner_z = 70,
                max_below_owner_z = 2200,
                mount_flight_speed = 532,
                mount_follow_offset_z = -20,
                strike_interval = 0.5,
                strike_damage = 26,
                strike_particle_name = "arkaia_raiton_laser_2",
                strike_particle_duration = 0.2,
                laser_start_z_offset = -36,
                cloud_particle_name = "arkaia_nnk_rantoncloud",
                cloud_attach_z = 44,
            },
            [4] = {
                description = "Nuage dense ; persistance et rayon accrus.",
                chakra_cost = 205,
                cooldown = 32,
                duration = 9,
                mudra_duration = 1.5,
                cloud_radius = 325,
                min_below_owner_z = 68,
                max_below_owner_z = 2200,
                mount_flight_speed = 547,
                mount_follow_offset_z = -20,
                strike_interval = 0.5,
                strike_damage = 30,
                strike_particle_name = "arkaia_raiton_laser_2",
                strike_particle_duration = 0.2,
                laser_start_z_offset = -36,
                cloud_particle_name = "arkaia_nnk_rantoncloud",
                cloud_attach_z = 46,
            },
            [5] = {
                description = "Invocation parfaite du nuage noir : domination aérienne du champ de bataille.",
                chakra_cost = 220,
                cooldown = 30,
                duration = 10,
                mudra_duration = 1.5,
                cloud_radius = 340,
                min_below_owner_z = 64,
                max_below_owner_z = 2200,
                mount_flight_speed = 561,
                mount_follow_offset_z = -20,
                strike_interval = 0.5,
                strike_damage = 34,
                strike_particle_name = "arkaia_raiton_laser_2",
                strike_particle_duration = 0.2,
                laser_start_z_offset = -36,
                cloud_particle_name = "arkaia_nnk_rantoncloud",
                cloud_attach_z = 48,
            },
        }
    },
    ["ranton_4"] = {
        name = "Mode Orage",
        rank = "B",
        prereq_grade = "tokubetsu_jonin",
        prereq_jutsu = "ranton_3",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/ranton_4",
        levels = {
            [1] = {
                description = "Éclairs aux mains : chaque M1 qui touche ajoute STATIK, dégâts bonus, débuff −20 % résistance (25 s, non cumulable, refresh) + FX foudre sur la cible.",
                chakra_cost = 200,
                cooldown = 42,
                mudra_duration = 1.8,
                duration = 11,
                m1_bonus_damage = 14,
                shred_resistance = 0.20,
                shred_duration = 25,
            },
            [2] = {
                description = "Orage prolongé ; bonus M1 accru.",
                chakra_cost = 215,
                cooldown = 40,
                mudra_duration = 1.8,
                duration = 12,
                m1_bonus_damage = 17,
                shred_resistance = 0.20,
                shred_duration = 25,
            },
            [3] = {
                description = "Mode orage affûté.",
                chakra_cost = 230,
                cooldown = 38,
                mudra_duration = 1.8,
                duration = 12,
                m1_bonus_damage = 20,
                shred_resistance = 0.20,
                shred_duration = 25,
            },
            [4] = {
                description = "Foudre aux poings dévastatrice.",
                chakra_cost = 245,
                cooldown = 36,
                mudra_duration = 1.8,
                duration = 13,
                m1_bonus_damage = 23,
                shred_resistance = 0.20,
                shred_duration = 25,
            },
            [5] = {
                description = "Maîtrise du Mode Orage.",
                chakra_cost = 260,
                cooldown = 34,
                mudra_duration = 1.8,
                duration = 14,
                m1_bonus_damage = 26,
                shred_resistance = 0.20,
                shred_duration = 25,
            },
        }
    },
    ["ranton_5"] = {
        name = "Noir Total",
        rank = "S",
        prereq_grade = "jonin",
        prereq_jutsu = "ranton_4",
        max_level = 5,
        skill_point_cost = 3,
        icon = "ark_kg_hd/ranton_5",
        levels = {
            [1] = {
                description = "Immense zone noire aux pieds (17 s) : chaque seconde une tempête frappe la zone ; ennemis touchés subissent dégâts + stun.",
                chakra_cost = 300,
                cooldown = 95,
                mudra_duration = 2,
                zone_duration = 17,
                tick_interval = 1,
                zone_radius = 1000,
                zone_vertical_half_height = 1001,
                zone_smoke_particle = "arkaia_nnk_smoke_ranton",
                storm_particle_name = "arkaia_nnk_ranton_storm",
                storm_spawn_z = 0,
                storm_entity_lifetime = 2,
                tick_damage = 48,
                stun_duration = 0.5,
            },
            [2] = {
                description = "Noir Total renforcé : zone et rafales plus meurtrières.",
                chakra_cost = 325,
                cooldown = 88,
                mudra_duration = 2,
                zone_duration = 17,
                tick_interval = 1,
                zone_radius = 1000,
                zone_vertical_half_height = 1000,
                zone_smoke_particle = "arkaia_nnk_smoke_ranton",
                storm_particle_name = "arkaia_nnk_ranton_storm",
                storm_spawn_z = 0,
                storm_entity_lifetime = 2,
                tick_damage = 58,
                stun_duration = 0.5,
            },
            [3] = {
                description = "Domination absolue de l'orage noir.",
                chakra_cost = 350,
                cooldown = 80,
                mudra_duration = 2,
                zone_duration = 17,
                tick_interval = 1,
                zone_radius = 1000,
                zone_vertical_half_height = 1000,
                zone_smoke_particle = "arkaia_nnk_smoke_ranton",
                storm_particle_name = "arkaia_nnk_ranton_storm",
                storm_spawn_z = 0,
                storm_entity_lifetime = 2,
                tick_damage = 68,
                stun_duration = 0.5,
            },
        }
    },
}

-- KOMYOTON : L'ART DU PHÉNIX (nouveau kit, 28/10/2026 ; logique : komyoton_kit.lua).
-- Aucune technique n'immobilise : le seul contrôle est un ralentissement.
ARK_KEKKEI_GENKAI_TREES["Komyoton"] = {
    ["komyoton_1"] = {
        name = "Plume Messagère",
        rank = "E",
        prereq_grade = "genin",
        prereq_jutsu = nil,
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/komyoton_1",
        levels = {
            [1] = { description = "Vise un ennemi : une plume chercheuse le marque (brûlure, léger ralenti, silhouette révélée à ton escouade, éclate à ta technique suivante). Sinon : plumes gardiennes sur tes alliés autour (soin sur 5 s + protection qui réduit les coups).", chakra_cost = 60, cooldown = 8, range = 2500, aim_tolerance_meters = 2, projectile_speed = 2600, virage = 900, impact_damage = 25, marque_duree = 6, burn_tick_rate = 1, burn_damage_per_tick = 6, slow_mult = 0.9, degats_eclat = 40, max_allies = 5, rayon_gardiennes = 1200, ally_heal = 20, bouclier = 40, bouclier_duree = 10, protection = 0.2 },
            [2] = { description = "Plume Messagère renforcée : 6 alliés protégés.", chakra_cost = 65, cooldown = 7.5, range = 2600, aim_tolerance_meters = 2, projectile_speed = 2600, virage = 900, impact_damage = 30, marque_duree = 6.5, burn_tick_rate = 1, burn_damage_per_tick = 7, slow_mult = 0.9, degats_eclat = 52, max_allies = 6, rayon_gardiennes = 1300, ally_heal = 25, bouclier = 55, bouclier_duree = 11, protection = 0.22 },
            [3] = { description = "Plume Messagère maîtrisée : 8 alliés protégés.", chakra_cost = 70, cooldown = 7, range = 2700, aim_tolerance_meters = 2, projectile_speed = 2600, virage = 900, impact_damage = 35, marque_duree = 7, burn_tick_rate = 1, burn_damage_per_tick = 8, slow_mult = 0.9, degats_eclat = 65, max_allies = 8, rayon_gardiennes = 1400, ally_heal = 30, bouclier = 70, bouclier_duree = 12, protection = 0.25 },
            [4] = { description = "Plume Messagère avancée : 9 alliés protégés.", chakra_cost = 75, cooldown = 6, range = 2850, aim_tolerance_meters = 2, projectile_speed = 2600, virage = 900, impact_damage = 40, marque_duree = 7.5, burn_tick_rate = 1, burn_damage_per_tick = 9, slow_mult = 0.9, degats_eclat = 78, max_allies = 9, rayon_gardiennes = 1500, ally_heal = 35, bouclier = 85, bouclier_duree = 13, protection = 0.28 },
            [5] = { description = "Plume Messagère parfaite : 10 alliés protégés.", chakra_cost = 80, cooldown = 5, range = 3000, aim_tolerance_meters = 2, projectile_speed = 2600, virage = 900, impact_damage = 45, marque_duree = 8, burn_tick_rate = 1, burn_damage_per_tick = 10, slow_mult = 0.9, degats_eclat = 90, max_allies = 10, rayon_gardiennes = 1600, ally_heal = 40, bouclier = 100, bouclier_duree = 14, protection = 0.3 },
        }
    },
    ["komyoton_2"] = {
        name = "Envol",
        rank = "D",
        prereq_grade = "chunin",
        prereq_jutsu = "komyoton_1",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/komyoton_2",
        levels = {
            [1] = { description = "Ailes de lumière : un grand bond, puis le vol plané qui suit ton regard jusqu'à l'atterrissage (regarde vers le bas pour descendre, recule pour freiner). Saut en l'air = battement, accroupi = plongée. En touchant le sol : onde qui frappe et repousse les ennemis, soigne tes alliés.", chakra_cost = 70, cooldown = 18, duree = 4, bond_force = 700, saut_hauteur = 950, battements = 2, battement_force = 520, chute_max = 140, vitesse_plane = 650, retombee_rayon = 260, retombee_degats = 40, retombee_recul = 550, ally_heal = 20 },
            [2] = { description = "Envol renforcé.", chakra_cost = 75, cooldown = 16.5, duree = 4.5, bond_force = 750, saut_hauteur = 1000, battements = 2, battement_force = 540, chute_max = 140, vitesse_plane = 680, retombee_rayon = 280, retombee_degats = 50, retombee_recul = 600, ally_heal = 25 },
            [3] = { description = "Envol maîtrisé : 3 battements.", chakra_cost = 80, cooldown = 15, duree = 5, bond_force = 800, saut_hauteur = 1050, battements = 3, battement_force = 560, chute_max = 140, vitesse_plane = 710, retombee_rayon = 300, retombee_degats = 60, retombee_recul = 650, ally_heal = 30 },
            [4] = { description = "Envol avancé.", chakra_cost = 85, cooldown = 13.5, duree = 5.5, bond_force = 850, saut_hauteur = 1100, battements = 3, battement_force = 580, chute_max = 140, vitesse_plane = 740, retombee_rayon = 320, retombee_degats = 70, retombee_recul = 700, ally_heal = 35 },
            [5] = { description = "Envol parfait : 4 battements.", chakra_cost = 90, cooldown = 12, duree = 6, bond_force = 900, saut_hauteur = 1150, battements = 4, battement_force = 600, chute_max = 140, vitesse_plane = 770, retombee_rayon = 340, retombee_degats = 80, retombee_recul = 750, ally_heal = 40 },
        }
    },
    ["komyoton_3"] = {
        name = "Ailes Tranchantes",
        rank = "C",
        prereq_grade = "kakunin",
        prereq_jutsu = "komyoton_2",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/komyoton_3",
        levels = {
            [1] = { description = "Tes ailes balaient vers l'avant : deux grands croissants de plumes se croisent en X. Chacun traverse tout, frappe et repousse chaque ennemi, soigne tes alliés traversés.", chakra_cost = 110, cooldown = 14, portee = 1400, largeur = 650, vitesse = 1800, degats = 55, recul = 1000, recul_haut = 320, ally_heal = 25, ecart = 0.2 },
            [2] = { description = "Ailes Tranchantes renforcées.", chakra_cost = 120, cooldown = 13, portee = 1500, largeur = 715, vitesse = 1800, degats = 66, recul = 1050, recul_haut = 320, ally_heal = 30, ecart = 0.2 },
            [3] = { description = "Ailes Tranchantes maîtrisées.", chakra_cost = 130, cooldown = 12, portee = 1600, largeur = 780, vitesse = 1800, degats = 77, recul = 1100, recul_haut = 320, ally_heal = 35, ecart = 0.2 },
            [4] = { description = "Ailes Tranchantes avancées.", chakra_cost = 140, cooldown = 11, portee = 1700, largeur = 845, vitesse = 1800, degats = 88, recul = 1150, recul_haut = 320, ally_heal = 40, ecart = 0.2 },
            [5] = { description = "Ailes Tranchantes parfaites.", chakra_cost = 150, cooldown = 10, portee = 1800, largeur = 910, vitesse = 1800, degats = 100, recul = 1200, recul_haut = 320, ally_heal = 45, ecart = 0.2 },
        }
    },
    ["komyoton_4"] = {
        name = "Pluie de Plumes",
        rank = "B",
        prereq_grade = "tokubetsu_jonin",
        prereq_jutsu = "komyoton_3",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/komyoton_4",
        levels = {
            [1] = { description = "Au point visé, le ciel s'ouvre : une pluie de plumes frappe et ralentit les ennemis dans la zone à chaque vague, et soigne tes alliés.", chakra_cost = 160, cooldown = 40, range = 1500, rayon = 350, duree = 6, tick_interval = 1, degats_par_tick = 25, soin_par_tick = 20, slow_mult = 0.75 },
            [2] = { description = "Pluie de Plumes renforcée.", chakra_cost = 170, cooldown = 38, range = 1625, rayon = 375, duree = 6.5, tick_interval = 1, degats_par_tick = 30, soin_par_tick = 24, slow_mult = 0.71 },
            [3] = { description = "Pluie de Plumes maîtrisée.", chakra_cost = 180, cooldown = 36, range = 1750, rayon = 400, duree = 7, tick_interval = 1, degats_par_tick = 35, soin_par_tick = 27, slow_mult = 0.68 },
            [4] = { description = "Pluie de Plumes avancée.", chakra_cost = 190, cooldown = 34, range = 1875, rayon = 425, duree = 7.5, tick_interval = 1, degats_par_tick = 40, soin_par_tick = 31, slow_mult = 0.64 },
            [5] = { description = "Pluie de Plumes parfaite.", chakra_cost = 200, cooldown = 32, range = 2000, rayon = 450, duree = 8, tick_interval = 1, degats_par_tick = 45, soin_par_tick = 35, slow_mult = 0.6 },
        }
    },
    ["komyoton_5"] = {
        name = "Phénix",
        rank = "S",
        prereq_grade = "jonin",
        prereq_jutsu = "komyoton_4",
        max_level = 5,
        skill_point_cost = 3,
        icon = "ark_kg_hd/komyoton_5",
        levels = {
            [1] = { description = "Tu deviens un phénix de lumière et voles librement. Chaque battement frappe les ennemis sous toi et soigne tes alliés. Clic gauche (ou relance) : piqué, grande explosion. À la fin, tu te poses.", chakra_cost = 300, cooldown = 120, duree = 12, vitesse = 900, tick_interval = 1, rayon = 380, hauteur_onde = 1400, degats_par_tick = 30, soin_par_tick = 25, vitesse_pique = 2600, degats_pique = 150, rayon_pique = 450, recul_pique = 800, soin_pique = 60 },
            [2] = { description = "Phénix renforcé.", chakra_cost = 330, cooldown = 105, duree = 15, vitesse = 1000, tick_interval = 1, rayon = 420, hauteur_onde = 1400, degats_par_tick = 40, soin_par_tick = 32, vitesse_pique = 2600, degats_pique = 200, rayon_pique = 500, recul_pique = 900, soin_pique = 80 },
            [3] = { description = "Phénix absolu.", chakra_cost = 360, cooldown = 90, duree = 18, vitesse = 1100, tick_interval = 1, rayon = 460, hauteur_onde = 1400, degats_par_tick = 50, soin_par_tick = 40, vitesse_pique = 2600, degats_pique = 250, rayon_pique = 550, recul_pique = 1000, soin_pique = 100 },
        }
    },
}

ARK_KEKKEI_GENKAI_TREES["Shakuton"] = {
    ["shakuton_1"] = {
        name = "Shakuton : Explosions de chaleur",
        rank = "E",
        prereq_grade = "genin",
        prereq_jutsu = nil,
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/shakuton_1",
        levels = {
            [1] = { description = "Explosions successives sur toi : dégâts de zone + 2 marques de sécheresse par touche. Niveau 2+ : 10 explosions.", chakra_cost = 100, cooldown = 22, explosion_count = 8, explosion_interval = 0.16, explosion_radius = 275, explosion_damage = 16, seche_slow_per_mark = 0.005 },
            [2] = { description = "Dix salves thermiques.", chakra_cost = 110, cooldown = 20, explosion_count = 10, explosion_interval = 0.15, explosion_radius = 285, explosion_damage = 18, seche_slow_per_mark = 0.005 },
            [3] = { description = "Chaleur amplifiée.", chakra_cost = 120, cooldown = 19, explosion_count = 10, explosion_interval = 0.14, explosion_radius = 295, explosion_damage = 20, seche_slow_per_mark = 0.005 },
            [4] = { description = "Rafale brûlante.", chakra_cost = 130, cooldown = 18, explosion_count = 11, explosion_interval = 0.13, explosion_radius = 305, explosion_damage = 22, seche_slow_per_mark = 0.005 },
            [5] = { description = "Maîtrise des explosions de chaleur.", chakra_cost = 140, cooldown = 17, explosion_count = 12, explosion_interval = 0.12, explosion_radius = 315, explosion_damage = 24, seche_slow_per_mark = 0.005 },
        }
    },
    ["shakuton_2"] = {
        name = "Shakuton : Brouillard ardent",
        rank = "D",
        prereq_grade = "chunin",
        prereq_jutsu = "shakuton_1",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/shakuton_2",
        levels = {
            [1] = { description = "Grand brouillard ardent : marques de sécheresse + petits dégâts périodiques dans la zone.", chakra_cost = 130, cooldown = 30, fog_radius = 640, fog_duration = 12, fog_seche_interval = 1.5, fog_seche_stacks = 1, fog_tick_interval = 1.0, fog_tick_damage = 6 },
            [2] = { description = "Brume plus étendue.", chakra_cost = 140, cooldown = 28, fog_radius = 680, fog_duration = 12, fog_seche_interval = 1.45, fog_seche_stacks = 1, fog_tick_interval = 1.0, fog_tick_damage = 7 },
            [3] = { description = "Brouillard renforcé.", chakra_cost = 150, cooldown = 27, fog_radius = 720, fog_duration = 13, fog_seche_interval = 1.4, fog_seche_stacks = 1, fog_tick_interval = 0.95, fog_tick_damage = 8 },
            [4] = { description = "Chaleur suffocante.", chakra_cost = 160, cooldown = 26, fog_radius = 760, fog_duration = 13, fog_seche_interval = 1.35, fog_seche_stacks = 1, fog_tick_interval = 0.9, fog_tick_damage = 9 },
            [5] = { description = "Maîtrise du brouillard ardent (15 s).", chakra_cost = 170, cooldown = 25, fog_radius = 800, fog_duration = 15, fog_seche_interval = 1.25, fog_seche_stacks = 1, fog_tick_interval = 0.85, fog_tick_damage = 10 },
        }
    },
    ["shakuton_3"] = {
        name = "Shakuton : Mode Shakuton",
        rank = "C",
        prereq_grade = "kakunin",
        prereq_jutsu = "shakuton_2",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/shakuton_3",
        levels = {
            [1] = { description = "Orbes sur mains et pieds : +50 % dégâts M1, +50 % vitesse d’attaque M1, dégâts bonus + explosion + 1 marque par coup.", chakra_cost = 170, cooldown = 38, duration = 11, m1_bonus_damage = 12 },
            [2] = { description = "Mode prolongé, bonus accru.", chakra_cost = 180, cooldown = 36, duration = 12, m1_bonus_damage = 14 },
            [3] = { description = "Incandescence maîtrisée.", chakra_cost = 190, cooldown = 34, duration = 13, m1_bonus_damage = 16 },
            [4] = { description = "Orbes dévastateurs.", chakra_cost = 200, cooldown = 32, duration = 14, m1_bonus_damage = 18 },
            [5] = { description = "Maîtrise du Mode Shakuton.", chakra_cost = 210, cooldown = 30, duration = 15, m1_bonus_damage = 20 },
        }
    },
    ["shakuton_4"] = {
        -- 28/11/2026 : refaite (autorun/shakuton_kajosatsu.lua). L'identifiant reste shakuton_4 : les joueurs gardent
        -- leurs points. Les anciennes cles orb_* du panel ne servent plus.
        name = "Shakuton : Kajōsatsu",
        rank = "A",
        prereq_grade = "tokubetsu_jonin",
        prereq_jutsu = "shakuton_3",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/shakuton_4",
        levels = {
            [1] = { description = "Ruée enveloppée de sphères de chaleur. Au contact, elles s'emparent de la cible (étourdie), la dessèchent puis explosent : grosse explosion de chaleur, dégâts de zone, marques de sécheresse au maximum. Tu restes libre pendant l'étreinte. Ratée : petite explosion au bout de la ruée et moitié de la recharge rendue. En Mode Shakuton : 5 sphères, explosion plus forte.", chakra_cost = 200, cooldown = 48, kajo_elan = 0.22, kajo_ruee_distance = 850, kajo_ruee_vitesse = 2600, kajo_ruee_rayon = 95, kajo_etreinte_duree = 1.6, kajo_etreinte_tic = 0.4, kajo_degats_tic = 30, kajo_explosion_degats = 400, kajo_explosion_rayon = 320, kajo_zone_part = 0.5, kajo_marques_cible = 20, kajo_marques_zone = 6, kajo_rate_rayon = 220, kajo_rate_part = 0.3, kajo_rate_recharge = 0.5, kajo_bonus_mode = 0.25 },
            [2] = { description = "Ruée plus longue, étreinte plus brûlante.", chakra_cost = 210, cooldown = 46, kajo_elan = 0.22, kajo_ruee_distance = 900, kajo_ruee_vitesse = 2600, kajo_ruee_rayon = 100, kajo_etreinte_duree = 1.7, kajo_etreinte_tic = 0.4, kajo_degats_tic = 34, kajo_explosion_degats = 440, kajo_explosion_rayon = 335, kajo_zone_part = 0.5, kajo_marques_cible = 20, kajo_marques_zone = 6, kajo_rate_rayon = 220, kajo_rate_part = 0.3, kajo_rate_recharge = 0.5, kajo_bonus_mode = 0.25 },
            [3] = { description = "Les sphères serrent plus fort.", chakra_cost = 220, cooldown = 44, kajo_elan = 0.22, kajo_ruee_distance = 950, kajo_ruee_vitesse = 2600, kajo_ruee_rayon = 105, kajo_etreinte_duree = 1.8, kajo_etreinte_tic = 0.4, kajo_degats_tic = 38, kajo_explosion_degats = 480, kajo_explosion_rayon = 350, kajo_zone_part = 0.5, kajo_marques_cible = 20, kajo_marques_zone = 6, kajo_rate_rayon = 220, kajo_rate_part = 0.3, kajo_rate_recharge = 0.5, kajo_bonus_mode = 0.25 },
            [4] = { description = "Fournaise élargie.", chakra_cost = 230, cooldown = 42, kajo_elan = 0.22, kajo_ruee_distance = 1000, kajo_ruee_vitesse = 2600, kajo_ruee_rayon = 110, kajo_etreinte_duree = 1.9, kajo_etreinte_tic = 0.4, kajo_degats_tic = 42, kajo_explosion_degats = 520, kajo_explosion_rayon = 365, kajo_zone_part = 0.5, kajo_marques_cible = 20, kajo_marques_zone = 6, kajo_rate_rayon = 220, kajo_rate_part = 0.3, kajo_rate_recharge = 0.5, kajo_bonus_mode = 0.25 },
            [5] = { description = "Maîtrise du Kajōsatsu : il ne reste de la cible qu'une silhouette desséchée.", chakra_cost = 240, cooldown = 40, kajo_elan = 0.22, kajo_ruee_distance = 1050, kajo_ruee_vitesse = 2600, kajo_ruee_rayon = 115, kajo_etreinte_duree = 2.0, kajo_etreinte_tic = 0.4, kajo_degats_tic = 46, kajo_explosion_degats = 560, kajo_explosion_rayon = 380, kajo_zone_part = 0.5, kajo_marques_cible = 20, kajo_marques_zone = 6, kajo_rate_rayon = 220, kajo_rate_part = 0.3, kajo_rate_recharge = 0.5, kajo_bonus_mode = 0.25 },
        }
    },
    ["shakuton_5"] = {
        name = "Shakuton : Déchaînement ardent",
        rank = "S",
        prereq_grade = "jonin",
        prereq_jutsu = "shakuton_4",
        max_level = 5,
        skill_point_cost = 3,
        icon = "ark_kg_hd/shakuton_5",
        levels = {
            [1] = { description = "Zone au sol puis 3 s après une sphère massive du ciel : dégâts énormes, 10 marques, brouillard ardent (effet sort Chunin) sur la zone.", chakra_cost = 300, cooldown = 88, impact_damage = 170, impact_radius = 420, fall_speed = 2500, after_fog_duration = 10, after_fog_radius = 720, after_fog_tick_interval = 1.0, after_fog_tick_damage = 6 },
            [2] = { description = "Cataclysme prolongé.", chakra_cost = 325, cooldown = 78, impact_damage = 200, impact_radius = 460, fall_speed = 2700, after_fog_duration = 11, after_fog_radius = 780, after_fog_tick_interval = 0.95, after_fog_tick_damage = 8 },
            [3] = { description = "Maîtrise du Déchaînement ardent.", chakra_cost = 350, cooldown = 68, impact_damage = 235, impact_radius = 500, fall_speed = 2900, after_fog_duration = 12, after_fog_radius = 840, after_fog_tick_interval = 0.9, after_fog_tick_damage = 10 },
        }
    },
}

ARK_KEKKEI_GENKAI_TREES["Jikuton"] = {
    ["jikuton_chrono_slow"] = {
        name = "Jikuton : Chrono Slow",
        rank = "D",
        prereq_grade = "genin",
        prereq_jutsu = nil,
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/jikuton_chrono_slow",
        levels = {
            [1] = { description = "Cible visée : ralentissement + dégâts de tic (sans marque). Durée max 5 s.", chakra_cost = 150, cooldown = 18, range = 3000, aim_tolerance_meters = 5, duration_max = 5, tick_interval = 0.5, tick_damage = 10, slow_frac = 0.38 },
            [2] = { description = "Chrono Slow renforcé.", chakra_cost = 170, cooldown = 20, range = 3100, aim_tolerance_meters = 5, duration_max = 5, tick_interval = 0.5, tick_damage = 15, slow_frac = 0.4 },
            [3] = { description = "Chrono Slow maîtrisé.", chakra_cost = 190, cooldown = 22, range = 3200, aim_tolerance_meters = 5, duration_max = 5, tick_interval = 0.45, tick_damage = 20, slow_frac = 0.42 },
            [4] = { description = "Projection temporelle accrue.", chakra_cost = 210, cooldown = 24, range = 3300, aim_tolerance_meters = 5, duration_max = 5, tick_interval = 0.45, tick_damage = 25, slow_frac = 0.44 },
            [5] = { description = "Maîtrise du Chrono Slow.", chakra_cost = 230, cooldown = 26, range = 3400, aim_tolerance_meters = 5, duration_max = 5, tick_interval = 0.4, tick_damage = 30, slow_frac = 0.45 },
        }
    },
    ["jikuton_chrono_boost"] = {
        name = "Jikuton : Chrono Boost",
        rank = "C",
        prereq_grade = "chunin",
        prereq_jutsu = "jikuton_chrono_slow",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/jikuton_chrono_boost",
        levels = {
            [1] = { description = "Mode temporel 20 s : vitesse, marques bonus sur M1.", chakra_cost = 120, cooldown = 32, duration = 20, speed_bonus = 140, resist_bonus = 0.40, marks_on_m1 = 2 },
            [2] = { description = "Chrono Boost renforcé.", chakra_cost = 130, cooldown = 30, duration = 20, speed_bonus = 155, resist_bonus = 0.40, marks_on_m1 = 2 },
            [3] = { description = "Flux temporel dense.", chakra_cost = 142, cooldown = 28, duration = 20, speed_bonus = 170, resist_bonus = 0.40, marks_on_m1 = 3 },
            [4] = { description = "Accélération majeure.", chakra_cost = 154, cooldown = 26, duration = 20, speed_bonus = 185, resist_bonus = 0.40, marks_on_m1 = 3 },
            [5] = { description = "Maîtrise du Chrono Boost.", chakra_cost = 166, cooldown = 24, duration = 20, speed_bonus = 200, resist_bonus = 0.40, marks_on_m1 = 4 },
        }
    },
    ["jikuton_chrono_stasis"] = {
        name = "Jikuton : Chrono Stasis",
        rank = "B",
        prereq_grade = "kakunin",
        prereq_jutsu = "jikuton_chrono_boost",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/jikuton_chrono_stasis",
        levels = {
            [1] = { description = "Dôme 2 s : stun + silence + dégâts lourds par tic ; marques à l’explosion.", chakra_cost = 155, cooldown = 38, cast_range = 900, radius = 200, z_half = 96, duration = 2, tick_interval = 0.2, tick_damage = 24, marks_on_explosion = 6 },
            [2] = { description = "Stasis étendue.", chakra_cost = 168, cooldown = 36, cast_range = 920, radius = 210, z_half = 100, duration = 2, tick_interval = 0.2, tick_damage = 26, marks_on_explosion = 7 },
            [3] = { description = "Chrono Stasis renforcé.", chakra_cost = 182, cooldown = 34, cast_range = 940, radius = 220, z_half = 104, duration = 2, tick_interval = 0.19, tick_damage = 30, marks_on_explosion = 8 },
            [4] = { description = "Congélation temporelle majeure.", chakra_cost = 196, cooldown = 32, cast_range = 960, radius = 230, z_half = 108, duration = 2, tick_interval = 0.18, tick_damage = 34, marks_on_explosion = 9 },
            [5] = { description = "Maîtrise du Chrono Stasis.", chakra_cost = 210, cooldown = 30, cast_range = 980, radius = 240, z_half = 112, duration = 2, tick_interval = 0.17, tick_damage = 40, marks_on_explosion = 10 },
        }
    },
    -- L'identifiant historique est CONSERVE : les joueurs qui avaient appris
    -- l'ancienne technique (Chrono Disorder, un laser) gardent leurs points, et
    -- le prerequis d'Anastasya ne casse pas. Seule la technique change.
    ["jikuton_chrono_disorder"] = {
        name = "Jikuton : Dilatation Temporelle",
        rank = "A",
        prereq_grade = "tokubetsu_jonin",
        prereq_jutsu = "jikuton_chrono_stasis",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/jikuton_chrono_disorder",
        levels = {
            -- time_factor : vitesse du temps DANS la bulle (0.35 = 35 % de la
            -- normale). Tout y est ralenti — deplacements, sauts, animations,
            -- sons, objets — sauf le lanceur, qui y circule librement.
            [1] = { description = "Bulle où le temps s'écoule au tiers de sa vitesse : tout y est ralenti sauf le lanceur. Une marque par seconde aux ennemis englués.", chakra_cost = 185, cooldown = 44, cast_range = 1400, radius = 700, duration = 6,  time_factor = 0.35, marks_per_second = 1, sound_pitch_factor = 0.55, projectile_factor = 0.18, mouse_factor = 0.25, voice_volume_factor = 0.12, screen_color = 0.22, screen_blur = 0.88, menu_slow = 0.45, dome_alpha = 34, clock_scale = 0.62, prop_damping = 6, tick_interval = 1.0, tick_volume = 1.0, cast_interval_min = 1.5, cast_interval_max = 6 },
            [2] = { description = "La bulle s'élargit et s'attarde.",  chakra_cost = 198, cooldown = 42, cast_range = 1500, radius = 760, duration = 7,  time_factor = 0.33, marks_per_second = 1, sound_pitch_factor = 0.52, projectile_factor = 0.16, mouse_factor = 0.23, voice_volume_factor = 0.12, screen_color = 0.22, screen_blur = 0.88, menu_slow = 0.45, dome_alpha = 34, clock_scale = 0.62, prop_damping = 6, tick_interval = 1.0, tick_volume = 1.0, cast_interval_min = 1.5, cast_interval_max = 6 },
            [3] = { description = "Le temps s'y épaissit encore.",     chakra_cost = 212, cooldown = 40, cast_range = 1600, radius = 820, duration = 8,  time_factor = 0.30, marks_per_second = 1, sound_pitch_factor = 0.50, projectile_factor = 0.14, mouse_factor = 0.21, voice_volume_factor = 0.12, screen_color = 0.22, screen_blur = 0.88, menu_slow = 0.45, dome_alpha = 34, clock_scale = 0.62, prop_damping = 6, tick_interval = 1.0, tick_volume = 1.0, cast_interval_min = 1.5, cast_interval_max = 6 },
            [4] = { description = "Distorsion majeure.",               chakra_cost = 226, cooldown = 38, cast_range = 1700, radius = 880, duration = 9,  time_factor = 0.28, marks_per_second = 2, sound_pitch_factor = 0.47, projectile_factor = 0.12, mouse_factor = 0.19, voice_volume_factor = 0.12, screen_color = 0.22, screen_blur = 0.88, menu_slow = 0.45, dome_alpha = 34, clock_scale = 0.62, prop_damping = 6, tick_interval = 1.0, tick_volume = 1.0, cast_interval_min = 1.5, cast_interval_max = 6 },
            [5] = { description = "Maîtrise de la Dilatation : le monde s'y fige presque.", chakra_cost = 240, cooldown = 36, cast_range = 1800, radius = 950, duration = 10, time_factor = 0.25, marks_per_second = 2, sound_pitch_factor = 0.45, projectile_factor = 0.10, mouse_factor = 0.17, voice_volume_factor = 0.12, screen_color = 0.22, screen_blur = 0.88, menu_slow = 0.45, dome_alpha = 34, clock_scale = 0.62, prop_damping = 6, tick_interval = 1.0, tick_volume = 1.0, cast_interval_min = 1.5, cast_interval_max = 6 },
        }
    },
    ["jikuton_chrono_anastasya"] = {
        name = "Jikuton : Chrono Anastasya",
        rank = "S",
        prereq_grade = "jonin",
        prereq_jutsu = "jikuton_chrono_disorder",
        max_level = 5,
        skill_point_cost = 3,
        icon = "ark_kg_hd/jikuton_chrono_anastasya",
        levels = {
            [1] = { description = "Point d’ancrage invisible ; après 20 s retour au point : chakra sauvegardé ; vie = HP actuels + % des HP perdus depuis l’ancrage.", chakra_cost = 220, cooldown = 95, rewind_delay = 20, revert_heal_lost_hp_pct = 0.5 },
            [2] = { description = "Anastasya renforcée.", chakra_cost = 245, cooldown = 88, rewind_delay = 20, revert_heal_lost_hp_pct = 0.5 },
            [3] = { description = "Maîtrise du Chrono Anastasya.", chakra_cost = 270, cooldown = 80, rewind_delay = 20, revert_heal_lost_hp_pct = 0.5 },
        }
    },
}

ARK_KEKKEI_GENKAI_TREES["Taiton"] = {
    ["taiton_1"] = {
        name = "Taiton : Petit Ouragan",
        rank = "E",
        prereq_grade = "genin",
        prereq_jutsu = nil,
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/taiton_1",
        levels = {
            [1] = { description = "Tornade au sol suivant ton viseur horizontal : dégâts périodiques + 1 stack d’hémorragie à chaque tick sur les joueurs touchés.", chakra_cost = 95, cooldown = 22, duration = 6.2, tornado_speed = 145, radius = 135, damage = 12, tick_interval = 0.36 },
            [2] = { description = "Tornade plus tenace.", chakra_cost = 102, cooldown = 21, duration = 6.5, tornado_speed = 152, radius = 140, damage = 13, tick_interval = 0.34 },
            [3] = { description = "Tornade renforcée.", chakra_cost = 110, cooldown = 20, duration = 6.8, tornado_speed = 160, radius = 145, damage = 14, tick_interval = 0.33 },
            [4] = { description = "Tornade puissante.", chakra_cost = 118, cooldown = 19, duration = 7.1, tornado_speed = 168, radius = 150, damage = 15, tick_interval = 0.32 },
            [5] = { description = "Maîtrise du Petit Ouragan.", chakra_cost = 126, cooldown = 18, duration = 7.5, tornado_speed = 175, radius = 155, damage = 16, tick_interval = 0.3 },
        }
    },
    ["taiton_2"] = {
        name = "Taiton : Ascension Fulgurante",
        rank = "D",
        prereq_grade = "chunin",
        prereq_jutsu = "taiton_1",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/taiton_2",
        levels = {
            [1] = { description = "Zone autour de toi : ralentit les ennemis, +1 stack hémorragie / s dans la zone ; tu t’élèves puis retombes (gravité réduite).", chakra_cost = 125, cooldown = 30, zone_radius = 500, zone_duration = 5.2, ascend_impulse = 800, ascend_gravity = 0.34 },
            [2] = { description = "Zone plus large, ascension plus haute.", chakra_cost = 132, cooldown = 29, zone_radius = 530, zone_duration = 5.4, ascend_impulse = 840, ascend_gravity = 0.33 },
            [3] = { description = "Ascension fulgurante renforcée.", chakra_cost = 140, cooldown = 28, zone_radius = 560, zone_duration = 5.6, ascend_impulse = 880, ascend_gravity = 0.32 },
            [4] = { description = "Tempête resserrée, montée violente.", chakra_cost = 148, cooldown = 27, zone_radius = 590, zone_duration = 5.8, ascend_impulse = 920, ascend_gravity = 0.31 },
            [5] = { description = "Maîtrise de l’Ascension Fulgurante.", chakra_cost = 156, cooldown = 26, zone_radius = 620, zone_duration = 6, ascend_impulse = 960, ascend_gravity = 0.3 },
        }
    },
    ["taiton_3"] = {
        name = "Taiton : Taillade",
        rank = "C",
        prereq_grade = "kakunin",
        prereq_jutsu = "taiton_2",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/taiton_3",
        levels = {
            [1] = { description = "Projectiles tranchants tout autour : dégâts au contact, +5 stacks d’hémorragie, repoussement.", chakra_cost = 165, cooldown = 34, projectile_count = 8, projectile_speed = 900, damage = 24 },
            [2] = { description = "Plus de lames, plus rapides (+5 stacks hémorragie par touche).", chakra_cost = 175, cooldown = 33, projectile_count = 9, projectile_speed = 940, damage = 26 },
            [3] = { description = "Taillade meurtrière (+5 stacks hémorragie par touche).", chakra_cost = 185, cooldown = 32, projectile_count = 10, projectile_speed = 980, damage = 28 },
            [4] = { description = "Rafale tranchante (+5 stacks hémorragie par touche).", chakra_cost = 195, cooldown = 31, projectile_count = 11, projectile_speed = 1020, damage = 30 },
            [5] = { description = "Maîtrise de la Taillade (+5 stacks hémorragie par touche).", chakra_cost = 205, cooldown = 30, projectile_count = 12, projectile_speed = 1060, damage = 32 },
        }
    },
    ["taiton_4"] = {
        name = "Taiton : Mode Bourrasque",
        rank = "B",
        prereq_grade = "tokubetsu_jonin",
        prereq_jutsu = "taiton_3",
        max_level = 5,
        skill_point_cost = 1,
        icon = "ark_kg_hd/taiton_4",
        levels = {
            [1] = { description = "Vent sur le corps et les mains : +50 % vitesse de déplacement, +20 % dégâts (physique et jutsu), deux sauts aériens supplémentaires.", chakra_cost = 215, cooldown = 44, duration = 8 },
            [2] = { description = "Bourrasque plus longue.", chakra_cost = 225, cooldown = 42, duration = 8.8 },
            [3] = { description = "Courant renforcé.", chakra_cost = 235, cooldown = 40, duration = 9.6 },
            [4] = { description = "Tempête soutenue.", chakra_cost = 245, cooldown = 38, duration = 10.4 },
            [5] = { description = "Maîtrise du Mode Bourrasque.", chakra_cost = 255, cooldown = 36, duration = 11.2 },
        }
    },
    ["taiton_5"] = {
        name = "Taiton : Ouragan Destructeur",
        rank = "S",
        prereq_grade = "jonin",
        prereq_jutsu = "taiton_4",
        max_level = 5,
        skill_point_cost = 3,
        icon = "ark_kg_hd/taiton_5",
        -- PANEL D'EQUILIBRAGE (13/12/2026, Slayn : « ya moyent dajouter la force du bump de la rank s taiton svp dans le
        -- pannelle »). Le recul et la cadence des tornades etaient ecrits dans l'entite (jutsu_taiton_orbit_center) ;
        -- ils passent par le niveau, lus a chaque lancer (panel compris). Valeurs ecrites = celles d'avant.
        eq_libelles = {
            damage            = "Dégâts de base (chaque touche en inflige « part des dégâts par touche »)",
            bump_force        = "Recul : poussée vers le haut à chaque touche (u/s ; s'ajoute à la vitesse montante de la cible ; 0 = pas de projection)",
            bump_plafond      = "Recul : vitesse verticale max de la cible après une touche (u/s ; 0 = sans plafond)",
            intervalle_touche = "Temps entre deux touches des tornades (s)",
            part_degats       = "Part des dégâts de base infligée à chaque touche (0,34 = 34 %)",
            stacks_hemorragie = "Stacks d'hémorragie posés à chaque touche",
            vitesse_orbite    = "Vitesse de rotation des tornades autour du lanceur (radians/s)",
        },
        eq_bornes = {
            bump_force        = { 0, 3000, 10 },
            bump_plafond      = { 0, 5000, 50 },
            intervalle_touche = { 0.05, 2, 0.01 },
            part_degats       = { 0, 2, 0.01 },
            stacks_hemorragie = { 0, 20, 1 },
            vitesse_orbite    = { 0.2, 6, 0.05 },
        },
        levels = {
            [1] = { description = "Trois énormes tornades orbitent autour de toi : dégâts, projection verticale, stacks d’hémorragie.", chakra_cost = 285, cooldown = 82, duration = 8.5, orbit_radius = 230, hit_radius = 125, damage = 22 , bump_force = 520, bump_plafond = 0, intervalle_touche = 0.22, part_degats = 0.34, stacks_hemorragie = 3, vitesse_orbite = 1.55 },
            [2] = { description = "Ouragan plus long et plus large.", chakra_cost = 310, cooldown = 74, duration = 9.2, orbit_radius = 250, hit_radius = 135, damage = 25 , bump_force = 520, bump_plafond = 0, intervalle_touche = 0.22, part_degats = 0.34, stacks_hemorragie = 3, vitesse_orbite = 1.55 },
            [3] = { description = "Maîtrise de l’Ouragan Destructeur.", chakra_cost = 335, cooldown = 66, duration = 10, orbit_radius = 270, hit_radius = 145, damage = 28 , bump_force = 520, bump_plafond = 0, intervalle_touche = 0.22, part_degats = 0.34, stacks_hemorragie = 3, vitesse_orbite = 1.55 },
        }
    },
}

if ARK_EQ and ARK_EQ.RegisterTree then
    for kgName, kgTree in pairs(ARK_KEKKEI_GENKAI_TREES) do
        local catId = "kg_" .. string.lower(kgName)
        ARK_EQ.RegisterTree(kgName, kgTree, catId)
    end
    ARK_EQ.ApplyOverrides()
end

if SERVER and ARK_KG_SV and ARK_KG_SV.UpdateConfig then
    -- true : au rechargement a chaud, la copie serveur des arbres suit (sans, elle gardait l'ancien arbre)
    ARK_KG_SV.UpdateConfig(true)
end

-- en fin de fichier : avant, ce message partait au milieu et ne comptait que les premiers arbres
print("[ARK] Kekkei Genkai configuration loaded: " .. table.Count(ARK_KEKKEI_GENKAI_TREES) .. " types")

