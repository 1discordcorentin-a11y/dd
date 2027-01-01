-- oink.industries
-- lua source: addons/lp_glide/lua/lp_glide/sh_fiches.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : FICHES DE CONDUITE — une fiche par véhicule (partagé serveur / joueur)
    lp_glide v216 (28/12/2026). Lu par lp_glide/sv_conduite.lua (2.0) et lp_glide/cl_sons.lua.

    Tout ce qui fait la conduite d'un véhicule est ici, en grandeurs physiques :
      type        : famille (valeurs de départ, voir TYPES)
      z, vm       : 0-100 km/h visé (s) et vitesse maximale (km/h, limiteur) ; zv = autre vitesse que 100 pour z (bus : 0-80). Le couple et le pont qui les donnent
                    sont calculés au banc et rangés dans lp_glide/sh_calibrage.lua (ne pas les écrire ici).
      tr          : transmission : "av" (traction), "ar" (propulsion) ou part du couple sur l'avant (0.4 = intégrale 40/60)
      bv          : boîte (voir BOITES) ; rapide = true : passages deux fois plus courts
      reg, ral    : régime maxi et ralenti (tr/min)
      fo          : forme du couple (voir FORMES) ; turbo = true : turbo (son + couple en haut)
      sp          : tempérament de -1 (souple, placide) à +1 (ferme, vif) : décale adhérence, virage, freins, suspension, volant
      adherence   : adhérence latérale des pneus (g)            virage / virageVille : virage visé au-delà de 70 / sous 40 km/h (g)
      freinage    : décélération pédale à fond (g)               frequence / amorti / course : suspension (Hz, taux, u)
      hauteur     : hauteur du centre de gravité au-dessus du sol (u)   repartition : part du poids sur l'avant
      volant      : vitesse du volant { arrêt, vitesse, retour } esp, marge, antipatinage, suivi, derive : aides
      arriere     : roues arrière directrices { ville, vitesse }  motricite : part du couple de 1re que les pneus passent
    1 g = 9,81 m/s² au compteur de Glide (1 u = 1,905 cm). Les valeurs sont vraies quelle que soit la cadence du serveur :
    le module les convertit pour 33 ou 66 ticks par seconde.

    Une VARIANTE (police, BAC, CRS…) ne redit que ce qui change par rapport à son modèle.
    Réglage d'ensemble sans toucher aux fiches (console serveur) : lp_glide_agilite, lp_glide_adherence,
    lp_glide_freinage, lp_glide_puissance (1 = fiches telles quelles).
---------------------------------------------------------------------------]]
LPGlide = LPGlide or {}
local F = {}
LPGlide.Fiches = F

-- Hauteur des bordures de trottoir de la carte (u). rp_pinescity_parislibertyrp : 8 (mesuré dans le fichier de la carte).
-- La suspension de chaque véhicule garde au moins cette hauteur + 3 de débattement en compression.
F.BORDURE = 8

F.TYPES = {
    citadine  = { adherence = 2.40, virage = 1.85, virageVille = 1.50, freinage = 1.70, frequence = 2.15, amorti = 0.62, course = 13.0,
                  hauteur = 7.0, repartition = 0.60, volant = { 9.5, 10.5, 13.5 }, esp = 7, marge = { 4, 0.12 }, antipatinage = 4, suivi = 0.6 },
    compacte  = { adherence = 2.50, virage = 1.95, virageVille = 1.50, freinage = 1.80, frequence = 2.20, amorti = 0.63, course = 13.0,
                  hauteur = 7.0, repartition = 0.60, volant = { 9.5, 10.5, 13.5 }, esp = 7, marge = { 4, 0.12 }, antipatinage = 4, suivi = 0.6 },
    berline   = { adherence = 2.50, virage = 1.95, virageVille = 1.45, freinage = 1.80, frequence = 2.05, amorti = 0.63, course = 13.0,
                  hauteur = 7.0, repartition = 0.57, volant = { 9, 10, 13 }, esp = 7, marge = { 4, 0.12 }, antipatinage = 4, suivi = 0.6 },
    sportive  = { adherence = 2.80, virage = 2.15, virageVille = 1.60, freinage = 2.00, frequence = 2.50, amorti = 0.68, course = 12.5,
                  hauteur = 6.0, repartition = 0.53, volant = { 10, 11.5, 14.5 }, esp = 6, marge = { 5, 0.15 }, antipatinage = 5, suivi = 0.5 },
    hypercar  = { adherence = 3.10, virage = 2.40, virageVille = 1.70, freinage = 2.30, frequence = 2.80, amorti = 0.72, course = 12.0,
                  hauteur = 5.5, repartition = 0.45, volant = { 10.5, 12.5, 15.5 }, esp = 7, marge = { 4, 0.12 }, antipatinage = 4, suivi = 0.5 },
    suv       = { adherence = 2.30, virage = 1.75, virageVille = 1.35, freinage = 1.65, frequence = 1.95, amorti = 0.63, course = 14.0,
                  hauteur = 8.5, repartition = 0.57, volant = { 8.5, 9.5, 12.5 }, esp = 8, marge = { 4, 0.12 }, antipatinage = 4, suivi = 0.6 },
    ["4x4"]   = { adherence = 2.15, virage = 1.60, virageVille = 1.25, freinage = 1.55, frequence = 1.85, amorti = 0.63, course = 15.0,
                  hauteur = 9.0, repartition = 0.54, volant = { 8, 9, 12 }, esp = 8, marge = { 4, 0.12 }, antipatinage = 4, suivi = 0.6 },
    monospace = { adherence = 2.30, virage = 1.75, virageVille = 1.35, freinage = 1.65, frequence = 2.00, amorti = 0.63, course = 13.5,
                  hauteur = 8.0, repartition = 0.59, volant = { 8.5, 9.5, 12.5 }, esp = 8, marge = { 4, 0.12 }, antipatinage = 4, suivi = 0.6 },
    fourgon   = { adherence = 2.00, virage = 1.50, virageVille = 1.20, freinage = 1.45, frequence = 1.90, amorti = 0.66, course = 14.0,
                  hauteur = 9.5, repartition = 0.56, volant = { 8, 8.5, 11.5 }, esp = 8, marge = { 3, 0.10 }, antipatinage = 4, suivi = 0.6 },
    lourd     = { adherence = 1.65, virage = 1.20, virageVille = 0.95, freinage = 1.20, frequence = 1.70, amorti = 0.70, course = 15.0,
                  hauteur = 11.0, repartition = 0.55, volant = { 7, 7, 9.5 }, esp = 8, marge = { 3, 0.10 }, antipatinage = 4, suivi = 0.6 },
    blinde    = { adherence = 1.55, virage = 1.10, virageVille = 0.85, freinage = 1.15, frequence = 1.70, amorti = 0.72, course = 16.0,
                  hauteur = 12.0, repartition = 0.52, volant = { 7, 6.5, 9 }, esp = 8, marge = { 3, 0.10 }, antipatinage = 4, suivi = 0.6 },
    bus       = { adherence = 1.45, virage = 1.00, virageVille = 0.80, freinage = 1.05, frequence = 1.50, amorti = 0.75, course = 15.0,
                  hauteur = 12.0, repartition = 0.48, volant = { 6.5, 6, 8.5 }, esp = 8, marge = { 3, 0.10 }, antipatinage = 4, suivi = 0.6 },
}
-- Valeurs communes à tous les types (une fiche peut les changer)
F.COMMUN = { glisse = 0.82, angle = 20, rigidite = 0.10, derive = 0.3, braquage = 1.12, ackermann = 1, motricite = 0.95,
             freinMini = 1, ral = 850, reg = 6200, fo = "tur", bv = "m6", tr = "av", rendement = 0.85 }

