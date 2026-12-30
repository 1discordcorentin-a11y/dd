-- oink.industries
-- lua source: lua/aeris_swsh/eyes/tritonde.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/tritonde.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 145,
			["eye"] = {0, 4, 3, 110, 2, 6, 1, 2, 0, 23}
		},
		["ba21_tokusyu01"] = {
			frames = 51,
			["eye"] = {0, 2, 3, 40, 2, 4, 0, 5}
		},
		["ba30_damageS01"] = {
			frames = 25,
			["eye"] = {4, 16, 1, 2, 0, 7}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw20_drowseA01"] = {
			frames = 31,
			["eye"] = {0, 5, 2, 26}
		},
		["kw20_drowseB01"] = {
			frames = 61,
			["eye"] = {2, 61}
		},
		["kw20_drowseC01"] = {
			frames = 61,
			["eye"] = {2, 6, 0, 14, 4, 23, 1, 1, 0, 17}
		},
		["kw30_hate01"] = {
			frames = 61,
			["eye"] = {0, 1, 4, 5, 1, 1, 6, 50, 2, 3, 0, 1}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["eye"] = {0, 2, 1, 1, 5, 40, 2, 4, 0, 4}
		}
	}
}

