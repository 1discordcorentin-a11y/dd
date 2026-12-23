-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_1a98e5516fd6.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_zero_meth/lua/","zmlab2/util/sh_materials.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.materials = zmlab2.materials or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

-- SUNSET PERF 17/12/2026 : images chargees a la premiere utilisation (zclib.Materials.Get) et plus
-- pendant l'ecran de connexion : 0,3 s de blocage en moins pour chaque joueur qui arrive.
-- Cote serveur rien ne change. Le registre vient du pack Workshop de Zero : on l'enveloppe ici.
local Material = Material
if CLIENT then
	local fMaterial = Material
	Material = function(sChemin, sOptions) return { bDiffere = true, sChemin, sOptions } end
	if zclib.Materials.Get ~= zclib.Materials.SunsetGet then
		local fGet = zclib.Materials.Get
		function zclib.Materials.Get(index)
			local m = fGet(index)
			if istable(m) and m.bDiffere then
				m = fMaterial(m[1], m[2])
				zclib.Materials.Add(index, m)
			end
			return m
		end
		zclib.Materials.SunsetGet = zclib.Materials.Get
	end
end

zclib.Materials.Add("icon_bee", Material("materials/zerochain/zmlab2/ui/icon_bee.png", "smooth"))
zclib.Materials.Add("icon_acid", Material("materials/zerochain/zmlab2/ui/icon_acid.png", "smooth"))
zclib.Materials.Add("icon_alu", Material("materials/zerochain/zmlab2/ui/icon_alu.png", "smooth"))
zclib.Materials.Add("icon_lox", Material("materials/zerochain/zmlab2/ui/icon_lox.png", "smooth"))
zclib.Materials.Add("icon_cold", Material("materials/zerochain/zmlab2/ui/icon_cold.png", "smooth"))
zclib.Materials.Add("icon_hot", Material("materials/zerochain/zmlab2/ui/icon_hot.png", "smooth"))
zclib.Materials.Add("icon_error", Material("materials/zerochain/zmlab2/ui/icon_error.png", "smooth"))
zclib.Materials.Add("tank_overlay", Material("materials/zerochain/zmlab2/ui/tank_overlay.png", "smooth"))
zclib.Materials.Add("air_pressure_pointer", Material("materials/zerochain/zmlab2/ui/air_pressure_pointer.png", "smooth"))
zclib.Materials.Add("liquid_glow_top", Material("materials/zerochain/zmlab2/ui/liquid_glow_top.png", "smooth"))
zclib.Materials.Add("icon_sponge", Material("materials/zerochain/zmlab2/ui/icon_sponge.png", "smooth"))
zclib.Materials.Add("icon_pipe", Material("materials/zerochain/zmlab2/ui/icon_pipe.png", "smooth"))
zclib.Materials.Add("icon_pipe_smoke", Material("materials/zerochain/zmlab2/ui/icon_pipe_smoke.png", "smooth"))
zclib.Materials.Add("long_pipe", Material("materials/zerochain/zmlab2/ui/long_pipe.png", "smooth"))
zclib.Materials.Add("pipe_connect", Material("materials/zerochain/zmlab2/ui/pipe_connect.png", "smooth"))
zclib.Materials.Add("icon_fire_extinguisher", Material("materials/zerochain/zmlab2/ui/icon_fire_extinguisher.png", "smooth"))
zclib.Materials.Add("icon_fold", Material("materials/zerochain/zmlab2/ui/icon_fold.png", "smooth"))
zclib.Materials.Add("icon_light", Material("materials/zerochain/zmlab2/ui/icon_light.png", "smooth"))
zclib.Materials.Add("icon_tray", Material("materials/zerochain/zmlab2/ui/icon_tray.png", "smooth"))
zclib.Materials.Add("temp_bg", Material("materials/zerochain/zmlab2/ui/temp_bg.png", "smooth"))
zclib.Materials.Add("icon_liquid", Material("materials/zerochain/zmlab2/ui/icon_liquid.png", "smooth"))
zclib.Materials.Add("errorgame_overlay", Material("materials/zerochain/zmlab2/ui/errorgame_overlay.png", "smooth"))
zclib.Materials.Add("icon_pipe_off", Material("materials/zerochain/zmlab2/ui/icon_pipe_off.png", "smooth"))
zclib.Materials.Add("icon_pipe_on", Material("materials/zerochain/zmlab2/ui/icon_pipe_on.png", "smooth"))
zclib.Materials.Add("icon_meth", Material("materials/zerochain/zmlab2/ui/icon_meth.png", "smooth"))
zclib.Materials.Add("pipe_smoke01", Material("materials/zerochain/zmlab2/ui/pipe_smoke01.png", "smooth"))
zclib.Materials.Add("pipe_smoke02", Material("materials/zerochain/zmlab2/ui/pipe_smoke02.png", "smooth"))
zclib.Materials.Add("pipe_smoke03", Material("materials/zerochain/zmlab2/ui/pipe_smoke03.png", "smooth"))
zclib.Materials.Add("icon_locked_outline", Material("materials/zerochain/zmlab2/ui/icon_locked_outline.png", "smooth"))
zclib.Materials.Add("icon_breaking", Material("materials/zerochain/zmlab2/ui/breaking.png", "smooth"))
zclib.Materials.Add("icon_triangle", Material("materials/zerochain/zmlab2/ui/icon_triangle.png", "smooth"))

zmlab2.colors = zmlab2.colors or {}
zmlab2.colors["black04"] = Color(0, 0, 0, 240)
zmlab2.colors["white02"] = Color(255, 255, 255, 100)
zmlab2.colors["white03"] = Color(255, 255, 255, 15)
zmlab2.colors["green01"] = Color(0, 255, 0, 100)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

zmlab2.colors["green03"] = Color(71, 209, 53, 255)
zmlab2.colors["blue01"] = Color(0, 125, 255, 100)
zmlab2.colors["blue02"] = Color(0, 125, 255, 255)
zmlab2.colors["grey01"] = Color(75, 75, 75, 255)
zmlab2.colors["grey02"] = Color(175, 175, 175, 255)
zmlab2.colors["acid"] = Color(150, 190, 71, 255)
zmlab2.colors["orange01"] = Color(255, 125, 0, 255)
zmlab2.colors["red01"] = Color(209, 53, 53, 100)
zmlab2.colors["red02"] = Color(209, 53, 53, 255)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

