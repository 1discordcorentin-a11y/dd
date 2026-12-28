-- oink.industries
-- lua source: lua/aeris_swsh/eyes/demanta.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/demanta.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_land01"] = {
			frames = 21,
			["eye"] = {2, 11, 0, 10}
		},
		["ba02_roar01"] = {
			frames = 221,
			["eye"] = {0, 24, 2, 20, 1, 2, 3, 148, 2, 4, 1, 2, 0, 21}
		},
		["ba21_tokusyu01"] = {
			frames = 81,
			["eye"] = {0, 9, 1, 2, 2, 9, 0, 61}
		},
		["ba30_damageS01"] = {
			frames = 31,
			["eye"] = {4, 11, 1, 2, 0, 18}
		},
		["ba41_down01"] = {
			frames = 51,
			["eye"] = {0, 4, 1, 1, 4, 46}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw32_happyB01"] = {
			frames = 71,
			["eye"] = {0, 20, 5, 31, 1, 1, 0, 19}
		}
	}
}

