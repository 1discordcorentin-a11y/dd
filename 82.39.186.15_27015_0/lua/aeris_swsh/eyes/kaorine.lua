-- oink.industries
-- lua source: lua/aeris_swsh/eyes/kaorine.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/kaorine.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01"
	},
	anims = {
		["ba01_land01"] = {
			frames = 21,
			["eye"] = {2, 16, 0, 5}
		},
		["ba20_buturi01"] = {
			frames = 71,
			["eye"] = {0, 54, 2, 12, 0, 5}
		},
		["ba21_tokusyu01"] = {
			frames = 61,
			["eye"] = {0, 4, 2, 12, 0, 45}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {0, 2, 3, 13, 0, 6}
		},
		["ba41_down01"] = {
			frames = 56,
			["eye"] = {0, 2, 3, 54}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 3, 10, 4, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["eye"] = {0, 8, 5, 32, 0, 11}
		}
	}
}

