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

    -- Feux (remplace des réglages de DarkRP Fire System)
    Feux = {
        MaxTotal = 40,          -- feux en même temps sur toute la carte (addon : 250)
        MaxParDepart = 12,      -- feux d'un même départ (propagation comprise)
        Propagation = 90,       -- secondes entre deux propagations d'un feu (addon : 120)
        Extinction = 600,       -- un feu s'éteint seul au bout de (s)
        PenserServeur = 0.25,   -- intervalle de traitement serveur d'un feu (s) ; dégâts toutes les 0,5 s comme l'addon
        IgniterObjets = false,  -- les props qui touchent le feu s'enflamment (coûteux, et détruit les props des joueurs)
        Langue = "fr",
    },

    -- Effets client (niveau de détail)
    Client = {
        DistanceMax = 3500,     -- au-delà : ni particules ni son
        DistanceProche = 900,   -- en deçà : flammes plus denses + fumée
        PasProche = 0.2,        -- secondes entre deux flammes (proche) ; addon : 0,25 partout
        PasLoin = 0.45,         -- (loin)
        Fumee = true,
        Son = "ambient/fire/fire_med_loop1.wav",
        DistanceSon = 1400,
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

    -- Véhicules lp_glide qui explosent (lp_glide v176 : hook LPGlide_Explosion)
    Vehicules = {
        Chance = 40,            -- % de chances que l'épave prenne feu
        Feux = { 2, 3 },
    },

    -- Lance à incendie (Weapons DLC) : utilisable près de ces véhicules lp_glide (engins avec citerne)
    Lance = {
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

