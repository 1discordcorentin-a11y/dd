-- oink.industries
-- lua source: lua/aeris_swsh/eyes/sorboul.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/sorboul.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 161,
			["eye"] = {0, 40, 1, 2, 2, 8, 1, 2, 3, 70, 1, 2, 2, 4, 1, 2, 0, 31}
		},
		["ba20_buturi01"] = {
			frames = 69,
			["eye"] = {0, 5, 3, 49, 2, 4, 0, 11}
		},
		["ba21_tokusyu01"] = {
			frames = 61,
			["eye"] = {0, 14, 3, 33, 0, 14}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {4, 11, 1, 1, 0, 9}
		},
		["ba41_down01"] = {
			frames = 51,
			["eye"] = {0, 4, 4, 47}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 61,
			["eye"] = {0, 4, 6, 46, 0, 11}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["eye"] = {0, 4, 5, 40, 2, 4, 0, 3}
		},
		["kw50_eatA01"] = {
			frames = 6,
			["eye"] = {0, 5, 5, 1}
		},
		["kw50_eatB01"] = {
			frames = 21,
			["eye"] = {5, 21}
		},
		["kw50_eatC01"] = {
			frames = 21,
			["eye"] = {5, 2, 1, 1, 0, 18}
		}
	}
}

