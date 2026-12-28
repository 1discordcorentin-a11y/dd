-- oink.industries
-- lua source: lua/aeris_swsh/eyes/charpenti.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/charpenti.mdl",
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
			frames = 139,
			["eye"] = {0, 22, 3, 104, 2, 4, 1, 2, 0, 7}
		},
		["ba10_waitB01"] = {
			frames = 46,
			["eye"] = {0, 28, 2, 3, 0, 15}
		},
		["ba20_buturi01"] = {
			frames = 141,
			["eye"] = {0, 2, 3, 138, 0, 1}
		},
		["ba21_tokusyu01"] = {
			frames = 56,
			["eye"] = {0, 18, 3, 26, 0, 2, 2, 3, 0, 7}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {4, 20, 0, 1}
		},
		["ba41_down01"] = {
			frames = 101,
			["eye"] = {0, 2, 4, 99}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 56,
			["eye"] = {0, 7, 3, 48, 0, 1}
		},
		["kw32_happyB01"] = {
			frames = 58,
			["eye"] = {0, 5, 5, 42, 0, 11}
		}
	}
}

