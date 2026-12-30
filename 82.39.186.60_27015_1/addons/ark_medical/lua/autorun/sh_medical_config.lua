-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/sh_medical_config.lua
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

-- ============================================================================
--  ARK_MEDICAL — configuration partagée
--  Système hospitalier : blessures au KO hors terrain d'entraînement, ATA,
--  lits, actes de soin (QTE ark_qte), effets RP (cécité, amputation), facturation.
--  Toutes les valeurs d'équilibrage vivent ICI (jamais en dur dans la logique).
-- ============================================================================

ARK_MEDICAL = ARK_MEDICAL or {}
-- Les grades du personnel, du plus bas au plus haut : on ne gère que les grades sous le sien. `base` = salaire de
-- départ, que le directeur règle au bureau. Le directeur est le chef d'hôpital nommé par le staff.
ARK_MEDICAL.Grades = {
    { id = "stagiaire",     nom = "Stagiaire",                 base = 0 },
    { id = "medecin",       nom = "Médecin",                   base = 15000 },
    { id = "medecin_pro",   nom = "Médecin professionnel",     base = 25000 },
    { id = "chef_medecins", nom = "Chef des médecins et stagiaires",  base = 20000 },
    { id = "chef_pro",      nom = "Chef des médecins professionnels", base = 30000 },
    { id = "cogerant",      nom = "Co-gérant",                 base = 30000 },
    { id = "directeur",     nom = "Directeur",                 base = 35000 },
}
ARK_MEDICAL.GradeParId = {}
for rang, g in ipairs(ARK_MEDICAL.Grades) do
    g.rang = rang
    ARK_MEDICAL.GradeParId[g.id] = g
end

