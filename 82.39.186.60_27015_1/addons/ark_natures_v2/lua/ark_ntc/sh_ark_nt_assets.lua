-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sh_ark_nt_assets.lua
-- ───────────────────────────────────────────────────────────────
-- GÉNÉRÉ par generer_assets.py — ne pas éditer à la main.
-- 2026-10-21 14:35 ; sources : anims_sons.json=True, inventaire_vfx.json=True, seq_cancer_mdl.tsv=1921, M1 FX_NANOS=9
-- Nom d'origine (sans « arkaia-game:: ») -> asset GMod. Absent = sans effet (journalisé).
--   ANIMS : 49 résolus, 0 absents
--   SONS : 113 résolus, 0 absents
--   VFX : 168 résolus, 5 absents
--   MAILLAGES : 0 résolus, 7 absents
--   DECALS : 0 résolus, 0 absents
-- ───────────────────────────────────────────────────────────────

ARK_NTC = ARK_NTC or {}
local A = {}
ARK_NTC.Assets = A

A.ANIMS = {
    ["AKS_Down_01_Getup_Anim"] = "ark_aa_aks_down_01_getup_anim",  -- livrable anims
    ["Attack_CustomMan_Attack_SSp_MDRFan_cmb_04"] = "arkaia_m_attack_ssp_mdrfan_cmb_04",  -- livrable anims
    ["Attack_CustomMan_Ninjutsu_Aerial_D53NJ2_Backstep"] = "arkaia_m_ni_atk_ninjutsu_aerial_d53nj2_backstep",  -- livrable anims
    ["Attack_CustomMan_Ninjutsu_Aerial_Lariat_Start"] = "arkaia_m_ni_atk_ninjutsu_aerial_lariat_start",  -- livrable anims
    ["Attack_CustomMan_Ninjutsu_Aerial_Rasengan_Loop"] = "arkaia_m_ni_atk_ninjutsu_aerial_rasengan_loop",  -- livrable anims
    ["Attack_CustomMan_Ninjutsu_D63NJ3_Change"] = "arkaia_m_ni_atk_ninjutsu_d63nj3_change",  -- livrable anims
    ["Attack_CustomMan_Ninjutsu_D63NJ3_Change_Aerial"] = "arkaia_m_ni_atk_ninjutsu_d63nj3_change_aerial",  -- livrable anims
    ["Attack_CustomMan_Ninjutsu_DLCNJ06_HandConstruct"] = "arkaia_m_ni_atk_ninjutsu_dlcnj06_handconstruct",  -- livrable anims
    ["Attack_CustomMan_Ninjutsu_Lariat_End"] = "arkaia_m_ni_atk_ninjutsu_lariat_end",  -- livrable anims
    ["Attack_CustomMan_Ninjutsu_Lariat_Loop"] = "arkaia_m_ni_atk_ninjutsu_lariat_loop",  -- livrable anims
    ["Attack_CustomMan_Ninjutsu_Lariat_Start"] = "arkaia_m_ni_atk_ninjutsu_lariat_start",  -- livrable anims
    ["Attack_CustomMan_Ninjutsu_LightningBlade_Charge_Lv1"] = "arkaia_m_ni_atk_ninjutsu_lightningblade_charge_lv1",  -- livrable anims
    ["Attack_CustomMan_Ninjutsu_RasenSenkoCBS_End"] = "arkaia_m_ni_atk_ninjutsu_rasensenkocbs_end",  -- livrable anims
    ["Attack_CustomMan_Ninjutsu_Teleportation_Charge_Start"] = "arkaia_m_ni_atk_ninjutsu_teleportation_charge_start",  -- livrable anims
    ["Attack_CustomMan_Ninjutsu_WoodenDragon"] = "arkaia_m_ni_atk_ninjutsu_woodendragon",  -- livrable anims
    ["Base_CustomMan_Idle_Loop"] = "arkaia_m_idle_loop",  -- livrable anims
    ["Base_CustomMan_Jump_Vertical"] = "arkaia_m_jump_vertical",  -- livrable anims
    ["Beaten_CustomMan_Beaten_Aerial_DownToFloor_Conect_toStand"] = "arkaia_m_beaten_aerial_downtofloor_conect_tostand",  -- livrable anims
    ["Beaten_CustomMan_Beaten_Aerial_UniversalPull_Loop"] = "arkaia_m_beaten_aerial_universalpull_loop",  -- livrable anims
    ["Beaten_CustomMan_Beaten_BellyDown_Large_End"] = "arkaia_m_beaten_bellydown_large_end",  -- livrable anims
    ["Beaten_CustomMan_Beaten_BellyDown_Large_Loop"] = "arkaia_m_beaten_bellydown_large_loop",  -- livrable anims
    ["Beaten_CustomMan_Beaten_ElectricShock_End"] = "arkaia_m_beaten_electricshock_end",  -- livrable anims
    ["Beaten_CustomMan_Beaten_ElectricShock_Loop"] = "arkaia_m_beaten_electricshock_loop",  -- livrable anims
    ["Beaten_CustomMan_Beaten_Fall_Behind_Loop"] = "arkaia_m_beaten_fall_behind_loop",  -- livrable anims
    ["Beaten_CustomMan_Beaten_SpinBlowOff"] = "arkaia_m_beaten_spinblowoff",  -- livrable anims
    ["Beaten_CustomMan_Beaten_SpinBlowOff_Bound_Loop"] = "arkaia_m_beaten_spinblowoff_bound_loop",  -- livrable anims
    ["Beaten_CustomMan_Beaten_SpinBlowOff_Conect_toStand"] = "arkaia_m_beaten_spinblowoff_conect_tostand",  -- livrable anims
    ["Beaten_CustomMan_Beaten_SpinBlowOff_Large_Up"] = "arkaia_m_beaten_spinblowoff_large_up",  -- livrable anims
    ["Defend_CustomMan_Ninjutsu_DLCNJ05_Start"] = "arkaia_m_ni_def_ninjutsu_dlcnj05_start",  -- livrable anims
    ["Defend_CustomMan_Ninjutsu_DomedWall"] = "arkaia_m_ni_def_ninjutsu_domedwall",  -- livrable anims
    ["Defend_CustomMan_Ninjutsu_SharkBomb_Charge_End"] = "arkaia_m_ni_def_ninjutsu_sharkbomb_charge_end",  -- livrable anims
    ["Defend_CustomMan_Ninjutsu_SuperSharkBomb"] = "arkaia_m_ni_def_ninjutsu_supersharkbomb",  -- livrable anims
    ["Heal_CustomMan_Ninjutsu_D24NJ1"] = "arkaia_m_ni_heal_ninjutsu_d24nj1",  -- livrable anims
    ["Heal_CustomMan_Ninjutsu_D41NJ1"] = "arkaia_m_ni_heal_ninjutsu_d41nj1",  -- livrable anims
    ["Heal_CustomMan_Ninjutsu_D51NJ2_Start"] = "arkaia_m_ni_heal_ninjutsu_d51nj2_start",  -- livrable anims
    ["Heal_CustomMan_Ninjutsu_FeatherIllusion_Loop"] = "arkaia_m_ni_heal_ninjutsu_featherillusion_loop",  -- livrable anims
    ["Heal_CustomMan_Ninjutsu_FeatherIllusion_Start"] = "arkaia_m_ni_heal_ninjutsu_featherillusion_start",  -- livrable anims
    ["Lobby_CustomMan_etc_Emotion_Pose_Type11_Start"] = "ark_nt_lobby_customman_etc_emotion_pose_type11_start",  -- livrable anims
    ["Shoot_CustomMan_Ninjutsu_Aerial_Fireball_Lv3"] = "arkaia_m_ni_sht_ninjutsu_aerial_fireball_lv3",  -- livrable anims
    ["Shoot_CustomMan_Ninjutsu_Aerial_PhoenixFlowerNC"] = "arkaia_m_ni_sht_ninjutsu_aerial_phoenixflowernc",  -- livrable anims
    ["Shoot_CustomMan_Ninjutsu_D90NJ1_Shoot_End"] = "ark_nt_shoot_customman_ninjutsu_d90nj1_shoot_end",  -- livrable anims
    ["Shoot_CustomMan_Ninjutsu_Fireball_Lv3"] = "arkaia_m_ni_sht_ninjutsu_fireball_lv3",  -- livrable anims
    ["Shoot_CustomMan_Ninjutsu_FlameControl"] = "arkaia_m_ni_sht_ninjutsu_flamecontrol",  -- livrable anims
    ["Shoot_CustomMan_Ninjutsu_GiantFlameBombs_End"] = "arkaia_m_ni_sht_ninjutsu_giantflamebombs_end",  -- livrable anims
    ["Shoot_CustomMan_Ninjutsu_GiantFlameBombs_Loop"] = "arkaia_m_ni_sht_ninjutsu_giantflamebombs_loop",  -- livrable anims
    ["Shoot_CustomMan_Ninjutsu_GiantFlameBombs_Start"] = "arkaia_m_ni_sht_ninjutsu_giantflamebombs_start",  -- livrable anims
    ["Shoot_CustomMan_Ninjutsu_LightningStrike"] = "arkaia_m_ni_sht_ninjutsu_lightningstrike",  -- livrable anims
    ["Shoot_CustomMan_Ninjutsu_PhoenixFlowerNC"] = "arkaia_m_ni_sht_ninjutsu_phoenixflowernc",  -- livrable anims
    ["Shoot_CustomMan_Ninjutsu_ShikigamiDanceShield"] = "arkaia_m_ni_sht_ninjutsu_shikigamidanceshield",  -- livrable anims
}

