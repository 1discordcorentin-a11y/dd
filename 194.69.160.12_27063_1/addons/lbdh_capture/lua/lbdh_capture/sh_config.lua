-- oink.industries
-- lua source: addons/lbdh_capture/lua/lbdh_capture/sh_config.lua
--[[ LBDH Capture - configuration (partagée serveur / client).

     Depuis le 24/10, les points, leurs secteurs, les bases et l'ordre de
     chaque map se règlent EN JEU avec l'outil des points (data/lbdh_capture/
     points/<map>.json). Les listes `Maps` ci-dessous ne servent plus qu'une
     fois : quand une map n'a pas encore de fichier, ses points sont repris de
     mg_ctf (data/mg_ctf/<map>/) et rangés dans ces secteurs d'après leur nom. ]]

LBDH_Capture = LBDH_Capture or {}
local C = LBDH_Capture

C.Config = {
    -- Camps (lus sur le champ `side` du job : US = Alliés, ALL = Axe) -> habillage.
    Factions = {
        ["Alliés"] = {
            label    = "ALLIÉS",
            regiment = "2nd ARMORED DIVISION",
            couleur  = Color(85, 136, 198),
            claire   = Color(156, 196, 244),
            insigne  = "etoile",
        },
        ["Axe"] = {
            label    = "AXE",
            regiment = "17. SS-PANZERGRENADIER",
            couleur  = Color(197, 70, 68),
            claire   = Color(224, 122, 120),
            insigne  = "croix",
        },
    },
    Neutre = { label = "NEUTRE", couleur = Color(154, 154, 154), claire = Color(200, 200, 200) },

    --[[ Ordre de capture par secteurs.
         `depart` = camp dont la base touche le secteur 1 ; l'autre camp
         attaque depuis le dernier secteur. Un camp ne peut prendre un
         secteur que si le secteur voisin, de son côté, lui appartient
         entièrement. Une zone d'un secteur verrouillé ne se capture pas. ]]
    Maps = {
        -- Cavigny v1.5 : 18 points posés le 21/09/2026, 6 secteurs de 3.
        -- Ordre donné le 21/09 : US Verger > Cavigny > Ferme de l'Orangerie >
        -- Clos Bessin > Station 44 > Pont Hébert ; les Allemands l'inverse.
        -- Limites relevées sur sa carte peinte (cavigny-secteurs/LISEZMOI.txt).
        -- Bases : US au sud-ouest (complexe aux toits rouges), Axe au sud-est.
        ["rp_cavigny_v1_5"] = {
            titre  = "Cavigny",
            ordre  = true,
            depart = "Alliés",
            bases  = { ["Alliés"] = Vector(-8300, 13400, 500), ["Axe"] = Vector(-10750, -8830, 500) },
            secteurs = {
                { nom = "Verger",               zones = { "Bois Saint-Sylvestre", "Maison du bûcheron", "Verger Saint-Marc" } },
                { nom = "Cavigny",              zones = { "Centre-ville de Cavigny", "Eglise de Cavigny", "Parc de Cavigny" } },
                { nom = "Ferme de l'Orangerie", zones = { "Bois de Cavigny", "Ferme de l'Orangerie", "Grange de l'Orangerie" } },
                { nom = "Clos Bessin",          zones = { "Clos Bessin", "Colline 111", "Silo du Clos Bessin" } },
                { nom = "Station 44",           zones = { "Bunker 44", "Colline 344", "Tranchée 677" } },
                { nom = "Pont Hébert",          zones = { "Café de Normandie", "Entrée de Pont-Hébert", "Jardins de Cavigny" } },
            },
        },
        ["rp_cavigny_v1"] = { alias = "rp_cavigny_v1_5" },

        -- Coutances : ses 5 secteurs (carte du 11/09/2026). Les zones du
        -- serveur portent encore les anciens noms ; les nouveaux sont acceptés.
        ["rp_coutances_remaster"] = {
            titre  = "Coutances",
            ordre  = true,
            depart = "Axe",
            bases  = { ["Axe"] = Vector(-12000, 10000, -400), ["Alliés"] = Vector(12500, -10500, 900) },
            secteurs = {
                { nom = "Vallée de la Soulles", zones = { { "Hameau du Calvaire", "La ville détruite" }, { "Ferme du Bas-Pré", "La maison" }, { "Le Corps de Ferme", "Grange du Clos" } } },
                { nom = "Route du Sud",         zones = { { "Château d'eau", "Zone Forêstière" }, { "Villa des Pommiers", "Maison de Stauffen" }, { "Poste de contrôle", "Le Village Occupé" } } },
                { nom = "Viaduc de la Soulles", zones = { { "Le Viaduc de la Soulles", "Viaduc de la Soulles" } } },
                { nom = "Plateau de la Roque",  zones = { "Manoir de la Roque", "Verger de la Roque", { "Le Site du Crash", "L'avion écrasé" } } },
                { nom = "Plateau de la Mare",   zones = { { "La Ferme de la Mare", "Les Ruines", "Ferme de la Mare" }, { "La Maison des Frères", "La Maison des Pommes", "Maison des Frênes" }, { "Les Trois-Chemins", "Le Petit Village" } } },
            },
        },
    },

    -- Poste de garde posé autour de chaque mât (props serveur pour la
    -- couverture, décor client). niveau : "complet", "leger" (sacs, panneau,
    -- lanterne) ou "aucun". `exclure` : noms de zones sans poste (intérieurs).
    Postes = {
        niveau  = "aucun",   -- 30/09 : postes retirés à sa demande
        rayon   = 100,
        exclure = {},
    },

    -- Outil des points : groupes autorisés (les mêmes que mg_ctf), en plus des superadmins.
    Editeurs = { superadmin = true, super_admin = true, developpeur = true },

    -- HUD (client).
    HUD = {
        BoussolePortee      = 150,  -- mètres : points affichés dans la boussole en deçà
        FilDuree            = 11,   -- secondes d'affichage d'une ligne du fil
        BanniereDuree       = 5,
        UnitesParMetre      = 52.49, -- 1 m = 52,49 unités Source (1 u = 1,905 cm)
    },

    -- Carte M (client). Fond au choix de chaque joueur dans la carte ; celui-ci
    -- sert par défaut. Limites de secteurs : cl_carte_<map>.lua (dessinées),
    -- sinon cellules autour des points.
    Carte = {
        Touche    = KEY_M,
        Fond      = "photo",    -- "photo", "reco" ou "etatmajor"
        ZoomMax   = 5,          -- multiple du cadrage d'ouverture
    },

    -- Sons (client). Fichiers dans sound/lbdh_capture/, livrés par le pack
    -- Workshop « Content PR LBDH ». Absents chez un joueur = silence.
    -- 30/09 : seuls les secteurs pris / perdus sonnent encore (plus rien à
    -- l'entrée d'une zone, à la contestation, aux quarts, à la prise d'un
    -- simple point, à la perte d'un point ni au bilan de manche). Une clé
    -- absente = silence : il suffit de la remettre pour rendre un son.
    Sons = {
        secteur     = { ["Alliés"] = { "clairon_assembly", 0.55 }, ["Axe"] = { "cor_axe", 0.7 } },
        secteur_perdu = { ["Alliés"] = { "clairon_retreat", 0.55 }, ["Axe"] = { "cloche", 0.7 } },
        -- Capture entendue au mât par tous ceux qui sont à moins de cette
        -- distance (unités), atténuée ; au-delà, seul le camp qui prend l'entend.
        distanceMat = 5000,
    },
}

