-- oink.industries
-- lua source: addons/lp_convoyeur/lua/lp_convoyeur/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_convoyeur : réglages (montants PROVISOIRES, à recaler avec l'économie)
    Distances en unités (1 u ≈ 1,9 cm ; 52 u ≈ 1 m).
---------------------------------------------------------------------------]]
LPConv.Config = {
    Categorie = "Convoyeurs de fonds",           -- catégorie DarkRP du métier (jobs.lua / categories.lua)
    Vehicule  = "lp_gl_civil_2003_mercedes_brinks_van",
    Distance  = 130,                             -- interactions (actions G) : distance maximale

    Modeles = {
        Regulateur = "models/Humans/Group02/male_08.mdl",
        Mallette   = "models/sterling/ubs_briefcase.mdl",          -- contenu de Cash Logistics System (Workshop 1822967888)
        MalletteSecours = "models/props_c17/BriefCase001a.mdl",
        Coffre     = "models/sterling/ubs_safe.mdl",               -- salle forte
        CoffreSecours = "models/props_lab/securitybank.mdl",
        Collecte   = "models/sterling/ubs_briefcase.mdl",          -- 1.0.1 : mallette du commerçant (point de collecte)
        CollecteSecours = "models/props_c17/BriefCase001a.mdl",
        Charge     = "models/weapons/w_c4_planted.mdl",
        ChargeSecours = "models/props_junk/cardboard_box004a.mdl",
    },

    ---------------------------------------------------------------- tournée
    Tournee = {
        Arrets      = 4,
        Duree       = 1500,      -- s pour finir la tournée (25 min)
        FourgonPres = 1500,      -- le Brinks doit être à moins de cette distance du dépôt pour commencer
        ZoneDepot   = 900,       -- « Décharger au dépôt » : fourgon à moins de cette distance du dépôt
        Delai       = 60,        -- s entre deux tournées d'un même convoyeur
        MaxDistributeurs = 1,
    },
    Paie = {
        ParArret   = 350,
        PartValeur = 0.03,       -- de la valeur collectée et livrée en salle forte
        Binome     = 0.25,       -- +25 % chacun si un collègue a participé
        BinomeArrets = 0.5,      -- … présent (à moins de 1 500 u du fourgon) à au moins la moitié des arrêts
        BinomeDistance = 1500,
    },
    Collecte = {
        SuperetteMin = 500,      -- caisse de supérette presque vide : valeur minimale de la mallette
        PointMin = 1500, PointMax = 4000,
        Livraison = 3000,        -- mallette chargée au départ pour un distributeur
    },

    ---------------------------------------------------------------- mallettes
    Mallette = {
        VitesseMax  = 150,       -- vitesse en portant une mallette (marche)
        Ouverture   = 10,        -- s à MAINTENIR E sur une mallette volée pour la forcer (1.0.6 ; 45 s au menu G avant)
        DistanceOuverture = 0,   -- 1.0.6 : 0 = forçable partout (avant : 7875 u ≈ 150 m du lieu du vol)
        BaliseDuree = 300,       -- s pendant lesquelles la police voit la balise
        BaliseIntervalle = 30,
        BaliseFlou  = 500,
        PrimePolice = 0.05,      -- saisie d'une mallette volée : 5 % de sa valeur
        Touche      = KEY_X,     -- poser la mallette (convar client lp_convoyeur_touche)
    },

    ---------------------------------------------------------------- braquages (charge C4)
    Braquage = {
        Metiers = { ["Citoyen"] = true, ["Citoyen VIP"] = true },
        ArmeC4  = "tfa_csgo_c4",
        RayonDegats = 220, Degats = 60,
        Fourgon = { PoliceMin = 2, Compte = 15, VitesseMax = 30, Delai = 600,     -- délai : par fourgon
            Multiplicateur = 2.5,     -- 1.0.5 : une mallette volée dans un fourgon soufflé vaut 2,5 × sa valeur…
            MalletteMin    = 3000,    -- … et au moins 3 000 €
            -- 1.0.7 (21/12) : réserve de fonds toujours à bord pendant une tournée (décision de l'utilisateur :
            -- « 25 000 à 35 000 € »). Elle ne se décharge pas, ne compte pas dans la paie du convoyeur,
            -- n'est pas majorée par le Multiplicateur et disparaît à la fin de la tournée.
            Reserve = { Min = 25000, Max = 35000, Mallettes = 3 },
        },
        SalleForte = {
            PoliceMin = 3, Compte = 20, Delai = 3600,
            Minimum = 0,              -- 1.0.6 : contenu exigé pour poser la charge (0 = toujours braquable ; avant 5 000 €,
                                      -- la salle forte était presque toujours vide : contenu en mémoire, −50 % toutes les 30 min)
            MalletteMax = 10000,      -- 1.0.5 : butin réparti en mallettes de 10 000 € au plus (5 000 avant)
            Multiplicateur = 2,       -- 1.0.5 : butin = 2 × le contenu de la salle forte…
            ButinMin = 80000,         -- … et au moins 80 000 € (1.0.6, demande du 10/12 : gain de 80 000 € ; avant 20 000)
            Refermer = 600,           -- s avant que la porte soit remise en état
        },
    },
    SalleForte = {
        Plafond = 40000,
        Transfert = 1800,        -- toutes les 30 min, une part part à la banque centrale…
        PartTransfert = 0.5,     -- … la moitié
    },
}