ARK_MEDICAL.Config = {

    -- ------------------------------------------------------------------
    -- Déclenchement : KO hors terrain d'entraînement
    -- ------------------------------------------------------------------
    injury_on_ko          = true,
    events_before_injury  = 3,      -- cadence : KO/morts avant un tirage de blessures
    injury_count_min      = 1,      -- blessures tirées au déclenchement (min)
    injury_count_max      = 2,      -- (max — rester léger, le barème fait le reste)
    heavy_ko_threshold    = 140,    -- dégâts cumulés récents au-delà desquels le tirage est aggravé
    recent_damage_window  = 12,     -- secondes de mémoire des zones touchées avant le KO

    -- ------------------------------------------------------------------
    -- Barème sur le TOTAL de morts/KO du personnage (cumulé À VIE, persisté
    -- en base : survit aux reboots). Plus le corps a encaissé, plus les
    -- tirages sont durs — et aux paliers, une séquelle grave tombe.
    -- ------------------------------------------------------------------
    bareme = {
        light_below     = 6,             -- total < 6 : tirages LÉGERS (1 blessure, gravité 1)
        heavy_from      = 12,            -- total >= 12 : tirages AGGRAVÉS d'office
        -- paliers de chutes -> séquelle (une seule fois chacun). Le corps se
        -- marque TÔT, mais les mutilations restent le prix des vétérans.
        sequela_at      = { 1, 3, 6, 12, 20, 30 },
        -- ORDRE = escalade : à chaque palier on pose la première séquelle du
        -- pool que le personnage ne porte pas déjà. La première est bénigne
        -- (une désinfection et c'est réglé) : première chute = première visite.
        sequela_pool    = {
            { id = "ecorchures",           zones = { "bras_d", "bras_g", "jambe_d", "jambe_g" } },
            { id = "cicatrices_profondes", zones = { "bras_d", "bras_g", "jambe_d", "jambe_g" } },
            { id = "reseau_chakra_abime",  zones = { "tete", "bras_d", "bras_g" } },
            { id = "oeil_creve",           zones = { "tete" } },
            { id = "amputation_bras",      zones = { "bras_d", "bras_g" } },
            { id = "jambe_mutilee",        zones = { "jambe_d", "jambe_g" } },
        },
    },

    -- ------------------------------------------------------------------
    -- L'examen d'abord : un soignant ne voit le corps d'un patient (silhouette,
    -- lésions) et ne peut opérer qu'après lui avoir passé la RADIOGRAPHIE.
    -- Le souvenir de cet examen dure ce délai, par soignant et par patient.
    -- ------------------------------------------------------------------
    xray_validity         = 1800,   -- 30 minutes

    -- ------------------------------------------------------------------
    -- ATA (Arrêt Temporaire d'Activité) : appliqué au KO, levé quand soigné
    -- ------------------------------------------------------------------
    -- ------------------------------------------------------------------
    -- Poison : une toxine finit toujours par se dissiper
    -- ------------------------------------------------------------------
    --
    --  UNE BLESSURE QUI NE PART JAMAIS N'EST PAS UNE BLESSURE, c'est une
    --  condamnation : sans antidote a portee, un joueur empoisonne restait
    --  fleuri et ralenti jusqu'a sa prochaine visite a l'hopital.
    --
    --  L'ECHEANCE EST ABSOLUE ET ECRITE AU DOSSIER. Un minuteur Lua meurt avec
    --  la session : le poison aurait survecu a un redemarrage sans jamais
    --  expirer, ou se serait dissipe a la deconnexion. La date de fin voyage
    --  donc avec le dossier, en secondes Unix.
    poison = {
        duree = 300,        -- secondes de toxine, jamais rafraichies
    },

    -- ------------------------------------------------------------------
    -- ANESTHESIE GENERALE (sv_medical_anesthesie, cl_medical_sommeil)
    --
    -- Un soignant qui porte un anesthesiant endort un patient allonge sur
    -- un lit, sans lui demander son avis. Le patient dort `duree` secondes : il ne se
    -- releve pas et n'agit plus. Un stimulant (Capsules fortifiantes) le
    -- reveille avant l'heure. La duree se regle au panel (med_anes_duree).
    -- ------------------------------------------------------------------
    anesthesie = {
        duree          = 600,   -- 10 minutes de sommeil
        endormissement = 8,     -- la vue se trouble avant de sombrer (s)
        reveil         = 6,     -- la vue revient au reveil (s)
        eveil_min      = 60,    -- eveille au moins ce temps avant une nouvelle dose, sauf operation en cours (s)
    },

    -- ------------------------------------------------------------------
    -- INHIBITEUR DE CHAKRA ET SON NEUTRALISANT (sv_medical_inhibiteur,
    -- cl_medical_inhibiteur) — la decouverte de Rinko Suiko.
    --
    -- Bu, il fige le chakra `duree` secondes : aucune technique, aucune
    -- recharge, et la fatigue ralentit le pas. Puis l'effet se DISSIPE sur
    -- `dissipation` secondes : techniques rendues, fatigue qui s'efface peu a
    -- peu. Le neutralisant coupe le blocage et ne laisse que `dissipation_remede`
    -- secondes d'engourdissement. Tout se regle au panel (med_inhib_*).
    -- ------------------------------------------------------------------
    inhibiteur = {
        duree              = 300,   -- blocage du chakra (s)
        dissipation        = 45,    -- retour progressif apres le blocage (s)
        dissipation_remede = 10,    -- retour apres le neutralisant (s)
        ralenti            = 0.15,  -- fatigue : part de vitesse perdue au plus fort
        geste              = 3,     -- faire boire quelqu'un prend ce temps (s)
        portee             = 110,   -- distance maximale pour faire boire
        -- corrections du calage de la fiole en main (cl_medical_fiole), lues par
        -- le client au panel : zero = le calage calcule sur le squelette
        fiole_dx = 0, fiole_dy = 0, fiole_dz = 0,
        fiole_dp = 0, fiole_dlacet = 0, fiole_droulis = 0,
    },

    ata = {
        enabled         = true,
        block_jutsu     = true,     -- jutsus/techniques bloqués tant que non soigné
        -- Gravité à partir de laquelle une blessure pose l'ATA et renvoie à
        -- l'hôpital (2 = fractures, lacérations... ; 1 = tout, même une coupure).
        -- Panel : med_ata_gravite.
        min_severity    = 2,
        slow_percent    = 0.12,     -- malus de vitesse global (en plus des effets de zone)
        hud_label       = "ATA — SOINS REQUIS",
        notify_interval = 300,      -- rappel "rendez-vous à l'hôpital" (s), 0 = jamais
    },

    -- ------------------------------------------------------------------
    -- Lits d'hôpital
    -- ------------------------------------------------------------------
    bed = {
        model         = "models/slayn/arkaia/arkaia_hospital_bed/arkaia_hospital_bed.mdl",
        use_distance  = 110,        -- distance max pour installer/soigner (HU)
        heal_in_bed_only = true,    -- les actes exigent un patient installé sur un lit
        -- Placement du corps allongé, RELATIF au lit (axes locaux, HU ; z part
        -- du sommet du modèle, OBBMaxs.z). Valeurs relevées au gizmo en jeu le
        -- 14/08/2026 — les cvars de calibration ne sont pas persistées, c'est
        -- ICI que le réglage survit au redémarrage.
        lie_yaw_offset = 100,       -- l'axe du modèle de lit n'est pas celui du corps
        lie_offset_x   = 4.4,
        lie_offset_y   = 0.2,
        lie_offset_z   = -2.2,
    },

    -- ------------------------------------------------------------------
    -- Direction de l'hôpital (chef nommé via SAM, bureau de gestion)
    -- ------------------------------------------------------------------
    office = {
        desk_model         = "models/props_combine/breendesk.mdl",
        -- bornes du multiplicateur tarifaire du bureau. Slayn, 10/10/2026 : « ne met
        -- pas de limite, laisse-nous gerer comme on le sent » (x0.5-x2 au depart).
        price_mult_min     = 0,
        price_mult_max     = 100,
        -- bornes du tarif d'un acte fixé au bureau, en multiple du prix de la
        -- config : un tarif sans plafond se prélevait tel quel sur chaque patient
        -- 0 = aucune borne (Slayn, 10/10/2026) ; il reste la borne technique de
        -- BornerTarif. Avant : 0.25x a 3x, puis 10x.
        act_price_min_mult = 0,
        act_price_max_mult = 0,
        hospital_share_min = 0,     -- bornes de la taxe hôpital (part du coffre)
        hospital_share_max = 0.9,
    },

    -- ------------------------------------------------------------------
    -- Paie du personnel (sv_medical_paie.lua). Tout sort de la caisse de
    -- l'hôpital du village, aucun ryo n'est créé. Les plafonds, les primes et
    -- le nombre de patients se règlent au panel d'équilibrage (staff).
    -- ------------------------------------------------------------------
    paie = {
        heure        = 21,          -- le dimanche, heure de Paris
        premiere     = 1799006400,  -- première paie : dimanche 3 janvier 2027, 21 h
        gel          = 86400,       -- un grade ou un montant changé dans les dernières 24 h compte la semaine suivante
        patients_min = 3,           -- patients différents soignés dans la semaine pour avoir son salaire
        pas          = 500,         -- pas de réglage des montants
        cogerants    = 2,           -- co-gérants au plus par hôpital
        prime_semaine = 60000,      -- total des primes d'un hôpital par semaine
        prime_membre  = 20000,      -- primes d'un même membre par semaine
        plafonds = {
            stagiaire = 5000, medecin = 20000, medecin_pro = 30000, chef_medecins = 25000,
            chef_pro = 40000, cogerant = 40000, directeur = 40000,
        },
    },

    -- ------------------------------------------------------------------
    -- Pharmacie : la commande du chef arrive en CARTONS, sur le quai de
    -- livraison de son hôpital. Le personnel va les chercher à la main —
    -- les médicaments passent par l'inventaire du soignant, jamais par une
    -- réserve invisible.
    -- ------------------------------------------------------------------
    pharmacy = {
        crate_model = "models/props_junk/cardboard_box001a.mdl",
        ratio_achat = 0.55,     -- ce que l'hôpital paie, en part du prix catalogue
        par_carton  = 5,        -- boîtes dans un carton
        max_cartons = 12,       -- au-delà, le quai déborde : commande refusée
        -- ce qu'un soignant (hors chef) peut commander sur la caisse en 24 h ;
        -- le chef, lui, n'est borné que par le quai
        cartons_jour_soignant = 6,

        -- Quai de livraison, par village. Les cartons se posent en cercle
        -- autour du point, puis tombent au sol.
        livraison = {
            Konoha = Vector(-2170.916260,  4057.877686,  10895.901367),
            -- Kiri : retire le 14/11/2026 (rp_arkaia_v2, Kiri refait, quai a reposer)
        },
    },

    -- ------------------------------------------------------------------
    -- Verrou après une GROSSE opération ratée : le corps ne supporte pas
    -- deux interventions lourdes coup sur coup. La blessure reste, mais
    -- personne ne peut y retoucher avant ce délai (persisté, survit au reboot).
    -- ------------------------------------------------------------------
    heavy_fail_cooldown = 600,     -- 10 minutes

    -- ------------------------------------------------------------------
    -- Convalescence apres la PERTE D'UN MEMBRE (trois operations ratees sur
    -- la meme blessure) : la sequelle ne peut pas etre greffee ni appareillee
    -- avant ce delai. Persiste, survit au reboot ; levee par SAM
    -- `medconvalescence`, ecourtee par la cure de convalescence.
    -- ------------------------------------------------------------------
    mutilation_convalescence = 259200,   -- 3 jours

    -- ------------------------------------------------------------------
    -- Facturation
    -- ------------------------------------------------------------------
    billing = {
        enabled          = true,
        to_medic_pct     = 0.50,    -- part du praticien
        to_hospital_pct  = 0.50,    -- part du coffre du village (hôpital)
        failed_act_pct   = 0,       -- un acte RATÉ n'est PAS facturé (l'échec du
                                    -- médecin ne coûte rien au patient)
        currency_label   = "ryos",
        -- dette : une facture impayée SUIT le personnage (persistée) —
        -- rappels réguliers, et prélèvement automatique dès qu'il a l'argent
        debt_reminder    = 300,     -- rappel de dette (s), 0 = jamais
        debt_autocollect = true,    -- prélèvement auto au chargement du perso
        -- plafond d'UN prélèvement d'office (0 = aucun) : depuis le 10/10 la
        -- dette se prélève par morceaux, avec ce que le patient a sur lui
        -- (avant : tout ou rien, et jamais au-delà de 20 000)
        autocollect_max  = 0,
        debt_keep        = 0,       -- ryos laissés au patient à chaque prélèvement

        -- Lignes posées À LA MAIN par le praticien (consommables, honoraires) :
        -- plafond par ligne, et pour l'ensemble de ces lignes sur une même note.
        -- Les actes, eux, suivent leur tarif.
        -- 0 = sans plafond (demande de Slayn, 07/10/2026).
        manual_line_max  = 0,
        manual_total_max = 0,

        -- Lignes prêtes à poser sur une note, pour ce qui n'est pas un acte :
        -- la consultation qui ne débouche sur rien, la nuit passée sur un lit,
        -- le déplacement en urgence. Le chef d'hôpital n'a pas de curseur pour
        -- ça — c'est le praticien qui décide, au cas par cas, depuis le dossier.
        -- Les prix sont indicatifs : chaque ligne reste modifiable à la main.
        presets = {
            { l = "Consultation",            p = 50 },
            { l = "Passage a l'hopital",     p = 30 },
            { l = "Nuit en observation",     p = 120 },
            { l = "Intervention d'urgence",  p = 200 },
            { l = "Consommables",            p = 40 },
        },

        -- Coffre de l'hôpital, par village. La part hôpital de chaque facture y
        -- tombe toute seule au règlement. Le vault_id est l'ancre : c'est lui
        -- qu'on cherche sur les entités ark_chest posées sur la map. Le db_id
        -- n'est là que pour retrouver la ligne à la main en base.
        -- Si un coffre est remplacé, c'est ICI qu'on met le nouvel identifiant.
        hospital_chests = {
            Konoha = { vault = "ch_65654047", db = 64501 },
            Kiri   = { vault = "ch_15168901", db = 64943 },
        },
    },

    -- ------------------------------------------------------------------
    -- Gestes CONTEXTUELS (minijeux de cl_medical_minigames)
    --  · la Radiographie n'ouvre plus le dossier gratuitement : il faut
    --    trouver les lésions à la sonde de chakra ;
    --  · certaines ZONES imposent un geste de précision, quel que soit
    --    l'acte : on ne bricole pas près du crâne. Une entrée par zone
    --    suffit à en ajouter d'autres (bras_d, jambe_g…).
    -- ------------------------------------------------------------------
    -- La radiographie : les cliches des regions dont le patient se plaint,
    -- la lecture de SES lesions au negatoscope, le compte rendu
    -- (cl_medical_radio). L'ancien minijeu « scan » reste enregistre.
    -- LA POCHE DE SANG ACCROCHEE A LA PERCHE (sv_medical_blood). Elle vaut
    -- cinq fois ce qu'elle rendait (la poser est un vrai geste) : elle coule
    -- tant que le patient n'est pas plein, se met EN PAUSE a 100 % et reprend
    -- quand il reperd du sang. Une poche sert donc plusieurs operations.
    poche = {
        rendu      = 350,   -- % de volemie que la poche contient en tout
        debit      = 3,     -- % par seconde quand elle coule
        absence    = 300,   -- s : patient parti du lit trop longtemps, poche retiree
        peremption = 1800,  -- s : une poche accrochee ne sert plus au-dela
    },

    radio_minigame = {
        id = "radiographie",
        mg = { limit = 150, maxErr = 4 },
    },
    zone_minigame = {
        tete = {
            minigame = "extraction",   -- main sûre, nerfs à ne pas frôler
            mg = { shards = 2, limit = 100, maxErr = 2 },
            label = "Geste delicat : zone cranienne",
            -- les blessures qui ont leur propre geste de la tete
            -- (cl_medical_crane) : la trepanation, le corps etranger de l'oeil
            blessures = {
                trauma_cranien  = { minigame = "crane_geste", mg = { limit = 150, maxErr = 3 } },
                lesion_oculaire = { minigame = "crane_geste", mg = { limit = 150, maxErr = 3 } },
            },
        },
        -- LES ORBITES SONT PLUS EXIGEANTES QUE LE CRANE. Trois eclats a
        -- extraire au lieu de deux, une seule erreur tolerée : on travaille au
        -- millimetre sur un organe qu'on ne repare pas.
        oeil_g = {
            minigame = "extraction",
            mg = { shards = 3, limit = 90, maxErr = 1 },
            label = "Geste delicat : orbite gauche",
        },
        oeil_d = {
            minigame = "extraction",
            mg = { shards = 3, limit = 90, maxErr = 1 },
            label = "Geste delicat : orbite droite",
        },
    },

    -- ------------------------------------------------------------------
    -- Zones du corps (le bonhomme : 5 parties)
    -- ------------------------------------------------------------------
    zones = {
        tete    = { name = "Tete",         hitgroups = { HITGROUP_HEAD } },
        bras_d  = { name = "Bras droit",   hitgroups = { HITGROUP_RIGHTARM } },
        bras_g  = { name = "Bras gauche",  hitgroups = { HITGROUP_LEFTARM } },
        jambe_d = { name = "Jambe droite", hitgroups = { HITGROUP_RIGHTLEG } },
        jambe_g = { name = "Jambe gauche", hitgroups = { HITGROUP_LEFTLEG } },
        -- Les orbites. Pas de `hitgroups` : aucun tir ne les vise, elles ne
        -- s'ouvrent qu'au bloc.
        oeil_g  = { name = "Oeil gauche" },
        oeil_d  = { name = "Oeil droit" },
    },
    -- HITGROUP_CHEST / STOMACH / GENERIC sont répartis sur les 5 zones au tirage
}

