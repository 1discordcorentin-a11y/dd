-- oink.industries
-- lua source: lua/aeris_swsh/eyes/escargaume.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/escargaume.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle"] = "ba10_waitB01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landA01"] = {
			frames = 16,
			["leye"] = {0, 6, 2, 2, 1, 1, 0, 7},
			["reye"] = {0, 6, 2, 2, 1, 1, 0, 7}
		},
		["ba01_landC01"] = {
			frames = 21,
			["leye"] = {0, 4, 2, 3, 0, 14},
			["reye"] = {0, 4, 2, 3, 0, 14}
		},
		["ba02_roar01"] = {
			frames = 141,
			["leye"] = {0, 20, 3, 93, 2, 8, 1, 4, 0, 16},
			["reye"] = {0, 20, 3, 93, 2, 8, 1, 4, 0, 16}
		},
		["ba10_waitB01"] = {
			frames = 41,
			["leye"] = {0, 23, 2, 3, 0, 15},
			["reye"] = {0, 23, 2, 3, 0, 15}
		},
		["ba20_buturi01"] = {
			frames = 51,
			["leye"] = {0, 2, 2, 3, 3, 35, 2, 4, 0, 7},
			["reye"] = {0, 2, 2, 3, 3, 35, 2, 4, 0, 7}
		},
		["ba21_tokusyu01"] = {
			frames = 51,
			["leye"] = {0, 20, 3, 25, 2, 3, 0, 3},
			["reye"] = {0, 20, 3, 25, 2, 3, 0, 3}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {0, 2, 4, 15, 1, 2, 0, 2},
			["reye"] = {0, 2, 4, 15, 1, 2, 0, 2}
		},
		["ba41_down01"] = {
			frames = 51,
			["leye"] = {0, 2, 1, 2, 4, 47},
			["reye"] = {0, 2, 1, 2, 4, 47}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 61,
			["leye"] = {0, 1, 2, 2, 3, 46, 0, 12},
			["reye"] = {0, 1, 2, 2, 3, 46, 0, 12}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["leye"] = {0, 8, 5, 36, 1, 1, 0, 6},
			["reye"] = {0, 8, 5, 36, 1, 1, 0, 6}
		},
		["kw50_eatC01"] = {
			frames = 21,
			["leye"] = {0, 5, 2, 3, 0, 13},
			["reye"] = {0, 5, 2, 3, 0, 13}
		}
	}
}

