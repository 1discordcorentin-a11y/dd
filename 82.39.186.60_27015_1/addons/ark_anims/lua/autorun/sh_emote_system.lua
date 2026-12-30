-- oink.industries
-- lua source: addons/ark_anims/lua/autorun/sh_emote_system.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

ARK_EMOTE = ARK_EMOTE or {}

ARK_EMOTE.Config = {}

ARK_EMOTE.Categories = {
    {
        name = "Danses",
        icon = "♪",
        emotes = {
            {name = "Danse 1",                loop = "arkaia_lobby_etc_emotion_dance_type01_loop"},
            {name = "Danse 2",                loop = "arkaia_lobby_etc_emotion_dance_type02_loop"},
            {name = "Danse robotique",        loop = "arkaia_lobby_etc_emotion_dance_type05"},
            {name = "Faire le zombie",        loop = "arkaia_lobby_etc_emotion_dance_type06"},
            {name = "Danse russe",            loop = "arkaia_lobby_etc_emotion_dance_type08_loop"},
            {name = "Danse pompom 1",         loop = "arkaia_lobby_etc_emotion_dance_type09_loop"},
            {name = "Danse pompom 2",         loop = "arkaia_lobby_etc_emotion_dance_type13_loop"},
            {name = "Air guitare",            loop = "arkaia_lobby_etc_emotion_dance_type10_loop"},
            {name = "Danse de rue",           loop = "arkaia_lobby_etc_emotion_dance_type11_loop"},
            {name = "Danse kawaii",           loop = "arkaia_lobby_etc_emotion_dance_type12_loop"},
            {name = "Le Dab",                 loop = "arkaia_lobby_etc_emotion_photosoot_type03_loop"},
            {name = "La vague",               loop = "arkaia_lobby_etc_emotion_wave_type01_loop"},
            {name = "Ambiancez-vous",         loop = "arkaia_lobby_etc_emotion_cheer_type01"},
        }
    },
    {
        name = "Poses",
        icon = "✦",
        emotes = {
            {name = "Main vers le ciel",          anim = "arkaia_kb_mha3_em000_emotionact000_001"},
            {name = "Pose heroique",              anim = "arkaia_kb_mha3_em000_emotionact000_002"},
            {name = "Pose heroique 2",            anim = "arkaia_kb_mha3_em000_emotionact000_005"},
            {name = "Doigt vers le ciel",         anim = "arkaia_kb_mha3_em000_emotionact000_007"},
            {name = "Poser tranquillement",       anim = "arkaia_kb_mha3_em000_emotionact000_009"},
            {name = "Poing vers le ciel",         anim = "arkaia_kb_mha3_em000_emotionact000_010"},
            {name = "Poser poing au ciel",        anim = "arkaia_kb_mha3_em000_emotionact000_012"},
            {name = "Ouvrir les bras",            anim = "arkaia_kb_mha3_em000_emotionact000_013"},
            {name = "Main levee",                 anim = "arkaia_kb_mha3_em000_emotionact000_014"},
            {name = "Pied leve",                  anim = "arkaia_kb_mha3_em000_emotionact000_015"},
            {name = "Saluer en posant",           anim = "arkaia_kb_mha3_em000_emotionact000_022"},
            {name = "Accepter heroiquement",      anim = "arkaia_kb_mha3_em001_emotionact001_008"},
            {name = "Pose decontractee",          anim = "arkaia_kb_mha3_em001_emotionact001_012"},
            {name = "Pose kawaii",                anim = "arkaia_kb_mha3_em001_emotionact001_015"},
            {name = "Demi coeur gauche",          loop = "arkaia_lobby_etc_emotion_combination_type02_left_loop"},
            {name = "Demi coeur droit",           loop = "arkaia_lobby_etc_emotion_combination_type02_right_loop"},
            {name = "Pose photo fille",           loop = "arkaia_lobby_etc_emotion_d34_loop"},
            {name = "Bras attaches arbre",        loop = "arkaia_lobby_etc_emotion_d41_loop"},
            {name = "Photo kawaii",               loop = "arkaia_lobby_etc_emotion_photosoot_type01_loop"},
            {name = "Doigts vers objectif 1",     loop = "arkaia_lobby_etc_emotion_photosoot_type02_loop"},
            {name = "Doigts vers objectif 2",     loop = "arkaia_lobby_etc_emotion_pose_type16_loop"},
            {name = "Poing vers objectif",        loop = "arkaia_lobby_etc_emotion_pose_type17_loop"},
            {name = "Photo chat",                 loop = "arkaia_lobby_etc_emotion_photosoot_type05_loop"},
            {name = "Photo etrange",              loop = "arkaia_lobby_etc_emotion_photosoot_type06_loop"},
            {name = "Regarder ses pieds",         loop = "arkaia_lobby_etc_emotion_pose_type06_loop"},
            {name = "Bras croises",               loop = "arkaia_act_bras_croise_idle"},
            {name = "Bras croises (marche)",      loop = "arkaia_act_bras_croise_idle_walk"},
            {name = "Bouger les bras",            anim = "arkaia_lobby_etc_emotion_team_fin"},
            {name = "Posture stylee",             loop = "arkaia_lobby_etc_emotion_type01"},
            {name = "Provoquer 1",                anim = "arkaia_lobby_kabuto_etc_win_type01_start"},
            {name = "Provoquer 2",                anim = "arkaia_lobby_orochimaru_etc_win_type01_start"},
            {name = "Approbation",                anim = "arkaia_lobby_kisame_etc_team_fin"},
            {name = "Posture femme 1",            loop = "arkaia_lobby_attackwoman_getset_loop"},
            {name = "Posture femme 2",            loop = "arkaia_lobby_d26stylewoman_getset_loop"},
            {name = "Posture femme 3",            loop = "arkaia_lobby_d26stylewoman_win_loop"},
            {name = "Posture femme 4",            loop = "arkaia_lobby_defendwoman_getset_loop"},
            {name = "Posture femme 5",            loop = "arkaia_lobby_healwoman_win_loop"},
            {name = "Posture femme 6",            loop = "arkaia_lobby_shootwoman_getset_loop"},
            {name = "Posture imposante",          loop = "arkaia_lobby_d26styleman_getset_loop"},
            {name = "Poing serre 1",              loop = "arkaia_lobby_defendman_getset_loop"},
            {name = "Poing serre 2",              loop = "arkaia_lobby_healman_getset_loop"},
            {name = "Poing serre 3",              loop = "arkaia_lobby_shootman_win_loop"},
            {name = "Pose photo bras croises",    loop = "arkaia_lobby_etc_emotion_pose_type01_loop"},
            {name = "Posture enragee",            loop = "arkaia_lobby_etc_emotion_pose_type11_loop"},
            {name = "Posture provocatrice",       loop = "arkaia_lobby_etc_emotion_pose_type12_loop"},
            {name = "Posture mythique",           loop = "arkaia_lobby_etc_emotion_pose_type08_loop"},
            {name = "Ninja emblematique",         loop = "arkaia_lobby_etc_emotion_itachi_sitting_loop"},
            {name = "Posture ermite",             loop = "arkaia_lobby_etc_emotion_jiraiya_etc_win_type01_loop"},
            {name = "Coup de pied au sol",        anim = "arkaia_lobby_etc_emotion_juggling_end"},
            {name = "Coup de pied retourne",      anim = "arkaia_ninjutsu_attack_d54nj3_spinkickend"},
            {name = "Paume en avant",             loop = "arkaia_ninjutsu_defend_d25nj2_shadowclone_loop"},
            {name = "Main devant visage",         loop = "arkaia_ninjutsu_heal_d51nj2_shadowclone_idle_type02"},
            {name = "Analyse au sol 1",           loop = "arkaia_lobby_shikamaru_etc_team_type1_wait_loop"},
            {name = "Analyse au sol 2",           loop = "arkaia_ninjutsu_attack_d33nj1_charge_loop"},
            {name = "Posture d'attaque",          loop = "arkaia_beaten_bellydown_large_loop"},
            {name = "Mains derriere la tete",     loop = "arkaia_idle_glad"},
            {name = "Freestyle",                  anim = "arkaia_lobby_etc_emotion_attack_hand_windmill"},
            {name = "Brucestep",                  anim = "arkaia_lobby_etc_emotion_brucestep"},
        }
    },
    {
        name = "Emotions",
        icon = "☺",
        emotes = {
            {name = "Pose victoire",          anim = "arkaia_kb_mha3_em000_emotionact000_003"},
            {name = "Pose timide",            anim = "arkaia_kb_mha3_em000_emotionact000_006"},
            {name = "Celebration Mbappe",     anim = "arkaia_kb_mha3_em000_emotionact000_016"},
            {name = "Se moquer",              anim = "arkaia_kb_mha3_em000_emotionact000_020"},
            {name = "Impossible (mains)",     anim = "arkaia_kb_mha3_em002_emotionact002_004"},
            {name = "Acquiescer timide",      anim = "arkaia_kb_mha3_em001_emotionact001_025"},
            {name = "Trop la loose",          loop = "arkaia_beaten_d29nj1_loop"},
            {name = "Acheve-moi",             loop = "arkaia_beaten_d45nj3_loop"},
            {name = "Motive",                 anim = "arkaia_lobby_asuma_etc_win_type01_start"},
            {name = "Yeaah trop cool",        anim = "arkaia_lobby_bee_etc_emotion_type01"},
            {name = "J'approuve",             anim = "arkaia_lobby_boruto_etc_team_fin"},
            {name = "C'est moi",              loop = "arkaia_lobby_boruto_etc_win_type01_loop"},
            {name = "J'ai ete blesse",        anim = "arkaia_lobby_etc_emotion_chakralost_start"},
            {name = "Chouiner",               loop = "arkaia_lobby_etc_emotion_cry_type01_loop"},
            {name = "Pleurer dignement",      loop = "arkaia_lobby_etc_emotion_cry_type02_loop"},
            {name = "Acte de presence",       loop = "arkaia_lobby_etc_emotion_d32_loop"},
            {name = "Eclater de rire",        loop = "arkaia_lobby_etc_emotion_happy_type01_loop"},
            {name = "Rire distingue",         loop = "arkaia_lobby_etc_emotion_happy_type02_loop"},
            {name = "Il fait chaud",          loop = "arkaia_lobby_etc_emotion_hot_loop"},
            {name = "Se faire desirer",       loop = "arkaia_lobby_etc_emotion_konan_etc_team_fin_loop"},
            {name = "Parler timidement",      loop = "arkaia_lobby_etc_emotion_kunekune_loop"},
            {name = "Y'en a marre",           loop = "arkaia_lobby_etc_emotion_frustrate_loop"},
            {name = "Pose extravagante",      loop = "arkaia_lobby_etc_emotion_guy_appeared_loop"},
            {name = "Faire coucou",           anim = "arkaia_lobby_etc_emotion_sayonara_type01"},
            {name = "Je suis !",              anim = "arkaia_lobby_naruto_etc_win_type01_start"},
            {name = "Je gagnerai",            anim = "arkaia_lobby_naruto_etc_win_type02_start"},
            {name = "On va se les faire",     anim = "arkaia_lobby_sakura_etc_win_type01_start"},
            {name = "A nous deux",            anim = "arkaia_ninjutsu_attack_d28nj1"},
            {name = "Laisse-moi tranquille",  anim = "arkaia_ninjutsu_heal_d24nj2"},
            {name = "Gestuelle d'ardeur",     anim = "arkaia_lobby_guy_etc_win_type02_start"},
            {name = "Yoshaa !",               anim = "arkaia_lobby_kiba_etc_team_fin"},
            {name = "Vilaine fille",          loop = "arkaia_lobby_etc_emotion_d35_loop"},
            {name = "Rire malefique",         anim = "arkaia_ninjutsu_attack_d32nj1"},
            {name = "Reduire en cendres",     loop = "arkaia_ninjutsu_trow_d23nj1_loop"},
            {name = "Mille ans souffrance",   anim = "arkaia_lobby_etc_emotion_pose_type14"},
            {name = "Faire une priere",       anim = "arkaia_lobby_etc_emotion_pose_type03"},
        }
    },
    {
        name = "Communication",
        icon = "✉",
        emotes = {
            {name = "Tendre la main",            anim = "arkaia_kb_mha3_em000_emotionact000_018"},
            {name = "Main sur le coeur",         anim = "arkaia_kb_mha3_em000_emotionact000_025"},
            {name = "Parler avec la main",       anim = "arkaia_kb_mha3_em000_emotionact000_026"},
            {name = "Saluer respectueusement",   anim = "arkaia_kb_mha3_em001_emotionact001"},
            {name = "Acquiescer heroique",       anim = "arkaia_kb_mha3_em001_emotionact001_001"},
            {name = "Acquiescer (femme)",        anim = "arkaia_kb_mha3_em001_emotionact001_003"},
            {name = "Acquiescer (hanches)",      anim = "arkaia_kb_mha3_em001_emotionact001_005"},
            {name = "Se montrer",                anim = "arkaia_kb_mha3_em001_emotionact001_006"},
            {name = "Pouce sur soi",             anim = "arkaia_kb_mha3_em001_emotionact001_007"},
            {name = "Acquiescer (hanche)",       anim = "arkaia_kb_mha3_em001_emotionact001_009"},
            {name = "Pointer derriere",          anim = "arkaia_kb_mha3_em001_emotionact001_010"},
            {name = "Acquiescer solennel",       anim = "arkaia_kb_mha3_em001_emotionact001_013"},
            {name = "Pouce en avant",            anim = "arkaia_kb_mha3_em001_emotionact001_017"},
            {name = "Dire non (mains)",          anim = "arkaia_kb_mha3_em002_emotionact002_002"},
            {name = "Applaudir",                 loop = "arkaia_lobby_etc_emotion_clapping"},
            {name = "Mira esto",                 anim = "arkaia_lobby_etc_emotion_combination_type01"},
            {name = "Offrir 1",                  loop = "arkaia_lobby_etc_emotion_combination_type03_a_loop"},
            {name = "Offrir 2",                  loop = "arkaia_lobby_etc_emotion_combination_type03_b_loop"},
            {name = "Offrir 3",                  loop = "arkaia_lobby_etc_emotion_combination_type05_a_loop"},
            {name = "Applaudir etrange",         loop = "arkaia_lobby_etc_emotion_festivals_type04_loop"},
            {name = "Salut respectueux",         anim = "arkaia_lobby_etc_emotion_pose_type04"},
            {name = "Salut distingue",           anim = "arkaia_lobby_etc_emotion_pose_type05"},
            {name = "Salut decontracte",         anim = "arkaia_lobby_iruka_etc_team_fin"},
            {name = "Salut temeraire",           anim = "arkaia_lobby_lee_etc_win_type01_start"},
            {name = "Salut nonchalant",          anim = "arkaia_lobby_mitsuki_etc_win_type01_start"},
            {name = "Mains sur les hanches",     loop = "arkaia_lobby_etc_emotion_pose_type02_loop"},
            {name = "Pointer du doigt",          loop = "arkaia_lobby_bee_etc_team_cut_center_loop"},
            {name = "Approche si tu oses",       loop = "arkaia_lobby_deidara_etc_win_type01_loop"},
            {name = "Taper son torse",           anim = "arkaia_lobby_etc_emotion_gorilla"},
            {name = "Tape amicale",              anim = "arkaia_lobby_etc_emotion_hightouch"},
            {name = "Pouce approbatoire",        anim = "arkaia_lobby_guy_etc_win_type01_start"},
            {name = "Non non non",               anim = "arkaia_lobby_kabuto_etc_team_fin"},
            {name = "Peut-etre prochaine fois",  anim = "arkaia_lobby_etc_emotion_sasuke_sayonara"},
            {name = "Salut poing au coeur",      loop = "arkaia_idle_aot"},
        }
    },
    {
        name = "Actions",
        icon = "⚡",
        emotes = {
            {name = "Se peigner",               anim = "arkaia_kb_mha3_em001_emotionact001_011"},
            {name = "Ajuster son gant",         anim = "arkaia_kb_mha3_em001_emotionact001_018"},
            {name = "Je ne sais pas",           anim = "arkaia_kb_mha3_em002_emotionact002_006"},
            {name = "Se gratter l'oreille",     anim = "arkaia_kb_mha3_em010_emotionact010_008"},
            {name = "S'essuyer la levre",       anim = "arkaia_kb_mha3_em010_emotionact010_012"},
            {name = "Echauffement robot",       anim = "arkaia_kb_mha3_em999_emotionact999"},
            {name = "J'ai bien mange",          anim = "arkaia_lobby_choji_etc_win_type01_start"},
            {name = "Lancer quelque chose",     anim = "arkaia_lobby_etc_emotion_baseball_type01_end"},
            {name = "Baseball - pret",          loop = "arkaia_lobby_etc_emotion_baseball_type02_loop"},
            {name = "Baseball - frappe",        anim = "arkaia_lobby_etc_emotion_baseball_type02_end"},
            {name = "Poing en avant",           loop = "arkaia_lobby_etc_emotion_bee_fistbump_loop"},
            {name = "Recolter quelque chose",   loop = "arkaia_lobby_etc_emotion_festivals_type02_loop"},
            {name = "Nettoyer le mur",          loop = "arkaia_lobby_etc_emotion_festivals_type03_loop"},
            {name = "Ramasser au sol",          anim = "arkaia_lobby_etc_emotion_festivals_type10"},
            {name = "Manger un ramen",          loop = "arkaia_lobby_etc_emotion_festivals_type7_loop"},
            {name = "Manger une brochette",     anim = "arkaia_lobby_etc_emotion_festivals_type8"},
            {name = "Boire de l'eau",           anim = "arkaia_lobby_etc_emotion_festivals_type9"},
            {name = "Coup sur la poitrine",     anim = "arkaia_lobby_etc_emotion_fistbump_type02_start"},
            {name = "Pierre-papier-ciseaux",    loop = "arkaia_lobby_etc_emotion_janken_loop"},
            {name = "PFC - Go !",               anim = "arkaia_lobby_etc_emotion_janken_choki"},
            {name = "Soif de combattre",        loop = "arkaia_lobby_etc_emotion_lee_etc_team_type1_wait_loop"},
            {name = "Poing vers etoiles",       anim = "arkaia_lobby_etc_emotion_d42"},
            {name = "Poing au ciel",            loop = "arkaia_base_bigsword_idle_loop"},
            {name = "Se craquer le poing",      anim = "arkaia_lobby_tsunade_etc_team_fin"},
            {name = "Coup de poing gauche",     anim = "arkaia_ninjutsu_attack_d28nj3_left"},
            {name = "Coup de poing droit",      anim = "arkaia_ninjutsu_attack_d28nj3_right"},
            {name = "Mudra invocation",         loop = "arkaia_real_mudra_invocation"},
            {name = "Mudra 1",                  loop = "arkaia_lobby_choji_spl_type01_cut_loop"},
            {name = "Mudra 2",                  loop = "arkaia_lobby_etc_emotion_boruto_spl_type01_cut_nc_loop"},
            {name = "Mudra 3",                  loop = "arkaia_ninjutsu_attack_d72nj1_handseal_loop"},
            {name = "Mudras enchaines 1",       anim = "arkaia_ninjutsu_attack_d72nj1_handseal"},
            {name = "Mudras enchaines 2",       anim = "arkaia_ninjutsu_defend_d35nj1_handseal"},
            {name = "Cuisiner",                 loop = "arkaia_lobby_etc_emotion_festivals_type01_loop"},
            {name = "Preparer coup d'epee",     loop = "arkaia_lobby_etc_emotion_pose_type15_loop"},
            {name = "Tenir par la gorge",       loop = "arkaia_ninjutsu_attack_d45nj1_loop"},
            {name = "Enorme poing 1",           anim = "arkaia_ninjutsu_attack_d54nj1_finishblow"},
            {name = "Enorme poing 2",           anim = "arkaia_ninjutsu_attack_lariat_end"},
            {name = "Rafale de coups",          loop = "arkaia_ninjutsu_attack_d54nj1_rush"},
            {name = "Lancer kunai",             anim = "ninjutsu_attack_flyingraijinlv2_start"},
            {name = "Position taijutsu",        loop = "arkaia_idle_combat"},
            {name = "Lire un parchemin",        loop = "arkaia_lobby_etc_emotion_festivals_type7_loop"},
            -- `coupe` : change vraiment de coiffure (ark_characters/sv_ark_coupe.lua).
            {name = "Changer de coupe",         anim = "arkaia_atelier_coupe_cheveux", coupe = true},
        }
    },
    {
        name = "Exercices",
        icon = "⚽",
        emotes = {
            {name = "Etirement epaule",         anim = "arkaia_lobby_ay_etc_win_type01_start"},
            {name = "Pompes",                   loop = "arkaia_lobby_etc_emotion_sports_type01_loop"},
            {name = "Abdos",                    loop = "arkaia_lobby_etc_emotion_sports_type02_loop"},
            {name = "Shadow boxing",            loop = "arkaia_lobby_etc_emotion_sports_type03_loop"},
            {name = "Back-flip",                anim = "arkaia_lobby_etc_emotion_sports_type04"},
            {name = "Back-flip 1",              anim = "arkaia_base_dashstep_behind"},
            {name = "Back-flip 2",              anim = "arkaia_ninjutsu_attack_d53nj2_backstep"},
            {name = "Pose bodybuilder",         anim = "arkaia_kb_mha3_em009_emotionact009_004"},
            {name = "Bras dans biceps",         anim = "arkaia_kb_mha3_em009_emotionact009_006"},
            {name = "Echauffement combat",      anim = "arkaia_lobby_etc_emotion_brucestep"},
        }
    },
    {
        name = "Assis & Allonge",
        icon = "⌂",
        emotes = {
            {name = "Salut a genoux",           loop = "arkaia_v3_salut_test_anim"},
            {name = "Se gratter le dos",        anim = "arkaia_kb_mha3_em001_emotionact001_014"},
            {name = "Pose de dos",              anim = "arkaia_kb_mha3_em001_emotionact001_019"},
            {name = "Mains sur le ventre",      anim = "arkaia_kb_mha3_em001_emotionact001_022"},
            {name = "S'asseoir / se lever",     anim = "arkaia_kb_mha3_em009_emotionact009_005"},
            {name = "Boire un verre",           loop = "arkaia_drinkwater"},
            {name = "Assis stylee",             loop = "arkaia_sit_aura"},
            {name = "Bras dans le dos",         loop = "arkaia_act_bras_dos_idle"},
            {name = "Epuise genou au sol",      loop = "arkaia_beaten_bellydown_large_loop"},
            {name = "Assis tailleur 1",         loop = "arkaia_lobby_etc_emotion_sitting_pattern_01_loop"},
            {name = "Assis tailleur 2",         loop = "arkaia_lobby_etc_emotion_sitting_pattern_02_loop"},
            {name = "Assis au sol",             loop = "arkaia_lobby_etc_emotion_sitting_pattern_03_loop"},
            {name = "Assis au sol triste",      loop = "arkaia_ninjutsu_heal_d29nj1_attackloop"},
            {name = "Couche ventre a terre",    loop = "arkaia_lobby_etc_emotion_sleep_type03_loop"},
            {name = "Allonge dos a terre",      loop = "arkaia_lobby_etc_emotion_dying_type03_loop"},
            {name = "Meditation tailleur",      loop = "arkaia_sit7"},
            {name = "Assis malefique",          loop = "arkaia_sit10"},
            {name = "Assis lotus mediatif",     loop = "arkaia_sit8"},
            {name = "Assis combat",             loop = "arkaia_sit9"},
            {name = "Assis imperial",           loop = "arkaia_custom_sit_01"},
            {name = "Assis arrogant",           loop = "arkaia_custom_sit_02"},
            {name = "Assis decontracte",        loop = "arkaia_custom_sit_03"},
            {name = "Assis du silence",         loop = "arkaia_custom_sit_04"},
            {name = "Assis strategique",        loop = "arkaia_custom_sit_05"},
            {name = "Assis autoritaire",        loop = "arkaia_custom_sit_06"},
            {name = "Demande a genoux",         loop = "arkaia_lobby_etc_emotion_combination_type05_b_loop"},
            {name = "Allonge dos sol",          loop = "arkaia_lobby_etc_emotion_sleep_type01_loop"},
            {name = "Allonge PLS",              loop = "arkaia_06_enmu_a_p1011_v00_c00_dmgdown01_1"},
            {name = "Allonge plat ventre",      loop = "arkaia_06_susamaru_a_p1005_v01_c00_dmgdown02_1_add"},
            {name = "Allonge ventre blesse",    loop = "arkaia_naruto_juk_down_down_idle"},
            {name = "Ramper",                   loop = "arkaia_kb_mha3_co120_dyingidle"},
            {name = "Allonge sur le cote",      loop = "arkaia_lobby_etc_emotion_sleep_type02_loop"},
        }
    },
    {
        name = "VIP",
        icon = "★",
        emotes = {
            {name = "Meilleurs potes", loop = "arkaia_vip_emote_bestmates"},
            {name = "Sans os",         loop = "arkaia_vip_emote_boneless"},
            {name = "Breakdance",      loop = "arkaia_vip_emote_breakdown"},
            {name = "Pas de danse",    loop = "arkaia_vip_emote_dancemoves"},
            {name = "Fievre disco",    loop = "arkaia_vip_emote_discofever"},
            {name = "L'aigle",         loop = "arkaia_vip_emote_eagle"},
            {name = "Electro shuffle", loop = "arkaia_vip_emote_electroshuffle"},
            {name = "Incroyable",      loop = "arkaia_vip_emote_flippin_incredible"},
            {name = "Sexy",            loop = "arkaia_vip_emote_flipping_sexy"},
            {name = "Floss",           loop = "arkaia_vip_emote_floss"},
            {name = "Fresh",           loop = "arkaia_vip_emote_fresh"},
            {name = "Dab classe",      loop = "arkaia_vip_emote_gentlemandab"},
            {name = "Groove",          loop = "arkaia_vip_emote_groovejam"},
            {name = "Signes de main",  loop = "arkaia_vip_emote_handsignals"},
            {name = "Hype",            loop = "arkaia_vip_emote_hype"},
            {name = "Dab infini",      loop = "arkaia_vip_emote_infinidab"},
            {name = "Intensite",       loop = "arkaia_vip_emote_intensity"},
            {name = "Jubilation",      loop = "arkaia_vip_emote_jubilation"},
            {name = "Bien rire",       loop = "arkaia_vip_emote_laughitup"},
            {name = "Grande vie",      loop = "arkaia_vip_emote_livinglarge"},
            {name = "Orange Justice",  loop = "arkaia_vip_emote_orangejustice"},
            {name = "Pop lock",        loop = "arkaia_vip_emote_poplock"},
            {name = "Turbulent",       loop = "arkaia_vip_emote_rambunctious"},
            {name = "Reanime",         loop = "arkaia_vip_emote_reanimated"},
            {name = "Star",            loop = "arkaia_vip_emote_starpower"},
            {name = "Swipe it",        loop = "arkaia_vip_emote_swipeit"},
            {name = "Prends le L",     loop = "arkaia_vip_emote_takethel"},
            {name = "Coeur pur",       loop = "arkaia_vip_emote_trueheart"},
            {name = "Twist",           loop = "arkaia_vip_emote_twist"},
            {name = "Fretille",        loop = "arkaia_vip_emote_wiggle"},
            {name = "T'es genial",     loop = "arkaia_vip_emote_youreawesome"},
            {name = "Loufoque",        loop = "arkaia_vip_emote_zany"},
            -- Reservee superadmin uniquement (pas VIP).
            {name = "Billie Jean",     loop = "arkaia_vip_emote_billiejean", superadmin = true},
        }
    },
}

