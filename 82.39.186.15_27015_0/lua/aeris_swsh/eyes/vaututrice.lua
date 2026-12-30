-- oink.industries
-- lua source: lua/aeris_swsh/eyes/vaututrice.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/vaututrice.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_land01"] = {
			frames = 26,
			["leye"] = {2, 1, 0, 25},
			["reye"] = {2, 1, 0, 25}
		},
		["ba02_roar01"] = {
			frames = 165,
			["leye"] = {0, 22, 2, 24, 3, 84, 0, 35},
			["reye"] = {0, 22, 2, 24, 3, 84, 0, 35}
		},
		["ba20_buturi01"] = {
			frames = 71,
			["leye"] = {0, 58, 2, 3, 0, 10},
			["reye"] = {0, 58, 2, 3, 0, 10}
		},
		["ba21_tokusyu01"] = {
			frames = 71,
			["leye"] = {0, 8, 3, 51, 2, 3, 0, 9},
			["reye"] = {0, 8, 3, 51, 2, 3, 0, 9}
		},
		["ba30_damageS01"] = {
			frames = 26,
			["leye"] = {0, 1, 4, 11, 1, 1, 0, 13},
			["reye"] = {0, 1, 4, 11, 1, 1, 0, 13}
		},
		["ba41_down01"] = {
			frames = 51,
			["leye"] = {0, 1, 4, 50},
			["reye"] = {0, 1, 4, 50}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 71,
			["leye"] = {0, 2, 2, 1, 3, 45, 2, 3, 0, 20},
			["reye"] = {0, 2, 2, 1, 3, 45, 2, 3, 0, 20}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["leye"] = {0, 3, 2, 3, 0, 45},
			["reye"] = {0, 3, 2, 3, 0, 45}
		}
	}
}

