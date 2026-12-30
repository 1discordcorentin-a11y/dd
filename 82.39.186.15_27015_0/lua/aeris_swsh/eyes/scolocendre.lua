-- oink.industries
-- lua source: lua/aeris_swsh/eyes/scolocendre.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/scolocendre.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 161,
			["leye"] = {0, 32, 2, 4, 1, 2, 0, 123},
			["reye"] = {0, 32, 2, 4, 1, 2, 0, 123}
		},
		["ba20_buturi01"] = {
			frames = 171,
			["leye"] = {0, 64, 3, 45, 0, 62},
			["reye"] = {0, 64, 3, 45, 0, 62}
		},
		["ba21_tokusyu01"] = {
			frames = 161,
			["leye"] = {0, 38, 4, 102, 2, 4, 1, 2, 0, 15},
			["reye"] = {0, 38, 4, 102, 2, 4, 1, 2, 0, 15}
		},
		["ba30_damageS01"] = {
			frames = 51,
			["leye"] = {3, 44, 0, 7},
			["reye"] = {3, 44, 0, 7}
		},
		["ba41_down01"] = {
			frames = 103,
			["leye"] = {0, 6, 3, 66, 2, 31},
			["reye"] = {0, 6, 3, 66, 2, 31}
		},
		["eye01"] = {
			frames = 161,
			["leye"] = {0, 20, 1, 20, 2, 20, 3, 20, 4, 20, 5, 20, 6, 20, 7, 21},
			["reye"] = {0, 20, 1, 20, 2, 20, 3, 20, 4, 20, 5, 20, 6, 20, 7, 21}
		},
		["kw20_drowseA01"] = {
			frames = 61,
			["leye"] = {0, 28, 2, 33},
			["reye"] = {0, 28, 2, 33}
		},
		["kw20_drowseB01"] = {
			frames = 161,
			["leye"] = {2, 161},
			["reye"] = {2, 161}
		},
		["kw20_drowseC01"] = {
			frames = 131,
			["leye"] = {2, 10, 1, 2, 0, 88, 3, 24, 1, 2, 0, 5},
			["reye"] = {2, 10, 1, 2, 0, 88, 3, 24, 1, 2, 0, 5}
		},
		["kw30_hate01"] = {
			frames = 121,
			["leye"] = {0, 17, 4, 83, 2, 7, 1, 2, 0, 12},
			["reye"] = {0, 17, 4, 83, 2, 7, 1, 2, 0, 12}
		},
		["kw32_happyB01"] = {
			frames = 111,
			["leye"] = {0, 20, 5, 66, 0, 25},
			["reye"] = {0, 20, 5, 66, 0, 25}
		}
	}
}

