-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_a9c0a75b5b36.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_zero_weed/lua/","zgo2/util/sh_sounds.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/


// DoobyTable
zclib.Sound.List["zgo2_grab_weed"] = {
	paths = {"zgo2/doobytable/grab_weed.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

zclib.Sound.List["zgo2_grab_paper"] = {
	paths = {"zgo2/doobytable/grab_paper.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}
zclib.Sound.List["zgo2_paper_close"] = {
	paths = {"zgo2/doobytable/paper_close.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}
zclib.Sound.List["zgo2_paper_open"] = {
	paths = {"zgo2/doobytable/paper_open.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}

zclib.Sound.List["zgo2_grinder_open"] = {
	paths = {"zgo2/doobytable/grinder_open.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}
zclib.Sound.List["zgo2_grinder_close"] = {
	paths = {"zgo2/doobytable/grinder_close.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}
zclib.Sound.List["zgo2_grinder_grind"] = {
	paths = {"zgo2/doobytable/grinder_grind.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}

zclib.Sound.List["zgo2_joint_foldstage"] = {
	paths = {"zgo2/doobytable/joint_fold01.wav","zgo2/doobytable/joint_fold02.wav","zgo2/doobytable/joint_fold03.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}
zclib.Sound.List["zgo2_joint_fold_finish"] = {
	paths = {"zgo2/doobytable/joint_fold_finish.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}



                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

// Joint
sound.Add({
	name = "zgo2_joint_loop",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 60,
	pitch = {100, 100},
	sound = {"zgo2/joint/joint_loop.wav"}
})
zclib.Sound.List["zgo2_joint_start"] = {
	paths = {"zgo2/joint/joint_start.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}
zclib.Sound.List["zgo2_joint_stop"] = {
	paths = {"zgo2/joint/joint_stop.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}



// Sniff Swep
zclib.Sound.List["zgo2_sniff"] = {
	paths = {"zgo2/sniff01.wav","zgo2/sniff02.wav"},
	lvl = 60,
	pitchMin = 95,
	pitchMax = 105,
	pref_volume = 1
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

// Clipper
sound.Add({
    name = "zgo2_grind_empty",
    channel = CHAN_STATIC,
    volume = 1,
    level = 55,
    pitch = {100, 100},
    sound = {"zgo2/grind_loop03.wav"}
})

sound.Add({
	name = "zgo2_grind_weed",
	channel = CHAN_STATIC,
	volume = 1,
	level = 55,
	pitch = { 100, 100 },
	sound = { "zgo2/grind_weed_loop.wav"}
})

// Packer
sound.Add({
	name = "zgo2_press_weed",
	channel = CHAN_STATIC,
	volume = 1,
	level = 50,
	pitch = { 100, 100 },
	sound = { "plats/elevator_move_loop2.wav"}
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

// Generator
sound.Add({
	name = "zgo2_generator_refill",
	channel = CHAN_STATIC,
	volume = 1,
	level = 50,
	pitch = { 100, 100 },
	sound = { "zgo2/generator_refill.wav"}
})

// Crate
sound.Add({
	name = "zgo2_crate_addweed",
	channel = CHAN_STATIC,
	volume = 1,
	level = 55,
	pitch = { 100, 100 },
	sound = { "player/footsteps/grass1.wav", "player/footsteps/grass2.wav", "player/footsteps/grass3.wav", "player/footsteps/grass4.wav" }
})


zclib.Sound.List["zgo2_dirt"] = {
	paths = {
		"player/footsteps/gravel1.wav",
		"player/footsteps/gravel2.wav",
		"player/footsteps/gravel3.wav",
		"player/footsteps/gravel4.wav",
	},
	lvl = 45,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["zgo2_water"] = {
	paths = {
		"ambient/water/water_splash1.wav",
		"ambient/water/water_splash2.wav",
		"ambient/water/water_splash3.wav"
	},
	lvl = 45,
	pitchMin = 100,
	pitchMax = 100
}


sound.Add({
	name = "zgo2_bulb_burnout",
	channel = CHAN_STATIC,
	volume = 1,
	level = 65,
	pitch = { 100, 100 },
	sound = { "weapons/physcannon/superphys_small_zap1.wav", "weapons/physcannon/superphys_small_zap2.wav", "weapons/physcannon/superphys_small_zap3.wav", "weapons/physcannon/superphys_small_zap4.wav", }
})



sound.Add({
	name = "zgo2_generator_loop",
	channel = CHAN_STATIC,
	volume = 0.5,
	level = 55,
	pitch = { 100, 100 },
	sound = { "zgo2/generator_running.wav"}
})
sound.Add({
	name = "zgo2_generator_stop",
	channel = CHAN_STATIC,
	volume = 0.5,
	level = 55,
	pitch = { 100, 100 },
	sound = { "zgo2/generator_stop.wav"}
})
sound.Add({
	name = "zgo2_generator_start_sucess",
	channel = CHAN_STATIC,
	volume = 0.5,
	level = 55,
	pitch = { 100, 100 },
	sound = { "zgo2/generator_start_sucess.wav"}
})
sound.Add({
	name = "zgo2_generator_start_fail",
	channel = CHAN_STATIC,
	volume = 0.5,
	level = 55,
	pitch = { 100, 100 },
	sound = { "zgo2/generator_start_fail.wav"}
})


sound.Add({
	name = "zgo2_jar_place",
	channel = CHAN_STATIC,
	volume = 1,
	level = 65,
	pitch = { 100, 100 },
	sound = {
		"physics/glass/glass_sheet_impact_soft1.wav",
		"physics/glass/glass_sheet_impact_soft2.wav",
		"physics/glass/glass_sheet_impact_soft3.wav",
	}
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

sound.Add({
	name = "zgo2_map_background_ambient",
	channel = CHAN_STATIC,
	volume = 0.5,
	level = 65,
	pitch = { 100, 100 },
	sound = { "zgo2/map_background_ambient.wav"}
})

sound.Add({
	name = "zgo2_map_marketplace_ambient",
	channel = CHAN_STATIC,
	volume = 0.1,
	level = 65,
	pitch = { 100, 100 },
	sound = { "zgo2/map_marketplace_ambient.wav"}
})

zclib.Sound.List["zgo2_plug"] = {
	paths = {
		"zgo2/plug/plug01.wav",
		"zgo2/plug/plug03.wav",
		"zgo2/plug/plug07.wav",
		"zgo2/plug/plug08.wav",
		"zgo2/plug/plug11.wav",
		"zgo2/plug/plug13.wav",
		"zgo2/plug/plug15.wav",
	},
	lvl = 65,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["zgo2_install"] = {
	paths = { "ambient/energy/spark1.wav", "ambient/energy/spark2.wav", "ambient/energy/spark3.wav", },
	lvl = 65,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["zgo2_bulb"] = {
	paths = {
		"zgo2/bulb/bulb01.wav",
		"zgo2/bulb/bulb02.wav",
		"zgo2/bulb/bulb03.wav",
		"zgo2/bulb/bulb04.wav",
		"zgo2/bulb/bulb05.wav",
	},
	lvl = 55,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["zgo2_plant_cut"] = {
	paths = {
		"zgo2/plant_cut01.wav",
		"zgo2/plant_cut02.wav",
		"zgo2/plant_cut03.wav",
		"zgo2/plant_cut04.wav",
	},
	lvl = 55,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["zgo2_leaf_rustling"] = {
	paths = {
		//"zgo2/leaf/leaf01.wav",
		"zgo2/leaf/leaf02.wav",
		"zgo2/leaf/leaf03.wav",
		"zgo2/leaf/leaf04.wav",
		"zgo2/leaf/leaf05.wav",
		"zgo2/leaf/leaf06.wav",
	},
	lvl = 65,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["zgo2_plant_hang"] = {
	paths = {
		"zgo2/plant_hang.wav",
	},
	lvl = 65,
	pitchMin = 100,
	pitchMax = 100
}

// Generic
sound.Add({
	name = "zgo2_cough",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 60,
	pitch = {90, 110},
	sound = {"zgo2/bong/cough.wav"}
})

// Bong
sound.Add({
	name = "zgo2_igniter_lit",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 60,
	pitch = {100, 100},
	sound = {"zgo2/bong/igniter_lit.wav"}
})
sound.Add({
	name = "zgo2_bong_end",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 60,
	pitch = {100, 100},
	sound = {"zgo2/bong/bong_end.wav"}
})
sound.Add({
	name = "zgo2_bong_loop",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 60,
	pitch = {100, 100},
	sound = {"zgo2/bong/bong_loop.wav"}
})
zclib.Sound.List["zgo2_bong_exhale_short"] = {
	paths = {"zgo2/bong/bong_exhale_short.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}
zclib.Sound.List["zgo2_bong_exhale_mid"] = {
	paths = {"zgo2/bong/bong_exhale_mid.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}
zclib.Sound.List["zgo2_bong_exhale_long"] = {
	paths = {"zgo2/bong/bong_exhale_long.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}



sound.Add({
	name = "zgo2_lamp_sodium_loop",
	channel = CHAN_STATIC,
	volume = 1,
	level = 45,
	pitch = { 100, 100 },
	sound = { "zgo2/lamp_sodium_loop.wav"}
})

sound.Add({
	name = "zgo2_lamp_led_loop",
	channel = CHAN_STATIC,
	volume = 1,
	level = 50,
	pitch = { 100, 100 },
	sound = { "zgo2/lamp_led_loop.wav"}
})

sound.Add({
	name = "zgo2_pump_loop",
	channel = CHAN_STATIC,
	volume = 1,
	level = 50,
	pitch = { 100, 100 },
	sound = { "zgo2/pump_loop.wav"}
})

sound.Add({
	name = "zgo2_clipper_weed_output",
	channel = CHAN_STATIC,
	volume = 1,
	level = 60,
	pitch = { 100, 100 },
	sound = { "zgo2/clipper_weed_output.wav"}
})


sound.Add({
	name = "zgo2_Splicer_loop",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 50,
	pitch = {100, 100},
	sound = {"npc/scanner/combat_scan_loop6.wav"}
})


// Muffin
zclib.Sound.List["zgo2_muffin_eat"] = {
	paths = {"zgo2/muffin_eat.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}



// Cooking
zclib.Sound.List["zgo2_cooking_dough"] = {
	paths = {"zgo2/cooking/cooking_dough.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}
zclib.Sound.List["zgo2_cooking_flour"] = {
	paths = {"zgo2/cooking/cooking_flour.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}
zclib.Sound.List["zgo2_mixer_close"] = {
	paths = {"zgo2/cooking/mixer_close.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}
sound.Add({
	name = "zgo2_mixer_loop",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 60,
	pitch = {100, 100},
	sound = {"zgo2/cooking/mixer_loop.wav"}
})
zclib.Sound.List["zgo2_mixer_open"] = {
	paths = {"zgo2/cooking/mixer_open.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}
zclib.Sound.List["zgo2_mixerbowl_add"] = {
	paths = {"zgo2/cooking/mixerbowl_add.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}
zclib.Sound.List["zgo2_mixerbowl_remove"] = {
	paths = {"zgo2/cooking/mixerbowl_remove.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}
zclib.Sound.List["zgo2_oven_close"] = {
	paths = {"zgo2/cooking/oven_close.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}
zclib.Sound.List["zgo2_oven_open"] = {
	paths = {"zgo2/cooking/oven_open.wav"},
	lvl = 60,
	pitchMin = 100,
	pitchMax = 100,
	pref_volume = 1
}
sound.Add({
	name = "zgo2_oven_loop",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 60,
	pitch = {100, 100},
	sound = {"zgo2/cooking/oven_loop.wav"}
})
]=])
A("addons/gms_zero_weed/lua/","zgo2/util/sh_util.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.util = zgo2.util or {}

// The render distance for ui
zgo2.util.RenderDistance_UI = 300

// A quick list for all the classes
zgo2.util.ClassList = {}
zgo2.util.ClassList["zgo2_clipper"] = true
zgo2.util.ClassList["zgo2_crate"] = true
zgo2.util.ClassList["zgo2_dryline"] = true
zgo2.util.ClassList["zgo2_generator"] = true
zgo2.util.ClassList["zgo2_lamp"] = true
zgo2.util.ClassList["zgo2_pot"] = true
zgo2.util.ClassList["zgo2_pump"] = true
zgo2.util.ClassList["zgo2_rack"] = true
zgo2.util.ClassList["zgo2_seed"] = true
zgo2.util.ClassList["zgo2_tent"] = true
zgo2.util.ClassList["zgo2_watertank"] = true
zgo2.util.ClassList["zgo2_battery"] = true
zgo2.util.ClassList["zgo2_bulb"] = true
zgo2.util.ClassList["zgo2_fuel"] = true
zgo2.util.ClassList["zgo2_jar"] = true
zgo2.util.ClassList["zgo2_logbook"] = true
zgo2.util.ClassList["zgo2_motor"] = true
zgo2.util.ClassList["zgo2_soil"] = true
zgo2.util.ClassList["zgo2_packer"] = true
zgo2.util.ClassList["zgo2_weedblock"] = true
zgo2.util.ClassList["zgo2_jarcrate"] = true
zgo2.util.ClassList["zgo2_doobytable"] = true
zgo2.util.ClassList["zgo2_splicer"] = true
zgo2.util.ClassList["zgo2_baggy"] = true

zgo2.util.ClassList["zgo2_palette"] = true
zgo2.util.ClassList["zgo2_edible"] = true
zgo2.util.ClassList["zgo2_backmix"] = true
zgo2.util.ClassList["zgo2_oven"] = true
zgo2.util.ClassList["zgo2_mixer"] = true
zgo2.util.ClassList["zgo2_mixerbowl"] = true

zgo2.util.ClassList["zgo2_seedlibary"] = true

function zgo2.Print(msg)
	MsgC(Color(95, 194, 56), "[Zero´s GrowOP 2] -> ", Color(255, 255, 255), msg .. "\n")
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

function zgo2.util.ColorToHSV(col, h_mul, s_mul, v_mul)
	local h, s, v = ColorToHSV(col)

	return HSVToColor(h * h_mul, s * s_mul, v * v_mul)
end

/*
	Pushes a drawn texture inside a render target and returns that
*/
function zgo2.util.PushTexture(r,g,b,a,MatID,OnPush)


	local rt_target = GetRenderTargetEx(MatID, zgo2.config.RenderTargetSize, zgo2.config.RenderTargetSize,RT_SIZE_NO_CHANGE,MATERIAL_RT_DEPTH_ONLY,bit.bor(2,512,8192,67108864),0,IMAGE_FORMAT_BGRA8888)

	local mat = Matrix()
	render.SuppressEngineLighting(true)

	render.PushRenderTarget(rt_target)

		render.ClearDepth()
		render.Clear(r, g, b, a, true, true)

		render.OverrideAlphaWriteEnable(true, true)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

			render.UpdateRefractTexture()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

			cam.Start2D()
				cam.PushModelMatrix(mat)

					// I like to believe this actully does make the final texture look smoother and ye i know this is not antialiasing
					render.PushFilterMag( TEXFILTER.ANISOTROPIC )
					render.PushFilterMin( TEXFILTER.ANISOTROPIC )

					pcall(OnPush)

					render.PopFilterMag()
					render.PopFilterMin()

				cam.PopModelMatrix()
			cam.End2D()

			render.UpdateRefractTexture()

		render.OverrideAlphaWriteEnable(false)
	render.PopRenderTarget()

	render.SuppressEngineLighting(false)

	return rt_target
end

if CLIENT then
	// SUNSET PERF 22/12/2026 : textures peintes (bongs, pots, effet d'ecran) refaites toutes les 30 s au plus au lieu de
	// chaque seconde. Cle = la table de config (une config modifiee cree une nouvelle table, donc refaite tout de suite).
	// Tout est oublie quand la carte graphique a pu perdre les textures (retour dans le jeu, changement de resolution).
	local NextBuild = setmetatable({}, { __mode = "k" })
	function zgo2.util.NeedMaterialBuild(data)
		return RealTime() >= (NextBuild[data] or 0)
	end

	// Sans image (ou image pas encore telechargee) : nouvel essai au bout d'une seconde, comme avant
	function zgo2.util.MaterialBuilt(data, url)
		local ready = not url or url == "" or url == " " or zclib.Imgur.CachedMaterials[tostring(url)]
		NextBuild[data] = RealTime() + (ready and 30 or 1)
	end

	function zgo2.util.ResetMaterialBuild()
		for k, _ in pairs(NextBuild) do NextBuild[k] = nil end
	end

	local WasAway = false
	timer.Create("zgo2_material_focus", 1, 0, function()
		if not system.HasFocus() then
			WasAway = true
		elseif WasAway then
			WasAway = false
			zgo2.util.ResetMaterialBuild()
		end
	end)
	hook.Add("OnScreenSizeChanged", "zgo2_material_resolution", function() zgo2.util.ResetMaterialBuild() end)
end

/*
	Creates a UI Bar with the specified icon, color and progress
*/
function zgo2.util.DrawBar(w,h,icon, color,x, y, progress)

	draw.RoundedBox(15 * zclib.hM,x + -w/2, y, w, h, zclib.colors[ "black_a200" ])
	draw.RoundedBox(15 * zclib.hM,x + -w/2, y, math.Clamp(w * progress,0,w), h, color)

	surface.SetDrawColor(zclib.colors[ "white_a100" ])
	surface.SetMaterial(icon)
	surface.DrawTexturedRectRotated(x + -(w / 2) + (h / 2), y + (h / 2), h, h, 0)
end

function zgo2.util.DrawButton(x, y, w, h, icon, color, hover)
	draw.RoundedBox(h / 2, x - w / 2, y - h / 2, w, h, color)

	surface.SetDrawColor(zclib.colors[ "white_a100" ])
	surface.SetMaterial(icon)
	surface.DrawTexturedRectRotated(x, y, w, h, 0)

	if hover then
		draw.RoundedBox(h / 2, x - w / 2, y - h / 2, w, h, zclib.colors[ "white_a100" ])
	end
end

/*
	Converts the sequential job id to the job command before saving
*/
function zgo2.util.ConvertJobIDToCommand(data)

	if not RPExtraTeams then return data end

	local function ConvertItem(dat)
		if not dat.jobs then return end
		local before = table.Copy(dat.jobs)
		dat.jobs = {}

		for k,v in pairs(before) do
			local jobid = tonumber(k)

			// Does this job exist?
			if jobid and isnumber(jobid) and RPExtraTeams[jobid] then

				// Convert it
				dat.jobs[ RPExtraTeams[ jobid ].command ] = true
			end
		end
		return dat
	end

	// Is the data a single item or a list of items?
	if data.jobs then

		// Convert single item
		data = ConvertItem(data)
	else
		// Convert list
		for itm_id,itm_data in pairs(data) do
			itm_data = ConvertItem(itm_data)
		end
	end

	return data
end

/*
	Converts the job command to its job id after loading
*/
function zgo2.util.ConvertJobCommandToJobID(data)

	local function ConvertItem(dat)
		if not dat.jobs then return end
		local before = table.Copy(dat.jobs)

		dat.jobs = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

		for k,v in pairs(before) do
			if not k then continue end

			if isnumber(k) then
				dat.jobs[k] = true
				continue
			end

			// Does this job exist?
			if not k or not isstring(k) then continue end

			// Returns the job data and id from the provided job command
			local _,jobID = DarkRP.getJobByCommand(k)

			if not jobID then
				continue
			end

			// Convert it
			dat.jobs[jobID] = true
		end
		return dat
	end
	if not DarkRP then return data end
	// Is the data a single item or a list of items?
	if data.jobs then

		// Convert single item
		data = ConvertItem(data)
	else
		// Convert list
		for itm_id,itm_data in pairs(data) do
			itm_data = ConvertItem(itm_data)
		end
	end

	return data
end

/*
	Asks for confirmation on the first call
	Executes the action on the second call
	Resets after 2 seconds
*/
local HasCalled = false
local LastCall = 0
function zgo2.util.ConfirmAction(ply,action)
	if HasCalled and CurTime() > (LastCall + 2) then
		HasCalled = false
	end

	if not HasCalled then
		LastCall = CurTime()
		HasCalled = true
		zclib.Notify(ply, "Click again to confirm this action.", 0)
	else
		HasCalled = false
		pcall(action)
	end
end

/*
	Small utility function to create a lua emitter particle explosion
*/
local gravity = Vector(0, 0, -300)
function zgo2.util.ParticleExplosion(pos,scale,count,force,GetParticlePath)
	local LeafEmitter = ParticleEmitter( pos , true )
	if not LeafEmitter or not LeafEmitter:IsValid() then return end

	for i = 1,count do
		local particle = LeafEmitter:Add(GetParticlePath(), pos)
		particle:SetVelocity(VectorRand(-80,80) * force)
		particle:SetVelocityScale( true )

		particle:SetAngles(Angle(-90,math.Rand(0, 360),0))
		particle:SetAngleVelocity(Angle(0,math.Rand(0, 360),0))

		particle:SetDieTime(math.Rand(2, 9))

		local size = scale * math.Rand(1, 3)
		particle:SetStartSize(size)
		particle:SetEndSize(size)

		particle:SetCollide(true)
		particle:SetBounce(0.1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

		particle:SetGravity(gravity)
		particle:SetAirResistance(1)
	end

	LeafEmitter:Finish()
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/watertank/cl_watertank.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Watertank = zgo2.Watertank or {}
zgo2.Watertank.List = zgo2.Watertank.List or {}

/*

	Watertanks provide water and refill over time

*/
function zgo2.Watertank.Initialize(Watertank)
	Watertank:DrawShadow(false)
	Watertank:DestroyShadow()

	timer.Simple(0.2, function()
		if IsValid(Watertank) then
			Watertank.m_Initialized = true
		end
	end)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*
	Draw ui
*/
function zgo2.Watertank.OnDraw(Watertank)
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(Watertank:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end

	local UIPos = zgo2.Watertank.GetUIPos(Watertank)
	cam.Start3D2D(Watertank:LocalToWorld(UIPos.vec), Watertank:LocalToWorldAngles(UIPos.ang), UIPos.scale)
		zgo2.util.DrawBar(800, 160, zclib.Materials.Get("zgo2_icon_water"), zclib.colors[ "blue02" ],0, 0, (1 / zgo2.Watertank.GetCapacity(Watertank)) * Watertank:GetWater())
		draw.SimpleText(Watertank:GetWater(), zclib.GetFont("zclib_world_font_giant"), 0, 80, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

function zgo2.Watertank.OnThink(Watertank)
	zgo2.Watertank.List[Watertank] = true
end

net.Receive("zgo2.Watertank.Use", function(len)
    zclib.Debug_Net("zgo2.Watertank.Use", len)

    local watertank = net.ReadEntity()

	if not IsValid(watertank) then return end
	if string.sub(watertank:GetClass(),1,14) ~= "zgo2_watertank" then return end

	zgo2.Watertank.Use(watertank)
end)


local function GetShootTime(from,to)
    local traveltime = from:Distance(to)
    traveltime = traveltime / 500
    return traveltime
end

local BlueAlpha = Color(86, 114, 194,50)
local vec01 = Vector(0,0,25)
function zgo2.Watertank.Use(watertank)

	local ply = LocalPlayer()
	zclib.PointerSystem.Start(watertank, function()
		-- OnInit
		zclib.PointerSystem.Data.MainColor = zclib.colors[ "blue02" ]
		zclib.PointerSystem.Data.ActionName =  zgo2.language[ "Water" ]
		zclib.PointerSystem.Data.CancelName = zgo2.language["Cancel"]
	end, function()
		-- OnLeftClick
		local pot = zclib.PointerSystem.Data.HitEntity
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

		if zgo2.Watertank.GetUseWater(watertank) <= 0 then return end

		local toPos = IsValid(pot) and pot:GetPos() or zclib.PointerSystem.Data.Pos
		local traveltime = GetShootTime(watertank:GetPos(),toPos)

		if not zclib.util.InDistance(toPos,ply:GetPos(), 400)  then return end

		zclib.Sound.EmitFromPosition(watertank:GetPos(),"zgo2_water")

		zclib.ItemShooter.Add(watertank:GetPos() + vec01,toPos + vec01,traveltime,function(ent)
			ent:SetColor(zclib.colors["blue02"])
			ent:SetModel("models/hunter/misc/sphere025x025.mdl")
			ent:SetModelScale(1)
			ent:SetMaterial("models/props_combine/stasisshield_sheet")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

		end,"zgo2_water","zgo2_water","zgo2_water_tail",function(ent,pos)

			zclib.Effect.ParticleEffect("zgo2_water_explosion", pos, angle_zero, LocalPlayer())

			if not IsValid(watertank) then return end
			if not IsValid(pot) then pot = watertank end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

			net.Start("zgo2.Watertank.Use")
			net.WriteEntity(watertank)
			net.WriteEntity(pot)
			net.SendToServer()
		end)
	end, function()

		-- Update PreviewModel
		if IsValid(zclib.PointerSystem.Data.PreviewModel) then

			local ent = zclib.PointerSystem.Data.HitEntity

			if IsValid(ent) and ent:GetClass() == "zgo2_pot" and zclib.util.InDistance((watertank:GetPos() + ent:GetPos()) / 2,ply:GetPos(), 400) then
				zclib.PointerSystem.Data.MainColor = zclib.colors[ "blue02" ]
				zclib.PointerSystem.Data.PreviewModel:SetModel(ent:GetModel())
				zclib.PointerSystem.Data.PreviewModel:SetColor(BlueAlpha)
				zclib.PointerSystem.Data.PreviewModel:SetPos(ent:GetPos())
				zclib.PointerSystem.Data.PreviewModel:SetAngles(ent:GetAngles())
				zclib.PointerSystem.Data.PreviewModel:SetNoDraw(false)
				zclib.PointerSystem.Data.PreviewModel:SetModelScale(ent:GetModelScale() or 1)
			else
				zclib.PointerSystem.Data.PreviewModel:SetNoDraw(true)
				zclib.PointerSystem.Data.MainColor = zclib.colors[ "red01" ]
			end

		end
	end)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
]=])
A("addons/gms_zero_weed/lua/","zgo2/watertank/sh_watertank.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Watertank = zgo2.Watertank or {}
zgo2.Watertank.List = zgo2.Watertank.List or {}

/*
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	Watertanks provide water and refill over time
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

*/

/*
	Get the UniqueID
*/
function zgo2.Watertank.GetID(ListID)
    return zgo2.Watertank.GetData(ListID).uniqueid
end

/*
	Get the list id
*/
function zgo2.Watertank.GetListID(UniqueID)
    return zgo2.config.Watertanks_ListID[UniqueID] or 0
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

/*
	Get the Watertank config data
*/
function zgo2.Watertank.GetData(UniqueID)
    if UniqueID == nil then return end

    // If its a list id then lets return its data
    if zgo2.config.Watertanks[UniqueID] then return zgo2.config.Watertanks[UniqueID] end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

    // If its a uniqueid then lets get its list id and return the data
    local id = zgo2.Watertank.GetListID(UniqueID)
    if UniqueID and id and zgo2.config.Watertanks[id] then
        return zgo2.config.Watertanks[id]
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

/*
	Returns the plant name
*/
function zgo2.Watertank.GetName(UniqueID)
    local dat = zgo2.Watertank.GetData(UniqueID)
	if not dat then return "Unknown" end
	return dat.name or "Unknown"
end

/*
	Returns how much water the Watertank can hold
*/
function zgo2.Watertank.GetCapacity(Watertank)
	local dat = zgo2.Watertank.GetData(Watertank:GetWatertankID())
	return dat.Capacity or 2000
end

/*
	Returns how much power the Watertank produces per second
*/
function zgo2.Watertank.GetRefillRate(Watertank)
	local dat = zgo2.Watertank.GetData(Watertank:GetWatertankID())
	return dat.RefillRate or 3
end

/*
	Returns the position and scale for the UI
*/
function zgo2.Watertank.GetUIPos(Watertank)
	local dat = zgo2.Watertank.GetData(Watertank:GetWatertankID())
	return dat.UIPos or {
		vec = Vector(0,0,0),
		ang = Angle(0,0,0),
		scale = 0.1,
	}
end

/*
	How much water can we use
*/
function zgo2.Watertank.GetUseWater(Watertank)
	return math.Clamp(Watertank:GetWater(),0,zgo2.config.Watertank.UseAmount)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/weedblock/cl_weedblock.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Weedblock = zgo2.Weedblock or {}
zgo2.Weedblock.List = zgo2.Weedblock.List or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

/*

	Weedblocks can hold more weed then jars

*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

function zgo2.Weedblock.Initialize(Weedblock)
	Weedblock:DestroyShadow()

	timer.Simple(0.5, function()
		if IsValid(Weedblock) then
			Weedblock.m_Initialized = true
		end
	end)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

function zgo2.Weedblock.Think(Weedblock)
	if zgo2.Plant.UpdateMaterials[ Weedblock ] == nil then
		zgo2.Plant.UpdateMaterials[ Weedblock ] = true
	end
end

function zgo2.Weedblock.Draw(Weedblock)
	if not LocalPlayer().zgo2_Initialized then return end
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(Weedblock:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end

	if zclib.Entity.GetLookTarget() ~= Weedblock then return end

	local id = Weedblock:GetWeedID()
	if id and id > 0 then
		zgo2.HUD.Draw(Weedblock,function()
			local name = zgo2.Plant.GetName(id)
			local boxSize = zclib.util.GetTextSize(name, zclib.GetFont("zclib_world_font_medium")) * 1.2
			draw.RoundedBox(20, -boxSize/2,-190, boxSize, 130, zclib.colors["black_a200"])
			draw.SimpleText(name, zclib.GetFont("zclib_world_font_medium"), 0, -150, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(zgo2.config.Packer.Capacity .. zgo2.config.UoM, zclib.GetFont("zclib_world_font_medium"), 0, -100, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

			draw.SimpleText("▼", zclib.GetFont("zclib_world_font_large"), 0, -20, zclib.colors["black_a200"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end,0.08)
	end

	if Weedblock:GetProgress() <= 0 then return end

	if Weedblock.NextSound == nil or CurTime() > Weedblock.NextSound then
		zclib.Sound.EmitFromEntity("zgo2_plant_cut", Weedblock)
		Weedblock.NextSound = CurTime() + math.Rand(0.5,0.7)
	end

	cam.Start2D()
		local pos = Weedblock:GetPos():ToScreen()
		zgo2.util.DrawBar(300, 40, zclib.Materials.Get("zgo2_icon_scissor"), zclib.colors[ "green01" ], pos.x, pos.y, math.Clamp((1 / 100) * Weedblock:GetProgress(), 0, 1))
	cam.End2D()
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/weedbranch/cl_weedbranch_vgui.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Weedbranch = zgo2.Weedbranch or {}

net.Receive("zgo2.Weedbranch.OpenClipper", function(len,ply)
    zclib.Debug_Net("zgo2.Weedbranch.OpenClipper", len)

    local Weedbranch = net.ReadEntity()
	zgo2.Weedbranch.Clip(Weedbranch)
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

function zgo2.Weedbranch.Clip(Weedbranch)

	local GameProgess = 0
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	local BGPanel = vgui.Create("DButton")
	BGPanel:Dock(FILL)
	BGPanel:MakePopup()
	BGPanel:SetText("")
	BGPanel.Paint = function(s, w, h)
		zclib.util.DrawBlur(s, 5, 3)
		draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a100"])
		if input.IsKeyDown(KEY_ESCAPE) then
			s:Remove()
		end
	end
	BGPanel.DoClick = function(s)
		zclib.vgui.PlaySound("UI/buttonclick.wav")
		s:Remove()
	end

	local mdl = vgui.Create( "DModelPanel" ,BGPanel)
	mdl:SetModel( "models/zerochain/props_growop2/zgo2_weedstick.mdl" )
	mdl:Dock(FILL)
	function mdl:LayoutEntity( Entity ) return end

	local sideLight = Color(200,200,200)
	mdl:SetDirectionalLight(BOX_TOP, color_white)
	mdl:SetDirectionalLight(BOX_FRONT, sideLight)
	mdl:SetDirectionalLight(BOX_BACK, sideLight)
	mdl:SetDirectionalLight(BOX_LEFT, sideLight)
	mdl:SetDirectionalLight(BOX_RIGHT, sideLight)

	// Disable normal leafs
	mdl.Entity:SetBodygroup(4,1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	// Enable shrunk leafs
	mdl.Entity:SetBodygroup(6,1)
	mdl.Entity:SetBodygroup(7,1)
	mdl.Entity:SetBodygroup(8,1)

	// Disable hair
	mdl.Entity:SetBodygroup(3,1)

	local bgSet = {
		[1] = 6,
		[2] = 7,
		[3] = 8,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

		[4] = 0,
		[5] = 1,
		[6] = 2,
	}

	local MouseLeft = false
	function mdl:PerformLayout(w, h)
		mdl:SetWide(h)
		mdl:Center()

		local curMouse = input.IsMouseDown(MOUSE_LEFT)

		if MouseLeft ~= curMouse and vgui.GetHoveredPanel() == self then
			MouseLeft = curMouse

			if MouseLeft then
				zclib.Sound.EmitFromPosition(EyePos(), "zgo2_plant_cut")
				GameProgess = GameProgess + 1
				mdl.Entity:SetBodygroup(bgSet[ GameProgess ], GameProgess > 3 and 1 or 0)

				if GameProgess >= 6 then
					BGPanel:Remove()
					net.Start("zgo2.Weedbranch.FinishClip")
					net.WriteEntity(Weedbranch)
					net.SendToServer()
				end
			end
		end
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	local PlantData = zgo2.Plant.GetData(Weedbranch:GetPlantID())
	zgo2.Plant.UpdateMaterial(mdl.Entity,PlantData,nil,true)

	mdl:SetCamPos(Vector(30,0,0))
	mdl.Entity:SetPos(vector_origin)
	mdl:SetLookAt(vector_origin)
end
]=])
A("addons/lib_bricks_framework/lua/","bricks_server/bricks_server_autorun_default.lua",[=[
local module = BRICKS_SERVER.Func.AddModule( "default", "Brick's Server", "materials/bricks_server/essentials.png" )
module:AddSubModule( "currencies", "Currencies" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/bricks_server_basecfg_main.lua",[=[
--[[
    !!WARNING!!
        ALL CONFIG IS DONE INGAME, DONT EDIT ANYTHING HERE
        Type !bricksserver ingame
    !!WARNING!!
]]--

--[[ MODULES CONFIG ]]--
BRICKS_SERVER.BASECONFIG.MODULES = BRICKS_SERVER.BASECONFIG.MODULES or {}
BRICKS_SERVER.BASECONFIG.MODULES["default"] = { true, {
    ["currencies"] = true
} }

--[[ GENERAL CONFIG ]]--
BRICKS_SERVER.BASECONFIG.GENERAL = BRICKS_SERVER.BASECONFIG.GENERAL or {}
BRICKS_SERVER.BASECONFIG.GENERAL["Donate Link"] = "https://www.blackrockgaming.co.uk/donate"
BRICKS_SERVER.BASECONFIG.GENERAL["Server Name"] = "BRG"
BRICKS_SERVER.BASECONFIG.GENERAL["3D2D Display Distance"] = 500000
BRICKS_SERVER.BASECONFIG.GENERAL["Use Textured Gradients (Better FPS)"] = true
BRICKS_SERVER.BASECONFIG.GENERAL.AdminPermissions = { 
    ["superadmin"] = true, 
    ["founder"] = true, 
    ["owner"] = true 
}
BRICKS_SERVER.BASECONFIG.GENERAL.DistanceMax3D2D = 300 ^ 2
BRICKS_SERVER.BASECONFIG.GENERAL.Groups = {
    [1] = { "Staff", { ["moderator"] = true, ["admin"] = true, ["superadmin"] = true } },
    [2] = { "VIP++", { ["vip++"] = true, ["superadmin"] = true }, Color(201,176,55) },
    [3] = { "VIP+", { ["vip+"] = true, ["vip++"] = true, ["superadmin"] = true }, Color(180,180,180) },
    [4] = { "VIP", { ["vip"] = true, ["vip+"] = true, ["vip++"] = true, ["superadmin"] = true }, Color(173,138,86) },
    [5] = { "User", {}, Color(201, 70, 70), true }
}
BRICKS_SERVER.BASECONFIG.GENERAL.Rarities = {
    [1] = { "Common", "Gradient", { Color( 154, 154, 154 ), Color( 154*1.5, 154*1.5, 154*1.5 ) } },
    [2] = { "Uncommon", "Gradient", { Color( 104, 255, 104 ), Color( 104*1.5, 255*1.5, 104*1.5 ) } },
    [3] = { "Rare", "Gradient", { Color( 42, 133, 219 ),Color( 42*1.5, 133*1.5, 219*1.5 )  } },
    [4] = { "Epic", "Gradient", { Color( 152, 68, 255 ), Color( 152*1.5, 68*1.5, 255*1.5 ) } },
    [5] = { "Legendary", "Gradient", { Color( 253, 162, 77 ), Color( 253*1.5, 162*1.5, 77*1.5 ) } },
    [6] = { "Glitched", "Rainbow" }
}

--[[ LANGUAGE CONFIG ]]--
BRICKS_SERVER.BASECONFIG.LANGUAGE = {}
BRICKS_SERVER.BASECONFIG.LANGUAGE.Language = "french"
BRICKS_SERVER.BASECONFIG.LANGUAGE.Languages = {}

--[[ THEME CONFIG ]]--
BRICKS_SERVER.BASECONFIG.THEME = {}
BRICKS_SERVER.BASECONFIG.THEME[0] = Color(25, 25, 25)
BRICKS_SERVER.BASECONFIG.THEME[1] = Color(40, 40, 40)
BRICKS_SERVER.BASECONFIG.THEME[2] = Color(49, 49, 49)
BRICKS_SERVER.BASECONFIG.THEME[3] = Color(68, 68, 68)
BRICKS_SERVER.BASECONFIG.THEME[4] = Color(181, 50, 50)
BRICKS_SERVER.BASECONFIG.THEME[5] = Color(201, 70, 70)
BRICKS_SERVER.BASECONFIG.THEME[6] = Color(255, 255, 255)

--[[ INVENTORY ]]--
BRICKS_SERVER.BASECONFIG.INVENTORY = BRICKS_SERVER.BASECONFIG.INVENTORY or {}
BRICKS_SERVER.BASECONFIG.INVENTORY.ItemRarities = {
    ["Wood"] = "Uncommon",
    ["Scrap"] = "Uncommon",
    ["Iron"] = "Common",
    ["Plastic"] = "Common",
    ["Ruby"] = "Rare",
    ["Diamond"] = "Epic",
    ["weapon_ak472"] = "Legendary",
    ["weapon_deagle2"] = "Rare",
    ["weapon_fiveseven2"] = "Common",
    ["weapon_glock2"] = "Common",
    ["weapon_p2282"] = "Common",
    ["weapon_m42"] = "Rare",
    ["weapon_mac102"] = "Uncommon",
    ["weapon_mp52"] = "Uncommon",
    ["weapon_pumpshotgun2"] = "Uncommon",
    ["ls_sniper"] = "Epic",
}
BRICKS_SERVER.BASECONFIG.INVENTORY.Whitelist = {
    ["spawned_shipment"] = { true, true },
    ["spawned_weapon"] = { true, true },
    ["bricks_server_ink"] = { false, true },
    ["bricks_server_resource"] = { false, true },
    ["bricks_server_resource_wood"] = { false, true },
    ["bricks_server_resource_scrap"] = { false, true },
    ["bricks_server_resource_iron"] = { false, true },
    ["bricks_server_resource_plastic"] = { false, true },
    ["bricks_server_resource_ruby"] = { false, true },
    ["bricks_server_resource_diamond"] = { false, true }
}

--[[ NPCS ]]--
BRICKS_SERVER.BASECONFIG.NPCS = BRICKS_SERVER.BASECONFIG.NPCS or {}]=])
A("addons/lib_bricks_framework/lua/","bricks_server/bricks_server_devcfg_main.lua",[=[
--[[
    !!WARNING!!
        ALL CONFIG IS DONE INGAME, DONT EDIT ANYTHING HERE
        Type !bricksserver ingame or use the f4menu
    !!WARNING!!
]]--

BRICKS_SERVER.DEVCONFIG.BaseThemes = {}
BRICKS_SERVER.DEVCONFIG.BaseThemes.Red = Color(201, 70, 70)
BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkRed = Color(181, 50, 50)
BRICKS_SERVER.DEVCONFIG.BaseThemes.Green = Color(46, 204, 113)
BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen = Color(39, 174, 96)
BRICKS_SERVER.DEVCONFIG.BaseThemes.Gold = Color(201,176,55)
BRICKS_SERVER.DEVCONFIG.BaseThemes.Silver = Color(180,180,180)
BRICKS_SERVER.DEVCONFIG.BaseThemes.Bronze = Color(173,138,86)
BRICKS_SERVER.DEVCONFIG.BaseThemes.White = Color( 255, 255, 255 )
BRICKS_SERVER.DEVCONFIG.BaseThemes.Black = Color( 0, 0, 2505 )

BRICKS_SERVER.DEVCONFIG.AccentThemes = {}
BRICKS_SERVER.DEVCONFIG.AccentThemes["Turquoise"] = { Color(22, 160, 133), Color(26, 188, 156) }
BRICKS_SERVER.DEVCONFIG.AccentThemes["Emerald"] = { Color(39, 174, 96), Color(46, 204, 113) }
BRICKS_SERVER.DEVCONFIG.AccentThemes["Blue"] = { Color(41, 128, 185), Color(52, 152, 219) }
BRICKS_SERVER.DEVCONFIG.AccentThemes["Amethyst"] = { Color(142, 68, 173), Color(155, 89, 182) }
BRICKS_SERVER.DEVCONFIG.AccentThemes["Yellow"] = { Color(243, 156, 18), Color(241, 196, 15) }
BRICKS_SERVER.DEVCONFIG.AccentThemes["Orange"] = { Color(211, 84, 0), Color(230, 126, 34) }
BRICKS_SERVER.DEVCONFIG.AccentThemes["Red"] = { Color(181, 50, 50), Color(201, 70, 70) }

BRICKS_SERVER.DEVCONFIG.BackgroundThemes = {}
BRICKS_SERVER.DEVCONFIG.BackgroundThemes["Dark"] = { Color(25, 25, 25), Color(40, 40, 40), Color(49, 49, 49), Color(68, 68, 68), Color( 255, 255, 255 ) }
BRICKS_SERVER.DEVCONFIG.BackgroundThemes["DarkBlue"] = { Color(26, 41, 56), Color(36, 51, 66), Color(44, 62, 80), Color(52, 73, 94), Color( 255, 255, 255 ) }
BRICKS_SERVER.DEVCONFIG.BackgroundThemes["Light"] = { Color(152, 157, 161), Color(170, 177, 182), Color(189, 195, 199), Color(236, 240, 241), Color( 0, 0, 0 ) }
BRICKS_SERVER.DEVCONFIG.BackgroundThemes["Grey"] = { Color(101, 115, 116), Color(111, 125, 126), Color(127, 140, 141), Color(149, 165, 166), Color( 255, 255, 255 ) }

BRICKS_SERVER.DEVCONFIG.EntityTypes = BRICKS_SERVER.DEVCONFIG.EntityTypes or {}
BRICKS_SERVER.DEVCONFIG.EntityTypes["bricks_server_npc"] = { 
    GetDataFunc = function( entity ) 
        return entity:GetNPCKeyVar() or 0
    end,
    SetDataFunc = function( entity, data ) 
        return entity:SetNPCKey( data or 0 )
    end
}

BRICKS_SERVER.DEVCONFIG.NPCTypes = BRICKS_SERVER.DEVCONFIG.NPCTypes or {}

BRICKS_SERVER.DEVCONFIG.WeaponModels = {
    ["weapon_ar2"] = "models/weapons/w_irifle.mdl",
    ["weapon_bugbait"] = "models/weapons/w_bugbait.mdl",
    ["weapon_crossbow"] = "models/weapons/w_crossbow.mdl",
    ["weapon_crowbar"] = "models/weapons/w_crowbar.mdl",
    ["weapon_frag"] = "models/weapons/w_grenade.mdl",
    ["weapon_physcannon"] = "models/weapons/w_Physics.mdl",
    ["weapon_pistol"] = "models/weapons/w_pistol.mdl",
    ["weapon_rpg"] = "models/weapons/w_rocket_launcher.mdl",
    ["weapon_shotgun"] = "models/weapons/w_shotgun.mdl",
    ["weapon_slam"] = "models/weapons/w_slam.mdl",
    ["weapon_smg1"] = "models/weapons/w_smg1.mdl",
    ["weapon_stunstick"] = "models/weapons/w_stunbaton.mdl",
    ["weapon_medkit"] = "models/weapons/w_medkit.mdl",
    ["weapon_physgun"] = "models/weapons/w_Physics.mdl",
    ["gmod_tool"] = "models/weapons/w_toolgun.mdl",

    ["arrest_stick"] = "models/weapons/w_stunbaton.mdl",
    ["unarrest_stick"] = "models/weapons/w_stunbaton.mdl",
    ["stunstick"] = "models/weapons/w_stunbaton.mdl",
    ["weaponchecker"] = "models/weapons/v_hands.mdl",
}

BRICKS_SERVER.DEVCONFIG.KEY_BINDS = {
    "0",
    "1",
    "2",
    "3",
    "4",
    "5",
    "6",
    "7",
    "8",
    "9",
    "A",
    "B",
    "C",
    "D",
    "E",
    "F",
    "G",
    "H",
    "I",
    "J",
    "K",
    "L",
    "M",
    "N",
    "O",
    "P",
    "Q",
    "R",
    "S",
    "T",
    "U",
    "V",
    "W",
    "X",
    "Y",
    "Z",
    "Numpad 0",
    "Numpad 1",
    "Numpad 2",
    "Numpad 3",
    "Numpad 4",
    "Numpad 5",
    "Numpad 6",
    "Numpad 7",
    "Numpad 8",
    "Numpad 0",
    "Numpad /",
    "Numpad *",
    "Numpad -",
    "Numpad +",
    "Numpad Enter",
    "Numpad .",
    "(",
    ")",
    ";",
    "'",
    "`",
    ",",
    ".",
    "/",
    [[\]],
    "-",
    "=",
    "Enter",
    "Space",
    "Backspace",
    "Tab",
    "Capslock",
    "Numlock",
    "Escape",
    "Scrolllock",
    "Insert",
    "Delete",
    "Home",
    "End",
    "Pageup",
    "Pagedown",
    "Break",
    "Left Shift",
    "Right Shift",
    "Alt",
    "Right Alt",
    "Left Control",
    "Right Control",
    "Left Windows",
    "Right Windows",
    "App",
    "Up",
    "Left",
    "Down",
    "Right",
    "F1",
    "F2",
    "F3",
    "F4",
    "F5",
    "F6",
    "F7",
    "F8",
    "F9",
    "F10",
    "F11",
    "F12",
    "Capslock Toggle",
    "Numlock Toggle",
    "Last",
    "Count"
}

-- Inventory --
BRICKS_SERVER.DEVCONFIG.INVENTORY = BRICKS_SERVER.DEVCONFIG.INVENTORY or {}
BRICKS_SERVER.DEVCONFIG.INVENTORY.DefaultEntFuncs = {
    GetItemData = function( ent )
        local itemData = { ent:GetClass(), ent:GetModel() }
        
        return itemData, 1
    end,
    OnSpawn = function( ply, pos, itemData )
        local ent = ents.Create( itemData[1] )
        if( not IsValid( ent ) ) then return end
        ent:SetPos( pos )
        ent:SetModel( itemData[2] )
        ent:Spawn()
        if( ent.CPPISetOwner ) then ent:CPPISetOwner( ply ) end
        if( ent.Setowning_ent ) then ent:Setowning_ent( ply ) end
    end,
    ModelDisplay = function( Panel, itemData )
        if( not Panel.Entity or not IsValid( Panel.Entity ) ) then return end

        local mn, mx = Panel.Entity:GetRenderBounds()
        local size = 0
        size = math.max( size, math.abs(mn.x) + math.abs(mx.x) )
        size = math.max( size, math.abs(mn.y) + math.abs(mx.y) )
        size = math.max( size, math.abs(mn.z) + math.abs(mx.z) )

        Panel:SetFOV( 65 )
        Panel:SetCamPos( Vector( size, size, size ) )
        Panel:SetLookAt( (mn + mx) * 0.5 )
    end,
    GetInfo = function( itemData )
        local name = BRICKS_SERVER.Func.GetList( "entities" )[itemData[1] or ""] or (itemData[1] or "Unknown")
        return { name, "Some " .. name .. ".", (BRICKS_SERVER.CONFIG.INVENTORY.ItemRarities or {})[itemData[1] or ""] }
    end,
    GetItemKey = function( itemData )
        return itemData[1]
    end,
    CanCombine = function( itemData1, itemData2 )
        if( itemData1[1] == itemData2[1] ) then
            return true
        end

        return false
    end,
}

BRICKS_SERVER.DEVCONFIG.RarityTypes = {}
BRICKS_SERVER.DEVCONFIG.RarityTypes["SolidColor"] = {
    Title = "Solid Color"
}
BRICKS_SERVER.DEVCONFIG.RarityTypes["Gradient"] = {
    Title = "Gradient"
}
BRICKS_SERVER.DEVCONFIG.RarityTypes["Fade"] = {
    Title = "Fade"
}
BRICKS_SERVER.DEVCONFIG.RarityTypes["Rainbow"] = {
    Title = "Rainbow"
}

BRICKS_SERVER.DEVCONFIG.Currencies = BRICKS_SERVER.DEVCONFIG.Currencies or {}
local function loadCurrencies()
    if( DarkRP ) then
        BRICKS_SERVER.DEVCONFIG.Currencies["darkrp_money"] = {
            Title = "DarkRP Money",
            getFunction = function( ply )
                return ply:getDarkRPVar( "money" )
            end,
            addFunction = function( ply, amount )
                ply:addMoney( amount )
            end,
            formatFunction = function( amount )
                return DarkRP.formatMoney( amount )
            end
        }
    end

    if( BRICKSCREDITSTORE ) then
        BRICKS_SERVER.DEVCONFIG.Currencies["brcs_credits"] = {
            Title = "Credits",
            getFunction = function( ply )
                return ply:GetBRCS_Credits()
            end,
            addFunction = function( ply, amount )
                ply:AddBRCS_Credits( amount )
            end,
            formatFunction = function( amount )
                return BRICKSCREDITSTORE.FormatCredits( amount )
            end
        }
    end

    if( mTokens ) then
        BRICKS_SERVER.DEVCONFIG.Currencies["mtokens"] = {
            Title = "mTokens",
            getFunction = function( ply )
                return ((SERVER and mTokens.GetPlayerTokens(ply)) or (CLIENT and mTokens.PlayerTokens)) or 0
            end,
            addFunction = function( ply, amount )
                if( amount > 0 ) then
                    mTokens.AddPlayerTokens(ply, amount)
                else
                    mTokens.TakePlayerTokens(ply, math.abs(amount))
                end
            end,
            formatFunction = function( amount )
                return string.Comma( amount ) .. " Tokens"
            end
        }
    end
    
    BRICKS_SERVER.DEVCONFIG.Currencies["ps2_points"] = {
        Title = "PS2 Points",
        getFunction = function( ply )
            return (ply.PS2_Wallet or {}).points or 0
        end,
        addFunction = function( ply, amount )
            ply:PS2_AddStandardPoints( amount )
        end,
        formatFunction = function( amount )
            return string.Comma( amount ) .. " Points"
        end
    }

    BRICKS_SERVER.DEVCONFIG.Currencies["ps2_premium_points"] = {
        Title = "PS2 Premium Points",
        getFunction = function( ply )
            return (ply.PS2_Wallet or {}).premiumPoints or 0
        end,
        addFunction = function( ply, amount )
            ply:PS2_AddPremiumPoints( amount )
        end,
        formatFunction = function( amount )
            return string.Comma( amount ) .. " Premium Points"
        end
    }

    BRICKS_SERVER.DEVCONFIG.Currencies["ps1_points"] = {
        Title = "PS1 Points",
        getFunction = function( ply )
            return ply:PS_GetPoints() or 0
        end,
        addFunction = function( ply, amount )
            ply:PS_GivePoints( amount )
        end,
        formatFunction = function( amount )
            return string.Comma( amount ) .. " Points"
        end
    }

    if( SH_POINTSHOP ) then
        BRICKS_SERVER.DEVCONFIG.Currencies["sh_points"] = {
            Title = "SH Points",
            getFunction = function( ply )
                return ply:SH_GetStandardPoints()
            end,
            addFunction = function( ply, amount )
                ply:SH_AddStandardPoints( amount )
            end,
            formatFunction = function( amount )
                return string.Comma( amount ) .. " Points"
            end
        }

        BRICKS_SERVER.DEVCONFIG.Currencies["sh_premium_points"] = {
            Title = "SH Premium Points",
            getFunction = function( ply )
                return ply:SH_GetPremiumPoints()
            end,
            addFunction = function( ply, amount )
                ply:SH_AddPremiumPoints( amount )
            end,
            formatFunction = function( amount )
                return string.Comma( amount ) .. " Premium Points"
            end
        }
    end
end

if( gmod.GetGamemode() ) then
    loadCurrencies()
else
    hook.Add( "OnGamemodeLoaded", "BRS.OnGamemodeLoaded.DevConfig", loadCurrencies )
end]=])
A("addons/lib_bricks_framework/lua/","bricks_server/core/client/cl_3d2dvgui.lua",[=[
--[[
	
3D2D VGUI Wrapper
Copyright (c) 2015-2017 Alexander Overvoorde, Matt Stevens

Permission is hereby granted, free of charge, to any person obtaining a copy of
this software and associated documentation files (the "Software"), to deal in
the Software without restriction, including without limitation the rights to
use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of
the Software, and to permit persons to whom the Software is furnished to do so,
subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS
FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR
COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER
IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

]]--

local origin = Vector(0, 0, 0)
local angle = Angle(0, 0, 0)
local normal = Vector(0, 0, 0)
local scale = 0
local maxrange = 0

-- Helper functions

local function getCursorPos()
	local p = util.IntersectRayWithPlane(LocalPlayer():EyePos(), LocalPlayer():GetAimVector(), origin, normal)

	-- if there wasn't an intersection, don't calculate anything.
	if not p then return end
	if WorldToLocal(LocalPlayer():GetShootPos(), Angle(0,0,0), origin, angle).z < 0 then return end

	if maxrange > 0 then
		if p:Distance(LocalPlayer():EyePos()) > maxrange then
			return
		end
	end

	local pos = WorldToLocal(p, Angle(0,0,0), origin, angle)

	return pos.x, -pos.y
end

local function getParents(pnl)
	local parents = {}
	local parent = pnl:GetParent()
	while parent do
		table.insert(parents, parent)
		parent = parent:GetParent()
	end
	return parents
end

local function absolutePanelPos(pnl)
	local x, y = pnl:GetPos()
	local parents = getParents(pnl)
	
	for _, parent in ipairs(parents) do
		local px, py = parent:GetPos()
		x = x + px
		y = y + py
	end
	
	return x, y
end

local function pointInsidePanel(pnl, x, y)
	local px, py = absolutePanelPos(pnl)
	local sx, sy = pnl:GetSize()

	if not x or not y then return end

	x = x / scale
	y = y / scale

	return pnl:IsVisible() and x >= px and y >= py and x <= px + sx and y <= py + sy
end

-- Input

local inputWindows = {}
local usedpanel = {}

local function isMouseOver(pnl)
	return pointInsidePanel(pnl, getCursorPos())
end

local function postPanelEvent(pnl, event, ...)
	if not IsValid(pnl) or not pnl:IsVisible() or not pointInsidePanel(pnl, getCursorPos()) then return false end

	local handled = false
	
	for i, child in pairs(table.Reverse(pnl:GetChildren())) do
		if postPanelEvent(child, event, ...) then
			handled = true
			break
		end
	end
	
	if not handled and pnl[event] then
		pnl[event](pnl, ...)
		usedpanel[pnl] = {...}
		return true
	else
		return false
	end
end

-- Always have issue, but less
local function checkHover(pnl, x, y, found)
	if not (x and y) then
		x, y = getCursorPos()
	end

	local validchild = false
	for c, child in pairs(table.Reverse(pnl:GetChildren())) do
		local check = checkHover(child, x, y, found or validchild)

		if check then
			validchild = true
		end
	end

	if found then
		if pnl.Hovered then
			pnl.Hovered = false
			if pnl.OnCursorExited then pnl:OnCursorExited() end
		end
	else
		if not validchild and pointInsidePanel(pnl, x, y) then
			pnl.Hovered = true
			if pnl.OnCursorEntered then pnl:OnCursorEntered() end

			return true
		else
			pnl.Hovered = false
			if pnl.OnCursorExited then pnl:OnCursorExited() end
		end
	end

	return false
end

-- Mouse input

hook.Add("KeyPress", "VGUI3D2DMousePress", function(_, key)
	if key == IN_USE then
		for pnl in pairs(inputWindows) do
			if IsValid(pnl) then
				origin = pnl.Origin
				scale = pnl.Scale
				angle = pnl.Angle
				normal = pnl.Normal

				local key = input.IsKeyDown(KEY_LSHIFT) and MOUSE_RIGHT or MOUSE_LEFT
				
				postPanelEvent(pnl, "OnMousePressed", key)
			end
		end
	end
end)

hook.Add("KeyRelease", "VGUI3D2DMouseRelease", function(_, key)
	if key == IN_USE then
		for pnl, key in pairs(usedpanel) do
			if IsValid(pnl) then
				origin = pnl.Origin
				scale = pnl.Scale
				angle = pnl.Angle
				normal = pnl.Normal

				if pnl["OnMouseReleased"] then
					pnl["OnMouseReleased"](pnl, key[1])
				end

				usedpanel[pnl] = nil
			end
		end
	end
end)

function vgui.Start3D2D(pos, ang, res)
	origin = pos
	scale = res
	angle = ang
	normal = ang:Up()
	maxrange = 0
	
	cam.Start3D2D(pos, ang, res)
end

function vgui.MaxRange3D2D(range)
	maxrange = isnumber(range) and range or 0
end

function vgui.IsPointingPanel(pnl)
	origin = pnl.Origin
	scale = pnl.Scale
	angle = pnl.Angle
	normal = pnl.Normal

	return pointInsidePanel(pnl, getCursorPos())
end

local Panel = FindMetaTable("Panel")
function Panel:Paint3D2D()
	if not IsValid( self ) then return end
	
	-- Add it to the list of windows to receive input
	inputWindows[self] = true

	-- Override gui.MouseX and gui.MouseY for certain stuff
	local oldMouseX = gui.MouseX
	local oldMouseY = gui.MouseY
	local cx, cy = getCursorPos()

	function gui.MouseX()
		return (cx or 0) / scale
	end
	function gui.MouseY()
		return (cy or 0) / scale
	end
	
	-- Override think of DFrame's to correct the mouse pos by changing the active orientation
	if self.Think then
		if not self.OThink then
			self.OThink = self.Think
			
			self.Think = function()
				origin = self.Origin
				scale = self.Scale
				angle = self.Angle
				normal = self.Normal
				
				self:OThink()
			end
		end
	end
	
	-- Update the hover state of controls
	local _, tab = checkHover(self)
	
	-- Store the orientation of the window to calculate the position outside the render loop
	self.Origin = origin
	self.Scale = scale
	self.Angle = angle
	self.Normal = normal
	
	-- Draw it manually
	self:SetPaintedManually(false)
		self:PaintManual()
	self:SetPaintedManually(true)

	gui.MouseX = oldMouseX
	gui.MouseY = oldMouseY
end

function vgui.End3D2D()
	cam.End3D2D()
end]=])
A("addons/lib_bricks_framework/lua/","bricks_server/core/client/cl_bmasks.lua",[=[
if( not BRICKS_SERVER.BMASKS ) then
    BRICKS_SERVER.BMASKS = {} --Global table, access the functions here

    BRICKS_SERVER.BMASKS.Materials = {} --Cache materials so they dont need to be reloaded
    BRICKS_SERVER.BMASKS.Masks = {} --A table of all active mask objects, you should destroy a mask object when done with it

    --The material used to draw the render targets
    BRICKS_SERVER.BMASKS.MaskMaterial = CreateMaterial("!bluemask","UnlitGeneric",{
        ["$translucent"] = 1,
        ["$vertexalpha"] = 1,
        ["$alpha"] = 1,
    })

    --Creates a mask with the specified options
    --Be sure to pass a unique maskName for each mask, otherwise they will override each other
    BRICKS_SERVER.BMASKS.CreateMask = function(maskName, maskPath, maskProperties)
        local mask = {}

        --Set mask name
        mask.name = maskName

        --Load materials
        if BRICKS_SERVER.BMASKS.Materials[maskPath] == nil then
            BRICKS_SERVER.BMASKS.Materials[maskPath] = Material(maskPath, maskProperties)
        end

        --Set the mask material
        mask.material = BRICKS_SERVER.BMASKS.Materials[maskPath]

        --Create the render target
        mask.renderTarget = GetRenderTargetEx("BRICKS_SERVER.BMASKS:"..maskName, ScrW(), ScrH(), RT_SIZE_FULL_FRAME_BUFFER, MATERIAL_RT_DEPTH_NONE, 2, CREATERENDERTARGETFLAGS_UNFILTERABLE_OK, IMAGE_FORMAT_RGBA8888)

        BRICKS_SERVER.BMASKS.Masks[maskName] = mask

        return maskName
    end

    --Call this to begin drawing with a mask.
    --After calling this any draw call will be masked until you call EndMask(maskName)
    BRICKS_SERVER.BMASKS.BeginMask = function(maskName)
        --FindMask
        if BRICKS_SERVER.BMASKS.Masks[maskName] == nil then 
            print("Cannot begin a mask without creating it first!") 
            return false
        end

        --Store current render target
        BRICKS_SERVER.BMASKS.Masks[maskName].previousRenderTarget = render.GetRenderTarget() 
        
        --Confirgure drawing so that we write to the masks render target
        render.PushRenderTarget(BRICKS_SERVER.BMASKS.Masks[maskName].renderTarget)
        render.OverrideAlphaWriteEnable( true, true )
        render.Clear( 0, 0, 0, 0 ) 
    end

    --Ends the mask and draws it
    --Not calling this after calling BeginMask will cause some really bad effects 
    --This done return the render target used, using this you can create other effects such as drop shadows without problems
    --Passes true for dontDraw will result in it not being render and only returning the texture of the result (which is ScrW()xScrH())
    BRICKS_SERVER.BMASKS.EndMask = function(maskName, x, y, sizex, sizey, opacity, rotation, dontDraw)

        dontDraw = dontDraw or false
        rotation = rotation or 0
        opacity = opacity or 255

        --Draw the mask
        render.OverrideBlendFunc( true, BLEND_ZERO, BLEND_SRC_ALPHA, BLEND_DST_ALPHA, BLEND_ZERO )
        surface.SetDrawColor(255,255,255,opacity)
        surface.SetMaterial(BRICKS_SERVER.BMASKS.Masks[maskName].material)
        if rotation == nil or rotation == 0 then
            surface.DrawTexturedRect(x, y, sizex, sizey) 
        else
            surface.DrawTexturedRectRotated(x, y, sizex, sizey, rotation) 
        end
        render.OverrideBlendFunc(false)
        render.OverrideAlphaWriteEnable( false )
        render.PopRenderTarget() 

        --Update material
        BRICKS_SERVER.BMASKS.MaskMaterial:SetTexture('$basetexture', BRICKS_SERVER.BMASKS.Masks[maskName].renderTarget)

        --Clear material for upcoming draw calls
        draw.NoTexture()

        --Only draw if they want is to
        if not dontDraw then
            --Now draw finished result
            surface.SetDrawColor(255,255,255,255) 
            surface.SetMaterial(BRICKS_SERVER.BMASKS.MaskMaterial) 
            render.SetMaterial(BRICKS_SERVER.BMASKS.MaskMaterial)
            render.DrawScreenQuad() 
        end

        return BRICKS_SERVER.BMASKS.Masks[maskName].renderTarget
    end
end]=])
A("addons/lib_bricks_framework/lua/","bricks_server/core/client/cl_bshadows.lua",[=[
local function createShadows()
    BRICKS_SERVER.BSHADOWS = {}
    
    -- SUNSET PERF 22/12/2026 : ces deux calques plein ecran etaient crees chez tout le monde au chargement ;
    -- ils le sont maintenant a la premiere ombre dessinee (menus de famille, infobulles)
    local iW, iH = ScrW(), ScrH()
    local function createTargets()
        if( BRICKS_SERVER.BSHADOWS.RenderTarget ) then return end

        --The original drawing layer
        BRICKS_SERVER.BSHADOWS.RenderTarget = GetRenderTarget("bshadows_original_" .. iW, iW, iH)

        --The shadow layer
        BRICKS_SERVER.BSHADOWS.RenderTarget2 = GetRenderTarget("bshadows_shadow_" .. iW, iW, iH)
    end
    
    --The matarial to draw the render targets on
    BRICKS_SERVER.BSHADOWS.ShadowMaterial = CreateMaterial("bshadows_" .. ScrW(),"UnlitGeneric",{
        ["$translucent"] = 1,
        ["$vertexalpha"] = 1,
        ["alpha"] = 1
    })
    
    --When we copy the rendertarget it retains color, using this allows up to force any drawing to be black
    --Then we can blur it to create the shadow effect
    BRICKS_SERVER.BSHADOWS.ShadowMaterialGrayscale = CreateMaterial("bshadows_grayscale_" .. ScrW(),"UnlitGeneric",{
        ["$translucent"] = 1,
        ["$vertexalpha"] = 1,
        ["$alpha"] = 1,
        ["$color"] = "0 0 0",
        ["$color2"] = "0 0 0"
    })
    
    --Call this to begin drawing a shadow
    BRICKS_SERVER.BSHADOWS.BeginShadow = function( AreaX, AreaY, AreaEndX, AreaEndY )
        createTargets()

        --Set the render target so all draw calls draw onto the render target instead of the screen
        render.PushRenderTarget(BRICKS_SERVER.BSHADOWS.RenderTarget)
    
        --Clear is so that theres no color or alpha
        render.OverrideAlphaWriteEnable(true, true)
        render.Clear(0,0,0,0)
        render.OverrideAlphaWriteEnable(false, false)
    
        if( AreaX and AreaY and AreaEndX and AreaEndY ) then
            render.SetScissorRect( AreaX, AreaY, AreaEndX, AreaEndY, true )
        end

        --Start Cam2D as where drawing on a flat surface 
        cam.Start2D()
    
        --Now leave the rest to the user to draw onto the surface
    end
    
    --This will draw the shadow, and mirror any other draw calls the happened during drawing the shadow
    BRICKS_SERVER.BSHADOWS.EndShadow = function(intensity, spread, blur, opacity, direction, distance, _shadowOnly)
        
        --Set default opcaity
        opacity = opacity or 255
        direction = direction or 0
        distance = distance or 0
        _shadowOnly = _shadowOnly or false
    
        --Copy this render target to the other
        render.CopyRenderTargetToTexture(BRICKS_SERVER.BSHADOWS.RenderTarget2)
    
        --Blur the second render target
        if blur > 0 then
            render.OverrideAlphaWriteEnable(true, true)
            render.BlurRenderTarget(BRICKS_SERVER.BSHADOWS.RenderTarget2, spread, spread, blur)
            render.OverrideAlphaWriteEnable(false, false) 
        end
    
        --First remove the render target that the user drew
        render.PopRenderTarget()
    
        --Now update the material to what was drawn
        BRICKS_SERVER.BSHADOWS.ShadowMaterial:SetTexture('$basetexture', BRICKS_SERVER.BSHADOWS.RenderTarget)
    
        --Now update the material to the shadow render target
        BRICKS_SERVER.BSHADOWS.ShadowMaterialGrayscale:SetTexture('$basetexture', BRICKS_SERVER.BSHADOWS.RenderTarget2)
    
        --Work out shadow offsets
        local xOffset = math.sin(math.rad(direction)) * distance 
        local yOffset = math.cos(math.rad(direction)) * distance
    
        --Now draw the shadow
        BRICKS_SERVER.BSHADOWS.ShadowMaterialGrayscale:SetFloat("$alpha", opacity/255) --set the alpha of the shadow
        render.SetMaterial(BRICKS_SERVER.BSHADOWS.ShadowMaterialGrayscale)
        for i = 1 , math.ceil(intensity) do
            render.DrawScreenQuadEx(xOffset, yOffset, ScrW(), ScrH())
        end
    
        if not _shadowOnly then
            --Now draw the original
            BRICKS_SERVER.BSHADOWS.ShadowMaterial:SetTexture('$basetexture', BRICKS_SERVER.BSHADOWS.RenderTarget)
            render.SetMaterial(BRICKS_SERVER.BSHADOWS.ShadowMaterial)
            render.DrawScreenQuad()
        end
    
        cam.End2D()

        render.SetScissorRect( 0, 0, 0, 0, false )
    end
    
    --This will draw a shadow based on the texture you passed it.
    BRICKS_SERVER.BSHADOWS.DrawShadowTexture = function(texture, intensity, spread, blur, opacity, direction, distance, shadowOnly)
        createTargets()
    
        --Set default opcaity
        opacity = opacity or 255
        direction = direction or 0
        distance = distance or 0
        shadowOnly = shadowOnly or false
    
        --Copy the texture we wish to create a shadow for to the shadow render target
        render.CopyTexture(texture, BRICKS_SERVER.BSHADOWS.RenderTarget2)
    
        --Blur the second render target
        if blur > 0 then
            render.PushRenderTarget(BRICKS_SERVER.BSHADOWS.RenderTarget2)
            render.OverrideAlphaWriteEnable(true, true)
            render.BlurRenderTarget(BRICKS_SERVER.BSHADOWS.RenderTarget2, spread, spread, blur)
            render.OverrideAlphaWriteEnable(false, false) 
            render.PopRenderTarget()
        end
    
        --Now update the material to the shadow render target
        BRICKS_SERVER.BSHADOWS.ShadowMaterialGrayscale:SetTexture('$basetexture', BRICKS_SERVER.BSHADOWS.RenderTarget2)
    
        --Work out shadow offsets
        local xOffset = math.sin(math.rad(direction)) * distance 
        local yOffset = math.cos(math.rad(direction)) * distance
    
        --Now draw the shadow 
        BRICKS_SERVER.BSHADOWS.ShadowMaterialGrayscale:SetFloat("$alpha", opacity/255) --Set the alpha
        render.SetMaterial(BRICKS_SERVER.BSHADOWS.ShadowMaterialGrayscale)
        for i = 1 , math.ceil(intensity) do
            render.DrawScreenQuadEx(xOffset, yOffset, ScrW(), ScrH())
        end
        if not shadowOnly then
            --Now draw the original
            BRICKS_SERVER.BSHADOWS.ShadowMaterial:SetTexture('$basetexture', texture)
            render.SetMaterial(BRICKS_SERVER.BSHADOWS.ShadowMaterial)
            render.DrawScreenQuad()
        end
    end
end
createShadows()

hook.Add( "OnScreenSizeChanged", "BRS.OnScreenSizeChanged.Shadows", createShadows )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/core/client/cl_config_popups.lua",[=[
function BRICKS_SERVER.Func.CreateGroupEditor( defaultGroups, onSave, onCancel, swap )
	BS_GROUP_EDITOR = vgui.Create( "DFrame" )
	BS_GROUP_EDITOR:SetSize( ScrW(), ScrH() )
	BS_GROUP_EDITOR:Center()
	BS_GROUP_EDITOR:SetTitle( "" )
	BS_GROUP_EDITOR:ShowCloseButton( false )
	BS_GROUP_EDITOR:SetDraggable( false )
	BS_GROUP_EDITOR:MakePopup()
	BS_GROUP_EDITOR:SetAlpha( 0 )
	BS_GROUP_EDITOR:AlphaTo( 255, 0.1, 0 )
	BS_GROUP_EDITOR.Paint = function( self2 ) 
		BRICKS_SERVER.Func.DrawBlur( self2, 4, 4 )
	end

	local backPanel = vgui.Create( "DPanel", BS_GROUP_EDITOR )
	backPanel.Paint = function( self2, w, h ) 
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 0 ) )
		draw.RoundedBox( 5, 1, 1, w-2, h-2, BRICKS_SERVER.Func.GetTheme( 2 ) )
	end

	local groupsTable = table.Copy( defaultGroups )
	local textArea

	function backPanel.FillGroups()
		backPanel:Clear()

		textArea = vgui.Create( "DPanel", backPanel )
		textArea:Dock( TOP )
		textArea:DockMargin( 10, 10, 10, 0 )
		textArea:SetTall( 30 )
		textArea.Paint = function( self2, w, h ) 
			draw.SimpleText( BRICKS_SERVER.Func.L( "userGroupEditor" ), "BRICKS_SERVER_Font20", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end

		for k, v in pairs( groupsTable ) do
			local actionButtonBack = vgui.Create( "DPanel", backPanel )
			actionButtonBack:Dock( TOP )
			actionButtonBack:DockMargin( 10, 10, 10, 0 )
			actionButtonBack:SetTall( 40 )
			actionButtonBack.Paint = function() end

			local actionButtonDelete = vgui.Create( "DButton", actionButtonBack )
			actionButtonDelete:SetText( "" )
			actionButtonDelete:Dock( RIGHT )
			actionButtonDelete:DockMargin( 5, 0, 0, 0 )
			actionButtonDelete:SetWide( actionButtonBack:GetTall() )
			local changeAlpha = 0
			local deleteMat = Material( "materials/bricks_server/delete.png" )
			actionButtonDelete.Paint = function( self2, w, h )
				if( self2:IsDown() ) then
					changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
				elseif( self2:IsHovered() ) then
					changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
				else
					changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
				end
				
				draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.Red )
		
				surface.SetAlphaMultiplier( changeAlpha/255 )
					draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkRed )
				surface.SetAlphaMultiplier( 1 )

				surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
				surface.SetMaterial( deleteMat )
				local iconSize = h*0.65
				surface.DrawTexturedRect( (h-iconSize)/2, (h/2)-(iconSize/2), iconSize, iconSize )
			end
			actionButtonDelete.DoClick = function()
				if( isnumber( k ) ) then
					table.remove( groupsTable, k )
				else
					groupsTable[k] = nil
				end

				backPanel.FillGroups()
			end

			local actionButton = vgui.Create( "DPanel", actionButtonBack )
			actionButton:Dock( FILL )
			actionButton.Paint = function( self2, w, h )
				draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

				draw.SimpleText( ((not swap and v) or k), "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			end
		end

		local newGroupButton = vgui.Create( "DButton", backPanel )
		newGroupButton:SetText( "" )
		newGroupButton:Dock( TOP )
		newGroupButton:DockMargin( 10, 10, 10, 0 )
		newGroupButton:SetTall( 40 )
		local changeAlpha = 0
		newGroupButton.Paint = function( self2, w, h )
			if( self2:IsDown() ) then
				changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
			elseif( self2:IsHovered() ) then
				changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
			else
				changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
			end
			
			draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
	
			surface.SetAlphaMultiplier( changeAlpha/255 )
				draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
			surface.SetAlphaMultiplier( 1 )

			draw.SimpleText( BRICKS_SERVER.Func.L( "addNewGroup" ), "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		newGroupButton.DoClick = function()
			BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newUserGroup" ), BRICKS_SERVER.Func.L( "groupName" ), function( text ) 
				if( not swap ) then
					table.insert( groupsTable, text )
				else
					groupsTable[text] = true
				end
				backPanel.FillGroups()
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
		end

		local buttonPanel = vgui.Create( "DPanel", backPanel )
		buttonPanel:Dock( BOTTOM )
		buttonPanel:DockMargin( 10, 10, 10, 10 )
		buttonPanel:SetTall( 40 )
		buttonPanel.Paint = function( self2, w, h ) end
	
		local leftButton = vgui.Create( "DButton", buttonPanel )
		leftButton:Dock( LEFT )
		leftButton:SetText( "" )
		leftButton:DockMargin( 0, 0, 0, 0 )
		local changeAlpha = 0
		leftButton.Paint = function( self2, w, h )
			if( self2:IsHovered() ) then
				changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
			else
				changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
			end
			
			draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.Green )
	
			surface.SetAlphaMultiplier( changeAlpha/255 )
			draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen )
			surface.SetAlphaMultiplier( 1 )
	
			draw.SimpleText( BRICKS_SERVER.Func.L( "save" ), "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		leftButton.DoClick = function()
			onSave( groupsTable )
	
			BS_GROUP_EDITOR:AlphaTo( 0, 0.1, 0, function()
				if( IsValid( BS_GROUP_EDITOR ) ) then
					BS_GROUP_EDITOR:Remove()
				end
			end )
		end
	
		local rightButton = vgui.Create( "DButton", buttonPanel )
		rightButton:Dock( RIGHT )
		rightButton:SetText( "" )
		rightButton:DockMargin( 0, 0, 0, 0 )
		local changeAlpha = 0
		rightButton.Paint = function( self2, w, h )
			if( self2:IsHovered() ) then
				changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
			else
				changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
			end
			
			draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.Red )
	
			surface.SetAlphaMultiplier( changeAlpha/255 )
			draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkRed )
			surface.SetAlphaMultiplier( 1 )
	
			draw.SimpleText( BRICKS_SERVER.Func.L( "cancel" ), "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		rightButton.DoClick = function()
			onCancel()
	
			BS_GROUP_EDITOR:AlphaTo( 0, 0.1, 0, function()
				if( IsValid( BS_GROUP_EDITOR ) ) then
					BS_GROUP_EDITOR:Remove()
				end
			end )
		end
	
		backPanel:SetSize( (2*10)+(2*150)+80, buttonPanel:GetTall()+(5*10)+textArea:GetTall()+((table.Count( groupsTable ) or 10)*50)+newGroupButton:GetTall() )
		backPanel:Center()
	
		leftButton:SetWide( (backPanel:GetWide()-30)/2 )
		rightButton:SetWide( (backPanel:GetWide()-30)/2 )
	end
	backPanel.FillGroups()
end

function BRICKS_SERVER.Func.CreateTeamSelector( defaultTable, subtitle, saveFunc )
	local frameBack = vgui.Create( "DFrame" )
	frameBack:SetSize( ScrW(), ScrH() )
	frameBack:Center()
	frameBack:SetTitle( "" )
	frameBack:ShowCloseButton( false )
	frameBack:SetDraggable( false )
	frameBack:MakePopup()
	frameBack:SetAlpha( 0 )
	frameBack:AlphaTo( 255, 0.1, 0 )
	frameBack.Paint = function( self2 ) 
		BRICKS_SERVER.Func.DrawBlur( self2, 4, 4 )
	end

	local teamsTableCopy = table.Copy( defaultTable )

	local backPanel = vgui.Create( "DPanel", frameBack )
	backPanel:SetSize( ScrW()*0.4, 0 )
	backPanel.Paint = function( self2, w, h ) 
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 0 ) )
		draw.RoundedBox( 5, 1, 1, w-2, h-2, BRICKS_SERVER.Func.GetTheme( 2 ) )
	end

	local textArea = vgui.Create( "DPanel", backPanel )
	textArea:Dock( TOP )
	textArea:DockMargin( 10, 10, 10, 0 )
	textArea:SetTall( 30 )
	textArea.Paint = function( self2, w, h ) 
		draw.SimpleText( subtitle, "BRICKS_SERVER_Font20", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	local chooserBack = vgui.Create( "bricks_server_scrollpanel", backPanel )
	chooserBack:Dock( TOP )
	chooserBack:DockMargin( 10, 10, 10, 0 )
	chooserBack:SetTall( ScrH()*0.4 )
	chooserBack.Paint = function() end
	
	local spacing = 5
	local gridWide = backPanel:GetWide()-20
    local wantedSlotSize = 135
    local slotsWide = math.floor( gridWide/wantedSlotSize )
	local slotSize = (gridWide-((slotsWide-1)*spacing))/slotsWide

	local chooserLayout = vgui.Create( "DIconLayout", chooserBack )
    chooserLayout:Dock( FILL )
    chooserLayout:SetSpaceY( spacing )
	chooserLayout:SetSpaceX( spacing )
	
	function backPanel.RefreshTeams()
		chooserLayout:Clear()
		
		for k, v in pairs( RPExtraTeams ) do
			local materialEntry = chooserLayout:Add( "DButton" )
			materialEntry:SetSize( slotSize, slotSize )
			materialEntry:SetText( "" )
			local changeAlpha = 0
			local name = util.CRC( k )
			local icon
			materialEntry.Paint = function( self2, w, h )
				if( teamsTableCopy[v.command] ) then
					draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 4 ) )
				else
					draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
				end

				if( icon:IsDown() ) then
					changeAlpha = math.Clamp( changeAlpha+10, 0, 150 )
				elseif( icon:IsHovered() ) then
					changeAlpha = math.Clamp( changeAlpha+10, 0, 95 )
				else
					changeAlpha = math.Clamp( changeAlpha-10, 0, 95 )
				end

				surface.SetAlphaMultiplier( changeAlpha/255 )
				draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
				surface.SetAlphaMultiplier( 1 )

				if( string.len( v.name ) > 16 ) then
					draw.SimpleText( string.sub( v.name, 1, 16 ) .. "...", "BRICKS_SERVER_Font20", w/2, h-5, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
				else
					draw.SimpleText( v.name, "BRICKS_SERVER_Font20", w/2, h-5, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
				end
			end

			icon = vgui.Create( "DModelPanel", materialEntry )
			icon:Dock( FILL )
			icon:DockMargin( 0, 0, 0, 30 )
			if( istable( v.model ) ) then
				icon:SetModel( v.model[1] )
			else
				icon:SetModel( v.model )
			end
			function icon:LayoutEntity( Entity ) return end

			icon.DoClick = function()
				if( teamsTableCopy[v.command] ) then
					teamsTableCopy[v.command] = nil
				else
					teamsTableCopy[v.command] = true
				end
			end
		end

		chooserLayout:PerformLayout()
		chooserBack:Rebuild()
	end
	backPanel.RefreshTeams()

	local buttonPanel = vgui.Create( "DPanel", backPanel )
	buttonPanel:Dock( BOTTOM )
	buttonPanel:DockMargin( 10, 0, 10, 10 )
	buttonPanel:SetTall( 40 )
	buttonPanel.Paint = function( self2, w, h ) end

	local leftButton = vgui.Create( "DButton", buttonPanel )
	leftButton:Dock( LEFT )
	leftButton:SetText( "" )
	leftButton:DockMargin( 0, 0, 0, 0 )
	surface.SetFont( "BRICKS_SERVER_Font25" )
	local textX, textY = surface.GetTextSize( BRICKS_SERVER.Func.L( "confirm" ) )
	textX = textX+20
	leftButton:SetWide( math.max( (ScrW()/2560)*150, textX ) )
	local changeAlpha = 0
	leftButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end
		
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 4 ) )
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( BRICKS_SERVER.Func.L( "confirm" ), "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	leftButton.DoClick = function()
		saveFunc( teamsTableCopy )
		frameBack:AlphaTo( 0, 0.1, 0, function()
			if( IsValid( frameBack ) ) then
				frameBack:Remove()
			end
		end )
	end

	local rightButton = vgui.Create( "DButton", buttonPanel )
	rightButton:Dock( RIGHT )
	rightButton:SetText( "" )
	rightButton:DockMargin( 0, 0, 0, 0 )
	surface.SetFont( "BRICKS_SERVER_Font25" )
	local textX, textY = surface.GetTextSize( BRICKS_SERVER.Func.L( "cancel" ) )
	textX = textX+20
	rightButton:SetWide( math.max( (ScrW()/2560)*150, textX ) )
	local changeAlpha = 0
	rightButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end
		
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 4 ) )
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( BRICKS_SERVER.Func.L( "cancel" ), "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	rightButton.DoClick = function()
		frameBack:AlphaTo( 0, 0.1, 0, function()
			if( IsValid( frameBack ) ) then
				frameBack:Remove()
			end
		end )
	end

	backPanel:SetSize( backPanel:GetWide(), buttonPanel:GetTall()+(4*10)+textArea:GetTall()+chooserBack:GetTall()+10 )
	backPanel:Center()
end

function BRICKS_SERVER.Func.CreateShipmentSelector( defaultTable, subtitle, saveFunc )
	local frameBack = vgui.Create( "DFrame" )
	frameBack:SetSize( ScrW(), ScrH() )
	frameBack:Center()
	frameBack:SetTitle( "" )
	frameBack:ShowCloseButton( false )
	frameBack:SetDraggable( false )
	frameBack:MakePopup()
	frameBack:SetAlpha( 0 )
	frameBack:AlphaTo( 255, 0.1, 0 )
	frameBack.Paint = function( self2 ) 
		BRICKS_SERVER.Func.DrawBlur( self2, 4, 4 )
	end

	local shipmentsTableCopy = table.Copy( defaultTable )

	for k, v in pairs( shipmentsTableCopy ) do
		local found, foundKey = DarkRP.getShipmentByName( k )

		if( not found ) then
			shipmentsTableCopy[k] = nil
		end
	end

	local backPanel = vgui.Create( "DPanel", frameBack )
	backPanel:SetSize( ScrW()*0.4, 0 )
	backPanel.Paint = function( self2, w, h ) 
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 0 ) )
		draw.RoundedBox( 5, 1, 1, w-2, h-2, BRICKS_SERVER.Func.GetTheme( 2 ) )
	end

	local textArea = vgui.Create( "DPanel", backPanel )
	textArea:Dock( TOP )
	textArea:DockMargin( 10, 10, 10, 0 )
	textArea:SetTall( 30 )
	textArea.Paint = function( self2, w, h ) 
		draw.SimpleText( subtitle, "BRICKS_SERVER_Font20", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	local chooserBack = vgui.Create( "bricks_server_scrollpanel", backPanel )
	chooserBack:Dock( TOP )
	chooserBack:DockMargin( 10, 10, 10, 0 )
	chooserBack:SetTall( ScrH()*0.4 )
	chooserBack.Paint = function() end
	
	local spacing = 5
	local gridWide = backPanel:GetWide()-20
    local wantedSlotSize = 135
    local slotsWide = math.floor( gridWide/wantedSlotSize )
	local slotSize = (gridWide-((slotsWide-1)*spacing))/slotsWide

	local chooserLayout = vgui.Create( "DIconLayout", chooserBack )
    chooserLayout:Dock( FILL )
    chooserLayout:SetSpaceY( spacing )
	chooserLayout:SetSpaceX( spacing )
	
	function backPanel.RefreshTeams()
		chooserLayout:Clear()
		
		for k, v in pairs( CustomShipments ) do
			local materialEntry = chooserLayout:Add( "DButton" )
			materialEntry:SetSize( slotSize, slotSize )
			materialEntry:SetText( "" )
			local changeAlpha = 0
			local name = util.CRC( k )
			local icon
			materialEntry.Paint = function( self2, w, h )
				if( shipmentsTableCopy[v.name] ) then
					draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 4 ) )
				else
					draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
				end

				if( icon:IsDown() ) then
					changeAlpha = math.Clamp( changeAlpha+10, 0, 150 )
				elseif( icon:IsHovered() ) then
					changeAlpha = math.Clamp( changeAlpha+10, 0, 95 )
				else
					changeAlpha = math.Clamp( changeAlpha-10, 0, 95 )
				end

				surface.SetAlphaMultiplier( changeAlpha/255 )
				draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
				surface.SetAlphaMultiplier( 1 )

				if( string.len( v.name ) > 16 ) then
					draw.SimpleText( string.sub( v.name, 1, 16 ) .. "...", "BRICKS_SERVER_Font20", w/2, h-5, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
				else
					draw.SimpleText( v.name, "BRICKS_SERVER_Font20", w/2, h-5, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
				end
			end

			icon = vgui.Create( "DModelPanel", materialEntry )
			icon:Dock( FILL )
			icon:SetModel( v.model )
			if( IsValid( icon.Entity ) ) then
				function icon:LayoutEntity( Entity ) return end
				local mn, mx = icon.Entity:GetRenderBounds()
				local size = 0
				size = math.max( size, math.abs(mn.x) + math.abs(mx.x) )
				size = math.max( size, math.abs(mn.y) + math.abs(mx.y) )
				size = math.max( size, math.abs(mn.z) + math.abs(mx.z) )
		
				icon:SetFOV( 70 )
				icon:SetCamPos( Vector( size, size, size ) )
				icon:SetLookAt( (mn + mx) * 0.5 )
			end

			icon.DoClick = function()
				if( shipmentsTableCopy[v.name] ) then
					shipmentsTableCopy[v.name] = nil
				else
					shipmentsTableCopy[v.name] = true
				end
			end
		end

		chooserLayout:PerformLayout()
		chooserBack:Rebuild()
	end
	backPanel.RefreshTeams()

	local buttonPanel = vgui.Create( "DPanel", backPanel )
	buttonPanel:Dock( BOTTOM )
	buttonPanel:DockMargin( 10, 0, 10, 10 )
	buttonPanel:SetTall( 40 )
	buttonPanel.Paint = function( self2, w, h ) end

	local leftButton = vgui.Create( "DButton", buttonPanel )
	leftButton:Dock( LEFT )
	leftButton:SetText( "" )
	leftButton:DockMargin( 0, 0, 0, 0 )
	surface.SetFont( "BRICKS_SERVER_Font25" )
	local textX, textY = surface.GetTextSize( BRICKS_SERVER.Func.L( "confirm" ) )
	textX = textX+20
	leftButton:SetWide( math.max( (ScrW()/2560)*150, textX ) )
	local changeAlpha = 0
	leftButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end
		
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 4 ) )
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( BRICKS_SERVER.Func.L( "confirm" ), "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	leftButton.DoClick = function()
		saveFunc( shipmentsTableCopy )
		frameBack:AlphaTo( 0, 0.1, 0, function()
			if( IsValid( frameBack ) ) then
				frameBack:Remove()
			end
		end )
	end

	local rightButton = vgui.Create( "DButton", buttonPanel )
	rightButton:Dock( RIGHT )
	rightButton:SetText( "" )
	rightButton:DockMargin( 0, 0, 0, 0 )
	surface.SetFont( "BRICKS_SERVER_Font25" )
	local textX, textY = surface.GetTextSize( BRICKS_SERVER.Func.L( "cancel" ) )
	textX = textX+20
	rightButton:SetWide( math.max( (ScrW()/2560)*150, textX ) )
	local changeAlpha = 0
	rightButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end
		
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 4 ) )
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( BRICKS_SERVER.Func.L( "cancel" ), "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	rightButton.DoClick = function()
		frameBack:AlphaTo( 0, 0.1, 0, function()
			if( IsValid( frameBack ) ) then
				frameBack:Remove()
			end
		end )
	end

	backPanel:SetSize( backPanel:GetWide(), buttonPanel:GetTall()+(4*10)+textArea:GetTall()+chooserBack:GetTall()+10 )
	backPanel:Center()
end

function BRICKS_SERVER.Func.MaterialRequest( title, subtitle, default, func_confirm, func_cancel, confirmText, cancelText )
	local frameBack = vgui.Create( "DFrame" )
	frameBack:SetSize( ScrW(), ScrH() )
	frameBack:Center()
	frameBack:SetTitle( "" )
	frameBack:ShowCloseButton( false )
	frameBack:SetDraggable( false )
	frameBack:MakePopup()
	frameBack:SetAlpha( 0 )
	frameBack:AlphaTo( 255, 0.1, 0 )
	frameBack.Paint = function( self2, w, h ) 
		BRICKS_SERVER.Func.DrawBlur( self2, 4, 4 )

		surface.SetDrawColor( 0, 0, 0, 100 )
		surface.DrawRect( 0, 0, w, h )
	end

	surface.SetFont( "BRICKS_SERVER_Font20" )
	local textX, textY = surface.GetTextSize( subtitle )

	local backPanel = vgui.Create( "bricks_server_dframepanel", frameBack )
	backPanel:SetHeader( title )
	backPanel:SetWide( math.max( ScrW()*0.4, textX+30 ) )
	backPanel.onCloseFunc = function()
		frameBack:Remove()
	end

	local textArea = vgui.Create( "DPanel", backPanel )
	textArea:Dock( TOP )
	textArea:DockMargin( 10, 10, 10, 0 )
	textArea:SetTall( 30 )
	textArea.Paint = function( self2, w, h ) 
		draw.SimpleText( subtitle, "BRICKS_SERVER_Font20", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	local chooserBack = vgui.Create( "DPanel", backPanel )
	chooserBack:Dock( TOP )
	chooserBack:DockMargin( 10, 10, 10, 0 )
	chooserBack:SetTall( ScrH()*0.4 )
	chooserBack.Paint = function() end

	local materialsScroll = vgui.Create( "bricks_server_scrollpanel", chooserBack )
	materialsScroll:Dock( FILL )
	materialsScroll.Paint = function( self2, w, h ) end
	
	local spacing = 5
	local gridWide = backPanel:GetWide()-20
    local wantedSlotSize = 100
    local slotsWide = math.floor( gridWide/wantedSlotSize )
	local slotSize = (gridWide-((slotsWide-1)*spacing))/slotsWide

	local materialsGridCustom = vgui.Create( "DIconLayout", materialsScroll )
    materialsGridCustom:Dock( TOP )
    materialsGridCustom:DockMargin( 0, 0, 0, 0 )
    materialsGridCustom:SetSpaceY( spacing )
	materialsGridCustom:SetSpaceX( spacing )
	
	local materialsGridDefault = vgui.Create( "DIconLayout", materialsScroll )
    materialsGridDefault:Dock( TOP )
    materialsGridDefault:SetSpaceY( spacing )
	materialsGridDefault:SetSpaceX( spacing )
	
	local selected = default
	function backPanel.RefreshMaterials( time )
		local defaultMaterials = {}
		local customMaterials = {}

		materialsGridCustom:Clear()
		materialsGridDefault:Clear()

		for k, v in pairs( BRICKS_SERVER.CachedMaterials ) do
			if( string.StartWith( k, "http" ) ) then
				table.insert( customMaterials, { v, k } )
			else
				table.insert( defaultMaterials, { v, k } )
			end
		end

		table.SortByMember( defaultMaterials, 2, true )

		local materialCustomHeader = materialsGridCustom:Add( "DPanel" )
		materialCustomHeader:SetSize( gridWide-20, 40 )
		materialCustomHeader.Paint = function( self2, w, h )
			draw.SimpleText( BRICKS_SERVER.Func.L( "custom" ), "BRICKS_SERVER_Font25", 0, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )
		end

		for k, v in pairs( customMaterials ) do
			local materialEntry = materialsGridCustom:Add( "DButton" )
			materialEntry:SetSize( slotSize, slotSize )
			materialEntry:SetText( "" )
			local changeAlpha = 0
			local name = util.CRC( v[2] )
			materialEntry.Paint = function( self2, w, h )
				if( selected == v[2] ) then
					draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 4 ) )
				else
					draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
				end

				if( self2:IsDown() ) then
					changeAlpha = math.Clamp( changeAlpha+10, 0, 150 )
				elseif( self2:IsHovered() ) then
					changeAlpha = math.Clamp( changeAlpha+10, 0, 95 )
				else
					changeAlpha = math.Clamp( changeAlpha-10, 0, 95 )
				end

				surface.SetAlphaMultiplier( changeAlpha/255 )
				draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
				surface.SetAlphaMultiplier( 1 )

				if( BRICKS_SERVER.CachedMaterials[v[2]] ) then
					surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
					surface.SetMaterial( BRICKS_SERVER.CachedMaterials[v[2]] )
					local iconSize = h*0.5
					surface.DrawTexturedRect( (h-iconSize)/2, (h/2)-(iconSize/2), iconSize, iconSize )
				end

				draw.SimpleText( name, "BRICKS_SERVER_Font17", w/2, h-5, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
			end
			materialEntry.DoClick = function()
				selected = v[2]
			end
		end

		local customMaterialNew = materialsGridCustom:Add( "DButton" )
		customMaterialNew:SetSize( slotSize, slotSize )
		customMaterialNew:SetText( "" )
		local changeAlpha = 0
		local newMat = Material( "materials/bricks_server/add.png")
		customMaterialNew.Paint = function( self2, w, h )
			draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

			if( self2:IsDown() ) then
				changeAlpha = math.Clamp( changeAlpha+10, 0, 150 )
			elseif( self2:IsHovered() ) then
				changeAlpha = math.Clamp( changeAlpha+10, 0, 95 )
			else
				changeAlpha = math.Clamp( changeAlpha-10, 0, 95 )
			end

			surface.SetAlphaMultiplier( changeAlpha/255 )
			draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
			surface.SetAlphaMultiplier( 1 )

			if( newMat ) then
				surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
				surface.SetMaterial( newMat )
				local iconSize = 32
				surface.DrawTexturedRect( (h-iconSize)/2, (h/2)-(iconSize/2), iconSize, iconSize )
			end

			draw.SimpleText( BRICKS_SERVER.Func.L( "addNew" ), "BRICKS_SERVER_Font17", w/2, h-5, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
		end
		customMaterialNew.DoClick = function()
			BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "material" ), BRICKS_SERVER.Func.L( "directImage" ), "https://i.imgur.com/XBwi3Nh.png", function( text ) 
				selected = text
				BRICKS_SERVER.Func.CacheImageFromURL( text, function() backPanel.RefreshMaterials() end )
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
		end

		local materialDefaultHeader = materialsGridDefault:Add( "DPanel" )
		materialDefaultHeader:SetSize( gridWide-20, 40 )
		materialDefaultHeader.Paint = function( self2, w, h )
			draw.SimpleText( BRICKS_SERVER.Func.L( "default" ), "BRICKS_SERVER_Font25", 0, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )
		end

		for k, v in pairs( defaultMaterials ) do
			local materialEntry = materialsGridDefault:Add( "DButton" )
			materialEntry:SetSize( slotSize, slotSize )
			materialEntry:SetText( "" )
			local changeAlpha = 0
			materialEntry.Paint = function( self2, w, h )
				if( selected == v[2] ) then
					draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 4 ) )
				else
					draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
				end
				if( self2:IsDown() ) then
					changeAlpha = math.Clamp( changeAlpha-10, 0, 95 )
				elseif( self2:IsHovered() ) then
					changeAlpha = math.Clamp( changeAlpha+10, 0, 95 )
				else
					changeAlpha = math.Clamp( changeAlpha-10, 0, 95 )
				end

				surface.SetAlphaMultiplier( changeAlpha/255 )
				draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
				surface.SetAlphaMultiplier( 1 )

				if( BRICKS_SERVER.CachedMaterials[v[2]] ) then
					surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
					surface.SetMaterial( BRICKS_SERVER.CachedMaterials[v[2]] )
					local iconSize = h*0.5
					surface.DrawTexturedRect( (h-iconSize)/2, (h/2)-(iconSize/2), iconSize, iconSize )
				end

				draw.SimpleText( string.Replace( v[2], ".png", "" ), "BRICKS_SERVER_Font17", w/2, h-5, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
			end
			materialEntry.DoClick = function()
				selected = v[2]
			end
		end

		materialsGridCustom:SetTall( (math.ceil((#customMaterials+1)/slotsWide)*slotSize)+((math.ceil((#customMaterials+1)/slotsWide)-1)*spacing)+45 )
		materialsGridDefault:SetTall( (math.ceil(#defaultMaterials/slotsWide)*slotSize)+((math.ceil(#defaultMaterials/slotsWide)-1)*spacing)+45 )

		materialsGridCustom:PerformLayout()
		materialsGridDefault:PerformLayout()
		materialsScroll:Rebuild()
	end
	backPanel.RefreshMaterials()

	local buttonPanel = vgui.Create( "DPanel", backPanel )
	buttonPanel:Dock( BOTTOM )
	buttonPanel:DockMargin( 10, 0, 10, 10 )
	buttonPanel:SetTall( 40 )
	buttonPanel.Paint = function( self2, w, h ) end

	local leftButton = vgui.Create( "DButton", buttonPanel )
	leftButton:Dock( LEFT )
	leftButton:SetText( "" )
	leftButton:DockMargin( 0, 0, 0, 0 )
	surface.SetFont( "BRICKS_SERVER_Font25" )
	local textX, textY = surface.GetTextSize( confirmText )
	textX = textX+20
	leftButton:SetWide( math.max( (ScrW()/2560)*150, textX ) )
	local changeAlpha = 0
	leftButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end
		
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( confirmText, "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	leftButton.DoClick = function()
		if( BRICKS_SERVER.CachedMaterials[selected] ) then
			func_confirm( selected )
			frameBack:AlphaTo( 0, 0.1, 0, function()
				if( IsValid( frameBack ) ) then
					frameBack:Remove()
				end
			end )
		else
			notification.AddLegacy( BRICKS_SERVER.Func.L( "selectMaterial" ), 1, 3 )
		end
	end

	local rightButton = vgui.Create( "DButton", buttonPanel )
	rightButton:Dock( RIGHT )
	rightButton:SetText( "" )
	rightButton:DockMargin( 0, 0, 0, 0 )
	surface.SetFont( "BRICKS_SERVER_Font25" )
	local textX, textY = surface.GetTextSize( cancelText )
	textX = textX+20
	rightButton:SetWide( math.max( (ScrW()/2560)*150, textX ) )
	local changeAlpha = 0
	rightButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end
		
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( cancelText, "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	rightButton.DoClick = function()
		func_cancel( selected )
		frameBack:AlphaTo( 0, 0.1, 0, function()
			if( IsValid( frameBack ) ) then
				frameBack:Remove()
			end
		end )
	end

	backPanel:SetTall( buttonPanel:GetTall()+(4*10)+textArea:GetTall()+chooserBack:GetTall()+10+backPanel.headerHeight )
	backPanel:Center()
end]=])
A("addons/lib_bricks_framework/lua/","bricks_server/core/client/cl_drawing.lua",[=[
function BRICKS_SERVER.Func.ScreenScale( number, min, max )
    number = number*(ScrW()/2560)

    if( min and max ) then
        return math.Clamp( number, min, max )
    elseif( min or max ) then
        return min and math.max( min, number ) or math.min( max, number )
    else
        return number
    end
end

BRICKS_SERVER.UI = {
	Margin5 = BRICKS_SERVER.Func.ScreenScale( 5 ),
	Margin10 = BRICKS_SERVER.Func.ScreenScale( 10 ),
	Margin15 = BRICKS_SERVER.Func.ScreenScale( 15 ),
	Margin25 = BRICKS_SERVER.Func.ScreenScale( 25 ),
	Margin50 = BRICKS_SERVER.Func.ScreenScale( 50 ),
	Margin100 = BRICKS_SERVER.Func.ScreenScale( 100 )
}

function BRICKS_SERVER.Func.Repeat( val, amount )
	local args = {}
	for i = 1, amount do
		table.insert( args, val )
	end

	return unpack( args )
end

BRICKS_SERVER.DEVCONFIG.MainNavWidth = BRICKS_SERVER.Func.ScreenScale( 230 )
hook.Add( "OnScreenSizeChanged", "BRS.OnScreenSizeChanged.DevConfig", function()
    BRICKS_SERVER.DEVCONFIG.MainNavWidth = BRICKS_SERVER.Func.ScreenScale( 230 )
end )

--[[ FONTS ]]--
local function createFonts()
	surface.CreateFont( "BRICKS_SERVER_Font90", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 90 ),
		weight = 5000,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font25", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 25 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font24", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 24 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_NoSC_Font24", {
		font = "Montserrat Medium",
		extended = false,
		size = 24,
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font23", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 23 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font20", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 20 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_NoSC_Font20", {
		font = "Montserrat Medium",
		extended = false,
		size = 20,
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font17", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 17 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_NoSC_Font17", {
		font = "Montserrat Medium",
		extended = false,
		size = 17,
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font17B", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 17 ),
		weight = 5000,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font18", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 18 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font19", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 19 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font20B", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 20 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font26", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 26 ),
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font30", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 27 ),
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font32", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 32 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font33", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 33 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_NoSC_Font33", {
		font = "Montserrat Medium",
		extended = false,
		size = 33,
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font28B", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 28 ),
		weight = 650,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font36B", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 38 ),
		weight = 650,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font40", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 40 ),
		weight = 5000,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_NoSC_Font100", {
		font = "Montserrat Bold",
		extended = false,
		size = 100,
		weight = 5000,
		outline = false,
	} )
	surface.CreateFont( "BRICKS_SERVER_NoSC_Font70", {
		font = "Montserrat Medium",
		extended = false,
		size = 70,
		weight = 5000,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_NoSC_Font40", {
		font = "Montserrat Medium",
		extended = false,
		size = 40,
		weight = 5000,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font45", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 45 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font40B", {
		font = "Montserrat Bold",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 40 ),
		weight = 5000,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font50", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 70 ),
		weight = 5000,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font53", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 53 ),
		weight = 5000,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font20", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 20 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font11", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 11 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font13", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 13, 10 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font15", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 15 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font22B", {
		font = "Montserrat Bold",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 22 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font21", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 21 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font22", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 22 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font23B", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 23 ),
		weight = 5000,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_HUDFont", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 27 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font31", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 31 ),
		weight = 500,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_HUDFontS", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 25 ),
		weight = 5000,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_HUDFontB", {
		font = "Montserrat Medium",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 30 ),
		weight = 5000,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font100", {
		font = "Montserrat Bold",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 75 ),
		weight = 5000,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font50", {
		font = "Montserrat Bold",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 50 ),
		weight = 5000,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font30B", {
		font = "Montserrat Bold",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 30 ),
		weight = 5000,
		outline = false,
	} )

	surface.CreateFont( "BRICKS_SERVER_Font60B", {
		font = "Montserrat Bold",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 60 ),
		weight = 5000,
		outline = false,
	} )

	-- New Fonts
	surface.CreateFont( "BRS.Font.Bold20", {
		font = "Montserrat Bold",
		extended = false,
		size = BRICKS_SERVER.Func.ScreenScale( 20 ),
		weight = 500,
		outline = false,
	} )
end
-- SUNSET PERF 29/10/2026 : une seule creation au chargement : un lua refresh de ce fichier ne
-- recree pas les 47 polices (identiques) chez tous les joueurs connectes. DrawBlur n'est defini
-- que plus bas dans ce fichier : s'il existe deja, ce fichier a deja tourne (polices creees).
if( not BRICKS_SERVER.Func.DrawBlur ) then
	createFonts()
end

hook.Add( "OnScreenSizeChanged", "BRS.OnScreenSizeChanged.Fonts", createFonts )

--[[ FUNCTIONS ]]--
local blur = Material("pp/blurscreen")
function BRICKS_SERVER.Func.DrawBlur( p, a, d )
	local x, y = p:LocalToScreen(0, 0)
	surface.SetDrawColor( 255, 255, 255 )
    surface.SetMaterial( blur )
    
	for i = 1, d do
		blur:SetFloat( "$blur", (i / d ) * ( a ) )
		blur:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect( x * -1, y * -1, ScrW(), ScrH() )
	end
end

local panelMeta = FindMetaTable( "Panel" )
function panelMeta:SetBRSToolTip( posX, posY, sizeW, sizeH, text, visiblePanel )
	self.OnCursorEntered = function()
		if( self.Menu and IsValid( self.Menu ) ) then return end
		
		if( IsValid( BRS_TOOLTIP ) ) then
			BRS_TOOLTIP:Remove()
		end

		local textTable = text
		if( not istable( text ) ) then
			textTable = { text }
		end

		BRS_TOOLTIP = vgui.Create( "DPanel" )
		BRS_TOOLTIP:MakePopup()
		BRS_TOOLTIP:DockPadding( 10, 5, 0, 0 )
		BRS_TOOLTIP.Paint = function( self2, w, h )
			BRICKS_SERVER.BSHADOWS.BeginShadow()
			local x, y = self2:LocalToScreen( 0, 0 )
			draw.RoundedBox( 8, x, y, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )			
			BRICKS_SERVER.BSHADOWS.EndShadow(1, 1, 1, 255, 0, 0, false )
		end

		local textX, textY = 0, 0
		for k, v in pairs( textTable ) do
			local textString = v
			local textColor = BRICKS_SERVER.Func.GetTheme( 6 )
			local textFont = "BRICKS_SERVER_Font20"
			if( istable( v ) ) then
				textString = v[1] or BRICKS_SERVER.Func.L( "errorNoText" )
				textColor = v[2] or BRICKS_SERVER.Func.GetTheme( 6 )
				textFont = v[3] or "BRICKS_SERVER_Font20"
			end

			surface.SetFont( textFont )
			
			local newTextX, newTextY = surface.GetTextSize( textString )
			if( newTextX > textX ) then
				textX = newTextX
			end
			textY = textY+newTextY

			local textPanel = vgui.Create( "DLabel", BRS_TOOLTIP )
			textPanel:SetText( textString )
			textPanel:SetFont( textFont )
			textPanel:Dock( TOP )
			textPanel:SetTall( newTextY )

			if( isfunction( textColor ) ) then
				textPanel.Think = function()
					textPanel:SetTextColor( textColor() )
				end
			else
				textPanel:SetTextColor( textColor )
			end
		end

		BRS_TOOLTIP:SetSize( textX+20, textY+10 )
		BRS_TOOLTIP:SetPos( posX+sizeW+5, posY+(sizeH/2)-(BRS_TOOLTIP:GetTall()/2) )
		BRS_TOOLTIP:SetAlpha( 0 )
		BRS_TOOLTIP:AlphaTo( 255, 0.1 )
		BRS_TOOLTIP.Think = function()
			if( IsValid( BRS_TOOLTIP ) and not self:IsHovered() ) then
				BRS_TOOLTIP:Remove()
			end
		end
	end

	self.OnCursorExited = function()
		if( IsValid( BRS_TOOLTIP ) ) then
			BRS_TOOLTIP:Remove()
		end
	end

	self.OnRemove = function()
		if( IsValid( BRS_TOOLTIP ) ) then
			BRS_TOOLTIP:Remove()
		end
	end
end

local entityMeta = FindMetaTable( "Entity" )
function entityMeta:SetBRSEntityToolTip( text )
	if( not IsValid( self ) ) then return end

	if( not BRS_ENTITY_TOOLTIPS ) then
		BRS_ENTITY_TOOLTIPS = {}
	end

	local textTable = text
	if( not istable( text ) ) then
		textTable = { text }
	end

	local textX, textY = 0, 0
	for k, v in pairs( textTable ) do
		local textString = v
		local textColor = BRICKS_SERVER.Func.GetTheme( 6 )
		local textFont = "BRICKS_SERVER_Font20"
		if( istable( v ) ) then
			textString = v[1] or BRICKS_SERVER.Func.L( "errorNoText" )
			textColor = v[2] or BRICKS_SERVER.Func.GetTheme( 6 )
			textFont = v[3] or "BRICKS_SERVER_Font20"
		end

		surface.SetFont( textFont )
		
		local newTextX, newTextY = surface.GetTextSize( textString )
		if( newTextX > textX ) then
			textX = newTextX
		end
		textY = textY+newTextY
	end

	BRS_ENTITY_TOOLTIPS[self] = { textTable, textX+20, textY+10 }
end

hook.Add( "HUDPaint", "BRS.HUDPaint.EntityToolTips", function()
	-- SUNSET PERF 29/10/2026 : capture du 28/10 : 0,058 ms par image (ents.FindInSphere + tables
	-- a chaque image des qu'on vise a moins de 100 unites). Aucun addon n'appelle
	-- SetBRSEntityToolTip : sans infobulle enregistree, rien ne peut etre dessine.
	if( not BRS_ENTITY_TOOLTIPS or next( BRS_ENTITY_TOOLTIPS ) == nil ) then return end

	if( LocalPlayer():GetEyeTrace() and LocalPlayer():GetEyeTrace().HitPos ) then
		local hitPos = LocalPlayer():GetEyeTrace().HitPos

		if( LocalPlayer():GetPos():DistToSqr( hitPos ) > 10000 ) then return end

		local entTable = {}
		for k, v in pairs( ents.FindInSphere( hitPos, 25 ) ) do
			if( IsValid( v ) and BRS_ENTITY_TOOLTIPS and BRS_ENTITY_TOOLTIPS[v] ) then
				table.insert( entTable, { hitPos:DistToSqr( v:GetPos() ), v } )
			end
		end

		table.sort( entTable, function(a, b) return a[1] < b[1] end )

		local ent = (entTable[1] or {})[2]
		if( ent and IsValid( ent ) ) then
			local pos = Vector( ent:GetPos().x, ent:GetPos().y, ent:GetPos().z+25 )
			local pos2d = pos:ToScreen()

			local textTable, width, height = BRS_ENTITY_TOOLTIPS[ent][1], BRS_ENTITY_TOOLTIPS[ent][2], BRS_ENTITY_TOOLTIPS[ent][3]
			local xPos, yPos = pos2d.x, pos2d.y

			draw.RoundedBox( 5, xPos, yPos, width, height, BRICKS_SERVER.Func.GetTheme( 0 ) )

			local textX, textY = 0, 0
			for i = 1, #textTable do
				local textString = textTable[i] or ""
				local textColor = BRICKS_SERVER.Func.GetTheme( 6 )
				local textFont = "BRICKS_SERVER_Font20"
				if( istable( textTable[i] ) ) then
					textString = textTable[i][1] or BRICKS_SERVER.Func.L( "errorNoText" )
					textColor = textTable[i][2] or BRICKS_SERVER.Func.GetTheme( 6 )
					textFont = textTable[i][3] or "BRICKS_SERVER_Font20"
				end

				draw.SimpleText( textString, textFont, xPos+10, yPos+5+textY, ((isfunction( textColor ) and textColor()) or textColor), 0, 0 )
	
				surface.SetFont( textFont )
				
				local newTextX, newTextY = surface.GetTextSize( textString )
				if( newTextX > textX ) then
					textX = newTextX
				end
				textY = textY+newTextY
			end
		end
	end
end )

hook.Add( "EntityRemoved", "BRS.EntityRemoved.RemoveEntityToolTips", function( ent )
	if( BRS_ENTITY_TOOLTIPS and BRS_ENTITY_TOOLTIPS[ent] ) then
		BRS_ENTITY_TOOLTIPS[ent] = nil
	end
end )

local notifQueue = {}
local function createNotif()
	if( not notifQueue[1] ) then return end

	local headerText, headerColor, subText, subColor = notifQueue[1][1], notifQueue[1][2], notifQueue[1][3], notifQueue[1][4]

	surface.PlaySound( "common/warning.wav" )

	BRS_CENTER_NOTIF_PANEL = vgui.Create( "DPanel" )
	BRS_CENTER_NOTIF_PANEL:SetSize( ScrW(), ScrH() )
	BRS_CENTER_NOTIF_PANEL:SetPos( -BRS_CENTER_NOTIF_PANEL:GetWide(), (ScrH()/2)-(BRS_CENTER_NOTIF_PANEL:GetTall()/2) )
	BRS_CENTER_NOTIF_PANEL:MoveTo( (ScrW()/2)-(BRS_CENTER_NOTIF_PANEL:GetWide()/2), (ScrH()/2)-(BRS_CENTER_NOTIF_PANEL:GetTall()/2), 0.5, 0, 1 )
	local spacing = 4
	BRS_CENTER_NOTIF_PANEL.Paint = function( self, w, h )
		draw.SimpleText( headerText, "BRICKS_SERVER_Font53", w/2-1, h/3+1+spacing, BRICKS_SERVER.Func.GetTheme( 3 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
		draw.SimpleText( headerText, "BRICKS_SERVER_Font53", w/2, h/3+spacing, headerColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
		draw.SimpleText( subText, "BRICKS_SERVER_Font30", w/2-1, h/3+1-spacing, BRICKS_SERVER.Func.GetTheme( 3 ), TEXT_ALIGN_CENTER, 0 )
		draw.SimpleText( subText, "BRICKS_SERVER_Font30", w/2, h/3-spacing, subColor, TEXT_ALIGN_CENTER, 0 )
	end
	
	timer.Simple( 3, function()
		if( IsValid( BRS_CENTER_NOTIF_PANEL ) ) then
			BRS_CENTER_NOTIF_PANEL:MoveTo( ScrW(), (ScrH()/2)-(BRS_CENTER_NOTIF_PANEL:GetTall()/2), 0.5, 0, 1, function()
				if( IsValid( BRS_CENTER_NOTIF_PANEL ) ) then
					BRS_CENTER_NOTIF_PANEL:Remove()
					table.remove( notifQueue, 1 )
					createNotif()
				end
			end )
		end
	end )
end

function BRICKS_SERVER.Func.AddCenterNotification( headerText, headerColor, subText, subColor )
	if( BRS_CENTER_NOTIF_PANEL and IsValid( BRS_CENTER_NOTIF_PANEL ) ) then 
		for k, v in pairs( notifQueue ) do
			if( v[1] == headerText and v[3] == subText ) then
				return
			end
		end

		table.insert( notifQueue, { headerText, headerColor, subText, subColor } )
	else
		table.insert( notifQueue, { headerText, headerColor, subText, subColor } )
		createNotif()
	end
end

--[[ PAINTING ]]--
function BRICKS_SERVER.Func.DrawProgress( text, status )
	if( status >= 1 ) then return end
	
	local width, height = ScrW()*0.1, 10
	local y = (ScrH()/4)*3-50

	draw.RoundedBox( 5, (ScrW()/2)-(width/2), y, width, height, BRICKS_SERVER.Func.GetTheme( 3 ))

	draw.RoundedBox( 5, (ScrW()/2)-(width/2), y, width*math.Clamp( status, 0, 1 ), height, BRICKS_SERVER.Func.GetTheme( 5 ) )
end

local gradientDown = Material( 'vgui/gradient_down' )
local gradientUp = Material( 'vgui/gradient_up' )
local gradientLeft = Material( 'vgui/gradient-l' )
local gradientRight = Material( 'vgui/gradient-r' )
function BRICKS_SERVER.Func.DrawMaterialShadow( x, y, w, h, GradientType )
	if( GradientType == "Down" ) then
		surface.SetMaterial( gradientDown )
	elseif( GradientType == "Up" ) then
		surface.SetMaterial( gradientUp )	
	elseif( GradientType == "Left" ) then
		surface.SetMaterial( gradientLeft )	
	elseif( GradientType == "Right" ) then
		surface.SetMaterial( gradientRight )
	end
	surface.SetDrawColor( 0, 0, 0, 175 )
	surface.DrawTexturedRect( x, y, w, h )
end

function BRICKS_SERVER.Func.DrawCircle( x, y, radius, color )
	if( radius <= 0 ) then return end
	
	if( color and istable( color ) and color.r and color.g and color.b ) then
		surface.SetDrawColor( color )
	end
	
	draw.NoTexture()

	local cir = {}

	table.insert( cir, { x = x, y = y, u = 0.5, v = 0.5 } )
	for i = 0, 45 do
		local a = math.rad( ( i / 45 ) * -360 )
		table.insert( cir, { x = x + math.sin( a ) * radius, y = y + math.cos( a ) * radius, u = math.sin( a ) / 2 + 0.5, v = math.cos( a ) / 2 + 0.5 } )
	end

	local a = math.rad( 0 ) -- This is needed for non absolute segment counts
	table.insert( cir, { x = x + math.sin( a ) * radius, y = y + math.cos( a ) * radius, u = math.sin( a ) / 2 + 0.5, v = math.cos( a ) / 2 + 0.5 } )

	surface.DrawPoly( cir )
end

function BRICKS_SERVER.Func.PrecachedArc( cx, cy, radius, thickness, startang, endang, roughness )
	local triarc = {}
	-- local deg2rad = math.pi / 180
	
	-- Define step
	local roughness = math.max(roughness or 1, 1)
	local step = roughness
	
	-- Correct start/end ang
	local startang,endang = startang or 0, endang or 0
	
	if startang > endang then
		step = math.abs(step) * -1
	end
	
	-- Create the inner circle's points.
	local inner = {}
	local r = radius - thickness
	for deg=startang, endang, step do
		local rad = math.rad(deg)
		-- local rad = deg2rad * deg
		local ox, oy = cx+(math.cos(rad)*r), cy+(-math.sin(rad)*r)
		table.insert(inner, {
			x=ox,
			y=oy,
			u=(ox-cx)/radius + .5,
			v=(oy-cy)/radius + .5,
		})
	end	
	
	-- Create the outer circle's points.
	local outer = {}
	for deg=startang, endang, step do
		local rad = math.rad(deg)
		-- local rad = deg2rad * deg
		local ox, oy = cx+(math.cos(rad)*radius), cy+(-math.sin(rad)*radius)
		table.insert(outer, {
			x=ox,
			y=oy,
			u=(ox-cx)/radius + .5,
			v=(oy-cy)/radius + .5,
		})
	end	
	
	-- Triangulize the points.
	-- SUNSET FIX 26/10/2026 : N points = N-1 segments = 2*(N-1) triangles. Avec #inner*2, les 2 derniers
	-- triangles avaient un sommet nil et DrawPoly plantait ("at least three vertices") a chaque dessin.
	for tri=1,(#inner-1)*2 do -- twice as many triangles as there are degrees.
		local p1,p2,p3
		p1 = outer[math.floor(tri/2)+1]
		p3 = inner[math.floor((tri+1)/2)+1]
		if tri%2 == 0 then --if the number is even use outer.
			p2 = outer[math.floor((tri+1)/2)]
		else
			p2 = inner[math.floor((tri+1)/2)]
		end
	
		table.insert(triarc, {p1,p2,p3})
	end
	
	-- Return a table of triangles to draw.
	return triarc
end

function BRICKS_SERVER.Func.DrawCachedArc( arc, color )
	draw.NoTexture()

	if( color ) then
		surface.SetDrawColor( color )
	end

	for k,v in ipairs(arc) do
		surface.DrawPoly(v)
	end
end


function BRICKS_SERVER.Func.DrawArc( cx, cy, radius, thickness, startang, endang, color )
	BRICKS_SERVER.Func.DrawCachedArc( BRICKS_SERVER.Func.PrecachedArc( cx, cy, radius, thickness, startang, endang ), color )
end

local radiusAnim, fadeAnim, endRadius = 0.2, 0.2, 0
function BRICKS_SERVER.Func.DrawClickCircle( panel, w, h, color, cornerRadius )
	if( panel:IsDown() and not panel.doClickAnim ) then
		endRadius = math.sqrt( ((w/2)^2)+((h/2)^2) )
		panel.doClickAnimEndTime = CurTime()+radiusAnim+fadeAnim
		panel.doClickAnim = true
	end

	if( panel.doClickAnim ) then
		local timeLeft = (panel.doClickAnimEndTime or 0)-CurTime()
		if( timeLeft <= 0 ) then
			panel.doClickAnimEndTime = nil
			panel.doClickAnim = false
		end

		local radiusTimeLeft = (panel.doClickAnimEndTime or 0)-fadeAnim-CurTime()
		local radius = endRadius*math.Clamp( (radiusAnim-radiusTimeLeft)/radiusAnim, 0, 1 )

		local fade = 1
		if( CurTime() >= (panel.doClickAnimEndTime or 0)-fadeAnim ) then
			fade = math.Clamp( timeLeft/fadeAnim, 0, 1 )
		end

		surface.SetAlphaMultiplier( fade )
		draw.NoTexture()
		surface.SetDrawColor( color )
		if( cornerRadius ) then
			BRICKS_SERVER.Func.DrawRoundedMask( cornerRadius, 0, 0, w, h, function()
				BRICKS_SERVER.Func.DrawCircle( w/2, h/2, radius, radius )
			end )
		else
			BRICKS_SERVER.Func.DrawCircle( w/2, h/2, radius, radius )
		end
		surface.SetAlphaMultiplier( 1 )

	end
end

local g_grds, g_wgrd, g_sz
function BRICKS_SERVER.Func.DrawGradientBox(x, y, w, h, al, ...)
	g_grds = {...}

	x = math.Round( x )
	y = math.Round( y )
	w = math.Round( w )
	h = math.Round( h )

	al = math.Clamp(math.floor(al), 0, 1)
	if(al == 1) then
		local t = w
		w, h = h, t
	end
	g_wgrd = w / (#g_grds - 1)
	local n
	for i = 0, w do
		for c = 1, #g_grds do
			n = c
			if(i <= g_wgrd * c) then
				break
			end
		end
		g_sz = i - (g_wgrd * (n - 1))
		surface.SetDrawColor(
			Lerp(g_sz/g_wgrd, g_grds[n].r, g_grds[n + 1].r),
			Lerp(g_sz/g_wgrd, g_grds[n].g, g_grds[n + 1].g),
			Lerp(g_sz/g_wgrd, g_grds[n].b, g_grds[n + 1].b),
			Lerp(g_sz/g_wgrd, g_grds[n].a, g_grds[n + 1].a))
		if(al == 1) then
			surface.DrawRect(x, y + i, h, 1)
		else
			surface.DrawRect(x + i, y, 1, h)
		end
	end
end

local gradientMatR, gradientMatU, gradientMatD = Material("gui/gradient"), Material("gui/gradient_up"), Material("gui/gradient_down")
function BRICKS_SERVER.Func.DrawTexturedGradientBox(x, y, w, h, direction, ...)
	local colors = {...}
	local horizontal = direction != 1
	local secSize = math.ceil( ((horizontal and w) or h)/math.ceil( #colors/2 ) )
	
	local previousPos = (horizontal and x or y)-secSize
	for k, v in pairs( colors ) do
		if( k % 2 != 0 ) then
			previousPos = previousPos+secSize
			surface.SetDrawColor( v )
			surface.DrawRect( (horizontal and previousPos or x), (horizontal and y or previousPos), (horizontal and secSize or w), (horizontal and h or secSize) )
		end
	end

	local previousGradPos = (horizontal and x or y)-secSize
	for k, v in pairs( colors ) do
		if( k % 2 == 0 ) then
			previousGradPos = previousGradPos+secSize
			surface.SetDrawColor( v )
			surface.SetMaterial( horizontal and gradientMatR or gradientMatU )
			if( horizontal ) then
				surface.DrawTexturedRectUV( (horizontal and previousGradPos or x), (horizontal and y or previousGradPos), (horizontal and secSize or w), (horizontal and h or secSize), 1, 0, 0, 1)
			else
				surface.DrawTexturedRect( (horizontal and previousGradPos or x), (horizontal and y or previousGradPos), (horizontal and secSize or w), (horizontal and h or secSize))
			end

			if( colors[k+1] ) then
				surface.SetDrawColor( v )
				surface.SetMaterial( horizontal and gradientMatR or gradientMatD )
				surface.DrawTexturedRect((horizontal and previousGradPos+secSize or x), (horizontal and y or previousGradPos+secSize), (horizontal and secSize or w), (horizontal and h or secSize))
			end
		end
	end
end

-- Credits: https://github.com/Facepunch/garrysmod/blob/master/garrysmod/lua/includes/modules/draw.lua, https://gist.github.com/MysteryPancake/e8d367988ef05e59843f669566a9a59f
BRICKS_SERVER.MaskMaterial = CreateMaterial("!brsmask","UnlitGeneric",{
	["$translucent"] = 1,
	["$vertexalpha"] = 1,
	["$alpha"] = 1,
})

local whiteColor = Color( 255, 255, 255 )
local renderTarget
function BRICKS_SERVER.Func.DrawRoundedMask( cornerRadius, x, y, w, h, drawFunc )
	if( not renderTarget ) then
		renderTarget = GetRenderTargetEx( "BRS_GRADIENT_ROUNDEDBOX", ScrW(), ScrH(), RT_SIZE_FULL_FRAME_BUFFER, MATERIAL_RT_DEPTH_NONE, 2, CREATERENDERTARGETFLAGS_UNFILTERABLE_OK, IMAGE_FORMAT_RGBA8888 )
	end

	render.PushRenderTarget( renderTarget )
	render.OverrideAlphaWriteEnable( true, true )
	render.Clear( 0, 0, 0, 0 ) 

	drawFunc()

	--Draw the mask
	render.OverrideBlendFunc( true, BLEND_ZERO, BLEND_SRC_ALPHA, BLEND_DST_ALPHA, BLEND_ZERO )
	draw.RoundedBox( cornerRadius, x, y, w, h, whiteColor )
	render.OverrideBlendFunc( false )
	render.OverrideAlphaWriteEnable( false )
	render.PopRenderTarget() 

	--Update material
	BRICKS_SERVER.MaskMaterial:SetTexture( "$basetexture", renderTarget )

	--Clear material for upcoming draw calls
	draw.NoTexture()

	surface.SetDrawColor( 255, 255, 255, 255 ) 
	surface.SetMaterial( BRICKS_SERVER.MaskMaterial ) 
	render.SetMaterial( BRICKS_SERVER.MaskMaterial )
	render.DrawScreenQuad() 
end

function BRICKS_SERVER.Func.DrawGradientRoundedBox( cornerRadius, x, y, w, h, al, ... )
	local varArgs = { ... }
	BRICKS_SERVER.Func.DrawRoundedMask( cornerRadius, x, y, w, h, function()
		BRICKS_SERVER.Func.DrawGradientBox( x, y, w, h, al, unpack( varArgs ) )
	end )
end

function BRICKS_SERVER.Func.StartStencil()
	render.ClearStencil()
	render.SetStencilEnable( true )

	render.SetStencilWriteMask( 1 )
	render.SetStencilTestMask( 1 )

	render.SetStencilFailOperation( STENCILOPERATION_REPLACE )
	render.SetStencilPassOperation( STENCILOPERATION_ZERO )
	render.SetStencilZFailOperation( STENCILOPERATION_ZERO )
	render.SetStencilCompareFunction( STENCILCOMPARISONFUNCTION_NEVER )
	render.SetStencilReferenceValue( 1 )
end

function BRICKS_SERVER.Func.MiddleStencil()
	render.SetStencilFailOperation( STENCILOPERATION_ZERO )
	render.SetStencilPassOperation( STENCILOPERATION_REPLACE )
	render.SetStencilZFailOperation( STENCILOPERATION_ZERO )
	render.SetStencilCompareFunction( STENCILCOMPARISONFUNCTION_EQUAL )
	render.SetStencilReferenceValue( 1 )
end

function BRICKS_SERVER.Func.EndStencil()
	render.SetStencilEnable( false )
	render.ClearStencil()
end

function BRICKS_SERVER.Func.DrawPartialRoundedBox( cornerRadius, x, y, w, h, color, roundedBoxW, roundedBoxH, roundedBoxX, roundedBoxY )
	BRICKS_SERVER.Func.StartStencil()

	surface.SetDrawColor( 255, 255, 255, 255 )
	surface.DrawRect( x, y, w, h )

	BRICKS_SERVER.Func.MiddleStencil()

	draw.RoundedBox( cornerRadius, (roundedBoxX or x), (roundedBoxY or y), roundedBoxW, roundedBoxH, color )

	BRICKS_SERVER.Func.EndStencil()
end

function BRICKS_SERVER.Func.DrawPartialRoundedBoxEx( cornerRadius, x, y, w, h, color, roundedBoxW, roundedBoxH, roundedBoxX, roundedBoxY, roundTopLeft, roundTopRight, roundBottomLeft, roundBottomRight )
	BRICKS_SERVER.Func.StartStencil()

	surface.SetDrawColor( 255, 255, 255, 255 )
	surface.DrawRect( x, y, w, h )

	BRICKS_SERVER.Func.MiddleStencil()

	draw.RoundedBoxEx( cornerRadius, (roundedBoxX or x), (roundedBoxY or y), roundedBoxW, roundedBoxH, color, roundTopLeft, roundTopRight, roundBottomLeft, roundBottomRight )

	BRICKS_SERVER.Func.EndStencil()
end

-- Credits: https://github.com/FPtje/DarkRP/blob/master/gamemode/modules/base/cl_util.lua
local function charWrap(text, remainingWidth, maxWidth)
    local totalWidth = 0

    text = text:gsub(".", function(char)
        totalWidth = totalWidth + surface.GetTextSize(char)

        -- Wrap around when the max width is reached
        if totalWidth >= remainingWidth then
            -- totalWidth needs to include the character width because it's inserted in a new line
            totalWidth = surface.GetTextSize(char)
            remainingWidth = maxWidth
            return "\n" .. char
        end

        return char
    end)

    return text, totalWidth
end

function BRICKS_SERVER.Func.TextWrap(text, font, maxWidth)
    local totalWidth = 0

    surface.SetFont(font)

    local spaceWidth = surface.GetTextSize(' ')
    text = text:gsub("(%s?[%S]+)", function(word)
		local char = string.sub(word, 1, 1)
		if char == "\n" or char == "\t" then
			totalWidth = 0
		end

		local wordlen = surface.GetTextSize(word)
		totalWidth = totalWidth + wordlen

		-- Wrap around when the max width is reached
		if wordlen >= maxWidth then -- Split the word if the word is too big
			local splitWord, splitPoint = charWrap(word, maxWidth - (totalWidth - wordlen), maxWidth)
			totalWidth = splitPoint
			return splitWord
		elseif totalWidth < maxWidth then
			return word
		end

		-- Split before the word
		if char == ' ' then
			totalWidth = wordlen - spaceWidth
			return '\n' .. string.sub(word, 2)
		end

		totalWidth = wordlen
		return '\n' .. word
	end)

    return text, string.len( text )-string.len( string.Replace( text, "\n", "" ) )+1
end

-- Credits: https://github.com/FPtje/DarkRP/blob/master/gamemode/modules/base/cl_drawfunctions.lua
local function safeText(text)
    return string.match(text, "^#([a-zA-Z_]+)$") and text .. " " or text
end

function BRICKS_SERVER.Func.DrawNonParsedText(text, font, x, y, color, xAlign)
    return draw.DrawText(safeText(text), font, x, y, color, xAlign)
end]=])
A("addons/lib_bricks_framework/lua/","bricks_server/core/client/cl_main.lua",[=[
net.Receive( "BRS.Net.SendConfig", function( len, ply )
    if( not BRICKS_SERVER.TEMP.Configs ) then
        BRICKS_SERVER.TEMP.Configs = {}
    end

    local uniqueStr = net.ReadString()
    local currentPart = net.ReadUInt( 5 )
    local totalParts = net.ReadUInt( 5 )
    local dataLen = net.ReadUInt( 16 )
    local partData = net.ReadData( dataLen )

    if( currentPart > 1 ) then
        if( BRICKS_SERVER.TEMP.Configs[uniqueStr] ) then
            BRICKS_SERVER.TEMP.Configs[uniqueStr] = BRICKS_SERVER.TEMP.Configs[uniqueStr] .. partData
        end
    else
        BRICKS_SERVER.TEMP.Configs[uniqueStr] = partData
    end

    if( currentPart == totalParts and BRICKS_SERVER.TEMP.Configs[uniqueStr] ) then
        if( totalParts > 1 and not BRICKS_SERVER.TEMP.Configs[uniqueStr] ) then return end

        local configUnCompressed = util.JSONToTable( util.Decompress( BRICKS_SERVER.TEMP.Configs[uniqueStr] ) ) or BRICKS_SERVER.BASECONFIG

        if( not BRICKS_SERVER.CONFIG ) then
            BRICKS_SERVER.CONFIG = table.Copy( configUnCompressed ) or {}
        else
            for k, v in pairs( configUnCompressed ) do
                BRICKS_SERVER.CONFIG[k] = v
            end
        end
    
        if( BRICKS_SERVER.Func.HasAdminAccess and BRICKS_SERVER.Func.HasAdminAccess( LocalPlayer() ) ) then
            BS_ConfigCopyTable = table.Copy( BRICKS_SERVER.CONFIG )
        end
    
        hook.Run( "BRS.Hooks.ConfigReceived", configUnCompressed )
    
        -- SUNSET PERF 22/12/2026 : reconstruire le menu Q fige le jeu, et seule la liste des PNJ (outil NPC Placer)
        -- depend de cette config. Le premier rechargement apres InitPostEntity reste fait (onglets ajoutes a ce moment-la).
        local npcsJSON = util.TableToJSON( BRICKS_SERVER.CONFIG.NPCS or {} )
        if( BRICKS_SERVER.TEMP.SunsetSpawnmenuNPCS != npcsJSON ) then
            if( BRICKS_SERVER.INITPOSTENTITY_LOADED ) then BRICKS_SERVER.TEMP.SunsetSpawnmenuNPCS = npcsJSON end
            RunConsoleCommand( "spawnmenu_reload" )
        end
    end
end )

local function GetImageFromURL( url, failFunc )
    local CRC = util.CRC( url )
    local Extension = string.Split( url, "." )
    Extension = Extension[#Extension] or "png"

    if( not file.Exists( "bricks_server/images", "DATA" ) ) then
        file.CreateDir( "bricks_server/images" )
    end
    
    if( file.Exists( "bricks_server/images/" .. CRC .. "." .. Extension, "DATA" ) ) then
        BRICKS_SERVER.CachedMaterials[url] = Material( "data/bricks_server/images/" .. CRC .. "." .. Extension )

        if( failFunc ) then
            failFunc( BRICKS_SERVER.CachedMaterials[url], key )
        end

        return BRICKS_SERVER.CachedMaterials[url], key
    else
        http.Fetch( url, function( body )
            file.Write( "bricks_server/images/" .. CRC .. "." .. Extension, body )
            BRICKS_SERVER.CachedMaterials[url] = Material( "data/bricks_server/images/" .. CRC .. "." .. Extension )

            if( failFunc ) then
                failFunc( BRICKS_SERVER.CachedMaterials[url], key )
            end
        end )
    end
end

BRICKS_SERVER.CachedMaterials = {}

function BRICKS_SERVER.Func.CacheImageFromURL( url, failFunc )
    BRICKS_SERVER.CachedMaterials[url] = false

    if( not BRICKS_SERVER.CachedMaterials[url] ) then
        BRICKS_SERVER.CachedMaterials[url] = GetImageFromURL( url, failFunc )
    end
end

function BRICKS_SERVER.Func.CacheImageFromFile( filePath, fileName )
    BRICKS_SERVER.CachedMaterials[fileName] = Material( filePath )
end

function BRICKS_SERVER.Func.GetImage( key, onGetFunc )
    if( BRICKS_SERVER.CachedMaterials[key] ) then
        if( onGetFunc ) then
            onGetFunc( BRICKS_SERVER.CachedMaterials[key], key )
        else
            return BRICKS_SERVER.CachedMaterials[key], key
        end
    else
        if( string.StartWith( key, "http") ) then
            BRICKS_SERVER.Func.CacheImageFromURL( key, onGetFunc )
        end
    end
end

local files, directories = file.Find( "materials/bricks_server/*", "GAME" )
for k, v in pairs( files ) do
    BRICKS_SERVER.CachedMaterials[v] = Material( "materials/bricks_server/" .. v )
end

net.Receive( "BRS.Net.ProfileAdminSend", function( len, ply )
	local requestedID64 = net.ReadString()
	local profileTable = net.ReadTable()

	if( not requestedID64 or not profileTable ) then return end
	local requestedPly = player.GetBySteamID64( requestedID64 )

	if( IsValid( requestedPly ) ) then
		if( IsValid( BS_ADMIN_PROFILE ) and BS_ADMIN_PROFILE:IsVisible() and BS_ADMIN_PROFILE.RefreshProfile ) then
			BS_ADMIN_PROFILE:RefreshProfile( requestedID64, profileTable )
		end
	else
		notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidPlayerProfile" ), 1, 5 )
	end
end )

function BRICKS_SERVER.Func.ConfigChange( moduleKey )
    if( not BRICKS_SERVER.Func.HasAdminAccess( LocalPlayer() ) ) then return end

    if( (BS_ConfigsChanged or {})[moduleKey] ) then return end

    if( not BS_ConfigsChanged ) then
        BS_ConfigsChanged = {}
    end

    BS_ConfigsChanged[moduleKey] = true
end

function BRICKS_SERVER.Func.LoadClientConfig()
    BRICKS_SERVER.CLIENTCONFIG = BRICKS_SERVER.CLIENTCONFIG or {}

    for k, v in pairs( BRICKS_SERVER.BASECLIENTCONFIG ) do
        local type = v[2] or ""

        if( type == "number" or type == "bind" ) then
            BRICKS_SERVER.CLIENTCONFIG[k] = cookie.GetNumber( "bricks_server_" .. k, v[3] or 0 )
        elseif( type == "bool" ) then
            BRICKS_SERVER.CLIENTCONFIG[k] = tobool( cookie.GetNumber( "bricks_server_" .. k, v[3] or 0 ) )
        else
            BRICKS_SERVER.CLIENTCONFIG[k] = cookie.GetString( "bricks_server_" .. k, v[3] or "" )
        end
    end
end
BRICKS_SERVER.Func.LoadClientConfig()

function BRICKS_SERVER.Func.ChangeClientConfig( key, value )
    if( BRICKS_SERVER.BASECLIENTCONFIG[key] ) then
        BRICKS_SERVER.CLIENTCONFIG = BRICKS_SERVER.CLIENTCONFIG or {}

        if( BRICKS_SERVER.BASECLIENTCONFIG[key][2] and BRICKS_SERVER.BASECLIENTCONFIG[key][2] == "bool" ) then
            BRICKS_SERVER.CLIENTCONFIG[key] = value and 1 or 0
            cookie.Set( "bricks_server_" .. key, (value and 1 or 0) )
        else
            BRICKS_SERVER.CLIENTCONFIG[key] = value
            cookie.Set( "bricks_server_" .. key, value )
        end

        if( BRICKS_SERVER.BASECLIENTCONFIG[key][4] and isfunction( BRICKS_SERVER.BASECLIENTCONFIG[key][4] ) ) then
            BRICKS_SERVER.BASECLIENTCONFIG[key][4]( value )
        end
    end
end

function BRICKS_SERVER.Func.GetClientConfig( key )
    if( not BRICKS_SERVER.BASECLIENTCONFIG[key] ) then return end

    local type = BRICKS_SERVER.BASECLIENTCONFIG[key][2] or ""

    if( type == "number" ) then
        return BRICKS_SERVER.CLIENTCONFIG[key] or ((BRICKS_SERVER.BASECLIENTCONFIG[key] or {})[3] or 0)
    elseif( type == "string" ) then
        return BRICKS_SERVER.CLIENTCONFIG[key] or ((BRICKS_SERVER.BASECLIENTCONFIG[key] or {})[3] or "")
    elseif( type == "bind" ) then
        return BRICKS_SERVER.CLIENTCONFIG[key] or ((BRICKS_SERVER.BASECLIENTCONFIG[key] or {})[3] or 0)
    elseif( type == "bool" ) then
        return tobool( BRICKS_SERVER.CLIENTCONFIG[key] )
    end
end

function BRICKS_SERVER.Func.GetClientBind( key )
    if( not BRICKS_SERVER.BASECLIENTCONFIG[key] ) then return BRICKS_SERVER.Func.L( "unbound" ), 0 end

    local bindNum = BRICKS_SERVER.Func.GetClientConfig( key ) or BRICKS_SERVER.BASECLIENTCONFIG[key][3]
    if( BRICKS_SERVER.DEVCONFIG.KEY_BINDS[bindNum] ) then
        return BRICKS_SERVER.DEVCONFIG.KEY_BINDS[bindNum], bindNum
    else
        return BRICKS_SERVER.Func.L( "unbound" ), bindNum
    end
end

function BRICKS_SERVER.Func.SetClientCookie( key, type, value )
    if( type == "bool" ) then
        cookie.Set( "bricks_server_cc_" .. key, value and 1 or 0 )
    else
        cookie.Set( "bricks_server_cc_" .. key, value )
    end
end

function BRICKS_SERVER.Func.GetClientCookie( key, type )
    if( type == "number" ) then
        return cookie.GetNumber( "bricks_server_cc_" .. key, 0 )
    elseif( type == "bool" ) then
        return tobool( cookie.GetNumber( "bricks_server_cc_" .. key, 0 ) )
    else
        return cookie.GetString( "bricks_server_cc_" .. key, "" )
    end
end

BRICKS_SERVER.ConfigPages = BRICKS_SERVER.ConfigPages or {}
function BRICKS_SERVER.Func.AddConfigPage( name, vguiElement, addon, shouldCreate )
    for k, v in pairs( BRICKS_SERVER.ConfigPages ) do
        if( v[2] == vguiElement ) then return end
    end

    table.insert( BRICKS_SERVER.ConfigPages, { name, vguiElement, addon, shouldCreate } )
end

BRICKS_SERVER.Func.AddConfigPage( BRICKS_SERVER.Func.L( "themes" ), "bricks_server_config_themes" )
BRICKS_SERVER.Func.AddConfigPage( BRICKS_SERVER.Func.L( "groups" ), "bricks_server_config_groups" )
BRICKS_SERVER.Func.AddConfigPage( BRICKS_SERVER.Func.L( "general" ), "bricks_server_config_general" )
BRICKS_SERVER.Func.AddConfigPage( BRICKS_SERVER.Func.L( "itemWhitelisting" ), "bricks_server_config_itemwhitelist" )
BRICKS_SERVER.Func.AddConfigPage( BRICKS_SERVER.Func.L( "rarities" ), "bricks_server_config_rarities" )
BRICKS_SERVER.Func.AddConfigPage( BRICKS_SERVER.Func.L( "itemRarities" ), "bricks_server_config_itemrarities" )
BRICKS_SERVER.Func.AddConfigPage( BRICKS_SERVER.Func.L( "languages" ), "bricks_server_config_languages" )
BRICKS_SERVER.Func.AddConfigPage( "NPCS", "bricks_server_config_npcs" )

function BRICKS_SERVER.Func.FillVariableConfigs( parent, configKey, configChanged, specialConfigs )
    if( not BRICKS_SERVER.BASECONFIG[configKey] or not parent or not IsValid( parent ) ) then return end

    local spacing = 5
    local gridWide = (ScrW()*0.6)-BRICKS_SERVER.DEVCONFIG.MainNavWidth-20
    local slotsWide = (ScrW() >= 1080 and 2) or 1
    local slotWide = (gridWide-((slotsWide-1)*spacing))/slotsWide
    local slotTall = 80

    if( not parent.grid or not IsValid( parent.grid ) ) then
        parent.grid = vgui.Create( "DIconLayout", parent )
        parent.grid:Dock( TOP )
        parent.grid:DockMargin( 0, 0, 0, 5 )
        parent.grid:SetTall( slotTall )
        parent.grid:SetSpaceY( spacing )
        parent.grid:SetSpaceX( spacing )
    end

    if( not parent.grid or not IsValid( parent.grid ) ) then return end

    local configs, specialConfigs = {}, specialConfigs or {}

    for k, v in pairs( BRICKS_SERVER.BASECONFIG[configKey] ) do
        if( isnumber( v ) or isstring( v ) or isbool( v ) ) then
            configs[k] = v
        end
    end

    if( specialConfigs ) then
        for k, v in pairs( specialConfigs ) do
            configs[k] = v
        end
    end

    for k, v in pairs( configs ) do
        parent.slots = (parent.slots or 0)+1
        local slots = parent.slots
        local slotsTall = math.ceil( slots/slotsWide )
        parent.grid:SetTall( (slotsTall*slotTall)+((slotsTall-1)*spacing) )

        local header = k
        if( istable( v ) and v[3] ) then
            header = v[3]
        end

        local description
        if( istable( v ) and v[2] ) then
            description = v[2]
        end

        local variableBack = parent.grid:Add( "DPanel" )
        variableBack:SetSize( slotWide, slotTall )
        variableBack.Paint = function( self2, w, h )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

            draw.SimpleText( header, "BRICKS_SERVER_Font20", 10, 5, BRICKS_SERVER.Func.GetTheme( 5 ), 0, 0 )

            if( description ) then
                surface.SetFont( "BRICKS_SERVER_Font20" )
                local headerX, headerY = surface.GetTextSize( header )

                draw.SimpleText( description, "BRICKS_SERVER_Font20", 10+headerX+5, 5, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
            end
        end

        if( not specialConfigs[k] and (isstring( v ) or isnumber( v )) ) then
            local valueEntryBack = vgui.Create( "DPanel", variableBack )
            valueEntryBack:Dock( BOTTOM )
            valueEntryBack:DockMargin( 10, 10, 10, 10 )
            valueEntryBack:SetTall( 40 )
            local Alpha = 0
            local valueEntry
            local color1 = BRICKS_SERVER.Func.GetTheme( 1 )
            valueEntryBack.Paint = function( self2, w, h )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
        
                if( valueEntry:IsEditing() ) then
                    Alpha = math.Clamp( Alpha+5, 0, 100 )
                else
                    Alpha = math.Clamp( Alpha-5, 0, 100 )
                end
                
                draw.RoundedBox( 5, 0, 0, w, h, Color( color1.r, color1.g, color1.b, Alpha ) )
            end

            if( isnumber( v ) ) then
                valueEntry = vgui.Create( "bricks_server_numberwang", valueEntryBack )
                valueEntry:Dock( FILL )
                valueEntry:SetMinMax( 0, 9999999999999 )
                valueEntry:SetValue( ((BS_ConfigCopyTable or BRICKS_SERVER.CONFIG)[configKey] or {})[k] or 0 )
                valueEntry.OnValueChanged = function( self2, value )
                    BS_ConfigCopyTable[configKey][k] = tonumber( valueEntry:GetValue() )
                    BRICKS_SERVER.Func.ConfigChange( configChanged )
                end
            else
                valueEntry = vgui.Create( "bricks_server_textentry", valueEntryBack )
                valueEntry:Dock( FILL )
                valueEntry:SetValue( ((BS_ConfigCopyTable or BRICKS_SERVER.CONFIG)[configKey] or {})[k] or "" )
                valueEntry.OnChange = function( self2, value )
                    BS_ConfigCopyTable[configKey][k] = valueEntry:GetValue()
                    BRICKS_SERVER.Func.ConfigChange( configChanged )
                end
            end
        elseif( specialConfigs[k] or isbool( v ) ) then
            local toggleButton = vgui.Create( "DButton", variableBack )
            toggleButton:Dock( BOTTOM )
            toggleButton:DockMargin( 10, 10, 10, 10 )
            toggleButton:SetTall( 40 )
            toggleButton:SetText( "" )
            local alpha = 0
            toggleButton.Paint = function( self2, w, h )
                local buttonText = BRICKS_SERVER.Func.L( "edit" )
                local buttonColor = BRICKS_SERVER.Func.GetTheme( 2 )
                local buttonDownColor = BRICKS_SERVER.Func.GetTheme( 1 )

                if( not specialConfigs[k] and isbool( v ) ) then
                    local enabled = BS_ConfigCopyTable[configKey][k]
                    buttonText = (enabled and BRICKS_SERVER.Func.L( "enabled" )) or BRICKS_SERVER.Func.L( "disabled" )
                    buttonColor = (enabled and BRICKS_SERVER.DEVCONFIG.BaseThemes.Green) or BRICKS_SERVER.DEVCONFIG.BaseThemes.Red
                    buttonDownColor = (enabled and BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen) or BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkRed
                end
    
                if( not self2:IsDown() and self2:IsHovered() ) then
                    alpha = math.Clamp( alpha+5, 0, 200 )
                else
                    alpha = math.Clamp( alpha-5, 0, 255 )
                end
    
                draw.RoundedBox( 5, 0, 0, w, h, buttonColor )
    
                surface.SetAlphaMultiplier( alpha/255 )
                draw.RoundedBox( 5, 0, 0, w, h, buttonDownColor )
                surface.SetAlphaMultiplier( 1 )
    
                BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, buttonDownColor )
    
                draw.SimpleText( buttonText, "BRICKS_SERVER_Font20", w/2, h/2-1, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end
            if( specialConfigs[k] and istable( v ) and v[1] ) then
                toggleButton.DoClick = v[1]
            else
                toggleButton.DoClick = function()
                    BS_ConfigCopyTable[configKey][k] = not BS_ConfigCopyTable[configKey][k]
                    BRICKS_SERVER.Func.ConfigChange( configChanged )
                end
            end
        end
    end
end

BRS_SERVER_OS_DIFF = 0

net.Receive( "BRS.Net.SendServerTime", function()
    local svrOSTime = net.ReadInt( 32 )
    local svrCurTime = net.ReadInt( 32 )

    BRS_SERVER_OS_DIFF = os.time()-svrOSTime+svrCurTime-CurTime()
end )

function BRICKS_SERVER.Func.GetServerTime()
    return os.time()-BRS_SERVER_OS_DIFF
end

net.Receive( "BRS.Net.OpenBrickServer", function()
    if( BRICKS_SERVER.Func.HasAdminAccess( LocalPlayer() ) ) then
        BS_ConfigsChanged = {}
        BS_ConfigCopyTable = table.Copy( BRICKS_SERVER.CONFIG )
    end

	if( not IsValid( BRICKS_SERVER_MENU ) ) then
		BRICKS_SERVER_MENU = vgui.Create( "bricks_server_menu" )
		BRICKS_SERVER_MENU:FillTabs()
    elseif( not BRICKS_SERVER_MENU:IsVisible() ) then
        BRICKS_SERVER_MENU:SetVisible( true )
        if( BRICKS_SERVER_MENU.FillProfile ) then BRICKS_SERVER_MENU.FillProfile() end
        if( BRICKS_SERVER.Func.HasAdminAccess( LocalPlayer() ) ) then
            hook.Run( "BRS.Hooks.RefreshConfig" )
            if( BRICKS_SERVER_MENU.FillPlayers ) then BRICKS_SERVER_MENU.FillPlayers() end
            if( BRICKS_SERVER_MENU.RefreshAdminPerms ) then BRICKS_SERVER_MENU.RefreshAdminPerms() end
        end
    end
end )

BRICKS_SERVER.AdminPlayerFunctions = {}
function BRICKS_SERVER.Func.AddAdminPlayerFunc( title, category, func )
    if( not BRICKS_SERVER.AdminPlayerFunctions ) then
        BRICKS_SERVER.AdminPlayerFunctions = {}
    end

    table.insert( BRICKS_SERVER.AdminPlayerFunctions, { title, category, func } )
end

BRICKS_SERVER.Func.AddAdminPlayerFunc( BRICKS_SERVER.Func.L( "profile" ), BRICKS_SERVER.Func.L( "view" ), function( ply ) 
    if( not IsValid( BS_ADMIN_PROFILE ) ) then
        BS_ADMIN_PROFILE = vgui.Create( "bricks_server_admin_profile" )
    end

    net.Start( "BRS.Net.ProfileAdminRequest" )
        net.WriteString( ply:SteamID64() or "" )
    net.SendToServer()
end )

concommand.Add( "brs_removeonclose", function( ply, cmd, args )
	BRS_REMOVEONCLOSE = not BRS_REMOVEONCLOSE
end )

hook.Add( "InitPostEntity", "BRS.InitPostEntity.NetworkReady", function()
	net.Start( "BRS.Net.SendNetworkReady" )
	net.SendToServer()
end )

net.Receive( "BRS.Net.SendTopNotification", function()
    local text = net.ReadString()
    local time = net.ReadUInt( 8 ) or 5
    local color = net.ReadColor() or BRICKS_SERVER.Func.GetTheme( 5 )

    BRICKS_SERVER.Func.CreateTopNotification( text, time, color )
end )

net.Receive( "BRS.Net.SendNotification", function()
    local text = net.ReadString()
    local type = net.ReadUInt( 8 ) or 1
    local time = net.ReadUInt( 8 ) or 3

    notification.AddLegacy( text, type, time )
end )

net.Receive( "BRS.Net.SendChatNotification", function()
    chat.AddText( net.ReadColor(), net.ReadString(), " ", net.ReadColor(), net.ReadString() )
end )

net.Receive( "BRS.Net.UseMenuNPC", function()
    local vguiElement = net.ReadString()
    local title = net.ReadString()

    if( not vguiElement ) then return end

    if( IsValid( BRICKS_SERVER.TEMP.NPCMenu ) ) then
        BRICKS_SERVER.TEMP.NPCMenu:Remove()
    end

    BRICKS_SERVER.TEMP.NPCMenu = vgui.Create( "bricks_server_dframe" )
	BRICKS_SERVER.TEMP.NPCMenu:SetHeader( title )
    BRICKS_SERVER.TEMP.NPCMenu:SetSize( ScrW()*0.6-BRICKS_SERVER.DEVCONFIG.MainNavWidth, ScrH()*0.65 )
    BRICKS_SERVER.TEMP.NPCMenu:Center()
    
    local vguiPanel = vgui.Create( vguiElement, BRICKS_SERVER.TEMP.NPCMenu )
    vguiPanel:Dock( FILL )
    if( vguiPanel.FillPanel ) then
        vguiPanel:FillPanel()
    end
end )

function BRICKS_SERVER.Func.SendAdminConfig()
    if( BS_ConfigsChanged and table.Count( BS_ConfigsChanged ) > 0 ) then
        local configToSend = {}
        for k, v in pairs( BS_ConfigsChanged ) do
            if( (BS_ConfigCopyTable or BRICKS_SERVER.CONFIG)[k] ) then
                configToSend[k] = (BS_ConfigCopyTable or BRICKS_SERVER.CONFIG)[k]
            end
        end

        local configData = util.Compress( util.TableToJSON( configToSend ) )

        net.Start( "BRS.Net.UpdateConfig" )
            net.WriteData( configData, string.len( configData ) )
        net.SendToServer()
    end
end]=])
A("addons/lib_bricks_framework/lua/","bricks_server/core/client/cl_npc_system.lua",[=[
function BRICKS_SERVER.Func.CreateNPCEditor( NPCKey, oldNPCTable, onSave, onCancel )
	BS_NPC_EDITOR = vgui.Create( "DFrame" )
	BS_NPC_EDITOR:SetSize( ScrW(), ScrH() )
	BS_NPC_EDITOR:Center()
	BS_NPC_EDITOR:SetTitle( "" )
	BS_NPC_EDITOR:ShowCloseButton( false )
	BS_NPC_EDITOR:SetDraggable( false )
	BS_NPC_EDITOR:MakePopup()
	BS_NPC_EDITOR:SetAlpha( 0 )
	BS_NPC_EDITOR:AlphaTo( 255, 0.1, 0 )
	BS_NPC_EDITOR.Paint = function( self2 ) 
		BRICKS_SERVER.Func.DrawBlur( self2, 4, 4 )
	end

	local backPanel = vgui.Create( "DPanel", BS_NPC_EDITOR )
	backPanel.Paint = function( self2, w, h ) 
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 0 ) )
		draw.RoundedBox( 5, 1, 1, w-2, h-2, BRICKS_SERVER.Func.GetTheme( 2 ) )
	end

	local NPCTable = table.Copy( oldNPCTable )

	local textArea

	local actions = {
		[1] = { BRICKS_SERVER.Func.L( "name" ), Material( "materials/bricks_server/name.png" ), function()
			BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newNameQuery" ), NPCTable.Name, function( text ) 
				NPCTable.Name = text
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
		end, "Name" },
		[2] = { BRICKS_SERVER.Func.L( "model" ), Material( "materials/bricks_server/icon.png" ), function()
			BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newModelQuery" ), (NPCTable.Model or ""), function( text ) 
				if( text == "" ) then
					NPCTable.Model = nil
				else
					NPCTable.Model = text
				end
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
		end, "Model" },
		[3] = { BRICKS_SERVER.Func.L( "type" ), Material( "materials/bricks_server/amount.png" ), function()
			local options = {}
			for k, v in pairs( BRICKS_SERVER.DEVCONFIG.NPCTypes ) do
				options[k] = k
			end
			BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "npcTypeQuery" ), (NPCTable.Type or ""), options, function( value, data ) 
				if( BRICKS_SERVER.DEVCONFIG.NPCTypes[data] ) then
					NPCTable.Type = data
					backPanel.FillActions()
					backPanel.FillOptions()
				else
					notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidType" ), 1, 3 )
				end
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
		end, "Type" }
	}

	local originalActionsLen = #actions
	function backPanel.FillActions()
		for k, v in pairs( actions ) do
			if( k > originalActionsLen ) then
				actions[k] = nil
			end
		end

		if( BRICKS_SERVER.DEVCONFIG.NPCTypes[(NPCTable.Type or "")] and BRICKS_SERVER.DEVCONFIG.NPCTypes[(NPCTable.Type or "")].ReqInfo ) then
			for k, v in pairs( BRICKS_SERVER.DEVCONFIG.NPCTypes[(NPCTable.Type or "")].ReqInfo ) do
				local actionTable = {}
				if( v[2] == "string" ) then
					actionTable = { v[1], Material( "materials/bricks_server/more_24.png" ), function()
						BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "valueQuery", v[1] ), (NPCTable.ReqInfo or {})[k] or "", function( text ) 
							NPCTable.ReqInfo = NPCTable.ReqInfo or {}
							NPCTable.ReqInfo[k] = text
						end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
					end }
				elseif( v[2] == "integer" ) then
					actionTable = { v[1], Material( "materials/bricks_server/more_24.png" ), function()
						BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "valueQuery", v[1] ), (NPCTable.ReqInfo or {})[k] or 0, function( number ) 
							NPCTable.ReqInfo = NPCTable.ReqInfo or {}
							NPCTable.ReqInfo[k] = number
						end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), true )
					end }
				elseif( v[2] == "table" ) then
					actionTable = { v[1], Material( "materials/bricks_server/more_24.png" ), function()
						local options = BRICKS_SERVER.Func.GetList( v[3] ) or {}
						BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "valueQuery", v[1] ), (NPCTable.ReqInfo or {})[k] or "", options, function( value, data ) 
							if( options[data] ) then
								NPCTable.ReqInfo = NPCTable.ReqInfo or {}
								NPCTable.ReqInfo[k] = data
							else
								notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidOption" ), 1, 3 )
							end
						end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
					end }
				end

				table.insert( actions, actionTable )
			end
		end
	end
	backPanel.FillActions()
	
	function backPanel.FillOptions()
		backPanel:Clear()

		textArea = vgui.Create( "DPanel", backPanel )
		textArea:Dock( TOP )
		textArea:DockMargin( 10, 10, 10, 0 )
		textArea:SetTall( 30 )
		textArea.Paint = function( self2, w, h ) 
			draw.SimpleText( BRICKS_SERVER.Func.L( "npcEditor" ), "BRICKS_SERVER_Font20", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end

		for k, v in ipairs( actions ) do
			local actionButton = vgui.Create( "DButton", backPanel )
			actionButton:SetText( "" )
			actionButton:Dock( TOP )
			actionButton:DockMargin( 10, 10, 10, 0 )
			actionButton:SetTall( 40 )
			local changeAlpha = 0
			actionButton.Paint = function( self2, w, h )
				if( self2:IsDown() ) then
					changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
				elseif( self2:IsHovered() ) then
					changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
				else
					changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
				end
				
				draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
		
				surface.SetAlphaMultiplier( changeAlpha/255 )
					draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
				surface.SetAlphaMultiplier( 1 )

				if( v[2] ) then
					surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
					surface.SetMaterial( v[2] )
					local iconSize = 24
					surface.DrawTexturedRect( (h-iconSize)/2, (h/2)-(iconSize/2), iconSize, iconSize )
				end

				if( v[4] and NPCTable[v[4]] and not v[5] ) then
					draw.SimpleText( v[1] .. " - " .. string.sub( NPCTable[v[4]], 1, 20 ), "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				elseif( v[5] and isfunction( v[5] ) ) then
					draw.SimpleText( v[1] .. " - " .. v[5](), "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				else
					draw.SimpleText( v[1], "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				end
			end
			actionButton.DoClick = function()
				if( v[3] ) then
					v[3]()
				end
			end
		end

		local buttonPanel = vgui.Create( "DPanel", backPanel )
		buttonPanel:Dock( BOTTOM )
		buttonPanel:DockMargin( 10, 10, 10, 10 )
		buttonPanel:SetTall( 40 )
		buttonPanel.Paint = function( self2, w, h ) end

		local leftButton = vgui.Create( "DButton", buttonPanel )
		leftButton:Dock( LEFT )
		leftButton:SetText( "" )
		leftButton:DockMargin( 0, 0, 0, 0 )
		local changeAlpha = 0
		leftButton.Paint = function( self2, w, h )
			if( self2:IsHovered() ) then
				changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
			else
				changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
			end
			
			draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.Green )

			surface.SetAlphaMultiplier( changeAlpha/255 )
			draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen )
			surface.SetAlphaMultiplier( 1 )

			draw.SimpleText( BRICKS_SERVER.Func.L( "save" ), "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		leftButton.DoClick = function()
			onSave( NPCTable )

			BS_NPC_EDITOR:AlphaTo( 0, 0.1, 0, function()
				if( IsValid( BS_NPC_EDITOR ) ) then
					BS_NPC_EDITOR:Remove()
				end
			end )
		end

		local rightButton = vgui.Create( "DButton", buttonPanel )
		rightButton:Dock( RIGHT )
		rightButton:SetText( "" )
		rightButton:DockMargin( 0, 0, 0, 0 )
		local changeAlpha = 0
		rightButton.Paint = function( self2, w, h )
			if( self2:IsHovered() ) then
				changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
			else
				changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
			end
			
			draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.Red )

			surface.SetAlphaMultiplier( changeAlpha/255 )
			draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkRed )
			surface.SetAlphaMultiplier( 1 )

			draw.SimpleText( BRICKS_SERVER.Func.L( "cancel" ), "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		rightButton.DoClick = function()
			onCancel()

			BS_NPC_EDITOR:AlphaTo( 0, 0.1, 0, function()
				if( IsValid( BS_NPC_EDITOR ) ) then
					BS_NPC_EDITOR:Remove()
				end
			end )
		end

		backPanel:SetSize( (2*10)+(2*150)+80, buttonPanel:GetTall()+(4*10)+textArea:GetTall()+(#actions*50) )
		backPanel:Center()

		leftButton:SetWide( (backPanel:GetWide()-30)/2 )
		rightButton:SetWide( (backPanel:GetWide()-30)/2 )
	end
	backPanel.FillOptions()
end]=])
A("addons/lib_bricks_framework/lua/","bricks_server/core/client/cl_player.lua",[=[
BRICKS_SERVER.LOCALPLYMETA = {}

setmetatable( BRICKS_SERVER.LOCALPLYMETA, BRICKS_SERVER.PLAYERMETA )]=])

