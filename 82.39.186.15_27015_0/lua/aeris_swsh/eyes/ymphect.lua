-- oink.industries
-- lua source: lua/aeris_swsh/eyes/ymphect.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/ymphect.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landA01"] = {
			frames = 16,
			["leye"] = {2, 7, 0, 9},
			["reye"] = {2, 7, 0, 9}
		},
		["ba01_landC01"] = {
			frames = 21,
			["leye"] = {0, 11, 2, 3, 0, 7},
			["reye"] = {0, 11, 2, 3, 0, 7}
		},
		["ba02_roar01"] = {
			frames = 175,
			["leye"] = {0, 21, 3, 89, 2, 4, 1, 2, 0, 59},
			["reye"] = {0, 21, 3, 89, 2, 4, 1, 2, 0, 59}
		},
		["ba21_tokusyu01"] = {
			frames = 76,
			["leye"] = {0, 5, 3, 50, 2, 3, 0, 18},
			["reye"] = {0, 5, 3, 50, 2, 3, 0, 18}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {4, 7, 1, 1, 0, 13},
			["reye"] = {4, 7, 1, 1, 0, 13}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 51,
			["leye"] = {0, 6, 3, 38, 2, 3, 0, 4},
			["reye"] = {0, 6, 3, 38, 2, 3, 0, 4}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["leye"] = {0, 8, 5, 10, 1, 1, 0, 32},
			["reye"] = {0, 8, 5, 10, 1, 1, 0, 32}
		},
		["kw50_eatC01"] = {
			frames = 21,
			["leye"] = {0, 11, 2, 3, 0, 7},
			["reye"] = {0, 11, 2, 3, 0, 7}
		}
	}
}

