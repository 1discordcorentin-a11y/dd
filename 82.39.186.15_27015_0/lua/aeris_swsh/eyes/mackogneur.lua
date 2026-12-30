-- oink.industries
-- lua source: lua/aeris_swsh/eyes/mackogneur.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/mackogneur.mdl",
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
			["leye"] = {2, 8, 0, 8},
			["reye"] = {2, 8, 0, 8}
		},
		["ba02_roar01"] = {
			frames = 151,
			["leye"] = {0, 34, 1, 2, 3, 98, 0, 17},
			["reye"] = {0, 34, 1, 2, 3, 98, 0, 17}
		},
		["ba20_buturi01"] = {
			frames = 51,
			["leye"] = {0, 10, 3, 33, 0, 8},
			["reye"] = {0, 10, 3, 33, 0, 8}
		},
		["ba21_tokusyu01"] = {
			frames = 51,
			["leye"] = {0, 17, 1, 1, 3, 26, 0, 7},
			["reye"] = {0, 17, 1, 1, 3, 26, 0, 7}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {0, 1, 1, 1, 4, 11, 1, 1, 0, 7},
			["reye"] = {0, 1, 1, 1, 4, 11, 1, 1, 0, 7}
		},
		["ba41_down01"] = {
			frames = 51,
			["leye"] = {0, 9, 1, 1, 4, 41},
			["reye"] = {0, 9, 1, 1, 4, 41}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 44,
			["leye"] = {0, 3, 3, 29, 0, 1, 2, 4, 0, 7},
			["reye"] = {0, 3, 3, 29, 0, 1, 2, 4, 0, 7}
		},
		["kw32_happyB01"] = {
			frames = 55,
			["leye"] = {0, 30, 1, 1, 5, 13, 1, 1, 0, 10},
			["reye"] = {0, 30, 1, 1, 5, 13, 1, 1, 0, 10}
		}
	}
}

