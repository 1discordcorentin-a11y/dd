-- oink.industries
-- lua source: lua/autorun/client/arkaia_deco2_spawnmenu.lua
-- Arkaia Deco 2 : decorations presentes dans les items mais absentes du menu principal
-- genere automatiquement (1828 props, dedoublonnes par checksum)
-- NOTE : ces models vivent dans les items 5, 6, 7 et 8 — ils doivent etre montes.
if SERVER then return end

local arkaia_deco2_objets = {
	"models/arkaia/slayn/1067/lyre_raimei.mdl",
	"models/arkaia/slayn/1100/volcan_yoton.mdl",
	"models/arkaia/slayn/399/ramen_bowl.mdl",
	"models/arkaia/slayn/418/taijutsuweights/taijutsuweights.mdl",
	"models/arkaia/slayn/465/blocks/cube025x025x025.mdl",
	"models/arkaia/slayn/687/scrolls/earth scroll/earth scroll.mdl",
	"models/arkaia/slayn/822/jackolantern_01.mdl",
	"models/arkaia/slayn/822/jackolantern_02.mdl",
	"models/grillsprops/lanterns/lanternhanging02on.mdl",
	"models/grillsprops/lanterns/lanternstanding01on.mdl",
	"models/props_maritime/bre_stone_m.mdl",
	"models/slayn/arkaia/arkaia_ad1/arkaia_ad1.mdl",
	"models/slayn/arkaia/arkaia_amegakure2/arkaia_amegakure2.mdl",
	"models/slayn/arkaia/arkaia_amegakure3/arkaia_amegakure3.mdl",
	"models/slayn/arkaia/arkaia_apa_mp_h_acc_vase_flowers_04_high/arkaia_apa_mp_h_acc_vase_flowers_04_high.mdl",
	"models/slayn/arkaia/arkaia_apa_mp_h_acc_vase_flowers_04_high_2/arkaia_apa_mp_h_acc_vase_flowers_04_high_2.mdl",
	"models/slayn/arkaia/arkaia_au_button/arkaia_au_button.mdl",
	"models/slayn/arkaia/arkaia_au_button_2/arkaia_au_button_2.mdl",
	"models/slayn/arkaia/arkaia_baby_balloonicorn/arkaia_baby_balloonicorn.mdl",
	"models/slayn/arkaia/arkaia_bag_01/arkaia_bag_01.mdl",
	"models/slayn/arkaia/arkaia_barstool_001/arkaia_barstool_001.mdl",
	"models/slayn/arkaia/arkaia_basic_candle_02/arkaia_basic_candle_02.mdl",
	"models/slayn/arkaia/arkaia_birdhouse/arkaia_birdhouse.mdl",
	"models/slayn/arkaia/arkaia_blacksmith_hammer/arkaia_blacksmith_hammer.mdl",
	"models/slayn/arkaia/arkaia_blue/arkaia_blue.mdl",
	"models/slayn/arkaia/arkaia_bow/arkaia_bow.mdl",
	"models/slayn/arkaia/arkaia_bow_2/arkaia_bow_2.mdl",
	"models/slayn/arkaia/arkaia_bre_stone/arkaia_bre_stone.mdl",
	"models/slayn/arkaia/arkaia_candle_fire5/arkaia_candle_fire5.mdl",
	"models/slayn/arkaia/arkaia_candle_fire5_2/arkaia_candle_fire5_2.mdl",
	"models/slayn/arkaia/arkaia_candle_set_01/arkaia_candle_set_01.mdl",
	"models/slayn/arkaia/arkaia_commode1_kiri/arkaia_commode1_kiri.mdl",
	"models/slayn/arkaia/arkaia_commode1_kiri_2/arkaia_commode1_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_commode1full_kiri/arkaia_commode1full_kiri.mdl",
	"models/slayn/arkaia/arkaia_commode1full_kiri_2/arkaia_commode1full_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_commode2_kiri/arkaia_commode2_kiri.mdl",
	"models/slayn/arkaia/arkaia_commode2_kiri_2/arkaia_commode2_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_detail_10/arkaia_detail_10.mdl",
	"models/slayn/arkaia/arkaia_detail_138/arkaia_detail_138.mdl",
	"models/slayn/arkaia/arkaia_detail_148/arkaia_detail_148.mdl",
	"models/slayn/arkaia/arkaia_detail_154/arkaia_detail_154.mdl",
	"models/slayn/arkaia/arkaia_detail_157/arkaia_detail_157.mdl",
	"models/slayn/arkaia/arkaia_detail_16/arkaia_detail_16.mdl",
	"models/slayn/arkaia/arkaia_detail_19/arkaia_detail_19.mdl",
	"models/slayn/arkaia/arkaia_detail_224/arkaia_detail_224.mdl",
	"models/slayn/arkaia/arkaia_detail_276/arkaia_detail_276.mdl",
	"models/slayn/arkaia/arkaia_detail_86/arkaia_detail_86.mdl",
	"models/slayn/arkaia/arkaia_detail_japan023/arkaia_detail_japan023.mdl",
	"models/slayn/arkaia/arkaia_detail_japan023_2/arkaia_detail_japan023_2.mdl",
	"models/slayn/arkaia/arkaia_dust_kasbah_deco_board_01/arkaia_dust_kasbah_deco_board_01.mdl",
	"models/slayn/arkaia/arkaia_estate_hyuga_11/arkaia_estate_hyuga_11.mdl",
	"models/slayn/arkaia/arkaia_estate_hyuga_11_2/arkaia_estate_hyuga_11_2.mdl",
	"models/slayn/arkaia/arkaia_estate_hyuga_14/arkaia_estate_hyuga_14.mdl",
	"models/slayn/arkaia/arkaia_estate_hyuga_14_2/arkaia_estate_hyuga_14_2.mdl",
	"models/slayn/arkaia/arkaia_estate_hyuga_15/arkaia_estate_hyuga_15.mdl",
	"models/slayn/arkaia/arkaia_estate_hyuga_15_2/arkaia_estate_hyuga_15_2.mdl",
	"models/slayn/arkaia/arkaia_estate_hyuga_3/arkaia_estate_hyuga_3.mdl",
	"models/slayn/arkaia/arkaia_estate_hyuga_3_2/arkaia_estate_hyuga_3_2.mdl",
	"models/slayn/arkaia/arkaia_estate_hyuga_6/arkaia_estate_hyuga_6.mdl",
	"models/slayn/arkaia/arkaia_estate_hyuga_6_2/arkaia_estate_hyuga_6_2.mdl",
	"models/slayn/arkaia/arkaia_estate_kage_18/arkaia_estate_kage_18.mdl",
	"models/slayn/arkaia/arkaia_estate_kage_18_2/arkaia_estate_kage_18_2.mdl",
	"models/slayn/arkaia/arkaia_estate_kage_3/arkaia_estate_kage_3.mdl",
	"models/slayn/arkaia/arkaia_estate_kage_3_2/arkaia_estate_kage_3_2.mdl",
	"models/slayn/arkaia/arkaia_estate_nara_2/arkaia_estate_nara_2.mdl",
	"models/slayn/arkaia/arkaia_estate_nara_2_2/arkaia_estate_nara_2_2.mdl",
	"models/slayn/arkaia/arkaia_estate_nara_5/arkaia_estate_nara_5.mdl",
	"models/slayn/arkaia/arkaia_estate_nara_5_2/arkaia_estate_nara_5_2.mdl",
	"models/slayn/arkaia/arkaia_estate_nara_9/arkaia_estate_nara_9.mdl",
	"models/slayn/arkaia/arkaia_estate_nara_9_2/arkaia_estate_nara_9_2.mdl",
	"models/slayn/arkaia/arkaia_estate_senju_9/arkaia_estate_senju_9.mdl",
	"models/slayn/arkaia/arkaia_estate_senju_9_2/arkaia_estate_senju_9_2.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_1/arkaia_estate_uchiha_1.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_1_4/arkaia_estate_uchiha_1_4.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_2/arkaia_estate_uchiha_2.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_2_2/arkaia_estate_uchiha_2_2.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_2_3/arkaia_estate_uchiha_2_3.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_2_4/arkaia_estate_uchiha_2_4.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_3_2/arkaia_estate_uchiha_3_2.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_3_4/arkaia_estate_uchiha_3_4.mdl",
	"models/slayn/arkaia/arkaia_estate_uzumaki_3_2/arkaia_estate_uzumaki_3_2.mdl",
	"models/slayn/arkaia/arkaia_estate_uzumaki_3_4/arkaia_estate_uzumaki_3_4.mdl",
	"models/slayn/arkaia/arkaia_estate_yamanaka_3/arkaia_estate_yamanaka_3.mdl",
	"models/slayn/arkaia/arkaia_estate_yamanaka_3_2/arkaia_estate_yamanaka_3_2.mdl",
	"models/slayn/arkaia/arkaia_face_maudit_01/arkaia_face_maudit_01.mdl",
	"models/slayn/arkaia/arkaia_figdancer/arkaia_figdancer.mdl",
	"models/slayn/arkaia/arkaia_figdancer_2/arkaia_figdancer_2.mdl",
	"models/slayn/arkaia/arkaia_firelog/arkaia_firelog.mdl",
	"models/slayn/arkaia/arkaia_firelog_2/arkaia_firelog_2.mdl",
	"models/slayn/arkaia/arkaia_flatlight/arkaia_flatlight.mdl",
	"models/slayn/arkaia/arkaia_gift_toy_02/arkaia_gift_toy_02.mdl",
	"models/slayn/arkaia/arkaia_grainbasket01b/arkaia_grainbasket01b.mdl",
	"models/slayn/arkaia/arkaia_hanging_lantern01/arkaia_hanging_lantern01.mdl",
	"models/slayn/arkaia/arkaia_hanging_lantern02/arkaia_hanging_lantern02.mdl",
	"models/slayn/arkaia/arkaia_hmm_bb_chest_l/arkaia_hmm_bb_chest_l.mdl",
	"models/slayn/arkaia/arkaia_hmm_bb_chest_l_2/arkaia_hmm_bb_chest_l_2.mdl",
	"models/slayn/arkaia/arkaia_inferno_potted_plant/arkaia_inferno_potted_plant.mdl",
	"models/slayn/arkaia/arkaia_it_mkt_container1a/arkaia_it_mkt_container1a.mdl",
	"models/slayn/arkaia/arkaia_it_mkt_container3a/arkaia_it_mkt_container3a.mdl",
	"models/slayn/arkaia/arkaia_jiton_bomb/arkaia_jiton_bomb.mdl",
	"models/slayn/arkaia/arkaia_keylocker/arkaia_keylocker.mdl",
	"models/slayn/arkaia/arkaia_lantern_02/arkaia_lantern_02.mdl",
	"models/slayn/arkaia/arkaia_lantern_hanging1/arkaia_lantern_hanging1.mdl",
	"models/slayn/arkaia/arkaia_lightfixture01/arkaia_lightfixture01.mdl",
	"models/slayn/arkaia/arkaia_lightfixture01_2/arkaia_lightfixture01_2.mdl",
	"models/slayn/arkaia/arkaia_loup_arbre_sakura/arkaia_loup_arbre_sakura.mdl",
	"models/slayn/arkaia/arkaia_mall_pot_square01/arkaia_mall_pot_square01.mdl",
	"models/slayn/arkaia/arkaia_miningcrate002/arkaia_miningcrate002.mdl",
	"models/slayn/arkaia/arkaia_mooringbollard_01/arkaia_mooringbollard_01.mdl",
	"models/slayn/arkaia/arkaia_naruto_gardening_tools/arkaia_naruto_gardening_tools.mdl",
	"models/slayn/arkaia/arkaia_naruto_gardening_tools_2/arkaia_naruto_gardening_tools_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_pot1/arkaia_naruto_pot1.mdl",
	"models/slayn/arkaia/arkaia_naruto_pot1_2/arkaia_naruto_pot1_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_pot2/arkaia_naruto_pot2.mdl",
	"models/slayn/arkaia/arkaia_naruto_pot2_2/arkaia_naruto_pot2_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_pot3/arkaia_naruto_pot3.mdl",
	"models/slayn/arkaia/arkaia_naruto_pot3_2/arkaia_naruto_pot3_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_pots_stack/arkaia_naruto_pots_stack.mdl",
	"models/slayn/arkaia/arkaia_naruto_pots_stack_2/arkaia_naruto_pots_stack_2.mdl",
	"models/slayn/arkaia/arkaia_overlay_window_007b/arkaia_overlay_window_007b.mdl",
	"models/slayn/arkaia/arkaia_palais_lumiere_on/arkaia_palais_lumiere_on.mdl",
	"models/slayn/arkaia/arkaia_palais_lumiere_on_2/arkaia_palais_lumiere_on_2.mdl",
	"models/slayn/arkaia/arkaia_palais_sushi_plateau_0/arkaia_palais_sushi_plateau_0.mdl",
	"models/slayn/arkaia/arkaia_palais_sushi_plateau_0_2/arkaia_palais_sushi_plateau_0_2.mdl",
	"models/slayn/arkaia/arkaia_prop_bandeau_kiri/arkaia_prop_bandeau_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_bandeau_kiri_2/arkaia_prop_bandeau_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_barbell_01/arkaia_prop_barbell_01.mdl",
	"models/slayn/arkaia/arkaia_prop_bloc_feuille_kiri/arkaia_prop_bloc_feuille_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_bloc_feuille_kiri_2/arkaia_prop_bloc_feuille_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_chaise1_kiri/arkaia_prop_chaise1_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_chaise1_kiri_2/arkaia_prop_chaise1_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_chaise2_kiri/arkaia_prop_chaise2_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_chaise2_kiri_2/arkaia_prop_chaise2_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_deco1_kiri/arkaia_prop_deco1_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_deco1_kiri_2/arkaia_prop_deco1_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_deco2_kiri/arkaia_prop_deco2_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_deco2_kiri_2/arkaia_prop_deco2_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_livre1_kiri/arkaia_prop_livre1_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_livre1_kiri_2/arkaia_prop_livre1_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_livre2_kiri/arkaia_prop_livre2_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_livre2_kiri_2/arkaia_prop_livre2_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_livre3_kiri/arkaia_prop_livre3_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_livre3_kiri_2/arkaia_prop_livre3_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_livre4_kiri/arkaia_prop_livre4_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_livre4_kiri_2/arkaia_prop_livre4_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_livre5_kiri/arkaia_prop_livre5_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_livre5_kiri_2/arkaia_prop_livre5_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_rouleau1_kiri/arkaia_prop_rouleau1_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_rouleau1_kiri_2/arkaia_prop_rouleau1_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_propsforgefuma/arkaia_propsforgefuma.mdl",
	"models/slayn/arkaia/arkaia_rats_barrel_2/arkaia_rats_barrel_2.mdl",
	"models/slayn/arkaia/arkaia_robot_toy/arkaia_robot_toy.mdl",
	"models/slayn/arkaia/arkaia_round_wooden_table/arkaia_round_wooden_table.mdl",
	"models/slayn/arkaia/arkaia_samurai_displaybase/arkaia_samurai_displaybase.mdl",
	"models/slayn/arkaia/arkaia_samurai_base_2/arkaia_samurai_base_2.mdl",
	"models/slayn/arkaia/arkaia_sawblade001a/arkaia_sawblade001a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_002_sign_05a/arkaia_sm_a_002_sign_05a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_002_sign_05a_2/arkaia_sm_a_002_sign_05a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_jar_01a/arkaia_sm_a_004_jar_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_jar_01a_2/arkaia_sm_a_004_jar_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_candlestick_01a/arkaia_sm_b_011_candlestick_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_candlestick_01a_2/arkaia_sm_b_011_candlestick_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_flower_01a/arkaia_sm_b_011_flower_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bedsidetable_02a/arkaia_sm_b_012_bedsidetable_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bedsidetable_02a_2/arkaia_sm_b_012_bedsidetable_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bookshelf_02a_2/arkaia_sm_b_012_bookshelf_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bookshelf_02a_3/arkaia_sm_b_012_bookshelf_02a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_flowerpot_01a/arkaia_sm_b_012_flowerpot_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_flowerpot_01a_2/arkaia_sm_b_012_flowerpot_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_flowerpot_02a/arkaia_sm_b_012_flowerpot_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_flowerpot_02a_2/arkaia_sm_b_012_flowerpot_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_light_03a/arkaia_sm_b_012_light_03a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_light_03a_2/arkaia_sm_b_012_light_03a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_minieventflowers_01b/arkaia_sm_b_012_minieventflowers_01b.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_minieventflowers_01b_2/arkaia_sm_b_012_minieventflowers_01b_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_minieventflowers_01c/arkaia_sm_b_012_minieventflowers_01c.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_minieventflowers_01c_2/arkaia_sm_b_012_minieventflowers_01c_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_bottles_01f/arkaia_sm_cmn_int_bottles_01f.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_bottles_01f_2/arkaia_sm_cmn_int_bottles_01f_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_chest_01a/arkaia_sm_cmn_int_chest_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_chest_01a_2/arkaia_sm_cmn_int_chest_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_chest_02a/arkaia_sm_cmn_int_chest_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_chest_02a_2/arkaia_sm_cmn_int_chest_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_kimono_01a/arkaia_sm_cmn_int_kimono_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_kimono_01a_2/arkaia_sm_cmn_int_kimono_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_lantern_01a/arkaia_sm_cmn_int_lantern_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_medicineposter_08a/arkaia_sm_cmn_int_medicineposter_08a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_medicineposter_08a_2/arkaia_sm_cmn_int_medicineposter_08a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01b/arkaia_sm_cmn_int_tablewarekit_01b.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01b_2/arkaia_sm_cmn_int_tablewarekit_01b_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01c/arkaia_sm_cmn_int_tablewarekit_01c.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01c_2/arkaia_sm_cmn_int_tablewarekit_01c_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01e/arkaia_sm_cmn_int_tablewarekit_01e.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01e_2/arkaia_sm_cmn_int_tablewarekit_01e_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01g/arkaia_sm_cmn_int_tablewarekit_01g.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01g_2/arkaia_sm_cmn_int_tablewarekit_01g_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01h/arkaia_sm_cmn_int_tablewarekit_01h.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01h_2/arkaia_sm_cmn_int_tablewarekit_01h_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_02i/arkaia_sm_cmn_int_tablewarekit_02i.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_02i_2/arkaia_sm_cmn_int_tablewarekit_02i_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_teabox_03a/arkaia_sm_cmn_int_teabox_03a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_teabox_03a_2/arkaia_sm_cmn_int_teabox_03a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_teagiftbox_01b/arkaia_sm_cmn_int_teagiftbox_01b.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_teaset_01a/arkaia_sm_cmn_int_teaset_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_teaset_01a_2/arkaia_sm_cmn_int_teaset_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_mount_bush_06a_x4/arkaia_sm_cmn_mount_bush_06a_x4.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_mount_bush_06a_x4_2/arkaia_sm_cmn_mount_bush_06a_x4_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_barrel_02a/arkaia_sm_cmn_obj_barrel_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_basket_02b/arkaia_sm_cmn_obj_basket_02b.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_basket_02b_2/arkaia_sm_cmn_obj_basket_02b_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_basket_02c/arkaia_sm_cmn_obj_basket_02c.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_basket_02c_2/arkaia_sm_cmn_obj_basket_02c_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_bottles_02a/arkaia_sm_cmn_obj_bottles_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_bottles_02a_2/arkaia_sm_cmn_obj_bottles_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_bottles_03a/arkaia_sm_cmn_obj_bottles_03a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_bottles_03a_2/arkaia_sm_cmn_obj_bottles_03a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_bousuki_01a/arkaia_sm_cmn_obj_bousuki_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_bousuki_01a_2/arkaia_sm_cmn_obj_bousuki_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_claypot_01a/arkaia_sm_cmn_obj_claypot_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_claypot_01a_2/arkaia_sm_cmn_obj_claypot_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_claypot_02a/arkaia_sm_cmn_obj_claypot_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_claypot_02a_2/arkaia_sm_cmn_obj_claypot_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_cleaningtools_01a/arkaia_sm_cmn_obj_cleaningtools_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_cleaningtools_01a_2/arkaia_sm_cmn_obj_cleaningtools_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_crate_01a/arkaia_sm_cmn_obj_crate_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_fabricbox_01a/arkaia_sm_cmn_obj_fabricbox_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_lampceiling_02a/arkaia_sm_cmn_obj_lampceiling_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_lampceiling_02a_2/arkaia_sm_cmn_obj_lampceiling_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_paperlantern_01a/arkaia_sm_cmn_obj_paperlantern_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_plantpot_01a/arkaia_sm_cmn_obj_plantpot_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_plantpot_01a_2/arkaia_sm_cmn_obj_plantpot_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsignboard_01d/arkaia_sm_cmn_obj_shopsignboard_01d.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsignboard_01d_2/arkaia_sm_cmn_obj_shopsignboard_01d_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsignboard_01f/arkaia_sm_cmn_obj_shopsignboard_01f.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsignboard_01f_2/arkaia_sm_cmn_obj_shopsignboard_01f_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_timberbasket_01a/arkaia_sm_cmn_obj_timberbasket_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_timberbasket_01a_2/arkaia_sm_cmn_obj_timberbasket_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_trashbox_01a/arkaia_sm_cmn_obj_trashbox_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_utilitypolesign_02a/arkaia_sm_cmn_obj_utilitypolesign_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_utilitypolesign_02a_2/arkaia_sm_cmn_obj_utilitypolesign_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_woodboxset_01a/arkaia_sm_cmn_obj_woodboxset_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_woodboxset_01a_2/arkaia_sm_cmn_obj_woodboxset_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_woodenwheel_01a/arkaia_sm_cmn_obj_woodenwheel_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_woodenwheel_01a_2/arkaia_sm_cmn_obj_woodenwheel_01a_2.mdl",
	"models/slayn/arkaia/arkaia_squarejutsu/arkaia_squarejutsu.mdl",
	"models/slayn/arkaia/arkaia_st_cover_wood_box_03/arkaia_st_cover_wood_box_03.mdl",
	"models/slayn/arkaia/arkaia_survival_telephone_pole_transformer/arkaia_survival_telephone_pole_transformer.mdl",
	"models/slayn/arkaia/arkaia_table_pillow01/arkaia_table_pillow01.mdl",
	"models/slayn/arkaia/arkaia_table_pillow01_2/arkaia_table_pillow01_2.mdl",
	"models/slayn/arkaia/arkaia_toyboat/arkaia_toyboat.mdl",
	"models/slayn/arkaia/arkaia_very_big_purse/arkaia_very_big_purse.mdl",
	"models/slayn/arkaia/arkaia_wall_mount_lantern01/arkaia_wall_mount_lantern01.mdl",
	"models/slayn/arkaia/arkaia_wall_torch/arkaia_wall_torch.mdl",
	"models/slayn/arkaia/arkaia_watermegalodonshark/arkaia_watermegalodonshark.mdl",
	"models/slayn/arkaia/arkaia_wooden_barrel/arkaia_wooden_barrel.mdl",
	"models/slayn/arkaia/arkaia_wooden_barrel_break01/arkaia_wooden_barrel_break01.mdl",
	"models/slayn/arkaia/arkaia_woodpile_indoor/arkaia_woodpile_indoor.mdl",
	"models/slayn/arkaia/arkaia_zabuton02/arkaia_zabuton02.mdl",
	"models/slayn/arkaia/arkaia_zabuton02_2/arkaia_zabuton02_2.mdl",
	"models/slayn/arkaia/palia/arkaia_amaranth_01.mdl",
	"models/slayn/arkaia/palia/arkaia_amaranth_02.mdl",
	"models/slayn/arkaia/palia/arkaia_amaranth_03.mdl",
	"models/slayn/arkaia/palia/arkaia_amber_01.mdl",
	"models/slayn/arkaia/palia/arkaia_amber_02.mdl",
	"models/slayn/arkaia/palia/arkaia_basil_01.mdl",
	"models/slayn/arkaia/palia/arkaia_basil_02.mdl",
	"models/slayn/arkaia/palia/arkaia_basil_03.mdl",
	"models/slayn/arkaia/palia/arkaia_coal.mdl",
	"models/slayn/arkaia/palia/arkaia_copper.mdl",
	"models/slayn/arkaia/palia/arkaia_crystal.mdl",
	"models/slayn/arkaia/palia/arkaia_dodo_eggs_01.mdl",
	"models/slayn/arkaia/palia/arkaia_dodo_eggs_02.mdl",
	"models/slayn/arkaia/palia/arkaia_ebonywood_01.mdl",
	"models/slayn/arkaia/palia/arkaia_ebonywood_02.mdl",
	"models/slayn/arkaia/palia/arkaia_firetruffle.mdl",
	"models/slayn/arkaia/palia/arkaia_gold.mdl",
	"models/slayn/arkaia/palia/arkaia_iron.mdl",
	"models/slayn/arkaia/palia/arkaia_obsidian.mdl",
	"models/slayn/arkaia/palia/arkaia_oregano_01.mdl",
	"models/slayn/arkaia/palia/arkaia_oregano_02.mdl",
	"models/slayn/arkaia/palia/arkaia_shard_of_night_01.mdl",
	"models/slayn/arkaia/palia/arkaia_shard_of_night_02.mdl",
	"models/slayn/arkaia/palia/arkaia_silver.mdl",
	"models/slayn/arkaia/palia/arkaia_spider_eggs.mdl",
	"models/slayn/arkaia/palia/arkaia_stone.mdl",
	"models/slayn/arkaia/palia/arkaia_tin.mdl",
	"models/slayn/arkaia/palia/arkaia_titanium.mdl",
	"models/slayn/arkaia/palia/arkaia_wood.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_01.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_02.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_03.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_04.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_05.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_06.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_07.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_08.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_09.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_10.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_11.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_12.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_13.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_14.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_15.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_16.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_17.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_18.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_19.mdl",
	"models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_20.mdl",
	"models/wildwest2/mines/props/junkpile_02.mdl",
	"models/wildwest2/mines/props/minecart_stopper_metal_01.mdl",
	"models/wildwest2/mines/props/minecart_stopper_wood_01.mdl",
	"models/wildwest2/mines/props/minecart_wheel_01.mdl",
	"models/wildwest2/mines/props/tool_01.mdl",
	"models/wildwest2/mines/props/toolbox_01.mdl",
	"models/wildwest2/mines/props/toolbox_02.mdl",
}

