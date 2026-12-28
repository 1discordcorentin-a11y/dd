-- oink.industries
-- lua source: lua/aeris_swsh/eyes/crustabri.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/crustabri.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle"] = "ba10_waitB01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_land01"] = {
			frames = 21,
			["eye"] = {0, 2, 2, 2, 1, 2, 0, 15}
		},
		["ba02_roar01"] = {
			frames = 141,
			["eye"] = {0, 6, 1, 4, 2, 26, 1, 4, 0, 74, 1, 4, 2, 4, 1, 4, 0, 15}
		},
		["ba10_waitB01"] = {
			frames = 115,
			["eye"] = {0, 97, 1, 2, 2, 2, 1, 2, 0, 12}
		},
		["ba20_buturi01"] = {
			frames = 74,
			["eye"] = {0, 26, 3, 38, 0, 10}
		},
		["ba21_tokusyu01"] = {
			frames = 71,
			["eye"] = {0, 3, 1, 2, 2, 13, 1, 2, 0, 37, 1, 2, 2, 2, 1, 2, 0, 8}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {0, 6, 4, 10, 1, 2, 0, 3}
		},
		["ba41_down01"] = {
			frames = 53,
			["eye"] = {0, 3, 1, 2, 4, 48}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 64,
			["eye"] = {0, 2, 3, 42, 1, 2, 2, 1, 1, 1, 0, 16}
		},
		["kw32_happyB01"] = {
			frames = 53,
			["eye"] = {0, 3, 1, 2, 5, 41, 1, 3, 0, 4}
		}
	}
}

