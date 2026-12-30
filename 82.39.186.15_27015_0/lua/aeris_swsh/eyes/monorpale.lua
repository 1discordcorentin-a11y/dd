-- oink.industries
-- lua source: lua/aeris_swsh/eyes/monorpale.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/monorpale.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 165,
			["eye"] = {0, 12, 3, 100, 2, 4, 1, 2, 0, 47}
		},
		["ba20_buturi01"] = {
			frames = 61,
			["eye"] = {0, 5, 3, 45, 2, 3, 0, 8}
		},
		["ba21_tokusyu01"] = {
			frames = 66,
			["eye"] = {0, 6, 3, 34, 2, 3, 0, 23}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {0, 1, 4, 9, 2, 2, 1, 1, 0, 8}
		},
		["ba41_down01"] = {
			frames = 131,
			["eye"] = {0, 2, 2, 129}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 61,
			["eye"] = {0, 1, 3, 19, 2, 2, 3, 16, 2, 2, 3, 14, 0, 7}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["eye"] = {0, 3, 5, 37, 2, 3, 0, 8}
		}
	}
}

