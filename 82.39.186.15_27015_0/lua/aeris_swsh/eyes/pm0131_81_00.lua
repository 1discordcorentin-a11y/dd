-- oink.industries
-- lua source: lua/aeris_swsh/eyes/pm0131_81_00.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/pm0131_81_00.mdl",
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
			["eye"] = {2, 2, 1, 2, 0, 27}
		},
		["ba02_roar01"] = {
			frames = 181,
			["eye"] = {0, 23, 1, 2, 2, 15, 3, 100, 0, 41}
		},
		["ba10_waitB01"] = {
			frames = 161,
			["eye"] = {0, 13, 1, 2, 2, 113, 1, 2, 0, 31}
		},
		["ba20_buturi01"] = {
			frames = 161,
			["eye"] = {0, 30, 3, 88, 2, 6, 1, 2, 0, 35}
		},
		["ba21_tokusyu01"] = {
			frames = 161,
			["eye"] = {0, 16, 1, 2, 2, 17, 1, 2, 0, 124}
		},
		["ba30_damageS01"] = {
			frames = 41,
			["eye"] = {4, 22, 1, 2, 0, 17}
		},
		["ba41_down01"] = {
			frames = 101,
			["eye"] = {0, 2, 1, 2, 4, 97}
		},
		["eye01"] = {
			frames = 161,
			["eye"] = {0, 20, 1, 20, 2, 20, 4, 20, 3, 20, 5, 20, 6, 20, 7, 21}
		}
	}
}

