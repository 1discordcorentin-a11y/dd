-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_police : configuration (partagée)
    Les noms de métiers doivent être EXACTEMENT ceux de darkrp_customthings/jobs.lua.
---------------------------------------------------------------------------]]
LPPolice.Config = {
    ------------------------------------------------------------ corps
    -- nom du métier DarkRP → corps. « direction » : droits commissaire sur la tablette.
    Metiers = {
        ["Police Nationale"]                = { corps = "police" },
        ["Commissaire Police Nationale WL"] = { corps = "commissaire", direction = true },
        ["Opérateur du RAID"]               = { corps = "raid" },
        ["Chef du RAID WL"]                 = { corps = "raid", direction = true, chefRaid = true },
    },
    MetierMoniteur = "Moniteur d'auto-école",     -- 27/10 : métier supprimé (permis : lp_autoecole) ; sans effet s'il n'existe pas

    -- préfixe du matricule par corps (matricule = préfixe + numéro d'agent)
    Matricules = { police = "75-", commissaire = "CP-", raid = "RD-" },

    ------------------------------------------------------------ grades
    -- auto = heures de service nécessaires (montée automatique). promo = attribué sur la tablette (page Effectifs).
    -- 1.22.0 (29/12) : nouvelle grille de la Police nationale et des commissaires (3 grades).
    -- 1.22.1 (29/12) : grade Sous-brigadier supprimé → 12 grades de police (les Sous-brigadiers redeviennent Gardiens de la paix).
    --   Noms sans « de police » (Major, Lieutenant, Capitaine, Commandant, Commissaire stagiaire, Commissaire).
    --   Montée au temps de service jusqu'à Gardien de la paix seulement ; à partir de Brigadier, promotion
    --   par un officier (voir PromotionMax plus bas). « section » = titre affiché au-dessus du grade dans la page Hiérarchie.
    --   Les fiches existantes sont converties une seule fois au premier démarrage (sv_agents.lua, migrations police_006 et 008).
    -- role = texte affiché dans la page « Hiérarchie » de la tablette (1.14.7) : description RP, modifiable librement.
    -- Les armes débloquées affichées dans cette page sont lues dans Dotation (plus bas) : rien à recopier.
    Grades = {
        police = {
            { nom = "Policier adjoint",             court = "PA",   auto = 0, insigne = "ads",  section = "CORPS D'ENCADREMENT ET D'APPLICATION", role = "Apprend le métier, patrouille en binôme avec un agent titulaire, contrôles simples." },
            { nom = "Gardien de la paix stagiaire", court = "GPXS", auto = 2, insigne = "gpxs", role = "Agent en fin de formation : patrouilles, contrôles et premières interpellations." },
            { nom = "Gardien de la paix",           court = "GPX",  auto = 6, insigne = "gpx",  role = "Agent titulaire : patrouilles, contrôles, interpellations, PV et écrous." },
            { nom = "Brigadier",                    court = "BIER", promo = true, insigne = "bier", role = "Premier grade donné par un officier : dirige un équipage. Armes longues, LBD 40 et lanceur lacrymogène à l'armurerie." },
            { nom = "Brigadier-chef",               court = "BC",   promo = true, insigne = "bc",   role = "Chef de patrouille : dirige plusieurs équipages sur le terrain. Accès à la PJ." },
            { nom = "Major",                        court = "MAJ",  promo = true, insigne = "maj",  role = "Gradé le plus ancien : coordonne les patrouilles en cours." },
            { nom = "Major RULP",                   court = "RULP", promo = true, insigne = "rulp", role = "Responsable d'une unité locale de police : bras droit des officiers sur le terrain." },
            { nom = "Lieutenant stagiaire",         court = "LTS",  promo = true, insigne = "lts",  section = "CORPS DE COMMANDEMENT", role = "Officier en formation : promeut jusqu'à Brigadier-chef, met à pied 6 h au plus." },
            { nom = "Lieutenant",                   court = "LTN",  promo = true, insigne = "ltn",  role = "Officier : commande une intervention, répartit les équipages, promeut jusqu'à Lieutenant stagiaire." },
            { nom = "Capitaine",                    court = "CNE",  promo = true, insigne = "cne",  role = "Officier supérieur : promeut jusqu'à Lieutenant, affecte les spécialités et nomme leurs chefs." },
            { nom = "Commandant",                   court = "CDT",  promo = true, insigne = "cdt",  role = "Promeut jusqu'à Capitaine, gère les spécialités, peut blacklister un joueur du métier de policier." },
            { nom = "Commandant divisionnaire",     court = "CDD",  promo = true, insigne = "cdtdiv", role = "Plus haut grade du corps de commandement : promeut jusqu'à Commandant, seconde les commissaires." },
        },
        commissaire = {
            { nom = "Commissaire stagiaire",     court = "CPS", insigne = "ecp", section = "CORPS DE CONCEPTION ET DE DIRECTION", role = "Commissaire en formation : droits de direction sur la tablette, plan Vigipirate." },
            { nom = "Commissaire",               court = "COM", promo = true, insigne = "com", role = "Direction du commissariat : promotions et rétrogradations, chefs de spécialité, plan Vigipirate." },
            { nom = "Commissaire divisionnaire",       court = "CDV", promo = true, staff = true, insigne = "cdv", role = "Dirige les commissaires et l'ensemble de la police. Nommé par la direction du serveur." },
        },
        -- 1.14.21 (18/11) : le RAID a ses grades sur sa propre fiche, toujours affichés « <grade> · RAID » (SuffixeRaid),
        -- en blanc, avec le logo du RAID. Aucune montée automatique : promotions et rétrogradations par le Chef du RAID
        -- seulement (ni commissaires, ni officiers de la PN).
        -- 1.22.0 (29/12, décision de Nika) : le RAID GARDE ces 9 grades, il ne suit pas la nouvelle grille de la PN.
        raid = {
            { nom = "Policier adjoint",   court = "PA",  insigne = "ads", role = "Opérateur en formation : suit le groupe d'intervention, sécurise le périmètre." },
            { nom = "Gardien de la paix", court = "GPX", promo = true, insigne = "gpx", role = "Opérateur : prises d'otages, interpellations à haut risque, colis suspects." },
            { nom = "Sous-brigadier",     court = "SBC", promo = true, insigne = "sbc", role = "Opérateur confirmé : encadre les nouveaux opérateurs en intervention." },
            { nom = "Brigadier-chef",     court = "BC",  promo = true, insigne = "bc",  role = "Chef d'équipe : dirige une colonne d'assaut." },
            { nom = "Major",              court = "MAJ", promo = true, insigne = "maj", role = "Gradé le plus ancien du RAID : coordonne les équipes sur le terrain." },
            { nom = "Élève lieutenant",   court = "ELT", promo = true, insigne = "elt", role = "Officier en formation : seconde le chef de groupe." },
            { nom = "Lieutenant",         court = "LTN", promo = true, insigne = "ltn", role = "Officier : commande un groupe d'intervention (RAID 1 ou RAID 2)." },
            { nom = "Capitaine",          court = "CNE", promo = true, insigne = "cne", role = "Officier supérieur : commande les deux groupes lors d'une opération." },
            { nom = "Commandant",         court = "CDT", promo = true, insigne = "cdt", role = "Plus haut grade du RAID : adjoint du Chef du RAID." },
        },
    },
    SuffixeRaid = " · RAID",                 -- 1.14.21 : ajouté au nom de grade des opérateurs (tablette, radio, HUD, carrière)
    -- 1.14.21 : grade d'une nouvelle fiche RAID. "pn" = même grade que sa fiche Police nationale (plafonné à Commandant),
    -- grade 1 s'il n'en a pas ; un nombre = ce grade (1 = PA). Avec "pn", les fiches RAID existantes encore au grade 1
    -- reprennent une seule fois leur grade PN au premier démarrage (migration police_004_grades_raid).
    RaidGradeDepart = "pn",
    -- 1.22.0 : les deux grilles n'ont plus les mêmes numéros.
    -- RaidDepuisPN[grade PN] = grade RAID donné à une nouvelle fiche RAID (RaidGradeDepart = "pn").
    --   PA→PA · GPX stagiaire, GPX→GPX · Brigadier→Sous-brigadier (RAID) · Brigadier-chef→Brigadier-chef ·
    --   Major, Major RULP→Major · Lt stagiaire→Élève lieutenant · Lieutenant · Capitaine · Commandant, Cdt divisionnaire→Commandant
    RaidDepuisPN = { 1, 2, 2, 3, 4, 5, 5, 6, 7, 8, 9, 9 },
    -- RangRaid[grade RAID] = rang hiérarchique commun (celui du grade PN de même niveau) : statut d'officier, radio,
    -- heures de service. Le Chef du RAID a le rang du premier grade de commissaire.
    RangRaid = { 1, 3, 4, 5, 6, 8, 9, 10, 11 },   -- 1.22.1 : PA, GPX, Sous-brigadier (= Brigadier PN), Brigadier-chef, Major, Élève lt (= Lt stagiaire), Lieutenant, Capitaine, Commandant

    -- insignes : materials/lp_police/grades/<insigne>.png ; logos : materials/lp_police/specialites/<logo>.png
    -- 1.22.0 : nouveaux insignes gpxs, bier, rulp, lts, cdtdiv, ecp (pack de grades PN du 29/12), avec leur tracé hud/.

    ------------------------------------------------------------ spécialités
    -- id → affichage. « corps » : à qui elle s'applique. « tenues » : clé du vestiaire lp_tenues.
    Specialites = {
        bac         = { nom = "BAC",         corps = "police", couleur = { 180, 140, 240 }, chef = true, logo = "bac" },
        cmp         = { nom = "CMP",         corps = "police", couleur = { 227, 182, 92 },  chef = true, logo = "cmp" },
        -- 1.18.0 (16/12) : Police judiciaire. gradeMin = grade minimum pour y être affecté (5 = Brigadier-chef) ;
        -- gestionOfficiers = affectée / retirée par tout officier PN (Lieutenant stagiaire et plus, commissaires) et par le Chef PJ.
        pj          = { nom = "PJ",          corps = "police", couleur = { 226, 110, 110 }, chef = true, logo = "pj", gradeMin = 5, gestionOfficiers = true },
        -- 1.22.0 (29/12) : Formateur / Instructeur. passif = simple mention sur la fiche : ni arme, ni patrouille, ni canal radio,
        -- et elle ne compte pas comme « spécialité » pour la dotation (gradeAvecSpe). Affectée par un Capitaine et plus, ou la direction.
        formateur   = { nom = "Formateur",   corps = "police", couleur = { 143, 214, 168 }, passif = true },
        thp         = { nom = "THP",         corps = "raid",   couleur = { 229, 231, 235 }, logo = "raid" },
        negociateur = { nom = "Négociateur", corps = "raid",   couleur = { 229, 231, 235 }, logo = "raid" },
        medecin     = { nom = "Médecin",     corps = "raid",   couleur = { 229, 231, 235 }, logo = "raid" },
    },
    OrdreSpecialites = { "bac", "cmp", "pj", "formateur", "thp", "negociateur", "medecin" },   -- 1.22.0 : CRS supprimée (29/12)

    ------------------------------------------------------------ temps de service
    TempsIntervalle = 60,     -- secondes entre deux comptages (un seul timer pour tout le serveur)
    TempsSauvegarde = 300,    -- écriture en base toutes les N secondes (et à la déconnexion)

    ------------------------------------------------------------ annonces de carrière (écran du joueur concerné)
    Carriere = {
        Duree = 6.5,   -- secondes à l'écran
        -- sons joués côté client (chemins de sons du jeu ; "" pour aucun)
        Sons = {
            promotion      = { "garrysmod/content_downloaded.wav", "buttons/bell1.wav" },
            retrogradation = { "buttons/combine_button_locked.wav" },
            miseapied      = { "buttons/combine_button_locked.wav" },
            reintegration  = { "garrysmod/content_downloaded.wav" },
        },
    },

    ------------------------------------------------------------ menottes
    Menottes = {
        Duree        = 2,      -- secondes pour menotter
        Objet        = "lp_menottes",   -- menottes (objet) donné à tout agent en service ; clic gauche = menotter
        VitesseMarche = 90,    -- vitesse max du menotté qui marche seul (marche normale DarkRP : 160)
        -- menottes visibles sur les poignets du menotté (modèle du Workshop « Realistic Handcuffs Content », 761228248).
        -- Placées entre les deux mains : Pos = décalage (avant, droite, haut) ; Ang = rotation (pitch, yaw, roll).
        -- Réglage en direct : lp_police_test_pose (staff) puis lp_police_menottes_reglage x y z pitch yaw roll [echelle]
        -- Valeurs de départ : le réglage fait en jeu (lp_police_menottes_editeur) est enregistré par le serveur
        -- (data/lp_police/menottes.json) et remplace Pos, Ang, Echelle, Ancre et IK.
        Modele = {
            Chemin  = "models/tobadforyou/handcuffs.mdl",
            Ancre   = 1,       -- 1 = milieu des deux mains, 2 = main droite, 3 = main gauche
            Pos     = Vector(0, 0, 0),
            Ang     = Angle(0, 0, 0),
            Echelle = 1,
            Distance = 1500,   -- au-delà, non dessinées
        },
        VueModele = "models/tobadforyou/c_hand_cuffs.mdl",
        -- menottes tenues en main, vues par les autres (3e personne) : décalage depuis l'os de la main droite.
        -- Pos = (le long des doigts, vers le pouce, vers le dos de la main) ; Ang = (pitch, yaw, roll).
        -- Essai en jeu : lp_police_menottes_main x y z pitch yaw roll [échelle], puis recopier ici.
        EnMain = { Pos = Vector(3.5, 1.5, -1), Ang = Angle(0, 0, 90), Echelle = 1 },
        Distance     = 90,     -- distance max pendant le menottage
        DosAngle     = -0.2,   -- produit scalaire : en dessous, l'agent est « dans le dos »
        ArmesMainsVides = { lp_mains = true, keys = true, lp_carte_identite = true, lp_permis_conduire = true, lp_cartes_grises = true, weapon_fists = true },
        DureeMax     = 900,    -- menotté sans écrou au-delà : libéré automatiquement (anti-abus)
        -- escorte (« traîner ») : le suspect reste entre Min et Max unités de l'agent, tiré ou poussé,
        -- en marchant vraiment (animation de marche), à Vitesse max ; au-delà de Rupture l'escorte s'arrête.
        Escorte      = { Min = 42, Max = 58, Vitesse = 260, Rupture = 400 },
        VehiculeRayon = 250,   -- distance de l'agent au véhicule pour y placer le suspect
        -- déconnexion volontaire pendant une interpellation : cellule à la reconnexion (0 = désactivé)
        SanctionDeconnexion = 600,
        -- bras dans le dos : calculés à chaque image à partir du squelette (indépendant du modèle de personnage).
        -- Mains placées derrière le bassin : Hauteur (au-dessus du bassin), Recul (derrière), Ecart (entre les mains),
        -- Coude (écartement des coudes vers l'extérieur, 0 à 1). Réglables en jeu : lp_police_menottes_editeur.
        IK = { Hauteur = 3, Recul = 8, Ecart = 2, Coude = 0.6 },
    },

    ------------------------------------------------------------ serflex (attaches des illégaux, vendues par le PNJ)
    -- Même état « attaché » que les menottes (bras dans le dos, pas d'arme, marche lente, escorte, véhicule),
    -- mais : n'importe qui peut les poser avec l'objet, tout joueur libre peut les couper (G, 5 s),
    -- la personne attachée peut se débattre (touche saut), pas de sanction à la déconnexion.
    Serflex = {
        Objet     = "lp_serflex",  -- classe de l'objet : à ajouter au PNJ vendeur
        Munition  = "lp_serflex",  -- le nombre de serflex est une munition (affiché par le HUD)
        ParObjet  = 3,             -- serflex reçus à chaque achat (un achat de plus = +3)
        Max       = 9,             -- serflex portés au maximum
        Duree     = 2,             -- secondes pour attacher (de dos, ou mains vides)
        Distance  = 90,            -- portée pour attacher
        Couper    = 5,             -- secondes pour couper les serflex de quelqu'un (tout joueur libre, touche E ; 1.14.13)
        -- se débattre : appuis répétés sur la touche saut. Chaque appui compté (au plus un toutes les
        -- Cadence s) ajoute Gain % ; sans appui pendant Pause s, la jauge redescend de Baisse %/s.
        -- Valeurs par défaut : ~35 s d'effort continu. Impossible pendant les Delai premières secondes
        -- et pendant qu'on est traîné.
        Debattre  = { Delai = 45, Gain = 0.9, Cadence = 0.25, Pause = 0.6, Baisse = 1.5, Bruit = 0.8 },
        -- bâillon : messages encore permis (OOC, /me, commandes ULX, chat admin). Tout le reste est bloqué.
        ChatPermis = { "//", "/ooc", "/me ", "!", "@" },
        -- modèles maison (pack Workshop « Liberty Paris - Polices », à compiler avec Crowbar : lp_police_sources)
        Modele        = "models/libertyparis/police/lp_serflex.mdl",
        ModeleBaillon = "models/libertyparis/police/lp_baillon.mdl",
        -- placements (essai en jeu : lp_police_modele_reglage <serflex_main|serflex_vue|serflex_poignets|baillon> x y z pitch yaw roll [échelle])
        -- positions : à partir du poignet droit, dans le repère du joueur / de la caméra (avant, gauche, haut)
        -- 3e personne : repère = attache « anim_attachment_RH » de la main droite (celle des armes) ; pend sous la main
        -- NB : studiomdl tourne les modèles de 90° (axe X du fichier source → Y du modèle) : boucles côte à côte le long de Y,
        -- axe des boucles le long de X (constaté en jeu et vérifié par simulation le 19/10).
        EnMain   = { Pos = Vector(0, 0, -1.4), Ang = Angle(0, 0, -90), Echelle = 0.6 },
        -- 1re personne : repère = caméra (avant, gauche, haut) ; tenu entre le pouce et l'index, face à soi
        Vue      = { Pos = Vector(10, -1.9, -2.75), Ang = Angle(0, 20, 15), Echelle = 0.3 },   -- reculé dans la main : nœud dans la paume, derrière le pouce (repère caméra au moment de la mesure)
        VueModele = "models/weapons/c_grenade.mdl",   -- mains qui tiennent un petit objet (la grenade est cachée)
        Poignets = { Pos = Vector(0, 0, 0), Ang = Angle(0, 90, 0), Echelle = 0.8 },       -- entre les mains de la personne attachée
        -- bâillon : repère = os de la tête, orienté comme le regard (avant, droite, haut)
        -- bâillon : repère = bouche du personnage (attache « mouth »), puis ce réglage (avant, gauche, haut)
        Baillon  = { Pos = Vector(0, 0, -0.1), Ang = Angle(0, -90, 0), Echelle = 1.1 },   -- tampon devant la bouche, nœud derrière
        BaillonDemiLongueur = 4.05,   -- demi-longueur avant-arrière de la bande du modèle (police_modeles.py)
    },

    ------------------------------------------------------------ crochetage (1.17.0, demande du 09/12)
    -- Tout joueur libre (pas un agent en service) peut, depuis le menu G :
    --   « Crocheter les menottes » d'une personne menottée par la police (à pied, pas escortée) ;
    --   « Forcer la portière » d'un véhicule arrêté où se trouve un passager menotté ou attaché (serflex),
    --   pour l'en sortir (il reste menotté : il faut ensuite crocheter).
    -- Mini-jeu : une aiguille tourne, appuyer sur ESPACE quand elle passe dans la zone. Le serveur tire les
    -- zones et juge chaque appui à partir de sa propre horloge (le client ne fait que dessiner).
    Crochetage = {
        Actif           = true,
        InterdireAgents = true,    -- agents en service : ils retirent les menottes avec leur propre objet
        Distance        = 120,     -- portée autour de la personne pendant le crochetage
        DistanceVehicule = 190,    -- portée autour de la carrosserie pendant qu'on force la portière
        VitesseVehicule = 60,      -- u/s : au-delà, le véhicule roule, impossible de forcer
        Delai           = 0.7,     -- s avant que l'aiguille parte (à chaque manche)
        Tolerance       = 5,       -- degrés acceptés en plus de la zone (latence)
        Attente         = 30,      -- s avant de pouvoir réessayer sur la même cible après un échec
        AlerteRayon     = 900,     -- agents en service prévenus dans ce rayon (et l'agent qui a menotté, partout)
        Menottes = { Nom = "Crocheter les menottes", ErreursMax = 2,
            Manches = { { Zone = 50, Vitesse = 190 }, { Zone = 42, Vitesse = 230 }, { Zone = 34, Vitesse = 270 } } },
        Portiere = { Nom = "Forcer la portière", ErreursMax = 2,
            Manches = { { Zone = 46, Vitesse = 210 }, { Zone = 38, Vitesse = 250 }, { Zone = 32, Vitesse = 285 }, { Zone = 28, Vitesse = 310 } } },
    },

    ------------------------------------------------------------ herse (« stop stick »), décision du 23/10
    -- Dotation de tous les agents (police, commissaires, RAID). Clic gauche : la herse se déroule devant l'agent
    -- (bâtons d'un mètre reliés par une sangle) jusqu'au premier obstacle (trottoir, mur, véhicule), MaxBatons au plus.
    -- Une roue de véhicule Glide qui passe dessus éclate (Glide : roue:Blow()). E : ramasser (agents seulement).
    -- 1 herse posée par agent (poser la 2e retire la 1re) ; retirée au bout de Duree, à la fin du service, à la déconnexion.
    Herse = {
        Arme        = "lp_herse",
        Modele      = "models/libertyparis/police/lp_herse.mdl",   -- pack « lp_herse_contenu » (lp_herse_sources, à compiler)
        Pas         = 39.4,     -- un bâton tous les 1 m (unités = pouces), sangle comprise (herse_modeles.py : PAS)
        LongueurBaton = 35,     -- corps d'un bâton (herse_modeles.py : LONGUEUR)
        MaxBatons   = 5,        -- 5 m (23/10 : 10 jugé trop long) : une voie de circulation
        Devant      = 28,       -- le premier bâton commence à cette distance devant les pieds de l'agent
        Obstacle    = 9,        -- hauteur (au-dessus du sol) à partir de laquelle un obstacle arrête la herse (trottoir)
        Marche      = 14,       -- dénivelé maximal entre deux bâtons (au-delà : la herse s'arrête)
        Deploiement = 1.2,      -- secondes pour se dérouler (elle crève déjà ce qu'elle a couvert)
        Duree       = 5 * 60,   -- retirée automatiquement
        DelaiPose   = 3,        -- secondes entre deux poses
        Ramasser    = 110,      -- distance maximale pour la ramasser (E)
        Largeur     = 4,        -- demi-largeur de la zone qui crève (de chaque côté de l'axe de la herse)
        HauteurRoue = 14,       -- centre de la roue à moins de (rayon + ça) au-dessus de la herse : la roue touche
        -- véhicules qui ne crèvent pas : ceux des garages de service police / RAID (lp_garage) et ces classes (préfixes)
        ExempterService = true,
        ClassesExemptees = {},
        -- placements en main (essai en jeu : lp_police_modele_reglage <herse_main|herse_vue> x y z pitch yaw roll [échelle])
        EnMain = { Pos = Vector(2, 0, -2), Ang = Angle(80, 0, 0), Echelle = 0.8 },
        Vue    = { Pos = Vector(26, -5.4, -12), Ang = Angle(-89, 25, 0), Echelle = 0.42 },   -- 23/10 : debout, tenue au tiers inférieur, derrière les doigts
    },

    ------------------------------------------------------------ bélier (modèle maison, 23/10 : remplace le door_ram de DarkRP)
    -- Clic gauche : un coup de bélier devant soi. Porte DarkRP (ou porte « fading ») : il faut Coups coups rapprochés
    -- (moins de Reprise s entre deux) pour l'enfoncer → déverrouillée et ouverte. Chaque porte forcée est journalisée
    -- (logs « police ») et ses propriétaires sont prévenus.
    -- Mandat = false : pas de mandat DarkRP exigé (la police du serveur n'utilise pas les mandats DarkRP) ; true : règle
    -- du door_ram de DarkRP (un propriétaire recherché, sous mandat ou arrêté) pour les portes possédées.
    Belier = {
        Arme        = "lp_belier",
        Modele      = "models/libertyparis/police/lp_belier.mdl",   -- pack « lp_belier_contenu » (lp_belier_sources, à compiler)
        Portee      = 80,       -- distance de frappe (depuis les yeux)
        Cadence     = 1.25,     -- secondes entre deux coups
        Coups       = 3,        -- coups pour enfoncer une porte
        CoupsRaid   = 2,        -- RAID : bélier lourd, plus efficace
        Reprise     = 8,        -- au-delà, le compte de coups de la porte repart de zéro
        FadingDuree = 5,        -- porte « fading » (outil de construction) ouverte pendant ce temps
        Mandat      = false,
        RetirerDoorRam = true,  -- le bélier de DarkRP (door_ram) est retiré dès qu'un joueur le reçoit, et caché du menu Q
        -- placements (essai en jeu : lp_police_modele_reglage <belier_main|belier_vue> x y z pitch yaw roll [échelle])
        EnMain = { Pos = Vector(4, -2, 0), Ang = Angle(0, 0, 0), Echelle = 1 },       -- 3e personne : main droite
        Vue    = { Pos = Vector(20, -8, -14), Ang = Angle(4, 4, 0), Echelle = 1 },    -- 1re personne : repère caméra (avant, gauche, haut)
        Elan   = 7,         -- 1re personne : distance du coup vers l'avant
    },

    ------------------------------------------------------------ radar de vitesse (28/10) : mesure seulement, aucune limite
    -- Police seulement (police + commissaires, pas le RAID : Embarque.Corps). Jumelles laser (dotation) : clic gauche = mesure faite PAR LE SERVEUR (vitesse, véhicule,
    -- distance, sens) ; clic droit = viser (zoom) ; R = effacer. L'agent fait ensuite le PV (barème « vitesse » par tranche).
    -- Radar embarqué : dans un véhicule de police (préfixes ci-dessous), affiché pour les agents en service des corps
    -- « Corps » (pas le RAID) ; une mesure du véhicule DEVANT à chaque appui sur la touche (O par défaut, lp_radar_touche).
    -- Le radar embarqué est calculé par le client (affichage seulement : rien n'est envoyé au serveur).
    Radar = {
        Arme       = "lp_radar",
        Kmh        = 0.06858,   -- u/s → km/h (même formule que le compteur de Glide)
        Portee     = 5250,      -- jumelles : ~100 m
        Tolerance  = 10,        -- jumelles : demi-largeur du faisceau si le tir exact ne touche pas de véhicule
        Cadence    = 0.6,       -- secondes entre deux mesures
        Affichage  = 15,        -- secondes pendant lesquelles la dernière mesure reste en grand
        Historique = 5,         -- mesures gardées en bas du cadran
        Zoom       = 4,         -- clic droit
        Embarque = {
            Corps   = { police = true, commissaire = true },   -- 28/10 : police seulement, pas le RAID
            Classes = { "lp_gl_police_", "lp_gl_crs_", "lp_gl_bac_" },
            Portee  = 2600,     -- ~50 m devant
            Largeur = 50,       -- demi-largeur du faisceau (une voie)
        },
    },

    ------------------------------------------------------------ fouille
    Fouille = {
        -- jamais proposés à la fouille (équipement de base, outils)
        Ignorer = {
            lp_mains = true, keys = true, lp_carte_identite = true, lp_permis_conduire = true, lp_cartes_grises = true, lp_menottes = true, pocket = true, weapon_fists = true, lp_sac_a_dos = true,
            weapon_physcannon = true, weapon_physgun = true, gmod_tool = true, gmod_camera = true,
        },
        -- 1.14.17 (15/11) : SEULES les armes (à feu et de mêlée) sont proposées et confiscables, y compris celles du
        -- métier ; tout le reste (outils, téléphone, serflex, matériel…) n'apparaît plus. Arme = munitions, ou tenue
        -- d'arme de mêlée (melee, melee2, knife), ou préfixe / classe ci-dessous ; jamais une classe de PasDesArmes.
        Prefixes = { "tfa_", "m9k_", "arccw_", "arc9_", "cw_", "fas2_", "lp_fas_", "mg_", "csgo_" },   -- 1.15.0 : + lp_fas_ (armes de service FA:S)
        ArmesEnPlus = { weapon_crowbar = true, weapon_stunstick = true, fire_axe = true, weapon_lordi_sledgehammer = true },
        PasDesArmes = {
            lp_serflex = true, lp_megaphone = true, lp_radar = true, lp_herse = true, lp_belier = true, door_ram = true,
            fire_extinguisher = true, first_aid_kit = true, defibrillator = true, med_kit = true, weapon_medkit = true,
            admin_defib = true, analysis_notebook = true, realistic_hook = true, weapon_bugbait = true, lp_pipi = true,
            guitar_western = true, zgo2_multitool = true, zgo2_backpack = true, lp_deal_telephone = true,
            lp_depannage_outils = true, glide_instant_repair = true, weapon_keypadchecker = true, weaponchecker = true,
            lp_outil_staff = true,
        },
        -- armes lourdes (le reste est « arme légère ») : à compléter avec les classes TFA du serveur
        Lourdes = {
            weapon_ar2 = true, weapon_shotgun = true, weapon_crossbow = true, weapon_rpg = true,
            m9k_ak47 = true, m9k_m4a1 = true, m9k_m249lmg = true,
        },
    },

    ------------------------------------------------------------ cellules et écrou
    Prison = {
        PNJModele     = "models/player/mike/police_national_01.mdl",
        PNJDistance   = 150,   -- agent ↔ PNJ
        SuspectDistance = 260, -- suspect menotté ↔ PNJ (≈ 4 m)
        PlafondMin    = 10,    -- durée maximale en cellule (minutes) — 1.14.23 : 6 · 1.16.0 (08/12) : 10 (délits 1-3 min, crimes 4-8 min)
        CoefCellule   = 1,     -- 1.16.0 : PLUS UTILISÉ (minutes écrites directement dans sh_bareme.lua)
        PaiementDelai = 60,    -- (plus utilisé pour les amendes : prélevées d'office ; gardé pour d'autres demandes)
        MinutesPar100 = 1,     -- impayé : minutes de cellule par tranche de TrancheImpaye €
        TrancheImpaye = 200,   -- 1.14.11 : 100 → 200 € (impayé deux fois moins long)
        Sauvegarde    = 60,    -- temps restant écrit en base toutes les N secondes
    },

    ------------------------------------------------------------ cumul de plusieurs infractions (1.14.23)
    -- La plus lourde compte entière, chaque autre seulement pour cette part (cellule et points ; les amendes s'additionnent).
    Cumul = {
        Autres = 0.5,
    },

    ------------------------------------------------------------ amendes
    Amendes = {
        Coefficient = 1.0,     -- multiplie tout le barème (référence : revenu actif ≈ 3 000 €/h)
        Arrondi     = 10,      -- montants arrondis à 10 €
        PVDistance  = 200,     -- agent ↔ contrevenant pour un PV de rue
    },

    ------------------------------------------------------------ contraventions de stationnement (1.19.0, 19/12)
    -- Remplace la fourrière pour la police. Agent en service : G sur un véhicule garé et vide → « Verbaliser le véhicule »
    -- → motif du barème ci-dessous. Avis posé sur le véhicule (visible de tous) ; personne d'autre que la police ne peut
    -- y monter tant que la contravention n'est pas payée (fenêtre de paiement en essayant d'entrer : poche puis banque,
    -- tout ou rien, argent détruit). Véhicule personnel : contravention inscrite sur la fiche du propriétaire
    -- (rubrique Contraventions) et gardée en base : elle revient si le véhicule est rangé puis ressorti.
    -- Montants PROVISOIRES (référence : revenu actif ≈ 3 000 €/h), multipliés par Amendes.Coefficient.
    Stationnement = {
        Distance  = 250,       -- agent ↔ véhicule pour verbaliser ; joueur ↔ véhicule pour payer
        Affichage = 900,       -- distance d'affichage de l'avis sur le véhicule (client)
        Bareme = {
            { id = "stat_genant",    nom = "Stationnement gênant",                                   montant = 150 },
            { id = "stat_trottoir",  nom = "Stationnement sur trottoir ou passage piéton",           montant = 250 },
            { id = "stat_abandon",   nom = "Véhicule laissé à l'abandon",                            montant = 300 },
            { id = "stat_reserve",   nom = "Stationnement sur emplacement réservé (bus, livraison, services publics)", montant = 350 },
            { id = "stat_dangereux", nom = "Stationnement dangereux (carrefour, virage, voie de circulation)",          montant = 400 },
            { id = "stat_secours",   nom = "Stationnement devant un accès de secours ou de services d'urgence",        montant = 500 },
        },
    },

    ------------------------------------------------------------ permis
    Permis = {
        Points        = 12,
        DeDepart      = false, -- 23/10 : les NOUVEAUX personnages n'ont pas le permis (code + conduite, lp_autoecole) ;
                               -- les personnages qui ont déjà une ligne en base gardent leur permis
        GainHeures    = 2,     -- +1 point toutes les N heures de jeu sans infraction routière — 1.14.23 : 3 → 2
        RetraitMax    = 6,     -- points retirables à la main d'un coup (tablette)
        MaxParControle = 6,    -- 1.14.23 : 6 points retirés au plus en un seul PV / écrou, même avec plusieurs infractions
        Examen = {
            Prix     = 500,    -- payé au moniteur (transfert, pas de création d'argent)
            Distance = 200,
            DelaiApresSuspension = 1800, -- secondes réelles avant de pouvoir repasser l'examen
        },
        -- carte (objet) : donnée à tout personnage qui a un permis (valide ou suspendu)
        Objet          = "lp_permis_conduire",
        DureeAffichage = 8,                     -- secondes à l'écran de celui qui la regarde
        Autorite       = "Préfecture de police",
        -- 1.14.15 (15/11) : permis VALIDE obligatoire pour prendre ces métiers ; perdu en service (0 point) = retour
        -- au métier de base. Vide = désactivé. Le superadmin passe outre si PasserSuperadmin.
        -- 1.14.16 : DÉSACTIVÉ à la demande de l'utilisateur (« on ne met pas ça maintenant »). Pour l'activer :
        --   PourMetiers = { ["Police Nationale"] = true, ["Commissaire Police Nationale WL"] = true,
        --                   ["Opérateur du RAID"] = true, ["Chef du RAID WL"] = true },
        PourMetiers = {},
        PasserSuperadmin = true,
    },

    ------------------------------------------------------------ tablette
    Tablette = {
        RechercheMax = 12,
        AntecedentsMax = 30,
        EffectifsMax = 200,
    },

    ------------------------------------------------------------ heures de service (1.20.0, 19/12)
    -- Page « Heures de service » de la tablette, visible par l'état-major seulement : direction (commissaires,
    -- Chef du RAID) et staff (lp_police_gerer / superadmin). Comptage par jour en base (lp_police_service_jours).
    HeuresService = {
        Detail = 14,          -- jours affichés dans le détail d'un agent (7 à 31)
        RangMin = 10,         -- 1.20.2 : page visible à partir de ce rang (1.22.1 : 10 = Capitaine, police ou RAID ; 11 = Commandant ;
                              -- commissaires et Chef du RAID toujours). Rangs : voir LPPolice.Rang (sh_base.lua)
    },

    ------------------------------------------------------------ affectations (patrouilles)
    -- Officiers = rang hiérarchique ≥ RangOfficier (police : Lieutenant stagiaire et plus ; commissaires ; Chef du RAID).
    -- Les officiers en service affectent les agents ; sans officier en service, chacun choisit sa patrouille.
    -- corps = corps autorisés ; spe = spécialité exigée ; places = membres au plus ; operateur = reçoit les appels 17.
    -- 1.22.0 : Appels 17 : les agents affectés à TN750 les reçoivent et les attribuent ; si TN750 est vide, c'est le plus haut
    -- gradé de la Police nationale en service (tous ceux qui ont ce rang s'ils sont plusieurs).
    RangOfficier = 8,                      -- 1.22.1 : Lieutenant stagiaire
    -- Gestion des effectifs de la Police nationale (1.22.0, 29/12) :
    --   un officier donne (et retire) les grades jusqu'à UN GRADE SOUS LE SIEN ; il met à pied les mêmes agents.
    --   PromotionMax[grade de l'acteur] = exception : le Lieutenant stagiaire (8) ne donne que jusqu'à Brigadier-chef (5).
    --   MiseAPiedMax[grade de l'acteur] = durée maximale d'une mise à pied, en heures (les autres : toutes les durées).
    --   Commissaires : tout rang inférieur au leur.
    PromotionMax = { [8] = 5 },
    MiseAPiedMax = { [8] = 6 },
    -- à partir de ce grade, un policier gère toutes les spécialités police (affecter / retirer) et nomme leurs chefs
    GestionSpecialitesGrade = 10,          -- Capitaine
    -- 1.22.0 : blacklist du métier de policier (tablette → Effectifs → fiche de l'agent). Le personnage ne peut plus prendre
    -- les métiers de ces corps tant qu'elle n'est pas levée ; sa fiche (grade, temps) est conservée.
    Blacklist = {
        GradeMin = 11,                     -- police : Commandant et plus ; commissaires : toujours ; staff et Préfet aussi
        Corps = { police = true },         -- corps fermés au personnage blacklisté
    },
    Patrouilles = {
        { id = "TN750",        nom = "TN750",        type = "Opérateur", corps = { police = true, commissaire = true }, places = 2, operateur = true, couleur = { 91, 141, 239 } },
        { id = "TV_ALPHA",     nom = "TV ALPHA",     type = "Police secours", corps = { police = true, commissaire = true }, places = 4, couleur = { 169, 194, 246 } },
        { id = "TV_BRAVO",     nom = "TV BRAVO",     type = "Police secours", corps = { police = true, commissaire = true }, places = 4, couleur = { 169, 194, 246 } },
        { id = "TV_CHARLIE",   nom = "TV CHARLIE",   type = "Police secours", corps = { police = true, commissaire = true }, places = 4, couleur = { 169, 194, 246 } },
        { id = "TV_DELTA",     nom = "TV DELTA",     type = "Police secours", corps = { police = true, commissaire = true }, places = 4, couleur = { 169, 194, 246 } },
        { id = "TV_ECHO",      nom = "TV ECHO",      type = "Police secours", corps = { police = true, commissaire = true }, places = 4, couleur = { 169, 194, 246 } },
        { id = "TV_BAC_ALPHA", nom = "TV BAC ALPHA", type = "BAC", corps = { police = true }, spe = "bac", places = 4, couleur = { 180, 140, 240 } },
        { id = "TV_BAC_BRAVO", nom = "TV BAC BRAVO", type = "BAC", corps = { police = true }, spe = "bac", places = 4, couleur = { 180, 140, 240 } },
        { id = "TV_BAC_CHARLIE", nom = "TV BAC CHARLIE", type = "BAC", corps = { police = true }, spe = "bac", places = 4, couleur = { 180, 140, 240 } },
        { id = "TV_CMP_ALPHA", nom = "TV CMP ALPHA", type = "CMP", corps = { police = true }, spe = "cmp", places = 2, couleur = { 227, 182, 92 } },
        { id = "TV_CMP_BRAVO", nom = "TV CMP BRAVO", type = "CMP", corps = { police = true }, spe = "cmp", places = 2, couleur = { 227, 182, 92 } },
        { id = "PJ_1",         nom = "PJ 1",         type = "PJ",  corps = { police = true }, spe = "pj",  places = 4, couleur = { 226, 110, 110 } },   -- 1.18.0
        { id = "PJ_2",         nom = "PJ 2",         type = "PJ",  corps = { police = true }, spe = "pj",  places = 4, couleur = { 226, 110, 110 } },
        { id = "RAID_1",       nom = "RAID 1",       type = "RAID", corps = { raid = true }, places = 8, couleur = { 229, 231, 235 } },
        { id = "RAID_2",       nom = "RAID 2",       type = "RAID", corps = { raid = true }, places = 8, couleur = { 229, 231, 235 } },
    },

    ------------------------------------------------------------ Police judiciaire (1.18.0, 16/12)
    -- Spécialité « pj » (Specialites ci-dessus). Page « Enquêtes » de la tablette : officiers PN (Lieutenant stagiaire et plus,
    -- commissaires) et tous les PJ (1.18.1 ; 1.18.0 : Chef PJ seulement). Écrou : quand au moins un PJ est en service, seuls les PJ écrouent (décision
    -- du 16/12, sans exception ni délai) ; les autres agents envoient une demande de présentation à l'OPJ.
    PJ = {
        EcrouReserve = true,                   -- false = écrou de nouveau ouvert à tous les agents
        PresentationDelai = 45,                -- secondes entre deux demandes de présentation d'un même agent
        Logo = "lp_police/pj_logo.png",        -- logo affiché en tête de la page Enquêtes
        Types = { "Vol", "Cambriolage", "Braquage", "Trafic de stupéfiants", "Homicide", "Agression", "Vol de véhicule", "Escroquerie", "Autre" },
        Statuts = {
            { nom = "Ouvert",   fond = { 34, 56, 95 },  texte = { 169, 194, 246 } },
            { nom = "En cours", fond = { 74, 58, 34 },  texte = { 235, 196, 138 } },
            { nom = "Transmis", fond = { 31, 58, 44 },  texte = { 143, 214, 168 } },
            { nom = "Classé",   fond = { 42, 53, 80 },  texte = { 152, 163, 184 } },
        },
        Roles = { "Suspect", "Témoin", "Victime", "Mis en cause" },
        -- entrées du dossier : 1 note d'enquête, 2 procès-verbal d'audition, 3 événement (écrit par le serveur)
        Max = { Titre = 80, Resume = 1200, Note = 1500, Nom = 64, Precision = 160, Legende = 120, Enqueteurs = 200 },
        Liste = 60,                            -- dossiers affichés dans la liste
        Entrees = 80,                          -- entrées (notes, PV) affichées dans un dossier
        Personnes = 24,                        -- personnes liées au plus par dossier
        Photos = {
            Max = 12,                          -- photos par dossier
            Largeur = 960, Hauteur = 540,      -- taille de la photo (pixels)
            Qualite = 70,                      -- qualité JPEG (1-100)
            TailleMax = 262144,                -- octets au plus par photo (256 Ko)
            Morceau = 16000,                   -- octets par message réseau (envoi et téléchargement)
            Delai = 10,                        -- secondes entre deux photos d'un même agent
            Dossier = "lp_police/photos",      -- data/<Dossier>/ sur le serveur ; cache client : data/lp_police/photos_cache/
        },
    },

    ------------------------------------------------------------ FPR (fichier des personnes recherchées)
    -- Lecture et écriture pour tous les agents (décision du 17/10). Lever une fiche : son auteur ou un officier.
    FPR = {
        Niveaux = {
            { nom = "Recherché",   fond = { 74, 58, 34 }, texte = { 235, 196, 138 } },
            { nom = "Dangereux",   fond = { 90, 42, 46 }, texte = { 243, 163, 166 } },
            { nom = "Disparition", fond = { 34, 56, 95 }, texte = { 169, 194, 246 } },
        },
        Max = { Nom = 64, Motif = 120, Conduite = 200, Signalement = 600, Vehicules = 160, Note = 250 },
        EntreDeux = 10,        -- secondes entre deux fiches émises par un agent
        Liste = 60,            -- fiches affichées dans la liste
        Historique = 40,       -- lignes d'historique affichées
        ConsultationTrace = 600, -- une consultation n'est tracée qu'une fois par agent et par fiche toutes les N secondes
    },

    ------------------------------------------------------------ situation (carte des effectifs en direct)
    Situation = {
        Texture = "lp_hud/carte_paris.jpg",   -- même image que la mini-carte (pack Workshop « Liberty Paris - Polices »)
        Mins = Vector(-16129, -16767, 0),      -- zone couverte par l'image (capture 16 × 16 tuiles de 2048 unités)
        Maxs = Vector(16639, 16001, 0),
        Intervalle = 0.5,                      -- secondes entre deux envois de positions (seulement aux agents qui regardent la carte).
                                               -- Les agents visibles par le client sont dessinés à leur vraie position à chaque image ;
                                               -- les autres sont interpolés entre deux envois.
    },

    -- Bouton panique : l'agent maintient la touche (ou menu C / tablette) → alerte sonore et visuelle
    -- chez tous les agents en service, avec la DERNIÈRE POSITION connue (celle du déclenchement, fixe).
    Panique = {
        Duree = 120,                           -- secondes d'alerte (repère fixe au point de déclenchement)
        Delai = 60,                            -- secondes minimum entre deux déclenchements d'un même agent
        Maintien = 0.8,                        -- secondes à maintenir la touche (évite les appuis accidentels)
        ToucheDefaut = "END",                  -- touche « Fin » ; chaque agent peut la changer : lp_police_panique_touche <touche>
        Son = "libertyparis/police/panique.wav",   -- son fourni (19/10), joué chez les agents
        SonSecours = "ambient/alarms/klaxon1.wav", -- si le fichier manque chez le joueur
        Arrivee = 400,                         -- unités : à moins de cette distance, le repère disparaît (pas de logo sur le joueur)
        -- /me automatique au déclenchement (décision du 23/10) : les joueurs proches (agresseurs compris) le voient,
        -- comme un /me tapé par l'agent (même portée : meDistance de DarkRP, sauf MeDistance ci-dessous). "" = désactivé.
        Me = "appuie sur le bouton d'alerte de sa radio.",
        MeDistance = nil,
    },

    -- Radio police (maison) : fréquences en dixièmes de MHz (1100 = 110.0).
    -- Toute fréquence de la bande est libre pour les agents (canaux tactiques) ; les canaux
    -- listés ici ont un nom et, au besoin, un accès réservé (corps, spécialité, officiers).
    -- Les officiers (rang ≥ RangOfficier) et la direction accèdent à tous les canaux.
    Radio = {
        Min = 1000, Max = 1999,                -- bande police : 100.0 → 199.9 MHz
        Defaut = 1100,                         -- fréquence à la prise de service
        Canaux = {
            { f = 1100, nom = "Générale" },
            { f = 1105, nom = "TN750 · Opérations" },
            { f = 1110, nom = "BAC", spe = "bac" },
            { f = 1115, nom = "PJ", spe = "pj" },                 -- 1.18.0
            { f = 1125, nom = "CMP", spe = "cmp" },
            { f = 1130, nom = "RAID", corps = { raid = true } },
            { f = 1150, nom = "Officiers", officier = true },
        },
        EmissionMax = 45,                      -- secondes : une émission plus longue est coupée (touche restée bloquée)
        -- bip fourni (19/10) : joué seulement en fin d'émission (quand on lâche la touche), chez celui
        -- qui parlait et chez tous ceux qui sont sur la fréquence
        Bip = "libertyparis/police/radio_bip.wav",
        BipSecours = { "npc/metropolice/vo/on1.wav", "npc/metropolice/vo/off1.wav" },   -- si le fichier manque chez le joueur
        -- 1.14.22 : effet par le module serveur « eightbit » v2 (garrysmod/lua/bin/gmsv_eightbit_linux.dll, gm_8bit + ajout
        -- Liberty Paris). L'effet n'est entendu QUE par la radio : un auditeur loin sur la fréquence reçoit la voix avec
        -- l'effet ; les joueurs à côté de l'émetteur (radio ou pas) l'entendent normalement, en 3D, comme en jeu.
        -- Module indisponible ou envoi séparé impossible : la radio diffuse la voix d'origine.
        Module = {
            Actif       = true,
            CoupeGraves = 450,     -- Hz (50-2000) : plus haut = voix plus « fine »
            CoupeAigus  = 2900,    -- Hz (800-11000) : plus bas = voix plus étouffée
            Saturation  = 2.2,     -- 1 = aucune, 10 = très saturée
            Souffle     = 0.006,   -- 0 = aucun, 0,1 = très fort
            Gain        = 1.15,    -- volume de sortie (0,1-3)
            -- en dessous de cette distance (u), on entend l'émetteur « en vrai » (voix normale) et pas par la radio.
            -- nil = 95 % de la distance de voix DarkRP (GAMEMODE.Config.voiceDistance), 550 u si elle n'existe pas.
            DistanceDirecte = nil,
        },
    },

    ------------------------------------------------------------ dotation (armes de service, v1.6)
    -- Données à chaque apparition et à chaque changement de grade / spécialité, selon le corps et le grade
    -- (numéro dans Grades : police 1 PA · 2 GPX stagiaire · 3 GPX · 4 Brigadier · 5 Brigadier-chef · 6 Major ·
    --  7 Major RULP · 8 Lt stagiaire · 9 Lieutenant · 10 Capitaine · 11 Commandant · 12 Cdt divisionnaire).
    -- 1.22.0 (29/12) : armes longues (MP5), LBD 40 et lanceur lacrymogène à partir de Brigadier (4), à l'armurerie, pour tous
    -- (plus d'exception par spécialité). Le fusil à pompe reste à partir de Capitaine.
    -- 1.22.1 : la bombe lacrymogène, donnée avant à partir de Sous-brigadier (6 h de service), l'est à partir de Gardien de la paix (6 h).
    -- gradeMax : l'arme n'est plus donnée au-dessus de ce grade.
    -- gradeAvecSpe remplace le seuil de Police secours si l'agent a une spécialité.
    -- armurerie = true (v1.12, 05/11) : arme débloquée par le grade mais PAS donnée à l'apparition :
    -- l'agent va la chercher à l'armurerie du commissariat (bouton Prendre / Rendre). À la promotion qui la
    -- débloque, un message le prévient.
    -- Armes de service : ni rangeables dans le sac, ni dans le sac de mort, ni lâchables (/drop) ; retirées
    -- quand on quitte le métier, le grade ou la spécialité. (Braquage : voir lp_reddition 1.2.0, arme « saisie ».)
    -- choix = "nom" (v1.13.1, 13/11) : armes d'armurerie du même groupe = une seule à la fois (UMP / MP5 / M590) ; pour changer,
    -- rendre la première à l'armurerie.
    Dotation = {
        Corps = {
            police = {
                { arme = "swep_spray",            grade = 3, gradeAvecSpe = 1 },   -- Gardien de la paix en Police secours, tout grade en spécialité
                { arme = "lp_fas_p226_police",    grade = 1 },   -- tous les grades (1.15.0 : SIG P226 FA:S, ex-M9)
                { arme = "lp_fas_mp5sd6_police",  grade = 4, armurerie = true, choix = "longue" },   -- 1.22.0 : à partir de Brigadier, à l'armurerie
                { arme = "lp_fas_mp5a5_police",   grade = 4, armurerie = true, choix = "longue" },   -- à partir de Brigadier : MP5SD6 OU MP5A5
                { arme = "lp_fas_rem870_police",  grade = 10, armurerie = true, choix = "longue" },  -- à partir de Capitaine : MP5SD6, MP5A5 OU Remington 870
                { arme = "lp_lbd",                grade = 4, armurerie = true },   -- 1.22.0 : LBD 40 à partir de Brigadier, à l'armurerie
                { arme = "tfa_tear_launcher",     grade = 4, armurerie = true },   -- 1.22.0 : lanceur lacrymogène à partir de Brigadier, à l'armurerie (avant : spécialité CRS)
                { arme = "nc_taser_x26",          grade = 1, secours = "lp_taser" },   -- 1.21.1 (26/12) : nouveau taser X26 (addon nc_taser_x26) à la place de lp_taser (lp_outils) ; secours = donné si le nouveau n'est pas installé
                { arme = "lp_megaphone",          grade = 8 },   -- mégaphone (addon lp_outils) : à partir de Lieutenant stagiaire
                { arme = "lp_herse",              grade = 1 },   -- herse (stop stick), décision du 23/10
                { arme = "lp_belier",             grade = 1 },   -- bélier maison : tous les grades (décision du 23/10)
                { arme = "lp_radar",              grade = 1 },   -- jumelles radar (28/10)
                { arme = "bandage",               grade = 1 },   -- bandage (Advanced Medic Mod), 03/11 : tous les policiers
                { arme = "nightstick",            grade = 1 },   -- matraque (Workshop), 17/11 : tous les grades
            },
            commissaire = {                                       -- au-dessus de Commandant
                { arme = "swep_spray",            grade = 1 },
                { arme = "lp_fas_p226_police",    grade = 1 },
                { arme = "lp_fas_mp5sd6_police",  grade = 1, armurerie = true, choix = "longue" },   -- comme un Capitaine : MP5SD6, MP5A5 OU Remington 870
                { arme = "lp_fas_mp5a5_police",   grade = 1, armurerie = true, choix = "longue" },
                { arme = "lp_fas_rem870_police",  grade = 1, armurerie = true, choix = "longue" },
                { arme = "lp_lbd",                grade = 1, armurerie = true },   -- 1.21.0 : LBD 40
                { arme = "tfa_tear_launcher",     grade = 1, armurerie = true },   -- 1.22.0 : lanceur lacrymogène
                { arme = "nc_taser_x26",          grade = 1, secours = "lp_taser" },
                { arme = "lp_megaphone",          grade = 1 },
                { arme = "lp_herse",              grade = 1 },
                { arme = "lp_belier",             grade = 1 },   -- bélier maison (remplace door_ram, 23/10)
                { arme = "lp_radar",              grade = 1 },   -- jumelles radar (28/10)
                { arme = "bandage",               grade = 1 },   -- bandage (03/11)
                { arme = "nightstick",            grade = 1 },   -- matraque (17/11)
            },
            raid = {                                              -- opérateurs et Chef du RAID
                { arme = "lp_fas_glock20_police", grade = 1 },   -- arme de poing (1.15.0 : Glock 20 FA:S, ex-Glock P80)
                { arme = "heavy_shield",          grade = 1 },   -- bouclier balistique (noir, lp_boucliers)
                { arme = "deployable_shield",     grade = 1 },   -- bouclier déployable
                { arme = "realistic_hook",        grade = 1 },   -- grappin (addon GModStore « Hat's Hook », traduit : sh_grappin.lua)
                { arme = "nc_taser_x26",          grade = 1, secours = "lp_taser" },
                { arme = "lp_megaphone",          grade = 1 },
                { arme = "lp_herse",              grade = 1 },
                { arme = "lp_belier",             grade = 1 },
                { arme = "bandage",               grade = 1 },   -- bandage (03/11)
            },
        },
        Specialites = {
            bac = { "heavy_shield", "swep_spray" },               -- 1.22.0 : le LBD suit le grade (Brigadier), plus la spécialité
        },
        -- munitions par arme (en balles) : Depart = réserve donnée avec l'arme (chargeur déjà plein en plus),
        -- Nom = nom affiché dans l'armurerie (toutes ces munitions y sont proposées, en quantité libre ;
        -- Max n'est plus utilisé depuis la v1.6.3)
        Munitions = {
            -- 1.15.0 (08/12) : armes FA:S ; munitions ramenées aux types du F4 par lp_armes 1.1.0 (pistol, smg1, buckshot)
            lp_fas_p226_police    = { Depart = 26, Max = 52,  Nom = "Munitions de pistolet" },  -- chargeur 13
            lp_fas_mp5sd6_police  = { Depart = 60, Max = 120, Nom = "Munitions de PM" },        -- chargeur 30 (même type que le MP5A5 : une seule ligne)
            lp_fas_mp5a5_police   = { Depart = 60, Max = 120, Nom = "Munitions de PM" },        -- chargeur 30
            lp_fas_rem870_police  = { Depart = 16, Max = 32,  Nom = "Calibre 12" },             -- 8 cartouches
            tfa_tear_launcher     = { Depart = 2,  Max = 4,   Nom = "Grenade lacrymogène" },
            nc_taser_x26          = { Depart = 3,  Max = 12,  Nom = "Cartouche de taser" },   -- 1.21.1 : nouveau taser ; réserve donnée seulement si l'arme a un type de munition
            lp_taser              = { Depart = 3,  Max = 12,  Nom = "Cartouche de taser" },   -- ancien taser (secours) : 1 dans le taser
            lp_lbd                = { Depart = 5,  Max = 6,   Nom = "Balle de défense 40 mm" },   -- 1.21.0 : 1 dans le canon ; plafond en poche géré par lp_lbd (MaxReserve)
        },
        Armurerie = {
            -- v1.12 (05/11) : l'armurerie du commissariat est un PNJ policier (armurier).
            -- v1.14.3 (13/11) : l'arsenal du RAID est aussi un PNJ, en tenue du RAID.
            -- Modele : modèle de joueur (PNJ debout) ou d'objet ; ModeleRaid : arsenal du RAID.
            -- ModeleRaid = "auto" : modèle du métier DarkRP « Opérateur du RAID » (jobs.lua), sinon vestiaire RAID de lp_tenues ;
            -- ou un chemin précis, ex. "models/…/raid_01.mdl". Modèle introuvable → caisse de munitions.
            Modele     = "models/player/mike/police_national_01.mdl",
            ModeleRaid = "auto",
            Distance   = 120,
        },
        -- gilet de service (kevlar = armure) : donné à l'apparition et à la prise de service, rechargé à
        -- l'armurerie / l'arsenal jusqu'à ce maximum (jamais au-delà : recharger deux fois ne cumule rien).
        -- police : une valeur par numéro de grade (PA → Commandant divisionnaire) ; commissaire, raid : tous grades.
        -- 1.22.1 : 12 grades. PA 15, GPX stagiaire 20, GPX 25, Brigadier 40, Brigadier-chef 45, Major 55, Major RULP 60,
        -- Lt stagiaire 65, Lieutenant 75, Capitaine 85, Commandant 95, Commandant divisionnaire 100.
        Gilet = {
            police      = { 15, 20, 25, 40, 45, 55, 60, 65, 75, 85, 95, 100 },
            commissaire = 100,
            raid        = 100,                                    -- opérateurs et Chef du RAID
            Delai       = 10,                                     -- secondes minimum entre deux recharges
        },
        -- arsenal du RAID (lp_police_arsenal_poser) : réservé à ces corps ; munitions de TOUTES les armes
        -- portées (sauf grenades et lanceurs : chargeur de 2 coups minimum, et types exclus ci-dessous ;
        -- une arme listée dans Munitions ci-dessus est toujours proposée, ex. le taser à 1 cartouche),
        -- objets à prendre (quantité maximale portée), et recharge du gilet.
        Arsenal = {
            Corps = { raid = true },
            Objets = {
                { arme = "tfa_csgo_flash", nom = "Grenade aveuglante", max = 3 },
            },
            -- armes à prendre (et rendre) à l'arsenal : armes ordinaires (lâchables, rangeables dans le sac,
            -- tombent à la mort). Une de chaque modèle par vie : pour en reprendre une, la rendre ou mourir.
            -- spes / chef : réservées à ces spécialités et/ou au Chef du RAID ; chargeurs : réserve donnée en plus.
            Armes = {
                -- 1.15.0 (08/12) : armes FA:S 2.0 (ex-AR-15, G36c, KSG, M107, HK417) + FAMAS, SG 552, SG 550
                { arme = "fas2_m4a1",   chargeurs = 3 },
                { arme = "fas2_g36c",   chargeurs = 3 },
                { arme = "fas2_famas",  chargeurs = 3 },   -- nouvelle
                { arme = "fas2_sg552",  chargeurs = 3 },   -- nouvelle
                { arme = "fas2_m3s90",  chargeurs = 3 },
                { arme = "fas2_m82",    chargeurs = 2, spes = { thp = true }, chef = true },
                { arme = "fas2_sr25",   chargeurs = 3, spes = { thp = true }, chef = true },
                { arme = "fas2_sg550",  chargeurs = 3, spes = { thp = true }, chef = true },   -- nouvelle (tireur de précision)
            },
            MunitionsExclues = { "grenade", "rpg", "slam", "flash", "smoke", "frag", "nade", "molotov", "c4", "hatshook" },  -- hatshook : grappin
        },
    },

    -- permission ULX (ou superadmin) pour poser le PNJ, les cellules, fixer un grade (dont Commissaire divisionnaire)
    AccesStaff = "lp_police_gerer",

    ------------------------------------------------------------ plan Vigipirate (1.13.0, page « Vigipirate » de la tablette)
    Vigipirate = {
        Corps    = { commissaire = true, raid = true },   -- qui peut déclencher / lever (en service)
        Duree    = 900,          -- secondes (15 min)
        Delai    = 1800,         -- entre la fin d'un plan et le suivant (anti-abus)
        Rappel   = 180,          -- rappel dans le chat toutes les N secondes
        Volume   = 0.9,          -- volume de la sirène + annonce (chaque joueur : lp_vigipirate_volume)
        Sons = { Debut = "sound/lp_vigipirate/annonce_debut.mp3", Fin = "sound/lp_vigipirate/annonce_fin.mp3" },
        Consignes = {            -- rappelées à l'écran et dans le chat
            "Contrôles d'identité et fouilles aléatoires autorisés",
            "Signalez tout colis ou comportement suspect au 17",
        },
    },
}