-- ----------------------------------------------------------------------------
-- Blessures : id -> définition
--  severity 1 = légère, 2 = sérieuse, 3 = critique
--  zones : zones où cette blessure peut tomber
--  effects : appliqués tant que la blessure n'est pas soignée
--  acts : enchaînement d'actes requis pour soigner (dans l'ordre)
--  weight : poids de tirage au KO (0 = jamais tirée aléatoirement)
-- ----------------------------------------------------------------------------

ARK_MEDICAL.Injuries = {
    -- ---- jambes ----
    entorse = {
        name = "Entorse", severity = 1, weight = 24,
        zones = { "jambe_d", "jambe_g" },
        effects = { slow_percent = 0.10 },
        acts = { "attelle" },
    },
    fracture_jambe = {
        name = "Fracture de la jambe", severity = 2, weight = 14,
        zones = { "jambe_d", "jambe_g" },
        effects = { slow_percent = 0.22 },
        acts = { "attelle", "platre" },
    },
    jambe_broyee = {
        name = "Jambe broyee", severity = 3, weight = 5,
        zones = { "jambe_d", "jambe_g" },
        effects = { slow_percent = 0.35 },
        acts = { "chirurgie", "platre" },
    },

    -- ---- bras ----
    plaie_profonde = {
        name = "Plaie profonde", severity = 1, weight = 24,
        zones = { "bras_d", "bras_g" },
        effects = { blur = false },      -- gêne purement RP (pas de malus mécanique)
        acts = { "desinfection", "suture" },
    },
    fracture_bras = {
        name = "Fracture du bras", severity = 2, weight = 14,
        zones = { "bras_d", "bras_g" },
        effects = { no_sword = true },
        acts = { "attelle", "platre" },
    },
    bras_ecrase = {
        name = "Bras ecrase", severity = 3, weight = 4,
        zones = { "bras_d", "bras_g" },
        effects = { no_sword = true },
        acts = { "chirurgie" },          -- alternative RP : amputation (acte dédié)
        allow_amputation = true,
    },

    -- ---- tête ----
    commotion = {
        name = "Commotion", severity = 1, weight = 16,
        zones = { "tete" },
        effects = { blur = true },       -- vision légèrement troublée
        acts = { "repos_surveille" },
    },
    trauma_cranien = {
        name = "Traumatisme cranien", severity = 3, weight = 4,
        zones = { "tete" },
        effects = { blur = true, slow_percent = 0.10 },
        acts = { "chirurgie", "repos_surveille" },
    },
    lesion_oculaire = {
        name = "Lesion oculaire", severity = 2, weight = 6,
        zones = { "tete" },
        effects = { blind = true },      -- CÉCITÉ tant que non soigné
        acts = { "soin_oculaire" },
    },

    -- ---- états spéciaux (jamais tirés au hasard) ----
    -- états CHRONIQUES : ne bloquent pas la levée de l'ATA, persistent jusqu'à
    -- l'acte de réparation. Infligés quand une chirurgie est ratée trop de fois
    -- (surgery_fail_threshold) sur la zone.
    amputation_bras = {
        name = "Bras ampute", severity = 3, weight = 0,
        chronic = true,          -- etat permanent : ne maintient PAS l'ATA
        zones = { "bras_d", "bras_g" },
        effects = { amputated = true, no_sword = true, cast_malus = 0.5 },
        acts = { "greffe" },             -- très cher : rend le bras (prothèse RP)
    },
    oeil_creve = {
        name = "Oeil creve", severity = 3, weight = 0,
        chronic = true,          -- etat permanent : ne maintient PAS l'ATA
        -- `tete` RESTE dans la liste : les oeils creves poses avant que les
        -- orbites existent y sont toujours attaches, et les retirer les
        -- rendrait insoignables. Une lesion sur `tete` noircit les deux yeux,
        -- une lesion sur une orbite ne noircit qu'elle.
        zones = { "tete", "oeil_g", "oeil_d" },
        effects = { blind_eye = true },  -- borgne : moitié d'écran voilée + texture d'œil
        acts = { "greffe_oeil" },
    },
    jambe_mutilee = {
        name = "Jambe mutilee", severity = 3, weight = 0,
        chronic = true,          -- etat permanent : ne maintient PAS l'ATA
        zones = { "jambe_d", "jambe_g" },
        effects = { slow_percent = 0.40 },
        acts = { "prothese_jambe" },
    },

    -- séquelles LEGERES des premiers paliers : le corps garde des marques bien
    -- avant d'y laisser un membre. Jamais tirées au hasard (weight 0).
    ecorchures = {
        name = "Ecorchures", severity = 1, weight = 0,
        -- CHRONIQUE, COMME SES VOISINES DU MEME POOL, et ce n'est pas un detail.
        --
        -- Elle en etait la seule a ne pas l'etre. Consequence : `HasUntreated`
        -- la comptait comme une plaie active, donc elle MAINTENAIT l'ATA — des
        -- jutsus bloques et un malus de vitesse pour une egratignure « sans
        -- aucune gene », dit la ligne d'en dessous. Et comme le garde
        -- `HasUntreated` fait sortir tot de l'evenement de blessure, le
        -- compteur `evCount` restait gele tant qu'elle n'etait pas soignee :
        -- `events_before_injury` devenait inoperant pendant que les paliers de
        -- sequelle, eux, continuaient de tomber.
        --
        -- Un joueur sans medecin dans son village accumulait donc les
        -- mutilations a partir d'une eraflure qu'il ne pouvait pas faire
        -- nettoyer.
        chronic = true,
        zones = { "bras_d", "bras_g", "jambe_d", "jambe_g" },
        effects = {},                    -- aucune gêne : c'est le prétexte à la visite
        acts = { "desinfection" },       -- un seul acte, rapide et bon marche
    },
    cicatrices_profondes = {
        name = "Cicatrices profondes", severity = 1, weight = 0,
        chronic = true,          -- etat permanent : ne maintient PAS l'ATA
        zones = { "bras_d", "bras_g", "jambe_d", "jambe_g" },
        effects = { slow_percent = 0.05 },
        acts = { "desinfection", "repos_surveille" },
    },
    reseau_chakra_abime = {
        name = "Reseau de chakra abime", severity = 2, weight = 0,
        chronic = true,          -- etat permanent : ne maintient PAS l'ATA
        zones = { "tete", "bras_d", "bras_g" },
        effects = { cast_malus = 0.25 }, -- mudras plus lents (ARK_GetCastTime)
        acts = { "diagnostic", "perfusion" },
    },
}

