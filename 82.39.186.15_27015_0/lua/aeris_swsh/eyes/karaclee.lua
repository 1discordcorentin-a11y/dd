-- oink.industries
-- lua source: lua/aeris_swsh/eyes/karaclee.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/karaclee.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 175,
			["leye"] = {0, 37, 2, 4, 1, 2, 3, 86, 2, 4, 1, 2, 0, 40},
			["reye"] = {0, 37, 2, 4, 1, 2, 3, 86, 2, 4, 1, 2, 0, 40}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {4, 10, 0, 11},
			["reye"] = {4, 10, 0, 11}
		},
		["ba41_down01"] = {
			frames = 51,
			["leye"] = {0, 10, 4, 41},
			["reye"] = {0, 10, 4, 41}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 21},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 21}
		}
	}
}

