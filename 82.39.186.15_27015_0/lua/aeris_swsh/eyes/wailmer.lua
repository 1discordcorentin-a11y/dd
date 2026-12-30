-- oink.industries
-- lua source: lua/aeris_swsh/eyes/wailmer.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/wailmer.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 181,
			["eye"] = {0, 20, 2, 12, 3, 92, 1, 4, 2, 36, 1, 2, 0, 15}
		},
		["ba20_buturi01"] = {
			frames = 81,
			["eye"] = {0, 1, 3, 58, 2, 2, 0, 20}
		},
		["ba30_damageS01"] = {
			frames = 31,
			["eye"] = {0, 1, 4, 17, 0, 13}
		},
		["ba41_down01"] = {
			frames = 51,
			["eye"] = {0, 1, 4, 50}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 66,
			["eye"] = {0, 1, 3, 52, 2, 4, 0, 9}
		},
		["kw32_happyB01"] = {
			frames = 76,
			["eye"] = {0, 1, 5, 40, 0, 35}
		}
	}
}

