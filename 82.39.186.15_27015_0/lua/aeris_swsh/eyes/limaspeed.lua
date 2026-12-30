-- oink.industries
-- lua source: lua/aeris_swsh/eyes/limaspeed.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/limaspeed.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 131,
			["leye"] = {0, 4, 1, 4, 2, 20, 0, 103},
			["reye"] = {0, 4, 1, 4, 2, 20, 0, 103}
		},
		["ba20_buturi01"] = {
			frames = 51,
			["leye"] = {0, 11, 3, 28, 1, 2, 2, 3, 1, 2, 0, 5},
			["reye"] = {0, 11, 3, 28, 1, 2, 2, 3, 1, 2, 0, 5}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {4, 17, 1, 1, 0, 3},
			["reye"] = {4, 17, 1, 1, 0, 3}
		},
		["ba41_down01"] = {
			frames = 51,
			["leye"] = {0, 6, 1, 2, 4, 43},
			["reye"] = {0, 6, 1, 2, 4, 43}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 61,
			["leye"] = {0, 13, 1, 1, 2, 1, 3, 39, 2, 4, 0, 3},
			["reye"] = {0, 13, 1, 1, 2, 1, 3, 39, 2, 4, 0, 3}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["leye"] = {0, 4, 1, 1, 5, 40, 1, 1, 0, 5},
			["reye"] = {0, 4, 1, 1, 5, 40, 1, 1, 0, 5}
		}
	}
}

