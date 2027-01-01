-- oink.industries
-- lua source: addons/lp_carburant/lua/lp_carburant/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_carburant : configuration (partagée client + serveur)
    Unités : pouces (1 u ≈ 2,54 cm), secondes, litres, euros. Prix provisoires : à recaler avec l'économie.
---------------------------------------------------------------------------]]
LPCarburant.Config = {
    ------------------------------------------------------------ carburants
    -- skin : habillage de la pompe et du pistolet (0 = vert sans plomb, 1 = jaune gazole)
    Carburants = {
        sp95   = { nom = "Sans plomb 95", court = "SP95-E10", prix = 1.85, skin = 0, couleur = { 34, 150, 74 } },
        gazole = { nom = "Gazole",        court = "Gazole B7", prix = 1.75, skin = 1, couleur = { 238, 186, 24 } },
    },

    ------------------------------------------------------------ prix variable (décision du 23/10 : offre / demande + inflation)
    -- prix affiché = prix de base × facteur ; le facteur est recalculé toutes les Intervalle s :
    --   demande  : litres vendus sur les 2 dernières heures / (VenteRef × joueurs connectés en moyenne × 2 h)
    --   richesse : médiane (liquide + banque) des joueurs connectés / RichesseRef (échelle logarithmique)
    --   cible = moitié demande + moitié richesse + aléa (± Alea) ; on fait la moitié du chemin à chaque recalcul ;
    --   toujours entre Min et Max.
    Prix = {
        Intervalle  = 30 * 60,
        VenteRef    = 6,        -- litres par joueur connecté et par heure considérés « normaux »
        Demande     = 0.15,     -- +15 % de prix quand on vend 2 fois plus que la normale (avant les bornes)
        RichesseRef = 50000,    -- € : richesse médiane « normale » (à recaler avec l'économie)
        Richesse    = 0.10,     -- +10 % quand la médiane double
        Alea        = 0.02,
        Min = 0.75, Max = 1.25,
    },

    ------------------------------------------------------------ véhicules
    -- 1.2.0 (liste du 23/10) : chaque modèle a son carburant, sa PUISSANCE (ch) et son réservoir (L).
    -- Consommation en roulant (L/min) = Conso × (ch / 100) ^ Exposant × coefficient du type (moto, lourd) × prestige.
    -- Plus un véhicule est puissant (et prestigieux), plus il consomme : une Lamborghini brûle ≈ 7 fois plus qu'une C1.
    -- autonomie (min) = réservoir / consommation, bornée [AutonomieMin, AutonomieMax]. Repères (Conso 0,9, Exposant 0,75) :
    --   Citroën C1 55 ch / 35 L ≈ 61 min · Peugeot 308 130 ch / 53 L ≈ 49 min · BMW M4 480 ch / 60 L ≈ 21 min
    --   Lamborghini Revuelto 1015 ch / 75 L ≈ 15 min (≈ 4,9 L/min) · Renault Master 150 ch / 80 L ≈ 55 min
    Conso        = 0.9,     -- L/min d'un véhicule de 100 ch, en roulant (≥ VitesseRef)
    Exposant     = 0.75,
    -- 1.3.3 (24/11) : motos ×2 (« je veux que les motos consomment plus ») : 0,6 → 1,2 (Xmax 31 → 16 min, Bati 10 → 6 min)
    CoefType     = { moto = 1.2, lourd = 1.3 },
    AutonomieMin = 12,
    AutonomieMax = 90,
    -- 1.3.2 (15/11) : multiplicateur GLOBAL de consommation, appliqué après les bornes et aux autonomies forcées.
    -- 2 = deux fois plus de carburant brûlé (autonomies divisées par 2 : C1 ≈ 30 min, M4 ≈ 10 min, bornes réelles 6-45 min).
    -- Les écarts entre véhicules ne changent pas. 1 = consommation d'avant.
    Multiplicateur = 2,
    -- sans puissance connue : catégorie de lp_garage (concession, garages de service), sinon « Defaut »
    Categories = {
        citadine   = { reservoir = 40, ch = 90,  carburant = "sp95" },
        berline    = { reservoir = 55, ch = 140, carburant = "sp95" },
        suv        = { reservoir = 70, ch = 180, carburant = "gazole" },
        sport      = { reservoir = 65, ch = 350, carburant = "sp95" },
        utilitaire = { reservoir = 80, ch = 150, carburant = "gazole" },
        moto       = { reservoir = 18, ch = 80,  carburant = "sp95", type = "moto" },
    },
    Defaut = { reservoir = 55, ch = 140, carburant = "sp95" },
    -- par modèle (prioritaire) : carburant, ch, reservoir, type (« moto », « lourd »), prestige (multiplicateur),
    -- autonomie (minutes, force la valeur), aucun = true (pas de carburant : vélo, électrique en attendant les bornes)
    Vehicules = (function()
        local function G(ch, l, t) return { carburant = "gazole", ch = ch, reservoir = l, type = t and t.type, prestige = t and t.prestige } end
        local function E(ch, l, t) return { carburant = "sp95", ch = ch, reservoir = l, type = t and t.type, prestige = t and t.prestige } end
        local LOURD, MOTO = { type = "lourd" }, { type = "moto" }
        return {
            ---------------------------------------------------------------- gazole (liste du 23/10)
            ["lp_gl_civil_citroen_c1"]                     = G(55, 35),      -- « C1 »
            ["lp_gl_civil_renault_clio_4"]                 = G(90, 45),
            ["lp_gl_civil_peugeot_308_2"]                  = G(130, 53),
            ["lp_gl_civil_vw_touran"]                      = G(150, 58),
            ["lp_gl_civil_dacia_duster_2018"]              = G(115, 50),
            ["lp_gl_civil_peugeot_508_gt_2011"]            = G(204, 72),
            ["lp_gl_civil_vw_passat_variant_r_line"]       = G(190, 66),     -- Volkswagen R-Line
            ["lp_gl_civil_peugeot_508_gt_2019"]            = G(180, 55),
            ["q7"]                                         = G(500, 100, { prestige = 1.15 }), -- Audi Q7 V12 TDI
            ["lp_gl_civil_toyota_land_cruiser_200_13_bla"] = G(272, 93),
            ["lp_gl_civil_peugeot_expert_2017"]            = G(150, 69),
            ["gtav_speedo"]                                = G(150, 80),
            ["lp_gl_civil_renault_trafic_3_p"]             = G(145, 80),
            ["lp_gl_civil_mercedes_sprinter_swb"]          = G(163, 71),
            ["lp_gl_civil_renault_master"]                 = G(150, 80),
            ["lp_gl_civil_vw_multivan"]                    = G(150, 70),
            ["lp_gl_police_megane_4_estate"]               = G(130, 47),
            ["lp_gl_crs_master_vct"]                       = G(150, 80),
            ["lp_gl_crs_master_van"]                       = G(150, 80),     -- Master CRS
            ["lp_gl_raid_titus"]                           = G(440, 150, LOURD),
            ["lp_gl_raid_pvp"]                             = G(115, 80, LOURD),
            -- pompiers : tous au gazole
            ["lp_gl_pompier_ar"]                           = G(150, 80),
            ["lp_gl_pompier_vsav"]                         = G(150, 80),
            ["lp_gl_pompier_vtu"]                          = G(150, 80),
            ["lp_gl_pompier_duster_vlr"]                   = G(115, 50),
            ["lp_gl_pompier_ccf"]                          = G(290, 200, LOURD),
            ["lp_gl_pompier_cd2"]                          = G(240, 150, LOURD),
            ["lp_gl_pompier_epan"]                         = G(290, 200, LOURD),
            ["lp_gl_pompier_fa"]                           = G(250, 150, LOURD),
            ["lp_gl_pompier_vimp"]                         = G(180, 90),
            -- non cités, au choix (gazole) : police, BAC, RAID, Préfecture, services, transports
            ["lp_gl_police_peugeot_508"]                   = G(180, 55),
            ["lp_gl_police_touran"]                        = G(150, 58),
            ["lp_gl_police_touran_prefecture"]             = G(150, 58),
            ["lp_gl_crs_megane_4_estate"]                  = G(130, 47),
            ["lp_gl_bac_passat"]                           = G(190, 66),
            ["lp_gl_bac_passat_blanc"]                     = G(190, 66),
            ["lp_gl_bac_passat_gris"]                      = G(190, 66),
            ["lp_gl_bac_peugeot_308"]                      = G(130, 53),
            ["lp_gl_bac_megane_4_estate"]                  = G(130, 47),
            ["lp_gl_raid_toyota_land_cruiser"]             = G(272, 93),
            ["lp_gl_raid_volkswagen_multivan"]             = G(150, 70),
            ["lp_gl_raid_renault_master_van"]              = G(150, 80),
            ["lp_gl_civil_pre_p508"]                       = G(180, 55),
            ["lp_gl_civil_auto_ecole_peugeot_308"]         = G(130, 53),
            ["lp_gl_civil_mercedes_e63_taxi_g7"]           = G(194, 66),     -- taxi G7 : gazole
            ["lp_gl_civil_2003_mercedes_brinks_van"]       = G(150, 75, LOURD),
            ["lp_gl_civil_irisbus_citelis_3_portes"]       = G(290, 250, LOURD),
            ["lp_gl_dir_trafic"]                           = G(145, 80),
            ["lp_gl_depannage_sprinter_plateau"]           = G(163, 71, LOURD), -- dépanneuse (plateau)
            ---------------------------------------------------------------- sans plomb (liste du 23/10)
            ["lp_gl_civil_volkswagen_new_beetle_converti"] = E(105, 55),
            ["lp_gl_civil_mercedes_benz_classe_a_2019"]    = E(163, 43),
            ["lp_gl_civil_peugeot_308_gti_2011"]           = E(270, 53),
            ["lp_gl_civil_ds_7_crossback_2018"]            = E(225, 62),
            ["m330"]                                       = E(200, 70),     -- BMW M3 E30
            ["lp_gl_civil_land_rover_range_rover_evoque"]  = E(240, 63, { prestige = 1.1 }),
            ["rs2"]                                        = E(315, 70),     -- Audi RS2 Avant
            ["aleutian_glide"]                             = E(300, 75),
            ["ttrs"]                                       = E(400, 55),     -- Audi TT RS
            ["x5"]                                         = E(407, 85, { prestige = 1.1 }),
            ["m510"]                                       = E(560, 80),     -- BMW M5 F10
            ["lp_gl_civil_peugeot_205_turbo_16_1984"]      = E(200, 50),
            ["m4"]                                         = E(480, 60),
            ["lp_gl_civil_cadillac_escalade_2012"]         = E(403, 98, { prestige = 1.15 }),
            ["lp_gl_civil_bmw_m2_coupe_2018"]               = E(370, 52),
            ["lp_gl_civil_nissan_skyline_r34"]             = E(280, 65),
            ["lp_gl_civil_mercedes_amg_g_63_19"]           = E(585, 100, { prestige = 1.15 }),
            ["lp_gl_raid_g63_banalisee"]                   = E(585, 100),
            ["lp_gl_civil_2017_nissan_gt_r_nismo"]         = E(600, 74),
            ["507"]                                        = E(150, 110, { prestige = 1.3 }), -- BMW 507 (1956) : vieux V8 gourmand
            ["r8spyder20"]                                 = E(570, 83, { prestige = 1.1 }),
            ["lamurus18"]                                  = E(650, 85, { prestige = 1.1 }),
            ["lamaventador12"]                             = E(770, 90, { prestige = 1.1 }),
            ["lamreuvelto23"]                              = E(1015, 75, { prestige = 1.1 }),
            -- deux-roues
            -- 1.3.5 (24/11) : autonomie imposée 12 min à fond (24 avant la division par Multiplicateur = 2)
            ["glide_2023xmax"]                             = { carburant = "sp95", ch = 28, reservoir = 13, type = "moto", autonomie = 24 },
            ["gtav_blazer"]                                = E(40, 12, MOTO),  -- quad
            ["gtav_sanchez"]                               = E(45, 10, MOTO),
            ["gtav_wolfsbane"]                             = E(90, 17, MOTO),
            ["gtav_bati801"]                               = E(190, 18, MOTO),
            ["lp_gl_police_moto_bmw_rt"]                   = E(125, 25, MOTO), -- BMW R 1200 RT
            ["lp_gl_police_moto_bmw_rt_2"]                 = E(125, 25, MOTO),
            ["lp_gl_police_moto_yamaha_fjr"]               = E(146, 25, MOTO),
            ---------------------------------------------------------------- sans carburant
            ["gtav_ped_cycles_bmx"]                        = { aucun = true },  -- vélo
            ["lp_gl_civil_renault_zoe"]                    = { aucun = true, electrique = true }, -- électrique : bornes à venir
        }
    end)(),
    Ralenti     = 0.15,    -- part de la consommation « en roulant » quand le moteur tourne à l'arrêt
    VitesseRef  = 900,     -- u/s (≈ 80 km/h) : au-delà, consommation pleine
    Tick        = 2,       -- secondes entre deux relevés de consommation (véhicules moteur allumé seulement)
    Depart      = { 0.5, 0.9 }, -- niveau d'un véhicule apparu hors garage (staff, carte) : entre 50 et 90 %
    Sauvegarde  = 60,      -- véhicules personnels : niveau écrit en base au plus tard toutes les 60 s (et au rangement)

    ------------------------------------------------------------ pompe
    ------------------------------------------------------------ jerrican (1.3.0)
    -- arme « lp_jerrican » : se range dans le sac (lp_inventaire) en gardant son contenu ; se remplit à une pompe (clic gauche
    -- maintenu en visant la pompe, payé au litre au prix du marché quand on relâche) ; se vide dans un véhicule (bon carburant,
    -- moteur coupé). Vendu au F4 (bloc dans le README).
    Jerrican = {
        Capacite = 20,      -- litres
        Debit    = 1.0,     -- L/s (remplir comme vider)
        Viser    = 110,     -- distance à la pompe / au bord du véhicule
        Modele   = "models/props_junk/gascan001a.mdl",   -- bidon rouge de Half-Life 2 (contenu du jeu)
        -- Poignée en coordonnées du modèle. Pos décale la prise dans le repère du corps.
        EnMain   = { Poignee = Vector(0, 2.6, 14.3), Pos = Vector(0, -0.8, 0), Ang = Angle(0, 90, 0), Echelle = 0.76 },
        Vue      = { Pos = Vector(22, -8, -16), Ang = Angle(0, 100, 0), Echelle = 0.9 },
    },

    ModelePompe    = "models/libertyparis/carburant/lp_pompe.mdl",
    ModelePistolet = "models/libertyparis/carburant/lp_pistolet.mdl",
    MaterielTuyau  = "models/libertyparis/carburant/tuyau",
    Debit       = 1.2,     -- litres par seconde (un plein de 50 L ≈ 40 s)
    Tuyau       = 170,     -- longueur du tuyau : au-delà de la pompe, le pistolet est raccroché
    Prendre     = 110,     -- distance pour prendre / raccrocher le pistolet (E)
    Viser       = 90,      -- joueur → bord du véhicule pour le remplir
    MoteurCoupe = true,    -- il faut couper le moteur pour faire le plein
    -- repères du modèle (lp_carburant_sources/modelsrc/reperes.json), repère de la pompe
    Ecran      = { centre = Vector(10.58, 0, 59), demi = { 10, 6 } },
    Enseigne   = { centre = Vector(10.22, 10.2, 81.15), demi = { 7.3, 4.6 } },
    SortieTuyau = Vector(0, 19.6, 70),
    -- pistolet au repos sur son support (repère de la pompe) ; bout du tuyau sur le pistolet (repère du pistolet)
    Support    = { Pos = Vector(3, 19, 57), Ang = Angle(80, 90, 0) },     -- bec vers le bas dans le godet, poignée vers le haut
    BoutTuyau  = Vector(-4.7, 0, 0.45),
    -- pistolet en main (à ajuster en jeu : lp_carburant_reglage <main|vue> x y z pitch yaw roll [échelle])
    EnMain = { Pos = Vector(1, -1, -1.5), Ang = Angle(0, 0, 0), Echelle = 1 },
    Vue    = { Pos = Vector(26, -5.6, -6.3), Ang = Angle(5, 20, 0), Echelle = 0.85 },   -- 23/10 : poignée dans le poing, bec vers l'avant
}