-- Animations en duo (10/12/2026) : 9e categorie, TOUJOURS la derniere. La roue et les favoris gardent les numeros.
if SERVER then
    AddCSLuaFile("ark_anims/sh_duo_catalogue.lua")
    AddCSLuaFile("ark_anims/sh_duo.lua")
end
include("ark_anims/sh_duo.lua")
ARK_EMOTE.Categories[9] = ARK_DUO.Categorie()

-- ─── Restriction VIP ────────────────────────────────────────────
-- Les emotes VIP (Fortnite) ne sont utilisables que par VIP ou superadmin.
-- Marquees soit par le champ explicite emote.vip = true, soit par le prefixe
-- de sequence "arkaia_vip_emote_".
local VIP_EMOTE_PREFIX = "arkaia_vip_emote_"

function ARK_EMOTE:IsVIPEmote(emote)
    if not istable(emote) then return false end
    if emote.vip then return true end
    local a = emote.loop or emote.anim or emote.start or ""
    return string.sub(a, 1, #VIP_EMOTE_PREFIX) == VIP_EMOTE_PREFIX
end

-- Emote superadmin-only : champ explicite emote.superadmin = true. Ni VIP ni
-- joueur normal ne peuvent la jouer, uniquement un superadmin.
function ARK_EMOTE:IsSuperAdminEmote(emote)
    return istable(emote) and emote.superadmin == true
end

-- Autorise (client OU serveur) : NWInt Ark_VIP_Level replique + IsSuperAdmin
-- fonctionnent dans les deux realms.
function ARK_EMOTE:CanUseEmote(ply, emote)
    if self:IsSuperAdminEmote(emote) then
        return IsValid(ply) and ply:IsSuperAdmin()
    end
    if not self:IsVIPEmote(emote) then return true end
    if not IsValid(ply) then return false end
    if ply:IsSuperAdmin() then return true end
    return (ply:GetNWInt("Ark_VIP_Level", 0) or 0) > 0
end

function ARK_EMOTE:GetAllAnimations()
    local anims = {}

    for _, category in ipairs(self.Categories) do
        -- les duos ont leur propre lecture (cl_duo.lua) : jamais joues seuls par ARK_ANIM
        for _, emote in ipairs(category.duo and {} or category.emotes) do
            if emote.anim  then anims[emote.anim]  = emote.anim  end
            if emote.start then anims[emote.start] = emote.start end
            if emote.loop  then anims[emote.loop]  = emote.loop  end
            if emote.ending then anims[emote.ending] = emote.ending end
        end
    end

    return anims
end

if ARK_ANIM and ARK_ANIM.Sequences then
    local emoteAnims = ARK_EMOTE:GetAllAnimations()
    for key, value in pairs(emoteAnims) do
        if not ARK_ANIM.Sequences[key] then
            ARK_ANIM.Sequences[key] = value
        end
    end

    print("[ARK_EMOTE] " .. table.Count(emoteAnims) .. " animations d'emotes enregistrees dans ARK_ANIM.Sequences")
end

