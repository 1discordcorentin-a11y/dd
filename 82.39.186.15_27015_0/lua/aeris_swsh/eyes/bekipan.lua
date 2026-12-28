-- oink.industries
-- lua source: lua/aeris_swsh/eyes/bekipan.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/bekipan.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_land01"] = {
			frames = 27,
			["eye"] = {2, 3, 0, 24}
		},
		["ba02_roar01"] = {
			frames = 161,
			["eye"] = {0, 8, 2, 6, 3, 122, 2, 4, 1, 2, 0, 19}
		},
		["ba20_buturi01"] = {
			frames = 81,
			["eye"] = {0, 15, 3, 46, 2, 3, 0, 17}
		},
		["ba21_tokusyu01"] = {
			frames = 81,
			["eye"] = {0, 4, 2, 3, 3, 61, 2, 3, 0, 10}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {4, 16, 2, 3, 0, 2}
		},
		["ba41_down01"] = {
			frames = 57,
			["eye"] = {0, 3, 4, 54}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw20_drowseA01"] = {
			frames = 31,
			["eye"] = {0, 3, 2, 2, 1, 23, 2, 3}
		},
		["kw20_drowseB01"] = {
			frames = 61,
			["eye"] = {2, 61}
		},
		["kw20_drowseC01"] = {
			frames = 61,
			["eye"] = {2, 5, 0, 33, 2, 20, 0, 3}
		},
		["kw30_hate01"] = {
			frames = 61,
			["eye"] = {0, 3, 6, 51, 2, 3, 0, 4}
		},
		["kw32_happyB01"] = {
			frames = 57,
			["eye"] = {0, 3, 5, 45, 2, 3, 0, 6}
		}
	}
}

