-- oink.industries
-- lua source: addons/ark_core/lua/autorun/sh_ark_fps_surveillance.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- SURVEILLANCE PASSIVE DU COUT DES TECHNIQUES (07/12/2026, demande de Slayn : « surveiller vraiment le cout des spells ce
-- soir, si jamais ils font lag ou prennent des FPS, sans faire lag le serveur ou les joueurs »).
--
-- Client, pour tous, sans rien afficher :
--   · a chaque image, le temps d'image va dans des compteurs fixes (histogramme, images de plus de 30, 50 et 100 ms) :
--     aucune table ni chaine creee par image (les dechets allongent la phase atomique du GC, voir cl_ark_gc_pause.lua) ;
--   · techniques presentes : les entites des sorts V2 (liste F.CLASSES, sous-sort du Futon et du Katon kt), suivies par
--     OnEntityCreated / EntityRemoved, et comptees 4 fois par seconde si elles ne sont pas dormantes (donc dessinees) ;
--   · chaque image est rangee « sans technique » (base) ou au compte de chaque technique presente ;
--   · a-coups d'apparition : image de plus de 50 ms dans les 1,5 s qui suivent la creation d'une entite de sort ;
--   · toutes les 60 s, un resume de moins de 0,5 Ko part au serveur. Rien n'est envoye sans 10 s d'images utiles.
-- Cote serveur :
--   · recepteur protege a la source : joueur valide, 1 resume par 40 s et par joueur, taille plafonnee, tout borne ;
--   · cout serveur : periode de chaque tick (SysTime dans Tick), rangee comme cote client (base / entites de sorts
--     presentes / lancers en cours des moteurs Doton, Raiton, Suiton par leurs hooks _Lance et _Fin) ;
--   · une ligne JSON par resume client et une par minute serveur, ecrites en UNE fois par minute dans
--     data/ark_fps_surv/surv_AAAAMMJJ.jsonl.txt. Aucun identifiant de joueur, aucun pseudo, aucune adresse.
-- Interrupteurs : ark_fps_surv 0 (serveur, replique : coupe tout le monde), ark_fps_surv_cl 0 (un client).

if SERVER then AddCSLuaFile() end

ARK_FPSSURV = ARK_FPSSURV or {}
local F = ARK_FPSSURV

