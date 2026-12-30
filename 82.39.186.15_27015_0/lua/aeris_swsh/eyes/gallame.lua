-- oink.industries
-- lua source: lua/aeris_swsh/eyes/gallame.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/gallame.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 181,
			["leye"] = {0, 10, 2, 26, 3, 100, 2, 6, 1, 2, 0, 37},
			["reye"] = {0, 10, 2, 26, 3, 100, 2, 6, 1, 2, 0, 37}
		},
		["ba21_tokusyu01"] = {
			frames = 62,
			["leye"] = {0, 5, 2, 13, 3, 21, 2, 4, 0, 19},
			["reye"] = {0, 5, 2, 13, 3, 21, 2, 4, 0, 19}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {4, 15, 1, 1, 0, 5},
			["reye"] = {4, 15, 1, 1, 0, 5}
		},
		["ba41_down01"] = {
			frames = 51,
			["leye"] = {0, 6, 4, 45},
			["reye"] = {0, 6, 4, 45}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw20_drowseA01"] = {
			frames = 31,
			["leye"] = {0, 20, 2, 11},
			["reye"] = {0, 20, 2, 11}
		},
		["kw20_drowseB01"] = {
			frames = 71,
			["leye"] = {2, 71},
			["reye"] = {2, 71}
		},
		["kw20_drowseC01"] = {
			frames = 56,
			["leye"] = {2, 3, 0, 27, 2, 5, 0, 21},
			["reye"] = {2, 3, 0, 27, 2, 5, 0, 21}
		},
		["kw30_hate01"] = {
			frames = 55,
			["leye"] = {0, 3, 2, 9, 3, 27, 2, 3, 0, 13},
			["reye"] = {0, 3, 2, 9, 3, 27, 2, 3, 0, 13}
		},
		["kw32_happyB01"] = {
			frames = 61,
			["leye"] = {0, 17, 2, 25, 0, 19},
			["reye"] = {0, 17, 2, 25, 0, 19}
		}
	}
}

