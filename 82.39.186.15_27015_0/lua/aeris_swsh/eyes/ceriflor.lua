-- oink.industries
-- lua source: lua/aeris_swsh/eyes/ceriflor.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/ceriflor.mdl",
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
			["eye"] = {2, 5, 0, 11}
		},
		["ba01_landC01"] = {
			frames = 21,
			["eye"] = {0, 4, 1, 1, 2, 5, 1, 1, 0, 10}
		},
		["ba02_roar01"] = {
			frames = 121,
			["eye"] = {0, 20, 1, 2, 2, 16, 0, 50, 1, 2, 2, 8, 1, 2, 0, 21}
		},
		["ba20_buturi01"] = {
			frames = 61,
			["eye"] = {0, 12, 3, 35, 0, 14}
		},
		["ba21_tokusyu01"] = {
			frames = 57,
			["eye"] = {0, 11, 2, 8, 0, 21, 2, 5, 0, 12}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {4, 14, 1, 1, 0, 6}
		},
		["ba41_down01"] = {
			frames = 49,
			["eye"] = {0, 1, 5, 29, 1, 1, 4, 18}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 6, 10, 3, 10, 5, 10, 7, 11}
		}
	}
}

