-- oink.industries
-- lua source: lua/aeris_swsh/eyes/opermine.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/opermine.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landA01"] = {
			frames = 16,
			["leye"] = {3, 2, 0, 14},
			["reye"] = {3, 2, 0, 14}
		},
		["ba02_roar01"] = {
			frames = 141,
			["leye"] = {0, 17, 2, 21, 1, 2, 0, 72, 2, 4, 1, 2, 0, 23},
			["reye"] = {0, 14, 2, 21, 1, 2, 0, 72, 2, 4, 1, 2, 0, 26}
		},
		["ba21_tokusyu01"] = {
			frames = 61,
			["leye"] = {0, 46, 2, 3, 0, 12},
			["reye"] = {0, 46, 2, 3, 0, 12}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {0, 2, 4, 11, 2, 3, 0, 5},
			["reye"] = {0, 2, 4, 11, 2, 3, 0, 5}
		},
		["ba41_down01"] = {
			frames = 60,
			["leye"] = {0, 2, 5, 57, 0, 1},
			["reye"] = {0, 2, 5, 57, 0, 1}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 5, 10, 4, 10, 6, 10, 3, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 5, 10, 4, 10, 6, 10, 3, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 51,
			["leye"] = {0, 2, 4, 37, 0, 12},
			["reye"] = {0, 2, 4, 37, 0, 12}
		},
		["kw32_happyB01"] = {
			frames = 56,
			["leye"] = {0, 2, 6, 44, 2, 3, 0, 7},
			["reye"] = {0, 2, 6, 44, 2, 3, 0, 7}
		}
	}
}

