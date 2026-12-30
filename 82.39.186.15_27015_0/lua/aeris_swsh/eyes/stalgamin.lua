-- oink.industries
-- lua source: lua/aeris_swsh/eyes/stalgamin.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/stalgamin.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landC01"] = {
			frames = 21,
			["eye"] = {0, 1, 2, 6, 0, 14}
		},
		["ba02_roar01"] = {
			frames = 121,
			["eye"] = {0, 13, 1, 4, 2, 20, 3, 57, 1, 2, 2, 4, 1, 2, 0, 19}
		},
		["ba21_tokusyu01"] = {
			frames = 61,
			["eye"] = {0, 4, 1, 2, 2, 11, 3, 30, 0, 1, 2, 3, 0, 10}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {4, 18, 1, 2, 0, 1}
		},
		["ba41_down01"] = {
			frames = 54,
			["eye"] = {0, 2, 4, 52}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 63,
			["eye"] = {0, 1, 1, 1, 4, 2, 1, 1, 0, 10, 1, 1, 4, 31, 1, 1, 0, 15}
		},
		["kw32_happyB01"] = {
			frames = 52,
			["eye"] = {0, 8, 5, 34, 0, 10}
		}
	}
}