-- Liste COMMUNE au client et au serveur : l'identifiant reseau est l'indice (ne jamais inserer, seulement ajouter a la fin).
F.CLASSES = {
    "ark_doton_astre", "ark_doton_dome", "ark_doton_machoire", "ark_doton_pilon", "ark_doton_roche", "ark_doton_tombe",
    "ark_katon_hiden",
    "ark_raiton_kirin", "ark_raiton_lasso", "ark_raiton_ligne", "ark_raiton_pluie",
    "ark_suiton_bulle", "ark_suiton_goutte", "ark_suiton_hiden", "ark_suiton_megido", "ark_suiton_miroir",
    "ark_suiton_pousse", "ark_suiton_prison",
    "ark_futon_yu_sort", "ark_katon_kt_sort",
    "ark_futon_yu_sort:x", "ark_futon_yu_sort:a", "ark_futon_yu_sort:s", "ark_futon_yu_sort:b", "ark_futon_yu_sort:c",
    "ark_futon_yu_sort:d",
    "ark_katon_kt_sort:a", "ark_katon_kt_sort:b", "ark_katon_kt_sort:c", "ark_katon_kt_sort:d",
    -- 08/12 : Saiken et Fuinjutsu (entites, puis noms donnes par les sondes des modules : ARK_FPSSURV_SONDES plus bas)
    "ark_saiken_bulle", "ark_fuinjutsu_gedo", "ark_fuinjutsu_biju",
    "saiken:forme", "saiken:manteau", "saiken:gueule", "saiken:prison", "saiken:liquide", "saiken:bulles", "saiken:evt",
    "fuinjutsu:scellement", "fuinjutsu:gedo_recr",
    -- 09/12 : techniques hors natures, par famille (classe -> famille : F.FAMILLE plus bas), et la pupille de soi
    -- (contours des pupilles dessines chez ce joueur : sonde v1_pupille plus bas)
    "v1:clans", "v1:kg", "v1:subs", "v1:kenjutsu", "v1:ermites", "v1:forces", "v1:minato", "v1:combat",
    "v1:pupille_soi",
    -- 16/12 : detail EN PLUS de la famille (F.DETAIL plus bas), et les porteurs des kunais de Minato (sonde v1_minato)
    "v1:cl_uchiha", "v1:cl_hyuga", "v1:cl_chinoike", "v1:cl_suiko", "v1:cl_eau", "v1:cl_sabaku", "v1:cl_aburame",
    "v1:cl_kibutsuji", "v1:minato_soi", "v1:minato_autre", "v1:cl_reste",
    -- 18/12 : une technique envoyee a toute la map (TRANSMIT_ALWAYS, liste PARTOUT plus bas) a plus de 9 000 u de l'oeil
    "nv2:loin",
    -- 18/12 soir (Optimisation : « un detail par classe sous nv2:loin… il dirait laquelle coute au loin ») : la meme image compte
    -- AUSSI sous « loin:<classe> » (classe sans « ark_ »), comme v1:cl_* sous v1:clans ; nv2:loin garde son total.
    "loin:raiton_pluie", "loin:raiton_lasso", "loin:raiton_ligne", "loin:raiton_kirin", "loin:doton_astre",
    "loin:doton_machoire", "loin:doton_pilon", "loin:doton_roche", "loin:doton_tombe", "loin:katon_hiden", "loin:suiton_goutte",
    "loin:suiton_hiden", "loin:suiton_megido", "loin:suiton_miroir", "loin:suiton_pousse",
}
F.ID = {}
for i, c in ipairs(F.CLASSES) do F.ID[c] = i end
-- Comptes EN PLUS, sans sortir l'image de la base : un porteur vu seul n'etait pas une technique avant le 16/12, et la base
-- (images sans technique) sert de reference a toutes les autres.
F.HORS_BASE = { [F.ID["v1:minato_soi"]] = true, [F.ID["v1:minato_autre"]] = true }
-- v1:clans regroupe plus de 60 entites et pese le plus lourd sur quatre soirs, sans dire laquelle : prefixe de classe -> detail
F.DETAIL = {
    { "jutsu_uchiha_", "v1:cl_uchiha" }, { "jutsu_amaterasu_", "v1:cl_uchiha" }, { "jutsu_hyuga_", "v1:cl_hyuga" },
    { "jutsu_chinoike_", "v1:cl_chinoike" }, { "ent_ark_suiko_", "v1:cl_suiko" }, { "ent_kusamaru_", "v1:cl_suiko" },
    { "jutsu_hoshigaki_", "v1:cl_eau" }, { "jutsu_hozuki_", "v1:cl_eau" }, { "jutsu_sabaku_", "v1:cl_sabaku" },
    { "ent_ark_aburame_", "v1:cl_aburame" }, { "jutsu_kibutsuji_", "v1:cl_kibutsuji" }, { "ent_kibutsuji_", "v1:cl_kibutsuji" },
}
-- 09/12 : entites des techniques hors natures -> famille (genere depuis lua/entities des addons de techniques,
-- scratchpad ft/familles_entites.py). Une classe absente n'est simplement pas suivie.
F.FAMILLE = {
    ["ark_kaguya_fougeres_bone"] = "v1:clans", ["ark_karatachi_basilic"] = "v1:clans",
    ["ark_karatachi_brume"] = "v1:clans", ["ark_karatachi_monture"] = "v1:clans",
    ["ark_karatachi_shuriken"] = "v1:clans", ["ark_nara_ombre"] = "v1:clans", ["ark_salamandre_cloud"] = "v1:clans",
    ["ent_ark_aburame_mouche"] = "v1:clans", ["ent_ark_aburame_nuee"] = "v1:clans",
    -- clan Suiko (09/12/2026)
    ["ent_ark_suiko_ronces"] = "v1:clans", ["ent_ark_suiko_pollen"] = "v1:clans", ["ent_ark_suiko_jardin"] = "v1:clans",
    ["ent_ark_suiko_bourgeon"] = "v1:clans", ["ent_ark_suiko_pollen_fleur"] = "v1:clans",
    ["ent_kibutsuji_cataclysme_meteor"] = "v1:clans", ["ent_kusamaru_fleurs"] = "v1:clans",
    ["ent_kusamaru_pollen"] = "v1:clans", ["ent_kusamaru_ronce"] = "v1:clans", ["ent_kusamaru_seve"] = "v1:clans",
    ["ent_yamanaka_pantin"] = "v1:clans", ["jutsu_amaterasu_arrow"] = "v1:clans",
    ["jutsu_chinoike_brouillard"] = "v1:clans", ["jutsu_chinoike_dragon"] = "v1:clans",
    ["jutsu_chinoike_hemorragie"] = "v1:clans", ["jutsu_chinoike_ketsuryugan"] = "v1:clans",
    ["jutsu_chinoike_marre"] = "v1:clans", ["jutsu_chinoike_pluie_sang"] = "v1:clans",
    ["jutsu_fuma_shuriken"] = "v1:clans", ["jutsu_hoshigaki_charge"] = "v1:clans",
    ["jutsu_hoshigaki_hamecon"] = "v1:clans", ["jutsu_hoshigaki_hamecon_proj"] = "v1:clans",
    ["jutsu_hoshigaki_megalodon"] = "v1:clans", ["jutsu_hoshigaki_partiel"] = "v1:clans",
    ["jutsu_hoshigaki_prison"] = "v1:clans", ["jutsu_hozuki_armure"] = "v1:clans",
    ["jutsu_hozuki_flaque"] = "v1:clans", ["jutsu_hozuki_pistoleteau"] = "v1:clans",
    ["jutsu_hozuki_sphere_absorption"] = "v1:clans", ["jutsu_hyuga_128"] = "v1:clans",
    ["jutsu_hyuga_64"] = "v1:clans", ["jutsu_hyuga_byakugan"] = "v1:clans", ["jutsu_hyuga_hands"] = "v1:clans",
    ["jutsu_hyuga_tourbillon"] = "v1:clans", ["jutsu_kaguya_armure_aura"] = "v1:clans",
    ["jutsu_kaguya_fingerbullet"] = "v1:clans", ["jutsu_kaguya_poing_os"] = "v1:clans",
    ["jutsu_kibutsuji_armure_slash"] = "v1:clans", ["jutsu_kibutsuji_cataclysme_zone"] = "v1:clans",
    ["jutsu_kibutsuji_sphere_ombres"] = "v1:clans", ["jutsu_mugen_wings"] = "v1:clans",
    ["jutsu_sabaku_coffin"] = "v1:clans", ["jutsu_sabaku_quicksand"] = "v1:clans",
    ["jutsu_sabaku_sandstorm"] = "v1:clans", ["jutsu_sabaku_shield"] = "v1:clans",
    ["jutsu_sabaku_tornado"] = "v1:clans", ["jutsu_senju_chakra"] = "v1:clans", ["jutsu_senju_ermite"] = "v1:clans",
    ["jutsu_senju_force"] = "v1:clans", ["jutsu_senju_revit"] = "v1:clans", ["jutsu_senju_scroll"] = "v1:clans",
    ["jutsu_senju_torii"] = "v1:clans", ["jutsu_uchiha_amaterasu"] = "v1:clans",
    ["jutsu_uchiha_fireball"] = "v1:clans", ["jutsu_uchiha_fleche_indra"] = "v1:clans",
    ["jutsu_uchiha_genjutsu"] = "v1:clans", ["jutsu_uchiha_sharingan"] = "v1:clans",
    ["jutsu_uchiha_susano_armure"] = "v1:clans", ["jutsu_uchiha_susano_complet"] = "v1:clans",
    ["jutsu_uchiha_susano_parfait"] = "v1:clans",
    ["jutsu_uzumaki_chaines"] = "v1:clans", ["jutsu_uzumaki_cocon"] = "v1:clans",
    ["shika_marionnette_rp"] = "v1:clans", ["shika_puppet_capture"] = "v1:clans",
    ["shika_puppet_slasher"] = "v1:clans", ["shika_puppet_solo"] = "v1:clans",
    ["subjutsu_poison_dragon"] = "v1:clans",
    ["ark_kunai"] = "v1:combat", ["ark_kunai_explosive"] = "v1:combat", ["ent_ark_aura_recharge"] = "v1:combat",
    ["ark_ermite_crapaud_huile"] = "v1:ermites", ["ark_ermite_d101nj1_vague"] = "v1:ermites",
    ["ark_ermite_d101nj1_zone"] = "v1:ermites", ["ark_ermite_d101nj2_onde"] = "v1:ermites",
    ["ark_ermite_gamachu"] = "v1:ermites", ["ark_ermite_katsuyu"] = "v1:ermites",
    ["ark_ermite_projectile"] = "v1:ermites", ["ark_ermite_summonsnake_aoda"] = "v1:ermites",
    ["ark_kuchi_kabuto_grand_serpent"] = "v1:ermites", ["ark_kuchi_kabuto_pluie_crocs"] = "v1:ermites",
    ["ark_kuchi_katsuyu"] = "v1:ermites", ["ark_kuchi_katsuyu_globe"] = "v1:ermites",
    ["ark_fs_bureau"] = "v1:forces", ["ark_fs_bureau_kiri"] = "v1:forces", ["ark_fs_bureau_konoha"] = "v1:forces",
    ["ark_fs_bureau_suna"] = "v1:forces",
    ["ark_epee_brume_cloud"] = "v1:kenjutsu", ["ark_epee_flamme_cloud"] = "v1:kenjutsu",
    ["ark_piece_avarice"] = "v1:kenjutsu", ["ark_rita_soleil"] = "v1:kenjutsu",
    ["ent_ken_dragon_wave"] = "v1:kenjutsu", ["ent_ken_fuma_shuriken"] = "v1:kenjutsu",
    ["ent_sdf_sakin_wave"] = "v1:kenjutsu",
    ["ent_yoko_wave"] = "v1:kenjutsu", ["jutsu_corail_kurabu"] = "v1:kenjutsu",
    ["ent_bakuton_araignee"] = "v1:kg", ["ent_bakuton_araignee_kamikaze"] = "v1:kg",
    ["ent_bakuton_argile"] = "v1:kg", ["ent_bakuton_bird"] = "v1:kg", ["ent_bakuton_golem"] = "v1:kg",
    ["ent_bakuton_oiseau_grand"] = "v1:kg", ["ent_bakuton_oiseau_petit"] = "v1:kg", ["ent_deiton_boule"] = "v1:kg",
    ["ent_deiton_dragon"] = "v1:kg", ["ent_deiton_flaque"] = "v1:kg", ["ent_deiton_projection"] = "v1:kg",
    ["ent_deiton_wolf"] = "v1:kg", ["ent_hyoton_arene"] = "v1:kg", ["ent_hyoton_dragon"] = "v1:kg",
    ["ent_hyoton_glisse_fx"] = "v1:kg", ["ent_hyoton_patinoire"] = "v1:kg", ["ent_hyoton_petit_dragon"] = "v1:kg",
    ["ent_hyoton_rempart_ligne"] = "v1:kg", ["ent_hyoton_rempart_spike"] = "v1:kg",
    ["ent_inkuton_gardien"] = "v1:kg", ["ent_inkuton_moine"] = "v1:kg", ["ent_inkuton_oiseau"] = "v1:kg",
    ["ent_inkuton_singe"] = "v1:kg", ["ent_inkuton_tigre"] = "v1:kg", ["ent_jikuton_zone_temporelle"] = "v1:kg",
    ["ent_kami_lance"] = "v1:kg", ["ent_kami_papier_wall"] = "v1:kg", ["ent_kami_papillon"] = "v1:kg",
    ["ent_kami_roues"] = "v1:kg", ["ent_kami_wings"] = "v1:kg", ["ent_komyoton_projectile"] = "v1:kg",
    ["ent_meiton_souffle"] = "v1:kg", ["ent_meiton_vague"] = "v1:kg", ["ent_mokuton_dragon"] = "v1:kg",
    ["ent_mokuton_fleur"] = "v1:kg", ["ent_mokuton_golem_dragon"] = "v1:kg",
    ["ent_mokuton_golem_transform"] = "v1:kg", ["ent_mokuton_hand"] = "v1:kg", ["ent_mokuton_hand_visual"] = "v1:kg",
    ["ent_mokuton_mains"] = "v1:kg", ["ent_mokuton_miriade_hand"] = "v1:kg", ["ent_mokuton_ronce"] = "v1:kg",
    ["ent_mokuton_ronce_pic"] = "v1:kg", ["ent_ranton_nuage_mount"] = "v1:kg", ["ent_ranton_panthere"] = "v1:kg",
    ["ent_sakin_obelisque"] = "v1:kg", ["ent_sakin_soldat"] = "v1:kg",
    ["ent_shakuton_fog"] = "v1:kg", ["ent_shakuton_inferno"] = "v1:kg", ["ent_shakuton_orb_big"] = "v1:kg",
    ["ent_shoton_block"] = "v1:kg", ["ent_shoton_cristal"] = "v1:kg", ["ent_shoton_dragon_mount"] = "v1:kg",
    ["ent_shoton_spikes"] = "v1:kg", ["ent_shoton_tempete"] = "v1:kg", ["ent_sokuton_kage_remnant"] = "v1:kg",
    ["ent_yoton_boule"] = "v1:kg", ["ent_yoton_flaque"] = "v1:kg", ["ent_yoton_golem"] = "v1:kg",
    ["jutsu_futtontornade"] = "v1:kg", ["jutsu_sakin_cloud"] = "v1:kg", ["jutsu_sakin_golem"] = "v1:kg",
    ["jutsu_sakin_shield"] = "v1:kg", ["jutsu_sakin_trap"] = "v1:kg", ["jutsu_sakin_wave"] = "v1:kg",
    ["jutsu_taiton_cross_proj"] = "v1:kg", ["jutsu_taiton_orbit_center"] = "v1:kg",
    ["jutsu_taiton_slash_proj"] = "v1:kg", ["jutsu_taiton_small_tornado"] = "v1:kg", ["jutsu_yoton_boule"] = "v1:kg",
    ["jutsu_yoton_hands"] = "v1:kg", ["jutsu_yoton_zone"] = "v1:kg",
    ["ark_minato_kunai"] = "v1:minato",
    ["ark_clone_medecin"] = "v1:subs", ["ark_hana_projectile"] = "v1:subs", ["ark_invocation_enma"] = "v1:subs",
    ["ark_itononome_coffin"] = "v1:subs", ["ark_itononome_vaisseau"] = "v1:subs", ["ark_jiton_bomb"] = "v1:subs",
    ["ark_jiton_clone"] = "v1:subs", ["ark_jiton_cube"] = "v1:subs", ["ark_jiton_fist"] = "v1:subs",
    ["ark_jiton_fists"] = "v1:subs", ["ark_jiton_hammer"] = "v1:subs", ["ark_jiton_pic"] = "v1:subs",
    ["ark_jiton_rain"] = "v1:subs", ["ark_jiton_shuriken"] = "v1:subs", ["ark_jiton_wings"] = "v1:subs",
    ["ark_kakuzu_bras"] = "v1:subs", ["ark_poigne_singe"] = "v1:subs", ["ark_summon_katsuyu"] = "v1:subs",
    ["ark_susano_parfait"] = "v1:subs", ["ark_susano_parfait_orbe"] = "v1:subs", ["ark_vignes"] = "v1:subs",
    ["ent_ark_dome_barriere"] = "v1:subs", ["ent_ark_katon_ryu"] = "v1:subs",
    ["ent_ark_katon_tourbillon"] = "v1:subs", ["ent_ark_kurotsuki"] = "v1:subs",
    ["ent_ark_multiclonage_clone"] = "v1:subs", ["ent_ark_palourde"] = "v1:subs", ["ent_ark_salamandre"] = "v1:subs",
    ["ent_ark_sceau_barriere"] = "v1:subs", ["ent_ark_scorpion"] = "v1:subs",
    ["ent_ark_taiyogan_soleil"] = "v1:subs", ["jutsu_chaine_jugement"] = "v1:subs",
    ["jutsu_chinoike_blood_ball"] = "v1:subs", ["jutsu_desintegration"] = "v1:subs",
    ["jutsu_doton_bullet"] = "v1:subs", ["jutsu_entravement_vague"] = "v1:subs",
    ["jutsu_ermitearaignee"] = "v1:subs", ["jutsu_ermitecrapeau"] = "v1:subs", ["jutsu_ermitelimace"] = "v1:subs",
    ["jutsu_ermitescorpion"] = "v1:subs", ["jutsu_ermiteserpent"] = "v1:subs", ["jutsu_isobu"] = "v1:subs",
    ["jutsu_isobu_proj"] = "v1:subs", ["jutsu_kurama_bijuu_dama"] = "v1:subs", ["jutsu_lance_raiton"] = "v1:subs",
    ["jutsu_raiton_arrow"] = "v1:subs", ["jutsu_sabaku_shukaku"] = "v1:subs",
    ["jutsu_sabaku_shukaku_hand"] = "v1:subs", ["jutsu_sabaku_shukaku_proj"] = "v1:subs",
    ["jutsu_spider_web"] = "v1:subs", ["jutsu_suiton_bulle"] = "v1:subs",
    ["jutsu_zone_soin"] = "v1:subs", ["npc_shadow_clone"] = "v1:subs", ["prison_fuinjutsu"] = "v1:subs",
    ["sub_boule_feu_electrifiee"] = "v1:subs", ["sub_katon_phoenix"] = "v1:subs", ["sub_loup_feu"] = "v1:subs",
    ["subjutsu_hiraishin_kunai"] = "v1:subs", ["subjutsu_vol_destructeur_tornado"] = "v1:subs",
    ["subjutsu_water_dragon"] = "v1:subs",
}
F.SOUS = { ark_futon_yu_sort = true, ark_katon_kt_sort = true }      -- la cle Sort (NetworkVar) donne le sous-sort
F.NET = "ARK_FPSSurv"
F.VERSION = 2
F.BITS_ID = 7                                                        -- 127 classes au plus
local NB = #F.CLASSES
-- 18/12 : mesures en plus des techniques, une fois par resume (dossier des combats du 17/12 : un joueur en combat coute une
-- demi-milliseconde a chacun de ses voisins, et les sondes ne voyaient pas pourquoi). Ajouter a la fin seulement.
--   recus, recus_combat, doubles : joueurs recus, recus en combat, seconds corps de Toshi (moyenne de 4 releves par seconde)
--   dbl_ms, dbl_n : dessin des seconds corps, ms et nombre par image ; dbl_os_ms : leurs os calcules avant le dessin, ms par image
--   avant_ms, rendu_ms : de notre Think au debut du rendu, puis le rendu ; le reste de l'image est apres
--   modeles, modeles_hors : modeles crees par ce client, et ceux accroches a une entite hors de portee (un compte par resume)
--   multi, ultra : multicoeur allume, mode ULTRA (0 ou 1) ; dbl_calc : calculs d'os des seconds corps, nombre par image
F.MESURES = { "recus", "recus_combat", "doubles", "dbl_ms", "dbl_n", "dbl_os_ms", "avant_ms", "rendu_ms", "modeles", "modeles_hors",
    "multi", "ultra", "dbl_calc",
    "sab", "poi", "buk", "tai", "obj", "sab_c", "poi_c", "buk_c", "tai_c", "obj_c", "exc", "bks", "bkx", "moi",
    "mode_fps" }
