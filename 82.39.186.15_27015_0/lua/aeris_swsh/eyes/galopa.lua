-- oink.industries
-- lua source: lua/aeris_swsh/eyes/galopa.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/galopa.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 181,
			["eye"] = {0, 50, 2, 4, 1, 3, 3, 77, 2, 4, 1, 3, 0, 40}
		},
		["ba20_buturi01"] = {
			frames = 63,
			["eye"] = {0, 2, 3, 28, 0, 33}
		},
		["ba21_tokusyu01"] = {
			frames = 66,
			["eye"] = {0, 20, 3, 20, 0, 26}
		},
		["ba30_damageS01"] = {
			frames = 26,
			["eye"] = {4, 19, 0, 7}
		},
		["ba41_down01"] = {
			frames = 71,
			["eye"] = {0, 2, 4, 69}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw20_drowseA01"] = {
			frames = 31,
			["eye"] = {0, 10, 2, 21}
		},
		["kw20_drowseB01"] = {
			frames = 61,
			["eye"] = {2, 61}
		},
		["kw20_drowseC01"] = {
			frames = 81,
			["eye"] = {2, 15, 0, 15, 4, 29, 1, 1, 0, 21}
		},
		["kw30_hate01"] = {
			frames = 61,
			["eye"] = {0, 7, 2, 43, 0, 11}
		},
		["kw32_happyB01"] = {
			frames = 61,
			["eye"] = {0, 49, 2, 3, 0, 9}
		}
	}
}

