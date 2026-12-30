-- oink.industries
-- lua source: lua/aeris_swsh/eyes/kokiyas.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/kokiyas.mdl",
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
			["eye"] = {3, 4, 1, 1, 0, 11}
		},
		["ba02_roar01"] = {
			frames = 125,
			["eye"] = {0, 14, 1, 2, 2, 23, 4, 64, 1, 3, 2, 3, 1, 3, 0, 13}
		},
		["ba20_buturi01"] = {
			frames = 61,
			["eye"] = {0, 2, 4, 55, 0, 4}
		},
		["ba21_tokusyu01"] = {
			frames = 51,
			["eye"] = {0, 8, 2, 12, 4, 25, 1, 2, 2, 3, 0, 1}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {3, 18, 1, 1, 0, 2}
		},
		["ba41_down01"] = {
			frames = 51,
			["eye"] = {0, 3, 5, 23, 1, 2, 2, 23}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 3, 10, 4, 10, 6, 10, 5, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 61,
			["eye"] = {0, 3, 1, 1, 4, 52, 1, 2, 0, 3}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["eye"] = {0, 3, 1, 1, 6, 41, 1, 1, 0, 5}
		}
	}
}

