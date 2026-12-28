-- oink.industries
-- lua source: lua/aeris_swsh/eyes/bekaglacon.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/bekaglacon.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 181,
			["eye"] = {0, 12, 3, 128, 2, 10, 1, 2, 0, 29}
		},
		["ba20_buturi02"] = {
			frames = 161,
			["eye"] = {0, 20, 3, 102, 2, 18, 1, 2, 0, 19}
		},
		["ba21_tokusyu01"] = {
			frames = 161,
			["eye"] = {0, 12, 3, 108, 2, 10, 1, 2, 0, 29}
		},
		["ba30_damageS01"] = {
			frames = 43,
			["eye"] = {4, 32, 0, 11}
		},
		["ba41_down01"] = {
			frames = 101,
			["eye"] = {0, 20, 4, 81}
		},
		["ba50_wideuse01"] = {
			frames = 121,
			["eye"] = {0, 24, 4, 4, 1, 2, 5, 70, 2, 8, 1, 2, 0, 11}
		},
		["eye01"] = {
			frames = 161,
			["eye"] = {0, 20, 1, 20, 2, 20, 4, 20, 3, 20, 6, 20, 7, 20, 5, 21}
		}
	}
}

