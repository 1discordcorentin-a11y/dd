-- oink.industries
-- lua source: lua/aeris_swsh/eyes/onix.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/onix.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landA01"] = {
			frames = 16,
			["leye"] = {2, 5, 0, 11},
			["reye"] = {2, 5, 0, 11}
		},
		["ba02_roar01"] = {
			frames = 173,
			["leye"] = {0, 29, 1, 2, 2, 9, 1, 3, 3, 75, 1, 2, 2, 6, 1, 2, 0, 45},
			["reye"] = {0, 29, 1, 2, 2, 9, 1, 3, 3, 75, 1, 2, 2, 6, 1, 2, 0, 45}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {4, 11, 0, 10},
			["reye"] = {4, 11, 0, 10}
		},
		["ba41_down01"] = {
			frames = 53,
			["leye"] = {0, 1, 4, 52},
			["reye"] = {0, 1, 4, 52}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 61,
			["leye"] = {0, 5, 3, 55, 0, 1},
			["reye"] = {0, 5, 3, 55, 0, 1}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["leye"] = {0, 36, 2, 3, 0, 12},
			["reye"] = {0, 36, 2, 3, 0, 12}
		}
	}
}

