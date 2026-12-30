-- oink.industries
-- lua source: lua/aeris_swsh/eyes/pm0975_12_00.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/pm0975_12_00.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle"] = "ba10_waitB01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 161,
			["eye"] = {0, 16, 3, 120, 2, 8, 1, 2, 0, 15}
		},
		["ba10_waitB01"] = {
			frames = 111,
			["eye"] = {0, 20, 4, 60, 0, 31}
		},
		["ba20_buturi01"] = {
			frames = 141,
			["eye"] = {0, 16, 3, 90, 2, 20, 1, 2, 0, 13}
		},
		["ba21_tokusyu01"] = {
			frames = 161,
			["eye"] = {0, 88, 2, 6, 1, 2, 0, 4, 2, 6, 1, 2, 0, 53}
		},
		["ba21_tokusyu02"] = {
			frames = 137,
			["eye"] = {0, 16, 3, 96, 2, 8, 1, 2, 0, 15}
		},
		["ba30_damageS01"] = {
			frames = 41,
			["eye"] = {4, 32, 0, 9}
		},
		["ba41_down01"] = {
			frames = 101,
			["eye"] = {0, 20, 4, 81}
		},
		["eye01"] = {
			frames = 161,
			["eye"] = {0, 20, 1, 20, 2, 20, 4, 20, 3, 20, 5, 20, 6, 20, 7, 21}
		}
	}
}

