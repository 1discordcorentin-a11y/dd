-- oink.industries
-- lua source: lua/aeris_swsh/eyes/pm0221_01.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/pm0221_01.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 129,
			["eye"] = {0, 24, 1, 1, 3, 79, 2, 4, 1, 2, 0, 19}
		},
		["ba20_buturi01"] = {
			frames = 56,
			["eye"] = {0, 21, 3, 19, 0, 16}
		},
		["ba21_tokusyu01"] = {
			frames = 66,
			["eye"] = {0, 19, 1, 1, 3, 33, 2, 3, 0, 10}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {0, 1, 4, 15, 1, 1, 0, 4}
		},
		["ba41_down01"] = {
			frames = 61,
			["eye"] = {4, 61}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw20_drowseA01"] = {
			frames = 31,
			["eye"] = {0, 20, 2, 11}
		},
		["kw20_drowseB01"] = {
			frames = 61,
			["eye"] = {2, 61}
		},
		["kw20_drowseC01"] = {
			frames = 39,
			["eye"] = {2, 9, 0, 2, 2, 2, 0, 2, 2, 2, 0, 22}
		},
		["kw30_hate01"] = {
			frames = 41,
			["eye"] = {0, 3, 4, 32, 0, 6}
		},
		["kw32_happyB01"] = {
			frames = 44,
			["eye"] = {0, 9, 1, 1, 5, 31, 1, 1, 0, 2}
		}
	}
}