-- ----------------------------------------------------------------------------
-- Blessures qui appellent les GESTES LONGS (minijeux dédiés). Ajoutées à la
-- table ci-dessus sans toucher aux blessures existantes ni à leurs chaînes.
-- ----------------------------------------------------------------------------

-- ---- plaies à recoudre : de la simple entaille à la déchirure ----
ARK_MEDICAL.Injuries.coupure = {
    name = "Coupure", severity = 1, weight = 26,
    zones = { "bras_d", "bras_g", "jambe_d", "jambe_g", "tete" },
    effects = {},                              -- juste à refermer
    acts = { "desinfection", "suture_legere" },
}

ARK_MEDICAL.Injuries.entaille_kunai = {
    name = "Entaille de kunai", severity = 1, weight = 18,
    zones = { "bras_d", "bras_g", "jambe_d", "jambe_g" },
    effects = {},
    acts = { "suture_legere" },                -- petite, on recoud direct
}

ARK_MEDICAL.Injuries.lacerations = {
    name = "Lacerations", severity = 2, weight = 12,
    zones = { "bras_d", "bras_g", "jambe_d", "jambe_g" },
    effects = { slow_percent = 0.08 },
    acts = { "desinfection", "suture" },
}

ARK_MEDICAL.Injuries.plaie_beante = {
    name = "Plaie beante", severity = 3, weight = 5,
    zones = { "bras_d", "bras_g", "jambe_d", "jambe_g" },
    effects = { slow_percent = 0.15 },
    acts = { "desinfection", "suture_lourde" },
}

