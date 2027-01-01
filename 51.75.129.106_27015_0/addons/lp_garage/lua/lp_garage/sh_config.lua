-- oink.industries
-- lua source: addons/lp_garage/lua/lp_garage/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_garage : configuration (partagée client + serveur)
    Distances en unités (1 u ≈ 1,9 cm). Durées en secondes. Montants en €.
    Prix aux paliers validés le 22/10 (référence 3 000 €/h, à recaler avec l'économie) :
      populaire 6 000-12 000 € · familiale / utilitaire 15 000-30 000 € · prestige 45 000-60 000 €
---------------------------------------------------------------------------]]
LPGarage.Config = {
    ------------------------------------------------------------ règles
    MaxSortis      = 3,        -- véhicules personnels sortis en même temps (1 le 22/10, 3 le 13/11)
    MaxPossedes    = 6,        -- véhicules possédés par personnage (proposé)
    -- 1.11.7 (30/12) : suggestion « Emplacements Garage perso » : 6 pour tous, 8 pour les VIP et VIP+ (statut lp_vip).
    -- Un joueur dont le VIP a expiré garde ses véhicules, mais n'en achète plus tant qu'il dépasse MaxPossedes.
    MaxPossedesVIP = 8,
    Revente        = 0.5,      -- part du prix d'achat rendue à la revente
    -- 1.9.7 (21/11) : frais de fourrière plafonnés (toutes causes : fourrière de police, véhicule volé retrouvé…, cumul compris)
    FourriereMax   = 2000,     -- € au plus à payer pour récupérer un véhicule
    FourrierePart  = 0.10,     -- et jamais plus que cette part du prix du véhicule (10 %)
    -- 1.9.9 (24/11) : 0 = véhicules personnels JAMAIS rangés pour abandon (demande de l'utilisateur).
    -- Remettre 20 * 60 pour revenir à l'ancien comportement (rangé après 20 min sans personne dedans).
    -- Toujours rangés : déconnexion / changement de personnage du propriétaire. Véhicules de service : NettoyageService.
    Nettoyage      = 0,
    NettoyageTick  = 60,       -- fréquence de la vérification (liste des véhicules sortis seulement)

    ------------------------------------------------------------ distances
    PNJDistance    = 160,      -- pour utiliser un PNJ (et garder la fenêtre ouverte)
    PlacesRayon    = 3000,     -- places de stationnement rattachées à un PNJ (les plus proches d'abord)
    PlaceLibre     = 100,      -- rayon autour du centre de la place qui doit être vide (joueurs, véhicules, props)
    RangerRayon    = 1500,     -- un véhicule sorti peut être rangé s'il est à moins de ça du PNJ

    ------------------------------------------------------------ clés et coffre (lot 3, avancé le 23/10)
    ClesDistance   = 150,      -- œil → point visé sur le véhicule, pour verrouiller / déverrouiller / ouvrir (outil « Clés »)
    CoffreDistance = 220,      -- pour garder le coffre ouvert
    DoubleDistance = 300,      -- prêter un double : joueur à moins de ça du propriétaire
    CoffreSauvegarde = 3,      -- écriture regroupée du coffre (s après le dernier changement)
    -- 1.8.0 (03/11) : ouverture « à l'arrière » : se tenir derrière le véhicule, R (texte d'aide à l'écran), sans les clés
    CoffreArriere  = { Recul = 70, Avance = 25, Cote = 15 },   -- zone derrière le pare-chocs : jusqu'à Recul u derrière,
                                                               -- Avance u sur la caisse, largeur + Cote u de chaque côté
    -- 1.10.0 (08/12) : objets posés au sol (imprimantes, sacs de butin, caisses…) rangés directement depuis la fenêtre
    -- du coffre s'ils sont à moins de CoffreEntiteDistance u de l'arrière du véhicule ; sortis, ils sont posés là.
    CoffreEntiteDistance = 150,
    CoffreEntitesListe   = 8,     -- objets proposés au plus dans la fenêtre
    -- emplacements du coffre par catégorie (une pile ou une arme par emplacement) ; 0 = pas de coffre
    Coffre = { citadine = 4, berline = 6, suv = 6, sport = 3, utilitaire = 10, moto = 0 },

    ------------------------------------------------------------ kit anti-crevaison (lot 4, décision du 23/10)
    -- Objet (arme « lp_kit_crevaison », se range dans le sac) : viser une roue crevée d'un véhicule Glide à l'arrêt,
    -- maintenir clic gauche Duree secondes → la roue est réparée (Glide : roue:Repair()), le kit est consommé.
    -- Ranger le véhicule au garage le répare aussi (gratuit). Vendu dans le menu F4 (voir README : entities.lua).
    Kit = {
        Arme     = "lp_kit_crevaison",
        Modele   = "models/libertyparis/vehicules/lp_kit_crevaison.mdl",   -- pack « lp_herse_contenu »
        Duree    = 8,       -- secondes à maintenir clic gauche
        Distance = 110,     -- œil → point visé
        Roue     = 60,      -- point visé → centre de la roue crevée la plus proche
        Bouger   = 40,      -- vitesse du joueur au-delà de laquelle la réparation s'arrête
        VehiculeArret = 30, -- vitesse du véhicule au-delà de laquelle on ne peut pas réparer
        -- placements en main (essai en jeu : lp_garage_modele_reglage <kit_main|kit_vue> x y z pitch yaw roll [échelle])
        -- 1re personne : repère = caméra au repos (avant, gauche, haut) ; 23/10 : bombe dans la paume, plus petite et plus loin
        EnMain = { Pos = Vector(1, -1, -3), Ang = Angle(0, 0, 0), Echelle = 1 },
        Vue    = { Pos = Vector(26, -5.4, -10.8), Ang = Angle(0, 30, 0), Echelle = 1 },   -- 23/10 : plus bas et plus loin, la main tient le milieu de la bombe
    },

    ------------------------------------------------------------ PNJ
    ModeleConcession = "models/player/group01/male_02.mdl",
    ModeleGarage     = "models/player/group03/male_04.mdl",
    ModeleService    = "models/player/police.mdl",

    ------------------------------------------------------------ teintes proposées (blanc = couleurs d'origine du modèle)
    Couleurs = {
        { "Origine",          255, 255, 255 },
        { "Noir",              40,  40,  44 },
        { "Gris acier",       120, 124, 130 },
        { "Argent",           190, 192, 196 },
        { "Bleu nuit",         40,  60, 110 },
        { "Bleu France",       60, 100, 190 },
        { "Rouge",            170,  40,  40 },
        { "Bordeaux",         110,  30,  45 },
        { "Vert anglais",      40,  85,  60 },
        { "Sable",            200, 180, 140 },
        { "Orange",           215, 120,  40 },
        { "Jaune",            220, 190,  60 },
    },

    ------------------------------------------------------------ concession unique (décision du 23/10)
    -- Une seule concession civile, classée par type (Voitures, Deux-roues, Utilitaires) puis par prix croissant
    -- (le tri est fait automatiquement : l'ordre des lignes ci-dessous n'a pas d'importance).
    -- vehicules : { classe Glide, nom affiché (nil = nom de l'addon), prix, catégorie du coffre, type }
    -- catégories (coffre) : citadine 4, berline 6, suv 6, sport 3, utilitaire 10, moto 0 (voir Coffre)
    -- Les anciens PNJ posés avec un autre id (populaire, familiale…) ouvrent cette concession.
    Types = {
        { id = "voiture",    nom = "Voitures" },
        { id = "deux_roues", nom = "Deux-roues" },
        { id = "utilitaire", nom = "Utilitaires" },
    },
    Concessions = {
        {
            id = "liberty", nom = "Liberty Motors", sous = "Voitures, deux-roues et utilitaires",
            vehicules = {
                ---------------------------------------------- voitures
                { "lp_gl_civil_citroen_c1",                     "Citroën C1",               6000,   "citadine", "voiture" },
                { "lp_gl_civil_renault_zoe",                    "Renault Zoé",              7500,   "citadine", "voiture" },
                { "lp_gl_civil_renault_clio_4",                 "Renault Clio IV",          8000,   "citadine", "voiture" },
                { "lp_gl_civil_peugeot_308_2",                  "Peugeot 308",              9500,   "berline",  "voiture" },
                { "lp_gl_civil_volkswagen_new_beetle_converti", "Volkswagen Beetle cabriolet", 10000, "citadine", "voiture" },
                { "lp_gl_civil_vw_touran",                      "Volkswagen Touran",        11000,  "berline",  "voiture" },
                { "lp_gl_civil_dacia_duster_2018",              "Dacia Duster",             12000,  "suv",      "voiture" },
                { "lp_gl_civil_mercedes_benz_classe_a_2019",    "Mercedes Classe A",        15000,  "berline",  "voiture" },
                { "lp_gl_civil_peugeot_508_gt_2011",            "Peugeot 508 GT (2011)",    16000,  "berline",  "voiture" },
                { "lp_gl_civil_peugeot_308_gti_2011",           "Peugeot 308 GTi",          18000,  "berline",  "voiture" },
                { "lp_gl_civil_vw_passat_variant_r_line",       "Volkswagen Passat R-Line", 20000,  "berline",  "voiture" },
                { "rs2",                                        "Audi RS2 Avant",           21000,  "berline",  "voiture" },
                { "lp_gl_civil_peugeot_508_gt_2019",            "Peugeot 508 GT (2019)",    22000,  "berline",  "voiture" },
                { "lp_gl_civil_ds_7_crossback_2018",            "DS 7 Crossback",           25000,  "suv",      "voiture" },
                { "m330",                                       nil,                        27000,  "berline",  "voiture" },  -- à vérifier
                { "lp_gl_civil_land_rover_range_rover_evoque",  "Range Rover Evoque",       28000,  "suv",      "voiture" },
                -- 10/11 : « aleutian_glide » (GTA V Vapid Aleutian) retiré de la concession à la demande de l'utilisateur
                { "ttrs",                                       "Audi TT RS",               32000,  "sport",    "voiture" },
                { "x5",                                         nil,                        35000,  "suv",      "voiture" },  -- à vérifier
                { "q7",                                         "Audi Q7 V12 TDI",          38000,  "suv",      "voiture" },
                { "m510",                                       nil,                        40000,  "berline",  "voiture" },  -- à vérifier
                -- 1.11.3 (25/12) : BMW M2 Coupé (RitzCars + pack de textures partagées ; conversion Glide : lp_glide v215)
                { "lp_gl_civil_bmw_m2",                         "BMW M2 Coupé",             42000,  "sport",    "voiture" },
                { "lp_gl_civil_peugeot_205_turbo_16_1984",      "Peugeot 205 Turbo 16",     45000,  "sport",    "voiture" },
                { "m4",                                         nil,                        45000,  "sport",    "voiture" },  -- à vérifier
                { "lp_gl_civil_toyota_land_cruiser_200_13_bla", "Toyota Land Cruiser",      46000,  "suv",      "voiture" },
                { "lp_gl_civil_cadillac_escalade_2012",         "Cadillac Escalade",        48000,  "suv",      "voiture" },
                { "lp_gl_civil_nissan_skyline_r34",             "Nissan Skyline R34",       52000,  "sport",    "voiture" },
                -- 1.11.2 (24/12) : Dodge Challenger SRT8 392 (Exidnost, Workshop 3806765260 ; conduite : lp_glide v214)
                { "exid_dodge_challenger_srt8_392",             "Dodge Challenger SRT8 392", 55000, "sport",    "voiture" },
                { "lp_gl_civil_mercedes_amg_g_63_19",           "Mercedes-AMG G 63",        58000,  "suv",      "voiture" },
                { "lp_gl_civil_2017_nissan_gt_r_nismo",         "Nissan GT-R Nismo",        60000,  "sport",    "voiture" },
                -- 1.9.13 (06/12) : Audi RS6 Avant (lp_glide v205) ; coffre de break (6 places, comme une berline)
                { "lp_gl_civil_audi_rs6",                       "Audi RS6 Avant",           62000,  "berline",  "voiture" },
                { "507",                                        nil,                        70000,  "sport",    "voiture" },  -- à vérifier
                { "r8spyder20",                                 "Audi R8 Spyder V10",       95000,  "sport",    "voiture" },
                { "lamurus18",                                  nil,                        120000, "suv",      "voiture" },  -- à vérifier
                { "lamaventador12",                             nil,                        150000, "sport",    "voiture" },  -- à vérifier
                { "lamreuvelto23",                              nil,                        180000, "sport",    "voiture" },  -- à vérifier
                ---------------------------------------------- deux-roues (pas de coffre)
                { "gtav_ped_cycles_bmx",                        "BMX",                      300,    "moto",     "deux_roues" },
                { "glide_2023xmax",                             nil,                        3500,   "moto",     "deux_roues" },  -- à vérifier
                { "gtav_blazer",                                "Quad Blazer",              4500,   "moto",     "deux_roues" },
                { "gtav_sanchez",                               "Moto cross Sanchez",       5000,   "moto",     "deux_roues" },
                { "gtav_wolfsbane",                             "Custom Wolfsbane",         7000,   "moto",     "deux_roues" },
                { "gtav_bati801",                               "Sportive Bati 801",        9000,   "moto",     "deux_roues" },
                ---------------------------------------------- utilitaires
                { "lp_gl_civil_peugeot_expert_2017",            "Peugeot Expert",           15000,  "utilitaire", "utilitaire" },
                { "gtav_speedo",                                "Fourgon Speedo",           16000,  "utilitaire", "utilitaire" },
                { "lp_gl_civil_renault_trafic_3_p",             "Renault Trafic",           17000,  "utilitaire", "utilitaire" },
                { "lp_gl_civil_mercedes_sprinter_swb",          "Mercedes Sprinter",        20000,  "utilitaire", "utilitaire" },
                { "lp_gl_civil_renault_master",                 "Renault Master",           22000,  "utilitaire", "utilitaire" },
                { "lp_gl_civil_vw_multivan",                    "Volkswagen Multivan",      26000,  "utilitaire", "utilitaire" },
            },
        },
    },
    ------------------------------------------------------------ garages de service (lot 2, décision du 23/10)
    -- Gratuits, 1 véhicule de service par agent (ou « max » par garage, 1.9.9), jamais sauvegardés (rendus au changement de métier,
    -- à la déconnexion, après NettoyageService sans personne dedans). Tous les agents du garage ont les clés.
    -- corps : corps lp_police autorisés (police, commissaire, raid) ; ou categories : catégories de métiers DarkRP (services civils).
    -- vehicules : { classe, nom affiché, spécialité exigée (nil = tous les agents), catégorie }
    -- La direction (commissaires, chef du RAID : « direction » dans lp_police) accède à tout son garage.
    NettoyageService = 10 * 60,
    ServiceDelai     = 20,        -- secondes entre deux sorties d'un même agent (véhicule détruit, abus)
    DirectionTout    = true,
    -- 1.10.4 (16/12) : véhicules d'une spécialité ouverts aussi à d'autres spécialités (BAC → Police judiciaire)
    SpecialitesAussi = { bac = { "pj" } },
    -- 1.11.0 (21/12) : « teintes » = spécialités dont les véhicules se sortent dans la couleur choisie
    -- (nuancier Couleurs ci-dessus, « Origine » = couleur d'usine du véhicule). Ex. teintes = { bac = true }.
    Services = {
        {
            id = "police", nom = "Garage de la Police nationale", sous = "Véhicules de service",
            max = 3,   -- 1.9.9 (24/11) : services de secours, jusqu'à 3 véhicules sortis par agent
            corps = { police = true, commissaire = true },
            modele = "models/player/mike/police_national_01.mdl",
            -- 1.10.4 (16/12) : rubrique « Officiers » (spécialité "officier" = officiers PN : Lieutenant stagiaire et plus, commissaires) ;
            -- les véhicules de la BAC sont aussi ouverts à la PJ (SpecialitesAussi plus bas).
            -- 1.11.5 (29/12) : spécialité CRS supprimée (lp_police 1.22.0) : rubrique et véhicules CRS retirés du garage.
            rubriques = { { nil, "Tous les agents" }, { "officier", "Officiers" }, { "cmp", "CMP" }, { "bac", "BAC · PJ" } },
            teintes = { bac = true },   -- 1.11.0 (21/12) : véhicules banalisés de la BAC dans la couleur choisie
            vehicules = {
                { "lp_gl_police_peugeot_508",        "Peugeot 508",                 nil,   "berline" },
                { "lp_gl_police_megane_4_estate",    "Renault Mégane IV Estate",    nil,   "berline" },
                { "lp_gl_police_peugeot_5008",       "Peugeot 5008",                nil,   "suv" },        -- 12/11 : modèle converti par nos soins
                { "lp_gl_police_skoda_octavia",      "Skoda Octavia",               nil,   "berline" },    -- 18/11 : modèle converti par nos soins
                { "lp_gl_police_touran",             "Volkswagen Touran",           nil,   "berline" },
                { "lp_gl_police_touran_prefecture",  "Volkswagen Touran Préfecture", "officier", "berline" },   -- 1.10.4 : officiers PN seulement
                { "lp_gl_police_citroen_berlingo",   "Citroën Berlingo",            nil,   "utilitaire" }, -- 1.8.4 (09/11)
                { "lp_gl_crs_trafic_mo_refl",        "Renault Trafic",              nil,   "utilitaire" }, -- 1.10.6 (17/12) : ouvert à tous les agents (n'est pas un véhicule CRS)
                { "lp_gl_police_moto_bmw_rt",        "BMW R 1200 RT",               "cmp", "moto" },
                { "lp_gl_police_moto_bmw_rt_2",      "BMW R 1200 RT (2)",           "cmp", "moto" },
                { "lp_gl_bac_passat",                "Volkswagen Passat",           "bac", "berline" },
                { "lp_gl_bac_passat_blanc",          "Volkswagen Passat (blanche)", "bac", "berline" },
                { "lp_gl_bac_passat_gris",           "Volkswagen Passat (grise)",   "bac", "berline" },
                { "lp_gl_bac_peugeot_308",           "Peugeot 308",                 "bac", "berline" },
                { "lp_gl_bac_renault_clio_4",        "Renault Clio IV banalisée",   "bac", "berline" }, -- 1.10.5 (16/12)
                { "lp_gl_bac_megane_4_estate",       "Renault Mégane IV banalisée", "bac", "berline" },
            },
        },
        {
            id = "raid", nom = "Garage du RAID", sous = "Véhicules d'intervention",
            max = 3,   -- 1.9.9 (24/11) : services de secours, jusqu'à 3 véhicules sortis par agent
            corps = { raid = true },
            modele = "models/mike/pariscity_roleplay/raid/male_01.mdl",
            rubriques = { { nil, "Opérateurs du RAID" } },
            vehicules = {
                { "lp_gl_raid_g63_banalisee",        "Mercedes G 63 banalisée",     nil, "suv" },
                { "lp_gl_raid_toyota_land_cruiser",  "Toyota Land Cruiser",         nil, "suv" },
                { "lp_gl_raid_volkswagen_multivan",  "Volkswagen Multivan",         nil, "utilitaire" },
                { "lp_gl_raid_renault_master_van",   "Renault Master",              nil, "utilitaire" },
                { "lp_gl_raid_pvp",                  "PVP (petit véhicule protégé)", nil, "utilitaire" },
                { "lp_gl_raid_titus",                "Titus (blindé)",              nil, "utilitaire" },
            },
        },
        -- 1.5.0 (23/10) : dépanneurs (métier civil, catégorie DarkRP « Dépannage » : pas de corps lp_police)
        {
            id = "depannage", nom = "Garage du dépannage", sous = "Véhicules de service",
            categories = { "Dépannage" },
            modele = "models/toju/hgg/adac/male_07.mdl",
            rubriques = { { nil, "Dépanneurs" } },
            vehicules = {
                -- 1.11.1 (21/12) : véhicules de l'addon feu_vert, qui remplace lp_depannage (l'ancienne Sprinter à plateau est retirée)
                { "feu_vert_d14", "Dépanneuse Renault D14", nil, "utilitaire" },
                { "feu_vert_master", "Assistance Renault Master", nil, "utilitaire" },
            },
        },
        -- 1.7.1 (28/10) : sapeurs-pompiers (catégorie DarkRP « Sapeurs-pompiers » : pompiers et chef)
        {
            id = "pompiers", nom = "Garage de la caserne", sous = "Engins de secours",
            max = 3,   -- 1.9.9 (24/11) : services de secours, jusqu'à 3 véhicules sortis par agent
            categories = { "Sapeurs-pompiers" },
            modele = "models/pt/male/parispom/parispom_01.mdl",
            rubriques = { { nil, "Sapeurs-pompiers" } },
            vehicules = {
                { "lp_gl_pompier_vsav",        "VSAV (secours et assistance aux victimes)", nil, "utilitaire" },
                { "lp_gl_pompier_ar",          "AR (ambulance de réanimation)",           nil, "utilitaire" },
                { "lp_gl_pompier_vtu",         "VTU Renault Master (tous usages)",        nil, "utilitaire" },
                { "lp_gl_pompier_duster_vlr",  "Dacia Duster VLR (liaison radio)",        nil, "suv" },
                { "lp_gl_pompier_vimp",        "VIMP (intervention polyvalente)",          nil, "utilitaire" },
                -- 1.9.12 (06/12) : FPTL Renault Midlum (lp_glide v204) à la place du FA
                { "lp_gl_pompier_fptl",        "FPTL (fourgon pompe-tonne léger)",         nil, "utilitaire" },
                { "lp_gl_pompier_ccf",         "CCF (camion-citerne feux de forêts)",      nil, "utilitaire" },
                -- 1.9.12 (06/12) : CD 2 renommé VSR à la demande du chef pompier (même véhicule)
                { "lp_gl_pompier_cd2",         "VSR (véhicule de secours routier)",        nil, "utilitaire" },
                { "lp_gl_pompier_epan",        "EPAN MAN (échelle pivotante)",             nil, "utilitaire" },
                -- 1.11.4 (26/12) : BEA Scania P360 (addon bspp_bea du dev, véhicule Glide hors lp_glide)
                { "bspp_bea_scania",           "BEA Scania P360 (bras élévateur aérien)",  nil, "utilitaire" },
            },
        },
        -- 1.7.3 (28/10) : agents de la DIR (catégorie DarkRP « DIR »)
        {
            id = "dir", nom = "Garage de la DIR", sous = "Véhicules d'intervention routière",
            max = 3,   -- 1.9.9 (24/11) : services de secours, jusqu'à 3 véhicules sortis par agent
            categories = { "DIR" },
            modele = "models/mike/dir_01.mdl",
            rubriques = { { nil, "Agents de la DIR" } },
            vehicules = {
                { "lp_gl_dir_trafic", "Renault Trafic DIR", nil, "utilitaire" },
                -- 1.9.10 (01/12) : déneigeuse (lp_deneigement) ; 1.9.11 : déneigeuse native lp_deneigeuse (lp_deneigement 2.0) pour la DIR et les agents de déneigement (catégorie « DIR »)
                { "lp_deneigeuse", "Déneigeuse (viabilité hivernale)", nil, "utilitaire", optionnel = true },
            },
        },
        -- 1.7.4 (28/10) : convoyeurs de fonds (catégorie DarkRP « Convoyeurs de fonds », lp_convoyeur)
        {
            id = "convoyeur", nom = "Garage du transport de fonds", sous = "Fourgon blindé",
            categories = { "Convoyeurs de fonds" },
            modele = "models/Humans/Group02/male_08.mdl",
            rubriques = { { nil, "Convoyeurs de fonds" } },
            vehicules = {
                { "lp_gl_civil_2003_mercedes_brinks_van", "Mercedes Brinks (fourgon blindé)", nil, "utilitaire" },
            },
        },
        -- 1.7.5 (29/10) : chauffeurs de bus (lp_bus) ; 1.7.6 : réservé au métier exact (le taxi est aussi dans « Transports »)
        {
            id = "bus", nom = "Dépôt de bus", sous = "Bus de la ligne",
            metiers = { "Chauffeur de bus" },
            modele = "models/Humans/Group02/male_04.mdl",
            rubriques = { { nil, "Chauffeurs de bus" } },
            vehicules = {
                { "lp_gl_civil_irisbus_citelis_3_portes", "Irisbus Citelis (3 portes)", nil, "utilitaire" },
            },
        },
        -- 1.7.6 (29/10) : chauffeurs de taxi (métier « Chauffeur de taxi », catégorie « Transports »)
        {
            id = "taxi", nom = "Station de taxis", sous = "Taxis G7",
            metiers = { "Chauffeur de taxi" },
            modele = "models/Humans/Group01/male_07.mdl",
            rubriques = { { nil, "Chauffeurs de taxi" } },
            vehicules = {
                { "lp_gl_civil_mercedes_e63_taxi_g7", "Mercedes E63 Taxi G7", nil, "berline" },
            },
        },
        -- 1.9.1 (14/11) : livreurs Liberty Eats (métier « Livreur », lp_livraison) — Honda PCX 125 (Glide, Workshop 3740498881)
        {
            id = "livraison", nom = "Garage Liberty Eats", sous = "Scooters de livraison",
            metiers = { "Livreur" },
            modele = "models/Humans/Group01/male_03.mdl",
            rubriques = { { nil, "Livreurs" } },
            vehicules = {
                { "glide_pcx", "Honda PCX 125", nil, "moto" },
            },
        },
        -- 1.7.7 (29/10) : véhicule de la mairie (catégorie DarkRP « Mairie » : Maire et Garde du maire)
        {
            id = "mairie", nom = "Garage de la mairie", sous = "Véhicule officiel",
            categories = { "Mairie" },
            modele = "models/Humans/Group01/male_02.mdl",
            rubriques = { { nil, "Maire et garde du maire" } },
            vehicules = {
                { "lp_gl_civil_pre_p508", "Peugeot 508 (mairie)", nil, "berline" },
            },
        },
    },

    -- 1.10.1 : coffre d'un véhicule verrouillé fermé à tous (propriétaire compris). true = les agents de police
    -- en service peuvent quand même l'ouvrir (fouille).
    CoffreVerrouillePolice = false,

    -- 1.11.6 (30/12) : un véhicule personnel rangé accidenté ressort dans le même état (carrosserie, moteur, pneus crevés).
    -- Avant, le ranger puis le ressortir le réparait. Les véhicules de service ne sont pas concernés.
    Etat = {
        Actif = true,                 -- false : comme avant, tout véhicule sort neuf
        -- Véhicule détruit (explosé) : il revient au garage abîmé mais roulant. Valeurs en %.
        -- false = il revient neuf, comme avant (mais l'exploser devient alors un moyen de le réparer).
        ApresDestruction = { caisse = 30, moteur = 30 },
        CaisseMini = 2,               -- carrosserie minimale remise à la sortie, en %
    },
}

