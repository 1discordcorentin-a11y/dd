-- oink.industries
-- lua source: addons/lp_fabrication/lua/lp_fabrication/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_fabrication : réglages. TOUS LES CHIFFRES SONT PROVISOIRES (rendement de la mine et du bois pas encore mesuré en jeu).
---------------------------------------------------------------------------]]
LPFab.Config = {
    ---------------------------------------------------------------- établi (F4 > Entités)
    Etabli = {
        Classe   = "lp_etabli_armes",
        Nom      = "Établi d'armurier",
        Prix     = 2000,
        Max      = 1,                 -- par joueur
        Commande = "acheteretabli",
        Categorie = "Fabrication",    -- jamais « Other »
        Modele   = "models/lp_fabrication/etabli.mdl",                    -- pack « Liberty Paris - Fabrication » (Workshop)
        ModeleSecours = "models/props_wasteland/controlroom_desk001b.mdl", -- tant que le pack n'est pas sur le serveur
        Sante    = 400,               -- points de vie de l'établi (0 = indestructible)
        Distance = 130,               -- distance maximale pour s'en servir
        -- repère du modèle en jeu (0.1.8, mesuré sur le modèle compilé) : long côté sur X (84 u), panneau d'outils côté +Y,
        -- le joueur se tient côté -Y, plateau à z = 30,8.
        PosArme  = Vector(0, -4, 32), AngArme = Angle(0, 0, 90),
        PosPlanches = Vector(0, -46, 14),     -- où ressortent les planches retirées (devant l'établi)
    },

    ---------------------------------------------------------------- matériaux
    -- id = nom du minerai dans Mining, ou "bois" pour les planches du bûcheron.
    -- max = quantité que l'établi peut garder.
    Matieres = {
        -- 0.1.19 : maxima relevés avec les coûts (avant : 60 / 600 / 600 / 60). Si un maximum est plus petit que ce que
        -- demande la recette la plus chère, il est relevé tout seul au chargement (sh_fabrication.lua).
        { id = "bois",  nom = "Planches",     max = 160,  couleur = { 196, 148, 92 } },
        { id = "Stone", nom = "Pierre",       max = 800,  couleur = { 150, 156, 165 } },
        { id = "Iron",  nom = "Fer",          max = 1600, couleur = { 111, 168, 255 } },
        { id = "Rare",  nom = "Minerai rare", court = "Rare", max = 60,   couleur = { 216, 178, 110 } },
    },
    Planche       = "realistic_woodcutter_plank",   -- entité « planche » du bûcheron
    RayonPlanches = 120,                             -- planches ramassées autour de l'établi
    RetraitBoisMax = 6,                              -- planches rendues par clic (objets physiques)

    ---------------------------------------------------------------- recettes
    -- Coût DE BASE et durée d'établi par famille. Le coût réel = base × multiplicateur de l'arme × Rythme (plus bas).
    -- 0.1.19 (29/12) : avec Rythme = 5, pour un mineur aux compétences au maximum (calcul, pas mesuré) :
    -- pompe ≈ 15 à 25 min, fusil d'assaut ≈ 30 à 45 min (AK-47 ≈ 30 min), précision ≈ 40 min à 1 h, Barrett ≈ 1 h 50.
    Familles = {
        pompe     = { nom = "Fusils à pompe",   duree = 45,  cout = { bois = 6,  Stone = 30,  Iron = 40 } },
        fusils    = { nom = "Fusils d'assaut",  duree = 90,  cout = { bois = 10, Stone = 50,  Iron = 90 } },
        precision = { nom = "Précision",        duree = 150, cout = { bois = 14, Stone = 70,  Iron = 140, Rare = 4 } },
    },
    OrdreFamilles = { "pompe", "fusils", "precision" },
    -- { classe, nom, famille [, multiplicateur de coût et de durée] }
    Armes = {
        { "fas2_toz34",  "TOZ-34",        "pompe", 0.8 },
        { "fas2_rem870", "Remington 870", "pompe" },
        { "fas2_ks23",   "KS-23",         "pompe", 1.3 },
        { "fas2_ak47",   "AK-47",         "fusils", 0.9 },
        { "fas2_sks",    "SKS",           "fusils", 0.9 },
        { "fas2_ak74",   "AK-74",         "fusils" },
        { "fas2_rk95",   "Sako RK-95",    "fusils" },
        { "fas2_ak12",   "AK-12",         "fusils", 1.1 },
        { "fas2_galil",  "Galil",         "fusils", 1.1 },
        { "fas2_an94",   "AN-94",         "fusils", 1.2 },
        { "fas2_rpk",    "RPK-47",        "fusils", 1.3 },
        { "fas2_g3",     "G3A3",          "fusils", 1.3 },
        { "fas2_m14",    "M14",           "precision", 0.8 },
        { "fas2_m24",    "M24",           "precision" },
        { "fas2_m21",    "M21",           "precision", 1.15 },
        { "fas2_m82",    "Barrett M82",   "precision", 2.2 },
    },
    -- 0.1.14 (24/12, 23 h 35) : PLANS D'ARMES. Avant de fabriquer une arme, il faut en acheter le plan, une fois, à l'établi.
    -- Le plan est acquis pour le personnage (table lp_fab_plans).
    -- 0.1.15 (25/12, validé par Nika) : un plan vaut plusieurs armes à l'ancien prix du vendeur, puisqu'il s'achète une fois.
    -- Repère : pompe 3 à 5 h de jeu, fusil d'assaut 6 à 10 h, précision 10 à 15 h, Barrett une quarantaine d'heures.
    -- (0.1.14 : anciens prix du vendeur, de 4 500 à 40 000.)
    Plans = {
        Actif  = true,
        Defaut = 40000,         -- prix d'une arme absente de la liste
        Prix = {
            fas2_toz34 = 15000, fas2_rem870 = 20000, fas2_ks23 = 28000,
            fas2_ak47 = 35000,  fas2_sks = 35000,    fas2_ak74 = 40000, fas2_rk95 = 40000, fas2_ak12 = 45000,
            fas2_galil = 45000, fas2_an94 = 50000,   fas2_rpk = 55000,  fas2_g3 = 60000,
            fas2_m14 = 60000,   fas2_m24 = 75000,    fas2_m21 = 90000,  fas2_m82 = 250000,
        },
    },
    -- Rythme multiplie TOUS les coûts (0.5 = deux fois plus rapide à farmer, 2 = deux fois plus long).
    -- 0.1.19 (29/12, 21 h 21) : « un joueur craft les armes à fond et les revend pas cher, genre 7 000 € l'AK-47, et tout le
    -- monde se balade avec une AK-47 ; je veux qu'une AK-47 prenne 30 minutes ». Choix de Nika : le temps est mis dans la
    -- récolte (5 fois plus de minerais et de bois), l'établi reste rapide, toutes les armes suivent, pas de limite par joueur.
    -- Avant : 1.0. AK-47 : 45 pierres, 81 fers, 9 planches → 225 pierres, 405 fers, 45 planches.
    -- Aux prix de rachat des PNJ (plus bas), les matériaux d'une AK-47 valent 6 210 € depuis la 0.1.21 (18 090 € en 0.1.19,
    -- 3 618 € avant) : en dessous de ce prix, celui qui la fabrique gagnerait plus à vendre ses minerais et ses planches.
    Rythme = 5.0,
    -- RythmeBois : même chose pour les planches seulement, si le bois se révèle trop long ou trop court par rapport aux
    -- minerais (son rendement réel n'est pas mesuré). nil = comme Rythme. Exemple : 3 → AK-47 à 27 planches.
    RythmeBois = nil,

    ---------------------------------------------------------------- liaison avec les deux addons de récolte
    Recolte = {
        Francais        = true,    -- langue des deux addons
        MineToutLeMonde = true,    -- tout le monde peut miner (sinon : métiers de la config de Mining)
        BoisToutLeMonde = true,    -- tout le monde peut couper du bois
        CommandeMining  = false,   -- !mining (menu ouvert de n'importe où) : coupée
        MinageAFK       = false,   -- invincibilité et arrestation impossible des mineurs AFK : coupées
        MarteauParRang  = false,   -- marteau-piqueur offert selon le rang ULX : coupé
        -- 0.1.18 (28/12, 18 h 38) : « enlève-moi le marteau-piqueur pour le farm d'armes ». false = retiré du serveur : plus donné
        -- au niveau 10 de mineur, plus vendu au F4, plus fabricable, impossible à ramasser, et retiré aux joueurs qui en ont
        -- encore un. On mine à la pioche. true = comme avant (cadence et refroidissement ci-dessous).
        MarteauPiqueur  = false,
        CraftMining     = false,   -- recettes d'origine de Mining (armes CS:S) : retirées
        DistancePNJ     = 250,     -- vendre / donner des minerais : seulement à cette distance du PNJ de la mine
        MineraisParPersonnage = true,
        PlanchesAuCoffre = true,   -- planches admises dans le coffre des véhicules (lp_inventaire)
        CamionBois      = false,
        -- 0.1.9 : le bois posé au clic apparaissait dans les joueurs et les blessait ou les tuait.
        -- 0.1.14 (24/12, 23 h 33) : « avec les boosts de stat et les améliorations de compétence on arrive à faire des AK
        -- en 15 minutes ». Dans Mining, un mineur au maximum sortait 9 à 10 minerais par coup, un coup par seconde, réussi
        -- 9 fois sur 10 : environ 50 fois le débit d'un débutant (1 minerai, 2,5 s, 4 coups réussis sur 10).
        -- Nouvelles valeurs : au maximum, environ 2,3 fois le débit d'un débutant. Les niveaux déjà achetés restent, leur
        -- effet suit ces tables. Mettre CompetencesBornees = false pour revenir aux valeurs de l'addon (au redémarrage).
        CompetencesBornees = true,
        Competences = {
            Extraction = { [0] = { 1, 1 }, [1] = { 1, 2 } },                    -- minerais par coup réussi (2 niveaux au lieu de 6)
            -- 0.1.16 (26/12) : retour des joueurs « le farm des minerais est trop long » (avant le 24/12 : trop facile).
            -- Débit calculé : débutant 9,7 → 13,9 minerais/min ; au maximum 22,7 → 35,1 (toujours ≈ 2,5 fois le débutant).
            -- Avant (0.1.14) : Speed 2.5 → 2.0 ; Chance 40 → 50.
            Speed      = { [0] = 2.4, 2.28, 2.16, 2.04, 1.92, 1.8 },            -- secondes entre deux coups
            Chance     = { [0] = 55, 58, 61, 64, 67, 70 },                      -- % de coups réussis
            Capacity   = { [0] = 200, 250, 300, 350, 400, 450, 500, 550, 600, 650, 700 },   -- taille du sac
            Payout     = { [0] = 0, 4, 8, 12, 16, 20 },                         -- % en plus à la vente
        },
        PiocheOrDiamant  = 1,       -- multiplicateur de récolte des pioches or (niveau 20) et diamant (niveau 50) : 1 = décoratives
        MarteauCadence   = 1.8,     -- secondes entre deux coups de marteau-piqueur (l'addon : 1 s, sans tenir compte de la vitesse) ; 0.1.16 : 2.0 → 1.8, comme la meilleure pioche
        -- 0.1.17 : le marteau-piqueur refroidit aussi quand il est rangé (l'addon : seulement en main).
        -- 1 = à la même vitesse qu'en main sans creuser ; 0.5 = deux fois moins vite ; 0 = comme l'addon (pas rangé).
        MarteauFroidRange = 1,
        BonusRetires     = { "bonus_money", "bonus_skill_point" },   -- bonus au hasard supprimés : 5 000 € et point de compétence
        XPRangs          = false,   -- false : plus d'XP multipliée pour les rangs staff (l'addon : superadmin × 3, admin × 2)
        -- 0.1.11 : prix de rachat (par unité). Avant : pierre 4,50 / fer 6,25 / rare 23,40 ; planche 8 / bûche fendue 6.
        -- variation : écart maximal autour du prix de base (0,30 = ± 30 %). Mining fait bouger ses prix au hasard toutes les
        -- 5 minutes sans jamais revenir vers la base : sans borne, un prix pouvait dériver jusqu'à 500 €.
        -- 0.1.12 : bois relevé une seconde fois (planche 12 → 17, bûche fendue 9 → 12) pour viser l'échelle validée le 07/11
        -- (travail légal ≈ 4 000 €/h). Estimation d'après l'addon : 1 arbre = 3 bûches = 12 planches, environ 20 arbres/h.
        -- Minerais laissés : un débutant (1 minerai par coup, un coup toutes les 2,5 s) dépasse déjà cette échelle.
        -- 0.1.13 (24/12, 22 h 56) : « remonte significativement les prix, c'est trop trop bas » (retour de Nika après essai) :
        -- tout est multiplié par 3 environ. Avant : pierre 6,5 / fer 9 / rare 34 / planche 17 / bûche fendue 12.
        -- 0.1.21 (30/12, 0 h 09) : « en mineur je veux qu'on gagne pas beaucoup ». Calcul avec les prix du 24/12 : un débutant
        -- gagnait 17 000 à 23 000 €/h, un mineur au maximum 50 000 à 70 000 €/h. Choix de Nika : environ 15 000 €/h au
        -- maximum → minerais divisés par 4 (avant : pierre 20, fer 28, rare 100). Bois inchangé, pas de limite d'armes.
        -- Calcul : débutant 4 200 à 5 800 €/h ; au maximum (bonus de vente + 20 %) 12 600 à 17 700 €/h.
        PrixVente       = { Stone = 5, Iron = 7, Rare = 25, planche = 50, buche = 35, variation = 0.30 },
        -- 0.1.10 : textes du PNJ du bois (réglages de l'addon, remplacés au démarrage)
        TextesBois      = { NamePnjSeller = "Marchand de bois", TextTopAxe = "Hache de bûcheron" },
        -- 0.1.20 : à chaque apparition, départ et changement de métier d'un joueur, le bûcheron parcourait toutes les entités
        -- de la carte pour supprimer son bois : 30 à 125 ms de gel du serveur à chaque fois (mesure du 29/12). true = même
        -- ménage, mais seulement parmi le bois (sv_bois.lua). false = fonctions de l'addon laissées telles quelles.
        MenageBoisLeger = true,
        BoisSansDegats  = true,    -- bûches, planches et arbres du bûcheron : plus aucun dégât d'écrasement aux joueurs
        DepotBoisSur    = true,    -- le bois se pose devant un obstacle ou un joueur, jamais dedans ; clic ignoré si le bois n'est pas en main
        -- 0.1.3 : métier créé par Mining (« Mine Worker », en anglais) renommé sans toucher à son fichier. false = laissé tel quel.
        MetierMineur    = { nom = "Mineur", description = "Tu extrais la pierre, le fer et les minerais rares à la mine.\nVends ta récolte au PNJ de la mine, ou garde-la pour fabriquer des armes à l'établi." },
        -- 0.1.6 : noms français des outils et des objets des deux addons (sélecteur d'armes, sac à dos, coffre de véhicule).
        NomsArmes = {
            ch_mining_pickaxe = "Pioche", ch_mining_pickaxe_afk = "Pioche automatique", ch_mining_jackhammer = "Marteau-piqueur",
            rwc_swep_axe = "Hache", rwc_swep_log = "Bûche", rwc_swep_small_log = "Petite bûche",
            rwc_swep_log_demi_split = "Demi-bûche", rwc_swep_log_quart_split = "Bûche fendue", rwc_swep_plank = "Planche",
        },
        NomsEntites = {
            realistic_woodcutter_plank = "Planche", realistic_woodcutter_log = "Bûche", realistic_woodcutter_small_log = "Petite bûche",
            realistic_woodcutter_demi_log = "Demi-bûche", realistic_woodcutter_quart_log = "Bûche fendue",
            ch_mining_rock = "Rocher", ch_mining_npc = "PNJ de la mine",
        },
        -- 0.1.5 : descriptions des compétences de Mining (l'addon ne les traduit pas). Clé = nom interne de la compétence.
        CompetencesMining = {
            Chance     = "Augmente tes chances de réussir un coup de pioche.",
            Speed      = "Tes coups de pioche s'enchaînent plus vite.",
            Extraction = "Tu récoltes plus de minerai à chaque coup réussi.",
            Capacity   = "Ton sac de mineur contient plus de minerais.",
            Experience = "Tu gagnes plus d'expérience à chaque coup.",
            Payout     = "Le PNJ de la mine te paie mieux tes minerais.",
        },
        -- 0.1.4 : minerais montrés au joueur (écran, inventaire et tableau de bord de la mine). Les autres existent toujours
        -- dans l'addon mais ne sont plus affichés : n'en pose pas de rochers. false = tout afficher (affichage d'origine).
        MineraisAffiches = { "Stone", "Iron", "Rare" },
        -- 0.1.3 : textes français de Mining trop longs pour le panneau du PNJ (ils débordaient), et qui parlaient encore
        -- de fabrication. Clé = texte anglais d'origine de l'addon.
        TextesMining    = {
            ["View your mining dashboard"] = "Ton tableau de bord de mineur",
            ["View inventory & leaderboards"] = "Inventaire et classements",
            ["Crafting items & upgrade skills"] = "Vente et compétences",
            -- 0.1.7 : deux textes français vides dans l'addon (bouton sans libellé), et deux libellés trompeurs
            ["Send Minerals"] = "Donner",
            ["for upgrading this skill."] = "pour avoir amélioré cette compétence.",
            ["Sell Minerals"] = "Vendre",
            ["Sell All Minerals"] = "Tout vendre",
        },
        -- 0.1.3 : affichages de Mining déplacés (une seule fois par joueur, il peut ensuite les régler dans le menu de la mine) :
        -- la liste des minerais passait sur le HUD à gauche, la barre de niveau sur l'annonce du vendeur d'armes en haut.
        HudMining       = { inventaireX = 0.885, inventaireY = 0.27, niveauX = 0.50, niveauY = 0.10 },   -- false : l'interface du camion de l'addon (recherche à chaque image) est retirée
    },
}

