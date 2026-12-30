-- oink.industries
-- lua source: lua/aeris_swsh/eyes/pm0920_81_00.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/pm0920_81_00.mdl",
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
			frames = 173,
			["eye"] = {0, 7, 3, 128, 2, 11, 1, 2, 0, 25}
		},
		["ba10_waitB01"] = {
			frames = 121,
			["eye"] = {0, 74, 1, 2, 2, 7, 1, 2, 0, 36}
		},
		["ba20_buturi01"] = {
			frames = 141,
			["eye"] = {0, 5, 1, 2, 2, 4, 3, 91, 2, 4, 1, 3, 0, 32}
		},
		["ba21_tokusyu01"] = {
			frames = 161,
			["eye"] = {0, 27, 2, 12, 3, 104, 2, 4, 1, 2, 0, 12}
		},
		["ba30_damageS01"] = {
			frames = 41,
			["eye"] = {0, 2, 2, 15, 1, 2, 0, 22}
		},
		["ba41_down01"] = {
			frames = 101,
			["eye"] = {0, 67, 2, 14, 4, 20}
		},
		["eye01"] = {
			frames = 161,
			["eye"] = {0, 20, 1, 20, 2, 20, 5, 20, 3, 20, 6, 20, 7, 20, 4, 21}
		}
	}
}