A.SONS = {
    ["Apparition_des_spheres"] = "ark_nt/Apparition_des_spheres.wav",  -- livrable sons
    ["ArkaiaSFX__Doton__Doton_Impact__ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_01_ASD"] = "ark_nt/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_01_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Doton__Doton_Impact__ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_09_ASD"] = "ark_nt/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_09_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Doton__Rang_A_Fracture_Rocheuse__ROCKImpt_Impact_Earth_Large_Rock_Stone_Quake_Crest_Explosion_Crunch_03_ESM_EMWI"] = "ark_nt/ROCKImpt_Impact_Earth_Large_Rock_Stone_Quake_Crest_Explosion_Crunch_03_ESM_EMWI.wav",  -- livrable sons
    ["ArkaiaSFX__Doton__Rang_B_Mines_Rocheuses__ROCKCrsh_Magic_Earth_Large_Collapse__Large_Falling_Rocks_01_ASD"] = "ark_nt/ROCKCrsh_Magic_Earth_Large_Collapse__Large_Falling_Rocks_01_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Doton__Rang_B_Salve_Rocheuse__ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_08_ASD"] = "ark_nt/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_08_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Doton__Rang_C_Prison_De_Roche__ROCKCrsh_Magic_Earth_Large_Collapse__Large_Falling_Rocks_02_ASD"] = "ark_nt/ROCKCrsh_Magic_Earth_Large_Collapse__Large_Falling_Rocks_02_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Doton__Rang_C_Prison_De_Roche__ROCKFric_Magic_Earth_Large_Rocks_Moving__Dense__Constant__Loop_ASD"] = "ark_nt/ROCKFric_Magic_Earth_Large_Rocks_Moving__Dense__Constant__Loop_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Doton__Rang_C_Terre_Mouvante__NATDQuak_Magic_Earth_Huge_Ground_Opening__Cracks__Incantation__Rocks_Fall__Long_ASD"] = "ark_nt/NATDQuak_Magic_Earth_Huge_Ground_Opening__Cracks__Incantation__Rocks_Fall__Long_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Doton__Rang_C_Terre_Mouvante__ROCKCrsh_Magic_Earth_Large_Whoosh__Projectile_Passby__Large_Rocks_04_ASD"] = "ark_nt/ROCKCrsh_Magic_Earth_Large_Whoosh__Projectile_Passby__Large_Rocks_04_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Doton__Rang_D_Expulsion_Rocheuse__ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_08_ASD"] = "ark_nt/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_08_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Doton__Rang_D_Mur_De_Terre__ROCKCrsh_Magic_Earth_Large_Whoosh__Projectile_Passby__Large_Rocks_01_ASD"] = "ark_nt/ROCKCrsh_Magic_Earth_Large_Whoosh__Projectile_Passby__Large_Rocks_01_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Doton__Rang_S_Souffle_Du_Dragon_Rocheux__ROAR_13"] = "ark_nt/ROAR_13.wav",  -- livrable sons
    ["ArkaiaSFX__Doton__Rang_S_Souffle_Du_Dragon_Rocheux__ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_05_ASD"] = "ark_nt/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_05_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Futon__Futon_Impact__WHSH_Magic_Air_Impact__Whoosh__Projectile__Fast__Tremolo_05_ASD"] = "ark_nt/WHSH_Magic_Air_Impact__Whoosh__Projectile__Fast__Tremolo_05_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Futon__Rang_B_Salve_Tranchante__WHSH_Magic_Air_Large_Whoosh__Projectile__Fast_05_ASD"] = "ark_nt/WHSH_Magic_Air_Large_Whoosh__Projectile__Fast_05_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Futon__Rang_D_Mur_De_Vent__WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Dense_ASD"] = "ark_nt/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Dense_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Katon__Rang_A_Dragon_De_Feu__Lancement"] = "ark_nt/Lancement.wav",  -- livrable sons
    ["ArkaiaSFX__Katon__Rang_A_Dragon_De_Feu__jutsu_dragon_nature"] = "ark_nt/jutsu_dragon_nature.wav",  -- livrable sons
    ["ArkaiaSFX__Katon__Rang_A_Tornade_Enflammee__Loop"] = "ark_nt/Rang_A_Tornade_Enflammee__Loop.wav",  -- livrable sons
    ["ArkaiaSFX__Katon__Rang_C_Shuriken_Pourpre__plusieurs_shurikens"] = "ark_nt/plusieurs_shurikens.wav",  -- livrable sons
    ["ArkaiaSFX__Katon__Rang_S_Embrasement_Supreme__Lancement"] = "ark_nt/Lancement.wav",  -- livrable sons
    ["ArkaiaSFX__Katon__Rang_S_Embrasement_Supreme__Loop"] = "ark_nt/Rang_S_Embrasement_Supreme__Loop.wav",  -- livrable sons
    ["ArkaiaSFX__Raiton__Raiton_Impact__DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_02_ASD"] = "ark_nt/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_02_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Raiton__Raiton_Impact__DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_06_ASD"] = "ark_nt/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_06_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Raiton__Raiton_Impact__ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_01_ASD"] = "ark_nt/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_01_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Raiton__Raiton_Impact__ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_02_ASD"] = "ark_nt/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_02_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Raiton__Raiton_Impact__ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_07_ASD"] = "ark_nt/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_07_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Raiton__Rang_A_Lariat__LASRImpt_Magic_Energy_Spell__Complex__Large__Projectile__Thunder_04_ASD"] = "ark_nt/LASRImpt_Magic_Energy_Spell__Complex__Large__Projectile__Thunder_04_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Raiton__Rang_A_Lariat__raiton__8_"] = "ark_nt/raiton__8_.wav",  -- livrable sons
    ["ArkaiaSFX__Raiton__Rang_A_Pluie_Foudroyante__ELECZap_Magic_Energy_Texture__Electricity__Zap__Sparks__Short_minus_Circuit__Low__Sweetener_02_ASD"] = "ark_nt/ELECZap_Magic_Energy_Texture__Electricity__Zap__Sparks__Short-Circuit__Low__Sweetener_02_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Raiton__Rang_B_Frappes_Pourfendeuse__DSGNRise_Magic_Energy_Spell__Electricity__Large__Cast__Charge__Projectile_02_ASD"] = "ark_nt/DSGNRise_Magic_Energy_Spell__Electricity__Large__Cast__Charge__Projectile_02_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Raiton__Rang_C_Ruee_Fulgurante__ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_03_ASD"] = "ark_nt/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_03_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Raiton__Rang_C_Zone_Fulgurante__DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_03_ASD"] = "ark_nt/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_03_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Raiton__Rang_D_Boule_Fulgurante__DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_01_ASD"] = "ark_nt/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_01_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Raiton__Rang_D_Rayon_Instantane__ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_02_ASD"] = "ark_nt/ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_02_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Raiton__Rang_S_Foudre_Devastatrice__raiton__8_"] = "ark_nt/raiton__8_.wav",  -- livrable sons
    ["ArkaiaSFX__Raiton__Rang_S_Revetement_De_Foudre__DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Grainy_ASD"] = "ark_nt/DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Grainy_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Raiton__Rang_S_plus__Cage_Foudroyante__LASRImpt_Magic_Energy_Spell__Complex__Large__Projectile__Thunder_04_ASD"] = "ark_nt/LASRImpt_Magic_Energy_Spell__Complex__Large__Projectile__Thunder_04_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Suiton__Rang_A_La_Grande_Cataracte__WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD"] = "ark_nt/WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Suiton__Rang_A_Requin_Aqueux__ROAR_3"] = "ark_nt/ROAR_3.wav",  -- livrable sons
    ["ArkaiaSFX__Suiton__Rang_B_Vague_Aqueuse__WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD"] = "ark_nt/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Suiton__Rang_C_Bulles_deau__LIQBubl_Liquid_Bubble_Laboratory__Straw__Blow_Into_Filled_Bath__High_Air_Bubble__Cu_01_ASD"] = "ark_nt/LIQBubl_Liquid_Bubble_Laboratory__Straw__Blow_Into_Filled_Bath__High_Air_Bubble__Cu_01_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Suiton__Rang_D_Crystal_Aqueux__WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Sharp_04_ASD"] = "ark_nt/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Sharp_04_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Suiton__Rang_D_Mur_Aqueux__WATRFlow_Magic_Liquid_Spell__Water__Defense__Raise_A_Wall__Break_Up_Into_The_Sea_02_ASD"] = "ark_nt/WATRFlow_Magic_Liquid_Spell__Water__Defense__Raise_A_Wall__Break_Up_Into_The_Sea_02_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Suiton__Rang_S_plus__Furie_Du_Dragon_Aqueux__WATRSplsh_Magic_Liquid_Incantation_C__Water__Cast_Spell__Large__Intense_Motion_ASD"] = "ark_nt/WATRSplsh_Magic_Liquid_Incantation_C__Water__Cast_Spell__Large__Intense_Motion_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Suiton__Suiton_Impact__WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_01_ASD"] = "ark_nt/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_01_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Suiton__Suiton_Impact__WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_05_ASD"] = "ark_nt/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_05_ASD.wav",  -- livrable sons
    ["ArkaiaSFX__Suiton__Suiton_Impact__WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_06_ASD"] = "ark_nt/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_06_ASD.wav",  -- livrable sons
    ["Cast_dragon_apparition"] = "ark_nt/Cast_dragon_apparition.wav",  -- livrable sons
    ["DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Choir_02_ASD"] = "ark_nt/DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Choir_02_ASD.wav",  -- livrable sons
    ["DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Fire_Ramp__Thunder_01_ASD"] = "ark_nt/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Fire_Ramp__Thunder_01_ASD.wav",  -- livrable sons
    ["Dans_leau_sound"] = "ark_nt/Dans_leau_sound.wav",  -- livrable sons
    ["ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_01_ASD"] = "ark_nt/ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_01_ASD.wav",  -- livrable sons
    ["EM_Fire_IMPACT_Fireball_02v1"] = "ark_nt/EM_Fire_IMPACT_Fireball_02v1.wav",  -- livrable sons
    ["EM_Fire_IMPACT_Punch_01"] = "ark_nt/EM_Fire_IMPACT_Punch_01.wav",  -- livrable sons
    ["EM_Fire_IMPACT_Punch_02"] = "ark_nt/EM_Fire_IMPACT_Punch_02.wav",  -- livrable sons
    ["EM_Fire_IMPACT_Punch_04"] = "ark_nt/EM_Fire_IMPACT_Punch_04.wav",  -- livrable sons
    ["EM_Fire_LOOP_Small_Flare"] = "ark_nt/EM_Fire_LOOP_Small_Flare.wav",  -- livrable sons
    ["EM_Fire_SPELL_Beam_FULL"] = "ark_nt/EM_Fire_SPELL_Beam_FULL.wav",  -- livrable sons
    ["EM_Fire_SPELL_Beam_P2_Impact"] = "ark_nt/EM_Fire_SPELL_Beam_P2_Impact.wav",  -- livrable sons
    ["EM_Fire_SPELL_Starlight_Homing_Impact_02"] = "ark_nt/EM_Fire_SPELL_Starlight_Homing_Impact_02.wav",  -- livrable sons
    ["EM_Fire_SPELL_Summon_FULL_01"] = "ark_nt/EM_Fire_SPELL_Summon_FULL_01.wav",  -- livrable sons
    ["EM_Fire_SPELL_Summon_P2_LOOP_02"] = "ark_nt/EM_Fire_SPELL_Summon_P2_LOOP_02.wav",  -- livrable sons
    ["Explosion_C4_2"] = "ark_nt/Explosion_C4_2.wav",  -- livrable sons
    ["Explosion_With_Fire_2"] = "ark_nt/Explosion_With_Fire_2.wav",  -- livrable sons
    ["Explosion_With_Fire_3"] = "ark_nt/Explosion_With_Fire_3.wav",  -- livrable sons
    ["Explosion_With_Fire_4"] = "ark_nt/Explosion_With_Fire_4.wav",  -- livrable sons
    ["Explosion_With_Fire_5"] = "ark_nt/Explosion_With_Fire_5.wav",  -- livrable sons
    ["Explosion_With_Fire_6"] = "ark_nt/Explosion_With_Fire_6.wav",  -- livrable sons
    ["Explosion_classic_1"] = "ark_nt/Explosion_classic_1.wav",  -- livrable sons
    ["Explosion_classic_5"] = "ark_nt/Explosion_classic_5.wav",  -- livrable sons
    ["FIREBrst_Impact_Fire_Eruption_Ground_Earth_Crumble_Rocks_Stones_05_ESM_EMWI"] = "ark_nt/FIREBrst_Impact_Fire_Eruption_Ground_Earth_Crumble_Rocks_Stones_05_ESM_EMWI.wav",  -- livrable sons
    ["Impact_dragon_sol_explosion"] = "ark_nt/Impact_dragon_sol_explosion.wav",  -- livrable sons
    ["Impact_water_elements_1"] = "ark_nt/Impact_water_elements_1.wav",  -- livrable sons
    ["Impact_water_elements_2"] = "ark_nt/Impact_water_elements_2.wav",  -- livrable sons
    ["Impact_water_elements_3"] = "ark_nt/Impact_water_elements_3.wav",  -- livrable sons
    ["Impact_water_elements_4"] = "ark_nt/Impact_water_elements_4.wav",  -- livrable sons
    ["Impact_water_elements_6"] = "ark_nt/Impact_water_elements_6.wav",  -- livrable sons
    ["Lunch_sphere"] = "ark_nt/Lunch_sphere.wav",  -- livrable sons
    ["Magic_Sound_Effects__minus__Elemental__minus__CastingWind_07"] = "ark_nt/Magic_Sound_Effects_-_Elemental_-_CastingWind_07.wav",  -- livrable sons
    ["Magic_Sound_Effects__minus__Elemental__minus__CastingWind_08"] = "ark_nt/Magic_Sound_Effects_-_Elemental_-_CastingWind_08.wav",  -- livrable sons
    ["Magic_Sound_Effects__minus__Elemental__minus__CastingWind_14"] = "ark_nt/Magic_Sound_Effects_-_Elemental_-_CastingWind_14.wav",  -- livrable sons
    ["Magic_Sound_Effects__minus__Elemental__minus__CastingWind_20"] = "ark_nt/Magic_Sound_Effects_-_Elemental_-_CastingWind_20.wav",  -- livrable sons
    ["New_SFX__Articulated_minus__minus_Magic_Elements_vol1__MAGIC_AIR__WHSH_Magic_Air_Impact__Projectile__Fast__Short_01_ASD"] = "ark_nt/WHSH_Magic_Air_Impact__Projectile__Fast__Short_01_ASD.wav",  -- livrable sons
    ["New_SFX__Articulated_minus__minus_Magic_Elements_vol1__MAGIC_EARTH__ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_07_ASD"] = "ark_nt/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_07_ASD.wav",  -- livrable sons
    ["Prison_explosion"] = "ark_nt/Prison_explosion.wav",  -- livrable sons
    ["Prisonnier_sound"] = "ark_nt/Prisonnier_sound.wav",  -- livrable sons
    ["ROAR_20"] = "ark_nt/ROAR_20.wav",  -- livrable sons
    ["ROCKImpt_Impact_Earth_Large_Stone_Rockslide_Deep_Quake_Rumble_01_ESM_EMWI"] = "ark_nt/ROCKImpt_Impact_Earth_Large_Stone_Rockslide_Deep_Quake_Rumble_01_ESM_EMWI.wav",  -- livrable sons
    ["S_PL_SE_robo_foot_00"] = "ark_nt/S_PL_SE_robo_foot_00.wav",  -- livrable sons
    ["Saut_dash"] = "ark_nt/Saut_dash.wav",  -- livrable sons
    ["Souffle"] = "ark_nt/Souffle.wav",  -- livrable sons
    ["Spawn_Zone_aqueuse"] = "ark_nt/Spawn_Zone_aqueuse.wav",  -- livrable sons
    ["Spawn_raz_marre"] = "ark_nt/Spawn_raz_marre.wav",  -- livrable sons
    ["Touche_6"] = "ark_nt/Touche_6.wav",  -- livrable sons
    ["Tsunami_Crashing_On_Shore_1"] = "ark_nt/Tsunami_Crashing_On_Shore_1.wav",  -- livrable sons
    ["Tsunami_Crashing_On_Shore_2"] = "ark_nt/Tsunami_Crashing_On_Shore_2.wav",  -- livrable sons
    ["WHSH_Magic_Air_Large_Gust__Deflagration__Short_01_ASD"] = "ark_nt/WHSH_Magic_Air_Large_Gust__Deflagration__Short_01_ASD.wav",  -- livrable sons
    ["WHSH_Magic_Air_Large_Gust__Deflagration__Short_04_ASD"] = "ark_nt/WHSH_Magic_Air_Large_Gust__Deflagration__Short_04_ASD.wav",  -- livrable sons
    ["WHSH_Magic_Air_Large_Whoosh__Projectile__Fast_08_ASD"] = "ark_nt/WHSH_Magic_Air_Large_Whoosh__Projectile__Fast_08_ASD.wav",  -- livrable sons
    ["WHSH_Magic_Air_Large_Whoosh__Swirl__Wind_Gust__Foliage_04_ASD"] = "ark_nt/WHSH_Magic_Air_Large_Whoosh__Swirl__Wind_Gust__Foliage_04_ASD.wav",  -- livrable sons
    ["WHSH_Magic_Air_Strong_Wind_Gust__Whoosh__Short_ASD"] = "ark_nt/WHSH_Magic_Air_Strong_Wind_Gust__Whoosh__Short_ASD.wav",  -- livrable sons
    ["WHSH_Magic_Air_Whoosh__Projectile__Slow_08_ASD"] = "ark_nt/WHSH_Magic_Air_Whoosh__Projectile__Slow_08_ASD.wav",  -- livrable sons
    ["WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind_ASD"] = "ark_nt/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind_ASD.wav",  -- livrable sons
    ["WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_01_ASD"] = "ark_nt/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_01_ASD.wav",  -- livrable sons
    ["WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_02_ASD"] = "ark_nt/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_02_ASD.wav",  -- livrable sons
    ["Water_Impact_1"] = "ark_nt/Water_Impact_1.wav",  -- livrable sons
    ["Water_Impact_10"] = "ark_nt/Water_Impact_10.wav",  -- livrable sons
    ["Zone_de_feu_a_la_fin"] = "ark_nt/Zone_de_feu_a_la_fin.wav",  -- livrable sons
    ["loop_raz_de_marre"] = "ark_nt/loop_raz_de_marre.wav",  -- livrable sons
    ["raiton__9_"] = "ark_nt/raiton__9_.wav",  -- livrable sons
    ["taijutsu_impact_8"] = "ark_nt/taijutsu_impact_8.wav",  -- livrable sons
}

-- variante à boucle native (marqueurs de boucle) quand l'appel d'origine demande bLoop
A.SONS_BOUCLE = {
    ["ArkaiaSFX__Doton__Rang_C_Prison_De_Roche__ROCKFric_Magic_Earth_Large_Rocks_Moving__Dense__Constant__Loop_ASD"] = "ark_nt/ROCKFric_Magic_Earth_Large_Rocks_Moving__Dense__Constant__Loop_ASD.wav",  -- livrable sons (boucle native)
    ["ArkaiaSFX__Futon__Rang_D_Mur_De_Vent__WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Dense_ASD"] = "ark_nt/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Dense_ASD.wav",  -- livrable sons (boucle native)
    ["ArkaiaSFX__Katon__Rang_A_Tornade_Enflammee__Loop"] = "ark_nt/Rang_A_Tornade_Enflammee__Loop.wav",  -- livrable sons (boucle native)
    ["ArkaiaSFX__Katon__Rang_S_Embrasement_Supreme__Loop"] = "ark_nt/Rang_S_Embrasement_Supreme__Loop.wav",  -- livrable sons (boucle native)
    ["ArkaiaSFX__Raiton__Rang_A_Lariat__raiton__8_"] = "ark_nt/raiton__8__boucle.wav",  -- livrable sons (boucle native)
    ["ArkaiaSFX__Raiton__Rang_B_Frappes_Pourfendeuse__DSGNRise_Magic_Energy_Spell__Electricity__Large__Cast__Charge__Projectile_02_ASD"] = "ark_nt/DSGNRise_Magic_Energy_Spell__Electricity__Large__Cast__Charge__Projectile_02_ASD.wav",  -- livrable sons (boucle native)
    ["ArkaiaSFX__Raiton__Rang_D_Rayon_Instantane__ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_02_ASD"] = "ark_nt/ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_02_ASD_boucle.wav",  -- livrable sons (boucle native)
    ["ArkaiaSFX__Raiton__Rang_S_Revetement_De_Foudre__DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Grainy_ASD"] = "ark_nt/DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Grainy_ASD.wav",  -- livrable sons (boucle native)
    ["ArkaiaSFX__Suiton__Rang_D_Mur_Aqueux__WATRFlow_Magic_Liquid_Spell__Water__Defense__Raise_A_Wall__Break_Up_Into_The_Sea_02_ASD"] = "ark_nt/WATRFlow_Magic_Liquid_Spell__Water__Defense__Raise_A_Wall__Break_Up_Into_The_Sea_02_ASD.wav",  -- livrable sons (boucle native)
    ["DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Choir_02_ASD"] = "ark_nt/DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Choir_02_ASD.wav",  -- livrable sons (boucle native)
    ["EM_Fire_LOOP_Small_Flare"] = "ark_nt/EM_Fire_LOOP_Small_Flare.wav",  -- livrable sons (boucle native)
    ["EM_Fire_SPELL_Summon_P2_LOOP_02"] = "ark_nt/EM_Fire_SPELL_Summon_P2_LOOP_02.wav",  -- livrable sons (boucle native)
    ["Prisonnier_sound"] = "ark_nt/Prisonnier_sound.wav",  -- livrable sons (boucle native)
    ["WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind_ASD"] = "ark_nt/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind_ASD.wav",  -- livrable sons (boucle native)
    ["WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_01_ASD"] = "ark_nt/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_01_ASD.wav",  -- livrable sons (boucle native)
    ["WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_02_ASD"] = "ark_nt/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_02_ASD.wav",  -- livrable sons (boucle native)
    ["loop_raz_de_marre"] = "ark_nt/loop_raz_de_marre.wav",  -- livrable sons (boucle native)
}

A.MAILLAGES = {
}

A.DECALS = {
}

