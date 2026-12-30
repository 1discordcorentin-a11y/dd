-- oink.industries
-- lua source: lua/aeris_swsh/eyes/wailord.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/wailord.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_FIST"] = "ba20_buturi01"
	},
	anims = {
		["ba20_buturi01"] = {
			frames = 91,
			["leye"] = {0, 11, 3, 36, 0, 1, 2, 3, 0, 40},
			["reye"] = {0, 11, 3, 36, 0, 1, 2, 3, 0, 40}
		},
		["ba30_damageS01"] = {
			frames = 31,
			["leye"] = {0, 2, 1, 1, 4, 21, 1, 1, 0, 6},
			["reye"] = {0, 2, 1, 1, 4, 21, 1, 1, 0, 6}
		},
		["ba41_down01"] = {
			frames = 61,
			["leye"] = {0, 12, 1, 1, 4, 48},
			["reye"] = {0, 12, 1, 1, 4, 48}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw20_drowseA01"] = {
			frames = 41,
			["leye"] = {0, 35, 1, 2, 2, 4},
			["reye"] = {0, 35, 1, 2, 2, 4}
		},
		["kw20_drowseB01"] = {
			frames = 161,
			["leye"] = {2, 161},
			["reye"] = {2, 161}
		},
		["kw20_drowseC01"] = {
			frames = 121,
			["leye"] = {2, 12, 0, 4, 1, 1, 2, 1, 1, 1, 0, 102},
			["reye"] = {2, 12, 0, 4, 1, 1, 2, 1, 1, 1, 0, 102}
		}
	}
}

