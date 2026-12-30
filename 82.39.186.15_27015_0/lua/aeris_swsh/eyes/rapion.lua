-- oink.industries
-- lua source: lua/aeris_swsh/eyes/rapion.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/rapion.mdl",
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
			["eye"] = {0, 8, 3, 148, 0, 25}
		},
		["ba20_buturi01"] = {
			frames = 61,
			["eye"] = {0, 4, 3, 50, 0, 7}
		},
		["ba21_tokusyu01"] = {
			frames = 61,
			["eye"] = {0, 4, 3, 44, 0, 13}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {4, 18, 0, 3}
		},
		["ba41_down01"] = {
			frames = 51,
			["eye"] = {0, 2, 1, 1, 4, 48}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 61,
			["eye"] = {0, 2, 1, 1, 4, 49, 1, 1, 0, 8}
		},
		["kw32_happyB01"] = {
			frames = 55,
			["eye"] = {0, 2, 5, 48, 0, 5}
		}
	}
}

