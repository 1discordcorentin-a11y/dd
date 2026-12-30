-- oink.industries
-- lua source: addons/ark_toshi/lua/ark_toshi/sh_ark_toshi_combat.lua
-- ───────────────────────────────────────────────────────────────
-- Combat : modes (B), garde (F), parade (garde + clic gauche), dash
-- (double appui sur une direction), postures au sabre. Réglages partagés.
-- ───────────────────────────────────────────────────────────────

Ark_Toshi = Ark_Toshi or {}
local C = Ark_Toshi.Config
local K = Ark_Toshi.Combat or {}
Ark_Toshi.Combat = K

K.CFG = {
    -- Types d'épée (tous jouent le Katana) : anim pour sortir / ranger la lame, délai avant que la lame change de place.
    -- Deux mains et grande épée : pas d'anim.
    EPEES = {
        one_hand   = {sortir = "ark_toshi_ken_katana_sortir", ranger = "ark_toshi_ken_katana_ranger", delai = 0.5},
        two_hand   = {delai = 0.6},
        greatsword = {delai = 0.8},
        katana     = {sortir = "ark_toshi_ken_katana_sortir", ranger = "ark_toshi_ken_katana_ranger", delai = 0.5},
    },
    -- Épée tenue -> type. Les épées du serveur sont des SWEP (base ark_swep_base_kenjutsu, IsArkKenjutsu = true)
    -- sans type : la table ci-dessous le donne.
    -- Une épée peut aussi donner son type elle-même : SWEP.Ark_Toshi_TypeEpee = "katana" (prioritaire sur la table).
    -- false = pas une lame (ses clics font autre chose) : pas de mode kenjutsu. Épée absente de la table : TYPE_DEFAUT.
    TYPE_DEFAUT = "katana",
    TYPES_EPEES = {
        -- katana
        ark_swep_katana = "katana", ark_swep_katana_test = "katana", ark_swep_ryusetsuka = "katana",
        ark_swep_epee_foudre_rare = "katana", ark_swep_shinobu_no_kata = "katana", ark_swep_lame_hashira = "katana",
        ark_swep_persee = "katana", ark_swep_scellement_de_feu = "katana", ark_swep_epee_flamme = "katana",
        -- une main (Sword)
        ark_swep_nuibari = "one_hand", ark_swep_kaguya_sword = "one_hand", ark_swep_kaguya_colonne = "one_hand",
        ark_swep_epee_foudre = "one_hand", ark_swep_epee_brume = "one_hand",
        -- deux lames (DoubleSword)
        ark_swep_kiba = "two_hand", ark_swep_lame_chakra = "two_hand", ark_swep_griffes = "two_hand",
        -- grande épée et armes lourdes (BigSword)
        ark_swep_samehada = "greatsword", ark_swep_kubikiribocho = "greatsword", ark_swep_hiramekarei = "greatsword",
        ark_swep_kabutowari = "greatsword", ark_swep_shibuki = "greatsword", ark_swep_lame_couperet = "greatsword",
        ark_swep_jashinblade = "greatsword", ark_swep_jashinblade_bis = "greatsword", ark_swep_yoko_scythe = "greatsword",
        ark_swep_faux_saiya = "greatsword", ark_swep_madara_sword = "greatsword", ark_swep_kotetsu = "greatsword",
        ark_swep_corail = "greatsword", ark_swep_enma = "greatsword",
        -- pas des lames
        ark_swep_flute = false, ark_swep_eventail = false, ark_swep_bubulle = false, ark_swep_gunbai = false,
        ark_swep_fuma_shuriken = false, ark_swep_menottes = false,
    },
    -- Posture au repos, sabre en main.
    -- proxy = anim de l'addon (ark_toshi_kenjutsu.mdl) ; sinon séquence du pack wOS du serveur.
    -- 23/11 : repos = garde de repos du style (marche fluide : son fondu est celui du panel, sa phase est suivie)
    POSTURES = {
        Katana      = {seq = "Arkaia_KenClassic_V2_Idle_Combat", proxy = true, fondu = 0.12, repos = true},   -- 14/11 : Kenjutsu classique
        Taijutsu    = {seq = "arkaia_taiexpert_nut0", proxy = true, fondu = 0.15, regard = true, repos = true},     -- 15/11 : repos de combat du taijutsu expert
    },
    -- Marche / course en combat, sabre en main (14/11 : Kenjutsu classique à une lame, séquences KenClassic_V2 jouées
    -- par le proxy) : direction lue dans la vitesse (8 secteurs), course dès 135 u/s, sprint (avant) dès 235 u/s ; le pas
    -- avance à vitesse / référence (marche 80, course 180, sprint 235), fondu 0,12 s entre deux séquences.
    LOCOMOTION = {
        -- 14/11 (choix de l'user : « 100 ») : séquences RETOUCHÉES (bassin sous le torse, ark_toshi_classique.mdl,
        -- retouche image par image, pieds et haut du corps inchangés) ; d'origine : Arkaia_KenClassic_V2_Walk_Combat_Loop_ / _Run_Combat_Loop_ /
        -- _Run_Combat_Fast_Loop
        Katana = {marche = "ark_toshi_kc_marche_", course = "ark_toshi_kc_course_",
                  sprint = "ark_toshi_kc_sprint", vcourse = 135, vsprint = 235,
                  ref_marche = 80, ref_course = 180, ref_sprint = 235, fondu = 0.12,
                  -- 22/11 : les mêmes pas sur le VRAI modèle (pas d'origine, non retouchés : bibliothèque KenClassic V2),
                  -- joués sous le corps du proxy et quand il se retire (K.BaseVraiModele) : plus de posture du serveur
                  vrai = {marche = "Arkaia_KenClassic_V2_Walk_Combat_Loop_", course = "Arkaia_KenClassic_V2_Run_Combat_Loop_",
                          sprint = "Arkaia_KenClassic_V2_Run_Combat_Fast_Loop"},
                  -- 14/11 (soir) : saut et accroupi du Kenjutsu classique (air_crouch_v1.mdl) : départ sur 0,20 s si la
                  -- vitesse verticale dépasse 20, puis en l'air (boucle), réception sur 0,28 s ; accroupi : repos ou pas
                  -- dans la direction (cadence vitesse / 55), entrée et sortie jouées sur 0,22 s ; direction : « idle » sous
                  -- 12 u/s, sinon l'axe dominant ; réception accroupie : directement accroupi
                  -- 18/11 : salto = le double saut du serveur, joué une fois par le proxy (slot cancer), puis la boucle en l'air
                  air = {debut = "Arkaia_Single_Air_start_", boucle = "Arkaia_Single_Air_loop_idle", fin = "Arkaia_Single_Air_end_",
                         debut_duree = 0.20, fin_duree = 0.28, vz_saut = 20, salto = "arkaia_m_doublejump"},
                  accroupi = {pas = "Arkaia_Crouch_", repos = "Arkaia_Crouch_idle", ref = 55,
                              entree = "Arkaia_Crouch_in", sortie = "Arkaia_Crouch_out", entree_duree = 0.22, sortie_duree = 0.22}},
        -- Taijutsu (mains nues). 21/11 (Toshi) : au sol, marche et course sont celles du COMBAT DE BASE (vrai modèle, posture
        -- de combat du serveur : garde face à la visée, pas de côté, Shift = course en garde ; K.MarcheDeBase, C.MARCHE_GARDE).
        -- marche / course ci-dessous : l'ancienne marche (clé du panel marche_garde actif = 0) = marche en garde, côtés et
        -- arrière par la même anim, corps tourné vers le pas ({séquence, vitesse naturelle u/s, lacet °}) ; au-delà de
        -- vsprint (Shift), la course en garde du combat de base. La foulée de sprint du jeu et son sprint chakra (la course
        -- de Gai) sont retirées (21/11). Accroupi = celui de GMod ; saut : départ tenu jusqu'à la réception.
        Taijutsu = {marche = {forward = {"arkaia_taiexpert_jeu_garde_marche_nut", 64, 0}, forwardleft = {"arkaia_taiexpert_jeu_garde_marche_nut", 64, 45}, forwardright = {"arkaia_taiexpert_jeu_garde_marche_nut", 64, -45}, left = {"arkaia_taiexpert_jeu_garde_marche_nut", 64, 90}, right = {"arkaia_taiexpert_jeu_garde_marche_nut", 64, -90}, back = {"arkaia_taiexpert_jeu_garde_marche_nut", 64, 180}, backleft = {"arkaia_taiexpert_jeu_garde_marche_nut", 64, 135}, backright = {"arkaia_taiexpert_jeu_garde_marche_nut", 64, -135}},
                    course = {forward = {"arkaia_taiexpert_jeu_garde_marche_nut", 120, 0}, forwardleft = {"arkaia_taiexpert_jeu_garde_marche_nut", 120, 45}, forwardright = {"arkaia_taiexpert_jeu_garde_marche_nut", 120, -45}, left = {"arkaia_taiexpert_jeu_garde_marche_nut", 120, 90}, right = {"arkaia_taiexpert_jeu_garde_marche_nut", 120, -90}, back = {"arkaia_taiexpert_jeu_garde_marche_nut", 120, 180}, backleft = {"arkaia_taiexpert_jeu_garde_marche_nut", 120, 135}, backright = {"arkaia_taiexpert_jeu_garde_marche_nut", 120, -135}},
                    vcourse = 135, vsprint = 235, ref_marche = 64, ref_course = 120, fondu = 0.12,
                    -- 15/11 (l'user : « il marche de travers ») : corps tourné vers la direction RÉELLE du déplacement
                    suivre = true,
                    -- 18/11 : salto = le double saut du serveur, joué une fois par le proxy, puis chute_boucle jusqu'au sol
                    air = {debut_fixe = "arkaia_taiexpert_jmp0", debut_duree = 0.5333, chute_boucle = "arkaia_m_fall_vertical_loop", fin_fixe = "arkaia_taiexpert_lan0", fin_duree = 0.4, vz_saut = 20,
                           salto = "arkaia_m_doublejump"},
                    -- 22/11 (Toshi, capture du taijutsu expert à l'arrêt : « l'animation de marche et de Shift n'est pas la
                    -- bonne, ça doit être la garde quand tu ne bouges pas ») : DÉPLACEMENTS EN GARDE (C.DEPLACEMENTS_GARDE).
                    -- Le taijutsu expert n'a qu'une marche dans sa garde (jeu_garde_marche_nut, vers l'avant seulement) et
                    -- aucune course : le haut du corps (Spine et tout ce qui en part) est la garde de repos nut0, posée sur des
                    -- jambes de marche ou de course en 8 directions, corps face à la visée (Ark_Toshi.CoucheHaut,
                    -- sh_ark_toshi_anim.lua). Jambes : les pas retouchés du Kenjutsu classique (ark_toshi_classique.mdl, inclus
                    -- dans le modèle d'anims du proxy) : marche sous vcourse, course au-delà (Shift), foulée de sprint vers
                    -- l'avant. vcourse et cadences : au panel (C.DEPLACEMENTS_GARDE), relus à chaque appel.
                    -- 26/11 : miroir = directions jouées en miroir de leur symétrique (à gauche : la droite, garde comprise)
                    garde = {marche = "ark_toshi_kc_marche_", course = "ark_toshi_kc_course_", sprint = "ark_toshi_kc_sprint",
                             haut = "arkaia_taiexpert_nut0", vcourse = 260, vsprint = 260, ref_marche = 80, ref_course = 180,
                             ref_sprint = 235, fondu = 0.15,
                             miroir = {left = "right", forwardleft = "forwardright", backleft = "backright"}}},
        -- 22/11 (Toshi : « Kenjutsu Expert, je te laisse le finir ») : DÉPLACEMENTS EN GARDE du Kenjutsu Expert (mode
        -- « expert », C.DEPLACEMENTS_GARDE.ken_expert), même règle que le taijutsu expert. Ses séquences (slot wOS mod12,
        -- anim_extension_mod12.mdl, ajouté aux modèles d'anims du proxy) : repos idle_idle_combat (sa garde à deux lames,
        -- celle de l'arrêt), marche walk_combat_* et course run_combat_* en 8 directions face à la visée, aucune course
        -- dans sa garde. Marche : jambes de walk_combat ; Shift (au-delà de vcourse) : jambes de run_combat ; haut du
        -- corps : la garde de repos, dans les deux cas. Garde F, sauts, M1 et techniques : les siens, sur le vrai modèle.
        KenExpert = {garde = {marche = "Arkaia_KenExpert_walk_combat_", course = "Arkaia_KenExpert_run_combat_", noms_dir = true,
                              haut = "Arkaia_KenExpert_idle_idle_combat", vcourse = 260, vsprint = 260, ref_marche = 95,
                              ref_course = 220, fondu = 0.12,
                              miroir = {left = "right", forwardleft = "forwardright", backleft = "backright"}}},
    },
    VITESSE_POSTURE = 15,           -- u/s : au-dessus, la marche normale reprend

    -- Garde : jauge, recharge et brise-garde ; blocage de face, garde qui tombe si le coup vient de dos,
    -- perte = dégâts du coup.
    GARDE = {
        -- 22/11 (Toshi : « l'endurance de garde n'existe plus, ce sera que du perfect ») : F = une parade parfaite
        -- (PARADE.parfaite, PARADE.malus ; sv_ark_toshi_combat.lua K.DebutGarde). Plus de jauge de garde (max, regen,
        -- delai, brise, seuil_reprise, endurance), plus de vitesse en garde ni de garde tenue : retirés.
        -- Gestes de la parade : K.CFG.FAMILLES_GARDE, une famille par mode.
        -- Lame pendant la garde : katana fin (arkaia_c_katana.mdl, contenu du serveur) tendu devant. Les positions
        -- ci-dessous placent l'os main droite du modèle sur l'os de la main tenante (position/angle locaux).
        -- Sans C.GARDE_MIROIR (formes à une lame) : la lame passe de la main droite à la gauche (fondu pendant
        -- l'entrée, et pendant la sortie de garde), main droite vide ; deux lames : une dans chaque main.
        lame = {modele = "models/toshi/arkaia/arkaia_c_katana/arkaia_c_katana.mdl", taille = 1,
                gauche = {os = "ValveBiped.Bip01_L_Hand", pos = Vector(1.256430, -2.559845, 4.784839), ang = Angle(18.249089, -17.248741, -173.233077)},
                droite = {os = "ValveBiped.Bip01_R_Hand", pos = Vector(1.939186, -0.265010, -5.286590), ang = Angle(-17.791391, -13.678308, -12.872808)}},
    },
    -- Parade : fenêtre, délai et effets sur l'attaquant.
    PARADE = {
        fenetre = 0.3,              -- s après le clic gauche
        recharge = 0.7,             -- s entre deux essais
        -- Garde parfaite (retours 5, « une garde à la Sekiro »), EN PLUS de la parade au clic : lever la garde (F) ouvre
        -- une fenêtre de `parfaite` s pendant laquelle CHAQUE coup de face est paré (0 = désactivée). Une parade réussie
        -- ne la referme pas : elle court jusqu'à son terme ; baisser la garde la referme. Anti-martèlement : la levée
        -- n'ouvre cette fenêtre que si la garde était baissée depuis au moins `parfaite_repos` s ; sinon, garde normale.
        -- 18/11 (Toshi : « qu'elle reste 2 s après avoir mis la garde, avec l'animation ; en contrepartie, quand la
        -- personne pare, elle ne peut plus bouger ») : 2 s (avant 0,2), repos 1 s (avant 0,4), plus de réarmement après
        -- une parade réussie. Pendant la fenêtre (`parfaite_immobile` = 1) : ni pas, ni saut, ni dash, ni double saut ;
        -- la caméra et le corps tournent, la gravité continue. 0 = fenêtre sans immobilisation.
        parfaite = 2,
        parfaite_repos = 1,
        parfaite_immobile = 1,
        -- 22/11 (Toshi : « F au mauvais moment, il faut un malus ») : fenêtre finie sans aucun coup paré = le joueur est
        -- étourdi `malus` s (ARK_CC hitstun + root, sa garde cassée jouée). 1,25 s : le temps d'un M1 ou d'un jutsu court
        -- de l'adversaire (même durée que l'étourdissement d'un attaquant paré en l'air) ; moins que l'attaquant paré au sol
        -- (stun, 3 s) et que la garde cassée (2 s) : rater sa parade coûte moins cher que se faire parer. 0 = aucun malus.
        -- 22/11 (Toshi : « le malus, c'est la parade : tu ne peux pas bouger, c'est tout ») : plus d'etourdissement a la
        -- fin d'une parade a vide ; le prix d'une parade ratee est l'immobilisation pendant la fenetre (parfaite_immobile).
        malus = 0,
        -- 22/11 (Toshi : « quand j'arrive à faire une parade parfaite, il faut que ça m'enlève directement ma parade, pour
        -- que je puisse répliquer ») : `fin_au_contact` = 1 : le premier coup paré FERME la parade (posture retirée,
        -- immobilisation levée, fenêtre close, cercle bleu vide) ; le pareur frappe, lance une technique, dashe et bouge
        -- aussitôt. 0 = la fenêtre court jusqu'au bout, comme avant (chaque coup de face y est paré).
        -- `tolerance` (s) : plusieurs attaquants, coups presque simultanés : ceux de face arrivés dans les `tolerance` s
        -- après le premier sont parés aussi (sans second geste du pareur) ; le brise-garde, jamais. 0 = le second touche.
        -- `latence_max` (s) : la fermeture tombe à la même heure chez le serveur et chez le pareur (sh_ark_toshi_anim.lua,
        -- Ark_Toshi.AnnoncerParade) : celle du coup paré + la latence du pareur (son ping, plafonné ici), l'heure où son
        -- client l'apprend. Ni pas, ni coup, ni dash avant elle d'un côté seulement : pas de recalage. 0 = tout de suite.
        -- Le repos avant la parade suivante (`parfaite_repos`) compte depuis cette fermeture.
        fin_au_contact = 1,
        tolerance = 0.1,
        latence_max = 0.25,
        -- 22/11 : la fenêtre ne joue plus de posture à elle : ce sont les gestes de la famille de garde du mode
        -- (K.CFG.FAMILLES_GARDE). Le serveur l'annonce aux clients par le message d'anims d'ark_toshi, sans geste
        -- (Ark_Toshi.AnnoncerParade : bouclier, repère du cercle, immobilisation prédite). Aucune variable réseau.
        -- Bouclier de parade (Toshi : « une sorte de particule de parade en face de lui ») : ARK_Shield_Parade, devant le
        -- pareur (avant, cm) à hauteur de buste (hauteur, cm au-dessus des pieds), tourné avec lui, pendant toute la
        -- fenêtre ; joué par les clients seulement (cl_ark_toshi_fx.lua). Éclat à chaque parade de la fenêtre : eclat
        -- (effet PCF d'ark_toshi), eclat_duree s d'émission, au même endroit.
        -- 18/11 (Toshi : « retire l'effet que t'as mis dans la parade, c'est pas beau ») : bouclier et éclat coupés
        -- (fx = false, eclat = false). Pour les remettre : fx = "ARK_Shield_Parade", eclat = "ARK_Hit".
        bouclier = {fx = false, avant = 30, hauteur = 120, eclat = false, eclat_duree = 0.3},
        stun = 3,                   -- attaquant au sol (retours 5 de Toshi, « plus punitif » : 3 s, avant 2 s)
        recul = 300,                -- Charge(Vector(-1, 0, 0), 300, 0.8)
        recul_duree = 0.8,
        -- retours 22/11 (Toshi : « quand tu fais une parade parfaite, le dash de la personne étourdie continue d'avancer,
        -- elle se retrouve coincée dans celui qui a paré ; ni animation d'étourdissement, ni recul ») : 1 = un coup paré
        -- des poings ou du Kenjutsu Expert (chemin de dégâts du serveur) a les effets d'un coup de lame paré : geste et
        -- élan coupés, recul, garde cassée jouée ; tout attaquant paré qui chevauche le pareur en est dégagé ; la boucle
        -- de garde cassée tient jusqu'à la fin de l'étourdissement. 0 = comme avant (étourdi seulement).
        attaquant_complet = 1,
        air_bas = 1200,             -- attaquant en l'air : Projection(Vector(0, 0, -1200) + avant du pareur * 900)
        air_avant = 900,
        air_stun = 1.25,
        anims_sol = {"arkaia_m_guard_guardbreak_start", "arkaia_m_guard_guardbreak_loop", "arkaia_m_guard_guardbreak_end"},
        anim_air = "arkaia_m_beaten_spinblowoff_bound_loop",
        anim_air_sol = "arkaia_m_beaten_aerial_downtofloor_conect_tostand",
        son = "taijutsu_10",
        -- coup paré (geste de celui qui pare) : celui de la famille de garde du mode (K.CFG.FAMILLES_GARDE, pareur)
    },
    -- Brise-garde (14/11, soir, demande de l'user : « un clic droit ») : clic droit en mode combat.
    -- Anim : coup de pied repoussant de la garde chudan (wOS mod17, déjà livrée avec l'addon) ; préparation lisible
    -- jusqu'au contact. Au contact, devant soi (portée, angle) : adversaire en PARADE (F, fenêtre de la parade parfaite)
    -- de face -> garde cassée tout de suite (22/11, décision de Toshi : la parade est battue) : la parade tombe, garde
    -- cassée de sa famille (K.CFG.FAMILLES_GARDE), étourdi `etourdissement` s, impact lourd et son ; sans parade levée
    -- (ou de dos) -> dégâts d'un coup normal.
    -- Style Taijutsu (mains nues, réservé aux experts) : même système que le Kenjutsu (combo, garde et jauge,
    -- parade, brise-garde), avec ses propres gestes (modèle d'anims arkaia_taiexpert.mdl inclus dans le
    -- proxy). Garde = fondu de 0,2 s vers la pose de garde, la même en se déplaçant ; garde cassée = garde brisée
    -- générique déjà livrée (arkaia_m_guard_guardbreak_start, celle de l'attaquant paré).
    STYLES_MAINS = {
        Taijutsu = {
            -- gestes de garde : K.CFG.FAMILLES_GARDE.taijutsu (mode « combat »)
            -- brise-garde : la prise du taijutsu expert (début de la projection, 2rochola0)
            brise = {seq = "arkaia_taiexpert_hola0", vitesse = 1, debut = 0, contact = 0.17, jusqua = 1.0, portee = 70, angle = 60},
            dash = {
                sol = {
                    avant   = {seq = "arkaia_taiexpert_dsf0", lancer = 0.1, dir = {1, 0, 0}},
                    arriere = {seq = "arkaia_taiexpert_dsb0", lancer = 0.1, dir = {-1, 0, 0}},
                    gauche  = {seq = "arkaia_taiexpert_dsl0", lancer = 0.1, dir = {0, -1, 0}},
                    droite  = {seq = "arkaia_taiexpert_dsr0", lancer = 0.1, dir = {0, 1, 0}},
                },
            },
            -- double saut : 2e saut du taijutsu expert (jmp1), réception (lan0) ; pas de boucle de chute dans ces anims (tenu en fin d'anim)
            double_saut = {seq = "arkaia_taiexpert_jmp1", reception = "arkaia_taiexpert_lan0", chute = false},
        },
    },
    BRISE_GARDE = {
        seq = "toshi_arkaia_chudan_attack_pushkick_attacker",
        vitesse = 0.85,             -- un peu ralentie : préparation lisible (contact 0,47 s après le clic)
        debut = 0.1,                -- s d'anim sautées (les 0,1 premières secondes sont figées)
        contact = 0.5,              -- s d'anim avant le contact (préparation ; pied le plus en avant mesuré à 0,50 s)
        jusqua = 1.3,               -- s d'anim jouées (le reste de la séquence est la suite de la prise à deux)
        portee = 70,                -- u devant soi (le pied va à ~31 u devant le corps : il faut être au contact)
        angle = 60,                 -- demi-angle du cône devant soi (degrés)
        recharge = 6,               -- s
        endurance = 2,              -- coût en coups normaux (C.ENDURANCE.cout x 2)
        degats = 18,                -- dégâts sans garde (= coup 1 du katana), x C.DEGATS
        -- garde cassée (geste de la victime) : celle de la famille de garde de son mode (K.CFG.FAMILLES_GARDE, brisee)
        -- retours 4 (« il n'est pas stun ») : la victime dont la garde casse est étourdie (Ark_Toshi.Etourdir, le chemin
        -- du finisher : ARK_CC hitstun + root, aucun geste générique qui écraserait la garde cassée). Défaut = durée de
        -- la garde cassée telle qu'elle est jouée : 2 s dans tous les styles (une lame, Kenjutsu Expert, taijutsu
        -- expert, poings). 0 = pas d'étourdissement.
        etourdissement = 2,
        fx = "ARK_ImpactHit_V2", fx_coup = "ARK_Hit",
        son = "taijutsu_impact_9",
    },
    -- Dash : élan de 2 500 cm/s au repère « lancer », fin du dash au repère « fin » (fractions de l'anim),
    -- 1 charge, recharge 10 s, 1 s mini entre deux, anti-répétition client 0,8 s.
    DASH = {
        force = 2500,               -- cm/s
        -- 14/11 (soir, demande de l'user) : DOUBLE APPUI sur une direction (avant, arrière, gauche, droite ; fenêtre
        -- 0,3 s, celle du dash du serveur Arkaïa), plus de Ctrl ; recharge de 10 s PAR DIRECTION ; 0,65 s mini entre
        -- deux dashs (fin de l'anim du précédent, comme le dash du serveur). « charges » n'est plus utilisé.
        double_appui = 0.3,         -- s entre les deux appuis
        recharge = 10,              -- s, par direction
        ecart = 0.65,
        anti_spam = 0.8,
        -- profil de vitesse : maintenue puis freinée
        maintien = 0.15,
        frein = 0.2,
        sons = {"Dash_1", "Dash_2", "Dash_3", "Dash_4", "Dash_5"},     -- au hasard
        sol = {
            avant   = {seq = "ark_toshi_ken_dash_avant",   lancer = 0.1192, fin = 0.7082, dir = {1, 0, 0}},
            arriere = {seq = "ark_toshi_ken_dash_arriere", lancer = 0.0542, fin = 0.7733, dir = {-1, 0, 0}},
            gauche  = {seq = "ark_toshi_ken_dash_gauche",  lancer = 0.0281, fin = 0.5679, dir = {0, -1, 0}},
            droite  = {seq = "ark_toshi_ken_dash_droite",  lancer = 0.0455, fin = 0.5621, dir = {0, 1, 0}},
        },
        air = {
            avant   = {seq = "arkaia_m_dashstep_front",  lancer = 0.1192, dir = {1, 0, 0}},
            arriere = {seq = "arkaia_m_dashstep_behind", lancer = 0.0225, fin = 0.326, dir = {-1, 0, 0}},
            gauche  = {seq = "ark_toshi_ken_dash_air_gauche",  lancer = 0.0281, fin = 0.5437, dir = {0, -1, 0}},
            droite  = {seq = "ark_toshi_ken_dash_air_droite",  lancer = 0.0252, fin = 0.5549, dir = {0, 1, 0}},
        },
    },
    -- Double saut : saut vertical, poussée verticale 1 250 cm/s au premier repère (0,1073 s), vitesse horizontale
    -- gardée ; 1,5 s entre deux (client)
    DOUBLE_SAUT = {seq = "arkaia_m_jump_vertical", lancer = 0.1073, force = 1250, delai = 1.5,
                   chute = "arkaia_m_fall_vertical_loop", reception = "arkaia_m_land",
                   sons = {"Dash_1", "Dash_2", "Dash_3", "Dash_4", "Dash_5"}},     -- au hasard
}

-- Durées réelles (25 i/s) des séquences wOS utilisées ici (30 i/s dans le pack)
local D = Ark_Toshi.DureeOrigine or {}
Ark_Toshi.DureeOrigine = D
D["arkaia_m_guard_guardbreak_start"] = 2.16
D["arkaia_m_guard_guardbreak_loop"] = 2.48
D["arkaia_m_guard_guardbreak_end"] = 0.72
D["arkaia_m_dashstep_front"] = 2.08
D["arkaia_m_dashstep_behind"] = 1.48
D["arkaia_m_jump_vertical"] = 1.96
D["arkaia_m_fall_vertical_loop"] = 0.56
D["arkaia_m_land"] = 0.64

-- Modèle d'anims du combat en tête : il inclut ark_toshi_combos.mdl, une posture et un coup se suivent sur le même
-- modèle (pas de saut d'image au changement)
do
    local l = C.MODELES_ANIM
    if l[1] ~= "models/ark_toshi/ark_toshi_kenjutsu.mdl" then table.insert(l, 1, "models/ark_toshi/ark_toshi_kenjutsu.mdl") end
    -- 22/11 : déplacements en garde du Kenjutsu Expert : ses pas et sa garde (slot wOS mod12) joués par le proxy, en
    -- dernier recours (cherchés après les modèles d'anims d'ark_toshi)
    local mod12, deja = "models/player/wiltos/anim_extension_mod12.mdl", false
    for i = 1, #l do if l[i] == mod12 then deja = true end end
    if not deja then l[#l + 1] = mod12 end
end

-- INTERRUPTEUR DE SECOURS (16/11/2026) : `toshi_actif` au panel d'équilibrage (catégorie Combat), relu à chaque
-- appel, sans redémarrage. À 0, tout le combat d'ark_toshi se tait : K.Mode rend « main » pour tout le monde, donc
-- K.Remplace, K.GardeCommune, K.PiloteToshi (ark_kenjutsu) et Ark_Toshi.TaijutsuExpert rendent false, aucune
-- animation, aucun proxy, aucune écriture d'os, aucune caméra ; le serveur sort chacun de son mode. Le dash du
-- serveur n'en dépend pas (il a dash_ancien).
-- 19/12/2026 (optimisation) : Actif() est appelé une dizaine de fois par image et par joueur (cascade CalcMainActivity,
-- K.Mode, K.EnCombat...) : ~1 us l'appel, ~0,57 ms par image à 58 joueurs (mesure hk_optanimdet). Le panneau ne change
-- que par un évènement : la valeur est lue une fois par image (client) ou par tick (serveur), et relue tout de suite
-- quand le panneau change (écouteurs juste dessous). Sans compteur d'image (essais hors jeu), aucune mémoire : comme avant.
local actifImage, actifVal = -1, true
local ImageN = (CLIENT and FrameNumber) or (engine and engine.TickCount) or nil
function Ark_Toshi.Actif()
    local f = ImageN and ImageN()
    if f ~= nil and f == actifImage then return actifVal end
    local v = ARK_E and tonumber((ARK_E("toshi_actif")))
    actifVal = v == nil or v >= 1
    actifImage = f or -1
    return actifVal
end
-- Relecture immédiate (le panneau vient de changer). Les écouteurs ne rendent rien : un retour non nil arrêterait hook.Run.
function Ark_Toshi.ActifRelire() actifImage = -1 end
if hook and hook.Add then
    for _, ev in ipairs({"ARK_EQ_ServerValueChanged", "ARK_BalanceReloaded", "ARK_EQ_Refreshed", "ARK_EQ_ValuesSynced"}) do
        hook.Add(ev, "Ark_Toshi_ActifRelire", function() actifImage = -1 end)
    end
end

-- Coup suivant de l'enchaînement (18/11 : partagé par le serveur, Ark_Toshi.Attaquer, et la prédiction du joueur local,
-- cl_ark_toshi_combat.lua). s : état d'enchaînement {coup, dernier, finCoup, pos} ; rend la clé de la chorégraphie
-- (<Style>_<stade>_<Ground|Air>_<n>), le rang du coup et le nombre de coups, ou nil (style ou position sans coup).
-- Fenêtre : comptée depuis la FIN du coup précédent (C.FENETRE_APRES_COUP), sinon depuis le clic. Les coups durent 0,9 à
-- 2,1 s : comptée depuis le clic, un joueur qui laisse finir le coup avant de recliquer retombait toujours sur le coup 1.
-- m : vitesse des coups du style (Ark_Toshi.VitesseCoups) : la fenêtre d'enchaînement est divisée d'autant.
function Ark_Toshi.CoupSuivant(s, style, stade, pos, t, m)
    local conf = Ark_Toshi.Styles and Ark_Toshi.Styles[style or ""]
    if not conf then return end
    stade = stade or C.STADE_DEFAUT
    while stade > 1 and not conf[stade] do stade = stade - 1 end
    local n = conf[stade] and conf[stade][pos] or 0
    if n == 0 then return end
    local coup = s.coup or 1
    local depuis = s.dernier or -100
    if C.FENETRE_APRES_COUP and s.finCoup and s.finCoup > depuis then depuis = s.finCoup end
    if t - depuis > C.FENETRE_COMBO / (m or 1) or s.pos ~= pos or coup > n then coup = 1 end
    return string.format("%s_%d_%s_%d", style, stade, pos, coup), coup, n
end

-- Vitesse des coups (18/11, C.VITESSE_COUPS) : quel = « lame », « expert », « taijutsu_expert », « poings », ou un style
-- de chorégraphie (Katana -> lame, Taijutsu -> taijutsu_expert). Relue en direct au panel (ARK_E), bornée à [0,5 ; 2].
local VITESSE_DE_STYLE = {Katana = "lame", Taijutsu = "taijutsu_expert"}
function Ark_Toshi.VitesseCoups(quel)
    quel = VITESSE_DE_STYLE[quel] or quel
    local v = ARK_E and tonumber((ARK_E("ark_toshi_vitesse_coups_" .. tostring(quel))))
    if v == nil then v = tonumber(C.VITESSE_COUPS and C.VITESSE_COUPS[quel]) end
    return math.Clamp(v or 1, 0.5, 2)
end

-- Accès à l'état (variables ARK_NV, lisibles partout)
-- 09/12/2026 (FPS) : K.ModeBrut et K.Garde tournent pour chaque joueur, à chaque image (cascade CalcMainActivity,
-- crochets du combat) et à chaque tick. Pour un JOUEUR (objet du moteur à méta Player : type() de GMod = "Player"),
-- méthodes prises dans les metas et champ lu dans sa table, sans le __index de player.lua : même valeur. Toute autre
-- chose (PNJ, invocation, NULL, objet Lua) garde le chemin d'avant, mot pour mot.
-- Coupe-circuit ark_toshi_lecture_joueur 0 (répliqué, relu chaque seconde).
local PLY_MT, ENT_MT = FindMetaTable("Player"), FindMetaTable("Entity")
local cvLectureJoueur = CreateConVar("ark_toshi_lecture_joueur", "1", FCVAR_REPLICATED,
    "1 = lectures d'état du combat sans le __index de player.lua pour les joueurs (0 = chemin d'avant)")
local lectureJoueur = cvLectureJoueur:GetBool()
timer.Create("Ark_Toshi_LectureJoueur", 1, 0, function() lectureJoueur = cvLectureJoueur:GetBool() end)
local function JoueurMoteur(ply)
    return lectureJoueur and getmetatable(ply) == PLY_MT and type(ply) == "Player"
end
function K.ModeBrut(ply)
    if JoueurMoteur(ply) then
        return (PLY_MT.IsValid or ENT_MT.IsValid)(ply)
            and (PLY_MT.GetNWString or ENT_MT.GetNWString)(ply, "Ark_Toshi_Mode", "main") or "main"
    end
    return IsValid(ply) and ply:GetNWString("Ark_Toshi_Mode", "main") or "main"
end
function K.EnCombat(ply) return Ark_Toshi.Actif() and K.ModeBrut(ply) ~= "main" end
function K.Mode(ply) return Ark_Toshi.Actif() and K.ModeBrut(ply) or "main" end
-- 22/11 : parade fermée par le coup qu'elle a paré (PARADE.fin_au_contact) : la garde tombe à l'heure annoncée (`libre`),
-- la même des deux côtés, sans attendre la variable réseau. Serveur : s.libre (sv_ark_toshi_combat.lua, FermerAuContact) ;
-- client : Ark_Toshi_GardeTombee (cl_ark_toshi_combat.lua, K.ParadeFermee), effacée dès que la variable a suivi.
function K.Garde(ply)
    if JoueurMoteur(ply) then
        if not (Ark_Toshi.Actif() and (PLY_MT.IsValid or ENT_MT.IsValid)(ply)) then return false end
        if not (PLY_MT.GetNWBool or ENT_MT.GetNWBool)(ply, "Ark_Toshi_Garde", false) then
            if CLIENT then
                local t = ENT_MT.GetTable(ply)
                if t and t.Ark_Toshi_GardeTombee then t.Ark_Toshi_GardeTombee = nil end
            end
            return false
        end
    else
        if not (Ark_Toshi.Actif() and IsValid(ply)) then return false end
        if not ply:GetNWBool("Ark_Toshi_Garde", false) then
            if CLIENT and ply.Ark_Toshi_GardeTombee then ply.Ark_Toshi_GardeTombee = nil end
            return false
        end
    end
    local libre
    if SERVER then
        local s = ply.Ark_Toshi_Cb
        libre = s and s.libre
    else
        libre = ply.Ark_Toshi_GardeTombee
    end
    return not (libre and CurTime() >= libre)
end
-- La parade se ferme-t-elle au premier coup paré ? (panel ark_toshi_parade_fin_au_contact)
function K.FinAuContact() return (tonumber(K.CFG.PARADE.fin_au_contact) or 0) >= 1 end

-- Garde parfaite de 2 s (18/11) ---------------------------------------------------------------------------------------
-- Échéance de la fenêtre en cours, ou nil. Serveur : celle que K.DebutGarde a ouverte (s.parfaiteJusqua). Client :
-- celle qu'a apportée le message de la posture de parade (Ark_Toshi.JouerAnim, sh_ark_toshi_anim.lua : t0 + jusqua),
-- effacée par l'arrêt de cette anim et par le relâchement local de la garde. Toujours bornée par sa preuve locale :
-- garde levée, vivant, échéance pas encore passée (rien ne peut rester collé).
function K.FenetreParfaite(ply)
    if not IsValid(ply) then return end
    -- échéance lue d'abord (champ Lua) : lu à chaque tick par le crochet Move, pour tous les joueurs
    local fin
    if SERVER then
        local s = ply.Ark_Toshi_Cb
        fin = s and s.parfaiteJusqua
    else
        fin = ply.Ark_Toshi_ParfaiteJusqua
    end
    if not fin or CurTime() >= fin then return end
    if ply:Alive() and K.Garde(ply) then return fin end
end
-- Immobile pendant la fenêtre (clé du panel parfaite_immobile, 1 = oui)
function K.ParfaiteImmobile(ply)
    return (tonumber(K.CFG.PARADE.parfaite_immobile) or 0) >= 1 and K.FenetreParfaite(ply) ~= nil
end
-- 22/11 : nom de « séquence » du message d'anims qui annonce la fenêtre de la garde parfaite aux clients, sans geste
-- (Ark_Toshi.AnnoncerParade, sh_ark_toshi_anim.lua) : la fenêtre joue les gestes de la famille de garde du mode.
K.ANNONCE_PARADE = "#parade"
-- Ni dash ni double saut pendant la fenêtre (crochet d'ark_core : sv_dash / cl_dash, sv_jump_server / cl_jump_client)
hook.Add("Ark_DeplacementRefuse", "Ark_Toshi_GardeParfaite", function(ply)
    if K.ParfaiteImmobile(ply) then return true end
end)
-- 16/11 (retours 2, 2e constat) : Ark_Toshi_Lame ne vaut que pour le mode kenjutsu. Sa sortie la laisse à « dos » (pour
-- l'anim de rangement) et rien ne la remet : un taijutsu expert qui avait sorti un katana une fois n'avait plus JAMAIS
-- sa posture de combat (PostureVoulue la refusait, lame « au dos »), jusqu'à la prochaine lame sortie.
function K.LameEnMain(ply)
    return IsValid(ply) and (ply:GetNWString("Ark_Toshi_Mode", "main") ~= "kenjutsu" or ply:GetNWString("Ark_Toshi_Lame", "main") == "main")
end

-- Notre combat remplace-t-il le kenjutsu classique pour ce joueur ? Lu par ark_kenjutsu (enchaînement, garde,
-- rangement, locomotion, dessin de la lame), des deux côtés.
function Ark_Toshi.RemplaceClassique(ply) return K.Mode(ply) == "kenjutsu" end

-- Taijutsu expert en cours (mode combat du serveur, mains nues, voie de l'expert) : ses clics sont ceux de
-- weapon_ark_toshi. Lu par ark_combat (cl_melee, sv_melee) pour ne pas lancer en plus le coup de poing du serveur.
function Ark_Toshi.TaijutsuExpert(ply) return K.Mode(ply) == "combat" end

-- 24/11 (Toshi : « les Hyuga ont tous le taijutsu expert, mais le Juken parfait, c'est encore ses propres M1 ») : LE JUKEN
-- PARFAIT PASSE DEVANT LES COUPS DU TAIJUTSU EXPERT. Le mode reste « combat » (parade F, brise-garde, endurance, arme :
-- les siens), mais tant que le Juken est actif, ses M1 sont ceux des poings du nouveau système (Ark_Toshi.PoingsCommuns
-- et PoingsNouveau plus bas) : le combo de huit coups de sv_melee.lua à m1_playback_mult, élan, prédiction et rotation
-- de Ark_Toshi.JukenNouveau. Depuis b7167429c (16/11), sv_melee refusait tous ses clics : le combo ne partait jamais.
-- Lu des deux côtés au tick de la commande (deux variables réseau déjà là) : serveur et prédiction choisissent pareil.
function Ark_Toshi.JukenActif(ply)
    return IsValid(ply) and ply:GetNWBool("Ark_JukenParfaitActive", false) == true
        and string.lower(ply:GetNWString("CharacterClan", "") or "") == "hyuga"
end
function Ark_Toshi.JukenExpert(ply) return K.Mode(ply) == "combat" and Ark_Toshi.JukenActif(ply) end

-- 16/11 (décision de Toshi) : TAIJUTSU NORMAL (sans la voie de l'expert), mode « poings ». La mécanique du nouveau
-- combat (garde sur la touche du menu, parade, brise-garde, endurance) par-dessus les coups, les animations, la
-- locomotion et le dash du serveur : ses M1 et son M3 restent les siens (même ressenti), le M3 sert de brise-garde.
-- Garde : « poings levés » du serveur (arkaia_m_hand_idle_loop, déjà sur les modèles), aucun proxy, aucun asset.
-- 24/11 : aussi les M1 du Juken parfait en taijutsu expert (Ark_Toshi.JukenExpert).
function Ark_Toshi.PoingsCommuns(ply) return K.Mode(ply) == "poings" or Ark_Toshi.JukenExpert(ply) end

-- 22/11 (Toshi : « sur le Kenjutsu, il y a trois gardes différentes, il ne faut pas que ça les rejoue ») : UNE FAMILLE DE
-- GESTES DE GARDE PAR MODE, de bout en bout : posture de la parade (F), coup paré (geste de celui qui pare), garde cassée
-- (brise-garde, parade ratée). Avant, une lame mélangeait deux familles : à l'appui de F, la garde à une lame
-- (Single_DualGuard, fenêtre de parade, coup paré, garde cassée), puis en restant sur F la garde à deux lames du
-- Kenjutsu Expert (KenExpert, lame passée dans l'autre main, marche en garde), qui alternaient.
-- Choix du mode : K.CFG.GARDE_FAMILLE (un seul endroit). Champs d'une famille :
--  * tenue {seq, duree} : la posture de la parade (en boucle, toute la fenêtre) ;
--  * pareur {seq, vitesse} : coup paré ; brisee {seq, duree} : garde cassée, jouée sur duree s ;
--  * cote {main, seq} : la main qui protège à l'écran (« droite », « gauche », « deux ») et celle que la séquence lève
--    vraiment (relevée dans le .mdl). Différentes : gestes affichés en miroir (miroir, déduit ; C.GARDE_MIROIR) ;
--    proxy : gestes joués par le corps du proxy (taijutsu expert). Durées = (images - 1) / cadence.
-- Séquences de chaque famille (relevées dans les modèles le 22/11) :
--  * lame (une lame, models/slayn/arkaia/arkaia_ken_classic/dual_guard_right_v1.mdl, garde de la main droite) :
--    Arkaia_Single_DualGuard_block_start (27 i), _block_loop (602 i), _block_hit (52 i), _block_hit_break (62 i),
--    _block_end (37 i), _walk_<8 directions> (65 i), toutes à 60 i/s. C'est la garde à deux lames du Kenjutsu
--    Expert refaite pour la main droite (mêmes images) : aucun miroir, la lame reste dans sa main. Décision de Toshi
--    (22/11) : « celle qui s'exécute à l'appui ».
--  * ken_expert (deux lames, slot wOS mod12) : Arkaia_KenExpert_hit_block_start, _hit_block_loop, _hit_block_hit,
--    _hit_block_hit_break, _walk_block_<8 directions> (mêmes images), menés par le bras gauche.
-- 22/11 (Toshi : « la parade à une lame doit apparaître avec la main DROITE et pas la gauche ; contrairement à la parade
-- du kenjutsu à deux lames, qui part avec la main GAUCHE et pas la droite ») : relevé dans les .mdl (pose de chaque image,
-- main par rapport au buste Spine2, en u) : Single_DualGuard_block_loop lève la main DROITE devant (avant 22, haut 12 ;
-- gauche basse, en arrière : -13 / -8), KenExpert_hit_block_loop est son miroir exact (main GAUCHE devant, 22 / 12). Une
-- lame : telle quelle (droite). Kenjutsu Expert : plus de miroir (il datait du 18/11 : « la droite protège ») : la gauche.
--  * bras_croises (poings) : la garde bras croisés des réactions du serveur (arkaia_m_guard_loop, slot wOS cancer, celle
--    qui jouait à l'appui), garde cassée arkaia_m_guard_guardbreak_start ; pas de coup paré à elle.
--  * taijutsu (taijutsu expert, proxy) : sa garde arkaia_taiexpert_grd0, coup paré arkaia_taiexpert_ght1, garde cassée
--    arkaia_m_guard_guardbreak_start.
-- Plus de garde tenue (22/11) : ni entrée, ni marche en garde, ni coup bloqué.
K.CFG.FAMILLES_GARDE = {
    lame = {
        -- 22/11 : absente des modèles de joueur (seul ark_toshi_kenjutsu.mdl l'inclut) : le proxy la joue (K.GardeAuProxy)
        tenue = {seq = "Arkaia_Single_DualGuard_block_loop", duree = 601 / 60},
        proxy_si_absente = true,
        pareur = {seq = "Arkaia_Single_DualGuard_block_hit", vitesse = 0.85 / (20 / 30)},
        brisee = {seq = "Arkaia_Single_DualGuard_block_hit_break", duree = 2},
        cote = {main = "droite", seq = "droite"},        -- main droite, jouée telle quelle (lame en main droite)
    },
    ken_expert = {
        tenue = {seq = "Arkaia_KenExpert_hit_block_loop", duree = 601 / 60},
        pareur = {seq = "Arkaia_KenExpert_hit_block_hit", vitesse = 0.85 / (20 / 30)},
        brisee = {seq = "Arkaia_KenExpert_hit_block_hit_break", duree = 2},
        cote = {main = "gauche", seq = "gauche"},        -- main gauche (lame gauche levée), jouée telle quelle
    },
    bras_croises = {
        tenue = {seq = "arkaia_m_guard_loop"},
        brisee = {seq = "arkaia_m_guard_guardbreak_start", duree = 2},
        cote = {main = "deux", seq = "deux"},            -- bras croisés
    },
    taijutsu = {
        tenue = {seq = "arkaia_taiexpert_grd0", fondu = 0.2},
        pareur = {seq = "arkaia_taiexpert_ght1", vitesse = 1},
        brisee = {seq = "arkaia_m_guard_guardbreak_start", duree = 2},
        proxy = true,
        cote = {main = "deux", seq = "deux"},            -- garde des deux poings
    },
}
-- mode d'ark_toshi -> famille (une lame, Kenjutsu Expert, poings, taijutsu expert, objets de combat)
-- Objets de combat (mode « objet », K.CFG.OBJETS) : les bras croisés, pour les cinq. Chacun se tient à une main, la
-- droite : bras croisés, c'est elle qui passe devant le buste, l'objet (gunbai, éventail, Fuma, flûte, bulle) fait
-- écran. La garde à une lame (lame) n'est jouée que par le corps du proxy (absente des modèles de joueur), qui ne porte
-- pas l'objet ; celle du Kenjutsu Expert lève la main GAUCHE, vide ; celle du taijutsu expert est au proxy aussi.
K.CFG.GARDE_FAMILLE = {kenjutsu = "lame", expert = "ken_expert", poings = "bras_croises", combat = "taijutsu",
                       objet = "bras_croises"}
-- posture du proxy d'une famille (une table par famille, jamais recréée) : jouée par le proxy (taijutsu expert), ou
-- quand sa tenue manque au vrai modèle (K.GardeAuProxy) ; raison du diagnostic quand elle est sur le vrai modèle
for _, F in pairs(K.CFG.FAMILLES_GARDE) do
    -- miroir déduit du côté : la main voulue n'est pas celle que la séquence lève
    F.miroir = (F.cote and F.cote.main ~= F.cote.seq) or nil
    F.def = {seq = F.tenue.seq, proxy = true, fondu = F.tenue.fondu or 0.15, miroir = F.miroir}
    F.sansVrai = "garde à la lame : parade " .. F.tenue.seq .. " sur le vrai modèle"
end
-- Famille de garde du joueur (selon son mode), ou nil
function K.FamilleGarde(ply)
    local nom = K.CFG.GARDE_FAMILLE[K.Mode(ply)]
    return nom and K.CFG.FAMILLES_GARDE[nom] or nil
end
-- 22/11 (Toshi, capture du Kenjutsu classique pendant F : « problème de garde », perso debout, droit, bras le long du
-- corps) : LA PARADE D'UNE LAME PASSE PAR LE PROXY QUAND LE VRAI MODÈLE NE L'A PAS. Ses séquences (Single_DualGuard_*,
-- dual_guard_right_v1.mdl) ne sont dans AUCUN slot wOS des modèles de joueur : seul le modèle d'anims du proxy les inclut
-- (ark_toshi_kenjutsu.mdl, contenu #11 Toshi). La tenue était demandée au vrai modèle (K.PoseGarde) et le proxy se
-- retirait (« garde à la lame ») : séquence -1, la cascade retombait sur la posture de base, puis sur rien. Une famille
-- jouée par le proxy (taijutsu expert), ou marquée proxy_si_absente (une lame) dont la tenue manque au vrai modèle : le
-- corps du proxy la joue, une seule source. Les autres (Kenjutsu Expert en miroir, bras croisés des poings, slots wOS de
-- tous les modèles) restent sur le vrai modèle. Id inconnu (SeqId pas encore chargé) : le vrai modèle, comme avant.
function K.GardeAuProxy(ply, F)
    if not F then return false end
    if F.proxy then return true end
    if not F.proxy_si_absente then return false end
    local id = Ark_Toshi.SeqId and Ark_Toshi.SeqId(ply, F.tenue.seq)
    return id ~= nil and id < 0
end
-- 22/11 (Toshi : « que je puisse répliquer ») : le coup paré (geste du pareur, `pareur` de sa famille) ne retient pas la
-- riposte : le M1 qui part l'arrête. Serveur : à chaque coup qui part (K.ClicGauche, Ark_Toshi.PvP) ; joueur local : au
-- clic (cl_ark_toshi_combat.lua). Une lame et taijutsu expert : le geste du coup le remplace déjà ; Kenjutsu Expert : son
-- M1 n'est pas un de nos gestes. Rend true si un geste a été arrêté. Garde encore levée : rien (le clic est une parade).
function Ark_Toshi.CouperGestePareur(ply)
    local st = IsValid(ply) and ply.Ark_Toshi_Anim
    if not st or K.Garde(ply) then return false end
    local F = K.FamilleGarde(ply)
    if not (F and F.pareur and st.seq == F.pareur.seq) then return false end
    Ark_Toshi.StopAnim(ply)
    return true
end

-- 21/11 (Toshi : « le nouveau système de PvP doit être partout, au niveau des mouvements comme des frappes ») : LES POINGS
-- DANS LE NOUVEAU SYSTÈME. Gestes, dégâts et combos de classe restent ceux du serveur (sv_melee.lua, « les animations
-- qu'il a de base ») ; ce qui change est le mouvement, celui des autres styles :
--  * le M1 part de la COMMANDE (crochet KeyPress, comme le clic d'une arme) et non plus d'un message : au même tick chez
--    le serveur et chez le joueur local, ce qui permet de prédire son geste et son élan sans correction de position ;
--  * élan au départ de chaque coup (C.ELAN_POINGS), plus de gel (Ark_CombatFrozen) ;
--  * coup prédit chez le joueur local (cl_ark_toshi_poings.lua, C.PREDICTION) ;
--  * corps et touche du serveur qui suivent la caméra pendant le coup (Ark_Toshi.LacetCorps, ROTATION_COUP) ;
--  * course rapide au-delà de toshi_course_rapide (K.CourseRapide).
-- toshi_poings_nouveau = 0 au panel : les poings d'avant (message, gel du panel, rien de tout ça), relu à chaque appel.
function Ark_Toshi.PoingsNouveau(ply)
    if K.Mode(ply) ~= "poings" and not Ark_Toshi.JukenExpert(ply) then return false end
    local v = ARK_E and tonumber((ARK_E("toshi_poings_nouveau")))
    return v == nil or v >= 1
end

-- retours 22/11 : un coup paré des poings ou du Kenjutsu Expert a-t-il les effets d'un coup de lame paré (élan coupé,
-- recul, garde cassée jouée jusqu'à la fin de l'étourdissement) ? Panel : ark_toshi_parade_attaquant_complet. Partagé :
-- le serveur (sv_ark_toshi_combat.lua) et le joueur local (cl_ark_toshi_poings.lua, coup paré arrêté chez lui).
function K.ParadeComplete() return (tonumber(K.CFG.PARADE.attaquant_complet) or 0) >= 1 end

-- Élan du départ d'un coup aux poings (vitesse, durée), partagé : le serveur (Ark_Toshi.PvP.DebutCoupPoings) et la
-- prédiction du joueur local le calculent pareil, au même tick, avec la même visée. Le calcul est celui des chorégraphies
-- (Ark_Toshi.VitesseElan : repère de visée, AMORTI_ELAN du lanceur). nil : pas d'élan (force 0).
local EV_ELAN_POINGS = {0, "elan", dir = {1, 0, 0}, force = 0, duree = 0.2, amorti = true, qui = "a"}
function Ark_Toshi.ElanPoings(ply)
    local E = C.ELAN_POINGS
    if not E or not Ark_Toshi.VitesseElan then return end
    local f = tonumber(ply:OnGround() and E.force or E.air) or 0
    if f <= 0 then return end
    EV_ELAN_POINGS.force, EV_ELAN_POINGS.duree = f, math.max(tonumber(E.duree) or 0.2, 0.01)
    return Ark_Toshi.VitesseElan(ply, EV_ELAN_POINGS, true)
end

-- Coup des poings en cours (le geste du serveur) : sa fenêtre [t0, fin[ porte le lacet du corps (Ark_Toshi.LacetCorps),
-- lu par la touche du serveur (sh_melee_class_combo.lua, GetOBB) et par le corps affiché (cl_ark_toshi_poings.lua).
-- Serveur : posé quand le coup part ; joueur local : par la prédiction ; autres joueurs : à l'arrivée du geste.
function Ark_Toshi.DebutCoupPoings(ply, duree, t)
    t = t or CurTime()
    local cp = {t0 = t, fin = t + math.max(tonumber(duree) or 0, 0.05)}
    ply.Ark_Toshi_CoupPoings = cp
    return cp
end

-- 21/11 (Toshi : « le nouveau système de combat ne fonctionne pas sur le Kenjutsu Expert ») : LE KENJUTSU EXPERT DANS LE
-- NOUVEAU SYSTÈME. Ses coups à deux lames (M1 d'ARK_COMBO, sh_expert_style.lua), leurs gestes et leurs dégâts restent
-- les siens ; le mouvement devient celui des autres styles : élan au départ de chaque coup (C.KEN_EXPERT), plus de
-- marche bridée pendant l'enchaînement, coup prédit chez le joueur local (cl_expert_pvp.lua), corps et touche qui
-- suivent la caméra (fenêtre du coup : Ark_Toshi.DebutCoupPoings, même loi ROTATION_COUP). ark_toshi_ken_expert_nouveau
-- = 0 au panel : le Kenjutsu Expert d'avant, relu à chaque appel.
function Ark_Toshi.KenExpertNouveau(ply)
    if K.Mode(ply) ~= "expert" then return false end
    local E = C.KEN_EXPERT
    return not E or (tonumber(E.nouveau) or 1) >= 1
end

-- Élan du départ du coup « rang » (1 à 4) du M1 à deux lames : même calcul que les poings (Ark_Toshi.VitesseElan,
-- AMORTI_ELAN du lanceur), forces du panel (C.KEN_EXPERT.coup1..coup4 au sol, air en l'air). nil : pas d'élan.
local EV_ELAN_KEN = {0, "elan", dir = {1, 0, 0}, force = 0, duree = 0.15, amorti = true, qui = "a"}
function Ark_Toshi.ElanKenExpert(ply, rang)
    local E = C.KEN_EXPERT
    if not E or not Ark_Toshi.VitesseElan then return end
    local f = tonumber(ply:OnGround() and E["coup" .. tostring(rang or 1)] or E.air) or 0
    if f <= 0 then return end
    EV_ELAN_KEN.force, EV_ELAN_KEN.duree = f, math.max(tonumber(E.duree) or 0.15, 0.01)
    return Ark_Toshi.VitesseElan(ply, EV_ELAN_KEN, true)
end

-- 22/11 (Toshi : « le même PvP partout ») : LE JUKEN PARFAIT (Hyuga) DANS LE NOUVEAU SYSTÈME. Son combo de huit coups
-- (sv_melee.lua : un clic le lance, un clic entre deux coups retient le suivant) garde son geste, ses dégâts et ses
-- effets ; il prend le mouvement des poings : plus de gel, un petit élan à chaque coup (au clic qui le lance ou le
-- retient, C.JUKEN), combo prédit chez le joueur local (cl_ark_toshi_poings.lua), corps et touche qui suivent la caméra
-- (fenêtre du coup, même loi ROTATION_COUP, bornée pendant l'élan). Un coup interrompu (paré, étourdi, garde levée)
-- arrête le combo. ark_toshi_juken_nouveau = 0 au panel : le Juken d'avant (gelé, ni élan ni prédiction), relu à chaque
-- combo. Seulement aux poings du nouveau système (Ark_Toshi.PoingsNouveau) : c'est son clic qui lance le combo. 24/11 :
-- taijutsu expert compris (Ark_Toshi.JukenExpert), le mode de tous les Hyuga.
function Ark_Toshi.JukenNouveau(ply)
    if not Ark_Toshi.PoingsNouveau(ply) then return false end
    local J = C.JUKEN
    return not J or (tonumber(J.nouveau) or 1) >= 1
end

-- Élan d'un coup du Juken : même calcul que les poings (Ark_Toshi.VitesseElan, AMORTI_ELAN du lanceur), forces du panel
-- (C.JUKEN : force au sol, air en l'air). nil : pas d'élan.
local EV_ELAN_JUKEN = {0, "elan", dir = {1, 0, 0}, force = 0, duree = 0.2, amorti = true, qui = "a"}
function Ark_Toshi.ElanJuken(ply)
    local J = C.JUKEN
    if not J or not Ark_Toshi.VitesseElan then return end
    local f = tonumber(ply:OnGround() and J.force or J.air) or 0
    if f <= 0 then return end
    EV_ELAN_JUKEN.force, EV_ELAN_JUKEN.duree = f, math.max(tonumber(J.duree) or 0.2, 0.01)
    return Ark_Toshi.VitesseElan(ply, EV_ELAN_JUKEN, true)
end

-- Départ d'un coup du Juken, à l'heure t de la commande : la fenêtre du coup va jusqu'à `fin` (celle du combo en cours
-- est prolongée : le corps garde son lacet d'un coup à l'autre), puis l'élan du coup (sauf `sansElan`). Partagé : le
-- serveur (sv_melee.lua) et la prédiction du joueur local le font au même tick. Rend l'élan posé, ou nil.
function Ark_Toshi.DebutCoupJuken(ply, fin, t, sansElan)
    t = t or CurTime()
    -- taijutsu expert : un de ses gestes encore affiché (coup d'avant l'activation, dash, coup paré) cacherait le combo,
    -- joué sur le vrai modèle, derrière le corps du proxy : il s'arrête quand le coup part, des deux côtés
    local st = ply.Ark_Toshi_Anim
    if st and not st.posture and Ark_Toshi.JukenExpert(ply) and Ark_Toshi.StopAnim then Ark_Toshi.StopAnim(ply) end
    local cp = ply.Ark_Toshi_CoupPoings
    if cp and cp.juken and t < cp.fin then
        if fin > cp.fin then cp.fin = fin end
    else
        cp = Ark_Toshi.DebutCoupPoings(ply, fin - t, t)
        cp.juken = true
    end
    if sansElan then return end
    local v, duree = Ark_Toshi.ElanJuken(ply)
    if v then return Ark_Toshi.Elan(ply, v, duree, nil, true) end
end

-- OBJETS DE COMBAT DANS LE NOUVEAU SYSTÈME (Toshi : « le même PvP partout »). Lame du kenjutsu sortie (InKenjutsu) avec
-- un de ces objets en main : mode « objet » (sv_ark_toshi_combat.lua, ModeVoulu) au lieu de « main ». Leur détection
-- d'avant reste : TYPES_EPEES = false (pas une lame, pas de mode kenjutsu). Les menottes n'en sont pas (mode « main »).
-- Ce qui change : F = la parade parfaite commune (famille de garde : GARDE_FAMILLE.objet), et le coup au corps-à-corps
-- de l'objet prend le mouvement des autres styles (élan C.OBJETS, plus de gel, coup prédit, corps qui suit la caméra).
-- Gestes, dégâts, effets et pouvoirs restent ceux de l'objet. `coup` : le coup au corps-à-corps qui passe au nouveau
-- système, nil = aucun (ses clics sont des pouvoirs, inchangés) :
--  * « classique » : son M1, l'enchaînement du kenjutsu classique (ARK_COMBO, ark_kenjutsu sv_classic.lua K.Primary),
--    mené comme celui du Kenjutsu Expert (sh_expert_style.lua, X.M1Objet) ; son clic droit (libre) : le brise-garde de
--    la couche commune, comme une lame ;
--  * « secondary » : son clic droit, le coup d'épée de l'ancien enchaînement (ark_swep_base_kenjutsu.lua,
--    SWEP:HandleAttack), geste `geste`.
K.CFG.OBJETS = {
    ark_swep_gunbai = {coup = "classique"},          -- M1 : enchaînement classique ; R : renvoi de technique
    ark_swep_fuma_shuriken = {coup = "classique"},   -- M1 : enchaînement classique ; R : lancer, E : téléport
    ark_swep_bubulle = {coup = "secondary", geste = "ark_kenjutsu_slash"},   -- M1 : jet de bulle ; E : bulle
    ark_swep_flute = {},                             -- M1 : onde en cône ; clic droit : onde autour ; R : requiem
    ark_swep_eventail = {},                          -- M1 : lame de vent ; clic droit : ouragan ; R : tornade
}
-- Réglage du panel (ark_toshi_objets_nouveau, C.OBJETS.nouveau), relu à chaque appel
function Ark_Toshi.ObjetsActif()
    local O = C.OBJETS
    return not O or (tonumber(O.nouveau) or 1) >= 1
end
-- L'objet de combat tenu (sa ligne de K.CFG.OBJETS), ou nil
function Ark_Toshi.ObjetTenu(ply)
    local w = IsValid(ply) and ply:GetActiveWeapon()
    return IsValid(w) and K.CFG.OBJETS[w:GetClass()] or nil
end
-- Le nouveau système mène-t-il ce joueur, objet de combat en main ?
function Ark_Toshi.ObjetsNouveau(ply) return K.Mode(ply) == "objet" and Ark_Toshi.ObjetsActif() end
-- Ce clic (« classique », « secondary ») est-il le coup au corps-à-corps de l'objet tenu, dans le nouveau système ?
function Ark_Toshi.CoupObjet(ply, clic)
    if not Ark_Toshi.ObjetsNouveau(ply) then return false end
    local O = Ark_Toshi.ObjetTenu(ply)
    return O ~= nil and O.coup == clic
end
-- Élan du départ d'un coup d'objet (vitesse, durée) : même calcul que les poings, forces du panel (C.OBJETS)
local EV_ELAN_OBJET = {0, "elan", dir = {1, 0, 0}, force = 0, duree = 0.2, amorti = true, qui = "a"}
function Ark_Toshi.ElanObjet(ply)
    local E = C.OBJETS
    if not E or not Ark_Toshi.VitesseElan then return end
    local f = tonumber(ply:OnGround() and E.force or E.air) or 0
    if f <= 0 then return end
    EV_ELAN_OBJET.force, EV_ELAN_OBJET.duree = f, math.max(tonumber(E.duree) or 0.2, 0.01)
    return Ark_Toshi.VitesseElan(ply, EV_ELAN_OBJET, true)
end

-- La garde (touche toshi_garde du menu des touches) sert-elle à ce joueur ? En combat dans nos modes, avec une lame du
-- kenjutsu dans son équipement, ou avec la voie du taijutsu expert. Lu par le menu des touches (visible).
function Ark_Toshi.GardeDisponible(ply)
    if not IsValid(ply) then return false end
    -- 16/11 (retours 2) : tout joueur qui se bat aux poings a la garde : la touche est montrée à tous, tant que le
    -- nouveau combat est actif
    if Ark_Toshi.Actif() then return true end
    if K.EnCombat(ply) then return true end
    for _, w in ipairs(ply:GetWeapons()) do
        if K.TypeEpee(w) then return true end
    end
    return ARK_TAI_EXPERT ~= nil and ARK_TAI_EXPERT.Autorise ~= nil and ARK_TAI_EXPERT.Autorise(ply) == true
end

-- Notre couche commune (garde F, parade, brise-garde au clic droit, endurance) sert-elle ce joueur à la place de la
-- garde du classique ? Une lame (kenjutsu) ou le Kenjutsu Expert à deux lames (expert). Objets de combat (mode
-- « objet ») : le M1 classique du gunbai et du Fuma (parade au clic en garde, coût d'un coup), leur clic droit libre
-- (brise-garde), comme le Kenjutsu Expert.
function Ark_Toshi.GardeCommune(ply)
    local m = K.Mode(ply)
    return m == "kenjutsu" or m == "expert" or m == "poings" or m == "objet"
end

-- Notre combat pilote-t-il l'animation du joueur en ce moment ? Une lame ; expert et objets de combat seulement pendant
-- notre garde (la locomotion du classique se retire devant ses gestes).
function Ark_Toshi.PiloteAnim(ply)
    local m = K.Mode(ply)
    return m == "kenjutsu" or ((m == "expert" or m == "objet") and K.Garde(ply))
end

-- Type d'une épée (arme ou classe d'arme) : « katana », « one_hand », « two_hand », « greatsword », ou nil (pas une épée)
function K.TypeEpee(arme)
    local classe, def
    if isstring(arme) then
        classe = arme
        def = weapons.GetStored(classe)
    elseif IsValid(arme) then
        classe, def = arme:GetClass(), arme
    end
    if not classe or classe == "weapon_ark_toshi" then return end
    local t = def and def.Ark_Toshi_TypeEpee
    if t == nil then t = K.CFG.TYPES_EPEES[classe] end
    if t == nil and def and def.IsArkKenjutsu == true and def.ArkClassicKenjutsu ~= false then t = K.CFG.TYPE_DEFAUT end
    if t and K.CFG.EPEES[t] then return t end
end

-- 16/11 : un geste du serveur joue sur le vrai modèle : technique du kenjutsu classique (kenjutsu_01 à 05, ark_combo),
-- coup spécial R ou autre technique (geste ARK_ANIM), attaque du serveur (Ark_AttackAnim). Nos postures s'effacent,
-- sinon le corps proxy cachait le vrai modèle et la technique jouait sans qu'on la voie.
-- 16/11 (retours 3, « le dash sur le côté semble coupé ») : le geste de dash du serveur (ARK_ANIM:Play, ark_dash_gauche,
-- _droite, _arriere) est un calque du VRAI modèle. Une lame : notre posture le cachait derrière le proxy dès la fin de
-- la poussée (la course rapide la lâchait ~0,2 s, le temps que la vitesse retombe sous toshi_course_rapide), sur un
-- geste d'une seconde. Tant qu'il joue, nos postures s'effacent dans tous les styles ; il est rendu jusqu'au bout, sauf
-- si le joueur frappe, garde ou dashe à nouveau (Ark_Toshi.ReprendreLaMain, côté serveur).
-- Client : le geste réellement joué (ARK_ANIM.GesteEnCours, cl_anim.lua), relâché à sa fin ou à son arrêt. Serveur :
-- l'échéance posée au dash (Ark_OnLateralDash, sv_ark_toshi_combat.lua). Aucune variable réseau.
local DASH_CLES = {"ark_dash_gauche", "ark_dash_droite", "ark_dash_arriere"}
local seqsDash          -- séquence -> true, construit une fois (catalogue d'ark_anims)
function Ark_Toshi.DashServeur(ply)
    if SERVER then return (ply.Ark_Toshi_DashJusqua or 0) > CurTime() end
    local g = ARK_ANIM and ARK_ANIM.GesteEnCours and ARK_ANIM.GesteEnCours(ply)
    if not g then return false end
    if not seqsDash then
        local S = ARK_ANIM.Sequences
        if not S then return false end
        seqsDash = {}
        for _, k in ipairs(DASH_CLES) do if S[k] then seqsDash[S[k]] = true end end
    end
    return seqsDash[g] == true
end

-- 16/11 (retours 3, « l'invisibilité ne rend plus invisible ») : un joueur que le jeu ne montre pas. Le serveur le cache
-- par PrePlayerDraw (Invisibilité Ninja, éclaireur, palourde...) : notre corps de proxy, ses greffes (tête, accessoires),
-- l'arme et la seconde lame dessinées dessus, notre jauge au-dessus de sa tête, nos particules et nos sons ne passent pas
-- par là et le montraient quand même. Tout notre dessin le consulte. Invisibilités : ARK_IsPlayerInvisible (Invisibilité
-- Ninja, éclaireur, palourde, clignement d'Izuno, convoi, mode staff) ; aussi mort, spectateur, NoDraw. Une fois par image
-- côté client (rien d'alloué).
local function CacheBrut(ent)
    if ent:IsPlayer() then
        if not ent:Alive() or (ent.GetObserverMode and ent:GetObserverMode() ~= 0) then return true end    -- 0 : OBS_MODE_NONE
        if ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(ent) then return true end
    end
    return ent:GetNoDraw() == true
end
function Ark_Toshi.Cache(ent)
    if not IsValid(ent) then return true end
    if not CLIENT or not FrameNumber then return CacheBrut(ent) end
    local f = FrameNumber()
    if ent.Ark_Toshi_CacheImage ~= f then
        ent.Ark_Toshi_CacheImage = f
        ent.Ark_Toshi_CacheVal = CacheBrut(ent)
    end
    return ent.Ark_Toshi_CacheVal
end

-- 16/11 (retours 4, « quand je mets des techniques, l'animation de taijutsu prend le dessus, on ne voit pas
-- l'exécution ») : une technique du serveur se joue sur le VRAI modèle (geste ARK_ANIM:Play : signes, lancer, R du
-- classique, réaction ; ou la séquence de charge du chakra). Une lame et taijutsu expert : notre posture (repos, marche,
-- course) le cachait derrière le corps du proxy. La règle d'au-dessus (Ark_GestureAnimCurrent) ne voit que les gestes
-- en BOUCLE : le serveur ne la remplit pas pour un geste unique, c'est-à-dire presque toutes les techniques.
-- Client : le geste réellement joué (ARK_ANIM.GesteJoue, cl_anim.lua : relâché à sa fin, borné par la durée annoncée),
-- les signes (IsMudrasActive) et la charge (IsChargingChakra), mêmes états que Ark_Toshi.JutsuEnCours ; tenu
-- TECHNIQUE_TENUE s de plus (signes -> lancer : la variable et le geste n'arrivent pas au même tick, la posture ne
-- doit pas resurgir entre les deux). Serveur : Ark_Toshi.JutsuEnCours (sv_ark_toshi.lua). Aucune variable réseau.
local TECHNIQUE_TENUE = 0.2
function Ark_Toshi.TechniqueServeur(ply)
    if SERVER then return Ark_Toshi.JutsuEnCours ~= nil and Ark_Toshi.JutsuEnCours(ply) == true end
    local t = CurTime()
    local A = ARK_ANIM
    local lire = A and (A.GesteJoue or A.GesteEnCours)
    if ply:GetNWBool("IsMudrasActive", false) or ply:GetNWBool("IsChargingChakra", false) or (lire and lire(ply)) then
        ply.Ark_Toshi_TechniqueVue = t
        return true
    end
    local vue = ply.Ark_Toshi_TechniqueVue
    return vue ~= nil and t - vue < TECHNIQUE_TENUE
end

-- 16/11 (retours 5, « des techniques que je ne vois pas, genre Déferlement du Hakke ») : la règle d'au-dessus ne voit
-- que l'état local de cl_anim (ARK_ANIM:Play), borné par la durée que le SERVEUR annonce. Ce qu'un autre système pose
-- sur le vrai modèle restait sous le proxy : gestes posés en direct (Minato, Ermite, Kuchiyose, Matatabi, émotes...),
-- geste d'ARK_ANIM qui joue plus longtemps que sa durée annoncée, séquence principale d'un autre addon (prise du Hakke,
-- Tourbillon, vols, montures...). Réglages et liste : C.ANIM_ETRANGERE (sh_ark_toshi_config.lua).
-- Rend la raison (chaîne constante, diagnostic) ou nil. Client seulement, une fois par image et par joueur (mémo sur
-- l'entité), appelé pour les seuls joueurs qui auraient une posture. Rien d'alloué par image : tables de suivi créées une
-- fois par joueur, activités des séquences lues une fois par (modèle, séquence).
local ETR = C.ANIM_ETRANGERE
local RAISON_CALQUE, RAISON_ETAT, GENRE, IGN_EXACT, IGN_PREFIXE = {}, {}, {}, {}, {}
local VIDE = {}
if ETR then
    for _, s in ipairs(ETR.calques or {}) do RAISON_CALQUE[s] = "geste d'un autre système sur le vrai modèle (calque " .. s .. ")" end
    local codes = {bool = 1, chaine = 2, echeance = 3, echeance2 = 4, entite = 5, arret = 6, champ = 7}
    for i, e in ipairs(ETR.etats or {}) do
        GENRE[i] = codes[e[1]] or 1
        RAISON_ETAT[i] = "animation d'un autre système : " .. tostring(e[3] or e[2])
    end
    for _, n in ipairs(ETR.ignorer or {}) do
        if n:sub(-1) == "*" then IGN_PREFIXE[#IGN_PREFIXE + 1] = n:sub(1, -2) else IGN_EXACT[n] = true end
    end
end
local ignores = {}          -- modèle -> séquence -> true (geste du moteur ignoré) / false
local function GesteIgnore(ply, seq)
    local mdl = ply:GetModel() or ""
    local t = ignores[mdl]
    if not t then t = {} ignores[mdl] = t end
    local v = t[seq]
    if v ~= nil then return v end
    local nom = ply.GetSequenceActivityName and ply:GetSequenceActivityName(seq) or ""
    if not isstring(nom) or nom == "" then return false end     -- modèle en chargement : pas mis en cache
    v = IGN_EXACT[nom] == true
    if not v then
        for i = 1, #IGN_PREFIXE do
            if nom:sub(1, #IGN_PREFIXE[i]) == IGN_PREFIXE[i] then v = true break end
        end
    end
    t[seq] = v
    return v
end
-- un calque joue-t-il ? suivi par emplacement : séquence, depuis quand (t0), dernier cycle et quand il a bougé (tc)
local function CalqueJoue(ply, slot, suivi, t)
    local w = ply:GetLayerWeight(slot)
    local s = suivi[slot]
    if not w or w <= ETR.poids_min then
        if s then s.seq = nil end
        return false
    end
    local seq = ply:GetLayerSequence(slot)
    if not seq or seq < 0 or GesteIgnore(ply, seq) then return false end
    local c = ply:GetLayerCycle(slot) or 0
    if not s then s = {} suivi[slot] = s end
    if s.seq ~= seq then s.seq, s.t0, s.c, s.tc = seq, t, c, t
    elseif c ~= s.c then s.c, s.tc = c, t end
    if c >= ETR.cycle_fin then return false end
    return t - s.tc <= ETR.gel and t - s.t0 <= ETR.duree_max
end
local function EtatActif(ply, i, nom, t)
    local g = GENRE[i]
    if g == 1 then return ply:GetNWBool(nom, false) == true end
    if g == 2 then return ply:GetNWString(nom, "") ~= "" end
    if g == 3 then return (ply:GetNWFloat(nom, 0) or 0) > t end
    if g == 4 then return ply.GetNW2Float ~= nil and (ply:GetNW2Float(nom, 0) or 0) > t end
    if g == 5 then return IsValid(ply:GetNWEntity(nom, NULL)) end
    if g == 6 then
        return ply:GetNWBool(nom, false) == true and Ark_Toshi.Vitesse ~= nil and Ark_Toshi.Vitesse(ply):Length2DSqr() <= 900
    end
    if g == 7 then return ply[nom] == true end
end
local function Etrangere(ply, t)
    local etats = ETR.etats or VIDE
    for i = 1, #etats do
        if EtatActif(ply, i, etats[i][2], t) then return RAISON_ETAT[i] end
    end
    if ply.GetLayerWeight and ply.GetLayerCycle and ply.GetLayerSequence then
        local suivi = ply.Ark_Toshi_Calques
        if not suivi then suivi = {} ply.Ark_Toshi_Calques = suivi end
        local calques = ETR.calques or VIDE
        for i = 1, #calques do
            if CalqueJoue(ply, calques[i], suivi, t) then return RAISON_CALQUE[calques[i]] end
        end
    end
end
function Ark_Toshi.AnimEtrangere(ply)
    if SERVER or not ETR then return end
    local f = FrameNumber and FrameNumber()
    if type(f) == "number" and ply.Ark_Toshi_EtrImage == f then return ply.Ark_Toshi_EtrVal end
    local t = CurTime()
    local r = Etrangere(ply, t)
    -- tenue (comme TECHNIQUE_TENUE) : deux gestes enchaînés ne laissent pas resurgir la posture entre eux
    if r then
        ply.Ark_Toshi_EtrVue, ply.Ark_Toshi_EtrRaison = t, r
    elseif ply.Ark_Toshi_EtrVue and t - ply.Ark_Toshi_EtrVue < (ETR.tenue or 0) then
        r = ply.Ark_Toshi_EtrRaison
    end
    if type(f) == "number" then ply.Ark_Toshi_EtrImage, ply.Ark_Toshi_EtrVal = f, r end
    return r
end

function Ark_Toshi.GesteServeur(ply)
    if Ark_Toshi.DashServeur(ply) then return true end
    if Ark_Toshi.TechniqueServeur(ply) then return true end
    local st = ply.ArkCombo
    if st and CurTime() < (st.expires or 0) then return true end
    if ply:GetNWString("Ark_GestureAnimCurrent", "") ~= "" then return true end
    return ply:GetNWFloat("Ark_AttackEnd", 0) > CurTime()
end

-- 16/11 (retour de Toshi : « à grande vitesse, la course devient dégueulasse ») : la foulée avançait à vitesse / ref
-- jusqu'à x3 (jambes qui moulinent). Plafond toshi_cadence_max (1,4) partout ; au-delà de toshi_course_rapide (u/s),
-- la course rapide du serveur (celle de la course de chakra) prend le relais : voir K.CourseRapide.
function Ark_Toshi.CadenceMax()
    local v = ARK_E and tonumber((ARK_E("toshi_cadence_max")))
    return (v and v >= 1) and v or 1.4
end
function Ark_Toshi.VitesseCourseRapide()
    local v = ARK_E and tonumber((ARK_E("toshi_course_rapide")))
    return (v and v > 0) and v or 440
end
-- 21/11 : marche en garde du combat de base pour le taijutsu expert et les poings (C.MARCHE_GARDE, sh_ark_toshi_config.lua),
-- relue au panel à chaque appel (clé ark_toshi_marche_garde_actif ; 0 = l'ancienne marche et la course rapide)
function K.MarcheDeBase()
    local M = C.MARCHE_GARDE
    return M ~= nil and (tonumber(M.actif) or 1) >= 1
end
Ark_Toshi.MarcheDeBase = K.MarcheDeBase
-- 22/11 : déplacements en garde (C.DEPLACEMENTS_GARDE, sh_ark_toshi_config.lua ; panel : bloc « déplacements en garde »).
-- quoi = « taijutsu » (taijutsu expert) ou « ken_expert » (Kenjutsu Expert). 0 = le comportement du 21/11.
function K.DeplacementGarde(quoi)
    local D = C.DEPLACEMENTS_GARDE
    return D ~= nil and (tonumber(D[quoi]) or 0) >= 1
end
-- 26/11 : à gauche, le miroir de la droite (L.miroir ; C.DEPLACEMENTS_GARDE.miroir_gauche, 0 = le pas de gauche sous la garde)
function K.MiroirGauche()
    local D = C.DEPLACEMENTS_GARDE
    return D ~= nil and (tonumber(D.miroir_gauche) or 1) >= 1
end
-- Locomotion d'un déplacement en garde : seuil de course et cadences relus au panel, puis K.Locomotion
function K.SeuilsGarde(L)
    local D = C.DEPLACEMENTS_GARDE
    if D and L then
        local vc = tonumber(D.vcourse)
        if vc and vc > 0 then L.vcourse, L.vsprint = vc, vc end
        L.cadence_marche, L.cadence_course = tonumber(D.cadence_marche), tonumber(D.cadence_course)
    end
    return L
end
-- 23/11 : dir / allure = celles de la marche fluide (K.AllureStable), sinon lues dans la vitesse
function K.LocomotionGarde(ply, v, L, dir, allure)
    return K.Locomotion(ply, v, K.SeuilsGarde(L), dir, allure)
end
-- Seuil de course des pas du Kenjutsu Expert sur le vrai modèle (ark_kenjutsu, sh_locomotion.lua) : celui des
-- déplacements en garde quand ils sont actifs (la marche du jeu, 200 u/s, reste une marche), sinon nil (135, comme avant)
function Ark_Toshi.SeuilCourseGarde(ply)
    if K.Mode(ply) ~= "expert" or not K.DeplacementGarde("ken_expert") then return end
    local D = C.DEPLACEMENTS_GARDE
    local vc = D and tonumber(D.vcourse)
    return (vc and vc > 0) and vc or nil
end
-- Course rapide : nos foulées (une lame, taijutsu expert) au sol, sans garde, au-delà du seuil. 21/11 : aussi les poings
-- du nouveau combat (Ark_Toshi.PoingsNouveau) : leur course du moteur (posture de la classe, ark_swep_poings) avançait
-- jusqu'à x2 au-delà de sa vitesse naturelle, les jambes moulinaient comme nos foulées d'avant.
-- 21/11 (Toshi : « quand tu restes appuyé sur Shift, tu as une sorte de petite course ») : sous K.MarcheDeBase, plus de
-- course rapide pour le taijutsu expert ni pour les poings : Shift y est la course en garde du combat de base, et
-- l'animation de la course de chakra ne vient qu'avec elle (double Shift). Une lame (kenjutsu) garde la sienne.
local COURSE_RAPIDE_MODES = {kenjutsu = true, combat = true}
function K.CourseRapide(ply, marge)
    local m = K.Mode(ply)
    if not (COURSE_RAPIDE_MODES[m] or (m == "poings" and Ark_Toshi.PoingsNouveau(ply))) or K.Garde(ply) then return false end
    if m ~= "kenjutsu" and K.MarcheDeBase() then return false end
    -- 22/11 : taijutsu expert en déplacement en garde : Shift = sa course en garde, à toute vitesse
    if m == "combat" and K.StyleMains(ply) and K.DeplacementGarde("taijutsu") then return false end
    if not ply:OnGround() or ply:Crouching() or ply:GetMoveType() ~= MOVETYPE_WALK then return false end
    if ply:GetNWBool("IsNarutoRunning", false) then return false end          -- la course de chakra a la sienne
    local st = ply.Ark_Toshi_Anim
    if st and not st.posture then return false end                           -- un coup, un dash : leur geste
    return Ark_Toshi.Vitesse ~= nil and Ark_Toshi.Vitesse(ply):Length2D() > Ark_Toshi.VitesseCourseRapide() - (marge or 0)
end
-- la cascade du serveur (sh_movement_anims.lua) : la course rapide affichée (K.CourseRapideAffichee), sinon la brute
Ark_Toshi.CourseRapide = function(ply)
    local r = K.CourseRapideAffichee and K.CourseRapideAffichee(ply)
    if r ~= nil then return r end
    return K.CourseRapide(ply)
end

-- Course de chakra du serveur en cours, en mouvement (même test que le kenjutsu classique, sh_locomotion.lua)
function K.CourseChakra(ply)
    return ply:GetNWBool("IsNarutoRunning", false) and Ark_Toshi.Vitesse ~= nil and Ark_Toshi.Vitesse(ply):Length2D() > 10
end

-- 23/11 (Toshi, en marchant : « plusieurs animations se jouent quand je change de direction, ou même quand je
-- m'arrête ; à la fin, ça reprend la bonne animation ») : MARCHE FLUIDE (C.MARCHE_FLUIDE, sh_ark_toshi_config.lua).
-- Relevé au banc (banc_marche_anims.lua), image par image : la direction (8 secteurs) et l'allure (arrêt, marche, course,
-- sprint, course rapide) étaient relues dans la vitesse à chaque image, sans marge. En tournant, la vitesse traverse les
-- secteurs intermédiaires (droite -> arrière passe par arrière-droite) ; en s'arrêtant depuis le Shift, elle traverse la
-- marche avant l'arrêt ; près d'une frontière, elle oscille. Chaque changement était une nouvelle posture, donc un
-- nouveau fondu lancé avant la fin du précédent : jusqu'à six séquences à l'écran pour un seul changement de direction.
-- L'ALLURE AFFICHÉE est maintenant tenue par joueur : elle ne change qu'au-delà d'une marge (angle, vitesse), quand la
-- nouvelle est voulue depuis `tenue` s (au départ de l'arrêt : tout de suite), une fois le fondu précédent fini ; en
-- freinant, elle ne redescend pas (l'arrêt va droit à la garde de repos), et la direction ne bouge pas. Calculée une fois
-- par image par le Think des postures (K.PostureVoulue(ply, _, true)) ; le vrai modèle la suit (Ark_Toshi.AllureAffichee :
-- pas du Kenjutsu Expert, une lame). Une table par joueur, rien d'alloué par image. actif = 0 : l'allure brute.
local etatsAllure = setmetatable({}, {__mode = "k"})
local SECTEURS = {"forward", "forwardright", "right", "backright", "back", "backleft", "left", "forwardleft"}
local CENTRES = {forward = 0, forwardright = 45, right = 90, backright = 135, back = 180, backleft = -135, left = -90, forwardleft = -45}
local RANG_ALLURE = {arret = 0, marche = 1, course = 2, sprint = 3}
function K.MarcheFluide()
    local M = C.MARCHE_FLUIDE
    return M ~= nil and (tonumber(M.actif) or 0) >= 1
end
-- durée des fondus de la locomotion : celle du panel, sinon celle du style (L.fondu), sinon le fondu d'entrée
function K.FonduMarche(L)
    local M = C.MARCHE_FLUIDE
    local f = M and K.MarcheFluide() and tonumber(M.fondu)
    if f and f > 0 then return f end
    return (L and L.fondu) or C.FONDU_ENTREE
end
Ark_Toshi.FonduMarche = K.FonduMarche
-- allure lue dans la vitesse, avec la marge h vers le bas depuis l'allure affichée (cur)
-- 24/11 : freine = freinage en cours : l'arrêt se prend dès la vitesse d'arrêt + marge (pas en plein pas figé)
local function AllureBrute(vit, dir, L, cur, h, freine)
    local vs = K.CFG.VITESSE_POSTURE
    if vit <= vs or ((cur == "arret" or freine) and vit <= vs + h) then return "arret" end
    if not L then return "marche" end
    local vsp, vc = L.vsprint or math.huge, L.vcourse or math.huge
    local haut = cur == "sprint" or cur == "course"
    if L.sprint and (dir == "forward" or istable(L.sprint)) and (vit >= vsp or (cur == "sprint" and vit >= vsp - h)) then return "sprint" end
    if vit >= vc or (haut and vit >= vc - h) then return "course" end
    return "marche"
end
local function Etat(ply)
    local e = etatsAllure[ply]
    if not e then e = {maj = -1} etatsAllure[ply] = e end
    return e
end
local function Frais(e, t) return e.cle ~= nil and t - e.maj < 0.3 end
-- (direction, allure) affichées. L : locomotion du style (seuils), nil = arrêt ou mouvement seulement. Une fois par image.
function K.AllureStable(ply, v, L)
    local M = C.MARCHE_FLUIDE
    local t = CurTime()
    local e = Etat(ply)
    if e.t == t and e.L == L then return e.dir, e.allure end
    local vit = v:Length2D()
    local frais = Frais(e, t)
    local h, ha = tonumber(M.vitesse) or 0, tonumber(M.angle) or 0
    -- freinage : la vitesse baisse plus vite que M.freinage (u/s²) depuis la dernière image
    local freine = frais and e.vit ~= nil and t > e.maj and (e.vit - vit) / (t - e.maj) > (tonumber(M.freinage) or math.huge)
    -- direction : marge autour du secteur affiché ; figée sous 8 u/s (pas de direction) et en freinant
    local dir
    if vit >= 8 then
        -- angle du pas par rapport à la visée (0 = avant, + = droite, comme Direction), sans vecteur alloué
        local y = math.rad(ply:EyeAngles().y)
        local cy, sy = math.cos(y), math.sin(y)
        local a = math.deg(math.atan2(v.x * sy - v.y * cy, v.x * cy + v.y * sy))
        if frais and e.dir and (freine or math.abs(math.AngleDifference(a, CENTRES[e.dir])) <= 22.5 + ha) then
            dir = e.dir
        else
            dir = SECTEURS[(math.floor((a + 22.5) / 45) % 8) + 1]
        end
    else
        dir = (frais and e.dir) or "forward"
    end
    local cur = frais and e.allure or nil
    local allure = AllureBrute(vit, dir, L, cur, h, freine)
    if freine and cur and allure ~= "arret" and RANG_ALLURE[allure] < RANG_ALLURE[cur] then allure = cur end
    local cle = allure == "arret" and "arret" or (dir .. "|" .. allure)
    if not frais then
        e.cle, e.dir, e.allure, e.tChange, e.cand = cle, dir, allure, t, nil
    elseif cle ~= e.cle then
        if e.cand ~= cle then e.cand, e.tCand = cle, t end
        -- au départ de l'arrêt : sans attendre ; sinon voulue depuis `tenue` ; toujours après la fin du fondu précédent.
        -- 24/11 (Toshi : « quand je m'arrête, ça me met la garde de base, et ça me met celle de l'expert juste après ») :
        -- vers l'arrêt, tenue_arret (0,04 s) : avec `tenue` (0,1 s), les jambes restaient figées en plein pas sous la garde
        -- (debout, une autre garde) avant la garde de repos. Un demi-tour passe sous la vitesse d'arrêt en moins de 0,03 s.
        local tenue = (e.allure == "arret") and 0 or (tonumber(allure == "arret" and M.tenue_arret or M.tenue) or tonumber(M.tenue) or 0)
        if t - e.tCand >= tenue - 1e-6 and t - e.tChange >= K.FonduMarche(L) - 1e-6 then
            e.cle, e.dir, e.allure, e.tChange, e.cand = cle, dir, allure, t, nil
        end
    else
        e.cand = nil
    end
    e.maj, e.vit, e.t, e.L = t, vit, t, L
    return e.dir, e.allure
end
-- course rapide (une lame au-delà de toshi_course_rapide) : mêmes règles (marge, tenue), à chaque image du Think
function K.CourseRapideStable(ply)
    local M = C.MARCHE_FLUIDE
    local t = CurTime()
    local e = Etat(ply)
    if e.tR == t then return e.rapide end
    local frais = e.rapide ~= nil and t - (e.majR or -1) < 0.3
    local brut = K.CourseRapide(ply, (frais and e.rapide) and (tonumber(M.vitesse) or 0) or 0)
    if not frais then
        e.rapide, e.candR = brut, nil
    elseif brut ~= e.rapide then
        if e.candR ~= brut then e.candR, e.tCandR = brut, t end
        if t - e.tCandR >= (tonumber(M.tenue) or 0) - 1e-6 then e.rapide, e.candR = brut, nil end
    else
        e.candR = nil
    end
    e.majR, e.tR = t, t
    return e.rapide
end
function K.CourseRapideAffichee(ply)
    if not K.MarcheFluide() then return end
    local e = etatsAllure[ply]
    if e and e.rapide ~= nil and CurTime() - (e.majR or -1) < 0.3 then return e.rapide end
end
-- allure affichée (direction, allure) tant qu'elle est tenue par le Think, sinon rien : le vrai modèle s'y range
function Ark_Toshi.AllureAffichee(ply)
    if not K.MarcheFluide() then return end
    local e = etatsAllure[ply]
    if e and Frais(e, CurTime()) then return e.dir, e.allure end
end
-- phase de la garde de repos du style (couche du haut du corps, sh_ark_toshi_anim.lua) : cycle 0..1 à cet instant, si
-- elle joue cette séquence (seq), sinon nil. Le vrai modèle la reprend à l'arrêt (pas du Kenjutsu Expert).
function Ark_Toshi.PhaseGarde(ply, seq, duree)
    local s0, t0 = ply.Ark_Toshi_GardeSeq, ply.Ark_Toshi_GardeT0
    if not (s0 and t0 and seq and duree and duree > 0) or string.lower(s0) ~= string.lower(seq) then return end
    return ((CurTime() - t0) / duree) % 1
end

-- Posture voulue au repos (nil = aucune). sansAnim : ignore l'anim serveur en cours (enchaînement).
-- Sans posture : la raison est laissée dans K.SansPosture (diagnostic ark_toshi_diag_mode, chaînes constantes).
local function Sans(r) K.SansPosture = r end
-- 22/11 (Toshi : « Kenjutsu Expert, je te laisse le finir ») : DÉPLACEMENTS EN GARDE DU KENJUTSU EXPERT. Au sol, en
-- mouvement, hors garde F et hors geste : ses jambes de marche ou de course (8 directions, face à la visée) et le haut du
-- corps dans sa garde de repos à deux lames, sur le proxy (K.CFG.LOCOMOTION.KenExpert). À l'arrêt, en l'air, en garde F,
-- pendant le M1, une technique ou la course de chakra (testée avant, dans K.PostureVoulue) : le vrai modèle, comme avant.
-- Clé ark_toshi_deplacements_garde_ken_expert = 0 : aucune posture (le Kenjutsu Expert du 21/11).
function K.PostureKenExpert(ply, sansAnim, stable)
    local LE = K.CFG.LOCOMOTION.KenExpert
    LE = LE and LE.garde
    if not (LE and K.DeplacementGarde("ken_expert")) then return Sans("mode sans posture") end
    if K.Garde(ply) then return Sans("garde à la lame") end           -- garde F : ses gestes sur le vrai modèle (K.PoseGarde)
    if ply:GetMoveType() ~= MOVETYPE_WALK then return Sans("pas en marche (noclip, échelle)") end
    local X = ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.Expert
    if X and X.ActifCetteImage and not X.ActifCetteImage(ply) then return Sans("deux lames pas en main") end
    -- animation qu'un autre système joue sur le vrai modèle (même règle que K.PostureVoulue)
    local autre = Ark_Toshi.AnimEtrangere(ply)
    if autre then return Sans(autre) end
    if not sansAnim then
        local st = ply.Ark_Toshi_Anim
        if st and not st.posture then return Sans("geste en cours") end
    end
    if not ply:OnGround() or ply:Crouching() then return Sans("en l'air ou accroupi") end
    local v = Ark_Toshi.Vitesse(ply)
    -- 23/11 : marche fluide (K.AllureStable) : direction et allure affichées
    if stable and K.MarcheFluide() then
        local dir, allure = K.AllureStable(ply, v, K.SeuilsGarde(LE))
        if allure == "arret" then return Sans("à l'arrêt : posture de repos du Kenjutsu Expert") end
        return K.LocomotionGarde(ply, v, LE, dir, allure)
    end
    if v:Length2DSqr() <= K.CFG.VITESSE_POSTURE ^ 2 then return Sans("à l'arrêt : posture de repos du Kenjutsu Expert") end
    return K.LocomotionGarde(ply, v, LE)
end
-- stable (23/11) : appel du Think des postures, une fois par image : allure de la marche fluide (K.AllureStable)
function K.PostureVoulue(ply, sansAnim, stable)
    if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return Sans("mort") end
    if Ark_Toshi.DashServeur(ply) then return Sans("dash du serveur (geste joué jusqu'au bout)") end
    -- 24/11 : Juken parfait en taijutsu expert : ses postures (repos arkaia_hyuga_idle, combo) sont sur le vrai modèle ; la
    -- garde du taijutsu expert ne revient ni entre deux, ni à l'arrêt. Parade F : sa garde de mode, tout de suite (le repos
    -- du Juken, un geste du serveur, s'efface dessous). Juken coupé : la posture revient comme après une technique.
    if Ark_Toshi.JukenExpert(ply) then
        local F, st = K.Garde(ply) and K.FamilleGarde(ply), ply.Ark_Toshi_Anim
        if F and K.GardeAuProxy(ply, F) and (sansAnim or not st or st.posture) and ply:OnGround() and not ply:Crouching()
            and ply:GetMoveType() == MOVETYPE_WALK then return F.def end
        ply.Ark_Toshi_TechniqueVue = CurTime()
        return Sans("Juken parfait")
    end
    if Ark_Toshi.TechniqueServeur(ply) then return Sans("technique du serveur (signes, charge, geste joué jusqu'au bout)") end
    if Ark_Toshi.GesteServeur(ply) then return Sans("geste du serveur (technique, R, attaque)") end
    -- 16/11 (retour de Toshi : « on n'a plus cette liberté ») : course de chakra du serveur (IsNarutoRunning) : son
    -- animation (ark_runchakra), sa vitesse et sa caméra, exactement comme hors de notre combat. Même seuil que la
    -- locomotion du classique (sh_locomotion.lua) : à l'arrêt, la posture de combat reprend.
    if K.CourseChakra(ply) then return Sans("course de chakra") end
    local fluide = stable and K.MarcheFluide()
    -- 7 ter : la course rapide du serveur (sh_movement_anims.lua) ; 23/11 : avec sa marge et sa tenue (marche fluide)
    if (fluide and K.CourseRapideStable(ply)) or (not fluide and K.CourseRapide(ply)) then return Sans("course rapide") end
    local mode = K.Mode(ply)
    local style = ply:GetNWString("Ark_Toshi_Style", "")
    if style == "" and mode == "combat" then style = C.STYLE_DEFAUT end
    local loco = K.CFG.LOCOMOTION[style]
    -- 14/11 : un style à locomotion (Katana) a aussi ses poses en mode combat (B sans épée du serveur)
    local SM = K.CFG.STYLES_MAINS[style]
    -- 22/11 : Kenjutsu Expert : marche et Shift dans sa garde à deux lames (K.PostureKenExpert)
    if mode == "expert" then return K.PostureKenExpert(ply, sansAnim, stable) end
    if not (mode == "kenjutsu" or (loco and mode == "combat")) then return Sans("mode sans posture") end
    if not K.LameEnMain(ply) then return Sans("lame au dos") end
    -- 22/11 : garde F : les gestes de la famille du mode (K.FamilleGarde) ; sur le vrai modèle (K.PoseGarde), sauf
    -- famille jouée par le proxy (taijutsu expert ; une lame quand le vrai modèle n'a pas sa parade : K.GardeAuProxy)
    local FG = K.Garde(ply) and K.FamilleGarde(ply)
    local FGP = FG and K.GardeAuProxy(ply, FG)
    if K.Garde(ply) and not FGP then return Sans(FG and FG.sansVrai or "garde à la lame") end
    if ply:GetMoveType() ~= MOVETYPE_WALK then return Sans("pas en marche (noclip, échelle)") end
    -- 16/11 (retours 5) : animation qu'un autre système joue sur le vrai modèle (geste posé en direct, état d'un addon)
    local etr = Ark_Toshi.AnimEtrangere(ply)
    if etr then return Sans(etr) end
    if not sansAnim then
        local st = ply.Ark_Toshi_Anim
        if st and not st.posture then
            if K.OublierAir then K.OublierAir(ply) end       -- double saut, dash, coup... : leur propre anim
            return Sans("geste en cours")
        end
    end
    -- 15/11 : garde d'une famille jouée par le proxy (taijutsu expert, une lame sans sa parade sur le vrai modèle) = sa
    -- pose de garde, au sol, même en se déplaçant
    if FGP then
        if ply:OnGround() and not ply:Crouching() then return FG.def end
        return Sans("garde en l'air")
    end
    local v = Ark_Toshi.Vitesse(ply)
    -- saut et accroupi (14/11, soir)
    if loco and loco.air and K.AirAccroupi then
        local def = K.AirAccroupi(ply, v, loco)
        if def then return def end
    end
    if not ply:OnGround() or ply:Crouching() then return Sans("en l'air ou accroupi") end
    -- 23/11 : marche fluide : arrêt / marche / course et direction affichés (K.AllureStable), pour les jambes du style
    local garde = SM and loco and loco.garde and K.DeplacementGarde("taijutsu") and loco.garde or nil
    local dir, allure
    if fluide and (garde or loco) then dir, allure = K.AllureStable(ply, v, garde and K.SeuilsGarde(garde) or loco) end
    if (allure and allure ~= "arret") or (not allure and v:Length2DSqr() > K.CFG.VITESSE_POSTURE ^ 2) then
        -- 22/11 (Toshi : « ça doit être la même animation que la garde quand tu ne bouges pas ») : taijutsu expert, marche
        -- et Shift dans SA garde de repos (haut du corps nut0 sur des jambes qui marchent ou courent, face à la visée), sur
        -- le proxy : ni la posture du serveur, ni le corps tourné vers le pas. Double Shift : la course de chakra, plus haut.
        if garde then return K.LocomotionGarde(ply, v, garde, dir, allure) end
        -- 21/11 (Toshi) : style à mains nues (taijutsu expert) : marche et course du combat de base, sur le vrai modèle
        -- (posture de combat du serveur portée par weapon_ark_toshi : garde face à la visée, pas de côté, Shift = course en
        -- garde). Clé du panel à 0 : l'ancienne marche du proxy, et la course en garde au-delà de vsprint (Shift).
        if SM and (K.MarcheDeBase() or v:Length2D() >= (loco and loco.vsprint or math.huge)) then
            return Sans("marche ou course en garde du combat de base")
        end
        if loco and K.Locomotion then return K.Locomotion(ply, v, loco, dir, allure) end
        return Sans("en marche, sans locomotion")
    end
    return K.CFG.POSTURES[style]
end
Ark_Toshi.PostureVoulue = K.PostureVoulue

-- Parade (F) : posture de la famille de garde du mode (K.CFG.FAMILLES_GARDE), sur le vrai modèle, au sol, en boucle
-- pendant toute la fenêtre ; cycle posé à la main (avance de dt / durée). Repart de 0 à la première pose et après un
-- geste joué par-dessus (coup paré). Rend le nom de la séquence voulue, ou nil.
local gardes = setmetatable({}, {__mode = "k"})       -- ply -> {depuis, nom, d, ref, phase, last, id}
local function Direction(f, r)
    local af, ar = math.abs(f), math.abs(r)
    if af < 8 and ar < 8 then return end
    if af > ar * 2.41421356 then return f >= 0 and "forward" or "back" end
    if ar > af * 2.41421356 then return r >= 0 and "right" or "left" end
    return (f >= 0 and "forward" or "back") .. (r >= 0 and "right" or "left")
end
local ANG_GARDE = Angle(0, 0, 0)

-- 22/11 (Toshi : « ça se rejoue entre les trois, même quand tu bouges, dans le Kenjutsu normal ») : UNE LAME, POSTURE DE
-- BASE DU VRAI MODÈLE. Le corps du proxy montre nos postures (repos, marche, course) ; sous lui, et dès qu'il se retire
-- (fondus d'entrée et de sortie d'un coup, geste joué par-dessus, fin d'un geste lâché plus tôt), le vrai modèle jouait
-- la posture du SERVEUR (épée lourde au repos, marche du combattant : sh_movement_anims.lua), une autre garde, qui
-- ressortait à chaque coup et à chaque arrêt. Ark_Toshi répond aussi pour lui : au sol, debout, lame en main, la même
-- posture que le proxy (repos Arkaia_KenClassic_V2_Idle_Combat, pas KenClassic V2 d'origine dans la même direction).
-- En l'air et accroupi : la cascade du serveur (sauts et double saut du serveur, que le proxy imite). Rend
-- (activité, nom de séquence) ou nil. Une table par définition, rien d'alloué par appel.
local DIRS_BASE = {forward = "F_0", forwardleft = "F_L_45", forwardright = "F_R_45", left = "F_L_90", right = "F_R_90",
                   back = "B_180", backleft = "B_L_45", backright = "B_R_45"}
local nomsBase = {}
local ANG_BASE = Angle(0, 0, 0)
function K.BaseVraiModele(ply, v)
    if K.Mode(ply) ~= "kenjutsu" or not K.LameEnMain(ply) then return end
    if not ply:OnGround() or ply:Crouching() or ply:GetMoveType() ~= MOVETYPE_WALK then return end
    local L = K.CFG.LOCOMOTION.Katana
    local P = K.CFG.POSTURES.Katana
    v = v or Ark_Toshi.Vitesse(ply)
    local vit = v:Length2D()
    -- 23/11 : marche fluide : la même allure que le proxy (Ark_Toshi.AllureAffichee), sinon lue dans la vitesse
    local dirA, allureA = Ark_Toshi.AllureAffichee(ply)
    if allureA == "arret" or (not allureA and vit <= K.CFG.VITESSE_POSTURE) or not (L and L.vrai) then return ACT_MP_STAND_IDLE, P and P.seq end
    ANG_BASE.y = ply:EyeAngles().y
    local dir = dirA or Direction(v:Dot(ANG_BASE:Forward()), v:Dot(ANG_BASE:Right())) or "forward"
    local R = L.vrai
    if (allureA == "sprint") or (not allureA and vit >= L.vsprint and dir == "forward") then return ACT_MP_RUN, R.sprint end
    local prefixe = (allureA == "course" or (not allureA and vit >= L.vcourse)) and R.course or R.marche
    local t = nomsBase[prefixe]
    if not t then t = {} nomsBase[prefixe] = t end
    local nom = t[dir]
    if not nom then nom = prefixe .. DIRS_BASE[dir] t[dir] = nom end
    return ACT_MP_RUN, nom
end

-- Locomotion en combat (14/11) : séquence voulue selon la direction et la vitesse ; définitions mises en cache
local DIRS_LOCO = {forward = "F_0", forwardleft = "F_L_45", forwardright = "F_R_45", left = "F_L_90", right = "F_R_90",
                   back = "B_180", backleft = "B_L_45", backright = "B_R_45"}
local ANG_LOCO = Angle(0, 0, 0)
local defsLoco = {}
function K.Locomotion(ply, v, L, dirImpose, allure)
    ANG_LOCO.y = ply:EyeAngles().y
    local dir = dirImpose or Direction(v:Dot(ANG_LOCO:Forward()), v:Dot(ANG_LOCO:Right())) or "forward"
    local vit = v:Length2D()
    local marche, course, sprint = L.marche, L.course, L.sprint
    -- 22/11 : suffixe de direction : « F_L_45 »... (pas du Kenjutsu classique), ou le nom de la direction (L.noms_dir :
    -- forwardleft..., pas du Kenjutsu Expert)
    -- 26/11 (Toshi, sur le pas joué à l'envers : « c'est comme s'il reculait de droite, c'est pas bon » ; option A) : À
    -- GAUCHE, LE MIROIR EXACT DE LA DROITE (L.miroir, déplacements en garde) : les jambes ET la garde de la direction de
    -- droite correspondante, affichées en miroir gauche <-> droite par le proxy (Ark_Toshi.CoucheHaut.Sources)
    local miroir = L.miroir and L.miroir[dir] and K.MiroirGauche() and L.miroir[dir] or nil
    local dirPas = miroir or dir
    local suffixe = L.noms_dir and dirPas or DIRS_LOCO[dirPas]
    -- 15/11 : entrée de table {séquence, vitesse naturelle, lacet} : lacet = rotation du corps par le code (°)
    local seq, ref, lacet, cad
    -- 23/11 : allure imposée (marche fluide, K.AllureStable) : elle choisit la séquence, plus la vitesse de l'image
    local enSprint, enCourse
    if allure then enSprint, enCourse = allure == "sprint", allure == "course"
    else enSprint, enCourse = vit >= L.vsprint, vit >= L.vcourse end
    if sprint and enSprint and (dir == "forward" or istable(sprint)) then seq, ref = istable(sprint) and sprint[dir] or sprint, L.ref_sprint
        if istable(seq) then seq, ref, lacet = seq[1], seq[2], seq[3] end
        cad = L.cadence_course
    elseif enCourse or enSprint then seq, ref = istable(course) and course[dirPas] or course .. suffixe, L.ref_course
        if istable(seq) then seq, ref, lacet = seq[1], seq[2], seq[3] end
        cad = L.cadence_course
    else seq, ref = istable(marche) and marche[dirPas] or marche .. suffixe, L.ref_marche
        if istable(seq) then seq, ref, lacet = seq[1], seq[2], seq[3] end
        cad = L.cadence_marche
    end
    -- 15/11 : style qui suit la direction réelle du déplacement (L.suivre) : même définition dans toutes les directions
    if L.suivre then lacet = nil end
    -- 22/11 : L.haut = séquence du haut du corps (déplacements en garde) : définitions à part des mêmes jambes sans elle
    -- sprint (vers l'avant) : jamais en miroir
    local mir = miroir ~= nil and seq ~= sprint or nil
    local cle = seq .. "|" .. tostring(lacet or 0) .. (L.suivre and "|s" or "") .. (L.haut and ("|h" .. L.haut) or "") .. (mir and "|m" or "")
    local def = defsLoco[cle]
    if not def then
        def = {seq = seq, proxy = true, ref = ref, fondu = L.fondu, loco = true, lacet = lacet, suivre = L.suivre, haut = L.haut,
               miroir = mir}
        defsLoco[cle] = def
    end
    -- 22/11 : cadence maximale des jambes (déplacements en garde, panel) ; nil = Ark_Toshi.CadenceMax
    def.cadmax = (cad and cad >= 1) and cad or nil
    -- 23/11 : fondu de la marche fluide (panel), sinon celui du style
    def.fondu = K.FonduMarche(L)
    return def
end
-- Saut et accroupi du Kenjutsu classique (14/11, soir) -------------------------------------------------------------
local etatsAir = setmetatable({}, {__mode = "k"})
local defsAir = {}
local function DefAir(seq, unique, ref, fondu, phase0, lacet, inverse)
    local cle = seq .. "|" .. tostring(unique) .. "|" .. tostring(phase0) .. "|" .. tostring(lacet or 0) .. (inverse and "|i" or "")
    local def = defsAir[cle]
    if not def then
        def = {seq = seq, proxy = true, unique = unique, ref = ref, fondu = fondu, loco = true, phase0 = phase0, lacet = lacet,
               inverse = inverse or nil}
        defsAir[cle] = def
    end
    return def
end
local function Dir4(ply, v)
    if v:Length2D() < 12 then return "idle" end
    ANG_LOCO.y = ply:EyeAngles().y
    local f, r = v:Dot(ANG_LOCO:Forward()), v:Dot(ANG_LOCO:Right())
    if math.abs(f) >= math.abs(r) then return f >= 0 and "forward" or "back" end
    return r >= 0 and "right" or "left"
end
-- une autre anim joue (double saut, dash, coup) : pas de « départ » rejoué ensuite en l'air, la réception reste jouée
function K.OublierAir(ply)
    etatsAir[ply] = (not ply:OnGround()) and {sol = false, t0 = 0, saut = false, dir = "idle"} or nil
end
-- Rend la posture voulue en l'air, à la réception ou accroupi, sinon nil
function K.AirAccroupi(ply, v, L)
    local A, Cr, t = L.air, L.accroupi, CurTime()
    local e = etatsAir[ply]
    if not e then e = {} etatsAir[ply] = e end
    -- 18/11 (Toshi : « elle tourne une fois, après elle est figée jusqu'à toucher le sol ») : le double saut est celui du
    -- serveur (sh_movement_anims.lua), joué sur le VRAI modèle, que notre proxy cache. Le taijutsu expert gardait donc la
    -- dernière image de son saut (jmp0, « tenu jusqu'à la réception ») jusqu'au sol : chute_boucle ne venait qu'après
    -- OublierAir, que seuls nos gestes appellent ; une lame gardait sa boucle en l'air, sans salto. Maintenant : le salto
    -- du serveur joué une fois par le proxy, à sa vitesse et dans son sens, puis la suite comme après tout autre geste en
    -- l'air (t0 = 0) : chute_boucle (taijutsu expert) ou la boucle en l'air du style (une lame), puis la réception.
    local dj, djN, djD, djInv
    if ARK_ANIM_DoubleSaut then dj, djN, djD, djInv = ARK_ANIM_DoubleSaut(ply, t) end
    if not ply:OnGround() then
        e.cr, e.tSortie = nil, nil
        if e.sol ~= false then
            e.sol, e.t0, e.saut, e.dir = false, t, v.z > A.vz_saut, Dir4(ply, v)
        end
        if dj then
            if e.dj ~= djN then e.dj, e.t0 = djN, 0 end
            if dj == 1 and A.salto then return DefAir(A.salto, djD, nil, L.fondu, nil, nil, djInv) end
        end
        -- après une autre anim en l'air (2e saut, coup, dash) : chute en boucle jusqu'à la réception (Taijutsu).
        -- 16/11 (retours 4) : avant, la dernière image du 2e saut (taiexpert_jmp1) était tenue : le corps restait en
        -- boule jusqu'au sol, même après le correctif du double saut du serveur.
        if A.chute_boucle and e.t0 == 0 then return DefAir(A.chute_boucle, nil, nil, L.fondu) end
        if A.debut_fixe then return DefAir(A.debut_fixe, A.debut_duree, nil, L.fondu) end     -- tenu jusqu'à la réception
        if e.saut and t - e.t0 < A.debut_duree then return DefAir(A.debut .. e.dir, A.debut_duree, nil, L.fondu) end
        return DefAir(A.boucle, nil, nil, L.fondu)
    end
    if e.sol == false then e.sol, e.tAtt, e.dirAtt = true, t, Dir4(ply, v) end
    if ply:Crouching() and not Cr then return end            -- pas d'accroupi spécial : celui de GMod
    if ply:Crouching() then
        if not e.cr then e.cr, e.tCr = true, (e.tAtt == t) and 0 or t end
        if Cr.entree and t - e.tCr < Cr.entree_duree then return DefAir(Cr.entree, Cr.entree_duree, nil, L.fondu) end
        local dc = Dir4(ply, v)
        if dc == "idle" then return DefAir(Cr.repos, nil, nil, L.fondu) end
        -- 15/11 : pas accroupis en table {séquence, vitesse naturelle, lacet} (Taijutsu : anim du jeu tournée)
        if istable(Cr.pas) then
            local p = Cr.pas[dc]
            return DefAir(p[1], nil, p[2], L.fondu, nil, p[3])
        end
        return DefAir(Cr.pas .. dc, nil, Cr.ref, L.fondu)
    end
    if e.cr then e.cr, e.tSortie = nil, t end
    if Cr and Cr.sortie and e.tSortie and t - e.tSortie < Cr.sortie_duree then return DefAir(Cr.sortie, Cr.sortie_duree, nil, L.fondu) end
    if e.tAtt and t - e.tAtt < A.fin_duree then return DefAir(A.fin_fixe or (A.fin .. e.dirAtt), A.fin_duree, nil, L.fondu) end
end

-- 15/11 : réglages d'un style à mains nues (K.CFG.STYLES_MAINS), nil pour les styles à lame
function K.StyleMains(ply)
    return IsValid(ply) and K.CFG.STYLES_MAINS[ply:GetNWString("Ark_Toshi_Style", "")] or nil
end

function K.PoseGarde(ply)
    if not K.Garde(ply) then gardes[ply] = nil return end
    -- 22/11 : UNE famille de gestes par mode (K.FamilleGarde) : sa posture, toute la parade ; une famille jouée par le
    -- proxy (taijutsu expert, ou tenue absente du vrai modèle : K.GardeAuProxy) : sa posture du proxy (K.PostureVoulue)
    local F = K.FamilleGarde(ply)
    if not F or K.GardeAuProxy(ply, F) then gardes[ply] = nil return end
    local s = gardes[ply]
    -- en l'air ou accroupi : pas de geste de garde (sauts et accroupi passent avant)
    if not ply:OnGround() or ply:Crouching() or ply:GetMoveType() ~= MOVETYPE_WALK then
        if s then s.nom = nil end
        return
    end
    local t = CurTime()
    if not s then s = {depuis = t} gardes[ply] = s end
    local nom, d = F.tenue.seq, F.tenue.duree
    if not d then
        d = F.tenue.dureeLue
        if not d then
            d = math.max(Ark_Toshi.DureeSeq_ and Ark_Toshi.DureeSeq_(ply, nom) or 1, 0.1)
            F.tenue.dureeLue = d
        end
    end
    if s.nom ~= nom then
        s.phase = (s.nom == nil) and 0 or (s.phase or 0)
        s.nom, s.d, s.ref, s.last, s.id = nom, d, nil, t, nil
    end
    return nom
end

-- La lame est-elle en placement de garde (gestes de garde en cours : entrée, tenue, marche, coup bloqué) ?
-- 18/11 (Toshi, Feitan Fuma en Kenjutsu Expert : « au sol, la parade se fait de la mauvaise main ; en l'air, de la
-- bonne ») : les gestes de garde (Arkaia_KenExpert_*) sont menés par le bras GAUCHE. Le miroir les rend à la main droite,
-- celle qui porte l'arme. Le Kenjutsu Expert en était exclu (« deux lames : gestes tels quels ») : au sol, garde normale
-- comme fenêtre de la garde parfaite, il levait le bras gauche et gardait la lame droite basse, vers l'arrière ; en l'air
-- (aucun geste de garde), la lame droite restait levée devant lui. Et sa marche en garde échangeait déjà gauche et
-- droite (K.PoseGarde, C.GARDE_MIROIR) pour un geste qui n'était pas mirroré : ses pas partaient à contresens. Le
-- miroir garde chaque lame dans sa main : la droite protège, la gauche prend la place basse.
-- 22/11 (Toshi) : plus aucune famille en miroir (cote de K.CFG.FAMILLES_GARDE) : une lame protège de la droite, le
-- Kenjutsu Expert de la gauche, chacun avec sa séquence telle quelle. Reste branché pour une famille dont cote.main
-- différerait de cote.seq.
function K.LameEnGarde(ply)
    if not K.Garde(ply) then return false end
    -- seule une famille en miroir (côté voulu différent de celui de la séquence) passe en miroir avec la lame de garde
    local F = K.FamilleGarde(ply)
    if not (F and F.miroir) then return false end
    local s = gardes[ply]
    return s ~= nil and s.nom ~= nil
end

-- Un geste joué par-dessus la garde (coup bloqué) : la pose repartira de 0, sans rejouer l'entrée
function K.GardeInterrompue(ply)
    local s = gardes[ply]
    if s then s.nom = nil end
end

-- Séquence de garde effectivement posée (id renvoyé par CalcMainActivity)
function K.GardePosee(ply, id)
    local s = gardes[ply]
    if s and s.nom then s.id = id end
end

-- UpdateAnimation : avance le geste de garde ; rend le cycle à poser, ou nil si la garde ne mène pas l'anim
function K.AvancerGarde(ply, vel)
    local s = gardes[ply]
    if not s or not s.nom or not s.id or ply:GetSequence() ~= s.id then return end
    local t = CurTime()
    local cadence = s.ref and math.Clamp((vel or Ark_Toshi.Vitesse(ply)):Length2D() / s.ref, 0, Ark_Toshi.CadenceMax()) or 1
    s.phase = (s.phase + math.max(0, t - s.last) * cadence / s.d) % 1
    s.last = t
    return s.phase
end

