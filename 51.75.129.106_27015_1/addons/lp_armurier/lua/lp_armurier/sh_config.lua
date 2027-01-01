-- oink.industries
-- lua source: addons/lp_armurier/lua/lp_armurier/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_armurier : réglages
---------------------------------------------------------------------------]]
LPArm.Config = {
    Nom      = "Vendeur d'armes",
    Modele   = "models/brba/mike/mike_ehrmantraut.mdl",   -- 1.0.4 : demandé le 28/10 (contenu Workshop à avoir sur le serveur)
    ModeleSecours = "models/Humans/Group03/male_04.mdl",  -- si le modèle ci-dessus est absent du serveur
    Distance = 160,             -- E / achat : distance maximale au vendeur

    ---------------------------------------------------------------- passages
    Intervalle    = 3600,       -- s entre deux arrivées (1 h)
    Duree         = 1200,       -- s de présence (20 min)
    PremierDelai  = 900,        -- s après le démarrage du serveur avant le premier passage
    RappelDepart  = 120,        -- s avant le départ : rappel à tous les joueurs
    MinJoueurs    = 0,          -- joueurs connectés minimum pour qu'il vienne (sinon on réessaie dans 5 min)
    AnnoncerZone  = false,      -- false : position jamais donnée, c'est aux joueurs de le trouver ; true : secteur (nom du point)
    ZoneDefaut    = "quelque part en ville",

    ---------------------------------------------------------------- clients
    PoliceRefusee = true,       -- policiers en service : il ne leur vend rien
    DelaiAchat    = 1,          -- s entre deux achats

    ---------------------------------------------------------------- prix dynamiques
    Economie = {
        Reference   = 25000,    -- richesse médiane (liquide + banque) d'un personnage actif pour laquelle l'indice = 1
        Elasticite  = 0.35,     -- indice = (médiane / Référence) ^ Elasticite : 2 × plus riche → +27 %
        Min = 0.80, Max = 1.50, -- bornes de l'indice
        JoursActifs = 14,       -- personnages joués depuis moins de N jours
        Echantillon = 5,        -- en dessous de N personnages : indice 1
    },
    Rarete = {
        ParVente = 0.04,        -- +4 % par arme de ce modèle vendue ces dernières 24 h
        ParArme  = 0.03,        -- +3 % par exemplaire déjà sur un joueur connecté (en main ou dans le sac)
        Max      = 0.45,        -- au plus +45 %
    },
    Alea      = 0.06,           -- ± 6 % au hasard, par article et par passage
    Arrondi   = 10,             -- prix arrondis à 10 €

    ---------------------------------------------------------------- catalogue
    Rubriques = {
        { id = "pistolets", nom = "Pistolets" },
        { id = "pm",        nom = "PM" },
        { id = "explosifs", nom = "Explosifs" },
        { id = "protection", nom = "Gilets" },
        { id = "materiel",   nom = "Matériel" },
    },
    -- stock de base par passage (par rubrique) ; une ligne d'arme peut le remplacer avec stock = N
    Stock = { pistolets = 12, pm = 10, fusils = 6, pompe = 5, precision = 4, explosifs = 3, protection = 4, materiel = 2 },   -- 1.0.8 : stock partagé par tous, relevé
    -- stock réel = base × facteur « armes en ville » × facteur économie (arrondi, au moins 1)
    StockVariable = {
        ParJoueur   = 0.5,      -- armes du catalogue par joueur (hors police) considérées comme « normales »
        CirculationMin = 0.6,   -- ville inondée d'armes : il en apporte moins (jusqu'à -40 %)
        CirculationMax = 1.3,   -- ville presque sans armes : il en apporte plus (jusqu'à +30 %)
        EcoMin = 0.85, EcoMax = 1.2,   -- ville riche : plus d'acheteurs, il en apporte plus
    },

    -- 1.2.0 (24/12) : fusils d'assaut, fusils à pompe et armes de précision (Barrett compris) retirés du vendeur :
    -- ils se fabriquent à l'établi (lp_fabrication). Le vendeur garde pistolets, PM, explosifs, gilets et matériel.
    -- { classe, nom, rubrique, prix de base [, stock = N] }
    -- prix de base : référence ≈ 3 000 €/h de revenu actif (cahier économie) → pistolet ≈ 35 min, fusil ≈ 3 h
    Armes = {
        -- 1.1.0 (08/12) : armes à feu FA:S 2.0 (lp_armes 1.1.0). Prix repris de l'arme TFA remplacée ; quand deux armes
        -- TFA donnent la même arme FA:S, une seule ligne (prix moyen). Armes nouvelles : prix PROVISOIRES dans leur famille.
        { "fas2_ots33",      "OTs-33 Pernach", "pistolets", 1700 },   -- ex-GSh-18
        { "fas2_m1911",      "M1911",          "pistolets", 1850 },   -- ex-Beretta M9 et CZ 75
        { "fas2_deagle",     "Desert Eagle",   "pistolets", 4500 },
        { "fas2_ragingbull", "Raging Bull",    "pistolets", 5000 },   -- ex-King Cobra
        { "fas2_mac11",      "M11A1",          "pm",        3700 },   -- ex-Skorpion et MAC-10
        { "fas2_uzi",        "Uzi",            "pm",        4000 },
        { "fas2_mp5k",       "MP5K",           "pm",        4300 },   -- ex-Spectre M4 et Fang 45
        { "fas2_pp19",       "PP-19 Bizon",    "pm",        5000 },   -- ex-MP7 et KRISS Vector
        -- 1.0.14 (26/11, demande) : Barrett aussi pour les civils (même arme que l'arsenal du RAID) ; arme la plus
        -- puissante du jeu (53 : 2 balles au torse, 1 à la tête) → l'article LE PLUS CHER du vendeur (demande), stock réduit.
        -- 40 000 : même avec l'aléa (−6 %), au-dessus de la C4 (30 000, +6 %) tant que la rareté ne fait pas grimper la C4.
        -- explosifs : les plus chers du catalogue (décision du 28/10)
        { "tfa_csgo_molly",             "Cocktail Molotov","explosifs",20000, stock = 5 },
        { "tfa_csgo_frag",              "Grenade",         "explosifs",22000, stock = 5 },
        { "tfa_csgo_c4",                "Charge C4",       "explosifs",30000, stock = 2 },
        -- 1.0.11 (29/10) : outil de piratage (addon Hackable server cabinet, lp_vol 1.2.0) ; remplace le métier « Voleur ».
        -- Portes, keypads, véhicules, armoires serveur. Prix PROVISOIRE (≈ 2 h de revenu actif).
        { "hacktool",                   "Outil de piratage","materiel", 6000, stock = 4 },
    },

    -- 1.0.11 : armes qui ne sont pas des armes de combat → description dans la fiche au lieu des barres de dégâts
    Descriptions = {
        hacktool = "Force les portes, les keypads et les véhicules, pirate les armoires serveur. Les véhicules volés se revendent au receleur. Activité illégale : la police peut t'arrêter.",
    },

    -- 1.0.5 (28/10) : plus de munitions ici (elles sont au F4, ammo.lua) ; gilets pare-balles de lp_inventaire.
    -- Achetés, ils sont déposés au sol devant le vendeur : E pour l'enfiler, clic gauche avec le sac à dos pour le ranger.
    -- { classe d'entité (lp_inventaire), nom, prix de base [, stock = N] } ; kevlar lu dans lp_inventaire.
    Gilets = {
        -- rares et chers (28/10, 1.0.7 : plus chers, un peu plus de stock), toujours sous les explosifs
        -- (lourd 17 000 × 1,06 < molotov 20 000 × 0,94, aléa compris)
        { "lp_gilet_leger", "Gilet pare-balles léger",  8000, stock = 6 },
        { "lp_gilet_moyen", "Gilet pare-balles moyen", 12000, stock = 4 },
        { "lp_gilet_lourd", "Gilet pare-balles lourd", 17000, stock = 3 },
    },

    -- 1.0.9 (28/10) : matériel de braquage de banque (addon PAYDAY Bank Robbery). Acheté, il est posé au sol devant le
    -- vendeur ; E dessus pour le prendre (équipement PAYDAY : perceuse sur un coffre-fort, explosif = touche N).
    -- { classe d'entité, nom, prix de base, modèle (aperçu), description [, stock = N] [, fixe = true : stock fixe,
    --   sans le facteur « armes en ville / économie »] } ; ignoré si PAYDAY est absent. 1.0.10 : 20 de chaque, fixe.
    -- 1.1.2 (08/12, « trop élevés, baisse », puis « baisse encore » ×2) : perceuse 12 000 → 2 000, charge de brèche 24 000 → 3 500.
    -- La C4 (arme TFA, 30 000) garde son prix.
    -- Le Barrett (40 000) reste l'article le plus cher.
    Objets = {
        { "tbfy_pdr_drill",      "Perceuse thermique",  2000, "models/moonbasealpha/welder.mdl",
          "Perce un coffre-fort de la banque (2 à 3 min, à réparer quand elle se bloque).", stock = 20, fixe = true },
        { "tbfy_pdr_explosives", "Charge de brèche",    3500, "models/weapons/w_c4_planted.mdl",
          "Fait sauter la porte de la salle des coffres, un coffre-fort ou un coffre de dépôt (touche N).", stock = 20, fixe = true },
    },
}