ARK_MEDICAL.Injuries.eclats_metal = {
    name = "Eclats metalliques", severity = 2, weight = 12,
    zones = { "bras_d", "bras_g", "jambe_d", "jambe_g" },
    effects = { slow_percent = 0.08 },
    acts = { "extraction", "desinfection" },  -- sortir les éclats PUIS nettoyer
}

ARK_MEDICAL.Injuries.hemorragie = {
    name = "Hemorragie interne", severity = 3, weight = 6,
    zones = { "bras_d", "bras_g", "jambe_d", "jambe_g" },
    effects = { blur = true, slow_percent = 0.18 },
    acts = { "perfusion", "chirurgie" },      -- stabiliser avant d'opérer
}

ARK_MEDICAL.Injuries.empoisonnement = {
    name = "Empoisonnement", severity = 3, weight = 5,
    zones = { "tete", "bras_d", "bras_g", "jambe_d", "jambe_g" },
    effects = { blur = true, slow_percent = 0.12 },
    acts = { "diagnostic", "antidote" },      -- identifier le toxique, le neutraliser
}

ARK_MEDICAL.Injuries.arret_cardiaque = {
    name = "Arret cardiaque", severity = 3, weight = 3,
    zones = { "tete" },
    effects = { slow_percent = 0.25 },
    acts = { "reanimation", "repos_surveille" },
}

