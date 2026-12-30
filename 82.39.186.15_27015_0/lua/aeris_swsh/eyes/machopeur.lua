-- oink.industries
-- lua source: lua/aeris_swsh/eyes/machopeur.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/machopeur.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landC01"] = {
			frames = 21,
			["leye"] = {0, 5, 3, 4, 1, 2, 0, 10},
			["reye"] = {0, 5, 3, 4, 1, 2, 0, 10}
		},
		["ba02_roar01"] = {
			frames = 151,
			["leye"] = {0, 36, 4, 74, 1, 2, 2, 4, 1, 2, 0, 33},
			["reye"] = {0, 36, 4, 74, 1, 2, 2, 4, 1, 2, 0, 33}
		},
		["ba20_buturi01"] = {
			frames = 46,
			["leye"] = {0, 7, 4, 29, 0, 1, 2, 3, 0, 6},
			["reye"] = {0, 7, 4, 29, 0, 1, 2, 3, 0, 6}
		},
		["ba21_tokusyu01"] = {
			frames = 66,
			["leye"] = {0, 18, 4, 27, 0, 1, 2, 3, 0, 17},
			["reye"] = {0, 18, 4, 27, 0, 1, 2, 3, 0, 17}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {3, 7, 1, 1, 4, 6, 0, 7},
			["reye"] = {3, 7, 1, 1, 4, 6, 0, 7}
		},
		["ba41_down01"] = {
			frames = 51,
			["leye"] = {0, 7, 1, 2, 3, 42},
			["reye"] = {0, 7, 1, 2, 3, 42}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 3, 10, 4, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 3, 10, 4, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 59,
			["leye"] = {0, 4, 4, 40, 0, 1, 2, 3, 0, 11},
			["reye"] = {0, 4, 4, 40, 0, 1, 2, 3, 0, 11}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["leye"] = {0, 6, 2, 6, 5, 24, 1, 1, 0, 14},
			["reye"] = {0, 6, 2, 6, 5, 24, 1, 1, 0, 14}
		}
	}
}

