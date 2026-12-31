-- oink.industries
-- lua source: addons/lp_tenues/lua/lp_tenues/sh_armoires.lua
--[[-------------------------------------------------------------------------
    lp_tenues : armoires (vestiaires) — configuration et listes (partagé)

    Une armoire est posée en jeu par le staff (lp_armoire_poser <type>).
    Chaque type propose une liste de modèles rangée par groupes :
      - civil : tous les modèles civils de lp_personnages (hommes et femmes) ;
        le choix devient le modèle du personnage (sauvegardé).
      - métiers : réservé aux métiers dont la catégorie DarkRP est listée ; le
        choix est mémorisé par personnage et par type, remis à chaque prise du métier.

    Accès à un groupe de modèles (vérifié par le serveur) :
      - metiers = { "Nom exact du métier" }  → seulement ces métiers ;
      - specialite = "crs"                    → seulement les joueurs ayant cette
        spécialité, décidé par le futur addon de grades via le hook
        LPTenues_AccesSpecialite(ply, type, specialite) → true / false.
        Tant qu'aucun addon ne répond, SpecialitesLibres décide (true = ouvert).
      - ToutVoir : métiers qui voient tous les groupes de leur vestiaire.

    1.6.1 (26/12) :
      - retire = true sur un groupe → il n'est plus proposé ni accepté (ses modèles restent écrits ici : remettre
        false ou effacer la ligne pour le faire revenir). Une tenue mémorisée d'un groupe retiré n'est plus remise.
      - defaut = "Nom du groupe" sur un vestiaire → tenue portée par un agent qui n'a pas de tenue mémorisée valable
        (premier service, ou tenue d'un groupe retiré), à la place du modèle du métier de jobs.lua.
---------------------------------------------------------------------------]]
LPTenues.SpecialitesLibres = true     -- à passer à false quand l'addon de grades / spécialités sera installé