-- Boîtes (rapports avant ; la marche arrière vaut 0,92 × la 1re). Glide passe les rapports à 95 % du régime maxi.
F.BOITES = {
    m5  = { 3.73, 2.05, 1.39, 1.03, 0.82 },                              -- manuelle 5 (citadines)
    m6  = { 3.62, 1.95, 1.36, 1.03, 0.84, 0.70 },                        -- manuelle 6
    m6s = { 3.83, 2.36, 1.69, 1.31, 1.00, 0.79 },                        -- manuelle 6 serrée (sportives)
    m5s = { 2.92, 1.94, 1.32, 0.97, 0.76 },                              -- manuelle 5 de groupe B
    a6  = { 4.04, 2.37, 1.56, 1.16, 0.85, 0.67 },                        -- automatique 6
    a8  = { 5.00, 3.20, 2.14, 1.72, 1.31, 1.00, 0.82, 0.64 },            -- automatique 8 (ZF)
    a9  = { 5.35, 3.24, 2.25, 1.64, 1.21, 1.00, 0.86, 0.72, 0.60 },      -- automatique 9
    d6  = { 4.06, 2.30, 1.59, 1.25, 1.00, 0.80 },                        -- double embrayage 6 (GT-R)
    d7  = { 3.76, 2.27, 1.52, 1.13, 0.92, 0.81, 0.69 },                  -- double embrayage 7
    u6  = { 4.20, 2.24, 1.40, 1.00, 0.80, 0.66 },                        -- utilitaires
    c6  = { 6.00, 3.40, 2.00, 1.30, 1.00, 0.78 },                        -- poids lourds
    b4  = { 3.40, 1.90, 1.30, 1.00 },                                    -- bus (automatique 4)
    ev  = { 1.00 },                                                      -- électrique : rapport unique
}
-- Forme du couple { au ralenti, au régime maxi } (le turbo de Glide ajoute jusqu'à 30 % en haut)
F.FORMES = {
    ess = { 0.80, 1.05 },    -- essence atmosphérique : monte avec le régime
    tur = { 1.00, 0.90 },    -- essence turbo : plein partout
    die = { 1.15, 0.70 },    -- diesel : fort en bas, s'essouffle en haut
    v8  = { 1.05, 0.95 },    -- gros V8 atmosphérique
    sup = { 0.78, 1.10 },    -- moteur de supercar : tout en haut
    ev  = { 1.50, 0.55 },    -- électrique : tout de suite, puis décroît
}

------------------------------------------------------------------------------
-- VÉHICULES : modèles (lp_gl_m_*), puis variantes, puis véhicules des packs natifs
------------------------------------------------------------------------------
F.VEHICULES = {
    ---------------------------------------------------------------- citadines et compactes
    -- Citroën C1 (68 ch, 3 cylindres atmosphérique, ~850 kg) : légère, souple, braque court
    lp_gl_m_tdmcars_citroen_c1 = { type = "citadine", z = 8.6, vm = 160, bv = "m5", fo = "ess", reg = 6400, sp = -0.3,
        volant = { 10, 10.5, 13.5 }, repartition = 0.62 },
    -- Renault Clio IV (0.9 TCe 90, 3 cylindres turbo) : vive en ville, sûre
    lp_gl_m_azok30_renault_clio_4 = { type = "citadine", z = 7.8, vm = 185, bv = "m5", turbo = true, reg = 6000, sp = 0 },
    -- Renault Zoé (électrique 109 ch) : couple immédiat, batterie dans le plancher (centre de gravité très bas), silencieuse
    lp_gl_m_azok30_renault_zoe = { type = "citadine", z = 7.4, vm = 140, bv = "ev", fo = "ev", reg = 9000, ral = 500, sp = -0.1,
        hauteur = 5.5, repartition = 0.56, antipatinage = 3 },
    -- VW New Beetle cabriolet (1.6 102 ch atmosphérique) : balade, suspension douce
    lp_gl_m_tdmcars_vw_beetleconv = { type = "citadine", z = 7.9, vm = 178, bv = "m5", fo = "ess", reg = 6200, sp = -0.25, frequence = 1.95 },
    -- Peugeot 308 II (1.2 PureTech 130) : compacte équilibrée, direction précise
    lp_gl_m_azok30_peugeot_308_2 = { type = "compacte", z = 6.9, vm = 210, bv = "m6", turbo = true, reg = 6000, sp = 0.1 },
    -- Peugeot 308 GTi (1.6 THP 200) : compacte sportive, train avant incisif, freins forts
    lp_gl_m_peugeot_308gti_2011 = { type = "compacte", z = 6.0, vm = 236, bv = "m6s", turbo = true, reg = 6600, sp = 0.6, antipatinage = 5 },
    -- Mercedes Classe A 2019 (A 200, 163 ch, double embrayage 7) : compacte premium, posée
    lp_gl_m_azok30_mercedes_classe_a_2019 = { type = "compacte", z = 6.4, vm = 225, bv = "d7", rapide = true, turbo = true, reg = 6300, sp = 0.25 },
    ---------------------------------------------------------------- berlines, breaks, monospaces
    -- Peugeot 508 (2011, 2.2 HDi 204, automatique 6) : routière diesel, coupleuse
    lp_gl_m_peugeot_508_2011 = { type = "berline", z = 6.4, vm = 230, bv = "a6", fo = "die", turbo = true, reg = 4800, sp = 0.1 },
    -- Peugeot 508 GT 2019 (PureTech 225, automatique 8) : berline basse, tenue de route de référence
    lp_gl_m_azok30_peugeot_508_gt_2019 = { type = "berline", z = 5.9, vm = 245, bv = "a8", rapide = true, turbo = true, reg = 6200, sp = 0.35, hauteur = 6.5 },
    -- VW Passat Variant R-Line (2.0 TDI 190, DSG 7, 4Motion) : break rapide et stable
    lp_gl_m_metrohd_vw_passat_variant = { type = "berline", z = 6.2, vm = 232, bv = "d7", fo = "die", turbo = true, reg = 4900, sp = 0.2, tr = 0.6 },
    -- Renault Mégane IV Estate GT (TCe 205, EDC 7, 4 roues directrices) : agile en ville, stable à haute vitesse
    lp_gl_m_azok30_renault_megane_4_estate_gt = { type = "berline", z = 5.9, vm = 232, bv = "d7", rapide = true, turbo = true, reg = 6300, sp = 0.4,
        arriere = { -0.06, 0.03 } },
    -- Mercedes Classe E (W212 ; modèle E 63, V8 biturbo propulsion) : grande routière très puissante
    lp_gl_m_tdmcars_mer_e63 = { type = "berline", z = 4.7, vm = 250, bv = "d7", rapide = true, fo = "v8", turbo = true, reg = 6400, sp = 0.5,
        tr = "ar", repartition = 0.54, esp = 9, antipatinage = 5 },
    -- VW Touran (2.0 TDI 150, DSG) : monospace compact, sain
    lp_gl_m_metrohd_vw_touran = { type = "monospace", z = 7.2, vm = 205, bv = "d7", fo = "die", turbo = true, reg = 4800, sp = 0 },
    -- Citroën Berlingo (1.6 HDi 90) : ludospace, placide
    lp_gl_m_w4nou_citroen_berlingo_2011 = { type = "monospace", z = 8.4, vm = 165, bv = "m5", fo = "die", turbo = true, reg = 4600, sp = -0.2 },
    -- Skoda Octavia RS 2017 (2.0 TSI 245, DSG, 4x4) : berline rapide, motricité totale
    lp_gl_m_lp_skoda_octavia_2017_pn = { type = "berline", z = 5.2, vm = 245, bv = "d7", rapide = true, turbo = true, reg = 6500, sp = 0.5, tr = 0.55,
        repartition = 0.55, esp = 9, antipatinage = 3, suivi = 0.8 },
    ---------------------------------------------------------------- sportives
    -- BMW M2 Coupé 2018 (6 cylindres turbo 370 ch, propulsion) : courte, joueuse, freins puissants
    lp_gl_m_ritzucars_2018_bmw_m2 = { type = "sportive", z = 4.7, vm = 262, bv = "d7", rapide = true, turbo = true, reg = 7000, sp = 0.8, tr = "ar",
        repartition = 0.52, esp = 7, antipatinage = 6 },
    -- Nissan GT-R Nismo 2017 (V6 biturbo 600 ch, intégrale) : départ canon, adhérence énorme
    lp_gl_m_sentry_nismor35 = { type = "sportive", z = 4.2, vm = 270, bv = "d6", rapide = true, turbo = true, reg = 7100, sp = 1.0, tr = 0.3,
        adherence = 3.05, virage = 2.35, freinage = 2.25, repartition = 0.54, esp = 8, antipatinage = 3 },
    -- Nissan Skyline GT-R R34 (RB26 biturbo, intégrale à dominante arrière) : mordante, arrière vivant
    lp_gl_m_tdmcars_skyline_r34 = { type = "sportive", z = 4.9, vm = 252, bv = "m6s", turbo = true, reg = 8000, sp = 0.8, tr = 0.25,
        repartition = 0.55, antipatinage = 5 },
    -- Peugeot 205 Turbo 16 (groupe B de route, moteur central, intégrale) : très courte et vive, gros turbo
    lp_gl_m_peugeot_205_t16_1984 = { type = "sportive", z = 5.3, vm = 214, bv = "m5s", turbo = true, reg = 7200, sp = 0.6, tr = 0.34,
        repartition = 0.46, esp = 7, volant = { 10.5, 12, 15 } },
    -- Audi RS6 Avant (V8 biturbo 600 ch, quattro 40/60, automatique 8) : break surpuissant, posé, précis (conduite validée en jeu le 06/12)
    lp_gl_m_rs6_rs6 = { type = "sportive", z = 4.5, vm = 252, bv = "a8", rapide = true, fo = "v8", turbo = true, reg = 6800, sp = 0.5, tr = 0.4,
        repartition = 0.56, hauteur = 6.5, derive = 0.15, esp = 10, suivi = 0.7, antipatinage = 3, volant = { 9, 10.5, 13.5 } },
    ---------------------------------------------------------------- SUV et 4x4
    -- Dacia Duster (dCi 115, 4x4) : simple, léger, garde au sol
    lp_gl_m_dannio_duster18 = { type = "suv", z = 7.9, vm = 178, bv = "m6", fo = "die", turbo = true, reg = 4600, sp = -0.2, tr = 0.6 },
    -- DS 7 Crossback (PureTech 225, automatique 8) : SUV de confort, suspension moelleuse
    lp_gl_m_dannio_ds7 = { type = "suv", z = 6.7, vm = 222, bv = "a8", turbo = true, reg = 6000, sp = 0.05, frequence = 1.8, amorti = 0.66 },
    -- Peugeot 5008 (2018, BlueHDi 180, automatique 8) : grand SUV familial
    lp_gl_m_azok30_peugeot_5008_2018 = { type = "suv", z = 7.2, vm = 205, bv = "a8", fo = "die", turbo = true, reg = 4700, sp = -0.1 },
    -- Peugeot 5008 (2024, hybride 136, traction) : sous-vireur sûr, freins forts
    lp_gl_m_lp_peugeot_5008_2024 = { type = "suv", z = 6.8, vm = 210, bv = "d7", turbo = true, reg = 6000, sp = 0.1, repartition = 0.59,
        esp = 10, marge = { 3, 0.10 }, antipatinage = 2.5, suivi = 0.7 },
    -- Range Rover Evoque (Si4 240, automatique 9, 4x4) : SUV compact dynamique
    lp_gl_m_rangerover_rover_evoq = { type = "suv", z = 6.3, vm = 217, bv = "a9", rapide = true, turbo = true, reg = 6200, sp = 0.25, tr = 0.5 },
    -- Mercedes-AMG G 63 (V8 biturbo 585 ch, 4x4) : énorme poussée, haut et lourd, freins de sportive
    lp_gl_m_mercedes_benz_g63_amg_2019 = { type = "4x4", z = 4.9, vm = 232, bv = "a9", rapide = true, fo = "v8", turbo = true, reg = 6400, sp = 0.5,
        tr = 0.4, freinage = 1.85, esp = 9 },
    -- Toyota Land Cruiser 200 (V8 diesel 272 ch, automatique 6, 4x4) : franchisseur, souple, inarrêtable
    lp_gl_m_toyota_landcruiser_200_2013_black = { type = "4x4", z = 6.6, vm = 205, bv = "a6", fo = "die", turbo = true, reg = 4400, sp = -0.1, tr = 0.4 },
    -- Cadillac Escalade (V8 6.2 atmosphérique, automatique 6) : paquebot américain, moelleux
    lp_gl_m_tdmcars_cad_escalade = { type = "4x4", z = 5.9, vm = 190, bv = "a6", fo = "v8", reg = 6000, sp = -0.3, tr = 0.4, frequence = 1.65, amorti = 0.6 },
    -- Land Rover GRIMP (pompiers) : 4x4 court et haut, tout-terrain
    lp_gl_m_rytrak_landgrimp = { type = "4x4", z = 9.0, vm = 150, bv = "m6", fo = "die", turbo = true, reg = 4200, sp = -0.3, tr = 0.5 },
    ---------------------------------------------------------------- utilitaires
    -- Peugeot Expert (BlueHDi 150) : fourgon compact
    lp_gl_m_azok30_peugeot_expert_2017 = { type = "fourgon", z = 8.0, vm = 172, bv = "u6", fo = "die", turbo = true, reg = 4600, sp = 0.1 },
    -- Renault Trafic II (dCi 115)
    lp_gl_m_rytrak_renault_trafic = { type = "fourgon", z = 8.3, vm = 168, bv = "u6", fo = "die", turbo = true, reg = 4500, sp = 0 },
    -- Renault Trafic III 2015 (dCi 145 biturbo)
    lp_gl_m_w4nou_renault_trafic_2015 = { type = "fourgon", z = 7.9, vm = 178, bv = "u6", fo = "die", turbo = true, reg = 4600, sp = 0.1 },
    -- VW Multivan T6 (2.0 TDI 150, DSG) : le plus routier des fourgons
    lp_gl_m_metrohd_vw_multivan = { type = "fourgon", z = 8.0, vm = 182, bv = "d7", fo = "die", turbo = true, reg = 4700, sp = 0.2, frequence = 1.95 },
    -- Fourgon blindé de transport de fonds : lourd, placide
    lp_gl_m_lucifer_brinks = { type = "fourgon", z = 10.5, vm = 140, bv = "u6", fo = "die", turbo = true, reg = 4200, sp = -0.5, hauteur = 10.5 },
    -- Mercedes Sprinter court (316 CDI, propulsion)
    lp_gl_m_lonewolfie_merc_sprinter_swb = { type = "fourgon", z = 8.6, vm = 162, bv = "u6", fo = "die", turbo = true, reg = 4400, sp = 0, tr = "ar", repartition = 0.54 },
    -- Mercedes Sprinter châssis long (plateau de dépannage, propulsion) : long empattement, stable, braque large
    lp_gl_m_lonewolfie_merc_sprinter_openchassis = { type = "fourgon", z = 9.5, vm = 150, bv = "u6", fo = "die", turbo = true, reg = 4200, sp = -0.2,
        tr = "ar", repartition = 0.52, virageVille = 1.05 },
    -- Renault Master (Rytrak, long)
    lp_gl_m_rytrak_renaultmaster = { type = "fourgon", z = 8.8, vm = 160, bv = "u6", fo = "die", turbo = true, reg = 4400, sp = -0.1 },
    -- Renault Master III 2017 (Azok30)
    lp_gl_m_azok30_renault_master_2017 = { type = "fourgon", z = 8.8, vm = 160, bv = "u6", fo = "die", turbo = true, reg = 4400, sp = -0.1 },
    -- Renault Master III 2017 (W4nou)
    lp_gl_m_w4nou_renault_master_2017 = { type = "fourgon", z = 8.8, vm = 160, bv = "u6", fo = "die", turbo = true, reg = 4400, sp = -0.1 },
    -- Renault Master 2020 (dCi 180)
    lp_gl_m_w4nou_renault_master_2020 = { type = "fourgon", z = 8.5, vm = 165, bv = "u6", fo = "die", turbo = true, reg = 4500, sp = 0 },
    -- Renault Master pompiers (VTU)
    lp_gl_m_rytrak_renault_master_pompier_rytrak = { type = "fourgon", z = 8.8, vm = 160, bv = "u6", fo = "die", turbo = true, reg = 4400, sp = -0.1 },
    -- Renault Master VSAV (ambulance) : suspension douce et très amortie pour la victime, freinage progressif
    lp_gl_m_rytrak_rmaster2017_vsav = { type = "fourgon", z = 8.4, vm = 165, bv = "u6", fo = "die", turbo = true, reg = 4500, sp = -0.1,
        frequence = 1.75, amorti = 0.75 },
    ---------------------------------------------------------------- poids lourds, blindés, bus
    -- Renault Midlum 300 (porteur) : couple de camion, long à lancer
    lp_gl_m_azok30_renault_midlum_300_fsr = { type = "lourd", z = 12.5, vm = 118, bv = "c6", fo = "die", turbo = true, reg = 3800, ral = 700, sp = 0, tr = "ar" },
    -- Fourgon d'appui (pompiers)
    lp_gl_m_rytrak_fa_yogi = { type = "lourd", z = 12.0, vm = 120, bv = "c6", fo = "die", turbo = true, reg = 3800, ral = 700, sp = 0.1, tr = "ar" },
    -- FPTL (fourgon pompe-tonne léger) : plus vif que les autres camions
    lp_gl_m_rytrak_rytrak_fptl = { type = "lourd", z = 11.5, vm = 122, bv = "c6", fo = "die", turbo = true, reg = 3900, ral = 700, sp = 0.2, tr = "ar" },
    -- CCF (camion-citerne feux de forêt, 4x4) : court, haut, voie étroite : très prudent en virage
    lp_gl_m_rytrak_rytrak_ccf = { type = "lourd", z = 12.5, vm = 110, bv = "c6", fo = "die", turbo = true, reg = 3800, ral = 700, sp = -0.3, tr = 0.5,
        hauteur = 9.5 },
    -- EPSA / EPAN (échelle) : le plus lourd et le plus haut, virages lents
    lp_gl_m_rytrak_pariscity_epsa = { type = "lourd", z = 14.0, vm = 105, bv = "c6", fo = "die", turbo = true, reg = 3600, ral = 700, sp = -0.4, tr = "ar",
        virageVille = 0.80 },
    -- Panhard PVP (blindé léger 4x4)
    lp_gl_m_w4nou_pvp_raid = { type = "blinde", z = 10.2, vm = 140, bv = "a6", fo = "die", turbo = true, reg = 4000, ral = 750, sp = 0.2, tr = 0.5 },
    -- Nexter Titus (blindé 6x6, 23 t) : les essieux arrière ripent, braquage limité
    lp_gl_m_vehicules_titus = { type = "blinde", z = 9.3, vm = 120, bv = "c6", fo = "die", turbo = true, reg = 3600, ral = 700, sp = -0.2, tr = 0.34,
        virageVille = 0.70, braquage = 0.8, hauteur = 14 },
    -- Irisbus Citelis (bus 12 m, automatique 4, moteur arrière) : très long, virages amples
    lp_gl_m_rytrak_ib_citelis = { type = "bus", z = 13.0, zv = 80, vm = 95, bv = "b4", fo = "die", turbo = true, reg = 3200, ral = 650, sp = 0, tr = "ar" },

    ---------------------------------------------------------------- VARIANTES civiles particulières
    -- Taxi G7 (Classe E diesel) : pas le V8 de l'E 63
    lp_gl_civil_mercedes_e63_taxi_g7 = { z = 6.5, vm = 215, fo = "die", reg = 4800, sp = 0.1, esp = 8, antipatinage = 4 },
    -- Auto-école (308) : douce, bridée, aides au maximum
    lp_gl_civil_auto_ecole_peugeot_308 = { z = 8.5, vm = 170, sp = -0.3, esp = 10, antipatinage = 2.5 },

    ---------------------------------------------------------------- POLICE NATIONALE
    lp_gl_police_megane_4_estate   = { z = 4.6, vm = 248, sp = 0.6, esp = 9 },                 -- intervention rapide
    lp_gl_police_skoda_octavia     = { z = 4.3, vm = 252, sp = 0.65 },                         -- intervention rapide, 4x4
    lp_gl_police_peugeot_508       = { z = 4.8, vm = 240, sp = 0.3, bv = "a6", rapide = true },
    lp_gl_police_peugeot_5008      = { z = 5.4, vm = 222, sp = 0.2 },
    lp_gl_police_touran            = { z = 5.8, vm = 212, sp = 0.2 },
    lp_gl_police_touran_prefecture = { z = 5.8, vm = 212, sp = 0.2 },
    lp_gl_police_citroen_berlingo  = { z = 7.2, vm = 185, sp = 0 },
    lp_gl_police_trafic_ps         = { z = 8.0, vm = 172, sp = 0.15 },
    ---------------------------------------------------------------- BAC (banalisées rapides)
    lp_gl_bac_megane_4_estate      = { z = 4.6, vm = 248, sp = 0.6, esp = 9 },
    lp_gl_bac_passat               = { z = 4.6, vm = 245, sp = 0.5, rapide = true },
    lp_gl_bac_passat_blanc         = { z = 4.6, vm = 245, sp = 0.5, rapide = true },
    lp_gl_bac_passat_gris          = { z = 4.6, vm = 245, sp = 0.5, rapide = true },
    lp_gl_bac_peugeot_308          = { z = 4.8, vm = 235, sp = 0.5, rapide = true },
    -- Clio IV BAC : volontairement comme la Clio civile (demande du 16/12)
    ---------------------------------------------------------------- CRS
    lp_gl_crs_megane_4_estate      = { z = 4.6, vm = 248, sp = 0.6, esp = 9 },
    lp_gl_crs_master_2020          = { z = 8.3, vm = 168, sp = 0.1 },
    lp_gl_crs_master_van           = { z = 8.4, vm = 168, sp = 0.1 },
    lp_gl_crs_master_vct           = { z = 8.4, vm = 168, sp = 0.1 },
    lp_gl_crs_trafic_crs           = { z = 7.8, vm = 175, sp = 0.2 },
    lp_gl_crs_trafic_mo            = { z = 7.8, vm = 175, sp = 0.2 },
    lp_gl_crs_trafic_mo_refl       = { z = 7.8, vm = 175, sp = 0.2 },
    ---------------------------------------------------------------- RAID
    lp_gl_raid_g63_banalisee       = { z = 4.3, vm = 255, sp = 0.7 },
    lp_gl_raid_toyota_land_cruiser = { z = 5.9, vm = 215, sp = 0.2 },
    lp_gl_raid_volkswagen_multivan = { z = 7.0, vm = 195, sp = 0.3 },
    lp_gl_raid_renault_master_van  = { z = 8.4, vm = 168, sp = 0.1 },
    ---------------------------------------------------------------- POMPIERS (urgence : un peu plus de répondant)
    lp_gl_pompier_vsav             = { z = 8.0, vm = 168 },
    lp_gl_pompier_duster_vlr       = { z = 7.2, vm = 185, sp = 0 },

    ---------------------------------------------------------------- PACKS NATIFS (moteur et boîte : lp_glide/sv_natifs.lua ; ici le châssis)
    -- natif = true : la fiche ne touche ni au moteur ni à la boîte.
    -- auteur = { course, ressort } : suspension de départ du véhicule (réglages de l'auteur, ou ceux de sv_natifs.lua
    -- quand il les retouche). Le module en tire la hauteur du sol sous la caisse : la garde au sol de l'auteur est
    -- gardée, et son centre de gravité aussi, sauf s'il est trop haut pour le garde-fou de retournement (abaissé alors).
    ["q7"]             = { natif = true, auteur = { 15, 600 }, type = "suv", sp = 0.1 },
    ["x5"]             = { natif = true, auteur = { 15, 600 }, type = "suv", sp = 0.2 },
    ["rs2"]            = { natif = true, auteur = { 15, 600 }, type = "berline", sp = 0.4 },
    ["507"]            = { natif = true, auteur = { 15, 600 }, type = "berline", sp = -0.3, frequence = 1.8 },
    ["m330"]           = { natif = true, auteur = { 15, 600 }, type = "berline", sp = 0.5 },
    ["ttrs"]           = { natif = true, auteur = { 15, 600 }, type = "sportive", sp = 0.5 },
    ["m4"]             = { natif = true, auteur = { 10, 600 }, type = "sportive", sp = 0.7 },
    ["m510"]           = { natif = true, auteur = { 15, 600 }, type = "sportive", sp = 0.4 },
    ["r8spyder20"]     = { natif = true, auteur = { 8, 1000 }, type = "hypercar", sp = 0.2 },
    ["lamaventador12"] = { natif = true, auteur = { 9, 1000 }, type = "hypercar", sp = 0.5 },
    ["lamreuvelto23"]  = { natif = true, auteur = { 9, 1000 }, type = "hypercar", sp = 0.7 },
    ["lamurus18"]      = { natif = true, auteur = { 9, 1400 }, type = "suv", sp = 0.8, adherence = 2.75, virage = 2.05, virageVille = 1.45, freinage = 2.05, esp = 9, suivi = 0.7,
        antipatinage = 3, volant = { 9.5, 10.5, 13 }, arriere = { -0.08, 0.04 }, repartition = 0.5, vm = 267 },
    ["exid_dodge_challenger_srt8_392"] = { natif = true, auteur = { 15, 950 }, type = "sportive", sp = 0.3, antipatinage = 6, esp = 7, suivi = 0.6, freinage = 2.0, vm = 265,
        frequence = 2.2 },
}

------------------------------------------------------------------------------
-- SONS : moteur de chaque modèle (préréglage Glide, hauteur, volume) et turbo
--   { préréglage (false = garder celui du modèle), hauteur, volume, turbo = { volume, hauteur, décharge } | false, detonations = true|false, soupape = true }
--   turbo absent = réglage Glide ; false = pas de sifflement ; soupape = son de soupape de décharge au lever de pied
------------------------------------------------------------------------------
F.SONS = {
    lp_gl_m_tdmcars_citroen_c1                    = { "weevil", 1.18, 0.85, detonations = false },
    lp_gl_m_azok30_renault_clio_4                 = { "asea", 1.10, 0.90, turbo = { 0.55, 112, 0.18 }, detonations = false },
    lp_gl_m_tdmcars_vw_beetleconv                 = { "weevil", 1.00, 0.90, detonations = false },
    lp_gl_m_azok30_peugeot_308_2                  = { "asea", 1.02, 0.95, turbo = { 0.65, 106, 0.22 }, detonations = false },
    lp_gl_m_peugeot_308gti_2011                   = { "jb700", 1.14, 1.00, turbo = { 0.95, 104, 0.40 }, detonations = true },
    lp_gl_m_azok30_mercedes_classe_a_2019         = { "asea", 0.96, 1.00, turbo = { 0.75, 100, 0.28 }, detonations = true },
    lp_gl_m_peugeot_508_2011                      = { "police_cruiser", 0.92, 0.95, turbo = { 0.60, 92, 0.15 }, detonations = false },
    lp_gl_m_azok30_peugeot_508_gt_2019            = { "asea", 0.92, 1.05, turbo = { 0.85, 102, 0.32 }, detonations = true },
    lp_gl_m_metrohd_vw_passat_variant             = { "police_cruiser", 0.96, 0.95, turbo = { 0.65, 94, 0.18 }, detonations = false },
    lp_gl_m_azok30_renault_megane_4_estate_gt     = { "jb700", 1.06, 1.00, turbo = { 0.90, 106, 0.38 }, detonations = true },
    lp_gl_m_tdmcars_mer_e63                       = { "dukes", 1.06, 1.05, turbo = { 0.70, 96, 0.30 }, detonations = true },
    lp_gl_m_metrohd_vw_touran                     = { "police_cruiser", 1.00, 0.90, turbo = { 0.60, 96, 0.15 }, detonations = false },
    lp_gl_m_w4nou_citroen_berlingo_2011           = { "speedo", 1.12, 0.85, turbo = { 0.50, 98, 0.10 }, detonations = false },
    lp_gl_m_lp_skoda_octavia_2017_pn              = { "jb700", 1.00, 1.00, turbo = { 0.95, 102, 0.40 }, detonations = true },
    -- M2 : son du moteur laissé au fichier du modèle (il prend celui de la M4 du pack BMW quand il est là) ; ici le turbo seulement
    lp_gl_m_ritzucars_2018_bmw_m2                 = { false, 1, 1, turbo = { 1.00, 100, 0.50 }, detonations = true, soupape = true },
    lp_gl_m_sentry_nismor35                       = { "infernus", 0.90, 1.10, turbo = { 1.10, 96, 0.55 }, detonations = true, soupape = true },
    lp_gl_m_tdmcars_skyline_r34                   = { "jb700", 1.18, 1.10, turbo = { 1.15, 108, 0.60 }, detonations = true, soupape = true },
    lp_gl_m_peugeot_205_t16_1984                  = { "jb700", 1.26, 1.10, turbo = { 1.20, 112, 0.65 }, detonations = true, soupape = true },
    lp_gl_m_rs6_rs6                               = { "dukes", 1.00, 1.10, turbo = { 0.80, 94, 0.35 }, detonations = true },
    lp_gl_m_dannio_duster18                       = { "police_cruiser", 1.08, 0.85, turbo = { 0.50, 98, 0.10 }, detonations = false },
    lp_gl_m_dannio_ds7                            = { "asea", 0.90, 0.95, turbo = { 0.60, 98, 0.20 }, detonations = false },
    lp_gl_m_azok30_peugeot_5008_2018              = { "police_cruiser", 0.94, 0.90, turbo = { 0.55, 92, 0.12 }, detonations = false },
    lp_gl_m_lp_peugeot_5008_2024                  = { "asea", 0.98, 0.95, turbo = { 0.60, 104, 0.20 }, detonations = false },
    lp_gl_m_rangerover_rover_evoq                 = { "asea", 0.88, 1.00, turbo = { 0.75, 98, 0.28 }, detonations = false },
    lp_gl_m_mercedes_benz_g63_amg_2019            = { "dukes", 0.94, 1.15, turbo = { 0.75, 90, 0.35 }, detonations = true },
    lp_gl_m_toyota_landcruiser_200_2013_black     = { "dukes", 0.82, 1.00, turbo = { 0.60, 86, 0.15 }, detonations = false },
    lp_gl_m_tdmcars_cad_escalade                  = { "dukes", 0.88, 1.05, turbo = false, detonations = false },
    lp_gl_m_rytrak_landgrimp                      = { "speedo", 0.92, 0.95, turbo = { 0.50, 88, 0.10 }, detonations = false },
    lp_gl_m_azok30_peugeot_expert_2017            = { "speedo", 1.06, 0.90, turbo = { 0.55, 96, 0.12 }, detonations = false },
    lp_gl_m_rytrak_renault_trafic                 = { "speedo", 1.02, 0.90, turbo = { 0.50, 94, 0.10 }, detonations = false },
    lp_gl_m_w4nou_renault_trafic_2015             = { "speedo", 1.08, 0.90, turbo = { 0.65, 98, 0.15 }, detonations = false },
    lp_gl_m_metrohd_vw_multivan                   = { "speedo", 1.12, 0.90, turbo = { 0.60, 100, 0.15 }, detonations = false },
    lp_gl_m_lucifer_brinks                        = { "speedo", 0.86, 1.00, turbo = { 0.55, 86, 0.10 }, detonations = false },
    lp_gl_m_lonewolfie_merc_sprinter_swb          = { "speedo", 0.98, 0.95, turbo = { 0.55, 92, 0.12 }, detonations = false },
    lp_gl_m_lonewolfie_merc_sprinter_openchassis  = { "speedo", 0.92, 1.00, turbo = { 0.55, 90, 0.12 }, detonations = false },
    lp_gl_m_rytrak_renaultmaster                  = { "speedo", 0.96, 0.95, turbo = { 0.55, 92, 0.12 }, detonations = false },
    lp_gl_m_azok30_renault_master_2017            = { "speedo", 0.97, 0.95, turbo = { 0.55, 93, 0.12 }, detonations = false },
    lp_gl_m_w4nou_renault_master_2017             = { "speedo", 0.97, 0.95, turbo = { 0.55, 93, 0.12 }, detonations = false },
    lp_gl_m_w4nou_renault_master_2020             = { "speedo", 1.00, 0.95, turbo = { 0.60, 95, 0.14 }, detonations = false },
    lp_gl_m_rytrak_renault_master_pompier_rytrak  = { "speedo", 0.96, 1.00, turbo = { 0.55, 92, 0.12 }, detonations = false },
    lp_gl_m_rytrak_rmaster2017_vsav               = { "speedo", 0.99, 1.00, turbo = { 0.55, 94, 0.12 }, detonations = false },
    lp_gl_m_azok30_renault_midlum_300_fsr         = { "hauler", 1.10, 1.00, turbo = { 0.80, 84, 0.45 }, detonations = false },
    lp_gl_m_rytrak_fa_yogi                        = { "hauler", 1.14, 1.00, turbo = { 0.80, 86, 0.45 }, detonations = false },
    lp_gl_m_rytrak_rytrak_fptl                    = { "hauler", 1.18, 1.00, turbo = { 0.85, 88, 0.45 }, detonations = false },
    lp_gl_m_rytrak_rytrak_ccf                     = { "insurgent", 1.08, 1.00, turbo = { 0.75, 86, 0.40 }, detonations = false },
    lp_gl_m_rytrak_pariscity_epsa                 = { "hauler", 1.00, 1.05, turbo = { 0.80, 80, 0.50 }, detonations = false },
    lp_gl_m_w4nou_pvp_raid                        = { "insurgent", 1.12, 1.00, turbo = { 0.70, 90, 0.30 }, detonations = false },
    lp_gl_m_vehicules_titus                       = { "insurgent", 0.92, 1.10, turbo = { 0.85, 80, 0.50 }, detonations = false },
    lp_gl_m_rytrak_ib_citelis                     = { "airbus", 1.00, 1.00, turbo = { 0.60, 82, 0.35 }, detonations = false },
}

-- Fiche brute d'une classe (ou nil)
function F.De(classe) return F.VEHICULES[classe] end

