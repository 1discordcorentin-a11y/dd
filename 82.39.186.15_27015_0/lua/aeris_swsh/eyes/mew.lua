-- oink.industries
-- lua source: lua/aeris_swsh/eyes/mew.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/mew.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle"] = "ba10_waitB01",
		["battle_idle2"] = "kw32_happyA01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_land01"] = {
			frames = 21,
			["leye"] = {2, 4, 0, 17},
			["reye"] = {2, 4, 0, 17}
		},
		["ba02_roar01"] = {
			frames = 161,
			["leye"] = {0, 26, 2, 4, 1, 2, 3, 93, 1, 2, 2, 6, 1, 2, 0, 26},
			["reye"] = {0, 26, 2, 4, 1, 2, 3, 93, 1, 2, 2, 6, 1, 2, 0, 26}
		},
		["ba10_waitB01"] = {
			frames = 61,
			["leye"] = {0, 41, 2, 3, 0, 17},
			["reye"] = {0, 41, 2, 3, 0, 17}
		},
		["ba20_buturi01"] = {
			frames = 81,
			["leye"] = {0, 56, 2, 3, 0, 22},
			["reye"] = {0, 56, 2, 3, 0, 22}
		},
		["ba21_tokusyu01"] = {
			frames = 81,
			["leye"] = {0, 67, 2, 4, 0, 10},
			["reye"] = {0, 67, 2, 4, 0, 10}
		},
		["ba21_tokusyu02"] = {
			frames = 85,
			["leye"] = {0, 18, 1, 1, 4, 50, 2, 3, 0, 13},
			["reye"] = {0, 18, 1, 1, 4, 50, 2, 3, 0, 13}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {4, 18, 1, 1, 0, 2},
			["reye"] = {4, 18, 1, 1, 0, 2}
		},
		["ba41_down01"] = {
			frames = 51,
			["leye"] = {0, 5, 4, 46},
			["reye"] = {0, 5, 4, 46}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw20_drowseA01"] = {
			frames = 31,
			["leye"] = {0, 13, 1, 2, 2, 16},
			["reye"] = {0, 13, 1, 2, 2, 16}
		},
		["kw20_drowseB01"] = {
			frames = 141,
			["leye"] = {2, 141},
			["reye"] = {2, 141}
		},
		["kw20_drowseC01"] = {
			frames = 71,
			["leye"] = {2, 7, 0, 6, 2, 36, 0, 22},
			["reye"] = {2, 7, 0, 6, 2, 36, 0, 22}
		},
		["kw21_sleepA01"] = {
			frames = 91,
			["leye"] = {2, 91},
			["reye"] = {2, 91}
		},
		["kw21_sleepB01"] = {
			frames = 98,
			["leye"] = {2, 7, 0, 1, 2, 3, 0, 10, 2, 5, 0, 2, 2, 3, 0, 3, 2, 3, 0, 26, 2, 3, 0, 32},
			["reye"] = {2, 7, 0, 1, 2, 3, 0, 10, 2, 5, 0, 2, 2, 3, 0, 3, 2, 3, 0, 26, 2, 3, 0, 32}
		},
		["kw30_hate01"] = {
			frames = 49,
			["leye"] = {0, 7, 4, 1, 1, 1, 6, 26, 0, 1, 2, 3, 0, 10},
			["reye"] = {0, 7, 4, 1, 1, 1, 6, 26, 0, 1, 2, 3, 0, 10}
		},
		["kw32_happyA01"] = {
			frames = 31,
			["leye"] = {0, 12, 5, 16, 1, 1, 0, 2},
			["reye"] = {0, 12, 5, 16, 1, 1, 0, 2}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["leye"] = {0, 7, 5, 38, 1, 1, 0, 5},
			["reye"] = {0, 7, 5, 38, 1, 1, 0, 5}
		},
		["kw32_happyC01"] = {
			frames = 85,
			["leye"] = {0, 6, 2, 2, 5, 68, 1, 1, 0, 8},
			["reye"] = {0, 6, 2, 2, 5, 68, 1, 1, 0, 8}
		},
		["kw33_moveA01"] = {
			frames = 67,
			["leye"] = {0, 27, 2, 3, 0, 37},
			["reye"] = {0, 27, 2, 3, 0, 37}
		},
		["kw33_moveC01"] = {
			frames = 66,
			["leye"] = {0, 23, 5, 31, 1, 1, 0, 11},
			["reye"] = {0, 23, 5, 31, 1, 1, 0, 11}
		},
		["kw34_lonely01"] = {
			frames = 136,
			["leye"] = {6, 54, 2, 3, 0, 9, 2, 3, 0, 36, 5, 11, 0, 1, 2, 3, 0, 16},
			["reye"] = {6, 54, 2, 3, 0, 9, 2, 3, 0, 36, 5, 11, 0, 1, 2, 3, 0, 16}
		},
		["kw36_mad01"] = {
			frames = 61,
			["leye"] = {0, 3, 2, 1, 3, 43, 2, 3, 0, 11},
			["reye"] = {0, 3, 2, 1, 3, 43, 2, 3, 0, 11}
		},
		["kw50_eatC01"] = {
			frames = 21,
			["leye"] = {0, 11, 2, 3, 0, 7},
			["reye"] = {0, 11, 2, 3, 0, 7}
		}
	}
}

