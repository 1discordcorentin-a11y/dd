-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/sh_clips.lua
-- LES DIX-HUIT PAS DU KATANA ONT DEUX NOMS.
--
--  Les epaules partaient trop en arriere, a l'arret comme en marche : les
--  clavicules du retarget. La correction a ete recompilee, mais l'ancienne
--  version restait servie — deux articles Workshop livraient le meme chemin,
--  et les anciens slots mod14/15/16 repondaient AVANT les bibliotheques
--  nommees (audit du 17 septembre 2026). Renommer le fichier ne suffisait
--  pas : la collision se joue sur le NOM DE SEQUENCE.
--
--  La bibliotheque corrigee porte donc des noms a elle
--  (`Arkaia_KenClassic_V2_*`, models/slayn/arkaia/kenclassic_v2/locomotion.mdl)
--  et le Classic les demande en premier. `legacy` garde l'ancien nom : tant
--  que la bibliotheque V2 n'est pas montee chez un joueur, il garde les pas
--  d'avant au lieu de perdre son animation. Aucun ancien fichier n'est retire.
-- Métadonnées des clips Classic validés ; aucune sélection de playermodel.
-- 22/11/2026 (« une seule garde ») : retirés, avec la garde et la posture du
-- classique à une lame : block, block_hit, guard_broken, guard_walk_*,
-- parry_success (garde au clic droit), combat_idle, move_walk_*, move_run_*,
-- move_sprint (posture au repos et en marche, remplacée par celle d'ark_toshi).
local K=ARK_KEN_CLASSIC
K.Data={
["air_finisher"]={name="air_finisher",sequence="arkaia_rengoku_a_p0012_v00_c00_atkcmbaw02",source_frames=46,frame_start=23,frame_end=44,frames=21,fps=30,duration=0.7,blend=0.1,impact_frame=8,},
["air_idle"]={name="air_idle",sequence="arkaia_rengoku_a_p0012_v00_c00_basejump01_1",source_frames=17,frame_start=0,frame_end=16,frames=16,fps=30,duration=0.53333333333333,blend=0.1,loop=true,},
["air_m1_01"]={name="air_m1_01",sequence="arkaia_rengoku_a_p0012_v00_c00_atkcmbaw01",source_frames=31,frame_start=0,frame_end=24,frames=24,fps=66,duration=0.36363636363636,blend=0.035,impact_frame=9,},
["air_m1_02"]={name="air_m1_02",sequence="arkaia_rengoku_a_p0012_v00_c00_atkcmbaw02",source_frames=46,frame_start=0,frame_end=23,frames=23,fps=66,duration=0.34848484848485,blend=0.035,impact_frame=12,},
["air_m1_03"]={name="air_m1_03",sequence="arkaia_rengoku_a_p0012_v00_c00_atkcmbaw01",source_frames=31,frame_start=0,frame_end=24,frames=24,fps=66,duration=0.36363636363636,blend=0.035,impact_frame=9,},
["air_m1_04"]={name="air_m1_04",sequence="arkaia_rengoku_a_p0012_v00_c00_atkcmbaw02",source_frames=46,frame_start=0,frame_end=23,frames=23,fps=66,duration=0.34848484848485,blend=0.035,impact_frame=12,},
["air_m1_05"]={name="air_m1_05",sequence="arkaia_rengoku_a_p0012_v00_c00_atkcmbaw01",source_frames=31,frame_start=0,frame_end=24,frames=24,fps=66,duration=0.36363636363636,blend=0.035,impact_frame=9,},
["air_m1_06"]={name="air_m1_06",sequence="arkaia_rengoku_a_p0012_v00_c00_atkcmbaw02",source_frames=46,frame_start=0,frame_end=23,frames=23,fps=66,duration=0.34848484848485,blend=0.035,impact_frame=12,},
["air_m1_07"]={name="air_m1_07",sequence="arkaia_rengoku_a_p0012_v00_c00_atkcmbaw01",source_frames=31,frame_start=0,frame_end=24,frames=24,fps=66,duration=0.36363636363636,blend=0.035,impact_frame=9,},
["air_m1_08"]={name="air_m1_08",sequence="arkaia_rengoku_a_p0012_v00_c00_atkcmbaw02",source_frames=46,frame_start=0,frame_end=23,frames=23,fps=66,duration=0.34848484848485,blend=0.035,impact_frame=12,},
["chase"]={name="chase",sequence="arkaia_rengoku_a_p0012_v00_c00_atkcmbtracka01_0",source_frames=13,frame_start=0,frame_end=12,frames=12,fps=30,duration=0.4,blend=0.1,},
["dash_forward"]={name="dash_forward",sequence="arkaia_rengoku_a_p0012_v00_c00_basedashf01_0",source_frames=11,frame_start=0,frame_end=10,frames=10,fps=30,duration=0.33333333333333,blend=0.1,},
["faucon_bump"]={name="faucon_bump",sequence="arkaia_m_beaten_spinblowoff_bound_loop",source_frames=17,frame_start=0,frame_end=16,frames=16,fps=24,duration=0.66666666666667,blend=0.04,loop=true,},
["faucon_bump_land"]={name="faucon_bump_land",sequence="arkaia_kenjutsu_3mfnlan0_3mfnbod1_retarget",source_frames=15,frame_start=4,frame_end=14,frames=10,fps=55.555555555556,duration=0.18,blend=0.035,},
["faucon_charge"]={name="faucon_charge",sequence="arkaia_kenjutsu_3mfncmb20_3mfnbod1_retarget",source_frames=39,frame_start=0,frame_end=4,frames=4,fps=40,duration=0.1,blend=0.035,},
["faucon_dive"]={name="faucon_dive",sequence="arkaia_kenjutsu_3mfncma02_3mfnbod1_retarget",source_frames=41,frame_start=10,frame_end=20,frames=10,fps=83.333333333333,duration=0.12,blend=0.035,},
["faucon_hover"]={name="faucon_hover",sequence="arkaia_kenjutsu_3mfncmb20_3mfnbod1_retarget",source_frames=39,frame_start=18,frame_end=22,frames=4,fps=28.571428571429,duration=0.14,blend=0.035,},
["faucon_land"]={name="faucon_land",sequence="arkaia_kenjutsu_3mfnlan0_3mfnbod1_retarget",source_frames=15,frame_start=4,frame_end=14,frames=10,fps=55.555555555556,duration=0.18,blend=0.035,},
["faucon_rise"]={name="faucon_rise",sequence="arkaia_kenjutsu_3mfncmb20_3mfnbod1_retarget",source_frames=39,frame_start=4,frame_end=18,frames=14,fps=25.454545454545,duration=0.55,blend=0.035,},
["genin_cut"]={name="genin_cut",sequence="arkaia_m_attack_chakrakatana_a_rightslash",source_frames=49,frame_start=0,frame_end=48,frames=48,fps=90,duration=0.53333333333333,blend=0.045,impact_frame=9,},
["genin_cut_reverse"]={name="genin_cut_reverse",sequence="arkaia_m_attack_chakrakatana_a_reversediagonalslash",source_frames=43,frame_start=0,frame_end=42,frames=42,fps=78.75,duration=0.53333333333333,blend=0.045,impact_frame=9,},
["genin_dash"]={name="genin_dash",sequence="arkaia_rengoku_a_p0012_v00_c00_basedashf01_0",source_frames=11,frame_start=0,frame_end=10,frames=10,fps=55.555555555556,duration=0.18,blend=0.045,},
["hit_air"]={name="hit_air",sequence="arkaia_m_beaten_spinblowoff_bound_loop",source_frames=17,frame_start=0,frame_end=16,frames=16,fps=30,duration=0.53333333333333,blend=0.1,loop=true,},
["hit_front"]={name="hit_front",sequence="arkaia_enmu_a_p1011_v00_c00_dmg01_f",source_frames=19,frame_start=0,frame_end=18,frames=18,fps=30,duration=0.6,blend=0.055,},
["hit_heavy"]={name="hit_heavy",sequence="arkaia_enmu_a_p1011_v00_c00_dmg02_g",source_frames=25,frame_start=0,frame_end=24,frames=24,fps=30,duration=0.8,blend=0.055,},
["hit_launch"]={name="hit_launch",sequence="arkaia_m_beaten_spinblowoff_large_up",source_frames=41,frame_start=0,frame_end=20,frames=20,fps=60,duration=0.33333333333333,blend=0.1,},
["hit_left"]={name="hit_left",sequence="arkaia_enmu_a_p1011_v00_c00_dmg01_l",source_frames=19,frame_start=0,frame_end=18,frames=18,fps=30,duration=0.6,blend=0.055,},
["hit_right"]={name="hit_right",sequence="arkaia_enmu_a_p1011_v00_c00_dmg01_r",source_frames=19,frame_start=0,frame_end=18,frames=18,fps=30,duration=0.6,blend=0.055,},
["launcher"]={name="launcher",sequence="arkaia_rengoku_a_p0012_v00_c00_atkcmbw03u01",source_frames=59,frame_start=0,frame_end=30,frames=30,fps=30,duration=1,blend=0.1,impact_frame=11,},
["m1_01"]={name="m1_01",sequence="arkaia_m_attack_chakrakatana_a_rightslash",source_frames=49,frame_start=0,frame_end=28,frames=28,fps=30,duration=0.93333333333333,blend=0.1,impact_frame=9,},
["m1_02"]={name="m1_02",sequence="arkaia_m_attack_chakrakatana_a_reversediagonalslash",source_frames=43,frame_start=0,frame_end=25,frames=25,fps=30,duration=0.83333333333333,blend=0.1,impact_frame=9,},
["m1_03"]={name="m1_03",sequence="arkaia_rengoku_a_p0012_v00_c00_atkcmbw02",source_frames=47,frame_start=0,frame_end=24,frames=24,fps=30,duration=0.8,blend=0.1,impact_frame=4,},
["m1_04"]={name="m1_04",sequence="arkaia_rengoku_a_p0012_v00_c00_atkcmbw04",source_frames=58,frame_start=0,frame_end=45,frames=45,fps=30,duration=1.5,blend=0.1,impact_frame=11,},
["recover"]={name="recover",sequence="arkaia_enmu_a_p1011_v00_c00_dmgdown01_2",source_frames=25,frame_start=0,frame_end=24,frames=24,fps=30,duration=0.8,blend=0.1,},
["ruee_form"]={name="ruee_form",sequence="arkaia_m_attack_chakrakatana_kai_doubleslash",source_frames=48,frame_start=0,frame_end=47,frames=47,fps=72.307692307692,duration=0.65,blend=0.06,},
["sword_draw"]={name="sword_draw",sequence="arkaia_unsheathing",source_frames=151,frame_start=0,frame_end=150,frames=150,fps=200,duration=0.75,blend=0.06,},
["sword_sheathe"]={name="sword_sheathe",sequence="arkaia_sheathing",source_frames=151,frame_start=0,frame_end=150,frames=150,fps=110,duration=1.3636363636364,blend=0.06,},
["tombeau_crash"]={name="tombeau_crash",sequence="arkaia_m_beaten_downtofloor",source_frames=31,frame_start=0,frame_end=27,frames=27,fps=45,duration=0.6,blend=0.06,},
["tombeau_cut"]={name="tombeau_cut",sequence="arkaia_m_attack_chakrakatana_kai_doubleslash",source_frames=48,frame_start=0,frame_end=47,frames=47,fps=52,duration=0.90384615384615,blend=0.06,impact_frame=26,},
["tombeau_fall"]={name="tombeau_fall",sequence="arkaia_m_beaten_spinblowoff_bound_conect_tofall",source_frames=31,frame_start=10,frame_end=14,frames=4,fps=20,duration=0.2,blend=0.06,},
["tombeau_getup"]={name="tombeau_getup",sequence="arkaia_enmu_a_p1011_v00_c00_dmgdown01_2",source_frames=25,frame_start=0,frame_end=24,frames=24,fps=40,duration=0.6,blend=0.1,},
["tombeau_land"]={name="tombeau_land",sequence="arkaia_kenjutsu_3mfnlan0_3mfnbod1_retarget",source_frames=15,frame_start=4,frame_end=14,frames=10,fps=40,duration=0.25,blend=0.035,},
["tombeau_launch"]={name="tombeau_launch",sequence="arkaia_m_attack_chakrakatana_a_rightupslashing",source_frames=40,frame_start=0,frame_end=20,frames=20,fps=44,duration=0.45454545454545,blend=0.06,impact_frame=10,},
["tombeau_recover"]={name="tombeau_recover",sequence="arkaia_enmu_a_p1011_v00_c00_dmgdown01_2",source_frames=25,frame_start=0,frame_end=24,frames=24,fps=30,duration=0.8,blend=0.1,},
["tombeau_rise"]={name="tombeau_rise",sequence="arkaia_kb_mha4_co021_jumprise_001_retarget",source_frames=26,frame_start=0,frame_end=25,frames=25,fps=41.666666666667,duration=0.6,blend=0.06,},
["tombeau_throw"]={name="tombeau_throw",sequence="arkaia_m_beaten_spinblowoff_bound_conect_tofall",source_frames=31,frame_start=0,frame_end=15,frames=15,fps=35,duration=0.42857142857143,blend=0.06,},
["tombeau_victim"]={name="tombeau_victim",sequence="arkaia_enmu_a_p1011_v00_c00_dmg02_g",source_frames=25,frame_start=0,frame_end=24,frames=24,fps=18,duration=1.3333333333333,blend=0.055,},
["zone_cut_a"]={name="zone_cut_a",sequence="arkaia_kenjutsu_3mfncmb00_3mfnbod1_retarget",source_frames=30,frame_start=0,frame_end=29,frames=29,fps=120,duration=0.24166666666667,blend=0.04,impact_frame=11,},
["zone_cut_b"]={name="zone_cut_b",sequence="arkaia_kenjutsu_3mfncmb05_3mfnbod1_retarget",source_frames=49,frame_start=0,frame_end=48,frames=48,fps=180,duration=0.26666666666667,blend=0.04,impact_frame=17,},
["zone_finish"]={name="zone_finish",sequence="arkaia_kenjutsu_3mfnteam_fin_3mfnbod1_retarget",source_frames=36,frame_start=0,frame_end=35,frames=35,fps=90,duration=0.38888888888889,blend=0.04,},
["zone_prepare"]={name="zone_prepare",sequence="arkaia_kenjutsu_3mfnsptypespt00_s_3mfnbod1_retarget",source_frames=15,frame_start=0,frame_end=14,frames=14,fps=56,duration=0.25,blend=0.04,},
}

