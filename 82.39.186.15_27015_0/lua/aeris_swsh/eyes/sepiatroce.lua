-- oink.industries
-- lua source: lua/aeris_swsh/eyes/sepiatroce.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/sepiatroce.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landA01"] = {
			frames = 16,
			["eye"] = {2, 15, 0, 1}
		},
		["ba02_roar01"] = {
			frames = 161,
			["eye"] = {0, 124, 1, 2, 2, 6, 1, 2, 0, 27}
		},
		["ba21_tokusyu01"] = {
			frames = 66,
			["eye"] = {0, 49, 2, 4, 0, 13}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {2, 11, 0, 10}
		},
		["ba41_down01"] = {
			frames = 51,
			["eye"] = {0, 5, 2, 46}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 3, 10, 4, 10, 5, 10, 6, 10, 7, 11}
		}
	}
}

