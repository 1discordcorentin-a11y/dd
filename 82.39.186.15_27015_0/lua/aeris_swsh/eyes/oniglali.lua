-- oink.industries
-- lua source: lua/aeris_swsh/eyes/oniglali.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/oniglali.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 151,
			["leye"] = {0, 14, 1, 4, 2, 4, 0, 129},
			["reye"] = {0, 14, 1, 4, 2, 4, 0, 129}
		},
		["ba21_tokusyu01"] = {
			frames = 66,
			["leye"] = {0, 7, 1, 2, 0, 57},
			["reye"] = {0, 7, 1, 2, 0, 57}
		},
		["ba30_damageS01"] = {
			frames = 31,
			["leye"] = {3, 17, 1, 1, 0, 13},
			["reye"] = {3, 17, 1, 1, 0, 13}
		},
		["ba41_down01"] = {
			frames = 51,
			["leye"] = {0, 3, 1, 2, 3, 46},
			["reye"] = {0, 3, 1, 2, 3, 46}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 3, 10, 4, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 3, 10, 4, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 61,
			["leye"] = {0, 1, 3, 7, 0, 53},
			["reye"] = {0, 1, 3, 7, 0, 53}
		},
		["kw32_happyB01"] = {
			frames = 56,
			["leye"] = {0, 1, 5, 8, 2, 3, 0, 44},
			["reye"] = {0, 1, 5, 8, 2, 3, 0, 44}
		},
		["kw50_eatC01"] = {
			frames = 21,
			["leye"] = {0, 2, 2, 3, 0, 16},
			["reye"] = {0, 2, 2, 3, 0, 16}
		}
	}
}

