-- oink.industries
-- lua source: addons/mdl_props_ww2/lua/autorun/rpprops_init.lua
local cvar = CreateConVar("rpprops_hide", -1, {FCVAR_ARCHIVE, FCVAR_REPLICATED}, "Show Roleplay Props in the spawnmenu")

if SERVER then

	if (cvar:GetInt() == -1) then -- Default convars don't seem to be sent to clients
		cvar:SetInt(0)
	end

else

	local models = {
		["Fortifications"] = {
			"models/hts/ww2ns/props/sandbags/barrier_sandbag_128_long.mdl",
			"models/hts/ww2ns/props/sandbags/barrier_sandbag_128_short.mdl",
			"models/hts/ww2ns/props/sandbags/barrier_sandbag_64.mdl",
			"models/hts/ww2ns/props/sandbags/barrier_sandbag_64_short.mdl",
			"models/hts/ww2ns/props/sandbags/barrier_sandbag_end_left.mdl",
			"models/hts/ww2ns/props/sandbags/barrier_sandbag_end_left_straight.mdl",
			"models/hts/ww2ns/props/sandbags/barrier_sandbag_end_right.mdl",
			"models/hts/ww2ns/props/sandbags/barrier_sandbag_end_right_straight.mdl",
			"models/hts/ww2ns/props/sandbags/barrier_sandbag_group_04.mdl",
			"models/hts/ww2ns/props/sandbags/barrier_sandbag_single_01.mdl",
			"models/hts/ww2ns/props/sandbags/barrier_sandbag_single_03.mdl",
			"models/hourofvictory/sandbagwall07.mdl",
			"models/hourofvictory/sandbagwall06.mdl",
			"models/hourofvictory/sandbagwall05.mdl",
			"models/hourofvictory/sandbagwall04.mdl",
			"models/hourofvictory/sandbagwall03.mdl",
			"models/hourofvictory/sandbagwall02.mdl",
			"models/hourofvictory/sandbagwall01.mdl",
			"models/props_fortifications/sandbag.mdl",
			"models/props_fortifications/anzio_sandbags_destroyed.mdl",
			"models/props_fortifications/dragonsteeth_large.mdl",
			"models/props_fortifications/dragonsteeth_large_snow.mdl",
			"models/props_fortifications/dragonsteeth_small.mdl",
			"models/props_fortifications/dragonsteeth_small_snow.mdl",
			"models/props_fortifications/hedgehog_large2.mdl",
			"models/props_fortifications/hedgehog_small1_snow.mdl",
			"models/props_trenches/ac_dragonsteeth.mdl",
			"models/props_trenches/curvedsandbags01.mdl",
			"models/props_trenches/curvedsandbags02.mdl",
			"models/props_trenches/dragonsteeth.mdl",
			"models/props_trenches/lapland02_128.mdl",
			"models/props_trenches/laplandwire256_01.mdl",
			"models/props_trenches/r_trenchcamo1.mdl",
			"models/props_trenches/r_trenchcamo2.mdl",
			"models/props_trenches/r_trenchcamo3.mdl",
			"models/props_trenches/r_trenchcamo4.mdl",
			"models/props_trenches/r_trenchplanks1.mdl",
			"models/props_trenches/r_trenchplanks2.mdl",
			"models/props_trenches/r_trenchplanks3.mdl",
			"models/props_trenches/sandbag01.mdl",
			"models/props_trenches/sandbags_curved.mdl",
			"models/props_trenches/sandbags_curved_enda.mdl",
			"models/props_trenches/sandbags_curved_endb.mdl",
			"models/props_trenches/straightsandbags01.mdl",
			"models/props_trenches/straightsandbags02.mdl",
			"models/props_trenches/r_czech_hedgehog.mdl",
		},

		["Roleplay Props"] = {
			"models/aac_hotel_host_stand_01.mdl",
			"models/aac_hotel_luggage_cart_01.mdl",
			"models/par_ger_map_stand_01.mdl",
			"models/par_ger_map_stand_02.mdl",
			"models/aac_cafe_table_01/aac_cafe_table_01.mdl",
			"models/aac_kitchen_table_01/aac_kitchen_table_01.mdl",
			"models/cob_ice_box/cob_ice_box.mdl",
			"models/comradebear/props/codww2/aac/bookcase_01.mdl",
			"models/comradebear/props/codww2/aac/bookcase_02.mdl",
			"models/comradebear/props/codww2/aac/cafe_chair_01.mdl",
			"models/comradebear/props/codww2/aac/cash_register_01.mdl",
			"models/comradebear/props/codww2/aac/cuckoo_clock_01.mdl",
			"models/comradebear/props/codww2/aac/hotel_accent_table_01.mdl",
			"models/comradebear/props/codww2/aac/hotel_couch_01.mdl",
			"models/comradebear/props/codww2/aac/hotel_table_01.mdl",
			"models/comradebear/props/codww2/aac/lamp_01.mdl",
			"models/comradebear/props/codww2/aac/lamp_02.mdl",
			"models/comradebear/props/codww2/zmb/phonograph_01.mdl",
			"models/comradebear/props/codww2/zmb/record_01.mdl",
			"models/dun_briefcase_saddle_01/dun_briefcase_saddle_01.mdl",
			"models/farmtools_winebarrel_01/farmtools_winebarrel_01.mdl",
			"models/fra/crates/com_wine_crate_open/com_wine_crate_open.mdl",
			"models/fra/furniture/mp_hub_revolving_chair_01/mp_hub_revolving_chair_01.mdl",
			"models/fra/furniture/par_bullpen_office_desk_01/par_bullpen_office_desk_01.mdl",
			"models/fra/furniture/par_bullpen_office_desk_chair_01/par_bullpen_office_desk_chair_01.mdl",
			"models/fra/furniture/par_conference_table_01/par_conference_table_01.mdl",
			"models/fra/furniture/par_desk_lamp_01/par_desk_lamp_01.mdl",
			"models/fra/furniture/par_desk_lamp_02/par_desk_lamp_02.mdl",
			"models/fra/furniture/par_table_lamp_01/par_table_lamp_01.mdl",
			"models/fra/plants/plant_potted_palm_01_intact/plant_potted_palm_01_intact.mdl",
			"models/fra/plants/plant_potted_round_01/plant_potted_round_01.mdl",
			"models/fra/plants/plant_potted_round_01_b/plant_potted_round_01_b.mdl",
			"models/fra/plants/plant_potted_round_02/plant_potted_round_02.mdl",
			"models/fra/plants/trq_flower_planters/trq_flower_planters.mdl",
			"models/fra/plants/trq_flower_planters/trq_flower_planters_b.mdl",
			"models/fra/prefabs/lag_pallet_02/lag_pallet_02.mdl",
			"models/fra/prefabs/par_car_lift_01/par_car_lift_01.mdl",
			"models/fra/prefabs/par_scaffolding_tent_01/par_scaffolding_tent_01.mdl",
			"models/fra/prefabs/par_scaffolding_tent_02/par_scaffolding_tent_02.mdl",
			"models/ger/decor/ger_flag_standing_01/ger_flag_standing_01.mdl",
			"models/ger/equipment/aac_desk_fan_01/aac_desk_fan_01.mdl",
			"models/ger/equipment/aac_radio_volksempfaenger_01/aac_radio_volksempfaenger_01.mdl",
			"models/ger/equipment/bsh_dolly_01/bsh_dolly_01.mdl",
			"models/ger/equipment/flak_tower_ger_switchboard/flak_tower_ger_switchboard.mdl",
			"models/ger/equipment/flak_tower_ger_switchboard_02/flak_tower_ger_switchboard_02.mdl",
			"models/ger/equipment/flak_tower_ger_switchboard_03/flak_tower_ger_switchboard_03.mdl",
			"models/ger/equipment/flak_tower_ger_switchboard_microphone/flak_tower_ger_switchboard_microphone.mdl",
			"models/ger/equipment/ger_radio_equip_05/ger_radio_equip_05.mdl",
			"models/ger/equipment/ger_wire_spool_01/ger_wire_spool_01.mdl",
			"models/ger/furniture/aac_coffee_table_01/aac_coffee_table_01.mdl",
			"models/ger/furniture/aac_couch_01_armchair/aac_couch_01_armchair.mdl",
			"models/ger/furniture/aac_hotel_couch_01/aac_hotel_couch_01.mdl",
			"models/ger/furniture/cob_sofa_couch_01_single/cob_sofa_couch_01_single.mdl",
			"models/ger/furniture/ger_bed_bunk_bed/ger_bed_bunk_bed.mdl",
			"models/ger/furniture/ger_bed_bunk_bed/ger_bed_bunk_frame_01.mdl",
			"models/ger/furniture/par_war_map_table_01/par_war_map_table_01.mdl",
			"models/ger/prefabs/tra_checkpoint_hut_01/tra_checkpoint_hut_01.mdl",
			"models/ger_fire_extinguisher_01/ger_fire_extinguisher_01.mdl",
			"models/ger_radio_equip_07/ger_radio_equip_07.mdl",
			"models/hts/ww2ns/props/aac/aac_crate_24x24.mdl",
			"models/hts/ww2ns/props/cob/cob_civ_crate_01.mdl",
			"models/hts/ww2ns/props/cob/cob_crate_produce_01.mdl",
			"models/hts/ww2ns/props/cob/cob_hat_rack_01.mdl",
			"models/hts/ww2ns/props/cob/cob_wine_crate_01.mdl",
			"models/hts/ww2ns/props/dun/dun_wood_crate_01.mdl",
			"models/hts/ww2ns/props/dun/dun_wood_crate_02.mdl",
			"models/hts/ww2ns/props/dun/dun_wood_palette_01.mdl",
			"models/hts/ww2ns/props/dun/dun_wood_palette_02.mdl",
			"models/hts/ww2ns/props/dun/dun_wood_palette_03.mdl",
			"models/hts/ww2ns/props/eng/eng_supply_crate_01.mdl",
			"models/hts/ww2ns/props/eng/eng_supply_crate_02.mdl",
			"models/hts/ww2ns/props/fra/fra_tractor_01.mdl",
			"models/hts/ww2ns/props/ger/bunker_sign_highvoltage.mdl",
			"models/hts/ww2ns/props/ger/bunker_sign_liveammo.mdl",
			"models/hts/ww2ns/props/ger/bunker_sign_nofire.mdl",
			"models/hts/ww2ns/props/ger/bunker_sign_nosmoking.mdl",
			"models/hts/ww2ns/props/ger/dynamite_box_01.mdl",
			"models/hts/ww2ns/props/ger/ger_container_ammo_metal_01.mdl",
			"models/hts/ww2ns/props/ger/ger_crate_ammo_01.mdl",
			"models/hts/ww2ns/props/ger/ger_crate_ammo_44u_a_01.mdl",
			"models/hts/ww2ns/props/ger/ger_crate_ammo_box_01.mdl",
			"models/hts/ww2ns/props/ger/ger_crate_ammo_box_02.mdl",
			"models/hts/ww2ns/props/ger/ger_crate_ammo_box_sm_01.mdl",
			"models/hts/ww2ns/props/ger/ger_crate_ammo_box_sm_02.mdl",
			"models/hts/ww2ns/props/ger/ger_crate_ammo_boxstack_02.mdl",
			"models/hts/ww2ns/props/ger/ger_crate_ammo_boxtall_01.mdl",
			"models/hts/ww2ns/props/ger/ger_crate_panzerfaust_box_02.mdl",
			"models/hts/ww2ns/props/ger/ger_ration_01.mdl",
			"models/hts/ww2ns/props/ger/ger_ration_box_01.mdl",
			"models/hts/ww2ns/props/ger/ger_ration_box_open_01.mdl",
			"models/hts/ww2ns/props/ger/ger_ration_box_open_02.mdl",
			"models/hts/ww2ns/props/ger/ger_ration_box_stack_01.mdl",
			"models/hts/ww2ns/props/ger/ger_ration_box_stack_02.mdl",
			"models/hts/ww2ns/props/ger/ger_ration_box_stack_03.mdl",
			"models/hts/ww2ns/props/ger/ger_sd_ah_24_generator.mdl",
			"models/hts/ww2ns/props/ger/ger_sfh18_ammo_crate_dirty_01.mdl",
			"models/hts/ww2ns/props/ger/ger_toolkit_01.mdl",
			"models/hts/ww2ns/props/ger/ger_toolkit_open_01.mdl",
			"models/hts/ww2ns/props/gib/gib_g503_power_generator.mdl",
			"models/hts/ww2ns/props/hur/hur_crate_medical_supply_01.mdl",
			"models/hts/ww2ns/props/hur/hur_crate_medical_supply_02.mdl",
			"models/hts/ww2ns/props/hur/hur_stretcher_01.mdl",
			"models/hts/ww2ns/props/hur/hur_stretcher_01_folded.mdl",
			"models/hts/ww2ns/props/hur/hur_stretcher_legs_01.mdl",
			"models/hts/ww2ns/props/hur/hur_table_folding_medical_01.mdl",
			"models/hts/ww2ns/props/hur/hur_table_folding_medical_02.mdl",
			"models/hts/ww2ns/props/hur/hur_tent_01.mdl",
			"models/hts/ww2ns/props/hur/hur_tent_02.mdl",
			"models/hts/ww2ns/props/hur/hur_tent_lrg_01.mdl",
			"models/hts/ww2ns/props/hur/hur_tent_lrg_02.mdl",
			"models/hts/ww2ns/props/hur/hur_tent_lrg_03.mdl",
			"models/hts/ww2ns/props/hur/hur_tent_lrg_04.mdl",
			"models/hts/ww2ns/props/hur/hur_tent_mess.mdl",
			"models/hts/ww2ns/props/hur/hur_tent_mess_closed.mdl",
			"models/hts/ww2ns/props/hur/hur_tent_mess_left.mdl",
			"models/hts/ww2ns/props/hur/hur_tent_mess_right.mdl",
			"models/hts/ww2ns/props/mp/mp_hub_barrel_01.mdl",
			"models/hts/ww2ns/props/mp/mp_hub_pallet_barrels_01.mdl",
			"models/hts/ww2ns/props/tent/egy_tent_lrg_01.mdl",
			"models/hts/ww2ns/props/us_signs/canforcan_sign.mdl",
			"models/hts/ww2ns/props/us_signs/mess_sign.mdl",
			"models/hts/ww2ns/props/us_signs/dustshellfire_sign.mdl",
			"models/hts/ww2ns/props/us_signs/roadsandshoulders_sign.mdl",
			"models/hts/ww2ns/props/us_signs/sightseers_sign.mdl",
			"models/hts/ww2ns/props/us_signs/youareinlibfra_sign.mdl",
			"models/hts/ww2ns/props/us_signs/youareinoccpfra_sign.mdl",
			"models/hts/ww2ns/props/usa/usa_ammo_cache.mdl",
			"models/hts/ww2ns/props/usa/usa_barracks_butts_can.mdl",
			"models/hts/ww2ns/props/usa/usa_barracks_chimney.mdl",
			"models/hts/ww2ns/props/usa/usa_barracks_clothes_hanger.mdl",
			"models/hts/ww2ns/props/usa/usa_barracks_flag.mdl",
			"models/hts/ww2ns/props/usa/usa_barracks_folded_chair_01.mdl",
			"models/hts/ww2ns/props/usa/usa_barracks_folding_chair_01.mdl",
			"models/hts/ww2ns/props/usa/usa_barracks_footlocker_01.mdl",
			"models/hts/ww2ns/props/usa/usa_barracks_table_02.mdl",
            "models/hts/ww2ns/props/usa/usa_barracks_table_01.mdl",
			"models/hts/ww2ns/props/usa/usa_barracks_trash_can_01.mdl",
			"models/hts/ww2ns/props/usa/usa_barracks_trash_can_02.mdl",
			"models/hts/ww2ns/props/usa/usa_baseball_01.mdl",
			"models/hts/ww2ns/props/usa/usa_baseball_bat_01.mdl",
			"models/hts/ww2ns/props/usa/usa_baseball_glove_01.mdl",
			"models/hts/ww2ns/props/usa/usa_blanketroll.mdl",
			"models/hts/ww2ns/props/usa/usa_blood_bank_01.mdl",
			"models/hts/ww2ns/props/usa/usa_briefing_clipboard_01.mdl",
			"models/hts/ww2ns/props/usa/usa_carepackage_single.mdl",
			"models/hts/ww2ns/props/usa/usa_cooking_burner_01.mdl",
			"models/hts/ww2ns/props/usa/usa_cooking_burner_02.mdl",
			"models/hts/ww2ns/props/usa/usa_crate_ration_c_01.mdl",
			"models/hts/ww2ns/props/usa/usa_crate_ration_c_can_01.mdl",
			"models/hts/ww2ns/props/usa/usa_crate_ration_d_box_01.mdl",
			"models/hts/ww2ns/props/usa/usa_crate_ration_k_01.mdl",
			"models/hts/ww2ns/props/usa/usa_crate_ration_k_b_box_01.mdl",
			"models/hts/ww2ns/props/usa/usa_crate_ration_k_d_box_01.mdl",
			"models/hts/ww2ns/props/usa/usa_crate_ration_k_s_box_01.mdl",
			"models/par_kitchen_sink_close_01/par_kitchen_sink_close_01.mdl",
			"models/par_lamp_accordian_01/par_lamp_accordian_01.mdl",
			"models/par_rotary_phone_01/par_rotary_phone_01.mdl",
			"models/par_transceiver_01/par_transceiver_01.mdl",
			"models/par_transceiver_02/par_transceiver_02.mdl",
			"models/tkn_leather_briefcase_01/tkn_leather_briefcase_01.mdl",
		},
	}


	hook.Add("PopulateContent", "RoleplayProps", function(pnlContent, tree)
	
		local cvar = GetConVar("rpprops_hide")
		if cvar and (cvar:GetInt() == 1) then return end -- The server doesn't want it in the client spawn menu

		local RootNode = tree:AddNode("Roleplay Props", "icon16/box.png")

		local ViewPanel = vgui.Create("ContentContainer", pnlContent)
		ViewPanel:SetVisible(false)
		
		RootNode.DoClick = function()
		
			ViewPanel:Clear(true)
			
			for name, tbl in SortedPairs(models) do
			
				local label = vgui.Create("ContentHeader", container)
				label:SetText(name)

				ViewPanel:Add(label)
			
				for _, v in ipairs(tbl) do
				
					local mdlicon = spawnmenu.GetContentType("model")
					if mdlicon then
						mdlicon(ViewPanel, {model = v})
					end

				end
				
			end
			
			pnlContent:SwitchPanel(ViewPanel)
			
		end

	end)
	
end

