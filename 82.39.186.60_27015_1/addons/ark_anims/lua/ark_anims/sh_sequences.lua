-- oink.industries
-- lua source: addons/ark_anims/lua/ark_anims/sh_sequences.lua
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

-- Catalogue cle publique -> sequence du modele. Les alias sont intentionnels.
return {

    -- ── GESTES DE JEU DE ROLE ──────────────────────────────────────────────
    --
    --  Des actions qui ne frappent personne. Declarees ici pour que l'appelant
    --  cite une cle stable ("arkaia_repas_debout") plutot que le nom interne de
    --  la sequence : le jour ou l'animation change, on la remplace a cette
    --  ligne et nulle part ailleurs.
    ["arkaia_repas_debout"] = "toshi_arkaia_eat_cook_eat_standing_01",
    ["arkaia_boire_bouteille"] = "toshi_arkaia_drink_drink_bottle",

    -- Enchainements propres a chaque classe (cinq a sept coups).
    ["ark_m1_medecin_1"]    = "arkaia_auto_attack_medecin1",
    ["ark_m1_medecin_2"]    = "arkaia_auto_attack_medecin2",
    ["ark_m1_medecin_3"]    = "arkaia_auto_attack_medecin3",
    ["ark_m1_medecin_4"]    = "arkaia_auto_attack_medecin4",
    ["ark_m1_medecin_5"]    = "arkaia_auto_attack_medecin5",
    ["ark_m1_medecin_6"]    = "arkaia_auto_attack_medecin6",
    ["ark_m1_medecin_7"]    = "arkaia_auto_attack_medecin7",

    ["ark_m1_defenseur_1"]  = "arkaia_auto_attack_robuste1",
    ["ark_m1_defenseur_2"]  = "arkaia_auto_attack_robuste2",
    ["ark_m1_defenseur_3"]  = "arkaia_auto_attack_robuste3",
    ["ark_m1_defenseur_4"]  = "arkaia_auto_attack_robuste4",
    ["ark_m1_defenseur_5"]  = "arkaia_auto_attack_robuste5",
    ["ark_m1_defenseur_6"]  = "arkaia_auto_attack_robuste6",

    ["ark_m1_combattant_1"] = "arkaia_auto_attack_combattant1",
    ["ark_m1_combattant_2"] = "arkaia_auto_attack_combattant2",
    ["ark_m1_combattant_3"] = "arkaia_auto_attack_combattant3",
    ["ark_m1_combattant_4"] = "arkaia_auto_attack_combattant4",
    ["ark_m1_combattant_5"] = "arkaia_auto_attack_combattant5",
    ["ark_m1_combattant_6"] = "arkaia_auto_attack_combattant6",

    ["ark_m1_eclaireur_1"]  = "arkaia_auto_attack_mirage1",
    ["ark_m1_eclaireur_2"]  = "arkaia_auto_attack_mirage2",
    ["ark_m1_eclaireur_3"]  = "arkaia_auto_attack_mirage3",
    ["ark_m1_eclaireur_4"]  = "arkaia_auto_attack_mirage4",
    ["ark_m1_eclaireur_5"]  = "arkaia_auto_attack_mirage5",

    -- Techniques medicales (ark_medical : radiographie / chirurgie)
    ["ark_medic_heal_start"] = "arkaia_m_ni_heal_ninjutsu_d29nj3_start",
    ["ark_medic_heal_loop"]  = "arkaia_m_ni_heal_ninjutsu_d29nj3_loop",

    ["ark_suiton_kisame_cast"] = "arkaia_v3_suiton_kisame",
    ["ark_avant_doublejump"] = "arkaia_base_doublejump",
    ["ark_arriere_doublejump"] = "arkaia_base_doublejump",
    ["ark_idle_custom"] = "arkaia_idle_pose_custom",

    ["ark_jump"] = "arkaia_07_jump",
    -- chute en boucle apres le salto du double saut (sh_movement_anims.lua,
    -- ChuteDoubleSaut) : slot cancer, monte par anim_base.mdl sur toutes les bases
    ["ark_double_saut_chute"] = "arkaia_m_fall_vertical_loop",
    ["ark_landing"] = "arkaia_tambour_a_p1006_v00_c00_dmgdown03_0",
    ["ark_crouch_landing"] = "arkaia_06_yahaba_a_p1004_v00_c00_dmgdown03_0",
    ["ark_crouch_loop"] = "arkaia_06_yahaba_a_p1004_v00_c00_dmgdown03_1",

    ["ark_saut_chakra_start"] = "arkaia_m_chakrajump_charge_start",
    ["ark_saut_chakra_loop"] = "arkaia_m_chakrajump_charge_loop",
    ["ark_saut_chakra_end"] = "arkaia_m_chakrajump_charge_end",

    ["ark_roulade"] = "arkaia_base_rolling_getup",
    ["ark_dash_droite"] = "arkaia_m_dashstep_right",
    ["ark_dash_gauche"] = "arkaia_m_dashstep_left",
    ["ark_dash_arriere"] = "arkaia_m_dashstep_behind",

    ["ark_sokuton_cinetic_release"] = "arkaia_m_attack_hand_straightpunch",
    ["ark_sokuton_ultra_counter"] = "arkaia_m_attack_chakragloves_b_uppercut_large",

    ["act_wall"] = "act_wall",

    ["ark_runchakra"] = "arkaia_naruto_run",
    ["ark_hyoton_glisse"] = "arkaia_kb_mha3_co041_dashloop",   -- Course de Glace (Hyoton)
    ["ark_sprint_normal"] = "arkaia_kb_mha3_co010_runfront_016",

    ["ark_marche_avant"] = "kb_mha3_co110_walkfront.015",
    -- strafe lateral gauche/droite retire (anims moches) -> laisse le defaut GMod/WoS

    ["ark_combatant"] = "arkaia_combatant_idle",
    ["ark_combatant_marche"] = "arkaia_naruto_juk_a_move",
    ["ark_combatant_accroupie"] = "arkaia_naruto_juk_a_crouch_idle",

    ["ark_garde_medecin"] = "arkaia_akaza_a_p1012_v00_c90_basecharge01_1",
    ["ark_garde_combattant"] = "arkaia_akaza_a_p1012_v00_c90_baseguard01_1",
    ["ark_garde_eclaireur"] = "arkaia_nezuko_a_p0002_v00_c00_baseguard01_1",

    ["ark_block_stance_1"] = "arkaia_akaza_a_p1012_v00_c90_baseguard01_1",
    ["ark_block_stance_2"] = "b_block",
    ["ark_block_stance_3"] = "arkaia_nezuko_a_p0002_v00_c00_baseguard01_1",
    ["ark_block_hit_1"] = "arkaia_bete_a_p0004_v00_c00_baseguardhit01_add",
    ["ark_block_hit_2"] = "arkaia_bete_a_p0004_v00_c00_baseguardhit02_add",
    ["ark_block_hit_3"] = "arkaia_akaza_a_p1012_v00_c90_baseguardhit02_add",

    -- Hit-react additifs (gesture) joues sur la VICTIME a l'impact melee.
    ["ark_hitreact_light"] = "arkaia_08_akaza_a_p1012_v00_c90_baseguardhit01_add", -- coup simple
    ["ark_hitreact_heavy"] = "arkaia_06_bete_a_p0004_v00_c00_baseguardhit02_add",  -- coup final / combo

    -- (22/11/2026 : ark_parade_stance, pose de la parade de melee retiree, n'existe plus.)
    ["ark_block_break"] = "arkaia_naruto_juk_a_crouch_block_hit_f",
    ["ark_block_riposte"] = "b_block_forward_riposte",

    ["ark_melee_left"]  = "arkaia_m_attack_chakrafist_b_palm",
    ["ark_melee_right"] = "arkaia_naruto_juk_a_round_kick_jump",

    ["ark_melee_left_2"]  = "arkaia_naruto_juk_a_stanceb_upper_l_ip",
    ["ark_melee_right_2"] = "arkaia_m_attack_hand_backkick",

    ["ark_melee_combo_finish_left"]  = "arkaia_m_attack_chakrafist_b_straightpunch",
    ["ark_melee_combo_finish_right"] = "arkaia_m_attack_chakragloves_b_doublepunch_kick",

    ["ark_melee_straight_punch"] = "arkaia_m_attack_hand_straightpunch",
    ["ark_melee_jab_cross"] = "arkaia_naruto_juk_a_90l_sidekick_high",
    ["ark_melee_hook_head"] = "arkaia_naruto_juk_a_hookhead_r_ip",
    ["ark_melee_uppercut_gloves"] = "arkaia_m_attack_chakragloves_b_uppercut",
    ["ark_melee_elbow_90"] = "arkaia_naruto_juk_a_90l_elbow",
    ["ark_melee_combo_2"] = "arkaia_naruto_juk_attacks_combo2",

    ["hyuga_idle"] = "arkaia_hyuga_idle",
    ["arkaia_naruto_juk_attacks_combo7"] = "arkaia_naruto_juk_attacks_combo7",
    ["ark_melee_punch_left"] = "arkaia_m_attack_hand_punch_left",
    ["ark_melee_palm_large"] = "arkaia_m_attack_chakrafista_palm_large",
    ["ark_melee_charge_punch"] = "arkaia_m_attack_hand_chargeattack",
    ["ark_melee_blast_punch"] = "arkaia_m_attack_benihien_blastpunch",
    ["ark_melee_basic_punch"] = "arkaia_m_attack_hand_straightpunch",
    ["ark_melee_windmill"] = "arkaia_lobby_etc_emotion_attack_hand_windmill",

    ["ark_melee_spin_kick"] = "arkaia_ninjutsu_attack_d54nj3_spinkickend",
    ["ark_melee_dragon_kick"] = "arkaia_m_attack_chakrafista_dragonkick",
    ["ark_melee_lowkick_up"] = "arkaia_m_attack_hand_lowkicktokickup",
    ["ark_melee_rider_kick"] = "arkaia_ninjutsu_attack_d55nj2_riderkick",
    ["ark_melee_rider_kick_end"] = "arkaia_ninjutsu_attack_d55nj2_riderkickend",
    ["ark_melee_heel_drop"] = "arkaia_ninjutsu_attack_leafflashheeldropkick",
    ["ark_melee_leaf_heel_drop"] = "arkaia_ninjutsu_attack_leafflashheeldropkick",

    ["ark_melee_leaf_hurricane"] = "arkaia_ninjutsu_attack_leafhurricane",
    ["ark_melee_leaf_rising"] = "arkaia_ninjutsu_attack_leafrisingwind",
    ["ark_melee_rush_start"] = "arkaia_ninjutsu_attack_d54nj1_start",
    ["ark_melee_rush_loop"] = "arkaia_ninjutsu_attack_d54nj1_rush",
    ["ark_melee_bee_combo"] = "arkaia_m_bee_attack_cmb_14",
    ["ark_melee_wire_combo"] = "arkaia_m_attack_chakrawire_cmb_05",

    ["ark_melee_akaza_finisher"] = "arkaia_akaza_a_p1012_v00_c90_atkcmbaw02",
    ["ark_melee_spin_kick_ground"] = "arkaia_ninjutsu_attack_d54nj3_spinkickend",

    ["ark_melee_aerial_start"] = "arkaia_ninjutsu_attack_d28nj2_start",
    ["ark_melee_aerial_end"] = "arkaia_ninjutsu_attack_d28nj2_end",
    ["ark_melee_dash_front"] = "arkaia_m_hand_dashstep_front",

    ["ark_melee_victim_blasted"] = "arkaia_m_beaten_blasted",
    ["ark_melee_victim_left"] = "arkaia_m_beaten_left",
    ["ark_melee_victim_aerial_blowoff"] = "arkaia_beaten_aerial_blowoff_tofall",

    ["ark_dmgfall_air"]    = "arkaia_enmu_a_p1011_v00_c00_dmgfall01_1",
    ["ark_dmgfall_ground"] = "arkaia_enmu_a_p1011_v00_c00_dmgfall01_2",

    ["ark_chakra_recovery"]  = "arkaia_m_recoverychakra_loop",

    ["ark_jutsus_mudras"]  = "arkaia_ninjutsu_defend_dragonflamebombs_start",
    ["ark_mokuton_handseal_start"] = "arkaia_ninjutsu_handseal_woodendragon_start",
    ["ark_mokuton_handseal_loop"]  = "arkaia_ninjutsu_handseal_woodendragon_loop",
    ["ark_marre_raiton_cast"] = "arkaia_m_ni_atk_ninjutsu_d53nj3_enla_staff_ground",
    ["ark_pill_cast"]      = "arkaia_m_attack_kunai_uppercut",
    ["ark_katon_meteor_charge_loop"] = "arkaia_ninjutsu_attack_d33nj1_charge_loop",
    ["ark_katon_meteor_cast"] = "arkaia_ninjutsu_attack_d21nj3_start",

    ["ark_fuma_throw_ground"] = "arkaia_m_attack_a_bangles_cmb_01",
    ["ark_fuma_throw_air"]    = "nrp_sword_ae__cma_00",
    ["m_throw_sandshuriken"] = "arkaia_m_throw_sandshuriken",
    ["ninjutsu_heal_aerial_shurikenspringstorm"] = "arkaia_ninjutsu_heal_aerial_shurikenspringstorm",
    ["ark_fuma_tp_start"]     = "arkaia_m_ni_atk_ninjutsu_aerial_teleportation_start",
    ["ark_fuma_tp_end"]       = "arkaia_m_ni_atk_ninjutsu_aerial_teleportation_end",
    ["ark_fuma_strangle_loop"]= "arkaia_lobby_deidara_etc_win_type01_loop",
    ["ark_fuma_arsenal_cast"] = "arkaia_ninjutsu_attack_aerial_d21nj3_end",

    ["ark_kakuzu_invoke"] = "arkaia_m_attack_ssp_brushscroll_cmb_04",
    ["ark_kakuzu_ninjutsu"] = "arkaia_m_ni_sht_ninjutsu_d23nj2",

    ["ark_jiton_throw"] = "arkaia_m_throw_aerial_d55nj1_ple_right",
    ["ark_jiton_clone_cast"] = "arkaia_m_ni_atk_ninjutsu_woodendragon",
    ["ark_jiton_armor_cast"] = "arkaia_m_ni_def_ninjutsu_d82nj1_start",
    ["ark_jiton_armor_explode"] = "arkaia_ninjutsu_attack_almightypush_start",
    ["ark_jiton_fists_cast"] = "arkaia_ninjutsu_defend_dragonflamebombs_start",
    ["ark_jiton_fists_punch"] = "arkaia_ninjutsu_attack_d32nj2_end",

    ["ark_yoton_mudras"] = "arkaia_ninjutsu_defend_dragonflamebombs_start",
    ["ark_hyuga_deferlement"] = "arkaia_ninjutsu_attack_d32nj2_end",
    ["ark_amaterasu_throw"] = "arkaia_m_throw_kunai_front",
    ["ark_raiko_throw"] = "arkaia_m_throw_scininjatoolearth",

    ["ark_katon_bouledefeusol"]  = "arkaia_ninjutsu_trow_fireball_lv3",
    ["ark_katon_bouledefeuair"]  = "arkaia_ninjutsu_trow_aerial_fireball_lv3",
    ["ark_uchiha_backstep"]     = "arkaia_ninjutsu_attack_aerial_d53nj2_backstep",

    ["ark_katon_chuteceleste"]  = "arkaia_m_aerial_recoverychakra_loop",
    ["ark_katon_domefeu"]  = "arkaia_m_ni_atk_ninjutsu_massiverasengan",

    ["ark_jetsuiton_start"]  = "arkaia_m_ni_atk_ninjutsu_d81nj3_fireball_secondary_start",
    ["ark_jetsuiton_loop"]  = "arkaia_m_ni_atk_ninjutsu_d81nj3_fireball_secondary_loop",
    ["ark_jetsuiton_end"]  = "arkaia_m_ni_atk_ninjutsu_d81nj3_fireball_secondary_end",

    ["ark_prisonsuiton"]  = "arkaia_m_beaten_aerial_universalpull_loop",
    ["ark_prisonmudras"]  = "arkaia_m_ni_def_ninjutsu_waterprison",

    ["ark_vaguesuiton"]  = "arkaia_ninjutsu_trow_aerial_severingwave",
    ["act_stunning"] = "arkaia_act_stunning",
    -- Stun facon "roue" : anim de coup encaisse jouee en gesture sur la victime.
    ["ark_stun"]          = "arkaia_m_beaten_d29nj1_start",
    ["ark_stun_electric"] = "arkaia_m_beaten_electricshock_loop",
    ["act_flute"] = "arkaia_act_flute",

    ["ark_bubulle_shoot"] = "arkaia_m_ni_def_ninjutsu_d35nj2_shooting",
    ["ark_bubulle_float"] = "arkaia_custom_sit_01",

    ["ark_raiton_boule_elec_throw"] = "arkaia_m_throw_d55nj1_ple_move",
    ["ark_raitonboule"] = "arkaia_m_ni_atk_ninjutsu_massiverasengan",

    -- Clan Nara : Kagemane (la posture qui lance l'ombre)
    ["ark_nara_kagemane"] = "arkaia_ninjutsu_defend_d61nj2_start",

    -- Senju : Porte de Lumière (Gate of Light)
    ["ark_senju_porte_start"] = "arkaia_ninjutsu_defend_d61nj2_start",
    ["ark_senju_porte_throw"] = "arkaia_ninjutsu_attack_d21nj3_start",
    ["ark_dashraiton"] = "arkaia_m_aerial_dash_loop",
    ["ark_raiton_mode_foudre_cast"] = "arkaia_m_ni_atk_ninjutsu_lightningstylechakra",

    ["ark_futon_lame_throw"] = "arkaia_m_throw_d61subweapon",
    -- Barriere de vent : poussee tout autour, comme la Repulsion celeste ; Zone de
    -- vent : mains au sol, la zone se pose aux pieds (cles appelees sans exister, 25/10/2026)
    ["ark_futon_barrier"] = "arkaia_m_ni_atk_ninjutsu_almightypush_start",
    ["ark_futon_zone_release"] = "arkaia_ninjutsu_defend_earthdragonbomb_end",
    ["m_throw_windmillshuriken"] = "arkaia_m_throw_windmillshuriken",

    ["ark_shinra"] = "arkaia_m_ni_atk_ninjutsu_aerial_d72nj1_handseal",
    ["ark_shinra_jump"] = "arkaia_base_jump_vertical",
    ["ark_shinra_attack"] = "arkaia_m_ni_atk_ninjutsu_aerial_almightypush_start",
    ["ark_mudrasol"] = "arkaia_ninjutsu_defend_earthdragonbomb_end",

    ["ark_earthquake_start"] = "arkaia_m_ni_heal_ninjutsu_aerial_heavenkickpain_attack_start",
    ["ark_earthquake_end"] = "arkaia_m_ni_heal_land_toheavenkickpaincharge",

    ["ark_susanoattack1"] = "arkaia_ninjutsu_trow_susanooflamecontrol_attack",

    ["ark_susanoo_invoke"] = "arkaia_m_ni_def_ninjutsu_d35nj2_handseal",
    ["ark_susanoospawn"] = "susanoospawn",
    ["ark_susanooatk1"]  = "susanooatk1",
    ["ark_susanooatk2"]  = "susanooatk2",

    ["ark_genjutsu"] = "arkaia_sumnj03_customman_fall_loop",
    ["ark_senju"] = "arkaia_m_attack_chakrawire_cmb_03",
    ["ark_senju_renfo"] = "arkaia_m_ni_atk_ninjutsu_shinsusenju",
    ["ark_invocation_summoning"] = "arkaia_ninjutsu_attack_summoning",
    ["ark_echecs_tailleur"] = "arkaia_sit7",          -- assis en tailleur a une table d'echecs (ark_chess)
    ["ark_seisme_senju"] = "arkaia_auto_attack_robuste5",

    ["ark_paumehyuga"] = "arkaia_attack_hyuga_17",

    ["ark_64hyuga"] = "arkaia_attack_hyuga_64poings_slow",
    ["ark_hitguy"] = "arkaia_naruto_juk_a_hithead_down_ip",

    ["ark_tourbillonhyuga"] = "arkaia_attack_hyuga_09",

    ["ark_slashchinoike"] = "arkaia_m_attack_aerial_chainsickle_slash",

    ["ark_kaguyathrow"] = "arkaia_m_ni_def_ninjutsu_d35nj2_throw",

    ["ark_hiraishin"] = "arkaia_m_throw_kunai_front",
    ["ark_hiraishin_end"] = "arkaia_ninjutsu_attack_teleportation_end",
    ["ark_kamui"] = "arkaia_ninjutsu_attack_kamuikakashi",

    ["ark_roll_forward"] = "roll_forward",

    ["ark_parrade_melee"] = "arkaia_naruto_juk_a_crouch_block_hit_f",

    ["ark_m3_uppercut"] = "arkaia_m_attack_chakragloves_b_uppercut_large",
    ["ark_m3_victim_fall_start"] = "arkaia_naruto_juk_a_crouch_fallback",
    ["ark_m3_victim_fall_loop"] = "arkaia_m_beaten_downtofloor",
    ["ark_m3_victim_standup"] = "arkaia_naruto_juk_a_standup_fluck_2",

    ["ark_voleapparence"] = "arkaia_ninjutsu_defend_dlcnj05_handseal_loop",   -- telepathie, et repli du vol d'apparence
    -- vol d'apparence : la main qui prend le visage, les mains qui le posent (temps : sh_vol_apparence.lua)
    ["ark_vol_apparence_prise"] = "arkaia_atelier_apparence_contact",
    ["ark_vol_apparence_transformation"] = "arkaia_atelier_apparence_transformation",

    ["ark_ko_start"] = "arkaia_m_beaten_bellydown_large_loop",
    ["ark_ko_loop"] = "arkaia_m_beaten_bellydown_large_loop",
    ["ark_ko_end"] = "arkaia_m_beaten_bellydown_large_loop",

    ["ark_death"] = "death_01",
    ["ark_death_fallback"] = "arkaia_m_beaten_downtofloor",

    ["ark_throwkaguya"] = "arkaia_m_throw_paperseal",

    ["ark_startpoingos"] = "arkaia_m_ni_atk_ninjutsu_d54nj3_rasenganstart",
    ["ark_looppoings"] = "arkaia_m_ni_atk_ninjutsu_rasengun_run_lv1_loop",
    ["ark_poingosfin"] = "arkaia_ninjutsu_attack_rasenganinvisible_attack_end",

    ["dance"] = "arkaia_lobby_etc_emotion_dance_type09_loop",

    ["ark_kenjutsu_combat"] = "arkaia_m_bigsword_idle_loop",
    ["ark_kenjutsu_marche"] = "arkaia_naruto_combatant_walk",
    ["ark_kenjutsu_slash"] = "arkaia_sword_turnslashing_left",

    ["ark_ken_percee"] = "arkaia_customman_attack_sword01_yy_retarget",
    ["ark_ken_rite"] = "arkaia_m_sd_attack_2edgesword_cmb_06",
    ["ark_ken_rite_victim"] = "arkaia_m_beaten_downtofloor",
    ["ark_ken_voie_start"] = "arkaia_lobby_etc_emotion_lee_etc_team_type1_wait_start",
    ["ark_ken_voie_loop"] = "arkaia_lobby_etc_emotion_lee_etc_team_type1_wait_loop",
    ["ark_ken_tempete"] = "arkaia_sword_smalljumpslashingshoulder",
    ["ark_ken_frappe_uppercut"] = "arkaia_naruto_juk_a_crourch_uppercut_r",
    ["ark_ken_frappe_downstrike"] = "arkaia_sword_ae_downstrike",
    ["ark_ken_lame_dragon"] = "arkaia_m_sd_attack_sword_06_rightupslashing",
    ["ark_ken_lame_dragon_victim"] = "arkaia_beaten_bellydown_large_loop",
    ["ark_lame_couperet_spec"] = "sword_ae_upperslashandstab",

    ["ark_katana_hit_1"] = "arkaia_sword_turnslashing_left",
    ["ark_katana_hit_2"] = "arkaia_m_attack_chakrakatana_a_reversediagonalslash",
    ["ark_katana_hit_3"] = "arkaia_m_attack_chakrakatana_b_cmb_04_b",
    ["ark_katana_hit_4"] = "arkaia_m_attack_chakrakatana_a_rightupslashing",
    ["ark_katana_combo_1"] = "arkaia_m_attack_chainsickle_doubleslash",
    ["ark_katana_combo_2"] = "arkaia_m_sd_attack_2edgesword_cmb_04",

    ["ark_katana_dash"] = "arkaia_customman_attack_sword01_yy_retarget",
    ["ark_corail_cast"] = "arkaia_m_sd_attack_chakraspear_a_turnslashing_slashingshoulder_retarge",
    ["ark_katana_uppercut"] = "arkaia_naruto_juk_a_crourch_uppercut_r",
    ["ark_katana_aerial_combo"] = "arkaia_m_attack_aerial_twinfang_figureeighthit",
    ["ark_katana_aerial_finish"] = "arkaia_m_attack_ssp_t_kunai_cmb_06",
    ["ark_shinobu_flash_quickdraw"] = "arkaia_m_attack_chakrakatana_a_quickdrowslash",
    ["ark_katana_slam_down"] = "arkaia_sword_ae_downstrike",
    ["ark_katana_victim_fall"] = "arkaia_m_beaten_downtofloor",
    ["ark_katana_victim_spinoff"] = "arkaia_m_beaten_spinblowoff",

    -- ── LE KATANA D'ESSAI ───────────────────────────────────────────────────
    --
    --  L'ARME EST RETIREE DU SERVEUR POUR LE MOMENT (septembre 2026) : plus de
    --  SWEP, plus d'objet, plus d'entree dans `sh_sword_config.lua`. Les cles
    --  ci-dessous restent, parce qu'elles ne coutent rien et que
    --  `ark_playanim ark_test_garde` sert encore a regarder une posture sans
    --  arme. Pour la faire revenir : `git revert` du commit qui l'a retiree.
    --
    --  UN SEUL ENDROIT A MODIFIER POUR ESSAYER UNE ANIMATION. Ces lignes ne
    --  servaient qu'a cette arme, que personne d'autre ne pouvait sortir :
    --  changer l'une d'elles ne touche AUCUN joueur.
    --
    --  Elles partent volontairement identiques a celles du katana, pour que
    --  l'arme fonctionne avant la premiere modification. On remplace ensuite
    --  la sequence a droite, une ligne a la fois, et on compare les deux lames
    --  cote a cote en jeu.
    --
    --  Pour trouver un nom de sequence, deux outils qui existent deja :
    --      ark_seqlist <chemin.mdl>   liste les sequences d'un modele
    --      ark_seqlist                celles de l'entite sous le viseur
    --      ark_playanim ark_test_garde   joue une cle sur soi, sans se battre
    --
    --  Un nom de sequence inconnu ne provoque AUCUNE erreur : l'animation ne
    --  se joue simplement pas, et le joueur reste sur sa posture precedente.
    --  C'est le piege habituel — si rien ne bouge, c'est le nom qui est faux.

    -- La posture : garde a l'arret, et marche. C'est ce qui se voit le plus.
    ["ark_test_garde"]        = "arkaia_m_bigsword_idle_loop",
    ["ark_test_marche"]       = "arkaia_naruto_combatant_walk",

    -- LES COUPS DE L'ENCHAINEMENT NE SONT PLUS ICI.
    --
    --  Ils viennent du banc de montage, et son export les declare lui-meme :
    --  `ark_kenjutsu/lua/autorun/sh_kenjutsu_combos.lua`. Chaque clip y porte
    --  sa cle ET sa sequence, donc les recopier ici serait une deuxieme verite
    --  qui divergerait au premier remontage.
    --
    --  Pour changer l'enchainement, on recolle l'export — rien a toucher ici.

    -- Le dash du clic droit.
    ["ark_test_dash"]         = "arkaia_customman_attack_sword01_yy_retarget",

    ["ark_mortrp"] = "arkaia_lobby_etc_emotion_cry_type01_loop",
    ["ark_porter"] = "arkaia_m_beaten_frozen_loop",

    ["ark_nuibari"] = "arkaia_sword_cmb_09",
    ["ark_secondeslash"] = "arkaia_m_sd_attack_sword_06_rightupslashing",
    ["ark_paradekenj"] = "h_block_forward_riposte",
    ["ark_coconanim"] = "arkaia_m_ni_atk_ninjutsu_aerial_d33nj1_charge_loop",
    ["ark_dragoneau"] = "arkaia_m_ni_atk_ninjutsu_d21nj2_start",
    ["ark_petale_rose_sol"] = "kb_mha3_em000_emotionact000.018",
    ["ark_petale_rose_air"] = "arkaia_customman_attack_aerial_sword01_y_retarget",
    ["ark_suiton_armure_cast"] = "arkaia_m_ni_atk_ninjutsu_aerial_d28nj1",
    ["ark_jashin_ritual_cast"] = "arkaia_rengoku_a_p0012_v00_c00_splrgkst01_0",
    ["ark_jashin_ritual_loop"] = "arkaia_rengoku_a_p0012_v00_c00_atkcmbs01_1",
    ["ark_jashin_cs_slash"] = "arkaia_m_attack_chainsickle_rightslash",
    ["ark_jashin_cs_tornado"] = "arkaia_08_tanjiro_a_p0001_v00_c00_atkskl01_3",
    ["ark_jashin_start"] = "arkaia_jashin_start",
    ["ark_kubikiribocho_spec"] = "arkaia_rengoku_a_p0012_v00_c00_atkcmbs01_2",
    ["ark_shibuki_explosion"] = "arkaia_tengen_a_p0013_v00_c00_atkcmbw03d01",
    ["ark_gunbai_reflect"] = "arkaia_tengen_a_p0013_v00_c00_atkawake01",
    ["ark_hiramekarei_spec"] = "arkaia_sword_jumprowlingslashing",
    ["ark_samehada_spec"] = "arkaia_sword_samehadadashcut",
    ["ark_kabutowari_spec"] = "arkaia_tengen_a_p0013_v00_c00_atkskl01_cut",
    ["ark_kabutowari_slash_1"] = "arkaia_m_attack_chakrakatana_b_cmb_05",
    ["ark_kabutowari_slash_2"] = "arkaia_rengoku_a_p0012_v00_c00_atkcmbw03d01",

    ["ark_lame_chakra_deploy"] = "arkaia_06_nezuko_a_p0002_v00_c00_atkawake01_cut",
    ["ark_lame_chakra_special"] = "arkaia_nezuko_a_p0002_v00_c00_atkcmbw03d01_0",

    ["ark_lame_hashira_seisme"] = "arkaia_m_sd_attack_2edgesword_cmb_05",

    -- ── Clan Karatachi ───────────────────────────────────────────────────
    -- Les 9 sequences d'origine du clan (bases d'anim cancer + cyber).
    ["ark_karatachi_dash"]           = "arkaia_m_hand_dashstep_front",              -- Avancee Spectrale
    ["ark_karatachi_finisher"]       = "arkaia_m_sd_attack_2edgesword_cmb_05",      -- coup final a l'epee
    ["ark_karatachi_victim_ground"]  = "arkaia_m_beaten_downtofloor",               -- victime plaquee au sol
    ["ark_karatachi_victim_head"]    = "arkaia_m_beaten_left_head",                 -- victime : coup a la tete
    ["ark_karatachi_victim_chin"]    = "arkaia_m_beaten_lowfront_chin",             -- victime : uppercut menton
    ["ark_karatachi_slash"]          = "arkaia_m_ni_heal_ninjutsu_chakradissectionblade_end", -- taillade (lame de chakra)
    ["ark_karatachi_cast"]           = "arkaia_m_ni_sht_ninjutsu_flamecontrol",     -- cast / controle
    ["ark_karatachi_throw"]          = "arkaia_ninjutsu_trow_d27nj1",               -- lancer
    ["ark_karatachi_throw_tandem"]   = "arkaia_ninjutsu_trow_tandempaperbomb",      -- lancer tandem

    ["ark_lame_couperet_spec"] = "arkaia_m_sd_attack_sword04_x",
    ["ark_couperet_start"] = "arkaia_m_sd_attack_sword04_x",
    ["ark_couperet_finish"] = "arkaia_m_sd_attack_sword04_xx",
    ["ark_epee_foudre_special"] = "arkaia_m_sd_attack_aerial_sword04_xx",

    ["ark_epee_brume_spec"] = "arkaia_m_attack_99spear_slashhorizon",

    ["ark_pistolet_eau"] = "arkaia_m_attack_chakragun_b_rightshoot",
    ["ark_armure_eau"] = "arkaia_customman_shadowclone_ninjutsu_c4karura_end_retarget",
    ["ark_liquefaction"] = "arkaia_m_ni_def_ninjutsu_mudwall",
    ["ark_doton_armure_pierre"] = "arkaia_m_ni_def_ninjutsu_sandshield",
    ["ark_doton_rempart"] = "arkaia_m_ni_def_ninjutsu_mudwall",

    ["ark_hoshigaki_instinct"] = "arkaia_m_ni_def_ninjutsu_d61nj1_start",
    ["ark_hoshigaki_megalodon"] = "arkaia_ninjutsu_attack_woodendragon",
    ["ark_hoshigaki_hamecon"] = "arkaia_m_throw_blastingsphere",
    ["ark_hoshigaki_hamecon_air"] = "arkaia_m_throw_aerial_chakrabs",
    ["ark_hoshigaki_prison"] = "arkaia_ninjutsu_defend_sharkbomb_charge_start",

    ["ark_rasengan_charge_start"] = "arkaia_m_ni_atk_ninjutsu_rasengun_charge_lv1",
    ["ark_rasengan_charge_mid"] = "arkaia_m_ni_atk_ninjutsu_rasengun_charge_lv2tolv3",
    ["ark_rasengan_charge_loop"] = "arkaia_m_ni_atk_ninjutsu_rasengun_charge_lv2tolv3_loop",
    ["ark_rasengan_run_loop"] = "arkaia_ninjutsu_attack_rasengun_run_lv1_loop",
    ["ark_rasengan_hit"] = "arkaia_ninjutsu_attack_rasengun_attack_lv1_end",

    ["ark_chidori_ketsumei_charge"] = "arkaia_m_ni_sht_ninjutsu_chidori_charge_lv2tolv3",
    ["ark_chidori_ketsumei_run_loop"] = "arkaia_m_ni_sht_ninjutsu_chidori_run_lv3_loop",
    ["ark_chidori_ketsumei_hit_end"] = "arkaia_m_ni_sht_ninjutsu_chidori_attack_lv3_end",

    ["ark_morsure_soin_run"] = "arkaia_ninjutsu_attack_lightningblade_run_loop",
    ["ark_morsure_soin_hit"] = "arkaia_m_ni_atk_ninjutsu_lariat_end",

    ["ark_tai_double_kick"] = "arkaia_m_attack_chakragloves_b_doublepunch_kick",
    ["ark_tai_double_kick_victim_hit1"] = "arkaia_bete_a_p0004_v00_c00_baseguardhit01_add",
    ["ark_tai_double_kick_victim_hit2"] = "arkaia_bete_a_p0004_v00_c00_baseguardhit02_add",
    ["ark_tai_double_kick_victim_hit3"] = "arkaia_naruto_juk_a_fallside_l",
    ["ark_tai_kick"] = "arkaia_m_attack_chakrafist_b_doubleturnkick_large",
    ["ark_tai_kick_victim_fall"] = "arkaia_m_beaten_spinblowoff_bound_conect_tofall",
    ["ark_tai_kick_victim_stand"] = "arkaia_m_beaten_spinblowoff_conect_tostand",
    ["ark_tai_bourrasque"] = "arkaia_naruto_juk_a_btwist_kick",
    ["ark_tai_tornade"] = "arkaia_lobby_etc_emotion_attack_hand_windmill",
    ["ark_tai_big_punch"] = "arkaia_attack_hyuga_16",
    ["ark_tai_feet_forward"] = "arkaia_m_attack_a_bangles_cmb_03",
    ["ark_tai_feet_forward_victim"] = "arkaia_beaten_aerial_large_front_conect_tofall",
    ["ark_tai_lotus_start"] = "arkaia_m_attack_chakragloves_b_uppercut_large",
    ["ark_tai_lotus_end"] = "arkaia_ninjutsu_attack_leafflashheeldropkick",
    ["ark_tai_lotus_victim_rise"] = "arkaia_m_beaten_fall_behind_loop",
    ["ark_tai_lotus_victim_fall1"] = "arkaia_m_beaten_fall_chaseattack_loop",
    ["ark_tai_lotus_victim_fall2"] = "arkaia_m_beaten_fall_front_loop",
    -- Devastateur et Charge Guerriere ne jouaient AUCUN geste : leurs cles
    -- n'etaient pas declarees (retirees avec le chantier anims du 26/08), le
    -- jeu cherchait une sequence au nom de la cle (« Sequence not found »).
    -- Noms verifies dans anim_extension_cancer.mdl, publie et du depot
    -- (24/10/2026) ; aucun n'est additif.
    ["ark_tai_devastateur_start"]       = "arkaia_m_attack_hand_lowkicktokickup",
    ["ark_tai_devastateur_victim_hit1"] = "arkaia_m_beaten_lowfront_chin",
    ["ark_tai_devastateur_victim_air"]  = "arkaia_m_beaten_spinblowoff_large_up",
    ["ark_tai_devastateur_end"]         = "arkaia_m_attack_aerial_hand_turnheeldropkick",
    ["ark_tai_charge"]                  = "arkaia_m_attack_hand_chargeattack",

    ["ark_eventail_atk1"] = "arkaia_m_attack_aerial_ssp_mdrfan_cmb_01",
    ["ark_eventail_atk2"] = "arkaia_m_attack_aerial_ssp_mdrfan_cmb_02",
    ["ark_eventail_spec"] = "arkaia_m_attack_aerial_bashofan",

    ["ark_griffes_atk1"] = "arkaia_nezuko_a_p0002_v00_c00_atkawake01",
    ["ark_griffes_atk2"] = "arkaia_nezuko_a_p0002_v00_c00_atkcmbw03",
    ["ark_griffes_spec"] = "arkaia_gekko_attack",

    ["ark_kirin_cast"] = "arkaia_ninjutsu_trow_kirin",

    ["ark_gate_open"] = "arkaia_ninjutsu_attack_eightinnergatessixth",

    ["ark_medic_heal"] = "arkaia_m_ni_heal_ninjutsu_d26nj3",
    ["ark_medic_scalpel"] = "arkaia_ninjutsu_heal_insectjamming",
    ["ark_medic_blood_revival"] = "arkaia_ninjutsu_heal_mitoticregeneration",

    ["ark_combattant_frenesie"] = "arkaia_ninjutsu_attack_eightinnergatessixth",
    ["ark_combattant_renforcement"] = "arkaia_m_attack_chakrawire_cmb_03",
    ["ark_combattant_ruee_start"] = "arkaia_base_chakrajump_charge_start",
    ["ark_combattant_ruee_loop"] = "arkaia_base_chakrajump_charge_loop",
    ["ark_combattant_ruee_victim"] = "arkaia_akaza_a_p1012_v00_c90_atkthrow01_dmg",
    ["ark_combattant_impact"] = "arkaia_akaza_a_p1012_v00_c90_atkcmbw03d01",

    ["auto_attack_combattant1"] = "arkaia_auto_attack_combattant1",
    ["auto_attack_combattant2"] = "arkaia_auto_attack_combattant2",
    ["auto_attack_combattant3"] = "arkaia_auto_attack_combattant3",
    ["auto_attack_combattant4"] = "arkaia_auto_attack_combattant4",
    ["auto_attack_combattant5"] = "arkaia_auto_attack_combattant5",
    ["auto_attack_combattant6"] = "arkaia_auto_attack_combattant6",

    ["auto_attack_medecin1"] = "arkaia_auto_attack_medecin1",
    ["auto_attack_medecin2"] = "arkaia_auto_attack_medecin2",
    ["auto_attack_medecin3"] = "arkaia_auto_attack_medecin3",
    ["auto_attack_medecin4"] = "arkaia_auto_attack_medecin4",
    ["auto_attack_medecin5"] = "arkaia_auto_attack_medecin5",
    ["auto_attack_medecin6"] = "arkaia_auto_attack_medecin6",
    ["auto_attack_medecin7"] = "arkaia_auto_attack_medecin7",

    ["auto_attack_mirage1"] = "arkaia_auto_attack_mirage1",
    ["auto_attack_mirage2"] = "arkaia_auto_attack_mirage2",
    ["auto_attack_mirage3"] = "arkaia_auto_attack_mirage3",
    ["auto_attack_mirage4"] = "arkaia_auto_attack_mirage4",
    ["auto_attack_mirage5"] = "arkaia_auto_attack_mirage5",

    ["m_attack_chakraknuckleb_cmb02"] = "arkaia_m_attack_chakraknuckleb_cmb02",
    ["m_attack_chakraknucklea_cmb02"] = "arkaia_m_attack_chakraknucklea_cmb02",
    ["m_attack_chakraknuckleb_cmb01"] = "arkaia_m_attack_chakraknuckleb_cmb01",

    ["m_attack_ssp_nrt_kunai_cmb_01"] = "arkaia_m_attack_ssp_t_kunai_cmb_01",
    ["m_attack_ssp_nrt_kunai_cmb_02"] = "arkaia_m_attack_ssp_t_kunai_cmb_02",
    ["m_attack_ssp_nrt_kunai_cmb_03"] = "arkaia_m_attack_ssp_t_kunai_cmb_03",
    ["m_attack_ssp_nrt_kunai_cmb_04"] = "arkaia_m_attack_ssp_t_kunai_cmb_04",
    ["m_attack_ssp_nrt_kunai_cmb_05"] = "arkaia_m_attack_ssp_t_kunai_cmb_05",

    ["ark_inkuton_singe_prep"] = "arkaia_ninjutsu_defend_dragonflamebombs_start",
    ["ark_inkuton_singe_attack"] = "arkaia_ninjutsu_attack_d63nj3_cmb00_i",
    ["ark_inkuton_scroll_throw"] = "arkaia_ninjutsu_trow_scrollgod_type02",

    ["ark_inuzuka_beastmode"] = "arkaia_nezuko_a_p0002_v00_c00_atkskl04_2",
    ["ark_inuzuka_sniff"] = "arkaia_06_nezuko_a_p0002_v00_c00_atkcmbs01_1",
    ["ark_inuzuka_garuga"] = "arkaia_enmu_a_p1011_v00_c00_dmgspin01_1",
    ["ark_sakin_nuage_flight"] = "arkaia_sumnj02_customman_ride_fly_loop",

    ["ark_kusamaru_cycle"] = "arkaia_naruto_yamato_ninjutsu_deepforestemergence",
    ["ark_kusamaru_ronce"] = "arkaia_ninjutsu_heal_d41nj1",
    ["ark_kusamaru_fleurs"] = "arkaia_naruto_juk_a_stanceb_upper_l_ip",
    ["ark_kusamaru_pollen"] = "arkaia_m_ni_heal_ninjutsu_aerial_airpalm",
    ["ark_kusamaru_seve"] = "arkaia_m_ni_heal_ninjutsu_aerial_d41nj1",

    ["ark_sabaku_genin"] = "arkaia_m_ni_atk_ninjutsu_almightypush_start",
    ["ark_sabaku_chunin"] = "arkaia_ninjutsu_heal_twinlionfists_start",
    ["ark_sabaku_tokubetsu"] = "arkaia_naruto_yamato_ninjutsu_domedwall",
    ["ark_sabaku_jonin"] = "arkaia_m_ni_heal_ninjutsu_aerial_d24nj2",
    ["ark_sabaku_rang_s"] = "arkaia_ninjutsu_heal_dlcnj04_l",

    ["ark_sakin_genin"] = "arkaia_naruto_juk_a_stanceb_push_rt",
    ["ark_sakin_chunin"] = "arkaia_ninjutsu_heal_shadowpossessionattack",
    ["ark_sakin_kakunin"] = "arkaia_lobby_etc_emotion_pose_type10_start",
    ["ark_sakin_tkj"] = "arkaia_ninjutsu_trow_aerial_shikigamidanceshield",
    ["ark_sakin_cercueil"] = "arkaia_v3_gaara_jutsu",   -- Cercueil d'Or : bras tendu (teaser d'octobre)
    ["ark_sakin_kage"] = "arkaia_m_attack_99spear_thrust",

    ["ark_meiton_vague"] = "arkaia_ninjutsu_attack_dlcnj06_outonehand",

    ["ark_hyuga_paumes_stance"] = "arkaia_m_ni_heal_ninjutsu_d51nj2_shadowclone_idle_type04",

    ["ark_senju_cataclysme_charge"] = "arkaia_m_chakrajump_vertical_charge_start",
    ["ark_senju_cataclysme_loop"] = "arkaia_m_chakrajump_vertical_charge_loop",
    ["ark_senju_cataclysme_punch"] = "arkaia_m_attack_benihien_blastpunch",

    ["ark_deiton_crachat"] = "arkaia_ninjutsu_defend_d61nj2_start",
    ["ark_deiton_loups"] = "arkaia_ninjutsu_defend_bdhouse",

    ["ark_shukaku_hand"] = "arkaia_ninjutsu_attack_dlcnj06_outonehand",

    ["ark_shoton_cristal"] = "arkaia_ninjutsu_attack_d45nj1_start",
    ["ark_shoton_armure"] = "arkaia_ninjutsu_defend_dragonflamebombs_start",
    ["ark_shoton_rockets_launch"] = "arkaia_base_jump_vertical",
    ["ark_shoton_rockets_aerial"] = "arkaia_ninjutsu_defend_aerial_needlejizo_loop",
    ["ark_shoton_spikes"] = "arkaia_m_sd_attack_insect_cmb_05",
    ["ark_shoton_dragon"] = "arkaia_ninjutsu_attack_d72nj1_handseal",

    ["ark_sit"] = "arkaia_lobby_etc_emotion_sitting_pattern_01_loop",

    -- assise de salle de classe : dos droit, mains sur les cuisses
    ["ark_academie_assis"] = "arkaia_emotes_v2_sit2",

    ["ark_bakuton_mount_start"] = "arkaia_lobby_etc_emotion_sitting_pattern_01_start",
    ["ark_bakuton_mount_loop"] = "arkaia_lobby_etc_emotion_sitting_pattern_01_loop",
    ["ark_bakuton_mount_end"] = "arkaia_lobby_etc_emotion_sitting_pattern_01_end",
    ["ark_victim_burn"] = "arkaia_beaten_burn_type01",

    ["ark_katon_fire_dome_burn"] = "arkaia_m_beaten_burn_type01",
    ["ark_inkuton_hit"] = "arkaia_akaza_a_p1012_v00_c90_baseguardhit02_add",

    ["ark_chaine_chakra_attract"] = "arkaia_m_attack_chainsickle_attract",
    ["ark_chaine_chakra_victim_start"] = "arkaia_beaten_aerial_universalpull_start",
    ["ark_chaine_chakra_victim_loop"] = "arkaia_beaten_aerial_universalpull_loop",
    ["ark_chaine_chakra_victim_end"] = "arkaia_beaten_aerial_universalpull_front_end",


    ["ark_aura_soin"] = "arkaia_m_ni_heal_ninjutsu_aerial_insectjamming",

    ["ark_scorpion_invocation"] = "arkaia_real_mudra_invocation",

    ["ark_rasenshuriken"] = "arkaia_m_ni_atk_ninjutsu_aerial_truerasenshuriken",

    ["ark_kunai_throw"] = "arkaia_m_throw_kunai_front",
    ["ark_kunai_hit"] = "arkaia_m_beaten_kunai",

    ["ark_chute_dash"] = "arkaia_m_hand_dashstep_front",
    ["ark_chute_grab"] = "arkaia_m_attack_chakrawire_cmb_05",
    ["ark_chute_throw_start"] = "arkaia_ninjutsu_trow_d23nj3_start",
    ["ark_chute_fall_hold"] = "arkaia_sumnj03_customman_fall_loop",
    ["ark_chute_landing"] = "arkaia_ninjutsu_trow_d27nj3_end",
    ["ark_chute_victim_spin"] = "arkaia_m_beaten_spinblowoff",
    ["ark_chute_victim_fall"] = "arkaia_m_beaten_fall_behind_loop",
    ["ark_chute_victim_ground"] = "arkaia_m_beaten_downtofloor",
    ["ark_chute_victim_held"] = "arkaia_ninjutsu_attack_d50nj1_loop",

    -- Bogoss Impact : alias dedies pour pouvoir changer ces anims sans toucher
    -- a celles de la Foudre Cryogenique, qui partage les memes sequences.
    ["ark_bogoss_jump"] = "arkaia_07_jump",
    -- Moment etoile : pose tenue en l'air pendant la pause, la camera tourne autour.
    ["ark_bogoss_hover"] = "arkaia_m_ni_atk_ninjutsu_d62nj1_loop_up",
    ["ark_bogoss_dive"] = "arkaia_sumnj03_customman_fall_loop",
    -- Impact : la frappe puis la sortie de posture.
    ["ark_bogoss_impact"] = "arkaia_m_ni_atk_ninjutsu_flyinglv2_hit",
    ["ark_bogoss_landing"] = "arkaia_m_ni_atk_ninjutsu_flyinglv2_end",
    ["ark_bogoss_victim_ground"] = "arkaia_m_beaten_downtofloor",

    ["ark_kami_papillon"] = "arkaia_ninjutsu_trow_scrollgod_type02",
    ["ark_kami_lance_throw"] = "arkaia_m_ni_def_ninjutsu_d35nj2_throw",
    ["ark_kami_roues"] = "arkaia_ninjutsu_trow_scrollgod_type02",
    ["ark_kami_cocon_start"] = "arkaia_m_ni_heal_ninjutsu_d26nj3",
    ["ark_kami_cocon_loop"] = "arkaia_m_ni_heal_ninjutsu_aerial_insectjamming",
    ["ark_kami_faucheuse_start"] = "arkaia_ninjutsu_attack_eightinnergatessixth",
    ["ark_kami_faucheuse_slash1"] = "arkaia_m_attack_aerial_chainsickle_slash",
    ["ark_kami_faucheuse_slash2"] = "arkaia_m_attack_chainsickle_doubleslash",
    ["ark_kami_faucheuse_slash3"] = "arkaia_m_sd_attack_2edgesword_cmb_06",
    ["ark_kami_faucheuse_slash4"] = "arkaia_sword_ae_downstrike",

    ["ark_sacrifice_cast"] = "arkaia_v3_tsunade_ninjutsu_healingld",
    ["ark_sacrifice_end"]  = "arkaia_m_ni_def_ninjutsu_d82nj1_guard_end",

    ["ark_swim_idle"] = "swim_idle_all",

    ["ark_jugo_hache_start"] = "arkaia_lobby_orochimaru_etc_team_type1_wait_start",
    ["ark_jugo_hache_loop"]  = "arkaia_lobby_orochimaru_etc_team_type1_wait_loop",
    ["ark_jugo_hache_end"]   = "arkaia_lobby_orochimaru_etc_team_type1_wait_end",

    ["ark_jugo_hache_atk1"] = "arkaia_v3_jugoatk1",
    ["ark_jugo_hache_atk2"] = "arkaia_v3_jugoatk2",
    ["ark_jugo_hache_atk3"] = "arkaia_v3_jugoatk3",
    ["ark_jugo_hache_atk4"] = "arkaia_v3_jugoatk4",

    ["ark_vignes_victime"] = "arkaia_m_beaten_struggle_loop",

    ["ark_parade_mugen_charge"] = "arkaia_m_ni_heal_ninjutsu_d51nj1_charge_loop",

    ["ark_propulseurs_charge"]      = "arkaia_07_enmu_a_p1011_v00_c00_baserun01_1",
    ["ark_propulseurs_prep"]        = "arkaia_v3_lee_ninjutsu_teleportation_charge_loop",
    ["ark_propulseurs_uppercut"]    = "arkaia_m_attack_chakragloves_b_uppercut",
    ["ark_propulseurs_aerial"]      = "arkaia_v3_lee_ninjutsu_leafrisingwind",
    ["ark_propulseurs_finisher"]    = "arkaia_v3_lee_ninjutsu_leafflashheeldropkick",
    ["ark_propulseurs_victim_stun"] = "arkaia_kb_mha3_dm040_dmgstun",
    ["ark_propulseurs_suspension"]  = "arkaia_m_attack_aerial_benihien_cutsenpucut",
    ["ark_propulseurs_victim_fall"] = "arkaia_06_enmu_a_p1011_v00_c00_dmgfall01_1",

    ["ark_suiken_idle"] = "arkaia_lobby_orochimaru_etc_team_type1_wait_loop",

    -- Sanbi (Isobu) — aura du chakra
    ["ark_isobu_aura_transform"] = "kb_mha3_co180_plusultrabegin.002",

    ["ark_raikiri_charge"] = "arkaia_m_ni_atk_land_torasenganinvisiblecharge",
    ["ark_raikiri_run"]    = "arkaia_08_insect_a_p0011_v00_c00_baserun01_1",
    ["ark_raikiri_hit"]    = "arkaia_ninjutsu_attack_aerial_rasengan_end",

    ["ark_korameguron_ride"] = "arkaia_kb_mha3_co193_revivalidle",

    -- Sceau de Barriere (fuinjutsu RP) : trace du sceau, puis posture tenue
    -- pendant que le dome de chakra se deploie.
    ["ark_sceau_barriere_pose"] = "arkaia_naruto_yamato_ninjutsu_domedwall",
    ["ark_sceau_barriere_dome"] = "arkaia_naruto_yamato_ninjutsu_deepforestemergence",

    -- Transposition Yamanaka : mudra tendu vers la cible, l'esprit part avec.
    ["ark_yamanaka_transposition"] = "arkaia_m_ni_atk_ninjutsu_aerial_d72nj1_handseal",
    -- Deconnexion des Esprits : le corps dont l'esprit a ete coupe, debout et
    -- vide, qui vacille sur place (meme posture que le sommeil force).
    ["ark_yamanaka_deconnexion_victime"] = "arkaia_act_stunning",
    ["ark_bonten_mark"] = "arkaia_m_ni_atk_ninjutsu_aerial_d72nj1_handseal",
    ["ark_bonten_swap"] = "arkaia_ninjutsu_attack_teleportation_end",
    ["ark_kurotsuki_jump"] = "arkaia_07_jump",
    ["ark_kurotsuki_charge"] = "arkaia_m_ni_atk_ninjutsu_massiverasengan",
    ["ark_kurotsuki_throw"] = "arkaia_m_throw_d55nj1_ple_move",

    -- Spheres gravitationnelles de la pupille (sub_ohirume.lua). Publiees dans
    -- le slot wOS anim_extension_mod15 (article 3788443911) : atteignables par
    -- tous les modeles. Activation et deviation sont masquees au haut du corps.
    ["ark_ohirume_activation"]     = "ohirume_activation",
    ["ark_ohirume_formation"]      = "ohirume_formation",
    ["ark_ohirume_controle"]       = "ohirume_controle",
    ["ark_ohirume_lancer"]         = "ohirume_lancer",
    ["ark_ohirume_attraction"]     = "ohirume_attraction",
    ["ark_ohirume_ecrasement"]     = "ohirume_ecrasement",
    ["ark_ohirume_deviation"]      = "ohirume_deviation",
    ["ark_ohirume_vol"]            = "ohirume_vol",
    ["ark_ohirume_vol_rapide"]     = "ohirume_vol_rapide",
    ["ark_ohirume_vol_atterrissage"] = "ohirume_vol_atterrissage",
    -- Vol : decollage (1 s) -> ohirume_vol (boucle) -> atterrissage (1,1 s).
    ["ark_ohirume_vol_decollage"]  = "ohirume_vol_decollage",
    -- Vol par direction (touches), montee (Espace) / descente (Ctrl), et les
    -- bras croises / ouverts a l'entree et a la sortie du vol rapide.
    ["ark_ohirume_vol_avant"]          = "ohirume_vol_avant",
    ["ark_ohirume_vol_arriere"]        = "ohirume_vol_arriere",
    ["ark_ohirume_vol_gauche"]         = "ohirume_vol_gauche",
    ["ark_ohirume_vol_droite"]         = "ohirume_vol_droite",
    ["ark_ohirume_vol_avant_gauche"]   = "ohirume_vol_avant_gauche",
    ["ark_ohirume_vol_avant_droite"]   = "ohirume_vol_avant_droite",
    ["ark_ohirume_vol_arriere_gauche"] = "ohirume_vol_arriere_gauche",
    ["ark_ohirume_vol_arriere_droite"] = "ohirume_vol_arriere_droite",
    ["ark_ohirume_vol_montee"]         = "ohirume_vol_montee",
    ["ark_ohirume_vol_descente"]       = "ohirume_vol_descente",
    ["ark_ohirume_vol_bras_croises"]   = "ohirume_vol_bras_croises",
    ["ark_ohirume_vol_bras_ouverts"]   = "ohirume_vol_bras_ouverts",
    ["ark_ohirume_victime_attiree_debut"]  = "ohirume_victime_attiree_debut",
    ["ark_ohirume_victime_attiree_boucle"] = "ohirume_victime_attiree_boucle",
    ["ark_ohirume_victime_attiree_fin"]    = "ohirume_victime_attiree_fin",
    ["ark_ohirume_victime_ecrasee_debut"]  = "ohirume_victime_ecrasee_debut",
    ["ark_ohirume_victime_ecrasee_boucle"] = "ohirume_victime_ecrasee_boucle",
    ["ark_ohirume_victime_ecrasee_fin"]    = "ohirume_victime_ecrasee_fin",
    ["ark_ohirume_victime_repoussee"] = "ohirume_victime_repoussee",
    ["ark_ohirume_victime_soufflee"]  = "ohirume_victime_soufflee",
    ["ark_ohirume_victime_relevee"]   = "ohirume_victime_relevee",

    -- Hokai no In (sub_hokai_no_in) : paume sur la poitrine, signe tenu pendant
    -- la charge, bras tendu paume ouverte a la detonation.
    ["ark_hokai_apposition"] = "arkaia_v3_tsunade_ninjutsu_nervousrupture_end",
    ["ark_hokai_charge"]     = "arkaia_v3_shikamaru_ninjutsu_shadowpossession_loop",
    ["ark_hokai_detonation"] = "arkaia_v3_pain_ninjutsu_universalpull",
}