-- variantes WAV (natures/outils/sons_variantes.py) : clé [b_][d<ms>_][g<gain x 100>] -> chemin sous sound/
-- (b = boucle native, d = départ nStart, g = gain nVolume > 1 avec limiteur) ; choix : cl_ark_nt_client.lua
A.SONS_VARIANTES = {
    ["ArkaiaSFX__Doton__Doton_Impact__ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_01_ASD"] = {g120 = "ark_nt/v/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_01_ASD__g120.wav"},
    ["ArkaiaSFX__Doton__Rang_A_Fracture_Rocheuse__ROCKImpt_Impact_Earth_Large_Rock_Stone_Quake_Crest_Explosion_Crunch_03_ESM_EMWI"] = {g150 = "ark_nt/v/ROCKImpt_Impact_Earth_Large_Rock_Stone_Quake_Crest_Explosion_Crunch_03_ESM_EMWI__g150.wav"},
    ["ArkaiaSFX__Doton__Rang_B_Mines_Rocheuses__ROCKCrsh_Magic_Earth_Large_Collapse__Large_Falling_Rocks_01_ASD"] = {d2800 = "ark_nt/v/ROCKCrsh_Magic_Earth_Large_Collapse__Large_Falling_Rocks_01_ASD__d2800.wav"},
    ["ArkaiaSFX__Doton__Rang_C_Prison_De_Roche__ROCKFric_Magic_Earth_Large_Rocks_Moving__Dense__Constant__Loop_ASD"] = {b_d200_g200 = "ark_nt/v/ROCKFric_Magic_Earth_Large_Rocks_Moving__Dense__Constant__Loop_ASD__b_d200_g200.wav"},
    ["ArkaiaSFX__Doton__Rang_C_Terre_Mouvante__NATDQuak_Magic_Earth_Huge_Ground_Opening__Cracks__Incantation__Rocks_Fall__Long_ASD"] = {d1500_g120 = "ark_nt/v/NATDQuak_Magic_Earth_Huge_Ground_Opening__Cracks__Incantation__Rocks_Fall__Long_ASD__d1500_g120.wav"},
    ["ArkaiaSFX__Doton__Rang_D_Expulsion_Rocheuse__ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_08_ASD"] = {d200 = "ark_nt/v/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_08_ASD__d200.wav"},
    ["ArkaiaSFX__Doton__Rang_D_Mur_De_Terre__ROCKCrsh_Magic_Earth_Large_Whoosh__Projectile_Passby__Large_Rocks_01_ASD"] = {d350_g120 = "ark_nt/v/ROCKCrsh_Magic_Earth_Large_Whoosh__Projectile_Passby__Large_Rocks_01_ASD__d350_g120.wav"},
    ["ArkaiaSFX__Doton__Rang_S_Souffle_Du_Dragon_Rocheux__ROAR_13"] = {d300 = "ark_nt/v/ROAR_13__d300.wav"},
    ["ArkaiaSFX__Doton__Rang_S_Souffle_Du_Dragon_Rocheux__ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_05_ASD"] = {d200 = "ark_nt/v/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_05_ASD__d200.wav"},
    ["ArkaiaSFX__Futon__Futon_Impact__WHSH_Magic_Air_Impact__Whoosh__Projectile__Fast__Tremolo_05_ASD"] = {d250_g130 = "ark_nt/v/WHSH_Magic_Air_Impact__Whoosh__Projectile__Fast__Tremolo_05_ASD__d250_g130.wav"},
    ["ArkaiaSFX__Futon__Rang_D_Mur_De_Vent__WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Dense_ASD"] = {b_g150 = "ark_nt/v/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Dense_ASD__b_g150.wav"},
    ["ArkaiaSFX__Raiton__Raiton_Impact__DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_02_ASD"] = {d100 = "ark_nt/v/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_02_ASD__d100.wav", g120 = "ark_nt/v/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_02_ASD__g120.wav"},
    ["ArkaiaSFX__Raiton__Raiton_Impact__ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_02_ASD"] = {d200 = "ark_nt/v/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_02_ASD__d200.wav"},
    ["ArkaiaSFX__Raiton__Raiton_Impact__ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_07_ASD"] = {d200 = "ark_nt/v/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_07_ASD__d200.wav"},
    ["ArkaiaSFX__Raiton__Rang_A_Pluie_Foudroyante__ELECZap_Magic_Energy_Texture__Electricity__Zap__Sparks__Short_minus_Circuit__Low__Sweetener_02_ASD"] = {g150 = "ark_nt/v/ELECZap_Magic_Energy_Texture__Electricity__Zap__Sparks__Short-Circuit__Low__Sweetener_02_ASD__g150.wav"},
    ["ArkaiaSFX__Raiton__Rang_B_Frappes_Pourfendeuse__DSGNRise_Magic_Energy_Spell__Electricity__Large__Cast__Charge__Projectile_02_ASD"] = {b_d1500_g120 = "ark_nt/v/DSGNRise_Magic_Energy_Spell__Electricity__Large__Cast__Charge__Projectile_02_ASD__b_d1500_g120.wav"},
    ["ArkaiaSFX__Raiton__Rang_D_Boule_Fulgurante__DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_01_ASD"] = {d200 = "ark_nt/v/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_01_ASD__d200.wav"},
    ["ArkaiaSFX__Raiton__Rang_S_Revetement_De_Foudre__DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Grainy_ASD"] = {b_g140 = "ark_nt/v/DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Grainy_ASD__b_g140.wav", b_g150 = "ark_nt/v/DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Grainy_ASD__b_g150.wav"},
    ["ArkaiaSFX__Suiton__Rang_A_La_Grande_Cataracte__WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD"] = {g120 = "ark_nt/v/WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD__g120.wav", g143 = "ark_nt/v/WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD__g143.wav"},
    ["ArkaiaSFX__Suiton__Rang_A_Requin_Aqueux__ROAR_3"] = {g250 = "ark_nt/v/ROAR_3__g250.wav"},
    ["ArkaiaSFX__Suiton__Rang_B_Vague_Aqueuse__WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD"] = {g120 = "ark_nt/v/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD__g120.wav", g159 = "ark_nt/v/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD__g159.wav"},
    ["ArkaiaSFX__Suiton__Rang_S_plus__Furie_Du_Dragon_Aqueux__WATRSplsh_Magic_Liquid_Incantation_C__Water__Cast_Spell__Large__Intense_Motion_ASD"] = {g159 = "ark_nt/v/WATRSplsh_Magic_Liquid_Incantation_C__Water__Cast_Spell__Large__Intense_Motion_ASD__g159.wav"},
    ["ArkaiaSFX__Suiton__Suiton_Impact__WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_05_ASD"] = {g120 = "ark_nt/v/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_05_ASD__g120.wav"},
    ["ArkaiaSFX__Suiton__Suiton_Impact__WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_06_ASD"] = {g120 = "ark_nt/v/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_06_ASD__g120.wav"},
    ["DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Fire_Ramp__Thunder_01_ASD"] = {d500_g150 = "ark_nt/v/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Fire_Ramp__Thunder_01_ASD__d500_g150.wav"},
    ["Dans_leau_sound"] = {g300 = "ark_nt/v/Dans_leau_sound__g300.wav"},
    ["ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_01_ASD"] = {g110 = "ark_nt/v/ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_01_ASD__g110.wav"},
    ["EM_Fire_LOOP_Small_Flare"] = {b_g200 = "ark_nt/v/EM_Fire_LOOP_Small_Flare__b_g200.wav"},
    ["Explosion_With_Fire_4"] = {g150 = "ark_nt/v/Explosion_With_Fire_4__g150.wav"},
    ["Explosion_classic_1"] = {d400_g130 = "ark_nt/v/Explosion_classic_1__d400_g130.wav"},
    ["Explosion_classic_5"] = {g400 = "ark_nt/v/Explosion_classic_5__g400.wav"},
    ["Impact_dragon_sol_explosion"] = {g300 = "ark_nt/v/Impact_dragon_sol_explosion__g300.wav"},
    ["Impact_water_elements_2"] = {g159 = "ark_nt/v/Impact_water_elements_2__g159.wav"},
    ["Impact_water_elements_3"] = {g400 = "ark_nt/v/Impact_water_elements_3__g400.wav"},
    ["Impact_water_elements_6"] = {g159 = "ark_nt/v/Impact_water_elements_6__g159.wav"},
    ["Magic_Sound_Effects__minus__Elemental__minus__CastingWind_14"] = {g150 = "ark_nt/v/Magic_Sound_Effects_-_Elemental_-_CastingWind_14__g150.wav"},
    ["Magic_Sound_Effects__minus__Elemental__minus__CastingWind_20"] = {g150 = "ark_nt/v/Magic_Sound_Effects_-_Elemental_-_CastingWind_20__g150.wav"},
    ["New_SFX__Articulated_minus__minus_Magic_Elements_vol1__MAGIC_EARTH__ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_07_ASD"] = {g150 = "ark_nt/v/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_07_ASD__g150.wav"},
    ["Prisonnier_sound"] = {b_g200 = "ark_nt/v/Prisonnier_sound__b_g200.wav"},
    ["ROAR_20"] = {g400 = "ark_nt/v/ROAR_20__g400.wav"},
    ["ROCKImpt_Impact_Earth_Large_Stone_Rockslide_Deep_Quake_Rumble_01_ESM_EMWI"] = {g120 = "ark_nt/v/ROCKImpt_Impact_Earth_Large_Stone_Rockslide_Deep_Quake_Rumble_01_ESM_EMWI__g120.wav"},
    ["Spawn_raz_marre"] = {g150 = "ark_nt/v/Spawn_raz_marre__g150.wav"},
    ["Tsunami_Crashing_On_Shore_1"] = {g120 = "ark_nt/v/Tsunami_Crashing_On_Shore_1__g120.wav"},
    ["Tsunami_Crashing_On_Shore_2"] = {g120 = "ark_nt/v/Tsunami_Crashing_On_Shore_2__g120.wav"},
    ["WHSH_Magic_Air_Large_Whoosh__Projectile__Fast_08_ASD"] = {g110 = "ark_nt/v/WHSH_Magic_Air_Large_Whoosh__Projectile__Fast_08_ASD__g110.wav"},
    ["WHSH_Magic_Air_Large_Whoosh__Swirl__Wind_Gust__Foliage_04_ASD"] = {g150 = "ark_nt/v/WHSH_Magic_Air_Large_Whoosh__Swirl__Wind_Gust__Foliage_04_ASD__g150.wav"},
    ["WHSH_Magic_Air_Strong_Wind_Gust__Whoosh__Short_ASD"] = {g200 = "ark_nt/v/WHSH_Magic_Air_Strong_Wind_Gust__Whoosh__Short_ASD__g200.wav"},
    ["WHSH_Magic_Air_Whoosh__Projectile__Slow_08_ASD"] = {g200 = "ark_nt/v/WHSH_Magic_Air_Whoosh__Projectile__Slow_08_ASD__g200.wav"},
    ["WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind_ASD"] = {b_d4000_g200 = "ark_nt/v/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind_ASD__b_d4000_g200.wav"},
    ["WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_01_ASD"] = {b_g150 = "ark_nt/v/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_01_ASD__b_g150.wav"},
    ["WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_02_ASD"] = {b_g150 = "ark_nt/v/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_02_ASD__b_g150.wav"},
    ["Zone_de_feu_a_la_fin"] = {g200 = "ark_nt/v/Zone_de_feu_a_la_fin__g200.wav"},
    ["loop_raz_de_marre"] = {b_g150 = "ark_nt/v/loop_raz_de_marre__b_g150.wav"},
    ["taijutsu_impact_8"] = {g120 = "ark_nt/v/taijutsu_impact_8__g120.wav"},
}