--   mode_fps (19/12, Optimisation) : choix de l'ecran « Mode FPS » au moment du resume (ARK_FPS.Choix, lu une fois par resume :
--   il lit un fichier) : 0 aucun choix, 1 QUALITE, 2 PERFORMANCE, 3 ULTRA. « ultra » plus haut = la commande ark_ultra_extreme.
--   combats, demande des Techniques : autres joueurs vivants a moins de 9 000 unites des yeux, moyenne des 4 releves par seconde.
--   sab, poi, buk, tai, obj : en posture de sabre, poings, Bukijutsu, Taijutsu, objet ; _c : les memes en plein geste
--   exc : Excalibur en cours, a toute distance ; bks, bkx : sorts « s » et autres sorts de Bukijutsu, a moins de 9 000 unites
--   moi : part du temps ou je suis en posture
--   A la lecture. doubles, dbl_* : le second corps de Toshi SEUL ; treize autres fichiers remplacent le dessin d'un corps (mudras,
--   Doton, Raiton, Suiton, Minato...) : un dbl_ms bas ne les innocente pas. dbl_n compte des dessins, pas des corps.
--   avant_ms part de NOTRE Think, dont l'ordre parmi les autres n'est pas garanti : comparer surtout « image moins rendu_ms ».
local NBM = #F.MESURES

