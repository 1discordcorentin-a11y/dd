-- oink.industries
-- lua source: lua/aeris_swsh/eyes/ixon.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/ixon.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["battle_idle"] = "ba10_waitB01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landA01"] = {
			frames = 31,
			["leye"] = {2, 5, 1, 3, 0, 23},
			["reye"] = {2, 5, 1, 3, 0, 23}
		},
		["ba02_roar01"] = {
			frames = 171,
			["leye"] = {0, 25, 1, 5, 2, 16, 3, 84, 1, 6, 2, 19, 0, 16},
			["reye"] = {0, 25, 1, 5, 2, 16, 3, 84, 1, 6, 2, 19, 0, 16}
		},
		["ba10_waitB01"] = {
			frames = 91,
			["leye"] = {0, 54, 1, 4, 2, 12, 0, 21},
			["reye"] = {0, 54, 1, 4, 2, 12, 0, 21}
		},
		["ba41_down01"] = {
			frames = 101,
			["leye"] = {0, 22, 1, 4, 2, 4, 4, 22, 5, 49},
			["reye"] = {0, 22, 1, 4, 2, 4, 4, 22, 5, 49}
		},
		["eye01"] = {
			frames = 161,
			["leye"] = {0, 20, 1, 20, 2, 20, 5, 20, 3, 20, 6, 20, 4, 20, 7, 21},
			["reye"] = {0, 20, 1, 20, 2, 20, 5, 20, 3, 20, 6, 20, 4, 20, 7, 21}
		},
		["kw20_drowseA01"] = {
			frames = 61,
			["leye"] = {0, 9, 1, 31, 2, 21},
			["reye"] = {0, 9, 1, 31, 2, 21}
		},
		["kw20_drowseB01"] = {
			frames = 121,
			["leye"] = {2, 121},
			["reye"] = {2, 121}
		},
		["kw20_drowseC01"] = {
			frames = 121,
			["leye"] = {2, 5, 0, 116},
			["reye"] = {2, 5, 0, 116}
		},
		["kw30_hate01"] = {
			frames = 121,
			["leye"] = {0, 10, 2, 14, 1, 16, 0, 81},
			["reye"] = {0, 10, 2, 14, 1, 16, 0, 81}
		},
		["kw32_happyB01"] = {
			frames = 81,
			["leye"] = {0, 10, 2, 16, 3, 34, 2, 6, 0, 15},
			["reye"] = {0, 10, 2, 16, 3, 34, 2, 6, 0, 15}
		},
		["kw36_mad01"] = {
			frames = 121,
			["leye"] = {0, 50, 1, 4, 2, 9, 0, 58},
			["reye"] = {0, 50, 1, 4, 2, 9, 0, 58}
		},
		["kw50_eatC01"] = {
			frames = 41,
			["leye"] = {0, 9, 1, 3, 2, 8, 0, 21},
			["reye"] = {0, 9, 1, 3, 2, 8, 0, 21}
		}
	}
}

