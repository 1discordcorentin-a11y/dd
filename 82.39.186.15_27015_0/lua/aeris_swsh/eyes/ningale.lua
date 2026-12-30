-- oink.industries
-- lua source: lua/aeris_swsh/eyes/ningale.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/ningale.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landC01"] = {
			frames = 21,
			["eye"] = {0, 7, 2, 2, 1, 3, 0, 9}
		},
		["ba02_roar01"] = {
			frames = 151,
			["eye"] = {0, 34, 2, 8, 1, 2, 0, 107}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {0, 2, 2, 7, 1, 3, 0, 9}
		},
		["ba41_down01"] = {
			frames = 51,
			["eye"] = {0, 18, 2, 33}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 3, 10, 0, 41}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["eye"] = {0, 43, 2, 3, 0, 5}
		},
		["kw50_eatC01"] = {
			frames = 21,
			["eye"] = {0, 10, 2, 1, 1, 2, 0, 8}
		}
	}
}

