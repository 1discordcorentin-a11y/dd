-- oink.industries
-- lua source: lua/aeris_swsh/eyes/seleroc.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/seleroc.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_land01"] = {
			frames = 21,
			["eye"] = {2, 2, 0, 19}
		},
		["ba02_roar01"] = {
			frames = 181,
			["eye"] = {0, 24, 1, 4, 2, 18, 3, 96, 2, 12, 1, 4, 0, 23}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {2, 11, 0, 10}
		},
		["ba41_down01"] = {
			frames = 51,
			["eye"] = {0, 4, 2, 47}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 3, 10, 4, 10, 5, 10, 6, 10, 7, 11}
		}
	}
}