local arkaia_deco2_mobilier = {
	"models/arkaia/slayn/399/kiri/bone_ball.mdl",
	"models/arkaia/slayn/513/kiri_billboard01.mdl",
	"models/arkaia/slayn/513/kiri_mini_cloche.mdl",
	"models/arkaia/slayn/708/pillier shoton/pilier.mdl",
	"models/arkaia/slayn/835/anvil.mdl",
	"models/fire_model/arkaia/autre/flag/fire_flag.mdl",
	"models/maps/cleanup/bookshelf1.mdl",
	"models/props_misc/well-1.mdl",
	"models/props_trainstation/trainstation_clock001.mdl",
	"models/slayn/arkaia/arkaia_academie_parkour_custom_01/arkaia_academie_parkour_custom_01.mdl",
	"models/slayn/arkaia/arkaia_andon_post_lantern01/arkaia_andon_post_lantern01.mdl",
	"models/slayn/arkaia/arkaia_apa_mpa6_bedwide_06_high_prt1/arkaia_apa_mpa6_bedwide_06_high_prt1.mdl",
	"models/slayn/arkaia/arkaia_apa_mpa6_bedwide_06_high_prt1_2/arkaia_apa_mpa6_bedwide_06_high_prt1_2.mdl",
	"models/slayn/arkaia/arkaia_apa_mpa6_bedwide_06_high_prt2/arkaia_apa_mpa6_bedwide_06_high_prt2.mdl",
	"models/slayn/arkaia/arkaia_apa_mpa6_bedwide_06_high_prt2_2/arkaia_apa_mpa6_bedwide_06_high_prt2_2.mdl",
	"models/slayn/arkaia/arkaia_ark_ds_btherm_lockers/arkaia_ark_ds_btherm_lockers.mdl",
	"models/slayn/arkaia/arkaia_ark_k_kiri_deco_box01/arkaia_ark_k_kiri_deco_box01.mdl",
	"models/slayn/arkaia/arkaia_ark_n_detail_neutrekonoha004/arkaia_ark_n_detail_neutrekonoha004.mdl",
	"models/slayn/arkaia/arkaia_ark_n_detail_props008/arkaia_ark_n_detail_props008.mdl",
	"models/slayn/arkaia/arkaia_ark_n_detail_props009/arkaia_ark_n_detail_props009.mdl",
	"models/slayn/arkaia/arkaia_ark_n_detail_props014/arkaia_ark_n_detail_props014.mdl",
	"models/slayn/arkaia/arkaia_ark_n_detail_props337/arkaia_ark_n_detail_props337.mdl",
	"models/slayn/arkaia/arkaia_ark_n_detail_props341/arkaia_ark_n_detail_props341.mdl",
	"models/slayn/arkaia/arkaia_ark_n_detail_props348/arkaia_ark_n_detail_props348.mdl",
	"models/slayn/arkaia/arkaia_ark_pr_detail_konoha_137/arkaia_ark_pr_detail_konoha_137.mdl",
	"models/slayn/arkaia/arkaia_bactatank/arkaia_bactatank.mdl",
	"models/slayn/arkaia/arkaia_bamboo_cluster01/arkaia_bamboo_cluster01.mdl",
	"models/slayn/arkaia/arkaia_bank_lamp/arkaia_bank_lamp.mdl",
	"models/slayn/arkaia/arkaia_banner01/arkaia_banner01.mdl",
	"models/slayn/arkaia/arkaia_bar_bench/arkaia_bar_bench.mdl",
	"models/slayn/arkaia/arkaia_bar_table/arkaia_bar_table.mdl",
	"models/slayn/arkaia/arkaia_barrel_crate_half/arkaia_barrel_crate_half.mdl",
	"models/slayn/arkaia/arkaia_basin_suspended_01/arkaia_basin_suspended_01.mdl",
	"models/slayn/arkaia/arkaia_beanbag01/arkaia_beanbag01.mdl",
	"models/slayn/arkaia/arkaia_bed/arkaia_bed.mdl",
	"models/slayn/arkaia/arkaia_bed_motel/arkaia_bed_motel.mdl",
	"models/slayn/arkaia/arkaia_bed_motel_2/arkaia_bed_motel_2.mdl",
	"models/slayn/arkaia/arkaia_big_jetty/arkaia_big_jetty.mdl",
	"models/slayn/arkaia/arkaia_bookcase/arkaia_bookcase.mdl",
	"models/slayn/arkaia/arkaia_bookcase_132_02/arkaia_bookcase_132_02.mdl",
	"models/slayn/arkaia/arkaia_bookcase_2/arkaia_bookcase_2.mdl",
	"models/slayn/arkaia/arkaia_bookshelf3/arkaia_bookshelf3.mdl",
	"models/slayn/arkaia/arkaia_bookshelf_2/arkaia_bookshelf_2.mdl",
	"models/slayn/arkaia/arkaia_booth/arkaia_booth.mdl",
	"models/slayn/arkaia/arkaia_booth01/arkaia_booth01.mdl",
	"models/slayn/arkaia/arkaia_booth_table/arkaia_booth_table.mdl",
	"models/slayn/arkaia/arkaia_bre_stone_xl/arkaia_bre_stone_xl.mdl",
	"models/slayn/arkaia/arkaia_bubble_opaque/arkaia_bubble_opaque.mdl",
	"models/slayn/arkaia/arkaia_build_onepiece_door_a/arkaia_build_onepiece_door_a.mdl",
	"models/slayn/arkaia/arkaia_building_detail06/arkaia_building_detail06.mdl",
	"models/slayn/arkaia/arkaia_building_detail06_2/arkaia_building_detail06_2.mdl",
	"models/slayn/arkaia/arkaia_building_detail08/arkaia_building_detail08.mdl",
	"models/slayn/arkaia/arkaia_building_detail08_2/arkaia_building_detail08_2.mdl",
	"models/slayn/arkaia/arkaia_building_detail39/arkaia_building_detail39.mdl",
	"models/slayn/arkaia/arkaia_building_detail42/arkaia_building_detail42.mdl",
	"models/slayn/arkaia/arkaia_building_detail51/arkaia_building_detail51.mdl",
	"models/slayn/arkaia/arkaia_building_detail51_2/arkaia_building_detail51_2.mdl",
	"models/slayn/arkaia/arkaia_bunkbed/arkaia_bunkbed.mdl",
	"models/slayn/arkaia/arkaia_bunkbed2/arkaia_bunkbed2.mdl",
	"models/slayn/arkaia/arkaia_bust_op/arkaia_bust_op.mdl",
	"models/slayn/arkaia/arkaia_bust_op_2/arkaia_bust_op_2.mdl",
	"models/slayn/arkaia/arkaia_cafe_menu/arkaia_cafe_menu.mdl",
	"models/slayn/arkaia/arkaia_cafe_menu_2/arkaia_cafe_menu_2.mdl",
	"models/slayn/arkaia/arkaia_cardboard_box_set_01/arkaia_cardboard_box_set_01.mdl",
	"models/slayn/arkaia/arkaia_cliff_wall_06/arkaia_cliff_wall_06.mdl",
	"models/slayn/arkaia/arkaia_cliff_wall_06_mirrored/arkaia_cliff_wall_06_mirrored.mdl",
	"models/slayn/arkaia/arkaia_cliff_wall_09/arkaia_cliff_wall_09.mdl",
	"models/slayn/arkaia/arkaia_cliff_wall_09b/arkaia_cliff_wall_09b.mdl",
	"models/slayn/arkaia/arkaia_commode2full_kiri/arkaia_commode2full_kiri.mdl",
	"models/slayn/arkaia/arkaia_commode2full_kiri_2/arkaia_commode2full_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_crate_small/arkaia_crate_small.mdl",
	"models/slayn/arkaia/arkaia_cryopod/arkaia_cryopod.mdl",
	"models/slayn/arkaia/arkaia_cushion_set_fix/arkaia_cushion_set_fix.mdl",
	"models/slayn/arkaia/arkaia_dead_female_civilian_draped_02/arkaia_dead_female_civilian_draped_02.mdl",
	"models/slayn/arkaia/arkaia_dead_male_civilian_draped_01/arkaia_dead_male_civilian_draped_01.mdl",
	"models/slayn/arkaia/arkaia_desk_executive/arkaia_desk_executive.mdl",
	"models/slayn/arkaia/arkaia_desktable_military/arkaia_desktable_military.mdl",
	"models/slayn/arkaia/arkaia_desktable_mil_2/arkaia_desktable_mil_2.mdl",
	"models/slayn/arkaia/arkaia_detail_0_10/arkaia_detail_0_10.mdl",
	"models/slayn/arkaia/arkaia_detail_0_11/arkaia_detail_0_11.mdl",
	"models/slayn/arkaia/arkaia_detail_0_13/arkaia_detail_0_13.mdl",
	"models/slayn/arkaia/arkaia_detail_0_3/arkaia_detail_0_3.mdl",
	"models/slayn/arkaia/arkaia_detail_0_4/arkaia_detail_0_4.mdl",
	"models/slayn/arkaia/arkaia_detail_0_6/arkaia_detail_0_6.mdl",
	"models/slayn/arkaia/arkaia_detail_103/arkaia_detail_103.mdl",
	"models/slayn/arkaia/arkaia_detail_104/arkaia_detail_104.mdl",
	"models/slayn/arkaia/arkaia_detail_105/arkaia_detail_105.mdl",
	"models/slayn/arkaia/arkaia_detail_107/arkaia_detail_107.mdl",
	"models/slayn/arkaia/arkaia_detail_108/arkaia_detail_108.mdl",
	"models/slayn/arkaia/arkaia_detail_11/arkaia_detail_11.mdl",
	"models/slayn/arkaia/arkaia_detail_113/arkaia_detail_113.mdl",
	"models/slayn/arkaia/arkaia_detail_114/arkaia_detail_114.mdl",
	"models/slayn/arkaia/arkaia_detail_12/arkaia_detail_12.mdl",
	"models/slayn/arkaia/arkaia_detail_129/arkaia_detail_129.mdl",
	"models/slayn/arkaia/arkaia_detail_130/arkaia_detail_130.mdl",
	"models/slayn/arkaia/arkaia_detail_131/arkaia_detail_131.mdl",
	"models/slayn/arkaia/arkaia_detail_132/arkaia_detail_132.mdl",
	"models/slayn/arkaia/arkaia_detail_133/arkaia_detail_133.mdl",
	"models/slayn/arkaia/arkaia_detail_134/arkaia_detail_134.mdl",
	"models/slayn/arkaia/arkaia_detail_135/arkaia_detail_135.mdl",
	"models/slayn/arkaia/arkaia_detail_136/arkaia_detail_136.mdl",
	"models/slayn/arkaia/arkaia_detail_137/arkaia_detail_137.mdl",
	"models/slayn/arkaia/arkaia_detail_142/arkaia_detail_142.mdl",
	"models/slayn/arkaia/arkaia_detail_143/arkaia_detail_143.mdl",
	"models/slayn/arkaia/arkaia_detail_146/arkaia_detail_146.mdl",
	"models/slayn/arkaia/arkaia_detail_149/arkaia_detail_149.mdl",
	"models/slayn/arkaia/arkaia_detail_150/arkaia_detail_150.mdl",
	"models/slayn/arkaia/arkaia_detail_156/arkaia_detail_156.mdl",
	"models/slayn/arkaia/arkaia_detail_160/arkaia_detail_160.mdl",
	"models/slayn/arkaia/arkaia_detail_161/arkaia_detail_161.mdl",
	"models/slayn/arkaia/arkaia_detail_163/arkaia_detail_163.mdl",
	"models/slayn/arkaia/arkaia_detail_164/arkaia_detail_164.mdl",
	"models/slayn/arkaia/arkaia_detail_168/arkaia_detail_168.mdl",
	"models/slayn/arkaia/arkaia_detail_178/arkaia_detail_178.mdl",
	"models/slayn/arkaia/arkaia_detail_18/arkaia_detail_18.mdl",
	"models/slayn/arkaia/arkaia_detail_180/arkaia_detail_180.mdl",
	"models/slayn/arkaia/arkaia_detail_204/arkaia_detail_204.mdl",
	"models/slayn/arkaia/arkaia_detail_205/arkaia_detail_205.mdl",
	"models/slayn/arkaia/arkaia_detail_22/arkaia_detail_22.mdl",
	"models/slayn/arkaia/arkaia_detail_222/arkaia_detail_222.mdl",
	"models/slayn/arkaia/arkaia_detail_223/arkaia_detail_223.mdl",
	"models/slayn/arkaia/arkaia_detail_225/arkaia_detail_225.mdl",
	"models/slayn/arkaia/arkaia_detail_227/arkaia_detail_227.mdl",
	"models/slayn/arkaia/arkaia_detail_23/arkaia_detail_23.mdl",
	"models/slayn/arkaia/arkaia_detail_241/arkaia_detail_241.mdl",
	"models/slayn/arkaia/arkaia_detail_242/arkaia_detail_242.mdl",
	"models/slayn/arkaia/arkaia_detail_243/arkaia_detail_243.mdl",
	"models/slayn/arkaia/arkaia_detail_245/arkaia_detail_245.mdl",
	"models/slayn/arkaia/arkaia_detail_246/arkaia_detail_246.mdl",
	"models/slayn/arkaia/arkaia_detail_25/arkaia_detail_25.mdl",
	"models/slayn/arkaia/arkaia_detail_251/arkaia_detail_251.mdl",
	"models/slayn/arkaia/arkaia_detail_252/arkaia_detail_252.mdl",
	"models/slayn/arkaia/arkaia_detail_26/arkaia_detail_26.mdl",
	"models/slayn/arkaia/arkaia_detail_267/arkaia_detail_267.mdl",
	"models/slayn/arkaia/arkaia_detail_268/arkaia_detail_268.mdl",
	"models/slayn/arkaia/arkaia_detail_269/arkaia_detail_269.mdl",
	"models/slayn/arkaia/arkaia_detail_270/arkaia_detail_270.mdl",
	"models/slayn/arkaia/arkaia_detail_271/arkaia_detail_271.mdl",
	"models/slayn/arkaia/arkaia_detail_272/arkaia_detail_272.mdl",
	"models/slayn/arkaia/arkaia_detail_273/arkaia_detail_273.mdl",
	"models/slayn/arkaia/arkaia_detail_274/arkaia_detail_274.mdl",
	"models/slayn/arkaia/arkaia_detail_275/arkaia_detail_275.mdl",
	"models/slayn/arkaia/arkaia_detail_30/arkaia_detail_30.mdl",
	"models/slayn/arkaia/arkaia_detail_4/arkaia_detail_4.mdl",
	"models/slayn/arkaia/arkaia_detail_40/arkaia_detail_40.mdl",
	"models/slayn/arkaia/arkaia_detail_42/arkaia_detail_42.mdl",
	"models/slayn/arkaia/arkaia_detail_5/arkaia_detail_5.mdl",
	"models/slayn/arkaia/arkaia_detail_66/arkaia_detail_66.mdl",
	"models/slayn/arkaia/arkaia_detail_67/arkaia_detail_67.mdl",
	"models/slayn/arkaia/arkaia_detail_8/arkaia_detail_8.mdl",
	"models/slayn/arkaia/arkaia_detail_84/arkaia_detail_84.mdl",
	"models/slayn/arkaia/arkaia_detail_85/arkaia_detail_85.mdl",
	"models/slayn/arkaia/arkaia_detail_87/arkaia_detail_87.mdl",
	"models/slayn/arkaia/arkaia_detail_89/arkaia_detail_89.mdl",
	"models/slayn/arkaia/arkaia_detail_japan002/arkaia_detail_japan002.mdl",
	"models/slayn/arkaia/arkaia_detail_japan002_2/arkaia_detail_japan002_2.mdl",
	"models/slayn/arkaia/arkaia_detail_japan003/arkaia_detail_japan003.mdl",
	"models/slayn/arkaia/arkaia_detail_japan003_2/arkaia_detail_japan003_2.mdl",
	"models/slayn/arkaia/arkaia_detail_japan004/arkaia_detail_japan004.mdl",
	"models/slayn/arkaia/arkaia_detail_japan004_2/arkaia_detail_japan004_2.mdl",
	"models/slayn/arkaia/arkaia_detail_japan021/arkaia_detail_japan021.mdl",
	"models/slayn/arkaia/arkaia_detail_japan021_2/arkaia_detail_japan021_2.mdl",
	"models/slayn/arkaia/arkaia_detail_japan022/arkaia_detail_japan022.mdl",
	"models/slayn/arkaia/arkaia_detail_japan022_2/arkaia_detail_japan022_2.mdl",
	"models/slayn/arkaia/arkaia_detail_konoha_137/arkaia_detail_konoha_137.mdl",
	"models/slayn/arkaia/arkaia_detail_konoha_137_2/arkaia_detail_konoha_137_2.mdl",
	"models/slayn/arkaia/arkaia_detail_konoha_283/arkaia_detail_konoha_283.mdl",
	"models/slayn/arkaia/arkaia_detail_konoha_283_2/arkaia_detail_konoha_283_2.mdl",
	"models/slayn/arkaia/arkaia_detail_konoha_284/arkaia_detail_konoha_284.mdl",
	"models/slayn/arkaia/arkaia_detail_konoha_284_2/arkaia_detail_konoha_284_2.mdl",
	"models/slayn/arkaia/arkaia_detail_neutrekonoha001/arkaia_detail_neutrekonoha001.mdl",
	"models/slayn/arkaia/arkaia_detail_neutrekonoha001_2/arkaia_detail_neutrekonoha001_2.mdl",
	"models/slayn/arkaia/arkaia_detail_neutrekonoha004/arkaia_detail_neutrekonoha004.mdl",
	"models/slayn/arkaia/arkaia_detail_neutrekonoha004_2/arkaia_detail_neutrekonoha004_2.mdl",
	"models/slayn/arkaia/arkaia_detail_neutrekonoha005/arkaia_detail_neutrekonoha005.mdl",
	"models/slayn/arkaia/arkaia_detail_neutrekonoha005_2/arkaia_detail_neutrekonoha005_2.mdl",
	"models/slayn/arkaia/arkaia_detail_plank/arkaia_detail_plank.mdl",
	"models/slayn/arkaia/arkaia_detail_plank_2/arkaia_detail_plank_2.mdl",
	"models/slayn/arkaia/arkaia_dock01_pole01a_128/arkaia_dock01_pole01a_128.mdl",
	"models/slayn/arkaia/arkaia_dragging/arkaia_dragging.mdl",
	"models/slayn/arkaia/arkaia_drapeau_onepiece/arkaia_drapeau_onepiece.mdl",
	"models/slayn/arkaia/arkaia_drapeau_onepiece_2/arkaia_drapeau_onepiece_2.mdl",
	"models/slayn/arkaia/arkaia_dust_kasbah_block_lifter_02/arkaia_dust_kasbah_block_lifter_02.mdl",
	"models/slayn/arkaia/arkaia_dust_kasbah_block_lifter_frame_02/arkaia_dust_kasbah_block_lifter_frame_02.mdl",
	"models/slayn/arkaia/arkaia_dust_kasbah_walkway_platform_64_01/arkaia_dust_kasbah_walkway_platform_64_01.mdl",
	"models/slayn/arkaia/arkaia_dust_stairs006_96/arkaia_dust_stairs006_96.mdl",
	"models/slayn/arkaia/arkaia_embassy_coffee_table/arkaia_embassy_coffee_table.mdl",
	"models/slayn/arkaia/arkaia_estate_hyuga_1/arkaia_estate_hyuga_1.mdl",
	"models/slayn/arkaia/arkaia_estate_hyuga_1_2/arkaia_estate_hyuga_1_2.mdl",
	"models/slayn/arkaia/arkaia_estate_kage_1/arkaia_estate_kage_1.mdl",
	"models/slayn/arkaia/arkaia_estate_kage_1_2/arkaia_estate_kage_1_2.mdl",
	"models/slayn/arkaia/arkaia_estate_kage_2/arkaia_estate_kage_2.mdl",
	"models/slayn/arkaia/arkaia_estate_kage_2_2/arkaia_estate_kage_2_2.mdl",
	"models/slayn/arkaia/arkaia_estate_kage_4/arkaia_estate_kage_4.mdl",
	"models/slayn/arkaia/arkaia_estate_kage_4_2/arkaia_estate_kage_4_2.mdl",
	"models/slayn/arkaia/arkaia_estate_kage_5/arkaia_estate_kage_5.mdl",
	"models/slayn/arkaia/arkaia_estate_kage_5_2/arkaia_estate_kage_5_2.mdl",
	"models/slayn/arkaia/arkaia_estate_kage_6/arkaia_estate_kage_6.mdl",
	"models/slayn/arkaia/arkaia_estate_kage_6_2/arkaia_estate_kage_6_2.mdl",
	"models/slayn/arkaia/arkaia_estate_kage_7/arkaia_estate_kage_7.mdl",
	"models/slayn/arkaia/arkaia_estate_kage_7_2/arkaia_estate_kage_7_2.mdl",
	"models/slayn/arkaia/arkaia_estate_kage_8/arkaia_estate_kage_8.mdl",
	"models/slayn/arkaia/arkaia_estate_kage_8_2/arkaia_estate_kage_8_2.mdl",
	"models/slayn/arkaia/arkaia_estate_senju_2/arkaia_estate_senju_2.mdl",
	"models/slayn/arkaia/arkaia_estate_senju_2_2/arkaia_estate_senju_2_2.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_1_2/arkaia_estate_uchiha_1_2.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_1_3/arkaia_estate_uchiha_1_3.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_1_5/arkaia_estate_uchiha_1_5.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_1_6/arkaia_estate_uchiha_1_6.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_3/arkaia_estate_uchiha_3.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_3_3/arkaia_estate_uchiha_3_3.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_4/arkaia_estate_uchiha_4.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_4_2/arkaia_estate_uchiha_4_2.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_9/arkaia_estate_uchiha_9.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_9_2/arkaia_estate_uchiha_9_2.mdl",
	"models/slayn/arkaia/arkaia_estate_uzumaki_2/arkaia_estate_uzumaki_2.mdl",
	"models/slayn/arkaia/arkaia_estate_uzumaki_2_2/arkaia_estate_uzumaki_2_2.mdl",
	"models/slayn/arkaia/arkaia_estate_uzumaki_3/arkaia_estate_uzumaki_3.mdl",
	"models/slayn/arkaia/arkaia_estate_uzumaki_3_3/arkaia_estate_uzumaki_3_3.mdl",
	"models/slayn/arkaia/arkaia_estate_uzumaki_5/arkaia_estate_uzumaki_5.mdl",
	"models/slayn/arkaia/arkaia_estate_uzumaki_5_2/arkaia_estate_uzumaki_5_2.mdl",
	"models/slayn/arkaia/arkaia_estate_uzumaki_8/arkaia_estate_uzumaki_8.mdl",
	"models/slayn/arkaia/arkaia_estate_uzumaki_8_2/arkaia_estate_uzumaki_8_2.mdl",
	"models/slayn/arkaia/arkaia_estate_yamanaka_1/arkaia_estate_yamanaka_1.mdl",
	"models/slayn/arkaia/arkaia_estate_yamanaka_1_2/arkaia_estate_yamanaka_1_2.mdl",
	"models/slayn/arkaia/arkaia_fence_small_bb02/arkaia_fence_small_bb02.mdl",
	"models/slayn/arkaia/arkaia_fencewarehouse_rail_64/arkaia_fencewarehouse_rail_64.mdl",
	"models/slayn/arkaia/arkaia_fire_camp_cave_big/arkaia_fire_camp_cave_big.mdl",
	"models/slayn/arkaia/arkaia_firepit_campground/arkaia_firepit_campground.mdl",
	"models/slayn/arkaia/arkaia_fireplace/arkaia_fireplace.mdl",
	"models/slayn/arkaia/arkaia_fireplace_01/arkaia_fireplace_01.mdl",
	"models/slayn/arkaia/arkaia_fireplace_2/arkaia_fireplace_2.mdl",
	"models/slayn/arkaia/arkaia_flower05/arkaia_flower05.mdl",
	"models/slayn/arkaia/arkaia_fountain001/arkaia_fountain001.mdl",
	"models/slayn/arkaia/arkaia_gate_statue/arkaia_gate_statue.mdl",
	"models/slayn/arkaia/arkaia_grape_crate01/arkaia_grape_crate01.mdl",
	"models/slayn/arkaia/arkaia_gravestone_08/arkaia_gravestone_08.mdl",
	"models/slayn/arkaia/arkaia_greek_brazier02/arkaia_greek_brazier02.mdl",
	"models/slayn/arkaia/arkaia_greek_brazier04/arkaia_greek_brazier04.mdl",
	"models/slayn/arkaia/arkaia_greek_column01_broken02/arkaia_greek_column01_broken02.mdl",
	"models/slayn/arkaia/arkaia_greek_low_table01/arkaia_greek_low_table01.mdl",
	"models/slayn/arkaia/arkaia_hanging_sign/arkaia_hanging_sign.mdl",
	"models/slayn/arkaia/arkaia_hospital_bed/arkaia_hospital_bed.mdl",
	"models/slayn/arkaia/arkaia_hospital_surgerytable01/arkaia_hospital_surgerytable01.mdl",
	"models/slayn/arkaia/arkaia_hozuki_deco2/arkaia_hozuki_deco2.mdl",
	"models/slayn/arkaia/arkaia_hozuki_deco2_2/arkaia_hozuki_deco2_2.mdl",
	"models/slayn/arkaia/arkaia_hozuki_door_small/arkaia_hozuki_door_small.mdl",
	"models/slayn/arkaia/arkaia_hozuki_door_small_2/arkaia_hozuki_door_small_2.mdl",
	"models/slayn/arkaia/arkaia_hozuki_door_wide/arkaia_hozuki_door_wide.mdl",
	"models/slayn/arkaia/arkaia_hozuki_door_wide_2/arkaia_hozuki_door_wide_2.mdl",
	"models/slayn/arkaia/arkaia_hozuki_window_small/arkaia_hozuki_window_small.mdl",
	"models/slayn/arkaia/arkaia_hozuki_window_small_2/arkaia_hozuki_window_small_2.mdl",
	"models/slayn/arkaia/arkaia_industrial_table01/arkaia_industrial_table01.mdl",
	"models/slayn/arkaia/arkaia_it_mkt_table3/arkaia_it_mkt_table3.mdl",
	"models/slayn/arkaia/arkaia_jail_door01_dp/arkaia_jail_door01_dp.mdl",
	"models/slayn/arkaia/arkaia_jail_door01_dp_2/arkaia_jail_door01_dp_2.mdl",
	"models/slayn/arkaia/arkaia_jail_door01_dp_3/arkaia_jail_door01_dp_3.mdl",
	"models/slayn/arkaia/arkaia_jail_door01_wall/arkaia_jail_door01_wall.mdl",
	"models/slayn/arkaia/arkaia_jail_door01_wall_2/arkaia_jail_door01_wall_2.mdl",
	"models/slayn/arkaia/arkaia_japanese_lantern01/arkaia_japanese_lantern01.mdl",
	"models/slayn/arkaia/arkaia_japanese_pine002/arkaia_japanese_pine002.mdl",
	"models/slayn/arkaia/arkaia_jn_monkeyflower_group/arkaia_jn_monkeyflower_group.mdl",
	"models/slayn/arkaia/arkaia_key_voute_ref/arkaia_key_voute_ref.mdl",
	"models/slayn/arkaia/arkaia_kiri_banner002/arkaia_kiri_banner002.mdl",
	"models/slayn/arkaia/arkaia_kiri_banner002_2/arkaia_kiri_banner002_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_billboard01_2/arkaia_kiri_billboard01_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_brasero01/arkaia_kiri_brasero01.mdl",
	"models/slayn/arkaia/arkaia_kiri_brasero01_2/arkaia_kiri_brasero01_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_angle/arkaia_kiri_deco_angle.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_angle2/arkaia_kiri_deco_angle2.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_angle2_2/arkaia_kiri_deco_angle2_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_angle_2/arkaia_kiri_deco_angle_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_box01/arkaia_kiri_deco_box01.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_box01_2/arkaia_kiri_deco_box01_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_chariot/arkaia_kiri_deco_chariot.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_chariot02/arkaia_kiri_deco_chariot02.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_chariot02_2/arkaia_kiri_deco_chariot02_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_chariot_2/arkaia_kiri_deco_chariot_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_load/arkaia_kiri_deco_load.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_load_2/arkaia_kiri_deco_load_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_kage_mini_pillar01/arkaia_kiri_kage_mini_pillar01.mdl",
	"models/slayn/arkaia/arkaia_kiri_kage_mini_pillar01_2/arkaia_kiri_kage_mini_pillar01_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_ladder01/arkaia_kiri_ladder01.mdl",
	"models/slayn/arkaia/arkaia_kiri_ladder01_2/arkaia_kiri_ladder01_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_mini_cloche/arkaia_kiri_mini_cloche.mdl",
	"models/slayn/arkaia/arkaia_kiri_mini_cloche_2/arkaia_kiri_mini_cloche_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_panel01/arkaia_kiri_panel01.mdl",
	"models/slayn/arkaia/arkaia_kiri_panel01_2/arkaia_kiri_panel01_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_sewer_gate/arkaia_kiri_sewer_gate.mdl",
	"models/slayn/arkaia/arkaia_kiri_sewer_gate_2/arkaia_kiri_sewer_gate_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_stonelanterne01/arkaia_kiri_stonelanterne01.mdl",
	"models/slayn/arkaia/arkaia_kiri_stonelanterne01_2/arkaia_kiri_stonelanterne01_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_stonelanterne02/arkaia_kiri_stonelanterne02.mdl",
	"models/slayn/arkaia/arkaia_kiri_stonelanterne02_2/arkaia_kiri_stonelanterne02_2.mdl",
	"models/slayn/arkaia/arkaia_kitchen_counter01/arkaia_kitchen_counter01.mdl",
	"models/slayn/arkaia/arkaia_kitchen_counter03/arkaia_kitchen_counter03.mdl",
	"models/slayn/arkaia/arkaia_kitchen_fridge02/arkaia_kitchen_fridge02.mdl",
	"models/slayn/arkaia/arkaia_kitchen_fryer/arkaia_kitchen_fryer.mdl",
	"models/slayn/arkaia/arkaia_kitchen_pot_holder01/arkaia_kitchen_pot_holder01.mdl",
	"models/slayn/arkaia/arkaia_kitchen_shelf01/arkaia_kitchen_shelf01.mdl",
	"models/slayn/arkaia/arkaia_kitchen_sink/arkaia_kitchen_sink.mdl",
	"models/slayn/arkaia/arkaia_kitchen_sink01/arkaia_kitchen_sink01.mdl",
	"models/slayn/arkaia/arkaia_kitchen_stove01/arkaia_kitchen_stove01.mdl",
	"models/slayn/arkaia/arkaia_kitchen_table_01/arkaia_kitchen_table_01.mdl",
	"models/slayn/arkaia/arkaia_kitchen_vent1/arkaia_kitchen_vent1.mdl",
	"models/slayn/arkaia/arkaia_kr_trophy/arkaia_kr_trophy.mdl",
	"models/slayn/arkaia/arkaia_ladder_128/arkaia_ladder_128.mdl",
	"models/slayn/arkaia/arkaia_ladder_64/arkaia_ladder_64.mdl",
	"models/slayn/arkaia/arkaia_ladderwood/arkaia_ladderwood.mdl",
	"models/slayn/arkaia/arkaia_lantern_03/arkaia_lantern_03.mdl",
	"models/slayn/arkaia/arkaia_lantern_03_2/arkaia_lantern_03_2.mdl",
	"models/slayn/arkaia/arkaia_largebush04/arkaia_largebush04.mdl",
	"models/slayn/arkaia/arkaia_library_bookshelves2/arkaia_library_bookshelves2.mdl",
	"models/slayn/arkaia/arkaia_light_shop2/arkaia_light_shop2.mdl",
	"models/slayn/arkaia/arkaia_lights_streetlight01_on/arkaia_lights_streetlight01_on.mdl",
	"models/slayn/arkaia/arkaia_log_bench2/arkaia_log_bench2.mdl",
	"models/slayn/arkaia/arkaia_maritime_bench_01/arkaia_maritime_bench_01.mdl",
	"models/slayn/arkaia/arkaia_marketplace_awning_01/arkaia_marketplace_awning_01.mdl",
	"models/slayn/arkaia/arkaia_mcf_champi1/arkaia_mcf_champi1.mdl",
	"models/slayn/arkaia/arkaia_mcf_pierre2/arkaia_mcf_pierre2.mdl",
	"models/slayn/arkaia/arkaia_medical_ivstand/arkaia_medical_ivstand.mdl",
	"models/slayn/arkaia/arkaia_medieval_stairs004/arkaia_medieval_stairs004.mdl",
	"models/slayn/arkaia/arkaia_mining_shack001a/arkaia_mining_shack001a.mdl",
	"models/slayn/arkaia/arkaia_mirror_frame_01_wd_ph/arkaia_mirror_frame_01_wd_ph.mdl",
	"models/slayn/arkaia/arkaia_mirror_frame_01_wd_ph_2/arkaia_mirror_frame_01_wd_ph_2.mdl",
	"models/slayn/arkaia/arkaia_prop_table1_kiri/arkaia_prop_table1_kiri.mdl",
	"models/slayn/arkaia/arkaia_modelshop_op1/arkaia_modelshop_op1.mdl",
	"models/slayn/arkaia/arkaia_modelshop_op1_2/arkaia_modelshop_op1_2.mdl",
	"models/slayn/arkaia/arkaia_modelshop_op2/arkaia_modelshop_op2.mdl",
	"models/slayn/arkaia/arkaia_modelshop_op2_2/arkaia_modelshop_op2_2.mdl",
	"models/slayn/arkaia/arkaia_modelshop_op3/arkaia_modelshop_op3.mdl",
	"models/slayn/arkaia/arkaia_modelshop_op3_2/arkaia_modelshop_op3_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_bench/arkaia_naruto_bench.mdl",
	"models/slayn/arkaia/arkaia_naruto_bench_2/arkaia_naruto_bench_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_fence1/arkaia_naruto_fence1.mdl",
	"models/slayn/arkaia/arkaia_naruto_fence1_2/arkaia_naruto_fence1_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_fenetre/arkaia_naruto_fenetre.mdl",
	"models/slayn/arkaia/arkaia_naruto_fenetre3/arkaia_naruto_fenetre3.mdl",
	"models/slayn/arkaia/arkaia_naruto_fenetre3_2/arkaia_naruto_fenetre3_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_fenetre_2/arkaia_naruto_fenetre_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_tree2/arkaia_naruto_tree2.mdl",
	"models/slayn/arkaia/arkaia_naruto_tree2_2/arkaia_naruto_tree2_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_wooden_junk1/arkaia_naruto_wooden_junk1.mdl",
	"models/slayn/arkaia/arkaia_naruto_wooden_junk1_2/arkaia_naruto_wooden_junk1_2.mdl",
	"models/slayn/arkaia/arkaia_paint1/arkaia_paint1.mdl",
	"models/slayn/arkaia/arkaia_paint12/arkaia_paint12.mdl",
	"models/slayn/arkaia/arkaia_paint12_2/arkaia_paint12_2.mdl",
	"models/slayn/arkaia/arkaia_paint13/arkaia_paint13.mdl",
	"models/slayn/arkaia/arkaia_paint13_2/arkaia_paint13_2.mdl",
	"models/slayn/arkaia/arkaia_paint14/arkaia_paint14.mdl",
	"models/slayn/arkaia/arkaia_paint14_2/arkaia_paint14_2.mdl",
	"models/slayn/arkaia/arkaia_paint15/arkaia_paint15.mdl",
	"models/slayn/arkaia/arkaia_paint15_2/arkaia_paint15_2.mdl",
	"models/slayn/arkaia/arkaia_paint1_2/arkaia_paint1_2.mdl",
	"models/slayn/arkaia/arkaia_paint2/arkaia_paint2.mdl",
	"models/slayn/arkaia/arkaia_paint2_2/arkaia_paint2_2.mdl",
	"models/slayn/arkaia/arkaia_paint3/arkaia_paint3.mdl",
	"models/slayn/arkaia/arkaia_paint3_2/arkaia_paint3_2.mdl",
	"models/slayn/arkaia/arkaia_paint4/arkaia_paint4.mdl",
	"models/slayn/arkaia/arkaia_paint4_2/arkaia_paint4_2.mdl",
	"models/slayn/arkaia/arkaia_paint5/arkaia_paint5.mdl",
	"models/slayn/arkaia/arkaia_paint5_2/arkaia_paint5_2.mdl",
	"models/slayn/arkaia/arkaia_paint6/arkaia_paint6.mdl",
	"models/slayn/arkaia/arkaia_paint6_2/arkaia_paint6_2.mdl",
	"models/slayn/arkaia/arkaia_painting_two/arkaia_painting_two.mdl",
	"models/slayn/arkaia/arkaia_painting_two_2/arkaia_painting_two_2.mdl",
	"models/slayn/arkaia/arkaia_palais_banderole_1/arkaia_palais_banderole_1.mdl",
	"models/slayn/arkaia/arkaia_palais_banderole_1_2/arkaia_palais_banderole_1_2.mdl",
	"models/slayn/arkaia/arkaia_palais_banderole_2/arkaia_palais_banderole_2.mdl",
	"models/slayn/arkaia/arkaia_palais_banderole_2_2/arkaia_palais_banderole_2_2.mdl",
	"models/slayn/arkaia/arkaia_palais_banderole_3/arkaia_palais_banderole_3.mdl",
	"models/slayn/arkaia/arkaia_palais_banderole_3_2/arkaia_palais_banderole_3_2.mdl",
	"models/slayn/arkaia/arkaia_palais_banderole_4/arkaia_palais_banderole_4.mdl",
	"models/slayn/arkaia/arkaia_palais_banderole_4_2/arkaia_palais_banderole_4_2.mdl",
	"models/slayn/arkaia/arkaia_palais_bureau_hokage/arkaia_palais_bureau_hokage.mdl",
	"models/slayn/arkaia/arkaia_palais_bureau_hokage_2/arkaia_palais_bureau_hokage_2.mdl",
	"models/slayn/arkaia/arkaia_palais_chaise_2/arkaia_palais_chaise_2.mdl",
	"models/slayn/arkaia/arkaia_palais_chaise_2_2/arkaia_palais_chaise_2_2.mdl",
	"models/slayn/arkaia/arkaia_palais_chaise_hokage/arkaia_palais_chaise_hokage.mdl",
	"models/slayn/arkaia/arkaia_palais_chaise_hokage_2/arkaia_palais_chaise_hokage_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail3/arkaia_palais_detail3.mdl",
	"models/slayn/arkaia/arkaia_palais_detail3_2/arkaia_palais_detail3_2.mdl",
	"models/slayn/arkaia/arkaia_palais_frame_door/arkaia_palais_frame_door.mdl",
	"models/slayn/arkaia/arkaia_palais_frame_door_2/arkaia_palais_frame_door_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail13_0/arkaia_palais_int_detail13_0.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail13_0_2/arkaia_palais_int_detail13_0_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail13_1/arkaia_palais_int_detail13_1.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail13_1_2/arkaia_palais_int_detail13_1_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail13_2/arkaia_palais_int_detail13_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail13_2_2/arkaia_palais_int_detail13_2_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail13_3/arkaia_palais_int_detail13_3.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail13_3_2/arkaia_palais_int_detail13_3_2.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_1_d/arkaia_palais_porte_1_d.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_1_d_2/arkaia_palais_porte_1_d_2.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_1_g/arkaia_palais_porte_1_g.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_1_g_2/arkaia_palais_porte_1_g_2.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_2_d/arkaia_palais_porte_2_d.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_2_d_2/arkaia_palais_porte_2_d_2.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_2_g/arkaia_palais_porte_2_g.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_2_g_2/arkaia_palais_porte_2_g_2.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_principale_d/arkaia_palais_porte_principale_d.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_principale_d_2/arkaia_palais_porte_principale_d_2.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_principale_g/arkaia_palais_porte_principale_g.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_principale_g_2/arkaia_palais_porte_principale_g_2.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_secondaire_d/arkaia_palais_porte_secondaire_d.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_secondaire_d_2/arkaia_palais_porte_secondaire_d_2.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_secondaire_g/arkaia_palais_porte_secondaire_g.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_secondaire_g_2/arkaia_palais_porte_secondaire_g_2.mdl",
	"models/slayn/arkaia/arkaia_palais_prison_grille/arkaia_palais_prison_grille.mdl",
	"models/slayn/arkaia/arkaia_palais_prison_grille_2/arkaia_palais_prison_grille_2.mdl",
	"models/slayn/arkaia/arkaia_pallet001/arkaia_pallet001.mdl",
	"models/slayn/arkaia/arkaia_partition_001/arkaia_partition_001.mdl",
	"models/slayn/arkaia/arkaia_pd_desk/arkaia_pd_desk.mdl",
	"models/slayn/arkaia/arkaia_pg_shoji/arkaia_pg_shoji.mdl",
	"models/slayn/arkaia/arkaia_pillar_wood_13/arkaia_pillar_wood_13.mdl",
	"models/slayn/arkaia/arkaia_pillar_wood_13_2/arkaia_pillar_wood_13_2.mdl",
	"models/slayn/arkaia/arkaia_pipe_curve_scale/arkaia_pipe_curve_scale.mdl",
	"models/slayn/arkaia/arkaia_plates_harbor2/arkaia_plates_harbor2.mdl",
	"models/slayn/arkaia/arkaia_porte_bureau_ext_palais_kiri/arkaia_porte_bureau_ext_palais_kiri.mdl",
	"models/slayn/arkaia/arkaia_porte_bureau_ext_palais_kiri_2/arkaia_porte_bureau_ext_palais_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_porte_bureau_int_palais_kiri/arkaia_porte_bureau_int_palais_kiri.mdl",
	"models/slayn/arkaia/arkaia_porte_bureau_int_palais_kiri_2/arkaia_porte_bureau_int_palais_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_porte_droite_academie_kiri/arkaia_porte_droite_academie_kiri.mdl",
	"models/slayn/arkaia/arkaia_porte_droite_academie_kiri_2/arkaia_porte_droite_academie_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_porte_gauche_academie_kiri/arkaia_porte_gauche_academie_kiri.mdl",
	"models/slayn/arkaia/arkaia_porte_gauche_academie_kiri_2/arkaia_porte_gauche_academie_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prison_bleachers01/arkaia_prison_bleachers01.mdl",
	"models/slayn/arkaia/arkaia_prop_armoire_kiri/arkaia_prop_armoire_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_armoire_kiri_2/arkaia_prop_armoire_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_armoirefull_kiri/arkaia_prop_armoirefull_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_armoirefull_kiri_2/arkaia_prop_armoirefull_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_biblio_kiri/arkaia_prop_biblio_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_biblio_kiri_2/arkaia_prop_biblio_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_bibliofull_kiri/arkaia_prop_bibliofull_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_bibliofull_kiri_2/arkaia_prop_bibliofull_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_casier1_kiri/arkaia_prop_casier1_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_casier1_kiri_2/arkaia_prop_casier1_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_casier2_kiri/arkaia_prop_casier2_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_casier2_kiri_2/arkaia_prop_casier2_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_casier3_kiri/arkaia_prop_casier3_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_casier3_kiri_2/arkaia_prop_casier3_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_casier4_kiri/arkaia_prop_casier4_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_casier4_kiri_2/arkaia_prop_casier4_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_casier5_kiri/arkaia_prop_casier5_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_casier5_kiri_2/arkaia_prop_casier5_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_casier6_kiri/arkaia_prop_casier6_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_casier6_kiri_2/arkaia_prop_casier6_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_casier7_kiri/arkaia_prop_casier7_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_casier7_kiri_2/arkaia_prop_casier7_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_table1_kiri/arkaia_prop_table1_kiri.mdl",
	"models/slayn/arkaia/arkaia_prop_table1_kiri_2/arkaia_prop_table1_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prop_table2_kiri_fix/arkaia_prop_table2_kiri_fix.mdl",
	"models/slayn/arkaia/arkaia_prop_table2_kiri_fix_2/arkaia_prop_table2_kiri_fix_2.mdl",
	"models/slayn/arkaia/arkaia_rock004/arkaia_rock004.mdl",
	"models/slayn/arkaia/arkaia_rock1_medium/arkaia_rock1_medium.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_corner/arkaia_rooftiles01_corner.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_corner_b/arkaia_rooftiles01_corner_b.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_corner_underside/arkaia_rooftiles01_corner_underside.mdl",
	"models/slayn/arkaia/arkaia_round_carpet/arkaia_round_carpet.mdl",
	"models/slayn/arkaia/arkaia_round_carpet_2/arkaia_round_carpet_2.mdl",
	"models/slayn/arkaia/arkaia_rusted_fence_a/arkaia_rusted_fence_a.mdl",
	"models/slayn/arkaia/arkaia_rusted_fence_b/arkaia_rusted_fence_b.mdl",
	"models/slayn/arkaia/arkaia_samurai_armor/arkaia_samurai_armor.mdl",
	"models/slayn/arkaia/arkaia_samurai_armor_2/arkaia_samurai_armor_2.mdl",
	"models/slayn/arkaia/arkaia_shelf_01/arkaia_shelf_01.mdl",
	"models/slayn/arkaia/arkaia_shop/arkaia_shop.mdl",
	"models/slayn/arkaia/arkaia_shop_2/arkaia_shop_2.mdl",
	"models/slayn/arkaia/arkaia_shop_i/arkaia_shop_i.mdl",
	"models/slayn/arkaia/arkaia_shop_iii/arkaia_shop_iii.mdl",
	"models/slayn/arkaia/arkaia_sm_a_002_shelf_01a/arkaia_sm_a_002_shelf_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_002_shelf_01a_2/arkaia_sm_a_002_shelf_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_002_shelf_01b/arkaia_sm_a_002_shelf_01b.mdl",
	"models/slayn/arkaia/arkaia_sm_a_002_shelf_01b_2/arkaia_sm_a_002_shelf_01b_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_002_sign_02a/arkaia_sm_a_002_sign_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_002_sign_02a_2/arkaia_sm_a_002_sign_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_flagnobori_05a/arkaia_sm_a_003_flagnobori_05a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_signboard_06c/arkaia_sm_a_003_signboard_06c.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_signboard_06c_2/arkaia_sm_a_003_signboard_06c_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_stalludon_01a/arkaia_sm_a_003_stalludon_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_theatersign_01a/arkaia_sm_a_003_theatersign_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_theatersign_01a_2/arkaia_sm_a_003_theatersign_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_theatersign_01a_3/arkaia_sm_a_003_theatersign_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorshoji_02a/arkaia_sm_a_004_doorshoji_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_scroll_01a/arkaia_sm_a_004_scroll_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_scroll_01a_2/arkaia_sm_a_004_scroll_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_table_01a/arkaia_sm_a_004_table_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_table_01a_2/arkaia_sm_a_004_table_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_008_kitchenrange_01a/arkaia_sm_a_008_kitchenrange_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_008_kitchenrange_01a_2/arkaia_sm_a_008_kitchenrange_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_010_bucket_01a/arkaia_sm_b_010_bucket_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_010_bucket_01a_2/arkaia_sm_b_010_bucket_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_010_bush_01a/arkaia_sm_b_010_bush_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_010_bush_01a_2/arkaia_sm_b_010_bush_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_010_bush_02a/arkaia_sm_b_010_bush_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_010_bush_02a_2/arkaia_sm_b_010_bush_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_010_bush_02a_x2/arkaia_sm_b_010_bush_02a_x2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_010_bush_02a_x2_2/arkaia_sm_b_010_bush_02a_x2_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_010_tableware_01a/arkaia_sm_b_010_tableware_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_010_tableware_01a_2/arkaia_sm_b_010_tableware_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_door_01a/arkaia_sm_b_011_door_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_medicalbed_01a/arkaia_sm_b_011_medicalbed_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_medicalbed_01a_2/arkaia_sm_b_011_medicalbed_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bed_02a/arkaia_sm_b_012_bed_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bookshelf_01a/arkaia_sm_b_012_bookshelf_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bookshelf_01a_2/arkaia_sm_b_012_bookshelf_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bookshelf_02a/arkaia_sm_b_012_bookshelf_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_cleaningtools_01a/arkaia_sm_b_012_cleaningtools_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_desk_01a/arkaia_sm_b_012_desk_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_desk_01a_2/arkaia_sm_b_012_desk_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_dresser_01a/arkaia_sm_b_012_dresser_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_dresser_01a_2/arkaia_sm_b_012_dresser_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_pot_01a/arkaia_sm_b_012_pot_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_pot_01a_2/arkaia_sm_b_012_pot_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_pot_01a_3/arkaia_sm_b_012_pot_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_scroll_01a/arkaia_sm_b_012_scroll_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_scroll_01a_2/arkaia_sm_b_012_scroll_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_013_chadansu_01a/arkaia_sm_b_013_chadansu_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_013_chadansu_01a_2/arkaia_sm_b_013_chadansu_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_013_gendoor_01a/arkaia_sm_b_013_gendoor_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_013_gendoor_01a_2/arkaia_sm_b_013_gendoor_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_013_whitepine_01a/arkaia_sm_b_013_whitepine_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_013_whitepine_01a_2/arkaia_sm_b_013_whitepine_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_bookshelf_01a/arkaia_sm_cmn_int_bookshelf_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_bookshelf_01a_2/arkaia_sm_cmn_int_bookshelf_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_bookshelf_01a_3/arkaia_sm_cmn_int_bookshelf_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_shelf_01a/arkaia_sm_cmn_int_shelf_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_shelf_01a_2/arkaia_sm_cmn_int_shelf_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_shelf_01a_3/arkaia_sm_cmn_int_shelf_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_table_02a/arkaia_sm_cmn_int_table_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_table_02a_2/arkaia_sm_cmn_int_table_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01a/arkaia_sm_cmn_int_tablewarekit_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01a_2/arkaia_sm_cmn_int_tablewarekit_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01a_3/arkaia_sm_cmn_int_tablewarekit_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01d/arkaia_sm_cmn_int_tablewarekit_01d.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01d_2/arkaia_sm_cmn_int_tablewarekit_01d_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_teashelf_01a/arkaia_sm_cmn_int_teashelf_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_teashelf_01a_2/arkaia_sm_cmn_int_teashelf_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_mount_bush_01a/arkaia_sm_cmn_mount_bush_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_mount_bush_01a_2/arkaia_sm_cmn_mount_bush_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_actioncrate140_01a2/arkaia_sm_cmn_obj_actioncrate140_01a2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_actionslidecrate_01a/arkaia_sm_cmn_obj_actionslidecrate_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_actionslidecrate_01a_2/arkaia_sm_cmn_obj_actionslidecrate_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_actionwood_01a/arkaia_sm_cmn_obj_actionwood_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_actionwood_01a_2/arkaia_sm_cmn_obj_actionwood_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_bench_01a/arkaia_sm_cmn_obj_bench_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_bench_02a/arkaia_sm_cmn_obj_bench_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_bench_02a_2/arkaia_sm_cmn_obj_bench_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_cartdelivery_01a/arkaia_sm_cmn_obj_cartdelivery_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_cartflower_01a/arkaia_sm_cmn_obj_cartflower_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_cartflower_01a_2/arkaia_sm_cmn_obj_cartflower_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_ladder_01a/arkaia_sm_cmn_obj_ladder_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_ladder_01a_2/arkaia_sm_cmn_obj_ladder_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_noren_02b/arkaia_sm_cmn_obj_noren_02b.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_noren_02b_2/arkaia_sm_cmn_obj_noren_02b_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_plantpot_03a/arkaia_sm_cmn_obj_plantpot_03a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_plantpot_03a_2/arkaia_sm_cmn_obj_plantpot_03a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsign_02a/arkaia_sm_cmn_obj_shopsign_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsign_04b/arkaia_sm_cmn_obj_shopsign_04b.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsign_05a/arkaia_sm_cmn_obj_shopsign_05a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsign_05a_2/arkaia_sm_cmn_obj_shopsign_05a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsignboard_01b/arkaia_sm_cmn_obj_shopsignboard_01b.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsignboard_01c/arkaia_sm_cmn_obj_shopsignboard_01c.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsignboard_01c_2/arkaia_sm_cmn_obj_shopsignboard_01c_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsignboard_03b/arkaia_sm_cmn_obj_shopsignboard_03b.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsignboard_03b_2/arkaia_sm_cmn_obj_shopsignboard_03b_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_woodencart_01b/arkaia_sm_cmn_obj_woodencart_01b.mdl",
	"models/slayn/arkaia/arkaia_sm_g_401_lantern_01a/arkaia_sm_g_401_lantern_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_g_403_fardryingricepack_01a/arkaia_sm_g_403_fardryingricepack_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_g_403_fardryingricepack_01a_2/arkaia_sm_g_403_fardryingricepack_01a_2.mdl",
	"models/slayn/arkaia/arkaia_smoke_pipe/arkaia_smoke_pipe.mdl",
	"models/slayn/arkaia/arkaia_stairs_bb01/arkaia_stairs_bb01.mdl",
	"models/slayn/arkaia/arkaia_stand1/arkaia_stand1.mdl",
	"models/slayn/arkaia/arkaia_stand1_2/arkaia_stand1_2.mdl",
	"models/slayn/arkaia/arkaia_standalone_stairs_64x192b/arkaia_standalone_stairs_64x192b.mdl",
	"models/slayn/arkaia/arkaia_statue_base01/arkaia_statue_base01.mdl",
	"models/slayn/arkaia/arkaia_statue_i/arkaia_statue_i.mdl",
	"models/slayn/arkaia/arkaia_stick_torch/arkaia_stick_torch.mdl",
	"models/slayn/arkaia/arkaia_street_lamp01/arkaia_street_lamp01.mdl",
	"models/slayn/arkaia/arkaia_sy_plywoodcrate_tarp/arkaia_sy_plywoodcrate_tarp.mdl",
	"models/slayn/arkaia/arkaia_table_japan01/arkaia_table_japan01.mdl",
	"models/slayn/arkaia/arkaia_table_japan01_2/arkaia_table_japan01_2.mdl",
	"models/slayn/arkaia/arkaia_tabledesk_big/arkaia_tabledesk_big.mdl",
	"models/slayn/arkaia/arkaia_temple_2/arkaia_temple_2.mdl",
	"models/slayn/arkaia/arkaia_temple_6/arkaia_temple_6.mdl",
	"models/slayn/arkaia/arkaia_templelantern01_sg/arkaia_templelantern01_sg.mdl",
	"models/slayn/arkaia/arkaia_templelantern_2/arkaia_templelantern_2.mdl",
	"models/slayn/arkaia/arkaia_torchlight01/arkaia_torchlight01.mdl",
	"models/slayn/arkaia/arkaia_torchlight01_2/arkaia_torchlight01_2.mdl",
	"models/slayn/arkaia/arkaia_training_doll_ii/arkaia_training_doll_ii.mdl",
	"models/slayn/arkaia/arkaia_trainstation_clock001/arkaia_trainstation_clock001.mdl",
	"models/slayn/arkaia/arkaia_tribunal_detail_ark_pr_5/arkaia_tribunal_detail_ark_pr_5.mdl",
	"models/slayn/arkaia/arkaia_tunnel_truss03c/arkaia_tunnel_truss03c.mdl",
	"models/slayn/arkaia/arkaia_vent001/arkaia_vent001.mdl",
	"models/slayn/arkaia/arkaia_wall_candelabra_02/arkaia_wall_candelabra_02.mdl",
	"models/slayn/arkaia/arkaia_water_barrel_cluster/arkaia_water_barrel_cluster.mdl",
	"models/slayn/arkaia/arkaia_waterprison/arkaia_waterprison.mdl",
	"models/slayn/arkaia/arkaia_well_1/arkaia_well_1.mdl",
	"models/slayn/arkaia/arkaia_wine_barrel01/arkaia_wine_barrel01.mdl",
	"models/slayn/arkaia/arkaia_wood_crate_01/arkaia_wood_crate_01.mdl",
	"models/slayn/arkaia/arkaia_wood_framing001b/arkaia_wood_framing001b.mdl",
	"models/slayn/arkaia/arkaia_wood_pile/arkaia_wood_pile.mdl",
	"models/slayn/arkaia/arkaia_wood_pile_short/arkaia_wood_pile_short.mdl",
	"models/slayn/arkaia/arkaia_wood_platform1/arkaia_wood_platform1.mdl",
	"models/slayn/arkaia/arkaia_wood_table/arkaia_wood_table.mdl",
	"models/slayn/arkaia/arkaia_wooddisplay_001/arkaia_wooddisplay_001.mdl",
	"models/slayn/arkaia/arkaia_wooden_box_iv/arkaia_wooden_box_iv.mdl",
	"models/slayn/arkaia/arkaia_wooden_stairs_136x96/arkaia_wooden_stairs_136x96.mdl",
	"models/slayn/arkaia/arkaia_wooden_stairs_32x128/arkaia_wooden_stairs_32x128.mdl",
	"models/slayn/arkaia/arkaia_x_2/arkaia_x_2.mdl",
	"models/slayn/arkaia/arkaia_x_6/arkaia_x_6.mdl",
	"models/wildwest2/mines/props/junkpile_01.mdl",
	"models/wildwest2/mines/props/minecart_top_01.mdl",
	"models/wildwest2/mines/props/rockpile_01.mdl",
	"models/wildwest2/mines/structures/ground_pile_01.mdl",
	"models/wildwest2/mines/structures/ground_pile_02.mdl",
	"models/wildwest2/mines/structures/ladder_01.mdl",
	"models/wildwest2/mines/structures/ore_chute_rock_01.mdl",
	"models/wildwest2/mines/structures/ore_chute_wood_01.mdl",
	"models/wildwest2/mines/structures/rock_large_01.mdl",
	"models/wildwest2/mines/structures/rock_large_02.mdl",
	"models/wildwest2/mines/structures/rockwall_128x128_01.mdl",
	"models/wildwest2/mines/structures/rockwall_128x128_02.mdl",
	"models/wildwest2/mines/structures/rockwall_ceiling_02.mdl",
	"models/wildwest2/mines/structures/rockwall_pillar_128_01.mdl",
	"models/wildwest2/mines/structures/shaft_ladder_platform_01.mdl",
	"models/wildwest2/mines/structures/shaft_ladder_platform_02.mdl",
	"models/wildwest2/mines/structures/shaft_support_01.mdl",
	"models/wildwest2/mines/structures/shaft_support_02.mdl",
	"models/wildwest2/mines/structures/shaft_support_planks_01.mdl",
	"models/wildwest2/mines/structures/shaft_support_planks_02.mdl",
	"models/wildwest2/mines/structures/shaft_support_planks_03.mdl",
	"models/wildwest2/mines/structures/shaft_support_planks_04.mdl",
	"models/wildwest2/mines/structures/shaft_support_planks_05.mdl",
	"models/wildwest2/mines/structures/shaft_support_planks_06.mdl",
	"models/wildwest2/mines/structures/shaft_support_planks_08.mdl",
}

