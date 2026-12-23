-- oink.industries
-- lua source: addons/darkrp_paramedic_essentials/lua/ch_adv_medic/shared/medic_config.lua
CH_AdvMedic = CH_AdvMedic or {}
CH_AdvMedic.Config = CH_AdvMedic.Config or {}
CH_AdvMedic.Config.Design = CH_AdvMedic.Config.Design or {}

-- SET LANGUAGE
-- Available languages: English: en - French: fr - Danish: da - German: de - Russian: ru - Spanish: es - Portuguese: pl - Chinese: cn - Turkish: tr
CH_AdvMedic.Config.Language = "fr" -- Set the language of the script.

-- General Config
CH_AdvMedic.Config.AllowedTeams = { -- This is a list of paramedic teams. They can access the ambulance NPC and get the new health kit.
	["Docteur"] = true,
	["[Donateur] Paramédic"] = true,
}

CH_AdvMedic.Config.DeadCanHearPlayersVoiceDistance = 250000 -- Dead players can hear alive players voices within a distance

CH_AdvMedic.Config.NotificationTime = 6 -- Amount of seconds notifications display for this addon.

CH_AdvMedic.Config.DistanceTo3D2D = 500000 -- Distance between player and NPCs to draw 3d2d above head

-- Recharge Stations
CH_AdvMedic.Config.DefaultCharges = 10 -- Amount of charges the recharge stations has when they spawns on startup.
CH_AdvMedic.Config.RegainTime = 15 -- Amount of minutes between the recharge stations regains their charges.
CH_AdvMedic.Config.RegainCharges = 5 -- Amount of charges the recharge stations regain after the 'RegainTime'
CH_AdvMedic.Config.NotifyMedics = true -- Should all the teams in the table above be notified when it has regained it's recharges. 
CH_AdvMedic.Config.MinimumCharge = 50 -- Percentage % the medkit must be below before the medics can recharge.

-- Health Kit
CH_AdvMedic.Config.MedkitHealDelay = 1.7 -- Amount of seconds between healing yourself/others. [Default = 1.7]
CH_AdvMedic.Config.MinHealthToGive = 2 -- Minimum amount of health to give when healing others/yourself.
CH_AdvMedic.Config.MaxHealthToGive = 25 -- Maximum amount of health to give when healing others/yourself.

CH_AdvMedic.Config.HealDistanceToTarget = 6000 -- Distance between the medic and target to heal them?

CH_AdvMedic.Config.HealthkitUseCharges = true -- Should we use the charge/recharge system for health kits? Set to false to disable meaning you can always heal without needing recharge stations.