LPTenues.Armoires = {
    civil = {
        nom = "Garde-robe", sousTitre = "Tenues civiles",
        source = "personnages",          -- liste reprise de lp_personnages (ModelesParStyle)
    },
    pompier = {
        nom = "Vestiaire des pompiers", sousTitre = "Sapeurs-pompiers de Paris",
        categories = { "Sapeurs-pompiers" }, metiers = {},
        defaut = "Nouvelle tenue",       -- 1.6.3 : tenue portée tant que le pompier n'a rien choisi au vestiaire
        groupes = {
            -- 1.6.0 (25/12) : nouvelle tenue BSPP (pack du serveur, models/jim/bspp/sdf) : un modèle par visage ;
            -- couvre-chef, masque, cagoule, haut, bas, gants, grade, radio, gilet, sac et ARI se règlent dans l'éditeur
            { nom = "Nouvelle tenue", modeles = {
                "models/jim/bspp/sdf/male_01.mdl", "models/jim/bspp/sdf/male_02.mdl",
                "models/jim/bspp/sdf/male_03.mdl", "models/jim/bspp/sdf/male_04.mdl",
                "models/jim/bspp/sdf/male_05.mdl", "models/jim/bspp/sdf/male_06.mdl",
                "models/jim/bspp/sdf/male_07.mdl", "models/jim/bspp/sdf/male_08.mdl",
                "models/jim/bspp/sdf/male_09.mdl", "models/jim/bspp/sdf/male_11.mdl",
            } },
            { nom = "Tenue de service", retire = true, modeles = {      -- 1.6.3 : retiré (demande du 26/12)
                "models/pt/male/parispom/parispom_01.mdl", "models/pt/male/parispom/parispom_02.mdl",
                "models/pt/male/parispom/parispom_03.mdl", "models/pt/male/parispom/parispom_04.mdl",
                "models/pt/male/parispom/parispom_05.mdl", "models/pt/male/parispom/parispom_06.mdl",
                "models/pt/male/parispom/parispom_07.mdl", "models/pt/male/parispom/parispom_08.mdl",
                "models/pt/male/parispom/parispom_09.mdl", "models/pt/male/parispom/parispom_10.mdl",
                "models/pt/male/parispom/parispom_11.mdl", "models/mike/pariscity_roleplay/tenue_f1/male_01.mdl",
                "models/mike/pariscity_roleplay/tenue_f1/male_02.mdl", "models/mike/pariscity_roleplay/tenue_f1/male_03.mdl",
                "models/mike/pariscity_roleplay/tenue_f1/male_04.mdl", "models/mike/pariscity_roleplay/tenue_f1/male_05.mdl",
                "models/mike/pariscity_roleplay/tenue_f1/male_06.mdl", "models/mike/pariscity_roleplay/tenue_f1/male_07.mdl",
                "models/mike/pariscity_roleplay/tenue_f1/male_08.mdl", "models/mike/pariscity_roleplay/tenue_f1/male_10.mdl",
                "models/mike/pariscity_roleplay/tenue_f1/male_09.mdl", "models/mike/pariscity_roleplay/tenue_f1/male_11.mdl",
                "models/mike/pariscity_roleplay/tenue_f1_veste/male_01.mdl", "models/mike/pariscity_roleplay/tenue_f1_veste/male_02.mdl",
                "models/mike/pariscity_roleplay/tenue_f1_veste/male_03.mdl", "models/mike/pariscity_roleplay/tenue_f1_veste/male_04.mdl",
                "models/mike/pariscity_roleplay/tenue_f1_veste/male_05.mdl", "models/mike/pariscity_roleplay/tenue_f1_veste/male_06.mdl",
                "models/mike/pariscity_roleplay/tenue_f1_veste/male_07.mdl", "models/mike/pariscity_roleplay/tenue_f1_veste/male_08.mdl",
                "models/mike/pariscity_roleplay/tenue_f1_veste/male_09.mdl", "models/mike/pariscity_roleplay/tenue_f1_veste/male_10.mdl",
                "models/mike/pariscity_roleplay/tenue_f1_veste/male_11.mdl", "models/player/mike/pariscity_roleplay/pompier_polaire.mdl",
                "models/player/mike/pariscity_roleplay/pompier_polaire_03.mdl", "models/player/mike/pariscity_roleplay/pompier_polaire_04.mdl",
                "models/player/mike/pariscity_roleplay/pompier_polaire_05.mdl", "models/player/mike/pariscity_roleplay/pompier_polaire_06.mdl",
                "models/player/mike/pariscity_roleplay/pompier_polaire_07.mdl", "models/player/mike/pariscity_roleplay/pompier_polaire_08.mdl",
            } },
            { nom = "Tenue de feu", retire = true, modeles = {      -- 1.6.3 : retiré (demande du 26/12)
                "models/mike/sapeur_ds01.mdl", "models/mike/sapeur_ds02.mdl",
                "models/mike/sapeur_ds04.mdl", "models/mike/sapeur_ds05.mdl",
                "models/mike/sapeur_ds03.mdl", "models/pariscity_roleplay/tenue_feu_1.mdl",
                "models/pariscity_roleplay/tenue_feu_2.mdl", "models/pariscity_roleplay/tenue_feu_3.mdl",
                "models/pariscity_roleplay/tenue_feu_4.mdl", "models/pariscity_roleplay/tenue_feu_sable_1.mdl",
                "models/pariscity_roleplay/tenue_feu_sable_3.mdl", "models/pariscity_roleplay/tenue_feu_sable_2.mdl",
                "models/pariscity_roleplay/tenue_feu_sable_4.mdl",
            } },
            { nom = "GREX", retire = true, modeles = {      -- 1.6.3 : retiré (demande du 26/12)
                "models/mike/pariscity_roleplay/grex_bspp_02.mdl", "models/mike/pariscity_roleplay/grex_bspp_03.mdl",
                "models/mike/pariscity_roleplay/grex_bspp_04.mdl",
            } },
            { nom = "Cérémonie", modeles = {
                "models/mike/pariscity_roleplay/bspp/ceremonie/ceremonie_01.mdl", "models/mike/pariscity_roleplay/bspp/ceremonie/male_01_ceremonie.mdl",
                "models/mike/pariscity_roleplay/bspp/ceremonie/male_02_ceremonie.mdl", "models/mike/pariscity_roleplay/bspp/ceremonie/male_03_ceremonie.mdl",
                "models/mike/pariscity_roleplay/bspp/ceremonie/male_04_ceremonie.mdl", "models/mike/pariscity_roleplay/bspp/ceremonie/male_05_ceremonie.mdl",
                "models/mike/pariscity_roleplay/bspp/ceremonie/male_06_ceremonie.mdl", "models/mike/pariscity_roleplay/bspp/ceremonie/male_07_ceremonie.mdl",
                "models/mike/pariscity_roleplay/bspp/ceremonie/male_08_ceremonie.mdl", "models/mike/pariscity_roleplay/bspp/ceremonie/male_10_ceremonie.mdl",
                "models/mike/pariscity_roleplay/bspp/ceremonie/male_09_ceremonie.mdl", "models/mike/pariscity_roleplay/bspp/ceremonie/male_11_ceremonie.mdl",
                "models/mike/pariscity_roleplay/ceremonie_bspp/male_01.mdl", "models/mike/pariscity_roleplay/ceremonie_bspp/male_02.mdl",
                "models/mike/pariscity_roleplay/ceremonie_bspp/male_03.mdl", "models/mike/pariscity_roleplay/ceremonie_bspp/male_04.mdl",
                "models/mike/pariscity_roleplay/ceremonie_bspp/male_05.mdl", "models/mike/pariscity_roleplay/ceremonie_bspp/male_06.mdl",
                "models/mike/pariscity_roleplay/ceremonie_bspp/male_07.mdl", "models/mike/pariscity_roleplay/ceremonie_bspp/male_08.mdl",
                "models/mike/pariscity_roleplay/ceremonie_bspp/male_09.mdl", "models/mike/pariscity_roleplay/ceremonie_bspp/male_11.mdl",
            } },
        },
    },
    police = {
        nom = "Vestiaire de police", sousTitre = "Police nationale",
        categories = { "Police nationale" }, metiers = {},
        ToutVoir = { "Commissaire Police Nationale WL" },
        defaut = "Tenue modulable",      -- 1.6.1 : tenue portée tant que l'agent n'a rien choisi au vestiaire
        groupes = {
            -- 1.6.0 (25/12) : tenue modulable (pack « pn_tenues ») : un modèle par visage ; haut, pantalon, coiffe,
            -- gilet, chaussures, ceinturon, holster se choisissent par leur nom (sh_pn.lua) ; grade et écusson automatiques
            { nom = "Tenue modulable", modeles = {
                "models/pn_tenues/pn_polo_long_01.mdl", "models/pn_tenues/pn_polo_long_02.mdl",
                "models/pn_tenues/pn_polo_long_03.mdl", "models/pn_tenues/pn_polo_long_04.mdl",
                "models/pn_tenues/pn_polo_long_05.mdl", "models/pn_tenues/pn_polo_long_06.mdl",
                "models/pn_tenues/pn_polo_long.mdl", "models/pn_tenues/pn_polo_long_08.mdl",
                "models/pn_tenues/pn_polo_long_09.mdl",
            } },
            { nom = "Tenue de service", retire = true, modeles = {    -- 1.6.1 : retiré (demande du 26/12)
                "models/slayxi/hyperion/police/pn/police_male_01.mdl", "models/slayxi/hyperion/police/pn/police_male_02.mdl",
                "models/slayxi/hyperion/police/pn/police_male_03.mdl", "models/slayxi/hyperion/police/pn/police_male_04.mdl",
                "models/slayxi/hyperion/police/pn/police_male_05.mdl", "models/slayxi/hyperion/police/pn/police_male_06.mdl",
                "models/slayxi/hyperion/police/pn/police_male_07.mdl", "models/slayxi/hyperion/police/pn/police_male_08.mdl",
                "models/slayxi/hyperion/police/pn/police_male_09.mdl",
            } },
            { nom = "Police secours", retire = true, specialite = "secours", modeles = {
                "models/player/mike/police_cycliste_01.mdl", "models/player/mike/police_cycliste_02.mdl",
                "models/player/mike/police_cycliste_03.mdl", "models/player/mike/police_cycliste_veste_01.mdl",
                "models/player/mike/police_cycliste_veste_02.mdl", "models/player/mike/police_cycliste_veste_03.mdl",
                "models/player/mike/police_national_01.mdl", "models/player/mike/police_national_03.mdl",
                "models/player/mike/police_national_04.mdl", "models/player/mike/police_national_05.mdl",
                "models/player/mike/police_national_06.mdl", "models/player/mike/police_national_07.mdl",
                "models/player/mike/police_national_08.mdl", "models/player/mike/police_national_09.mdl",
                "models/player/mike/police_national_10.mdl",
            } },
            { nom = "CRS", retire = true, specialite = "crs", modeles = {
                "models/pt/female/police_nationale/crs_f_01.mdl", "models/pt/female/police_nationale/crs_f_02.mdl",
                "models/pt/female/police_nationale/crs_f_03.mdl", "models/pt/female/police_nationale/crs_f_04.mdl",
                "models/pt/female/police_nationale/crs_f_05.mdl", "models/pt/female/police_nationale/crs_f_06.mdl",
                "models/pt/female/police_nationale/crs_patrol_f_01.mdl", "models/pt/female/police_nationale/crs_patrol_f_02.mdl",
                "models/pt/female/police_nationale/crs_patrol_f_03.mdl", "models/pt/female/police_nationale/crs_patrol_f_04.mdl",
                "models/pt/female/police_nationale/crs_patrol_f_05.mdl", "models/pt/female/police_nationale/crs_patrol_f_06.mdl",
                "models/pt/male/police_nationale/crs_01.mdl", "models/pt/male/police_nationale/crs_02.mdl",
                "models/pt/male/police_nationale/crs_03.mdl", "models/pt/male/police_nationale/crs_04.mdl",
                "models/pt/male/police_nationale/crs_05.mdl", "models/pt/male/police_nationale/crs_06.mdl",
                "models/pt/male/police_nationale/crs_07.mdl", "models/pt/male/police_nationale/crs_08.mdl",
                "models/pt/male/police_nationale/crs_09.mdl", "models/pt/male/police_nationale/crs_10.mdl",
                "models/pt/male/police_nationale/crs_11.mdl", "models/pt/male/police_nationale/crs_patrol_01.mdl",
                "models/pt/male/police_nationale/crs_patrol_02.mdl", "models/pt/male/police_nationale/crs_patrol_03.mdl",
                "models/pt/male/police_nationale/crs_patrol_04.mdl", "models/pt/male/police_nationale/crs_patrol_05.mdl",
                "models/pt/male/police_nationale/crs_patrol_06.mdl", "models/pt/male/police_nationale/crs_patrol_07.mdl",
                "models/pt/male/police_nationale/crs_patrol_08.mdl", "models/pt/male/police_nationale/crs_patrol_09.mdl",
                "models/pt/male/police_nationale/crs_patrol_10.mdl", "models/pt/male/police_nationale/crs_patrol_11.mdl",
            } },
            { nom = "BAC", specialite = "bac", modeles = {      -- 1.6.2 : gardé avec la tenue modulable (demande du 26/12)
                "models/mike/pack2/male/baseballtee/male_01_bac_pm.mdl", "models/mike/pack2/male/baseballtee/male_02_bac_pm.mdl",
                "models/mike/pack2/male/baseballtee/male_03_bac_pm.mdl", "models/mike/pack2/male/baseballtee/male_04_bac_pm.mdl",
                "models/mike/pack2/male/baseballtee/male_05_bac_pm.mdl", "models/mike/pack2/male/baseballtee/male_06_bac_pm.mdl",
                "models/mike/pack2/male/baseballtee/male_07_bac_pm.mdl", "models/mike/pack2/male/baseballtee/male_08_bac_pm.mdl",
                "models/mike/pack2/male/baseballtee/male_09_bac_pm.mdl", "models/mike/pack2/male/flannel/male_01_fbac_pm.mdl",
                "models/mike/pack2/male/flannel/male_02_fbac_pm.mdl", "models/mike/pack2/male/flannel/male_03_fbac_pm.mdl",
                "models/mike/pack2/male/flannel/male_04_fbac_pm.mdl", "models/mike/pack2/male/flannel/male_05_fbac_pm.mdl",
                "models/mike/pack2/male/flannel/male_06_fbac_pm.mdl", "models/mike/pack2/male/flannel/male_07_fbac_pm.mdl",
                "models/mike/pack2/male/flannel/male_08_fbac_pm.mdl", "models/mike/pack2/male/flannel/male_09_fbac_pm.mdl",
                "models/player/mike/police_bac75n_01.mdl", "models/player/mike/police_bac75n_02.mdl",
                "models/player/mike/police_bac75n_03.mdl",
            } },
            { nom = "CMP (motards)", retire = true, specialite = "cmp", modeles = {
                "models/pt/male/motard_fr/motard_01.mdl", "models/pt/male/motard_fr/motard_02.mdl",
                "models/pt/male/motard_fr/motard_03.mdl", "models/pt/male/motard_fr/motard_04.mdl",
                "models/pt/male/motard_fr/motard_05.mdl", "models/pt/male/motard_fr/motard_07.mdl",
                "models/pt/male/motard_fr/motard_06.mdl", "models/pt/male/motard_fr/motard_08.mdl",
                "models/pt/male/motard_fr/motard_09.mdl", "models/pt/male/motard_fr/motard_10.mdl",
                "models/pt/male/motard_fr/motard_11.mdl",
            } },
            -- 1.5.2 (16/12) : Police judiciaire (spécialité « pj » de lp_police ≥ 1.18.0, Brigadier-chef et plus).
            -- Tenue d'intervention PJ (pack Workshop « Liberty Paris - Police judiciaire »), costumes, quelques tenues BAC.
            { nom = "Police judiciaire", retire = true, specialite = "pj", modeles = {
                "models/player/lp_pj_unif.mdl",
                "models/player/suits/male_01_closed_tie.mdl", "models/player/suits/male_03_closed_tie.mdl",
                "models/player/suits/male_04_closed_tie.mdl", "models/player/suits/male_08_closed_tie.mdl",
                "models/player/suits/male_09_closed_tie.mdl",
                "models/mike/pack2/male/flannel/male_01_fbac_pm.mdl", "models/mike/pack2/male/flannel/male_04_fbac_pm.mdl",
                "models/mike/pack2/male/flannel/male_07_fbac_pm.mdl", "models/mike/pack2/male/baseballtee/male_02_bac_pm.mdl",
                "models/mike/pack2/male/baseballtee/male_05_bac_pm.mdl", "models/mike/pack2/male/baseballtee/male_08_bac_pm.mdl",
            } },
            { nom = "Commissaire", retire = true, metiers = { "Commissaire Police Nationale WL" }, modeles = {
                "models/mike/igpn/pariscity_roleplay/male_igpn_01.mdl", "models/mike/igpn/pariscity_roleplay/male_igpn_02.mdl",
                "models/mike/igpn/pariscity_roleplay/male_igpn_03.mdl", "models/mike/igpn/pariscity_roleplay/male_igpn_04.mdl",
                "models/mike/igpn/pariscity_roleplay/male_igpn_05.mdl", "models/mike/igpn/pariscity_roleplay/male_igpn_06.mdl",
                "models/mike/igpn/pariscity_roleplay/male_igpn_07.mdl", "models/mike/igpn/pariscity_roleplay/male_igpn_08.mdl",
                "models/mike/igpn/pariscity_roleplay/male_igpn_09.mdl", "models/players/mike/pariscity_roleplay/alain_walter_police.mdl",
            } },
        },
    },
    raid = {
        nom = "Vestiaire du RAID", sousTitre = "RAID",
        categories = { "RAID" }, metiers = {},
        groupes = {
            { nom = "Tenue RAID", modeles = {
                "models/mike/pariscity_roleplay/raid/male_01.mdl", "models/mike/pariscity_roleplay/raid/male_02.mdl",
                "models/mike/pariscity_roleplay/raid/male_04.mdl", "models/mike/pariscity_roleplay/raid/male_05.mdl",
                "models/mike/pariscity_roleplay/raid/male_06.mdl", "models/mike/pariscity_roleplay/raid/male_07.mdl",
                "models/mike/pariscity_roleplay/raid/male_08.mdl", "models/mike/pariscity_roleplay/raid/male_09.mdl",
                "models/mike/pariscity_roleplay/raid/male_11.mdl", "models/slayxi/hyperion/police/raid/raid1_m.mdl",
            } },
            { nom = "Tenue RAID (variante)", modeles = {
                "models/mike/pariscity_roleplay/raid/male_01_03.mdl", "models/mike/pariscity_roleplay/raid/male_03.mdl",
                "models/mike/pariscity_roleplay/raid/male_02_03.mdl", "models/mike/pariscity_roleplay/raid/male_03_03.mdl",
                "models/mike/pariscity_roleplay/raid/male_04_03.mdl", "models/mike/pariscity_roleplay/raid/male_05_03.mdl",
                "models/mike/pariscity_roleplay/raid/male_06_03.mdl", "models/mike/pariscity_roleplay/raid/male_07_03.mdl",
                "models/mike/pariscity_roleplay/raid/male_08_03.mdl", "models/mike/pariscity_roleplay/raid/male_09_03.mdl",
                "models/mike/pariscity_roleplay/raid/male_11_03.mdl",
            } },
            { nom = "Opérationnel", modeles = {
                "models/mike/pariscity_roleplay/raid_operationnel/male_01_03.mdl", "models/mike/pariscity_roleplay/raid_operationnel/male_02_03.mdl",
                "models/mike/pariscity_roleplay/raid_operationnel/male_03_03.mdl", "models/mike/pariscity_roleplay/raid_operationnel/male_04_03.mdl",
                "models/mike/pariscity_roleplay/raid_operationnel/male_05_03.mdl", "models/mike/pariscity_roleplay/raid_operationnel/male_06_03.mdl",
                "models/mike/pariscity_roleplay/raid_operationnel/male_07_03.mdl", "models/mike/pariscity_roleplay/raid_operationnel/male_08_03.mdl",
                "models/mike/pariscity_roleplay/raid_operationnel/male_09_03.mdl", "models/mike/pariscity_roleplay/raid_operationnel/male_11_03.mdl",
            } },
        },
    },
    -- 1.4.0 (28/10) : agents de la DIR (catégorie DarkRP « DIR »)
    dir = {
        nom = "Vestiaire de la DIR", sousTitre = "Direction interdépartementale des routes",
        categories = { "DIR" }, metiers = {},
        groupes = {
            { nom = "Tenue DIR", modeles = {
                "models/mike/dir_01.mdl", "models/mike/dir_02.mdl", "models/mike/dir_03.mdl",
            } },
        },
    },
    -- 1.4.2 (28/10) : mairie (catégorie DarkRP « Mairie ») — chaque groupe réservé à son métier.
    -- sansArmoire : pas de vestiaire à poser, le choix du modèle se fait depuis le menu C (« Changer de vêtements »).
    mairie = {
        nom = "Tenues de la mairie", sousTitre = "Hôtel de ville", sansArmoire = true,
        categories = { "Mairie" }, metiers = {},
        groupes = {
            { nom = "Maire", metiers = { "Maire" }, modeles = {
                "models/pt/male/pol/mayor_1.mdl", "models/pt/male/pol/mayor_2.mdl",
                "models/pt/male/pol/mayor_3.mdl", "models/pt/male/pol/mayor_4.mdl",
                "models/pt/male/pol/mayor_5.mdl", "models/pt/male/pol/mayor_6.mdl",
                "models/pt/male/pol/mayor_7.mdl", "models/pt/male/pol/mayor_8.mdl",
                "models/pt/male/pol/mayor_9.mdl", "models/pt/male/pol/mayor_10.mdl",
                "models/pt/male/pol/mayor_11.mdl",
            } },
            { nom = "Maire (femme)", metiers = { "Maire" }, modeles = {
                "models/pt/female/pol/mayor_f_01.mdl", "models/pt/female/pol/mayor_f_02.mdl",
                "models/pt/female/pol/mayor_f_03.mdl", "models/pt/female/pol/mayor_f_04.mdl",
                "models/pt/female/pol/mayor_f_05.mdl", "models/pt/female/pol/mayor_f_06.mdl",
            } },
            { nom = "Garde du maire", metiers = { "Garde du maire" }, modeles = {
                "models/player/suits/male_01_closed_tie.mdl", "models/player/suits/male_03_closed_tie.mdl",
                "models/player/suits/male_04_closed_tie.mdl", "models/player/suits/male_08_closed_tie.mdl",
                "models/player/suits/male_09_closed_tie.mdl",
            } },
        },
    },
    -- 1.4.3 (14/11) : métier Enfant (modèle fixe kid01) — ses vêtements (groupes de pièces, skins) se changent
    -- depuis le menu C, comme la mairie ; choix mémorisé pour le personnage. Réservé au métier « Enfant » (nom exact).
    enfant = {
        nom = "Vêtements", sousTitre = "Enfant", sansArmoire = true,
        categories = {}, metiers = { "Enfant" },
        groupes = {
            { nom = "Enfant", metiers = { "Enfant" }, modeles = {
                "models/dev&modeling/steve/kid01.mdl",
            } },
        },
    },
}
LPTenues.OrdreArmoires = { "civil", "pompier", "police", "raid", "dir", "mairie", "enfant" }

