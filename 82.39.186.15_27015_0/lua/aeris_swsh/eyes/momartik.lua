-- oink.industries
-- lua source: lua/aeris_swsh/eyes/momartik.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/momartik.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle"] = "ba10_waitB01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_land01"] = {
			frames = 21,
			["leye"] = {2, 3, 0, 18},
			["reye"] = {2, 3, 0, 18}
		},
		["ba02_roar01"] = {
			frames = 161,
			["leye"] = {0, 8, 2, 28, 1, 2, 3, 82, 2, 10, 1, 2, 0, 29},
			["reye"] = {0, 8, 2, 28, 1, 2, 3, 82, 2, 10, 1, 2, 0, 29}
		},
		["ba10_waitB01"] = {
			frames = 64,
			["leye"] = {0, 2, 4, 33, 1, 1, 0, 28},
			["reye"] = {0, 2, 4, 33, 1, 1, 0, 28}
		},
		["ba20_buturi01"] = {
			frames = 71,
			["leye"] = {0, 3, 3, 41, 2, 6, 0, 21},
			["reye"] = {0, 3, 3, 41, 2, 6, 0, 21}
		},
		["ba21_tokusyu01"] = {
			frames = 71,
			["leye"] = {0, 4, 2, 11, 3, 35, 2, 6, 0, 15},
			["reye"] = {0, 4, 2, 11, 3, 35, 2, 6, 0, 15}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {5, 17, 1, 1, 0, 3},
			["reye"] = {5, 17, 1, 1, 0, 3}
		},
		["ba41_down01"] = {
			frames = 51,
			["leye"] = {0, 2, 6, 22, 5, 27},
			["reye"] = {0, 2, 6, 22, 5, 27}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 5, 10, 3, 10, 4, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 5, 10, 3, 10, 4, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 61,
			["leye"] = {0, 2, 6, 32, 2, 8, 0, 19},
			["reye"] = {0, 2, 6, 32, 2, 8, 0, 19}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["leye"] = {0, 4, 4, 36, 1, 1, 0, 10},
			["reye"] = {0, 4, 4, 36, 1, 1, 0, 10}
		},
		["kw50_eatC01"] = {
			frames = 23,
			["leye"] = {0, 9, 2, 5, 0, 9},
			["reye"] = {0, 9, 2, 5, 0, 9}
		}
	}
}

