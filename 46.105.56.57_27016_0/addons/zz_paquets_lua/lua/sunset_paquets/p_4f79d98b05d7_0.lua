-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_4f79d98b05d7.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/cl_tfa_vgui.lua",[=[
local DLIB_IS_PRESENT = DLib ~= nil

local function AddColorMixer(panel, label, cvar_r, cvar_g, cvar_b, cvar_a)
	local colorMixer = vgui.Create(DLIB_IS_PRESENT and "DLibColorMixer" or "DColorMixer")

	if DLIB_IS_PRESENT and colorMixer.EnableTallLayout then
		colorMixer:EnableTallLayout()
	end

	if label then
		if colorMixer.SetLabel then
			colorMixer:SetLabel(label)
		else
			panel:Help(label)
		end
	end

	colorMixer:SetConVarR(cvar_r)
	colorMixer:SetConVarG(cvar_g)
	colorMixer:SetConVarB(cvar_b)
	if cvar_a then
		colorMixer:SetConVarA(cvar_a)
	else
		colorMixer:SetAlphaBar(false)
	end

	panel:AddItem(colorMixer)

	return colorMixer
end
TFA.AddColorMixer = AddColorMixer

local function AddFoldedColorMixer(panel, label, cvar_r, cvar_g, cvar_b, cvar_a)
	local form = vgui.Create("DForm", panel)
	form:SetName(label)
	panel:AddItem(form)

	return AddColorMixer(form, "", cvar_r, cvar_g, cvar_b, cvar_a), form
end
TFA.AddFoldedColorMixer = AddFoldedColorMixer

local function tfaOptionServer(panel)
	--Here are whatever default categories you want.
	local tfaOptionSV = {
		Options = {},
		CVars = {},
		MenuButton = "1",
		Folder = "tfa_base_server"
	}

	tfaOptionSV.Options["#preset.default"] = {
		sv_tfa_ironsights_enabled = "1",
		sv_tfa_sprint_enabled = "1",
		sv_tfa_weapon_strip = "0",
		sv_tfa_allow_dryfire = "1",
		sv_tfa_damage_multiplier = "1",
		sv_tfa_damage_multiplier_npc = "1",
		sv_tfa_damage_mult_min = "0.95",
		sv_tfa_damage_mult_max = "1.05",
		sv_tfa_default_clip = "-1",
		sv_tfa_arrow_lifetime = "30",
		sv_tfa_force_multiplier = "1",
		sv_tfa_bullet_penetration_power_mul = "1",
		sv_tfa_dynamicaccuracy = "1",
		sv_tfa_range_modifier = "0.5",
		sv_tfa_spread_multiplier = "1",
		sv_tfa_bullet_penetration = "1",
		sv_tfa_bullet_ricochet = "0",
		sv_tfa_bullet_doordestruction = "1",
		sv_tfa_melee_doordestruction = "1",
		sv_tfa_bullet_randomseed = "0",
		sv_tfa_reloads_legacy = "0",
		sv_tfa_fixed_crosshair = "0",
		sv_tfa_crosshair_showplayer = "1",
		sv_tfa_crosshair_showplayerteam = engine.ActiveGamemode() == "terrortown" and "0" or "1",
		sv_tfa_reloads_enabled = "1",
		sv_tfa_cmenu = "1",
		sv_tfa_penetration_hardlimit = "100",
		sv_tfa_jamming = "1",
		sv_tfa_jamming_mult = "1",
		sv_tfa_jamming_factor = "1",
		sv_tfa_jamming_factor_inc = "1",
		sv_tfa_door_respawn = "-1",
		sv_tfa_attachments_enabled = "1",
		sv_tfa_npc_randomize_atts = "1",
		sv_tfa_fov_sprintmod = "1",
		sv_tfa_recoil_multiplier = "1",
		sv_tfa_knockback_multiplier = "1",
		sv_tfa_first_draw_anim_enabled = "1",
	}

	tfaOptionSV.CVars = table.GetKeys(tfaOptionSV.Options["#preset.default"])

	panel:AddControl("ComboBox", tfaOptionSV)

	--These are the panel controls.  Adding these means that you don't have to go into the console.
	TFA.CheckBoxNet(panel, "#tfa.svsettings.dryfire", "sv_tfa_allow_dryfire")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.dynaccuracy", "sv_tfa_dynamicaccuracy")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.stripempty", "sv_tfa_weapon_strip")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.ironsight", "sv_tfa_ironsights_enabled")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.sprint", "sv_tfa_sprint_enabled")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.attachments", "sv_tfa_attachments_enabled")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.randomizenpcatts", "sv_tfa_npc_randomize_atts")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.cmenu", "sv_tfa_cmenu")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.penetration", "sv_tfa_bullet_penetration")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.ricochet", "sv_tfa_bullet_ricochet")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.doorbust", "sv_tfa_bullet_doordestruction")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.doorbash", "sv_tfa_melee_doordestruction")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.reloads", "sv_tfa_reloads_enabled")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.jamming", "sv_tfa_jamming")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.nearlyempty", "sv_tfa_nearlyempty")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.legacyreloads", "sv_tfa_reloads_legacy")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.firstdrawanim", "sv_tfa_first_draw_anim_enabled")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.fixedcrosshair", "sv_tfa_fixed_crosshair")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.crosshairshowplayer", "sv_tfa_crosshair_showplayer")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.crosshairshowplayerteam", "sv_tfa_crosshair_showplayerteam")
	TFA.CheckBoxNet(panel, "#tfa.svsettings.fov.sprintmod", "sv_tfa_fov_sprintmod")

	TFA.CheckBoxNet(panel, "#tfa.svsettings.randomseed", "sv_tfa_bullet_randomseed")
	panel:Help("#tfa.svsettings.randomseed_tip")

	TFA.NumSliderNet(panel, "#tfa.svsettings.damagemult", "sv_tfa_damage_multiplier", 0, 10, 2)
	TFA.NumSliderNet(panel, "#tfa.svsettings.damagemultnpc", "sv_tfa_damage_multiplier_npc", 0, 10, 2)
	TFA.NumSliderNet(panel, "#tfa.svsettings.damagemultrand_min", "sv_tfa_damage_mult_min", 0, 10, 2)
	TFA.NumSliderNet(panel, "#tfa.svsettings.damagemultrand_max", "sv_tfa_damage_mult_max", 0, 10, 2)
	panel:Help("#tfa.svsettings.damagemultrand_tip")

	TFA.NumSliderNet(panel, "#tfa.svsettings.doorrespawntime", "sv_tfa_door_respawn", -1, 120, 0)

	TFA.NumSliderNet(panel, "#tfa.svsettings.jamchance", "sv_tfa_jamming_mult", 0.01, 10, 2)
	TFA.NumSliderNet(panel, "#tfa.svsettings.jamfactormult", "sv_tfa_jamming_factor", 0.01, 10, 2)
	TFA.NumSliderNet(panel, "#tfa.svsettings.jamfactorinc", "sv_tfa_jamming_factor_inc", 0.01, 10, 2)

	TFA.NumSliderNet(panel, "#tfa.svsettings.forcemult", "sv_tfa_force_multiplier", 0, 10, 2)
	TFA.NumSliderNet(panel, "#tfa.svsettings.penpowermul", "sv_tfa_bullet_penetration_power_mul", 0, 40, 2)
	TFA.NumSliderNet(panel, "#tfa.svsettings.spreadmult", "sv_tfa_spread_multiplier", 0, 10, 2)
	TFA.NumSliderNet(panel, "#tfa.svsettings.penetrationlimit", "sv_tfa_penetration_hardlimit", 0, 200)
	TFA.NumSliderNet(panel, "#tfa.svsettings.defaultclip", "sv_tfa_default_clip", -1, 10, 0)
	TFA.NumSliderNet(panel, "#tfa.svsettings.rangemod", "sv_tfa_range_modifier", 0, 1, 3)
	TFA.NumSliderNet(panel, "#tfa.svsettings.recoilmult", "sv_tfa_recoil_multiplier", 0, 10, 2)
	TFA.NumSliderNet(panel, "#tfa.svsettings.knockbackmult", "sv_tfa_knockback_multiplier", 0, 10, 2)
end

local function tfaOptionSights(panel)
	--Here are whatever default categories you want.
	local tfaOptionCL = {
		Options = {},
		CVars = {},
		MenuButton = "1",
		Folder = "tfa_base_sights"
	}

	tfaOptionCL.Options["#preset.default"] = {
		cl_tfa_3dscope_overlay = "1",
		cl_tfa_3dscope_quality = "0",
		cl_tfa_fx_rtscopeblur_passes = "3",
		cl_tfa_fx_rtscopeblur_intensity = "4",
		cl_tfa_fx_rtscopeblur_mode = "1",
		cl_tfa_scope_sensitivity_3d = "2",
		cl_tfa_scope_sensitivity_autoscale = "1",
		cl_tfa_scope_sensitivity = "100",
		cl_tfa_ironsights_toggle = "0",
		cl_tfa_ironsights_resight = "1",
		cl_tfa_ironsights_responsive = "0",
		cl_tfa_ironsights_responsive_timer = "0.175",
	}

	tfaOptionCL.CVars = table.GetKeys(tfaOptionCL.Options["#preset.default"])

	panel:AddControl("ComboBox", tfaOptionCL)

	panel:CheckBox("#tfa.sightsettings.3dscopeshadows", "cl_tfa_3dscope_overlay")

	local tfaOption3DSM = {
		Options = {},
		CVars = {},
		Label = "#tfa.sightsettings.3dsm",
		MenuButton = "0",
		Folder = "TFA 3D Scope Sens."
	}

	tfaOption3DSM.Options["#tfa.sightsettings.3dsm.nc"] = {
		cl_tfa_scope_sensitivity_3d = "0"
	}

	tfaOption3DSM.Options["#tfa.sightsettings.3dsm.sc"] = {
		cl_tfa_scope_sensitivity_3d = "1"
	}

	tfaOption3DSM.Options["#tfa.sightsettings.3dsm.3d"] = {
		cl_tfa_scope_sensitivity_3d = "2"
	}

	tfaOption3DSM.Options["#tfa.sightsettings.3dsm.rt"] = {
		cl_tfa_scope_sensitivity_3d = "3"
	}

	tfaOption3DSM.CVars = table.GetKeys(tfaOption3DSM.Options["#tfa.sightsettings.3dsm.3d"])
	panel:AddControl("ComboBox", tfaOption3DSM)

	local tfaOption3DSQ = {
		Options = {},
		CVars = {},
		Label = "#tfa.sightsettings.3dsq",
		MenuButton = "0",
		Folder = "TFA 3D Scope Sens."
	}

	tfaOption3DSQ.Options["#tfa.sightsettings.3dsq.ul"] = {
		cl_tfa_3dscope_quality = "0"
	}

	tfaOption3DSQ.Options["#tfa.sightsettings.3dsq.hq"] = {
		cl_tfa_3dscope_quality = "1"
	}

	tfaOption3DSQ.Options["#tfa.sightsettings.3dsq.mq"] = {
		cl_tfa_3dscope_quality = "2"
	}

	tfaOption3DSQ.Options["#tfa.sightsettings.3dsq.lq"] = {
		cl_tfa_3dscope_quality = "3"
	}

	tfaOption3DSQ.CVars = table.GetKeys(tfaOption3DSQ.Options["#tfa.sightsettings.3dsq.ul"])
	panel:AddControl("ComboBox", tfaOption3DSQ)

	local tfaOption3DSB = {
		Options = {},
		CVars = {},
		Label = "#tfa.sightsettings.3dsb",
		MenuButton = "0",
		Folder = "TFA 3D Scope Blur."
	}

	tfaOption3DSB.Options["#tfa.sightsettings.3dsb.nb"] = {
		cl_tfa_fx_rtscopeblur_mode = "0"
	}

	tfaOption3DSB.Options["#tfa.sightsettings.3dsb.sb"] = {
		cl_tfa_fx_rtscopeblur_mode = "1"
	}

	tfaOption3DSB.Options["#tfa.sightsettings.3dsb.bb"] = {
		cl_tfa_fx_rtscopeblur_mode = "2"
	}

	tfaOption3DSB.CVars = table.GetKeys(tfaOption3DSB.Options["#tfa.sightsettings.3dsb.bb"])
	panel:AddControl("ComboBox", tfaOption3DSB)

	panel:NumSlider("#tfa.sightsettings.rtbgblurpasses", "cl_tfa_fx_rtscopeblur_passes", 1, 5, 0)
	panel:NumSlider("#tfa.sightsettings.rtbgblurintensity", "cl_tfa_fx_rtscopeblur_intensity", 0.01, 10, 2)
	panel:CheckBox("#tfa.sightsettings.adstoggle", "cl_tfa_ironsights_toggle")
	panel:CheckBox("#tfa.sightsettings.adsresight", "cl_tfa_ironsights_resight")
	panel:CheckBox("#tfa.sightsettings.responsive", "cl_tfa_ironsights_responsive")
	panel:NumSlider("#tfa.sightsettings.responsive_timer", "cl_tfa_ironsights_responsive_timer", 0.01, 2, 3)
	panel:CheckBox("#tfa.sightsettings.scopesensscale", "cl_tfa_scope_sensitivity_autoscale")
	panel:NumSlider("#tfa.sightsettings.scopesenspct", "cl_tfa_scope_sensitivity", 0.01, 100, 2)
end

local function tfaOptionVM(panel)
	--Here are whatever default categories you want.
	local tfaOptionCL = {
		Options = {},
		CVars = {},
		MenuButton = "1",
		Folder = "tfa_base_viewmodel"
	}

	tfaOptionCL.Options["#preset.default"] = {
		cl_tfa_viewbob_animated = "0",
		cl_tfa_viewbob_intensity = "1",
		cl_tfa_gunbob_intensity = "1",
		cl_tfa_gunbob_custom = "1",
		cl_tfa_gunbob_invertsway = "0",
		cl_tfa_viewmodel_offset_x = "0",
		cl_tfa_viewmodel_offset_y = "0",
		cl_tfa_viewmodel_offset_z = "0",
		cl_tfa_viewmodel_offset_fov = "0",
		cl_tfa_viewmodel_multiplier_fov = "1",
		cl_tfa_viewmodel_flip = "0",
		cl_tfa_viewmodel_centered = "0",
		cl_tfa_viewmodel_nearwall = "1",
		cl_tfa_laser_trails = "1"
	}

	tfaOptionCL.CVars = table.GetKeys(tfaOptionCL.Options["#preset.default"])
	panel:AddControl("ComboBox", tfaOptionCL)

	panel:CheckBox("#tfa.vmsettings.viewbobanim", "cl_tfa_viewbob_animated")
	panel:NumSlider("#tfa.vmsettings.viewbobmult", "cl_tfa_viewbob_intensity", 0, 2, 2)
	panel:CheckBox("#tfa.vmsettings.gunbobcustom", "cl_tfa_gunbob_custom")
	panel:CheckBox("#tfa.vmsettings.gunswayinvert", "cl_tfa_gunbob_invertsway")
	panel:NumSlider("#tfa.vmsettings.gunbobmult", "cl_tfa_gunbob_intensity", 0, 2, 2)

	panel:NumSlider("#tfa.vmsettings.offset.x", "cl_tfa_viewmodel_offset_x", -2, 2, 2)
	panel:NumSlider("#tfa.vmsettings.offset.y", "cl_tfa_viewmodel_offset_y", -2, 2, 2)
	panel:NumSlider("#tfa.vmsettings.offset.z", "cl_tfa_viewmodel_offset_z", -2, 2, 2)
	panel:NumSlider("#tfa.vmsettings.offset.fov", "cl_tfa_viewmodel_offset_fov", -5, 5, 2)
	panel:NumSlider("#tfa.vmsettings.fovmult", "cl_tfa_viewmodel_multiplier_fov", 0.75, 2, 2)

	panel:CheckBox("#tfa.vmsettings.centered", "cl_tfa_viewmodel_centered")
	panel:CheckBox("#tfa.vmsettings.flip", "cl_tfa_viewmodel_flip")

	panel:CheckBox("#tfa.vmsettings.laserdottrail", "cl_tfa_laser_trails")
	panel:CheckBox("#tfa.vmsettings.nearwall", "cl_tfa_viewmodel_nearwall")
