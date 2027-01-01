-- oink.industries
-- lua source: addons/lp_bar/lua/lp_bar/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_bar : configuration (partagée client + serveur)
    Distances en unités du jeu (100 ≈ 1,9 m). Prix PROVISOIRES (à caler sur l'économie du serveur).
---------------------------------------------------------------------------]]
LPBar.Config = {
    Metier    = "Barman",                 -- nom exact du métier dans jobs.lua
    Categorie = "Bar",                    -- catégorie F4 (créée par l'addon, visible des barmans seulement)
    -- 2.0.0 : la caisse (encaissement, carte, prix, stock, ouverture) et la station de préparation sont deux objets
    -- achetés et posés séparément.
    Comptoir  = {
        Nom = "Caisse du bar", Prix = 1500, Commande = "acheterbar",
        Modele = "models/libertyparis/bar/caisse.mdl",                -- pack Workshop « Liberty Paris - Bar »
        Secours = "models/props_c17/cashregister01a.mdl",             -- tant que le pack n'est pas installé
    },

    StationObjet = {
        Nom = "Station de préparation", Prix = 2500, Commande = "acheterstation", Taille = Vector(44, 68, 0),   -- 2.0.4 : taille dessinée du plateau (u)
        Modele = "models/libertyparis/bar/station.mdl",               -- plan de travail (pack), tireuse etc. dessinés dessus
        Secours = "models/hunter/plates/plate1x1.mdl",
    },

    -- 2.0.0 : tickets de caisse (le barman tape le ticket, le client paie en espèces ou par carte)
    Ticket = {
        Lignes   = 10,     -- lignes au plus
        QteMax   = 20,     -- quantité au plus par ligne
        TotalMax = 5000,   -- € au plus par ticket
        Expire   = 300,    -- s : ticket non payé → annulé
    },

    Distance            = 110,   -- E sur le comptoir ou sur un verre
    DistancePreparation = 140,   -- le barman doit rester à moins de ça du comptoir pendant la préparation
    FileMax             = 8,     -- commandes en attente au plus par comptoir
    VerresMax           = 8,     -- 1.2.0 : verres posés au plus sur un comptoir (en attente d'être pris)
    DistanceClient      = 400,   -- 1.2.0 : clients proposés au barman (et vérifiés) dans ce rayon autour du comptoir
    AttenteVerre        = 180,   -- s : verre non récupéré → retiré, dose rendue au stock
    AttenteSol          = 300,   -- 2.3.0 : s avant qu'un verre lâché par terre disparaisse
    Sac                 = { Active = true },   -- 2.3.0 : boissons rangées dans le sac à dos (lp_inventaire), touche R
    CommandeExpire      = 300,   -- s : commande jamais préparée → annulée
    StockMax            = 90,    -- doses au plus par famille

    -- réassort (acheté par le barman depuis son comptoir : l'argent sort du jeu)
    Familles = {
        { id = "biere",  nom = "Fût de bière",     doses = 30, prix = 450 },
        { id = "soft",   nom = "Caisse de softs",  doses = 30, prix = 300 },
        { id = "alcool", nom = "Caisse d'alcools", doses = 20, prix = 700 },
    },

    -- modèles : pack Workshop « Liberty Paris - Bar » (models/libertyparis/bar/) ; « secours » = modèle HL2 utilisé
    -- tant que le pack n'est pas installé (aucune erreur rouge si le pack manque).
    Workshop = "",                        -- ID du pack Workshop une fois publié (resource.AddWorkshop)

    -- la carte : l'ordre sert d'identifiant réseau (ajouter en fin de liste, ne pas réordonner)
    -- prix = prix par défaut ; le barman le règle entre min et max. alcool = g/L ajoutés pour le verre entier.
    Boissons = {
        { id = "cafe",     nom = "Café",            famille = "soft",   prix = 40,  min = 15, max = 150, prep = 4, gorgees = 3, alcool = 0,
          modele = "models/libertyparis/bar/cafe.mdl", secours = "models/props_junk/garbage_coffeemug001a.mdl", son = "ambient/water/rain_drip1.wav" },
        { id = "coca",     nom = "Coca",            famille = "soft",   prix = 50,  min = 15, max = 150, prep = 3, gorgees = 4, alcool = 0,
          modele = "models/libertyparis/bar/canette.mdl", secours = "models/props_junk/PopCan01a.mdl",               son = "ambient/water/drip2.wav" },
        { id = "diabolo",  nom = "Diabolo menthe",  famille = "soft",   prix = 50,  min = 15, max = 150, prep = 4, gorgees = 4, alcool = 0,
          modele = "models/libertyparis/bar/diabolo.mdl", secours = "models/props_junk/garbage_glassbottle003a.mdl", son = "ambient/water/drip3.wav" },
        { id = "biere",    nom = "Bière pression",  famille = "biere",  prix = 90,  min = 20, max = 300, prep = 5, gorgees = 5, alcool = 0.25,
          modele = "models/libertyparis/bar/pinte.mdl", secours = "models/props_junk/garbage_glassbottle001a.mdl", son = "ambient/water/water_spray1.wav" },
        { id = "vin",      nom = "Verre de vin",    famille = "alcool", prix = 110, min = 40, max = 350, prep = 4, gorgees = 4, alcool = 0.25,
          modele = "models/libertyparis/bar/vin.mdl", secours = "models/props_junk/garbage_glassbottle002a.mdl", son = "ambient/water/drip1.wav" },
        { id = "pastis",   nom = "Pastis",          famille = "alcool", prix = 110, min = 40, max = 350, prep = 4, gorgees = 3, alcool = 0.3,
          modele = "models/libertyparis/bar/pastis.mdl", secours = "models/props_junk/garbage_glassbottle003a.mdl", son = "ambient/water/drip4.wav" },
        { id = "whisky",   nom = "Whisky",          famille = "alcool", prix = 160, min = 40, max = 450, prep = 4, gorgees = 3, alcool = 0.35,
          modele = "models/libertyparis/bar/whisky.mdl", secours = "models/props_junk/GlassBottle01a.mdl",          son = "ambient/water/drip2.wav" },
        { id = "cocktail", nom = "Cocktail maison", famille = "alcool", prix = 200, min = 60, max = 600, prep = 7, gorgees = 5, alcool = 0.4,
          modele = "models/libertyparis/bar/cocktail.mdl", secours = "models/props_junk/garbage_glassbottle003a.mdl", son = "ambient/water/water_splash1.wav", renommable = true },
    },
    NomCocktailMax = 24,

    -- 2.0.0 : station de préparation (objet à part). Repère de la STATION : +X vers le client, +Y à gauche du barman,
    -- Z vers le haut, 0 = dessus du plan de travail. Tireuse, machine à café et seau sont dessinés par les clients.
    Station = {
        Afficher  = true,                                   -- tireuse, machine à café et seau toujours visibles sur la station
        Distance  = 1200,                                   -- au-delà : station et préparation pas dessinées
        Hauteur   = 0.8,                                    -- épaisseur du plan de travail (le dessus = 0 des recettes)
        -- 2.0.3 : plan de travail 44 × 68 u ; chaque objet à au moins 2 u du bord et des autres (machine poignée comprise)
        Plan      = Vector(4, -14, 0),                      -- plan de travail (verres, bouteilles)
        Tireuse   = { Pos = Vector(-8, 2, 0), Ang = Angle(0, 0, 0) },
        Cafe      = { Pos = Vector(-4, 23, 0), Ang = Angle(0, 0, 0) },
        CafeBec     = Vector(0.1, 0, 7.4),                  -- dans le repère de la machine
        CafePlateau = Vector(0.3, 0, 4.72),
        Seau      = Vector(-14, -26, 0),
        -- places des verres servis (8 = VerresMax), au bord côté client
        Service   = { Vector(17.5, -29, 0), Vector(17.5, -23, 0), Vector(17.5, -17, 0), Vector(17.5, -11, 0),
                      Vector(17.5, -5, 0), Vector(17.5, 1, 0), Vector(17.5, 7, 0), Vector(17.5, 13, 0),
                      -- 2.3.1 : les mêmes de l'autre côté (9 à 16). Le serveur prend le bord OPPOSÉ au barman
                      -- (côté clients, quel que soit le sens de la station), en partant du milieu.
                      Vector(-17.5, -29, 0), Vector(-17.5, -23, 0), Vector(-17.5, -17, 0), Vector(-17.5, -11, 0),
                      Vector(-17.5, -5, 0), Vector(-17.5, 1, 0), Vector(-17.5, 7, 0), Vector(-17.5, 13, 0) },
        ServiceExclues = { [9] = true, [10] = true },   -- 2.3.1 : places sous le seau à glace (-14, -26)
    },

    -- verre en main (réglage en jeu : lp_bar_reglage vue|main x y z tangage lacet roulis, puis recopier ici)
    -- Vue  : 1re personne, mains du modèle c_grenade (grenade cachée) ; repère caméra (avant, gauche, haut) = CENTRE du verre ; il suit le bras pendant la gorgée.
    -- Main : 3e personne, autour de l'attache « anim_attachment_RH » (avant, gauche, haut dans le repère du joueur).
    -- Gorgee : le verre monte à la bouche (1re personne : le bras entier monte ; 3e : bras levés + verre incliné à la bouche).
    Tenue = {
        Vue  = { Pos = Vector(28, -5.4, -5.6), Ang = Angle(0, 0, 0) },   -- 2.0.1 : centre du verre au repos (repère caméra) ; ensuite il suit l'os de la main
        Main = { Pos = Vector(1.2, 0.4, -1.0), Ang = Angle(0, 0, 0) },
        Gorgee = { Duree = 1.6, Monte = 3.2, Recul = 2.5, Inclinaison = 32, InclinaisonVerre = 55 },
    },

    -- alcoolémie (g/L de sang) : baisse de Elimination g/L par minute de jeu (≈ une bière en 6 min)
    -- 2.1.0 : effets plus tôt et plus forts. 3 verres de vin d'affilée ≈ 0,65 g/L → ivresse nette (« Fort »).
    --   Effets 0,3 : éméché (flou, léger tangage) · Fort 0,6 : ivre (vision double, l'écran tangue, on marche de travers)
    --   TresFort 1,2 : ivre mort (vision double forte, voiles noirs, trébuche) · Max 3,0
    Alcool = { Elimination = 0.025, Legal = 0.5, Delit = 0.8, Effets = 0.3, Fort = 0.6, TresFort = 1.2, Max = 3.0 },

    -- 2.2.0 : soif. Ne baisse que si un Barman est connecté (en métier). 100 → 0 en Duree min ; à 0 : Degats PV
    -- toutes les Intervalle s (on peut en mourir). Chaque verre désaltère : Soft (softs, café) ou Alcool (le reste),
    -- réparti sur ses gorgées. Basse : alerte et chiffre en rouge dans le HUD.
    -- 2.3.5 : Remontee = true → quand il n'y a plus aucun Barman en ville, la soif remonte toute seule jusqu'à 100,
    -- à la vitesse où elle baissait (100 en Duree min). DureeRemontee = minutes pour une autre vitesse (nil = Duree).
    -- Remontee = false : elle reste figée, comme avant.
    -- 2.3.6 (29/12) : Duree 40 → 50 min (la remontée sans barman suit : 50 min aussi).
    Soif = { Active = true, Duree = 50, Intervalle = 10, Degats = 3, Basse = 20, Soft = 40, Alcool = 25,
             Remontee = true, DureeRemontee = nil },

    -- éthylotest (police) : viser le conducteur à moins de Distance, rester proche pendant Duree s
    Ethylotest = { Classe = "lp_ethylotest",
                   Modele = "models/libertyparis/bar/ethylotest.mdl", Secours = "models/props_lab/reciever01d.mdl", Distance = 100, Garde = 150, Duree = 4, Delai = 6,
                   Vue = { Pos = Vector(27, -5.4, -9.0), Ang = Angle(-10, 180, 0) },   -- 2.1.2 : 1re personne, bas de l'appareil au repos (repère caméra), puis suit la main
                   Dotation = { "police", "commissaire" } },   -- corps lp_police qui le reçoivent (tous grades)
}

