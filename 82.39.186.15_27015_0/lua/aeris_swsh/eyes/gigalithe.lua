-- oink.industries
-- lua source: lua/aeris_swsh/eyes/gigalithe.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/gigalithe.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 181,
			["eye"] = {0, 20, 1, 2, 2, 14, 3, 81, 1, 2, 2, 11, 0, 51}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {2, 18, 0, 3}
		},
		["ba41_down01"] = {
			frames = 51,
			["eye"] = {0, 8, 2, 43}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		}
	}
}

