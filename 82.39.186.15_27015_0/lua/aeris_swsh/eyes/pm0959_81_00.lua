-- oink.industries
-- lua source: lua/aeris_swsh/eyes/pm0959_81_00.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/pm0959_81_00.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["battle_idle"] = "ba10_waitB01"
	},
	anims = {
		["ba10_waitB01"] = {
			frames = 135,
			["leye"] = {0, 90, 1, 2, 2, 3, 1, 3, 0, 37},
			["reye"] = {0, 90, 1, 2, 2, 3, 1, 3, 0, 37}
		},
		["ba21_tokusyu01"] = {
			frames = 161,
			["leye"] = {0, 115, 1, 2, 2, 2, 1, 2, 0, 40},
			["reye"] = {0, 115, 1, 2, 2, 2, 1, 2, 0, 40}
		},
		["ba30_damageS01"] = {
			frames = 41,
			["leye"] = {0, 3, 3, 13, 1, 1, 0, 24},
			["reye"] = {0, 3, 3, 13, 1, 1, 0, 24}
		},
		["ba41_down01"] = {
			frames = 101,
			["leye"] = {0, 15, 1, 3, 3, 83},
			["reye"] = {0, 15, 1, 3, 3, 83}
		},
		["eye01"] = {
			frames = 161,
			["leye"] = {0, 20, 1, 20, 2, 20, 3, 20, 4, 20, 5, 20, 6, 20, 7, 21},
			["reye"] = {0, 20, 1, 20, 2, 20, 3, 20, 4, 20, 5, 20, 6, 20, 7, 21}
		}
	}
}

