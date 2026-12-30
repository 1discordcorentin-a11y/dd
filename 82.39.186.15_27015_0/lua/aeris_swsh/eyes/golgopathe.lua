-- oink.industries
-- lua source: lua/aeris_swsh/eyes/golgopathe.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/golgopathe.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle"] = "ba10_waitB01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landA01"] = {
			frames = 16,
			["eyea"] = {2, 3, 0, 13},
			["eyeb"] = {2, 3, 0, 13},
			["eyec"] = {2, 3, 0, 13}
		},
		["ba02_roar01"] = {
			frames = 151,
			["eyea"] = {0, 12, 2, 28, 3, 82, 0, 1, 2, 3, 1, 2, 0, 23},
			["eyeb"] = {0, 27, 2, 32, 0, 67, 2, 3, 1, 2, 0, 20},
			["eyec"] = {0, 18, 2, 43, 0, 71, 2, 3, 1, 2, 0, 14}
		},
		["ba10_waitB01"] = {
			frames = 81,
			["eyeb"] = {0, 56, 2, 3, 1, 2, 0, 20}
		},
		["ba20_buturi01"] = {
			frames = 71,
			["eyea"] = {0, 4, 1, 1, 2, 1, 1, 1, 3, 40, 0, 1, 2, 2, 1, 2, 0, 19},
			["eyeb"] = {0, 12, 4, 2, 0, 1, 1, 1, 2, 7, 0, 12, 5, 12, 1, 1, 2, 7, 0, 16},
			["eyec"] = {0, 7, 4, 9, 0, 5, 2, 24, 0, 4, 4, 6, 0, 16}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eyea"] = {0, 1, 1, 1, 4, 6, 0, 13},
			["eyeb"] = {0, 1, 4, 1, 1, 1, 2, 10, 1, 1, 0, 7},
			["eyec"] = {0, 3, 1, 1, 2, 8, 1, 1, 0, 8}
		},
		["ba41_down01"] = {
			frames = 51,
			["eyea"] = {0, 3, 4, 48},
			["eyeb"] = {0, 18, 2, 33},
			["eyec"] = {0, 13, 2, 38}
		},
		["eye01"] = {
			frames = 81,
			["eyea"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["eyeb"] = {0, 10, 1, 10, 2, 10, 0, 51},
			["eyec"] = {0, 10, 1, 10, 2, 10, 0, 51}
		},
		["kw30_hate01"] = {
			frames = 51,
			["eyea"] = {0, 2, 3, 33, 0, 1, 2, 2, 1, 2, 0, 11}
		},
		["kw32_happyB01"] = {
			frames = 61,
			["eyea"] = {0, 5, 5, 48, 0, 8}
		}
	}
}

