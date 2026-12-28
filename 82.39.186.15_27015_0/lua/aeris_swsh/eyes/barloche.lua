-- oink.industries
-- lua source: lua/aeris_swsh/eyes/barloche.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/barloche.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_land01"] = {
			frames = 21,
			["eye"] = {2, 3, 0, 18}
		},
		["ba02_roar01"] = {
			frames = 121,
			["eye"] = {0, 36, 1, 2, 2, 4, 1, 2, 3, 48, 1, 2, 2, 4, 1, 2, 0, 21}
		},
		["ba21_tokusyu01"] = {
			frames = 61,
			["eye"] = {0, 19, 2, 3, 3, 24, 0, 1, 2, 3, 0, 11}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {0, 1, 1, 1, 4, 14, 1, 1, 0, 4}
		},
		["ba41_down01"] = {
			frames = 51,
			["eye"] = {0, 3, 1, 1, 4, 47}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 71,
			["eye"] = {0, 2, 2, 4, 3, 63, 1, 1, 0, 1}
		},
		["kw32_happyB01"] = {
			frames = 61,
			["eye"] = {0, 1, 1, 1, 5, 54, 1, 1, 0, 4}
		}
	}
}

