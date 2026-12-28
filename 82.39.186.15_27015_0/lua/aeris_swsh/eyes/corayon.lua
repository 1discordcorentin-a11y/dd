-- oink.industries
-- lua source: lua/aeris_swsh/eyes/corayon.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/corayon.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 147,
			["eye"] = {0, 10, 2, 2, 3, 99, 0, 1, 2, 7, 0, 28}
		},
		["ba20_buturi01"] = {
			frames = 61,
			["eye"] = {0, 7, 3, 31, 0, 1, 2, 3, 0, 19}
		},
		["ba21_tokusyu01"] = {
			frames = 51,
			["eye"] = {0, 18, 3, 26, 2, 4, 0, 3}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {4, 11, 0, 10}
		},
		["ba41_down01"] = {
			frames = 51,
			["eye"] = {0, 5, 4, 46}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 61,
			["eye"] = {0, 3, 6, 46, 1, 1, 2, 4, 0, 7}
		},
		["kw32_happyB01"] = {
			frames = 48,
			["eye"] = {0, 8, 5, 31, 0, 9}
		}
	}
}

