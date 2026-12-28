-- oink.industries
-- lua source: lua/aeris_swsh/eyes/barbicha.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/barbicha.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_land01"] = {
			frames = 21,
			["eye"] = {2, 4, 1, 2, 0, 15}
		},
		["ba02_roar01"] = {
			frames = 161,
			["eye"] = {0, 4, 1, 2, 3, 140, 2, 4, 1, 2, 0, 9}
		},
		["ba20_buturi01"] = {
			frames = 91,
			["eye"] = {0, 1, 1, 1, 3, 74, 0, 1, 2, 3, 0, 11}
		},
		["ba21_tokusyu01"] = {
			frames = 71,
			["eye"] = {0, 2, 1, 1, 3, 60, 2, 3, 0, 5}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {4, 14, 1, 2, 0, 5}
		},
		["ba41_down01"] = {
			frames = 61,
			["eye"] = {0, 4, 1, 1, 4, 2, 1, 1, 5, 2, 1, 1, 4, 2, 1, 1, 5, 19, 1, 1, 4, 27}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 6, 10, 5, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 61,
			["eye"] = {0, 2, 3, 46, 0, 1, 2, 2, 1, 2, 0, 8}
		},
		["kw32_happyB01"] = {
			frames = 61,
			["eye"] = {0, 3, 1, 2, 6, 52, 1, 2, 0, 2}
		}
	}
}

