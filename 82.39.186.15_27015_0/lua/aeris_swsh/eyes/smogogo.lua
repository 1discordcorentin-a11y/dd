-- oink.industries
-- lua source: lua/aeris_swsh/eyes/smogogo.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/smogogo.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 141,
			["eye"] = {0, 12, 1, 2, 2, 18, 1, 2, 0, 70, 1, 2, 2, 12, 0, 23}
		},
		["ba21_tokusyu01"] = {
			frames = 149,
			["eye"] = {0, 6, 1, 2, 2, 12, 1, 2, 0, 82, 1, 2, 2, 12, 1, 2, 0, 29}
		},
		["ba30_damageS01"] = {
			frames = 41,
			["eye"] = {2, 30, 1, 2, 0, 9}
		},
		["ba41_down01"] = {
			frames = 101,
			["eye"] = {0, 50, 1, 2, 2, 49}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 20, 0, 41}
		},
		["kw30_hate01"] = {
			frames = 61,
			["eye"] = {0, 10, 2, 45, 0, 6}
		}
	}
}