end

local function tfaOptionPerformance(panel)
	--Here are whatever default categories you want.
	local tfaOptionPerf = {
		Options = {},
		CVars = {},
		MenuButton = "1",
		Folder = "tfa_base_performance"
	}

	tfaOptionPerf.Options["#preset.default"] = {
		sv_tfa_fx_penetration_decal = "1",
		cl_tfa_fx_impact_enabled = "1",
		cl_tfa_fx_impact_ricochet_enabled = "1",
		cl_tfa_fx_impact_ricochet_sparks = "20",
		cl_tfa_fx_impact_ricochet_sparklife = "2",
		cl_tfa_fx_gasblur = "1",
		cl_tfa_fx_muzzlesmoke = "1",
		cl_tfa_fx_muzzlesmoke_limited = "1",
		cl_tfa_fx_muzzleflashsmoke = "1",
		cl_tfa_fx_ejectionlife = "15",
		cl_tfa_legacy_shells = "0",
		cl_tfa_fx_ads_dof = "0",
		cl_tfa_fx_ads_dof_hd = "0"
	}

	tfaOptionPerf.CVars = table.GetKeys(tfaOptionPerf.Options["#preset.default"])
	panel:AddControl("ComboBox", tfaOptionPerf)

	panel:Help("#tfa.settings.client")
	panel:CheckBox("#tfa.perfsettings.gasblur", "cl_tfa_fx_gasblur")
	panel:CheckBox("#tfa.perfsettings.mzsmoke", "cl_tfa_fx_muzzleflashsmoke")
	panel:CheckBox("#tfa.perfsettings.mztrail", "cl_tfa_fx_muzzlesmoke")
	panel:CheckBox("#tfa.perfsettings.mztrail.limit", "cl_tfa_fx_muzzlesmoke_limited")
	panel:CheckBox("#tfa.perfsettings.ejsmoke", "cl_tfa_fx_ejectionsmoke")
	panel:CheckBox("#tfa.perfsettings.impactfx", "cl_tfa_fx_impact_enabled")
	panel:CheckBox("#tfa.perfsettings.ricochetfx", "cl_tfa_fx_impact_ricochet_enabled")

	panel:CheckBox("#tfa.perfsettings.oldshells", "cl_tfa_legacy_shells")

	panel:CheckBox("#tfa.perfsettings.adsdof", "cl_tfa_fx_ads_dof")
	panel:CheckBox("#tfa.perfsettings.adsdof.hd", "cl_tfa_fx_ads_dof_hd")

	panel:NumSlider("#tfa.perfsettings.ejlife", "cl_tfa_fx_ejectionlife", 0, 60, 0)

	panel:NumSlider("#tfa.perfsettings.ricochetspark.amount", "cl_tfa_fx_impact_ricochet_sparks", 0, 50, 0)
	panel:AddControl("Slider", {
		Label = "Ricochet Spark Amount",
		Command = "cl_tfa_fx_impact_ricochet_sparks",
		Type = "Integer",
		Min = "0",
		Max = "50"
	})

	panel:NumSlider("#tfa.perfsettings.ricochetspark.life", "cl_tfa_fx_impact_ricochet_sparklife", 0, 5, 2)

	panel:Help("#tfa.settings.server")
	TFA.CheckBoxNet(panel, "#tfa.perfsettings.penetrationdecal", "sv_tfa_fx_penetration_decal")
end

