-- oink.industries
-- lua source: lua/aeris_swsh/eyes/tygnon.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/tygnon.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 161,
			["leye"] = {0, 18, 1, 2, 2, 18, 1, 2, 3, 86, 2, 4, 0, 31},
			["reye"] = {0, 18, 1, 2, 2, 18, 1, 2, 3, 86, 2, 4, 0, 31}
		},
		["ba20_buturi01"] = {
			frames = 46,
			["leye"] = {0, 6, 3, 24, 1, 1, 4, 2, 1, 1, 0, 12},
			["reye"] = {0, 6, 3, 24, 1, 1, 4, 2, 1, 1, 0, 12}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {4, 10, 1, 3, 3, 5, 0, 3},
			["reye"] = {4, 10, 1, 3, 3, 5, 0, 3}
		},
		["ba41_down01"] = {
			frames = 51,
			["leye"] = {0, 9, 1, 1, 4, 41},
			["reye"] = {0, 9, 1, 1, 4, 41}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 61,
			["leye"] = {0, 1, 4, 3, 1, 2, 3, 44, 1, 1, 4, 1, 0, 9},
			["reye"] = {0, 1, 4, 3, 1, 2, 3, 44, 1, 1, 4, 1, 0, 9}
		}
	}
}

