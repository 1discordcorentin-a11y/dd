-- oink.industries
-- lua source: lua/aeris_swsh/eyes/lancargot.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/lancargot.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 143,
			["leye"] = {0, 2, 3, 18, 0, 1, 2, 19, 3, 82, 0, 1, 2, 3, 0, 17},
			["reye"] = {0, 2, 3, 18, 0, 1, 2, 19, 3, 82, 0, 1, 2, 3, 0, 17}
		},
		["ba20_buturi01"] = {
			frames = 51,
			["leye"] = {0, 1, 3, 36, 2, 3, 0, 11},
			["reye"] = {0, 1, 3, 36, 2, 3, 0, 11}
		},
		["ba21_tokusyu01"] = {
			frames = 51,
			["leye"] = {0, 1, 3, 41, 0, 9},
			["reye"] = {0, 1, 3, 41, 0, 9}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {4, 13, 2, 3, 0, 5},
			["reye"] = {4, 13, 2, 3, 0, 5}
		},
		["ba41_down01"] = {
			frames = 41,
			["leye"] = {0, 1, 4, 40},
			["reye"] = {0, 1, 4, 40}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 51,
			["leye"] = {0, 5, 3, 31, 2, 3, 0, 12},
			["reye"] = {0, 5, 3, 31, 2, 3, 0, 12}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["leye"] = {0, 5, 5, 43, 0, 3},
			["reye"] = {0, 5, 5, 43, 0, 3}
		}
	}
}