-- Defibrillator Config
CH_AdvMedic.Config.DefibrillatorDelay = 2 -- Amount of seconds between using the defibrillator swep.(Don't go below 2!)
CH_AdvMedic.Config.UnconsciousTime = 90 -- Amount of seconds a player is unconscious if killed.
CH_AdvMedic.Config.UnconsciousIfNoMedicTime = 20 -- Amount of seconds a player is unconscious if killed while there are no medics.

CH_AdvMedic.Config.BecomeDarkerWhenDead = true -- Should the screen go more and more dark/black once you get knocked unconscious?
CH_AdvMedic.Config.DarkestAlpha = 250 -- How dark will it get once you die? All black alpha is 255

CH_AdvMedic.Config.RevivalReward = 0 -- How much a medic earns from reviving a player WITHOUT a life alert.

CH_AdvMedic.Config.EnableDeathMoaning = true -- Should players emit death moaning sounds while laying unconscious?
CH_AdvMedic.Config.DisableMoanIfNoGender = false -- If no gender could be identified should we then disable moeaning? If false it will just default to male moan.

CH_AdvMedic.Config.DisableChatWhenDead = true -- Should the dead player be able to use their chat while unconscious?

CH_AdvMedic.Config.ClickToRespawn = false -- Should the player click to respawn after the time runs out or instantly respawn?

CH_AdvMedic.Config.RevivalFailChance = 25 -- How high is the chance that a revival attempt will fail? 25% fail chance by default.

CH_AdvMedic.Config.ReviveDistanceToTarget = 8000 -- Distance between the medic and target/body to revive them?

CH_AdvMedic.Config.DefibUpdateCharge = 25 -- How much "charge" is given per right click. MUST BE 25 - 50 - 75 or 100!

CH_AdvMedic.Config.PromoteToPreviouslyJobOnRevive = false -- If you demote players to citizen on death, then setting this to true to promote them back to their job if they get revived (like mayors for example)

CH_AdvMedic.Config.HealthAfterRevival = 35 -- How much health does the player have after being revived?

-- Life Alert
CH_AdvMedic.Config.LifeAlertIcon = Material( "icon16/heart_delete.png" ) -- The icon to appear on the player when dead if he/she has a life alert. LIST HERE: http://www.famfamfam.com/lab/icons/silk/preview.php
CH_AdvMedic.Config.LifeAlertRevivalReward = 0 -- How much a medic earns from reviving a player WITH a life alert.
CH_AdvMedic.Config.LifeAlertNotifyMedic = true -- Notify paramedics about location of dead bodies with life alerts.
CH_AdvMedic.Config.AutoLifeAlert = true -- Enabling this will "give" every player a life alert automatically and remove it from the F4 menu.

CH_AdvMedic.Config.LifeAlertDistance = true -- Should the life alert icon and distance show on bodies with a life alert?
CH_AdvMedic.Config.LifeAlertHalo = true -- Should bodies with a life alert glow with a red halo for medics to see on the map?
CH_AdvMedic.Config.LifeAlertHaloColor = Color( 255, 0, 0, 255 ) -- Color of the halo on dead bodies.

CH_AdvMedic.Config.AutoLifeAlertOnlyTeams = false -- If this is enabled then AutoLifeAlert is ignored and this overwrites it for these teams only
CH_AdvMedic.Config.AutoLifeAlertOnlyTeamsTable = { -- If AutoLifeAlertOnlyTeams is enabled then these teams will automatically have a life alert. Remember AutoLifeAlert is ignored.
	["Citizen"] = true,
	["Paramedic"] = true,
	["Police Officer"] = true,
}
	
-- Ambulance NPC Configuration
CH_AdvMedic.Config.VehicleModel = "models/lonewolfie/ford_f350_ambu.mdl" -- This is the model for the ambulance.
CH_AdvMedic.Config.VehicleScript = "scripts/vehicles/lwcars/ford_f350_ambu.txt" -- This is the vehicle script for the vehicle.
CH_AdvMedic.Config.VehicleSkin = 0 -- 0 = default, 1 = evo city, 2 = rockford, 3 = paralake, 4 = all white, 5 = zebra, 6 = spirals, 7 = camoflage, 8 = all black
CH_AdvMedic.Config.AmbulanceHealth = 250 -- The amount of health the ambulance has.

CH_AdvMedic.Config.NPCModel = "models/kleiner.mdl" -- This is the model of the NPC to get a ambulance from.
CH_AdvMedic.Config.MaxTrucks = 0 -- The maximum amount of ambulances allowed.

CH_AdvMedic.Config.AutoEnterAmbulance = false -- Automatically put the player into the ambulance when they retrieve it.

-- Health NPC Configuration
CH_AdvMedic.Config.HealthNPCModel = "models/ghosts_fedscientist22.mdl" -- This is the model of the NPC to regain health.
CH_AdvMedic.Config.HealthPrice = 500 -- This is the price for full health via the NPC.
CH_AdvMedic.Config.ArmorPrice = 1000 -- This is the price for full armor via the NPC.

CH_AdvMedic.Config.OnlyWorkIfNoMedics = true -- Only allow players to heal/armor via the NPC if there are NO medics. Else defaults to config below!
CH_AdvMedic.Config.RequiredMedics = 0 -- Amount of players from the teams in the table (CH_AdvMedic.Config.AllowedTeams). Default is 1 required medic/paramedic/doctor available before you can use the health npc.
CH_AdvMedic.Config.MaximumArmor = 100 -- Maximum amount of armor the armor kit entities can heal a player to.

CH_AdvMedic.Config.NPCSellHealth = true -- Should the health NPC sell health or not? Allows you to disable it if set to false.
CH_AdvMedic.Config.NPCSellArmor = false -- Should the health NPC sell armor or not? Allows you to disable it if set to false.

CH_AdvMedic.Config.NPCPose = "LineIdle02" -- Pose animation of the NPCs (both) LineIdle01 LineIdle02 LineIdle03 LineIdle04 are common idle positions.

-- Rank Death Times
CH_AdvMedic.Config.EnableRankDeathTimes = false -- If this feature should be enabled or not (Works only with ULX, SAM & ServerGuard).

CH_AdvMedic.Config.RankDeathTime = {
	{ UserGroup = "user", Time = 30 },
	{ UserGroup = "vip", Time = 30 },
	{ UserGroup = "gold_member", Time = 30 },
	{ UserGroup = "admin", Time = 30 },
	{ UserGroup = "superadmin", Time = 22 },
	{ UserGroup = "owner", Time = 13 },
}

-- Chat Commands
CH_AdvMedic.Config.AdminReviveCommand = "!arevive" -- Command for admins to revive themselves when unconscious

-- Damage and Injuries System
CH_AdvMedic.Config.EnableInjurySystem = true -- Should the injury system be enabled or not?
CH_AdvMedic.Config.HitsBeforeInjuries = 10 -- Amount of hits from bullets the player can take before he will start to get injured.

CH_AdvMedic.Config.DisableInjuriesForCertainTeams = true -- If this is enabled, the teams below WILL NOT receive injuries when damaged.
CH_AdvMedic.Config.ImmuneInjuriesTeams = { -- The teams that won't get injuried if the config above is enabled.
	["SCP-006-FR"] = true,
	["SCP-029"] = true,
	["SCP-049"] = true,
	["SCP-053"] = true,
	["SCP-066"] = true,
	["SCP-073"] = true,
	["SCP-076-2"] = true,
	["SCP-079 Désactivé"] = true,
	["SCP-079 Activé"] = true,
	["SCP-082"] = true,
	["SCP-096"] = true,
	["SCP-106"] = true,
	["SCP-131"] = true,
	["SCP-149"] = true,
	["SCP-173"] = true,
	["SCP-181-FR"] = true,
	["SCP-202 "] = true,
	["SCP-247 "] = true,
	["SCP-457 "] = true,
	["SCP-507"] = true,
	["SCP-523"] = true,
	["SCP-524"] = true,
	["SCP-527"] = true,
	["SCP-590"] = true,
	["SCP-638"] = true,
	["M. Deeds"] = true,
	["SCP-682"] = true,
	["[Donateur] SCP-846 "] = true,
	["SCP-860-2"] = true,
	["SCP-939"] = true,
	["SCP-966"] = true,
	["[Donateur] SCP-999"] = true,
	["SCP-1048"] = true,
	["SCP-1166"] = true,
	["SCP-1370"] = true,
	["SCP-1814-LD"] = true,
	["[Donateur] SCP-1867 "] = true,
	["SCP-2040 "] = true,
	["SCP-2476-LD"] = true,
	["SCP-2493"] = true,
	["SCP-4601-LD"] = true,
	["[Donateur] Spectateur"] = true,
	["[Donateur] Anomalie T1 "] = true,
}

CH_AdvMedic.Config.MinHealthFixInjury = 75 -- When healing what's the minimum amount of health a player must have before an injury is fixed.

CH_AdvMedic.Config.BrokenLegWalkSpeed = 100 -- Changes the players walk speed when their leg is broken. Default in DarkRP is 160.
CH_AdvMedic.Config.BrokenLegRunSpeed = 120 -- Same as above but for run speed. Default in DarkRP is 240.

CH_AdvMedic.Config.InternalBleedingInterval = 10 -- Interval between bleedings taking damage from the player slowly.
CH_AdvMedic.Config.DamageFromBleedingMin = 3 -- Minimum amount of damage taken every time the player bleeds from injury.
CH_AdvMedic.Config.DamageFromBleedingMax = 7 -- Maximum amount of damage taken every time the player bleeds from injury.
CH_AdvMedic.Config.EnableBleedingHurtSounds = false -- Should the "im hurt" sounds be enabled when a person is bleeding from injury.

CH_AdvMedic.Config.DisallowedBrokenArmWeapons = { -- List of weapons that cannot be equipped with a broken arm!
	["m9k_jackhammer"] = true,
	["m9k_usas"] = true,
	["m9k_striker12"] = true,
	["m9k_aw50"] = true,
	["m9k_barret_m82"] = true,
	["m9k_m98b"] = true,
	["m9k_svu"] = true,
	["m9k_sl8"] = true,
	["m9k_intervention"] = true,
	["m9k_m24"] = true,
	["m9k_psg1"] = true,
	["m9k_remington7615p"] = true,
	["m9k_dragunov"] = true,
	["m9k_svt40"] = true,
	["m9k_honeybadger"] = true,
	["m9k_smgp90"] = true,
	["m9k_mp7"] = true,
	["m9k_thompson"] = true,
	["m9k_kac_pdw"] = true,
	["m9k_vector"] = true,
	["m9k_magpulpdr"] = true,
	["m9k_ares_shrike"] = true,
	["m9k_fg42"] = true,
	["m9k_minigun"] = true,
	["m9k_m1918bar"] = true,
	["m9k_m249lmg"] = true,
	["m9k_m60"] = true,
	["m9k_pkm"] = true,
	["arccw_g3a3"] = true,
	["arccw_m1014"] = true,
	["arccw_m60"] = true,
	["arccw_m107"] = true,
	["arccw_famas"] = true,
	["arccw_m14"] = true,
	["arccw_deagle50"] = true,
	["arccw_contender"] = true,
	["arccw_model627"] = true,
	["arccw_shorty"] = true,
	["arccw_ragingbull"] = true,
	["arccw_g36c"] = true,
	["arccw_awm"] = true,
	["arccw_awm_obrez"] = true,
	["arccw_welrod"] = true,
	["arccw_m9"] = true,
	["arccw_bizon"] = true,
	["arccw_mp7"] = true,
	["arccw_galil556"] = true,
	["arccw_galil762"] = true,
	["arccw_minimi"] = true,
	["arccw_deagle357"] = true,
	["arccw_minigun"] = true,
	["arccw_mac11"] = true,
	["arccw_m4a1"] = true,
	["arccw_ump9"] = true,
	["arccw_ump45"] = true,
	["arccw_tmp"] = true,
	["arccw_fiveseven"] = true,
	["arccw_aug"] = true,
	["arccw_augpara"] = true,
	["arccw_db"] = true,
	["arccw_db_sawnoff"] = true,
	["arccw_p90"] = true,
	["arccw_makarov"] = true,
	["arccw_g18"] = true,
	["arccw_pradit1911"] = true,
	["arccw_scout"] = true,
	["arccw_scout_obrez"] = true,
	["arccw_winchester1873"] = true,
	["arccw_maresleg"] = true,
	["arccw_sg552"] = true,
	["arccw_sg550"] = true,
	["arccw_rpg7"] = true,
	["arccw_vector"] = true,
	["arccw_p228"] = true,
	["arccw_usp"] = true,
	["arccw_uspmatch"] = true,
	["arccw_mp5"] = true,
	["arccw_ruger"] = true,
	["arccw_ak47"] = true,
	["arccw_vepr"] = true,
	["arccw_saiga"] = true,
	["arccw_tommygun"] = true,
	["arccw_ww1_smg0818"] = true,
	["arccw_tfre_piders_deagle50"] = true,
	["arccw_eq_mapaps"] = true,
	["arccw_g36mw19"] = true,
	["arccw_midnightwolf_acr"] = true,
	["midnights_gso_xm8"] = true,
	["arccw_go_mac10"] = true,
	["arccw_go_mp5"] = true,
	["arccw_go_mp7"] = true,
	["arccw_go_mp9"] = true,
	["arccw_go_p90"] = true,
	["arccw_go_bizon"] = true,
	["arccw_go_ump"] = true,
	["arccw_go_ace"] = true,
	["arccw_go_ak47"] = true,
	["arccw_go_ar15"] = true,
	["arccw_go_aug"] = true,
	["arccw_go_awp"] = true,
	["arccw_go_fnfal"] = true,
	["arccw_go_famas"] = true,
	["arccw_go_g3"] = true,
	["arccw_go_galil_ar"] = true,
	["arccw_go_m16a2"] = true,
	["arccw_go_m4"] = true,
	["arccw_go_scar"] = true,
	["arccw_go_sg556"] = true,
	["arccw_go_ssg08"] = true,
	["arccw_go_cz75"] = true,
	["arccw_go_deagle"] = true,
	["arccw_go_fiveseven"] = true,
	["arccw_go_glock"] = true,
	["arccw_go_m9"] = true,
	["arccw_go_r8"] = true,
	["arccw_go_p2000"] = true,
	["arccw_go_p250"] = true,
	["arccw_go_tec9"] = true,
	["arccw_go_usp"] = true,
	["arccw_go_m1014"] = true,
	["arccw_go_m249para"] = true,
	["arccw_go_mag7"] = true,
	["arccw_go_870"] = true,
	["arccw_go_negev"] = true,
	["arccw_go_nova"] = true,
	["arccw_go_taser"] = true,
	["arccw_go_nade_incendiary"] = true,
	["arccw_go_shield"] = true,
	["arccw_go_melee_knife"] = true,
	["arccw_go_nade_frag"] = true,
	["arccw_go_nade_flash"] = true,
	["arccw_go_nade_smoke"] = true,
	["arccw_go_nade_molotov"] = true,
	["arccw_go_nade_knife"] = true,
	["arccw_slog_altor"] = true,
	["arccw_fml_blast_fc5_arc"] = true,
	["arccw_krissvector"] = true,
	["arccw_degle50"] = true,
	["arccw_mifl_mds9"] = true,
	["arccw_fml_scarsd"] = true,
	["arccw_fes_m2"] = true,
	["arccw_fml_volk_pkp"] = true,
	["arccw_dmi_454casull_mag"] = true,
	["arc9_base"] = true,
	["arc9_base_nade"] = true,
	["arc9_eft_9a91"] = true,
	["arc9_eft_aa12"] = true,
	["arc9_eft_adar15"] = true,
	["arc9_eft_ai_axmc"] = true,
	["arc9_eft_ak101"] = true,
	["arc9_eft_ak102"] = true,
	["arc9_eft_ak103"] = true,
	["arc9_eft_ak104"] = true,
	["arc9_eft_ak105"] = true,
	["arc9_eft_ak12"] = true,
	["arc9_eft_ak50"] = true,
	["arc9_eft_ak74"] = true,
	["arc9_eft_ak74m"] = true,
	["arc9_eft_akm"] = true,
	["arc9_eft_akms"] = true,
	["arc9_eft_aks74"] = true,
	["arc9_eft_aks74u"] = true,
	["arc9_eft_apb"] = true,
	["arc9_eft_aps"] = true,
	["arc9_eft_ash12"] = true,
	["arc9_eft_asval"] = true,
	["arc9_eft_aug"] = true,
	["arc9_eft_auga1"] = true,
	["arc9_eft_avt"] = true,
	["arc9_eft_base"] = true,
	["arc9_eft_cr200ds"] = true,
	["arc9_eft_cr50ds"] = true,
	["arc9_eft_deagle_l5"] = true,
	["arc9_eft_deagle_l6"] = true,
	["arc9_eft_deagle_xix"] = true,
	["arc9_eft_dvl10"] = true,
	["arc9_eft_f1"] = true,
	["arc9_eft_f1_rd"] = true,
	["arc9_eft_fn40gl"] = true,
	["arc9_eft_fn57"] = true,
	["arc9_eft_fn_p90"] = true,
	["arc9_eft_g28"] = true,
	["arc9_eft_g36"] = true,
	["arc9_eft_glock17"] = true,
	["arc9_eft_glock18c"] = true,
	["arc9_eft_glock19x"] = true,
	["arc9_eft_grenade_base"] = true,
	["arc9_eft_hk416"] = true,
	["arc9_eft_kedr"] = true,
	["arc9_eft_ks23"] = true,
	["arc9_eft_m18"] = true,
	["arc9_eft_m18y"] = true,
	["arc9_eft_m1911"] = true,
	["arc9_eft_m1a"] = true,
	["arc9_eft_m32a1"] = true,
	["arc9_eft_m3super90"] = true,
	["arc9_eft_m45"] = true,
	["arc9_eft_m4a1"] = true,
	["arc9_eft_m590"] = true,
	["arc9_eft_m60e4"] = true,
	["arc9_eft_m60e6"] = true,
	["arc9_eft_m67"] = true,
	["arc9_eft_m700"] = true,
	["arc9_eft_m7290"] = true,
	["arc9_eft_m870"] = true,
	["arc9_eft_m9a3"] = true,
	["arc9_eft_mcx"] = true,
	["arc9_eft_mdr"] = true,
	["arc9_eft_mdr556"] = true,
	["arc9_eft_mk18_mjolnir"] = true,
	["arc9_eft_mk47_mutant"] = true,
	["arc9_eft_mosin_infantry"] = true,
	["arc9_eft_mosin_sniper"] = true,
	["arc9_eft_mp18"] = true,
	["arc9_eft_mp443"] = true,
	["arc9_eft_mp5"] = true,
	["arc9_eft_mp5k"] = true,
	["arc9_eft_mp7a1"] = true,
	["arc9_eft_mp7a2"] = true,
	["arc9_eft_mp9"] = true,
	["arc9_eft_mp9n"] = true,
	["arc9_eft_mpx"] = true,
	["arc9_eft_mr133"] = true,
	["arc9_eft_mr153"] = true,
	["arc9_eft_mr155"] = true,
	["arc9_eft_mr43"] = true,
	["arc9_eft_mr43_sawedoff"] = true,
	["arc9_eft_mts255"] = true,
	["arc9_eft_p226r"] = true,
	["arc9_eft_pb"] = true,
	["arc9_eft_pkm"] = true,
	["arc9_eft_pkp"] = true,
	["arc9_eft_pl15"] = true,
	["arc9_eft_pm"] = true,
	["arc9_eft_pp1901"] = true,
	["arc9_eft_ppsh41"] = true,
	["arc9_eft_rd704"] = true,
	["arc9_eft_rdg2b"] = true,
	["arc9_eft_rfb"] = true,
	["arc9_eft_rgd5"] = true,
	["arc9_eft_rgn"] = true,
	["arc9_eft_rgo"] = true,
	["arc9_eft_rpd"] = true,
	["arc9_eft_rpk16"] = true,
	["arc9_eft_rsass"] = true,
	["arc9_eft_rsh12"] = true,
	["arc9_eft_rshg2"] = true,
	["arc9_eft_sa58"] = true,
	["arc9_eft_sag_ak545"] = true,
	["arc9_eft_sag_ak545short"] = true,
	["arc9_eft_saiga12fa"] = true,
	["arc9_eft_saiga12k"] = true,
	["arc9_eft_saiga9"] = true,
	["arc9_eft_sako_trg"] = true,
	["arc9_eft_scarh"] = true,
	["arc9_eft_scarl"] = true,
	["arc9_eft_scarx17"] = true,
	["arc9_eft_sks"] = true,
	["arc9_eft_spear"] = true,
	["arc9_eft_sr1mp"] = true,
	["arc9_eft_sr25"] = true,
	["arc9_eft_sr2m"] = true,
	["arc9_eft_sr3"] = true,
	["arc9_eft_stm9"] = true,
	["arc9_eft_sv98"] = true,
	["arc9_eft_svds"] = true,
	["arc9_eft_svt"] = true,
	["arc9_eft_t5000"] = true,
	["arc9_eft_tkpd"] = true,
	["arc9_eft_toz106"] = true,
	["arc9_eft_tt33"] = true,
	["arc9_eft_tx15"] = true,
	["arc9_eft_ump"] = true,
	["arc9_eft_usp"] = true,
	["arc9_eft_uzi"] = true,
	["arc9_eft_uzi_pro"] = true,
	["arc9_eft_v40"] = true,
	["arc9_eft_vector45"] = true,
	["arc9_eft_vector9"] = true,
	["arc9_eft_velociraptor"] = true,
	["arc9_eft_vog17"] = true,
	["arc9_eft_vog25"] = true,
	["arc9_eft_vpo101"] = true,
	["arc9_eft_vpo136"] = true,
	["arc9_eft_vpo209"] = true,
	["arc9_eft_vpo215"] = true,
	["arc9_eft_vsk94"] = true,
	["arc9_eft_vss"] = true,
	["arc9_eft_zarya"] = true,
	["weapon_hl2axe"] = true,
	["weapon_hl2bottle"] = true,
	["weapon_hl2brokenbottle"] = true,
	["weapon_hl2hook"] = true,
	["weapon_hl2pan"] = true,
	["weapon_hl2pickaxe"] = true,
	["weapon_hl2pipe"] = true,
	["weapon_hl2pot"] = true,
	["weapon_hl2shovel"] = true,
}

-- Alternative Gender Models
-- Moans default to male. Only models listed here (or paths containing "female") use female moans.
-- Sourced from darkrpmodification jobs.lua female playermodels + stock GMod humans.
CH_AdvMedic.Config.AlternativeMaleModels = {} -- unused: male is the default

CH_AdvMedic.Config.AlternativeFemaleModels = {
	-- Stock GMod
	["models/humans/female_gestures.mdl"] = true,
	["models/humans/female_postures.mdl"] = true,
	["models/humans/female_shared.mdl"] = true,
	["models/humans/female_ss.mdl"] = true,
	-- LockDown jobs.lua
	["models/player/fyk/jillbsaa.mdl"] = true,
	["models/player/fyk/jillarmy.mdl"] = true,
	["models/player/bobert/aoharley.mdl"] = true,
	["models/player/scifi_zoey.mdl"] = true,
	["models/skullhound/citizens/female_01.mdl"] = true,
	["models/skullhound/citizens/female_02.mdl"] = true,
	["models/skullhound/citizens/female_03.mdl"] = true,
	["models/skullhound/citizens/female_04.mdl"] = true,
	["models/skullhound/citizens/female_05.mdl"] = true,
	["models/skullhound/citizens/female_06.mdl"] = true,
}

--[[
	XP SUPPORT
--]]
CH_AdvMedic.Config.HealPlayerXP = 0 -- Amount of XP given when healing a player.
CH_AdvMedic.Config.RevivePlayerXP = 0 -- Amount of XP given when reviving a player.
CH_AdvMedic.Config.RevivePlayerLifeAlertXP = 0 -- Amount of XP given when reviving a player with a life alert.

