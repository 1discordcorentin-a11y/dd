-- oink.industries
-- lua source: lua/aeris_swsh/eyes/rhinoferos.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/rhinoferos.mdl",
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
			["eye"] = {0, 12, 1, 2, 2, 10, 1, 3, 3, 120, 1, 2, 2, 3, 1, 4, 0, 25}
		},
		["ba20_buturi01"] = {
			frames = 52,
			["eye"] = {0, 10, 3, 22, 0, 20}
		},
		["ba21_tokusyu01"] = {
			frames = 61,
			["eye"] = {0, 4, 3, 44, 0, 13}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {4, 10, 0, 11}
		},
		["ba41_down01"] = {
			frames = 64,
			["eye"] = {0, 1, 4, 63}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 41,
			["eye"] = {0, 1, 1, 1, 4, 2, 1, 1, 3, 25, 0, 11}
		}
	}
}