zmlab2.colors["mixer_liquid01"] = Color(255, 230, 111, 255)
zmlab2.colors["mixer_liquid02"] = Color(186, 255, 111, 255)
zmlab2.colors["mixer_liquid05"] = Color(187, 230, 210, 255)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
]=])
A("addons/gms_zero_meth/lua/","zmlab2/util/sh_precache_particle.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

game.AddParticles("particles/zmlab2_fx.pcf")
PrecacheParticleSystem("zmlab2_cleaning")
PrecacheParticleSystem("zmlab2_methsludge_fill")
PrecacheParticleSystem("zmlab2_poison_gas")
PrecacheParticleSystem("zmlab2_vent_clean")
PrecacheParticleSystem("zmlab2_vent_poision")
PrecacheParticleSystem("zmlab2_methylamin_fill")
PrecacheParticleSystem("zmlab2_aluminium_fill")
PrecacheParticleSystem("zmlab2_acid_fill")
PrecacheParticleSystem("zmlab2_acid_explo")
PrecacheParticleSystem("zmlab2_aluminium_explo")
PrecacheParticleSystem("zmlab2_methylamine_explo")
PrecacheParticleSystem("zmlab2_lox_explo")
PrecacheParticleSystem("zmlab2_frozen_gas")
PrecacheParticleSystem("zmlab2_purchase")
PrecacheParticleSystem("zmlab2_filter_exhaust")
PrecacheParticleSystem("zmlab2_extinguish")

for k, v in pairs(zmlab2.config.MethTypes) do
    if v.visuals then
        if v.visuals.effect then
            PrecacheParticleSystem(v.visuals.effect)
        end

        if v.visuals.effect_breaking then
            PrecacheParticleSystem(v.visuals.effect_breaking)
        end

        if v.visuals.effect_filling then
            PrecacheParticleSystem(v.visuals.effect_filling)
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

        if v.visuals.effect_exploding then
            PrecacheParticleSystem(v.visuals.effect_exploding)
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

        if v.visuals.effect_mixer_liquid then
            PrecacheParticleSystem(v.visuals.effect_mixer_liquid)
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

        if v.visuals.effect_mixer_exhaust then
            PrecacheParticleSystem(v.visuals.effect_mixer_exhaust)
        end
    end
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/util/sh_sounds.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zclib = zclib or {}
zclib.Sound = zclib.Sound or {}
zclib.Sound.List = zclib.Sound.List or {}


sound.Add({
	name = "zmlab2_npc_sell",
	channel = CHAN_STATIC,
	volume = 1,
	level = 70,
	pitch = {100, 100},
	sound = {"vo/npc/male01/question05.wav", "vo/npc/male01/question06.wav", "vo/npc/male01/question09.wav", "vo/npc/male01/question10.wav", "vo/npc/male01/question13.wav", "vo/npc/male01/question18.wav", "vo/npc/male01/question19.wav", "vo/npc/male01/question23.wav", "vo/npc/male01/question25.wav", "vo/npc/male01/question27.wav", "vo/npc/male01/question28.wav"}
})

sound.Add({
	name = "zmlab2_dropoff_door",
	channel = CHAN_STATIC,
	volume = 1,
	level = 70,
	pitch = {70, 90},
	sound = {"doors/door_metal_thin_close2.wav",
	"doors/door_metal_thin_move1.wav", "doors/door_metal_thin_open1.wav"}
})

sound.Add({
	name = "zmlab2_ui_click",
	channel = CHAN_STATIC,
	volume = 1,
	level = 60,
	pitch = {100, 100},
	sound = {"UI/buttonclick.wav"}
})

sound.Add({
	name = "zmlab2_sniff",
	channel = CHAN_STATIC,
	volume = 1,
	level = 60,
	pitch = {95, 105},
	sound = {"zmlab2/sniff01.wav","zmlab2/sniff02.wav"}
})

sound.Add({
	name = "zmlab2_npc_wrongjob",
	channel = CHAN_STATIC,
	volume = 1,
	level = 60,
	pitch = {100, 100},
	sound = {"vo/npc/male01/pardonme01.wav", "vo/npc/male01/pardonme02.wav"}
})


sound.Add({
	name = "zmlab2_minigame_loop",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 75,
	pitch = {100, 100},
	sound = "zmlab2/minigame_loop.wav"
})

sound.Add({
	name = "zmlab2_errorgame_loop",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 75,
	pitch = {100, 100},
	sound = "zmlab2/errorgame_loop.wav"
})

sound.Add( {
	name = "zmlab2_boil01_loop",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 75,
	pitch = {100, 100},
	sound = "zmlab2/boil01_loop.wav"
} )
sound.Add( {
	name = "zmlab2_boil02_loop",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 75,
	pitch = {100, 100},
	sound = "zmlab2/boil02_loop.wav"
} )

sound.Add( {
	name = "zmlab2_tent_construction_loop",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 75,
	pitch = {100, 100},
	sound = "zmlab2/tent_construction_loop.wav"
} )

sound.Add( {
	name = "zmlab2_machine_icebreaker_loop",
	channel = CHAN_STATIC,
	volume = 0.5,
	level = 75,
	pitch = {100, 100},
	sound = "ambient/machines/engine1.wav"
} )


sound.Add({
	name = "zmlab2_meth_consum",
	channel = CHAN_STATIC,
	volume = 0.5,
	level = 75,
	pitch = {100, 100},
	sound = {"zmlab2/meth_consum02.wav", "zmlab2/meth_consum02.wav", "zmlab2/meth_consum02.wav"}
})

sound.Add({
	name = "zmlab2_crate_place",
	channel = CHAN_STATIC,
	volume = 1,
	level = 75,
	pitch = {100, 100},
	sound = {"physics/plastic/plastic_barrel_impact_soft1.wav", "physics/plastic/plastic_barrel_impact_soft2.wav", "physics/plastic/plastic_barrel_impact_soft3.wav"}
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058


// Add all the meth musics
for k, v in pairs(zmlab2.config.MethTypes) do
	if v.visuals.music then
		sound.Add({
			name = "zmlab2_meth_music_" .. k,
			channel = CHAN_STATIC,
			volume = 1,
			level = 75,
			pitch = {100, 100},
			sound = v.visuals.music
		})
	end
end



zclib.Sound.List["minigame_fail"] = {
	paths = {
		"physics/metal/metal_box_impact_bullet1.wav",
		"physics/metal/metal_box_impact_bullet2.wav",
		"physics/metal/metal_box_impact_bullet3.wav",
	},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["meth_breaking"] = {
	paths = {
		"zmlab2/meth_breaking01.mp3",
		"zmlab2/meth_breaking02.mp3",
	},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

zclib.Sound.List["progress_fillingcrate"] = {
	paths = {
		"zmlab2/process_fillingcrate.wav",
	},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["lox_explo"] = {
	paths = {
		"zmlab2/lox_explo.wav",
	},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}



zclib.Sound.List["crate_place"] = {
	paths = {
		"physics/plastic/plastic_barrel_impact_soft4.wav",
		"physics/plastic/plastic_barrel_impact_soft5.wav",
		"physics/plastic/plastic_barrel_impact_soft6.wav"
	},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["Extinguish"] = {
	paths = {"player/sprayer.wav"},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["liquid_fill"] = {
	paths = {"zmlab2/liquid_fill01.wav"},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100,
	volume = 0.5
}

zclib.Sound.List["crate_fill"] = {
	paths = {"zmlab2/methcrate_fill01.mp3","zmlab2/methcrate_fill02.mp3"},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["lox_loaded"] = {
	paths = {"zmlab2/air_release01.wav","zmlab2/air_release02.wav"},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}

sound.Add({
	name = "zmlab2_machine_compressing",
	channel = CHAN_STATIC,
	volume = 0.25,
	level = 60,
	pitch = {100, 100},
	sound = {"zmlab2/compressor_loop.wav"}
})



sound.Add({
	name = "progress_collecting",
	channel = CHAN_STATIC,
	volume = 1,
	level = 70,
	pitch = {50, 100},
	sound = {"physics/plastic/plastic_barrel_impact_soft1.wav",
	"physics/plastic/plastic_barrel_impact_soft2.wav", "physics/plastic/plastic_barrel_impact_soft3.wav", "physics/plastic/plastic_barrel_impact_soft4.wav", "physics/plastic/plastic_barrel_impact_soft5.wav"}
})

sound.Add({
	name = "zmlab2_machine_pumping",
	channel = CHAN_STATIC,
	volume = 1,
	level = 60,
	pitch = {100, 100},
	sound = {"ambient/machines/city_ventpump_loop1.wav"}
})

sound.Add({
	name = "zmlab2_gas_indicator",
	channel = CHAN_STATIC,
	volume = 1,
	level = 60,
	pitch = {100, 100},
	sound = {
		"player/geiger1.wav",
		"player/geiger2.wav",
		"player/geiger3.wav"
	}
})



                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

sound.Add({
	name = "zmlab2_machine_venting",
	channel = CHAN_STATIC,
	volume = 1,
	level = 60,
	pitch = {100, 100},
	sound = {"zmlab2/fermenting.wav"}
})
sound.Add({
	name = "zmlab2_machine_mixing",
	channel = CHAN_STATIC,
	volume = 1,
	level = 55,
	pitch = {100, 100},
	sound = {"ambient/levels/labs/machine_moving_loop4.wav"}
})



sound.Add({
	name = "zmlab2_machine_ventilation",
	channel = CHAN_STATIC,
	volume = 1,
	level = 60,
	pitch = {100, 100},
	sound = {"zmlab2/ventilation_on_loop.wav"}
})

sound.Add({
	name = "zmlab2_ventilation_off",
	channel = CHAN_STATIC,
	volume = 1,
	level = 70,
	pitch = {100, 100},
	sound = {"zmlab2/ventilation_off.wav"}
})

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

// 67552322
sound.Add({
	name = "zmlab2_machine_condensing",
	channel = CHAN_STATIC,
	volume = 1,
	level = 60,
	pitch = {100, 100},
	sound = {"zmlab2/condensing.wav"}
})

sound.Add({
	name = "zmlab2_machine_cooling",
	channel = CHAN_STATIC,
	volume = 1,
	level = 60,
	pitch = {100, 100},
	sound = {"zmlab2/cooling.wav"}
})

zclib.Sound.List["frezzing_crack"] = {
	paths = {
		"zmlab2/meth_frezzing01.mp3",
		"zmlab2/meth_frezzing02.mp3",
		"zmlab2/meth_frezzing03.mp3",
		"zmlab2/meth_frezzing04.mp3",
	},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["cleaning_splash"] = {
	paths = {"ambient/water/water_splash1.wav","ambient/water/water_splash2.wav","ambient/water/water_splash3.wav"},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100,
	volume = 0.30
}

zclib.Sound.List["cleaning_shrub"] = {
	paths = {
		"zmlab2/clean01.wav",
		"zmlab2/clean02.wav",
		"zmlab2/clean03.wav",
		"zmlab2/clean04.wav",
		"zmlab2/clean05.wav",
		"zmlab2/clean06.wav",
		"zmlab2/clean07.wav",
		"zmlab2/clean08.wav",
		"zmlab2/clean09.wav",
		"zmlab2/clean10.wav",
	},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["aluminium_fill"] = {
	paths = {"zmlab2/aluminfill01.mp3","zmlab2/aluminfill02.mp3"},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["acid_explo"] = {
	paths = {"zmlab2/acid_explo.wav"},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["aluminium_explo"] = {
	paths = {"zmlab2/aluminiumshake01.mp3","zmlab2/aluminiumshake02.mp3","zmlab2/aluminiumshake03.mp3","zmlab2/aluminiumshake04.mp3","zmlab2/aluminiumshake05.mp3"},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["tent_unfold"] = {
	paths = {"zmlab2/tent_unfold.wav"},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["tent_construction_complete"] = {
	paths = {"zmlab2/tent_construction_complete.wav"},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["progress_done"] = {
	paths = {"buttons/combine_button_locked.wav"},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["progress_error"] = {
	paths = {"common/warning.wav"},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["task_completed"] = {
	paths = {"buttons/button3.wav"},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}


zclib.Sound.List["button_change"] = {
	paths = {"buttons/blip1.wav"},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

zclib.Sound.List["pumpsystem_start"] = {
	paths = {"buttons/lever8.wav"},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["pumpsystem_connected"] = {
	paths = {"buttons/lever7.wav"},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100
}

zclib.Sound.List["tray_addqueue"] = {
	paths = {"physics/metal/metal_solid_impact_soft3.wav"},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100,
	volume = 0.25,
}

zclib.Sound.List["tray_drop"] = {
	paths = {
	"physics/metal/metal_sheet_impact_hard2.wav",
	"physics/metal/metal_sheet_impact_hard6.wav",
	"physics/metal/metal_sheet_impact_hard7.wav"
	},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100,
	volume = 0.25,
}

zclib.Sound.List["tray_add"] = {
	paths = {"physics/metal/metal_sheet_impact_soft2.wav"},
	lvl = 75,
	pitchMin = 100,
	pitchMax = 100,
	volume = 0.25,
}
]=])
A("addons/gms_zero_meth/lua/","zmlab2/util/sh_util.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

if CLIENT then
	-- SUNSET PERF 22/12/2026 : vrai si le joueur est a moins de dist de l'entite (recalcule 4 fois par seconde).
	-- Sert aux ENT:Think : chaque image de pres, 4 fois par seconde de loin.
	function zmlab2.ThinkProche(ent, dist)
		local t, ct = ent:GetTable(), CurTime()
		if ct >= (t.SunsetProcheMaj or 0) then
			t.SunsetProcheMaj = ct + 0.25
			t.SunsetProche = LocalPlayer():GetPos():DistToSqr(ent:GetPos()) < dist * dist
		end
		return t.SunsetProche
	end
end

function zmlab2.Print(msg)
	MsgC(Color(55, 218, 218), "[Zero´s Methlab 2] -> ", Color(255, 255, 255), msg .. "\n")
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058
]=])
A("addons/gms_zero_meth/lua/","zmlab2/ventilation/cl_vent.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.Ventilation = zmlab2.Ventilation or {}

function zmlab2.Ventilation.Initialize(Ventilation)

end

function zmlab2.Ventilation.OnThink(Ventilation)
    if zclib.util.InDistance(LocalPlayer():GetPos(),Ventilation:GetPos(), 1000) and IsValid(Ventilation:GetOutput()) then
        
        if not zmlab2.config.Ventilation.ParticlesDisabled then
            if Ventilation:GetIsVenting() == true and (Ventilation.NextEffect == nil or Ventilation.NextEffect < CurTime()) then
                local time = Ventilation:GetLastPollutionMove() + 3
                if CurTime() < time then
                    zclib.Effect.ParticleEffectAttach("zmlab2_vent_poision", PATTACH_POINT_FOLLOW, Ventilation.Output, 2)
                else
                    zclib.Effect.ParticleEffectAttach("zmlab2_vent_clean", PATTACH_POINT_FOLLOW, Ventilation.Output, 2)
                end

                Ventilation.NextEffect = CurTime() + 0.5
            end
        end


        if zmlab2.Ventilation.List[Ventilation:EntIndex()] == nil then
            zmlab2.Ventilation.AddPipeRender(Ventilation)
        end
    else
        if zmlab2.Ventilation.List[Ventilation:EntIndex()] then
            zmlab2.Ventilation.RemovePipeRender(Ventilation:EntIndex())
        end
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

function zmlab2.Ventilation.OnRemove(Ventilation)
    zmlab2.Ventilation.RemoveClientModel(Ventilation)
    Ventilation:StopSound("zmlab2_machine_ventilation")
end


local ScreenData = {
    pos = Vector(-4.9,11,30.8),
    ang = Angle(0, 180, 90),
    x = 0,
    y = 0,
    w = 155,
    h = 90,
    pages = {
        [0] = function(Ventilation)
            zmlab2.Interface.DrawButton(0, 0, 130, 60, zmlab2.language["Disabled"], Ventilation:OnStart(LocalPlayer()))

            draw.RoundedBox(15, 39, 63,30,30, zclib.colors["black_a200"])
            surface.SetDrawColor(zmlab2.colors["red02"])
            surface.SetMaterial(zclib.Materials.Get("radial_shadow"))
            surface.DrawTexturedRect(29, 55,50,50)
        end,
        [1] = function(Ventilation)
            zmlab2.Interface.DrawButton(0, 0, 130, 60, zmlab2.language["Enabled"], Ventilation:OnStart(LocalPlayer()))

            draw.RoundedBox(15, 39, 63,30,30, zclib.colors["black_a200"])
            surface.SetDrawColor(color_green)
            surface.SetMaterial(zclib.Materials.Get("radial_shadow"))
            surface.DrawTexturedRect(29, 55,50,50)
        end,
    }
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function zmlab2.Ventilation.Draw(Ventilation)

    zclib.util.LoopedSound(Ventilation, "zmlab2_machine_ventilation", Ventilation:GetIsVenting())

    -- SUNSET PERF 24/09/2026 : ecran dessine a 1000 u comme les autres machines (avant 2500)
    if zclib.util.InDistance(Ventilation:GetPos(), LocalPlayer():GetPos(), 1000) then

        zmlab2.Interface.Draw(Ventilation,ScreenData)

        // Vibrates certain bones of the machine
        zclib.VibrationSystem.Run(Ventilation,Ventilation:GetProcessState() == 1,0.7)
    end
end



zmlab2.Ventilation.List = zmlab2.Ventilation.List or {}

function zmlab2.Ventilation.AddPipeRender(Ventilation)

    zmlab2.Ventilation.List[Ventilation:EntIndex()] = Ventilation

    zclib.Hook.Add("Think", "zmlab2_Ventilation", function() zmlab2.Ventilation.PipeRender() end)
end

function zmlab2.Ventilation.RemovePipeRender(EntIndex)
    zmlab2.Ventilation.List[EntIndex] = nil
end

function zmlab2.Ventilation.PipeRender()

    if zmlab2.Ventilation.List == nil or table.Count(zmlab2.Ventilation.List) <= 0 then
        zclib.Hook.Remove("Think", "zmlab2_Ventilation")
        return
    end

    for k,v in pairs(zmlab2.Ventilation.List) do
        if not IsValid(v) then
            zmlab2.Ventilation.RemovePipeRender(k)
            continue
        end
        zmlab2.Ventilation.DrawPipe(v)
    end
end

local gravity = Vector(0, 0, -0.5)
local damping = 0.5
local Length = 14

local function Pipe_GetLinePoints(Ventilation,attach,r_start,r_end)
    // Create rope points
    if Ventilation.LinePoints == nil then
        Ventilation.LinePoints = zclib.Rope.Setup(Length, r_start)
    end

    // Updates the Rope points to move physicly
    if Ventilation.LinePoints and table.Count(Ventilation.LinePoints) > 0 then

        zclib.Rope.Update(Ventilation.LinePoints, r_start, r_end, Length, gravity, damping)

        // Clamp all point positions Z to mid pos
        if Ventilation.Pipe_MidPos then
            -- SUNSET PERF 22/12/2026 : nouveau Vector seulement pour les points trop bas (jamais en place :
            -- les vecteurs des bouts sont partages avec les attaches)
            local minz = Ventilation.Pipe_MidPos.z
            for k,v in pairs(Ventilation.LinePoints) do
                local p = v.position
                if p.z < minz then v.position = Vector(p.x, p.y, minz) end
            end
        end

        Ventilation.LinePoints[1].position = r_start - attach.Ang:Up() * 5
        Ventilation.LinePoints[2].position = r_start - attach.Ang:Up() * 3

        Ventilation.LinePoints[Length - 1].position = r_end + Ventilation.Output:GetForward() * 15
        Ventilation.LinePoints[Length].position = r_end
    end
end

local function Pipe_GetMidPoint(Ventilation)
    local speed = Ventilation.Output:GetVelocity():Length()
    if speed > 0 then
        Ventilation.Pipe_MidPos = nil
    else
        // Now that the thing is not moving anymore lets trace for the floor between the 2 points
        if Ventilation.Pipe_MidPos == nil then

            local vent_pos = Ventilation:GetPos()
            local output_pos = Ventilation.Output:GetPos()

            // If the position z diffrence is bigger then 10 units then lets not define it
            // BUG You returned here so tahts why none of the other code was working anymore
            if math.abs(output_pos.z - vent_pos.z) < 100 then
                local midPos = (Ventilation.Output:GetPos() + vent_pos) / 2
                midPos = Vector(midPos.x,midPos.y,math.Clamp(midPos.z,vent_pos.z,99999999999999))

                local c_trace = zclib.util.TraceLine({
                    start = midPos,
                    endpos = midPos - Vector(0,0,10000),
                    mask = MASK_SOLID_BRUSHONLY,
                }, "Pipe_MidPosTracer")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

                if c_trace.Hit and c_trace.HitPos then
                    Ventilation.Pipe_MidPos = Vector(c_trace.HitPos.x,c_trace.HitPos.y,midPos.z)
                end
            end
        end
    end
end

local function Pipe_GetLineAngles(Ventilation)
    if Ventilation.LineAngles == nil then
        Ventilation.LineAngles = {}
    end

    for point = 0, Length do
        if Ventilation.LinePoints[point] then
            local pos = Ventilation.LinePoints[point].position
            local ang
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

            if Ventilation.LinePoints[point - 1] then
                ang = (pos - Ventilation.LinePoints[point-1].position):Angle()
                ang:RotateAroundAxis(ang:Right(),-90)
            else
                ang = (Ventilation:GetPos() - Ventilation.Output:GetPos()):Angle()
            end

            Ventilation.LineAngles[point] = ang
        end
    end
end

-- SUNSET PERF 22/12/2026 : tuyau au repos. Vrai quand les deux bouts n'ont pas bouge d'un cheveu et que la
-- corde ne bouge plus (moins de 0,02 u en 64 images : au-dessus, elle glisse encore lentement vers sa forme finale).
-- Tout changement (bout, angle, hauteur du sol, nouveau tuyau) relance le calcul complet.
local function Pipe_AuRepos(Ventilation, r_start, a_start, r_end, a_end)
    local points, mid = Ventilation.LinePoints, Ventilation.Pipe_MidPos
    local r = Ventilation.SunsetRepos
    if points == nil then return false end
    if r == nil or r.points ~= points or r.r_start ~= r_start or r.r_end ~= r_end or r.a_start ~= a_start or r.a_end ~= a_end or r.mid ~= mid then
        Ventilation.SunsetRepos = { points = points, r_start = r_start, r_end = r_end, a_start = Angle(a_start), a_end = Angle(a_end), mid = mid, n = 0 }
        return false
    end
    if r.repos then return true end

    r.n = r.n + 1
    if r.n % 64 == 0 then
        local stable = r.avant ~= nil
        local avant = r.avant or {}
        for i = 1, Length do
            local p = points[i].position
            if stable and avant[i]:DistToSqr(p) > 0.0004 then stable = false end
            avant[i] = p
        end
        r.avant = avant
        r.repos = stable
    end
    return r.repos == true
end

function zmlab2.Ventilation.DrawPipe(Ventilation)

    // Here we create or remove the client models
    -- SUNSET PERF 24/09/2026 : physique du tuyau a 1000 u (avant 2000)
    if zclib.util.InDistance(LocalPlayer():GetPos(), Ventilation:GetPos(), 1000) and Ventilation:GetAttachment(1) then

        if not IsValid(Ventilation.PipeModel) then
            zmlab2.Ventilation.CreateClientModel(Ventilation)
        else
            -- SUNSET PERF 22/12/2026 : ventilation hors du champ reseau, tuyau invisible
            if Ventilation:IsDormant() then return end

            if not IsValid(Ventilation.Output) then
                Ventilation.Output = Ventilation:GetOutput()
            else

                // If the Ventilation Head is not moving then it will get a mid point between start and finish via trace
                Pipe_GetMidPoint(Ventilation)

                local attach = Ventilation:GetAttachment(1)
                local r_start = Ventilation:GetPos()
                if attach then r_start = attach.Pos end

                local output_attach = Ventilation.Output:GetAttachment(1)
                local r_end = Ventilation.Output:GetPos()
                if output_attach then r_end = output_attach.Pos end

                if attach and output_attach and Pipe_AuRepos(Ventilation, r_start, attach.Ang, r_end, output_attach.Ang) then
                    Ventilation.PipeModel:SetPos(LocalPlayer():EyePos())
                    return
                end

                // Calculate the segments position
                Pipe_GetLinePoints(Ventilation,attach,r_start,r_end)

                // Calculate the segment angles
                Pipe_GetLineAngles(Ventilation)

                // Fixes the pipe rotation for the last 2 bones
                if output_attach then
                    local last_ang = output_attach.Ang
                    last_ang:RotateAroundAxis(last_ang:Right(),180)
                    last_ang:RotateAroundAxis(last_ang:Up(),-90)

                    Ventilation.LineAngles[Length - 1] = output_attach.Ang
                    Ventilation.LineAngles[Length] = output_attach.Ang
                end
            end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

            // I know its stupid but we need to make sure the client prop stays in eye sight to keep rendering
            Ventilation.PipeModel:SetPos(LocalPlayer():EyePos())
        end
    else
        zmlab2.Ventilation.RemoveClientModel(Ventilation)
    end
end

function zmlab2.Ventilation.RemoveClientModel(Ventilation)
    if IsValid(Ventilation.PipeModel) then
        zclib.ClientModel.Remove(Ventilation.PipeModel)
        zclib.Debug("zmlab2.Ventilation.RemoveClientModel")
        Ventilation.PipeModel = nil
    end

    Ventilation.Output = nil
end

function zmlab2.Ventilation.CreateClientModel(Ventilation)

    local ent = zclib.ClientModel.AddProp()
    if not IsValid(ent) then return end
    ent:SetModel("models/zerochain/props_methlab/zmlab2_pipe_vent.mdl")
    ent:SetAngles(Ventilation:LocalToWorldAngles(angle_zero))
    ent:SetPos(Ventilation:LocalToWorld(vector_origin))
    ent:Spawn()
    ent:SetParent(Ventilation)
    ent:SetRenderMode(RENDERMODE_TRANSCOLOR)
    Ventilation.PipeModel = ent
    zclib.Debug("zmlab2.Ventilation.CreateClientModel")

    local CallBackID = ent:AddCallback("BuildBonePositions", function(pipe, numbones)
        for i = 0, numbones - 1 do
            local mat = pipe:GetBoneMatrix(i)
            if not mat then continue end

            if Ventilation.LineAngles and Ventilation.LineAngles[i + 1] then
                mat:SetAngles(Ventilation.LineAngles[i + 1])
            end

            if Ventilation.LinePoints and Ventilation.LinePoints[i + 1] then
                mat:SetTranslation(Ventilation.LinePoints[i + 1].position)
            end

            pipe:SetBoneMatrix(i, mat)
        end
    end)
    //print("Ventilation[" .. tostring(Ventilation:EntIndex()) .. "]" .. "Added Callback [BuildBonePositions]")

    ent:CallOnRemove("Remove_BuildBonePositions_Callback_" .. math.random(99999999), function(pipe)
        //print("Ventilation[" .. tostring(Ventilation:EntIndex()) .. "]" .. "Removed Callback [BuildBonePositions]")
        pipe:RemoveCallback("BuildBonePositions", CallBackID)
    end)
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2_languages/sh_language_cz.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.language = zmlab2.language or {}

if (zmlab2.config.SelectedLanguage == "cz") then
    zmlab2.language["YouDontOwnThis"] = "Ty tohle nevlastníš!"
    zmlab2.language["Minutes"] = "Minut"
    zmlab2.language["Seconds"] = "Sekund"
    zmlab2.language["CratePickupFail"] = "Bedna je prázdná!"
    zmlab2.language["CratePickupSuccess"] = "Sebráno $MethAmount $MethName, Kvalita: $MethQuality%"
    zmlab2.language["Interaction_Fail_Job"] = "Nejseš správná práce proto aby jsi s tímhle použil!"
    zmlab2.language["Interaction_Fail_Dropoff"] = "Tento výhoz byl k tobě přiřazen!"
    zmlab2.language["Dropoff_assinged"] = "Výhoz přiřazen!"
    zmlab2.language["Dropoff_cooldown"] = "Výhoz cooldown!"
    zmlab2.language["Equipment"] = "Vybavení"
    zmlab2.language["Equipment_Build"] = "Stavět"
    zmlab2.language["Equipment_Move"] = "Pohybovat"
    zmlab2.language["Equipment_Repair"] = "Spravit"
    zmlab2.language["Equipment_Remove"] = "Smazat"
    zmlab2.language["NotEnoughMoney"] = "Nemáš dostatek peněz!"
    zmlab2.language["ExtinguisherFail"] = "Tento objekt nehoří!"
    zmlab2.language["Start"] = "Start"
    zmlab2.language["Drop"] = "Vyhodit"
    zmlab2.language["Move Liquid"] = "Přemístit tekutinu"
    zmlab2.language["Frezzer_NeedTray"] = "Žádnej tác s Meth nebyl nalezen!"
    zmlab2.language["ERROR"] = "ERROR"
    zmlab2.language["SPACE"] = "Zmáčkni SPACE"
    zmlab2.language["NPC_InteractionFail01"] = "Vodpal hajzle.! [Špatná práce]"
    zmlab2.language["NPC_InteractionFail02"] = "Nemáš žádnou Meth!"
    zmlab2.language["NPC_InteractionFail03"] = "Všechny výhozy mám plné, přijd' za chvilku."
    zmlab2.language["PoliceWanted"] = "Prodáno Meth!"
    zmlab2.language["MissingCrate"] = "Chybějící bedna"
    zmlab2.language["Storage"] = "SKLAD"
    zmlab2.language["ItemLimit"] = "Už si nemůžeš koupit více $ItemName!"
    zmlab2.language["TentFoldInfo01"] = "Jseš si jistej že chceš vymazat stan?"
    zmlab2.language["TentFoldInfo02"] = "Všechno vybavení vevnitř bude vymazáno také!"
    zmlab2.language["TentFoldAction"] = "SLOŽIT"
    zmlab2.language["TentType_None"] = "ŽÁDNÝ"
    zmlab2.language["TentAction_Build"] = "STAVĚT"
    zmlab2.language["TentBuild_Info"] = "Prosím vyklid'oblast!"
    zmlab2.language["TentBuild_Abort"] = "Něco je v cestě!"
    zmlab2.language["Enabled"] = "Zapnuto"
    zmlab2.language["Disabled"] = "Vypnuto"
    zmlab2.language["MethTypeRestricted"] = "Nemůžeš vyrábět tento druh Meth!"
    zmlab2.language["SelectMethType"] = "Vyber druh Methu"
    zmlab2.language["SelectTentType"] = "Vyber druh stanu"
    zmlab2.language["LightColor"] = "Světlá barva"
    zmlab2.language["Cancel"] = "Zrušit"
    zmlab2.language["Deconstruct"] = "Dekrostrukce"
    zmlab2.language["Construct"] = "Konstrukce"
    zmlab2.language["Choosepostion"] = "Vyber novou pozici"
    zmlab2.language["ChooseMachine"] = "Vyber stroj"
    zmlab2.language["Extinguish"] = "Uhas"
    zmlab2.language["PumpTo"] = "Vypumpovat do"
    zmlab2.language["ConstructionCompleted"] = "Konstrukce Dokončena!"
    zmlab2.language["Duration"] = "Délka"
    zmlab2.language["Amount"] = "Výtěžek"
    zmlab2.language["Difficulty"] = "Obtížnost"
    zmlab2.language["Money"] = "Peníze"
    zmlab2.language["Difficulty_Easy"] = "Jednoduchý"
    zmlab2.language["Difficulty_Medium"] = "Medium"
    zmlab2.language["Difficulty_Hard"] = "Těžký"
    zmlab2.language["Difficulty_Expert"] = "Expert"
    zmlab2.language["Connected"] = "Připojeno!"
    zmlab2.language["Missed"] = "Minuto!"
    -- Tent Config
    -- Note: "Vamonos Pest" and "Crystale Castle" are the names of those tents so you dont need to translate them if you dont want
    zmlab2.language["tent01_title"] = "Vamonos Pest Tent - Small"
    zmlab2.language["tent01_desc"] = "Tento stan má místo pro 6 strojů."
    zmlab2.language["tent02_title"] = "Vamonos Pest Tent - Medium"
    zmlab2.language["tent02_desc"] = "Tento stan má místo pro 9 strojů."
    zmlab2.language["tent03_title"] = "Vamonos Pest Tent - Large"
    zmlab2.language["tent03_desc"] = "Tento stan má místo pro 16 strojů."
    zmlab2.language["tent04_title"] = "Crystale Castle"
    zmlab2.language["tent04_desc"] = "Tento stan má místo pro 24 strojů."
    -- Equipment Config
    zmlab2.language["ventilation_title"] = "Ventilace"
    zmlab2.language["ventilation_desc"] = "Vyčistí oblast před Poluci."
    zmlab2.language["storage_title"] = "Sklad"
    zmlab2.language["storage_desc"] = "Z tohodle dostáváš vybavení a chemikálie."
    zmlab2.language["furnace_title"] = "Thorium furnace"
    zmlab2.language["furnace_desc"] = "Pro topení kyseliny."
    zmlab2.language["mixer_title"] = "Mixer"
    zmlab2.language["mixer_desc"] = "Kombinuje."
    zmlab2.language["filter_title"] = "Filter"
    zmlab2.language["filter_desc"] = "Použiváno k refinování quality methu."
    zmlab2.language["filler_title"] = "Filler"
    zmlab2.language["filler_desc"] = "Používáno k naplnění tácu."
    zmlab2.language["frezzer_title"] = "Frezzer"
    zmlab2.language["frezzer_desc"] = "Používáno k zastavení k poslednímu složení Methamphetaminu."
    zmlab2.language["packingtable_title"] = "Packing Table"
    zmlab2.language["packingtable_desc"] = "Využito k ničení a zabalování Methu, může být vylepšeno Ice Breakerem."
    -- Storage Config
    zmlab2.language["acid_title"] = "Hydrofluoric Acid"
    zmlab2.language["acid_desc"] = "Zrychluje reakci."
    zmlab2.language["methylamine_title"] = "Methylamine"
    zmlab2.language["methylamine_desc"] = "Methylamine (CH3NH2) je organická sloučenina a jedna z hlavních složek pro výrobu metamfetaminu."
    zmlab2.language["aluminum_title"] = "Hliníková amalgám"
    zmlab2.language["aluminum_desc"] = "Hliníkový amalgám se používá jako chemické činidlo pro redukci sloučenin."
    zmlab2.language["lox_title"] = "Liquid Oxygen"
    zmlab2.language["lox_desc"] = "Hliníkový amalgám používá jako chemický prostředek pro redukci sloučenin."
    zmlab2.language["crate_title"] = "Transportcrate"
    zmlab2.language["crate_desc"] = "Použito pro transportování Methu."
    zmlab2.language["palette_title"] = "Paleta"
    zmlab2.language["palette_desc"] = "Použito pro transportování velké množství methu."
    zmlab2.language["crusher_title"] = "Ice Breaker"
    zmlab2.language["crusher_desc"] = "Automaticky ničí a balí Meth když položen na Balící stůl."
    -- Meth Config
    -- Note: Hard to say what about the meth should be translated and what not. Decide for yourself whats important here.
    zmlab2.language["meth_title"] = "Meth"
    zmlab2.language["meth_desc"] = "Fet'áci tohle mají v oblibě."
    zmlab2.language["bluemeth_title"] = "Crystal Blue"
    zmlab2.language["bluemeth_desc"] = "Modrá jako fialka, že jo Jesse?"
    zmlab2.language["kalaxi_title"] = "Kalaxian Crystal"
    zmlab2.language["kalaxi_desc"] = "Je stejná jako hodně drog, senzace a zhulení na jednom křist'álu."
    zmlab2.language["glitter_title"] = "Glitter"
    zmlab2.language["glitter_desc"] = "Glitter je vysoce psychedelická droga a nedávný příjezd do ulic Night City. Je to opravdu silná věc, dokonce i pro přeplněné obyvatele Night City."
    zmlab2.language["kronole_title"] = "Kronole"
    zmlab2.language["kronole_desc"] = "Kronole je pouliční droga prodávaná na palubě Snowpiercer na černém trhu. Droga má schopnost blokovat receptory bolesti, Kronole je tak silný, že blokuje všechny pocity, nejen bolest."
    zmlab2.language["melange_title"] = "Melange"
    zmlab2.language["melange_desc"] = "Melange (Spice) je lék schopný prodloužit život, poskytnout zvýšenou vitalitu a vědomí a odemknout předvídavost u některých lidí."
    zmlab2.language["mdma_title"] = "MDMA"
    zmlab2.language["mdma_desc"] = "MDMA byl poprvé vyvinut v roce 1912 společností Merck. To bylo používáno k posílení psychoterapie od 70. let a v 80. letech se stalo populární jako pouliční droga."
    -- Update 1.0.5
    zmlab2.language["tent05_title"] = "Round Tent"
    zmlab2.language["tent05_desc"] = "This round tent provides room for 8 machines."

	-- Update 1.3.2
    zmlab2.language["Won"] = "Won"
	zmlab2.language["Lost"] = "Lost"
    zmlab2.language["Remember"] = "Remember!"
	zmlab2.language["Repeat"] = "Repeat!"
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2_languages/sh_language_de.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.language = zmlab2.language or {}

if (zmlab2.config.SelectedLanguage == "de") then
    zmlab2.language["YouDontOwnThis"] = "Das gehört dir nicht!"
    zmlab2.language["Minutes"] = "Minuten"
    zmlab2.language["Seconds"] = "Sekunden"
    zmlab2.language["CratePickupFail"] = "Die Transportkiste ist leer!"
    zmlab2.language["CratePickupSuccess"] = "Du hast $MethAmount $MethName, mit der Qualität: $MethQuality% aufgesammelt!"
    zmlab2.language["Interaction_Fail_Job"] = "Du hast nicht den richtigen Job, um damit zu interagieren!"
    zmlab2.language["Interaction_Fail_Dropoff"] = "Dieser Abwurfspunkt ist dir nicht zugewiesen!"
    zmlab2.language["Dropoff_assinged"] = "Abwurfspunkt zugewiesen!"
    zmlab2.language["Dropoff_cooldown"] = "Abwurfspunkt cooldown!"
    zmlab2.language["Equipment"] = "Ausrüstung"
    zmlab2.language["Equipment_Build"] = "Bauen"
    zmlab2.language["Equipment_Move"] = "Bewegen"
    zmlab2.language["Equipment_Repair"] = "Reparieren"
    zmlab2.language["Equipment_Remove"] = "Löschen"
    zmlab2.language["NotEnoughMoney"] = "Du hast nicht genug Geld!"
    zmlab2.language["ExtinguisherFail"] = "Objekt brennt nicht!"
    zmlab2.language["Start"] = "Starten"
    zmlab2.language["Drop"] = "Entnehmen"
    zmlab2.language["Move Liquid"] = "Umfüllen"
    zmlab2.language["Frezzer_NeedTray"] = "Der Gefrierschrank benötigt ein Tablett!"
    zmlab2.language["ERROR"] = "ERROR"
    zmlab2.language["SPACE"] = "Drücke LEERTASTE"
    zmlab2.language["NPC_InteractionFail01"] = "Mit dir rede ich nicht! [Falscher Job]"
    zmlab2.language["NPC_InteractionFail02"] = "Du hast kein Meth bei dir!"
    zmlab2.language["NPC_InteractionFail03"] = "Ich habe momentan keinen freien Abwurfspunkt, komm später wieder!"
    zmlab2.language["PoliceWanted"] = "Meth verkauft!"
    zmlab2.language["MissingCrate"] = "Kiste fehlt!"
    zmlab2.language["Storage"] = "LAGER"
    zmlab2.language["ItemLimit"] = "Du hast das Limit von dem Item  '$ItemName' erreicht!"
    zmlab2.language["TentFoldInfo01"] = "Bist du sicher, dass du das Zelt abbauen willst?"
    zmlab2.language["TentFoldInfo02"] = "Jede Maschine die sich im Zelt befindet, wird dann verkauft!"
    zmlab2.language["TentFoldAction"] = "Abbauen"
    zmlab2.language["TentType_None"] = "Kein Zelt"
    zmlab2.language["TentAction_Build"] = "Bauen"
    zmlab2.language["TentBuild_Info"] = "Bitte mache den Bereich frei!"
    zmlab2.language["TentBuild_Abort"] = "Etwas war im weg!"
    zmlab2.language["Enabled"] = "Eingeschalten"
    zmlab2.language["Disabled"] = "Ausgeschalten"
    zmlab2.language["MethTypeRestricted"] = "Du darfst diesen Typ von Meth nicht herstellen!"
    zmlab2.language["SelectMethType"] = "Wähle den Methtyp"
    zmlab2.language["SelectTentType"] = "Wähle ein Zelt"
    zmlab2.language["LightColor"] = "Lichtfarbe"
    zmlab2.language["Cancel"] = "Abbrechen"
    zmlab2.language["Deconstruct"] = "Abbauen"
    zmlab2.language["Construct"] = "Bauen"
    zmlab2.language["Choosepostion"] = "Platzieren"
    zmlab2.language["ChooseMachine"] = "Wähle eine Maschine"
    zmlab2.language["Extinguish"] = "Feuer löschen"
    zmlab2.language["PumpTo"] = "Umfüllen"
    zmlab2.language["ConstructionCompleted"] = "Bau abgeschlossen!"
    zmlab2.language["Duration"] = "Dauer"
    zmlab2.language["Amount"] = "Menge"
    zmlab2.language["Difficulty"] = "Schwierigkeit"
    zmlab2.language["Money"] = "Geld"
    zmlab2.language["Difficulty_Easy"] = "Leicht"
    zmlab2.language["Difficulty_Medium"] = "Mittel"
    zmlab2.language["Difficulty_Hard"] = "Schwer"
    zmlab2.language["Difficulty_Expert"] = "Experte"
    zmlab2.language["Connected"] = "Verbunden!"
    zmlab2.language["Missed"] = "Verfehlt!"

    // Tent shop
    // Note: "Vamonos Pest" and "Crystale Castle" are the names of those tents so you dont need to translate them if you dont want
    zmlab2.language["tent01_title"] = "Kleines Zelt"
    zmlab2.language["tent01_desc"] = "Dieses kleine Zelt bietet Platz für 6 Maschinen."
    zmlab2.language["tent02_title"] = "Mittelgroßes Zelt"
    zmlab2.language["tent02_desc"] = "Dieses mittelgroße Zelt bietet Platz für 9 Maschinen."
    zmlab2.language["tent03_title"] = "Großes Zelt"
    zmlab2.language["tent03_desc"] = "Dieses große Zelt bietet Platz für 16 Maschinen."
    zmlab2.language["tent04_title"] = "Zirkuszelt"
    zmlab2.language["tent04_desc"] = "Dieses gestohlene Zirkuszelt bietet Platz für 24 Maschinen."

    // Machine Shop
    zmlab2.language["ventilation_title"] = "Ventilation"
    zmlab2.language["ventilation_desc"] = "Die Ventilation schützt das Zelt bei Gasaustritt."
    zmlab2.language["storage_title"] = "Lager"
    zmlab2.language["storage_desc"] = "Im Lager kannst du Chemikalien und Ausrüstung kaufen."
    zmlab2.language["furnace_title"] = "Herd"
    zmlab2.language["furnace_desc"] = "Der Herd wird zum erhitzen von Säure benötigt."
    zmlab2.language["mixer_title"] = "Mischer"
    zmlab2.language["mixer_desc"] = "Der Mischer wird zum mischen der Chemikalien verwendet."
    zmlab2.language["filter_title"] = "Filtermaschine"
    zmlab2.language["filter_desc"] = "Die Filtermaschine filtert die Flüssigkeit, um die endgültige Qualität zu verbessern."
    zmlab2.language["filler_title"] = "Füllmaschine"
    zmlab2.language["filler_desc"] = "Die Füllmaschine füllt die endgültige Mischung in Gefrierbleche."
    zmlab2.language["frezzer_title"] = "Gefrierschrank"
    zmlab2.language["frezzer_desc"] = "Der Gefrierschrank friert die Flüssigkeit ein, um das Meth danach umfüllen zu können."
    zmlab2.language["packingtable_title"] = "Packtisch"
    zmlab2.language["packingtable_desc"] = "Der Packtisch bietet eine schnelle Möglichkeit, Meth zu brechen und zu verpacken. Er kann mit einem automatischen Meth-Zerkleinerer aufgerüstet werden."

    // Item Shop
    zmlab2.language["acid_title"] = "Fluorwasserstoffsäure"
    zmlab2.language["acid_desc"] = "Fluorwasserstoffsäure ist ein Katalysator der zur Erhöhung der Reaktionsgeschwindigkeit verwendet wird."
    zmlab2.language["methylamine_title"] = "Methylamine"
    zmlab2.language["methylamine_desc"] = "Methylamin (CH3NH2) ist eine organische Verbindung und einer der Hauptbestandteile für die Herstellung von Methamphetamin."
    zmlab2.language["aluminum_title"] = "Aluminium"
    zmlab2.language["aluminum_desc"] = "Aluminium wird als chemisches Reagenz zur Reduktion von Verbindungen verwendet."
    zmlab2.language["lox_title"] = "Flüssiger Sauerstoff"
    zmlab2.language["lox_desc"] = "Der Gefrierschrank verwendet flüssigen Sauerstoff, um zu verhindern, dass die endgültige Mischung weiter reagiert."
    zmlab2.language["crate_title"] = "Transportkiste"
    zmlab2.language["crate_desc"] = "Die Transportkiste wird für den Transport von Meth verwendet."
    zmlab2.language["palette_title"] = "Palette"
    zmlab2.language["palette_desc"] = "Die Palette wird für den Transport großer Mengen Meth verwendet."
    zmlab2.language["crusher_title"] = "Meth-Zerkleinerer"
    zmlab2.language["crusher_desc"] = "Der Meth-Zerkleiner verpackt Meth automatisch, wenn er auf einem Packtisch installiert wird."

    // Meth Config
    // Note: Hard to say what about the meth should be translated and what not. Decide for yourself whats important here.
    zmlab2.language["meth_title"] = "Meth"
    zmlab2.language["meth_desc"] = "Dieses Meth ist sehr bekannt unter den Bahnhofjunkies."
    zmlab2.language["bluemeth_title"] = "Crystal Blue"
    zmlab2.language["bluemeth_desc"] = "Das ursprüngliche Meth das aufgrund der Heisenberg-Formel, sehr beliebt wurde."
    zmlab2.language["kalaxi_title"] = "Kristall"
    zmlab2.language["kalaxi_desc"] = "Die Kristalle sind vielen Drogen sehr ähnlich, da die Kristalle ein gutes Gefühl vermitteln."
    zmlab2.language["glitter_title"] = "Glitter"
    zmlab2.language["glitter_desc"] = "Glitter ist eine hochpsychedelische Droge welche kürzlich auf den Straßen von Rockford erschien."
    zmlab2.language["kronole_title"] = "Kronole"
    zmlab2.language["kronole_desc"] = "Das Medikament hat die Fähigkeit, Schmerzrezeptoren zu blockieren. Kronole ist so stark, dass es alle Gefühle blockiert, nicht nur Schmerzen."
    zmlab2.language["melange_title"] = "Melange"
    zmlab2.language["melange_desc"] = "Melange ist ein Medikament, das in der Lage ist, das Leben zu verlängern, die Vitalität zu steigern und kann bei manchen Menschen sogar das Bewusstsein stärken."
    zmlab2.language["mdma_title"] = "MDMA"
    zmlab2.language["mdma_desc"] = "MDMA wurde ab den 1970er Jahren zur Verbesserung der Psychotherapie eingesetzt und wurde in den 1980er Jahren als Straßendroge populär."

    // Update 1.0.5
    zmlab2.language["tent05_title"] = "Rundes Zelt"
    zmlab2.language["tent05_desc"] = "Dieses runde Zelt bietet Platz für 8 Maschinen."

	-- Update 1.3.2
    zmlab2.language["Won"] = "Gewonnen!"
	zmlab2.language["Lost"] = "Verloren."
    zmlab2.language["Remember"] = "Merk dir die Reihenfolge!"
	zmlab2.language["Repeat"] = "Wie war die Reihenfolge?"
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2_languages/sh_language_en.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.language = zmlab2.language or {}

if (zmlab2.config.SelectedLanguage == "en") then
    zmlab2.language["YouDontOwnThis"] = "You dont own this!"
    zmlab2.language["Minutes"] = "Minutes"
    zmlab2.language["Seconds"] = "Seconds"
    zmlab2.language["CratePickupFail"] = "Crate is empty!"
    zmlab2.language["CratePickupSuccess"] = "Collected $MethAmount $MethName, Quality: $MethQuality%"
    zmlab2.language["Interaction_Fail_Job"] = "You dont have the right job to interact with this!"
    zmlab2.language["Interaction_Fail_Dropoff"] = "This dropoff point is not assigned to you!"
    zmlab2.language["Dropoff_assinged"] = "Dropoff assigned!"
    zmlab2.language["Dropoff_cooldown"] = "Dropoff cooldown!"
    zmlab2.language["Equipment"] = "Equipment"
    zmlab2.language["Equipment_Build"] = "Build"
    zmlab2.language["Equipment_Move"] = "Move"
    zmlab2.language["Equipment_Repair"] = "Repair"
    zmlab2.language["Equipment_Remove"] = "Remove"
    zmlab2.language["NotEnoughMoney"] = "You dont have enough money!"
    zmlab2.language["ExtinguisherFail"] = "Object is not on fire!"
    zmlab2.language["Start"] = "Start"
    zmlab2.language["Drop"] = "Drop"
    zmlab2.language["Move Liquid"] = "Move Liquid"
    zmlab2.language["Frezzer_NeedTray"] = "No tray with unfrozen meth found!"
    zmlab2.language["ERROR"] = "ERROR"
    zmlab2.language["SPACE"] = "Press SPACE"
    zmlab2.language["NPC_InteractionFail01"] = "I dont deal with normies! [Wrong Job]"
    zmlab2.language["NPC_InteractionFail02"] = "You dont have any meth!"
    zmlab2.language["NPC_InteractionFail03"] = "I dont have a free dropoff point currenty, come back later."
    zmlab2.language["PoliceWanted"] = "Sold Meth!"
    zmlab2.language["MissingCrate"] = "Missing Crate"
    zmlab2.language["Storage"] = "STORAGE"
    zmlab2.language["ItemLimit"] = "You reached the entity limit for $ItemName!"
    zmlab2.language["TentFoldInfo01"] = "Are you sure you want to remove the tent?"
    zmlab2.language["TentFoldInfo02"] = "Any equipment inside will be removed too!"
    zmlab2.language["TentFoldAction"] = "FOLD"
    zmlab2.language["TentType_None"] = "NONE"
    zmlab2.language["TentAction_Build"] = "BUILD"
    zmlab2.language["TentBuild_Info"] = "Please clear the area!"
    zmlab2.language["TentBuild_Abort"] = "Something was in the way!"
    zmlab2.language["Enabled"] = "Enabled"
    zmlab2.language["Disabled"] = "Disabled"
    zmlab2.language["MethTypeRestricted"] = "You are not allowed to make this type of meth!"
    zmlab2.language["SelectMethType"] = "Select Meth Type"
    zmlab2.language["SelectTentType"] = "Select Tent Type"
    zmlab2.language["LightColor"] = "Light Color"
    zmlab2.language["Cancel"] = "Cancel"
    zmlab2.language["Deconstruct"] = "Deconstruct"
    zmlab2.language["Construct"] = "Construct"
    zmlab2.language["Choosepostion"] = "Choose new postion"
    zmlab2.language["ChooseMachine"] = "Choose Machine"
    zmlab2.language["Extinguish"] = "Extinguish"
    zmlab2.language["PumpTo"] = "Pump to"
    zmlab2.language["ConstructionCompleted"] = "Construction Completed!"
    zmlab2.language["Duration"] = "Duration"
    zmlab2.language["Amount"] = "Yield"
    zmlab2.language["Difficulty"] = "Difficulty"
    zmlab2.language["Money"] = "Money"
    zmlab2.language["Difficulty_Easy"] = "Easy"
    zmlab2.language["Difficulty_Medium"] = "Medium"
    zmlab2.language["Difficulty_Hard"] = "Hard"
    zmlab2.language["Difficulty_Expert"] = "Expert"
    zmlab2.language["Connected"] = "Connected!"
    zmlab2.language["Missed"] = "Missed!"
    -- Tent Config
    -- Note: "Vamonos Pest" and "Crystale Castle" are the names of those tents so you dont need to translate them if you dont want
    zmlab2.language["tent01_title"] = "Tent - Small"
    zmlab2.language["tent01_desc"] = "This small tent provides room for 6 machines."
    zmlab2.language["tent02_title"] = "Tent - Medium"
    zmlab2.language["tent02_desc"] = "This medium sized tent provides room for 9 machines."
    zmlab2.language["tent03_title"] = "Tent - Large"
    zmlab2.language["tent03_desc"] = "This large tent provides room for 16 machines."
    zmlab2.language["tent04_title"] = "Crystale Castle"
    zmlab2.language["tent04_desc"] = "This stolen circus tent provides room for 24 machines."
    -- Equipment Config
    zmlab2.language["ventilation_title"] = "Ventilation"
    zmlab2.language["ventilation_desc"] = "Clears the surrounding area from pollution."
    zmlab2.language["storage_title"] = "Storage"
    zmlab2.language["storage_desc"] = "Provides chemicals and equipment."
    zmlab2.language["furnace_title"] = "Thorium Furnace"
    zmlab2.language["furnace_desc"] = "Used for heating acid."
    zmlab2.language["mixer_title"] = "Mixer"
    zmlab2.language["mixer_desc"] = "Used as the main reaction vessel to combining the compounds."
    zmlab2.language["filter_title"] = "Filter"
    zmlab2.language["filter_desc"] = "Used to refine the final mixture to increase its quality."
    zmlab2.language["filler_title"] = "Filler"
    zmlab2.language["filler_desc"] = "Used to fill the final mixture on Freezer trays."
    zmlab2.language["frezzer_title"] = "Freezer"
    zmlab2.language["frezzer_desc"] = "Used to stop the final methamphetamine solution from reacting further."
    zmlab2.language["packingtable_title"] = "Packing Table"
    zmlab2.language["packingtable_desc"] = "Provides a fast way to break / pack meth. Can hold up to 12 Freezer trays. Can be upgraded with a automatic Ice Breaker."
    -- Storage Config
    zmlab2.language["acid_title"] = "Hydrofluoric Acid"
    zmlab2.language["acid_desc"] = "A catalyst to increase the rate of reaction."
    zmlab2.language["methylamine_title"] = "Methylamine"
    zmlab2.language["methylamine_desc"] = "Methylamine (CH3NH2) is an organic compound and one of the main ingredients for the production of methamphetamine."
    zmlab2.language["aluminum_title"] = "Aluminum"
    zmlab2.language["aluminum_desc"] = "Aluminum amalgam is used as a chemical reagent to reduce compounds."
    zmlab2.language["lox_title"] = "Liquid Oxygen"
    zmlab2.language["lox_desc"] = "Liquid Oxygen is used in the Freezer to stop the final methamphetamine solution from reacting any further."
    zmlab2.language["crate_title"] = "Transportcrate"
    zmlab2.language["crate_desc"] = "Used for transporting big amounts of meth."
    zmlab2.language["palette_title"] = "Palette"
    zmlab2.language["palette_desc"] = "Used for transporting large amounts of meth."
    zmlab2.language["crusher_title"] = "Ice Breaker"
    zmlab2.language["crusher_desc"] = "Automaticly breaks and packs meth when intalled on a packing table."
    -- Meth Config
    -- Note: Hard to say what about the meth should be translated and what not. Decide for yourself whats important here.
    zmlab2.language["meth_title"] = "Meth"
    zmlab2.language["meth_desc"] = "Normal street meth."
    zmlab2.language["bluemeth_title"] = "Crystal Blue"
    zmlab2.language["bluemeth_desc"] = "The original Heisenberg formula."
    zmlab2.language["kalaxi_title"] = "Kalaxian Crystal"
    zmlab2.language["kalaxi_desc"] = "The Kalaxian Crystals are very similar to many drugs, as the crystals give you a good sensation."
    zmlab2.language["glitter_title"] = "Glitter"
    zmlab2.language["glitter_desc"] = "Glitter is a highly psychedelic drug and recent arrival on Night City's streets. It's truly strong stuff, even for the booster glutted residents of Night City."
    zmlab2.language["kronole_title"] = "Kronole"
    zmlab2.language["kronole_desc"] = "Kronole is a street-drug sold aboard Snowpiercer on the black market. The drug has the ability to block pain receptors, Kronole is so powerful it blocks out all feelings, not just pain."
    zmlab2.language["melange_title"] = "Melange"
    zmlab2.language["melange_desc"] = "Melange (Spice) is a drug able to prolong life, bestow heightened vitality and awareness, and unlock prescience in some humans."
    zmlab2.language["mdma_title"] = "MDMA"
    zmlab2.language["mdma_desc"] = "MDMA was first developed in 1912 by Merck. It was used to enhance psychotherapy beginning in the 1970s and became popular as a street drug in the 1980s."

	-- Update 1.0.5
    zmlab2.language["tent05_title"] = "Round Tent"
    zmlab2.language["tent05_desc"] = "This round tent provides room for 8 machines."

	-- Update 1.3.2
    zmlab2.language["Won"] = "Won"
	zmlab2.language["Lost"] = "Lost"
    zmlab2.language["Remember"] = "Remember!"
	zmlab2.language["Repeat"] = "Repeat!"
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2_languages/sh_language_es.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.language = zmlab2.language or {}

if (zmlab2.config.SelectedLanguage == "es") then
    zmlab2.language["YouDontOwnThis"] = "¡Esto no te pertenece!"
    zmlab2.language["Minutes"] = "Minutos"
    zmlab2.language["Seconds"] = "Segundos"
    zmlab2.language["CratePickupFail"] = "¡El contenedor está vacío!"
    zmlab2.language["CratePickupSuccess"] = "Has recogido $MethAmount $MethName, Calidad: $MethQuality%"
    zmlab2.language["Interaction_Fail_Job"] = "¡No tienes el trabajo adecuado para hacer eso!"
    zmlab2.language["Interaction_Fail_Dropoff"] = "¡Este punto de entrega no te fue asignado!"
    zmlab2.language["Dropoff_assinged"] = "¡Entrega coordinada!"
    zmlab2.language["Dropoff_cooldown"] = "¡Entrega en enfriamiento!"
    zmlab2.language["Equipment"] = "Equipamiento"
    zmlab2.language["Equipment_Build"] = "Construir"
    zmlab2.language["Equipment_Move"] = "Mover"
    zmlab2.language["Equipment_Repair"] = "Reparar"
    zmlab2.language["Equipment_Remove"] = "Remover"
    zmlab2.language["NotEnoughMoney"] = "¡No tienes dinero suficiente!"
    zmlab2.language["ExtinguisherFail"] = "¡El objeto no está en llamas!"
    zmlab2.language["Start"] = "Iniciar"
    zmlab2.language["Drop"] = "Soltar"
    zmlab2.language["Move Liquid"] = "Mover Líquido"
    zmlab2.language["Frezzer_NeedTray"] = "¡Bandeja con metanfetamina líquida no encontrada!"
    zmlab2.language["ERROR"] = "ERROR"
    zmlab2.language["SPACE"] = "Presiona ESPACIO"
    zmlab2.language["NPC_InteractionFail01"] = "¡No hago negocios con desconocidos! [Trabajo incorrecto]"
    zmlab2.language["NPC_InteractionFail02"] = "¡No tienes metanfetamina!"
    zmlab2.language["NPC_InteractionFail03"] = "No tengo un punto de entrega libre, vuelve más tarde."
    zmlab2.language["PoliceWanted"] = "¡Metanfetamina vendida!"
    zmlab2.language["MissingCrate"] = "No tienes contenedores"
    zmlab2.language["Storage"] = "ALMACENAMIENTO"
    zmlab2.language["ItemLimit"] = "¡Has alcanzado el límite de entidad para la entidad $ItemName!"
    zmlab2.language["TentFoldInfo01"] = "¿Estás seguro de que quieres remover la carpa?"
    zmlab2.language["TentFoldInfo02"] = "¡Todo lo que esté dentro será removido también!"
    zmlab2.language["TentFoldAction"] = "DOBLAR"
    zmlab2.language["TentType_None"] = "NADA"
    zmlab2.language["TentAction_Build"] = "Construir"
    zmlab2.language["TentBuild_Info"] = "¡Por favor, libera el área!"
    zmlab2.language["TentBuild_Abort"] = "¡Hay algo en el camino!"
    zmlab2.language["Enabled"] = "Habilitado"
    zmlab2.language["Disabled"] = "Deshabilitado"
    zmlab2.language["MethTypeRestricted"] = "¡No tienes permitido hacer este tipo de metanfetamina!"
    zmlab2.language["SelectMethType"] = "Selecciona el tipo de meta"
    zmlab2.language["SelectTentType"] = "Selecciona el tipo de carpa"
    zmlab2.language["LightColor"] = "Color de la luz"
    zmlab2.language["Cancel"] = "Cancelar"
    zmlab2.language["Deconstruct"] = "Desmontar"
    zmlab2.language["Construct"] = "Construir"
    zmlab2.language["Choosepostion"] = "Elige una nueva posición"
    zmlab2.language["ChooseMachine"] = "Elige una máquina"
    zmlab2.language["Extinguish"] = "Extinguir"
    zmlab2.language["PumpTo"] = "Bombear"
    zmlab2.language["ConstructionCompleted"] = "¡Construcción Completa!"
    zmlab2.language["Duration"] = "Duración"
    zmlab2.language["Amount"] = "Producir"
    zmlab2.language["Difficulty"] = "Dificultad"
    zmlab2.language["Money"] = "Dinero"
    zmlab2.language["Difficulty_Easy"] = "Fácil"
    zmlab2.language["Difficulty_Medium"] = "Media"
    zmlab2.language["Difficulty_Hard"] = "Difícil"
    zmlab2.language["Difficulty_Expert"] = "Experto"
    zmlab2.language["Connected"] = "¡Conectado!"
    zmlab2.language["Missed"] = "¡Fallado!"

    // Tent Config
    // Note: "Vamonos Pest" and "Crystale Castle" are the names of those tents so you dont need to translate them if you dont want
    zmlab2.language["tent01_title"] = "Carpa Vamonos Pest - Pequeña"
    zmlab2.language["tent01_desc"] = "Esta carpa pequeña admite hasta 6 máquinas."
    zmlab2.language["tent02_title"] = "Carpa Vamonos Pest - Media"
    zmlab2.language["tent02_desc"] = "Esta carpa mediana admite hasta 9 máquinas."
    zmlab2.language["tent03_title"] = "Carpa Vamonos Pest - Grande"
    zmlab2.language["tent03_desc"] = "Esta carpa grande admite hasta 16 máquinas."
    zmlab2.language["tent04_title"] = "Castillo de Cristal"
    zmlab2.language["tent04_desc"] = "Esta carpa de circo robada admite hasta 24 máquinas."

    // Equipment Config
    zmlab2.language["ventilation_title"] = "Ventilación"
    zmlab2.language["ventilation_desc"] = "Libera la zona circundante de contaminación."
    zmlab2.language["storage_title"] = "Almacenamiento"
    zmlab2.language["storage_desc"] = "Provee químicos y equipamiento."
    zmlab2.language["furnace_title"] = "Horno Torio"
    zmlab2.language["furnace_desc"] = "Usado para calentar ácido."
    zmlab2.language["mixer_title"] = "Mezclador"
    zmlab2.language["mixer_desc"] = "Utilizado como el dispositivo principal para mezclar productos."
    zmlab2.language["filter_title"] = "Filtro"
    zmlab2.language["filter_desc"] = "Utilizado para refinar la mezcla final para mejorar su calidad."
    zmlab2.language["filler_title"] = "Distribuidor"
    zmlab2.language["filler_desc"] = "Utilizado para rellenar las bandejas con la mezcla producida."
    zmlab2.language["frezzer_title"] = "Congelador"
    zmlab2.language["frezzer_desc"] = "Utilizado para evitar que la solución de metanfetamina continúe reaccionando."
    zmlab2.language["packingtable_title"] = "Mesa de Almacenamiento"
    zmlab2.language["packingtable_desc"] = "Provee una forma sencilla para picar / guardar la meta. Admite hasta 12 bandejas para congelador. Puede ser mejorada con un Picador de Cristales automático."

    // Storage Config
    zmlab2.language["acid_title"] = "Acido fluorhídrico"
    zmlab2.language["acid_desc"] = "Un catalizador para aumentar el porcentaje de reacción."
    zmlab2.language["methylamine_title"] = "Metilamina"
    zmlab2.language["methylamine_desc"] = "La Metilamina (CH3NH2) es un componente orgánico y uno de los ingredientes principales para la producción de meta."
    zmlab2.language["aluminum_title"] = "Aluminio"
    zmlab2.language["aluminum_desc"] = "El Aluminio amalgamado es utilizado como un componente agente para reducir reagent para reducir compuestos."
    zmlab2.language["lox_title"] = "Oxígeno Líquido"
    zmlab2.language["lox_desc"] = "El oxígeno Líquido es utilizado en el congelador para evitar que la solución de metanfetamina continúe reaccionando."
    zmlab2.language["crate_title"] = "Contenedor para transportar"
    zmlab2.language["crate_desc"] = "Utilizado para transportar grandes cantidades de meta."
    zmlab2.language["palette_title"] = "Paleta"
    zmlab2.language["palette_desc"] = "Utilizado para transportar varios contenedores con meta."
    zmlab2.language["crusher_title"] = "Picador de Cristales"
    zmlab2.language["crusher_desc"] = "Pica y almacena la meta automáticamente al ser instalada en una Mesa de Almacenamiento."

    // Meth Config
    // Note: Hard to say what about the meth should be translated and what not. Decide for yourself whats important here.
    zmlab2.language["meth_title"] = "Metanfetamina"
    zmlab2.language["meth_desc"] = "Metanfetamina común y corriente."
    zmlab2.language["bluemeth_title"] = "Metanfetamina Azul"
    zmlab2.language["bluemeth_desc"] = "La fórmula original del gran Heisenberg."
    zmlab2.language["kalaxi_title"] = "Cristales Kalaxian"
    zmlab2.language["kalaxi_desc"] = "La meta Kalaxiana es similar a otras drogas, ya que los cristales te dan una gran sensación."
    zmlab2.language["glitter_title"] = "Glitter"
    zmlab2.language["glitter_desc"] = "El Glitter es una droga psicodélica drug recién nacida de las calles de Night City. Es bastante fuerte, incluso para los veteranos de Night City."
    zmlab2.language["kronole_title"] = "Kronole"
    zmlab2.language["kronole_desc"] = "El Kronole es una droga callejera vendida por Snowpiercer en el mercado negro. Esta droga permite no sentir dolor, además de muchos otros sentidos."
    zmlab2.language["melange_title"] = "Mezclado"
    zmlab2.language["melange_desc"] = "El Mezclado (Especia) es una droga que permite alargar el tiempo de vida, otorgando mayor vitalidad y conciencia, además de permitirle predecir el futuro a algunas personas."
    zmlab2.language["mdma_title"] = "MDMA"
    zmlab2.language["mdma_desc"] = "La MDMA fue creada en 1912 por Merck. Fue utilizada para mejorar la terapia psicológica al principio de 1970 y se volvió popular como droga callejera a partir del 1980."

    // Update 1.0.5
    zmlab2.language["tent05_title"] = "Carpa Redonda"
    zmlab2.language["tent05_desc"] = "Esta carpa redonda admite hasta 8 máquinas."

	-- Update 1.3.2
    zmlab2.language["Won"] = "Won"
	zmlab2.language["Lost"] = "Lost"
    zmlab2.language["Remember"] = "Remember!"
	zmlab2.language["Repeat"] = "Repeat!"
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2_languages/sh_language_fr.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.language = zmlab2.language or {}

if (zmlab2.config.SelectedLanguage == "fr") then
    zmlab2.language["YouDontOwnThis"] = "Vous ne possédez pas ceci!"
    zmlab2.language["Minutes"] = "Minutes"
    zmlab2.language["Seconds"] = "Secondes"
    zmlab2.language["CratePickupFail"] = "La caisse est vide!"
    zmlab2.language["CratePickupSuccess"] = "Collecté $MethAmount $MethName, Qualité: $MethQuality%"
    zmlab2.language["Interaction_Fail_Job"] = "Vous n'avez pas le bon travail pour interagir avec ceci!"
    zmlab2.language["Interaction_Fail_Dropoff"] = "Ce point de dépôt ne vous est pas attribué!"
    zmlab2.language["Dropoff_assinged"] = "Dépôt assigné!"
    zmlab2.language["Dropoff_cooldown"] = "Délai de pause!"
    zmlab2.language["Equipment"] = "Equipment"
    zmlab2.language["Equipment_Build"] = "Construire"
    zmlab2.language["Equipment_Move"] = "Bouger"
    zmlab2.language["Equipment_Repair"] = "Réparer"
    zmlab2.language["Equipment_Remove"] = "Retirer"
    zmlab2.language["NotEnoughMoney"] = "Vous n'avez pas assez d'argent!"
    zmlab2.language["ExtinguisherFail"] = "L'objet n'est pas en feu!"
    zmlab2.language["Start"] = "Commencer"
    zmlab2.language["Drop"] = "Lacher"
    zmlab2.language["Move Liquid"] = "Déplacer le liquide"
    zmlab2.language["Frezzer_NeedTray"] = "Aucun plateau avec de la méthamphétamine non congelée trouvé!"
    zmlab2.language["ERROR"] = "ERREUR"
    zmlab2.language["SPACE"] = "Appyez sur ESPACE"
    zmlab2.language["NPC_InteractionFail01"] = "Dégage de là! [Mauvais métier]"
    zmlab2.language["NPC_InteractionFail02"] = "Vous n'avez pas de meth!"
    zmlab2.language["NPC_InteractionFail03"] = "Je n'ai pas de point de dépôt libre actuellement, revenez plus tard."
    zmlab2.language["PoliceWanted"] = "Meth vendue!"
    zmlab2.language["MissingCrate"] = "Caisse manquante"
    zmlab2.language["Storage"] = "STOCKAGE"
    zmlab2.language["ItemLimit"] = "Vous avez atteint la limite d'entité pour $ItemName!"
    zmlab2.language["TentFoldInfo01"] = "Voulez-vous vraiment retirer la tente?"
    zmlab2.language["TentFoldInfo02"] = "Tout équipement à l'intérieur sera également supprimé!"
    zmlab2.language["TentFoldAction"] = "PLIER"
    zmlab2.language["TentType_None"] = "RIEN"
    zmlab2.language["TentAction_Build"] = "CONSTRUIRE"
    zmlab2.language["TentBuild_Info"] = "Veuillez dégager la zone!"
    zmlab2.language["TentBuild_Abort"] = "Quelque chose gêne!"
    zmlab2.language["Enabled"] = "Activé"
    zmlab2.language["Disabled"] = "Désactivé"
    zmlab2.language["MethTypeRestricted"] = "Vous n'êtes pas autorisé à fabriquer ce type de meth!"
    zmlab2.language["SelectMethType"] = "Sélectionnez le type de meth"
    zmlab2.language["SelectTentType"] = "Sélectionnez le type de tente"
    zmlab2.language["LightColor"] = "Couleur lampe"
    zmlab2.language["Cancel"] = "Annuler"
    zmlab2.language["Deconstruct"] = "Déconstruire"
    zmlab2.language["Construct"] = "Construire"
    zmlab2.language["Choosepostion"] = "Choisissez une nouvelle position"
    zmlab2.language["ChooseMachine"] = "Choisissez une nouvelle machine"
    zmlab2.language["Extinguish"] = "Éteindre"
    zmlab2.language["PumpTo"] = "Pomper à"
    zmlab2.language["ConstructionCompleted"] = "Construction completée!"
    zmlab2.language["Duration"] = "Durée"
    zmlab2.language["Amount"] = "Rendement"
    zmlab2.language["Difficulty"] = "Difficulté"
    zmlab2.language["Money"] = "Argent"
    zmlab2.language["Difficulty_Easy"] = "Facile"
    zmlab2.language["Difficulty_Medium"] = "Moyen"
    zmlab2.language["Difficulty_Hard"] = "Difficile"
    zmlab2.language["Difficulty_Expert"] = "Expert"
    zmlab2.language["Connected"] = "Attaché!"
    zmlab2.language["Missed"] = "Manqué!"

    // Tent shop
    // Note: "Vamonos Pest" and "Crystale Castle" are the names of those tents so you dont need to translate them if you dont want
    zmlab2.language["tent01_title"] = "Tente Vamonos Pest - Petite"
    zmlab2.language["tent01_desc"] = "Cette petite tente peut accueillir 6 machines."
    zmlab2.language["tent02_title"] = "Tente Vamonos Pest - Moyenne"
    zmlab2.language["tent02_desc"] = "Cette tente de taille moyenne peut accueillir 9 machines."
    zmlab2.language["tent03_title"] = "Tente Vamonos Pest - Grande"
    zmlab2.language["tent03_desc"] = "Cette grande tente peut accueillir 16 machines."
    zmlab2.language["tent04_title"] = "Crystale Castle"
    zmlab2.language["tent04_desc"] = "Cette tente de cirque volée offre de la place pour 24 machines."

    // Machine Shop
    zmlab2.language["ventilation_title"] = "Ventilation"
    zmlab2.language["ventilation_desc"] = "Nettoie la zone environnante de la pollution."
    zmlab2.language["storage_title"] = "Stockage"
    zmlab2.language["storage_desc"] = "Fournit des produits chimiques et de l'équipement."
    zmlab2.language["furnace_title"] = "Four au thorium"
    zmlab2.language["furnace_desc"] = "Utilisé pour chauffer l'acide."
    zmlab2.language["mixer_title"] = "Mixer"
    zmlab2.language["mixer_desc"] = "Utilisé comme récipient de réaction principal pour combiner les composés."
    zmlab2.language["filter_title"] = "Filtre"
    zmlab2.language["filter_desc"] = "Utilisé pour affiner le mélange final pour augmenter sa qualité."
    zmlab2.language["filler_title"] = "Remplisseur"
    zmlab2.language["filler_desc"] = "Utilisé pour remplir le mélange final sur des plateaux de congélation."
    zmlab2.language["frezzer_title"] = "Congélateur"
    zmlab2.language["frezzer_desc"] = "Utilisé pour empêcher la solution finale de méthamphétamine de réagir davantage."
    zmlab2.language["packingtable_title"] = "Table d'emballage"
    zmlab2.language["packingtable_desc"] = "Fournit un moyen rapide de casser/emballer la méthamphétamine. Peut contenir jusqu'à 12 plateaux de congélation. Peut être amélioré avec un brise-glace automatique."

    // Item Shop
    zmlab2.language["acid_title"] = "Acide hydrofluorique"
    zmlab2.language["acid_desc"] = "Un catalyseur pour augmenter la vitesse de réaction."
    zmlab2.language["methylamine_title"] = "Méthylamine"
    zmlab2.language["methylamine_desc"] = "Méthylamine (CH3NH2) est un composé organique et l'un des principaux ingrédients pour la production de méthamphétamine."
    zmlab2.language["aluminum_title"] = "Aluminium"
    zmlab2.language["aluminum_desc"] = "L'aluminium est utilisé comme réactif chimique pour réduire les composés."
    zmlab2.language["lox_title"] = "Oxygène liquide"
    zmlab2.language["lox_desc"] = "L'oxygène liquide est utilisé dans le congélateur pour empêcher la solution finale de méthamphétamine de réagir davantage."
    zmlab2.language["crate_title"] = "Caisse de transport"
    zmlab2.language["crate_desc"] = "Utilisé pour transporter de grandes quantités de méthamphétamine."
    zmlab2.language["palette_title"] = "Palette"
    zmlab2.language["palette_desc"] = "Utilisé pour transporter de grandes quantités de méthamphétamine."
    zmlab2.language["crusher_title"] = "Brise-glace"
    zmlab2.language["crusher_desc"] = "Casse et emballe automatiquement la méthamphétamine lorsqu'elle est installée sur une table d'emballage."

    // Meth Config
    // Note: Hard to say what about the meth should be translated and what not. Decide for yourself whats important here.
    zmlab2.language["meth_title"] = "Meth"
    zmlab2.language["meth_desc"] = "Meth de rue normale."
    zmlab2.language["bluemeth_title"] = "Crystal Blue"
    zmlab2.language["bluemeth_desc"] = "La formule originale de Heisenberg."
    zmlab2.language["kalaxi_title"] = "Kalaxian Crystal"
    zmlab2.language["kalaxi_desc"] = "Les cristaux de Kalaxian sont très similaires à de nombreux médicaments, car les cristaux vous donnent une bonne sensation."
    zmlab2.language["glitter_title"] = "Glitter"
    zmlab2.language["glitter_desc"] = "Glitter est une drogue hautement psychédélique et récemment arrivée dans les rues. C'est vraiment fort."
    zmlab2.language["kronole_title"] = "Kronole"
    zmlab2.language["kronole_desc"] = "Le Kronole est une drogue de rue vendue à bord de Snowpiercer sur le marché noir. Le médicament a la capacité de bloquer les récepteurs de la douleur, Kronole est si puissant qu'il bloque tous les sentiments, pas seulement la douleur."
    zmlab2.language["melange_title"] = "Melange"
    zmlab2.language["melange_desc"] = "Melange (Spice) est un médicament capable de prolonger la vie, de conférer une vitalité et une conscience accrues et de débloquer la prescience chez certains humains."
    zmlab2.language["mdma_title"] = "MDMA"
    zmlab2.language["mdma_desc"] = "MDMA a été développé pour la première fois en 1912 par Merck. Il a été utilisé pour améliorer la psychothérapie à partir des années 1970 et est devenu populaire en tant que drogue de rue dans les années 1980."

    // Update 1.0.5
    zmlab2.language["tent05_title"] = "Tente ronde"
    zmlab2.language["tent05_desc"] = "Cette tente offre de la place pour 8 machines."

    // Update 1.3.2
    zmlab2.language["Won"] = "Gagné"
    zmlab2.language["Lost"] = "Perdu"
    zmlab2.language["Remember"] = "Rappelle!"
    zmlab2.language["Repeat"] = "Répète!"
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2_languages/sh_language_it.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.language = zmlab2.language or {}

if (zmlab2.config.SelectedLanguage == "it") then
    zmlab2.language["YouDontOwnThis"] = "Non possiedi questo!"
    zmlab2.language["Minutes"] = "Minuti"
    zmlab2.language["Seconds"] = "Secondi"
    zmlab2.language["CratePickupFail"] = "La cassa è vuota!"
    zmlab2.language["CratePickupSuccess"] = "Raccolto $MethAmount $MethName, Qualità: $MethQuality%"
    zmlab2.language["Interaction_Fail_Job"] = "Non hai il lavoro giusto per interagire con questo!"
    zmlab2.language["Interaction_Fail_Dropoff"] = "Questo punto di consegna non ti è assegnato!"
    zmlab2.language["Dropoff_assinged"] = "Deposito assegnato!"
    zmlab2.language["Dropoff_cooldown"] = "Tempo di attesa!"
    zmlab2.language["Equipment"] = "Attrezzatura"
    zmlab2.language["Equipment_Build"] = "Costruire"
    zmlab2.language["Equipment_Move"] = "Muovere"
    zmlab2.language["Equipment_Repair"] = "Riparare"
    zmlab2.language["Equipment_Remove"] = "Rimuovere"
    zmlab2.language["NotEnoughMoney"] = "Non hai abbastanza soldi!"
    zmlab2.language["ExtinguisherFail"] = "L'oggetto non è in fiamme!"
    zmlab2.language["Start"] = "Iniziare"
    zmlab2.language["Drop"] = "Lasciare"
    zmlab2.language["Move Liquid"] = "Spostare il liquido"
    zmlab2.language["Frezzer_NeedTray"] = "Nessun vassoio con metanfetamina non congelata trovato!"
    zmlab2.language["ERROR"] = "ERRORE"
    zmlab2.language["SPACE"] = "Premi SPAZIO"
    zmlab2.language["NPC_InteractionFail01"] = "Vattene! [Mestiere sbagliato]"
    zmlab2.language["NPC_InteractionFail02"] = "Non hai metanfetamina!"
    zmlab2.language["NPC_InteractionFail03"] = "Non ho punti di consegna liberi al momento, torna più tardi."
    zmlab2.language["PoliceWanted"] = "Metanfetamina venduta!"
    zmlab2.language["MissingCrate"] = "Cassa mancante"
    zmlab2.language["Storage"] = "MAGAZZINO"
    zmlab2.language["ItemLimit"] = "Hai raggiunto il limite di entità per $ItemName!"
    zmlab2.language["TentFoldInfo01"] = "Sei sicuro di voler rimuovere la tenda?"
    zmlab2.language["TentFoldInfo02"] = "Tutta l'attrezzatura all'interno sarà anche rimossa!"
    zmlab2.language["TentFoldAction"] = "PIEGARE"
    zmlab2.language["TentType_None"] = "NULLA"
    zmlab2.language["TentAction_Build"] = "COSTRUIRE"
    zmlab2.language["TentBuild_Info"] = "Si prega di liberare l'area!"
    zmlab2.language["TentBuild_Abort"] = "Qualcosa è di intralcio!"
    zmlab2.language["Enabled"] = "Attivato"
    zmlab2.language["Disabled"] = "Disattivato"
    zmlab2.language["MethTypeRestricted"] = "Non sei autorizzato a produrre questo tipo di metanfetamina!"
    zmlab2.language["SelectMethType"] = "Seleziona il tipo di metanfetamina"
    zmlab2.language["SelectTentType"] = "Seleziona il tipo di tenda"
    zmlab2.language["LightColor"] = "Colore della lampada"
    zmlab2.language["Cancel"] = "Annulla"
    zmlab2.language["Deconstruct"] = "Decostruire"
    zmlab2.language["Construct"] = "Costruire"
    zmlab2.language["Choosepostion"] = "Scegli una nuova posizione"
    zmlab2.language["ChooseMachine"] = "Scegli una nuova macchina"
    zmlab2.language["Extinguish"] = "Spegnere"
    zmlab2.language["PumpTo"] = "Pompare a"
    zmlab2.language["ConstructionCompleted"] = "Costruzione completata!"
    zmlab2.language["Duration"] = "Durata"
    zmlab2.language["Amount"] = "Quantità"
    zmlab2.language["Difficulty"] = "Difficoltà"
    zmlab2.language["Money"] = "Soldi"
    zmlab2.language["Difficulty_Easy"] = "Facile"
    zmlab2.language["Difficulty_Medium"] = "Medio"
    zmlab2.language["Difficulty_Hard"] = "Difficile"
    zmlab2.language["Difficulty_Expert"] = "Esperto"
    zmlab2.language["Connected"] = "Collegato!"
    zmlab2.language["Missed"] = "Mancato!"

    // Tent shop
    // Note: "Vamonos Pest" and "Crystale Castle" are the names of those tents so you dont need to translate them if you dont want
    zmlab2.language["tent01_title"] = "Tenda Vamonos Pest - Piccola"
    zmlab2.language["tent01_desc"] = "Questa piccola tenda può ospitare 6 macchine."
    zmlab2.language["tent02_title"] = "Tenda Vamonos Pest - Media"
    zmlab2.language["tent02_desc"] = "Questa tenda di medie dimensioni può ospitare 9 macchine."
    zmlab2.language["tent03_title"] = "Tenda Vamonos Pest - Grande"
    zmlab2.language["tent03_desc"] = "Questa grande tenda può ospitare 16 macchine."
    zmlab2.language["tent04_title"] = "Crystale Castle"
    zmlab2.language["tent04_desc"] = "Questa tenda da circo rubata offre spazio per 24 macchine."

    // Machine Shop
    zmlab2.language["ventilation_title"] = "Ventilazione"
    zmlab2.language["ventilation_desc"] = "Pulisce l'area circostante dall'inquinamento."
    zmlab2.language["storage_title"] = "Deposito"
    zmlab2.language["storage_desc"] = "Fornisce prodotti chimici e attrezzature."
    zmlab2.language["furnace_title"] = "Forno al torio"
    zmlab2.language["furnace_desc"] = "Usato per riscaldare l'acido."
    zmlab2.language["mixer_title"] = "Miscelatore"
    zmlab2.language["mixer_desc"] = "Usato come contenitore di reazione principale per combinare i composti."
    zmlab2.language["filter_title"] = "Filtro"
    zmlab2.language["filter_desc"] = "Usato per affinare il mix finale per aumentarne la qualità."
    zmlab2.language["filler_title"] = "Riempitore"
    zmlab2.language["filler_desc"] = "Usato per riempire il mix finale sui vassoi di congelamento."
    zmlab2.language["frezzer_title"] = "Congelatore"
    zmlab2.language["frezzer_desc"] = "Usato per prevenire ulteriori reazioni della soluzione finale di metanfetamina."
    zmlab2.language["packingtable_title"] = "Tavolo da imballaggio"
    zmlab2.language["packingtable_desc"] = "Fornisce un modo rapido per rompere/imballare la metanfetamina. Può contenere fino a 12 vassoi di congelamento. Può essere migliorato con un rompighiaccio automatico."

    // Item Shop
    zmlab2.language["acid_title"] = "Acido fluoroantimonico"
    zmlab2.language["acid_desc"] = "Un catalizzatore per aumentare la velocità di reazione."
    zmlab2.language["methylamine_title"] = "Metilammina"
    zmlab2.language["methylamine_desc"] = "Metilammina (CH3NH2) è un composto organico ed uno degli ingredienti principali per la produzione di metanfetamina."
    zmlab2.language["aluminum_title"] = "Alluminio"
    zmlab2.language["aluminum_desc"] = "L'alluminio è usato come reagente chimico per ridurre i composti."
    zmlab2.language["lox_title"] = "Ossigeno liquido"
    zmlab2.language["lox_desc"] = "L'ossigeno liquido è usato nel congelatore per prevenire ulteriori reazioni della soluzione finale di metanfetamina."
    zmlab2.language["crate_title"] = "Cassa di trasporto"
    zmlab2.language["crate_desc"] = "Usata per trasportare grandi quantità di metanfetamina."
    zmlab2.language["palette_title"] = "Pallet"
    zmlab2.language["palette_desc"] = "Usato per trasportare grandi quantità di metanfetamina."
    zmlab2.language["crusher_title"] = "Frantumatore di ghiaccio"
    zmlab2.language["crusher_desc"] = "Frantuma e imballa automaticamente la metanfetamina quando installato su un tavolo da imballaggio."

    // Meth Config
    // Note: Hard to say what about the meth should be translated and what not. Decide for yourself whats important here.
    zmlab2.language["meth_title"] = "Metanfetamina"
    zmlab2.language["meth_desc"] = "Metanfetamina di strada normale."
    zmlab2.language["bluemeth_title"] = "Crystal Blue"
    zmlab2.language["bluemeth_desc"] = "La formula originale di Heisenberg."
    zmlab2.language["kalaxi_title"] = "Cristallo Kalaxian"
    zmlab2.language["kalaxi_desc"] = "I cristalli Kalaxian sono molto simili a molti farmaci, in quanto i cristalli ti danno una buona sensazione."
    zmlab2.language["glitter_title"] = "Glitter"
    zmlab2.language["glitter_desc"] = "Glitter è una droga altamente psichedelica e di recente comparsa nelle strade. È davvero potente."
    zmlab2.language["kronole_title"] = "Kronole"
    zmlab2.language["kronole_desc"] = "Il Kronole è una droga di strada venduta a bordo del Snowpiercer sul mercato nero. La droga ha la capacità di bloccare i recettori del dolore, il Kronole è così potente che blocca tutte le sensazioni, non solo il dolore."
    zmlab2.language["melange_title"] = "Melange"
    zmlab2.language["melange_desc"] = "Melange (Spezia) è una droga capace di prolungare la vita, conferire vitalità e coscienza aumentate e sbloccare la prescienza in alcuni umani."
    zmlab2.language["mdma_title"] = "MDMA"
    zmlab2.language["mdma_desc"] = "MDMA è stato sviluppato per la prima volta nel 1912 da Merck. È stato usato per migliorare la psicoterapia dagli anni '70 ed è diventato popolare come droga di strada negli anni '80."

    // Update 1.0.5
    zmlab2.language["tent05_title"] = "Tenda Rotonda"
    zmlab2.language["tent05_desc"] = "Questa tenda offre spazio per 8 macchine."

    // Update 1.3.2
    zmlab2.language["Won"] = "Vinto"
    zmlab2.language["Lost"] = "Perso"
    zmlab2.language["Remember"] = "Ricorda!"
    zmlab2.language["Repeat"] = "Ripeti!"
    
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2_languages/sh_language_pl.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.language = zmlab2.language or {}

if (zmlab2.config.SelectedLanguage == "pl") then
    zmlab2.language["YouDontOwnThis"] = "Nie jesteś właścicielem tego!"
    zmlab2.language["Minutes"] = "Minuty"
    zmlab2.language["Seconds"] = "Sekundy"
    zmlab2.language["CratePickupFail"] = "Skrzynia jest pusta!"
    zmlab2.language["CratePickupSuccess"] = "Zebrano $MethAmount $MethName, Jakość: $MethQuality%"
    zmlab2.language["Interaction_Fail_Job"] = "Nie masz odpowiedniej pracy, aby to zrobić!"
    zmlab2.language["Interaction_Fail_Dropoff"] = "Ten punkt odbioru nie jest przypisany do Ciebie!"
    zmlab2.language["Dropoff_assinged"] = "Przypisano punkt odbioru!"
    zmlab2.language["Dropoff_cooldown"] = "Poczekaj chwilę zanim to zrobisz!"
    zmlab2.language["Equipment"] = "Wyposażenie"
    zmlab2.language["Equipment_Build"] = "Buduj"
    zmlab2.language["Equipment_Move"] = "Przenieś"
    zmlab2.language["Equipment_Repair"] = "Napraw"
    zmlab2.language["Equipment_Remove"] = "Usuń"
    zmlab2.language["NotEnoughMoney"] = "Nie masz wystarczająco pieniędzy!"
    zmlab2.language["ExtinguisherFail"] = "Ten obiekt się nie pali!"
    zmlab2.language["Start"] = "Start"
    zmlab2.language["Drop"] = "Wyrzuć"
    zmlab2.language["Move Liquid"] = "Przenieś ciecz"
    zmlab2.language["Frezzer_NeedTray"] = "Nie znaleziono tacy z niezamrożoną metą!"
    zmlab2.language["ERROR"] = "ERROR"
    zmlab2.language["SPACE"] = "Naciśnij SPACE"
    zmlab2.language["NPC_InteractionFail01"] = "Nie robię interesów z nieznajomymi! [Zła Praca]"
    zmlab2.language["NPC_InteractionFail02"] = "Nie masz żadnej mety!"
    zmlab2.language["NPC_InteractionFail03"] = "Nie mam wolnego punktu odbioru, wróć później."
    zmlab2.language["PoliceWanted"] = "Sprzedano Metę"
    zmlab2.language["MissingCrate"] = "Brakuje skrzynki"
    zmlab2.language["Storage"] = "MAGAZYN"
    zmlab2.language["ItemLimit"] = "Osiągnąłeś limit: $ItemName!"
    zmlab2.language["TentFoldInfo01"] = "Jesteś pewnien, że chcesz usunąć ten namiot?"
    zmlab2.language["TentFoldInfo02"] = "Wyposażenie w środku również zostanie usunięte!"
    zmlab2.language["TentFoldAction"] = "ZAGIĘCIE"
    zmlab2.language["TentType_None"] = "NONE"
    zmlab2.language["TentAction_Build"] = "BUDUJ"
    zmlab2.language["TentBuild_Info"] = "Proszę wyczyścić teren!"
    zmlab2.language["TentBuild_Abort"] = "Coś jest na przeszkodzie!"
    zmlab2.language["Enabled"] = "Aktywowane"
    zmlab2.language["Disabled"] = "Dezaktywowane"
    zmlab2.language["MethTypeRestricted"] = "Nie możesz robić tego typu mety!"
    zmlab2.language["SelectMethType"] = "Wybierz Typ Mety"
    zmlab2.language["SelectTentType"] = "Wybierz Rodzaj Namiotu"
    zmlab2.language["LightColor"] = "Kolor Świateł"
    zmlab2.language["Cancel"] = "Anuluj"
    zmlab2.language["Deconstruct"] = "Zburz"
    zmlab2.language["Construct"] = "Buduj"
    zmlab2.language["Choosepostion"] = "Wybierz nową pozycję"
    zmlab2.language["ChooseMachine"] = "Wybierz maszynę"
    zmlab2.language["Extinguish"] = "Ugaś"
    zmlab2.language["PumpTo"] = "Pompuj do"
    zmlab2.language["ConstructionCompleted"] = "Budowa zakończona!"
    zmlab2.language["Duration"] = "Czas trwania"
    zmlab2.language["Amount"] = "Wydajność"
    zmlab2.language["Difficulty"] = "Poziom trudności"
    zmlab2.language["Money"] = "Pieniądze"
    zmlab2.language["Difficulty_Easy"] = "Łatwy"
    zmlab2.language["Difficulty_Medium"] = "Średni"
    zmlab2.language["Difficulty_Hard"] = "Trudny"
    zmlab2.language["Difficulty_Expert"] = "Ekspert"
    zmlab2.language["Connected"] = "Połączono!"
    zmlab2.language["Missed"] = "Nie trafiono!"

    // Tent Config
    // Note: "Vamonos Pest" and "Crystale Castle" are the names of those tents so you dont need to translate them if you dont want
    zmlab2.language["tent01_title"] = "Namiot Vamonos Pest - Mały"
    zmlab2.language["tent01_desc"] = "Ten mały namiot ma miejsce na 6 urządzeń."
    zmlab2.language["tent02_title"] = "Namiot Vamonos Pest - Średni"
    zmlab2.language["tent02_desc"] = "Ten średni namiot ma miejsce na 9 urządzeń."
    zmlab2.language["tent03_title"] = "Namiot Vamonos Pest - Wielki"
    zmlab2.language["tent03_desc"] = "Ten wielki namiot ma miejsce na 16 urządzeń."
    zmlab2.language["tent04_title"] = "Namiot Crystale Castle"
    zmlab2.language["tent04_desc"] = "Ten namiot cyrkowy ma miejsce na 24 urządzenia."

    // Equipment Config
    zmlab2.language["ventilation_title"] = "Wentylacja"
    zmlab2.language["ventilation_desc"] = "Oczyszcza okolicę z zanieczyszczeń."
    zmlab2.language["storage_title"] = "Przechowywanie"
    zmlab2.language["storage_desc"] = "Zapewnia środki chemiczne i sprzęt."
    zmlab2.language["furnace_title"] = "Piec do toru"
    zmlab2.language["furnace_desc"] = "Używany do podgrzania kwasu."
    zmlab2.language["mixer_title"] = "Mikser"
    zmlab2.language["mixer_desc"] = "Używany jako główne naczynie reakcyjne do łączenia związków."
    zmlab2.language["filter_title"] = "Filtr"
    zmlab2.language["filter_desc"] = "Służy do uszlachetniania gotowej mieszanki w celu podniesienia jej jakości."
    zmlab2.language["filler_title"] = "Napełniacz"
    zmlab2.language["filler_desc"] = "Służy do napełniania gotowej mieszanki na tacach zamrażarki."
    zmlab2.language["frezzer_title"] = "Zamrażarka"
    zmlab2.language["frezzer_desc"] = "Służy do powstrzymywania dalszej reakcji końcowego roztworu metamfetaminy."
    zmlab2.language["packingtable_title"] = "Stół do pakowania"
    zmlab2.language["packingtable_desc"] = "Zapewnia szybki sposób na kruszenie / spakowanie mety. Może pomieścić do 12 tac do zamrażarki. Można ulepszyć za pomocą automatycznego łamacza lodu."

    // Storage Config
    zmlab2.language["acid_title"] = "Kwas fluorowodorowy"
    zmlab2.language["acid_desc"] = "Katalizator zwiększający szybkość reakcji."
    zmlab2.language["methylamine_title"] = "Metyloamina"
    zmlab2.language["methylamine_desc"] = "Metyloamina (CH3NH2) jest związkiem organicznym i jednym z głównych składników do produkcji metamfetaminy."
    zmlab2.language["aluminum_title"] = "Aluminum"
    zmlab2.language["aluminum_desc"] = "Amalgamat glinu jest stosowany jako odczynnik chemiczny do redukcji związków minimalnych."
    zmlab2.language["lox_title"] = "Ciekły tlen"
    zmlab2.language["lox_desc"] = "Ciekły tlen jest używany w zamrażarce, aby zatrzymać dalszą reakcję końcowego roztworu metamfetaminy."
    zmlab2.language["crate_title"] = "Skrzynia Transportowa"
    zmlab2.language["crate_desc"] = "Używany do transportu większej ilości mety."
    zmlab2.language["palette_title"] = "Paleta"
    zmlab2.language["palette_desc"] = "Używana do transportu ogromnej ilości mety."
    zmlab2.language["crusher_title"] = "Automatyczny Łamacz Lodu"
    zmlab2.language["crusher_desc"] = "Automatycznie łamie i pakuje metę po położeniu jej na stole do pakowania."

    // Meth Config
    // Note: Hard to say what about the meth should be translated and what not. Decide for yourself whats important here.
    zmlab2.language["meth_title"] = "Meth"
    zmlab2.language["meth_desc"] = "Normalna uliczna meta."
    zmlab2.language["bluemeth_title"] = "Crystal Blue"
    zmlab2.language["bluemeth_desc"] = "Oryginalna formuła Heisenberga."
    zmlab2.language["kalaxi_title"] = "Kalaxian Crystal"
    zmlab2.language["kalaxi_desc"] = "Kryształy Kalaxian są bardzo podobne do wielu narkotyków, ponieważ zapewniają dobre odczucia."
    zmlab2.language["glitter_title"] = "Glitter"
    zmlab2.language["glitter_desc"] = "Glitter to silnie psychodeliczny narkotyk, który pojawił się niedawno na ulicach Night City. To naprawdę mocna rzecz, nawet dla nasyconych dopalaczami mieszkańców Night City."
    zmlab2.language["kronole_title"] = "Kronole"
    zmlab2.language["kronole_desc"] = "Kronole to uliczny narkotyk sprzedawany na czarnym rynku pokładu Snowpiercera. Lek ma zdolność blokowania receptorów bólowych. Kronole jest tak silny, że blokuje wszystkie uczucia, nie tylko ból."
    zmlab2.language["melange_title"] = "Melange"
    zmlab2.language["melange_desc"] = "Melange (przyprawa) to narkotyk, który może przedłużyć życie, zwiększyć witalność i świadomość oraz odblokować przewidywanie u niektórych ludzi."
    zmlab2.language["mdma_title"] = "MDMA"
    zmlab2.language["mdma_desc"] = "MDMA został po raz pierwszy opracowany w 1912 roku przez firmę Merck. Był używany jako środek wspomagający psychoterapię na początku lat 70. XX wieku i stał się popularny jako uliczny narkotyk w latach 80."

    // Update 1.0.5
    zmlab2.language["tent05_title"] = "Namiot okrągły"
    zmlab2.language["tent05_desc"] = "Ten namiot ma miejsce na 8 urządzeń."

	-- Update 1.3.2
    zmlab2.language["Won"] = "Won"
	zmlab2.language["Lost"] = "Lost"
    zmlab2.language["Remember"] = "Remember!"
	zmlab2.language["Repeat"] = "Repeat!"
end
]=])

