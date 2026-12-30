-- oink.industries
-- lua source: lua/aeris_swsh/eyes/pm0569_81_00.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/pm0569_81_00.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 157,
			["eye"] = {0, 22, 3, 23, 4, 65, 0, 47}
		},
		["ba20_buturi01"] = {
			frames = 141,
			["eye"] = {0, 10, 4, 78, 0, 53}
		},
		["ba21_tokusyu01"] = {
			frames = 141,
			["eye"] = {0, 17, 3, 23, 4, 54, 0, 47}
		},
		["ba30_damageS01"] = {
			frames = 41,
			["eye"] = {3, 28, 1, 2, 0, 11}
		},
		["ba41_down01"] = {
			frames = 101,
			["eye"] = {0, 8, 1, 2, 3, 91}
		},
		["eye01"] = {
			frames = 161,
			["eye"] = {0, 20, 1, 20, 2, 20, 3, 20, 4, 20, 5, 20, 6, 20, 7, 21}
		}
	}
}