local arkaia_deco2_structures = {
	"models/arkaia/slayn/467/mirror_arena.mdl",
	"models/arkaia/slayn/467/spike_floor.mdl",
	"models/arkaia/slayn/491/ball.mdl",
	"models/arkaia/slayn/senju/log_arch.mdl",
	"models/fire_model/arkaia/autre/taki_gate/fire_gate_taki.mdl",
	"models/slayn/arkaia/arkaia_2hu_stairs_35/arkaia_2hu_stairs_35.mdl",
	"models/slayn/arkaia/arkaia_academie_parkour_custom_02/arkaia_academie_parkour_custom_02.mdl",
	"models/slayn/arkaia/arkaia_arch_prop_dojo/arkaia_arch_prop_dojo.mdl",
	"models/slayn/arkaia/arkaia_ark_k_kiri_big_gate03/arkaia_ark_k_kiri_big_gate03.mdl",
	"models/slayn/arkaia/arkaia_ark_k_kiri_deco_log/arkaia_ark_k_kiri_deco_log.mdl",
	"models/slayn/arkaia/arkaia_ark_k_kiri_deco_smalltent/arkaia_ark_k_kiri_deco_smalltent.mdl",
	"models/slayn/arkaia/arkaia_ark_k_kiri_house05bis/arkaia_ark_k_kiri_house05bis.mdl",
	"models/slayn/arkaia/arkaia_ark_k_kiri_house06/arkaia_ark_k_kiri_house06.mdl",
	"models/slayn/arkaia/arkaia_ark_k_kiri_house07bis/arkaia_ark_k_kiri_house07bis.mdl",
	"models/slayn/arkaia/arkaia_ark_k_kiri_house08/arkaia_ark_k_kiri_house08.mdl",
	"models/slayn/arkaia/arkaia_ark_k_kiri_house09/arkaia_ark_k_kiri_house09.mdl",
	"models/slayn/arkaia/arkaia_ark_k_kiri_house_miam01/arkaia_ark_k_kiri_house_miam01.mdl",
	"models/slayn/arkaia/arkaia_ark_k_kiri_house_parchemin/arkaia_ark_k_kiri_house_parchemin.mdl",
	"models/slayn/arkaia/arkaia_ark_k_kiri_minigrue/arkaia_ark_k_kiri_minigrue.mdl",
	"models/slayn/arkaia/arkaia_ark_n_detail_props010/arkaia_ark_n_detail_props010.mdl",
	"models/slayn/arkaia/arkaia_ark_n_detail_props011/arkaia_ark_n_detail_props011.mdl",
	"models/slayn/arkaia/arkaia_ark_n_detail_props012/arkaia_ark_n_detail_props012.mdl",
	"models/slayn/arkaia/arkaia_ark_n_detail_props013/arkaia_ark_n_detail_props013.mdl",
	"models/slayn/arkaia/arkaia_ark_n_detail_props339/arkaia_ark_n_detail_props339.mdl",
	"models/slayn/arkaia/arkaia_ark_n_detail_props340/arkaia_ark_n_detail_props340.mdl",
	"models/slayn/arkaia/arkaia_ark_n_detail_props352/arkaia_ark_n_detail_props352.mdl",
	"models/slayn/arkaia/arkaia_ark_n_detail_props362/arkaia_ark_n_detail_props362.mdl",
	"models/slayn/arkaia/arkaia_bambootree02_sg/arkaia_bambootree02_sg.mdl",
	"models/slayn/arkaia/arkaia_batdeco1_kiri/arkaia_batdeco1_kiri.mdl",
	"models/slayn/arkaia/arkaia_batdeco1_kiri_2/arkaia_batdeco1_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_batdeco2_kiri/arkaia_batdeco2_kiri.mdl",
	"models/slayn/arkaia/arkaia_batdeco2_kiri_2/arkaia_batdeco2_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_batdeco3_kiri/arkaia_batdeco3_kiri.mdl",
	"models/slayn/arkaia/arkaia_batdeco3_kiri_2/arkaia_batdeco3_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_bibliotheque/arkaia_bibliotheque.mdl",
	"models/slayn/arkaia/arkaia_bibliotheque_2/arkaia_bibliotheque_2.mdl",
	"models/slayn/arkaia/arkaia_big_boat_stun/arkaia_big_boat_stun.mdl",
	"models/slayn/arkaia/arkaia_bigformation_02/arkaia_bigformation_02.mdl",
	"models/slayn/arkaia/arkaia_bigformation_03/arkaia_bigformation_03.mdl",
	"models/slayn/arkaia/arkaia_bigformation_03_2/arkaia_bigformation_03_2.mdl",
	"models/slayn/arkaia/arkaia_bone_skull_krayt/arkaia_bone_skull_krayt.mdl",
	"models/slayn/arkaia/arkaia_bone_skull_krayt_2/arkaia_bone_skull_krayt_2.mdl",
	"models/slayn/arkaia/arkaia_bridge_pier/arkaia_bridge_pier.mdl",
	"models/slayn/arkaia/arkaia_bridge_support2/arkaia_bridge_support2.mdl",
	"models/slayn/arkaia/arkaia_bridge_support2_2/arkaia_bridge_support2_2.mdl",
	"models/slayn/arkaia/arkaia_building_detail01/arkaia_building_detail01.mdl",
	"models/slayn/arkaia/arkaia_building_detail01_2/arkaia_building_detail01_2.mdl",
	"models/slayn/arkaia/arkaia_building_detail31/arkaia_building_detail31.mdl",
	"models/slayn/arkaia/arkaia_building_detail31_2/arkaia_building_detail31_2.mdl",
	"models/slayn/arkaia/arkaia_building_detail36/arkaia_building_detail36.mdl",
	"models/slayn/arkaia/arkaia_building_detail36_2/arkaia_building_detail36_2.mdl",
	"models/slayn/arkaia/arkaia_building_wood04/arkaia_building_wood04.mdl",
	"models/slayn/arkaia/arkaia_building_wood06/arkaia_building_wood06.mdl",
	"models/slayn/arkaia/arkaia_bush001/arkaia_bush001.mdl",
	"models/slayn/arkaia/arkaia_bush001_fix/arkaia_bush001_fix.mdl",
	"models/slayn/arkaia/arkaia_bush001_fix_2/arkaia_bush001_fix_2.mdl",
	"models/slayn/arkaia/arkaia_bush002/arkaia_bush002.mdl",
	"models/slayn/arkaia/arkaia_bush004/arkaia_bush004.mdl",
	"models/slayn/arkaia/arkaia_bush004_fix/arkaia_bush004_fix.mdl",
	"models/slayn/arkaia/arkaia_bush004_fix_2/arkaia_bush004_fix_2.mdl",
	"models/slayn/arkaia/arkaia_castle_chandelier_001/arkaia_castle_chandelier_001.mdl",
	"models/slayn/arkaia/arkaia_castle_talldoor_001/arkaia_castle_talldoor_001.mdl",
	"models/slayn/arkaia/arkaia_cherry_tree_large/arkaia_cherry_tree_large.mdl",
	"models/slayn/arkaia/arkaia_cherry_tree_large_2/arkaia_cherry_tree_large_2.mdl",
	"models/slayn/arkaia/arkaia_chimney004/arkaia_chimney004.mdl",
	"models/slayn/arkaia/arkaia_cliff_wall_02/arkaia_cliff_wall_02.mdl",
	"models/slayn/arkaia/arkaia_cliff_wall_02_2/arkaia_cliff_wall_02_2.mdl",
	"models/slayn/arkaia/arkaia_cliff_wall_08_mirrored/arkaia_cliff_wall_08_mirrored.mdl",
	"models/slayn/arkaia/arkaia_courtyard_column01c/arkaia_courtyard_column01c.mdl",
	"models/slayn/arkaia/arkaia_courtyard_column01d/arkaia_courtyard_column01d.mdl",
	"models/slayn/arkaia/arkaia_detail01_hospital/arkaia_detail01_hospital.mdl",
	"models/slayn/arkaia/arkaia_detail01_hospital_2/arkaia_detail01_hospital_2.mdl",
	"models/slayn/arkaia/arkaia_detail03_academy/arkaia_detail03_academy.mdl",
	"models/slayn/arkaia/arkaia_detail03_academy_2/arkaia_detail03_academy_2.mdl",
	"models/slayn/arkaia/arkaia_detail_0/arkaia_detail_0.mdl",
	"models/slayn/arkaia/arkaia_detail_0_14/arkaia_detail_0_14.mdl",
	"models/slayn/arkaia/arkaia_detail_0_2/arkaia_detail_0_2.mdl",
	"models/slayn/arkaia/arkaia_detail_0_7/arkaia_detail_0_7.mdl",
	"models/slayn/arkaia/arkaia_detail_0_8/arkaia_detail_0_8.mdl",
	"models/slayn/arkaia/arkaia_detail_0_9/arkaia_detail_0_9.mdl",
	"models/slayn/arkaia/arkaia_detail_1/arkaia_detail_1.mdl",
	"models/slayn/arkaia/arkaia_detail_101/arkaia_detail_101.mdl",
	"models/slayn/arkaia/arkaia_detail_102/arkaia_detail_102.mdl",
	"models/slayn/arkaia/arkaia_detail_106/arkaia_detail_106.mdl",
	"models/slayn/arkaia/arkaia_detail_109/arkaia_detail_109.mdl",
	"models/slayn/arkaia/arkaia_detail_110/arkaia_detail_110.mdl",
	"models/slayn/arkaia/arkaia_detail_111/arkaia_detail_111.mdl",
	"models/slayn/arkaia/arkaia_detail_112/arkaia_detail_112.mdl",
	"models/slayn/arkaia/arkaia_detail_115/arkaia_detail_115.mdl",
	"models/slayn/arkaia/arkaia_detail_116/arkaia_detail_116.mdl",
	"models/slayn/arkaia/arkaia_detail_117/arkaia_detail_117.mdl",
	"models/slayn/arkaia/arkaia_detail_119/arkaia_detail_119.mdl",
	"models/slayn/arkaia/arkaia_detail_120/arkaia_detail_120.mdl",
	"models/slayn/arkaia/arkaia_detail_121/arkaia_detail_121.mdl",
	"models/slayn/arkaia/arkaia_detail_123/arkaia_detail_123.mdl",
	"models/slayn/arkaia/arkaia_detail_124/arkaia_detail_124.mdl",
	"models/slayn/arkaia/arkaia_detail_127/arkaia_detail_127.mdl",
	"models/slayn/arkaia/arkaia_detail_128/arkaia_detail_128.mdl",
	"models/slayn/arkaia/arkaia_detail_13/arkaia_detail_13.mdl",
	"models/slayn/arkaia/arkaia_detail_14/arkaia_detail_14.mdl",
	"models/slayn/arkaia/arkaia_detail_140/arkaia_detail_140.mdl",
	"models/slayn/arkaia/arkaia_detail_141/arkaia_detail_141.mdl",
	"models/slayn/arkaia/arkaia_detail_145/arkaia_detail_145.mdl",
	"models/slayn/arkaia/arkaia_detail_147/arkaia_detail_147.mdl",
	"models/slayn/arkaia/arkaia_detail_15/arkaia_detail_15.mdl",
	"models/slayn/arkaia/arkaia_detail_151/arkaia_detail_151.mdl",
	"models/slayn/arkaia/arkaia_detail_152/arkaia_detail_152.mdl",
	"models/slayn/arkaia/arkaia_detail_153/arkaia_detail_153.mdl",
	"models/slayn/arkaia/arkaia_detail_155/arkaia_detail_155.mdl",
	"models/slayn/arkaia/arkaia_detail_158/arkaia_detail_158.mdl",
	"models/slayn/arkaia/arkaia_detail_159/arkaia_detail_159.mdl",
	"models/slayn/arkaia/arkaia_detail_167/arkaia_detail_167.mdl",
	"models/slayn/arkaia/arkaia_detail_169/arkaia_detail_169.mdl",
	"models/slayn/arkaia/arkaia_detail_17/arkaia_detail_17.mdl",
	"models/slayn/arkaia/arkaia_detail_170/arkaia_detail_170.mdl",
	"models/slayn/arkaia/arkaia_detail_171/arkaia_detail_171.mdl",
	"models/slayn/arkaia/arkaia_detail_172/arkaia_detail_172.mdl",
	"models/slayn/arkaia/arkaia_detail_173/arkaia_detail_173.mdl",
	"models/slayn/arkaia/arkaia_detail_174/arkaia_detail_174.mdl",
	"models/slayn/arkaia/arkaia_detail_175/arkaia_detail_175.mdl",
	"models/slayn/arkaia/arkaia_detail_176/arkaia_detail_176.mdl",
	"models/slayn/arkaia/arkaia_detail_177/arkaia_detail_177.mdl",
	"models/slayn/arkaia/arkaia_detail_179/arkaia_detail_179.mdl",
	"models/slayn/arkaia/arkaia_detail_181/arkaia_detail_181.mdl",
	"models/slayn/arkaia/arkaia_detail_182/arkaia_detail_182.mdl",
	"models/slayn/arkaia/arkaia_detail_184/arkaia_detail_184.mdl",
	"models/slayn/arkaia/arkaia_detail_185/arkaia_detail_185.mdl",
	"models/slayn/arkaia/arkaia_detail_195/arkaia_detail_195.mdl",
	"models/slayn/arkaia/arkaia_detail_196/arkaia_detail_196.mdl",
	"models/slayn/arkaia/arkaia_detail_197/arkaia_detail_197.mdl",
	"models/slayn/arkaia/arkaia_detail_198/arkaia_detail_198.mdl",
	"models/slayn/arkaia/arkaia_detail_199/arkaia_detail_199.mdl",
	"models/slayn/arkaia/arkaia_detail_1_3/arkaia_detail_1_3.mdl",
	"models/slayn/arkaia/arkaia_detail_2/arkaia_detail_2.mdl",
	"models/slayn/arkaia/arkaia_detail_20/arkaia_detail_20.mdl",
	"models/slayn/arkaia/arkaia_detail_202/arkaia_detail_202.mdl",
	"models/slayn/arkaia/arkaia_detail_203/arkaia_detail_203.mdl",
	"models/slayn/arkaia/arkaia_detail_206/arkaia_detail_206.mdl",
	"models/slayn/arkaia/arkaia_detail_207/arkaia_detail_207.mdl",
	"models/slayn/arkaia/arkaia_detail_208/arkaia_detail_208.mdl",
	"models/slayn/arkaia/arkaia_detail_209/arkaia_detail_209.mdl",
	"models/slayn/arkaia/arkaia_detail_21/arkaia_detail_21.mdl",
	"models/slayn/arkaia/arkaia_detail_210/arkaia_detail_210.mdl",
	"models/slayn/arkaia/arkaia_detail_211/arkaia_detail_211.mdl",
	"models/slayn/arkaia/arkaia_detail_212/arkaia_detail_212.mdl",
	"models/slayn/arkaia/arkaia_detail_213/arkaia_detail_213.mdl",
	"models/slayn/arkaia/arkaia_detail_214/arkaia_detail_214.mdl",
	"models/slayn/arkaia/arkaia_detail_215/arkaia_detail_215.mdl",
	"models/slayn/arkaia/arkaia_detail_216/arkaia_detail_216.mdl",
	"models/slayn/arkaia/arkaia_detail_217/arkaia_detail_217.mdl",
	"models/slayn/arkaia/arkaia_detail_218/arkaia_detail_218.mdl",
	"models/slayn/arkaia/arkaia_detail_219/arkaia_detail_219.mdl",
	"models/slayn/arkaia/arkaia_detail_220/arkaia_detail_220.mdl",
	"models/slayn/arkaia/arkaia_detail_221/arkaia_detail_221.mdl",
	"models/slayn/arkaia/arkaia_detail_226/arkaia_detail_226.mdl",
	"models/slayn/arkaia/arkaia_detail_229/arkaia_detail_229.mdl",
	"models/slayn/arkaia/arkaia_detail_234/arkaia_detail_234.mdl",
	"models/slayn/arkaia/arkaia_detail_236/arkaia_detail_236.mdl",
	"models/slayn/arkaia/arkaia_detail_237/arkaia_detail_237.mdl",
	"models/slayn/arkaia/arkaia_detail_239/arkaia_detail_239.mdl",
	"models/slayn/arkaia/arkaia_detail_240/arkaia_detail_240.mdl",
	"models/slayn/arkaia/arkaia_detail_244/arkaia_detail_244.mdl",
	"models/slayn/arkaia/arkaia_detail_247/arkaia_detail_247.mdl",
	"models/slayn/arkaia/arkaia_detail_248/arkaia_detail_248.mdl",
	"models/slayn/arkaia/arkaia_detail_249/arkaia_detail_249.mdl",
	"models/slayn/arkaia/arkaia_detail_250/arkaia_detail_250.mdl",
	"models/slayn/arkaia/arkaia_detail_253/arkaia_detail_253.mdl",
	"models/slayn/arkaia/arkaia_detail_254/arkaia_detail_254.mdl",
	"models/slayn/arkaia/arkaia_detail_255/arkaia_detail_255.mdl",
	"models/slayn/arkaia/arkaia_detail_257/arkaia_detail_257.mdl",
	"models/slayn/arkaia/arkaia_detail_258/arkaia_detail_258.mdl",
	"models/slayn/arkaia/arkaia_detail_259/arkaia_detail_259.mdl",
	"models/slayn/arkaia/arkaia_detail_261/arkaia_detail_261.mdl",
	"models/slayn/arkaia/arkaia_detail_262/arkaia_detail_262.mdl",
	"models/slayn/arkaia/arkaia_detail_265/arkaia_detail_265.mdl",
	"models/slayn/arkaia/arkaia_detail_266/arkaia_detail_266.mdl",
	"models/slayn/arkaia/arkaia_detail_29/arkaia_detail_29.mdl",
	"models/slayn/arkaia/arkaia_detail_3/arkaia_detail_3.mdl",
	"models/slayn/arkaia/arkaia_detail_31/arkaia_detail_31.mdl",
	"models/slayn/arkaia/arkaia_detail_32/arkaia_detail_32.mdl",
	"models/slayn/arkaia/arkaia_detail_33/arkaia_detail_33.mdl",
	"models/slayn/arkaia/arkaia_detail_34/arkaia_detail_34.mdl",
	"models/slayn/arkaia/arkaia_detail_35/arkaia_detail_35.mdl",
	"models/slayn/arkaia/arkaia_detail_36/arkaia_detail_36.mdl",
	"models/slayn/arkaia/arkaia_detail_37/arkaia_detail_37.mdl",
	"models/slayn/arkaia/arkaia_detail_38/arkaia_detail_38.mdl",
	"models/slayn/arkaia/arkaia_detail_39/arkaia_detail_39.mdl",
	"models/slayn/arkaia/arkaia_detail_41/arkaia_detail_41.mdl",
	"models/slayn/arkaia/arkaia_detail_43/arkaia_detail_43.mdl",
	"models/slayn/arkaia/arkaia_detail_44/arkaia_detail_44.mdl",
	"models/slayn/arkaia/arkaia_detail_46/arkaia_detail_46.mdl",
	"models/slayn/arkaia/arkaia_detail_47/arkaia_detail_47.mdl",
	"models/slayn/arkaia/arkaia_detail_57/arkaia_detail_57.mdl",
	"models/slayn/arkaia/arkaia_detail_58/arkaia_detail_58.mdl",
	"models/slayn/arkaia/arkaia_detail_59/arkaia_detail_59.mdl",
	"models/slayn/arkaia/arkaia_detail_60/arkaia_detail_60.mdl",
	"models/slayn/arkaia/arkaia_detail_61/arkaia_detail_61.mdl",
	"models/slayn/arkaia/arkaia_detail_64/arkaia_detail_64.mdl",
	"models/slayn/arkaia/arkaia_detail_65/arkaia_detail_65.mdl",
	"models/slayn/arkaia/arkaia_detail_68/arkaia_detail_68.mdl",
	"models/slayn/arkaia/arkaia_detail_69/arkaia_detail_69.mdl",
	"models/slayn/arkaia/arkaia_detail_7/arkaia_detail_7.mdl",
	"models/slayn/arkaia/arkaia_detail_70/arkaia_detail_70.mdl",
	"models/slayn/arkaia/arkaia_detail_71/arkaia_detail_71.mdl",
	"models/slayn/arkaia/arkaia_detail_72/arkaia_detail_72.mdl",
	"models/slayn/arkaia/arkaia_detail_73/arkaia_detail_73.mdl",
	"models/slayn/arkaia/arkaia_detail_74/arkaia_detail_74.mdl",
	"models/slayn/arkaia/arkaia_detail_75/arkaia_detail_75.mdl",
	"models/slayn/arkaia/arkaia_detail_76/arkaia_detail_76.mdl",
	"models/slayn/arkaia/arkaia_detail_77/arkaia_detail_77.mdl",
	"models/slayn/arkaia/arkaia_detail_78/arkaia_detail_78.mdl",
	"models/slayn/arkaia/arkaia_detail_79/arkaia_detail_79.mdl",
	"models/slayn/arkaia/arkaia_detail_80/arkaia_detail_80.mdl",
	"models/slayn/arkaia/arkaia_detail_81/arkaia_detail_81.mdl",
	"models/slayn/arkaia/arkaia_detail_82/arkaia_detail_82.mdl",
	"models/slayn/arkaia/arkaia_detail_83/arkaia_detail_83.mdl",
	"models/slayn/arkaia/arkaia_detail_88/arkaia_detail_88.mdl",
	"models/slayn/arkaia/arkaia_detail_9/arkaia_detail_9.mdl",
	"models/slayn/arkaia/arkaia_detail_91/arkaia_detail_91.mdl",
	"models/slayn/arkaia/arkaia_detail_96/arkaia_detail_96.mdl",
	"models/slayn/arkaia/arkaia_detail_98/arkaia_detail_98.mdl",
	"models/slayn/arkaia/arkaia_detail_99/arkaia_detail_99.mdl",
	"models/slayn/arkaia/arkaia_detail_japan001/arkaia_detail_japan001.mdl",
	"models/slayn/arkaia/arkaia_detail_japan001_2/arkaia_detail_japan001_2.mdl",
	"models/slayn/arkaia/arkaia_detail_japan020/arkaia_detail_japan020.mdl",
	"models/slayn/arkaia/arkaia_detail_japan020_2/arkaia_detail_japan020_2.mdl",
	"models/slayn/arkaia/arkaia_detail_konoha_338/arkaia_detail_konoha_338.mdl",
	"models/slayn/arkaia/arkaia_detail_konoha_338_2/arkaia_detail_konoha_338_2.mdl",
	"models/slayn/arkaia/arkaia_dock01_polecluster01c/arkaia_dock01_polecluster01c.mdl",
	"models/slayn/arkaia/arkaia_dock_bumper01b/arkaia_dock_bumper01b.mdl",
	"models/slayn/arkaia/arkaia_dock_bumper01b_256/arkaia_dock_bumper01b_256.mdl",
	"models/slayn/arkaia/arkaia_escaliers_placecentale/arkaia_escaliers_placecentale.mdl",
	"models/slayn/arkaia/arkaia_escaliers_placecentale_2/arkaia_escaliers_placecentale_2.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_gate/arkaia_estate_uchiha_gate.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_gate_2/arkaia_estate_uchiha_gate_2.mdl",
	"models/slayn/arkaia/arkaia_estate_uzumaki_gate/arkaia_estate_uzumaki_gate.mdl",
	"models/slayn/arkaia/arkaia_estate_uzumaki_gate_2/arkaia_estate_uzumaki_gate_2.mdl",
	"models/slayn/arkaia/arkaia_fence_small_bb05/arkaia_fence_small_bb05.mdl",
	"models/slayn/arkaia/arkaia_ferry_boat/arkaia_ferry_boat.mdl",
	"models/slayn/arkaia/arkaia_fort_wall/arkaia_fort_wall.mdl",
	"models/slayn/arkaia/arkaia_gate_a/arkaia_gate_a.mdl",
	"models/slayn/arkaia/arkaia_gon_boulder01/arkaia_gon_boulder01.mdl",
	"models/slayn/arkaia/arkaia_greek_brazier01/arkaia_greek_brazier01.mdl",
	"models/slayn/arkaia/arkaia_greek_column01_large/arkaia_greek_column01_large.mdl",
	"models/slayn/arkaia/arkaia_hoshigaki_arche/arkaia_hoshigaki_arche.mdl",
	"models/slayn/arkaia/arkaia_hoshigaki_arche_2/arkaia_hoshigaki_arche_2.mdl",
	"models/slayn/arkaia/arkaia_hoshigaki_porte_sous_sol/arkaia_hoshigaki_porte_sous_sol.mdl",
	"models/slayn/arkaia/arkaia_hoshigaki_porte_sous_sol_2/arkaia_hoshigaki_porte_sous_sol_2.mdl",
	"models/slayn/arkaia/arkaia_house3/arkaia_house3.mdl",
	"models/slayn/arkaia/arkaia_hozuki_window_largel/arkaia_hozuki_window_largel.mdl",
	"models/slayn/arkaia/arkaia_hozuki_window_largel_2/arkaia_hozuki_window_largel_2.mdl",
	"models/slayn/arkaia/arkaia_japanese_bridge01/arkaia_japanese_bridge01.mdl",
	"models/slayn/arkaia/arkaia_japanese_pine001b_lg/arkaia_japanese_pine001b_lg.mdl",
	"models/slayn/arkaia/arkaia_jashin_sign_floor/arkaia_jashin_sign_floor.mdl",
	"models/slayn/arkaia/arkaia_kiri_big_gate03/arkaia_kiri_big_gate03.mdl",
	"models/slayn/arkaia/arkaia_kiri_big_gate03_2/arkaia_kiri_big_gate03_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_bridge_arch_02/arkaia_kiri_bridge_arch_02.mdl",
	"models/slayn/arkaia/arkaia_kiri_bridge_arch_02_2/arkaia_kiri_bridge_arch_02_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_caserne_enter/arkaia_kiri_caserne_enter.mdl",
	"models/slayn/arkaia/arkaia_kiri_caserne_enter_2/arkaia_kiri_caserne_enter_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_caserne_tree_supp/arkaia_kiri_caserne_tree_supp.mdl",
	"models/slayn/arkaia/arkaia_kiri_caserne_tree_supp_2/arkaia_kiri_caserne_tree_supp_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_food_misc01/arkaia_kiri_deco_food_misc01.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_food_misc01_2/arkaia_kiri_deco_food_misc01_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_log/arkaia_kiri_deco_log.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_log_2/arkaia_kiri_deco_log_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_pedestal/arkaia_kiri_deco_pedestal.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_pedestal_2/arkaia_kiri_deco_pedestal_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_smalltent/arkaia_kiri_deco_smalltent.mdl",
	"models/slayn/arkaia/arkaia_kiri_deco_smalltent_2/arkaia_kiri_deco_smalltent_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_fontaine4/arkaia_kiri_fontaine4.mdl",
	"models/slayn/arkaia/arkaia_kiri_fontaine4_2/arkaia_kiri_fontaine4_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_foutain_supp/arkaia_kiri_foutain_supp.mdl",
	"models/slayn/arkaia/arkaia_kiri_foutain_supp_2/arkaia_kiri_foutain_supp_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_house05bis/arkaia_kiri_house05bis.mdl",
	"models/slayn/arkaia/arkaia_kiri_house05bis_2/arkaia_kiri_house05bis_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_house06/arkaia_kiri_house06.mdl",
	"models/slayn/arkaia/arkaia_kiri_house06_2/arkaia_kiri_house06_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_house07bis/arkaia_kiri_house07bis.mdl",
	"models/slayn/arkaia/arkaia_kiri_house07bis_2/arkaia_kiri_house07bis_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_house08/arkaia_kiri_house08.mdl",
	"models/slayn/arkaia/arkaia_kiri_house08_2/arkaia_kiri_house08_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_house09/arkaia_kiri_house09.mdl",
	"models/slayn/arkaia/arkaia_kiri_house09_2/arkaia_kiri_house09_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_house_miam01_fix/arkaia_kiri_house_miam01_fix.mdl",
	"models/slayn/arkaia/arkaia_kiri_house_miam01_fix_2/arkaia_kiri_house_miam01_fix_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_house_parchemin_fix/arkaia_kiri_house_parchemin_fix.mdl",
	"models/slayn/arkaia/arkaia_kiri_house_parchemin_fix_2/arkaia_kiri_house_parchemin_fix_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_kage_mini_pillar02/arkaia_kiri_kage_mini_pillar02.mdl",
	"models/slayn/arkaia/arkaia_kiri_kage_mini_pillar02_2/arkaia_kiri_kage_mini_pillar02_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_minigrue/arkaia_kiri_minigrue.mdl",
	"models/slayn/arkaia/arkaia_kiri_minigrue_2/arkaia_kiri_minigrue_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_monopillar/arkaia_kiri_monopillar.mdl",
	"models/slayn/arkaia/arkaia_kiri_monopillar_2/arkaia_kiri_monopillar_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_pillar006/arkaia_kiri_pillar006.mdl",
	"models/slayn/arkaia/arkaia_kiri_pillar006_2/arkaia_kiri_pillar006_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_sakuratree02/arkaia_kiri_sakuratree02.mdl",
	"models/slayn/arkaia/arkaia_kiri_sakuratree02_2/arkaia_kiri_sakuratree02_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_stonetrim02/arkaia_kiri_stonetrim02.mdl",
	"models/slayn/arkaia/arkaia_kiri_stonetrim02_2/arkaia_kiri_stonetrim02_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_torii04/arkaia_kiri_torii04.mdl",
	"models/slayn/arkaia/arkaia_kiri_torii04_2/arkaia_kiri_torii04_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_tree_octo/arkaia_kiri_tree_octo.mdl",
	"models/slayn/arkaia/arkaia_kiri_tree_octo_2/arkaia_kiri_tree_octo_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_trim_corner/arkaia_kiri_trim_corner.mdl",
	"models/slayn/arkaia/arkaia_kiri_trim_corner_2/arkaia_kiri_trim_corner_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_trim_end/arkaia_kiri_trim_end.mdl",
	"models/slayn/arkaia/arkaia_kiri_trim_end_2/arkaia_kiri_trim_end_2.mdl",
	"models/slayn/arkaia/arkaia_ladder_256/arkaia_ladder_256.mdl",
	"models/slayn/arkaia/arkaia_littleboat_003/arkaia_littleboat_003.mdl",
	"models/slayn/arkaia/arkaia_magasinstand/arkaia_magasinstand.mdl",
	"models/slayn/arkaia/arkaia_magasinstand_2/arkaia_magasinstand_2.mdl",
	"models/slayn/arkaia/arkaia_mannequinentrainement/arkaia_mannequinentrainement.mdl",
	"models/slayn/arkaia/arkaia_marketstallmeat2_2/arkaia_marketstallmeat2_2.mdl",
	"models/slayn/arkaia/arkaia_med_morgue001/arkaia_med_morgue001.mdl",
	"models/slayn/arkaia/arkaia_med_morgue002/arkaia_med_morgue002.mdl",
	"models/slayn/arkaia/arkaia_metal_cage_b/arkaia_metal_cage_b.mdl",
	"models/slayn/arkaia/arkaia_metro_center_statue/arkaia_metro_center_statue.mdl",
	"models/slayn/arkaia/arkaia_mine_rocks_full_large/arkaia_mine_rocks_full_large.mdl",
	"models/slayn/arkaia/arkaia_batdeco1_kiri/arkaia_batdeco1_kiri.mdl",
	"models/slayn/arkaia/arkaia_batdeco2_kiri/arkaia_batdeco2_kiri.mdl",
	"models/slayn/arkaia/arkaia_batdeco3_kiri/arkaia_batdeco3_kiri.mdl",
	"models/slayn/arkaia/arkaia_porte_d_kiri/arkaia_porte_d_kiri.mdl",
	"models/slayn/arkaia/arkaia_porte_g_kiri/arkaia_porte_g_kiri.mdl",
	"models/slayn/arkaia/arkaia_naruto_stall1/arkaia_naruto_stall1.mdl",
	"models/slayn/arkaia/arkaia_naruto_stall1_2/arkaia_naruto_stall1_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_tree1/arkaia_naruto_tree1.mdl",
	"models/slayn/arkaia/arkaia_naruto_tree1_2/arkaia_naruto_tree1_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_tree3/arkaia_naruto_tree3.mdl",
	"models/slayn/arkaia/arkaia_naruto_tree3_2/arkaia_naruto_tree3_2.mdl",
	"models/slayn/arkaia/arkaia_object_detail_08/arkaia_object_detail_08.mdl",
	"models/slayn/arkaia/arkaia_pacific_palm008/arkaia_pacific_palm008.mdl",
	"models/slayn/arkaia/arkaia_palais_accueil_kiri/arkaia_palais_accueil_kiri.mdl",
	"models/slayn/arkaia/arkaia_palais_accueil_kiri_2/arkaia_palais_accueil_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_palais_arriere_trone/arkaia_palais_arriere_trone.mdl",
	"models/slayn/arkaia/arkaia_palais_arriere_trone_2/arkaia_palais_arriere_trone_2.mdl",
	"models/slayn/arkaia/arkaia_palais_barriere1/arkaia_palais_barriere1.mdl",
	"models/slayn/arkaia/arkaia_palais_barriere1_2/arkaia_palais_barriere1_2.mdl",
	"models/slayn/arkaia/arkaia_palais_barriere2/arkaia_palais_barriere2.mdl",
	"models/slayn/arkaia/arkaia_palais_barriere2_2/arkaia_palais_barriere2_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail1/arkaia_palais_detail1.mdl",
	"models/slayn/arkaia/arkaia_palais_detail10/arkaia_palais_detail10.mdl",
	"models/slayn/arkaia/arkaia_palais_detail10_2/arkaia_palais_detail10_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail11/arkaia_palais_detail11.mdl",
	"models/slayn/arkaia/arkaia_palais_detail11_2/arkaia_palais_detail11_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail12/arkaia_palais_detail12.mdl",
	"models/slayn/arkaia/arkaia_palais_detail12_2/arkaia_palais_detail12_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail13/arkaia_palais_detail13.mdl",
	"models/slayn/arkaia/arkaia_palais_detail13_2/arkaia_palais_detail13_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail14/arkaia_palais_detail14.mdl",
	"models/slayn/arkaia/arkaia_palais_detail14_2/arkaia_palais_detail14_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail15/arkaia_palais_detail15.mdl",
	"models/slayn/arkaia/arkaia_palais_detail15_2/arkaia_palais_detail15_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail16/arkaia_palais_detail16.mdl",
	"models/slayn/arkaia/arkaia_palais_detail16_2/arkaia_palais_detail16_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail17/arkaia_palais_detail17.mdl",
	"models/slayn/arkaia/arkaia_palais_detail17_2/arkaia_palais_detail17_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail18/arkaia_palais_detail18.mdl",
	"models/slayn/arkaia/arkaia_palais_detail18_2/arkaia_palais_detail18_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail19/arkaia_palais_detail19.mdl",
	"models/slayn/arkaia/arkaia_palais_detail19_2/arkaia_palais_detail19_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail1_2/arkaia_palais_detail1_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail2/arkaia_palais_detail2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail20/arkaia_palais_detail20.mdl",
	"models/slayn/arkaia/arkaia_palais_detail20_2/arkaia_palais_detail20_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail21/arkaia_palais_detail21.mdl",
	"models/slayn/arkaia/arkaia_palais_detail21_2/arkaia_palais_detail21_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail22/arkaia_palais_detail22.mdl",
	"models/slayn/arkaia/arkaia_palais_detail22_2/arkaia_palais_detail22_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail23/arkaia_palais_detail23.mdl",
	"models/slayn/arkaia/arkaia_palais_detail23_2/arkaia_palais_detail23_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail24/arkaia_palais_detail24.mdl",
	"models/slayn/arkaia/arkaia_palais_detail24_2/arkaia_palais_detail24_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail25/arkaia_palais_detail25.mdl",
	"models/slayn/arkaia/arkaia_palais_detail25_2/arkaia_palais_detail25_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail26/arkaia_palais_detail26.mdl",
	"models/slayn/arkaia/arkaia_palais_detail26_2/arkaia_palais_detail26_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail2_2/arkaia_palais_detail2_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail5/arkaia_palais_detail5.mdl",
	"models/slayn/arkaia/arkaia_palais_detail5_2/arkaia_palais_detail5_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail6/arkaia_palais_detail6.mdl",
	"models/slayn/arkaia/arkaia_palais_detail6_2/arkaia_palais_detail6_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail8/arkaia_palais_detail8.mdl",
	"models/slayn/arkaia/arkaia_palais_detail8_2/arkaia_palais_detail8_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail9/arkaia_palais_detail9.mdl",
	"models/slayn/arkaia/arkaia_palais_detail9_2/arkaia_palais_detail9_2.mdl",
	"models/slayn/arkaia/arkaia_palais_drapeaux_kiri/arkaia_palais_drapeaux_kiri.mdl",
	"models/slayn/arkaia/arkaia_palais_drapeaux_kiri_2/arkaia_palais_drapeaux_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_palais_entree/arkaia_palais_entree.mdl",
	"models/slayn/arkaia/arkaia_palais_entree_2/arkaia_palais_entree_2.mdl",
	"models/slayn/arkaia/arkaia_palais_entry_0/arkaia_palais_entry_0.mdl",
	"models/slayn/arkaia/arkaia_palais_entry_0_2/arkaia_palais_entry_0_2.mdl",
	"models/slayn/arkaia/arkaia_palais_entry_roofmid/arkaia_palais_entry_roofmid.mdl",
	"models/slayn/arkaia/arkaia_palais_entry_roofmid_2/arkaia_palais_entry_roofmid_2.mdl",
	"models/slayn/arkaia/arkaia_palais_entry_roofright/arkaia_palais_entry_roofright.mdl",
	"models/slayn/arkaia/arkaia_palais_entry_roofright_2/arkaia_palais_entry_roofright_2.mdl",
	"models/slayn/arkaia/arkaia_palais_escalier/arkaia_palais_escalier.mdl",
	"models/slayn/arkaia/arkaia_palais_escalier_2/arkaia_palais_escalier_2.mdl",
	"models/slayn/arkaia/arkaia_palais_escaliers_bottom/arkaia_palais_escaliers_bottom.mdl",
	"models/slayn/arkaia/arkaia_palais_escaliers_bottom2/arkaia_palais_escaliers_bottom2.mdl",
	"models/slayn/arkaia/arkaia_palais_escaliers_bottom2_2/arkaia_palais_escaliers_bottom2_2.mdl",
	"models/slayn/arkaia/arkaia_palais_escaliers_bottom_2/arkaia_palais_escaliers_bottom_2.mdl",
	"models/slayn/arkaia/arkaia_palais_escaliers_int/arkaia_palais_escaliers_int.mdl",
	"models/slayn/arkaia/arkaia_palais_escaliers_int_2/arkaia_palais_escaliers_int_2.mdl",
	"models/slayn/arkaia/arkaia_palais_frame_door_1/arkaia_palais_frame_door_1.mdl",
	"models/slayn/arkaia/arkaia_palais_frame_door_1_2/arkaia_palais_frame_door_1_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_basingse2/arkaia_palais_int_basingse2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_basingse2_2/arkaia_palais_int_basingse2_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_basingse3/arkaia_palais_int_basingse3.mdl",
	"models/slayn/arkaia/arkaia_palais_int_basingse3_2/arkaia_palais_int_basingse3_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail14/arkaia_palais_int_detail14.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail14_2/arkaia_palais_int_detail14_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail15/arkaia_palais_int_detail15.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail15_2/arkaia_palais_int_detail15_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail16/arkaia_palais_int_detail16.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail16_2/arkaia_palais_int_detail16_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail2/arkaia_palais_int_detail2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail2_2/arkaia_palais_int_detail2_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail3/arkaia_palais_int_detail3.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail3_2/arkaia_palais_int_detail3_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail4/arkaia_palais_int_detail4.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail4_2/arkaia_palais_int_detail4_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail5/arkaia_palais_int_detail5.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail5_2/arkaia_palais_int_detail5_2.mdl",
	"models/slayn/arkaia/arkaia_palais_pillier2/arkaia_palais_pillier2.mdl",
	"models/slayn/arkaia/arkaia_palais_pillier2_2/arkaia_palais_pillier2_2.mdl",
	"models/slayn/arkaia/arkaia_palais_pillier3/arkaia_palais_pillier3.mdl",
	"models/slayn/arkaia/arkaia_palais_pillier3_2/arkaia_palais_pillier3_2.mdl",
	"models/slayn/arkaia/arkaia_palais_pillier4/arkaia_palais_pillier4.mdl",
	"models/slayn/arkaia/arkaia_palais_pillier4_2/arkaia_palais_pillier4_2.mdl",
	"models/slayn/arkaia/arkaia_palais_pillier_mini/arkaia_palais_pillier_mini.mdl",
	"models/slayn/arkaia/arkaia_palais_pillier_mini_2/arkaia_palais_pillier_mini_2.mdl",
	"models/slayn/arkaia/arkaia_palais_pillier_solo1/arkaia_palais_pillier_solo1.mdl",
	"models/slayn/arkaia/arkaia_palais_pillier_solo1_2/arkaia_palais_pillier_solo1_2.mdl",
	"models/slayn/arkaia/arkaia_palais_rond1_kiri/arkaia_palais_rond1_kiri.mdl",
	"models/slayn/arkaia/arkaia_palais_rond1_kiri_2/arkaia_palais_rond1_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_palais_rond2_kiri/arkaia_palais_rond2_kiri.mdl",
	"models/slayn/arkaia/arkaia_palais_rond2_kiri_2/arkaia_palais_rond2_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_palais_rond3_kiri/arkaia_palais_rond3_kiri.mdl",
	"models/slayn/arkaia/arkaia_palais_rond3_kiri_2/arkaia_palais_rond3_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_palais_rond4_kiri/arkaia_palais_rond4_kiri.mdl",
	"models/slayn/arkaia/arkaia_palais_rond4_kiri_2/arkaia_palais_rond4_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_palais_rond5_kiri/arkaia_palais_rond5_kiri.mdl",
	"models/slayn/arkaia/arkaia_palais_rond5_kiri_2/arkaia_palais_rond5_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_palais_roof6/arkaia_palais_roof6.mdl",
	"models/slayn/arkaia/arkaia_palais_roof6_2/arkaia_palais_roof6_2.mdl",
	"models/slayn/arkaia/arkaia_palais_roofl/arkaia_palais_roofl.mdl",
	"models/slayn/arkaia/arkaia_palais_roofl_2/arkaia_palais_roofl_2.mdl",
	"models/slayn/arkaia/arkaia_palais_roofr/arkaia_palais_roofr.mdl",
	"models/slayn/arkaia/arkaia_palais_roofr_2/arkaia_palais_roofr_2.mdl",
	"models/slayn/arkaia/arkaia_palais_salle_1/arkaia_palais_salle_1.mdl",
	"models/slayn/arkaia/arkaia_palais_salle_1_2/arkaia_palais_salle_1_2.mdl",
	"models/slayn/arkaia/arkaia_palais_toit_entree/arkaia_palais_toit_entree.mdl",
	"models/slayn/arkaia/arkaia_palais_toit_entree_2/arkaia_palais_toit_entree_2.mdl",
	"models/slayn/arkaia/arkaia_palais_trone/arkaia_palais_trone.mdl",
	"models/slayn/arkaia/arkaia_palais_trone_2/arkaia_palais_trone_2.mdl",
	"models/slayn/arkaia/arkaia_pipe05_academy/arkaia_pipe05_academy.mdl",
	"models/slayn/arkaia/arkaia_pipe05_academy_2/arkaia_pipe05_academy_2.mdl",
	"models/slayn/arkaia/arkaia_pipe_1_5/arkaia_pipe_1_5.mdl",
	"models/slayn/arkaia/arkaia_pole_a/arkaia_pole_a.mdl",
	"models/slayn/arkaia/arkaia_police_uchihav2/arkaia_police_uchihav2.mdl",
	"models/slayn/arkaia/arkaia_police_uchihav2_2/arkaia_police_uchihav2_2.mdl",
	"models/slayn/arkaia/arkaia_pontkonoha/arkaia_pontkonoha.mdl",
	"models/slayn/arkaia/arkaia_pontkonoha_2/arkaia_pontkonoha_2.mdl",
	"models/slayn/arkaia/arkaia_portal/arkaia_portal.mdl",
	"models/slayn/arkaia/arkaia_porte_d_kiri/arkaia_porte_d_kiri.mdl",
	"models/slayn/arkaia/arkaia_porte_d_kiri_2/arkaia_porte_d_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_porte_g_kiri/arkaia_porte_g_kiri.mdl",
	"models/slayn/arkaia/arkaia_porte_g_kiri_2/arkaia_porte_g_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_prison_repipe_prison_curve/arkaia_prison_repipe_prison_curve.mdl",
	"models/slayn/arkaia/arkaia_que_arch_neu_tent_large/arkaia_que_arch_neu_tent_large.mdl",
	"models/slayn/arkaia/arkaia_que_arch_neu_tent_large_2/arkaia_que_arch_neu_tent_large_2.mdl",
	"models/slayn/arkaia/arkaia_que_arch_neu_tent_medium/arkaia_que_arch_neu_tent_medium.mdl",
	"models/slayn/arkaia/arkaia_que_arch_neu_tent_medium_2/arkaia_que_arch_neu_tent_medium_2.mdl",
	"models/slayn/arkaia/arkaia_rebordrouge2/arkaia_rebordrouge2.mdl",
	"models/slayn/arkaia/arkaia_rebordrouge2_2/arkaia_rebordrouge2_2.mdl",
	"models/slayn/arkaia/arkaia_ris_env_tree_large_01/arkaia_ris_env_tree_large_01.mdl",
	"models/slayn/arkaia/arkaia_ris_env_tree_large_01b/arkaia_ris_env_tree_large_01b.mdl",
	"models/slayn/arkaia/arkaia_rock001/arkaia_rock001.mdl",
	"models/slayn/arkaia/arkaia_rock002/arkaia_rock002.mdl",
	"models/slayn/arkaia/arkaia_rock003/arkaia_rock003.mdl",
	"models/slayn/arkaia/arkaia_rock005/arkaia_rock005.mdl",
	"models/slayn/arkaia/arkaia_rock007/arkaia_rock007.mdl",
	"models/slayn/arkaia/arkaia_rock01e1/arkaia_rock01e1.mdl",
	"models/slayn/arkaia/arkaia_rock2_large/arkaia_rock2_large.mdl",
	"models/slayn/arkaia/arkaia_rock3_large/arkaia_rock3_large.mdl",
	"models/slayn/arkaia/arkaia_rock_entrance_05/arkaia_rock_entrance_05.mdl",
	"models/slayn/arkaia/arkaia_roof_detail01/arkaia_roof_detail01.mdl",
	"models/slayn/arkaia/arkaia_roof_detail01_2/arkaia_roof_detail01_2.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_256/arkaia_rooftiles01_256.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_256_underside/arkaia_rooftiles01_256_underside.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_spine_wood/arkaia_rooftiles01_spine_wood.mdl",
	"models/slayn/arkaia/arkaia_sakura_tree001/arkaia_sakura_tree001.mdl",
	"models/slayn/arkaia/arkaia_sawmill_deck1/arkaia_sawmill_deck1.mdl",
	"models/slayn/arkaia/arkaia_security_fence256/arkaia_security_fence256.mdl",
	"models/slayn/arkaia/arkaia_security_fence_section01/arkaia_security_fence_section01.mdl",
	"models/slayn/arkaia/arkaia_sm_a_001_flagnd_03a/arkaia_sm_a_001_flagnd_03a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_flagnobori_01a/arkaia_sm_a_003_flagnobori_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_flagnobori_02a/arkaia_sm_a_003_flagnobori_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_gencanopy_07a/arkaia_sm_a_003_gencanopy_07a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_gencanopy_07a_2/arkaia_sm_a_003_gencanopy_07a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_010_bush_01a_x3/arkaia_sm_b_010_bush_01a_x3.mdl",
	"models/slayn/arkaia/arkaia_sm_b_010_bush_01a_x3_2/arkaia_sm_b_010_bush_01a_x3_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_010_bush_02a_x3/arkaia_sm_b_010_bush_02a_x3.mdl",
	"models/slayn/arkaia/arkaia_sm_b_010_bush_02a_x3_2/arkaia_sm_b_010_bush_02a_x3_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_gardenstones_01d/arkaia_sm_b_012_gardenstones_01d.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_gardenstones_01d_2/arkaia_sm_b_012_gardenstones_01d_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_build_bridge_04a_long_fix/arkaia_sm_cmn_build_bridge_04a_long_fix.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_build_bridge_04a_long_fix_2/arkaia_sm_cmn_build_bridge_04a_long_fix_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_build_gate_03a/arkaia_sm_cmn_build_gate_03a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsign_01b/arkaia_sm_cmn_obj_shopsign_01b.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsign_01e/arkaia_sm_cmn_obj_shopsign_01e.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsign_01e_2/arkaia_sm_cmn_obj_shopsign_01e_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_utilitypole_02a/arkaia_sm_cmn_obj_utilitypole_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_utilitypole_02a_2/arkaia_sm_cmn_obj_utilitypole_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_g_403_middlehouse_01a/arkaia_sm_g_403_middlehouse_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_g_403_middlehouse_01a_2/arkaia_sm_g_403_middlehouse_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_ol_stratifiedrock_d/arkaia_sm_ol_stratifiedrock_d.mdl",
	"models/slayn/arkaia/arkaia_sm_ol_stratifiedrock_d_2/arkaia_sm_ol_stratifiedrock_d_2.mdl",
	"models/slayn/arkaia/arkaia_spike_wall/arkaia_spike_wall.mdl",
	"models/slayn/arkaia/arkaia_stand2/arkaia_stand2.mdl",
	"models/slayn/arkaia/arkaia_stand2_2/arkaia_stand2_2.mdl",
	"models/slayn/arkaia/arkaia_stand4/arkaia_stand4.mdl",
	"models/slayn/arkaia/arkaia_stand4_2/arkaia_stand4_2.mdl",
	"models/slayn/arkaia/arkaia_statue/arkaia_statue.mdl",
	"models/slayn/arkaia/arkaia_statue_girl/arkaia_statue_girl.mdl",
	"models/slayn/arkaia/arkaia_survival_telephone_pole_02/arkaia_survival_telephone_pole_02.mdl",
	"models/slayn/arkaia/arkaia_tableiwa_resized/arkaia_tableiwa_resized.mdl",
	"models/slayn/arkaia/arkaia_tableiwa_resized_2/arkaia_tableiwa_resized_2.mdl",
	"models/slayn/arkaia/arkaia_telephonepole001/arkaia_telephonepole001.mdl",
	"models/slayn/arkaia/arkaia_temple_shelter01/arkaia_temple_shelter01.mdl",
	"models/slayn/arkaia/arkaia_temple_shelter01_2/arkaia_temple_shelter01_2.mdl",
	"models/slayn/arkaia/arkaia_tori_resized2/arkaia_tori_resized2.mdl",
	"models/slayn/arkaia/arkaia_tori_resized2_2/arkaia_tori_resized2_2.mdl",
	"models/slayn/arkaia/arkaia_torii01/arkaia_torii01.mdl",
	"models/slayn/arkaia/arkaia_torii03/arkaia_torii03.mdl",
	"models/slayn/arkaia/arkaia_torii_entrance_red_big/arkaia_torii_entrance_red_big.mdl",
	"models/slayn/arkaia/arkaia_tour_1/arkaia_tour_1.mdl",
	"models/slayn/arkaia/arkaia_tree01/arkaia_tree01.mdl",
	"models/slayn/arkaia/arkaia_tree01_2/arkaia_tree01_2.mdl",
	"models/slayn/arkaia/arkaia_tree01_3/arkaia_tree01_3.mdl",
	"models/slayn/arkaia/arkaia_tree01_scale01/arkaia_tree01_scale01.mdl",
	"models/slayn/arkaia/arkaia_tree01_scale01_2/arkaia_tree01_scale01_2.mdl",
	"models/slayn/arkaia/arkaia_tree01_scale02/arkaia_tree01_scale02.mdl",
	"models/slayn/arkaia/arkaia_tree01_scale02_2/arkaia_tree01_scale02_2.mdl",
	"models/slayn/arkaia/arkaia_tree01_scale05/arkaia_tree01_scale05.mdl",
	"models/slayn/arkaia/arkaia_tree01_scale06/arkaia_tree01_scale06.mdl",
	"models/slayn/arkaia/arkaia_tree01_scale06_2/arkaia_tree01_scale06_2.mdl",
	"models/slayn/arkaia/arkaia_tree01a/arkaia_tree01a.mdl",
	"models/slayn/arkaia/arkaia_tree01aleaves/arkaia_tree01aleaves.mdl",
	"models/slayn/arkaia/arkaia_tree01leaves/arkaia_tree01leaves.mdl",
	"models/slayn/arkaia/arkaia_tree01x15/arkaia_tree01x15.mdl",
	"models/slayn/arkaia/arkaia_tree01x15_2/arkaia_tree01x15_2.mdl",
	"models/slayn/arkaia/arkaia_tree02/arkaia_tree02.mdl",
	"models/slayn/arkaia/arkaia_tree02leaves/arkaia_tree02leaves.mdl",
	"models/slayn/arkaia/arkaia_tree03b_18/arkaia_tree03b_18.mdl",
	"models/slayn/arkaia/arkaia_tree03b_18_2/arkaia_tree03b_18_2.mdl",
	"models/slayn/arkaia/arkaia_tree03bleaves/arkaia_tree03bleaves.mdl",
	"models/slayn/arkaia/arkaia_tree_pine_extrasmall/arkaia_tree_pine_extrasmall.mdl",
	"models/slayn/arkaia/arkaia_tree_pine_huge/arkaia_tree_pine_huge.mdl",
	"models/slayn/arkaia/arkaia_tree_pine_singlelog/arkaia_tree_pine_singlelog.mdl",
	"models/slayn/arkaia/arkaia_tree_pine_small/arkaia_tree_pine_small.mdl",
	"models/slayn/arkaia/arkaia_tree_pine_stackedlogs/arkaia_tree_pine_stackedlogs.mdl",
	"models/slayn/arkaia/arkaia_tree_rice_land_03/arkaia_tree_rice_land_03.mdl",
	"models/slayn/arkaia/arkaia_tree_swamp_03/arkaia_tree_swamp_03.mdl",
	"models/slayn/arkaia/arkaia_tree_tallpine01e/arkaia_tree_tallpine01e.mdl",
	"models/slayn/arkaia/arkaia_trexskull_megagiant_top/arkaia_trexskull_megagiant_top.mdl",
	"models/slayn/arkaia/arkaia_twistytree_001a/arkaia_twistytree_001a.mdl",
	"models/slayn/arkaia/arkaia_twistytree_001b/arkaia_twistytree_001b.mdl",
	"models/slayn/arkaia/arkaia_wagon01/arkaia_wagon01.mdl",
	"models/slayn/arkaia/arkaia_wall_rooftiles01_256/arkaia_wall_rooftiles01_256.mdl",
	"models/slayn/arkaia/arkaia_wheel/arkaia_wheel.mdl",
	"models/slayn/arkaia/arkaia_wood_fence_256/arkaia_wood_fence_256.mdl",
	"models/slayn/arkaia/arkaia_wood_fence_256_2/arkaia_wood_fence_256_2.mdl",
	"models/slayn/arkaia/arkaia_wooden_lamp/arkaia_wooden_lamp.mdl",
	"models/slayn/arkaia/arkaia_wooden_lamp_2/arkaia_wooden_lamp_2.mdl",
	"models/slayn/arkaia/arkaia_woods_barrier_003/arkaia_woods_barrier_003.mdl",
	"models/slayn/arkaia/arkaia_yav_arch_temple_wall_large_48m/arkaia_yav_arch_temple_wall_large_48m.mdl",
	"models/slayn/arkaia/arkaia_yav_arch_temple_wall_large_48m_2/arkaia_yav_arch_temple_wall_large_48m_2.mdl",
	"models/wildwest2/mines/props/minecart_track_01a.mdl",
	"models/wildwest2/mines/props/minecart_track_02a.mdl",
	"models/wildwest2/mines/props/minecart_track_02b.mdl",
	"models/wildwest2/mines/structures/rockwall_ceiling_01.mdl",
	"models/wildwest2/mines/structures/shaft_ladder_01.mdl",
	"models/wildwest2/mines/structures/shaft_ladder_02.mdl",
	"models/wildwest2/mines/structures/shaft_support_collapse_01.mdl",
	"models/wildwest2/mines/structures/shaft_support_collapse_rocks_01.mdl",
}

