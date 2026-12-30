-- oink.industries
-- lua source: lua/autorun/client/arkaia_deco_spawnmenu.lua
-- Arkaia Deco : categorie spawnmenu (1288 props)
if SERVER then return end

local models = {
	"models/slayn/arkaia/arkaia_academie_rock_scale_01/arkaia_academie_rock_scale_01.mdl",
	"models/slayn/arkaia/arkaia_andon_post_lantern01_2/arkaia_andon_post_lantern01_2.mdl",
	"models/slayn/arkaia/arkaia_arene_porte_ext_d/arkaia_arene_porte_ext_d.mdl",
	"models/slayn/arkaia/arkaia_arene_porte_ext_g/arkaia_arene_porte_ext_g.mdl",
	"models/slayn/arkaia/arkaia_arene_porte_int_d/arkaia_arene_porte_int_d.mdl",
	"models/slayn/arkaia/arkaia_arene_porte_int_g/arkaia_arene_porte_int_g.mdl",
	"models/slayn/arkaia/arkaia_ark_al_detail_rock_06/arkaia_ark_al_detail_rock_06.mdl",
	"models/slayn/arkaia/arkaia_ark_ds_btherm_lockers_2/arkaia_ark_ds_btherm_lockers_2.mdl",
	"models/slayn/arkaia/arkaia_baby_grand_01/arkaia_baby_grand_01.mdl",
	"models/slayn/arkaia/arkaia_baby_grand_01_2/arkaia_baby_grand_01_2.mdl",
	"models/slayn/arkaia/arkaia_baby_grand_01_3/arkaia_baby_grand_01_3.mdl",
	"models/slayn/arkaia/arkaia_baby_grand_01_4/arkaia_baby_grand_01_4.mdl",
	"models/slayn/arkaia/arkaia_baby_grand_01_5/arkaia_baby_grand_01_5.mdl",
	"models/slayn/arkaia/arkaia_baby_grand_01_6/arkaia_baby_grand_01_6.mdl",
	"models/slayn/arkaia/arkaia_baby_grand_01_7/arkaia_baby_grand_01_7.mdl",
	"models/slayn/arkaia/arkaia_baby_grand_01_8/arkaia_baby_grand_01_8.mdl",
	"models/slayn/arkaia/arkaia_bamboo_barrier_128/arkaia_bamboo_barrier_128.mdl",
	"models/slayn/arkaia/arkaia_bamboo_barrier_128_2/arkaia_bamboo_barrier_128_2.mdl",
	"models/slayn/arkaia/arkaia_bamboo_barrier_256/arkaia_bamboo_barrier_256.mdl",
	"models/slayn/arkaia/arkaia_bamboo_barrier_256_2/arkaia_bamboo_barrier_256_2.mdl",
	"models/slayn/arkaia/arkaia_bamboo_barrier_256_3/arkaia_bamboo_barrier_256_3.mdl",
	"models/slayn/arkaia/arkaia_bamboo_card01_256/arkaia_bamboo_card01_256.mdl",
	"models/slayn/arkaia/arkaia_bamboo_cluster01_2/arkaia_bamboo_cluster01_2.mdl",
	"models/slayn/arkaia/arkaia_bamboo_cluster01_3/arkaia_bamboo_cluster01_3.mdl",
	"models/slayn/arkaia/arkaia_bamboo_cluster02_2/arkaia_bamboo_cluster02_2.mdl",
	"models/slayn/arkaia/arkaia_banner01_2/arkaia_banner01_2.mdl",
	"models/slayn/arkaia/arkaia_barrel1/arkaia_barrel1.mdl",
	"models/slayn/arkaia/arkaia_bench/arkaia_bench.mdl",
	"models/slayn/arkaia/arkaia_big_rock_detail_scale/arkaia_big_rock_detail_scale.mdl",
	"models/slayn/arkaia/arkaia_big_rock_detail_scale02/arkaia_big_rock_detail_scale02.mdl",
	"models/slayn/arkaia/arkaia_big_rock_detail_scale03/arkaia_big_rock_detail_scale03.mdl",
	"models/slayn/arkaia/arkaia_big_rock_detail_scale04/arkaia_big_rock_detail_scale04.mdl",
	"models/slayn/arkaia/arkaia_boat_anim/arkaia_boat_anim.mdl",
	"models/slayn/arkaia/arkaia_boat_static/arkaia_boat_static.mdl",
	"models/slayn/arkaia/arkaia_bookcase_132_01/arkaia_bookcase_132_01.mdl",
	"models/slayn/arkaia/arkaia_bookcase_132_01_10/arkaia_bookcase_132_01_10.mdl",
	"models/slayn/arkaia/arkaia_bookcase_132_01_2/arkaia_bookcase_132_01_2.mdl",
	"models/slayn/arkaia/arkaia_bookcase_132_01_3/arkaia_bookcase_132_01_3.mdl",
	"models/slayn/arkaia/arkaia_bookcase_132_01_4/arkaia_bookcase_132_01_4.mdl",
	"models/slayn/arkaia/arkaia_bookcase_132_01_5/arkaia_bookcase_132_01_5.mdl",
	"models/slayn/arkaia/arkaia_bookcase_132_01_6/arkaia_bookcase_132_01_6.mdl",
	"models/slayn/arkaia/arkaia_bookcase_132_01_7/arkaia_bookcase_132_01_7.mdl",
	"models/slayn/arkaia/arkaia_bookcase_132_01_8/arkaia_bookcase_132_01_8.mdl",
	"models/slayn/arkaia/arkaia_bookcase_132_01_9/arkaia_bookcase_132_01_9.mdl",
	"models/slayn/arkaia/arkaia_bookcase_132_02_2/arkaia_bookcase_132_02_2.mdl",
	"models/slayn/arkaia/arkaia_bookcase_132_02_3/arkaia_bookcase_132_02_3.mdl",
	"models/slayn/arkaia/arkaia_bookcase_132_02_4/arkaia_bookcase_132_02_4.mdl",
	"models/slayn/arkaia/arkaia_bookcase_132_03/arkaia_bookcase_132_03.mdl",
	"models/slayn/arkaia/arkaia_bookcase_132_03_2/arkaia_bookcase_132_03_2.mdl",
	"models/slayn/arkaia/arkaia_bookpile_01/arkaia_bookpile_01.mdl",
	"models/slayn/arkaia/arkaia_bookpile_01_2/arkaia_bookpile_01_2.mdl",
	"models/slayn/arkaia/arkaia_bookshelf1/arkaia_bookshelf1.mdl",
	"models/slayn/arkaia/arkaia_book_shelf01/arkaia_book_shelf01.mdl",
	"models/slayn/arkaia/arkaia_boulder1/arkaia_boulder1.mdl",
	"models/slayn/arkaia/arkaia_boulder1_large/arkaia_boulder1_large.mdl",
	"models/slayn/arkaia/arkaia_boulder1_medium/arkaia_boulder1_medium.mdl",
	"models/slayn/arkaia/arkaia_boulder2/arkaia_boulder2.mdl",
	"models/slayn/arkaia/arkaia_boulder2_large/arkaia_boulder2_large.mdl",
	"models/slayn/arkaia/arkaia_boulder3_large/arkaia_boulder3_large.mdl",
	"models/slayn/arkaia/arkaia_boulder4/arkaia_boulder4.mdl",
	"models/slayn/arkaia/arkaia_boulder4_large/arkaia_boulder4_large.mdl",
	"models/slayn/arkaia/arkaia_boulder5/arkaia_boulder5.mdl",
	"models/slayn/arkaia/arkaia_boulder5_medium/arkaia_boulder5_medium.mdl",
	"models/slayn/arkaia/arkaia_boulder6/arkaia_boulder6.mdl",
	"models/slayn/arkaia/arkaia_boulder_02_hdr/arkaia_boulder_02_hdr.mdl",
	"models/slayn/arkaia/arkaia_boulder_02_hq_hdr/arkaia_boulder_02_hq_hdr.mdl",
	"models/slayn/arkaia/arkaia_boulder_pile1/arkaia_boulder_pile1.mdl",
	"models/slayn/arkaia/arkaia_boulder_pile2/arkaia_boulder_pile2.mdl",
	"models/slayn/arkaia/arkaia_boxes_cluster_fv1/arkaia_boxes_cluster_fv1.mdl",
	"models/slayn/arkaia/arkaia_bushcluster02b_2/arkaia_bushcluster02b_2.mdl",
	"models/slayn/arkaia/arkaia_byoubu_paperscreen01/arkaia_byoubu_paperscreen01.mdl",
	"models/slayn/arkaia/arkaia_byoubu_paperscreen01_2/arkaia_byoubu_paperscreen01_2.mdl",
	"models/slayn/arkaia/arkaia_calligraphy_set01_2/arkaia_calligraphy_set01_2.mdl",
	"models/slayn/arkaia/arkaia_cardboard_box_set_01_2/arkaia_cardboard_box_set_01_2.mdl",
	"models/slayn/arkaia/arkaia_cardboard_box_set_01_3/arkaia_cardboard_box_set_01_3.mdl",
	"models/slayn/arkaia/arkaia_cardboard_box_set_02/arkaia_cardboard_box_set_02.mdl",
	"models/slayn/arkaia/arkaia_cart/arkaia_cart.mdl",
	"models/slayn/arkaia/arkaia_cave_brazier1/arkaia_cave_brazier1.mdl",
	"models/slayn/arkaia/arkaia_chandelier_01/arkaia_chandelier_01.mdl",
	"models/slayn/arkaia/arkaia_chandelier_01_2/arkaia_chandelier_01_2.mdl",
	"models/slayn/arkaia/arkaia_chandelier_01_3/arkaia_chandelier_01_3.mdl",
	"models/slayn/arkaia/arkaia_chandelier_01_4/arkaia_chandelier_01_4.mdl",
	"models/slayn/arkaia/arkaia_chandelier_01_5/arkaia_chandelier_01_5.mdl",
	"models/slayn/arkaia/arkaia_chandelier_01_6/arkaia_chandelier_01_6.mdl",
	"models/slayn/arkaia/arkaia_chandelier_01_7/arkaia_chandelier_01_7.mdl",
	"models/slayn/arkaia/arkaia_chandelier_01_8/arkaia_chandelier_01_8.mdl",
	"models/slayn/arkaia/arkaia_chandelier_01_9/arkaia_chandelier_01_9.mdl",
	"models/slayn/arkaia/arkaia_chandelier_scale/arkaia_chandelier_scale.mdl",
	"models/slayn/arkaia/arkaia_chariot/arkaia_chariot.mdl",
	"models/slayn/arkaia/arkaia_chariot_2/arkaia_chariot_2.mdl",
	"models/slayn/arkaia/arkaia_chariot_3/arkaia_chariot_3.mdl",
	"models/slayn/arkaia/arkaia_chariot_onepiece/arkaia_chariot_onepiece.mdl",
	"models/slayn/arkaia/arkaia_coathook_01/arkaia_coathook_01.mdl",
	"models/slayn/arkaia/arkaia_coffin_02/arkaia_coffin_02.mdl",
	"models/slayn/arkaia/arkaia_coffin_02_2/arkaia_coffin_02_2.mdl",
	"models/slayn/arkaia/arkaia_convert_1/arkaia_convert_1.mdl",
	"models/slayn/arkaia/arkaia_convert_4/arkaia_convert_4.mdl",
	"models/slayn/arkaia/arkaia_convert_5/arkaia_convert_5.mdl",
	"models/slayn/arkaia/arkaia_couch_01/arkaia_couch_01.mdl",
	"models/slayn/arkaia/arkaia_couch_01_2/arkaia_couch_01_2.mdl",
	"models/slayn/arkaia/arkaia_couch_01_3/arkaia_couch_01_3.mdl",
	"models/slayn/arkaia/arkaia_couch_01_4/arkaia_couch_01_4.mdl",
	"models/slayn/arkaia/arkaia_couch_01_5/arkaia_couch_01_5.mdl",
	"models/slayn/arkaia/arkaia_couch_01_6/arkaia_couch_01_6.mdl",
	"models/slayn/arkaia/arkaia_couch_01_7/arkaia_couch_01_7.mdl",
	"models/slayn/arkaia/arkaia_couch_01_8/arkaia_couch_01_8.mdl",
	"models/slayn/arkaia/arkaia_courtyard_column01b/arkaia_courtyard_column01b.mdl",
	"models/slayn/arkaia/arkaia_courtyard_column01c_2/arkaia_courtyard_column01c_2.mdl",
	"models/slayn/arkaia/arkaia_courtyard_column01d_2/arkaia_courtyard_column01d_2.mdl",
	"models/slayn/arkaia/arkaia_courtyard_wall_trim01_128/arkaia_courtyard_wall_trim01_128.mdl",
	"models/slayn/arkaia/arkaia_courtyard_wall_trim01_128_corner/arkaia_courtyard_wall_trim01_128_corner.mdl",
	"models/slayn/arkaia/arkaia_courtyard_wall_trim01_128_corner_raimei/arkaia_courtyard_wall_trim01_128_corner_raimei.mdl",
	"models/slayn/arkaia/arkaia_courtyard_wall_trim01_128_raimei/arkaia_courtyard_wall_trim01_128_raimei.mdl",
	"models/slayn/arkaia/arkaia_courtyard_window01a/arkaia_courtyard_window01a.mdl",
	"models/slayn/arkaia/arkaia_crafting_rock/arkaia_crafting_rock.mdl",
	"models/slayn/arkaia/arkaia_credits_paint/arkaia_credits_paint.mdl",
	"models/slayn/arkaia/arkaia_curtain_rework/arkaia_curtain_rework.mdl",
	"models/slayn/arkaia/arkaia_curtain_rework2/arkaia_curtain_rework2.mdl",
	"models/slayn/arkaia/arkaia_curtain_rework2_2/arkaia_curtain_rework2_2.mdl",
	"models/slayn/arkaia/arkaia_curtain_rework_2/arkaia_curtain_rework_2.mdl",
	"models/slayn/arkaia/arkaia_custom_rockbig/arkaia_custom_rockbig.mdl",
	"models/slayn/arkaia/arkaia_custom_rockbig_unlit/arkaia_custom_rockbig_unlit.mdl",
	"models/slayn/arkaia/arkaia_custom_rockbig_unlit02/arkaia_custom_rockbig_unlit02.mdl",
	"models/slayn/arkaia/arkaia_custom_rocksmall/arkaia_custom_rocksmall.mdl",
	"models/slayn/arkaia/arkaia_custom_rocksmall_unlit/arkaia_custom_rocksmall_unlit.mdl",
	"models/slayn/arkaia/arkaia_custom_rocksmall_unlit02/arkaia_custom_rocksmall_unlit02.mdl",
	"models/slayn/arkaia/arkaia_deadtree01/arkaia_deadtree01.mdl",
	"models/slayn/arkaia/arkaia_deadtree01_2/arkaia_deadtree01_2.mdl",
	"models/slayn/arkaia/arkaia_deadtree01_3/arkaia_deadtree01_3.mdl",
	"models/slayn/arkaia/arkaia_deadtree02/arkaia_deadtree02.mdl",
	"models/slayn/arkaia/arkaia_deadtree02_2/arkaia_deadtree02_2.mdl",
	"models/slayn/arkaia/arkaia_deadtree02_3/arkaia_deadtree02_3.mdl",
	"models/slayn/arkaia/arkaia_deco/arkaia_deco.mdl",
	"models/slayn/arkaia/arkaia_deco_0/arkaia_deco_0.mdl",
	"models/slayn/arkaia/arkaia_deco_0_2/arkaia_deco_0_2.mdl",
	"models/slayn/arkaia/arkaia_deco_0_3/arkaia_deco_0_3.mdl",
	"models/slayn/arkaia/arkaia_deco_1/arkaia_deco_1.mdl",
	"models/slayn/arkaia/arkaia_deco_10/arkaia_deco_10.mdl",
	"models/slayn/arkaia/arkaia_deco_10_2/arkaia_deco_10_2.mdl",
	"models/slayn/arkaia/arkaia_deco_10_3/arkaia_deco_10_3.mdl",
	"models/slayn/arkaia/arkaia_deco_11/arkaia_deco_11.mdl",
	"models/slayn/arkaia/arkaia_deco_11_2/arkaia_deco_11_2.mdl",
	"models/slayn/arkaia/arkaia_deco_12/arkaia_deco_12.mdl",
	"models/slayn/arkaia/arkaia_deco_12_2/arkaia_deco_12_2.mdl",
	"models/slayn/arkaia/arkaia_deco_13/arkaia_deco_13.mdl",
	"models/slayn/arkaia/arkaia_deco_13_2/arkaia_deco_13_2.mdl",
	"models/slayn/arkaia/arkaia_deco_13_3/arkaia_deco_13_3.mdl",
	"models/slayn/arkaia/arkaia_deco_14/arkaia_deco_14.mdl",
	"models/slayn/arkaia/arkaia_deco_14_2/arkaia_deco_14_2.mdl",
	"models/slayn/arkaia/arkaia_deco_15/arkaia_deco_15.mdl",
	"models/slayn/arkaia/arkaia_deco_15_2/arkaia_deco_15_2.mdl",
	"models/slayn/arkaia/arkaia_deco_16/arkaia_deco_16.mdl",
	"models/slayn/arkaia/arkaia_deco_16_2/arkaia_deco_16_2.mdl",
	"models/slayn/arkaia/arkaia_deco_17/arkaia_deco_17.mdl",
	"models/slayn/arkaia/arkaia_deco_17_2/arkaia_deco_17_2.mdl",
	"models/slayn/arkaia/arkaia_deco_18/arkaia_deco_18.mdl",
	"models/slayn/arkaia/arkaia_deco_18_2/arkaia_deco_18_2.mdl",
	"models/slayn/arkaia/arkaia_deco_19/arkaia_deco_19.mdl",
	"models/slayn/arkaia/arkaia_deco_19_2/arkaia_deco_19_2.mdl",
	"models/slayn/arkaia/arkaia_deco_1_2/arkaia_deco_1_2.mdl",
	"models/slayn/arkaia/arkaia_deco_1_3/arkaia_deco_1_3.mdl",
	"models/slayn/arkaia/arkaia_deco_2/arkaia_deco_2.mdl",
	"models/slayn/arkaia/arkaia_deco_20/arkaia_deco_20.mdl",
	"models/slayn/arkaia/arkaia_deco_20_2/arkaia_deco_20_2.mdl",
	"models/slayn/arkaia/arkaia_deco_21/arkaia_deco_21.mdl",
	"models/slayn/arkaia/arkaia_deco_22/arkaia_deco_22.mdl",
	"models/slayn/arkaia/arkaia_deco_22_2/arkaia_deco_22_2.mdl",
	"models/slayn/arkaia/arkaia_deco_22_3/arkaia_deco_22_3.mdl",
	"models/slayn/arkaia/arkaia_deco_23/arkaia_deco_23.mdl",
	"models/slayn/arkaia/arkaia_deco_23_2/arkaia_deco_23_2.mdl",
	"models/slayn/arkaia/arkaia_deco_23_3/arkaia_deco_23_3.mdl",
	"models/slayn/arkaia/arkaia_deco_24/arkaia_deco_24.mdl",
	"models/slayn/arkaia/arkaia_deco_24_2/arkaia_deco_24_2.mdl",
	"models/slayn/arkaia/arkaia_deco_24_3/arkaia_deco_24_3.mdl",
	"models/slayn/arkaia/arkaia_deco_25/arkaia_deco_25.mdl",
	"models/slayn/arkaia/arkaia_deco_25_2/arkaia_deco_25_2.mdl",
	"models/slayn/arkaia/arkaia_deco_25_3/arkaia_deco_25_3.mdl",
	"models/slayn/arkaia/arkaia_deco_26/arkaia_deco_26.mdl",
	"models/slayn/arkaia/arkaia_deco_26_2/arkaia_deco_26_2.mdl",
	"models/slayn/arkaia/arkaia_deco_27/arkaia_deco_27.mdl",
	"models/slayn/arkaia/arkaia_deco_27_2/arkaia_deco_27_2.mdl",
	"models/slayn/arkaia/arkaia_deco_28/arkaia_deco_28.mdl",
	"models/slayn/arkaia/arkaia_deco_28_2/arkaia_deco_28_2.mdl",
	"models/slayn/arkaia/arkaia_deco_28_3/arkaia_deco_28_3.mdl",
	"models/slayn/arkaia/arkaia_deco_29/arkaia_deco_29.mdl",
	"models/slayn/arkaia/arkaia_deco_2_2/arkaia_deco_2_2.mdl",
	"models/slayn/arkaia/arkaia_deco_2_3/arkaia_deco_2_3.mdl",
	"models/slayn/arkaia/arkaia_deco_3/arkaia_deco_3.mdl",
	"models/slayn/arkaia/arkaia_deco_30/arkaia_deco_30.mdl",
	"models/slayn/arkaia/arkaia_deco_30_2/arkaia_deco_30_2.mdl",
	"models/slayn/arkaia/arkaia_deco_31/arkaia_deco_31.mdl",
	"models/slayn/arkaia/arkaia_deco_31_2/arkaia_deco_31_2.mdl",
	"models/slayn/arkaia/arkaia_deco_32/arkaia_deco_32.mdl",
	"models/slayn/arkaia/arkaia_deco_32_2/arkaia_deco_32_2.mdl",
	"models/slayn/arkaia/arkaia_deco_32_3/arkaia_deco_32_3.mdl",
	"models/slayn/arkaia/arkaia_deco_33/arkaia_deco_33.mdl",
	"models/slayn/arkaia/arkaia_deco_33_2/arkaia_deco_33_2.mdl",
	"models/slayn/arkaia/arkaia_deco_33_3/arkaia_deco_33_3.mdl",
	"models/slayn/arkaia/arkaia_deco_34/arkaia_deco_34.mdl",
	"models/slayn/arkaia/arkaia_deco_34_2/arkaia_deco_34_2.mdl",
	"models/slayn/arkaia/arkaia_deco_35/arkaia_deco_35.mdl",
	"models/slayn/arkaia/arkaia_deco_37/arkaia_deco_37.mdl",
	"models/slayn/arkaia/arkaia_deco_38/arkaia_deco_38.mdl",
	"models/slayn/arkaia/arkaia_deco_38_2/arkaia_deco_38_2.mdl",
	"models/slayn/arkaia/arkaia_deco_39/arkaia_deco_39.mdl",
	"models/slayn/arkaia/arkaia_deco_3_2/arkaia_deco_3_2.mdl",
	"models/slayn/arkaia/arkaia_deco_3_3/arkaia_deco_3_3.mdl",
	"models/slayn/arkaia/arkaia_deco_4/arkaia_deco_4.mdl",
	"models/slayn/arkaia/arkaia_deco_40/arkaia_deco_40.mdl",
	"models/slayn/arkaia/arkaia_deco_40_2/arkaia_deco_40_2.mdl",
	"models/slayn/arkaia/arkaia_deco_40_3/arkaia_deco_40_3.mdl",
	"models/slayn/arkaia/arkaia_deco_41/arkaia_deco_41.mdl",
	"models/slayn/arkaia/arkaia_deco_41_2/arkaia_deco_41_2.mdl",
	"models/slayn/arkaia/arkaia_deco_42/arkaia_deco_42.mdl",
	"models/slayn/arkaia/arkaia_deco_42_2/arkaia_deco_42_2.mdl",
	"models/slayn/arkaia/arkaia_deco_43/arkaia_deco_43.mdl",
	"models/slayn/arkaia/arkaia_deco_43_2/arkaia_deco_43_2.mdl",
	"models/slayn/arkaia/arkaia_deco_43_3/arkaia_deco_43_3.mdl",
	"models/slayn/arkaia/arkaia_deco_44/arkaia_deco_44.mdl",
	"models/slayn/arkaia/arkaia_deco_44_2/arkaia_deco_44_2.mdl",
	"models/slayn/arkaia/arkaia_deco_44_3/arkaia_deco_44_3.mdl",
	"models/slayn/arkaia/arkaia_deco_45/arkaia_deco_45.mdl",
	"models/slayn/arkaia/arkaia_deco_45_2/arkaia_deco_45_2.mdl",
	"models/slayn/arkaia/arkaia_deco_46/arkaia_deco_46.mdl",
	"models/slayn/arkaia/arkaia_deco_46_2/arkaia_deco_46_2.mdl",
	"models/slayn/arkaia/arkaia_deco_46_3/arkaia_deco_46_3.mdl",
	"models/slayn/arkaia/arkaia_deco_47/arkaia_deco_47.mdl",
	"models/slayn/arkaia/arkaia_deco_47_2/arkaia_deco_47_2.mdl",
	"models/slayn/arkaia/arkaia_deco_48/arkaia_deco_48.mdl",
	"models/slayn/arkaia/arkaia_deco_48_2/arkaia_deco_48_2.mdl",
	"models/slayn/arkaia/arkaia_deco_48_3/arkaia_deco_48_3.mdl",
	"models/slayn/arkaia/arkaia_deco_49/arkaia_deco_49.mdl",
	"models/slayn/arkaia/arkaia_deco_49_2/arkaia_deco_49_2.mdl",
	"models/slayn/arkaia/arkaia_deco_49_3/arkaia_deco_49_3.mdl",
	"models/slayn/arkaia/arkaia_deco_4_2/arkaia_deco_4_2.mdl",
	"models/slayn/arkaia/arkaia_deco_4_3/arkaia_deco_4_3.mdl",
	"models/slayn/arkaia/arkaia_deco_5/arkaia_deco_5.mdl",
	"models/slayn/arkaia/arkaia_deco_50/arkaia_deco_50.mdl",
	"models/slayn/arkaia/arkaia_deco_50_2/arkaia_deco_50_2.mdl",
	"models/slayn/arkaia/arkaia_deco_50_3/arkaia_deco_50_3.mdl",
	"models/slayn/arkaia/arkaia_deco_51/arkaia_deco_51.mdl",
	"models/slayn/arkaia/arkaia_deco_51_2/arkaia_deco_51_2.mdl",
	"models/slayn/arkaia/arkaia_deco_51_3/arkaia_deco_51_3.mdl",
	"models/slayn/arkaia/arkaia_deco_52/arkaia_deco_52.mdl",
	"models/slayn/arkaia/arkaia_deco_52_2/arkaia_deco_52_2.mdl",
	"models/slayn/arkaia/arkaia_deco_53/arkaia_deco_53.mdl",
	"models/slayn/arkaia/arkaia_deco_53_2/arkaia_deco_53_2.mdl",
	"models/slayn/arkaia/arkaia_deco_54/arkaia_deco_54.mdl",
	"models/slayn/arkaia/arkaia_deco_54_2/arkaia_deco_54_2.mdl",
	"models/slayn/arkaia/arkaia_deco_54_3/arkaia_deco_54_3.mdl",
	"models/slayn/arkaia/arkaia_deco_55/arkaia_deco_55.mdl",
	"models/slayn/arkaia/arkaia_deco_55_2/arkaia_deco_55_2.mdl",
	"models/slayn/arkaia/arkaia_deco_55_3/arkaia_deco_55_3.mdl",
	"models/slayn/arkaia/arkaia_deco_56/arkaia_deco_56.mdl",
	"models/slayn/arkaia/arkaia_deco_56_2/arkaia_deco_56_2.mdl",
	"models/slayn/arkaia/arkaia_deco_56_3/arkaia_deco_56_3.mdl",
	"models/slayn/arkaia/arkaia_deco_57/arkaia_deco_57.mdl",
	"models/slayn/arkaia/arkaia_deco_57_2/arkaia_deco_57_2.mdl",
	"models/slayn/arkaia/arkaia_deco_58/arkaia_deco_58.mdl",
	"models/slayn/arkaia/arkaia_deco_58_2/arkaia_deco_58_2.mdl",
	"models/slayn/arkaia/arkaia_deco_59/arkaia_deco_59.mdl",
	"models/slayn/arkaia/arkaia_deco_5_2/arkaia_deco_5_2.mdl",
	"models/slayn/arkaia/arkaia_deco_5_3/arkaia_deco_5_3.mdl",
	"models/slayn/arkaia/arkaia_deco_6/arkaia_deco_6.mdl",
	"models/slayn/arkaia/arkaia_deco_60/arkaia_deco_60.mdl",
	"models/slayn/arkaia/arkaia_deco_61/arkaia_deco_61.mdl",
	"models/slayn/arkaia/arkaia_deco_62/arkaia_deco_62.mdl",
	"models/slayn/arkaia/arkaia_deco_63/arkaia_deco_63.mdl",
	"models/slayn/arkaia/arkaia_deco_63_2/arkaia_deco_63_2.mdl",
	"models/slayn/arkaia/arkaia_deco_64/arkaia_deco_64.mdl",
	"models/slayn/arkaia/arkaia_deco_64_2/arkaia_deco_64_2.mdl",
	"models/slayn/arkaia/arkaia_deco_65/arkaia_deco_65.mdl",
	"models/slayn/arkaia/arkaia_deco_65_2/arkaia_deco_65_2.mdl",
	"models/slayn/arkaia/arkaia_deco_66/arkaia_deco_66.mdl",
	"models/slayn/arkaia/arkaia_deco_66_2/arkaia_deco_66_2.mdl",
	"models/slayn/arkaia/arkaia_deco_67/arkaia_deco_67.mdl",
	"models/slayn/arkaia/arkaia_deco_68/arkaia_deco_68.mdl",
	"models/slayn/arkaia/arkaia_deco_68_2/arkaia_deco_68_2.mdl",
	"models/slayn/arkaia/arkaia_deco_69/arkaia_deco_69.mdl",
	"models/slayn/arkaia/arkaia_deco_69_2/arkaia_deco_69_2.mdl",
	"models/slayn/arkaia/arkaia_deco_6_2/arkaia_deco_6_2.mdl",
	"models/slayn/arkaia/arkaia_deco_6_3/arkaia_deco_6_3.mdl",
	"models/slayn/arkaia/arkaia_deco_7/arkaia_deco_7.mdl",
	"models/slayn/arkaia/arkaia_deco_70/arkaia_deco_70.mdl",
	"models/slayn/arkaia/arkaia_deco_71/arkaia_deco_71.mdl",
	"models/slayn/arkaia/arkaia_deco_71_2/arkaia_deco_71_2.mdl",
	"models/slayn/arkaia/arkaia_deco_72/arkaia_deco_72.mdl",
	"models/slayn/arkaia/arkaia_deco_73/arkaia_deco_73.mdl",
	"models/slayn/arkaia/arkaia_deco_74/arkaia_deco_74.mdl",
	"models/slayn/arkaia/arkaia_deco_78/arkaia_deco_78.mdl",
	"models/slayn/arkaia/arkaia_deco_7_2/arkaia_deco_7_2.mdl",
	"models/slayn/arkaia/arkaia_deco_7_3/arkaia_deco_7_3.mdl",
	"models/slayn/arkaia/arkaia_deco_8/arkaia_deco_8.mdl",
	"models/slayn/arkaia/arkaia_deco_81/arkaia_deco_81.mdl",
	"models/slayn/arkaia/arkaia_deco_82/arkaia_deco_82.mdl",
	"models/slayn/arkaia/arkaia_deco_83/arkaia_deco_83.mdl",
	"models/slayn/arkaia/arkaia_deco_9/arkaia_deco_9.mdl",
	"models/slayn/arkaia/arkaia_deer_scare01/arkaia_deer_scare01.mdl",
	"models/slayn/arkaia/arkaia_desk_office_a/arkaia_desk_office_a.mdl",
	"models/slayn/arkaia/arkaia_detailssss_1/arkaia_detailssss_1.mdl",
	"models/slayn/arkaia/arkaia_detailssss_11/arkaia_detailssss_11.mdl",
	"models/slayn/arkaia/arkaia_detailssss_11_2/arkaia_detailssss_11_2.mdl",
	"models/slayn/arkaia/arkaia_detailssss_16/arkaia_detailssss_16.mdl",
	"models/slayn/arkaia/arkaia_detailssss_17/arkaia_detailssss_17.mdl",
	"models/slayn/arkaia/arkaia_detailssss_2/arkaia_detailssss_2.mdl",
	"models/slayn/arkaia/arkaia_detailssss_21/arkaia_detailssss_21.mdl",
	"models/slayn/arkaia/arkaia_detailssss_22/arkaia_detailssss_22.mdl",
	"models/slayn/arkaia/arkaia_detailssss_3/arkaia_detailssss_3.mdl",
	"models/slayn/arkaia/arkaia_detailssss_4/arkaia_detailssss_4.mdl",
	"models/slayn/arkaia/arkaia_detailssss_5/arkaia_detailssss_5.mdl",
	"models/slayn/arkaia/arkaia_details_20/arkaia_details_20.mdl",
	"models/slayn/arkaia/arkaia_details_20_2/arkaia_details_20_2.mdl",
	"models/slayn/arkaia/arkaia_details_20_3/arkaia_details_20_3.mdl",
	"models/slayn/arkaia/arkaia_details_29/arkaia_details_29.mdl",
	"models/slayn/arkaia/arkaia_details_32/arkaia_details_32.mdl",
	"models/slayn/arkaia/arkaia_details_33/arkaia_details_33.mdl",
	"models/slayn/arkaia/arkaia_details_34/arkaia_details_34.mdl",
	"models/slayn/arkaia/arkaia_details_36/arkaia_details_36.mdl",
	"models/slayn/arkaia/arkaia_details_37/arkaia_details_37.mdl",
	"models/slayn/arkaia/arkaia_details_37_2/arkaia_details_37_2.mdl",
	"models/slayn/arkaia/arkaia_details_37_3/arkaia_details_37_3.mdl",
	"models/slayn/arkaia/arkaia_details_37_4/arkaia_details_37_4.mdl",
	"models/slayn/arkaia/arkaia_details_38/arkaia_details_38.mdl",
	"models/slayn/arkaia/arkaia_details_38_2/arkaia_details_38_2.mdl",
	"models/slayn/arkaia/arkaia_details_38_3/arkaia_details_38_3.mdl",
	"models/slayn/arkaia/arkaia_details_44/arkaia_details_44.mdl",
	"models/slayn/arkaia/arkaia_details_44_2/arkaia_details_44_2.mdl",
	"models/slayn/arkaia/arkaia_details_45/arkaia_details_45.mdl",
	"models/slayn/arkaia/arkaia_details_6/arkaia_details_6.mdl",
	"models/slayn/arkaia/arkaia_details_6_2/arkaia_details_6_2.mdl",
	"models/slayn/arkaia/arkaia_detail_0_15/arkaia_detail_0_15.mdl",
	"models/slayn/arkaia/arkaia_detail_0_16/arkaia_detail_0_16.mdl",
	"models/slayn/arkaia/arkaia_detail_0_17/arkaia_detail_0_17.mdl",
	"models/slayn/arkaia/arkaia_detail_11_2/arkaia_detail_11_2.mdl",
	"models/slayn/arkaia/arkaia_detail_12_2/arkaia_detail_12_2.mdl",
	"models/slayn/arkaia/arkaia_detail_13_2/arkaia_detail_13_2.mdl",
	"models/slayn/arkaia/arkaia_detail_13_3/arkaia_detail_13_3.mdl",
	"models/slayn/arkaia/arkaia_detail_14_2/arkaia_detail_14_2.mdl",
	"models/slayn/arkaia/arkaia_detail_17_2/arkaia_detail_17_2.mdl",
	"models/slayn/arkaia/arkaia_detail_18_2/arkaia_detail_18_2.mdl",
	"models/slayn/arkaia/arkaia_detail_19_2/arkaia_detail_19_2.mdl",
	"models/slayn/arkaia/arkaia_detail_20_2/arkaia_detail_20_2.mdl",
	"models/slayn/arkaia/arkaia_detail_21_2/arkaia_detail_21_2.mdl",
	"models/slayn/arkaia/arkaia_detail_21_3/arkaia_detail_21_3.mdl",
	"models/slayn/arkaia/arkaia_detail_23_2/arkaia_detail_23_2.mdl",
	"models/slayn/arkaia/arkaia_detail_25_2/arkaia_detail_25_2.mdl",
	"models/slayn/arkaia/arkaia_detail_277/arkaia_detail_277.mdl",
	"models/slayn/arkaia/arkaia_detail_278/arkaia_detail_278.mdl",
	"models/slayn/arkaia/arkaia_detail_279/arkaia_detail_279.mdl",
	"models/slayn/arkaia/arkaia_detail_2_2/arkaia_detail_2_2.mdl",
	"models/slayn/arkaia/arkaia_detail_31_2/arkaia_detail_31_2.mdl",
	"models/slayn/arkaia/arkaia_detail_32_2/arkaia_detail_32_2.mdl",
	"models/slayn/arkaia/arkaia_detail_33_2/arkaia_detail_33_2.mdl",
	"models/slayn/arkaia/arkaia_detail_34_2/arkaia_detail_34_2.mdl",
	"models/slayn/arkaia/arkaia_detail_35_2/arkaia_detail_35_2.mdl",
	"models/slayn/arkaia/arkaia_detail_36_2/arkaia_detail_36_2.mdl",
	"models/slayn/arkaia/arkaia_detail_39_2/arkaia_detail_39_2.mdl",
	"models/slayn/arkaia/arkaia_detail_3_2/arkaia_detail_3_2.mdl",
	"models/slayn/arkaia/arkaia_detail_44_2/arkaia_detail_44_2.mdl",
	"models/slayn/arkaia/arkaia_detail_47_2/arkaia_detail_47_2.mdl",
	"models/slayn/arkaia/arkaia_detail_49_2/arkaia_detail_49_2.mdl",
	"models/slayn/arkaia/arkaia_detail_4_2/arkaia_detail_4_2.mdl",
	"models/slayn/arkaia/arkaia_detail_50_2/arkaia_detail_50_2.mdl",
	"models/slayn/arkaia/arkaia_detail_51_2/arkaia_detail_51_2.mdl",
	"models/slayn/arkaia/arkaia_detail_52_2/arkaia_detail_52_2.mdl",
	"models/slayn/arkaia/arkaia_detail_55_2/arkaia_detail_55_2.mdl",
	"models/slayn/arkaia/arkaia_detail_56_2/arkaia_detail_56_2.mdl",
	"models/slayn/arkaia/arkaia_detail_57_2/arkaia_detail_57_2.mdl",
	"models/slayn/arkaia/arkaia_detail_58_2/arkaia_detail_58_2.mdl",
	"models/slayn/arkaia/arkaia_detail_5_2/arkaia_detail_5_2.mdl",
	"models/slayn/arkaia/arkaia_detail_5_3/arkaia_detail_5_3.mdl",
	"models/slayn/arkaia/arkaia_detail_60_2/arkaia_detail_60_2.mdl",
	"models/slayn/arkaia/arkaia_detail_62_2/arkaia_detail_62_2.mdl",
	"models/slayn/arkaia/arkaia_detail_6_2/arkaia_detail_6_2.mdl",
	"models/slayn/arkaia/arkaia_detail_71_2/arkaia_detail_71_2.mdl",
	"models/slayn/arkaia/arkaia_detail_77_2/arkaia_detail_77_2.mdl",
	"models/slayn/arkaia/arkaia_detail_7_2/arkaia_detail_7_2.mdl",
	"models/slayn/arkaia/arkaia_detail_7_3/arkaia_detail_7_3.mdl",
	"models/slayn/arkaia/arkaia_detail_82_2/arkaia_detail_82_2.mdl",
	"models/slayn/arkaia/arkaia_detail_84_2/arkaia_detail_84_2.mdl",
	"models/slayn/arkaia/arkaia_detail_85_2/arkaia_detail_85_2.mdl",
	"models/slayn/arkaia/arkaia_detail_89_2/arkaia_detail_89_2.mdl",
	"models/slayn/arkaia/arkaia_detail_props027/arkaia_detail_props027.mdl",
	"models/slayn/arkaia/arkaia_detail_props185/arkaia_detail_props185.mdl",
	"models/slayn/arkaia/arkaia_detail_props185_0/arkaia_detail_props185_0.mdl",
	"models/slayn/arkaia/arkaia_detail_props359/arkaia_detail_props359.mdl",
	"models/slayn/arkaia/arkaia_detail_props376_0/arkaia_detail_props376_0.mdl",
	"models/slayn/arkaia/arkaia_detail_props377_3/arkaia_detail_props377_3.mdl",
	"models/slayn/arkaia/arkaia_detail_salamandre_pierre_1/arkaia_detail_salamandre_pierre_1.mdl",
	"models/slayn/arkaia/arkaia_detail_salamandre_pierre_2/arkaia_detail_salamandre_pierre_2.mdl",
	"models/slayn/arkaia/arkaia_docks_2/arkaia_docks_2.mdl",
	"models/slayn/arkaia/arkaia_doorframe_01/arkaia_doorframe_01.mdl",
	"models/slayn/arkaia/arkaia_doorframe_01_2/arkaia_doorframe_01_2.mdl",
	"models/slayn/arkaia/arkaia_doorframe_01_door_01a/arkaia_doorframe_01_door_01a.mdl",
	"models/slayn/arkaia/arkaia_doorframe_01_door_01a_2/arkaia_doorframe_01_door_01a_2.mdl",
	"models/slayn/arkaia/arkaia_doorframe_01_door_01a_3/arkaia_doorframe_01_door_01a_3.mdl",
	"models/slayn/arkaia/arkaia_doorframe_01_door_01a_4/arkaia_doorframe_01_door_01a_4.mdl",
	"models/slayn/arkaia/arkaia_doorframe_01_door_01a_5/arkaia_doorframe_01_door_01a_5.mdl",
	"models/slayn/arkaia/arkaia_doorframe_01_door_01a_6/arkaia_doorframe_01_door_01a_6.mdl",
	"models/slayn/arkaia/arkaia_doorframe_01_door_01a_7/arkaia_doorframe_01_door_01a_7.mdl",
	"models/slayn/arkaia/arkaia_doorframe_02a/arkaia_doorframe_02a.mdl",
	"models/slayn/arkaia/arkaia_doorframe_02a_2/arkaia_doorframe_02a_2.mdl",
	"models/slayn/arkaia/arkaia_doorframe_02a_3/arkaia_doorframe_02a_3.mdl",
	"models/slayn/arkaia/arkaia_doorframe_02a_4/arkaia_doorframe_02a_4.mdl",
	"models/slayn/arkaia/arkaia_doorframe_02a_5/arkaia_doorframe_02a_5.mdl",
	"models/slayn/arkaia/arkaia_doorframe_02a_6/arkaia_doorframe_02a_6.mdl",
	"models/slayn/arkaia/arkaia_doorframe_02a_7/arkaia_doorframe_02a_7.mdl",
	"models/slayn/arkaia/arkaia_doorframe_02a_8/arkaia_doorframe_02a_8.mdl",
	"models/slayn/arkaia/arkaia_door_01a_hdr/arkaia_door_01a_hdr.mdl",
	"models/slayn/arkaia/arkaia_doton_caillou_x/arkaia_doton_caillou_x.mdl",
	"models/slayn/arkaia/arkaia_doton_stone/arkaia_doton_stone.mdl",
	"models/slayn/arkaia/arkaia_doton_stone_goodorigin/arkaia_doton_stone_goodorigin.mdl",
	"models/slayn/arkaia/arkaia_doton_stone_small/arkaia_doton_stone_small.mdl",
	"models/slayn/arkaia/arkaia_dust_kasbah_flat_stones_cluster_01/arkaia_dust_kasbah_flat_stones_cluster_01.mdl",
	"models/slayn/arkaia/arkaia_dust_kasbah_flat_stones_cluster_02/arkaia_dust_kasbah_flat_stones_cluster_02.mdl",
	"models/slayn/arkaia/arkaia_dust_kasbah_small_rock_02/arkaia_dust_kasbah_small_rock_02.mdl",
	"models/slayn/arkaia/arkaia_d_5_0/arkaia_d_5_0.mdl",
	"models/slayn/arkaia/arkaia_embassy_sofa/arkaia_embassy_sofa.mdl",
	"models/slayn/arkaia/arkaia_estate_kage_p2_2/arkaia_estate_kage_p2_2.mdl",
	"models/slayn/arkaia/arkaia_fencewarehouse_rail_64_2/arkaia_fencewarehouse_rail_64_2.mdl",
	"models/slayn/arkaia/arkaia_fence_fv1/arkaia_fence_fv1.mdl",
	"models/slayn/arkaia/arkaia_fence_fv1_var1/arkaia_fence_fv1_var1.mdl",
	"models/slayn/arkaia/arkaia_fence_gen1/arkaia_fence_gen1.mdl",
	"models/slayn/arkaia/arkaia_fireplace_01_10/arkaia_fireplace_01_10.mdl",
	"models/slayn/arkaia/arkaia_fireplace_01_2/arkaia_fireplace_01_2.mdl",
	"models/slayn/arkaia/arkaia_fireplace_01_3/arkaia_fireplace_01_3.mdl",
	"models/slayn/arkaia/arkaia_fireplace_01_4/arkaia_fireplace_01_4.mdl",
	"models/slayn/arkaia/arkaia_fireplace_01_5/arkaia_fireplace_01_5.mdl",
	"models/slayn/arkaia/arkaia_fireplace_01_6/arkaia_fireplace_01_6.mdl",
	"models/slayn/arkaia/arkaia_fireplace_01_7/arkaia_fireplace_01_7.mdl",
	"models/slayn/arkaia/arkaia_fireplace_01_8/arkaia_fireplace_01_8.mdl",
	"models/slayn/arkaia/arkaia_fireplace_01_9/arkaia_fireplace_01_9.mdl",
	"models/slayn/arkaia/arkaia_fireplace_3/arkaia_fireplace_3.mdl",
	"models/slayn/arkaia/arkaia_fireplace_4/arkaia_fireplace_4.mdl",
	"models/slayn/arkaia/arkaia_fireplace_logs/arkaia_fireplace_logs.mdl",
	"models/slayn/arkaia/arkaia_fireplace_logs_2/arkaia_fireplace_logs_2.mdl",
	"models/slayn/arkaia/arkaia_fireplace_logs_3/arkaia_fireplace_logs_3.mdl",
	"models/slayn/arkaia/arkaia_fireplace_logs_4/arkaia_fireplace_logs_4.mdl",
	"models/slayn/arkaia/arkaia_flagsenju/arkaia_flagsenju.mdl",
	"models/slayn/arkaia/arkaia_flag_konoha_3/arkaia_flag_konoha_3.mdl",
	"models/slayn/arkaia/arkaia_flag_suna_3/arkaia_flag_suna_3.mdl",
	"models/slayn/arkaia/arkaia_flesh_rock/arkaia_flesh_rock.mdl",
	"models/slayn/arkaia/arkaia_flesh_rock_002/arkaia_flesh_rock_002.mdl",
	"models/slayn/arkaia/arkaia_flesh_rock_005/arkaia_flesh_rock_005.mdl",
	"models/slayn/arkaia/arkaia_flower/arkaia_flower.mdl",
	"models/slayn/arkaia/arkaia_flower05_2/arkaia_flower05_2.mdl",
	"models/slayn/arkaia/arkaia_foliage_ivy_01/arkaia_foliage_ivy_01.mdl",
	"models/slayn/arkaia/arkaia_forest_rock006b/arkaia_forest_rock006b.mdl",
	"models/slayn/arkaia/arkaia_forest_rock_1/arkaia_forest_rock_1.mdl",
	"models/slayn/arkaia/arkaia_frog/arkaia_frog.mdl",
	"models/slayn/arkaia/arkaia_front_doors_02/arkaia_front_doors_02.mdl",
	"models/slayn/arkaia/arkaia_gardening_tools/arkaia_gardening_tools.mdl",
	"models/slayn/arkaia/arkaia_gargoyle_01/arkaia_gargoyle_01.mdl",
	"models/slayn/arkaia/arkaia_gargoyle_01_2/arkaia_gargoyle_01_2.mdl",
	"models/slayn/arkaia/arkaia_gate_gen1/arkaia_gate_gen1.mdl",
	"models/slayn/arkaia/arkaia_gate_statue_2/arkaia_gate_statue_2.mdl",
	"models/slayn/arkaia/arkaia_gate_statue_3/arkaia_gate_statue_3.mdl",
	"models/slayn/arkaia/arkaia_gong01/arkaia_gong01.mdl",
	"models/slayn/arkaia/arkaia_goshintou_paper_lantern01/arkaia_goshintou_paper_lantern01.mdl",
	"models/slayn/arkaia/arkaia_grass1/arkaia_grass1.mdl",
	"models/slayn/arkaia/arkaia_grass_03/arkaia_grass_03.mdl",
	"models/slayn/arkaia/arkaia_gravestone_06/arkaia_gravestone_06.mdl",
	"models/slayn/arkaia/arkaia_gravestone_08_2/arkaia_gravestone_08_2.mdl",
	"models/slayn/arkaia/arkaia_group_optimisation_trees_55/arkaia_group_optimisation_trees_55.mdl",
	"models/slayn/arkaia/arkaia_hanging_lantern01_2/arkaia_hanging_lantern01_2.mdl",
	"models/slayn/arkaia/arkaia_hanging_lantern02_2/arkaia_hanging_lantern02_2.mdl",
	"models/slayn/arkaia/arkaia_hanging_rope_lanterns01/arkaia_hanging_rope_lanterns01.mdl",
	"models/slayn/arkaia/arkaia_hill_stairs_gen1/arkaia_hill_stairs_gen1.mdl",
	"models/slayn/arkaia/arkaia_house_door_fv1/arkaia_house_door_fv1.mdl",
	"models/slayn/arkaia/arkaia_house_fv1/arkaia_house_fv1.mdl",
	"models/slayn/arkaia/arkaia_house_fv1_interior/arkaia_house_fv1_interior.mdl",
	"models/slayn/arkaia/arkaia_house_fv1_props/arkaia_house_fv1_props.mdl",
	"models/slayn/arkaia/arkaia_house_fv1_props2/arkaia_house_fv1_props2.mdl",
	"models/slayn/arkaia/arkaia_incubator/arkaia_incubator.mdl",
	"models/slayn/arkaia/arkaia_ivy_01/arkaia_ivy_01.mdl",
	"models/slayn/arkaia/arkaia_japanese_bridge01_2/arkaia_japanese_bridge01_2.mdl",
	"models/slayn/arkaia/arkaia_japanese_bridge02/arkaia_japanese_bridge02.mdl",
	"models/slayn/arkaia/arkaia_japanese_bridge02_roof/arkaia_japanese_bridge02_roof.mdl",
	"models/slayn/arkaia/arkaia_japanese_bridge02_roof_spine/arkaia_japanese_bridge02_roof_spine.mdl",
	"models/slayn/arkaia/arkaia_japanese_bridge02_roof_underside/arkaia_japanese_bridge02_roof_underside.mdl",
	"models/slayn/arkaia/arkaia_japanese_lantern01_2/arkaia_japanese_lantern01_2.mdl",
	"models/slayn/arkaia/arkaia_japanese_pine001/arkaia_japanese_pine001.mdl",
	"models/slayn/arkaia/arkaia_japanese_pine001b/arkaia_japanese_pine001b.mdl",
	"models/slayn/arkaia/arkaia_japanese_pine001b_lg_2/arkaia_japanese_pine001b_lg_2.mdl",
	"models/slayn/arkaia/arkaia_japanese_pine001_lg/arkaia_japanese_pine001_lg.mdl",
	"models/slayn/arkaia/arkaia_japanese_pine002_2/arkaia_japanese_pine002_2.mdl",
	"models/slayn/arkaia/arkaia_japanese_pine002_lg/arkaia_japanese_pine002_lg.mdl",
	"models/slayn/arkaia/arkaia_japanese_stool01/arkaia_japanese_stool01.mdl",
	"models/slayn/arkaia/arkaia_kaizeir_modelshop_op2/arkaia_kaizeir_modelshop_op2.mdl",
	"models/slayn/arkaia/arkaia_katana_stand01/arkaia_katana_stand01.mdl",
	"models/slayn/arkaia/arkaia_keylocker_2/arkaia_keylocker_2.mdl",
	"models/slayn/arkaia/arkaia_kl_bookcase/arkaia_kl_bookcase.mdl",
	"models/slayn/arkaia/arkaia_ks_prison_rescale_little_rock/arkaia_ks_prison_rescale_little_rock.mdl",
	"models/slayn/arkaia/arkaia_ladder_gen1/arkaia_ladder_gen1.mdl",
	"models/slayn/arkaia/arkaia_land_flags/arkaia_land_flags.mdl",
	"models/slayn/arkaia/arkaia_land_flags_2/arkaia_land_flags_2.mdl",
	"models/slayn/arkaia/arkaia_land_flags_3/arkaia_land_flags_3.mdl",
	"models/slayn/arkaia/arkaia_land_flags_4/arkaia_land_flags_4.mdl",
	"models/slayn/arkaia/arkaia_lantern_gen1/arkaia_lantern_gen1.mdl",
	"models/slayn/arkaia/arkaia_lantern_iii/arkaia_lantern_iii.mdl",
	"models/slayn/arkaia/arkaia_lantern_rope/arkaia_lantern_rope.mdl",
	"models/slayn/arkaia/arkaia_lantern_small_stone/arkaia_lantern_small_stone.mdl",
	"models/slayn/arkaia/arkaia_lantern_stone_08/arkaia_lantern_stone_08.mdl",
	"models/slayn/arkaia/arkaia_lightbox_fv1/arkaia_lightbox_fv1.mdl",
	"models/slayn/arkaia/arkaia_loup_pui/arkaia_loup_pui.mdl",
	"models/slayn/arkaia/arkaia_mapcontent_44/arkaia_mapcontent_44.mdl",
	"models/slayn/arkaia/arkaia_mapcontent_46/arkaia_mapcontent_46.mdl",
	"models/slayn/arkaia/arkaia_map_model_4/arkaia_map_model_4.mdl",
	"models/slayn/arkaia/arkaia_messageboard/arkaia_messageboard.mdl",
	"models/slayn/arkaia/arkaia_mur_pierre_1_static/arkaia_mur_pierre_1_static.mdl",
	"models/slayn/arkaia/arkaia_obon_lantern01/arkaia_obon_lantern01.mdl",
	"models/slayn/arkaia/arkaia_obon_lantern01_large_2/arkaia_obon_lantern01_large_2.mdl",
	"models/slayn/arkaia/arkaia_obon_lantern01_sm/arkaia_obon_lantern01_sm.mdl",
	"models/slayn/arkaia/arkaia_ornamental_stone_trim_32x256/arkaia_ornamental_stone_trim_32x256.mdl",
	"models/slayn/arkaia/arkaia_ot_rock15/arkaia_ot_rock15.mdl",
	"models/slayn/arkaia/arkaia_painting_02/arkaia_painting_02.mdl",
	"models/slayn/arkaia/arkaia_painting_02_2/arkaia_painting_02_2.mdl",
	"models/slayn/arkaia/arkaia_painting_04/arkaia_painting_04.mdl",
	"models/slayn/arkaia/arkaia_painting_05/arkaia_painting_05.mdl",
	"models/slayn/arkaia/arkaia_painting_05_2/arkaia_painting_05_2.mdl",
	"models/slayn/arkaia/arkaia_painting_06/arkaia_painting_06.mdl",
	"models/slayn/arkaia/arkaia_painting_06_2/arkaia_painting_06_2.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_1_d_3/arkaia_palais_porte_1_d_3.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_1_g_3/arkaia_palais_porte_1_g_3.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_principale_d_3/arkaia_palais_porte_principale_d_3.mdl",
	"models/slayn/arkaia/arkaia_palais_porte_principale_g_3/arkaia_palais_porte_principale_g_3.mdl",
	"models/slayn/arkaia/arkaia_para_table_01/arkaia_para_table_01.mdl",
	"models/slayn/arkaia/arkaia_path_fv1/arkaia_path_fv1.mdl",
	"models/slayn/arkaia/arkaia_path_fv2/arkaia_path_fv2.mdl",
	"models/slayn/arkaia/arkaia_pdwindow/arkaia_pdwindow.mdl",
	"models/slayn/arkaia/arkaia_pierre_grande/arkaia_pierre_grande.mdl",
	"models/slayn/arkaia/arkaia_pierre_moyene/arkaia_pierre_moyene.mdl",
	"models/slayn/arkaia/arkaia_pierre_petite/arkaia_pierre_petite.mdl",
	"models/slayn/arkaia/arkaia_pot1/arkaia_pot1.mdl",
	"models/slayn/arkaia/arkaia_pot2/arkaia_pot2.mdl",
	"models/slayn/arkaia/arkaia_pot3/arkaia_pot3.mdl",
	"models/slayn/arkaia/arkaia_prison_rescale_little_rock/arkaia_prison_rescale_little_rock.mdl",
	"models/slayn/arkaia/arkaia_props_rock_12/arkaia_props_rock_12.mdl",
	"models/slayn/arkaia/arkaia_props_rock_14/arkaia_props_rock_14.mdl",
	"models/slayn/arkaia/arkaia_props_rock_16/arkaia_props_rock_16.mdl",
	"models/slayn/arkaia/arkaia_props_rock_8/arkaia_props_rock_8.mdl",
	"models/slayn/arkaia/arkaia_prop_dynamic_rocks013_mat7_phy/arkaia_prop_dynamic_rocks013_mat7_phy.mdl",
	"models/slayn/arkaia/arkaia_prop_dynamic_rocks013_mat8_phy/arkaia_prop_dynamic_rocks013_mat8_phy.mdl",
	"models/slayn/arkaia/arkaia_prop_italy_books_02a/arkaia_prop_italy_books_02a.mdl",
	"models/slayn/arkaia/arkaia_railing01/arkaia_railing01.mdl",
	"models/slayn/arkaia/arkaia_rest_chair/arkaia_rest_chair.mdl",
	"models/slayn/arkaia/arkaia_rocherlaw/arkaia_rocherlaw.mdl",
	"models/slayn/arkaia/arkaia_rock001_mirrored/arkaia_rock001_mirrored.mdl",
	"models/slayn/arkaia/arkaia_rock001_mossy/arkaia_rock001_mossy.mdl",
	"models/slayn/arkaia/arkaia_rock001_swamp/arkaia_rock001_swamp.mdl",
	"models/slayn/arkaia/arkaia_rock002_mirrored/arkaia_rock002_mirrored.mdl",
	"models/slayn/arkaia/arkaia_rock002_mossy/arkaia_rock002_mossy.mdl",
	"models/slayn/arkaia/arkaia_rock002_swamp/arkaia_rock002_swamp.mdl",
	"models/slayn/arkaia/arkaia_rock003_mossy/arkaia_rock003_mossy.mdl",
	"models/slayn/arkaia/arkaia_rock003_mossy_snow/arkaia_rock003_mossy_snow.mdl",
	"models/slayn/arkaia/arkaia_rock003_swamp/arkaia_rock003_swamp.mdl",
	"models/slayn/arkaia/arkaia_rock004_snow/arkaia_rock004_snow.mdl",
	"models/slayn/arkaia/arkaia_rock004_swamp/arkaia_rock004_swamp.mdl",
	"models/slayn/arkaia/arkaia_rock005_mossy/arkaia_rock005_mossy.mdl",
	"models/slayn/arkaia/arkaia_rock005_mossy_snow/arkaia_rock005_mossy_snow.mdl",
	"models/slayn/arkaia/arkaia_rock005_swamp/arkaia_rock005_swamp.mdl",
	"models/slayn/arkaia/arkaia_rock006b/arkaia_rock006b.mdl",
	"models/slayn/arkaia/arkaia_rock006b_mirrored/arkaia_rock006b_mirrored.mdl",
	"models/slayn/arkaia/arkaia_rock006c/arkaia_rock006c.mdl",
	"models/slayn/arkaia/arkaia_rock006_swamp/arkaia_rock006_swamp.mdl",
	"models/slayn/arkaia/arkaia_rock007_swamp/arkaia_rock007_swamp.mdl",
	"models/slayn/arkaia/arkaia_rock01/arkaia_rock01.mdl",
	"models/slayn/arkaia/arkaia_rock01c/arkaia_rock01c.mdl",
	"models/slayn/arkaia/arkaia_rock01c_scale_x3/arkaia_rock01c_scale_x3.mdl",
	"models/slayn/arkaia/arkaia_rock01c_scale_x3_snow/arkaia_rock01c_scale_x3_snow.mdl",
	"models/slayn/arkaia/arkaia_rock01e/arkaia_rock01e.mdl",
	"models/slayn/arkaia/arkaia_rock01e1_snow/arkaia_rock01e1_snow.mdl",
	"models/slayn/arkaia/arkaia_rock01e2/arkaia_rock01e2.mdl",
	"models/slayn/arkaia/arkaia_rock01e2_snow/arkaia_rock01e2_snow.mdl",
	"models/slayn/arkaia/arkaia_rock01e_snow/arkaia_rock01e_snow.mdl",
	"models/slayn/arkaia/arkaia_rock01f/arkaia_rock01f.mdl",
	"models/slayn/arkaia/arkaia_rock01f1/arkaia_rock01f1.mdl",
	"models/slayn/arkaia/arkaia_rock01f1_snow/arkaia_rock01f1_snow.mdl",
	"models/slayn/arkaia/arkaia_rock01f2/arkaia_rock01f2.mdl",
	"models/slayn/arkaia/arkaia_rock01f2_snow/arkaia_rock01f2_snow.mdl",
	"models/slayn/arkaia/arkaia_rock01f3/arkaia_rock01f3.mdl",
	"models/slayn/arkaia/arkaia_rock02b/arkaia_rock02b.mdl",
	"models/slayn/arkaia/arkaia_rock02c/arkaia_rock02c.mdl",
	"models/slayn/arkaia/arkaia_rock1_small/arkaia_rock1_small.mdl",
	"models/slayn/arkaia/arkaia_rock350_05/arkaia_rock350_05.mdl",
	"models/slayn/arkaia/arkaia_rockattack2/arkaia_rockattack2.mdl",
	"models/slayn/arkaia/arkaia_rockattack2v2/arkaia_rockattack2v2.mdl",
	"models/slayn/arkaia/arkaia_rockbig/arkaia_rockbig.mdl",
	"models/slayn/arkaia/arkaia_rockbig_c/arkaia_rockbig_c.mdl",
	"models/slayn/arkaia/arkaia_rockcluster02/arkaia_rockcluster02.mdl",
	"models/slayn/arkaia/arkaia_rockdrill/arkaia_rockdrill.mdl",
	"models/slayn/arkaia/arkaia_rocket_01/arkaia_rocket_01.mdl",
	"models/slayn/arkaia/arkaia_rocket_02/arkaia_rocket_02.mdl",
	"models/slayn/arkaia/arkaia_rockformation_a/arkaia_rockformation_a.mdl",
	"models/slayn/arkaia/arkaia_rockgranite01b/arkaia_rockgranite01b.mdl",
	"models/slayn/arkaia/arkaia_rockgranite02a/arkaia_rockgranite02a.mdl",
	"models/slayn/arkaia/arkaia_rockgranite02b_ice/arkaia_rockgranite02b_ice.mdl",
	"models/slayn/arkaia/arkaia_rockgranite_02/arkaia_rockgranite_02.mdl",
	"models/slayn/arkaia/arkaia_rocking_horse/arkaia_rocking_horse.mdl",
	"models/slayn/arkaia/arkaia_rocks021_mat11/arkaia_rocks021_mat11.mdl",
	"models/slayn/arkaia/arkaia_rocks021_mat7/arkaia_rocks021_mat7.mdl",
	"models/slayn/arkaia/arkaia_rocks021_mat8/arkaia_rocks021_mat8.mdl",
	"models/slayn/arkaia/arkaia_rocks054_mat3/arkaia_rocks054_mat3.mdl",
	"models/slayn/arkaia/arkaia_rocks054_mat4/arkaia_rocks054_mat4.mdl",
	"models/slayn/arkaia/arkaia_rockshield/arkaia_rockshield.mdl",
	"models/slayn/arkaia/arkaia_rocksmall/arkaia_rocksmall.mdl",
	"models/slayn/arkaia/arkaia_rockspike/arkaia_rockspike.mdl",
	"models/slayn/arkaia/arkaia_rockspikes_custom/arkaia_rockspikes_custom.mdl",
	"models/slayn/arkaia/arkaia_rockspike_custom/arkaia_rockspike_custom.mdl",
	"models/slayn/arkaia/arkaia_rocks_large01_veg/arkaia_rocks_large01_veg.mdl",
	"models/slayn/arkaia/arkaia_rocks_lg02_veg/arkaia_rocks_lg02_veg.mdl",
	"models/slayn/arkaia/arkaia_rocks_md01_veg/arkaia_rocks_md01_veg.mdl",
	"models/slayn/arkaia/arkaia_rocks_xlarge01_veg/arkaia_rocks_xlarge01_veg.mdl",
	"models/slayn/arkaia/arkaia_rock_01/arkaia_rock_01.mdl",
	"models/slayn/arkaia/arkaia_rock_04/arkaia_rock_04.mdl",
	"models/slayn/arkaia/arkaia_rock_04_65/arkaia_rock_04_65.mdl",
	"models/slayn/arkaia/arkaia_rock_06/arkaia_rock_06.mdl",
	"models/slayn/arkaia/arkaia_rock_a/arkaia_rock_a.mdl",
	"models/slayn/arkaia/arkaia_rock_a45/arkaia_rock_a45.mdl",
	"models/slayn/arkaia/arkaia_rock_b/arkaia_rock_b.mdl",
	"models/slayn/arkaia/arkaia_rock_b45/arkaia_rock_b45.mdl",
	"models/slayn/arkaia/arkaia_rock_circle/arkaia_rock_circle.mdl",
	"models/slayn/arkaia/arkaia_rock_coast02d/arkaia_rock_coast02d.mdl",
	"models/slayn/arkaia/arkaia_rock_detail_01_s17/arkaia_rock_detail_01_s17.mdl",
	"models/slayn/arkaia/arkaia_rock_forest01a/arkaia_rock_forest01a.mdl",
	"models/slayn/arkaia/arkaia_rock_forest01b/arkaia_rock_forest01b.mdl",
	"models/slayn/arkaia/arkaia_rock_forest01c/arkaia_rock_forest01c.mdl",
	"models/slayn/arkaia/arkaia_rock_forest01d/arkaia_rock_forest01d.mdl",
	"models/slayn/arkaia/arkaia_rock_forest02/arkaia_rock_forest02.mdl",
	"models/slayn/arkaia/arkaia_rock_garden_scale/arkaia_rock_garden_scale.mdl",
	"models/slayn/arkaia/arkaia_rock_ks_04_65/arkaia_rock_ks_04_65.mdl",
	"models/slayn/arkaia/arkaia_rock_new_raimei/arkaia_rock_new_raimei.mdl",
	"models/slayn/arkaia/arkaia_rock_rice_land_01/arkaia_rock_rice_land_01.mdl",
	"models/slayn/arkaia/arkaia_rock_ruble_fv1/arkaia_rock_ruble_fv1.mdl",
	"models/slayn/arkaia/arkaia_rock_ruble_fv1_2/arkaia_rock_ruble_fv1_2.mdl",
	"models/slayn/arkaia/arkaia_rock_ruble_fv2/arkaia_rock_ruble_fv2.mdl",
	"models/slayn/arkaia/arkaia_rock_ruble_fv2_2/arkaia_rock_ruble_fv2_2.mdl",
	"models/slayn/arkaia/arkaia_rock_stone_05_0/arkaia_rock_stone_05_0.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_128/arkaia_rooftiles01_128.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_128_underside/arkaia_rooftiles01_128_underside.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_256_2/arkaia_rooftiles01_256_2.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_256_underside_2/arkaia_rooftiles01_256_underside_2.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_64/arkaia_rooftiles01_64.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_64_underside/arkaia_rooftiles01_64_underside.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_corner_2/arkaia_rooftiles01_corner_2.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_corner_b_2/arkaia_rooftiles01_corner_b_2.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_corner_inverted_b/arkaia_rooftiles01_corner_inverted_b.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_corner_underside_2/arkaia_rooftiles01_corner_underside_2.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_end/arkaia_rooftiles01_end.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_single/arkaia_rooftiles01_single.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_single_underside_l/arkaia_rooftiles01_single_underside_l.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_single_underside_r/arkaia_rooftiles01_single_underside_r.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_spine_tiled/arkaia_rooftiles01_spine_tiled.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_spine_tiled_large/arkaia_rooftiles01_spine_tiled_large.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_spine_tiled_straight/arkaia_rooftiles01_spine_tiled_straight.mdl",
	"models/slayn/arkaia/arkaia_rooftiles01_spine_wood_2/arkaia_rooftiles01_spine_wood_2.mdl",
	"models/slayn/arkaia/arkaia_rug_oldschool/arkaia_rug_oldschool.mdl",
	"models/slayn/arkaia/arkaia_rug_oldschool2/arkaia_rug_oldschool2.mdl",
	"models/slayn/arkaia/arkaia_sakura_tree01b/arkaia_sakura_tree01b.mdl",
	"models/slayn/arkaia/arkaia_sakura_tree01c/arkaia_sakura_tree01c.mdl",
	"models/slayn/arkaia/arkaia_sakura_tree_tall01/arkaia_sakura_tree_tall01.mdl",
	"models/slayn/arkaia/arkaia_sakura_tree_tall02/arkaia_sakura_tree_tall02.mdl",
	"models/slayn/arkaia/arkaia_scarecrow_01/arkaia_scarecrow_01.mdl",
	"models/slayn/arkaia/arkaia_scarecrow_01_2/arkaia_scarecrow_01_2.mdl",
	"models/slayn/arkaia/arkaia_scarecrow_01_3/arkaia_scarecrow_01_3.mdl",
	"models/slayn/arkaia/arkaia_sensorysphere/arkaia_sensorysphere.mdl",
	"models/slayn/arkaia/arkaia_serie_de_pierre/arkaia_serie_de_pierre.mdl",
	"models/slayn/arkaia/arkaia_shoji_paper_wall_128/arkaia_shoji_paper_wall_128.mdl",
	"models/slayn/arkaia/arkaia_shoji_paper_wall_64/arkaia_shoji_paper_wall_64.mdl",
	"models/slayn/arkaia/arkaia_sky3d_rock_04/arkaia_sky3d_rock_04.mdl",
	"models/slayn/arkaia/arkaia_sm_a_001_flagnd_03a_2/arkaia_sm_a_001_flagnd_03a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_001_rock_01b/arkaia_sm_a_001_rock_01b.mdl",
	"models/slayn/arkaia/arkaia_sm_a_002_shelf_01b_3/arkaia_sm_a_002_shelf_01b_3.mdl",
	"models/slayn/arkaia/arkaia_sm_a_002_shelf_01c/arkaia_sm_a_002_shelf_01c.mdl",
	"models/slayn/arkaia/arkaia_sm_a_002_sign_03a/arkaia_sm_a_002_sign_03a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_flagnobori_01a_2/arkaia_sm_a_003_flagnobori_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_flagnobori_02a_2/arkaia_sm_a_003_flagnobori_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_flagnobori_02c/arkaia_sm_a_003_flagnobori_02c.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_flagnobori_02d/arkaia_sm_a_003_flagnobori_02d.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_flagnobori_02d_2/arkaia_sm_a_003_flagnobori_02d_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_flagnobori_02d_3/arkaia_sm_a_003_flagnobori_02d_3.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_flagnobori_03a/arkaia_sm_a_003_flagnobori_03a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_flagnobori_04a/arkaia_sm_a_003_flagnobori_04a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_flagnobori_05a_2/arkaia_sm_a_003_flagnobori_05a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_flag_02a/arkaia_sm_a_003_flag_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_flag_02a_2/arkaia_sm_a_003_flag_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_signboard_06a/arkaia_sm_a_003_signboard_06a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_signboard_06a_chicha/arkaia_sm_a_003_signboard_06a_chicha.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_stalludon_01a_2/arkaia_sm_a_003_stalludon_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_stonepond_02a/arkaia_sm_a_003_stonepond_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_stonepond_03a/arkaia_sm_a_003_stonepond_03a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_stonepond_05a/arkaia_sm_a_003_stonepond_05a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_theatersign_01a_4/arkaia_sm_a_003_theatersign_01a_4.mdl",
	"models/slayn/arkaia/arkaia_sm_a_003_theatersign_02a/arkaia_sm_a_003_theatersign_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_cushion_01a/arkaia_sm_a_004_cushion_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_01b/arkaia_sm_a_004_doorfusuma_01b.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_01b_2/arkaia_sm_a_004_doorfusuma_01b_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_01b_3/arkaia_sm_a_004_doorfusuma_01b_3.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_01c/arkaia_sm_a_004_doorfusuma_01c.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_01e/arkaia_sm_a_004_doorfusuma_01e.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_01e_2/arkaia_sm_a_004_doorfusuma_01e_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_01e_3/arkaia_sm_a_004_doorfusuma_01e_3.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_01e_4/arkaia_sm_a_004_doorfusuma_01e_4.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_01e_5/arkaia_sm_a_004_doorfusuma_01e_5.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_01f/arkaia_sm_a_004_doorfusuma_01f.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_01f_2/arkaia_sm_a_004_doorfusuma_01f_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_01f_3/arkaia_sm_a_004_doorfusuma_01f_3.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_01f_4/arkaia_sm_a_004_doorfusuma_01f_4.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_01g/arkaia_sm_a_004_doorfusuma_01g.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_01g_2/arkaia_sm_a_004_doorfusuma_01g_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_01g_3/arkaia_sm_a_004_doorfusuma_01g_3.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_01g_4/arkaia_sm_a_004_doorfusuma_01g_4.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_02b/arkaia_sm_a_004_doorfusuma_02b.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_02b_2/arkaia_sm_a_004_doorfusuma_02b_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_02b_3/arkaia_sm_a_004_doorfusuma_02b_3.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_02c/arkaia_sm_a_004_doorfusuma_02c.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_02e/arkaia_sm_a_004_doorfusuma_02e.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_02e_2/arkaia_sm_a_004_doorfusuma_02e_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_02e_3/arkaia_sm_a_004_doorfusuma_02e_3.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_02e_4/arkaia_sm_a_004_doorfusuma_02e_4.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_02e_5/arkaia_sm_a_004_doorfusuma_02e_5.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_02f/arkaia_sm_a_004_doorfusuma_02f.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_02f_2/arkaia_sm_a_004_doorfusuma_02f_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_02f_3/arkaia_sm_a_004_doorfusuma_02f_3.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_02f_4/arkaia_sm_a_004_doorfusuma_02f_4.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_02g/arkaia_sm_a_004_doorfusuma_02g.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_02g_2/arkaia_sm_a_004_doorfusuma_02g_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_02g_3/arkaia_sm_a_004_doorfusuma_02g_3.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorfusuma_02g_4/arkaia_sm_a_004_doorfusuma_02g_4.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorshoji_01a/arkaia_sm_a_004_doorshoji_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorshoji_02a_2/arkaia_sm_a_004_doorshoji_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorshoji_02a_3/arkaia_sm_a_004_doorshoji_02a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorwood_01a/arkaia_sm_a_004_doorwood_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorwood_01a_2/arkaia_sm_a_004_doorwood_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorwood_01a_3/arkaia_sm_a_004_doorwood_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_doorwood_01a_4/arkaia_sm_a_004_doorwood_01a_4.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_lantern_01a/arkaia_sm_a_004_lantern_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_scroll_01a_2_2/arkaia_sm_a_004_scroll_01a_2_2.mdl",
	"models/slayn/arkaia/arkaia_sm_a_004_scroll_01a_3/arkaia_sm_a_004_scroll_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_a_005_natagumo_spiderrope_01a/arkaia_sm_a_005_natagumo_spiderrope_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_005_natagumo_spiderweb_01a/arkaia_sm_a_005_natagumo_spiderweb_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_005_natagumo_spiderweb_03a/arkaia_sm_a_005_natagumo_spiderweb_03a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_005_natagumo_spiderweb_05a/arkaia_sm_a_005_natagumo_spiderweb_05a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_005_natagumo_spiderweb_07a/arkaia_sm_a_005_natagumo_spiderweb_07a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_005_rock_07a/arkaia_sm_a_005_rock_07a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_005_rock_07b/arkaia_sm_a_005_rock_07b.mdl",
	"models/slayn/arkaia/arkaia_sm_a_005_rock_07c/arkaia_sm_a_005_rock_07c.mdl",
	"models/slayn/arkaia/arkaia_sm_a_006_bench_01a/arkaia_sm_a_006_bench_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_a_006_locomotivechair_01b_3/arkaia_sm_a_006_locomotivechair_01b_3.mdl",
	"models/slayn/arkaia/arkaia_sm_a_008_hibachi_01a/arkaia_sm_a_008_hibachi_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_010_kitchenrange_01a/arkaia_sm_b_010_kitchenrange_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_010_tableware_01a_3/arkaia_sm_b_010_tableware_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_chair_02a/arkaia_sm_b_011_chair_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_chest_03a/arkaia_sm_b_011_chest_03a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_chest_03a_2/arkaia_sm_b_011_chest_03a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_chest_03a_3/arkaia_sm_b_011_chest_03a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_chest_03a_4/arkaia_sm_b_011_chest_03a_4.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_chest_03a_5/arkaia_sm_b_011_chest_03a_5.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_desk_01a/arkaia_sm_b_011_desk_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_door_01a_2/arkaia_sm_b_011_door_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_door_01a_3/arkaia_sm_b_011_door_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_door_01a_4/arkaia_sm_b_011_door_01a_4.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_door_01a_5/arkaia_sm_b_011_door_01a_5.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_door_01a_6/arkaia_sm_b_011_door_01a_6.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_door_01a_7/arkaia_sm_b_011_door_01a_7.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_door_01a_8/arkaia_sm_b_011_door_01a_8.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_flower_01a_2/arkaia_sm_b_011_flower_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_medicalbed_01a_3/arkaia_sm_b_011_medicalbed_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_picture_01a/arkaia_sm_b_011_picture_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_picture_01a_2/arkaia_sm_b_011_picture_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_picture_01a_3/arkaia_sm_b_011_picture_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_picture_01a_4/arkaia_sm_b_011_picture_01a_4.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_picture_01a_5/arkaia_sm_b_011_picture_01a_5.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_plant_02a/arkaia_sm_b_011_plant_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_plant_02a_2/arkaia_sm_b_011_plant_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_plant_02a_3/arkaia_sm_b_011_plant_02a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_plant_02a_4/arkaia_sm_b_011_plant_02a_4.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_plant_02a_5/arkaia_sm_b_011_plant_02a_5.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_plant_02a_snow/arkaia_sm_b_011_plant_02a_snow.mdl",
	"models/slayn/arkaia/arkaia_sm_b_011_plant_02a_snow_2/arkaia_sm_b_011_plant_02a_snow_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bedsidetable_02b/arkaia_sm_b_012_bedsidetable_02b.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bedsidetable_02c/arkaia_sm_b_012_bedsidetable_02c.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bedsidetable_02c_2/arkaia_sm_b_012_bedsidetable_02c_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bedsidetable_02c_3/arkaia_sm_b_012_bedsidetable_02c_3.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bedsidetable_02c_4/arkaia_sm_b_012_bedsidetable_02c_4.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bedsidetable_02c_5/arkaia_sm_b_012_bedsidetable_02c_5.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bedsidetable_02c_6/arkaia_sm_b_012_bedsidetable_02c_6.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bedsidetable_02c_7/arkaia_sm_b_012_bedsidetable_02c_7.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bed_02a_2/arkaia_sm_b_012_bed_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bookshelf_01a_3/arkaia_sm_b_012_bookshelf_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bookshelf_02a_2_2/arkaia_sm_b_012_bookshelf_02a_2_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_bookshelf_02a_4/arkaia_sm_b_012_bookshelf_02a_4.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_chair_02a/arkaia_sm_b_012_chair_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_cleaningtools_01a_2/arkaia_sm_b_012_cleaningtools_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_consoletable_01a/arkaia_sm_b_012_consoletable_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_desk_01a_3/arkaia_sm_b_012_desk_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_flowerpot_01a_3/arkaia_sm_b_012_flowerpot_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_flowerpot_02a_3/arkaia_sm_b_012_flowerpot_02a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_flowerpot_02a_4/arkaia_sm_b_012_flowerpot_02a_4.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_frame_01a/arkaia_sm_b_012_frame_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_frame_01a_2/arkaia_sm_b_012_frame_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_frame_02a/arkaia_sm_b_012_frame_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_light_02a/arkaia_sm_b_012_light_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_minieventflowers_01a/arkaia_sm_b_012_minieventflowers_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_posters_01a/arkaia_sm_b_012_posters_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_pot_01a_4/arkaia_sm_b_012_pot_01a_4.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_scroll_01a_3/arkaia_sm_b_012_scroll_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_scroll_01a_4/arkaia_sm_b_012_scroll_01a_4.mdl",
	"models/slayn/arkaia/arkaia_sm_b_012_smallbush_01a/arkaia_sm_b_012_smallbush_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_013_stonegarden_01a/arkaia_sm_b_013_stonegarden_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_013_stonegarden_02a/arkaia_sm_b_013_stonegarden_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_013_stonegarden_03a/arkaia_sm_b_013_stonegarden_03a.mdl",
	"models/slayn/arkaia/arkaia_sm_b_013_whitepine_01a_3/arkaia_sm_b_013_whitepine_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_build_shrine_01a/arkaia_sm_cmn_build_shrine_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_build_wall_08a/arkaia_sm_cmn_build_wall_08a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_bench_01a/arkaia_sm_cmn_int_bench_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_bench_01a_2/arkaia_sm_cmn_int_bench_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_bookshelf_01a_4/arkaia_sm_cmn_int_bookshelf_01a_4.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_chair_01a_3/arkaia_sm_cmn_int_chair_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_chest_01a_3/arkaia_sm_cmn_int_chest_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_clock_01a/arkaia_sm_cmn_int_clock_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_decotable_01a/arkaia_sm_cmn_int_decotable_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_foodposter_02a/arkaia_sm_cmn_int_foodposter_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_kimono_01a_3/arkaia_sm_cmn_int_kimono_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_lantern_01a_2/arkaia_sm_cmn_int_lantern_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_medicinestorage_01a/arkaia_sm_cmn_int_medicinestorage_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_shelf_01a_4/arkaia_sm_cmn_int_shelf_01a_4.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_sitpillow_01a/arkaia_sm_cmn_int_sitpillow_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_sitpillow_01a_2/arkaia_sm_cmn_int_sitpillow_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01a_4/arkaia_sm_cmn_int_tablewarekit_01a_4.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01a_5/arkaia_sm_cmn_int_tablewarekit_01a_5.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01b_3/arkaia_sm_cmn_int_tablewarekit_01b_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01e_3/arkaia_sm_cmn_int_tablewarekit_01e_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01g_3/arkaia_sm_cmn_int_tablewarekit_01g_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_01h_3/arkaia_sm_cmn_int_tablewarekit_01h_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_tablewarekit_02a/arkaia_sm_cmn_int_tablewarekit_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_table_01a/arkaia_sm_cmn_int_table_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_teabox_01a/arkaia_sm_cmn_int_teabox_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_teagiftbox_01b_2/arkaia_sm_cmn_int_teagiftbox_01b_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_teaset_01a_3/arkaia_sm_cmn_int_teaset_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_int_teavase_01a/arkaia_sm_cmn_int_teavase_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_mount_drytree_01b/arkaia_sm_cmn_mount_drytree_01b.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_mount_drytree_01b_2/arkaia_sm_cmn_mount_drytree_01b_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_mount_drytree_01b_3/arkaia_sm_cmn_mount_drytree_01b_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_mount_rocknd_01a/arkaia_sm_cmn_mount_rocknd_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_mount_rocknd_02a_scale01/arkaia_sm_cmn_mount_rocknd_02a_scale01.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_actioncrate140_01a2_2/arkaia_sm_cmn_obj_actioncrate140_01a2_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_actioncrate150_01a2/arkaia_sm_cmn_obj_actioncrate150_01a2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_actionslidecrate_01a2/arkaia_sm_cmn_obj_actionslidecrate_01a2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_bambootable_01a/arkaia_sm_cmn_obj_bambootable_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_barrel_02a_10/arkaia_sm_cmn_obj_barrel_02a_10.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_barrel_02a_2/arkaia_sm_cmn_obj_barrel_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_barrel_02a_3/arkaia_sm_cmn_obj_barrel_02a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_barrel_02a_4/arkaia_sm_cmn_obj_barrel_02a_4.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_barrel_02a_5/arkaia_sm_cmn_obj_barrel_02a_5.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_barrel_02a_6/arkaia_sm_cmn_obj_barrel_02a_6.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_barrel_02a_7/arkaia_sm_cmn_obj_barrel_02a_7.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_barrel_02a_8/arkaia_sm_cmn_obj_barrel_02a_8.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_barrel_02a_9/arkaia_sm_cmn_obj_barrel_02a_9.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_barrel_02b/arkaia_sm_cmn_obj_barrel_02b.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_barrel_02b_2/arkaia_sm_cmn_obj_barrel_02b_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_barrel_02b_3/arkaia_sm_cmn_obj_barrel_02b_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_barrel_02b_4/arkaia_sm_cmn_obj_barrel_02b_4.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_bench_01a_2/arkaia_sm_cmn_obj_bench_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_bench_01a_3/arkaia_sm_cmn_obj_bench_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_bench_02a_2_2/arkaia_sm_cmn_obj_bench_02a_2_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_bench_02a_3/arkaia_sm_cmn_obj_bench_02a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_bottles_03a_3/arkaia_sm_cmn_obj_bottles_03a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_bottles_04a/arkaia_sm_cmn_obj_bottles_04a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_bucket_01a/arkaia_sm_cmn_obj_bucket_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_cartdelivery_01a_2/arkaia_sm_cmn_obj_cartdelivery_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_cartflower_01a_3/arkaia_sm_cmn_obj_cartflower_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_claypot_01a_3/arkaia_sm_cmn_obj_claypot_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_claypot_01b/arkaia_sm_cmn_obj_claypot_01b.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_claypot_02a_3/arkaia_sm_cmn_obj_claypot_02a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_crate_01a_2/arkaia_sm_cmn_obj_crate_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_crate_01a_3/arkaia_sm_cmn_obj_crate_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_crate_02a/arkaia_sm_cmn_obj_crate_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_crate_02a_2/arkaia_sm_cmn_obj_crate_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_crate_02a_3/arkaia_sm_cmn_obj_crate_02a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_dryingrack_01a/arkaia_sm_cmn_obj_dryingrack_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_fabricbox_01a_2/arkaia_sm_cmn_obj_fabricbox_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_noren_03a/arkaia_sm_cmn_obj_noren_03a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_noren_03a_2/arkaia_sm_cmn_obj_noren_03a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_noren_03a_3/arkaia_sm_cmn_obj_noren_03a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_noren_03a_4/arkaia_sm_cmn_obj_noren_03a_4.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_noren_03a_5/arkaia_sm_cmn_obj_noren_03a_5.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_noren_03a_6/arkaia_sm_cmn_obj_noren_03a_6.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_noren_03d/arkaia_sm_cmn_obj_noren_03d.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_paperlantern_01a_2/arkaia_sm_cmn_obj_paperlantern_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_paperlantern_02a/arkaia_sm_cmn_obj_paperlantern_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_paperlantern_03b/arkaia_sm_cmn_obj_paperlantern_03b.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_plantpot_02a/arkaia_sm_cmn_obj_plantpot_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_ricebag_01a/arkaia_sm_cmn_obj_ricebag_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_ricebag_01a_2/arkaia_sm_cmn_obj_ricebag_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_ricebag_01a_3/arkaia_sm_cmn_obj_ricebag_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_ricebag_01a_4/arkaia_sm_cmn_obj_ricebag_01a_4.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsignboard_01a/arkaia_sm_cmn_obj_shopsignboard_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsignboard_01a_2/arkaia_sm_cmn_obj_shopsignboard_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsignboard_01b_2/arkaia_sm_cmn_obj_shopsignboard_01b_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsignboard_01b_3/arkaia_sm_cmn_obj_shopsignboard_01b_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsignboard_03a/arkaia_sm_cmn_obj_shopsignboard_03a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsign_01b_2/arkaia_sm_cmn_obj_shopsign_01b_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsign_01d/arkaia_sm_cmn_obj_shopsign_01d.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsign_02a_2/arkaia_sm_cmn_obj_shopsign_02a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsign_04b_2/arkaia_sm_cmn_obj_shopsign_04b_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsign_04b_academie_hoto/arkaia_sm_cmn_obj_shopsign_04b_academie_hoto.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopsign_06a/arkaia_sm_cmn_obj_shopsign_06a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopstall_01b/arkaia_sm_cmn_obj_shopstall_01b.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopstall_01b_2/arkaia_sm_cmn_obj_shopstall_01b_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopstall_01b_3/arkaia_sm_cmn_obj_shopstall_01b_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopstall_01b_4/arkaia_sm_cmn_obj_shopstall_01b_4.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopstall_01b_5/arkaia_sm_cmn_obj_shopstall_01b_5.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopstall_01b_6/arkaia_sm_cmn_obj_shopstall_01b_6.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopstall_01b_7/arkaia_sm_cmn_obj_shopstall_01b_7.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shopstall_01b_8/arkaia_sm_cmn_obj_shopstall_01b_8.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_shrinebasin_01a/arkaia_sm_cmn_obj_shrinebasin_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_trashbox_01a_2/arkaia_sm_cmn_obj_trashbox_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_utilitypole_02a_3/arkaia_sm_cmn_obj_utilitypole_02a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_well_01a/arkaia_sm_cmn_obj_well_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_woodboxset_01a_3/arkaia_sm_cmn_obj_woodboxset_01a_3.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_woodboxset_01a_4/arkaia_sm_cmn_obj_woodboxset_01a_4.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_woodboxset_01a_5/arkaia_sm_cmn_obj_woodboxset_01a_5.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_woodboxset_01a_6/arkaia_sm_cmn_obj_woodboxset_01a_6.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_woodboxset_01a_7/arkaia_sm_cmn_obj_woodboxset_01a_7.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_woodboxset_01a_8/arkaia_sm_cmn_obj_woodboxset_01a_8.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_woodboxset_01a_9/arkaia_sm_cmn_obj_woodboxset_01a_9.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_woodbox_01a/arkaia_sm_cmn_obj_woodbox_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_cmn_obj_woodbox_01a_2/arkaia_sm_cmn_obj_woodbox_01a_2.mdl",
	"models/slayn/arkaia/arkaia_sm_c_020_gate_01a/arkaia_sm_c_020_gate_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_c_020_stonegarden_01a/arkaia_sm_c_020_stonegarden_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_c_020_stonegarden_02a/arkaia_sm_c_020_stonegarden_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_d_102_rock_01a_scale/arkaia_sm_d_102_rock_01a_scale.mdl",
	"models/slayn/arkaia/arkaia_sm_d_103_rock_01a/arkaia_sm_d_103_rock_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_d_103_rock_02a/arkaia_sm_d_103_rock_02a.mdl",
	"models/slayn/arkaia/arkaia_sm_d_103_rock_03a/arkaia_sm_d_103_rock_03a.mdl",
	"models/slayn/arkaia/arkaia_sm_d_103_rock_04a/arkaia_sm_d_103_rock_04a.mdl",
	"models/slayn/arkaia/arkaia_sm_d_106_brokenpicture_01a/arkaia_sm_d_106_brokenpicture_01a.mdl",
	"models/slayn/arkaia/arkaia_sm_d_109_rock_01a/arkaia_sm_d_109_rock_01a.mdl",
	"models/slayn/arkaia/arkaia_stand4_3/arkaia_stand4_3.mdl",
	"models/slayn/arkaia/arkaia_statue_rework/arkaia_statue_rework.mdl",
	"models/slayn/arkaia/arkaia_stone250x7/arkaia_stone250x7.mdl",
	"models/slayn/arkaia/arkaia_stone250x75/arkaia_stone250x75.mdl",
	"models/slayn/arkaia/arkaia_stoneblock01a/arkaia_stoneblock01a.mdl",
	"models/slayn/arkaia/arkaia_stoneblocks48/arkaia_stoneblocks48.mdl",
	"models/slayn/arkaia/arkaia_stonecentral_garden_scale/arkaia_stonecentral_garden_scale.mdl",
	"models/slayn/arkaia/arkaia_stonefence_garden_scale/arkaia_stonefence_garden_scale.mdl",
	"models/slayn/arkaia/arkaia_stoneornament03/arkaia_stoneornament03.mdl",
	"models/slayn/arkaia/arkaia_stonewater_garden_scale/arkaia_stonewater_garden_scale.mdl",
	"models/slayn/arkaia/arkaia_stone_02/arkaia_stone_02.mdl",
	"models/slayn/arkaia/arkaia_stone_base/arkaia_stone_base.mdl",
	"models/slayn/arkaia/arkaia_stone_carre/arkaia_stone_carre.mdl",
	"models/slayn/arkaia/arkaia_stone_ladder/arkaia_stone_ladder.mdl",
	"models/slayn/arkaia/arkaia_stone_pillar001/arkaia_stone_pillar001.mdl",
	"models/slayn/arkaia/arkaia_stone_potion/arkaia_stone_potion.mdl",
	"models/slayn/arkaia/arkaia_stone_trim_166/arkaia_stone_trim_166.mdl",
	"models/slayn/arkaia/arkaia_stone_trim_256/arkaia_stone_trim_256.mdl",
	"models/slayn/arkaia/arkaia_stone_window001/arkaia_stone_window001.mdl",
	"models/slayn/arkaia/arkaia_stone_window001a/arkaia_stone_window001a.mdl",
	"models/slayn/arkaia/arkaia_stone_window001a_2/arkaia_stone_window001a_2.mdl",
	"models/slayn/arkaia/arkaia_stone_window001b_half/arkaia_stone_window001b_half.mdl",
	"models/slayn/arkaia/arkaia_stone_window002a/arkaia_stone_window002a.mdl",
	"models/slayn/arkaia/arkaia_stone_window003a/arkaia_stone_window003a.mdl",
	"models/slayn/arkaia/arkaia_stone_window003a_2/arkaia_stone_window003a_2.mdl",
	"models/slayn/arkaia/arkaia_studio_details_0/arkaia_studio_details_0.mdl",
	"models/slayn/arkaia/arkaia_studio_details_16/arkaia_studio_details_16.mdl",
	"models/slayn/arkaia/arkaia_studio_details_9/arkaia_studio_details_9.mdl",
	"models/slayn/arkaia/arkaia_studio_props_16_0/arkaia_studio_props_16_0.mdl",
	"models/slayn/arkaia/arkaia_studio_props_20_0/arkaia_studio_props_20_0.mdl",
	"models/slayn/arkaia/arkaia_studio_props_22/arkaia_studio_props_22.mdl",
	"models/slayn/arkaia/arkaia_studio_props_28_1/arkaia_studio_props_28_1.mdl",
	"models/slayn/arkaia/arkaia_studio_props_28_1_2/arkaia_studio_props_28_1_2.mdl",
	"models/slayn/arkaia/arkaia_studio_props_28_1_3/arkaia_studio_props_28_1_3.mdl",
	"models/slayn/arkaia/arkaia_studio_props_31/arkaia_studio_props_31.mdl",
	"models/slayn/arkaia/arkaia_studio_props_31_2/arkaia_studio_props_31_2.mdl",
	"models/slayn/arkaia/arkaia_studio_props_31_3/arkaia_studio_props_31_3.mdl",
	"models/slayn/arkaia/arkaia_studio_props_31_4/arkaia_studio_props_31_4.mdl",
	"models/slayn/arkaia/arkaia_studio_props_32/arkaia_studio_props_32.mdl",
	"models/slayn/arkaia/arkaia_studio_props_35/arkaia_studio_props_35.mdl",
	"models/slayn/arkaia/arkaia_studio_props_35_2/arkaia_studio_props_35_2.mdl",
	"models/slayn/arkaia/arkaia_studio_props_36/arkaia_studio_props_36.mdl",
	"models/slayn/arkaia/arkaia_studio_props_45/arkaia_studio_props_45.mdl",
	"models/slayn/arkaia/arkaia_studio_props_48/arkaia_studio_props_48.mdl",
	"models/slayn/arkaia/arkaia_studio_props_58/arkaia_studio_props_58.mdl",
	"models/slayn/arkaia/arkaia_studio_props_74/arkaia_studio_props_74.mdl",
	"models/slayn/arkaia/arkaia_studio_props_7_0/arkaia_studio_props_7_0.mdl",
	"models/slayn/arkaia/arkaia_st_cover_stone_14/arkaia_st_cover_stone_14.mdl",
	"models/slayn/arkaia/arkaia_swamp_rock01/arkaia_swamp_rock01.mdl",
	"models/slayn/arkaia/arkaia_swamp_rock02/arkaia_swamp_rock02.mdl",
	"models/slayn/arkaia/arkaia_table_lantern_chandelier/arkaia_table_lantern_chandelier.mdl",
	"models/slayn/arkaia/arkaia_table_plate_rework/arkaia_table_plate_rework.mdl",
	"models/slayn/arkaia/arkaia_temple_doorframe_decor01_2/arkaia_temple_doorframe_decor01_2.mdl",
	"models/slayn/arkaia/arkaia_temple_moongate01/arkaia_temple_moongate01.mdl",
	"models/slayn/arkaia/arkaia_temple_moongate01_raimei/arkaia_temple_moongate01_raimei.mdl",
	"models/slayn/arkaia/arkaia_temple_moongate01_raimei02/arkaia_temple_moongate01_raimei02.mdl",
	"models/slayn/arkaia/arkaia_temple_roof01_corner_128/arkaia_temple_roof01_corner_128.mdl",
	"models/slayn/arkaia/arkaia_temple_roof01_corner_128_2/arkaia_temple_roof01_corner_128_2.mdl",
	"models/slayn/arkaia/arkaia_temple_roof01_straight_128/arkaia_temple_roof01_straight_128.mdl",
	"models/slayn/arkaia/arkaia_temple_roof01_straight_128_2/arkaia_temple_roof01_straight_128_2.mdl",
	"models/slayn/arkaia/arkaia_temple_roof01_straight_128_foc2/arkaia_temple_roof01_straight_128_foc2.mdl",
	"models/slayn/arkaia/arkaia_temple_roof_irimoya_dormer01/arkaia_temple_roof_irimoya_dormer01.mdl",
	"models/slayn/arkaia/arkaia_tent_gen1/arkaia_tent_gen1.mdl",
	"models/slayn/arkaia/arkaia_tokyo_flag_2/arkaia_tokyo_flag_2.mdl",
	"models/slayn/arkaia/arkaia_tokyo_rock_1/arkaia_tokyo_rock_1.mdl",
	"models/slayn/arkaia/arkaia_tokyo_rock_2/arkaia_tokyo_rock_2.mdl",
	"models/slayn/arkaia/arkaia_tokyo_rock_3/arkaia_tokyo_rock_3.mdl",
	"models/slayn/arkaia/arkaia_tokyo_rock_4/arkaia_tokyo_rock_4.mdl",
	"models/slayn/arkaia/arkaia_tokyo_rock_5/arkaia_tokyo_rock_5.mdl",
	"models/slayn/arkaia/arkaia_torii01_2/arkaia_torii01_2.mdl",
	"models/slayn/arkaia/arkaia_torii01_3/arkaia_torii01_3.mdl",
	"models/slayn/arkaia/arkaia_torii02/arkaia_torii02.mdl",
	"models/slayn/arkaia/arkaia_torii03_2/arkaia_torii03_2.mdl",
	"models/slayn/arkaia/arkaia_tori_resized/arkaia_tori_resized.mdl",
	"models/slayn/arkaia/arkaia_town_tree_maple_trunk_11_1/arkaia_town_tree_maple_trunk_11_1.mdl",
	"models/slayn/arkaia/arkaia_tree01x2/arkaia_tree01x2.mdl",
	"models/slayn/arkaia/arkaia_tree01x3_3/arkaia_tree01x3_3.mdl",
	"models/slayn/arkaia/arkaia_tree_pine_singlelog_2/arkaia_tree_pine_singlelog_2.mdl",
	"models/slayn/arkaia/arkaia_typ2_2/arkaia_typ2_2.mdl",
	"models/slayn/arkaia/arkaia_typ4_a/arkaia_typ4_a.mdl",
	"models/slayn/arkaia/arkaia_typ5_10/arkaia_typ5_10.mdl",
	"models/slayn/arkaia/arkaia_typ5_11/arkaia_typ5_11.mdl",
	"models/slayn/arkaia/arkaia_typ5_12/arkaia_typ5_12.mdl",
	"models/slayn/arkaia/arkaia_typ5_13/arkaia_typ5_13.mdl",
	"models/slayn/arkaia/arkaia_typ5_16/arkaia_typ5_16.mdl",
	"models/slayn/arkaia/arkaia_typ5_1_bdm/arkaia_typ5_1_bdm.mdl",
	"models/slayn/arkaia/arkaia_typ5_2/arkaia_typ5_2.mdl",
	"models/slayn/arkaia/arkaia_typ5_3/arkaia_typ5_3.mdl",
	"models/slayn/arkaia/arkaia_typ5_4/arkaia_typ5_4.mdl",
	"models/slayn/arkaia/arkaia_typ5_5/arkaia_typ5_5.mdl",
	"models/slayn/arkaia/arkaia_typ5_6/arkaia_typ5_6.mdl",
	"models/slayn/arkaia/arkaia_typ5_8/arkaia_typ5_8.mdl",
	"models/slayn/arkaia/arkaia_typ5_9/arkaia_typ5_9.mdl",
	"models/slayn/arkaia/arkaia_typbed_10/arkaia_typbed_10.mdl",
	"models/slayn/arkaia/arkaia_typbed_11/arkaia_typbed_11.mdl",
	"models/slayn/arkaia/arkaia_typbed_12/arkaia_typbed_12.mdl",
	"models/slayn/arkaia/arkaia_typbed_15/arkaia_typbed_15.mdl",
	"models/slayn/arkaia/arkaia_typbed_2/arkaia_typbed_2.mdl",
	"models/slayn/arkaia/arkaia_typbed_2_a/arkaia_typbed_2_a.mdl",
	"models/slayn/arkaia/arkaia_typbed_3/arkaia_typbed_3.mdl",
	"models/slayn/arkaia/arkaia_typbed_4/arkaia_typbed_4.mdl",
	"models/slayn/arkaia/arkaia_typbed_5/arkaia_typbed_5.mdl",
	"models/slayn/arkaia/arkaia_typbed_5_white/arkaia_typbed_5_white.mdl",
	"models/slayn/arkaia/arkaia_typbed_7/arkaia_typbed_7.mdl",
	"models/slayn/arkaia/arkaia_typbed_7_a/arkaia_typbed_7_a.mdl",
	"models/slayn/arkaia/arkaia_typbed_8_a/arkaia_typbed_8_a.mdl",
	"models/slayn/arkaia/arkaia_typbed_9/arkaia_typbed_9.mdl",
	"models/slayn/arkaia/arkaia_typ_2/arkaia_typ_2.mdl",
	"models/slayn/arkaia/arkaia_typ_2_a/arkaia_typ_2_a.mdl",
	"models/slayn/arkaia/arkaia_typ_puddle1/arkaia_typ_puddle1.mdl",
	"models/slayn/arkaia/arkaia_typ_puddle2/arkaia_typ_puddle2.mdl",
	"models/slayn/arkaia/arkaia_typ_rock1/arkaia_typ_rock1.mdl",
	"models/slayn/arkaia/arkaia_typ_rock5/arkaia_typ_rock5.mdl",
	"models/slayn/arkaia/arkaia_typ_rock6/arkaia_typ_rock6.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff1/arkaia_typ_stuff1.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff10/arkaia_typ_stuff10.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff107/arkaia_typ_stuff107.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff10_2/arkaia_typ_stuff10_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff10_3/arkaia_typ_stuff10_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff10_4/arkaia_typ_stuff10_4.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff11/arkaia_typ_stuff11.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff112/arkaia_typ_stuff112.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff114/arkaia_typ_stuff114.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff119/arkaia_typ_stuff119.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff119_a/arkaia_typ_stuff119_a.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff119_d/arkaia_typ_stuff119_d.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff11_2/arkaia_typ_stuff11_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff11_big/arkaia_typ_stuff11_big.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff11_big_anims/arkaia_typ_stuff11_big_anims.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff12/arkaia_typ_stuff12.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff120/arkaia_typ_stuff120.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff12_2/arkaia_typ_stuff12_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff12_3/arkaia_typ_stuff12_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff12_anims/arkaia_typ_stuff12_anims.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff13/arkaia_typ_stuff13.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff13_2/arkaia_typ_stuff13_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff13_3/arkaia_typ_stuff13_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff13_a/arkaia_typ_stuff13_a.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff14/arkaia_typ_stuff14.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff14_2/arkaia_typ_stuff14_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff14_3/arkaia_typ_stuff14_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff14_a_s/arkaia_typ_stuff14_a_s.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff15/arkaia_typ_stuff15.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff15_2/arkaia_typ_stuff15_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff15_a/arkaia_typ_stuff15_a.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff16/arkaia_typ_stuff16.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff16_2/arkaia_typ_stuff16_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff16_3/arkaia_typ_stuff16_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff16_4/arkaia_typ_stuff16_4.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff16_5/arkaia_typ_stuff16_5.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff16_big/arkaia_typ_stuff16_big.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff17/arkaia_typ_stuff17.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff17_2/arkaia_typ_stuff17_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff17_big/arkaia_typ_stuff17_big.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff17_big_oto/arkaia_typ_stuff17_big_oto.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff18/arkaia_typ_stuff18.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff18_2/arkaia_typ_stuff18_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff18_3/arkaia_typ_stuff18_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff18_d/arkaia_typ_stuff18_d.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff19/arkaia_typ_stuff19.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff19_2/arkaia_typ_stuff19_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff19_3/arkaia_typ_stuff19_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff19_4/arkaia_typ_stuff19_4.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff19_5/arkaia_typ_stuff19_5.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff19_small/arkaia_typ_stuff19_small.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff1_2/arkaia_typ_stuff1_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff1_3/arkaia_typ_stuff1_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff1_anims/arkaia_typ_stuff1_anims.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff2/arkaia_typ_stuff2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff20/arkaia_typ_stuff20.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff20_2/arkaia_typ_stuff20_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff20_3/arkaia_typ_stuff20_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff20_4/arkaia_typ_stuff20_4.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff20_5/arkaia_typ_stuff20_5.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff20_big/arkaia_typ_stuff20_big.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff21/arkaia_typ_stuff21.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff21_2/arkaia_typ_stuff21_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff21_big/arkaia_typ_stuff21_big.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff22/arkaia_typ_stuff22.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff22_2/arkaia_typ_stuff22_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff22_3/arkaia_typ_stuff22_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff22_4/arkaia_typ_stuff22_4.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff22_5/arkaia_typ_stuff22_5.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff23/arkaia_typ_stuff23.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff23_2/arkaia_typ_stuff23_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff23_3/arkaia_typ_stuff23_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff23_4/arkaia_typ_stuff23_4.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff23_b/arkaia_typ_stuff23_b.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff24/arkaia_typ_stuff24.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff24_1_big/arkaia_typ_stuff24_1_big.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff24_big/arkaia_typ_stuff24_big.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff25/arkaia_typ_stuff25.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff25_a/arkaia_typ_stuff25_a.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff26/arkaia_typ_stuff26.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff26_2/arkaia_typ_stuff26_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff26_3/arkaia_typ_stuff26_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff26_4/arkaia_typ_stuff26_4.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff26_a/arkaia_typ_stuff26_a.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff26_a_2/arkaia_typ_stuff26_a_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff27/arkaia_typ_stuff27.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff27_2/arkaia_typ_stuff27_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff27_3/arkaia_typ_stuff27_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff27_4/arkaia_typ_stuff27_4.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff27_5/arkaia_typ_stuff27_5.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff27_a/arkaia_typ_stuff27_a.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff28/arkaia_typ_stuff28.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff28_2/arkaia_typ_stuff28_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff29/arkaia_typ_stuff29.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff29_a/arkaia_typ_stuff29_a.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff2_2/arkaia_typ_stuff2_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff2_3/arkaia_typ_stuff2_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff2_4/arkaia_typ_stuff2_4.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff2_5/arkaia_typ_stuff2_5.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff2_6/arkaia_typ_stuff2_6.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff2_big/arkaia_typ_stuff2_big.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff2_c/arkaia_typ_stuff2_c.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff3/arkaia_typ_stuff3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff30_big/arkaia_typ_stuff30_big.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff31/arkaia_typ_stuff31.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff31_2/arkaia_typ_stuff31_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff32/arkaia_typ_stuff32.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff33/arkaia_typ_stuff33.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff35/arkaia_typ_stuff35.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff35_2/arkaia_typ_stuff35_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff36/arkaia_typ_stuff36.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff37/arkaia_typ_stuff37.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff38/arkaia_typ_stuff38.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff38_2/arkaia_typ_stuff38_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff38_big/arkaia_typ_stuff38_big.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff39/arkaia_typ_stuff39.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff3_2/arkaia_typ_stuff3_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff3_3/arkaia_typ_stuff3_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff3_small/arkaia_typ_stuff3_small.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff4/arkaia_typ_stuff4.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff40/arkaia_typ_stuff40.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff40_2/arkaia_typ_stuff40_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff41/arkaia_typ_stuff41.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff42/arkaia_typ_stuff42.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff42_2/arkaia_typ_stuff42_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff42_a/arkaia_typ_stuff42_a.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff43/arkaia_typ_stuff43.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff43_a/arkaia_typ_stuff43_a.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff44/arkaia_typ_stuff44.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff46/arkaia_typ_stuff46.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff48/arkaia_typ_stuff48.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff4_2/arkaia_typ_stuff4_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff4_2_2/arkaia_typ_stuff4_2_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff4_3/arkaia_typ_stuff4_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff4_4/arkaia_typ_stuff4_4.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff4_5/arkaia_typ_stuff4_5.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff4_6/arkaia_typ_stuff4_6.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff4_a/arkaia_typ_stuff4_a.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff4_sections/arkaia_typ_stuff4_sections.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff5/arkaia_typ_stuff5.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff50/arkaia_typ_stuff50.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff51/arkaia_typ_stuff51.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff52/arkaia_typ_stuff52.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff52_2/arkaia_typ_stuff52_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff54/arkaia_typ_stuff54.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff55/arkaia_typ_stuff55.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff56/arkaia_typ_stuff56.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff57/arkaia_typ_stuff57.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff58/arkaia_typ_stuff58.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff59/arkaia_typ_stuff59.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff5_2/arkaia_typ_stuff5_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff5_3/arkaia_typ_stuff5_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff5_4/arkaia_typ_stuff5_4.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff6/arkaia_typ_stuff6.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff61/arkaia_typ_stuff61.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff61_2/arkaia_typ_stuff61_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff62/arkaia_typ_stuff62.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff64/arkaia_typ_stuff64.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff66/arkaia_typ_stuff66.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff67/arkaia_typ_stuff67.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff67_b/arkaia_typ_stuff67_b.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff68/arkaia_typ_stuff68.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff69/arkaia_typ_stuff69.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff6_2/arkaia_typ_stuff6_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff6_a/arkaia_typ_stuff6_a.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff7/arkaia_typ_stuff7.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff73/arkaia_typ_stuff73.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff73_2/arkaia_typ_stuff73_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff73_3/arkaia_typ_stuff73_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff73_4/arkaia_typ_stuff73_4.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff73_cut/arkaia_typ_stuff73_cut.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff74/arkaia_typ_stuff74.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff74_2/arkaia_typ_stuff74_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff75/arkaia_typ_stuff75.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff7_2/arkaia_typ_stuff7_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff7_3/arkaia_typ_stuff7_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff7_4/arkaia_typ_stuff7_4.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff7_5/arkaia_typ_stuff7_5.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff7_6/arkaia_typ_stuff7_6.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff7_big/arkaia_typ_stuff7_big.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff8/arkaia_typ_stuff8.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff81/arkaia_typ_stuff81.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff82/arkaia_typ_stuff82.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff83/arkaia_typ_stuff83.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff87/arkaia_typ_stuff87.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff87_2/arkaia_typ_stuff87_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff88/arkaia_typ_stuff88.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff8_2/arkaia_typ_stuff8_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff8_3/arkaia_typ_stuff8_3.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff9/arkaia_typ_stuff9.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff93/arkaia_typ_stuff93.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff96_a/arkaia_typ_stuff96_a.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff97_a/arkaia_typ_stuff97_a.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff99/arkaia_typ_stuff99.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff9_2/arkaia_typ_stuff9_2.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff9_anims/arkaia_typ_stuff9_anims.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff9_b/arkaia_typ_stuff9_b.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff_ship_16/arkaia_typ_stuff_ship_16.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff_ship_19/arkaia_typ_stuff_ship_19.mdl",
	"models/slayn/arkaia/arkaia_typ_stuff_tube/arkaia_typ_stuff_tube.mdl",
	"models/slayn/arkaia/arkaia_typ_sutff99/arkaia_typ_sutff99.mdl",
	"models/slayn/arkaia/arkaia_vase_01/arkaia_vase_01.mdl",
	"models/slayn/arkaia/arkaia_vase_01_2/arkaia_vase_01_2.mdl",
	"models/slayn/arkaia/arkaia_vase_01_3/arkaia_vase_01_3.mdl",
	"models/slayn/arkaia/arkaia_vase_01_4/arkaia_vase_01_4.mdl",
	"models/slayn/arkaia/arkaia_vase_01_5/arkaia_vase_01_5.mdl",
	"models/slayn/arkaia/arkaia_vase_01_6/arkaia_vase_01_6.mdl",
	"models/slayn/arkaia/arkaia_vase_01_7/arkaia_vase_01_7.mdl",
	"models/slayn/arkaia/arkaia_vase_01_8/arkaia_vase_01_8.mdl",
	"models/slayn/arkaia/arkaia_vase_01_9/arkaia_vase_01_9.mdl",
	"models/slayn/arkaia/arkaia_volume_light_01/arkaia_volume_light_01.mdl",
	"models/slayn/arkaia/arkaia_wall_mount_lantern01b/arkaia_wall_mount_lantern01b.mdl",
	"models/slayn/arkaia/arkaia_wall_mount_lantern01c/arkaia_wall_mount_lantern01c.mdl",
	"models/slayn/arkaia/arkaia_wall_mount_lantern01_2/arkaia_wall_mount_lantern01_2.mdl",
	"models/slayn/arkaia/arkaia_wall_rooftiles01_256_2/arkaia_wall_rooftiles01_256_2.mdl",
	"models/slayn/arkaia/arkaia_waterplants_01/arkaia_waterplants_01.mdl",
	"models/slayn/arkaia/arkaia_wooden_sign01/arkaia_wooden_sign01.mdl",
	"models/slayn/arkaia/arkaia_xen_gon_rock_boulder_001a/arkaia_xen_gon_rock_boulder_001a.mdl",
	"models/slayn/arkaia/arkaia_xen_gon_rock_smooth_block_001b/arkaia_xen_gon_rock_smooth_block_001b.mdl",
	"models/slayn/arkaia/arkaia_xen_gon_rock_smooth_stack_large_001a006/arkaia_xen_gon_rock_smooth_stack_large_001a006.mdl",
	"models/slayn/arkaia/arkaia_xen_gon_rock_smooth_stack_small_001b007/arkaia_xen_gon_rock_smooth_stack_small_001b007.mdl",
	"models/slayn/arkaia/arkaia_xen_gon_rock_stack_001a/arkaia_xen_gon_rock_stack_001a.mdl",
	"models/slayn/arkaia/arkaia_xen_gon_rock_stack_001c/arkaia_xen_gon_rock_stack_001c.mdl",
	"models/slayn/arkaia/arkaia_xen_gon_rock_stack_001d/arkaia_xen_gon_rock_stack_001d.mdl",
	"models/slayn/arkaia/arkaia_xen_gon_rock_stack_large_001a/arkaia_xen_gon_rock_stack_large_001a.mdl",
	"models/slayn/arkaia/arkaia_xen_gon_rock_stack_large_001a_capped/arkaia_xen_gon_rock_stack_large_001a_capped.mdl",
	"models/slayn/arkaia/arkaia_xen_rock_nihil_boulder_001a/arkaia_xen_rock_nihil_boulder_001a.mdl",
	"models/slayn/arkaia/arkaia_xen_rock_nihil_column_001b/arkaia_xen_rock_nihil_column_001b.mdl",
	"models/slayn/arkaia/arkaia_xen_rock_nihil_large_001b/arkaia_xen_rock_nihil_large_001b.mdl",
	"models/slayn/arkaia/arkaia_xen_rock_nihil_shard_001c/arkaia_xen_rock_nihil_shard_001c.mdl",
	"models/slayn/arkaia/arkaia_xen_rock_nihil_shard_001d/arkaia_xen_rock_nihil_shard_001d.mdl",
	"models/slayn/arkaia/arkaia_xen_rock_nihil_shard_001e/arkaia_xen_rock_nihil_shard_001e.mdl",
	"models/slayn/arkaia/arkaia_xen_rock_nihil_spike_001a/arkaia_xen_rock_nihil_spike_001a.mdl",
	"models/slayn/arkaia/arkaia_xen_rock_nihil_spike_001b/arkaia_xen_rock_nihil_spike_001b.mdl",
	"models/slayn/arkaia/arkaia_xen_rock_nihil_spike_001c/arkaia_xen_rock_nihil_spike_001c.mdl",
}

hook.Add("PopulatePropMenu", "ArkaiaDeco_Spawnlist", function()
	local contents = {}
	for _, mdl in ipairs(models) do
		table.insert(contents, { type = "model", model = mdl })
	end
	spawnmenu.AddPropCategory("arkaia_deco", "Arkaia Deco", contents, "icon16/house.png", 900, 0)
end)