-- voies mono (gauche, droite) des .wav stéréo (natures/outils/sons_voies.py) : deux sources écartées comme Unreal
A.SONS_VOIES = {
    ["ark_nt/Apparition_des_spheres.wav"] = {"ark_nt/voies/Apparition_des_spheres__vg.wav", "ark_nt/voies/Apparition_des_spheres__vd.wav"},
    ["ark_nt/Cast_dragon_apparition.wav"] = {"ark_nt/voies/Cast_dragon_apparition__vg.wav", "ark_nt/voies/Cast_dragon_apparition__vd.wav"},
    ["ark_nt/DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Choir_02_ASD.wav"] = {"ark_nt/voies/DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Choir_02_ASD__vg.wav", "ark_nt/voies/DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Choir_02_ASD__vd.wav"},
    ["ark_nt/DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Grainy_ASD.wav"] = {"ark_nt/voies/DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Grainy_ASD__vg.wav", "ark_nt/voies/DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Grainy_ASD__vd.wav"},
    ["ark_nt/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Fire_Ramp__Thunder_01_ASD.wav"] = {"ark_nt/voies/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Fire_Ramp__Thunder_01_ASD__vg.wav", "ark_nt/voies/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Fire_Ramp__Thunder_01_ASD__vd.wav"},
    ["ark_nt/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_01_ASD.wav"] = {"ark_nt/voies/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_01_ASD__vg.wav", "ark_nt/voies/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_01_ASD__vd.wav"},
    ["ark_nt/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_02_ASD.wav"] = {"ark_nt/voies/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_02_ASD__vg.wav", "ark_nt/voies/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_02_ASD__vd.wav"},
    ["ark_nt/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_03_ASD.wav"] = {"ark_nt/voies/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_03_ASD__vg.wav", "ark_nt/voies/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_03_ASD__vd.wav"},
    ["ark_nt/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_06_ASD.wav"] = {"ark_nt/voies/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_06_ASD__vg.wav", "ark_nt/voies/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_06_ASD__vd.wav"},
    ["ark_nt/DSGNRise_Magic_Energy_Spell__Electricity__Large__Cast__Charge__Projectile_02_ASD.wav"] = {"ark_nt/voies/DSGNRise_Magic_Energy_Spell__Electricity__Large__Cast__Charge__Projectile_02_ASD__vg.wav", "ark_nt/voies/DSGNRise_Magic_Energy_Spell__Electricity__Large__Cast__Charge__Projectile_02_ASD__vd.wav"},
    ["ark_nt/Dans_leau_sound.wav"] = {"ark_nt/voies/Dans_leau_sound__vg.wav", "ark_nt/voies/Dans_leau_sound__vd.wav"},
    ["ark_nt/ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_01_ASD.wav"] = {"ark_nt/voies/ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_01_ASD__vg.wav", "ark_nt/voies/ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_01_ASD__vd.wav"},
    ["ark_nt/ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_02_ASD.wav"] = {"ark_nt/voies/ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_02_ASD__vg.wav", "ark_nt/voies/ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_02_ASD__vd.wav"},
    ["ark_nt/ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_02_ASD_boucle.wav"] = {"ark_nt/voies/ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_02_ASD_boucle__vg.wav", "ark_nt/voies/ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_02_ASD_boucle__vd.wav"},
    ["ark_nt/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_01_ASD.wav"] = {"ark_nt/voies/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_01_ASD__vg.wav", "ark_nt/voies/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_01_ASD__vd.wav"},
    ["ark_nt/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_02_ASD.wav"] = {"ark_nt/voies/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_02_ASD__vg.wav", "ark_nt/voies/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_02_ASD__vd.wav"},
    ["ark_nt/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_03_ASD.wav"] = {"ark_nt/voies/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_03_ASD__vg.wav", "ark_nt/voies/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_03_ASD__vd.wav"},
    ["ark_nt/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_07_ASD.wav"] = {"ark_nt/voies/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_07_ASD__vg.wav", "ark_nt/voies/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_07_ASD__vd.wav"},
    ["ark_nt/ELECZap_Magic_Energy_Texture__Electricity__Zap__Sparks__Short-Circuit__Low__Sweetener_02_ASD.wav"] = {"ark_nt/voies/ELECZap_Magic_Energy_Texture__Electricity__Zap__Sparks__Short-Circuit__Low__Sweetener_02_ASD__vg.wav", "ark_nt/voies/ELECZap_Magic_Energy_Texture__Electricity__Zap__Sparks__Short-Circuit__Low__Sweetener_02_ASD__vd.wav"},
    ["ark_nt/EM_Fire_IMPACT_Fireball_02v1.wav"] = {"ark_nt/voies/EM_Fire_IMPACT_Fireball_02v1__vg.wav", "ark_nt/voies/EM_Fire_IMPACT_Fireball_02v1__vd.wav"},
    ["ark_nt/EM_Fire_IMPACT_Punch_01.wav"] = {"ark_nt/voies/EM_Fire_IMPACT_Punch_01__vg.wav", "ark_nt/voies/EM_Fire_IMPACT_Punch_01__vd.wav"},
    ["ark_nt/EM_Fire_IMPACT_Punch_02.wav"] = {"ark_nt/voies/EM_Fire_IMPACT_Punch_02__vg.wav", "ark_nt/voies/EM_Fire_IMPACT_Punch_02__vd.wav"},
    ["ark_nt/EM_Fire_IMPACT_Punch_04.wav"] = {"ark_nt/voies/EM_Fire_IMPACT_Punch_04__vg.wav", "ark_nt/voies/EM_Fire_IMPACT_Punch_04__vd.wav"},
    ["ark_nt/EM_Fire_LOOP_Small_Flare.wav"] = {"ark_nt/voies/EM_Fire_LOOP_Small_Flare__vg.wav", "ark_nt/voies/EM_Fire_LOOP_Small_Flare__vd.wav"},
    ["ark_nt/EM_Fire_SPELL_Beam_FULL.wav"] = {"ark_nt/voies/EM_Fire_SPELL_Beam_FULL__vg.wav", "ark_nt/voies/EM_Fire_SPELL_Beam_FULL__vd.wav"},
    ["ark_nt/EM_Fire_SPELL_Beam_P2_Impact.wav"] = {"ark_nt/voies/EM_Fire_SPELL_Beam_P2_Impact__vg.wav", "ark_nt/voies/EM_Fire_SPELL_Beam_P2_Impact__vd.wav"},
    ["ark_nt/EM_Fire_SPELL_Starlight_Homing_Impact_02.wav"] = {"ark_nt/voies/EM_Fire_SPELL_Starlight_Homing_Impact_02__vg.wav", "ark_nt/voies/EM_Fire_SPELL_Starlight_Homing_Impact_02__vd.wav"},
    ["ark_nt/EM_Fire_SPELL_Summon_FULL_01.wav"] = {"ark_nt/voies/EM_Fire_SPELL_Summon_FULL_01__vg.wav", "ark_nt/voies/EM_Fire_SPELL_Summon_FULL_01__vd.wav"},
    ["ark_nt/EM_Fire_SPELL_Summon_P2_LOOP_02.wav"] = {"ark_nt/voies/EM_Fire_SPELL_Summon_P2_LOOP_02__vg.wav", "ark_nt/voies/EM_Fire_SPELL_Summon_P2_LOOP_02__vd.wav"},
    ["ark_nt/Explosion_C4_2.wav"] = {"ark_nt/voies/Explosion_C4_2__vg.wav", "ark_nt/voies/Explosion_C4_2__vd.wav"},
    ["ark_nt/Explosion_With_Fire_2.wav"] = {"ark_nt/voies/Explosion_With_Fire_2__vg.wav", "ark_nt/voies/Explosion_With_Fire_2__vd.wav"},
    ["ark_nt/Explosion_With_Fire_3.wav"] = {"ark_nt/voies/Explosion_With_Fire_3__vg.wav", "ark_nt/voies/Explosion_With_Fire_3__vd.wav"},
    ["ark_nt/Explosion_With_Fire_4.wav"] = {"ark_nt/voies/Explosion_With_Fire_4__vg.wav", "ark_nt/voies/Explosion_With_Fire_4__vd.wav"},
    ["ark_nt/Explosion_With_Fire_5.wav"] = {"ark_nt/voies/Explosion_With_Fire_5__vg.wav", "ark_nt/voies/Explosion_With_Fire_5__vd.wav"},
    ["ark_nt/Explosion_With_Fire_6.wav"] = {"ark_nt/voies/Explosion_With_Fire_6__vg.wav", "ark_nt/voies/Explosion_With_Fire_6__vd.wav"},
    ["ark_nt/Explosion_classic_1.wav"] = {"ark_nt/voies/Explosion_classic_1__vg.wav", "ark_nt/voies/Explosion_classic_1__vd.wav"},
    ["ark_nt/Explosion_classic_5.wav"] = {"ark_nt/voies/Explosion_classic_5__vg.wav", "ark_nt/voies/Explosion_classic_5__vd.wav"},
    ["ark_nt/FIREBrst_Impact_Fire_Eruption_Ground_Earth_Crumble_Rocks_Stones_05_ESM_EMWI.wav"] = {"ark_nt/voies/FIREBrst_Impact_Fire_Eruption_Ground_Earth_Crumble_Rocks_Stones_05_ESM_EMWI__vg.wav", "ark_nt/voies/FIREBrst_Impact_Fire_Eruption_Ground_Earth_Crumble_Rocks_Stones_05_ESM_EMWI__vd.wav"},
    ["ark_nt/Impact_water_elements_1.wav"] = {"ark_nt/voies/Impact_water_elements_1__vg.wav", "ark_nt/voies/Impact_water_elements_1__vd.wav"},
    ["ark_nt/Impact_water_elements_2.wav"] = {"ark_nt/voies/Impact_water_elements_2__vg.wav", "ark_nt/voies/Impact_water_elements_2__vd.wav"},
    ["ark_nt/Impact_water_elements_3.wav"] = {"ark_nt/voies/Impact_water_elements_3__vg.wav", "ark_nt/voies/Impact_water_elements_3__vd.wav"},
    ["ark_nt/Impact_water_elements_4.wav"] = {"ark_nt/voies/Impact_water_elements_4__vg.wav", "ark_nt/voies/Impact_water_elements_4__vd.wav"},
    ["ark_nt/Impact_water_elements_6.wav"] = {"ark_nt/voies/Impact_water_elements_6__vg.wav", "ark_nt/voies/Impact_water_elements_6__vd.wav"},
    ["ark_nt/LASRImpt_Magic_Energy_Spell__Complex__Large__Projectile__Thunder_04_ASD.wav"] = {"ark_nt/voies/LASRImpt_Magic_Energy_Spell__Complex__Large__Projectile__Thunder_04_ASD__vg.wav", "ark_nt/voies/LASRImpt_Magic_Energy_Spell__Complex__Large__Projectile__Thunder_04_ASD__vd.wav"},
    ["ark_nt/LIQBubl_Liquid_Bubble_Laboratory__Straw__Blow_Into_Filled_Bath__High_Air_Bubble__Cu_01_ASD.wav"] = {"ark_nt/voies/LIQBubl_Liquid_Bubble_Laboratory__Straw__Blow_Into_Filled_Bath__High_Air_Bubble__Cu_01_ASD__vg.wav", "ark_nt/voies/LIQBubl_Liquid_Bubble_Laboratory__Straw__Blow_Into_Filled_Bath__High_Air_Bubble__Cu_01_ASD__vd.wav"},
    ["ark_nt/Lunch_sphere.wav"] = {"ark_nt/voies/Lunch_sphere__vg.wav", "ark_nt/voies/Lunch_sphere__vd.wav"},
    ["ark_nt/Magic_Sound_Effects_-_Elemental_-_CastingWind_07.wav"] = {"ark_nt/voies/Magic_Sound_Effects_-_Elemental_-_CastingWind_07__vg.wav", "ark_nt/voies/Magic_Sound_Effects_-_Elemental_-_CastingWind_07__vd.wav"},
    ["ark_nt/Magic_Sound_Effects_-_Elemental_-_CastingWind_08.wav"] = {"ark_nt/voies/Magic_Sound_Effects_-_Elemental_-_CastingWind_08__vg.wav", "ark_nt/voies/Magic_Sound_Effects_-_Elemental_-_CastingWind_08__vd.wav"},
    ["ark_nt/Magic_Sound_Effects_-_Elemental_-_CastingWind_14.wav"] = {"ark_nt/voies/Magic_Sound_Effects_-_Elemental_-_CastingWind_14__vg.wav", "ark_nt/voies/Magic_Sound_Effects_-_Elemental_-_CastingWind_14__vd.wav"},
    ["ark_nt/Magic_Sound_Effects_-_Elemental_-_CastingWind_20.wav"] = {"ark_nt/voies/Magic_Sound_Effects_-_Elemental_-_CastingWind_20__vg.wav", "ark_nt/voies/Magic_Sound_Effects_-_Elemental_-_CastingWind_20__vd.wav"},
    ["ark_nt/NATDQuak_Magic_Earth_Huge_Ground_Opening__Cracks__Incantation__Rocks_Fall__Long_ASD.wav"] = {"ark_nt/voies/NATDQuak_Magic_Earth_Huge_Ground_Opening__Cracks__Incantation__Rocks_Fall__Long_ASD__vg.wav", "ark_nt/voies/NATDQuak_Magic_Earth_Huge_Ground_Opening__Cracks__Incantation__Rocks_Fall__Long_ASD__vd.wav"},
    ["ark_nt/Prison_explosion.wav"] = {"ark_nt/voies/Prison_explosion__vg.wav", "ark_nt/voies/Prison_explosion__vd.wav"},
    ["ark_nt/Prisonnier_sound.wav"] = {"ark_nt/voies/Prisonnier_sound__vg.wav", "ark_nt/voies/Prisonnier_sound__vd.wav"},
    ["ark_nt/ROAR_13.wav"] = {"ark_nt/voies/ROAR_13__vg.wav", "ark_nt/voies/ROAR_13__vd.wav"},
    ["ark_nt/ROAR_20.wav"] = {"ark_nt/voies/ROAR_20__vg.wav", "ark_nt/voies/ROAR_20__vd.wav"},
    ["ark_nt/ROAR_3.wav"] = {"ark_nt/voies/ROAR_3__vg.wav", "ark_nt/voies/ROAR_3__vd.wav"},
    ["ark_nt/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_01_ASD.wav"] = {"ark_nt/voies/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_01_ASD__vg.wav", "ark_nt/voies/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_01_ASD__vd.wav"},
    ["ark_nt/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_05_ASD.wav"] = {"ark_nt/voies/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_05_ASD__vg.wav", "ark_nt/voies/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_05_ASD__vd.wav"},
    ["ark_nt/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_07_ASD.wav"] = {"ark_nt/voies/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_07_ASD__vg.wav", "ark_nt/voies/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_07_ASD__vd.wav"},
    ["ark_nt/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_08_ASD.wav"] = {"ark_nt/voies/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_08_ASD__vg.wav", "ark_nt/voies/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_08_ASD__vd.wav"},
    ["ark_nt/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_09_ASD.wav"] = {"ark_nt/voies/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_09_ASD__vg.wav", "ark_nt/voies/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_09_ASD__vd.wav"},
    ["ark_nt/ROCKCrsh_Magic_Earth_Large_Collapse__Large_Falling_Rocks_01_ASD.wav"] = {"ark_nt/voies/ROCKCrsh_Magic_Earth_Large_Collapse__Large_Falling_Rocks_01_ASD__vg.wav", "ark_nt/voies/ROCKCrsh_Magic_Earth_Large_Collapse__Large_Falling_Rocks_01_ASD__vd.wav"},
    ["ark_nt/ROCKCrsh_Magic_Earth_Large_Collapse__Large_Falling_Rocks_02_ASD.wav"] = {"ark_nt/voies/ROCKCrsh_Magic_Earth_Large_Collapse__Large_Falling_Rocks_02_ASD__vg.wav", "ark_nt/voies/ROCKCrsh_Magic_Earth_Large_Collapse__Large_Falling_Rocks_02_ASD__vd.wav"},
    ["ark_nt/ROCKCrsh_Magic_Earth_Large_Whoosh__Projectile_Passby__Large_Rocks_01_ASD.wav"] = {"ark_nt/voies/ROCKCrsh_Magic_Earth_Large_Whoosh__Projectile_Passby__Large_Rocks_01_ASD__vg.wav", "ark_nt/voies/ROCKCrsh_Magic_Earth_Large_Whoosh__Projectile_Passby__Large_Rocks_01_ASD__vd.wav"},
    ["ark_nt/ROCKCrsh_Magic_Earth_Large_Whoosh__Projectile_Passby__Large_Rocks_04_ASD.wav"] = {"ark_nt/voies/ROCKCrsh_Magic_Earth_Large_Whoosh__Projectile_Passby__Large_Rocks_04_ASD__vg.wav", "ark_nt/voies/ROCKCrsh_Magic_Earth_Large_Whoosh__Projectile_Passby__Large_Rocks_04_ASD__vd.wav"},
    ["ark_nt/ROCKFric_Magic_Earth_Large_Rocks_Moving__Dense__Constant__Loop_ASD.wav"] = {"ark_nt/voies/ROCKFric_Magic_Earth_Large_Rocks_Moving__Dense__Constant__Loop_ASD__vg.wav", "ark_nt/voies/ROCKFric_Magic_Earth_Large_Rocks_Moving__Dense__Constant__Loop_ASD__vd.wav"},
    ["ark_nt/ROCKImpt_Impact_Earth_Large_Rock_Stone_Quake_Crest_Explosion_Crunch_03_ESM_EMWI.wav"] = {"ark_nt/voies/ROCKImpt_Impact_Earth_Large_Rock_Stone_Quake_Crest_Explosion_Crunch_03_ESM_EMWI__vg.wav", "ark_nt/voies/ROCKImpt_Impact_Earth_Large_Rock_Stone_Quake_Crest_Explosion_Crunch_03_ESM_EMWI__vd.wav"},
    ["ark_nt/ROCKImpt_Impact_Earth_Large_Stone_Rockslide_Deep_Quake_Rumble_01_ESM_EMWI.wav"] = {"ark_nt/voies/ROCKImpt_Impact_Earth_Large_Stone_Rockslide_Deep_Quake_Rumble_01_ESM_EMWI__vg.wav", "ark_nt/voies/ROCKImpt_Impact_Earth_Large_Stone_Rockslide_Deep_Quake_Rumble_01_ESM_EMWI__vd.wav"},
    ["ark_nt/Rang_A_Tornade_Enflammee__Loop.wav"] = {"ark_nt/voies/Rang_A_Tornade_Enflammee__Loop__vg.wav", "ark_nt/voies/Rang_A_Tornade_Enflammee__Loop__vd.wav"},
    ["ark_nt/Saut_dash.wav"] = {"ark_nt/voies/Saut_dash__vg.wav", "ark_nt/voies/Saut_dash__vd.wav"},
    ["ark_nt/Spawn_Zone_aqueuse.wav"] = {"ark_nt/voies/Spawn_Zone_aqueuse__vg.wav", "ark_nt/voies/Spawn_Zone_aqueuse__vd.wav"},
    ["ark_nt/Spawn_raz_marre.wav"] = {"ark_nt/voies/Spawn_raz_marre__vg.wav", "ark_nt/voies/Spawn_raz_marre__vd.wav"},
    ["ark_nt/Tsunami_Crashing_On_Shore_1.wav"] = {"ark_nt/voies/Tsunami_Crashing_On_Shore_1__vg.wav", "ark_nt/voies/Tsunami_Crashing_On_Shore_1__vd.wav"},
    ["ark_nt/Tsunami_Crashing_On_Shore_2.wav"] = {"ark_nt/voies/Tsunami_Crashing_On_Shore_2__vg.wav", "ark_nt/voies/Tsunami_Crashing_On_Shore_2__vd.wav"},
    ["ark_nt/WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD.wav"] = {"ark_nt/voies/WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD__vg.wav", "ark_nt/voies/WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD__vd.wav"},
    ["ark_nt/WATRFlow_Magic_Liquid_Spell__Water__Defense__Raise_A_Wall__Break_Up_Into_The_Sea_02_ASD.wav"] = {"ark_nt/voies/WATRFlow_Magic_Liquid_Spell__Water__Defense__Raise_A_Wall__Break_Up_Into_The_Sea_02_ASD__vg.wav", "ark_nt/voies/WATRFlow_Magic_Liquid_Spell__Water__Defense__Raise_A_Wall__Break_Up_Into_The_Sea_02_ASD__vd.wav"},
    ["ark_nt/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_01_ASD.wav"] = {"ark_nt/voies/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_01_ASD__vg.wav", "ark_nt/voies/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_01_ASD__vd.wav"},
    ["ark_nt/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_05_ASD.wav"] = {"ark_nt/voies/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_05_ASD__vg.wav", "ark_nt/voies/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_05_ASD__vd.wav"},
    ["ark_nt/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_06_ASD.wav"] = {"ark_nt/voies/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_06_ASD__vg.wav", "ark_nt/voies/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_06_ASD__vd.wav"},
    ["ark_nt/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD.wav"] = {"ark_nt/voies/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD__vg.wav", "ark_nt/voies/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD__vd.wav"},
    ["ark_nt/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Sharp_04_ASD.wav"] = {"ark_nt/voies/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Sharp_04_ASD__vg.wav", "ark_nt/voies/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Sharp_04_ASD__vd.wav"},
    ["ark_nt/WATRSplsh_Magic_Liquid_Incantation_C__Water__Cast_Spell__Large__Intense_Motion_ASD.wav"] = {"ark_nt/voies/WATRSplsh_Magic_Liquid_Incantation_C__Water__Cast_Spell__Large__Intense_Motion_ASD__vg.wav", "ark_nt/voies/WATRSplsh_Magic_Liquid_Incantation_C__Water__Cast_Spell__Large__Intense_Motion_ASD__vd.wav"},
    ["ark_nt/WHSH_Magic_Air_Impact__Projectile__Fast__Short_01_ASD.wav"] = {"ark_nt/voies/WHSH_Magic_Air_Impact__Projectile__Fast__Short_01_ASD__vg.wav", "ark_nt/voies/WHSH_Magic_Air_Impact__Projectile__Fast__Short_01_ASD__vd.wav"},
    ["ark_nt/WHSH_Magic_Air_Impact__Whoosh__Projectile__Fast__Tremolo_05_ASD.wav"] = {"ark_nt/voies/WHSH_Magic_Air_Impact__Whoosh__Projectile__Fast__Tremolo_05_ASD__vg.wav", "ark_nt/voies/WHSH_Magic_Air_Impact__Whoosh__Projectile__Fast__Tremolo_05_ASD__vd.wav"},
    ["ark_nt/WHSH_Magic_Air_Large_Gust__Deflagration__Short_01_ASD.wav"] = {"ark_nt/voies/WHSH_Magic_Air_Large_Gust__Deflagration__Short_01_ASD__vg.wav", "ark_nt/voies/WHSH_Magic_Air_Large_Gust__Deflagration__Short_01_ASD__vd.wav"},
    ["ark_nt/WHSH_Magic_Air_Large_Gust__Deflagration__Short_04_ASD.wav"] = {"ark_nt/voies/WHSH_Magic_Air_Large_Gust__Deflagration__Short_04_ASD__vg.wav", "ark_nt/voies/WHSH_Magic_Air_Large_Gust__Deflagration__Short_04_ASD__vd.wav"},
    ["ark_nt/WHSH_Magic_Air_Large_Whoosh__Projectile__Fast_05_ASD.wav"] = {"ark_nt/voies/WHSH_Magic_Air_Large_Whoosh__Projectile__Fast_05_ASD__vg.wav", "ark_nt/voies/WHSH_Magic_Air_Large_Whoosh__Projectile__Fast_05_ASD__vd.wav"},
    ["ark_nt/WHSH_Magic_Air_Large_Whoosh__Projectile__Fast_08_ASD.wav"] = {"ark_nt/voies/WHSH_Magic_Air_Large_Whoosh__Projectile__Fast_08_ASD__vg.wav", "ark_nt/voies/WHSH_Magic_Air_Large_Whoosh__Projectile__Fast_08_ASD__vd.wav"},
    ["ark_nt/WHSH_Magic_Air_Large_Whoosh__Swirl__Wind_Gust__Foliage_04_ASD.wav"] = {"ark_nt/voies/WHSH_Magic_Air_Large_Whoosh__Swirl__Wind_Gust__Foliage_04_ASD__vg.wav", "ark_nt/voies/WHSH_Magic_Air_Large_Whoosh__Swirl__Wind_Gust__Foliage_04_ASD__vd.wav"},
    ["ark_nt/WHSH_Magic_Air_Strong_Wind_Gust__Whoosh__Short_ASD.wav"] = {"ark_nt/voies/WHSH_Magic_Air_Strong_Wind_Gust__Whoosh__Short_ASD__vg.wav", "ark_nt/voies/WHSH_Magic_Air_Strong_Wind_Gust__Whoosh__Short_ASD__vd.wav"},
    ["ark_nt/WHSH_Magic_Air_Whoosh__Projectile__Slow_08_ASD.wav"] = {"ark_nt/voies/WHSH_Magic_Air_Whoosh__Projectile__Slow_08_ASD__vg.wav", "ark_nt/voies/WHSH_Magic_Air_Whoosh__Projectile__Slow_08_ASD__vd.wav"},
    ["ark_nt/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind_ASD.wav"] = {"ark_nt/voies/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind_ASD__vg.wav", "ark_nt/voies/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind_ASD__vd.wav"},
    ["ark_nt/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_01_ASD.wav"] = {"ark_nt/voies/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_01_ASD__vg.wav", "ark_nt/voies/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_01_ASD__vd.wav"},
    ["ark_nt/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_02_ASD.wav"] = {"ark_nt/voies/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_02_ASD__vg.wav", "ark_nt/voies/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_02_ASD__vd.wav"},
    ["ark_nt/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Dense_ASD.wav"] = {"ark_nt/voies/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Dense_ASD__vg.wav", "ark_nt/voies/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Dense_ASD__vd.wav"},
    ["ark_nt/Water_Impact_1.wav"] = {"ark_nt/voies/Water_Impact_1__vg.wav", "ark_nt/voies/Water_Impact_1__vd.wav"},
    ["ark_nt/Water_Impact_10.wav"] = {"ark_nt/voies/Water_Impact_10__vg.wav", "ark_nt/voies/Water_Impact_10__vd.wav"},
    ["ark_nt/Zone_de_feu_a_la_fin.wav"] = {"ark_nt/voies/Zone_de_feu_a_la_fin__vg.wav", "ark_nt/voies/Zone_de_feu_a_la_fin__vd.wav"},
    ["ark_nt/loop_raz_de_marre.wav"] = {"ark_nt/voies/loop_raz_de_marre__vg.wav", "ark_nt/voies/loop_raz_de_marre__vd.wav"},
    ["ark_nt/taijutsu_impact_8.wav"] = {"ark_nt/voies/taijutsu_impact_8__vg.wav", "ark_nt/voies/taijutsu_impact_8__vd.wav"},
    ["ark_nt/v/DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Grainy_ASD__b_g140.wav"] = {"ark_nt/voies/v/DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Grainy_ASD__b_g140__vg.wav", "ark_nt/voies/v/DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Grainy_ASD__b_g140__vd.wav"},
    ["ark_nt/v/DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Grainy_ASD__b_g150.wav"] = {"ark_nt/voies/v/DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Grainy_ASD__b_g150__vg.wav", "ark_nt/voies/v/DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Grainy_ASD__b_g150__vd.wav"},
    ["ark_nt/v/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Fire_Ramp__Thunder_01_ASD__d500_g150.wav"] = {"ark_nt/voies/v/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Fire_Ramp__Thunder_01_ASD__d500_g150__vg.wav", "ark_nt/voies/v/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Fire_Ramp__Thunder_01_ASD__d500_g150__vd.wav"},
    ["ark_nt/v/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_01_ASD__d200.wav"] = {"ark_nt/voies/v/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_01_ASD__d200__vg.wav", "ark_nt/voies/v/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_01_ASD__d200__vd.wav"},
    ["ark_nt/v/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_02_ASD__d100.wav"] = {"ark_nt/voies/v/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_02_ASD__d100__vg.wav", "ark_nt/voies/v/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_02_ASD__d100__vd.wav"},
    ["ark_nt/v/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_02_ASD__g120.wav"] = {"ark_nt/voies/v/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_02_ASD__g120__vg.wav", "ark_nt/voies/v/DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_02_ASD__g120__vd.wav"},
    ["ark_nt/v/DSGNRise_Magic_Energy_Spell__Electricity__Large__Cast__Charge__Projectile_02_ASD__b_d1500_g120.wav"] = {"ark_nt/voies/v/DSGNRise_Magic_Energy_Spell__Electricity__Large__Cast__Charge__Projectile_02_ASD__b_d1500_g120__vg.wav", "ark_nt/voies/v/DSGNRise_Magic_Energy_Spell__Electricity__Large__Cast__Charge__Projectile_02_ASD__b_d1500_g120__vd.wav"},
    ["ark_nt/v/Dans_leau_sound__g300.wav"] = {"ark_nt/voies/v/Dans_leau_sound__g300__vg.wav", "ark_nt/voies/v/Dans_leau_sound__g300__vd.wav"},
    ["ark_nt/v/ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_01_ASD__g110.wav"] = {"ark_nt/voies/v/ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_01_ASD__g110__vg.wav", "ark_nt/voies/v/ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_01_ASD__g110__vd.wav"},
    ["ark_nt/v/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_02_ASD__d200.wav"] = {"ark_nt/voies/v/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_02_ASD__d200__vg.wav", "ark_nt/voies/v/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_02_ASD__d200__vd.wav"},
    ["ark_nt/v/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_07_ASD__d200.wav"] = {"ark_nt/voies/v/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_07_ASD__d200__vg.wav", "ark_nt/voies/v/ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_07_ASD__d200__vd.wav"},
    ["ark_nt/v/ELECZap_Magic_Energy_Texture__Electricity__Zap__Sparks__Short-Circuit__Low__Sweetener_02_ASD__g150.wav"] = {"ark_nt/voies/v/ELECZap_Magic_Energy_Texture__Electricity__Zap__Sparks__Short-Circuit__Low__Sweetener_02_ASD__g150__vg.wav", "ark_nt/voies/v/ELECZap_Magic_Energy_Texture__Electricity__Zap__Sparks__Short-Circuit__Low__Sweetener_02_ASD__g150__vd.wav"},
    ["ark_nt/v/EM_Fire_LOOP_Small_Flare__b_g200.wav"] = {"ark_nt/voies/v/EM_Fire_LOOP_Small_Flare__b_g200__vg.wav", "ark_nt/voies/v/EM_Fire_LOOP_Small_Flare__b_g200__vd.wav"},
    ["ark_nt/v/Explosion_With_Fire_4__g150.wav"] = {"ark_nt/voies/v/Explosion_With_Fire_4__g150__vg.wav", "ark_nt/voies/v/Explosion_With_Fire_4__g150__vd.wav"},
    ["ark_nt/v/Explosion_classic_1__d400_g130.wav"] = {"ark_nt/voies/v/Explosion_classic_1__d400_g130__vg.wav", "ark_nt/voies/v/Explosion_classic_1__d400_g130__vd.wav"},
    ["ark_nt/v/Explosion_classic_5__g400.wav"] = {"ark_nt/voies/v/Explosion_classic_5__g400__vg.wav", "ark_nt/voies/v/Explosion_classic_5__g400__vd.wav"},
    ["ark_nt/v/Impact_water_elements_2__g159.wav"] = {"ark_nt/voies/v/Impact_water_elements_2__g159__vg.wav", "ark_nt/voies/v/Impact_water_elements_2__g159__vd.wav"},
    ["ark_nt/v/Impact_water_elements_2__g200.wav"] = {"ark_nt/voies/v/Impact_water_elements_2__g200__vg.wav", "ark_nt/voies/v/Impact_water_elements_2__g200__vd.wav"},
    ["ark_nt/v/Impact_water_elements_3__g400.wav"] = {"ark_nt/voies/v/Impact_water_elements_3__g400__vg.wav", "ark_nt/voies/v/Impact_water_elements_3__g400__vd.wav"},
    ["ark_nt/v/Impact_water_elements_6__g159.wav"] = {"ark_nt/voies/v/Impact_water_elements_6__g159__vg.wav", "ark_nt/voies/v/Impact_water_elements_6__g159__vd.wav"},
    ["ark_nt/v/Impact_water_elements_6__g200.wav"] = {"ark_nt/voies/v/Impact_water_elements_6__g200__vg.wav", "ark_nt/voies/v/Impact_water_elements_6__g200__vd.wav"},
    ["ark_nt/v/Magic_Sound_Effects_-_Elemental_-_CastingWind_14__g150.wav"] = {"ark_nt/voies/v/Magic_Sound_Effects_-_Elemental_-_CastingWind_14__g150__vg.wav", "ark_nt/voies/v/Magic_Sound_Effects_-_Elemental_-_CastingWind_14__g150__vd.wav"},
    ["ark_nt/v/Magic_Sound_Effects_-_Elemental_-_CastingWind_20__g150.wav"] = {"ark_nt/voies/v/Magic_Sound_Effects_-_Elemental_-_CastingWind_20__g150__vg.wav", "ark_nt/voies/v/Magic_Sound_Effects_-_Elemental_-_CastingWind_20__g150__vd.wav"},
    ["ark_nt/v/NATDQuak_Magic_Earth_Huge_Ground_Opening__Cracks__Incantation__Rocks_Fall__Long_ASD__d1500_g120.wav"] = {"ark_nt/voies/v/NATDQuak_Magic_Earth_Huge_Ground_Opening__Cracks__Incantation__Rocks_Fall__Long_ASD__d1500_g120__vg.wav", "ark_nt/voies/v/NATDQuak_Magic_Earth_Huge_Ground_Opening__Cracks__Incantation__Rocks_Fall__Long_ASD__d1500_g120__vd.wav"},
    ["ark_nt/v/NATDQuak_Magic_Earth_Huge_Ground_Opening__Cracks__Incantation__Rocks_Fall__Long_ASD__d1500_g150.wav"] = {"ark_nt/voies/v/NATDQuak_Magic_Earth_Huge_Ground_Opening__Cracks__Incantation__Rocks_Fall__Long_ASD__d1500_g150__vg.wav", "ark_nt/voies/v/NATDQuak_Magic_Earth_Huge_Ground_Opening__Cracks__Incantation__Rocks_Fall__Long_ASD__d1500_g150__vd.wav"},
    ["ark_nt/v/Prisonnier_sound__b_g200.wav"] = {"ark_nt/voies/v/Prisonnier_sound__b_g200__vg.wav", "ark_nt/voies/v/Prisonnier_sound__b_g200__vd.wav"},
    ["ark_nt/v/ROAR_13__d300.wav"] = {"ark_nt/voies/v/ROAR_13__d300__vg.wav", "ark_nt/voies/v/ROAR_13__d300__vd.wav"},
    ["ark_nt/v/ROAR_20__g400.wav"] = {"ark_nt/voies/v/ROAR_20__g400__vg.wav", "ark_nt/voies/v/ROAR_20__g400__vd.wav"},
    ["ark_nt/v/ROAR_3__g250.wav"] = {"ark_nt/voies/v/ROAR_3__g250__vg.wav", "ark_nt/voies/v/ROAR_3__g250__vd.wav"},
    ["ark_nt/v/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_01_ASD__g120.wav"] = {"ark_nt/voies/v/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_01_ASD__g120__vg.wav", "ark_nt/voies/v/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_01_ASD__g120__vd.wav"},
    ["ark_nt/v/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_01_ASD__g150.wav"] = {"ark_nt/voies/v/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_01_ASD__g150__vg.wav", "ark_nt/voies/v/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_01_ASD__g150__vd.wav"},
    ["ark_nt/v/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_05_ASD__d200.wav"] = {"ark_nt/voies/v/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_05_ASD__d200__vg.wav", "ark_nt/voies/v/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_05_ASD__d200__vd.wav"},
    ["ark_nt/v/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_07_ASD__g150.wav"] = {"ark_nt/voies/v/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_07_ASD__g150__vg.wav", "ark_nt/voies/v/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_07_ASD__g150__vd.wav"},
    ["ark_nt/v/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_08_ASD__d200.wav"] = {"ark_nt/voies/v/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_08_ASD__d200__vg.wav", "ark_nt/voies/v/ROCKCrsh_Magic_Earth_Impact__Large_Projectile__Fast_08_ASD__d200__vd.wav"},
    ["ark_nt/v/ROCKCrsh_Magic_Earth_Large_Collapse__Large_Falling_Rocks_01_ASD__d2800.wav"] = {"ark_nt/voies/v/ROCKCrsh_Magic_Earth_Large_Collapse__Large_Falling_Rocks_01_ASD__d2800__vg.wav", "ark_nt/voies/v/ROCKCrsh_Magic_Earth_Large_Collapse__Large_Falling_Rocks_01_ASD__d2800__vd.wav"},
    ["ark_nt/v/ROCKCrsh_Magic_Earth_Large_Whoosh__Projectile_Passby__Large_Rocks_01_ASD__d350_g120.wav"] = {"ark_nt/voies/v/ROCKCrsh_Magic_Earth_Large_Whoosh__Projectile_Passby__Large_Rocks_01_ASD__d350_g120__vg.wav", "ark_nt/voies/v/ROCKCrsh_Magic_Earth_Large_Whoosh__Projectile_Passby__Large_Rocks_01_ASD__d350_g120__vd.wav"},
    ["ark_nt/v/ROCKCrsh_Magic_Earth_Large_Whoosh__Projectile_Passby__Large_Rocks_01_ASD__d350_g150.wav"] = {"ark_nt/voies/v/ROCKCrsh_Magic_Earth_Large_Whoosh__Projectile_Passby__Large_Rocks_01_ASD__d350_g150__vg.wav", "ark_nt/voies/v/ROCKCrsh_Magic_Earth_Large_Whoosh__Projectile_Passby__Large_Rocks_01_ASD__d350_g150__vd.wav"},
    ["ark_nt/v/ROCKFric_Magic_Earth_Large_Rocks_Moving__Dense__Constant__Loop_ASD__b_d200_g200.wav"] = {"ark_nt/voies/v/ROCKFric_Magic_Earth_Large_Rocks_Moving__Dense__Constant__Loop_ASD__b_d200_g200__vg.wav", "ark_nt/voies/v/ROCKFric_Magic_Earth_Large_Rocks_Moving__Dense__Constant__Loop_ASD__b_d200_g200__vd.wav"},
    ["ark_nt/v/ROCKImpt_Impact_Earth_Large_Rock_Stone_Quake_Crest_Explosion_Crunch_03_ESM_EMWI__g150.wav"] = {"ark_nt/voies/v/ROCKImpt_Impact_Earth_Large_Rock_Stone_Quake_Crest_Explosion_Crunch_03_ESM_EMWI__g150__vg.wav", "ark_nt/voies/v/ROCKImpt_Impact_Earth_Large_Rock_Stone_Quake_Crest_Explosion_Crunch_03_ESM_EMWI__g150__vd.wav"},
    ["ark_nt/v/ROCKImpt_Impact_Earth_Large_Stone_Rockslide_Deep_Quake_Rumble_01_ESM_EMWI__g120.wav"] = {"ark_nt/voies/v/ROCKImpt_Impact_Earth_Large_Stone_Rockslide_Deep_Quake_Rumble_01_ESM_EMWI__g120__vg.wav", "ark_nt/voies/v/ROCKImpt_Impact_Earth_Large_Stone_Rockslide_Deep_Quake_Rumble_01_ESM_EMWI__g120__vd.wav"},
    ["ark_nt/v/ROCKImpt_Impact_Earth_Large_Stone_Rockslide_Deep_Quake_Rumble_01_ESM_EMWI__g150.wav"] = {"ark_nt/voies/v/ROCKImpt_Impact_Earth_Large_Stone_Rockslide_Deep_Quake_Rumble_01_ESM_EMWI__g150__vg.wav", "ark_nt/voies/v/ROCKImpt_Impact_Earth_Large_Stone_Rockslide_Deep_Quake_Rumble_01_ESM_EMWI__g150__vd.wav"},
    ["ark_nt/v/Spawn_raz_marre__g150.wav"] = {"ark_nt/voies/v/Spawn_raz_marre__g150__vg.wav", "ark_nt/voies/v/Spawn_raz_marre__g150__vd.wav"},
    ["ark_nt/v/Tsunami_Crashing_On_Shore_1__g120.wav"] = {"ark_nt/voies/v/Tsunami_Crashing_On_Shore_1__g120__vg.wav", "ark_nt/voies/v/Tsunami_Crashing_On_Shore_1__g120__vd.wav"},
    ["ark_nt/v/Tsunami_Crashing_On_Shore_1__g150.wav"] = {"ark_nt/voies/v/Tsunami_Crashing_On_Shore_1__g150__vg.wav", "ark_nt/voies/v/Tsunami_Crashing_On_Shore_1__g150__vd.wav"},
    ["ark_nt/v/Tsunami_Crashing_On_Shore_2__g120.wav"] = {"ark_nt/voies/v/Tsunami_Crashing_On_Shore_2__g120__vg.wav", "ark_nt/voies/v/Tsunami_Crashing_On_Shore_2__g120__vd.wav"},
    ["ark_nt/v/Tsunami_Crashing_On_Shore_2__g150.wav"] = {"ark_nt/voies/v/Tsunami_Crashing_On_Shore_2__g150__vg.wav", "ark_nt/voies/v/Tsunami_Crashing_On_Shore_2__g150__vd.wav"},
    ["ark_nt/v/WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD__g120.wav"] = {"ark_nt/voies/v/WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD__g120__vg.wav", "ark_nt/voies/v/WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD__g120__vd.wav"},
    ["ark_nt/v/WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD__g143.wav"] = {"ark_nt/voies/v/WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD__g143__vg.wav", "ark_nt/voies/v/WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD__g143__vd.wav"},
    ["ark_nt/v/WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD__g150.wav"] = {"ark_nt/voies/v/WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD__g150__vg.wav", "ark_nt/voies/v/WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD__g150__vd.wav"},
    ["ark_nt/v/WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD__g180.wav"] = {"ark_nt/voies/v/WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD__g180__vg.wav", "ark_nt/voies/v/WATRFlow_Magic_Liquid_Beam_Spell__Water__Large__Spray__Wave__Start__Run__Stop_ASD__g180__vd.wav"},
    ["ark_nt/v/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_05_ASD__g120.wav"] = {"ark_nt/voies/v/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_05_ASD__g120__vg.wav", "ark_nt/voies/v/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_05_ASD__g120__vd.wav"},
    ["ark_nt/v/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_05_ASD__g150.wav"] = {"ark_nt/voies/v/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_05_ASD__g150__vg.wav", "ark_nt/voies/v/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_05_ASD__g150__vd.wav"},
    ["ark_nt/v/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_06_ASD__g120.wav"] = {"ark_nt/voies/v/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_06_ASD__g120__vg.wav", "ark_nt/voies/v/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_06_ASD__g120__vd.wav"},
    ["ark_nt/v/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_06_ASD__g150.wav"] = {"ark_nt/voies/v/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_06_ASD__g150__vg.wav", "ark_nt/voies/v/WATRImpt_Magic_Liquid_Spell__Water__Small__Projectile_06_ASD__g150__vd.wav"},
    ["ark_nt/v/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD__g120.wav"] = {"ark_nt/voies/v/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD__g120__vg.wav", "ark_nt/voies/v/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD__g120__vd.wav"},
    ["ark_nt/v/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD__g150.wav"] = {"ark_nt/voies/v/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD__g150__vg.wav", "ark_nt/voies/v/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD__g150__vd.wav"},
    ["ark_nt/v/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD__g159.wav"] = {"ark_nt/voies/v/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD__g159__vg.wav", "ark_nt/voies/v/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD__g159__vd.wav"},
    ["ark_nt/v/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD__g200.wav"] = {"ark_nt/voies/v/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD__g200__vg.wav", "ark_nt/voies/v/WATRSplsh_Magic_Liquid_Impact__Large__Projectile__Splash__Incoming_08_ASD__g200__vd.wav"},
    ["ark_nt/v/WATRSplsh_Magic_Liquid_Incantation_C__Water__Cast_Spell__Large__Intense_Motion_ASD__g159.wav"] = {"ark_nt/voies/v/WATRSplsh_Magic_Liquid_Incantation_C__Water__Cast_Spell__Large__Intense_Motion_ASD__g159__vg.wav", "ark_nt/voies/v/WATRSplsh_Magic_Liquid_Incantation_C__Water__Cast_Spell__Large__Intense_Motion_ASD__g159__vd.wav"},
    ["ark_nt/v/WATRSplsh_Magic_Liquid_Incantation_C__Water__Cast_Spell__Large__Intense_Motion_ASD__g200.wav"] = {"ark_nt/voies/v/WATRSplsh_Magic_Liquid_Incantation_C__Water__Cast_Spell__Large__Intense_Motion_ASD__g200__vg.wav", "ark_nt/voies/v/WATRSplsh_Magic_Liquid_Incantation_C__Water__Cast_Spell__Large__Intense_Motion_ASD__g200__vd.wav"},
    ["ark_nt/v/WHSH_Magic_Air_Impact__Whoosh__Projectile__Fast__Tremolo_05_ASD__d250_g130.wav"] = {"ark_nt/voies/v/WHSH_Magic_Air_Impact__Whoosh__Projectile__Fast__Tremolo_05_ASD__d250_g130__vg.wav", "ark_nt/voies/v/WHSH_Magic_Air_Impact__Whoosh__Projectile__Fast__Tremolo_05_ASD__d250_g130__vd.wav"},
    ["ark_nt/v/WHSH_Magic_Air_Large_Whoosh__Projectile__Fast_08_ASD__g110.wav"] = {"ark_nt/voies/v/WHSH_Magic_Air_Large_Whoosh__Projectile__Fast_08_ASD__g110__vg.wav", "ark_nt/voies/v/WHSH_Magic_Air_Large_Whoosh__Projectile__Fast_08_ASD__g110__vd.wav"},
    ["ark_nt/v/WHSH_Magic_Air_Large_Whoosh__Swirl__Wind_Gust__Foliage_04_ASD__g150.wav"] = {"ark_nt/voies/v/WHSH_Magic_Air_Large_Whoosh__Swirl__Wind_Gust__Foliage_04_ASD__g150__vg.wav", "ark_nt/voies/v/WHSH_Magic_Air_Large_Whoosh__Swirl__Wind_Gust__Foliage_04_ASD__g150__vd.wav"},
    ["ark_nt/v/WHSH_Magic_Air_Strong_Wind_Gust__Whoosh__Short_ASD__g200.wav"] = {"ark_nt/voies/v/WHSH_Magic_Air_Strong_Wind_Gust__Whoosh__Short_ASD__g200__vg.wav", "ark_nt/voies/v/WHSH_Magic_Air_Strong_Wind_Gust__Whoosh__Short_ASD__g200__vd.wav"},
    ["ark_nt/v/WHSH_Magic_Air_Whoosh__Projectile__Slow_08_ASD__g200.wav"] = {"ark_nt/voies/v/WHSH_Magic_Air_Whoosh__Projectile__Slow_08_ASD__g200__vg.wav", "ark_nt/voies/v/WHSH_Magic_Air_Whoosh__Projectile__Slow_08_ASD__g200__vd.wav"},
    ["ark_nt/v/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind_ASD__b_d4000_g200.wav"] = {"ark_nt/voies/v/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind_ASD__b_d4000_g200__vg.wav", "ark_nt/voies/v/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind_ASD__b_d4000_g200__vd.wav"},
    ["ark_nt/v/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_01_ASD__b_g150.wav"] = {"ark_nt/voies/v/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_01_ASD__b_g150__vg.wav", "ark_nt/voies/v/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_01_ASD__b_g150__vd.wav"},
    ["ark_nt/v/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_02_ASD__b_g150.wav"] = {"ark_nt/voies/v/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_02_ASD__b_g150__vg.wav", "ark_nt/voies/v/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Constant__Subtle_Foliage_02_ASD__b_g150__vd.wav"},
    ["ark_nt/v/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Dense_ASD__b_g150.wav"] = {"ark_nt/voies/v/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Dense_ASD__b_g150__vg.wav", "ark_nt/voies/v/WINDGust_Magic_Air_Cast_Spell__Motion__Strong_Wind__Dense_ASD__b_g150__vd.wav"},
    ["ark_nt/v/Zone_de_feu_a_la_fin__g200.wav"] = {"ark_nt/voies/v/Zone_de_feu_a_la_fin__g200__vg.wav", "ark_nt/voies/v/Zone_de_feu_a_la_fin__g200__vd.wav"},
    ["ark_nt/v/loop_raz_de_marre__b_g150.wav"] = {"ark_nt/voies/v/loop_raz_de_marre__b_g150__vg.wav", "ark_nt/voies/v/loop_raz_de_marre__b_g150__vd.wav"},
    ["ark_nt/v/taijutsu_impact_8__g120.wav"] = {"ark_nt/voies/v/taijutsu_impact_8__g120__vg.wav", "ark_nt/voies/v/taijutsu_impact_8__g120__vd.wav"},
}