-- operations ratees de suite sur une meme blessure avant la perte du membre
-- (chirurgie et sutures : les actes marques mutilate_on_fail)
ARK_MEDICAL.SurgeryFailThreshold = 3

--- Une blessure saigne-t-elle sur le lit ? Pas si elle est soignee, pas si
--- c'est une SEQUELLE (membre perdu, oeil creve : une plaie fermee), et pas
--- pendant sa CONVALESCENCE FORCEE (elle est pansee en attendant qu'on puisse
--- la reprendre). Sans ces deux exceptions, un patient dont l'operation avait
--- rate se vidait sur le lit sans que personne ait le droit de le soigner,
--- tombait KO... et ne pouvait plus se relever.
function ARK_MEDICAL.Saigne(inj, now)
    if not istable(inj) or inj.t then return false end
    local def = ARK_MEDICAL.Injuries[inj.id]
    if def and def.chronic then return false end
    if inj.cd and inj.cd > (now or os.time()) then return false end
    return true
end

-- ----------------------------------------------------------------------------
-- Actes médicaux : id -> définition
--  qte : config ARK_QTE (nil = acte sans minijeu, temporisé)
--  price : facturé par acte (multiplié par le multiplicateur de gravité)
--  medic_only : réservé à la classe Médecin (sinon tout soignant)
-- ----------------------------------------------------------------------------