local function tfaOptionHUD(panel)
	--Here are whatever default categories you want.
	local tfaTBLOptionHUD = {
		Options = {},
		CVars = {},
		MenuButton = "1",
		Folder = "tfa_base_hud"
	}

	tfaTBLOptionHUD.Options["#preset.default"] = {
		cl_tfa_hud_crosshair_enable_custom = "1",
		cl_tfa_hud_crosshair_color_r = "225",
		cl_tfa_hud_crosshair_color_g = "225",
		cl_tfa_hud_crosshair_color_b = "225",
		cl_tfa_hud_crosshair_color_a = "225",
		cl_tfa_hud_crosshair_color_team = "1",
		cl_tfa_hud_crosshair_color_enemy_r = "255",
		cl_tfa_hud_crosshair_color_enemy_g = "0",
		cl_tfa_hud_crosshair_color_enemy_b = "0",
		cl_tfa_hud_crosshair_color_friendly_r = "0",
		cl_tfa_hud_crosshair_color_friendly_g = "255",
		cl_tfa_hud_crosshair_color_friendly_b = "0",
		cl_tfa_hud_enabled = "1",
		cl_tfa_hud_fallback_enabled = "1",
		cl_tfa_hud_ammodata_fadein = "0.2",
		cl_tfa_hud_hangtime = "1",
		cl_tfa_hud_crosshair_length_use_pixels = "0",
		cl_tfa_hud_crosshair_length = "1",
		cl_tfa_hud_crosshair_width = "1",
		cl_tfa_hud_crosshair_gap_scale = "1",
		cl_tfa_hud_crosshair_outline_enabled = "1",
		cl_tfa_hud_crosshair_outline_width = "1",
		cl_tfa_hud_crosshair_outline_color_r = "5",
		cl_tfa_hud_crosshair_outline_color_g = "5",
		cl_tfa_hud_crosshair_outline_color_b = "5",
		cl_tfa_hud_crosshair_outline_color_a = "225",
		cl_tfa_hud_crosshair_dot = "0",
		cl_tfa_hud_crosshair_triangular = "0",
		cl_tfa_hud_crosshair_pump = "0",
		cl_tfa_hud_hitmarker_enabled = "1",
		cl_tfa_hud_hitmarker_3d_all = "0",
		cl_tfa_hud_hitmarker_3d_shotguns = "1",
		cl_tfa_hud_hitmarker_solidtime = "0.1",
		cl_tfa_hud_hitmarker_fadetime = "0.3",
		cl_tfa_hud_hitmarker_scale = "1",
		cl_tfa_hud_hitmarker_color_r = "225",
		cl_tfa_hud_hitmarker_color_g = "225",
		cl_tfa_hud_hitmarker_color_b = "225",
		cl_tfa_hud_hitmarker_color_a = "225",
		cl_tfa_hud_scale = "1",
		cl_tfa_hud_keybindhints_enabled = "1",
		cl_tfa_hud_keybindhints_solidtime = "3",
		cl_tfa_hud_keybindhints_fadeintime = "1",
		cl_tfa_hud_keybindhints_fadeouttime = "4",
		cl_tfa_hud_firemode_notify = "1",
	}

	tfaTBLOptionHUD.Options["#tfa.hudpreset.cross"] = {
		cl_tfa_hud_crosshair_enable_custom = "1",
		cl_tfa_hud_crosshair_color_r = "255",
		cl_tfa_hud_crosshair_color_g = "255",
		cl_tfa_hud_crosshair_color_b = "255",
		cl_tfa_hud_crosshair_color_a = "200",
		cl_tfa_hud_crosshair_color_team = "1",
		cl_tfa_hud_crosshair_color_enemy_r = "255",
		cl_tfa_hud_crosshair_color_enemy_g = "0",
		cl_tfa_hud_crosshair_color_enemy_b = "0",
		cl_tfa_hud_crosshair_color_friendly_r = "0",
		cl_tfa_hud_crosshair_color_friendly_g = "255",
		cl_tfa_hud_crosshair_color_friendly_b = "0",
		cl_tfa_hud_enabled = "1",
		cl_tfa_hud_fallback_enabled = "1",
		cl_tfa_hud_ammodata_fadein = "0.2",
		cl_tfa_hud_hangtime = "1",
		cl_tfa_hud_crosshair_length_use_pixels = "0",
		cl_tfa_hud_crosshair_length = "0.75",
		cl_tfa_hud_crosshair_width = "1",
		cl_tfa_hud_crosshair_gap_scale = "0",
		cl_tfa_hud_crosshair_outline_enabled = "1",
		cl_tfa_hud_crosshair_outline_width = "1",
		cl_tfa_hud_crosshair_outline_color_r = "154",
		cl_tfa_hud_crosshair_outline_color_g = "152",
		cl_tfa_hud_crosshair_outline_color_b = "175",
		cl_tfa_hud_crosshair_outline_color_a = "255",
		cl_tfa_hud_crosshair_dot = "0",
		cl_tfa_hud_crosshair_triangular = "0",
		cl_tfa_hud_crosshair_pump = "0",
		cl_tfa_hud_hitmarker_enabled = "1",
		cl_tfa_hud_hitmarker_3d_all = "0",
		cl_tfa_hud_hitmarker_3d_shotguns = "1",
		cl_tfa_hud_hitmarker_solidtime = "0.1",
		cl_tfa_hud_hitmarker_fadetime = "0.3",
		cl_tfa_hud_hitmarker_scale = "1",
		cl_tfa_hud_hitmarker_color_r = "225",
		cl_tfa_hud_hitmarker_color_g = "225",
		cl_tfa_hud_hitmarker_color_b = "225",
		cl_tfa_hud_hitmarker_color_a = "225",
		cl_tfa_hud_scale = "1",
		cl_tfa_hud_keybindhints_enabled = "1",
		cl_tfa_hud_keybindhints_solidtime = "3",
		cl_tfa_hud_keybindhints_fadeintime = "1",
		cl_tfa_hud_keybindhints_fadeouttime = "4",
		cl_tfa_hud_firemode_notify = "1",
	}

	tfaTBLOptionHUD.Options["#tfa.hudpreset.dot"] = {
		cl_tfa_hud_crosshair_enable_custom = "1",
		cl_tfa_hud_crosshair_color_r = "72",
		cl_tfa_hud_crosshair_color_g = "72",
		cl_tfa_hud_crosshair_color_b = "72",
		cl_tfa_hud_crosshair_color_a = "85",
		cl_tfa_hud_crosshair_color_team = "1",
		cl_tfa_hud_crosshair_color_enemy_r = "255",
		cl_tfa_hud_crosshair_color_enemy_g = "0",
		cl_tfa_hud_crosshair_color_enemy_b = "0",
		cl_tfa_hud_crosshair_color_friendly_r = "0",
		cl_tfa_hud_crosshair_color_friendly_g = "255",
		cl_tfa_hud_crosshair_color_friendly_b = "0",
		cl_tfa_hud_enabled = "1",
		cl_tfa_hud_fallback_enabled = "1",
		cl_tfa_hud_ammodata_fadein = "0.1",
		cl_tfa_hud_hangtime = "0.5",
		cl_tfa_hud_crosshair_length_use_pixels = "0",
		cl_tfa_hud_crosshair_length = "0",
		cl_tfa_hud_crosshair_width = "1",
		cl_tfa_hud_crosshair_gap_scale = "0",
		cl_tfa_hud_crosshair_outline_enabled = "1",
		cl_tfa_hud_crosshair_outline_width = "1",
		cl_tfa_hud_crosshair_outline_color_r = "225",
		cl_tfa_hud_crosshair_outline_color_g = "225",
		cl_tfa_hud_crosshair_outline_color_b = "225",
		cl_tfa_hud_crosshair_outline_color_a = "85",
		cl_tfa_hud_crosshair_dot = "0",
		cl_tfa_hud_crosshair_triangular = "0",
		cl_tfa_hud_crosshair_pump = "0",
		cl_tfa_hud_hitmarker_enabled = "0",
		cl_tfa_hud_hitmarker_3d_all = "0",
		cl_tfa_hud_hitmarker_3d_shotguns = "0",
		cl_tfa_hud_hitmarker_solidtime = "0.1",
		cl_tfa_hud_hitmarker_fadetime = "0.3",
		cl_tfa_hud_hitmarker_scale = "1",
		cl_tfa_hud_hitmarker_color_r = "225",
		cl_tfa_hud_hitmarker_color_g = "225",
		cl_tfa_hud_hitmarker_color_b = "225",
		cl_tfa_hud_hitmarker_color_a = "225",
		cl_tfa_hud_scale = "1",
		cl_tfa_hud_keybindhints_enabled = "1",
		cl_tfa_hud_keybindhints_solidtime = "3",
		cl_tfa_hud_keybindhints_fadeintime = "1",
		cl_tfa_hud_keybindhints_fadeouttime = "4",
		cl_tfa_hud_firemode_notify = "1",
	}

	tfaTBLOptionHUD.Options["#tfa.hudpreset.rockstar"] = {
		cl_tfa_hud_crosshair_enable_custom = "1",
		cl_tfa_hud_crosshair_color_r = "225",
		cl_tfa_hud_crosshair_color_g = "225",
		cl_tfa_hud_crosshair_color_b = "225",
		cl_tfa_hud_crosshair_color_a = "85",
		cl_tfa_hud_crosshair_color_team = "1",
		cl_tfa_hud_crosshair_color_enemy_r = "255",
		cl_tfa_hud_crosshair_color_enemy_g = "0",
		cl_tfa_hud_crosshair_color_enemy_b = "0",
		cl_tfa_hud_crosshair_color_friendly_r = "0",
		cl_tfa_hud_crosshair_color_friendly_g = "255",
		cl_tfa_hud_crosshair_color_friendly_b = "0",
		cl_tfa_hud_enabled = "1",
		cl_tfa_hud_fallback_enabled = "1",
		cl_tfa_hud_ammodata_fadein = "0.1",
		cl_tfa_hud_hangtime = "0.5",
		cl_tfa_hud_crosshair_length_use_pixels = "0",
		cl_tfa_hud_crosshair_length = "0",
		cl_tfa_hud_crosshair_width = "2",
		cl_tfa_hud_crosshair_gap_scale = "0",
		cl_tfa_hud_crosshair_outline_enabled = "1",
		cl_tfa_hud_crosshair_outline_width = "1",
		cl_tfa_hud_crosshair_outline_color_r = "30",
		cl_tfa_hud_crosshair_outline_color_g = "30",
		cl_tfa_hud_crosshair_outline_color_b = "30",
		cl_tfa_hud_crosshair_outline_color_a = "85",
		cl_tfa_hud_crosshair_dot = "0",
		cl_tfa_hud_crosshair_triangular = "0",
		cl_tfa_hud_crosshair_pump = "0",
		cl_tfa_hud_hitmarker_enabled = "1",
		cl_tfa_hud_hitmarker_3d_all = "0",
		cl_tfa_hud_hitmarker_3d_shotguns = "0",
		cl_tfa_hud_hitmarker_solidtime = "0.1",
		cl_tfa_hud_hitmarker_fadetime = "0.3",
		cl_tfa_hud_hitmarker_scale = "1",
		cl_tfa_hud_hitmarker_color_r = "225",
		cl_tfa_hud_hitmarker_color_g = "225",
		cl_tfa_hud_hitmarker_color_b = "225",
		cl_tfa_hud_hitmarker_color_a = "8",
		cl_tfa_hud_scale = "1",
		cl_tfa_hud_keybindhints_enabled = "1",
		cl_tfa_hud_keybindhints_solidtime = "3",
		cl_tfa_hud_keybindhints_fadeintime = "1",
		cl_tfa_hud_keybindhints_fadeouttime = "4",
		cl_tfa_hud_firemode_notify = "1",
	}

	tfaTBLOptionHUD.Options["#tfa.hudpreset.hl2"] = {
		cl_tfa_hud_crosshair_enable_custom = "0",
		cl_tfa_hud_crosshair_color_r = "255",
		cl_tfa_hud_crosshair_color_g = "255",
		cl_tfa_hud_crosshair_color_b = "255",
		cl_tfa_hud_crosshair_color_a = "225",
		cl_tfa_hud_crosshair_color_team = "0",
		cl_tfa_hud_crosshair_color_enemy_r = "255",
		cl_tfa_hud_crosshair_color_enemy_g = "0",
		cl_tfa_hud_crosshair_color_enemy_b = "0",
		cl_tfa_hud_crosshair_color_friendly_r = "0",
		cl_tfa_hud_crosshair_color_friendly_g = "255",
		cl_tfa_hud_crosshair_color_friendly_b = "0",
		cl_tfa_hud_enabled = "1",
		cl_tfa_hud_fallback_enabled = "1",
		cl_tfa_hud_ammodata_fadein = "0.01",
		cl_tfa_hud_hangtime = "0",
		cl_tfa_hud_crosshair_length_use_pixels = "1",
		cl_tfa_hud_crosshair_length = "0.5",
		cl_tfa_hud_crosshair_width = "1",
		cl_tfa_hud_crosshair_gap_scale = "1",
		cl_tfa_hud_crosshair_outline_enabled = "0",
		cl_tfa_hud_crosshair_outline_width = "0",
		cl_tfa_hud_crosshair_outline_color_r = "5",
		cl_tfa_hud_crosshair_outline_color_g = "5",
		cl_tfa_hud_crosshair_outline_color_b = "5",
		cl_tfa_hud_crosshair_outline_color_a = "0",
		cl_tfa_hud_crosshair_dot = "1",
		cl_tfa_hud_crosshair_triangular = "0",
		cl_tfa_hud_crosshair_pump = "0",
		cl_tfa_hud_hitmarker_enabled = "0",
		cl_tfa_hud_hitmarker_3d_all = "0",
		cl_tfa_hud_hitmarker_3d_shotguns = "0",
		cl_tfa_hud_hitmarker_solidtime = "0.1",
		cl_tfa_hud_hitmarker_fadetime = "0.3",
		cl_tfa_hud_hitmarker_scale = "1",
		cl_tfa_hud_hitmarker_color_r = "225",
		cl_tfa_hud_hitmarker_color_g = "225",
		cl_tfa_hud_hitmarker_color_b = "225",
		cl_tfa_hud_hitmarker_color_a = "225",
		cl_tfa_hud_scale = "1",
		cl_tfa_hud_keybindhints_enabled = "1",
		cl_tfa_hud_keybindhints_solidtime = "3",
		cl_tfa_hud_keybindhints_fadeintime = "1",
		cl_tfa_hud_keybindhints_fadeouttime = "4",
		cl_tfa_hud_firemode_notify = "1",
	}

	tfaTBLOptionHUD.Options["#tfa.hudpreset.hl2plus"] = {
		cl_tfa_hud_crosshair_enable_custom = "1",
		cl_tfa_hud_crosshair_color_r = "255",
		cl_tfa_hud_crosshair_color_g = "255",
		cl_tfa_hud_crosshair_color_b = "255",
		cl_tfa_hud_crosshair_color_a = "225",
		cl_tfa_hud_crosshair_color_team = "1",
		cl_tfa_hud_crosshair_color_enemy_r = "255",
		cl_tfa_hud_crosshair_color_enemy_g = "0",
		cl_tfa_hud_crosshair_color_enemy_b = "0",
		cl_tfa_hud_crosshair_color_friendly_r = "0",
		cl_tfa_hud_crosshair_color_friendly_g = "255",
		cl_tfa_hud_crosshair_color_friendly_b = "0",
		cl_tfa_hud_enabled = "1",
		cl_tfa_hud_fallback_enabled = "1",
		cl_tfa_hud_ammodata_fadein = "0.2",
		cl_tfa_hud_hangtime = "1",
		cl_tfa_hud_crosshair_length_use_pixels = "1",
		cl_tfa_hud_crosshair_length = "0.5",
		cl_tfa_hud_crosshair_width = "1",
		cl_tfa_hud_crosshair_gap_scale = "1",
		cl_tfa_hud_crosshair_outline_enabled = "0",
		cl_tfa_hud_crosshair_outline_width = "0",
		cl_tfa_hud_crosshair_outline_color_r = "5",
		cl_tfa_hud_crosshair_outline_color_g = "5",
		cl_tfa_hud_crosshair_outline_color_b = "5",
		cl_tfa_hud_crosshair_outline_color_a = "0",
		cl_tfa_hud_crosshair_dot = "1",
		cl_tfa_hud_crosshair_triangular = "0",
		cl_tfa_hud_crosshair_pump = "0",
		cl_tfa_hud_hitmarker_enabled = "1",
		cl_tfa_hud_hitmarker_3d_all = "0",
		cl_tfa_hud_hitmarker_3d_shotguns = "1",
		cl_tfa_hud_hitmarker_solidtime = "0.1",
		cl_tfa_hud_hitmarker_fadetime = "0.3",
		cl_tfa_hud_hitmarker_scale = "1",
		cl_tfa_hud_hitmarker_color_r = "225",
		cl_tfa_hud_hitmarker_color_g = "225",
		cl_tfa_hud_hitmarker_color_b = "225",
		cl_tfa_hud_hitmarker_color_a = "225",
		cl_tfa_hud_scale = "1",
		cl_tfa_hud_keybindhints_enabled = "1",
		cl_tfa_hud_keybindhints_solidtime = "3",
		cl_tfa_hud_keybindhints_fadeintime = "1",
		cl_tfa_hud_keybindhints_fadeouttime = "4",
		cl_tfa_hud_firemode_notify = "2",
	}

	tfaTBLOptionHUD.Options["#tfa.hudpreset.crysis2"] = {
		cl_tfa_hud_crosshair_enable_custom = "1",
		cl_tfa_hud_crosshair_color_r = "231",
		cl_tfa_hud_crosshair_color_g = "255",
		cl_tfa_hud_crosshair_color_b = "255",
		cl_tfa_hud_crosshair_color_a = "255",
		cl_tfa_hud_crosshair_color_team = "1",
		cl_tfa_hud_crosshair_color_enemy_r = "204",
		cl_tfa_hud_crosshair_color_enemy_g = "0",
		cl_tfa_hud_crosshair_color_enemy_b = "0",
		cl_tfa_hud_crosshair_color_friendly_r = "38",
		cl_tfa_hud_crosshair_color_friendly_g = "255",
		cl_tfa_hud_crosshair_color_friendly_b = "38",
		cl_tfa_hud_enabled = "1",
		cl_tfa_hud_fallback_enabled = "1",
		cl_tfa_hud_ammodata_fadein = "0.2",
		cl_tfa_hud_hangtime = "1",
		cl_tfa_hud_crosshair_length_use_pixels = "0",
		cl_tfa_hud_crosshair_length = "1",
		cl_tfa_hud_crosshair_width = "2",
		cl_tfa_hud_crosshair_gap_scale = "1",
		cl_tfa_hud_crosshair_outline_enabled = "0",
		cl_tfa_hud_crosshair_outline_width = "0",
		cl_tfa_hud_crosshair_outline_color_r = "0",
		cl_tfa_hud_crosshair_outline_color_g = "0",
		cl_tfa_hud_crosshair_outline_color_b = "0",
		cl_tfa_hud_crosshair_outline_color_a = "0",
		cl_tfa_hud_crosshair_dot = "0",
		cl_tfa_hud_crosshair_triangular = "1",
		cl_tfa_hud_crosshair_pump = "1",
		cl_tfa_hud_hitmarker_enabled = "1",
		cl_tfa_hud_hitmarker_3d_all = "0",
		cl_tfa_hud_hitmarker_3d_shotguns = "1",
		cl_tfa_hud_hitmarker_solidtime = "0.1",
		cl_tfa_hud_hitmarker_fadetime = "0.3",
		cl_tfa_hud_hitmarker_scale = "1.5",
		cl_tfa_hud_hitmarker_color_r = "231",
		cl_tfa_hud_hitmarker_color_g = "255",
		cl_tfa_hud_hitmarker_color_b = "255",
		cl_tfa_hud_hitmarker_color_a = "255",
		cl_tfa_hud_scale = "1",
		cl_tfa_hud_keybindhints_enabled = "1",
		cl_tfa_hud_keybindhints_solidtime = "3",
		cl_tfa_hud_keybindhints_fadeintime = "1",
		cl_tfa_hud_keybindhints_fadeouttime = "4",
		cl_tfa_hud_firemode_notify = "0",
	}

	tfaTBLOptionHUD.CVars = table.GetKeys(tfaTBLOptionHUD.Options["#preset.default"])
	panel:AddControl("ComboBox", tfaTBLOptionHUD)

	panel:NumSlider("#tfa.hudsettings.scalemul", "cl_tfa_hud_scale", 0.25, 4, 3)

	local hudpnl = vgui.Create("DForm", panel)
	hudpnl:SetName("#tfa.hudsettings.label")
	panel:AddItem(hudpnl)

	hudpnl:CheckBox("#tfa.hudsettings.enabled", "cl_tfa_hud_enabled")
	hudpnl:NumSlider("#tfa.hudsettings.fadein", "cl_tfa_hud_ammodata_fadein", 0.01, 1, 2)
	hudpnl:NumSlider("#tfa.hudsettings.hangtime", "cl_tfa_hud_hangtime", 0, 5, 2)

	hudpnl:Help("")
	hudpnl:CheckBox("#tfa.hudsettings.fallback", "cl_tfa_hud_fallback_enabled")
	hudpnl:Help("#tfa.hudsettings.fallback.desc")

	hudpnl:Help("")
	local fm_cmb = hudpnl:ComboBox("#tfa.hudsettings.firemodenotifier.label", "cl_tfa_hud_firemode_notify")
	fm_cmb:SetSortItems(false)
	fm_cmb:AddChoice("#tfa.hudsettings.firemodenotifier.off", 0)
	fm_cmb:AddChoice("#tfa.hudsettings.firemodenotifier.printmessage", 1)
	fm_cmb:AddChoice("#tfa.hudsettings.firemodenotifier.notification", 2)

	local xhairpnl = vgui.Create("DForm", panel)
	xhairpnl:SetName("#tfa.hudsettings.crosshair.label")
	panel:AddItem(xhairpnl)

	xhairpnl:CheckBox("#tfa.hudsettings.crosshair.enabled", "cl_tfa_hud_crosshair_enable_custom")
	xhairpnl:CheckBox("#tfa.hudsettings.crosshair.dot", "cl_tfa_hud_crosshair_dot")
	xhairpnl:CheckBox("#tfa.hudsettings.crosshair.triangular", "cl_tfa_hud_crosshair_triangular")
	xhairpnl:CheckBox("#tfa.hudsettings.crosshair.pump", "cl_tfa_hud_crosshair_pump")
	xhairpnl:NumSlider("#tfa.hudsettings.crosshair.length", "cl_tfa_hud_crosshair_length", 0, 10, 2)
	xhairpnl:CheckBox("#tfa.hudsettings.crosshair.length.usepixels", "cl_tfa_hud_crosshair_length_use_pixels")
	xhairpnl:NumSlider("#tfa.hudsettings.crosshair.gapscale", "cl_tfa_hud_crosshair_gap_scale", 0, 2, 2)
	xhairpnl:NumSlider("#tfa.hudsettings.crosshair.width", "cl_tfa_hud_crosshair_width", 0, 3, 0)
	AddFoldedColorMixer(xhairpnl, "#tfa.hudsettings.crosshair.color", "cl_tfa_hud_crosshair_color_r", "cl_tfa_hud_crosshair_color_g", "cl_tfa_hud_crosshair_color_b", "cl_tfa_hud_crosshair_color_a")
	xhairpnl:CheckBox("#tfa.hudsettings.crosshair.teamcolor", "cl_tfa_hud_crosshair_color_team")
	AddFoldedColorMixer(xhairpnl, "#tfa.hudsettings.crosshair.teamcolor.enemy", "cl_tfa_hud_crosshair_color_enemy_r", "cl_tfa_hud_crosshair_color_enemy_g", "cl_tfa_hud_crosshair_color_enemy_b")
	AddFoldedColorMixer(xhairpnl, "#tfa.hudsettings.crosshair.teamcolor.friendly", "cl_tfa_hud_crosshair_color_friendly_r", "cl_tfa_hud_crosshair_color_friendly_g", "cl_tfa_hud_crosshair_color_friendly_b")

	xhairpnl:CheckBox("#tfa.hudsettings.crosshair.outline.enabled", "cl_tfa_hud_crosshair_outline_enabled")
	xhairpnl:NumSlider("#tfa.hudsettings.crosshair.outline.width", "cl_tfa_hud_crosshair_outline_width", 0, 3, 0)
	AddFoldedColorMixer(xhairpnl, "#tfa.hudsettings.crosshair.outline.color", "cl_tfa_hud_crosshair_outline_color_r", "cl_tfa_hud_crosshair_outline_color_g", "cl_tfa_hud_crosshair_outline_color_b", "cl_tfa_hud_crosshair_outline_color_a")

	local hmpnl = vgui.Create("DForm", panel)
	hmpnl:SetName("#tfa.hudsettings.hitmarker.label")
	panel:AddItem(hmpnl)

	hmpnl:CheckBox("#tfa.hudsettings.hitmarker.enabled", "cl_tfa_hud_hitmarker_enabled")
	hmpnl:CheckBox("#tfa.hudsettings.hitmarker.3d.shotguns", "cl_tfa_hud_hitmarker_3d_shotguns")
	hmpnl:CheckBox("#tfa.hudsettings.hitmarker.3d.all", "cl_tfa_hud_hitmarker_3d_all")
	hmpnl:NumSlider("#tfa.hudsettings.hitmarker.solidtime", "cl_tfa_hud_hitmarker_solidtime", 0, 3, 3)
	hmpnl:NumSlider("#tfa.hudsettings.hitmarker.fadetime", "cl_tfa_hud_hitmarker_fadetime", 0, 3, 3)
	hmpnl:NumSlider("#tfa.hudsettings.hitmarker.scale", "cl_tfa_hud_hitmarker_scale", 0, 5, 2)
	AddFoldedColorMixer(hmpnl, "#tfa.hudsettings.hitmarker.color", "cl_tfa_hud_hitmarker_color_r", "cl_tfa_hud_hitmarker_color_g", "cl_tfa_hud_hitmarker_color_b", "cl_tfa_hud_hitmarker_color_a")

	local kbhpnl = vgui.Create("DForm", panel)
	kbhpnl:SetName("#tfa.hudsettings.keybindhints.label")
	panel:AddItem(kbhpnl)

	kbhpnl:CheckBox("#tfa.hudsettings.keybindhints.enabled", "cl_tfa_hud_keybindhints_enabled")
	kbhpnl:NumSlider("#tfa.hudsettings.keybindhints.solidtime", "cl_tfa_hud_keybindhints_solidtime", 0, 15, 3)
	kbhpnl:NumSlider("#tfa.hudsettings.keybindhints.fadeintime", "cl_tfa_hud_keybindhints_fadeintime", 0.01, 10, 3)
	kbhpnl:NumSlider("#tfa.hudsettings.keybindhints.fadeouttime", "cl_tfa_hud_keybindhints_fadeouttime", 0.01, 10, 3)
