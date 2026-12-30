-- oink.industries
-- lua source: lua/aeris_swsh/eyes/mammochon.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/mammochon.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle"] = "ba10_waitB01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba01_landA01"] = {
			frames = 16,
			["eye"] = {2, 4, 0, 12}
		},
		["ba01_landC01"] = {
			frames = 26,
			["eye"] = {0, 16, 2, 4, 0, 6}
		},
		["ba02_roar01"] = {
			frames = 181,
			["eye"] = {0, 6, 3, 147, 2, 6, 1, 2, 0, 20}
		},
		["ba10_waitB01"] = {
			frames = 71,
			["eye"] = {0, 3, 3, 53, 2, 4, 0, 11}
		},
		["ba20_buturi01"] = {
			frames = 81,
			["eye"] = {0, 3, 3, 66, 2, 4, 0, 8}
		},
		["ba21_tokusyu01"] = {
			frames = 81,
			["eye"] = {0, 3, 3, 56, 2, 4, 0, 18}
		},
		["ba30_damageS01"] = {
			frames = 31,
			["eye"] = {0, 1, 4, 16, 0, 14}
		},
		["ba41_down01"] = {
			frames = 56,
			["eye"] = {0, 3, 4, 53}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw30_hate01"] = {
			frames = 71,
			["eye"] = {0, 3, 3, 54, 2, 4, 0, 10}
		},
		["kw32_happyB01"] = {
			frames = 61,
			["eye"] = {0, 2, 5, 44, 2, 4, 0, 11}
		},
		["kw50_eatA01"] = {
			frames = 6,
			["eye"] = {0, 3, 5, 3}
		},
		["kw50_eatB01"] = {
			frames = 21,
			["eye"] = {5, 21}
		},
		["kw50_eatC01"] = {
			frames = 21,
			["eye"] = {5, 14, 0, 7}
		}
	}
}

