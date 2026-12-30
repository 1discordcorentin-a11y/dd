-- oink.industries
-- lua source: lua/aeris_swsh/eyes/lombre.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/lombre.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landA01"] = {
			frames = 16,
			["eye"] = {2, 6, 0, 10}
		},
		["ba01_landC01"] = {
			frames = 26,
			["eye"] = {0, 11, 2, 4, 0, 11}
		},
		["ba02_roar01"] = {
			frames = 169,
			["eye"] = {0, 34, 2, 7, 3, 93, 0, 1, 2, 4, 0, 30}
		},
		["ba20_buturi01"] = {
			frames = 71,
			["eye"] = {0, 6, 2, 3, 3, 33, 2, 5, 0, 24}
		},
		["ba21_tokusyu01"] = {
			frames = 66,
			["eye"] = {0, 5, 2, 3, 3, 41, 2, 5, 0, 12}
		},
		["ba30_damageS01"] = {
			frames = 29,
			["eye"] = {4, 18, 2, 1, 1, 1, 0, 9}
		},
		["ba41_down01"] = {
			frames = 71,
			["eye"] = {0, 10, 4, 37, 2, 24}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 68,
			["eye"] = {0, 4, 2, 2, 6, 16, 1, 1, 2, 3, 3, 25, 0, 1, 2, 3, 0, 13}
		},
		["kw32_happyB01"] = {
			frames = 71,
			["eye"] = {0, 5, 2, 2, 1, 1, 5, 45, 1, 1, 2, 5, 0, 12}
		}
	}
}

