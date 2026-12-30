-- oink.industries
-- lua source: lua/aeris_swsh/eyes/pm0461_01.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/pm0461_01.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["battle_idle"] = "ba10_waitB01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 181,
			["leye"] = {0, 12, 1, 2, 2, 26, 1, 2, 0, 139},
			["reye"] = {0, 12, 1, 2, 2, 26, 1, 2, 0, 139}
		},
		["ba10_waitB01"] = {
			frames = 61,
			["leye"] = {0, 53, 2, 4, 0, 4},
			["reye"] = {0, 53, 2, 4, 0, 4}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {3, 17, 1, 1, 0, 3},
			["reye"] = {3, 17, 1, 1, 0, 3}
		},
		["ba41_down01"] = {
			frames = 51,
			["leye"] = {0, 10, 3, 41},
			["reye"] = {0, 10, 3, 41}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 3, 10, 4, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 3, 10, 4, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw20_drowseA01"] = {
			frames = 31,
			["leye"] = {0, 11, 2, 20},
			["reye"] = {0, 11, 2, 20}
		},
		["kw20_drowseB01"] = {
			frames = 61,
			["leye"] = {2, 61},
			["reye"] = {2, 61}
		},
		["kw20_drowseC01"] = {
			frames = 61,
			["leye"] = {2, 3, 0, 24, 2, 33, 0, 1},
			["reye"] = {2, 3, 0, 24, 2, 33, 0, 1}
		},
		["kw30_hate01"] = {
			frames = 61,
			["leye"] = {0, 45, 2, 7, 0, 9},
			["reye"] = {0, 45, 2, 7, 0, 9}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["leye"] = {0, 11, 1, 1, 5, 33, 1, 1, 0, 5},
			["reye"] = {0, 11, 1, 1, 5, 33, 1, 1, 0, 5}
		},
		["kw33_moveC01"] = {
			frames = 91,
			["leye"] = {0, 2, 1, 1, 5, 11, 1, 1, 4, 66, 0, 1, 2, 4, 0, 5},
			["reye"] = {0, 2, 1, 1, 5, 11, 1, 1, 4, 66, 0, 1, 2, 4, 0, 5}
		}
	}
}

