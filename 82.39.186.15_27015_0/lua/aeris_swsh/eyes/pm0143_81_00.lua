-- oink.industries
-- lua source: lua/aeris_swsh/eyes/pm0143_81_00.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/pm0143_81_00.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 181,
			["eye"] = {0, 29, 3, 117, 0, 35}
		},
		["ba20_buturi01"] = {
			frames = 151,
			["eye"] = {0, 8, 3, 114, 0, 29}
		},
		["ba21_tokusyu01"] = {
			frames = 161,
			["eye"] = {0, 10, 3, 110, 1, 2, 0, 39}
		},
		["ba30_damageS01"] = {
			frames = 43,
			["eye"] = {0, 2, 4, 20, 0, 21}
		},
		["ba41_down01"] = {
			frames = 101,
			["eye"] = {0, 1, 4, 69, 5, 31}
		},
		["eye01"] = {
			frames = 161,
			["eye"] = {0, 20, 6, 20, 1, 20, 5, 20, 3, 20, 7, 20, 4, 20, 8, 21}
		}
	}
}