-- durée (s) des séquences GMod : complète ARK_AA.DureeSeq pour les séquences du modèle d'anims des natures
A.DUREES = {
    ["ark_aa_aks_down_01_getup_anim"] = 1.4167,
    ["ark_nt_lobby_customman_etc_emotion_pose_type11_start"] = 3.6,
    ["ark_nt_shoot_customman_ninjutsu_d90nj1_shoot_end"] = 0.92,
    ["arkaia_m_attack_ssp_mdrfan_cmb_04"] = 1.5,
    ["arkaia_m_beaten_aerial_downtofloor_conect_tostand"] = 1.5667,
    ["arkaia_m_beaten_aerial_universalpull_loop"] = 1.2333,
    ["arkaia_m_beaten_bellydown_large_end"] = 0.6,
    ["arkaia_m_beaten_bellydown_large_loop"] = 2.1,
    ["arkaia_m_beaten_electricshock_end"] = 0.6,
    ["arkaia_m_beaten_electricshock_loop"] = 1,
    ["arkaia_m_beaten_fall_behind_loop"] = 0.3333,
    ["arkaia_m_beaten_spinblowoff"] = 1.3333,
    ["arkaia_m_beaten_spinblowoff_bound_loop"] = 0.5333,
    ["arkaia_m_beaten_spinblowoff_conect_tostand"] = 1.2667,
    ["arkaia_m_beaten_spinblowoff_large_up"] = 1.3333,
    ["arkaia_m_idle_loop"] = 1.7333,
    ["arkaia_m_jump_vertical"] = 1.6333,
    ["arkaia_m_ni_atk_ninjutsu_aerial_d53nj2_backstep"] = 0.6667,
    ["arkaia_m_ni_atk_ninjutsu_aerial_lariat_start"] = 1.0333,
    ["arkaia_m_ni_atk_ninjutsu_aerial_rasengan_loop"] = 0.1667,
    ["arkaia_m_ni_atk_ninjutsu_d63nj3_change"] = 1,
    ["arkaia_m_ni_atk_ninjutsu_d63nj3_change_aerial"] = 1,
    ["arkaia_m_ni_atk_ninjutsu_dlcnj06_handconstruct"] = 1,
    ["arkaia_m_ni_atk_ninjutsu_lariat_end"] = 1.4333,
    ["arkaia_m_ni_atk_ninjutsu_lariat_loop"] = 0.3333,
    ["arkaia_m_ni_atk_ninjutsu_lariat_start"] = 0.9667,
    ["arkaia_m_ni_atk_ninjutsu_lightningblade_charge_lv1"] = 0.8667,
    ["arkaia_m_ni_atk_ninjutsu_rasensenkocbs_end"] = 1.1667,
    ["arkaia_m_ni_atk_ninjutsu_teleportation_charge_start"] = 0.2667,
    ["arkaia_m_ni_atk_ninjutsu_woodendragon"] = 1.1333,
    ["arkaia_m_ni_def_ninjutsu_dlcnj05_start"] = 1.6667,
    ["arkaia_m_ni_def_ninjutsu_domedwall"] = 2.8,
    ["arkaia_m_ni_def_ninjutsu_sharkbomb_charge_end"] = 1.2667,
    ["arkaia_m_ni_def_ninjutsu_supersharkbomb"] = 2,
    ["arkaia_m_ni_heal_ninjutsu_d24nj1"] = 3.6667,
    ["arkaia_m_ni_heal_ninjutsu_d41nj1"] = 1.1667,
    ["arkaia_m_ni_heal_ninjutsu_d51nj2_start"] = 1,
    ["arkaia_m_ni_heal_ninjutsu_featherillusion_loop"] = 0.9333,
    ["arkaia_m_ni_heal_ninjutsu_featherillusion_start"] = 1,
    ["arkaia_m_ni_sht_ninjutsu_aerial_fireball_lv3"] = 1.2333,
    ["arkaia_m_ni_sht_ninjutsu_aerial_phoenixflowernc"] = 0.9667,
    ["arkaia_m_ni_sht_ninjutsu_fireball_lv3"] = 1.2,
    ["arkaia_m_ni_sht_ninjutsu_flamecontrol"] = 1.2,
    ["arkaia_m_ni_sht_ninjutsu_giantflamebombs_end"] = 0.6333,
    ["arkaia_m_ni_sht_ninjutsu_giantflamebombs_loop"] = 0.3333,
    ["arkaia_m_ni_sht_ninjutsu_giantflamebombs_start"] = 1.0333,
    ["arkaia_m_ni_sht_ninjutsu_lightningstrike"] = 1.5667,
    ["arkaia_m_ni_sht_ninjutsu_phoenixflowernc"] = 1.7333,
    ["arkaia_m_ni_sht_ninjutsu_shikigamidanceshield"] = 1.4667,
}