local arkaia_deco2_batiments = {
	"models/slayn/arkaia/arkaia_academie_kiri/arkaia_academie_kiri.mdl",
	"models/slayn/arkaia/arkaia_academie_kiri_2/arkaia_academie_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_academie_tableaux_kiri/arkaia_academie_tableaux_kiri.mdl",
	"models/slayn/arkaia/arkaia_academie_tableaux_kiri_2/arkaia_academie_tableaux_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_academy/arkaia_academy.mdl",
	"models/slayn/arkaia/arkaia_academy_4/arkaia_academy_4.mdl",
	"models/slayn/arkaia/arkaia_administration/arkaia_administration.mdl",
	"models/slayn/arkaia/arkaia_administration_9/arkaia_administration_9.mdl",
	"models/slayn/arkaia/arkaia_ark_k_kiri_tree04/arkaia_ark_k_kiri_tree04.mdl",
	"models/slayn/arkaia/arkaia_ark_n_detail_props177/arkaia_ark_n_detail_props177.mdl",
	"models/slayn/arkaia/arkaia_bibliotheque_kiri/arkaia_bibliotheque_kiri.mdl",
	"models/slayn/arkaia/arkaia_bibliotheque_kiri_2/arkaia_bibliotheque_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_bibliotheque_konoha/arkaia_bibliotheque_konoha.mdl",
	"models/slayn/arkaia/arkaia_bibliotheque_konoha_2/arkaia_bibliotheque_konoha_2.mdl",
	"models/slayn/arkaia/arkaia_bigformation_04/arkaia_bigformation_04.mdl",
	"models/slayn/arkaia/arkaia_bigrock_new0/arkaia_bigrock_new0.mdl",
	"models/slayn/arkaia/arkaia_bigrock_new01/arkaia_bigrock_new01.mdl",
	"models/slayn/arkaia/arkaia_bigrock_new02/arkaia_bigrock_new02.mdl",
	"models/slayn/arkaia/arkaia_bigrock_new04/arkaia_bigrock_new04.mdl",
	"models/slayn/arkaia/arkaia_cliff_wall_01/arkaia_cliff_wall_01.mdl",
	"models/slayn/arkaia/arkaia_contentmap_160/arkaia_contentmap_160.mdl",
	"models/slayn/arkaia/arkaia_detail/arkaia_detail.mdl",
	"models/slayn/arkaia/arkaia_detail_0_12/arkaia_detail_0_12.mdl",
	"models/slayn/arkaia/arkaia_detail_0_5/arkaia_detail_0_5.mdl",
	"models/slayn/arkaia/arkaia_detail_100/arkaia_detail_100.mdl",
	"models/slayn/arkaia/arkaia_detail_118/arkaia_detail_118.mdl",
	"models/slayn/arkaia/arkaia_detail_122/arkaia_detail_122.mdl",
	"models/slayn/arkaia/arkaia_detail_125/arkaia_detail_125.mdl",
	"models/slayn/arkaia/arkaia_detail_126/arkaia_detail_126.mdl",
	"models/slayn/arkaia/arkaia_detail_139/arkaia_detail_139.mdl",
	"models/slayn/arkaia/arkaia_detail_144/arkaia_detail_144.mdl",
	"models/slayn/arkaia/arkaia_detail_162/arkaia_detail_162.mdl",
	"models/slayn/arkaia/arkaia_detail_165/arkaia_detail_165.mdl",
	"models/slayn/arkaia/arkaia_detail_166/arkaia_detail_166.mdl",
	"models/slayn/arkaia/arkaia_detail_183/arkaia_detail_183.mdl",
	"models/slayn/arkaia/arkaia_detail_186/arkaia_detail_186.mdl",
	"models/slayn/arkaia/arkaia_detail_187/arkaia_detail_187.mdl",
	"models/slayn/arkaia/arkaia_detail_188/arkaia_detail_188.mdl",
	"models/slayn/arkaia/arkaia_detail_189/arkaia_detail_189.mdl",
	"models/slayn/arkaia/arkaia_detail_190/arkaia_detail_190.mdl",
	"models/slayn/arkaia/arkaia_detail_191/arkaia_detail_191.mdl",
	"models/slayn/arkaia/arkaia_detail_192/arkaia_detail_192.mdl",
	"models/slayn/arkaia/arkaia_detail_193/arkaia_detail_193.mdl",
	"models/slayn/arkaia/arkaia_detail_194/arkaia_detail_194.mdl",
	"models/slayn/arkaia/arkaia_detail_1_2/arkaia_detail_1_2.mdl",
	"models/slayn/arkaia/arkaia_detail_1_4/arkaia_detail_1_4.mdl",
	"models/slayn/arkaia/arkaia_detail_200/arkaia_detail_200.mdl",
	"models/slayn/arkaia/arkaia_detail_201/arkaia_detail_201.mdl",
	"models/slayn/arkaia/arkaia_detail_228/arkaia_detail_228.mdl",
	"models/slayn/arkaia/arkaia_detail_230/arkaia_detail_230.mdl",
	"models/slayn/arkaia/arkaia_detail_231/arkaia_detail_231.mdl",
	"models/slayn/arkaia/arkaia_detail_232/arkaia_detail_232.mdl",
	"models/slayn/arkaia/arkaia_detail_233/arkaia_detail_233.mdl",
	"models/slayn/arkaia/arkaia_detail_235/arkaia_detail_235.mdl",
	"models/slayn/arkaia/arkaia_detail_238/arkaia_detail_238.mdl",
	"models/slayn/arkaia/arkaia_detail_24/arkaia_detail_24.mdl",
	"models/slayn/arkaia/arkaia_detail_256/arkaia_detail_256.mdl",
	"models/slayn/arkaia/arkaia_detail_260/arkaia_detail_260.mdl",
	"models/slayn/arkaia/arkaia_detail_263/arkaia_detail_263.mdl",
	"models/slayn/arkaia/arkaia_detail_264/arkaia_detail_264.mdl",
	"models/slayn/arkaia/arkaia_detail_27/arkaia_detail_27.mdl",
	"models/slayn/arkaia/arkaia_detail_28/arkaia_detail_28.mdl",
	"models/slayn/arkaia/arkaia_detail_45/arkaia_detail_45.mdl",
	"models/slayn/arkaia/arkaia_detail_48/arkaia_detail_48.mdl",
	"models/slayn/arkaia/arkaia_detail_49/arkaia_detail_49.mdl",
	"models/slayn/arkaia/arkaia_detail_50/arkaia_detail_50.mdl",
	"models/slayn/arkaia/arkaia_detail_51/arkaia_detail_51.mdl",
	"models/slayn/arkaia/arkaia_detail_52/arkaia_detail_52.mdl",
	"models/slayn/arkaia/arkaia_detail_53/arkaia_detail_53.mdl",
	"models/slayn/arkaia/arkaia_detail_54/arkaia_detail_54.mdl",
	"models/slayn/arkaia/arkaia_detail_55/arkaia_detail_55.mdl",
	"models/slayn/arkaia/arkaia_detail_56/arkaia_detail_56.mdl",
	"models/slayn/arkaia/arkaia_detail_6/arkaia_detail_6.mdl",
	"models/slayn/arkaia/arkaia_detail_62/arkaia_detail_62.mdl",
	"models/slayn/arkaia/arkaia_detail_63/arkaia_detail_63.mdl",
	"models/slayn/arkaia/arkaia_detail_90/arkaia_detail_90.mdl",
	"models/slayn/arkaia/arkaia_detail_92/arkaia_detail_92.mdl",
	"models/slayn/arkaia/arkaia_detail_93/arkaia_detail_93.mdl",
	"models/slayn/arkaia/arkaia_detail_94/arkaia_detail_94.mdl",
	"models/slayn/arkaia/arkaia_detail_95/arkaia_detail_95.mdl",
	"models/slayn/arkaia/arkaia_detail_97/arkaia_detail_97.mdl",
	"models/slayn/arkaia/arkaia_dojo_kiri/arkaia_dojo_kiri.mdl",
	"models/slayn/arkaia/arkaia_dojo_kiri_2/arkaia_dojo_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_edit03/arkaia_edit03.mdl",
	"models/slayn/arkaia/arkaia_edit03_2/arkaia_edit03_2.mdl",
	"models/slayn/arkaia/arkaia_estate_hyuga/arkaia_estate_hyuga.mdl",
	"models/slayn/arkaia/arkaia_estate_hyuga_4/arkaia_estate_hyuga_4.mdl",
	"models/slayn/arkaia/arkaia_estate_nara/arkaia_estate_nara.mdl",
	"models/slayn/arkaia/arkaia_estate_nara_7/arkaia_estate_nara_7.mdl",
	"models/slayn/arkaia/arkaia_estate_senju/arkaia_estate_senju.mdl",
	"models/slayn/arkaia/arkaia_estate_senju_5/arkaia_estate_senju_5.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha/arkaia_estate_uchiha.mdl",
	"models/slayn/arkaia/arkaia_estate_uchiha_18/arkaia_estate_uchiha_18.mdl",
	"models/slayn/arkaia/arkaia_estate_uzumaki/arkaia_estate_uzumaki.mdl",
	"models/slayn/arkaia/arkaia_estate_uzumaki_10/arkaia_estate_uzumaki_10.mdl",
	"models/slayn/arkaia/arkaia_estate_yamanaka/arkaia_estate_yamanaka.mdl",
	"models/slayn/arkaia/arkaia_estate_yamanaka_6/arkaia_estate_yamanaka_6.mdl",
	"models/slayn/arkaia/arkaia_festivelights1/arkaia_festivelights1.mdl",
	"models/slayn/arkaia/arkaia_festivelights1_2/arkaia_festivelights1_2.mdl",
	"models/slayn/arkaia/arkaia_forestbridge1/arkaia_forestbridge1.mdl",
	"models/slayn/arkaia/arkaia_forge_kiri/arkaia_forge_kiri.mdl",
	"models/slayn/arkaia/arkaia_forge_kiri_2/arkaia_forge_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_gon_boulder02/arkaia_gon_boulder02.mdl",
	"models/slayn/arkaia/arkaia_hoshigaki_1/arkaia_hoshigaki_1.mdl",
	"models/slayn/arkaia/arkaia_hoshigaki_1_2/arkaia_hoshigaki_1_2.mdl",
	"models/slayn/arkaia/arkaia_hoshigaki_2/arkaia_hoshigaki_2.mdl",
	"models/slayn/arkaia/arkaia_hoshigaki_2_2/arkaia_hoshigaki_2_2.mdl",
	"models/slayn/arkaia/arkaia_hoshigaki_3/arkaia_hoshigaki_3.mdl",
	"models/slayn/arkaia/arkaia_hoshigaki_3_2/arkaia_hoshigaki_3_2.mdl",
	"models/slayn/arkaia/arkaia_hoshigaki_4/arkaia_hoshigaki_4.mdl",
	"models/slayn/arkaia/arkaia_hoshigaki_4_2/arkaia_hoshigaki_4_2.mdl",
	"models/slayn/arkaia/arkaia_hoshigaki_5/arkaia_hoshigaki_5.mdl",
	"models/slayn/arkaia/arkaia_hoshigaki_5_2/arkaia_hoshigaki_5_2.mdl",
	"models/slayn/arkaia/arkaia_hoshigaki_6/arkaia_hoshigaki_6.mdl",
	"models/slayn/arkaia/arkaia_hoshigaki_6_2/arkaia_hoshigaki_6_2.mdl",
	"models/slayn/arkaia/arkaia_hoshigaki_7/arkaia_hoshigaki_7.mdl",
	"models/slayn/arkaia/arkaia_hoshigaki_7_2/arkaia_hoshigaki_7_2.mdl",
	"models/slayn/arkaia/arkaia_hospital/arkaia_hospital.mdl",
	"models/slayn/arkaia/arkaia_hospital_5/arkaia_hospital_5.mdl",
	"models/slayn/arkaia/arkaia_hozukitoit/arkaia_hozukitoit.mdl",
	"models/slayn/arkaia/arkaia_hozukitoit_2/arkaia_hozukitoit_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_gate2/arkaia_kiri_gate2.mdl",
	"models/slayn/arkaia/arkaia_kiri_gate2_2/arkaia_kiri_gate2_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_int_entrance2/arkaia_kiri_int_entrance2.mdl",
	"models/slayn/arkaia/arkaia_kiri_int_entrance2_2/arkaia_kiri_int_entrance2_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_kage_big_pillar01/arkaia_kiri_kage_big_pillar01.mdl",
	"models/slayn/arkaia/arkaia_kiri_kage_big_pillar01_2/arkaia_kiri_kage_big_pillar01_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_kage_mini_pillar03/arkaia_kiri_kage_mini_pillar03.mdl",
	"models/slayn/arkaia/arkaia_kiri_kage_mini_pillar03_2/arkaia_kiri_kage_mini_pillar03_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_kage_supp/arkaia_kiri_kage_supp.mdl",
	"models/slayn/arkaia/arkaia_kiri_kage_supp_2/arkaia_kiri_kage_supp_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_obsidian_rock01a/arkaia_kiri_obsidian_rock01a.mdl",
	"models/slayn/arkaia/arkaia_kiri_obsidian_rock01a_2/arkaia_kiri_obsidian_rock01a_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_plat04/arkaia_kiri_plat04.mdl",
	"models/slayn/arkaia/arkaia_kiri_plat04_2/arkaia_kiri_plat04_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_port_half_bis/arkaia_kiri_port_half_bis.mdl",
	"models/slayn/arkaia/arkaia_kiri_port_half_bis_2/arkaia_kiri_port_half_bis_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_port_layer2_ext/arkaia_kiri_port_layer2_ext.mdl",
	"models/slayn/arkaia/arkaia_kiri_port_layer2_ext_2/arkaia_kiri_port_layer2_ext_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_port_test6_half/arkaia_kiri_port_test6_half.mdl",
	"models/slayn/arkaia/arkaia_kiri_port_test6_half_2/arkaia_kiri_port_test6_half_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_ruban02/arkaia_kiri_ruban02.mdl",
	"models/slayn/arkaia/arkaia_kiri_ruban02_2/arkaia_kiri_ruban02_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_ruban02bis/arkaia_kiri_ruban02bis.mdl",
	"models/slayn/arkaia/arkaia_kiri_ruban02bis_2/arkaia_kiri_ruban02bis_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_stairs05/arkaia_kiri_stairs05.mdl",
	"models/slayn/arkaia/arkaia_kiri_stairs05_2/arkaia_kiri_stairs05_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_stonetrim01/arkaia_kiri_stonetrim01.mdl",
	"models/slayn/arkaia/arkaia_kiri_stonetrim01_2/arkaia_kiri_stonetrim01_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_tree04/arkaia_kiri_tree04.mdl",
	"models/slayn/arkaia/arkaia_kiri_tree04_2/arkaia_kiri_tree04_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_trim03/arkaia_kiri_trim03.mdl",
	"models/slayn/arkaia/arkaia_kiri_trim03_2/arkaia_kiri_trim03_2.mdl",
	"models/slayn/arkaia/arkaia_kiri_windmill01/arkaia_kiri_windmill01.mdl",
	"models/slayn/arkaia/arkaia_kiri_windmill01_2/arkaia_kiri_windmill01_2.mdl",
	"models/slayn/arkaia/arkaia_konoha_pillier_appart2/arkaia_konoha_pillier_appart2.mdl",
	"models/slayn/arkaia/arkaia_konoha_pillier_appart2_2/arkaia_konoha_pillier_appart2_2.mdl",
	"models/slayn/arkaia/arkaia_konohaneutre_008/arkaia_konohaneutre_008.mdl",
	"models/slayn/arkaia/arkaia_konohaneutre_008_2/arkaia_konohaneutre_008_2.mdl",
	"models/slayn/arkaia/arkaia_kusa_sequoia/arkaia_kusa_sequoia.mdl",
	"models/slayn/arkaia/arkaia_kusa_sequoia_2/arkaia_kusa_sequoia_2.mdl",
	"models/slayn/arkaia/arkaia_library/arkaia_library.mdl",
	"models/slayn/arkaia/arkaia_library_3/arkaia_library_3.mdl",
	"models/slayn/arkaia/arkaia_naruto_arena/arkaia_naruto_arena.mdl",
	"models/slayn/arkaia/arkaia_naruto_arena_2/arkaia_naruto_arena_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_hospital/arkaia_naruto_hospital.mdl",
	"models/slayn/arkaia/arkaia_naruto_hospital_2/arkaia_naruto_hospital_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_house_cliff1/arkaia_naruto_house_cliff1.mdl",
	"models/slayn/arkaia/arkaia_naruto_house_cliff1_2/arkaia_naruto_house_cliff1_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_kiri_bridge01/arkaia_naruto_kiri_bridge01.mdl",
	"models/slayn/arkaia/arkaia_naruto_kiri_bridge01_2/arkaia_naruto_kiri_bridge01_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_kiri_fence03/arkaia_naruto_kiri_fence03.mdl",
	"models/slayn/arkaia/arkaia_naruto_kiri_fence03_2/arkaia_naruto_kiri_fence03_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_kiri_fence03_bis/arkaia_naruto_kiri_fence03_bis.mdl",
	"models/slayn/arkaia/arkaia_naruto_kiri_fence03_bis_2/arkaia_naruto_kiri_fence03_bis_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_kiri_port2_2/arkaia_naruto_kiri_port2_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_kiri_port2_2_2/arkaia_naruto_kiri_port2_2_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_kiri_port2_2_bis/arkaia_naruto_kiri_port2_2_bis.mdl",
	"models/slayn/arkaia/arkaia_naruto_kiri_port2_2_bis_2/arkaia_naruto_kiri_port2_2_bis_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_port/arkaia_naruto_port.mdl",
	"models/slayn/arkaia/arkaia_naruto_port_2/arkaia_naruto_port_2.mdl",
	"models/slayn/arkaia/arkaia_naruto_rock1/arkaia_naruto_rock1.mdl",
	"models/slayn/arkaia/arkaia_naruto_rock1_2/arkaia_naruto_rock1_2.mdl",
	"models/slayn/arkaia/arkaia_palais_bureau_kiri/arkaia_palais_bureau_kiri.mdl",
	"models/slayn/arkaia/arkaia_palais_bureau_kiri_2/arkaia_palais_bureau_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail7/arkaia_palais_detail7.mdl",
	"models/slayn/arkaia/arkaia_palais_detail7_2/arkaia_palais_detail7_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail_f1_0/arkaia_palais_detail_f1_0.mdl",
	"models/slayn/arkaia/arkaia_palais_detail_f1_0_2/arkaia_palais_detail_f1_0_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail_f2/arkaia_palais_detail_f2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail_f2_2/arkaia_palais_detail_f2_2.mdl",
	"models/slayn/arkaia/arkaia_palais_detail_f3/arkaia_palais_detail_f3.mdl",
	"models/slayn/arkaia/arkaia_palais_detail_f3_2/arkaia_palais_detail_f3_2.mdl",
	"models/slayn/arkaia/arkaia_palais_entry_roofleft/arkaia_palais_entry_roofleft.mdl",
	"models/slayn/arkaia/arkaia_palais_entry_roofleft_2/arkaia_palais_entry_roofleft_2.mdl",
	"models/slayn/arkaia/arkaia_palais_entry_roofrightside/arkaia_palais_entry_roofrightside.mdl",
	"models/slayn/arkaia/arkaia_palais_entry_roofrightside_2/arkaia_palais_entry_roofrightside_2.mdl",
	"models/slayn/arkaia/arkaia_palais_escaliers_kiri/arkaia_palais_escaliers_kiri.mdl",
	"models/slayn/arkaia/arkaia_palais_escaliers_kiri_2/arkaia_palais_escaliers_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_palais_etage_kiri/arkaia_palais_etage_kiri.mdl",
	"models/slayn/arkaia/arkaia_palais_etage_kiri_2/arkaia_palais_etage_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_palais_fenetres_kiri/arkaia_palais_fenetres_kiri.mdl",
	"models/slayn/arkaia/arkaia_palais_fenetres_kiri_2/arkaia_palais_fenetres_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_palais_hokage_1_3/arkaia_palais_hokage_1_3.mdl",
	"models/slayn/arkaia/arkaia_palais_hokage_1_3_2/arkaia_palais_hokage_1_3_2.mdl",
	"models/slayn/arkaia/arkaia_palais_hokage_2_3/arkaia_palais_hokage_2_3.mdl",
	"models/slayn/arkaia/arkaia_palais_hokage_2_3_2/arkaia_palais_hokage_2_3_2.mdl",
	"models/slayn/arkaia/arkaia_palais_hokage_3_3/arkaia_palais_hokage_3_3.mdl",
	"models/slayn/arkaia/arkaia_palais_hokage_3_3_2/arkaia_palais_hokage_3_3_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_basingse4/arkaia_palais_int_basingse4.mdl",
	"models/slayn/arkaia/arkaia_palais_int_basingse4_2/arkaia_palais_int_basingse4_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail1/arkaia_palais_int_detail1.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail10/arkaia_palais_int_detail10.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail10_2/arkaia_palais_int_detail10_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail12/arkaia_palais_int_detail12.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail12_2/arkaia_palais_int_detail12_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail1_2/arkaia_palais_int_detail1_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail6/arkaia_palais_int_detail6.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail6_2/arkaia_palais_int_detail6_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail7/arkaia_palais_int_detail7.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail7_0/arkaia_palais_int_detail7_0.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail7_0_2/arkaia_palais_int_detail7_0_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail7_2/arkaia_palais_int_detail7_2.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail8/arkaia_palais_int_detail8.mdl",
	"models/slayn/arkaia/arkaia_palais_int_detail8_2/arkaia_palais_int_detail8_2.mdl",
	"models/slayn/arkaia/arkaia_palais_logo_kiri/arkaia_palais_logo_kiri.mdl",
	"models/slayn/arkaia/arkaia_palais_logo_kiri_2/arkaia_palais_logo_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_palais_murs_kiri/arkaia_palais_murs_kiri.mdl",
	"models/slayn/arkaia/arkaia_palais_murs_kiri_2/arkaia_palais_murs_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_palais_pillier1/arkaia_palais_pillier1.mdl",
	"models/slayn/arkaia/arkaia_palais_pillier1_2/arkaia_palais_pillier1_2.mdl",
	"models/slayn/arkaia/arkaia_palais_poteaux_ext_kiri/arkaia_palais_poteaux_ext_kiri.mdl",
	"models/slayn/arkaia/arkaia_palais_poteaux_ext_kiri_2/arkaia_palais_poteaux_ext_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_palais_poteaux_int_kiri/arkaia_palais_poteaux_int_kiri.mdl",
	"models/slayn/arkaia/arkaia_palais_poteaux_int_kiri_2/arkaia_palais_poteaux_int_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_palais_roof1/arkaia_palais_roof1.mdl",
	"models/slayn/arkaia/arkaia_palais_roof1_2/arkaia_palais_roof1_2.mdl",
	"models/slayn/arkaia/arkaia_palais_roof2/arkaia_palais_roof2.mdl",
	"models/slayn/arkaia/arkaia_palais_roof2_2/arkaia_palais_roof2_2.mdl",
	"models/slayn/arkaia/arkaia_palais_roof3/arkaia_palais_roof3.mdl",
	"models/slayn/arkaia/arkaia_palais_roof3_2/arkaia_palais_roof3_2.mdl",
	"models/slayn/arkaia/arkaia_palais_roof4/arkaia_palais_roof4.mdl",
	"models/slayn/arkaia/arkaia_palais_roof4_2/arkaia_palais_roof4_2.mdl",
	"models/slayn/arkaia/arkaia_palais_roof5_0/arkaia_palais_roof5_0.mdl",
	"models/slayn/arkaia/arkaia_palais_roof5_0_2/arkaia_palais_roof5_0_2.mdl",
	"models/slayn/arkaia/arkaia_palais_roof7/arkaia_palais_roof7.mdl",
	"models/slayn/arkaia/arkaia_palais_roof7_2/arkaia_palais_roof7_2.mdl",
	"models/slayn/arkaia/arkaia_palais_roof_big/arkaia_palais_roof_big.mdl",
	"models/slayn/arkaia/arkaia_palais_roof_big_2/arkaia_palais_roof_big_2.mdl",
	"models/slayn/arkaia/arkaia_palais_sol_kiri/arkaia_palais_sol_kiri.mdl",
	"models/slayn/arkaia/arkaia_palais_sol_kiri_2/arkaia_palais_sol_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_palais_sol_kiri_bis/arkaia_palais_sol_kiri_bis.mdl",
	"models/slayn/arkaia/arkaia_palais_sol_kiri_bis_2/arkaia_palais_sol_kiri_bis_2.mdl",
	"models/slayn/arkaia/arkaia_palais_terrasse_kiri/arkaia_palais_terrasse_kiri.mdl",
	"models/slayn/arkaia/arkaia_palais_terrasse_kiri_2/arkaia_palais_terrasse_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_palais_toit_kiri/arkaia_palais_toit_kiri.mdl",
	"models/slayn/arkaia/arkaia_palais_toit_kiri_2/arkaia_palais_toit_kiri_2.mdl",
	"models/slayn/arkaia/arkaia_police/arkaia_police.mdl",
	"models/slayn/arkaia/arkaia_police_2/arkaia_police_2.mdl",
	"models/slayn/arkaia/arkaia_requin_suspendu/arkaia_requin_suspendu.mdl",
	"models/slayn/arkaia/arkaia_requin_suspendu_2/arkaia_requin_suspendu_2.mdl",
	"models/slayn/arkaia/arkaia_rusted_chain_b/arkaia_rusted_chain_b.mdl",
	"models/slayn/arkaia/arkaia_sakura_big/arkaia_sakura_big.mdl",
	"models/slayn/arkaia/arkaia_sakura_big_2/arkaia_sakura_big_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_build_01a/arkaia_sm_cmn_build_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_build_01a_2/arkaia_sm_cmn_build_01a_2.mdl",
	"models/slayn/arkaia/arkaia_temple/arkaia_temple.mdl",
	"models/slayn/arkaia/arkaia_temple_3/arkaia_temple_3.mdl",
	"models/slayn/arkaia/arkaia_temple_4/arkaia_temple_4.mdl",
	"models/slayn/arkaia/arkaia_temple_5/arkaia_temple_5.mdl",
	"models/slayn/arkaia/arkaia_temple_7/arkaia_temple_7.mdl",
	"models/slayn/arkaia/arkaia_temple_8/arkaia_temple_8.mdl",
	"models/slayn/arkaia/arkaia_tm_fence1/arkaia_tm_fence1.mdl",
	"models/slayn/arkaia/arkaia_tree01x2/arkaia_tree01x2.mdl",
	"models/slayn/arkaia/arkaia_tree01x3/arkaia_tree01x3.mdl",
	"models/slayn/arkaia/arkaia_tree01x6/arkaia_tree01x6.mdl",
	"models/slayn/arkaia/arkaia_tree01x6_2/arkaia_tree01x6_2.mdl",
	"models/slayn/arkaia/arkaia_tree01x3/arkaia_tree01x3.mdl",
	"models/slayn/arkaia/arkaia_tree01x3_2/arkaia_tree01x3_2.mdl",
	"models/slayn/arkaia/arkaia_tree01x6/arkaia_tree01x6.mdl",
	"models/slayn/arkaia/arkaia_tree01x6_2/arkaia_tree01x6_2.mdl",
	"models/slayn/arkaia/arkaia_uchihamuraille/arkaia_uchihamuraille.mdl",
	"models/slayn/arkaia/arkaia_uchihamuraille_2/arkaia_uchihamuraille_2.mdl",
	"models/slayn/arkaia/arkaia_uchihatoit/arkaia_uchihatoit.mdl",
	"models/slayn/arkaia/arkaia_uchihatoit_2/arkaia_uchihatoit_2.mdl",
	"models/wildwest2/mines/props/minecart_track_01b.mdl",
	"models/wildwest2/mines/props/minecart_track_01c.mdl",
	"models/wildwest2/mines/props/minecart_track_01d.mdl",
	"models/wildwest2/mines/props/minecart_track_01e.mdl",
	"models/wildwest2/mines/props/minecart_track_02c.mdl",
	"models/wildwest2/mines/props/minecart_track_02d.mdl",
}