end

local function tfaOptionDeveloper(panel)
	--Here are whatever default categories you want.
	local tfaOptionPerf = {
		Options = {},
		CVars = {},
		MenuButton = "1",
		Folder = "tfa_base_debug"
	}

	tfaOptionPerf.Options["#preset.default"] = {
		["cl_tfa_debug_crosshair"] = 0,
		["cl_tfa_debug_animations"] = 0,
		["cl_tfa_debug_rt"] = 0,
		["cl_tfa_debug_cache"] = 0
	}

	tfaOptionPerf.CVars = table.GetKeys(tfaOptionPerf.Options["#preset.default"])
	panel:AddControl("ComboBox", tfaOptionPerf)

	panel:Help("#tfa.devsettings.adminonly")

	panel:CheckBox("#tfa.devsettings.debug.crosshair", "cl_tfa_debug_crosshair")
	panel:CheckBox("#tfa.devsettings.debug.animations", "cl_tfa_debug_animations")
	panel:CheckBox("#tfa.devsettings.debug.rtshadow", "cl_tfa_debug_rt")
	panel:CheckBox("#tfa.devsettings.debug.cache", "cl_tfa_debug_cache")

	panel:Help("")

	panel:Help("#tfa.devsettings.documentation.label")
	local btnDocumentation = panel:Button("#tfa.devsettings.documentation.btn.github")
	btnDocumentation.DoClick = function()
		gui.OpenURL("https://github.com/YuRaNnNzZZ/TFA-SWEP-Base-Documentation")
	end

	local sdpnl = vgui.Create("DForm", panel)
	sdpnl:SetName("#tfa.devsettings.statmigrator.label")
	panel:AddItem(sdpnl)

	sdpnl:Help("#tfa.devsettings.statmigrator.help")
	sdpnl:Help(language.GetPhrase("tfa.devsettings.statmigrator.dataversion"):format("TFADataVersion", TFA.LatestDataVersion))

	local stat_old = sdpnl:TextEntry("#tfa.devsettings.statmigrator.old_name")

	local stat_new = sdpnl:TextEntry("#tfa.devsettings.statmigrator.new_name")
	stat_new:SetEditable(false)

	local copy_new = sdpnl:Button("#tfa.devsettings.statmigrator.copy_btn.label")
	copy_new.DoClick = function(self)
		SetClipboardText(stat_new:GetValue())
	end

	stat_old.OnChange = function(self)
		local stat = self:GetValue()

		if string.StartsWith(stat, "SWEP.") or string.StartsWith(stat, "self.") then
			stat = string.sub(stat, 6)
		end

		local _, path, _ = TFA.GetStatPath(stat, 0, TFA.LatestDataVersion)

		stat_new:SetValue(path)
	end
end

local function tfaOptionColors(panel)
	local tfaOptionCO = {
		Options = {},
		CVars = {},
		MenuButton = "1",
		Folder = "tfa_base_colors"
	}

	tfaOptionCO.Options["#preset.default"] = {
		cl_tfa_laser_color_r = "255",
		cl_tfa_laser_color_g = "0",
		cl_tfa_laser_color_b = "0",
		cl_tfa_reticule_color_r = "255",
		cl_tfa_reticule_color_g = "100",
		cl_tfa_reticule_color_b = "0"
	}

	tfaOptionCO.CVars = table.GetKeys(tfaOptionCO.Options["#preset.default"])
	panel:AddControl("ComboBox", tfaOptionCO)

	AddFoldedColorMixer(panel, "#tfa.colorsettings.laser", "cl_tfa_laser_color_r", "cl_tfa_laser_color_g", "cl_tfa_laser_color_b")
	AddFoldedColorMixer(panel, "#tfa.colorsettings.reticule", "cl_tfa_reticule_color_r", "cl_tfa_reticule_color_g", "cl_tfa_reticule_color_b")
end

local function tfaOptionBallistics(panel)
	--Here are whatever default categories you want.
	local tfaOptionPerf = {
		Options = {},
		CVars = {},
		MenuButton = "1",
		Folder = "tfa_base_ballistics"
	}

	tfaOptionPerf.Options["#preset.default"] = {
		["sv_tfa_ballistics_enabled"] = nil,
		["sv_tfa_ballistics_mindist"] = -1,
		["sv_tfa_ballistics_bullet_life"] = 10,
		["sv_tfa_ballistics_bullet_damping_air"] = 1,
		["sv_tfa_ballistics_bullet_damping_water"] = 3,
		["sv_tfa_ballistics_bullet_velocity"] = 1,
		["sv_tfa_ballistics_bullet_substeps"] = 3,
		["sv_tfa_ballistics_custom_gravity"] = 0,
		["sv_tfa_ballistics_custom_gravity_value"] = 0,
		["cl_tfa_ballistics_mp"] = 1,
		["cl_tfa_ballistics_fx_bullet"] = 1,
		["cl_tfa_ballistics_fx_tracers_style"] = 1,
		["cl_tfa_ballistics_fx_tracers_mp"] = 1,
		["cl_tfa_ballistics_fx_tracers_adv"] = 1
	}

	tfaOptionPerf.CVars = table.GetKeys(tfaOptionPerf.Options["#preset.default"])
	panel:AddControl("ComboBox", tfaOptionPerf)

	panel:Help("#tfa.settings.server")
	TFA.CheckBoxNet(panel, "#tfa.ballisticsettings.enabled", "sv_tfa_ballistics_enabled")
	TFA.NumSliderNet(panel, "#tfa.ballisticsettings.mindist", "sv_tfa_ballistics_mindist", -1, 100, 0)
	TFA.NumSliderNet(panel, "#tfa.ballisticsettings.bullet.life", "sv_tfa_ballistics_bullet_life", 0, 20, 2)
	TFA.NumSliderNet(panel, "#tfa.ballisticsettings.bullet.damping.air", "sv_tfa_ballistics_bullet_damping_air", 0, 10, 2)
	TFA.NumSliderNet(panel, "#tfa.ballisticsettings.bullet.damping.water", "sv_tfa_ballistics_bullet_damping_water", 0, 10, 2)
	TFA.NumSliderNet(panel, "#tfa.ballisticsettings.bullet.velocity", "sv_tfa_ballistics_bullet_velocity", 0, 2, 3)
	TFA.NumSliderNet(panel, "#tfa.ballisticsettings.substeps", "sv_tfa_ballistics_substeps", 1, 5, 0)
	TFA.CheckBoxNet(panel, "#tfa.ballisticsettings.customgravity", "sv_tfa_ballistics_custom_gravity")
	TFA.CheckBoxNet(panel, "#tfa.ballisticsettings.customgravityvalue", "sv_tfa_ballistics_custom_gravity_value")

	panel:Help("#tfa.settings.client")

	panel:CheckBox("#tfa.ballisticsettings.fx.bullet", "cl_tfa_ballistics_fx_bullet")
	panel:CheckBox("#tfa.ballisticsettings.fx.hq", "cl_tfa_ballistics_fx_tracers_adv")
	panel:CheckBox("#tfa.ballisticsettings.fx.mp", "cl_tfa_ballistics_mp")
	panel:CheckBox("#tfa.ballisticsettings.fx.mptracer", "cl_tfa_ballistics_fx_tracers_mp")

	local tfaOptionTracerStyle = {
		Options = {},
		CVars = {"cl_tfa_ballistics_fx_tracers_style"},
		Label = "#tfa.ballisticsettings.tracer",
		MenuButton = "1",
		Folder = "TFASSBallTracerStyle"
	}

	tfaOptionTracerStyle.Options["#tfa.ballisticsettings.tracer.di"] = {
		["cl_tfa_ballistics_fx_tracers_style"] = 0
	}

	tfaOptionTracerStyle.Options["#tfa.ballisticsettings.tracer.sm"] = {
		["cl_tfa_ballistics_fx_tracers_style"] = 1
	}

	tfaOptionTracerStyle.Options["#tfa.ballisticsettings.tracer.re"] = {
		["cl_tfa_ballistics_fx_tracers_style"] = 2
	}

	panel:AddControl("ComboBox", tfaOptionTracerStyle)
end

local contributors = {
	"INCONCEIVABLE!",
	"Generic Default",
	"Clavus",
	"Nemole/Scotch",
	"Daniel Stevens",
	"code_gs",
	"Juckey",
	"RalphORama",
	"Iamgoofball",
	"Alexander Grist-Hucker",
	"Zombine",
	"FlorianLeChat",
	"Global",
	"TheAsian EggrollMaker",
	"Kris",
	"DaNike_"
}

local function tfaOptionAbout(panel)
	panel:Help("TFA Base")
	panel:Help(language.GetPhrase("tfa.about.version"):format(TFA_BASE_VERSION_STRING or TFA_BASE_VERSION))
	panel:Help(language.GetPhrase("tfa.about.author"):format("The Forgotten Architect"))
	panel:Help(language.GetPhrase("tfa.about.maintain"):format("YuRaNnNzZZ", "DBotThePony"))
	panel:Help(language.GetPhrase("tfa.about.contributors"):format(table.concat(contributors, ", ")))

	panel:Help("")

	panel:Help("#tfa.about.font")
	panel:Help("Inter by The Inter Project Authors")
	local fontBtn = panel:Button("https://github.com/rsms/inter")
	fontBtn.DoClick = function()
		gui.OpenURL("https://github.com/rsms/inter")
	end

	panel:Help("")

	panel:Help("#tfa.about.changelog.label")
	local btnChangelog = panel:Button("#tfa.about.changelog.btn.github")
	btnChangelog.DoClick = function()
		gui.OpenURL("https://github.com/YuRaNnNzZZ/TFA-SWEP-Base-Documentation/blob/master/CHANGELOG.md")
	end
	local btnSteamChangeNotes = panel:Button("#tfa.about.changelog.btn.steam")
	btnSteamChangeNotes.DoClick = function()
		gui.OpenURL("https://steamcommunity.com/sharedfiles/filedetails/changelog/2840031720")
	end
end

local function tfaOptionInspect(panel)
	local presetTable = {
		Options = {},
		CVars = {},
		MenuButton = "1",
		Folder = "tfa_base_inspect"
	}

	presetTable.Options["#preset.default"] = {
		cl_tfa_inspection_bokeh = "0",
		cl_tfa_inspection_bokeh_radius = "0.1",
		cl_tfa_inspect_hide = "0",
		cl_tfa_inspect_hide_hud = "0",
		cl_tfa_inspect_hide_in_screenshots = "0",
		cl_tfa_inspect_newbars = "0",
		cl_tfa_inspect_spreadinmoa = "0",
		cl_tfa_attachments_persist_enabled = "1"
	}

	presetTable.CVars = table.GetKeys(presetTable.Options["#preset.default"])
	panel:AddControl("ComboBox", presetTable)

	panel:CheckBox("#tfa.inspectsettings.inspectdof.enabled", "cl_tfa_inspection_bokeh")
	panel:NumSlider("#tfa.inspectsettings.inspectdof.radius", "cl_tfa_inspection_bokeh_radius", 0.01, 1, 3)

	panel:CheckBox("#tfa.inspectsettings.hide", "cl_tfa_inspect_hide")
	if DLib then
		panel:CheckBox("#tfa.inspectsettings.hidehud", "cl_tfa_inspect_hide_hud")
	end
	panel:CheckBox("#tfa.inspectsettings.hideinscreenshots", "cl_tfa_inspect_hide_in_screenshots")
	panel:CheckBox("#tfa.inspectsettings.newbars", "cl_tfa_inspect_newbars")
	panel:CheckBox("#tfa.inspectsettings.spreadinmoa", "cl_tfa_inspect_spreadinmoa")

	panel:Help("")
	panel:CheckBox("#tfa.attsettings.persist", "cl_tfa_attachments_persist_enabled")

	-- these two are not concommands by design
	local btnResetWep = panel:Button("#tfa.attsettings.resetsaved.current.btn")
	btnResetWep.DoClick = function()
		local ply = LocalPlayer()
		if not IsValid(ply) or not ply:Alive() then return end

		local wep = ply:GetActiveWeapon()
		if not IsValid(wep) or not wep.IsTFAWeapon then return end

		local class = wep:GetClass()
		Derma_Query("#tfa.attsettings.resetsaved.current.text", string.format(language.GetPhrase("tfa.attsettings.resetsaved.current.title"), wep:GetPrintName()), "#GameUI_Yes", function()
			sql.Query(string.format([[DELETE FROM tfa_savedattachments WHERE class = '%s']], sql.SQLStr(class, true)))
		end, "#GameUI_No", function() end)
	end

	local btnResetAll = panel:Button("#tfa.attsettings.resetsaved.all.btn")
	btnResetAll.DoClick = function()
		Derma_Query("#tfa.attsettings.resetsaved.all.text", "#tfa.attsettings.resetsaved.all.title", "#GameUI_Yes", function()
			sql.Query([[DELETE FROM tfa_savedattachments]])
		end, "#GameUI_No", function() end)
	end
end

local function tfaAddOption()
	spawnmenu.AddToolMenuOption("Utilities", "TFA SWEP Base Settings", "tfaOptionVM", "#tfa.smsettings.viewmodel", "", "", tfaOptionVM)
	spawnmenu.AddToolMenuOption("Utilities", "TFA SWEP Base Settings", "tfaOptionSights", "#tfa.smsettings.sights", "", "", tfaOptionSights)
	spawnmenu.AddToolMenuOption("Utilities", "TFA SWEP Base Settings", "tfaOptionPerformance", "#tfa.smsettings.perf", "", "", tfaOptionPerformance)
	spawnmenu.AddToolMenuOption("Utilities", "TFA SWEP Base Settings", "TFASwepBaseCrosshair", "#tfa.smsettings.hud", "", "", tfaOptionHUD)
	spawnmenu.AddToolMenuOption("Utilities", "TFA SWEP Base Settings", "TFASwepBaseDeveloper", "#tfa.smsettings.dev", "", "", tfaOptionDeveloper)
	spawnmenu.AddToolMenuOption("Utilities", "TFA SWEP Base Settings", "TFASwepBaseColor", "#tfa.smsettings.color", "", "", tfaOptionColors)
	spawnmenu.AddToolMenuOption("Utilities", "TFA SWEP Base Settings", "TFASwepBaseBallistics", "#tfa.smsettings.ballistics", "", "", tfaOptionBallistics)
	spawnmenu.AddToolMenuOption("Utilities", "TFA SWEP Base Settings", "TFASwepBaseServer", "#tfa.smsettings.server", "", "", tfaOptionServer)
	spawnmenu.AddToolMenuOption("Utilities", "TFA SWEP Base Settings", "TFASwepBaseAbout", "#tfa.smsettings.about", "", "", tfaOptionAbout)
	spawnmenu.AddToolMenuOption("Utilities", "TFA SWEP Base Settings", "TFASwepBaseInspect", "#tfa.smsettings.inspect", "", "", tfaOptionInspect)
