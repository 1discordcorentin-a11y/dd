-- oink.industries
-- lua source: lua/aeris_swsh/eyes/pm0130_01.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/pm0130_01.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 173,
			["leye"] = {0, 29, 3, 104, 2, 6, 1, 2, 0, 32},
			["reye"] = {0, 29, 3, 104, 2, 6, 1, 2, 0, 32}
		},
		["ba20_buturi01"] = {
			frames = 61,
			["leye"] = {0, 37, 2, 3, 0, 21},
			["reye"] = {0, 37, 2, 3, 0, 21}
		},
		["ba21_tokusyu01"] = {
			frames = 71,
			["leye"] = {0, 50, 2, 4, 0, 17},
			["reye"] = {0, 50, 2, 4, 0, 17}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {4, 16, 1, 1, 0, 4},
			["reye"] = {4, 16, 1, 1, 0, 4}
		},
		["ba41_down01"] = {
			frames = 46,
			["leye"] = {0, 2, 4, 44},
			["reye"] = {0, 2, 4, 44}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw20_drowseA01"] = {
			frames = 31,
			["leye"] = {0, 10, 1, 8, 2, 13},
			["reye"] = {0, 10, 1, 8, 2, 13}
		},
		["kw20_drowseB01"] = {
			frames = 61,
			["leye"] = {2, 61},
			["reye"] = {2, 61}
		},
		["kw20_drowseC01"] = {
			frames = 71,
			["leye"] = {2, 3, 0, 11, 4, 36, 1, 1, 0, 20},
			["reye"] = {2, 3, 0, 11, 4, 36, 1, 1, 0, 20}
		},
		["kw30_hate01"] = {
			frames = 61,
			["leye"] = {0, 46, 2, 3, 0, 12},
			["reye"] = {0, 46, 2, 3, 0, 12}
		}
	}
}