ARK_MEDICAL.Acts = {
    -- la desinfection sur le membre blesse, adaptee a la plaie : lavage,
    -- graviers a la pince, antiseptique du centre vers l'exterieur, pansement
    -- (cl_medical_desinfection). `mg_membres` : sur une autre zone (une
    -- coupure au crane), l'acte garde son geste de precision ou son QTE.
    desinfection = {
        name = "Desinfection", price = 40, medic_only = false,
        minigame = "desinfection_geste", mg_membres = true,
        mg = { limit = 120, maxErr = 4 },
        qte = { types = "ring", rounds = 4, difficulty = 1, passRatio = 0.5 },
        fx = "soin_leger",
    },
    suture = {
        name = "Suture", price = 90, medic_only = false,
        minigame = "operation",              -- couture EN 3D au-dessus du lit
        mutilate_on_fail = "membre",         -- 3 echecs sur un membre : il est perdu
        -- une vraie couture, mais pas une corvee : 3 plaies x 3 points (avant
        -- 5 x 4, trop long au retour des medecins, 12/10). La main doit rester
        -- sure : piquer a cote ou mal placer le point coute.
        op = { steps = 3, clicks = 3, maxErrors = 4 },
        fx = "soin_leger",
    },
    -- même geste, format court : une entaille nette, deux ou trois points et
    -- c'est refermé. De quoi croiser la couture souvent sans y passer 3 minutes.
    suture_legere = {
        name = "Points de suture", price = 45, medic_only = false,
        minigame = "operation",
        mutilate_on_fail = "membre",
        op = { steps = 2, clicks = 2, maxErrors = 3 },
        fx = "soin_leger",
    },
    suture_lourde = {
        heavy = true,            -- ratee : plus personne n'y touche pendant 4 h
        name = "Suture profonde", price = 160, medic_only = true,
        minigame = "operation",
        mutilate_on_fail = "membre",
        -- la plaie beante : 3 plaies x 3 points, un peu plus de marge (avant
        -- 7 x 5, puis 4 x 3 : encore trop long au retour des medecins, 12/10)
        op = { steps = 3, clicks = 3, maxErrors = 6 },
        fx = "soin_majeur",
    },
    -- l'attelle et le platre sur le membre blesse (cl_medical_contention) :
    -- reduction d'une fracture, attelle, bandage, jersey, bandes platrees,
    -- modelage, controle de la recoloration. Les reglages `qte` restent pour
    -- le panel ; ils ne servent plus tant que `minigame` est la.
    attelle = {
        name = "Attelle", price = 70, medic_only = false,
        minigame = "attelle_geste",
        mg = { limit = 150, maxErr = 4 },
        qte = { types = "bar", rounds = 3, difficulty = 1, passRatio = 0.6 },
        fx = "soin_leger",
    },
    platre = {
        name = "Platre", price = 120, medic_only = true,
        minigame = "platre_geste",
        mg = { limit = 180, maxErr = 4 },
        qte = { types = "bar", rounds = 4, difficulty = 2, passRatio = 0.6 },
        fx = "soin_leger",
    },
    -- La chirurgie d'un membre (cl_medical_chirurgie) : incision, puis
    -- l'hemostase d'une branche qui saigne ou la reconstruction d'un os broye
    -- (fragments, plaque, vis), fermeture. `mg_membres` : au crane, l'acte
    -- garde le geste de precision de la zone.
    chirurgie = {
        heavy = true,            -- ratee : plus personne n'y touche pendant 4 h
        name = "Chirurgie", price = 320, medic_only = true,
        minigame = "chirurgie_geste", mg_membres = true,
        mg = { limit = 220, maxErr = 4 },
        qte = { types = "mixed", rounds = 6, difficulty = 3, passRatio = 0.65 },
        -- trois echecs : la sequelle de la zone (bras perdu, jambe mutilee, et
        -- pour la tete un oeil creve). Les sutures, elles, ne coutent qu'un
        -- membre (mutilate_on_fail = "membre") : jamais un oeil pour une couture.
        mutilate_on_fail = true,
        fx = "soin_majeur",
    },
    soin_oculaire = {
        name = "Soin oculaire", price = 260, medic_only = true,
        qte = { types = "ring", rounds = 6, difficulty = 3, passRatio = 0.7 },
        fx = "soin_majeur",
    },
    repos_surveille = {
        name = "Repos surveille", price = 50, medic_only = false,
        qte = nil, duration = 20,        -- pas de QTE : le patient reste allongé N secondes
        fx = "soin_leger",
    },
    amputation = {
        heavy = true,            -- ratee : plus personne n'y touche pendant 4 h
        name = "Amputation", price = 150, medic_only = true,
        qte = { types = "mash", rounds = 2, difficulty = 2, passRatio = 0.5 },
        fx = "acte_grave",
        special = "amputate",            -- remplace la blessure par amputation_bras
    },
    greffe = {
        heavy = true,            -- ratee : plus personne n'y touche pendant 4 h
        name = "Greffe / prothese", price = 900, medic_only = true,
        qte = { types = "mixed", rounds = 8, difficulty = 3, passRatio = 0.7 },
        fx = "soin_majeur",
        special = "degraft",             -- retire l'amputation
    },
    greffe_oeil = {
        heavy = true,            -- ratee : plus personne n'y touche pendant 4 h
        name = "Greffe oculaire", price = 900, medic_only = true,
        qte = { types = "mixed", rounds = 8, difficulty = 3, passRatio = 0.7 },
        fx = "soin_majeur",
        special = "degraft",             -- soigne l'œil crevé
    },
    prothese_jambe = {
        heavy = true,            -- ratee : plus personne n'y touche pendant 4 h
        name = "Prothese de jambe", price = 900, medic_only = true,
        qte = { types = "mixed", rounds = 8, difficulty = 3, passRatio = 0.7 },
        fx = "soin_majeur",
        special = "degraft",             -- soigne la jambe mutilée
    },

    -- ------------------------------------------------------------------
    -- Gestes longs (minijeux dédiés, cl_medical_minigames). Ils s'AJOUTENT
    -- aux QTE ci-dessus : aucun acte existant n'a changé de minijeu.
    --   mg = réglages passés au minijeu (durée, tolérances, nb d'étapes)
    -- ------------------------------------------------------------------
    -- La reanimation cardio-pulmonaire : bilan, massage 30:2, defibrillateur,
    -- reprise jusqu'au retour du pouls (cl_medical_rcp). L'ancien minijeu
    -- « cardio » reste enregistre.
    reanimation = {
        name = "Réanimation cardio-pulmonaire", price = 180, medic_only = false,
        minigame = "rcp",
        mg = { limit = 200, maxErr = 6 },
        fx = "soin_majeur",
    },
    -- La pose d'une perfusion de solute : le geste de la transfusion, en trois
    -- temps (ligne, catheter, debit), cl_medical_transfusion.
    perfusion = {
        name = "Pose de perfusion", price = 110, medic_only = false,
        minigame = "perfusion_veineuse",
        mg = { limit = 180, maxErr = 4 },
        fx = "soin_leger",
    },
    -- Prise de sang : geste court, sans consequence sur la blessure. Il ne
    -- SOIGNE rien — il produit un tube, qui devient un rapport apres analyse.
    -- ── LA CHIRURGIE OCULAIRE ────────────────────────────────────────────
    --
    --  Trois gestes ELECTIFS : ils ne soignent aucune lesion, ils se decident.
    --  Ils ne figurent donc dans la chaine d'aucune blessure — c'est le clic
    --  sur une orbite qui les propose, comme la prise de sang sur un bras sain.
    --
    --  Retirer un oeil (quel qu'il soit), greffer un oeil qui porte une
    --  pupille, greffer un oeil ordinaire dans une orbite vide. Les trois
    --  passent par le minijeu de chirurgie oculaire : un geste long, en
    --  plusieurs temps, qui se joue au millimetre (cl_medical_chirurgie_oeil).
    --  `limit` est le temps accorde, large : on ne presse pas une enucleation.
    enucleation = {
        name = "Enucleation", price = 900, medic_only = true,
        fx = "acte_grave",
        heavy = true,
        minigame = "chirurgie_oeil",
        mg = { limit = 320 },
    },
    greffe_pupille = {
        name = "Greffe de pupille", price = 1400, medic_only = true,
        fx = "acte_grave",
        heavy = true,
        minigame = "chirurgie_oeil",
        mg = { limit = 360 },
    },
    greffe_oeil_sain = {
        name = "Greffe d'oeil", price = 700, medic_only = true,
        fx = "acte_grave",
        heavy = true,
        minigame = "chirurgie_oeil",
        mg = { limit = 300 },
    },

    -- Sa propre ponction veineuse en six temps (cl_medical_prise_de_sang) : garrot,
    -- palpation, desinfection, ponction en coupe, tubes, compression. Les temps
    -- imposes vivent dans ARK_MED_PRELEV.Tempo (sh_medical_prelevement).
    prise_de_sang = {
        name = "Prise de sang", price = 70, medic_only = false,
        minigame = "prise_de_sang",
        mg = { limit = 150, maxErr = 5 },
        fx = "soin_leger",
        preleve = true,        -- lu par sv_medical_acts : remet un echantillon
    },
    -- le diagnostic sur le reseau de chakra du patient : remonter un poison
    -- jusqu'a sa source et en prelever une goutte, ou ponter les ruptures
    -- (cl_medical_diagnostic). L'ancien minijeu « scan » reste enregistre.
    diagnostic = {
        name = "Diagnostic au chakra", price = 60, medic_only = false,
        minigame = "diagnostic_chakra",
        mg = { limit = 120, maxErr = 3 },
        fx = "soin_leger",
    },
    -- l'extraction sur le membre blesse : scopie, pince, traction dans l'axe,
    -- haricot, compression (cl_medical_extraction). L'ancien minijeu
    -- « extraction » reste celui des zones delicates (crane, orbites).
    extraction = {
        name = "Extraction d'eclats", price = 150, medic_only = false,
        minigame = "extraction_eclats",
        mg = { shards = 3, limit = 130, maxErr = 3 },
        fx = "soin_leger",
    },
    antidote = {
        heavy = true,            -- ratee : convalescence forcee sur la blessure
        name = "Synthese d'antidote", price = 240, medic_only = true,
        minigame = "antidote",
        -- 3 reactifs (cote client) et 9 essais : la deduction reste possible.
        -- Le temps suit, sinon la limite tombe avant qu'on ait pu essayer.
        mg = { tries = 9, limit = 210, maxErr = 9 },
        fx = "soin_majeur",
    },
}

-- multiplicateur de prix par gravité de la blessure traitée
ARK_MEDICAL.SeverityPriceMult = { [1] = 1.0, [2] = 1.5, [3] = 2.2 }

-- ----------------------------------------------------------------------------
-- Helpers partagés
-- ----------------------------------------------------------------------------

function ARK_MEDICAL.GetInjury(id)
    return ARK_MEDICAL.Injuries[id]
end

function ARK_MEDICAL.GetAct(id)
    return ARK_MEDICAL.Acts[id]
end

-- prochain acte requis pour une blessure donnée (progress = nb d'actes déjà faits)
function ARK_MEDICAL.NextAct(injuryID, progress)
    local inj = ARK_MEDICAL.Injuries[injuryID]
    if not inj then return nil end
    return inj.acts[(progress or 0) + 1]
end

-- basePrice (optionnel) : tarif de base imposé par le chef d'hôpital pour son
-- village (policy.prices[actID]) — remplace le prix de la config, le
-- multiplicateur de gravité s'applique toujours par-dessus
function ARK_MEDICAL.ActPrice(actID, injuryID, basePrice)
    local act = ARK_MEDICAL.Acts[actID]
    if not act then return 0 end
    local inj = ARK_MEDICAL.Injuries[injuryID]
    local mult = inj and (ARK_MEDICAL.SeverityPriceMult[inj.severity] or 1) or 1
    return math.Round(ARK_MEDICAL.BornerTarif(actID, basePrice) * mult)
end

--- Le tarif de base d'un acte, borné. Le chef fixe un prix au bureau ; il reste
--- dans une fourchette autour de celui de la config. Appliqué À LA LECTURE, et
--- pas seulement à l'écriture : un tarif enregistré avant ces bornes est ramené
--- dedans au lieu d'être facturé tel quel.
function ARK_MEDICAL.BornerTarif(actID, basePrice)
    local act = ARK_MEDICAL.Acts[actID]
    if not act then return 0 end
    local v = tonumber(basePrice)
    if not v or v ~= v then return act.price end
    local o = ARK_MEDICAL.Config.office or {}
    -- 0 (ou absent) = pas de borne : le bureau fixe ses prix librement. Reste une
    -- borne TECHNIQUE (1 ryo a 2 milliards) : au-dela, le montant ne passe plus
    -- le reseau (32 bits) et le solde deborderait.
    local minM = tonumber(o.act_price_min_mult) or 0
    local maxM = tonumber(o.act_price_max_mult) or 0
    local bas = minM > 0 and math.max(1, math.Round(act.price * minM)) or 1
    local haut = maxM > 0 and math.Round(act.price * maxM) or 2000000000
    return math.Clamp(math.Round(v), bas, math.min(haut, 2000000000))
end

