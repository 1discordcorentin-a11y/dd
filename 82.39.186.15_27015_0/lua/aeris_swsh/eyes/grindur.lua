-- oink.industries
-- lua source: lua/aeris_swsh/eyes/grindur.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/grindur.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landA01"] = {
			frames = 13,
			["eye"] = {2, 5, 1, 2, 0, 6}
		},
		["ba01_landC01"] = {
			frames = 10,
			["eye"] = {0, 2, 2, 2, 1, 2, 0, 4}
		},
		["ba02_roar01"] = {
			frames = 111,
			["eye"] = {0, 2, 1, 4, 3, 90, 1, 4, 0, 11}
		},
		["ba20_buturi01"] = {
			frames = 41,
			["eye"] = {0, 1, 3, 33, 1, 2, 0, 5}
		},
		["ba21_tokusyu01"] = {
			frames = 54,
			["eye"] = {0, 1, 1, 2, 3, 43, 1, 2, 0, 6}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {4, 13, 1, 2, 0, 6}
		},
		["ba41_down01"] = {
			frames = 51,
			["eye"] = {0, 1, 4, 50}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 51,
			["eye"] = {0, 2, 4, 25, 1, 2, 0, 22}
		},
		["kw32_happyB01"] = {
			frames = 41,
			["eye"] = {0, 1, 5, 33, 1, 2, 0, 5}
		},
		["kw50_eatC01"] = {
			frames = 21,
			["eye"] = {0, 11, 2, 2, 0, 8}
		}
	}
}

