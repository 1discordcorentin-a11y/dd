-- oink.industries
-- lua source: lua/aeris_swsh/eyes/rhinocorne.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/rhinocorne.mdl",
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
			["leye"] = {2, 7, 0, 9},
			["reye"] = {2, 7, 0, 9}
		},
		["ba02_roar01"] = {
			frames = 161,
			["leye"] = {0, 19, 1, 2, 2, 7, 1, 2, 0, 10, 1, 2, 3, 95, 1, 2, 2, 4, 1, 2, 0, 16},
			["reye"] = {0, 19, 1, 2, 2, 7, 1, 2, 0, 10, 1, 2, 3, 95, 1, 2, 2, 4, 1, 2, 0, 16}
		},
		["ba20_buturi01"] = {
			frames = 54,
			["leye"] = {0, 38, 2, 3, 0, 13},
			["reye"] = {0, 38, 2, 3, 0, 13}
		},
		["ba21_tokusyu01"] = {
			frames = 81,
			["leye"] = {0, 6, 2, 3, 0, 72},
			["reye"] = {0, 6, 2, 3, 0, 72}
		},
		["ba30_damageS01"] = {
			frames = 31,
			["leye"] = {4, 19, 1, 1, 0, 11},
			["reye"] = {4, 19, 1, 1, 0, 11}
		},
		["ba41_down01"] = {
			frames = 46,
			["leye"] = {0, 1, 1, 1, 4, 44},
			["reye"] = {0, 1, 1, 1, 4, 44}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 61,
			["leye"] = {0, 52, 2, 3, 0, 6},
			["reye"] = {0, 52, 2, 3, 0, 6}
		},
		["kw32_happyB01"] = {
			frames = 61,
			["leye"] = {0, 24, 2, 3, 0, 34},
			["reye"] = {0, 24, 2, 3, 0, 34}
		},
		["kw50_eatC01"] = {
			frames = 21,
			["leye"] = {0, 15, 2, 3, 0, 3},
			["reye"] = {0, 15, 2, 3, 0, 3}
		}
	}
}