-- facteur de vitesse de lecture (durée GMod / durée d'origine) : multiplie nRate et nStart
A.ANIMS_VITESSE = {
    ["Attack_CustomMan_Attack_SSp_MDRFan_cmb_04"] = 0.8333,
    ["Attack_CustomMan_Ninjutsu_Aerial_D53NJ2_Backstep"] = 0.8334,
    ["Attack_CustomMan_Ninjutsu_Aerial_Lariat_Start"] = 0.8333,
    ["Attack_CustomMan_Ninjutsu_Aerial_Rasengan_Loop"] = 1.0419,
    ["Attack_CustomMan_Ninjutsu_D63NJ3_Change"] = 0.8621,
    ["Attack_CustomMan_Ninjutsu_D63NJ3_Change_Aerial"] = 0.8333,
    ["Attack_CustomMan_Ninjutsu_DLCNJ06_HandConstruct"] = 0.8333,
    ["Attack_CustomMan_Ninjutsu_Lariat_End"] = 0.8333,
    ["Attack_CustomMan_Ninjutsu_Lariat_Loop"] = 0.9258,
    ["Attack_CustomMan_Ninjutsu_Lariat_Start"] = 0.8334,
    ["Attack_CustomMan_Ninjutsu_LightningBlade_Charge_Lv1"] = 0.8334,
    ["Attack_CustomMan_Ninjutsu_RasenSenkoCBS_End"] = 0.8334,
    ["Attack_CustomMan_Ninjutsu_Teleportation_Charge_Start"] = 0.8334,
    ["Attack_CustomMan_Ninjutsu_WoodenDragon"] = 0.8333,
    ["Base_CustomMan_Idle_Loop"] = 0.8497,
    ["Base_CustomMan_Jump_Vertical"] = 0.8333,
    ["Beaten_CustomMan_Beaten_Aerial_DownToFloor_Conect_toStand"] = 0.8334,
    ["Beaten_CustomMan_Beaten_Aerial_UniversalPull_Loop"] = 0.8565,
    ["Beaten_CustomMan_Beaten_BellyDown_Large_End"] = 0.8333,
    ["Beaten_CustomMan_Beaten_BellyDown_Large_Loop"] = 0.8468,
    ["Beaten_CustomMan_Beaten_ElectricShock_End"] = 0.8333,
    ["Beaten_CustomMan_Beaten_ElectricShock_Loop"] = 0.8333,
    ["Beaten_CustomMan_Beaten_Fall_Behind_Loop"] = 0.8332,
    ["Beaten_CustomMan_Beaten_SpinBlowOff"] = 0.8333,
    ["Beaten_CustomMan_Beaten_SpinBlowOff_Bound_Loop"] = 0.8888,
    ["Beaten_CustomMan_Beaten_SpinBlowOff_Conect_toStand"] = 0.8334,
    ["Beaten_CustomMan_Beaten_SpinBlowOff_Large_Up"] = 0.8333,
    ["Defend_CustomMan_Ninjutsu_DLCNJ05_Start"] = 0.8334,
    ["Defend_CustomMan_Ninjutsu_DomedWall"] = 0.8333,
    ["Defend_CustomMan_Ninjutsu_SharkBomb_Charge_End"] = 0.8334,
    ["Defend_CustomMan_Ninjutsu_SuperSharkBomb"] = 0.8475,
    ["Heal_CustomMan_Ninjutsu_D24NJ1"] = 0.841,
    ["Heal_CustomMan_Ninjutsu_D41NJ1"] = 0.8334,
    ["Heal_CustomMan_Ninjutsu_D51NJ2_Start"] = 0.8333,
    ["Heal_CustomMan_Ninjutsu_FeatherIllusion_Loop"] = 0.8642,
    ["Heal_CustomMan_Ninjutsu_FeatherIllusion_Start"] = 0.8333,
    ["Shoot_CustomMan_Ninjutsu_Aerial_Fireball_Lv3"] = 0.8333,
    ["Shoot_CustomMan_Ninjutsu_Aerial_PhoenixFlowerNC"] = 0.8631,
    ["Shoot_CustomMan_Ninjutsu_Fireball_Lv3"] = 0.8333,
    ["Shoot_CustomMan_Ninjutsu_FlameControl"] = 0.8571,
    ["Shoot_CustomMan_Ninjutsu_GiantFlameBombs_End"] = 0.8333,
    ["Shoot_CustomMan_Ninjutsu_GiantFlameBombs_Loop"] = 0.9258,
    ["Shoot_CustomMan_Ninjutsu_GiantFlameBombs_Start"] = 0.8333,
    ["Shoot_CustomMan_Ninjutsu_LightningStrike"] = 0.8515,
    ["Shoot_CustomMan_Ninjutsu_PhoenixFlowerNC"] = 0.8497,
    ["Shoot_CustomMan_Ninjutsu_ShikigamiDanceShield"] = 0.8527,
}

A.VFX = {
    ["ARK_Raiton_Rang_C_Hit"] = {pcf = "particles/arkaia_nt_r1.pcf", systeme = "arkaia_nt_ns_raiton_rang_c_hit"},  -- livrable VFX
    ["ARK_Stun_Final"] = {pcf = "particles/arkaia_nt_commun_stun.pcf", systeme = "arkaia_nt_ark_stun_final"},  -- livrable VFX
    ["M_Decal_Fire"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_k1.pcf", systeme = "arkaia_nt_m_decal_fire",
        angles = true,
    },
    ["M_Decal_Katon"] = {pcf = "particles/arkaia_nt_k1.pcf", systeme = "arkaia_nt_m_decal_katon"},  -- livrable VFX
    ["M_Decal_futon"] = {pcf = "particles/arkaia_nt_f2.pcf", systeme = "arkaia_nt_m_decal_futon"},  -- livrable VFX
    ["M_Vfx_water"] = {pcf = "particles/arkaia_nt_s1.pcf", systeme = "arkaia_nt_m_vfx_water"},  -- livrable VFX
    ["M_damage_decal_basecol_Inst1"] = {pcf = "particles/arkaia_nt_f3.pcf", systeme = "arkaia_nt_m_damage_decal_basecol_inst1"},  -- livrable VFX
    ["NS_Cutting_Barrage_End"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f2.pcf", systeme = "arkaia_nt_ns_cutting_barrage_end",
        echelle = true,
    },
    ["NS_Cutting_Barrage_Impact"] = {pcf = "particles/arkaia_nt_f2.pcf", systeme = "arkaia_nt_ns_cutting_barrage_impact"},  -- livrable VFX
    ["NS_Cutting_Barrage_Loop"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f2.pcf", systeme = "arkaia_nt_ns_cutting_barrage_loop",
        echelle = true,
    },
    ["NS_Cutting_Barrage_Muzzle"] = {pcf = "particles/arkaia_nt_f2.pcf", systeme = "arkaia_nt_ns_cutting_barrage_muzzle"},  -- livrable VFX
    ["NS_Cutting_Barrage_Start"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f2.pcf", systeme = "arkaia_nt_ns_cutting_barrage_start",
        echelle = true,
    },
    ["NS_Descent_from_Heavens_Burst"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f3.pcf", systeme = "arkaia_nt_ns_descent_from_heavens_burst",
        vue = true,
    },
    ["NS_Descent_from_Heavens_Impact"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f3.pcf", systeme = "arkaia_nt_ns_descent_from_heavens_impact",
        vue = true,
    },
    ["NS_Descent_from_Heavens_Jump"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f3.pcf", systeme = "arkaia_nt_ns_descent_from_heavens_jump",
        vue = true,
    },
    ["NS_Descent_from_Heavens_Peak"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f3.pcf", systeme = "arkaia_nt_ns_descent_from_heavens_peak",
        vue = true,
    },
    ["NS_Descent_from_Heavens_Start"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f3.pcf", systeme = "arkaia_nt_ns_descent_from_heavens_start",
        vue = true,
    },
    ["NS_Descent_from_Heavens_Trail"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f3.pcf", systeme = "arkaia_nt_ns_descent_from_heavens_trail",
        vue = true,
    },
    ["NS_Devastating_Slash_Loop"] = {pcf = "particles/arkaia_nt_f3.pcf", systeme = "arkaia_nt_ns_devastating_slash_loop"},  -- livrable VFX
    ["NS_Devastating_Slash_Start"] = {pcf = "particles/arkaia_nt_f3.pcf", systeme = "arkaia_nt_ns_devastating_slash_start"},  -- livrable VFX
    ["NS_Disparition_Final"] = {pcf = "particles/arkaia_nanos_disparition.pcf", systeme = "arkaia_nanos_disparition_final"},  -- livrable VFX
    ["NS_Doton_Rang_S_NEW"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_d2.pcf", systeme = "arkaia_nt_ns_doton_rang_s_new",
        vue = true,
    },
    ["NS_Futon_Rang_A"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f2.pcf", systeme = "arkaia_nt_ns_futon_rang_a",
        axe = "-Y",
        sol = true,
        vue = true,
    },
    ["NS_Futon_Rang_A_interior"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f2.pcf", systeme = "arkaia_nt_ns_futon_rang_a_interior",
        axe = "Z",
        arret = "effacer",
    },
    ["NS_Futon_Rang_B_FirstSlash"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f1.pcf", systeme = "arkaia_nt_ns_futon_rang_b_firstslash",
        vue = true,
    },
    ["NS_Futon_Rang_C"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f1.pcf", systeme = "arkaia_nt_ns_futon_rang_c",
        vue = true,
    },
    ["NS_Futon_Rang_C_Hit"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f1.pcf", systeme = "arkaia_nt_ns_futon_rang_c_hit",
        vue = true,
    },
    ["NS_Futon_Rang_D"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f1.pcf", systeme = "arkaia_nt_ns_futon_rang_d",
        vue = true,
    },
    ["NS_Futon_Rang_D_Hit"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f1.pcf", systeme = "arkaia_nt_ns_futon_rang_d_hit",
        vue = true,
    },
    ["NS_Futon_Rang_S_interior"] = {pcf = "particles/arkaia_nt_f3.pcf", systeme = "arkaia_nt_ns_futon_rang_s_interior"},  -- livrable VFX
    ["NS_Futon_start"] = {pcf = "particles/arkaia_nt_f1.pcf", systeme = "arkaia_nt_ns_futon_start"},  -- livrable VFX
    ["NS_Great_Waterfall_Attack"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_s2.pcf", systeme = "arkaia_nt_ns_great_waterfall_attack",
        angles = true,
    },
    ["NS_Great_Waterfall_Start"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_s2.pcf", systeme = "arkaia_nt_ns_great_waterfall_start",
        angles = true,
    },
    ["NS_KatonRang_S_Effect_Final"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_k3.pcf", systeme = "arkaia_nt_ns_katonrang_s_effect_final",
        arret = "effacer",
    },
    ["NS_KatonRang_S_Start_Final"] = {pcf = "particles/arkaia_nt_k3.pcf", systeme = "arkaia_nt_ns_katonrang_s_start_final"},  -- livrable VFX
    ["NS_Katon_Rang_A_DragonFlammes"] = {pcf = "particles/arkaia_nt_k2.pcf", systeme = "arkaia_nt_ns_katon_rang_a_dragonflammes"},  -- livrable VFX
    ["NS_Katon_Rang_A_FireHead"] = {pcf = "particles/arkaia_nt_k2.pcf", systeme = "arkaia_nt_ns_katon_rang_a_firehead"},  -- livrable VFX
    ["NS_Katon_Rang_A_Trail"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_k2.pcf", systeme = "arkaia_nt_ns_katon_rang_a_trail",
        axe = "Z",
    },
    ["NS_Katon_Rang_C"] = {pcf = "particles/arkaia_nt_k1.pcf", systeme = "arkaia_nt_ns_katon_rang_c"},  -- livrable VFX
    ["NS_Katon_Rang_C_Collision"] = {pcf = "particles/arkaia_nt_k1.pcf", systeme = "arkaia_nt_ns_katon_rang_c_collision"},  -- livrable VFX
    ["NS_Katon_Rang_C_Hit"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_k1.pcf", systeme = "arkaia_nt_ns_katon_rang_c_hit",
        vue = true,
    },
    ["NS_Katon_Rang_C_Launch"] = {pcf = "particles/arkaia_nt_k1.pcf", systeme = "arkaia_nt_ns_katon_rang_c_launch"},  -- livrable VFX
    ["NS_Katon_Rang_S_plus_"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_k3.pcf", systeme = "arkaia_nt_ns_katon_rang_s_plus_",
        vue = true,
    },
    ["NS_Katon_Rang_S_plus__Contour"] = {pcf = "particles/arkaia_nt_k3.pcf", systeme = "arkaia_nt_ns_katon_rang_s_plus__contour"},  -- livrable VFX
    ["NS_Katon_Rang_S_plus__Dragonstart"] = {pcf = "particles/arkaia_nt_k3.pcf", systeme = "arkaia_nt_ns_katon_rang_s_plus__dragonstart"},  -- livrable VFX
    ["NS_Katon_Rang_S_plus__Trail"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_k3.pcf", systeme = "arkaia_nt_ns_katon_rang_s_plus__trail",
        angles = true,
        axe = "-Y",
    },
    ["NS_Landing_Smoke_higher_OP"] = {pcf = "particles/arkaia_nanos_landing.pcf", systeme = "arkaia_nanos_landing_smoke_higher_op"},  -- livrable VFX
    ["NS_Raiton_B"] = {pcf = "particles/arkaia_nt_r1.pcf", systeme = "arkaia_nt_ns_raiton_b"},  -- livrable VFX
    ["NS_Raiton_B_Start"] = {pcf = "particles/arkaia_nt_r1.pcf", systeme = "arkaia_nt_ns_raiton_b_start"},  -- livrable VFX
    ["NS_Raiton_Decal_01"] = {pcf = "particles/arkaia_nt_r1.pcf", systeme = "arkaia_nt_ns_raiton_decal_01"},  -- livrable VFX
    ["NS_Raiton_Decal_02"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_r1.pcf", systeme = "arkaia_nt_ns_raiton_decal_02",
        reglages = {Size = 1, Duration = 3},
        angles = true,
        axe = "Z",
        sol = true,
    },
    ["NS_Raiton_Hand_Rang_B_Start"] = {pcf = "particles/arkaia_nt_r1.pcf", systeme = "arkaia_nt_ns_raiton_hand_rang_b_start"},  -- livrable VFX
    ["NS_Raiton_Hand_Rang_C"] = {pcf = "particles/arkaia_nt_r1.pcf", systeme = "arkaia_nt_ns_raiton_hand_rang_c"},  -- livrable VFX
    ["NS_Raiton_Hand_Rang_D"] = {pcf = "particles/arkaia_nt_r1.pcf", systeme = "arkaia_nt_ns_raiton_hand_rang_d"},  -- livrable VFX
    ["NS_Raiton_Rang_A_Hit"] = {pcf = "particles/arkaia_nt_r2.pcf", systeme = "arkaia_nt_ns_raiton_rang_a_hit"},  -- livrable VFX
    ["NS_Raiton_Rang_A_effect"] = {pcf = "particles/arkaia_nt_r2.pcf", systeme = "arkaia_nt_ns_raiton_rang_a_effect"},  -- livrable VFX
    ["NS_Raiton_Rang_A_final"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_r2.pcf", systeme = "arkaia_nt_ns_raiton_rang_a_final",
        sol = 5000,
    },
    ["NS_Raiton_Rang_B"] = {pcf = "particles/arkaia_nt_r1.pcf", systeme = "arkaia_nt_ns_raiton_rang_b"},  -- livrable VFX
    ["NS_Raiton_Rang_B_Hit"] = {pcf = "particles/arkaia_nt_r1.pcf", systeme = "arkaia_nt_ns_raiton_rang_b_hit"},  -- livrable VFX
    ["NS_Raiton_Rang_C_Hit"] = {pcf = "particles/arkaia_nt_r1.pcf", systeme = "arkaia_nt_ns_raiton_rang_c_hit"},  -- livrable VFX
    ["NS_Raiton_Rang_S_Start"] = {pcf = "particles/arkaia_nt_r2.pcf", systeme = "arkaia_nt_ns_raiton_rang_s_start"},  -- livrable VFX
    ["NS_Raiton_Rang_S_plus__Cage"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_r3.pcf", systeme = "arkaia_nt_ns_raiton_rang_s_plus__cage",
        reglages = {Duration = 9},
        vue = true,
    },
    ["NS_Raiton_Rang_S_plus__Hit"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_r3.pcf", systeme = "arkaia_nt_ns_raiton_rang_s_plus__hit",
        vue = true,
    },
    ["NS_Raiton_Rang_S_plus__Sphere"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_r3.pcf", systeme = "arkaia_nt_ns_raiton_rang_s_plus__sphere",
        vue = true,
    },
    ["NS_Rang_A_Earth_Wave"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_d2.pcf", systeme = "arkaia_nt_ns_rang_a_earth_wave",
        vue = true,
    },
    ["NS_Rang_A_Earth_Wave_End"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_d2.pcf", systeme = "arkaia_nt_ns_rang_a_earth_wave_end",
        vue = true,
    },
    ["NS_Rang_A_Earth_Wave_Start"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_d2.pcf", systeme = "arkaia_nt_ns_rang_a_earth_wave_start",
        vue = true,
    },
    ["NS_Rang_A_Eyes"] = {pcf = "particles/arkaia_nt_k2.pcf", systeme = "arkaia_nt_ns_rang_a_eyes"},  -- livrable VFX
    ["NS_Rang_B_Unraveled_Earth"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_d2.pcf", systeme = "arkaia_nt_ns_rang_b_unraveled_earth",
        vue = true,
    },
    ["NS_Rang_B_Unraveled_Earth_End1"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_d2.pcf", systeme = "arkaia_nt_ns_rang_b_unraveled_earth_end1",
        vue = true,
    },
    ["NS_Rang_B_Unraveled_Earth_Explode1"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_d2.pcf", systeme = "arkaia_nt_ns_rang_b_unraveled_earth_explode1",
        vue = true,
        sous_sol = "arkaia_nt_ns_rang_b_unraveled_earth_explode1_sous_sol",
    },
    ["NS_Rang_C_Base"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_d1.pcf", systeme = "arkaia_nt_ns_rang_c_base",
        vue = true,
    },
    ["NS_Rock_Dragon_Breath_End"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_d2.pcf", systeme = "arkaia_nt_ns_rock_dragon_breath_end",
        sol = 5000,
    },
    ["NS_Rock_Dragon_Breath_Impact"] = {pcf = "particles/arkaia_nt_d2.pcf", systeme = "arkaia_nt_ns_rock_dragon_breath_impact"},  -- livrable VFX
    ["NS_Rock_Dragon_Breath_Loop"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_d2.pcf", systeme = "arkaia_nt_ns_rock_dragon_breath_loop",
        sol = 5000,
        vue = true,
    },
    ["NS_Rock_Dragon_Breath_Projectile_Single"] = {pcf = "particles/arkaia_nt_d2.pcf", systeme = "arkaia_nt_ns_rock_dragon_breath_projectile_single"},  -- livrable VFX
    ["NS_Rock_Dragon_Breath_Start"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_d2.pcf", systeme = "arkaia_nt_ns_rock_dragon_breath_start",
        sol = 5000,
    },
    ["NS_Rock_Prison"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_d1.pcf", systeme = "arkaia_nt_ns_rock_prison",
        vue = true,
    },
    ["NS_Rock_Prison_Interrupt_Full"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_d1.pcf", systeme = "arkaia_nt_ns_rock_prison_interrupt_full",
        vue = true,
    },
    ["NS_Rock_Prison_Interrupt_Mid"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_d1.pcf", systeme = "arkaia_nt_ns_rock_prison_interrupt_mid",
        vue = true,
    },
    ["NS_Rock_Spitting_Impact"] = {pcf = "particles/arkaia_nt_d1.pcf", systeme = "arkaia_nt_ns_rock_spitting_impact"},  -- livrable VFX
    ["NS_Rock_Spitting_Muzzle"] = {pcf = "particles/arkaia_nt_d1.pcf", systeme = "arkaia_nt_ns_rock_spitting_muzzle"},  -- livrable VFX
    ["NS_Rock_Spitting_Projectile"] = {pcf = "particles/arkaia_nt_d1.pcf", systeme = "arkaia_nt_ns_rock_spitting_projectile"},  -- livrable VFX
    ["NS_Suiton_Floor_S_plus_"] = {pcf = "particles/arkaia_nt_s3.pcf", systeme = "arkaia_nt_ns_suiton_floor_s_plus_"},  -- livrable VFX
    ["NS_Suiton_Rang_A_Start"] = {pcf = "particles/arkaia_nt_s3.pcf", systeme = "arkaia_nt_ns_suiton_rang_a_start"},  -- livrable VFX
    ["NS_Suiton_Rang_A_Start_02"] = {pcf = "particles/arkaia_nt_s3.pcf", systeme = "arkaia_nt_ns_suiton_rang_a_start_02"},  -- livrable VFX
    ["NS_Suiton_Rang_A_Trail"] = {pcf = "particles/arkaia_nt_s3.pcf", systeme = "arkaia_nt_ns_suiton_rang_a_trail"},  -- livrable VFX
    ["NS_Suiton_Rang_B_Hit"] = {pcf = "particles/arkaia_nt_s1.pcf", systeme = "arkaia_nt_ns_suiton_rang_b_hit"},  -- livrable VFX
    ["NS_Suiton_Rang_B_Muzzle"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_s1.pcf", systeme = "arkaia_nt_ns_suiton_rang_b_muzzle",
        vue = true,
    },
    ["NS_Suiton_Rang_B_Projectile"] = {pcf = "particles/arkaia_nt_s1.pcf", systeme = "arkaia_nt_ns_suiton_rang_b_projectile"},  -- livrable VFX
    ["NS_Suiton_Rang_C_DA"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_s1.pcf", systeme = "arkaia_nt_ns_suiton_rang_c_da",
        vue = true,
    },
    ["NS_Suiton_Rang_C_Start"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_s1.pcf", systeme = "arkaia_nt_ns_suiton_rang_c_start",
        axe = "Z",
        vue = true,
        arret = "effacer",
    },
    ["NS_Suiton_Rang_C_end"] = {pcf = "particles/arkaia_nt_s1.pcf", systeme = "arkaia_nt_ns_suiton_rang_c_end"},  -- livrable VFX
    ["NS_Suiton_Rang_D"] = {pcf = "particles/arkaia_nt_s1.pcf", systeme = "arkaia_nt_ns_suiton_rang_d"},  -- livrable VFX
    ["NS_Suiton_Rang_D_Hit"] = {pcf = "particles/arkaia_nt_s1.pcf", systeme = "arkaia_nt_ns_suiton_rang_d_hit"},  -- livrable VFX
    ["NS_Suiton_Rang_D_Start"] = {pcf = "particles/arkaia_nt_s1.pcf", systeme = "arkaia_nt_ns_suiton_rang_d_start"},  -- livrable VFX
    ["NS_Suiton_Rang_S"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_s3.pcf", systeme = "arkaia_nt_ns_suiton_rang_s",
        vue = true,
    },
    ["NS_Suiton_Rang_S_plus_"] = {pcf = "particles/arkaia_nt_s3.pcf", systeme = "arkaia_nt_ns_suiton_rang_s_plus_"},  -- livrable VFX
    ["NS_Suiton_Rang_S_plus__Explosion"] = {pcf = "particles/arkaia_nt_s3.pcf", systeme = "arkaia_nt_ns_suiton_rang_s_plus__explosion"},  -- livrable VFX
    ["NS_Suiton_Rang_S_plus__Start"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_s3.pcf", systeme = "arkaia_nt_ns_suiton_rang_s_plus__start",
        vue = true,
    },
    ["NS_Suiton_Rang_S_plus__Trail"] = {pcf = "particles/arkaia_nt_s3.pcf", systeme = "arkaia_nt_ns_suiton_rang_s_plus__trail"},  -- livrable VFX
    ["NS_Tidal_Wave"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_s2.pcf", systeme = "arkaia_nt_ns_tidal_wave",
        angles = true,
        axe = "Z",
    },
    ["NS_Tidal_Wave_Begin"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_s2.pcf", systeme = "arkaia_nt_ns_tidal_wave_begin",
        angles = true,
        axe = "Z",
    },
    ["NS_Tidal_Wave_End"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_s2.pcf", systeme = "arkaia_nt_ns_tidal_wave_end",
        angles = true,
        axe = "Z",
    },
    ["NS_Wall_Doton_End"] = {pcf = "particles/arkaia_nt_d1.pcf", systeme = "arkaia_nt_ns_wall_doton_end"},  -- livrable VFX
    ["NS_Wall_Doton_Loop"] = {pcf = "particles/arkaia_nt_d1.pcf", systeme = "arkaia_nt_ns_wall_doton_loop"},  -- livrable VFX
    ["NS_Wall_Doton_Start"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_d1.pcf", systeme = "arkaia_nt_ns_wall_doton_start",
        vue = true,
    },
    ["NS_WaterWave"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_s2.pcf", systeme = "arkaia_nt_ns_waterwave",
        angles = true,
    },
    ["NS_Water_Jet_End"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_s2.pcf", systeme = "arkaia_nt_ns_water_jet_end",
        reglages = {Size = 2.0, Duration = 1.0},
    },
    ["NS_Water_Jet_Impact_Large"] = {pcf = "particles/arkaia_nt_s2.pcf", systeme = "arkaia_nt_ns_water_jet_impact_large"},  -- livrable VFX
    ["NS_Water_Jet_Loop"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_s2.pcf", systeme = "arkaia_nt_ns_water_jet_loop",
        reglages = {Size = 2.0, Duration = 1.0},
    },
    ["NS_Water_Jet_Muzzle"] = {pcf = "particles/arkaia_nt_s2.pcf", systeme = "arkaia_nt_ns_water_jet_muzzle"},  -- livrable VFX
    ["NS_Water_Jet_Start"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_s2.pcf", systeme = "arkaia_nt_ns_water_jet_start",
        reglages = {Size = 1.0, Duration = 2.0},
    },
    ["NS_Waterwall_End"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_s1.pcf", systeme = "arkaia_nt_ns_waterwall_end",
        vue = true,
    },
    ["NS_Waterwall_Loop"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_s1.pcf", systeme = "arkaia_nt_ns_waterwall_loop",
        vue = true,
    },
    ["NS_Waterwall_Start"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_s1.pcf", systeme = "arkaia_nt_ns_waterwall_start",
        vue = true,
    },
    ["NS_WindWeb_Loop"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f2.pcf", systeme = "arkaia_nt_ns_windweb_loop",
        vue = true,
    },
    ["NS_WindWeb_Start"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f2.pcf", systeme = "arkaia_nt_ns_windweb_start",
        vue = true,
    },
    ["NS_Wind_Surge_Impact"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f1.pcf", systeme = "arkaia_nt_ns_wind_surge_impact",
        vue = true,
    },
    ["NS_Wind_Surge_Projectile"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f1.pcf", systeme = "arkaia_nt_ns_wind_surge_projectile",
        vue = true,
    },
    ["NS_Wind_Wall_End"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f1.pcf", systeme = "arkaia_nt_ns_wind_wall_end",
        vue = true,
    },
    ["NS_Wind_Wall_Loop"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f1.pcf", systeme = "arkaia_nt_ns_wind_wall_loop",
        vue = true,
    },
    ["NS_Wind_Wall_Start"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f1.pcf", systeme = "arkaia_nt_ns_wind_wall_start",
        vue = true,
    },
    ["NS_Wind_Web_Impact"] = {pcf = "particles/arkaia_nt_f2.pcf", systeme = "arkaia_nt_ns_wind_web_impact"},  -- livrable VFX
    ["NS_doton_rang_C_smoke"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_d1.pcf", systeme = "arkaia_nt_ns_doton_rang_c_smoke",
        vue = true,
    },
    ["NS_katon_rang_A_Explosion"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_k2.pcf", systeme = "arkaia_nt_ns_katon_rang_a_explosion",
        vue = true,
    },
    ["NS_katon_rang_B_Hit_FireBall"] = {pcf = "particles/arkaia_nt_k2.pcf", systeme = "arkaia_nt_ns_katon_rang_b_hit_fireball"},  -- livrable VFX
    ["NS_katon_rang_D_FireBall"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_k1.pcf", systeme = "arkaia_nt_ns_katon_rang_d_fireball",
        axe = "Z",
    },
    ["NS_katon_rang_D_Hit_FireBall"] = {pcf = "particles/arkaia_nt_k1.pcf", systeme = "arkaia_nt_ns_katon_rang_d_hit_fireball"},  -- livrable VFX
    ["NS_katon_rang_S_Explosion"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_k3.pcf", systeme = "arkaia_nt_ns_katon_rang_s_explosion",
        vue = true,
    },
    ["NS_katon_rang_S_fire_start"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_k3.pcf", systeme = "arkaia_nt_ns_katon_rang_s_fire_start",
        axe = "Z",
    },
    ["NS_katon_rang_S_smoke_base"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_k3.pcf", systeme = "arkaia_nt_ns_katon_rang_s_smoke_base",
        arret = "effacer",
    },
    ["NS_katon_rang_S_smoke_start"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_k3.pcf", systeme = "arkaia_nt_ns_katon_rang_s_smoke_start",
        arret = "effacer",
        variantes = {
            {Velocity = 7.0, Scale = 1.3846, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start"},
            {Velocity = 0.42, Scale = 1.0231, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n006"},
            {Velocity = 0.7, Scale = 1.0385, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n010"},
            {Velocity = 0.84, Scale = 1.0462, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n012"},
            {Velocity = 1.015, Scale = 1.0558, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n014"},
            {Velocity = 1.225, Scale = 1.0673, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n018"},
            {Velocity = 1.47, Scale = 1.0808, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n021"},
            {Velocity = 1.75, Scale = 1.0962, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n025"},
            {Velocity = 2.1, Scale = 1.1154, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n030"},
            {Velocity = 2.52, Scale = 1.1385, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n036"},
            {Velocity = 3.01, Scale = 1.1654, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n043"},
            {Velocity = 3.64, Scale = 1.2, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n052"},
            {Velocity = 4.34, Scale = 1.2385, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n062"},
            {Velocity = 5.25, Scale = 1.2885, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n075"},
            {Velocity = 6.3, Scale = 1.3462, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n090"},
            {Velocity = 7.7, Scale = 1.4231, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n110"},
            {Velocity = 9.1, Scale = 1.5, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n130"},
            {Velocity = 10.92, Scale = 1.6, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n156"},
            {Velocity = 13.09, Scale = 1.7192, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n187"},
            {Velocity = 15.68, Scale = 1.8615, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n224"},
            {Velocity = 18.9, Scale = 2.0385, systeme = "arkaia_nt_ns_katon_rang_s_smoke_start_n270"},
        },
    },
    ["NS_katon_rang_Start_FireBall"] = {pcf = "particles/arkaia_nt_k1.pcf", systeme = "arkaia_nt_ns_katon_rang_start_fireball"},  -- livrable VFX
    ["Ns_Futon_Rang_S"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f3.pcf", systeme = "arkaia_nt_ns_futon_rang_s",
        reglages = {Size = 1, Duration = 4},
        vue = true,
    },
    ["Ns_Katon_Rang_A"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_k2.pcf", systeme = "arkaia_nt_ns_katon_rang_a",
        vue = true,
    },
    ["Ns_Katon_Rang_B_02"] = {pcf = "particles/arkaia_nt_k2.pcf", systeme = "arkaia_nt_ns_katon_rang_b_02"},  -- livrable VFX
    ["Ns_Katon_Rang_B_FireBall"] = {pcf = "particles/arkaia_nt_k2.pcf", systeme = "arkaia_nt_ns_katon_rang_b_fireball"},  -- livrable VFX
    ["Ns_Katon_Rang_B_Start"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_k2.pcf", systeme = "arkaia_nt_ns_katon_rang_b_start",
        vue = true,
    },
    ["Ns_Katon_Rang_B_Up"] = {pcf = "particles/arkaia_nt_k2.pcf", systeme = "arkaia_nt_ns_katon_rang_b_up"},  -- livrable VFX
    ["Ns_Katon_Rang_B_projectile_FireBall"] = {pcf = "particles/arkaia_nt_k2.pcf", systeme = "arkaia_nt_ns_katon_rang_b_projectile_fireball"},  -- livrable VFX
    ["Ns_Katon_Rang_D_Wall"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_k1.pcf", systeme = "arkaia_nt_ns_katon_rang_d_wall",
        vue = true,
    },
    ["Ns_Katon_Rang_S_Final"] = {pcf = "particles/arkaia_nt_k3.pcf", systeme = "arkaia_nt_ns_katon_rang_s_final"},  -- livrable VFX
    ["Ns_Katon_Rang_S_plus__Bigportal"] = {pcf = "particles/arkaia_nt_k3.pcf", systeme = "arkaia_nt_ns_katon_rang_s_plus__bigportal"},  -- livrable VFX
    ["Ns_Katon_Rang_S_plus__Floordamaged"] = {pcf = "particles/arkaia_nt_k3.pcf", systeme = "arkaia_nt_ns_katon_rang_s_plus__floordamaged"},  -- livrable VFX
    ["Ns_Katon_Rang_S_plus__portal"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_k3.pcf", systeme = "arkaia_nt_ns_katon_rang_s_plus__portal",
        arret = "effacer",
    },
    ["Ns_Raiton_Rang_A"] = {pcf = "particles/arkaia_nt_r2.pcf", systeme = "arkaia_nt_ns_raiton_rang_a"},  -- livrable VFX
    ["Ns_Raiton_Rang_A_start"] = {pcf = "particles/arkaia_nt_r2.pcf", systeme = "arkaia_nt_ns_raiton_rang_a_start"},  -- livrable VFX
    ["Ns_Raiton_Rang_D"] = {pcf = "particles/arkaia_nt_r1.pcf", systeme = "arkaia_nt_ns_raiton_rang_d"},  -- livrable VFX
    ["Ns_Raiton_Rang_D_start"] = {pcf = "particles/arkaia_nt_r1.pcf", systeme = "arkaia_nt_ns_raiton_rang_d_start"},  -- livrable VFX
    ["Rang_B_B_lower"] = {pcf = "particles/arkaia_nt_d2.pcf", systeme = "arkaia_nt_rang_b_b_lower"},  -- livrable VFX
    ["Rang_S_Devastating_Slash_Impact"] = {pcf = "particles/arkaia_nt_f3.pcf", systeme = "arkaia_nt_rang_s_devastating_slash_impact"},  -- livrable VFX
    ["VFX__Gryfs__VFX__Natures__Futon__Futon_Rang_B__NS_Futon_Rang_B_Hit"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_f1.pcf", systeme = "arkaia_nt_vfx__gryfs__vfx__natures__futon__futon_rang_b__ns_futon_rang_b_hit",
        vue = true,
    },
    ["VFX__Gryfs__VFX__Natures__Katon_02__Rang_A__NS_Katon_Rang_A_Start"] = {pcf = "particles/arkaia_nt_k2.pcf", systeme = "arkaia_nt_vfx__gryfs__vfx__natures__katon_02__rang_a__ns_katon_rang_a_start"},  -- livrable VFX
    ["VFX__Gryfs__VFX__Natures__Katon__Rang_D__Burn_effect__NS_Burn"] = {pcf = "particles/arkaia_nt_k1.pcf", systeme = "arkaia_nt_vfx__gryfs__vfx__natures__katon__rang_d__burn_effect__ns_burn"},  -- livrable VFX
    ["VFX__Gryfs__VFX__Natures__Katon__Rang_D__Burn_effect__NS_Burn_02"] = {pcf = "particles/arkaia_nt_k1.pcf", systeme = "arkaia_nt_vfx__gryfs__vfx__natures__katon__rang_d__burn_effect__ns_burn_02"},  -- livrable VFX
    ["VFX__Gryfs__VFX__Natures__Katon__Rang_D__Burn_effect__NS_Burn_03"] = {pcf = "particles/arkaia_nt_k1.pcf", systeme = "arkaia_nt_vfx__gryfs__vfx__natures__katon__rang_d__burn_effect__ns_burn_03"},  -- livrable VFX
    ["VFX__Gryfs__VFX__Natures__Katon__Rang_D__Burn_effect__NS_Burn_Feet"] = {pcf = "particles/arkaia_nt_k1.pcf", systeme = "arkaia_nt_vfx__gryfs__vfx__natures__katon__rang_d__burn_effect__ns_burn_feet"},  -- livrable VFX
    ["VFX__Gryfs__VFX__Natures__Katon__Rang_S_Plus__Materials__M_Decal_burn"] = {pcf = "particles/arkaia_nt_k3.pcf", systeme = "arkaia_nt_vfx__gryfs__vfx__natures__katon__rang_s_plus__materials__m_decal_burn"},  -- livrable VFX
    ["VFX__Gryfs__VFX__Natures__Raiton_02__Rang_D__NS_Raiton_Rang_D_Hit"] = {pcf = "particles/arkaia_nt_r1.pcf", systeme = "arkaia_nt_vfx__gryfs__vfx__natures__raiton_02__rang_d__ns_raiton_rang_d_hit"},  -- livrable VFX
    ["VFX__Gryfs__VFX__Natures__Raiton_02__Rang_S__NS_Raiton_Rang_S"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_r3.pcf", systeme = "arkaia_nt_vfx__gryfs__vfx__natures__raiton_02__rang_s__ns_raiton_rang_s",
        angles = true,
        vue = true,
    },
    ["VFX__Gryfs__VFX__Natures__Raiton_02__raiton_Rang_C__NS_Raiton_Rang_C"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_r1.pcf", systeme = "arkaia_nt_vfx__gryfs__vfx__natures__raiton_02__raiton_rang_c__ns_raiton_rang_c",
        angles = true,
    },
    ["VFX__Gryfs__VFX__Natures__Raiton__Raiton_Rang_C__NS_Raiton_Rang_C"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_r1.pcf", systeme = "arkaia_nt_vfx__gryfs__vfx__natures__raiton__raiton_rang_c__ns_raiton_rang_c",
        vue = true,
    },
    ["VFX__Gryfs__VFX__Natures__Raiton__Raiton_Rang_S__NS_Raiton_Rang_S"] = {pcf = "particles/arkaia_nt_r2.pcf", systeme = "arkaia_nt_vfx__gryfs__vfx__natures__raiton__raiton_rang_s__ns_raiton_rang_s"},  -- livrable VFX
    ["VFX__Gryfs__VFX__Natures__Suiton__Rang_A__NS_Suiton_Rang_A_Hit"] = {pcf = "particles/arkaia_nt_s3.pcf", systeme = "arkaia_nt_vfx__gryfs__vfx__natures__suiton__rang_a__ns_suiton_rang_a_hit"},  -- livrable VFX
    ["VFX__Mkhize__Doton__Rang_A_Rock_Fracture__NS_Doton_Rang_A_Hit"] = {  -- livrable VFX
        pcf = "particles/arkaia_nt_d2.pcf", systeme = "arkaia_nt_vfx__mkhize__doton__rang_a_rock_fracture__ns_doton_rang_a_hit",
        vue = true,
        variantes = {
            {Size = 2.0, systeme = "arkaia_nt_vfx__mkhize__doton__rang_a_rock_fracture__ns_doton_rang_a_hit"},
            {Size = 0.2, systeme = "arkaia_nt_vfx__mkhize__doton__rang_a_rock_fracture__ns_doton_rang_a_hit_s0_2"},
        },
    },
    ["VFX__Mkhize__Doton__Rang_A_Rock_Fracture__NS_Doton_Rang_A_Wall_Left"] = {pcf = "particles/arkaia_nt_d2.pcf", systeme = "arkaia_nt_vfx__mkhize__doton__rang_a_rock_fracture__ns_doton_rang_a_wall_left"},  -- livrable VFX
    ["VFX__Mkhize__Doton__Rang_A_Rock_Fracture__NS_Doton_Rang_A_Wall_Right"] = {pcf = "particles/arkaia_nt_d2.pcf", systeme = "arkaia_nt_vfx__mkhize__doton__rang_a_rock_fracture__ns_doton_rang_a_wall_right"},  -- livrable VFX
}

-- absents à ce jour (pour information, le runtime les journalise à la première demande)
A.ABSENTS = {
    ANIMS = 0,
    SONS = 0,
    VFX = 5,
    MAILLAGES = 7,
    DECALS = 0,
}