end

hook.Add("PopulateToolMenu", "tfaAddOption", tfaAddOption)
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/cl_tfa_vm_blur.lua",[=[
local supports
local cl_tfa_fx_dof, cl_tfa_fx_dof_hd
local fmat = CreateMaterial("TFA_DOF_Material4", "Refract", {
	["$model"] = "1",
	["$alpha"] = "1",
	["$alphatest"] = "1",
	["$normalmap"] = "effects/flat_normal",
	["$refractamount"] = "0.1",
	["$vertexalpha"] = "1",
	["$vertexcolor"] = "1",
	["$translucent"] = "1",
	["$forcerefract"] = "0",
	["$bluramount"] = "1.5",
	["$nofog"] = "1"
})

local fmat2 = CreateMaterial("TFA_DOF_Material5", "Refract", {
	["$model"] = "1",
	["$alpha"] = "1",
	["$alphatest"] = "1",
	["$normalmap"] = "effects/flat_normal",
	["$refractamount"] = "0.1",
	["$vertexalpha"] = "1",
	["$vertexcolor"] = "1",
	["$translucent"] = "1",
	["$forcerefract"] = "0",
	["$bluramount"] = "0.9",
	["$nofog"] = "1"
})

local fmat3 = CreateMaterial("TFA_DOF_Material16", "Refract", {
	["$model"] = "1",
	["$alpha"] = "1",
	["$alphatest"] = "1",
	["$normalmap"] = "effects/flat_normal",
	["$refractamount"] = "0.1",
	["$vertexalpha"] = "1",
	["$vertexcolor"] = "1",
	["$translucent"] = "1",
	["$forcerefract"] = "0",
	["$bluramount"] = "0.8",
	["$nofog"] = "1"
})

local white = CreateMaterial("TFA_DOF_White", "UnlitGeneric", {
	["$alpha"] = "0",
	["$basetexture"] = "models/debug/debugwhite"
})

TFA.LastRTUpdate = TFA.LastRTUpdate or UnPredictedCurTime()

-- SUNSET PERF 22/12/2026 : ces quatre crochets tournent a chaque image, arme TFA ou pas, et le flou est coupe par defaut : l'option
-- d'abord, puis la table de l'arme lue une fois.
local GetTable = FindMetaTable("Entity").GetTable

local function FlouActif()
	if not cl_tfa_fx_dof then
		cl_tfa_fx_dof = GetConVar("cl_tfa_fx_ads_dof")
	end

	return cl_tfa_fx_dof and cl_tfa_fx_dof:GetBool()
end

local ShouldSkipVMDraw = TFA.ShouldSkipVMDraw
hook.Add("PreDrawViewModel", "TFA_DrawViewModel", function(vm, plyv, wep, flags)
	if supports ~= nil and not FlouActif() then return end
	if not vm or not plyv or not wep then return end
	if not wep.IsTFAWeapon then return end
	if ShouldSkipVMDraw(vm, wep, flags) then return end

	if supports == nil then
		supports = render.SupportsPixelShaders_1_4() and render.SupportsPixelShaders_2_0() and render.SupportsVertexShaders_2_0()

		if not supports then
			print("[TFA] Your videocard does not support pixel shaders! DoF of Iron Sights is disabled!")
		end
	end

	if not supports then return end

	if not cl_tfa_fx_dof then
		cl_tfa_fx_dof = GetConVar("cl_tfa_fx_ads_dof")
	end

	if not cl_tfa_fx_dof or not cl_tfa_fx_dof:GetBool() then return end
	if not wep.AllowIronSightsDoF then return end
	local aimingDown = wep:GetIronSightsProgress() > 0.4
	local scoped = TFA.LastRTUpdate > UnPredictedCurTime() or wep:GetStatL("Scoped")

	if aimingDown and not scoped then
		if hook.Run("TFA_AllowDoFDraw", wep, plyv, vm) == false then return end
		wep.__TFA_AimDoFFrame = FrameNumber()
		render.ClearStencil()
		render.SetStencilEnable(true)
		render.SetStencilTestMask(0)
		render.SetStencilWriteMask(1)
		render.SetStencilReferenceValue(1)
		render.SetStencilCompareFunction(STENCIL_ALWAYS)
		render.OverrideColorWriteEnable(true, true)
		render.SetStencilZFailOperation(STENCIL_KEEP)
		render.SetStencilPassOperation(STENCIL_REPLACE)
		render.SetStencilFailOperation(STENCIL_KEEP)
	end
end)

local transparent = Color(0, 0, 0, 0)
local color_white = Color(255, 255, 255)
local STOP = false

local function DrawDOF(muzzledata,fwd2)
	local w, h = ScrW(), ScrH()
	render.SetMaterial(fmat)
	cam.Start2D()
	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(fmat)
	surface.DrawTexturedRect(0, 0, w, h)
	cam.End2D()

	if muzzledata then
		-- :POG:
		render.SetMaterial(fmat2)

		for i = 28, 2, -1 do
			render.UpdateScreenEffectTexture()
			render.DrawSprite(muzzledata.Pos - fwd2 * i * 3, 200, 200, color_white)
		end
	end

	render.SetMaterial(fmat3)
	cam.Start2D()
	surface.SetMaterial(fmat3)

	for i = 0, 32 do
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(0, h / 1.6 + h / 2 * i / 32, w, h / 2)
	end

	cam.End2D()
end

hook.Add("PostDrawViewModel", "TFA_DrawViewModel", function(vm, plyv, wep, flags)
	if not IsValid(wep) then return end

	local wep2 = GetTable(wep)
	if not wep2.IsTFAWeapon then return end
	if ShouldSkipVMDraw(vm, wep, flags) then return end

	if not supports or not FlouActif() then
		wep2.ViewModelDrawnPost(wep)
		return
	end

	if not cl_tfa_fx_dof_hd then
		cl_tfa_fx_dof_hd = GetConVar("cl_tfa_fx_ads_dof_hd")
	end

	if not wep:GetStatL("AllowIronSightsDoF") then
		wep:ViewModelDrawnPost()
		return
	end

	local aimingDown = wep:GetIronSightsProgress() > 0.4
	local eangles = EyeAngles()
	local fwd2 = vm:GetAngles():Forward()
	local scoped = TFA.LastRTUpdate > UnPredictedCurTime()

	if aimingDown and not scoped and wep.__TFA_AimDoFFrame == FrameNumber() then
		fmat:SetFloat("$alpha", wep:GetIronSightsProgress())

		local muzzle = wep:GetStatL("IronSightsDoF_FocusAttachment")
		if not muzzle then
			wep:UpdateMuzzleAttachment()
			wep:SetStatRawL("IronSightsDoF_FocusAttachment", wep.MuzzleAttachmentRaw)

			muzzle = wep:GetStatL("IronSightsDoF_FocusAttachment")
		end

		muzzle = hook.Run("TFA_GetDoFMuzzleAttachmentID", wep, plyv, vm, muzzle) or muzzle

		local muzzledata
		if muzzle and muzzle ~= 0 then
			muzzledata = vm:GetAttachment(muzzle)
		end

		local hands = plyv:GetHands()

		if IsValid(hands) and wep.UseHands then
			render.OverrideColorWriteEnable(true, false)
			STOP = true
			local candraw = hook.Run("PreDrawPlayerHands", hands, vm, plyv, wep, flags)
			STOP = false
			if candraw ~= true then
				if wep.ViewModelFlip then
					render.CullMode(MATERIAL_CULLMODE_CW)
				end

				hands:DrawModel()

				if wep.ViewModelFlip then
					render.CullMode(MATERIAL_CULLMODE_CCW)
				end
			end

			render.OverrideColorWriteEnable(false, false)
		end

		if muzzledata then
			render.SetStencilPassOperation(STENCIL_ZERO)
			render.SetMaterial(white)
			render.DrawSprite(muzzledata.Pos - fwd2 * 6 + eangles:Up() * 4, 30, 30, transparent)
			render.SetStencilPassOperation(STENCIL_REPLACE)
		end

		render.SetStencilTestMask(1)
		render.SetStencilWriteMask(2)
		render.SetStencilCompareFunction(STENCIL_EQUAL)
		render.SetStencilPassOperation(STENCIL_REPLACE)
		render.UpdateScreenEffectTexture()
		render.PushFilterMin(TEXFILTER.ANISOTROPIC)
		render.PushFilterMag(TEXFILTER.ANISOTROPIC)
		if cl_tfa_fx_dof_hd and cl_tfa_fx_dof_hd:GetBool() then
			DrawDOF(muzzledata,fwd2)
		else
			DrawToyTown(3,ScrH() * 2 / 3 )
		end
		render.PopFilterMin()
		render.PopFilterMag()
		--render.PopRenderTarget()
		render.SetStencilEnable(false)
	end

	wep:ViewModelDrawnPost()
end)

hook.Add("PreDrawPlayerHands", "TFA_DrawViewModel", function(hands, vm, plyv, wep, flags)
	if STOP or not supports or not FlouActif() then return end
	if not wep.IsTFAWeapon then return end
	if ShouldSkipVMDraw(hands, wep, flags) then return end

	if not wep.AllowIronSightsDoF then return end
	if TFA.LastRTUpdate > UnPredictedCurTime() then return end
	if wep:GetIronSightsProgress() > 0.4 then return true end
end)

hook.Add("PostDrawPlayerHands", "TFA_DrawViewModel", function(hands, vm, plyv, wep, flags)
	if not IsValid(wep) then return end

	local wep2 = GetTable(wep)
	if not wep2.IsTFAWeapon then return end
	if ShouldSkipVMDraw(hands, wep, flags) then return end

	wep2.ViewModelDrawnPostFinal(wep)
end)
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_ammo.lua",[=[
--[[Bow Ammo]]
--
game.AddAmmoType({
	name = "tfbow_arrow",
	dmgtype = DMG_CLUB,
	tracer = 0,
	minsplash = 5,
	maxsplash = 5
})

game.AddAmmoType({
	name = "tfbow_bolt",
	dmgtype = DMG_CLUB,
	tracer = 0,
	minsplash = 5,
	maxsplash = 5
})
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_attachments.lua",[=[
TFA.Attachments = TFA.Attachments or {}
TFA.Attachments.Atts = {}

TFA.Attachments.Colors = {
	["active"] = Color(252, 151, 50, 255),
	["error"] = Color(225, 0, 0, 255),
	["error_attached"] = Color(140, 80, 30, 255),
	["background"] = Color(15, 15, 15, 64),
	["primary"] = Color(245, 245, 245, 255),
	["secondary"] = Color(153, 253, 220, 255),
	["+"] = Color(128, 255, 128, 255),
	["-"] = Color(255, 128, 128, 255),
	["="] = Color(192, 192, 192, 255)
}

TFA.Attachments.UIPadding = 2
TFA.Attachments.IconSize = 64
TFA.Attachments.CategorySpacing = 128

local categoryBits = 8
TFA.Attachments.NetworkCategoryBits = categoryBits
TFA.Attachments.MaxCategoryIndex = bit.lshift(1, categoryBits)

