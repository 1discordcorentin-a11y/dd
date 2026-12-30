-- oink.industries
-- lua source: lua/aeris_swsh/eyes/tortank.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/tortank.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle"] = "ba10_waitB01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landC01"] = {
			frames = 21,
			["leye"] = {0, 2, 3, 15, 0, 4},
			["reye"] = {0, 2, 3, 15, 0, 4}
		},
		["ba02_roar01"] = {
			frames = 153,
			["leye"] = {0, 24, 3, 8, 4, 4, 3, 56, 0, 61},
			["reye"] = {0, 24, 3, 8, 4, 4, 3, 56, 0, 61}
		},
		["ba10_waitB01"] = {
			frames = 41,
			["leye"] = {0, 5, 3, 24, 0, 12},
			["reye"] = {0, 5, 3, 24, 0, 12}
		},
		["ba20_buturi01"] = {
			frames = 65,
			["leye"] = {0, 6, 3, 46, 0, 13},
			["reye"] = {0, 6, 3, 46, 0, 13}
		},
		["ba21_tokusyu01"] = {
			frames = 61,
			["leye"] = {0, 6, 3, 44, 0, 11},
			["reye"] = {0, 6, 3, 44, 0, 11}
		},
		["ba21_tokusyu02"] = {
			frames = 61,
			["leye"] = {0, 12, 3, 4, 4, 2, 3, 28, 0, 15},
			["reye"] = {0, 12, 3, 4, 4, 2, 3, 28, 0, 15}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {4, 10, 0, 11},
			["reye"] = {4, 10, 0, 11}
		},
		["ba41_down01"] = {
			frames = 51,
			["leye"] = {0, 1, 1, 17, 4, 33},
			["reye"] = {0, 1, 1, 17, 4, 33}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw20_drowseA01"] = {
			frames = 31,
			["leye"] = {0, 17, 1, 4, 2, 10},
			["reye"] = {0, 17, 1, 4, 2, 10}
		},
		["kw20_drowseB01"] = {
			frames = 51,
			["leye"] = {2, 51},
			["reye"] = {2, 51}
		},
		["kw20_drowseC01"] = {
			frames = 61,
			["leye"] = {2, 2, 0, 17, 4, 29, 0, 13},
			["reye"] = {2, 2, 0, 17, 4, 29, 0, 13}
		},
		["kw30_hate01"] = {
			frames = 55,
			["leye"] = {0, 2, 4, 3, 3, 38, 0, 12},
			["reye"] = {0, 2, 4, 3, 3, 38, 0, 12}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["leye"] = {0, 7, 5, 8, 0, 36},
			["reye"] = {0, 7, 5, 8, 0, 36}
		}
	}
}