hook.Add("PopulatePropMenu", "ArkaiaDeco2_Spawnlist", function()
	local c_arkaia_deco2_objets = {}
	for _, mdl in ipairs(arkaia_deco2_objets) do table.insert(c_arkaia_deco2_objets, { type = "model", model = mdl }) end
	spawnmenu.AddPropCategory("arkaia_deco2_objets", "Arkaia Deco 2 - Objets", c_arkaia_deco2_objets, "icon16/box.png", 901, 0)

	local c_arkaia_deco2_mobilier = {}
	for _, mdl in ipairs(arkaia_deco2_mobilier) do table.insert(c_arkaia_deco2_mobilier, { type = "model", model = mdl }) end
	spawnmenu.AddPropCategory("arkaia_deco2_mobilier", "Arkaia Deco 2 - Mobilier", c_arkaia_deco2_mobilier, "icon16/table.png", 902, 0)

	local c_arkaia_deco2_structures = {}
	for _, mdl in ipairs(arkaia_deco2_structures) do table.insert(c_arkaia_deco2_structures, { type = "model", model = mdl }) end
	spawnmenu.AddPropCategory("arkaia_deco2_structures", "Arkaia Deco 2 - Structures", c_arkaia_deco2_structures, "icon16/bricks.png", 903, 0)

	local c_arkaia_deco2_batiments = {}
	for _, mdl in ipairs(arkaia_deco2_batiments) do table.insert(c_arkaia_deco2_batiments, { type = "model", model = mdl }) end
	spawnmenu.AddPropCategory("arkaia_deco2_batiments", "Arkaia Deco 2 - Batiments", c_arkaia_deco2_batiments, "icon16/building.png", 904, 0)

end)
