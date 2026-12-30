-- oink.industries
-- lua source: lua/aeris_swsh/eyes/miasmax.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/miasmax.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 181,
			["leye"] = {0, 22, 3, 23, 4, 65, 0, 71},
			["reye"] = {0, 22, 3, 23, 4, 65, 0, 71}
		},
		["ba20_buturi01"] = {
			frames = 71,
			["leye"] = {0, 5, 4, 39, 0, 27},
			["reye"] = {0, 5, 4, 39, 0, 27}
		},
		["ba21_tokusyu01"] = {
			frames = 61,
			["leye"] = {0, 18, 4, 25, 0, 18},
			["reye"] = {0, 18, 4, 25, 0, 18}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {3, 14, 1, 1, 0, 6},
			["reye"] = {3, 14, 1, 1, 0, 6}
		},
		["ba41_down01"] = {
			frames = 51,
			["leye"] = {0, 4, 1, 1, 3, 46},
			["reye"] = {0, 4, 1, 1, 3, 46}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 3, 10, 4, 10, 5, 10, 6, 21},
			["reye"] = {0, 10, 1, 10, 2, 10, 3, 10, 4, 10, 5, 10, 6, 21}
		},
		["kw30_hate01"] = {
			frames = 61,
			["leye"] = {0, 4, 1, 1, 4, 50, 1, 1, 0, 5},
			["reye"] = {0, 4, 1, 1, 4, 50, 1, 1, 0, 5}
		},
		["kw32_happyB01"] = {
			frames = 61,
			["leye"] = {0, 18, 1, 1, 2, 1, 5, 28, 2, 1, 1, 1, 0, 11},
			["reye"] = {0, 18, 1, 1, 2, 1, 5, 28, 2, 1, 1, 1, 0, 11}
		}
	}
}

