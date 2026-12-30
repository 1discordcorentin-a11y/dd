-- oink.industries
-- lua source: lua/aeris_swsh/eyes/pm0550_12.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/pm0550_12.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 151,
			["beye"] = {0, 40, 3, 86, 1, 3, 2, 8, 1, 3, 0, 11}
		},
		["ba20_buturi01"] = {
			frames = 46,
			["beye"] = {0, 3, 3, 42, 0, 1}
		},
		["ba21_tokusyu01"] = {
			frames = 56,
			["beye"] = {0, 3, 3, 52, 0, 1}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["beye"] = {4, 19, 1, 1, 0, 1}
		},
		["ba41_down01"] = {
			frames = 51,
			["beye"] = {0, 2, 1, 1, 4, 48}
		},
		["eye01"] = {
			frames = 81,
			["beye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 61,
			["beye"] = {0, 6, 3, 54, 0, 1}
		},
		["kw32_happyB01"] = {
			frames = 56,
			["beye"] = {0, 33, 5, 17, 0, 6}
		}
	}
}

