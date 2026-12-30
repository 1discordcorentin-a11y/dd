-- oink.industries
-- lua source: lua/aeris_swsh/eyes/spectrum.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/spectrum.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_land01"] = {
			frames = 21,
			["leye"] = {2, 6, 0, 15},
			["reye"] = {2, 6, 0, 15}
		},
		["ba02_roar01"] = {
			frames = 141,
			["leye"] = {0, 8, 3, 32, 0, 66, 2, 8, 1, 2, 0, 25},
			["reye"] = {0, 8, 3, 32, 0, 66, 2, 8, 1, 2, 0, 25}
		},
		["ba21_tokusyu01"] = {
			frames = 71,
			["leye"] = {0, 3, 3, 17, 0, 51},
			["reye"] = {0, 3, 3, 17, 0, 51}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {4, 8, 1, 1, 0, 12},
			["reye"] = {4, 8, 1, 1, 0, 12}
		},
		["ba41_down01"] = {
			frames = 51,
			["leye"] = {0, 42, 2, 9},
			["reye"] = {0, 42, 2, 9}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw20_drowseA01"] = {
			frames = 31,
			["leye"] = {0, 25, 2, 6},
			["reye"] = {0, 25, 2, 6}
		},
		["kw20_drowseB01"] = {
			frames = 61,
			["leye"] = {2, 61},
			["reye"] = {2, 61}
		},
		["kw20_drowseC01"] = {
			frames = 61,
			["leye"] = {2, 7, 1, 19, 0, 35},
			["reye"] = {2, 7, 1, 19, 0, 35}
		},
		["kw30_hate01"] = {
			frames = 61,
			["leye"] = {0, 36, 2, 4, 1, 2, 0, 19},
			["reye"] = {0, 36, 2, 4, 1, 2, 0, 19}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["leye"] = {0, 3, 5, 42, 0, 6},
			["reye"] = {0, 3, 5, 42, 0, 6}
		},
		["kw50_eatC01"] = {
			frames = 21,
			["leye"] = {0, 9, 1, 1, 5, 3, 1, 1, 0, 7},
			["reye"] = {0, 9, 1, 1, 5, 3, 1, 1, 0, 7}
		}
	}
}

