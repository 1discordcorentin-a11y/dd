-- oink.industries
-- lua source: lua/aeris_swsh/eyes/batracne.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/batracne.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 169,
			["eye"] = {0, 10, 3, 129, 2, 6, 1, 4, 0, 20}
		},
		["ba20_buturi01"] = {
			frames = 57,
			["eye"] = {0, 8, 3, 40, 2, 4, 0, 5}
		},
		["ba21_tokusyu01"] = {
			frames = 61,
			["eye"] = {0, 20, 3, 26, 2, 4, 0, 11}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {4, 19, 0, 2}
		},
		["ba41_down01"] = {
			frames = 51,
			["eye"] = {0, 5, 4, 46}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw20_drowseA01"] = {
			frames = 31,
			["eye"] = {0, 20, 1, 6, 2, 5}
		},
		["kw20_drowseB01"] = {
			frames = 61,
			["eye"] = {2, 61}
		},
		["kw20_drowseC01"] = {
			frames = 61,
			["eye"] = {2, 5, 0, 20, 4, 21, 0, 15}
		},
		["kw30_hate01"] = {
			frames = 61,
			["eye"] = {0, 9, 3, 46, 2, 4, 0, 2}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["eye"] = {0, 8, 5, 35, 2, 4, 0, 4}
		},
		["kw50_eatA01"] = {
			frames = 6,
			["eye"] = {0, 4, 5, 2}
		},
		["kw50_eatB01"] = {
			frames = 11,
			["eye"] = {5, 11}
		},
		["kw50_eatC01"] = {
			frames = 16,
			["eye"] = {5, 3, 2, 3, 1, 1, 0, 9}
		}
	}
}