if SERVER then
	util.AddNetworkString("TFA_Attachment_Set")
	util.AddNetworkString("TFA_Attachment_SetStatus")
	util.AddNetworkString("TFA_Attachment_Reload")
	util.AddNetworkString("TFA_Attachment_Request")

	local function NetworkAttachmentToPlayer(wep, cat, att, ply)
		net.Start("TFA_Attachment_Set")
		net.WriteEntity(wep)
		net.WriteUInt(cat, categoryBits)
		net.WriteString(att)
		net.Send(ply)
	end
	TFA.Attachments.NetworkAttachmentToPlayer = NetworkAttachmentToPlayer

	local function NetworkAttachmentToPVS(wep, cat, att, playerToFilter)
		net.Start("TFA_Attachment_Set")
		net.WriteEntity(wep)
		net.WriteUInt(cat, categoryBits)
		net.WriteString(att)

		local pos = wep:GetPos()
		if isentity(playerToFilter) and playerToFilter:IsPlayer() then
			local rf = RecipientFilter()
			rf:AddPVS(pos)
			rf:RemovePlayer(playerToFilter)

			net.Send(rf)
		else
			net.SendPVS(pos)
		end
	end
	TFA.Attachments.NetworkAttachmentToPVS = NetworkAttachmentToPVS

	local function UpdateWeapon(wep, ply)
		for category, data in pairs(wep.Attachments or {}) do
			if type(category) ~= "string" then
				NetworkAttachmentToPlayer(wep, category, (data.atts and data.atts[data.sel]) and data.atts[data.sel] or "", ply)
			end
		end
	end

	net.Receive("TFA_Attachment_Request", function(len, ply)
		if not IsValid(ply) then return end
		local wep = net.ReadEntity()
		if not IsValid(wep) or not wep.IsTFAWeapon or not wep.HasInitAttachments or wep.AttachmentCount < 1 then return end
		local ctime = SysTime()

		local currentScheduleRequest = ply.__TFA_Base_Next_Attachment_Request or ctime
		-- 21/12/2026 : file bornee a une minute (300 armes) : au-dela, ce ne sont plus des demandes normales
		if currentScheduleRequest - ctime >= 60 then return end
		local nextScheduleRequest = math.max(ctime + 0.2, currentScheduleRequest + 0.2)
		ply.__TFA_Base_Next_Attachment_Request = nextScheduleRequest

		if currentScheduleRequest <= ctime then
			UpdateWeapon(wep, ply)
		-- elseif currentScheduleRequest - ctime >= 10 then
			-- ply:Kick("TFA_Attachment_Request spam")
		else
			timer.Simple(nextScheduleRequest - ctime, function()
				if IsValid(ply) and IsValid(wep) then
					UpdateWeapon(wep, ply)
				end
			end)
		end
	end)

	net.Receive("TFA_Attachment_Set", function(len, ply)
		local wep = ply:GetWeapon(net.ReadString())
		if not IsValid(wep) or not wep.IsTFAWeapon then return end

		local cat = net.ReadUInt(categoryBits)
		local ind = net.ReadString()

		-- SUNSET CUSTOM 25/09/2026 : accessoires payants (tfa_sunset_accessoires.lua).
		-- Module absent ou en erreur : refus (jamais d'accessoire offert par erreur).
		local status = false

		if TFA.Sunset and TFA.Sunset.AccDemande then
			local okCall, res = pcall(TFA.Sunset.AccDemande, ply, wep, cat, ind)

			if okCall then
				status = res == true
			else
				ErrorNoHalt("[Accessoires] " .. tostring(res) .. "\n")
			end
		end

		net.Start("TFA_Attachment_SetStatus")
		net.WriteEntity(wep)
		net.WriteBool(status)

		if not status then
			if wep.Attachments and wep.Attachments[cat] then
				local data = wep.Attachments[cat]
				net.WriteUInt(cat, categoryBits)

				if data.atts and data.atts[data.sel] then
					net.WriteString(data.atts[data.sel])
				else
					net.WriteString("")
				end
			end
		end

		net.Send(ply)
	end)
else
	local function RequestAttachment(wep, cat, att)
		if not IsValid(wep) or not isentity(wep) or not wep.IsTFAWeapon then return end

		net.Start("TFA_Attachment_Set")

		net.WriteString(wep:GetClass())
		net.WriteUInt(cat, categoryBits)
		net.WriteString(att)

		net.SendToServer()
	end
	TFA.Attachments.RequestAttachment = RequestAttachment

	sql.Query([[
		CREATE TABLE IF NOT EXISTS tfa_savedattachments (
			class VARCHAR(80) NOT NULL,
			atts TEXT NOT NULL,
			PRIMARY KEY (class)
		)
	]])

	net.Receive("TFA_Attachment_Set", function(len)
		local wep = net.ReadEntity()

		local cat = net.ReadUInt(categoryBits)
		local ind = net.ReadString()

		if IsValid(wep) and wep.SetTFAAttachment then
			-- SUNSET PERF 21/12/2026 : accessoire deja en place (cas de presque tous les messages : le serveur renvoie toutes
			-- les categories a chaque arme qui apparait) : ne pas refaire le cache et les exigences de l'arme pour rien.
			local slot = wep.HasInitAttachments and wep.Attachments and wep.Attachments[cat]
			if slot and slot.atts then
				local actuel = slot.sel and slot.atts[slot.sel] or ""
				if ind == actuel and (ind ~= "" or not (isstring(slot.default) and slot.default ~= "")) then return end
			end
			wep:SetTFAAttachment(cat, ind, false)
		end
	end)

	net.Receive("TFA_Attachment_Reload", function(len)
		TFAUpdateAttachments()
	end)

	net.Receive("TFA_Attachment_SetStatus", function(len)
		local weapon = net.ReadEntity()
		if not IsValid(weapon) then return end
		local status = net.ReadBool()

		if status then
			weapon:SaveAttachments()
			return
		end
		surface.PlaySound("buttons/button2.wav")

		local cat = net.ReadUInt(categoryBits)
		local ind = net.ReadString()
		weapon:SetTFAAttachment(cat, ind, false)
	end)

	local function request(self)
		if self._TFA_Attachment_Request then return end
		if not self.HasInitAttachments or self.AttachmentCount < 1 then return end
		net.Start("TFA_Attachment_Request")
		net.WriteEntity(self)
		net.SendToServer()
		self._TFA_Attachment_Request = true
	end

	hook.Add("NotifyShouldTransmit", "TFA_AttachmentsRequest", function(self, notDormant)
		if not self.IsTFAWeapon or not notDormant then return end
		request(self)
	end)

	hook.Add("NetworkEntityCreated", "TFA_AttachmentsRequest", function(self)
		timer.Simple(0, function()
			if not IsValid(self) or not self.IsTFAWeapon then return end
			request(self)
		end)
	end)

	hook.Add("OnEntityCreated", "TFA_AttachmentsRequest", function(self)
		timer.Simple(0, function()
			if not IsValid(self) or not self.IsTFAWeapon then return end
			request(self)
		end)
	end)

	local LoadQuery = [[SELECT atts FROM tfa_savedattachments WHERE class = '%s']]
	function TFA.GetSavedAttachments(Weapon)
		if not IsValid(Weapon) or not Weapon.IsTFAWeapon then return end

		local data = sql.QueryRow(string.format(LoadQuery, sql.SQLStr(Weapon:GetClass(), true)))

		if data and data.atts then
			return util.JSONToTable(data.atts)
		end
	end

	local SaveQuery = [[REPLACE INTO tfa_savedattachments (class, atts) VALUES ('%s', '%s');]]
	function TFA.SetSavedAttachments(Weapon)
		if not IsValid(Weapon) or not Weapon.IsTFAWeapon or not next(Weapon.Attachments or {}) then return end

		local seltbl = {}
		for cat, catTbl in pairs(Weapon.Attachments or {}) do
			if cat ~= "BaseClass" and catTbl.atts then
				seltbl[cat] = catTbl.atts[catTbl.sel or -1] or ""
			end
		end

		return sql.Query(string.format(SaveQuery, sql.SQLStr(Weapon:GetClass(), true), sql.SQLStr(util.TableToJSON(seltbl), true)))
	end
end

local function basefunc(t, k)
	if k == "Base" then return end

	if t.Base then
		local bt = TFA.Attachments.Atts[t.Base]
		if bt then return bt[k] end
	end
end

function TFA.Attachments.SetupBaseTable(id, path)
	local ATTACHMENT = {}

	setmetatable(ATTACHMENT, {
		__index = basefunc
	})

	ATTACHMENT.ID = id

	ProtectedCall(function()
		hook.Run("TFABase_PreBuildAttachment", id, path, ATTACHMENT)
	end)

	return ATTACHMENT
end

function TFA.Attachments.Register(id, ATTACHMENT, path)
	if istable(id) then
		ATTACHMENT = id
		id = ATTACHMENT.ID
	end

	assert(istable(ATTACHMENT), "Invalid attachment argument provided")
	assert(isstring(id), "Invalid attachment ID provided")
	local size = table.Count(ATTACHMENT)

	if size == 0 or size == 1 and ATTACHMENT.ID ~= nil then
		local id2 = id or ATTACHMENT.ID

		if id2 then
			ErrorNoHalt("[TFA Base] Attempt to register an empty attachment " .. id2 .. "\n")
		else
			ErrorNoHalt("[TFA Base] Attempt to register an empty attachment\n")
		end

		ErrorNoHalt(debug.traceback() .. "\n")
		MsgC("\n")
		return
	end

	ProtectedCall(function()
		hook.Run("TFABase_BuildAttachment", id, path, ATTACHMENT)
	end)

	ATTACHMENT.ID = ATTACHMENT.ID or id

	if ATTACHMENT.ID and ATTACHMENT.ID ~= "base" then
		ATTACHMENT.Base = ATTACHMENT.Base or "base"
	end

	--[[if not TFA_ATTACHMENT_ISUPDATING and istable(ATTACHMENT.WeaponTable) then
		TFA.MigrateStructure(ATTACHMENT, ATTACHMENT.WeaponTable, id or "<attachment>", false)
	end]]

	ProtectedCall(function()
		hook.Run("TFABase_RegisterAttachment", id, ATTACHMENT)
	end)

	TFA.Attachments.Atts[ATTACHMENT.ID or ATTACHMENT.Name] = ATTACHMENT
end

function TFA.Attachments.RegisterFromTable(id, tbl, path)
	local status

	ProtectedCall(function()
		status = hook.Run("TFABase_ShouldLoadAttachment", id, path)
	end)

	if status == false then return end

	local ATTACHMENT = TFA.Attachments.SetupBaseTable(id)

	for k, v in pairs(tbl) do
		ATTACHMENT[k] = v
	end

	TFA.Attachments.Register(id, ATTACHMENT)
end

TFARegisterAttachment = TFA.Attachments.Register
TFA.Attachments.Path = "tfa/att/"
TFA.Attachments.Path_Batch = "tfa/attbatch/"
TFA_ATTACHMENT_ISUPDATING = false

local inheritanceCached = {}
local missingBaseWarningShown = {}

local function patchInheritance(t, basetbl)
	if t.Base and t.Base ~= "base" and not TFA.Attachments.Atts[t.Base] then
		if t.ID and not missingBaseWarningShown[t.ID] then
			missingBaseWarningShown[t.ID] = true

			print("[TFA Base] [!] Attachment '" .. t.ID .. "' depends on unknown attachment '" .. t.Base .. "'!")
		end

		t.Base = "base"
	end

	if not basetbl and t.Base then
		basetbl = TFA.Attachments.Atts[t.Base]

		if basetbl and istable(basetbl) and basetbl.ID and not inheritanceCached[basetbl.ID] then
			inheritanceCached[basetbl.ID] = true
			patchInheritance(basetbl)
		end
	end

	if not (basetbl and istable(basetbl)) then return end

	for k, v in pairs(t) do
		local baseT = basetbl[k]

		if istable(v) and baseT then
			patchInheritance(v, baseT)
		end
	end

	for k, v in pairs(basetbl) do
		if rawget(t, k) == nil then
			t[k] = v
		end
	end
end

function TFAUpdateAttachments(network)
	if SERVER and network ~= false then
		net.Start("TFA_Attachment_Reload")
		net.Broadcast()
	end

	TFA.AttachmentColors = TFA.Attachments.Colors --for compatibility
	TFA.Attachments.Atts = {}
	TFA_ATTACHMENT_ISUPDATING = true
	local tbl = file.Find(TFA.Attachments.Path .. "*base*", "LUA")
	local addtbl = file.Find(TFA.Attachments.Path .. "*", "LUA")

	for _, v in ipairs(addtbl) do
		if not string.find(v, "base") then
			table.insert(tbl, #tbl + 1, v)
		end
	end

	table.sort(tbl)

	for _, fname in ipairs(tbl) do
		local path = TFA.Attachments.Path .. fname
		local id = fname:lower():Replace(".lua", "")

		local status

		ProtectedCall(function()
			status = hook.Run("TFABase_ShouldLoadAttachment", id, path)
		end)

		if status ~= false then
			ATTACHMENT = TFA.Attachments.SetupBaseTable(id, path)

			if SERVER then
				AddCSLuaFile(path)
				include(path)
			else
				include(path)
			end

			TFA.Attachments.Register(id, ATTACHMENT, path)
			ATTACHMENT = nil
		end
	end

	local tbl2 = file.Find(TFA.Attachments.Path_Batch .. "*", "LUA")

	for _, fname in ipairs(tbl2) do
		local path = TFA.Attachments.Path_Batch .. fname

		if SERVER then
			AddCSLuaFile(path)
			include(path)
		else
			include(path)
		end
	end

	ProtectedCall(function()
		hook.Run("TFAAttachmentsLoaded")
	end)

	for _, v in pairs(TFA.Attachments.Atts) do
		patchInheritance(v)

		--[[if istable(v.WeaponTable) then
			TFA.MigrateStructure(v, v.WeaponTable, v.ID or "<attachment>", false)
		end]]
	end

	ProtectedCall(function()
		hook.Run("TFAAttachmentsInitialized")
	end)

	TFA_ATTACHMENT_ISUPDATING = false

	TFA.ATTACHMENTS_LOADED = true
end

if not VLL2_FILEDEF and TFA.ATTACHMENTS_LOADED then
	TFAUpdateAttachments(false)
end

concommand.Add("sv_tfa_attachments_reload", function(ply, cmd, args, argStr)
	if SERVER and (not IsValid(ply) or ply:IsAdmin()) then
		TFAUpdateAttachments()
	end
end, function() end, "Reloads all TFA Attachments", {FCVAR_SERVER_CAN_EXECUTE})
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_ballistics.lua",[=[
-- Degrees to accuracy vector, Valve's formula from SDK 2013
TFA.DegreesToAccuracy = math.sin((math.pi / 180) / 2) -- approx. 0.00873

--default cvar integration
local cv_gravity = GetConVar("sv_gravity")

--[[local function TimeScale(v)
	return v * game.GetTimeScale() / TFA.Ballistics.SubSteps
end]]

--init code
TFA.Ballistics = TFA.Ballistics or {}
TFA.Ballistics.Enabled = false
TFA.Ballistics.Gravity = Vector(0, 0, -cv_gravity:GetFloat())
TFA.Ballistics.Bullets = TFA.Ballistics.Bullets or {}
TFA.Ballistics.Bullets.bullet_registry = TFA.Ballistics.Bullets.bullet_registry or {}
TFA.Ballistics.BulletLife = 10
TFA.Ballistics.UnitScale = TFA.UnitScale or 39.3701 --meters to inches
TFA.Ballistics.AirResistance = 1
TFA.Ballistics.WaterResistance = 3
TFA.Ballistics.WaterEntranceResistance = 6

TFA.Ballistics.DamageVelocityLUT = {
	[13] = 350, --shotgun
	[25] = 425, --mp5k etc.
	[35] = 900, --ak-12
	[65] = 830, --SVD
	[120] = 1100 --sniper cap
}

TFA.Ballistics.VelocityMultiplier = 1
TFA.Ballistics.SubSteps = 1
TFA.Ballistics.BulletCreationNetString = "TFABallisticsBullet"

TFA.Ballistics.TracerStyles = {
	[0] = "",
	[1] = "tfa_bullet_smoke_tracer",
	[2] = "tfa_bullet_fire_tracer"
}

setmetatable(TFA.Ballistics.TracerStyles, {
	["__index"] = function(t, k) return t[math.Round(tonumber(k) or 1)] or t[1] end
})

if SERVER then
	util.AddNetworkString(TFA.Ballistics.BulletCreationNetString)
end

--bullet class
local function IncludeClass(fn)
	include("tfa/ballistics/" .. fn .. ".lua")
	AddCSLuaFile("tfa/ballistics/" .. fn .. ".lua")
end

IncludeClass("bullet")
--cvar code
local function CreateReplConVar(cvarname, cvarvalue, description, ...)
	return CreateConVar(cvarname, cvarvalue, CLIENT and {FCVAR_REPLICATED} or {FCVAR_REPLICATED, FCVAR_ARCHIVE, FCVAR_NOTIFY}, description, ...)
end -- replicated only on clients, archive/notify on server

local cv_enabled = CreateReplConVar("sv_tfa_ballistics_enabled", "0", "Enable TFA Ballistics?")
local cv_bulletlife = CreateReplConVar("sv_tfa_ballistics_bullet_life", 10, "Time to process bullets before removing.")
local cv_res_air = CreateReplConVar("sv_tfa_ballistics_bullet_damping_air", 1, "Air resistance, which makes bullets arc faster.")
local cv_res_water = CreateReplConVar("sv_tfa_ballistics_bullet_damping_water", 3, "Water resistance, which makes bullets arc faster in water.")
local cv_vel = CreateReplConVar("sv_tfa_ballistics_bullet_velocity", 1, "Global velocity multiplier for TFA ballistics bullets.")
local cv_substep = CreateReplConVar("sv_tfa_ballistics_substeps", 1, "Substeps for ballistics; more is more precise, at the cost of performance.")
local sv_tfa_ballistics_custom_gravity = CreateReplConVar("sv_tfa_ballistics_custom_gravity", 0, "Enable sv_gravity override for ballistics")
local sv_tfa_ballistics_custom_gravity_value = CreateReplConVar("sv_tfa_ballistics_custom_gravity_value", 0, "Z velocity down of custom gravity")
CreateReplConVar("sv_tfa_ballistics_mindist", -1, "Minimum distance to activate; -1 for always.")

local function updateCVars()
	TFA.Ballistics.BulletLife = cv_bulletlife:GetFloat()
	TFA.Ballistics.AirResistance = cv_res_air:GetFloat()
	TFA.Ballistics.WaterResistance = cv_res_water:GetFloat()
	TFA.Ballistics.WaterEntranceResistance = TFA.Ballistics.WaterResistance * 2
	TFA.Ballistics.VelocityMultiplier = cv_vel:GetFloat()

	if sv_tfa_ballistics_custom_gravity:GetBool() then
		TFA.Ballistics.Gravity.z = -sv_tfa_ballistics_custom_gravity_value:GetFloat()
	else
		TFA.Ballistics.Gravity.z = -cv_gravity:GetFloat()
	end

	TFA.Ballistics.Enabled = cv_enabled:GetBool()
	TFA.Ballistics.SubSteps = cv_substep:GetInt()
end

cvars.AddChangeCallback("sv_tfa_ballistics_enabled", updateCVars, "TFA")
cvars.AddChangeCallback("sv_tfa_ballistics_bullet_life", updateCVars, "TFA")
cvars.AddChangeCallback("sv_tfa_ballistics_bullet_damping_air", updateCVars, "TFA")
cvars.AddChangeCallback("sv_tfa_ballistics_bullet_damping_water", updateCVars, "TFA")
cvars.AddChangeCallback("sv_tfa_ballistics_bullet_velocity", updateCVars, "TFA")
cvars.AddChangeCallback("sv_tfa_ballistics_substeps", updateCVars, "TFA")
cvars.AddChangeCallback("sv_tfa_ballistics_mindist", updateCVars, "TFA")
cvars.AddChangeCallback("sv_tfa_ballistics_custom_gravity", updateCVars, "TFA")
cvars.AddChangeCallback("sv_tfa_ballistics_custom_gravity_value", updateCVars, "TFA")
cvars.AddChangeCallback("sv_gravity", updateCVars, "TFA Ballistics")
updateCVars()

--client cvar code
local cv_receive, cv_tracers_style, cv_tracers_mp

if CLIENT then
	cv_receive = CreateClientConVar("cl_tfa_ballistics_mp", "1", true, false, "Receive bullet data from other players?")
	CreateClientConVar("cl_tfa_ballistics_fx_bullet", "1", true, false, "Display bullet models for each TFA ballistics bullet?")
	cv_tracers_style = CreateClientConVar("cl_tfa_ballistics_fx_tracers_style", "1", true, false, "Style of tracers for TFA ballistics? 0=disable,1=smoke")
	cv_tracers_mp = CreateClientConVar("cl_tfa_ballistics_fx_tracers_mp", "1", true, false, "Enable tracers for other TFA ballistics users?")
	CreateClientConVar("cl_tfa_ballistics_fx_tracers_adv", "1", true, false, "Enable advanced tracer calculations for other users? This corrects smoke trail to their barrel")
end

--utility func
local function Remap(inp, u, v, x, y)
	return (inp - u) / (v - u) * (y - x) + x
end

--Accessors
local CopyTable = table.Copy

function TFA.Ballistics.Bullets:Add(bulletStruct, originalBulletData)
	local bullet = TFA.Ballistics:Bullet(bulletStruct)
	bullet.bul = CopyTable(originalBulletData or bullet.bul)
	bullet.last_update = CurTime() - TFA.FrameTime()

	table.insert(self.bullet_registry, bullet)

	bullet:_setup()

	if SERVER and game.GetTimeScale() > 0.99 then
		-- always update bullet since they are being added from predicted hook
		bullet:Update(CurTime())
	end
end

function TFA.Ballistics.Bullets:Update(ply)
	--local delta = TimeScale(SysTime() - (self.lastUpdate or (SysTime() - FrameTime())))
	local delta = CurTime()

	--self.lastUpdate = SysTime()
	local toremove
	local lply = CLIENT and LocalPlayer()

	for i, bullet in ipairs(self.bullet_registry) do
		if bullet.delete then
			if not toremove then
				toremove = {}
			end

			table.insert(toremove, i)
		elseif not ply and not bullet.playerOwned or CLIENT and bullet.owner ~= lply or ply == bullet.owner then
			for _ = 1, TFA.Ballistics.SubSteps do
				bullet:Update(delta)
			end
		end
	end

	if toremove then
		for i = #toremove, 1, -1 do
			table.remove(self.bullet_registry, toremove[i])
		end
	end
end

function TFA.Ballistics:AutoDetectVelocity(damage)
	local lutMin, lutMax, LUT, DMGs
	LUT = self.DamageVelocityLUT
	DMGs = table.GetKeys(LUT)
	table.sort(DMGs)

	for _, v in ipairs(DMGs) do
		if v < damage then
			lutMin = v
		elseif lutMin then
			lutMax = v
			break
		end
	end

	if not lutMax then
		lutMax = DMGs[#DMGs]
		lutMin = DMGs[#DMGs - 1]
	elseif not lutMin then
		lutMin = DMGs[1]
		lutMax = DMGs[2]
	end

	return Remap(damage, lutMin, lutMax, LUT[lutMin], LUT[lutMax])
end

function TFA.Ballistics:ShouldUse(wep)
	if not IsValid(wep) or not wep.IsTFAWeapon then
		return false
	end

	local shouldUse = wep:GetStatL("UseBallistics")

	if shouldUse == nil then
		if wep:GetStatL("TracerPCF") then
			return false
		end

		return self.Enabled
	else
		return shouldUse
	end
end

local sv_tfa_recoil_legacy = GetConVar("sv_tfa_recoil_legacy")

function TFA.Ballistics:FireBullets(wep, bulletStruct, angIn, bulletOverride)
	if not IsValid(wep) then return end
	if not IsValid(wep:GetOwner()) then return end

	local vel

	if bulletStruct.Velocity then
		vel = bulletStruct.Velocity
	elseif wep.GetStat and wep:GetStatL("Primary.Velocity") then
		vel = wep:GetStatL("Primary.Velocity") * TFA.Ballistics.UnitScale
	elseif wep.Primary and wep.Primary.Velocity then
		vel = wep.Primary.Velocity * TFA.Ballistics.UnitScale
	elseif wep.Velocity then
		vel = wep.Velocity * TFA.Ballistics.UnitScale
	else
		local dmg

		if wep.GetStat and wep:GetStatL("Primary.Damage") then
			dmg = wep:GetStatL("Primary.Damage")
		else
			dmg = wep.Primary.Damage or wep.Damage or 30
		end

		vel = TFA.Ballistics:AutoDetectVelocity(dmg) * TFA.Ballistics.UnitScale
	end

	vel = vel * (TFA.Ballistics.VelocityMultiplier or 1)

	local oldNum = bulletStruct.Num
	bulletStruct.Num = 1
	bulletStruct.IsBallistics = true

	local owner = wep:GetOwner()
	local isnpc = owner:IsNPC()
	local ac = bulletStruct.Spread
	local sharedRandomSeed = "Ballistics" .. CurTime()

	for i = 1, oldNum do
		local ang

		if angIn then
			ang = angIn
		else
			ang = owner:GetAimVector():Angle()

			if sv_tfa_recoil_legacy:GetBool() and not isnpc then
				ang:Add(owner:GetViewPunchAngles())
			else
				ang.p = ang.p + wep:GetViewPunchP()
				ang.y = ang.y + wep:GetViewPunchY()
			end
		end

		if not angIn then
			ang:RotateAroundAxis(ang:Up(), util.SharedRandom(sharedRandomSeed, -ac.x * 45, ac.x * 45, 0 + i))
			ang:RotateAroundAxis(ang:Right(), util.SharedRandom(sharedRandomSeed, -ac.y * 45, ac.y * 45, 1 + i))
		end

		local struct = {
			owner = owner, --used for dmginfo SetAttacker
			inflictor = wep, --used for dmginfo SetInflictor
			damage = bulletStruct.Damage, --floating point number representing inflicted damage
			force = bulletStruct.Force,
			pos = bulletOverride and bulletStruct.Src or owner:GetShootPos(), --b.Src, --vector representing current position
			velocity = (bulletOverride and bulletStruct.Dir or ang:Forward()) * vel, --b.Dir * vel, --vector representing movement velocity
			model = wep.BulletModel or bulletStruct.Model, --optional variable representing the given model
			smokeparticle = bulletStruct.SmokeParticle,
			customPosition = bulletStruct.CustomPosition or bulletOverride,
			IgnoreEntity = bulletStruct.IgnoreEntity
		}

		if CLIENT then
			if not struct.smokeparticle then
				struct.smokeparticle = TFA.Ballistics.TracerStyles[cv_tracers_style:GetInt()]
			end
		end

		self.Bullets:Add(struct, bulletStruct)

		if SERVER then
			net.Start(TFA.Ballistics.BulletCreationNetString)

			net.WriteEntity(struct.owner)
			net.WriteEntity(struct.inflictor)
			net.WriteFloat(struct.damage)
			net.WriteFloat(struct.force)
			net.WriteVector(struct.pos)

			net.WriteDouble(struct.velocity.x)
			net.WriteDouble(struct.velocity.y)
			net.WriteDouble(struct.velocity.z)

			net.WriteString(struct.model or '')
			net.WriteString(struct.smokeparticle or '')
			net.WriteBool(struct.customPosition == true)
			net.WriteEntity(struct.IgnoreEntity or NULL)

			net.WriteVector(bulletStruct.Src)
			net.WriteNormal(bulletStruct.Dir)
			net.WriteEntity(bulletStruct.Attacker)
			net.WriteVector(bulletStruct.Spread)
			net.WriteFloat(vel)

			if game.SinglePlayer() or isnpc then
				net.SendPVS(struct.pos)
			else
				net.SendOmit(owner)
			end
		end
	end
end

function TFA.Ballistics.Bullets:Render()
	for i = 1, #self.bullet_registry do
		self.bullet_registry[i]:Render()
	end
end

local sp = game.SinglePlayer()

--Netcode and Hooks
if CLIENT then
	net.Receive(TFA.Ballistics.BulletCreationNetString, function()
		if not sp and not cv_receive:GetBool() then return end

		local owner =           net.ReadEntity()
		local inflictor =       net.ReadEntity()
		local damage =          net.ReadFloat()
		local force =           net.ReadFloat()
		local pos =             net.ReadVector()
		local velocity =        Vector(net.ReadDouble(), net.ReadDouble(), net.ReadDouble())
		local model =           net.ReadString()
		local smokeparticle =   net.ReadString()
		local customPosition =  net.ReadBool()
		local IgnoreEntity =    net.ReadEntity()


		local Src =             net.ReadVector()
		local Dir =             net.ReadNormal()
		local Attacker =        net.ReadEntity()
		local Spread =          net.ReadVector()
		local Velocity =        net.ReadFloat()

		if not IsValid(owner) or not IsValid(inflictor) then return end

		if not cv_tracers_mp:GetBool() and owner ~= LocalPlayer() then
			smokeparticle = ""
		elseif smokeparticle == "" then
			smokeparticle = TFA.Ballistics.TracerStyles[cv_tracers_style:GetInt()]
		end

		local struct = {
			owner = owner,
			inflictor = inflictor,
			damage = damage,
			force = force,
			pos = pos,
			velocity = velocity,
			model = model ~= "" and model or nil,
			smokeparticle = smokeparticle,
			customPosition = customPosition,
			IgnoreEntity = IgnoreEntity,
		}

		local bulletStruct = {
			Damage = damage,
			Force = force,
			Num = 1,
			Src = Src,
			Dir = Dir,
			Attacker = Attacker,
			Spread = Spread,
			SmokeParticle = smokeparticle,
			CustomPosition = customPosition,
			Model = model ~= "" and model or nil,
			Velocity = Velocity,
			IsBallistics = true,
		}

		TFA.Ballistics.Bullets:Add(struct, bulletStruct)
	end)
end

-- SUNSET PERF 22/12/2026 : rien a faire tant qu'aucune balle simulee n'est en vol (presque toujours : balistique coupee), et c'etait
-- demande pour chaque joueur a chaque tick
local Balles = TFA.Ballistics.Bullets

if CLIENT then
	hook.Add("FinishMove", "TFABallisticsTick", function(self)
		if Balles.bullet_registry[1] ~= nil and IsFirstTimePredicted() then
			Balles:Update(self)
		end
	end)
else
	hook.Add("PlayerPostThink", "TFABallisticsTick", function(self)
		if Balles.bullet_registry[1] ~= nil then
			Balles:Update(self)
		end
	end)
end

hook.Add("Tick", "TFABallisticsTick", function()
	if Balles.bullet_registry[1] == nil then return end

	Balles:Update()

	if CLIENT and sp then
		TFA.Ballistics.Bullets:Update(LocalPlayer())
	end
end)

--Rendering
hook.Add("PostDrawOpaqueRenderables", "TFABallisticsRender", function()
	if Balles.bullet_registry[1] ~= nil then
		Balles:Render()
	end
end)
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_bodygroups.lua",[=[
local sp = game.SinglePlayer()

hook.Add("PlayerSwitchWeapon", "TFA_Bodygroups_PSW", function(ply, oldwep, wep)
	if not IsValid(wep) or not wep.IsTFAWeapon then return end

	timer.Simple(0, function()
		if not IsValid(ply) or ply:GetActiveWeapon() ~= wep then return end

		wep:ApplyViewModelModifications()

		if sp then
			wep:CallOnClient("ApplyViewModelModifications")
		end
	end)
end)
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_commands.lua",[=[
local function CreateReplConVar(cvarname, cvarvalue, description, ...)
	return CreateConVar(cvarname, cvarvalue, CLIENT and {FCVAR_REPLICATED} or {FCVAR_REPLICATED, FCVAR_ARCHIVE, FCVAR_NOTIFY}, description, ...)
end -- replicated only on clients, archive/notify on server

-- Shared Convars

if GetConVar("sv_tfa_soundscale") == nil then
	CreateReplConVar("sv_tfa_soundscale", "1", "Scale sound pitch in accordance to timescale?")
end

if GetConVar("sv_tfa_weapon_strip") == nil then
	CreateReplConVar("sv_tfa_weapon_strip", "0", "Allow the removal of empty weapons?")
end

if GetConVar("sv_tfa_spread_legacy") == nil then
	CreateReplConVar("sv_tfa_spread_legacy", "0", "Use legacy spread algorithms?")
end

if GetConVar("sv_tfa_cmenu") == nil then
	CreateReplConVar("sv_tfa_cmenu", "1", "Allow custom context menu?")
end

if GetConVar("sv_tfa_cmenu_key") == nil then
	CreateReplConVar("sv_tfa_cmenu_key", "-1", "Override the inspection menu key?  Uses the KEY enum available on the gmod wiki. -1 to not.")
end

if GetConVar("sv_tfa_range_modifier") == nil then
	CreateReplConVar("sv_tfa_range_modifier", "0.5", "This controls how much the range affects damage.  0.5 means the maximum loss of damage is 0.5.")
end

if GetConVar("sv_tfa_allow_dryfire") == nil then
	CreateReplConVar("sv_tfa_allow_dryfire", "1", "Allow dryfire?")
end

if GetConVar("sv_tfa_penetration_hardlimit") == nil then
	CreateReplConVar("sv_tfa_penetration_hardlimit", "100", "Max number of objects we can penetrate through.")
end

if GetConVar("sv_tfa_bullet_penetration_power_mul") == nil then
	CreateReplConVar("sv_tfa_bullet_penetration_power_mul", "1", "Power multiplier. 1 or 1.5 for CS 1.6 experience, 0.25 for semi-realistic behavior")
end

if GetConVar("sv_tfa_penetration_hitmarker") == nil then
	CreateReplConVar("sv_tfa_penetration_hitmarker", "1", "Should penetrating bullet send hitmarker to attacker?")
end

if GetConVar("sv_tfa_damage_multiplier") == nil then
	CreateReplConVar("sv_tfa_damage_multiplier", "1", "Multiplier for TFA base projectile damage.")
end

if GetConVar("sv_tfa_damage_multiplier_npc") == nil then
	CreateReplConVar("sv_tfa_damage_multiplier_npc", "1", "Multiplier for TFA base projectile damage for NPCs.")
end

if GetConVar("sv_tfa_damage_mult_min") == nil then
	CreateReplConVar("sv_tfa_damage_mult_min", "0.95", "This is the lower range of a random damage factor.")
end

if GetConVar("sv_tfa_damage_mult_max") == nil then
	CreateReplConVar("sv_tfa_damage_mult_max", "1.05", "This is the higher range of a random damage factor.")
end

if GetConVar("sv_tfa_melee_damage_npc") == nil then
	CreateReplConVar("sv_tfa_melee_damage_npc", "1", "Damage multiplier against NPCs using TFA Melees.")
end

if GetConVar("sv_tfa_melee_damage_ply") == nil then
	CreateReplConVar("sv_tfa_melee_damage_ply", "0.65", "Damage multiplier against players using TFA Melees.")
end

if GetConVar("sv_tfa_melee_blocking_timed") == nil then
	CreateReplConVar("sv_tfa_melee_blocking_timed", "1", "Enable timed blocking?")
end

if GetConVar("sv_tfa_melee_blocking_anglemult") == nil then
	CreateReplConVar("sv_tfa_melee_blocking_anglemult", "1", "Players can block attacks in an angle around their view.  This multiplies that angle.")
end

if GetConVar("sv_tfa_melee_blocking_deflection") == nil then
	CreateReplConVar("sv_tfa_melee_blocking_deflection", "1", "For weapons that can deflect bullets ( e.g. certain katans ), can you deflect bullets?  Set to 1 to enable for parries, or 2 for all blocks.")
end

if GetConVar("sv_tfa_melee_blocking_timed") == nil then
	CreateReplConVar("sv_tfa_melee_blocking_timed", "1", "Enable timed blocking?")
end

if GetConVar("sv_tfa_melee_blocking_stun_enabled") == nil then
	CreateReplConVar("sv_tfa_melee_blocking_stun_enabled", "1", "Stun NPCs on block?")
end

if GetConVar("sv_tfa_melee_blocking_stun_time") == nil then
	CreateReplConVar("sv_tfa_melee_blocking_stun_time", "0.65", "How long to stun NPCs on block.")
end

if GetConVar("sv_tfa_melee_doordestruction") == nil then
	CreateReplConVar("sv_tfa_melee_doordestruction", "1", "Allow players to bash open doors?")
end

if GetConVar("sv_tfa_door_respawn") == nil then
	CreateReplConVar("sv_tfa_door_respawn", "-1", "Time for doors to respawn; -1 for never.")
end

if GetConVar("sv_tfa_npc_randomize_atts") == nil then
	CreateReplConVar("sv_tfa_npc_randomize_atts", "1", "Randomize NPC's weapons attachments.")
end

local cv_dfc
if GetConVar("sv_tfa_default_clip") == nil then
	cv_dfc = CreateReplConVar("sv_tfa_default_clip", "-1", "How many clips will a weapon spawn with? Negative reverts to default values.")
else
	cv_dfc = GetConVar("sv_tfa_default_clip")
end

local function TFAUpdateDefaultClip()
	local dfc = cv_dfc:GetInt()
	local weplist = weapons.GetList()
	if not weplist or #weplist <= 0 then return end

	for _, v in pairs(weplist) do
		local cl = v.ClassName and v.ClassName or v
		local wep = weapons.GetStored(cl)

		if wep and (wep.IsTFAWeapon or string.find(string.lower(wep.Base and wep.Base or ""), "tfa")) then
			if not wep.Primary then
				wep.Primary = {}
			end

			if not wep.Primary.TrueDefaultClip then
				wep.Primary.TrueDefaultClip = wep.Primary.DefaultClip
			end

			if not wep.Primary.TrueDefaultClip then
				wep.Primary.TrueDefaultClip = 0
			end

			if dfc < 0 then
				wep.Primary.DefaultClip = wep.Primary.TrueDefaultClip
			else
				if wep.Primary.ClipSize and wep.Primary.ClipSize > 0 then
					wep.Primary.DefaultClip = wep.Primary.ClipSize * dfc
				else
					wep.Primary.DefaultClip = wep.Primary.TrueDefaultClip * 1
				end
			end
		end
	end
end

hook.Add("InitPostEntity", "TFADefaultClipPE", TFAUpdateDefaultClip)

if TFAUpdateDefaultClip then
	TFAUpdateDefaultClip()
end

--if GetConVar("sv_tfa_default_clip") == nil then

cvars.AddChangeCallback("sv_tfa_default_clip", function(convar_name, value_old, value_new)
	TFAUpdateDefaultClip()
end, "TFAUpdateDefaultClip")

local function sv_tfa_range_modifier()
	for k, v in ipairs(ents.GetAll()) do
		if v.IsTFAWeapon and v.Primary_TFA.RangeFalloffLUT_IsConverted then
			v.Primary_TFA.RangeFalloffLUT = nil
			v:AutoDetectRange()
		end
	end
end

cvars.AddChangeCallback("sv_tfa_range_modifier", sv_tfa_range_modifier, "TFA")

sv_tfa_range_modifier()

if CLIENT then
	hook.Add("InitPostEntity", "sv_tfa_range_modifier", sv_tfa_range_modifier)
end

--end
if GetConVar("sv_tfa_unique_slots") == nil then
	CreateReplConVar("sv_tfa_unique_slots", "1", "Give TFA-based Weapons unique slots? 1 for true, 0 for false. RESTART AFTER CHANGING.")
end

if GetConVar("sv_tfa_spread_multiplier") == nil then
	CreateReplConVar("sv_tfa_spread_multiplier", "1", "Increase for more spread, decrease for less.")
end

if GetConVar("sv_tfa_force_multiplier") == nil then
	CreateReplConVar("sv_tfa_force_multiplier", "1", "Arrow force multiplier (not arrow velocity, but how much force they give on impact).")
end

if GetConVar("sv_tfa_recoil_multiplier") == nil then
	CreateReplConVar("sv_tfa_recoil_multiplier", "1", "Recoil multiplier")
end

if GetConVar("sv_tfa_knockback_multiplier") == nil then
	CreateReplConVar("sv_tfa_knockback_multiplier", "1", "Knockback force multiplier")
end

if GetConVar("sv_tfa_dynamicaccuracy") == nil then
	CreateReplConVar("sv_tfa_dynamicaccuracy", "1", "Dynamic acuracy?  (e.g.more accurate on crouch, less accurate on jumping.")
end

if GetConVar("sv_tfa_ammo_detonation") == nil then
	CreateReplConVar("sv_tfa_ammo_detonation", "1", "Ammo Detonation?  (e.g. shoot ammo until it explodes) ")
end

if GetConVar("sv_tfa_ammo_detonation_mode") == nil then
	CreateReplConVar("sv_tfa_ammo_detonation_mode", "2", "Ammo Detonation Mode?  (0=Bullets,1=Blast,2=Mix) ")
end

if GetConVar("sv_tfa_ammo_detonation_chain") == nil then
	CreateReplConVar("sv_tfa_ammo_detonation_chain", "1", "Ammo Detonation Chain?  (0=Ammo boxes don't detonate other ammo boxes, 1 you can chain them together) ")
end

if GetConVar("sv_tfa_scope_gun_speed_scale") == nil then
	CreateReplConVar("sv_tfa_scope_gun_speed_scale", "0", "Scale player sensitivity based on player move speed?")
end

if GetConVar("sv_tfa_bullet_penetration") == nil then
	CreateReplConVar("sv_tfa_bullet_penetration", "1", "Allow bullet penetration?")
end

if GetConVar("sv_tfa_bullet_doordestruction") == nil then
	CreateReplConVar("sv_tfa_bullet_doordestruction", "1", "Allow to shoot down doors?")
end

if GetConVar("sv_tfa_bullet_doordestruction_keep") == nil then
	CreateReplConVar("sv_tfa_bullet_doordestruction_keep", "0", "Don't shoot door off hinges")
end

if GetConVar("sv_tfa_npc_burst") == nil then
	CreateReplConVar("sv_tfa_npc_burst", "0", "Whenever NPCs should fire in bursts like they do with HL2 weapons.")
end

if GetConVar("sv_tfa_bullet_ricochet") == nil then
	CreateReplConVar("sv_tfa_bullet_ricochet", "0", "Allow bullet ricochet?")
end

if GetConVar("sv_tfa_bullet_randomseed") == nil then
	CreateReplConVar("sv_tfa_bullet_randomseed", "0", "Populate extra seed serverside? This will cause spread to be out of sync with server!")
end

if GetConVar("sv_tfa_debug") == nil then
	CreateReplConVar("sv_tfa_debug", "0", "Enable debug mode?")
end

if GetConVar("sv_tfa_holdtype_dynamic") == nil then
	CreateReplConVar("sv_tfa_holdtype_dynamic", "1", "Allow dynamic holdtype?")
end

if GetConVar("sv_tfa_arrow_lifetime") == nil then
	CreateReplConVar("sv_tfa_arrow_lifetime", "30", "Arrow lifetime.")
end

if GetConVar("sv_tfa_worldmodel_culldistance") == nil then
	CreateReplConVar("sv_tfa_worldmodel_culldistance", "-1", "-1 to leave unculled.  Anything else is feet*16.")
end

if GetConVar("sv_tfa_reloads_legacy") == nil then
	CreateReplConVar("sv_tfa_reloads_legacy", "0", "Enable legacy-style reloading?")
end

if GetConVar("sv_tfa_recoil_legacy") == nil then
	CreateReplConVar("sv_tfa_recoil_legacy", "0", "Enable legacy-style recoil? This will cause prediction issues in multiplayer. Always disabled for NPCs!")
end

if GetConVar("sv_tfa_recoil_mul_p") == nil then
	CreateReplConVar("sv_tfa_recoil_mul_p", "1", "Pitch kick multiplier for recoil")
end

if GetConVar("sv_tfa_recoil_mul_y") == nil then
	CreateReplConVar("sv_tfa_recoil_mul_y", "1", "Yaw kick multiplier for recoil")
end

if GetConVar("sv_tfa_recoil_mul_p_npc") == nil then
	CreateReplConVar("sv_tfa_recoil_mul_p_npc", "1", "Pitch kick multiplier for recoil for NPCs")
end

if GetConVar("sv_tfa_recoil_mul_y_npc") == nil then
	CreateReplConVar("sv_tfa_recoil_mul_y_npc", "1", "Yaw kick multiplier for recoil for NPCs")
end

if GetConVar("sv_tfa_recoil_viewpunch_mul") == nil then
	CreateReplConVar("sv_tfa_recoil_viewpunch_mul", "1", "Multiplier for viewpunch recoil (visual viewmodel recoil)")
end

if GetConVar("sv_tfa_recoil_eyeangles_mul") == nil then
	CreateReplConVar("sv_tfa_recoil_eyeangles_mul", "1", "Multiplier for eye angles recoil (real angle change recoil)")
end

if GetConVar("sv_tfa_fx_penetration_decal") == nil then
	CreateReplConVar("sv_tfa_fx_penetration_decal", "1", "Enable decals on the other side of a penetrated object?")
end

local cv_ironsights = GetConVar("sv_tfa_ironsights_enabled")

if cv_ironsights == nil then
	cv_ironsights = CreateReplConVar("sv_tfa_ironsights_enabled", "1", "Enable ironsights? Disabling this still allows scopes.")
end

local is_stats = {
	["data.ironsights"] = 0,
	["Secondary.IronSightsEnabled"] = false,
}

-- SUNSET PERF 22/12/2026 : stats que ce hook peut changer (voir common/stat.lua, LECTURE DIRECTE)
SUNSET_TFA_STATS_HOOK = SUNSET_TFA_STATS_HOOK or {}
SUNSET_TFA_STATS_HOOK["TFA_IronsightsConVarToggle"] = is_stats

hook.Add("TFA_GetStat", "TFA_IronsightsConVarToggle", function(wep, stat, val)
	-- SUNSET PERF 24/09/2026 : test de table d'abord (appele a CHAQUE GetStatL,
	-- des centaines de fois par tick) ; IsValid seulement pour les 2 stats concernees.
	if is_stats[stat] == nil or not IsValid(wep) then return end

	if not cv_ironsights:GetBool() and not wep:GetStatRawL("Scoped") and not wep:GetStatRawL("Scoped_3D") then
		return is_stats[stat]
	end
end)

if GetConVar("sv_tfa_sprint_enabled") == nil then
	CreateReplConVar("sv_tfa_sprint_enabled", "1", "Enable sprinting? Disabling this allows shooting while IN_SPEED.")
end

if GetConVar("sv_tfa_reloads_enabled") == nil then
	CreateReplConVar("sv_tfa_reloads_enabled", "1", "Enable reloading? Disabling this allows shooting from ammo pool.")
end

if GetConVar("sv_tfa_attachments_enabled") == nil then
	CreateReplConVar("sv_tfa_attachments_enabled", "1", "Display attachment picker?")
end

if GetConVar("sv_tfa_attachments_alphabetical") == nil then
	CreateReplConVar("sv_tfa_attachments_alphabetical", "0", "Override weapon attachment order to be alphabetical.")
end

if GetConVar("sv_tfa_jamming") == nil then
	CreateReplConVar("sv_tfa_jamming", "1", "Enable jamming mechanics?")
end

if GetConVar("sv_tfa_jamming_mult") == nil then
	CreateReplConVar("sv_tfa_jamming_mult", "1", "Multiply jam chance by this value. You really should modify sv_tfa_jamming_factor_inc rather than this.")
end

if GetConVar("sv_tfa_jamming_factor") == nil then
	CreateReplConVar("sv_tfa_jamming_factor", "1", "Multiply jam factor by this value")
end

if GetConVar("sv_tfa_jamming_factor_inc") == nil then
	CreateReplConVar("sv_tfa_jamming_factor_inc", "1", "Multiply jam factor gain by this value")
end

if GetConVar("sv_tfa_nearlyempty") == nil then
	CreateReplConVar("sv_tfa_nearlyempty", "1", "Enable nearly-empty sounds")
end

if GetConVar("sv_tfa_fixed_crosshair") == nil then
	CreateReplConVar("sv_tfa_fixed_crosshair", "0", "Fix crosshair position on center of the screen (CS:GO style)")
end

if GetConVar("sv_tfa_crosshair_showplayer") == nil then
	CreateReplConVar("sv_tfa_crosshair_showplayer", "1", "Crosshair team color option reveals players")
end

if GetConVar("sv_tfa_crosshair_showplayerteam") == nil then
	CreateReplConVar("sv_tfa_crosshair_showplayerteam", engine.ActiveGamemode() == "terrortown" and "0" or "1", "Crosshair team color option reveals players's team")
end

if GetConVar("sv_tfa_weapon_weight") == nil then
	CreateReplConVar("sv_tfa_weapon_weight", "1", "Disabling this WILL break certain SWEPs and Mechanics. You were warned.")
end

if GetConVar("sv_tfa_fov_sprintmod") == nil then
	CreateReplConVar("sv_tfa_fov_sprintmod", "1", "Enable sprint FOV modification")
end

if GetConVar("sv_tfa_first_draw_anim_enabled") == nil then
	CreateReplConVar("sv_tfa_first_draw_anim_enabled", "1", "Enable first draw animation")
end
]=])

