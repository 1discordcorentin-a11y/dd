-- oink.industries
-- lua source: addons/lp_incendies/lua/lp_incendies/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_incendies : configuration (partagée). Montants PROVISOIRES (à recaler avec l'économie).
---------------------------------------------------------------------------]]
LPInc.Config = {
    -- Pompiers = métiers de cette catégorie DarkRP (jobs.lua)
    CategoriePompiers = "Sapeurs-pompiers",
    -- Staff : permission ULX (admin par défaut) ; sans ULX : IsAdmin
    PermissionStaff = "lp_incendies_staff",

    -- 2.2 (01/01) : allumer et éteindre un feu sont ouverts à TOUT le staff. Un grade qui a la permission ULX ci-dessus
    -- (administrateurs par défaut) le fait comme avant ; les autres membres du staff (groupes de lp_moderation) le font
    -- pendant leur service staff. Le reste (points de départ, zones, lieux, lp_feu_depart) garde la permission ULX.
    Staff = {
        ServiceRequis = true,   -- false : un membre du staff sans la permission ULX peut allumer un feu même hors service
        Foyers = 10,            -- lp_feu_allumer <nombre> : au plus, pour le staff sans la permission ULX…
        FoyersPermission = 60,  -- … et avec
        RayonVise = 150,        -- avec vFire, « !eteindre » sans rayon : tout ce qui brûle à cette distance du point visé
        -- lp_feu_allumer <taille> (dans le chat : !feu <taille>). foyers : allumés d'un coup ; rayon : autour du point
        -- visé ; etat : taille maximale des flammes (1 à 7, voir VFire) ; duree : secondes pendant lesquelles l'incendie
        -- est entretenu, après quoi il décline seul ; permission = true : réservé aux grades qui ont la permission ULX.
        Tailles = {
            petit  = { foyers = 1,  rayon = 0,   etat = 4, duree = 300 },
            moyen  = { foyers = 6,  rayon = 160, etat = 5, duree = 480 },
            grand  = { foyers = 16, rayon = 320, etat = 6, duree = 720,  permission = true },
            enorme = { foyers = 40, rayon = 650, etat = 7, duree = 1200, permission = true },
        },
    },

    -- 2.1 : moteur des flammes. « auto » : vFire (Workshop 1525218777) s'il est installé sur le serveur, sinon le feu
    -- maison de la 2.0. « maison » : toujours le feu maison (dans ce cas ne pas laisser vFire installé).
    Moteur = "auto",

    -- Plafonds de nombre. 2.2 (01/01) : « pas de limite de propagation » : tous à 0, qui veut dire SANS PLAFOND avec
    -- vFire. Un feu s'étend tant qu'il trouve où prendre et que son incendie dure (Feu.Combustible, en secondes) ;
    -- ensuite il décline seul. Pour remettre un plafond, écrire un nombre (il vaut alors pour les deux moteurs) : entre
    -- parenthèses, les valeurs de la 2.1. (Propagation, Extinction, IgniterObjets et Langue ne servent plus qu'à
    -- régler l'ancien addon, dont les feux sont remplacés par les nôtres depuis la 2.0.)
    Feux = {
        MaxTotal = 0,           -- foyers en même temps sur toute la carte (100)
        MaxAbsolu = 0,          -- plafond que même le staff ne dépasse pas (150)
        MaxParDepart = 0,       -- foyers d'un même incendie (40)
        ParPompier = 0,         -- foyers par pompier en service et par incendie (8 : 1 pompier 8, 3 pompiers 24…)
        -- Garde-fou du serveur. Il ne règle pas le jeu, il protège le serveur : le moteur de Garry's Mod plante au-delà
        -- de 8 192 entités réseau (joueurs, armes, véhicules, props, foyers…). Quand il en reste moins de
        -- « EntitesLibres » de libres, plus aucun foyer ne naît, d'où qu'il vienne. 0 : garde-fou retiré (déconseillé).
        Securite = { EntitesLibres = 1000 },
        -- Feu maison (serveur SANS vFire, par exemple si le Workshop ne l'a pas chargé au démarrage) : plafonds de
        -- secours, ceux de la 2.1, pris quand le plafond du même nom ci-dessus est à 0. Le feu maison n'a pas les
        -- freins de vFire : mesuré hors jeu sans plafond, un feu de poubelle sur du parquet atteint 740 foyers en
        -- 12 minutes et un feu d'appartement plus de 1 100. Un 0 ici retire aussi ce plafond-là (déconseillé).
        Maison = { MaxTotal = 100, MaxAbsolu = 150, MaxParDepart = 40, ParPompier = 8 },
        Propagation = 90,
        Extinction = 600,
        PenserServeur = 0.25,   -- (plus utilisé depuis la 2.0)
        IgniterObjets = false,
        Langue = "fr",
    },

    -- 2.0 : le feu fait maison. Un foyer a une CHALEUR ; sa taille (1 à 5) est son palier de chaleur.
    -- Unité de chaleur = 1 seconde d'une lance du dev au débit nominal (570 L/min) : un foyer de taille 3 bien visé
    -- demande une dizaine de secondes de lance. Valeurs de départ, à régler en jeu.
    Feu = {
        Pas = 0.1,                          -- le moteur avance toutes les 0,1 s…
        Tranches = 10,                      -- … et voit un foyer sur 10 à chaque passe : chaque foyer une fois par seconde
        Paliers = { 3, 6, 10, 15, 21 },     -- chaleur maximale de chaque taille
        Rayons = { 34, 46, 60, 76, 94 },    -- demi-côté de la zone brûlante par taille (unités de jeu)
        ChaleurDepart = { 2, 4 },           -- chaleur d'un foyer qui s'allume (au hasard entre les deux)
        Montee = 0.10,                      -- chaleur gagnée par seconde tant qu'il reste du combustible (× matière × intérieur)
        Interieur = 1.3,                    -- un feu sous un plafond monte plus vite
        Declin = 0.25,                      -- chaleur perdue par seconde une fois le combustible épuisé
        Repit = 2.5,                        -- un foyer arrosé ne remonte pas et ne se propage pas pendant ce délai (s)
        -- combustible (secondes de feu) et taille maximale selon le type d'incendie
        Combustible = { poubelle = 200, voiture = 420, appartement = 540, vegetation = 240, commerce = 540, defaut = 300 },
        TailleMax = { poubelle = 2, voiture = 4, appartement = 5, vegetation = 3, commerce = 5, defaut = 4 },
        DureeMaxDepart = 720,               -- au-delà (12 min), l'incendie ne se propage plus et tous ses foyers déclinent
        -- propagation : un foyer de taille 2 ou plus essaie tous les (Base - ParTaille × taille) s, au moins Min
        Propagation = { Base = 26, ParTaille = 4, Min = 8, Distance = { 70, 150 }, Ecart = 70 },
        -- matière du sol : chance qu'un essai de propagation prenne (sol de la carte seulement, jamais sur un prop)
        Matieres = { WOOD = 1, FOLIAGE = 1, GRASS = 0.9, PLASTIC = 0.7, COMPUTER = 0.6, DIRT = 0.4, CONCRETE = 0.15,
            TILE = 0.15, SAND = 0.1, VENT = 0.1, METAL = 0.05, GRATE = 0.05, GLASS = 0, SLOSH = 0, SNOW = 0 },
        MatiereDefaut = 0.3,
        MatiereInterieur = 0.6,             -- sous un plafond la pièce est supposée meublée : au moins cette valeur
        -- classe d'un incendie : « sec » (bâtiment, mobilier, végétation, poubelle) ou « hydro » (carburant)
        Classes = { poubelle = "sec", appartement = "sec", vegetation = "sec", commerce = "sec", voiture = "hydro" },
        ClasseJoueur = "hydro",             -- Molotov, grenade incendiaire, véhicule qui explose
        -- efficacité de chaque agent selon la classe (la mousse du dev compte déjà × 1,8 dans son débit)
        Efficacite = {
            sec   = { eau = 1,    mousse = 0.7, poudre = 0.8 },
            hydro = { eau = 0.35, mousse = 1.6, poudre = 1.5 },
        },
        -- anciens outils de l'addon acheté (extincteur, lance « fire_hose ») : chaleur retirée PAR SECONDE d'arrosage
        -- (et non par coup : le rythme dépend de l'arme). L'ancien extincteur compte comme de la poudre, pour rester
        -- utilisable sur tous les feux tant que le matériel du dev n'est pas en service ; l'ancienne lance, comme de l'eau.
        Anciens = { Lance = 1, Extincteur = 0.7, AgentLance = "eau", AgentExtincteur = "poudre" },
        -- Le jet du dev cherche ce qu'il touche avec ents.FindInBox. Tant qu'on n'a pas vu en jeu que cette recherche
        -- rend bien nos foyers, on les lui ajoute nous-mêmes (sans toucher à ses fichiers). lp_feu_etat dit qui les trouve.
        JetAide = true,
        -- brûlures : points de vie par seconde dans la zone brûlante, selon la taille
        Degats = { 4, 7, 10, 14, 18 },
        DegatsMax = 25,                     -- au plus, par seconde et par joueur, tous foyers confondus (les boîtes se recouvrent)
        Pompier = 0.35,                     -- part des brûlures subie par un pompier en service (tenue de feu)
        Enflammer = 3,                      -- un non-pompier pris dans un foyer de taille 2 ou plus s'enflamme (s) ; 0 = jamais
        Vehicule = 6,                       -- dégâts par seconde à un véhicule pris dans un foyer
        Abri = true,                        -- derrière un mur de la carte ou une porte fermée, on ne brûle pas : une trace par cible et par seconde
        -- Ce qui arrête le feu (propagation et brûlures) : les murs de la carte, ses éléments mobiles (classes « func_… »)
        -- et ces classes de portes. Les props, les véhicules et les joueurs ne l'arrêtent pas.
        Portes = { prop_door_rotating = true },
        NoircirProps = true,                -- un prop pris dans un foyer noircit (jamais supprimé, jamais endommagé)
        Trace = 2,                          -- trace de brûlé au sol à la mort d'un foyer qui a atteint cette taille ; 0 = jamais
    },

    -- 2.1 : vFire encadré. Ses fichiers ne sont PAS modifiés : lp_incendies décide où un feu a le droit de naître,
    -- jusqu'où il grossit, combien de temps il dure, ce qu'il abîme et ce qui l'éteint ; vFire fait les flammes, la
    -- lueur, la lumière et le son. Les plafonds (Feux), les durées (Feu.Combustible, en secondes), les classes de feu,
    -- l'efficacité des agents, le répit, les portes, la tenue de feu et le plafond de brûlures (Feu) restent ceux du dessus.
    -- Tailles de vFire : 1 Tiny, 2 Small, 3 Medium, 4 Big, 5 Huge, 6 Gigantic, 7 Inferno.
    VFire = {
        EtatMax = { poubelle = 3, voiture = 4, appartement = 5, vegetation = 4, commerce = 5, defaut = 4 },
        EtatMaxAbsolu = 5,          -- incendies ordinaires : jamais de « Gigantic » ni d'« Inferno » (flammes de 6 à 10 m de rayon)
        EtatMaxStaff = 7,           -- 2.2 : feux du staff (Staff.Tailles, plus haut) : jusqu'à « Inferno »
        -- 2.2 : plus de plafond de foyers par type d'incendie (décision du 01/01). Pour en remettre un, remplacer
        -- « false » par la table de la 2.1 :
        --     { poubelle = 4, voiture = 12, appartement = 40, vegetation = 30, commerce = 40, defaut = 20 }
        FoyersMax = false,
        VieDepart = { 4, 12 },      -- intensité d'un foyer qui s'allume (seuils de vFire : 2,3 Tiny · 5,3 Small · 12 Medium · 28 Big · 64 Huge)
        ReserveDepart = 10,         -- combustible propre d'un foyer qui s'allume
        ReserveMaxFoyer = 60,       -- au plus par foyer, d'où qu'il vienne (autre addon, ulx vstartfire…)
        Ration = 4,                 -- combustible rendu par seconde à chaque foyer d'un incendie en cours. C'est ce qui fait durer
                                    -- le feu : livré à lui-même sur du béton, un feu de vFire s'éteint en une minute.
        Declin = 1.5,               -- intensité perdue par seconde par les foyers d'un incendie arrivé au bout de sa durée
        SolMax = 120,               -- combustible qu'un groupe de foyers tire du sol, au plus (vFire seul : jusqu'à 4 000 sur du
                                    -- parquet, d'où des feux qui ne s'arrêtent jamais)
        PropMax = 150,              -- combustible tiré d'un prop, au plus
        ReserveVehicule = 250,      -- combustible d'un véhicule Glide en feu
        -- intensité retirée par seconde de lance au débit nominal. Le dev a prévu 12 pour vFire, calé sur ses très gros
        -- foyers (un « Inferno » fait 335) ; avec nos tailles bornées à 64, 12 éteint tout en deux secondes. Mesuré hors
        -- jeu avec sa vraie lance et un pompier qui vise juste (un joueur sera plus lent), à 5 : poubelle 4 à 5 s ;
        -- voiture 5 à 9 s à la mousse, 30 s à 2 min 30 à l'eau ; appartement 30 s à 1 min 45 pour un pompier seul
        -- (8 foyers), 30 s à 1 min 10 à trois ou à cinq (24 à 40 foyers) ; végétation 13 à 19 s à deux ; commerce
        -- 30 s à 1 min à deux.
        -- Tout est trop rapide ou trop lent : changer ce nombre. Un seul agent à corriger : Feu.Efficacite, plus haut.
        Extinction = 5,
        Mouillage = 0.5,            -- part de l'eau qui détrempe aussi la réserve du foyer : il repart moins fort
        Mouille = { Rayon = 45, Duree = 25 },   -- un endroit éteint à l'eau ne reprend pas feu avant Duree secondes
        -- qui peut porter une flamme
        Joueurs = true,             -- un joueur pris dans les flammes peut s'enflammer (jamais un pompier en service) : petites flammes, brèves
        EtatMaxJoueur = 2,
        ReserveJoueur = 6,
        FoyersParJoueur = 3,
        DegatsJoueur = 6,           -- multiplicateur des brûlures d'un joueur (vFire : 5) ; plafond et tenue de feu : Feu.DegatsMax, Feu.Pompier
        -- classes qui peuvent porter des flammes SANS dégât (elles noircissent, décision du 31/12). Tout le reste — PNJ,
        -- imprimantes, distributeurs, armes et argent au sol, portes… — ne brûle pas et ne nourrit pas le feu.
        Decor = { prop_physics = true, prop_physics_multiplayer = true, prop_ragdoll = true, glide_gib = true },
        Vehicules = true,           -- véhicules Glide : flammes et dégâts
        DegatsVehicule = 1,         -- × les dégâts de vFire sur un véhicule (0 : aucun dégât)
        -- feu né d'un autre addon (cocktail, balle incendiaire, tout appel à Ignite…) : « regles » = il suit nos règles
        -- (pompier en service, plafonds, rattachement à l'incendie voisin) ; « refuse » = il ne prend jamais
        Inconnus = "regles",
        Balles = 24,                -- boules de feu en vol en même temps, au plus
        VieMaxBalle = 30,
        ThrottleMax = 6,            -- vFire ralentit ses foyers quand ils sont nombreux (jusqu'à 30 s entre deux pensées) : ici 6 s au plus
        -- réglages de vFire imposés à chaque démarrage du serveur (Reglages = false : ne pas y toucher)
        Reglages = {
            vfire_enable_explosion_fires = 0,       -- pas de boules de feu à chaque explosion
            vfire_affect_npcs = 0,
            vfire_spread_boost = 0,
            vfire_enable_damage_in_vehicles = 0,
            vfire_spread_delay = 3,                 -- secondes entre deux essais de propagation d'un foyer (vFire : 2)
            -- les cinq suivants sont les valeurs d'origine de vFire : nos durées, nos tailles et nos brûlures sont
            -- calées dessus. Ils sont remis à chaque démarrage au cas où quelqu'un y aurait touché en console.
            vfire_enable_spread = 1,
            vfire_enable_damage = 1,
            vfire_damage_multiplier = 1,
            vfire_decay_rate = 0.1,
            vfire_throttle_multiplier = 0.1,
        },
    },

    -- Effets chez le joueur (2.0). Le nombre de particules est un BUDGET partagé entre tous les foyers visibles :
    -- dix foyers à l'écran ne coûtent pas plus qu'un seul. Réglage du joueur : lp_feu_qualite 0, 1 ou 2.
    Client = {
        DistanceMax = 3500,                 -- au-delà : rien
        DistanceMoyenne = 2000,             -- au-delà : flammes rares, pas de fumée
        DistanceProche = 900,               -- en deçà : flammes denses
        Budget = { [0] = 150, [1] = 300, [2] = 500 },  -- particules par seconde, tous foyers confondus
        Vapeur = true,                      -- bouffée de vapeur quand un foyer baisse d'une taille ou s'éteint
        Fumee = true,
        Lumieres = 3,                       -- foyers qui éclairent (les plus proches)
        DistanceLumiere = 1200,
        Sons = 4,                           -- foyers qu'on entend (les plus proches)
        DistanceSon = 1400,
        SonPetit = "ambient/fire/fire_small_loop2.wav",
        SonMoyen = "ambient/fire/fire_med_loop1.wav",
        SonGrand = "ambient/fire/fire_big_loop1.wav",

        -- 2.1, avec vFire : les flammes, la lueur et la lumière sont les siennes. On choisit son niveau de détail avec
        -- lp_feu_qualite et on ajoute la fumée, la vapeur sous la lance, les craquements et le tri des sons.
        VFire = {
            -- Distance au-delà de laquelle vFire passe aux flammes simplifiées (trois fois moins de particules, plus de
            -- lueur), selon lp_feu_qualite. 0 = simplifiées partout ; false = la distance de vFire (≈ 2 100 u).
            -- Par défaut la qualité 1 ne change donc RIEN à l'image de vFire. Si les joueurs perdent des images à
            -- mi-distance d'un gros incendie, baisser [1] (1 300 par exemple) : à mesurer en jeu, pas avant.
            DistanceDetail = { [0] = 0, [1] = false, [2] = 3000 },
            Fumee = true,                       -- fumée au-dessus des foyers de taille 2 et plus (vFire n'en fait pas)
            DistanceFumee = 2800,
            FumeeParSeconde = { [0] = 4, [1] = 10, [2] = 16 },  -- particules par seconde, tous feux confondus
            Vapeur = true,                      -- bouffée de vapeur et sifflement quand un foyer est éteint à l'eau
            Sons = 5,                           -- groupes de foyers qu'on entend en même temps (les plus proches)
            DistanceSon = 2400,
            Craquements = true,                 -- bois qui travaille, de temps en temps près d'un gros feu
            DistanceCraquements = 1400,
        },
    },

    -- Départs de feu automatiques
    Departs = {
        PompiersMin = 1,        -- aucun départ (ni aucun feu de joueur) sans au moins N pompiers en service
        Intervalle = { 1500, 2700 }, -- secondes entre deux départs (25 à 45 min, au hasard), avec 1 pompier
        AccelerationParPompier = 0.10, -- intervalle réduit de 10 % par pompier en plus (au plus 3 → -30 %)
        MaxSimultanes = 1,      -- départs en cours en même temps (hors staff)
        DistanceJoueurMin = 300, -- pas de départ sous les yeux immédiats d'un joueur
        -- types de points posés par le staff (lp_incendie_poser <type>) : nombre de feux au départ
        Types = {
            poubelle    = { nom = "Feu de poubelle",      feux = { 1, 2 }, rayon = 60 },
            voiture     = { nom = "Feu de véhicule",      feux = { 2, 3 }, rayon = 90 },
            appartement = { nom = "Feu d'appartement",    feux = { 3, 5 }, rayon = 150 },
            vegetation  = { nom = "Feu de végétation",    feux = { 3, 4 }, rayon = 200 },
            commerce    = { nom = "Feu de commerce",      feux = { 3, 5 }, rayon = 180 },
        },
    },

    -- Lieux automatiques (1.1.0) : les feux partent n'importe où sur la carte, sans point posé par le staff.
    -- Le serveur retient des endroits où des joueurs sont passés à pied (trottoirs, cours, appartements,
    -- commerces, parcs) et en tire un au hasard. Les points posés par le staff restent possibles en plus.
    Lieux = {
        Actif = true,
        Intervalle = 45,        -- secondes entre deux relevés (quelques joueurs à pied tirés au hasard)
        ParReleve = 6,          -- joueurs regardés par relevé
        Espacement = 250,       -- distance minimale entre deux lieux retenus
        Max = 400,              -- lieux gardés par carte (les plus anciens sont remplacés)
        Sauvegarde = 600,       -- écriture en base toutes les N secondes si la liste a changé
        ExclusionRayon = 900,   -- rayon des zones interdites posées par le staff (lp_incendie_poser exclusion)
        ExclusionSpawn = 700,   -- pas de feu près des points d'apparition de la carte
        -- un départ part de préférence près d'un témoin possible (joueur non pompier entre DistanceJoueurMin et cette distance)
        TemoinDistance = 2500,
        PreferenceTemoin = 0.8, -- probabilité de choisir un lieu avec témoin quand il y en a
    },

    -- Témoins : un joueur (non pompier) qui VOIT un feu reçoit une invitation discrète à appeler le 18.
    -- Les pompiers ne sont jamais prévenus automatiquement.
    Temoins = {
        Actif = true,
        Distance = 1600,
        Intervalle = 3,         -- secondes entre deux vérifications (seulement s'il y a des feux)
    },

    -- Prime d'intervention (banque) : versée quand le départ est entièrement éteint par les pompiers
    Prime = {
        Base = 150,             -- à chaque pompier ayant éteint au moins un feu du départ
        ParFeu = 20,            -- par feu qu'il a éteint lui-même
        Max = 600,              -- plafond par pompier et par départ
        DepartsStaff = false,   -- prime aussi pour les feux allumés par le staff (événements)
    },

    -- Véhicules Glide qui explosent : quatre fois sur dix (Chance), l'épave prend feu et c'est un incendie pour les
    -- pompiers. 1.x : véhicules de lp_glide seulement (lp_glide v176, hook LPGlide_Explosion). 2.2 : tous les véhicules
    -- Glide, packs natifs compris, et avec vFire l'épave elle-même porte des flammes.
    Vehicules = {
        Chance = 40,            -- % de chances que l'épave prenne feu (0 : jamais)
        Feux = { 2, 3 },        -- foyers au sol autour de l'épave
        Epave = 2,              -- avec vFire : foyers posés sur l'épave elle-même (0 : aucun)
        Natifs = true,          -- false : seulement les véhicules de lp_glide, comme en 1.x
    },

    -- Lance à incendie (Weapons DLC) : utilisable près de ces véhicules lp_glide (engins avec citerne)
    Lance = {
        -- 2.2 (01/01) : l'ancienne lance « fire_hose » n'est plus donnée aux pompiers (l'addon acheté la distribuait
        -- lui-même à l'apparition et au changement de métier) : les lances sont celles du dev (bspp_lance).
        -- true : elle est de nouveau distribuée.
        Ancienne = false,
        Distance = 775,         -- distance max au véhicule (addon : 600000 = 775² u)
        Vehicules = {
            lp_gl_pompier_ccf = true,   -- camion-citerne feux de forêts
            lp_gl_pompier_fa = true,    -- fourgon d'appui
            lp_gl_pompier_fptl = true,  -- 1.2.2 (08/12) : FPTL, remplace le FA au garage pompier
            lp_gl_m_rytrak_rytrak_fptl = true,   -- 1.2.2 : FPTL sorti depuis le menu Q (classe de base)
            lp_gl_pompier_epan = true,  -- échelle
            lp_gl_pompier_cd2 = true,   -- camion dévidoir (affiché « VSR » au garage)
        },
    },

    -- Pyromane (métier illégal) : objets vendus au F4 (sh_darkrp.lua)
    Pyromane = {
        Commande = "pyromane",  -- commande du métier dans jobs.lua (TEAM_PYROMANE)
        Molotov = { prix = 600, lot = 5, prixLot = 2500 },
        Incendiaire = { prix = 1200, lot = 3, prixLot = 3200 },
    },
}

