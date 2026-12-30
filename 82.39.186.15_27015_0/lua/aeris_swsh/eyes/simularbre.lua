-- oink.industries
-- lua source: lua/aeris_swsh/eyes/simularbre.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/simularbre.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 131,
			["eye"] = {0, 25, 3, 84, 0, 22}
		},
		["ba20_buturi01"] = {
			frames = 81,
			["eye"] = {0, 10, 3, 40, 4, 20, 0, 11}
		},
		["ba21_tokusyu01"] = {
			frames = 56,
			["eye"] = {0, 20, 3, 27, 2, 3, 0, 6}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {5, 17, 1, 1, 0, 3}
		},
		["ba41_down01"] = {
			frames = 51,
			["eye"] = {0, 4, 5, 47}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 5, 10, 3, 10, 4, 10, 6, 10, 7, 11}
		},
		["kw20_drowseA01"] = {
			frames = 31,
			["eye"] = {0, 11, 1, 3, 2, 17}
		},
		["kw20_drowseB01"] = {
			frames = 61,
			["eye"] = {2, 61}
		},
		["kw20_drowseC01"] = {
			frames = 61,
			["eye"] = {2, 5, 0, 9, 2, 3, 0, 13, 2, 3, 0, 4, 2, 3, 0, 21}
		},
		["kw30_hate01"] = {
			frames = 61,
			["eye"] = {0, 2, 6, 51, 0, 8}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["eye"] = {0, 5, 4, 36, 0, 10}
		}
	}
}

