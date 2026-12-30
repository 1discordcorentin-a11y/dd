-- oink.industries
-- lua source: lua/aeris_swsh/eyes/libegon.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/libegon.mdl",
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
			["eye"] = {2, 5, 0, 16}
		},
		["ba02_roar01"] = {
			frames = 141,
			["eye"] = {0, 3, 3, 101, 2, 6, 1, 2, 0, 29}
		},
		["ba10_waitB01"] = {
			frames = 53,
			["eye"] = {0, 3, 2, 10, 0, 40}
		},
		["ba20_buturi01"] = {
			frames = 57,
			["eye"] = {0, 3, 3, 41, 2, 4, 0, 9}
		},
		["ba21_tokusyu01"] = {
			frames = 71,
			["eye"] = {0, 2, 3, 50, 2, 4, 0, 15}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {4, 18, 1, 1, 0, 2}
		},
		["ba41_down01"] = {
			frames = 51,
			["eye"] = {0, 3, 4, 48}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 61,
			["eye"] = {0, 2, 4, 8, 3, 43, 2, 4, 0, 4}
		},
		["kw32_happyB01"] = {
			frames = 51,
			["eye"] = {0, 8, 5, 37, 1, 1, 0, 5}
		},
		["kw50_eatC01"] = {
			frames = 21,
			["eye"] = {0, 6, 2, 4, 0, 11}
		}
	}
}

