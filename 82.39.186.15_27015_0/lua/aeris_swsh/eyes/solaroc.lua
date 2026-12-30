-- oink.industries
-- lua source: lua/aeris_swsh/eyes/solaroc.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/solaroc.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_land01"] = {
			frames = 21,
			["eye"] = {2, 1, 0, 20}
		},
		["ba02_roar01"] = {
			frames = 181,
			["eye"] = {0, 24, 2, 22, 3, 88, 4, 6, 2, 23, 0, 18}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {2, 11, 0, 10}
		},
		["ba41_down01"] = {
			frames = 51,
			["eye"] = {0, 3, 2, 48}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 5, 10, 6, 10, 7, 10, 3, 11}
		}
	}
}

