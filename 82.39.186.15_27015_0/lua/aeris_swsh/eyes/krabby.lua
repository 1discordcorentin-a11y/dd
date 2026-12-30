-- oink.industries
-- lua source: lua/aeris_swsh/eyes/krabby.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/krabby.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landA01"] = {
			frames = 16,
			["leye"] = {2, 3, 0, 13},
			["reye"] = {2, 3, 0, 13}
		},
		["ba01_landC01"] = {
			frames = 21,
			["leye"] = {0, 5, 2, 3, 0, 13},
			["reye"] = {0, 5, 2, 3, 0, 13}
		},
		["ba02_roar01"] = {
			frames = 141,
			["leye"] = {0, 10, 3, 102, 2, 4, 1, 2, 0, 23},
			["reye"] = {0, 10, 3, 102, 2, 4, 1, 2, 0, 23}
		},
		["ba21_tokusyu01"] = {
			frames = 71,
			["leye"] = {0, 56, 2, 3, 0, 12},
			["reye"] = {0, 56, 2, 3, 0, 12}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {4, 16, 1, 1, 0, 4},
			["reye"] = {4, 16, 1, 1, 0, 4}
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
			frames = 61,
			["leye"] = {0, 3, 1, 1, 4, 2, 3, 49, 2, 3, 0, 3},
			["reye"] = {0, 3, 1, 1, 4, 2, 3, 49, 2, 3, 0, 3}
		},
		["kw32_happyB01"] = {
			frames = 46,
			["leye"] = {0, 1, 1, 1, 5, 41, 1, 1, 0, 2},
			["reye"] = {0, 1, 1, 1, 5, 41, 1, 1, 0, 2}
		}
	}
}

