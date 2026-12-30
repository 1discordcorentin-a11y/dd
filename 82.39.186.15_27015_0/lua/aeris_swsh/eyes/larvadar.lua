-- oink.industries
-- lua source: lua/aeris_swsh/eyes/larvadar.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/larvadar.mdl",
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
			["leye"] = {0, 16, 3, 92, 0, 53},
			["reye"] = {0, 16, 3, 92, 0, 53}
		},
		["ba20_buturi01"] = {
			frames = 151,
			["leye"] = {0, 26, 3, 65, 0, 60},
			["reye"] = {0, 26, 3, 65, 0, 60}
		},
		["ba21_tokusyu01"] = {
			frames = 141,
			["leye"] = {0, 16, 3, 65, 0, 60},
			["reye"] = {0, 16, 3, 65, 0, 60}
		},
		["ba30_damageS01"] = {
			frames = 41,
			["leye"] = {0, 1, 4, 29, 0, 11},
			["reye"] = {0, 1, 4, 29, 0, 11}
		},
		["ba41_down01"] = {
			frames = 101,
			["leye"] = {0, 2, 5, 99},
			["reye"] = {0, 2, 5, 99}
		},
		["eye01"] = {
			frames = 161,
			["leye"] = {0, 20, 1, 20, 2, 20, 5, 20, 3, 20, 6, 20, 4, 20, 7, 21},
			["reye"] = {0, 20, 1, 20, 2, 20, 5, 20, 3, 20, 6, 20, 4, 20, 7, 21}
		},
		["kw20_drowseA01"] = {
			frames = 61,
			["leye"] = {0, 30, 2, 31},
			["reye"] = {0, 30, 2, 31}
		},
		["kw20_drowseB01"] = {
			frames = 121,
			["leye"] = {2, 121},
			["reye"] = {2, 121}
		},
		["kw20_drowseC01"] = {
			frames = 121,
			["leye"] = {2, 20, 0, 101},
			["reye"] = {2, 20, 0, 101}
		},
		["kw30_hate01"] = {
			frames = 121,
			["leye"] = {0, 1, 5, 70, 0, 50},
			["reye"] = {0, 1, 5, 70, 0, 50}
		},
		["kw32_happyB01"] = {
			frames = 101,
			["leye"] = {0, 16, 6, 68, 0, 17},
			["reye"] = {0, 16, 6, 68, 0, 17}
		}
	}
}

