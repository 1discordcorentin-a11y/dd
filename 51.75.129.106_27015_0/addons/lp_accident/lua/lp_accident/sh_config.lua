-- oink.industries
-- lua source: addons/lp_accident/lua/lp_accident/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_accident : réglages (partagés)

    Toutes les vitesses sont en km/h PERDUS DANS LE CHOC, pas la vitesse au compteur :
    foncer dans un mur à 80 km/h en fait perdre environ 80 ; frotter une glissière à 130 km/h, presque rien.
    Pour connaître la valeur d'un vrai choc : commande lp_accident_mesure (voir README).

    Une « courbe » s'écrit { à partir de, valeur à ce seuil, valeur au plafond } :
    rien en dessous du seuil, puis la valeur monte régulièrement jusqu'à Plafond.
---------------------------------------------------------------------------]]
LPAccident.Config = {
    Actif    = true,

    -- les quatre niveaux (le nom sert aux messages et au journal du staff)
    Niveaux  = {
        { nom = "Accrochage",          depuis = 20  },      -- 1 : secousse, vision brouillée un instant
        { nom = "Accident",            depuis = 45  },      -- 2 : sonné, le moteur cale
        { nom = "Accident grave",      depuis = 80  },      -- 3 : blessé, longtemps sonné
        { nom = "Accident très grave", depuis = 120 },      -- 4 : perte de connaissance
    },
    Plafond  = 160,                 -- km/h perdus : tous les effets sont au maximum

    -- courbes { à partir de (km/h), valeur au seuil, valeur au plafond }
    Sonne    = { 20,  1.5, 16 },    -- secondes de vision trouble
    Calage   = { 45,  4,   16 },    -- secondes de moteur verrouillé (false = ne jamais caler) ; 1.1.1 : était { 45, 6, 25 }
    Degats   = { 20,  0,   85 },    -- points de vie perdus, avant le côté du choc et la protection (false = aucun)
    Noir     = { 100, 1,   6  },    -- secondes de perte de connaissance : écran noir, impossible de sortir (false = jamais)

    -- côté du choc : part des dégâts reçue par les occupants
    Cote     = {
        avant = 1, arriere = 0.6,           -- choc frontal ; percuté par l'arrière
        flanc = 1.25, flancOppose = 0.8,    -- occupant assis du côté du choc ; assis de l'autre côté
        dessus = 1.2, dessous = 0.5,        -- tonneau (toit) ; retombée sur les roues
    },
    DeuxRoues  = 1.5,               -- les deux-roues ne protègent pas : dégâts multipliés
    -- véhicules qui protègent mieux (ou moins bien) leurs occupants : classe → part des dégâts
    Protection = {
        ["lp_gl_m_vehicules_titus"] = 0.5,
        ["lp_gl_m_w4nou_pvp_raid"]  = 0.5,
        ["lp_gl_m_lucifer_brinks"]  = 0.6,
    },
    Mortel   = false,               -- false : un accident ne tue jamais, il laisse au moins VieMini
    VieMini  = 10,

    Fenetre  = 0.2,                 -- secondes : les chocs d'un même accident (rebonds, tonneau) sont additionnés
    Delai    = 1.5,                 -- secondes avant qu'un même véhicule puisse compter un nouvel accident

    -- types de véhicules Glide concernés : 1 voiture, 2 deux-roues (3 hélicoptère, 4 avion, 5 char, 6 bateau)
    Types    = { [1] = true, [2] = true },
    Exemptes = {},                  -- classes jamais concernées, par exemple { ["lp_gl_..."] = true }

    Son      = 36,                  -- sifflement dans les oreilles à partir du niveau 2 (filtre du jeu 35, 36 ou 37) ; false = aucun
    Coeur    = true,                -- battements de cœur à partir du niveau 3
    Message  = true,                -- message aux occupants à partir du niveau 2
    Journal  = 3,                   -- journal du staff (catégorie « véhicule ») à partir de ce niveau ; false = jamais
}

