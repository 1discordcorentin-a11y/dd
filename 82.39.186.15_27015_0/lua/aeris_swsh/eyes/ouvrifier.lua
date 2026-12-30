-- oink.industries
-- lua source: lua/aeris_swsh/eyes/ouvrifier.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/ouvrifier.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle"] = "ba10_waitB01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 151,
			["eye"] = {0, 30, 1, 2, 2, 6, 1, 2, 3, 52, 1, 2, 2, 4, 1, 2, 0, 51}
		},
		["ba10_waitB01"] = {
			frames = 65,
			["eye"] = {0, 2, 2, 2, 4, 40, 0, 21}
		},
		["ba20_buturi01"] = {
			frames = 161,
			["eye"] = {0, 46, 3, 78, 0, 37}
		},
		["ba21_tokusyu01"] = {
			frames = 51,
			["eye"] = {0, 5, 2, 3, 3, 27, 2, 1, 1, 1, 0, 14}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {4, 14, 0, 7}
		},
		["ba41_down01"] = {
			frames = 121,
			["eye"] = {0, 2, 4, 119}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw20_drowseA01"] = {
			frames = 31,
			["eye"] = {0, 30, 2, 1}
		},
		["kw20_drowseB01"] = {
			frames = 76,
			["eye"] = {2, 76}
		},
		["kw20_drowseC01"] = {
			frames = 61,
			["eye"] = {2, 4, 0, 57}
		},
		["kw30_hate01"] = {
			frames = 61,
			["eye"] = {0, 4, 3, 49, 0, 8}
		},
		["kw32_happyB01"] = {
			frames = 61,
			["eye"] = {0, 6, 5, 43, 0, 12}
		}
	}
}

