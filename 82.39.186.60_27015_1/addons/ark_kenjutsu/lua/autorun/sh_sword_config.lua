-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/sh_sword_config.lua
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

ARK_SWORD_CONFIG = ARK_SWORD_CONFIG or {}

ARK_SWORD_CONFIG.Swords = {

    ["ark_swep_katana"] = {
        name = "Katana",
        damage = 45,
        range = 80,
        attackDelay = 1,

        comboAnims = {
            {anim = "ark_katana_hit_1", speed = 1.3, dmgMult = 1.0},
            {anim = "ark_katana_hit_2", speed = 1.1, dmgMult = 1.0},
            {anim = "ark_katana_hit_3", speed = 1.0, dmgMult = 1.1},
            {anim = "ark_katana_hit_4", speed = 1.0, dmgMult = 1.2},
            {anim = "ark_katana_combo_1", speed = 1.2, dmgMult = 1.5, isFinisher = true},
            {anim = "ark_katana_combo_2", speed = 0.8, dmgMult = 2.0, isFinisher = true},
        },

        particles = {
            primary = "arkaia_swordhit_r_2",
            secondary = "arkaia_swordhit_r_2",
        },

        ability = {
            name = "Frappe Rapide",
            description = "Dash vers l'avant avec une frappe tranchante. En l'air, enchaîne un combo aérien dévastateur.",
            cooldown = 15,
            enabled = true,

            dashDistance = 1500,
            dashDamage = 150,
            stunDuration = 1.5,

            aerialHits = 5,
            aerialHitDamage = 20,
            aerialFinishDamage = 60,
            slamVelocity = 400,

            -- LA ZONE QUI TOUCHE la frappe ascendante (kenjutsu/classic/
            -- sv_launcher.lua, R.Zone), 18/11/2026. Un secteur devant le corps,
            -- ouvert le temps que la lame passe a l'ecran.
            contact_portee   = 110,   -- portee a plat, centre a centre (u)
            contact_angle    = 35,    -- demi-angle du secteur devant soi (degres, 80 au plus)
            contact_largeur  = 26,    -- de cote, tout pres du lanceur (u)
            contact_bas      = 56,    -- cible plus basse que soi, au plus (u)
            contact_haut     = 86,    -- cible plus haute que soi, au plus (u)
            contact_avant    = 0.12,  -- la zone s'ouvre avant l'image d'impact (s)
            contact_apres    = 0.18,  -- et se ferme apres (s)
            approche_largeur = 32,    -- couloir de l'approche, en plus du corps (u)
        }
    },

    ["ark_swep_samehada"] = {
        name = "Samehada",
        damage = 160,
        range = 85,
        attackDelay = 1,

        ability = {
            name = "Samehada",
            description = "Dévoration / Frappe Chakra",
            cooldown = 30,
            enabled = true,

            devorationCooldown = 30,
            devorationDuration = 10,
            devorationTickDamage = 100,
            devorationManaSteal = 500,

            strikeKnockback = 1500,
            strikeDamage = 300,
            strikeManaSteal = 200,
        }
    },

    ["ark_swep_kubikiribocho"] = {
        name = "Kubikiribōchō",
        damage = 195,
        range = 90,
        attackDelay = 1,

        ability = {
            name = "Régénération",
            description = "Se régénère en absorbant le fer du sang",
            cooldown = 20,

            initialDamage = 500,
            healPercent = 1.5,
            knockbackUp = 300,
            knockbackPush = 500,
            enabled = true,
        }
    },

    ["ark_swep_lame_couperet"] = {
        name = "Lame Couperet",
        damage = 90,
        range = 90,
        attackDelay = 1,

        ability = {
            name = "Foudre Coupante",
            description = "Double lame en croix chargée de foudre raiton",
            cooldown = 20,
            damage = 200,
            aoe_radius = 150,
            stun_duration = 3.0,
            knockbackUp = 300,
            knockbackPush = 500,
            enabled = true,
        }
    },

    ["ark_swep_hiramekarei"] = {
        name = "Hiramekarei",
        damage = 195,
        range = 85,
        attackDelay = 1,

        ability = {
            name = "Libération de Chakra",
            description = "Libère une onde de choc dévastatrice",
            cooldown = 30,
            enabled = true,

            aoeRadius = 350,
            aoeDamage = 500,
            knockbackForce = 1000,
        }
    },

    ["ark_swep_yoko_scythe"] = {
        name = "Faux de Yoko",
        damage = 150,
        range = 85,
        attackDelay = 1,

        ability = {
            name = "Vague de Yoko",
            description = "Envoie une vague noire au sol qui stun la cible et te tp derriere elle",
            cooldown = 20,
            enabled = true,

            waveSpeed     = 1500,
            waveLifetime  = 1.6,
            waveHitRadius = 90,
            stunDuration  = 2.5,
            hitDamage     = 120,
            tpOffset      = 60,
            -- la vague ne se pare pas (garde et parade F d'ark_toshi) : demande de Toshi, 27/11/2026
            imparable     = true,
            -- geste : sa vitesse, et le temps ou on le voit avant qu'une course ou un saut le coupe
            animVitesse   = 1,
            animMini      = 0.25,
        }
    },

    ["ark_swep_jashinblade"] = {
        name = "Lame de Jashin",
        damage = 160,
        range = 80,
        attackDelay = 1,

        -- Saignement constant sur chaque M1/M2 (cles plates -> exposees au panel).
        bleedTickDamage = 8,
        bleedTickRate   = 1,
        bleedDuration   = 6,

        ability = {
            name = "Rituel de Jashin",
            description = "Marque l'ennemi pour un rituel mortel",
            cooldown = 25,
            enabled = true,

            initialDamage = 200,
            ritualDelay = 3,
            tickDamage = 100,
            tickCount = 10,
            tickHeal = 0,
            knockbackUp = 600,
            knockbackPush = 1500,

            -- Rituel tunable : intervalle des ticks + duree = tickCount * tickRate.
            tickRate = 1,
            -- Acquisition de cible du coup special (trace).
            ritualTraceRange = 150,
            ritualTraceRadius = 10,
            -- Taille du sceau pose au sol (a caler visuellement).
            floorScale = 1,

            -- Saignement du coup special (applique au marquage).
            specialBleedTickDamage = 15,
            specialBleedTickRate   = 1,
            specialBleedDuration    = 10,
        }
    },

    -- Copie de la Lame de Jashin (autre worldmodel). Cles ARK_EQ propres
    -- (ark_swep_jashinblade_bis_*) -> tunable independamment. ability.name UNIQUE
    -- (les cooldowns sont keyes par nom d'ability).
    ["ark_swep_jashinblade_bis"] = {
        name = "Lame de Jashin (Bis)",
        damage = 160,
        range = 80,
        attackDelay = 1,

        bleedTickDamage = 8,
        bleedTickRate   = 1,
        bleedDuration   = 6,

        ability = {
            name = "Rituel de Jashin (Bis)",
            description = "Marque l'ennemi pour un rituel mortel",
            cooldown = 25,
            enabled = true,

            initialDamage = 200,
            ritualDelay = 3,
            tickDamage = 100,
            tickCount = 10,
            tickHeal = 0,
            knockbackUp = 600,
            knockbackPush = 1500,

            tickRate = 1,
            ritualTraceRange = 150,
            ritualTraceRadius = 10,
            floorScale = 1,

            specialBleedTickDamage = 15,
            specialBleedTickRate   = 1,
            specialBleedDuration    = 10,
        }
    },

    ["ark_swep_shibuki"] = {
        name = "Shibuki",
        damage = 180,
        range = 85,
        attackDelay = 1,

        ability = {
            name = "Explosion",
            description = "Déclenche une explosion dévastatrice",
            cooldown = 20,
            enabled = true,

            explosionRadius = 300,
            explosionDamage = 600,
            burnDuration = 5,
            knockbackForce = 1200,
        }
    },

    ["ark_swep_kotetsu"] = {
        name = "Kotetsu",
        damage = 45,
        range = 80,
        attackDelay = 1,

        comboAnims = {
            {anim = "ark_katana_hit_1", speed = 1.3, dmgMult = 1.0},
            {anim = "ark_katana_hit_2", speed = 1.1, dmgMult = 1.0},
            {anim = "ark_katana_hit_3", speed = 1.0, dmgMult = 1.1},
            {anim = "ark_katana_hit_4", speed = 1.0, dmgMult = 1.2},
            {anim = "ark_katana_combo_1", speed = 1.2, dmgMult = 1.5, isFinisher = true},
            {anim = "ark_katana_combo_2", speed = 0.8, dmgMult = 2.0, isFinisher = true},
        },

        particles = {
            primary = "arkaia_swordhit_r_2",
            secondary = "arkaia_swordhit_r_2",
        },

        ability = {
            name        = "Masse Coquillage",
            description = "Projette la cible dans les airs, la rejoint d'un bond et l'écrase au sol. L'impact crée une onde de choc qui étourdit les ennemis proches.",
            cooldown    = 20,
            enabled     = true,

            damage      = 100,
            damage_2    = 200,
            damage_zone = 200,
            stun_time   = 2,
            radius      = 150,
            velocity    = 1600,
            -- Force de la projection en l'air. Bridee automatiquement sous un
            -- plafond bas (arene) pour ne pas encastrer les deux joueurs dedans.
            launch_velocity = 1500,
        },
    },

    ["ark_swep_corail"] = {
        name = "Gourdin de Corail",
        damage = 50,
        range = 80,
        attackDelay = 1,

        comboAnims = {
            {anim = "ark_katana_hit_1", speed = 1.3, dmgMult = 1.0},
            {anim = "ark_katana_hit_2", speed = 1.1, dmgMult = 1.0},
            {anim = "ark_katana_hit_3", speed = 1.0, dmgMult = 1.1},
            {anim = "ark_katana_combo_1", speed = 1.2, dmgMult = 1.5, isFinisher = true},
        },

        particles = {
            primary   = "arkaia_swordhit_r_2",
            secondary = "arkaia_swordhit_r_2",
        },

        ability = {
            name        = "Prison de Corail",
            description = "Invoque un mur de corail qui avance et emprisonne (étourdit) les ennemis sur son passage.",
            cooldown    = 20,
            enabled     = true,

            damage        = 100,
            duration      = 10,
            search_radius = 200,
            stun_duration = 1.5,
            forward_speed = 600,
        },
    },

    -- Arme personnalisee Enketsu : deux lames d'encre flottantes portees par deux creatures d'encre ailees, cinq coups
    -- et la Chaine d'encre (kenjutsu/lames_ailees). comboAnims ne porte que les multiplicateurs des cinq coups.
    ["ark_swep_lames_ailees"] = {
        name = "Enketsu - Le Sang d'Encre",
        damage = 45,
        range = 135,
        attackDelay = 0.5,
        -- report-bug #34 (Kanban absent), 22/12 : les cinq coups au panel, comme la Chastiefol (estoc_etourdi,
        -- moulinet_recul...) : etourdissement de la cible, recul (repousse depuis le porteur) et soulevement. Defauts =
        -- les valeurs que sv_lames_ailees.lua appliquait en dur (ZONES) : rien ne change tant que le panel n'y touche pas.
        coup1_etourdi = 0.3,
        coup2_etourdi = 0.3,
        coup3_etourdi = 0.3,
        coup4_etourdi = 0.45,
        coup5_etourdi = 0.45,
        coup1_recul = 0,
        coup2_recul = 0,
        coup3_recul = 0,
        coup4_recul = 0,
        coup5_recul = 380,
        coup1_leve = 0,
        coup2_leve = 230,
        coup3_leve = 0,
        coup4_leve = 140,
        coup5_leve = 160,
        eq_libelles = {
            coup1_etourdi = "Coup 1, Slash droit : etourdissement (sec)",
            coup2_etourdi = "Coup 2, Slash ascendant : etourdissement (sec)",
            coup3_etourdi = "Coup 3, Slash gauche : etourdissement (sec)",
            coup4_etourdi = "Coup 4, Slash plongeant : etourdissement (sec)",
            coup5_etourdi = "Coup 5, Croix d'encre : etourdissement (sec)",
            coup1_recul = "Coup 1, Slash droit : recul (0 = aucun)",
            coup2_recul = "Coup 2, Slash ascendant : recul (0 = aucun)",
            coup3_recul = "Coup 3, Slash gauche : recul (0 = aucun)",
            coup4_recul = "Coup 4, Slash plongeant : recul (0 = aucun)",
            coup5_recul = "Coup 5, Croix d'encre : recul (0 = aucun)",
            coup1_leve = "Coup 1, Slash droit : soulevement (0 = aucun)",
            coup2_leve = "Coup 2, Slash ascendant : soulevement (0 = aucun)",
            coup3_leve = "Coup 3, Slash gauche : soulevement (0 = aucun)",
            coup4_leve = "Coup 4, Slash plongeant : soulevement (0 = aucun)",
            coup5_leve = "Coup 5, Croix d'encre : soulevement du recul (0 = aucun)",
        },
        eq_bornes = {
            coup1_etourdi = {0, 2, 0.05}, coup2_etourdi = {0, 2, 0.05}, coup3_etourdi = {0, 2, 0.05},
            coup4_etourdi = {0, 2, 0.05}, coup5_etourdi = {0, 2, 0.05},
            coup1_recul = {0, 1500, 10}, coup2_recul = {0, 1500, 10}, coup3_recul = {0, 1500, 10},
            coup4_recul = {0, 1500, 10}, coup5_recul = {0, 1500, 10},
            coup1_leve = {0, 800, 10}, coup2_leve = {0, 800, 10}, coup3_leve = {0, 800, 10},
            coup4_leve = {0, 800, 10}, coup5_leve = {0, 800, 10},
        },

        ability = {
            name = "Chaîne d'encre",
            description = "Une chaîne d'encre jaillit de la lame noire, attrape un ennemi ou un allié et le ramène, étourdi, sans dégâts. Capture réussie : soins prodigués +30 %, vitesse +15 %, et pendant 3 s chaque coup rend 5 % des PV max.",
            cooldown = 14,
            enabled = true,
            portee = 900,
            vitesse = 2600,
            vitesse_tirage = 1900,
            duree_etourdi = 1.5,
            duree_bonus = 8,
            soins_bonus_pct = 0.3,
            vitesse_bonus_pct = 0.15,
            duree_vol_de_vie = 3,
            vol_de_vie_pct = 0.05,
        },

        comboAnims = {
            {dmgMult = 1.0},
            {dmgMult = 1.0},
            {dmgMult = 1.05},
            {dmgMult = 1.25},
            {dmgMult = 1.8, isFinisher = true},
        },

        particles = {
            primary = "arkaia_inkuton_splash",
            secondary = "arkaia_inkuton_splash",
        },
    },

    -- Arme unique : la lance spirituelle flotte aupres du porteur et frappe d'elle-meme (kenjutsu/chastiefol).
    -- Cinq coups, dont la Lance spirituelle lancee en javelot (lancer_*, croix_*), parade au clic droit, et la
    -- Proliferation en capacite (E). Les multiplicateurs des cinq coups sont coup1_mult..coup5_mult (au panel) ;
    -- comboAnims n'en garde qu'une copie de repli.
    ["ark_swep_chastiefol"] = {
        name = "Chastiefol",
        damage = 52,
        range = 150,
        attackDelay = 0.5,
        -- les cinq coups : degats de chacun (x damage ; comboAnims en repli), forme de frappe (demi-angle du cone en
        -- degres, allonge = x range), soulevement, recul et etourdissement de la cible
        coup1_mult = 1.0,
        coup2_mult = 1.05,
        coup3_mult = 1.1,
        coup4_mult = 1.3,
        coup5_mult = 1.9,
        estoc_cone = 24,
        estoc_allonge = 1.3,
        estoc_etourdi = 0.3,
        fauche_cone = 85,
        fauche_etourdi = 0.3,
        envol_cone = 55,
        envol_leve = 260,
        envol_etourdi = 0.4,
        moulinet_allonge = 0.95,
        moulinet_recul = 300,
        moulinet_leve = 160,
        moulinet_etourdi = 0.35,
        -- ecart de hauteur maximal entre le torse du porteur et la cible ; sans nouveau clic apres la fin d'un coup,
        -- l'enchainement repart du premier au bout de enchainement_delai
        coups_hauteur = 95,
        enchainement_delai = 0.9,
        -- 24/11 (retour de Polio) : la Lance spirituelle porte plus loin, prend une ligne plus large et sa croix
        -- couvre plus grand (650 / 30 / 170 avant)
        lancer_portee = 950,
        lancer_vitesse = 2600,
        lancer_largeur = 46,
        lancer_mult_transperce = 0.7,
        croix_rayon = 240,
        croix_mult = 1.0,
        croix_recul = 420,
        croix_etourdi = 0.5,
        -- aide a la visee du lancer (demi-angle), etourdissement sur la ligne, soulevement du recul de la croix ;
        -- apres l'arrivee la lance reste plantee puis revient en main (pas de coup avant son retour), a la cadence de base
        lancer_visee = 9,
        lancer_etourdi = 0.35,
        croix_leve = 220,
        lancer_plantee = 0.18,
        lancer_retour = 0.36,
        -- le vol libre (clic droit tenu puis clic gauche) : la lance se pilote a la souris, comme un drone
        vol_vitesse = 760,
        vol_vitesse_elan = 1500,
        vol_maniabilite = 240,
        vol_duree = 9,
        vol_portee = 1600,
        vol_rayon = 42,
        vol_degats = 30,
        vol_intervalle = 0.6,
        vol_recharge = 10,
        vol_etourdi = 0.25,
        -- le rappel (clic droit lache, duree ecoulee) : vitesse et virage de la lance qui revient a l'epaule
        vol_rappel_vitesse = 2200,
        vol_rappel_virage = 720,
        -- la monture (touche « Monter sur la Chastiefol », F par defaut) : le porteur vole debout sur sa lance
        monture_vitesse = 620,
        monture_vitesse_elan = 1100,
        monture_duree = 30,
        monture_recharge = 6,
        -- Espace / Ctrl : part de la vitesse donnee a la montee et a la descente ; reactivite du pilotage (plus haut =
        -- la lance prend plus vite la vitesse voulue)
        monture_montee = 0.8,
        monture_acceleration = 4,
        -- le repos (touche « Se reposer sur la Chastiefol », P par defaut, 26/11) : la lance se couche a cette hauteur
        -- au-dessus du sol (place du porteur, en unites) et il s'y allonge, sans limite de temps (27/11 : 34 -> 46, le
        -- bras qui pend dans le vide ne frole plus le sol, la lance a hauteur de hanche comme sur l'image de Polio)
        repos_hauteur = 46,
        -- la lance de la parade (tout autour du porteur, rayon) et le moulinet arretent les projectiles qui y entrent :
        -- vitesse minimale du projectile, fenetre du moulinet (sec apres le depart du coup, a la cadence de base)
        roue_rayon = 72,
        moulinet_rayon_interception = 125,
        interception_vitesse_min = 200,
        moulinet_interception_debut = 0.12,
        moulinet_interception_fin = 0.5,
        -- la parade (clic droit tenu, 25/11 : une INVULNERABILITE) : la lance tournoie autour du porteur et rien ne
        -- l'atteint, de partout (degats, controles, saisies, genjutsu, brulure, vol de chakra), tant que la jauge tient.
        -- 26/11 (retour de Polio : des techniques se chargent plus longtemps que la garde ne tenait) : elle se tient tant
        -- que le clic droit est tenu (garde_limite 0) ; seules les attaques encaissees vident la jauge, une fois par
        -- attaquant et par garde_fenetre_attaque (une technique a plusieurs coups ne coute qu'une fois) ; vide, la garde
        -- tombe et ne se releve qu'a garde_reprise. Le porteur marche a garde_ralenti de sa vitesse et ne frappe pas.
        garde_max = 100,
        garde_limite = 0,             -- secondes de garde au plus, jauge pleine (0 = tant que le clic droit est tenu)
        garde_fenetre_attaque = 0.6,  -- un meme attaquant ne coute qu'une fois par tant de secondes
        garde_regen = 22,             -- jauge rendue par seconde, garde baissee
        garde_delai = 1.2,            -- secondes apres la garde avant qu'elle remonte
        garde_reprise = 35,           -- jauge a retrouver pour relever la garde
        garde_ralenti = 0.55,         -- part de la vitesse de marche pendant la garde
        garde_cout_coup = 4,          -- un coup de corps a corps encaisse
        garde_cout_technique = 8,     -- une technique ou un projectile encaisse
        garde_angle = 75,             -- parade parfaite : demi-angle de face
        parfaite_fenetre = 0.3,
        parfaite_recharge = 0.7,
        parfaite_etourdi = 0.6,
        parfaite_recul = 320,
        parfaite_leve = 120,
        parfaite_portee = 300,        -- au-dela, l'attaquant n'est ni etourdi ni repousse

        -- le panel (28/11/2026) : ce que la lance fait de ces nombres. La garde protege de partout (garde_angle ne sert
        -- qu'a la parade parfaite), sa jauge est un seuil pour la lever ; les bornes sont celles de la logique
        -- (CH.Cadence borne a x0,2-x6, les lames vont a 200 u/s au moins, la salve attend 0,4 s, l'ecart est borne a 1 s)
        -- et les pas tombent sur les valeurs par defaut (le repli commun donnait 7 a 72, 47 a 950, 1 a 1,2...).
        eq_libelles = {
            attackDelay = "Cadence : 0,5 = cadence de base (les cinq coups, le lancer et le moulinet suivent ce rapport)",
            garde_angle = "Parade parfaite : demi-angle de face ou l'attaquant est etourdi (la garde protege de partout)",
            garde_reprise = "Garde : jauge minimale pour la lever (videe, elle ne se releve qu'a ce seuil)",
            garde_delai = "Garde : secondes apres l'avoir baissee avant que la jauge remonte",
            garde_cout_coup = "Garde : jauge perdue par coup de corps a corps encaisse (une fois par attaquant et par fenetre)",
            garde_cout_technique = "Garde : jauge perdue par technique ou projectile encaisse (une fois par attaquant et par fenetre)",
        },
        eq_bornes = {
            attackDelay = { 0.1, 3, 0.01 },
            garde_delai = { 0, 20, 0.1 },
            lancer_portee = { 100, 4000, 10 },
            lancer_vitesse = { 300, 8000, 10 },
            lancer_largeur = { 0, 200, 1 },
            roue_rayon = { 0, 400, 1 },
            moulinet_rayon_interception = { 0, 600, 1 },
            vol_rayon = { 0, 300, 1 },
        },

        -- le porteur commande sa lance a mains nues : garde paume ouverte (pas la garde des grandes lames)
        anims = { idle = "hyuga_idle" },

        ability = {
            name = "Prolifération",
            description = "La lance se divise en une volée de lames de jade qui se déploient en éventail au-dessus du porteur, puis fondent l'une après l'autre sur la cible visée.",
            cooldown = 16,
            enabled = true,
            lames = 12,
            -- 24/11 (retour de Polio : « bien faite mais difficile a placer ») : 26 avant
            degats_lame = 40,
            vitesse_lames = 2300,
            portee_lames = 1400,
            delai_salve = 0.55,
            intervalle_lames = 0.045,
            guidage_lames = 420,
            etourdi_lame = 0.25,
            visee_lames = 14,          -- aide a la visee (demi-angle, degres)
            eq_bornes = {
                delai_salve = { 0.4, 5, 0.01 },
                intervalle_lames = { 0, 1, 0.005 },
                vitesse_lames = { 200, 8000, 10 },
            },
        },

        comboAnims = {
            {dmgMult = 1.0},
            {dmgMult = 1.05},
            {dmgMult = 1.1},
            {dmgMult = 1.3},
            {dmgMult = 1.9, isFinisher = true},
        },

        particles = {
            primary = "arkaia_swordhit_r_2",
            secondary = "arkaia_swordhit_r_2",
        },
    },

    -- RITA, la hache divine (kenjutsu/rita) : hache geante tenue d'une main, coups lourds de hache (montages de la
    -- hache de Jugo), degats portes par le soleil (midi_bonus a midi, nuit_mult la nuit). Ses trois techniques
    -- solaires sont dans RITA_TREE (sh_rita.lua), meme onglet du panel. E : Charge & Fire.
    ["ark_swep_rita"] = {
        name = "Rita",
        damage = 72,
        range = 150,
        attackDelay = 0.8,
        hullSize = 44,
        delayFromAnim = true,
        midi_bonus = 0.35,
        nuit_mult = 0.8,

        -- coups de hache d'un combattant humain (retour de Slayn : les gestes de Jugo donnaient une posture de bete) ;
        -- pas de bloc `anims` : garde et marche des grandes lames (arkaia_m_bigsword_idle_loop, combatant_walk)
        comboAnims = {
            {anim = "arkaia_m_sd_attack_99axe_slashup", speed = 1.1, dmgMult = 1.0},
            {anim = "arkaia_m_sd_attack_99axe_backblow_left", speed = 1.0, dmgMult = 1.1},
            {anim = "arkaia_m_sd_attack_99axe_slashshoulder", speed = 1.3, dmgMult = 1.25},
            {anim = "arkaia_m_sd_attack_99axe_slam", speed = 1.1, dmgMult = 1.9, isFinisher = true},
        },

        sounds = {
            primary = "slayn/arkaia/arkaia_rita/hache_touche_1.wav",
            secondary = "slayn/arkaia/arkaia_rita/hache_touche_2.wav",
        },

        particles = {
            primary = "arkaia_swordhit_r_2",
            secondary = "arkaia_swordhit_r_2",
        },

        ability = {
            name = "Charge & Fire",
            description = "Rita relache d'un coup la chaleur qu'elle a stockee : une vague de feu et de lumiere devant le porteur (brulure, eblouissement, recul). Sous l'Armure solaire, E rend invulnerable ; sur le Soleil cruel, E le lache.",
            cooldown = 22,
            enabled = true,
            degats = 160,
            rayon = 380,
            decalage = 90,
            recul = 520,
            brulure_duree = 5,
            brulure_tick = 1,
            brulure_degats = 10,
            aveugle_duree = 1.5,
            recul_haut = 260,
        },
    },

    -- LES DAGUES MAUDITES (kenjutsu/dagues, 29/11/2026) : deux dagues reliees par une chaine, tenues une dans chaque
    -- main. M1 = la Danse des chaines (quatre coups a moyenne portee, sh_dagues.lua : DG.COUPS), degats du kenjutsu
    -- portes par la Malediction des deux lames (passif : chakra bu tant qu'elles sont sorties, symboles qui
    -- s'allument, degats en plus). Les deux techniques (Capture maudite, Execution spectrale) sont dans DAGUES_TREE,
    -- meme onglet du panel. E (et clic droit) : rappeler la dague plantee apres une Capture esquivee.
    ["ark_swep_dagues_maudites"] = {
        name = "Les Dagues Maudites",
        -- garde basse des kunai (une dague dans chaque main), choisie au banc le 29/11
        anims = { idle = "arkaia_m_kunai_idle_loop" },
        damage = 58,
        range = 330,
        attackDelay = 0.5,
        hullSize = 20,
        malediction_drain = 4,
        malediction_drain_bonus = 1,
        malediction_montee = 0.011,
        malediction_par_touche = 0.02,
        malediction_descente = 0.05,
        malediction_bonus_degats = 0.15,
        -- retour de Noroi (29/11) : les lames maudites boivent aussi le chakra de ce qu'elles touchent
        malediction_vol_coup = 10,
        malediction_vol_technique = 20,
        malediction_vol_rendu = 0,
        eq_libelles = {
            damage = "Degats de base d'un coup de la Danse des chaines (x coup, x Malediction)",
            range = "Portee indicative de la Danse (les zones des coups sont dans sh_dagues.lua)",
            attackDelay = "Cadence de la Danse (0,5 = cadence de base ; plus haut = plus lent)",
            malediction_drain = "Malediction : chakra bu par seconde, dagues sorties",
            malediction_drain_bonus = "Malediction : drain en plus au niveau plein (1 = double)",
            malediction_montee = "Malediction : niveau gagne par seconde, dagues sorties (1 = plein)",
            malediction_par_touche = "Malediction : niveau gagne a chaque touche",
            malediction_descente = "Malediction : niveau perdu par seconde, dagues rangees",
            malediction_bonus_degats = "Malediction : degats en plus au niveau plein (0,15 = +15 %)",
            malediction_vol_coup = "Vol de chakra : par coup de la Danse et par coup de dague de l'Execution",
            malediction_vol_technique = "Vol de chakra : a la prise de la Capture et au coup de pied de l'Execution",
            malediction_vol_rendu = "Vol de chakra : part rendue au porteur (0 = perdu, 1 = tout pour lui)",
        },
        eq_bornes = {
            damage = { 0, 1000, 1 },
            range = { 50, 1000, 5 },
            attackDelay = { 0.25, 1, 0.01 },
            hullSize = { 4, 80, 1 },
            malediction_drain = { 0, 200, 0.5 },
            malediction_drain_bonus = { 0, 10, 0.05 },
            malediction_montee = { 0, 0.5, 0.001 },
            malediction_par_touche = { 0, 0.5, 0.005 },
            malediction_descente = { 0, 1, 0.005 },
            malediction_bonus_degats = { 0, 2, 0.01 },
            malediction_vol_coup = { 0, 500, 1 },
            malediction_vol_technique = { 0, 1000, 1 },
            malediction_vol_rendu = { 0, 1, 0.05 },
        },

        comboAnims = {
            {dmgMult = 1.0},
            {dmgMult = 1.0},
            {dmgMult = 1.25},
            {dmgMult = 1.6, isFinisher = true},
        },

        ability = {
            name = "Rappel de la dague",
            description = "Apres une Capture maudite esquivee, la dague reste plantee au bout de sa chaine : E (ou clic droit) la rappelle en main pour recommencer.",
            cooldown = 0,
            enabled = true,
        },
    },

    -- LES FAUCILLES DE LA SALAMANDRE (kenjutsu/kusarigama, 19/12/2026) : arme personnalisee, deux faucilles reliees
    -- par une longue chaine, une dans chaque main. M1 = quatre coups a moyenne et longue portee (sh_kusarigama.lua :
    -- KS.COUPS), chacun pose un cumul de venin (passif Moudoku, venin_* ci-dessous). E = Gorenougi, le seul coup
    -- special : cinq coups en eventail devant le porteur.
    ["ark_swep_kusarigama_salamandre"] = {
        name = "Les faucilles de la salamandre",
        -- garde basse des kunai (une faucille dans chaque main), comme les dagues
        anims = { idle = "arkaia_m_kunai_idle_loop" },
        damage = 48,
        range = 380,
        attackDelay = 0.5,
        hullSize = 20,
        portee_balayage = 260,
        portee_projection = 380,
        venin_max = 10,
        venin_degats = 2,
        venin_duree = 5,
        venin_baisse = 3,
        eq_libelles = {
            damage = "Degats de base d'un coup du M1 (x coup)",
            range = "Sans effet en jeu : la portee du M1 se regle par portee_balayage et portee_projection",
            attackDelay = "Cadence du M1 (0,5 = cadence de base ; plus haut = plus lent)",
            portee_balayage = "Portee des deux balayages du M1 (coups 1 et 2)",
            portee_projection = "Portee de la projection et du retour des faucilles (coups 3 et 4)",
            venin_max = "Venin : cumuls au plus sur une cible",
            venin_degats = "Venin : degats par seconde et par cumul",
            venin_duree = "Venin : duree pleine apres le dernier cumul pose (sec)",
            venin_baisse = "Venin : ensuite, un cumul perdu toutes les (sec)",
        },
        eq_bornes = {
            damage = { 0, 1000, 1 },
            range = { 50, 1000, 5 },
            attackDelay = { 0.25, 1, 0.01 },
            hullSize = { 4, 80, 1 },
            portee_balayage = { 100, 800, 5 },
            portee_projection = { 100, 800, 5 },
            venin_max = { 1, 30, 1 },
            venin_degats = { 0, 100, 0.5 },
            venin_duree = { 0.5, 30, 0.5 },
            venin_baisse = { 0.25, 30, 0.25 },
        },

        comboAnims = {
            {dmgMult = 1.0},
            {dmgMult = 1.0},
            {dmgMult = 1.2},
            {dmgMult = 1.5, isFinisher = true},
        },

        ability = {
            name = "Gorenōgi, l'éventail",
            description = "Cinq coups en éventail devant le porteur : la faucille balaie un arc de 120 degrés au bout de sa chaîne. Chaque coup fait une part d'un coup normal, et chaque ennemi touché reçoit trois cumuls de venin au total.",
            cooldown = 13,
            enabled = true,
            coups = 5,
            arc = 120,
            portee = 300,
            degats_part = 0.4,
            cumuls = 3,
            premier = 0.18,
            intervalle = 0.17,
            fin = 0.3,
            etourdi = 0.25,
            fige = 1,
            eq_libelles = {
                coups = "Nombre de coups de l'eventail",
                arc = "Ouverture de l'eventail (degres)",
                portee = "Portee de l'eventail (u)",
                degats_part = "Degats d'un coup : part d'un coup du M1 (0,4 = 40 %)",
                cumuls = "Cumuls de venin au total par ennemi touche",
                premier = "Premier coup apres l'appui (sec)",
                intervalle = "Intervalle entre deux coups (sec)",
                fin = "Retour de la faucille apres le dernier coup (sec)",
                etourdi = "Etourdissement de chaque coup (sec)",
                fige = "Porteur immobile pendant l'eventail (1 = oui, 0 = non)",
            },
            eq_bornes = {
                coups = { 1, 8, 1 },
                arc = { 20, 360, 5 },
                portee = { 50, 1200, 5 },
                degats_part = { 0, 3, 0.05 },
                cumuls = { 0, 10, 1 },
                premier = { 0, 2, 0.01 },
                intervalle = { 0.05, 1, 0.01 },
                fin = { 0, 2, 0.05 },
                etourdi = { 0, 3, 0.05 },
                fige = { 0, 1, 1 },
            },
        },
    },

    -- LE PILON DE POULET (kenjutsu/pilon, 27/11/2026) : gros pilon de viande facon manga, tenu par l'os d'une main.
    -- Clic gauche : coups courts de hache a une main, degats modestes, bruit de viande. Clic droit : une bouchee (infini),
    -- et le personnage grossit (ventre +ventre_par_bouchee, corpulence +1 toutes les corpulence_toutes bouchees,
    -- plafond `plafond_silhouette`) ; garde dans la fiche comme le chirurgien l'ecrit (sv_pilon.lua). Pas de coup
    -- special. Tous les nombres sont au panel (onglet sword_ark_swep_pilon).
    ["ark_swep_pilon"] = {
        name = "Pilon de poulet",
        -- garde de melee a une main de GMod : le pilon droit devant la poitrine, viande en haut (photos de Slayn) ;
        -- la garde des grandes lames posait la viande sur l'epaule, dans la tete (banc 27/11)
        anims = { idle = "idle_melee2" },
        damage = 14,
        range = 95,
        attackDelay = 0.55,
        hullSize = 24,
        delayFromAnim = true,

        bouchee_delai = 1.6,
        bouchee_duree = 1.05,
        bouchee_morsure = 0.75,
        -- emote « Manger une brochette » (13,8 s) : de 20 %, en x1,5 la viande est devant le visage de 0,7 a 1,0 s ;
        -- au-dela elle repasse derriere la tete, d'ou la coupe a 1,05 s (banc 27/11, gros plans pleine resolution)
        bouchee_anim_debut = 0.2,
        bouchee_anim_vitesse = 1.5,
        -- a la morsure, le pilon penche de 35 degres dans la main : la viande arrive devant la bouche (banc 27/11)
        bouchee_penche_y = 35,
        bouchee_penche_x = 0,
        ventre_par_bouchee = 1,
        corpulence_toutes = 3,
        plafond_silhouette = 10,
        deglutition_toutes = 3,

        comboAnims = {
            {anim = "arkaia_m_sd_attack_99axe_slashup", speed = 1.5, dmgMult = 1.0},
            {anim = "arkaia_m_sd_attack_99axe_backblow_left", speed = 1.4, dmgMult = 1.0},
            {anim = "arkaia_m_sd_attack_99axe_slashshoulder", speed = 1.5, dmgMult = 1.3, isFinisher = true},
        },

        sounds = {
            primary = "physics/flesh/flesh_squishy_impact_hard1.wav",
            secondary = "physics/flesh/flesh_squishy_impact_hard2.wav",
        },
    },

    -- LE MIROIR DU SOUVERAIN (kenjutsu/miroir) : ARTEFACT d'Uma Sabaku, porte a la ceinture (place et taille reglables
    -- au gizmo de l'inventaire), tenu au bras gauche une fois degaine (comme Leona). Arme de RESISTANCE (v4, 25/11/2026) :
    -- sorti, il retire `resistance_main` des degats ; garde au clic droit (large front qui suit l'adversaire le plus
    -- proche, jauge, garde brisee), poussee du bouclier au clic gauche en garde ; E en garde = Couronne Imperiale (dome
    -- qui encaisse sa reserve, `dome_pv` + `dome_pv_part` x PV max, puis cede), E hors garde = Sable Reflechi (vague
    -- qui chasse loin, pierres pleines). Pierres chargees par les coups pares et les techniques lancees. Tous les
    -- nombres ci-dessous sont au panel (onglet sword_ark_swep_miroir).
    ["ark_swep_miroir"] = {
        name = "Miroir du Souverain",
        damage = 38,
        range = 110,
        attackDelay = 0.7,
        hullSize = 40,
        delayFromAnim = true,

        -- degainer : temps pour qu'il se forme dans la main (sable) ; rien ne part avant
        degainer_duree = 0.75,
        -- la resistance du bouclier sorti : part des degats retiree (0,15 = -15 %), en plus de la garde et du dome
        resistance_main = 0.15,
        -- la garde (clic droit tenu)
        garde_max = 100,               -- jauge
        garde_cout_coup = 14,          -- un coup de corps a corps pare
        garde_cout_technique = 22,     -- une technique paree : ce cout de base...
        garde_cout_par_degat = 0.06,   -- ... plus tant par point de degat
        garde_meme_technique = 2.5,    -- une technique en plusieurs touches : cout de base a la 1re touche seulement (19/12)
        garde_regen = 16,              -- jauge rendue par seconde (garde baissee)
        garde_delai = 2,               -- secondes sans coup avant qu'elle remonte
        garde_brisee = 1.8,            -- etourdi quand elle se brise
        garde_brisee_immobile = 0.9,   -- ... dont tant de secondes cloue sur place (au plus garde_brisee)
        garde_reprise = 25,            -- apres une garde brisee : jauge a retrouver pour la relever
        garde_angle = 100,             -- demi-angle du front (degres) : au-dela, de dos, rien n'est pare
        garde_suivi_portee = 320,      -- le front suit l'adversaire le plus proche dans ce rayon (u) ; 0 = jamais
        garde_suivi_vitesse = 360,     -- ... en tournant d'au plus tant de degres par seconde
        garde_ralenti = 0.55,          -- vitesse en garde (fraction)
        parfaite_fenetre = 0.25,       -- lever juste avant l'impact
        parfaite_recharge = 0.8,
        parfaite_etourdi = 0.6,
        parfaite_recul = 380,
        parfaite_recul_haut = 120,
        parfaite_distance = 300,       -- l'attaquant plus loin n'est ni repousse ni etourdi
        -- la poussee du bouclier (clic gauche en garde)
        poussee_degats = 30,
        poussee_portee = 95,
        poussee_recul = 520,
        poussee_recul_haut = 140,
        poussee_etourdi = 0.35,
        poussee_delai = 0.1,           -- du clic au coup (le bouclier part devant)
        poussee_cout = 18,
        poussee_recharge = 1.4,
        -- les pierres
        pierres_charge = 5,            -- coups pares / techniques lancees pour les remplir
        charge_parade_delai = 0.5,     -- au plus une pierre par coup pare toutes les tant de secondes

        -- le panel (28/11/2026) : attackDelay ne regle rien ici (delayFromAnim : le M1 commun cale la cadence sur
        -- l'animation de chaque coup) ; bornes de la logique (boite de contact 4-96 u, au moins une pierre) et pas qui
        -- tombent sur les valeurs par defaut (le repli commun donnait 50 a la portee de 110, 1 a la recharge de 1,5)
        eq_libelles = {
            attackDelay = "Delai entre attaques : sans effet sur le Miroir (la cadence suit l'animation de chaque coup)",
            hullSize = "Coups de bouclier : demi-taille de la boite de contact (u)",
            garde_meme_technique = "Garde : une technique en plusieurs touches ne paie son cout de base qu'a la 1re touche paree (touches a moins de tant de s ; 0 = a chaque touche)",
            bouclier1_mult = "Coups de bouclier : 1er coup (bourrade), degats (x damage)",
            bouclier2_mult = "Coups de bouclier : 2e coup (revers), degats (x damage)",
            bouclier1_vitesse = "Coups de bouclier : 1er coup, vitesse du geste (regle aussi la cadence)",
            bouclier2_vitesse = "Coups de bouclier : 2e coup, vitesse du geste (regle aussi la cadence)",
        },
        eq_bornes = {
            range = { 0, 600, 5 },
            hullSize = { 4, 96, 1 },
            pierres_charge = { 1, 20, 1 },
            garde_delai = { 0, 20, 0.1 },
            garde_meme_technique = { 0, 10, 0.1 },
            bouclier1_mult = { 0, 5, 0.05 }, bouclier2_mult = { 0, 5, 0.05 },
            bouclier1_vitesse = { 0.5, 2, 0.05 }, bouclier2_vitesse = { 0.5, 2, 0.05 },
        },

        -- pas de bloc `anims` : postures du jeu guerrier (sh_miroir.lua, POSTURE_*), bouclier au bras gauche ; la garde
        -- (clic droit) le leve devant (ArkMiroirGarde, ark_swep_miroir.lua)

        -- coups de bouclier : bourrade puis revers du bouclier (jeu guerrier, choisis sur planches au banc). Degats
        -- (x damage) et vitesse du geste au panel : bouclierN_mult / bouclierN_vitesse, recopies dans comboAnims a chaque
        -- coup (ark_swep_miroir.lua) ; la vitesse regle aussi la cadence (delayFromAnim), bornee a 0,5-2 par le M1 commun
        bouclier1_mult = 1.0,
        bouclier1_vitesse = 1.45,
        bouclier2_mult = 1.35,
        bouclier2_vitesse = 1.2,
        comboAnims = {
            {anim = "arkaia_m_attack_chakrasword_01_shieldbash", speed = 1.45, dmgMult = 1.0},
            {anim = "tcook_frank_rpg_warrior_shieldattack02", speed = 1.2, dmgMult = 1.35, isFinisher = true},
        },

        sounds = {
            primary = "slayn/arkaia/arkaia_physics_surfaces/sand_impact_bullet3.wav",
            secondary = "slayn/arkaia/arkaia_physics_surfaces/sand_impact_bullet1.wav",
        },

        particles = {
            primary = "arkaia_swordhit_r_2",
            secondary = "arkaia_swordhit_r_2",
        },

        ability = {
            name = "Couronne / Sable Reflechi",
            description = "En garde : Couronne Imperiale, un dome de sable qui encaisse les coups a la place du porteur jusqu'a epuiser sa reserve. Hors garde, quand ses quatre pierres brillent (coups pares, techniques lancees) : Sable Reflechi, une vague qui chasse loin tout ce qui est devant lui. Peu de degats : resister, se degager.",
            cooldown = 1.5,
            enabled = true,
            -- Couronne Imperiale : reserve = dome_pv + dome_pv_part x PV max du porteur ; elle tient dome_duree secondes
            dome_pv = 1500, dome_pv_part = 0.25, dome_duree = 12, dome_rayon = 125, dome_recharge = 35, montee_dome = 0.55,
            dome_marge = 12,               -- au-dela du rayon, le porteur est dehors (le dome se rompt)
            repousse = 520, repousse_haut = 180,
            repousse_marge = 30,           -- au-dela du rayon, encore chasse a la levee du dome
            -- Sable Reflechi
            vague_degats = 90, vague_portee = 560, vague_angle = 65, vague_recul = 600, vague_recul_haut = 300,
            vague_delai = 0.55,
            vague_contact = 90,            -- sous cette distance, touche tout autour (hors cone)
            vague_recul_perte = 0.2,       -- part du recul perdue au bout de la portee
            eq_bornes = { cooldown = { 0, 60, 0.5 } },
        },
    },

    ["ark_swep_enma"] = {
        name = "Bâton d'Enma",
        damage = 190,
        range = 85,
        attackDelay = 1,

        ability = {
            name = "Extension d'Enma",
            description = "Le bâton s'allonge : portée des attaques accrue ET boost de dégâts pendant la durée de l'effet.",
            cooldown = 30,
            enabled = true,

            duration        = 20,
            extendedRange   = 300,
            activationDelay = 0.5,
            damageBonusPercent = 30,
        }
    },

    ["ark_swep_lame_hashira"] = {
        name = "Lame Hashira",
        damage = 180,
        range = 85,
        attackDelay = 1,

        ability = {
            name = "Séisme",
            description = "Plante la lame dans le sol et provoque un séisme de zone qui immobilise les ennemis.",
            cooldown = 25,
            enabled = true,

            seismeRadius = 400,
            seismeDamage = 350,
            stunDuration = 3.5,
        }
    },

    ["ark_swep_nuibari"] = {
        name = "Nuibari",
        damage = 130,
        range = 85,
        attackDelay = 1,

        ability = {
            name = "Perforation",
            description = "Transperce et coud les ennemis ensemble",
            cooldown = 50,
            enabled = true,

            detectionRadius = 400,
            stunDuration = 7,
            abilityDamage = 100,
            pullForce = 400,
            ropeDuration = 3,
        }
    },

    ["ark_swep_kabutowari"] = {
        name = "Kabutowari",
        damage = 195,
        range = 80,
        attackDelay = 1.2,

        ability = {
            name = "Brise-Armure",
            description = "Un coup dévastateur qui brise la garde et étourdit.",
            cooldown = 15,
            enabled = true,

            guardBreak = true,
            aoeRadius = 200,
            aoeDamage = 400,
            stunDuration = 6,
        },

        animations = {
            primary = "ark_kabutowari_slash_1",
            secondary = "ark_kabutowari_slash_2",
        }
    },

    ["ark_swep_kiba"] = {
        name = "Kiba",
        damage = 160,
        range = 75,
        attackDelay = 1,

        ability = {
            name = "Foudre Jumelle",
            description = "Déchaîne la puissance de la foudre",
            cooldown = 12,
            enabled = true,
        }
    },

    ["ark_swep_gunbai"] = {
        name = "Gunbai",
        damage = 225,
        range = 95,
        attackDelay = 1,

        ability = {
            name = "Renvoi de Technique",
            description = "Renvoie les techniques ennemies",
            cooldown = 60,
            enabled = true,

            duration = 10,
        }
    },

    ["ark_swep_eventail"] = {
        name = "Éventail",
        damage = 250,
        range = 90,
        attackDelay = 1,
        primaryCooldown = 2,
        secondaryCooldown = 5,

        ability = {
            name = "Rafale Tranchante",
            description = "Déchaîne une rafale de vent tranchante qui repousse et blesse les ennemis.",
            cooldown = 20,
            enabled = true,

            aoeRadius = 400,
            aoeDamage = 300,
            knockbackForce = 1200,
        },

        animations = {
            primary = "ark_eventail_atk1",
            secondary = "ark_eventail_atk2",
        },

        sounds = {
            primary = "slayn/arkaia/arkaia_futon/futon2.wav",
            secondary = "slayn/arkaia/arkaia_futon/futon4.wav",
        }
    },

    ["ark_swep_griffes"] = {
        name = "Griffes",
        damage = 160,
        range = 75,
        attackDelay = 0.9,

        ability = {
            name = "Griffes Sanglantes",
            description = "Envoie des lames de chakra et fait saigner les ennemis.",
            cooldown = 15,
            enabled = true,

            damage = 150,
            range = 400,
            bleedDamage = 50,
            bleedDuration = 10,
        },

        particles = {
            primary = "arkaia_swordhit_r_2",
            secondary = "arkaia_swordhit_r_2",
        },

        animations = {
            primary = "ark_griffes_atk1",
            secondary = "ark_griffes_atk2",
        }
    },

    ["ark_swep_kaguya_sword"] = {
        name = "Danse de la Clématite",
        damage = 250,
        range = 80,
        attackDelay = 0.45,
    },

    -- Epee de la TECHNIQUE DE CLAN Kaguya (kaguya_colonne). Entree DISTINCTE de l'item
    -- ci-dessus : meme valeurs de depart, mais cles ARK_EQ separees
    -- (ark_swep_kaguya_colonne_*) -> nerfable independamment de l'epee-objet.
    ["ark_swep_kaguya_colonne"] = {
        name = "Danse de la Clématite (Clan)",
        damage = 250,
        range = 80,
        attackDelay = 0.45,
    },

    ["ark_swep_flute"] = {
        name = "Flûte à Son",
        damage = 250,
        range = 300,
        attackDelay = 1.2,
        primaryCooldown = 2,
        secondaryCooldown = 4,

        secondaryDamage = 200,
        secondaryRadius = 250,

        ability = {
            name = "Requiem Sonore",
            description = "Joue une mélodie qui crée une zone sonore rendant la vue floue aux ennemis.",
            cooldown = 25,
            -- Coup special retire du jeu (decision de Toshi, 08/12/2026).
            enabled = false,

            aoeRadius = 500,
            blurDuration = 30.0,
        },

        sounds = {
            primary = "slayn/arkaia/arkaia_raimei/raimei2.wav",
            secondary = "slayn/arkaia/arkaia_raimei/raimei6.wav",
            ability = "slayn/arkaia/arkaia_flute/ark_k2.mp3",
        }
    },

    ["ark_swep_epee_brume"] = {
        -- Nom affiche partout en jeu = "Pipe" / "Pipe à brume" (item pipe_a_brume,
        -- SWEP.PrintName = "Pipe"). Le nom legacy "Epee de la Brume" classait l'entree du
        -- panel d'equilibrage sous "E" : elle existait mais etait introuvable au "P".
        -- Les cles ARK_EQ sont basees sur la CLASSE, pas sur le nom -> les overrides
        -- deja enregistres (ark_swep_epee_brume_*) survivent au renommage.
        name = "Pipe à brume",
        damage = 170,
        range = 80,
        attackDelay = 1,

        ability = {
            name = "Nuage Toxique",
            description = "Invoque un nuage de fumee toxique qui empoisonne les ennemis alentour.",
            cooldown = 45,
            enabled = true,

            cloudRadius = 300,
            cloudDamage = 70,
            cloudDuration = 10,
            tickRate = 1,
        },

        comboAnims = {
            {anim = "ark_katana_hit_1", speed = 1.3, dmgMult = 1.0},
            {anim = "ark_katana_hit_2", speed = 1.1, dmgMult = 1.0},
            {anim = "ark_katana_hit_3", speed = 1.0, dmgMult = 1.1},
            {anim = "ark_katana_hit_4", speed = 1.0, dmgMult = 1.2},
            {anim = "ark_katana_combo_1", speed = 1.2, dmgMult = 1.5, isFinisher = true},
            {anim = "ark_katana_combo_2", speed = 0.8, dmgMult = 2.0, isFinisher = true},
        },

        particles = {
            primary = "arkaia_swordhit_r_2",
            secondary = "arkaia_swordhit_r_2",
        },
    },

    ["ark_swep_epee_flamme"] = {
        name = "Epee de la Flamme",
        damage = 170,
        range = 80,
        attackDelay = 1,

        ability = {
            name = "Brasier Incinerateur",
            description = "Emet une grande quantite de feu autour du porteur, incinerant tout ce qui s'en approche. Un faisceau lumineux vertical s'eleve via la sphere verte au bout de la lame.",
            cooldown = 45,
            enabled = true,

            cloudRadius = 300,
            cloudDamage = 70,
            cloudDuration = 10,
            tickRate = 1,

            beamDuration = 5,
        },

        comboAnims = {
            {anim = "ark_katana_hit_1", speed = 1.3, dmgMult = 1.0},
            {anim = "ark_katana_hit_2", speed = 1.1, dmgMult = 1.0},
            {anim = "ark_katana_hit_3", speed = 1.0, dmgMult = 1.1},
            {anim = "ark_katana_hit_4", speed = 1.0, dmgMult = 1.2},
            {anim = "ark_katana_combo_1", speed = 1.2, dmgMult = 1.5, isFinisher = true},
            {anim = "ark_katana_combo_2", speed = 0.8, dmgMult = 2.0, isFinisher = true},
        },

        particles = {
            primary = "arkaia_swordhit_r_2",
            secondary = "arkaia_swordhit_r_2",
        },
    },

    ["ark_swep_faux_saiya"] = {
        name = "Faux Saiya",
        damage = 150,
        range = 90,
        attackDelay = 1,

        ability = {
            name = "Jugement de Saiya",
            description = "Propulse la cible vers le haut puis la fracasse au sol.",
            cooldown = 30,
            enabled = true,

            dashDistance = 1500,

            launchVelocity = 700,
            aerialHits = 3,
            aerialHitDamage = 80,

            finishDamage = 200,
            slamVelocity = 600,
            stunDuration = 2.5,
        },

        comboAnims = {
            {anim = "ark_katana_hit_1", speed = 1.2, dmgMult = 1.0},
            {anim = "ark_katana_hit_2", speed = 1.1, dmgMult = 1.0},
            {anim = "ark_katana_hit_3", speed = 1.0, dmgMult = 1.1},
            {anim = "ark_katana_hit_4", speed = 1.0, dmgMult = 1.2},
            {anim = "ark_katana_combo_1", speed = 1.1, dmgMult = 1.5, isFinisher = true},
            {anim = "ark_katana_combo_2", speed = 0.8, dmgMult = 2.0, isFinisher = true},
        },

        particles = {
            primary = "arkaia_swordhit_r_2",
            secondary = "arkaia_swordhit_r_2",
        },

        bleed = {
            damagePerTick = 15,
            tickRate = 1,
            duration = 8,
        },
    },

    ["ark_swep_madara_sword"] = {
        name = "Faux de Madara",
        damage = 185,
        range = 85,
        attackDelay = 1,

        ability = {
            name = "Lame de Madara",
            description = "Dash vers la cible, multi-hit au sol, propulsion aerienne, combo aerien puis slam au sol avec stun.",
            cooldown = 35,
            enabled = true,

            dashDistance = 1500,

            groundHits = 3,
            groundHitDamage = 30,

            launchVelocity = 600,
            aerialHits = 4,
            aerialHitDamage = 25,

            finishDamage = 80,
            slamVelocity = 500,
            stunDuration = 3.0,
        },

        comboAnims = {
            {anim = "ark_katana_hit_1", speed = 1.3, dmgMult = 1.0},
            {anim = "ark_katana_hit_2", speed = 1.1, dmgMult = 1.0},
            {anim = "ark_katana_hit_3", speed = 1.0, dmgMult = 1.1},
            {anim = "ark_katana_hit_4", speed = 1.0, dmgMult = 1.2},
            {anim = "ark_katana_combo_1", speed = 1.2, dmgMult = 1.5, isFinisher = true},
            {anim = "ark_katana_combo_2", speed = 0.8, dmgMult = 2.0, isFinisher = true},
        },

        particles = {
            primary = "arkaia_swordhit_r_2",
            secondary = "arkaia_swordhit_r_2",
        },
    },

    ["ark_swep_lame_chakra"] = {
        name = "Lame de Chakra",
        damage = 80,
        range = 65,
        attackDelay = 0.6,

        ability = {
            name = "Canalisation des lames",
            description = "+20% dégâts et +60% vitesse d'attaque ; retire du chakra au porteur à chaque hit. Aura bleue.",
            cooldown = 18,
            duration = 12,
            damage_bonus_pct = 0.2,
            attack_speed_bonus_pct = 0.6,
            chakra_on_hit = 14,
            surge_particle = "arkaia_trail_chakra_run",
            enabled = true,
        },

        comboAnims = {
            {anim = "ark_katana_hit_1", speed = 1.5, dmgMult = 1.0},
            {anim = "ark_katana_hit_2", speed = 1.4, dmgMult = 1.0},
            {anim = "ark_katana_hit_3", speed = 1.3, dmgMult = 1.1},
            {anim = "ark_katana_hit_4", speed = 1.2, dmgMult = 1.2},
            {anim = "ark_katana_combo_1", speed = 1.5, dmgMult = 1.3, isFinisher = true},
            {anim = "ark_katana_combo_2", speed = 1.0, dmgMult = 1.8, isFinisher = true},
        },

        particles = {
            primary = "arkaia_slashhit_helper_1_2",
            secondary = "arkaia_slashhit_helper_2_2",
        },
    },

    ["ark_swep_persee"] = {
        name = "Kurayami",
        damage = 170,
        range = 85,
        attackDelay = 1,

        ability = {
            name = "Flamme Noire",
            description = "Un gros slash au sol qui envoie une trainée de flammes noires en ligne droite. DOT + Stun à l'impact.",
            cooldown = 22,
            damage_bonus_pct = 0.0,
            impactDamage = 120,
            dotDamage = 25,
            dotTicks = 6,
            dotInterval = 0.5,
            stunDuration = 2.0,
            trailLength = 800,
            trailSegments = 8,
            trailWidth = 80,
            enabled = true,
        },

        comboAnims = {
            {anim = "ark_katana_hit_1", speed = 1.3, dmgMult = 1.0},
            {anim = "ark_katana_hit_2", speed = 1.1, dmgMult = 1.0},
            {anim = "ark_katana_hit_3", speed = 1.0, dmgMult = 1.1},
            {anim = "ark_katana_hit_4", speed = 1.0, dmgMult = 1.2},
            {anim = "ark_katana_combo_1", speed = 1.2, dmgMult = 1.5, isFinisher = true},
            {anim = "ark_katana_combo_2", speed = 0.8, dmgMult = 2.0, isFinisher = true},
        },

        particles = {
            primary = "arkaia_swordhit_r_2",
            secondary = "arkaia_swordhit_r_2",
        },
    },

    ["ark_swep_shinobu_no_kata"] = {
        name = "Shinobu No Kata",
        damage = 100,
        range = 82,
        attackDelay = 1,

        -- Le coup special de la Faux de Yoko : meme vague, mais SA recharge.
        -- La recharge se range sous `name` : un nom distinct = deux recharges.
        ability = {
            name = "Vague du Shinobu",
            description = "Envoie une vague noire au sol qui stun la cible et te tp derriere elle",
            -- Memes valeurs que la Faux de Yoko sur le site (4 octobre 2026).
            cooldown = 30,
            enabled = true,

            waveSpeed     = 1500,
            waveLifetime  = 1.6,
            waveHitRadius = 90,
            stunDuration  = 1.5,
            hitDamage     = 130,
            tpOffset      = 60,
            -- la vague ne se pare pas (garde et parade F d'ark_toshi) : demande de Toshi, 27/11/2026
            imparable     = true,
            -- geste deux fois plus vif que celui de la faux (2,33 s), coupe par l'action suivante
            animVitesse   = 2,
            animMini      = 0.25,
        },

        comboAnims = {
            {anim = "ark_katana_hit_1", speed = 1.3, dmgMult = 1.0},
            {anim = "ark_katana_hit_2", speed = 1.1, dmgMult = 1.0},
            {anim = "ark_katana_hit_3", speed = 1.0, dmgMult = 1.1},
            {anim = "ark_katana_hit_4", speed = 1.0, dmgMult = 1.2},
            {anim = "ark_katana_combo_1", speed = 1.2, dmgMult = 1.5, isFinisher = true},
            {anim = "ark_katana_combo_2", speed = 0.8, dmgMult = 2.0, isFinisher = true},
        },

        particles = {
            primary = "arkaia_swordhit_r_2",
            secondary = "arkaia_swordhit_r_2",
        },
    },

    ["ark_swep_epee_foudre"] = {
        name = "Epée de la Foudre",
        damage = 130,
        range = 80,
        attackDelay = 1,

        ability = {
            name = "Eclair de Raijin",
            description = "Le porteur s'electrifie et fonce devant lui, foudroyant tout sur sa trajectoire. Des qu'une cible joueur est touchee en premier sur la ligne, vous vous teleportez instantanement derriere elle. Stun court a l'impact.",
            cooldown = 16,
            enabled = true,
            damage    = 110,
            dashRange = 600,
            hitHull   = 80,
            stunDur   = 0.8,
        },

        comboAnims = {
            {anim = "ark_katana_hit_1", speed = 1.3, dmgMult = 1.0},
            {anim = "ark_katana_hit_2", speed = 1.1, dmgMult = 1.0},
            {anim = "ark_katana_hit_3", speed = 1.0, dmgMult = 1.1},
            {anim = "ark_katana_hit_4", speed = 1.0, dmgMult = 1.2},
            {anim = "ark_katana_combo_1", speed = 1.2, dmgMult = 1.5, isFinisher = true},
            {anim = "ark_katana_combo_2", speed = 0.8, dmgMult = 2.0, isFinisher = true},
        },

        particles = {
            primary = "arkaia_swordhit_r_2",
            secondary = "arkaia_swordhit_r_2",
        },
    },

    ["ark_swep_epee_foudre_rare"] = {
        name = "Epée de Foudre",
        damage = 120,
        range = 80,
        attackDelay = 1,

        ability = {
            name = "Trainée de Foudre",
            description = "Lance une trainée de foudre au sol vers le crosshair, inflige des degats et etourdit 1s les cibles prises dedans.",
            cooldown = 16,
            enabled = true,
            damage = 110,
            startupDelay = 0.60,
            stunDur = 1.0,
            trailLength = 900,
            trailSegments = 10,
            trailWidth = 95,
        },

        comboAnims = {
            {anim = "ark_katana_hit_1", speed = 1.3, dmgMult = 1.0},
            {anim = "ark_katana_hit_2", speed = 1.1, dmgMult = 1.0},
            {anim = "ark_katana_hit_3", speed = 1.0, dmgMult = 1.1},
            {anim = "ark_katana_hit_4", speed = 1.0, dmgMult = 1.2},
            {anim = "ark_katana_combo_1", speed = 1.2, dmgMult = 1.5, isFinisher = true},
            {anim = "ark_katana_combo_2", speed = 0.8, dmgMult = 2.0, isFinisher = true},
        },

        particles = {
            primary = "arkaia_swordhit_r_2",
            secondary = "arkaia_swordhit_r_2",
        },
    },

    ["ark_swep_scellement_de_feu"] = {
        name        = "Scellement du feu",
        damage      = 5,
        range       = 60,
        attackDelay = 0.8,

        ability = {
            name        = "Libération des flammes violettes",
            description = "Libère des flammes violettes pendant 25 secondes. Les ennemis à proximité subissent un ralentissement et une brûlure de 25 à 35 dégâts/s pendant 5s. L'effet se réinitialise si la cible reste dans les flammes.",
            cooldown    = 18,
            enabled     = true,

            -- M1 : slash de feu
            slashDamage  = 25,
            slashRange   = 150,
            slashRadius  = 90,
            burnDuration = 8,
            burnTick     = 1,
            burnDmgTick  = 6,

            -- SPE : flammes violettes
            speDuration    = 25,
            speRadius      = 200,
            speBurnDuration = 5,
            speBurnDmgMin  = 25,
            speBurnDmgMax  = 35,
            slowMult       = 0.55,
        },

        comboAnims = {
            {anim = "ark_katana_hit_1",   speed = 1.3, dmgMult = 1.0},
            {anim = "ark_katana_hit_2",   speed = 1.1, dmgMult = 1.0},
            {anim = "ark_katana_hit_3",   speed = 1.0, dmgMult = 1.1},
            {anim = "ark_katana_combo_1", speed = 1.2, dmgMult = 1.0, isFinisher = true},
        },
    },

    ["ark_swep_fuma_shuriken"] = {
        name = "Shuriken Fuma",
        damage = 42,
        range = 72,
        attackDelay = 1,

        ability = {
            name = "Lancer du Shuriken",
            description = "Projette le shuriken (crosshair). Il vous téléporte sur lui dès qu'il touche un mur ou un ennemi. Pendant le vol, E vous téléporte à sa position.",
            cooldown = 14,
            enabled = true,
            throw_delay = 0.58,
            throw_anim_speed = 1,
            projectile_speed = 2800,
            spin_rate = 720,
            model_pitch_tilt = 0,
            teleport_wall_pull = 44,
            hit_damage = 80,
            teleport_damage = 70,
            teleport_max_range = 3800,

            -- 1 = le teleport part tout seul des que le shuriken se plante (mur
            -- ou ennemi). 0 = ancien comportement, il faut presser E.
            auto_teleport = 1,
            -- 1 = le teleport automatique applique teleport_damage, comme un E
            -- manuel. 0 = seul hit_damage porte sur le chemin automatique.
            auto_teleport_damage = 1,
            -- Secondes entre deux tentatives quand le teleport automatique est
            -- refuse (joueur agrippe, KO, pas de place a l'arrivee). Les refus
            -- sont tous passagers. 0 = un seul essai, comportement d'origine.
            auto_teleport_retry = 0.25,
            -- Rayon de recherche d'une place libre autour du point d'arrivee
            -- (HU). 0 = arrivee exacte ou rien. Ne jamais monter au-dela d'une
            -- petite valeur : c'est un teleport gratuit par-dessus le teleport.
            teleport_clearance_radius = 64,

            recover_timeout = 10,
        },

        comboAnims = {
            {anim = "ark_katana_hit_1", speed = 1.3, dmgMult = 1.0},
            {anim = "ark_katana_hit_2", speed = 1.1, dmgMult = 1.0},
            {anim = "ark_katana_hit_3", speed = 1.0, dmgMult = 1.1},
            {anim = "ark_katana_hit_4", speed = 1.0, dmgMult = 1.2},
            {anim = "ark_katana_combo_1", speed = 1.2, dmgMult = 1.5, isFinisher = true},
            {anim = "ark_katana_combo_2", speed = 0.8, dmgMult = 2.0, isFinisher = true},
        },

        particles = {
            primary = "arkaia_swordhit_r_2",
            secondary = "arkaia_swordhit_r_2",
        },
    },

    ["ark_swep_bubulle"] = {
        name        = "Bubulle",
        damage      = 45,
        range       = 85,
        attackDelay = 0.45,

        -- Jet de Bulle (clic gauche)
        bulletDamage      = 40,
        bulletChakraDrain = 25,
        bulletSpeed       = 800,
        bulletMaxDist     = 2500,
        bulletFireDelay   = 0.5,
        bulletHitRadius   = 70,

        ability = {
            name        = "Bulle Protectrice",
            description = "Enveloppe le joueur dans une bulle protectrice qui le fait léviter et le régénère.",
            enabled     = true,
            cooldown    = 30,
            duration      = 15,     -- 0 = illimitee (la bulle ne tombe alors qu'au seuil de degats)
            dmgThreshold  = 300,
            speedBonus    = 350,
            hoverHeight   = 132,
            particleZ     = 36,
            regenHP       = 8,
            regenChakra   = 15,
            regenInterval = 1.0,
        },
    },

    -- ── RYŪSETSUKA (竜雪華) — LE GLACIER QUI DORT SOUS LE SOL ──────────────
    --
    --  Refonte de decembre 2026 : un seul coup special, ZERO ABSOLU (choix de
    --  Slayn, 10/12). La lame plantee etend un lac de glace noire cerne
    --  d'aiguilles : qui y bouge gele, qui s'arrete degele. E une seconde fois
    --  (ou la fin du temps) fait tout eclater. Code : kenjutsu/ryusetsuka/
    --  (aucune entite). 40 unites = 1 m.
    --
    --  LES CLES SONT NOUVELLES, EXPRES. Le panel garde des reglages de
    --  l'ancien coup (degats, danseRayon 300...) : les reprendre ecraserait un
    --  lac de 1280 u de rayon.
    ["ark_swep_ryusetsuka"] = {
        name = "Ryūsetsuka",
        damage = 175,
        -- « Un peu superieure a un katana basique » : le katana est a 80, les
        -- lames de vent qui prolongent la lame valent douze unites de plus.
        range = 92,
        attackDelay = 0.95,

        comboAnims = {
            {anim = "ark_katana_hit_1",   speed = 1.35, dmgMult = 1.0},
            {anim = "ark_katana_hit_2",   speed = 1.2,  dmgMult = 1.0},
            {anim = "ark_katana_hit_3",   speed = 1.1,  dmgMult = 1.1},
            {anim = "ark_katana_hit_4",   speed = 1.1,  dmgMult = 1.2},
            {anim = "ark_katana_combo_1", speed = 1.25, dmgMult = 1.5, isFinisher = true},
            {anim = "ark_katana_combo_2", speed = 0.9,  dmgMult = 1.9, isFinisher = true},
        },

        -- `finisher` est lu par la base et ECRASE primary/secondary sur les
        -- deux dernieres etapes du combo : les trois valent la meme chose.
        particles = {
            primary   = "arkaia_hit_spe_01_2",
            secondary = "arkaia_hit_spe_01_2",
            finisher  = "arkaia_hit_spe_01_2",
        },

        -- ── LE GEL ────────────────────────────────────────────────────────
        --  Chaque coup remplit la jauge de Gel de la cible (1 = pleine). Plus
        --  elle monte, plus la cible est lente ; pleine, la cible est prise
        --  dans un bloc de glace (voir `ability`).
        gelCoup = 0.17,
        eq_libelles = { gelCoup = "Gel : part de la jauge remplie par un coup de lame (0,17 = 17 %)" },
        eq_bornes   = { gelCoup = { 0, 1, 0.01 } },

        -- ── LE COUP SPECIAL : ZERO ABSOLU ─────────────────────────────────
        ability = {
            name        = "Zéro Absolu",
            description = "La lame plantée réveille un lac de glace noire de 32 m, cerné d'aiguilles. Dedans, on est ralenti, les mudras traînent et l'on gèle peu à peu, plus vite en bougeant. Un second appui rengaine la lame : un silence, puis tout éclate.",
            cooldown    = 60,
            enabled     = true,

            -- 32 m de rayon ; 1 s d'annonce, 2 s de montee, 8 s de regne.
            zeroRayon   = 1280,
            zeroAnnonce = 1,
            zeroMontee  = 2,
            zeroDuree   = 8,

            -- Sur le lac, d'office (Slayn, 10/12 : « ceux qui sont dans la
            -- zone, ils soient geles, ralentis automatiquement ») : -30 % de
            -- vitesse, mudras 25 % plus longs, et la jauge monte meme immobile
            -- (pleine en 10 s), plus vite en bougeant (3 s).
            zeroRalenti  = 0.30,
            zeroMudras   = 0.25,
            gelZone      = 0.10,
            gelMouvement = 0.22,
            gelDash      = 0.15,
            -- Hors du lac et sans nouveau coup, le givre fond apres ce repit.
            gelRepit     = 2,
            gelFonte     = 0.12,
            -- Jauge presque pleine, la cible garde au moins 40 % de sa vitesse.
            gelPlancher  = 0.40,

            -- Le bloc : 2 s au plus (borne dure), compte dans le budget
            -- d'etourdissement. Le porteur le brise = degats ; un allie de la
            -- cible le brise = libre. Puis aucun bloc pendant `blocRepit`.
            -- blocActif 0 : la jauge pleine ralentit au plus fort, sans bloc.
            blocActif  = 1,
            blocDuree  = 2,
            blocDegats = 280,
            blocRepit  = 10,

            -- L'eclatement : `eclatMini` de ses degats pour un corps sans
            -- givre, tout pour un corps gele ou pris.
            eclatDegats    = 420,
            eclatMini      = 0.35,
            eclatRecul     = 500,
            eclatReculHaut = 240,

            eq_libelles = {
                zeroRayon    = "Lac : rayon de la zone (u, 40 = 1 m)",
                zeroAnnonce  = "Lac : annonce, lame plantee, avant que le gel parte (sec)",
                zeroMontee   = "Lac : montee de la glace et des aiguilles (sec)",
                zeroDuree    = "Lac : duree une fois la couronne debout (sec)",
                zeroRalenti  = "Lac : ralentissement d'office sur le lac (0,30 = -30 % de vitesse)",
                zeroMudras   = "Lac : mudras plus lents sur le lac (0,25 = +25 % de temps)",
                gelZone      = "Gel : jauge remplie par seconde sur le lac, meme immobile (0,10 = 10 %)",
                gelMouvement = "Gel : jauge remplie EN PLUS par seconde en bougeant sur le lac (0,22 = 22 %)",
                gelDash      = "Gel : jauge remplie par un dash sur le lac",
                gelRepit     = "Gel : hors du lac, temps avant que le givre fonde (sec)",
                gelFonte     = "Gel : hors du lac, jauge videe par seconde",
                gelPlancher  = "Gel : vitesse minimale gardee, jauge pleine (0,40 = 40 %)",
                blocActif    = "Bloc de glace : jauge pleine, la cible est prise (1 = oui, 0 = non)",
                blocDuree    = "Bloc de glace : duree de l'etourdissement (sec, 2 au plus)",
                blocDegats   = "Bloc de glace : degats quand le porteur le brise",
                blocRepit    = "Bloc de glace : temps avant d'en reprendre un (sec)",
                eclatDegats  = "Eclatement : degats sur un corps gele",
                eclatMini    = "Eclatement : part des degats sur un corps sans givre (0,35 = 35 %)",
                eclatRecul   = "Eclatement : recul vers l'exterieur",
                eclatReculHaut = "Eclatement : recul vers le haut",
            },
            eq_bornes = {
                zeroRayon    = { 300, 2000, 20 },
                zeroAnnonce  = { 0.3, 3, 0.1 },
                zeroMontee   = { 0.5, 5, 0.1 },
                zeroDuree    = { 0.5, 30, 0.5 },
                zeroRalenti  = { 0, 0.95, 0.01 },
                zeroMudras   = { 0, 2, 0.05 },
                gelZone      = { 0, 2, 0.01 },
                gelMouvement = { 0, 2, 0.01 },
                gelDash      = { 0, 1, 0.01 },
                gelRepit     = { 0, 20, 0.5 },
                gelFonte     = { 0, 2, 0.01 },
                gelPlancher  = { 0.05, 1, 0.01 },
                blocActif    = { 0, 1, 1 },
                blocDuree    = { 0.2, 2, 0.1 },
                blocDegats   = { 0, 3000, 5 },
                blocRepit    = { 0, 60, 1 },
                eclatDegats  = { 0, 5000, 5 },
                eclatMini    = { 0, 1, 0.05 },
                eclatRecul   = { 0, 3000, 10 },
                eclatReculHaut = { 0, 2000, 10 },
            },
        }
    },

    -- ── LA PERCEUSE — COUP SPECIAL DU KENJUTSU EXPERT ─────────────────────
    --
    --  CETTE ENTREE N'EST PAS UNE ARME. Aucun SWEP ne porte cette classe :
    --  c'est le coup special que prend le katana de forge (T1 a T4) quand son
    --  porteur a la voie de l'expert, a la place de la Frappe Rapide
    --  (kenjutsu/classic/sv_expert_perceuse.lua, routage dans
    --  ARK_SWORD_ABILITIES:ActivateAbility). Elle vit ici pour que le panneau
    --  d'equilibrage publie ses valeurs et son cooldown comme ceux des autres
    --  coups speciaux ; `coupSpecialSeul` la signale aux listes d'armes (les
    --  commandes du staff) qui ne doivent pas la proposer.
    --
    --  NOM DE COOLDOWN PROPRE : les cooldowns sont keyes par `ability.name`,
    --  la Perceuse et la Frappe Rapide ne partagent donc pas le leur.
    --
    --  Aucun champ numerique hors de `ability` : le panneau publierait une
    --  « degats de lame » ou une « portee » qu'aucune arme ne lit.
    ["ark_ken_expert_perceuse"] = {
        name = "Perceuse (Kenjutsu Expert)",
        coupSpecialSeul = true,

        ability = {
            name        = "Perceuse",
            description = "Ruée en vrille, lames en avant : emporte le premier corps touché et le perce jusqu'au dernier coup. Imparable à la garde.",
            -- Valeur de depart, a regler au panneau (celle de la Frappe Rapide).
            cooldown    = 15,
            enabled     = true,

            -- Le temps de se mettre en vrille, puis la ruee elle-meme.
            perceuse_armement     = 0.16,
            perceuse_duree        = 2,
            -- Sur place apres la ruee, le temps du geste de fin.
            perceuse_recuperation = 0.18,
            -- Vitesse de la ruee (u/s), et ce que la souris peut la faire
            -- tourner (degres par seconde, et inclinaison haut/bas maximale).
            perceuse_vitesse      = 520,
            perceuse_rotation     = 210,
            perceuse_inclinaison  = 40,
            -- Les contacts : un toutes les `intervalle` secondes, au plus
            -- `hits`, chacun de `damage_per_hit` ; le dernier est le coup lourd.
            perceuse_intervalle   = 0.09,
            perceuse_hits         = 20,
            perceuse_damage_per_hit = 1.6,
            -- La prise : distance maximale entre les deux corps au contact.
            perceuse_prise        = 110,
            -- L'emport : la victime flotte devant la ruee, a au moins
            -- `emport` unites (ou la somme des deux gabarits plus
            -- `emport_marge`) ; elle rattrape a `vitesse + rattrapage` et
            -- tombe de la ruee au-dela de `ecart_max`.
            perceuse_emport       = 120,
            perceuse_emport_marge = 60,
            perceuse_ecart_max    = 160,
            perceuse_rattrapage   = 480,
            -- Recul de la camera du lanceur pendant la Perceuse (unites, a
            -- plat derriere lui). 0 = camera habituelle.
            perceuse_cam_recul    = 120,
        },
    },

    -- ── KUNAI DU DIEU DE LA FOUDRE (weapon_ark_minato_kunai, addon ark_minato) ──
    --
    --  Pas de lame : clic gauche = enchainement du moteur ARK_AA (style Minato),
    --  clic droit = lancer un kunai, E = teleportation, R = ramasser (techniques
    --  de la categorie Hiraishin, a apprendre). Aucun coup special.
    --  damageMult multiplie les coups de l'enchainement, ecrits de 7 a 18
    --  (finisseur) : a 4, de 28 a 72, l'ordre d'une lame.
    ["weapon_ark_minato_kunai"] = {
        name        = "Kunai du Dieu de la Foudre",
        damage      = 30,
        range       = 85,
        attackDelay = 0.45,
        damageMult  = 4,
    },

    -- LA PIECE D'AVARICE (kenjutsu/piece, 27/11/2026) : piece d'or gravee au buste de son proprietaire. Elle ne frappe
    -- pas. Clic gauche : pile ou face (vol, puis le resultat a plat dans la paume, annonce en /me aux joueurs proches).
    -- Clic droit : une piece lancee a qui l'on vise (il l'attrape au vol) ou au sol (ramassable avec E). Posture : un
    -- joueur debout au repos, pas la garde d'une lame. Tous les nombres sont au panel.
    ["ark_swep_piece_avarice"] = {
        name = "Pièce d'Avarice",
        damage = 0,
        range = 0,
        attackDelay = 1,

        -- au repos : l'attente stable du moteur (bras le long du corps), sur laquelle le bras du lancer se pose toujours
        -- pareil ; en marche, un nom vide laisse la main au moteur (marche et course ordinaires)
        anims = { idle = "idle_all_01", walk = "" },

        lancer_leve = 0.3,
        lancer_duree = 1.05,
        lancer_hauteur = 28,
        lancer_tours = 6,
        lancer_montre = 1.8,
        lancer_delai = 3.4,
        jete_lacher = 0.5,
        jete_vitesse = 520,
        jete_portee = 650,
        jete_delai = 1.2,
        jete_max = 6,
        jete_duree = 90,
        attrape_rayon = 26,
        ramasser_portee = 100,
    },

}

function ARK_SWORD_CONFIG:GetConfig(swepClass)
    return self.Swords[swepClass] or nil
end

function ARK_SWORD_CONFIG:GetDamage(swepClass)
    local cfg = self:GetConfig(swepClass)
    return cfg and cfg.damage or 35
end

function ARK_SWORD_CONFIG:GetRange(swepClass)
    local cfg = self:GetConfig(swepClass)
    return cfg and cfg.range or 80
end

function ARK_SWORD_CONFIG:GetAttackDelay(swepClass)
    local cfg = self:GetConfig(swepClass)
    return cfg and cfg.attackDelay or 0.45
end

function ARK_SWORD_CONFIG:HasAbility(swepClass)
    local cfg = self:GetConfig(swepClass)
    return cfg and cfg.ability and cfg.ability.enabled or false
end

function ARK_SWORD_CONFIG:GetAbility(swepClass)
    local cfg = self:GetConfig(swepClass)
    return cfg and cfg.ability or nil
end



local function Ark_RegisterSwordEq()
    if not ARK_EQ or not ARK_EQ.RegisterSwords then return false end
    ARK_EQ.RegisterSwords(ARK_SWORD_CONFIG.Swords)
    ARK_EQ.ApplyOverrides()
    return true
end

Ark_RegisterSwordEq()

timer.Simple(0, function()
    Ark_RegisterSwordEq()
end)

hook.Add("InitPostEntity", "Ark_EQ_RegisterSwords_PostInit", function()
    Ark_RegisterSwordEq()
end)

