-- oink.industries
-- lua source: lua/aeris_swsh/eyes/pm0746_12.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/pm0746_12.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01"
	},
	anims = {
		["ba20_buturi01"] = {
			frames = 61,
			["eye"] = {0, 6, 3, 46, 0, 9}
		},
		["ba21_tokusyu01"] = {
			frames = 66,
			["eye"] = {0, 5, 2, 13, 3, 41, 0, 7}
		},
		["ba30_damageS01"] = {
			frames = 27,
			["eye"] = {0, 1, 4, 1, 2, 16, 0, 9}
		},
		["ba41_down01"] = {
			frames = 71,
			["eye"] = {0, 5, 2, 66}
		},
		["ba50_wideuse01"] = {
			frames = 61,
			["eye"] = {0, 7, 3, 19, 0, 35}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		}
	}
}