local cvSv = CreateConVar("ark_fps_surv", "1", { FCVAR_ARCHIVE, FCVAR_REPLICATED },
    "Surveillance passive du cout des techniques (1 = on, 0 = off pour tous).", 0, 1)

-- Identifiant d'une entite suivie : sous-sort si sa cle est connue, sinon la classe.
local function IdDe(ent)
    local c = ent:GetClass()
    local id = F.ID[c]
    if not id then
        local fam = F.FAMILLE[c]
        return fam and F.ID[fam]
    end
    if id and F.SOUS[c] and ent.GetSort then
        local k = ent:GetSort()
        if k and k ~= "" then id = F.ID[c .. ":" .. k] or id end
    end
    return id
end
F.IdDe = IdDe

-- Detail d'une entite de clan (identifiant en plus de sa famille), cherche une fois par classe.
local detail = {}
local function DetailDe(ent)
    local c = ent:GetClass()
    local id = detail[c]
    if id == nil then
        id = false
        if F.FAMILLE[c] == "v1:clans" then
            id = F.ID["v1:cl_reste"]
            for _, d in ipairs(F.DETAIL) do
                if string.sub(c, 1, #d[1]) == d[1] then id = F.ID[d[2]] break end
            end
        end
        detail[c] = id
    end
    return id
end

if CLIENT then
    local cvCl = CreateClientConVar("ark_fps_surv_cl", "1", true, false,
        "Surveillance passive du cout des techniques pour ce client (1 = on, 0 = off).", 0, 1)

    local SysTime, floor, min = SysTime, math.floor, math.min
    local NBK = 224                    -- 0 a 159 : pas de 0,25 ms jusqu'a 40 ms ; 160 a 223 : pas de 4 ms jusqu'a ~296 ms
    local hist = {}
    local cN, cS, c30, c50, cApp = {}, {}, {}, {}, {}
    local presents, actifs = {}, {}
    local n, s, g30, g50, g100, gel = 0, 0, 0, 0, 0, 0
    local bN, bS, b30, b50 = 0, 0, 0, 0
    local nActifs, nBase = 0, 0                                        -- nBase : presents qui sortent l'image de la base
    local suivies = {}
    local appT, appId = -100, 0
    local actif, focus = false, false
    local debut = SysTime()
    local dernier = debut
    -- F.dbl, F.dblN, F.dblOs, F.dblCalc : ajoutes par Toshi pendant l'image (sh_ark_toshi_anim.lua), recoltes puis remis a zero au Think
    F.dbl, F.dblN, F.dblOs, F.dblCalc = 0, 0, 0, 0
    local tPre, tPost = 0, 0
    local sDbl, sDblN, sDblOs, sDblCalc, sAvant, sRendu, nEtapes = 0, 0, 0, 0, 0, 0, 0
    local relRecus, relCombat, relDoubles, nRel = 0, 0, 0, 0
    local STYLES = { "sab", "poi", "buk", "tai", "obj" }
    local GESTES = { sab = "sab_c", poi = "poi_c", buk = "buk_c", tai = "tai_c", obj = "obj_c" }
    local CB = {}                                                      -- nom -> somme des releves du resume

    local function Remettre()
        CB.exc, CB.bks, CB.bkx, CB.moi = 0, 0, 0, 0
        for i = 1, #STYLES do CB[STYLES[i]], CB[GESTES[STYLES[i]]] = 0, 0 end
        sDbl, sDblN, sDblOs, sDblCalc, sAvant, sRendu, nEtapes = 0, 0, 0, 0, 0, 0, 0
        relRecus, relCombat, relDoubles, nRel = 0, 0, 0, 0
        for b = 0, NBK - 1 do hist[b] = 0 end
        for i = 1, NB do cN[i], cS[i], c30[i], c50[i], cApp[i] = 0, 0, 0, 0, 0 end
        n, s, g30, g50, g100, gel = 0, 0, 0, 0, 0, 0
        bN, bS, b30, b50 = 0, 0, 0, 0
    end
    Remettre()
    for i = 1, NB do presents[i], actifs[i] = false, 0 end

    hook.Add("OnEntityCreated", "ARK_FPSSurv", function(ent)
        local c = ent:GetClass()
        local id = F.ID[c] or F.ID[F.FAMILLE[c] or ""]
        if not id then return end
        suivies[ent] = true
        appT, appId = SysTime(), id
    end)
    hook.Add("EntityRemoved", "ARK_FPSSurv", function(ent)
        suivies[ent] = nil
    end)

    -- 08/12 : techniques SANS entite (Saiken, Fuinjutsu) : chaque module pose une sonde dans la table globale
    -- ARK_FPSSURV_SONDES[cle] = function(Marquer) ... Marquer("saiken:manteau") ... end, appelee ici 4 fois par seconde
    -- (jamais par image). La table est globale pour ne dependre d'aucun ordre de chargement des addons.
    ARK_FPSSURV_SONDES = ARK_FPSSURV_SONDES or {}
    ARK_FPSSURV_SONDES.v1_pupille = function(M)
        local CO = CustomOutline
        if CO and CO.DernierRendu and FrameNumber() - CO.DernierRendu < 30 then M("v1:pupille_soi") end
    end
    -- Le kunai pose ne dessine qu'un modele et une particule, mais les images ou il est present coutent 1,4 ms de plus :
    -- on separe ses porteurs (soi, un autre joueur proche) pour savoir d'ou vient le cout.
    ARK_FPSSURV_SONDES.v1_minato = function(M)
        if not (ARK_MINATO and ARK_MINATO.MinatoActifs) then return end
        local moi = LocalPlayer()
        for p in pairs(ARK_MINATO.MinatoActifs()) do
            if IsValid(p) and not p:IsDormant() then M(p == moi and "v1:minato_soi" or "v1:minato_autre") end
        end
    end
    local function Marquer(nom)
        local id = F.ID[nom]
        if id then presents[id] = true end
    end
    F.Marquer = Marquer                                                -- tests

    -- 4 fois par seconde : interrupteurs, focus, techniques presentes (liste dense, lue a chaque image sans allocation).
    local RAYON2 = 9000 * 9000
    local function Style(K, p)                                         -- famille de la posture, nil en mode normal
        local m = K.ModeBrut(p)
        if m == "kenjutsu" or m == "expert" then return "sab" end
        if m == "poings" then return "poi" end
        if m == "objet" then return "obj" end
        if m == "combat" then return p:GetNWString("Ark_Toshi_Style", "") == "Bukijutsu" and "buk" or "tai" end
    end
    local function EnGeste(p)
        local c, a = p.ArkCombo, p.Ark_Toshi_Anim
        if c and CurTime() < (c.expires or 0) then return true end
        if a and not a.posture then return true end
        local g = ARK_ANIM and ARK_ANIM.GesteJoue and ARK_ANIM.GesteJoue(p)
        return g ~= nil and g ~= (ARK_MELEE_JUKEN and ARK_MELEE_JUKEN.repos)      -- le repos du Juken est un geste en boucle
    end
    local function Voisins()
        nRel = nRel + 1
        local moi, oeil = LocalPlayer(), EyePos()
        local K = Ark_Toshi and Ark_Toshi.Combat
        if not (K and K.ModeBrut) then K = nil end
        for _, p in ipairs(player.GetAll()) do
            if p ~= moi and not p:IsDormant() then
                relRecus = relRecus + 1
                if p:GetNWBool("Ark_InCombat", false) then relCombat = relCombat + 1 end
                local s = K and p:Alive() and p:GetPos():DistToSqr(oeil) < RAYON2 and Style(K, p)
                if s then
                    CB[s] = CB[s] + 1
                    if EnGeste(p) then CB[GESTES[s]] = CB[GESTES[s]] + 1 end
                end
            end
        end
        if K and IsValid(moi) and K.ModeBrut(moi) ~= "main" then CB.moi = CB.moi + 1 end
        local D = Ark_Toshi and Ark_Toshi.NbDoubles
        relDoubles = relDoubles + (D and D() or 0)
        local X = ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.Expert
        local V = X and X.ExcaliburVisuel
        for _ in pairs(V and V.Actifs or {}) do CB.exc = CB.exc + 1 end
        for _, e in ipairs(ents.FindByClass("ark_bukijutsu_sort")) do  -- envoyee a toute la map : bornee ici
            if e.GetDepart and e:GetDepart():DistToSqr(oeil) < RAYON2 then
                local c = e:GetSort() == "s" and "bks" or "bkx"
                CB[c] = CB[c] + 1
            end
        end
    end

    -- 18/12 : entites envoyees a toute la map (TRANSMIT_ALWAYS), donc jamais dormantes. A plus de 9 000 u de l'oeil (comme le
    -- Bukijutsu), elles comptent sous « nv2:loin » et non sous leur nom : leur nom = a cote, « nv2:loin » = ce qu'elles coutent
    -- encore de loin (particules, crochets chez tous). Avant le 18/12 au soir, leur nom comptait les deux.
    -- 18/12 soir : classe -> identifiant de son detail « loin:<classe sans ark_> », compte EN PLUS de nv2:loin.
    local LOIN = F.ID["nv2:loin"]
    local PARTOUT = {}
    for _, c in ipairs({
        "ark_raiton_pluie", "ark_raiton_lasso", "ark_raiton_ligne", "ark_raiton_kirin",
        "ark_doton_astre", "ark_doton_machoire", "ark_doton_pilon", "ark_doton_roche", "ark_doton_tombe",
        "ark_katon_hiden", "ark_suiton_goutte", "ark_suiton_hiden", "ark_suiton_megido",
        "ark_suiton_miroir", "ark_suiton_pousse",
    }) do PARTOUT[c] = F.ID["loin:" .. string.sub(c, 5)] or LOIN end
    local function Rafraichir()
        actif = SysTime() - debut > 60 and cvSv:GetBool() and cvCl:GetBool()
        focus = system.HasFocus() and not gui.IsGameUIVisible()
        for i = 1, NB do presents[i] = false end
        local oeil = EyePos()
        for ent in pairs(suivies) do
            if not IsValid(ent) then
                suivies[ent] = nil
            elseif not ent:IsDormant() then
                local lo = PARTOUT[ent:GetClass()]
                if lo and ent:GetPos():DistToSqr(oeil) >= RAYON2 then
                    presents[LOIN] = true
                    presents[lo] = true
                else
                    local id = IdDe(ent)
                    if id then presents[id] = true end
                    id = DetailDe(ent)
                    if id then presents[id] = true end
                end
            end
        end
        for cle, sonde in pairs(ARK_FPSSURV_SONDES) do
            if not pcall(sonde, Marquer) then ARK_FPSSURV_SONDES[cle] = nil end   -- une sonde cassee est retiree, rien d'autre
        end
        if actif and focus and Voisins then
            local ok, err = pcall(Voisins)
            if not ok then                                             -- plus compte jusqu'au redemarrage, le reste continue
                Voisins = nil
                ErrorNoHalt("[ark_fps_surv] voisins : " .. tostring(err) .. "\n")
            end
        end
        nActifs, nBase = 0, 0
        for i = 1, NB do
            if presents[i] then
                nActifs = nActifs + 1
                actifs[nActifs] = i
                if not F.HORS_BASE[i] then nBase = nBase + 1 end
            end
        end
    end
    timer.Create("ARK_FPSSurv_Presents", 0.25, 0, Rafraichir)

    hook.Add("Think", "ARK_FPSSurv", function()
        local t = SysTime()
        local dt = t - dernier
        local avant, rendu = tPre - dernier, tPost - tPre
        local db, dbN, dbOs, dbCalc = F.dbl, F.dblN, F.dblOs, F.dblCalc
        F.dbl, F.dblN, F.dblOs, F.dblCalc = 0, 0, 0, 0
        dernier = t
        if not actif or not focus then return end
        if dt > 2 then gel = gel + 1 return end
        if dt <= 0 then return end
        local b
        if dt < 0.04 then
            b = floor(dt * 4000)
        else
            b = 160 + floor((dt - 0.04) * 250)
            if b > 223 then b = 223 end
        end
        hist[b] = hist[b] + 1
        n = n + 1
        s = s + dt
        sDbl, sDblN, sDblOs, sDblCalc = sDbl + db, sDblN + dbN, sDblOs + dbOs, sDblCalc + dbCalc
        if avant >= 0 and rendu >= 0 and avant + rendu <= dt then      -- image sans rendu (chargement) : pas comptee
            sAvant, sRendu, nEtapes = sAvant + avant, sRendu + rendu, nEtapes + 1
        end
        local h30, h50 = dt > 0.03, dt > 0.05
        if h30 then
            g30 = g30 + 1
            if h50 then
                g50 = g50 + 1
                if dt > 0.1 then g100 = g100 + 1 end
            end
        end
        if nBase == 0 then
            bN = bN + 1
            bS = bS + dt
            if h30 then
                b30 = b30 + 1
                if h50 then b50 = b50 + 1 end
            end
        end
        for i = 1, nActifs do
            local id = actifs[i]
            cN[id] = cN[id] + 1
            cS[id] = cS[id] + dt
            if h30 then
                c30[id] = c30[id] + 1
                if h50 then c50[id] = c50[id] + 1 end
            end
        end
        if h50 and t - appT < 1.5 and appId > 0 then cApp[appId] = cApp[appId] + 1 end
    end)

    hook.Add("PreRender", "ARK_FPSSurv", function() tPre = SysTime() end)
    hook.Add("PostRender", "ARK_FPSSurv", function() tPost = SysTime() end)

    -- Valeurs de F.MESURES, dans l'ordre. Appelee une fois par resume.
    local cvMulti, cvUltra
    local MODES = { quality = 1, boost = 2, ultra = 3 }
    local IMODE
    for i, nom in ipairs(F.MESURES) do if nom == "mode_fps" then IMODE = i end end
    local function Mesures()
        local mod, hors = 0, 0
        for _, e in ipairs(ents.GetAll()) do
            if e:EntIndex() < 0 then
                mod = mod + 1
                local p = e:GetParent()
                if IsValid(p) and p:IsDormant() then hors = hors + 1 end
            end
        end
        cvMulti = cvMulti or GetConVar("gmod_mcore_test")
        cvUltra = cvUltra or GetConVar("ark_ultra_extreme")
        local r, e = math.max(nRel, 1), math.max(nEtapes, 1)
        local t = { relRecus / r, relCombat / r, relDoubles / r, sDbl * 1000 / n, sDblN / n, sDblOs * 1000 / n,
            sAvant * 1000 / e, sRendu * 1000 / e, mod, hors,
            cvMulti and cvMulti:GetInt() > 0 and 1 or 0, cvUltra and cvUltra:GetInt() > 0 and 1 or 0,
            sDblCalc / n }
        for i = #t + 1, NBM do t[i] = (CB[F.MESURES[i]] or 0) / r end
        local A = ARK_FPS
        local choix = A and type(A.Choix) == "function" and A.Choix() or nil
        t[IMODE] = MODES[choix] or 0
        return t
    end

    -- Quantile du temps d'image en ms (centre du pas de l'histogramme).
    local function Quantile(f)
        local cible, cum = n * f, 0
        for b = 0, NBK - 1 do
            cum = cum + hist[b]
            if cum >= cible then
                if b < 160 then return (b + 0.5) / 4 end
                return 40 + (b - 160 + 0.5) * 4
            end
        end
        return 296
    end
    F.Quantile = Quantile

    local function Q8(ms) return min(floor(ms * 8 + 0.5), 2047) end       -- huitiemes de ms, 11 bits (exact, jusqu'a 255 ms)
    local function U(v, bits) return min(floor(v), 2 ^ bits - 1) end

    local function Envoyer()
        if actif and n >= 600 then
            local ok, M = pcall(Mesures)                               -- avant net.Start : une erreur ne laisse pas un message ouvert
            if not ok then M = {} end
            net.Start(F.NET)
            net.WriteUInt(F.VERSION, 4)
            net.WriteUInt(U(n, 20), 20)
            net.WriteFloat(s)
            net.WriteUInt(Q8(Quantile(0.5)), 11)
            net.WriteUInt(Q8(Quantile(0.99)), 11)
            net.WriteUInt(Q8(Quantile(0.999)), 11)
            net.WriteUInt(U(g30, 16), 16)
            net.WriteUInt(U(g50, 16), 16)
            net.WriteUInt(U(g100, 16), 16)
            net.WriteUInt(U(gel, 8), 8)
            net.WriteUInt(U(collectgarbage("count") / 1024, 12), 12)
            net.WriteBool(jit ~= nil and jit.arch == "x64")
            net.WriteUInt(U(math.max(ScrH(), 0), 12), 12)
            net.WriteUInt(U(bN, 20), 20)
            net.WriteFloat(bS)
            net.WriteUInt(U(b30, 16), 16)
            net.WriteUInt(U(b50, 16), 16)
            local k = 0
            for i = 1, NB do
                if cN[i] > 0 or cApp[i] > 0 then k = k + 1 end
            end
            net.WriteUInt(k, F.BITS_ID)
            for i = 1, NB do
                if cN[i] > 0 or cApp[i] > 0 then
                    net.WriteUInt(i, F.BITS_ID)
                    net.WriteUInt(U(cN[i], 20), 20)
                    net.WriteFloat(cS[i])
                    net.WriteUInt(U(c30[i], 16), 16)
                    net.WriteUInt(U(c50[i], 16), 16)
                    net.WriteUInt(U(cApp[i], 8), 8)
                end
            end
            for i = 1, NBM do net.WriteFloat(M[i] or 0) end
            net.SendToServer()
        end
        Remettre()
    end
    timer.Create("ARK_FPSSurv_Envoi", 60, 0, Envoyer)
    F.EnvoyerMaintenant = Envoyer                                      -- tests
end

if SERVER then
    util.AddNetworkString(F.NET)
    local DIR = "ark_fps_surv"
    file.CreateDir(DIR)

    local SysTime, format, concat, min = SysTime, string.format, table.concat, math.min
    local tampon, nt = {}, 0
    local MAX_TAMPON = 600

    -- ── Resumes des clients ──────────────────────────────────────────────
    local dernierRecu = {}                                            -- sid -> CurTime ; purge paresseuse (comme sv_fps_profile_report)
    local nRecus = 0
    local function Purger(now)
        nRecus = nRecus + 1
        if nRecus % 64 ~= 0 then return end
        for k, t in pairs(dernierRecu) do
            if now - t > 600 then dernierRecu[k] = nil end
        end
    end
    local function Num(v, lo, hi)
        v = tonumber(v) or lo
        if v ~= v then return lo end
        if v < lo then return lo end
        if v > hi then return hi end
        return v
    end

    local TAILLE = 260 + 99 * NB + 32 * NBM + 64                                 -- bits : en-tete, une ligne par technique, marge
    local function Recevoir(len, ply)
        if not IsValid(ply) or not cvSv:GetBool() then return end
        if len > TAILLE then return end
        local sid = ply:SteamID64() or "0"
        local now = CurTime()
        if dernierRecu[sid] and now - dernierRecu[sid] < 40 then return end
        Purger(now)
        dernierRecu[sid] = now
        if net.ReadUInt(4) ~= F.VERSION then return end
        local n = net.ReadUInt(20)
        local s = Num(net.ReadFloat(), 0, 120)
        local p50, p99, p999 = net.ReadUInt(11) / 8, net.ReadUInt(11) / 8, net.ReadUInt(11) / 8
        local g30, g50, g100 = net.ReadUInt(16), net.ReadUInt(16), net.ReadUInt(16)
        local gel, tas = net.ReadUInt(8), net.ReadUInt(12)
        local x64, h = net.ReadBool(), net.ReadUInt(12)
        local bN = net.ReadUInt(20)
        local bS = Num(net.ReadFloat(), 0, 120)
        local b30, b50 = net.ReadUInt(16), net.ReadUInt(16)
        local k = net.ReadUInt(F.BITS_ID)
        if n <= 0 or s <= 0 or k > NB or bN > n or bS > s + 1 then return end
        local parts = {}
        for _ = 1, k do
            local id = net.ReadUInt(F.BITS_ID)
            local cn = net.ReadUInt(20)
            local cs = Num(net.ReadFloat(), 0, 120)
            local x30, x50, app = net.ReadUInt(16), net.ReadUInt(16), net.ReadUInt(8)
            local c = F.CLASSES[id]
            if c and cn <= n and cs <= s + 1 then
                parts[#parts + 1] = format('"%s":[%d,%.3f,%d,%d,%d]', c, cn, cs, min(x30, cn), min(x50, cn), app)
            end
        end
        local mes = {}
        for i = 1, NBM do mes[i] = format('"%s":%.3f', F.MESURES[i], Num(net.ReadFloat(), 0, 9999)) end
        if nt >= MAX_TAMPON then return end
        nt = nt + 1
        tampon[nt] = format('{"k":"c","t":%d,"j":%d,"x64":%d,"h":%d,"n":%d,"s":%.3f,"p50":%.3f,"p99":%.3f,"p999":%.3f,'
            .. '"g30":%d,"g50":%d,"g100":%d,"gel":%d,"tas":%d,"base":[%d,%.3f,%d,%d],"sp":{%s},"mes":{%s}}',
            os.time(), player.GetCount(), x64 and 1 or 0, h, n, s, p50, p99, p999, min(g30, n), min(g50, n), min(g100, n), gel,
            tas, bN, bS, min(b30, bN), min(b50, bN), concat(parts, ","), concat(mes, ","))
    end
    if ARK_NET_ANTISPAM and ARK_NET_ANTISPAM.Receive then
        ARK_NET_ANTISPAM.Receive(F.NET, Recevoir)
    else
        net.Receive(F.NET, Recevoir)
    end
    F.Recevoir = Recevoir                                               -- tests

    -- ── Cout serveur : periode de chaque tick, rangee par sorts presents ─
    local suivies = {}                                                -- entites des sorts V2 (serveur)
    local presents, pres, nPres = {}, {}, 0
    for i = 1, NB do presents[i], pres[i] = false, 0 end
    local eN, eS, eO, eMax = {}, {}, {}, {}
    local codes, nCodes = {}, 0                                       -- "ArkDoton:code" -> id serveur (64 au plus)
    local CODES = {}                                                  -- id -> nom
    local lanceurs = {}                                               -- ply -> id du lancer en cours
    local castCnt, cast, nCast = {}, {}, 0                            -- id -> lancers en cours ; liste dense
    local kN, kS, kO, kL = {}, {}, {}, {}
    local tkN, tkS, tkMax, tkO = 0, 0, 0, 0
    local baN, baS, baO = 0, 0, 0
    local tDernier = SysTime()

    local function RemettreSv()
        tkN, tkS, tkMax, tkO = 0, 0, 0, 0
        baN, baS, baO = 0, 0, 0
        for i = 1, NB do eN[i], eS[i], eO[i], eMax[i] = 0, 0, 0, 0 end
        for i = 1, nCodes do kN[i], kS[i], kO[i], kL[i] = 0, 0, 0, 0 end
    end
    RemettreSv()

    hook.Add("OnEntityCreated", "ARK_FPSSurv", function(ent)
        local c = ent:GetClass()
        if F.ID[c] or F.FAMILLE[c] then suivies[ent] = true end
    end)
    hook.Add("EntityRemoved", "ARK_FPSSurv", function(ent)
        suivies[ent] = nil
    end)

    local function RebatirCast()
        nCast = 0
        for i = 1, nCodes do
            if (castCnt[i] or 0) > 0 then nCast = nCast + 1 cast[nCast] = i end
        end
    end
    local function IdCode(prefixe, code)
        local nom = prefixe .. ":" .. string.sub(string.gsub(tostring(code or "?"), "[^%w_%-]", ""), 1, 40)
        local id = codes[nom]
        if id then return id end
        if nCodes >= 64 then return nil end
        nCodes = nCodes + 1
        id = nCodes
        codes[nom], CODES[id] = id, nom
        kN[id], kS[id], kO[id], kL[id], castCnt[id] = 0, 0, 0, 0, 0
        return id
    end
    local function Fin(ply)
        local id = lanceurs[ply]
        if not id then return end
        lanceurs[ply] = nil
        castCnt[id] = math.max((castCnt[id] or 1) - 1, 0)
        RebatirCast()
    end
    for _, P in ipairs({ "ArkDoton", "ArkRaiton", "ArkSuiton", "ArkSaiken" }) do      -- ArkSaiken : 08/12
        hook.Add(P .. "_Lance", "ARK_FPSSurv", function(ply, code)
            if not cvSv:GetBool() then return end
            local id = IdCode(P, code)
            if not id then return end
            Fin(ply)
            lanceurs[ply] = id
            castCnt[id] = castCnt[id] + 1
            kL[id] = kL[id] + 1
            RebatirCast()
        end)
        hook.Add(P .. "_Fin", "ARK_FPSSurv", function(ply) Fin(ply) end)
    end

    -- 1 fois par seconde : entites presentes (liste dense) et lanceurs partis sans _Fin.
    timer.Create("ARK_FPSSurv_Presents", 1, 0, function()
        for i = 1, NB do presents[i] = false end
        for ent in pairs(suivies) do
            if not IsValid(ent) then
                suivies[ent] = nil
            else
                local id = IdDe(ent)
                if id then
                    presents[id] = true
                end
            end
        end
        nPres = 0
        for i = 1, NB do
            if presents[i] then nPres = nPres + 1 pres[nPres] = i end
        end
        local change = false
        for ply in pairs(lanceurs) do
            if not IsValid(ply) or not ply:Alive() then
                local id = lanceurs[ply]
                lanceurs[ply] = nil
                castCnt[id] = math.max((castCnt[id] or 1) - 1, 0)
                change = true
            end
        end
        if change then RebatirCast() end
    end)

    hook.Add("Tick", "ARK_FPSSurv", function()
        local t = SysTime()
        local dt = t - tDernier
        tDernier = t
        if dt <= 0 or dt > 5 or not cvSv:GetBool() then return end
        local seuil = engine.TickInterval() * 1.5
        local over = dt > seuil
        tkN = tkN + 1
        tkS = tkS + dt
        if dt > tkMax then tkMax = dt end
        if over then tkO = tkO + 1 end
        if nPres == 0 and nCast == 0 then
            baN = baN + 1
            baS = baS + dt
            if over then baO = baO + 1 end
            return
        end
        for i = 1, nPres do
            local id = pres[i]
            eN[id] = eN[id] + 1
            eS[id] = eS[id] + dt
            if over then eO[id] = eO[id] + 1 end
        end
        for i = 1, nCast do
            local id = cast[i]
            kN[id] = kN[id] + 1
            kS[id] = kS[id] + dt
            if over then kO[id] = kO[id] + 1 end
        end
    end)

    -- Nombre max d'entites par classe dans la minute (releve a la minute, pour info).
    local function LigneServeur()
        local ent, nb = {}, {}
        for e in pairs(suivies) do
            if IsValid(e) then
                local id = IdDe(e)
                if id then nb[id] = (nb[id] or 0) + 1 end
            end
        end
        for i = 1, NB do
            if eN[i] > 0 or (nb[i] or 0) > 0 then
                ent[#ent + 1] = format('"%s":[%d,%.4f,%d,%d]', F.CLASSES[i], eN[i], eS[i], eO[i], nb[i] or 0)
            end
        end
        local cs = {}
        for i = 1, nCodes do
            if kN[i] > 0 or kL[i] > 0 then
                cs[#cs + 1] = format('"%s":[%d,%.4f,%d,%d]', CODES[i], kN[i], kS[i], kO[i], kL[i])
            end
        end
        return format('{"k":"s","t":%d,"j":%d,"ti":%.4f,"tk":[%d,%.4f,%.4f,%d],"base":[%d,%.4f,%d],"ent":{%s},"cast":{%s}}',
            os.time(), player.GetCount(), engine.TickInterval(), tkN, tkS, tkMax, tkO, baN, baS, baO, concat(ent, ","),
            concat(cs, ","))
    end
    F.LigneServeur = LigneServeur                                     -- tests

    local function Vider()
        if not cvSv:GetBool() then
            tampon, nt = {}, 0
            RemettreSv()
            return
        end
        nt = nt + 1
        tampon[nt] = LigneServeur()
        RemettreSv()
        file.Append(DIR .. "/surv_" .. os.date("%Y%m%d") .. ".jsonl.txt", concat(tampon, "\n", 1, nt) .. "\n")
        tampon, nt = {}, 0
    end
    timer.Create("ARK_FPSSurv_Ecriture", 60, 0, Vider)
    F.Vider = Vider                                                     -- tests
end

