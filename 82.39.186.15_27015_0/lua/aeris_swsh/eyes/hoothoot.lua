-- oink.industries
-- lua source: lua/aeris_swsh/eyes/hoothoot.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/hoothoot.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landA01"] = {
			frames = 16,
			["leye"] = {2, 6, 0, 10},
			["reye"] = {2, 6, 0, 10}
		},
		["ba02_roar01"] = {
			frames = 161,
			["leye"] = {0, 34, 2, 13, 3, 78, 0, 1, 2, 4, 0, 31},
			["reye"] = {0, 34, 2, 13, 3, 78, 0, 1, 2, 4, 0, 31}
		},
		["ba20_buturi01"] = {
			frames = 46,
			["leye"] = {0, 3, 1, 1, 2, 1, 3, 31, 2, 1, 1, 1, 0, 8},
			["reye"] = {0, 3, 1, 1, 2, 1, 3, 31, 2, 1, 1, 1, 0, 8}
		},
		["ba21_tokusyu01"] = {
			frames = 61,
			["leye"] = {0, 7, 2, 6, 1, 2, 3, 30, 2, 3, 0, 13},
			["reye"] = {0, 7, 2, 6, 1, 2, 3, 30, 2, 3, 0, 13}
		},
		["ba30_damageS01"] = {
			frames = 36,
			["leye"] = {4, 21, 1, 1, 0, 14},
			["reye"] = {4, 21, 1, 1, 0, 14}
		},
		["ba41_down01"] = {
			frames = 61,
			["leye"] = {0, 8, 1, 1, 4, 41, 2, 11},
			["reye"] = {0, 8, 1, 1, 4, 41, 2, 11}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw20_drowseA01"] = {
			frames = 31,
			["leye"] = {0, 18, 2, 13},
			["reye"] = {0, 18, 2, 13}
		},
		["kw20_drowseB01"] = {
			frames = 61,
			["leye"] = {2, 61},
			["reye"] = {2, 61}
		},
		["kw20_drowseC01"] = {
			frames = 36,
			["leye"] = {2, 9, 0, 27},
			["reye"] = {2, 9, 0, 27}
		},
		["kw30_hate01"] = {
			frames = 56,
			["leye"] = {0, 3, 1, 1, 4, 17, 3, 27, 2, 3, 0, 5},
			["reye"] = {0, 3, 1, 1, 4, 17, 3, 27, 2, 3, 0, 5}
		},
		["kw32_happyB01"] = {
			frames = 56,
			["leye"] = {0, 11, 1, 1, 2, 1, 5, 32, 1, 1, 0, 10},
			["reye"] = {0, 11, 1, 1, 2, 1, 5, 32, 1, 1, 0, 10}
		}
	}
}

