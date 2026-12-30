-- oink.industries
-- lua source: lua/aeris_swsh/eyes/fermite.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/fermite.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle"] = "ba10_waitB01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 125,
			["leye"] = {0, 26, 1, 2, 2, 10, 3, 50, 2, 4, 1, 4, 0, 29},
			["reye"] = {0, 26, 1, 2, 2, 10, 3, 50, 2, 4, 1, 4, 0, 29}
		},
		["ba10_waitB01"] = {
			frames = 61,
			["leye"] = {0, 1, 2, 3, 0, 20, 2, 3, 0, 34},
			["reye"] = {0, 1, 2, 3, 0, 20, 2, 3, 0, 34}
		},
		["ba20_buturi01"] = {
			frames = 61,
			["leye"] = {0, 2, 2, 2, 3, 37, 2, 2, 1, 2, 0, 16},
			["reye"] = {0, 2, 2, 2, 3, 37, 2, 2, 1, 2, 0, 16}
		},
		["ba21_tokusyu01"] = {
			frames = 51,
			["leye"] = {0, 14, 2, 5, 3, 25, 2, 2, 1, 2, 0, 3},
			["reye"] = {0, 14, 2, 5, 3, 25, 2, 2, 1, 2, 0, 3}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {0, 3, 4, 8, 1, 2, 0, 8},
			["reye"] = {0, 3, 4, 8, 1, 2, 0, 8}
		},
		["ba41_down01"] = {
			frames = 51,
			["leye"] = {0, 23, 1, 1, 4, 27},
			["reye"] = {0, 23, 1, 1, 4, 27}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 61,
			["leye"] = {0, 4, 6, 40, 2, 3, 0, 14},
			["reye"] = {0, 4, 6, 40, 2, 3, 0, 14}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["leye"] = {0, 23, 1, 2, 5, 18, 1, 2, 0, 6},
			["reye"] = {0, 23, 1, 2, 5, 18, 1, 2, 0, 6}
		}
	}
}

