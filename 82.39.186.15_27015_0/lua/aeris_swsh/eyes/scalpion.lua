-- oink.industries
-- lua source: lua/aeris_swsh/eyes/scalpion.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/scalpion.mdl",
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
			["leye"] = {0, 3, 2, 3, 0, 15},
			["reye"] = {0, 3, 2, 3, 0, 15}
		},
		["ba02_roar01"] = {
			frames = 141,
			["leye"] = {0, 2, 3, 112, 2, 6, 1, 2, 0, 19},
			["reye"] = {0, 2, 3, 112, 2, 6, 1, 2, 0, 19}
		},
		["ba10_waitB01"] = {
			frames = 47,
			["leye"] = {0, 6, 3, 35, 0, 6},
			["reye"] = {0, 6, 3, 35, 0, 6}
		},
		["ba20_buturi01"] = {
			frames = 47,
			["leye"] = {0, 2, 3, 25, 2, 4, 1, 2, 0, 14},
			["reye"] = {0, 2, 3, 25, 2, 4, 1, 2, 0, 14}
		},
		["ba21_tokusyu01"] = {
			frames = 51,
			["leye"] = {0, 1, 3, 36, 2, 4, 0, 10},
			["reye"] = {0, 1, 3, 36, 2, 4, 0, 10}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {4, 16, 1, 1, 0, 4},
			["reye"] = {4, 16, 1, 1, 0, 4}
		},
		["ba41_down01"] = {
			frames = 46,
			["leye"] = {0, 1, 4, 45},
			["reye"] = {0, 1, 4, 45}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw20_drowseA01"] = {
			frames = 31,
			["leye"] = {0, 12, 2, 19},
			["reye"] = {0, 12, 2, 19}
		},
		["kw20_drowseB01"] = {
			frames = 91,
			["leye"] = {2, 91},
			["reye"] = {2, 91}
		},
		["kw20_drowseC01"] = {
			frames = 56,
			["leye"] = {2, 3, 0, 4, 4, 29, 1, 1, 0, 19},
			["reye"] = {2, 3, 0, 4, 4, 29, 1, 1, 0, 19}
		},
		["kw30_hate01"] = {
			frames = 45,
			["leye"] = {0, 5, 4, 13, 3, 24, 0, 3},
			["reye"] = {0, 5, 4, 13, 3, 24, 0, 3}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["leye"] = {0, 7, 2, 15, 5, 20, 0, 9},
			["reye"] = {0, 7, 2, 15, 5, 20, 0, 9}
		}
	}
}

