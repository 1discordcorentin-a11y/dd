-- oink.industries
-- lua source: lua/aeris_swsh/eyes/pm0968_81_00.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/pm0968_81_00.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle"] = "ba10_waitB01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landA01"] = {
			frames = 31,
			["eye"] = {2, 5, 1, 3, 0, 23}
		},
		["ba02_roar01"] = {
			frames = 181,
			["eye"] = {0, 10, 3, 135, 2, 5, 1, 3, 0, 28}
		},
		["ba10_waitB01"] = {
			frames = 201,
			["eye"] = {0, 82, 2, 6, 0, 7, 2, 6, 0, 100}
		},
		["ba20_buturi01"] = {
			frames = 161,
			["eye"] = {0, 1, 3, 14, 4, 107, 1, 3, 0, 36}
		},
		["ba21_tokusyu01"] = {
			frames = 141,
			["eye"] = {0, 5, 3, 33, 4, 69, 1, 3, 0, 31}
		},
		["ba41_down01"] = {
			frames = 101,
			["eye"] = {0, 4, 5, 72, 4, 25}
		},
		["eye01"] = {
			frames = 161,
			["eye"] = {0, 20, 1, 20, 2, 20, 4, 20, 3, 20, 6, 20, 5, 20, 7, 21}
		}
	}
}

