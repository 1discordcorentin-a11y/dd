-- oink.industries
-- lua source: lua/aeris_swsh/eyes/okeoke.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/okeoke.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["battle_idle"] = "ba10_waitB01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landC01"] = {
			frames = 26,
			["eye"] = {0, 4, 3, 13, 0, 9}
		},
		["ba02_roar01"] = {
			frames = 121,
			["eye"] = {0, 4, 4, 29, 0, 88}
		},
		["ba10_waitB01"] = {
			frames = 51,
			["eye"] = {0, 17, 3, 21, 0, 13}
		},
		["ba21_tokusyu01"] = {
			frames = 61,
			["eye"] = {0, 2, 4, 5, 0, 54}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {3, 16, 0, 5}
		},
		["ba41_down01"] = {
			frames = 51,
			["eye"] = {0, 7, 5, 22, 3, 22}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 3, 10, 4, 10, 6, 10, 5, 10, 7, 11}
		},
		["kw20_drowseC01"] = {
			frames = 61,
			["eye"] = {0, 2, 3, 50, 0, 9}
		},
		["kw30_hate01"] = {
			frames = 61,
			["eye"] = {0, 1, 3, 37, 5, 18, 0, 5}
		}
	}
}

