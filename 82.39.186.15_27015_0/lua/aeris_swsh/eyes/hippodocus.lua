-- oink.industries
-- lua source: lua/aeris_swsh/eyes/hippodocus.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/hippodocus.mdl",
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
			["eye"] = {2, 4, 0, 12}
		},
		["ba02_roar01"] = {
			frames = 181,
			["eye"] = {0, 15, 3, 108, 2, 6, 1, 3, 0, 49}
		},
		["ba20_buturi01"] = {
			frames = 81,
			["eye"] = {0, 4, 2, 3, 3, 51, 2, 3, 0, 20}
		},
		["ba21_tokusyu01"] = {
			frames = 71,
			["eye"] = {0, 6, 3, 54, 2, 3, 0, 8}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {4, 16, 1, 1, 0, 4}
		},
		["ba41_down01"] = {
			frames = 56,
			["eye"] = {0, 2, 4, 54}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 66,
			["eye"] = {0, 1, 4, 15, 1, 1, 3, 26, 2, 4, 0, 19}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["eye"] = {0, 6, 5, 35, 2, 3, 0, 7}
		}
	}
}

