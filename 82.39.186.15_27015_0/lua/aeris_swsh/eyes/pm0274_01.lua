-- oink.industries
-- lua source: lua/aeris_swsh/eyes/pm0274_01.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/pm0274_01.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landA01"] = {
			frames = 16,
			["leye"] = {2, 1, 0, 15},
			["reye"] = {2, 1, 0, 15}
		},
		["ba02_roar01"] = {
			frames = 141,
			["leye"] = {0, 124, 2, 4, 0, 13},
			["reye"] = {0, 124, 2, 4, 0, 13}
		},
		["ba20_buturi01"] = {
			frames = 81,
			["leye"] = {0, 4, 3, 37, 2, 3, 0, 37},
			["reye"] = {0, 4, 3, 37, 2, 3, 0, 37}
		},
		["ba21_tokusyu01"] = {
			frames = 61,
			["leye"] = {0, 52, 2, 3, 0, 6},
			["reye"] = {0, 52, 2, 3, 0, 6}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {0, 1, 4, 12, 1, 1, 0, 7},
			["reye"] = {0, 1, 4, 12, 1, 1, 0, 7}
		},
		["ba41_down01"] = {
			frames = 51,
			["leye"] = {0, 1, 4, 50},
			["reye"] = {0, 1, 4, 50}
		},
		["cm10_kwwait_bawait01"] = {
			frames = 35,
			["leye"] = {0, 20, 2, 4, 1, 2, 0, 9},
			["reye"] = {0, 20, 2, 4, 1, 2, 0, 9}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 66,
			["leye"] = {0, 50, 2, 3, 0, 13},
			["reye"] = {0, 50, 2, 3, 0, 13}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["leye"] = {0, 4, 5, 40, 1, 1, 0, 6},
			["reye"] = {0, 4, 5, 40, 1, 1, 0, 6}
		}
	}
}

