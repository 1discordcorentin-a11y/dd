-- oink.industries
-- lua source: addons/lp_personnages/lua/lp_personnages/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_personnages : configuration (partagée client + serveur)
    Tout ce qui se règle est ici.
---------------------------------------------------------------------------]]
LPPerso.Config = {
    -- Emplacements de personnages
    Emplacements    = 2,     -- joueur normal
    EmplacementsVIP = 4,     -- VIP / VIP+ (table lp_vip)

    -- Changer de personnage en jeu
    DelaiChangement = 0,     -- secondes entre deux changements (0 = aucun délai ; 10 min avant le 05/12)
    DelaiCombat     = 300,   -- refus après un combat entre joueurs (dégâts reçus d'un joueur ou infligés à un joueur) il y a moins de N s (5 min)

    -- Suppression
    DelaiSuppression = 86400, -- une suppression par compte toutes les 24 h

    -- Identité
    AgeMin = 18,
    AgeMax = 80,
    PrenomMin = 2, PrenomMax = 16,
    NomMin    = 2, NomMax    = 20,
    LieuMin   = 2, LieuMax   = 28,

    -- Mots refusés dans les noms (comparés sans accents ni majuscules).
    -- 4 lettres et plus : refusés s'ils apparaissent n'importe où dans le nom.
    -- 3 lettres et moins : refusés seulement comme mot entier (évite « Lapdel »).
    MotsInterdits = {
        "admin", "moderateur", "staff", "fondateur", "owner",
        "hitler", "nazi", "salope", "connard", "encule", "batard",
        "negro", "negre", "bougnoul", "pute", "pd", "fdp", "ntm",
    },
    -- Noms célèbres ou réservés refusés tels quels (prénom + nom, sans accents)
    NomsReserves = {
        "emmanuel macron",
    },

    --[[ Modèles proposés à la création, rangés par sexe puis par style.
         Le joueur choisit le sexe, puis le style (puces), puis l'apparence (flèches).
         Packs Workshop : Smalls Civilian Packs 1 et 2 (Décontracté), [HEXED] Citizens
         Mega Pack 610653135 (Citadin), Enhanced Suits & Robbers 2849230339 (Costume,
         sans les robber_*), Sentry's Retro Mafia 2530529555 (Rétro chic),
         modèles du serveur (Survêtement).
         Ajouter / retirer : une ligne par modèle. L'ordre est celui de l'écran.   ]]
    ModelesParStyle = {
        H = {
            { nom = "Décontracté", modeles = {
                "models/smalls_civilians/pack1/hoodie_male_01_pm.mdl", "models/smalls_civilians/pack1/hoodie_male_02_pm.mdl",
                "models/smalls_civilians/pack1/hoodie_male_03_pm.mdl", "models/smalls_civilians/pack1/hoodie_male_04_pm.mdl",
                "models/smalls_civilians/pack1/hoodie_male_05_pm.mdl", "models/smalls_civilians/pack1/hoodie_male_07_pm.mdl",
                "models/smalls_civilians/pack1/hoodie_male_09_pm.mdl", "models/smalls_civilians/pack1/puffer_male_01_pm.mdl",
                "models/smalls_civilians/pack1/puffer_male_02_pm.mdl", "models/smalls_civilians/pack1/puffer_male_03_pm.mdl",
                "models/smalls_civilians/pack1/puffer_male_04_pm.mdl", "models/smalls_civilians/pack1/puffer_male_05_pm.mdl",
                "models/smalls_civilians/pack1/puffer_male_07_pm.mdl", "models/smalls_civilians/pack1/puffer_male_09_pm.mdl",
                "models/smalls_civilians/pack2/male/baseballtee/male_01_baseballtee_pm.mdl", "models/smalls_civilians/pack2/male/baseballtee/male_02_baseballtee_pm.mdl",
                "models/smalls_civilians/pack2/male/baseballtee/male_03_baseballtee_pm.mdl", "models/smalls_civilians/pack2/male/baseballtee/male_04_baseballtee_pm.mdl",
                "models/smalls_civilians/pack2/male/baseballtee/male_05_baseballtee_pm.mdl", "models/smalls_civilians/pack2/male/baseballtee/male_06_baseballtee_pm.mdl",
                "models/smalls_civilians/pack2/male/baseballtee/male_07_baseballtee_pm.mdl", "models/smalls_civilians/pack2/male/baseballtee/male_08_baseballtee_pm.mdl",
                "models/smalls_civilians/pack2/male/baseballtee/male_09_baseballtee_pm.mdl", "models/smalls_civilians/pack2/male/flannel/male_01_flannel_pm.mdl",
                "models/smalls_civilians/pack2/male/flannel/male_02_flannel_pm.mdl", "models/smalls_civilians/pack2/male/flannel/male_03_flannel_pm.mdl",
                "models/smalls_civilians/pack2/male/flannel/male_04_flannel_pm.mdl", "models/smalls_civilians/pack2/male/flannel/male_05_flannel_pm.mdl",
                "models/smalls_civilians/pack2/male/flannel/male_06_flannel_pm.mdl", "models/smalls_civilians/pack2/male/flannel/male_07_flannel_pm.mdl",
                "models/smalls_civilians/pack2/male/flannel/male_08_flannel_pm.mdl", "models/smalls_civilians/pack2/male/flannel/male_09_flannel_pm.mdl",
                "models/smalls_civilians/pack2/male/hoodie_jeans/male_01_hoodiejeans_pm.mdl", "models/smalls_civilians/pack2/male/hoodie_jeans/male_02_hoodiejeans_pm.mdl",
                "models/smalls_civilians/pack2/male/hoodie_jeans/male_03_hoodiejeans_pm.mdl", "models/smalls_civilians/pack2/male/hoodie_jeans/male_04_hoodiejeans_pm.mdl",
                "models/smalls_civilians/pack2/male/hoodie_jeans/male_05_hoodiejeans_pm.mdl", "models/smalls_civilians/pack2/male/hoodie_jeans/male_06_hoodiejeans_pm.mdl",
                "models/smalls_civilians/pack2/male/hoodie_jeans/male_07_hoodiejeans_pm.mdl", "models/smalls_civilians/pack2/male/hoodie_jeans/male_08_hoodiejeans_pm.mdl",
                "models/smalls_civilians/pack2/male/hoodie_jeans/male_09_hoodiejeans_pm.mdl", "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_01_hoodiesweatpants_pm.mdl",
                "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_02_hoodiesweatpants_pm.mdl", "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_03_hoodiesweatpants_pm.mdl",
                "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_04_hoodiesweatpants_pm.mdl", "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_05_hoodiesweatpants_pm.mdl",
                "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_06_hoodiesweatpants_pm.mdl", "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_07_hoodiesweatpants_pm.mdl",
                "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_08_hoodiesweatpants_pm.mdl", "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_09_hoodiesweatpants_pm.mdl",
                "models/smalls_civilians/pack2/male/jacket_open/male_01_jacketopen_pm.mdl", "models/smalls_civilians/pack2/male/jacket_open/male_02_jacketopen_pm.mdl",
                "models/smalls_civilians/pack2/male/jacket_open/male_03_jacketopen_pm.mdl", "models/smalls_civilians/pack2/male/jacket_open/male_04_jacketopen_pm.mdl",
                "models/smalls_civilians/pack2/male/jacket_open/male_05_jacketopen_pm.mdl", "models/smalls_civilians/pack2/male/jacket_open/male_06_jacketopen_pm.mdl",
                "models/smalls_civilians/pack2/male/jacket_open/male_07_jacketopen_pm.mdl", "models/smalls_civilians/pack2/male/jacket_open/male_08_jacketopen_pm.mdl",
                "models/smalls_civilians/pack2/male/jacket_open/male_09_jacketopen_pm.mdl", "models/smalls_civilians/pack2/male/jacketvneck_sweatpants/male_01_jacketvneck_sweatpants_pm.mdl",
                "models/smalls_civilians/pack2/male/jacketvneck_sweatpants/male_02_jacketvneck_sweatpants_pm.mdl", "models/smalls_civilians/pack2/male/jacketvneck_sweatpants/male_03_jacketvneck_sweatpants_pm.mdl",
                "models/smalls_civilians/pack2/male/jacketvneck_sweatpants/male_04_jacketvneck_sweatpants_pm.mdl", "models/smalls_civilians/pack2/male/jacketvneck_sweatpants/male_05_jacketvneck_sweatpants_pm.mdl",
                "models/smalls_civilians/pack2/male/jacketvneck_sweatpants/male_06_jacketvneck_sweatpants_pm.mdl", "models/smalls_civilians/pack2/male/jacketvneck_sweatpants/male_07_jacketvneck_sweatpants_pm.mdl",
                "models/smalls_civilians/pack2/male/jacketvneck_sweatpants/male_08_jacketvneck_sweatpants_pm.mdl", "models/smalls_civilians/pack2/male/jacketvneck_sweatpants/male_09_jacketvneck_sweatpants_pm.mdl",
                "models/smalls_civilians/pack2/male/leatherjacket/male_01_leather_jacket_pm.mdl", "models/smalls_civilians/pack2/male/leatherjacket/male_02_leather_jacket_pm.mdl",
                "models/smalls_civilians/pack2/male/leatherjacket/male_03_leather_jacket_pm.mdl", "models/smalls_civilians/pack2/male/leatherjacket/male_04_leather_jacket_pm.mdl",
                "models/smalls_civilians/pack2/male/leatherjacket/male_05_leather_jacket_pm.mdl", "models/smalls_civilians/pack2/male/leatherjacket/male_06_leather_jacket_pm.mdl",
                "models/smalls_civilians/pack2/male/leatherjacket/male_07_leather_jacket_pm.mdl", "models/smalls_civilians/pack2/male/leatherjacket/male_08_leather_jacket_pm.mdl",
                "models/smalls_civilians/pack2/male/leatherjacket/male_09_leather_jacket_pm.mdl",
            } },
            { nom = "Survêtement", modeles = {
                "models/pariscity_roleplay/male_survetement/male_01_survetement_pm.mdl", "models/pariscity_roleplay/male_survetement/male_02_survetement_pm.mdl",
                "models/pariscity_roleplay/male_survetement/male_03_survetement_pm.mdl", "models/pariscity_roleplay/male_survetement/male_04_survetement_pm.mdl",
                "models/pariscity_roleplay/male_survetement/male_05_survetement_pm.mdl", "models/pariscity_roleplay/male_survetement/male_06_survetement_pm.mdl",
                "models/pariscity_roleplay/male_survetement/male_07_survetement_pm.mdl", "models/pariscity_roleplay/male_survetement/male_08_survetement_pm.mdl",
                "models/pariscity_roleplay/male_survetement/male_09_survetement_pm.mdl",
            } },
            { nom = "Citadin", modeles = {
                "models/humans/modern/male_01_01.mdl", "models/humans/modern/male_01_02.mdl",
                "models/humans/modern/male_01_03.mdl", "models/humans/modern/male_02_01.mdl",
                "models/humans/modern/male_02_02.mdl", "models/humans/modern/male_02_03.mdl",
                "models/humans/modern/male_03_01.mdl", "models/humans/modern/male_03_02.mdl",
                "models/humans/modern/male_03_03.mdl", "models/humans/modern/male_03_04.mdl",
                "models/humans/modern/male_03_05.mdl", "models/humans/modern/male_03_06.mdl",
                "models/humans/modern/male_03_07.mdl", "models/humans/modern/male_04_01.mdl",
                "models/humans/modern/male_04_02.mdl", "models/humans/modern/male_04_03.mdl",
                "models/humans/modern/male_04_04.mdl", "models/humans/modern/male_05_01.mdl",
                "models/humans/modern/male_05_02.mdl", "models/humans/modern/male_05_03.mdl",
                "models/humans/modern/male_05_04.mdl", "models/humans/modern/male_05_05.mdl",
                "models/humans/modern/male_06_01.mdl", "models/humans/modern/male_06_02.mdl",
                "models/humans/modern/male_06_03.mdl", "models/humans/modern/male_06_04.mdl",
                "models/humans/modern/male_06_05.mdl", "models/humans/modern/male_07_01.mdl",
                "models/humans/modern/male_07_02.mdl", "models/humans/modern/male_07_03.mdl",
                "models/humans/modern/male_07_04.mdl", "models/humans/modern/male_07_05.mdl",
                "models/humans/modern/male_07_06.mdl", "models/humans/modern/male_08_01.mdl",
                "models/humans/modern/male_08_02.mdl", "models/humans/modern/male_08_03.mdl",
                "models/humans/modern/male_08_04.mdl", "models/humans/modern/male_09_01.mdl",
                "models/humans/modern/male_09_02.mdl", "models/humans/modern/male_09_03.mdl",
                "models/humans/modern/male_09_04.mdl",
            } },
            { nom = "Costume", modeles = {
                "models/player/Suits/male_01_closed_coat_tie.mdl", "models/player/Suits/male_01_closed_tie.mdl",
                "models/player/Suits/male_01_open.mdl", "models/player/Suits/male_01_open_tie.mdl",
                "models/player/Suits/male_01_open_waistcoat.mdl", "models/player/Suits/male_01_shirt.mdl",
                "models/player/Suits/male_01_shirt_tie.mdl", "models/player/Suits/male_02_closed_coat_tie.mdl",
                "models/player/Suits/male_02_closed_tie.mdl", "models/player/Suits/male_02_open.mdl",
                "models/player/Suits/male_02_open_tie.mdl", "models/player/Suits/male_02_open_waistcoat.mdl",
                "models/player/Suits/male_02_shirt.mdl", "models/player/Suits/male_02_shirt_tie.mdl",
                "models/player/Suits/male_03_closed_coat_tie.mdl", "models/player/Suits/male_03_closed_tie.mdl",
                "models/player/Suits/male_03_open.mdl", "models/player/Suits/male_03_open_tie.mdl",
                "models/player/Suits/male_03_open_waistcoat.mdl", "models/player/Suits/male_03_shirt.mdl",
                "models/player/Suits/male_03_shirt_tie.mdl", "models/player/Suits/male_04_closed_coat_tie.mdl",
                "models/player/Suits/male_04_closed_tie.mdl", "models/player/Suits/male_04_open.mdl",
                "models/player/Suits/male_04_open_tie.mdl", "models/player/Suits/male_04_open_waistcoat.mdl",
                "models/player/Suits/male_04_shirt.mdl", "models/player/Suits/male_04_shirt_tie.mdl",
                "models/player/Suits/male_05_closed_coat_tie.mdl", "models/player/Suits/male_05_closed_tie.mdl",
                "models/player/Suits/male_05_open.mdl", "models/player/Suits/male_05_open_tie.mdl",
                "models/player/Suits/male_05_open_waistcoat.mdl", "models/player/Suits/male_05_shirt_tie.mdl",
                "models/player/Suits/male_06_closed_coat_tie.mdl", "models/player/Suits/male_06_closed_tie.mdl",
                "models/player/Suits/male_06_open.mdl", "models/player/Suits/male_06_open_tie.mdl",
                "models/player/Suits/male_06_open_waistcoat.mdl", "models/player/Suits/male_06_shirt.mdl",
                "models/player/Suits/male_06_shirt_tie.mdl", "models/player/Suits/male_07_closed_coat_tie.mdl",
                "models/player/Suits/male_07_closed_tie.mdl", "models/player/Suits/male_07_open.mdl",
                "models/player/Suits/male_07_open_tie.mdl", "models/player/Suits/male_07_open_waistcoat.mdl",
                "models/player/Suits/male_07_shirt.mdl", "models/player/Suits/male_07_shirt_tie.mdl",
                "models/player/Suits/male_08_closed_coat_tie.mdl", "models/player/Suits/male_08_closed_tie.mdl",
                "models/player/Suits/male_08_open.mdl", "models/player/Suits/male_08_open_tie.mdl",
                "models/player/Suits/male_08_open_waistcoat.mdl", "models/player/Suits/male_08_shirt.mdl",
                "models/player/Suits/male_08_shirt_tie.mdl", "models/player/Suits/male_09_closed_coat_tie.mdl",
                "models/player/Suits/male_09_closed_tie.mdl", "models/player/Suits/male_09_open.mdl",
                "models/player/Suits/male_09_open_tie.mdl", "models/player/Suits/male_09_open_waistcoat.mdl",
                "models/player/Suits/male_09_shirt.mdl", "models/player/Suits/male_09_shirt_tie.mdl",
            } },
            { nom = "Rétro chic", modeles = {
                "models/sentry/sentryeightmob/mafia/sentryarmlitmale4pm.mdl", "models/sentry/sentryeightmob/mafia/sentryarmlitmale7pm.mdl",
                "models/sentry/sentryeightmob/mafia/sentrybusi3male2pm.mdl", "models/sentry/sentryeightmob/mafia/sentrybusi3male4pm.mdl",
                "models/sentry/sentryeightmob/mafia/sentrybusi3male6pm.mdl", "models/sentry/sentryeightmob/mafia/sentrybusi3male7pm.mdl",
                "models/sentry/sentryeightmob/mafia/sentrybusi3male8pm.mdl", "models/sentry/sentryeightmob/mafia/sentrybusi3male9pm.mdl",
                "models/sentry/sentryeightmob/mafia/sentrychibossmale2pm.mdl", "models/sentry/sentryeightmob/mafia/sentrychibossmale4pm.mdl",
                "models/sentry/sentryeightmob/mafia/sentrychibossmale6pm.mdl", "models/sentry/sentryeightmob/mafia/sentrychibossmale7pm.mdl",
                "models/sentry/sentryeightmob/mafia/sentrychibossmale8pm.mdl", "models/sentry/sentryeightmob/mafia/sentrychibossmale9pm.mdl",
                "models/sentry/sentryeightmob/mafia/sentrykorbossmale2pm.mdl", "models/sentry/sentryeightmob/mafia/sentrykorbossmale4pm.mdl",
                "models/sentry/sentryeightmob/mafia/sentrykorbossmale5pm.mdl", "models/sentry/sentryeightmob/mafia/sentrykorbossmale6pm.mdl",
                "models/sentry/sentryeightmob/mafia/sentrykorbossmale7pm.mdl", "models/sentry/sentryeightmob/mafia/sentrykorbossmale8pm.mdl",
                "models/sentry/sentryeightmob/mafia/sentrykorbossmale9pm.mdl", "models/sentry/sentryeightmob/mafia/sentrykorlitmale1pm.mdl",
                "models/sentry/sentryeightmob/mafia/sentrykorlitmale2pm.mdl", "models/sentry/sentryeightmob/mafia/sentrykorlitmale3pm.mdl",
                "models/sentry/sentryeightmob/mafia/sentrykorlitmale4pm.mdl", "models/sentry/sentryeightmob/mafia/sentrykorlitmale6pm.mdl",
                "models/sentry/sentryeightmob/mafia/sentrykorlitmale7pm.mdl", "models/sentry/sentryeightmob/mafia/sentrykorlitmale8pm.mdl",
                "models/sentry/sentryeightmob/mafia/sentrykorlitmale9pm.mdl", "models/sentry/sentryeightmob/mafia/sentryprosmale2pm.mdl",
                "models/sentry/sentryeightmob/mafia/sentryprosmale4pm.mdl", "models/sentry/sentryeightmob/mafia/sentryprosmale6pm.mdl",
                "models/sentry/sentryeightmob/mafia/sentryprosmale7pm.mdl", "models/sentry/sentryeightmob/mafia/sentryprosmale8pm.mdl",
                "models/sentry/sentryeightmob/mafia/sentryprosmale9pm.mdl", "models/sentry/sentryeightmob/mafia/senyakuzamale4pm.mdl",
                "models/sentry/sentryeightmob/mafia/senyakuzamale5pm.mdl", "models/sentry/sentryeightmob/mafia/senyakuzamale7pm.mdl",
                "models/sentry/sentryeightmob/misc/sentrybusi2male5pm.mdl", "models/sentry/sentryeightmob/misc/sentrychigoon1male4pm.mdl",
                "models/sentry/sentryeightmob/misc/sentryhighsecmale1pm.mdl", "models/sentry/sentryeightmob/misc/sentryhighsecmale2pm.mdl",
                "models/sentry/sentryeightmob/misc/sentryhighsecmale3pm.mdl", "models/sentry/sentryeightmob/misc/sentryhighsecmale4pm.mdl",
                "models/sentry/sentryeightmob/misc/sentryhighsecmale6pm.mdl", "models/sentry/sentryeightmob/misc/sentryhighsecmale7pm.mdl",
                "models/sentry/sentryeightmob/misc/sentryhighsecmale8pm.mdl", "models/sentry/sentryeightmob/misc/sentryhighsecmale9pm.mdl",
                "models/sentry/sentryeightmob/misc/sentrymexgangmale4pm.mdl", "models/sentry/sentryeightmob/misc/sentrysoucent2male1pm.mdl",
                "models/sentry/sentryeightmob/misc/sentrysoucent2male3pm.mdl",
            } },
            -- 10/11 : groupe « Traditionnel » ([SnowCreation] Jew Jewish playermodel, models/snow/snow/juif/*) retiré à la demande de l'utilisateur
        },
        F = {
            { nom = "Décontracté", modeles = {
                "models/smalls_civilians/pack1/zipper_female_01_pm.mdl", "models/smalls_civilians/pack1/zipper_female_02_pm.mdl",
                "models/smalls_civilians/pack1/zipper_female_03_pm.mdl", "models/smalls_civilians/pack1/zipper_female_04_pm.mdl",
                "models/smalls_civilians/pack1/zipper_female_06_pm.mdl", "models/smalls_civilians/pack1/zipper_female_07_pm.mdl",
                "models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_01_hoodiepulloverjeans_pm.mdl", "models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_02_hoodiepulloverjeans_pm.mdl",
                "models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_03_hoodiepulloverjeans_pm.mdl", "models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_04_hoodiepulloverjeans_pm.mdl",
                "models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_06_hoodiepulloverjeans_pm.mdl", "models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_07_hoodiepulloverjeans_pm.mdl",
                "models/smalls_civilians/pack2/female/hoodiepulloversweats/female_01_hoodiepulloversweats_pm.mdl", "models/smalls_civilians/pack2/female/hoodiepulloversweats/female_02_hoodiepulloversweats_pm.mdl",
                "models/smalls_civilians/pack2/female/hoodiepulloversweats/female_03_hoodiepulloversweats_pm.mdl", "models/smalls_civilians/pack2/female/hoodiepulloversweats/female_04_hoodiepulloversweats_pm.mdl",
                "models/smalls_civilians/pack2/female/hoodiepulloversweats/female_06_hoodiepulloversweats_pm.mdl", "models/smalls_civilians/pack2/female/hoodiepulloversweats/female_07_hoodiepulloversweats_pm.mdl",
                "models/smalls_civilians/pack2/female/hoodiezippedjeans/female_01_hoodiezippedjeans_pm.mdl", "models/smalls_civilians/pack2/female/hoodiezippedjeans/female_02_hoodiezippedjeans_pm.mdl",
                "models/smalls_civilians/pack2/female/hoodiezippedjeans/female_03_hoodiezippedjeans_pm.mdl", "models/smalls_civilians/pack2/female/hoodiezippedjeans/female_04_hoodiezippedjeans_pm.mdl",
                "models/smalls_civilians/pack2/female/hoodiezippedjeans/female_06_hoodiezippedjeans_pm.mdl", "models/smalls_civilians/pack2/female/hoodiezippedjeans/female_07_hoodiezippedjeans_pm.mdl",
                "models/smalls_civilians/pack2/female/hoodiezippedsweats/female_01_hoodiezippedsweats_pm.mdl", "models/smalls_civilians/pack2/female/hoodiezippedsweats/female_02_hoodiezippedsweats_pm.mdl",
                "models/smalls_civilians/pack2/female/hoodiezippedsweats/female_03_hoodiezippedsweats_pm.mdl", "models/smalls_civilians/pack2/female/hoodiezippedsweats/female_04_hoodiezippedsweats_pm.mdl",
                "models/smalls_civilians/pack2/female/hoodiezippedsweats/female_06_hoodiezippedsweats_pm.mdl", "models/smalls_civilians/pack2/female/hoodiezippedsweats/female_07_hoodiezippedsweats_pm.mdl",
                "models/smalls_civilians/pack2/female/parkajeans/female_01_parkajeans_pm.mdl", "models/smalls_civilians/pack2/female/parkajeans/female_02_parkajeans_pm.mdl",
                "models/smalls_civilians/pack2/female/parkajeans/female_03_parkajeans_pm.mdl", "models/smalls_civilians/pack2/female/parkajeans/female_04_parkajeans_pm.mdl",
                "models/smalls_civilians/pack2/female/parkajeans/female_06_parkajeans_pm.mdl", "models/smalls_civilians/pack2/female/parkajeans/female_07_parkajeans_pm.mdl",
                "models/smalls_civilians/pack2/female/parkasweats/female_01_parkasweats_pm.mdl", "models/smalls_civilians/pack2/female/parkasweats/female_02_parkasweats_pm.mdl",
                "models/smalls_civilians/pack2/female/parkasweats/female_03_parkasweats_pm.mdl", "models/smalls_civilians/pack2/female/parkasweats/female_04_parkasweats_pm.mdl",
                "models/smalls_civilians/pack2/female/parkasweats/female_06_parkasweats_pm.mdl", "models/smalls_civilians/pack2/female/parkasweats/female_07_parkasweats_pm.mdl",
            } },
            { nom = "Citadin", modeles = {
                "models/humans/modern/female_01.mdl", "models/humans/modern/female_02.mdl",
                "models/humans/modern/female_03.mdl", "models/humans/modern/female_04.mdl",
                "models/humans/modern/female_06.mdl", "models/humans/modern/female_07.mdl",
            } },
        },
    },

    --[[ Caméra de l'intro : points survolés dans l'ordre, en boucle.
         Pour en ajouter : se placer en jeu (noclip), regarder le cadrage voulu,
         taper « lp_perso_camera » dans la console : la ligne à coller ici est
         copiée dans le presse-papiers.
         Liste vide : orbite lente au-dessus du point d'apparition.           ]]
    Camera = game.GetMap() == "rp_pinescity_parislibertyrp" and {
        { pos = Vector(-2078, 5, -2908), ang = Angle(-7, 0, 0) },
    } or {},
    DureeSegment = 9,      -- secondes de vol entre deux points
    FOVIntro     = 70,

    -- Textes de l'écran d'accueil
    Titre      = "LIBERTY PARIS",
    SousTitre  = "Roleplay · Paris",
    Bienvenue  = "Bienvenue à Paris",
}

-- Listes à plat (Modeles[sexe] = { chemin, … }, utilisées par la validation : l'index envoyé
-- par le client doit exister ici) et plages par style (Styles[sexe] = { { nom, debut, fin } }).
do
    local cfg = LPPerso.Config
    cfg.Modeles, cfg.Styles = {}, {}
    for sexe, styles in pairs(cfg.ModelesParStyle or {}) do
        local plat, plages = {}, {}
        for _, st in ipairs(styles) do
            local debut = #plat + 1
            for _, m in ipairs(st.modeles) do plat[#plat + 1] = m end
            if #plat >= debut then plages[#plages + 1] = { nom = st.nom, debut = debut, fin = #plat } end
        end
        cfg.Modeles[sexe], cfg.Styles[sexe] = plat, plages
    end
end

