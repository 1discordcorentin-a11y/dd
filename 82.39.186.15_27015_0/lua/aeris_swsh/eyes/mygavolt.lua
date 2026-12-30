-- oink.industries
-- lua source: lua/aeris_swsh/eyes/mygavolt.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/mygavolt.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landA01"] = {
			frames = 16,
			["eye"] = {2, 6, 0, 10}
		},
		["ba02_roar01"] = {
			frames = 179,
			["eye"] = {0, 15, 3, 96, 0, 68}
		},
		["ba20_buturi01"] = {
			frames = 56,
			["eye"] = {0, 17, 3, 23, 2, 5, 0, 11}
		},
		["ba21_tokusyu01"] = {
			frames = 73,
			["eye"] = {0, 19, 3, 39, 2, 3, 0, 12}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {0, 1, 1, 1, 4, 11, 1, 1, 0, 7}
		},
		["ba41_down01"] = {
			frames = 46,
			["eye"] = {0, 3, 1, 1, 4, 42}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 53,
			["eye"] = {0, 8, 2, 5, 3, 27, 0, 1, 2, 4, 0, 8}
		}
	}
}

