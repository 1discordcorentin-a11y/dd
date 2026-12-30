-- oink.industries
-- lua source: lua/aeris_swsh/eyes/tranchodon.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/tranchodon.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 161,
			["eye"] = {0, 14, 2, 24, 1, 2, 0, 121}
		},
		["ba21_tokusyu01"] = {
			frames = 81,
			["eye"] = {0, 11, 1, 2, 2, 7, 0, 61}
		},
		["ba21_tokusyu02"] = {
			frames = 65,
			["eye"] = {0, 7, 2, 13, 0, 45}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {0, 3, 3, 10, 1, 1, 0, 7}
		},
		["ba41_down01"] = {
			frames = 52,
			["eye"] = {0, 11, 2, 41}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 3, 10, 4, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw20_drowseA01"] = {
			frames = 31,
			["eye"] = {0, 14, 1, 2, 2, 15}
		},
		["kw20_drowseB01"] = {
			frames = 43,
			["eye"] = {2, 43}
		},
		["kw20_drowseC01"] = {
			frames = 51,
			["eye"] = {2, 5, 1, 2, 0, 10, 1, 2, 2, 13, 1, 2, 0, 17}
		}
	}
}