LPTenues.ArmoireModele = "models/props_c17/lockers001a.mdl"   -- vestiaire métallique HL2
LPTenues.ArmoireDistance = 150                                -- distance max pour l'utiliser

--[[ Liste à plat d'un type d'armoire :
     { modeles = { chemin, … }, groupes = { { nom, def, sections = { { nom, debut, fin } } } } }
     L'index envoyé par le client désigne une entrée de « modeles ».            ]]
local cache = {}
function LPTenues.ListeArmoire(typ)
    if cache[typ] then return cache[typ] end
    local def = LPTenues.Armoires[typ]
    if not def then return nil end
    local liste = { modeles = {}, groupes = {} }
    local function ajouterGroupe(nomGroupe, sections, defGroupe)
        local g = { nom = nomGroupe, def = defGroupe or {}, sections = {} }
        for _, sec in ipairs(sections) do
            local debut = #liste.modeles + 1
            for _, m in ipairs(sec.modeles or {}) do liste.modeles[#liste.modeles + 1] = m end
            if #liste.modeles >= debut then g.sections[#g.sections + 1] = { nom = sec.nom, debut = debut, fin = #liste.modeles } end
        end
        if #g.sections > 0 then liste.groupes[#liste.groupes + 1] = g end
    end
    if def.source == "personnages" then
        local p = LPPerso and LPPerso.Config and LPPerso.Config.ModelesParStyle or {}
        ajouterGroupe("Homme", p.H or {})
        ajouterGroupe("Femme", p.F or {})
    else
        for _, g in ipairs(def.groupes or {}) do
            if not g.retire then ajouterGroupe(g.nom or "Tenues", { { nom = g.nom or "Tenues", modeles = g.modeles } }, g) end
        end
    end
    cache[typ] = liste
    return liste
end

function LPTenues.IndexModele(typ, modele)
    local l = LPTenues.ListeArmoire(typ)
    if not l or not modele then return 0 end
    modele = string.lower(modele)
    for i, m in ipairs(l.modeles) do if string.lower(m) == modele then return i end end
    return 0
end

local function nomMetier(ply)
    local job = ply.getJobTable and ply:getJobTable()
    return job and job.name or "", job
end

-- le joueur a-t-il accès à ce type d'armoire ? (civil : tout le monde)
function LPTenues.AccesArmoire(ply, typ)
    local def = LPTenues.Armoires[typ]
    if not def then return false end
    if def.source == "personnages" then return true end
    local nom, job = nomMetier(ply)
    if not job then return false end
    for _, c in ipairs(def.categories or {}) do if job.category == c then return true end end
    for _, n in ipairs(def.metiers or {}) do if nom == n then return true end end
    return false
end

-- accès à un groupe de modèles d'une armoire (métier réservé, spécialité)
function LPTenues.AccesGroupe(ply, typ, groupe)
    if not LPTenues.AccesArmoire(ply, typ) then return false end
    local def, g = LPTenues.Armoires[typ], groupe.def or {}
    local nom = nomMetier(ply)
    for _, n in ipairs(def.ToutVoir or {}) do if nom == n then return true end end
    if g.metiers then
        local ok = false
        for _, n in ipairs(g.metiers) do if nom == n then ok = true end end
        if not ok then return false end
    end
    if g.specialite and g.specialite ~= "secours" then
        local r = hook.Run("LPTenues_AccesSpecialite", ply, typ, g.specialite)
        if r ~= nil then return r == true end
        return LPTenues.SpecialitesLibres == true
    end
    return true
end

-- l'index de modèle est-il autorisé pour ce joueur ?
function LPTenues.IndexAutorise(ply, typ, index)
    local l = LPTenues.ListeArmoire(typ)
    if not l then return false end
    for _, g in ipairs(l.groupes) do
        for _, sec in ipairs(g.sections) do
            if index >= sec.debut and index <= sec.fin then return LPTenues.AccesGroupe(ply, typ, g) end
        end
    end
    return false
end

-- type d'armoire dont dépend le métier actuel du joueur (nil si aucun)
function LPTenues.TypeDuMetier(ply)
    for _, typ in ipairs(LPTenues.OrdreArmoires) do
        if LPTenues.Armoires[typ].source ~= "personnages" and LPTenues.AccesArmoire(ply, typ) then return typ end
    end
end

--[[ 1.6.1 — tenue à remettre à un joueur pour son métier à vestiaire :
     1. sa tenue mémorisée, si elle est toujours proposée et toujours accessible ;
     2. sinon la tenue par défaut du vestiaire (« defaut »), avec un visage qui reste le même pour un personnage ;
     3. sinon nil : le modèle du métier (jobs.lua) reste.
     Renvoie { modele, skin, bodygroups }, et true en second si c'est la tenue par défaut. ]]
function LPTenues.TenueParDefaut(ply, typ)
    local def = LPTenues.Armoires[typ]
    local l = def and def.defaut and LPTenues.ListeArmoire(typ)
    if not l then return nil end
    for _, g in ipairs(l.groupes) do
        if g.nom == def.defaut and LPTenues.AccesGroupe(ply, typ, g) then
            local sec = g.sections[1]
            local n = sec.fin - sec.debut + 1
            local id = ply.LPPerso and tonumber(ply.LPPerso.id) or 0
            local modele = l.modeles[sec.debut + (id % n)]
            if modele and util.IsValidModel(modele) then return { modele = modele, skin = 0, bodygroups = "" } end
            return nil
        end
    end
end

function LPTenues.ChoixMetier(ply, typ)
    local choix = ply.LPTenuesMetiers and ply.LPTenuesMetiers[typ]
    if choix and util.IsValidModel(choix.modele)
        and LPTenues.IndexAutorise(ply, typ, LPTenues.IndexModele(typ, choix.modele)) then
        return choix, false
    end
    local d = LPTenues.TenueParDefaut(ply, typ)
    if d then return d, true end
end

