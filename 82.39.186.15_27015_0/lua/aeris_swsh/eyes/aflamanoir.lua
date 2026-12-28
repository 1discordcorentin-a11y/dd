-- oink.industries
-- lua source: lua/aeris_swsh/eyes/aflamanoir.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/aflamanoir.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landA01"] = {
			frames = 16,
			["eye"] = {2, 6, 0, 10}
		},
		["ba02_roar01"] = {
			frames = 181,
			["eye"] = {0, 20, 3, 118, 2, 4, 1, 2, 0, 37}
		},
		["ba20_buturi01"] = {
			frames = 48,
			["eye"] = {0, 17, 3, 18, 0, 1, 2, 4, 0, 8}
		},
		["ba21_tokusyu01"] = {
			frames = 61,
			["eye"] = {0, 10, 3, 29, 2, 3, 0, 19}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {0, 1, 4, 8, 1, 1, 0, 11}
		},
		["ba41_down01"] = {
			frames = 46,
			["eye"] = {0, 1, 1, 1, 4, 44}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 66,
			["eye"] = {0, 13, 3, 29, 2, 3, 0, 21}
		}
	}
}

