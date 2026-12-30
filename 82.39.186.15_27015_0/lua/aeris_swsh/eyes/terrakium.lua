-- oink.industries
-- lua source: lua/aeris_swsh/eyes/terrakium.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/terrakium.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 171,
			["eye"] = {0, 28, 1, 2, 2, 6, 1, 2, 0, 90, 1, 2, 2, 6, 1, 2, 0, 33}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {2, 10, 0, 11}
		},
		["ba41_down01"] = {
			frames = 61,
			["eye"] = {0, 21, 2, 40}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 3, 10, 4, 10, 5, 10, 6, 10, 7, 11}
		}
	}
}

