-- oink.industries
-- lua source: lua/aeris_swsh/eyes/pm0937_81_00.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/pm0937_81_00.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01"
	},
	anims = {
		["ba20_buturi01"] = {
			frames = 107,
			["eye"] = {0, 30, 3, 30, 0, 47}
		},
		["ba21_tokusyu01"] = {
			frames = 141,
			["eye"] = {0, 8, 3, 102, 0, 31}
		},
		["ba30_damageS01"] = {
			frames = 41,
			["eye"] = {4, 30, 0, 11}
		},
		["ba41_down01"] = {
			frames = 101,
			["eye"] = {0, 30, 5, 45, 0, 25, 5, 1}
		},
		["eye01"] = {
			frames = 161,
			["eye"] = {0, 20, 1, 20, 2, 20, 4, 20, 3, 20, 6, 20, 5, 41}
		}
	}
}

