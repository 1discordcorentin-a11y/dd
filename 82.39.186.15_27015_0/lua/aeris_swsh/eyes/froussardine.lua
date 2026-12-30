-- oink.industries
-- lua source: lua/aeris_swsh/eyes/froussardine.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/froussardine.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_land01"] = {
			frames = 41,
			["eye"] = {2, 8, 1, 2, 0, 31}
		},
		["ba02_roar01"] = {
			frames = 161,
			["eye"] = {0, 6, 3, 123, 2, 9, 1, 3, 0, 20}
		},
		["ba20_buturi01"] = {
			frames = 107,
			["eye"] = {0, 8, 3, 62, 0, 37}
		},
		["ba21_tokusyu01"] = {
			frames = 101,
			["eye"] = {0, 6, 3, 76, 2, 8, 1, 2, 0, 9}
		},
		["ba30_damageS01"] = {
			frames = 41,
			["eye"] = {4, 32, 1, 2, 0, 7}
		},
		["ba41_down01"] = {
			frames = 101,
			["eye"] = {0, 4, 1, 2, 4, 95}
		},
		["eye01"] = {
			frames = 161,
			["eye"] = {0, 20, 1, 20, 2, 20, 4, 20, 3, 20, 5, 20, 6, 20, 7, 21}
		},
		["kw30_hate01"] = {
			frames = 121,
			["eye"] = {0, 2, 1, 2, 4, 82, 1, 2, 0, 33}
		},
		["kw32_happyB01"] = {
			frames = 101,
			["eye"] = {0, 2, 1, 2, 5, 82, 1, 2, 0, 13}
		}
	}
}

