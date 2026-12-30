-- oink.industries
-- lua source: lua/aeris_swsh/eyes/florizarre.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/florizarre.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle"] = "ba10_waitB01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landC01"] = {
			frames = 21,
			["eye"] = {0, 11, 2, 4, 0, 6}
		},
		["ba02_roar01"] = {
			frames = 171,
			["eye"] = {0, 148, 1, 2, 2, 6, 1, 2, 0, 13}
		},
		["ba10_waitB01"] = {
			frames = 63,
			["eye"] = {0, 52, 2, 4, 0, 7}
		},
		["ba20_buturi01"] = {
			frames = 75,
			["eye"] = {0, 44, 2, 4, 0, 27}
		},
		["ba21_tokusyu01"] = {
			frames = 65,
			["eye"] = {0, 54, 2, 4, 0, 7}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {3, 17, 1, 1, 0, 3}
		},
		["ba41_down01"] = {
			frames = 51,
			["eye"] = {0, 6, 3, 45}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 3, 10, 4, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 61,
			["eye"] = {0, 12, 4, 36, 2, 4, 0, 9}
		}
	}
}

