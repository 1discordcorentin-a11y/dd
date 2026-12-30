-- oink.industries
-- lua source: lua/aeris_swsh/eyes/rozbouton.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/rozbouton.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 135,
			["eye"] = {0, 8, 1, 2, 3, 28, 0, 80, 1, 2, 2, 2, 1, 2, 0, 11}
		},
		["ba21_tokusyu01"] = {
			frames = 53,
			["eye"] = {0, 4, 1, 1, 3, 14, 0, 25, 1, 1, 2, 1, 1, 1, 0, 6}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {0, 1, 3, 9, 1, 2, 0, 9}
		},
		["ba41_down01"] = {
			frames = 53,
			["eye"] = {0, 6, 4, 32, 2, 15}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 3, 10, 5, 10, 6, 10, 4, 10, 7, 11}
		},
		["kw20_drowseA01"] = {
			frames = 31,
			["eye"] = {0, 3, 1, 8, 2, 20}
		},
		["kw20_drowseB01"] = {
			frames = 51,
			["eye"] = {2, 51}
		},
		["kw20_drowseC01"] = {
			frames = 61,
			["eye"] = {2, 3, 0, 11, 1, 1, 3, 21, 1, 1, 0, 24}
		},
		["kw30_hate01"] = {
			frames = 65,
			["eye"] = {0, 2, 3, 12, 4, 37, 1, 1, 2, 5, 0, 8}
		},
		["kw32_happyB01"] = {
			frames = 59,
			["eye"] = {0, 4, 1, 1, 3, 14, 1, 1, 0, 8, 1, 1, 3, 5, 1, 1, 0, 24}
		},
		["kw33_moveC01"] = {
			frames = 86,
			["eye"] = {0, 1, 6, 75, 1, 1, 0, 9}
		},
		["kw36_mad01"] = {
			frames = 51,
			["eye"] = {0, 2, 1, 1, 5, 43, 1, 1, 0, 4}
		}
	}
}

