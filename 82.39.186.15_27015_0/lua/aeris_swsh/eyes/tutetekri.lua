-- oink.industries
-- lua source: lua/aeris_swsh/eyes/tutetekri.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/tutetekri.mdl",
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
			frames = 31,
			["eye"] = {2, 25, 0, 6}
		},
		["ba02_roar01"] = {
			frames = 181,
			["eye"] = {0, 36, 3, 111, 0, 34}
		},
		["ba10_waitB01"] = {
			frames = 161,
			["eye"] = {0, 104, 1, 2, 2, 5, 1, 2, 0, 6, 1, 2, 2, 5, 1, 2, 0, 33}
		},
		["ba20_buturi01"] = {
			frames = 153,
			["eye"] = {0, 15, 3, 98, 0, 40}
		},
		["ba21_tokusyu01"] = {
			frames = 171,
			["eye"] = {0, 28, 1, 2, 3, 77, 1, 2, 0, 62}
		},
		["ba30_damageS01"] = {
			frames = 61,
			["eye"] = {4, 43, 1, 2, 0, 16}
		},
		["ba41_down01"] = {
			frames = 101,
			["eye"] = {0, 2, 5, 66, 3, 33}
		},
		["eye01"] = {
			frames = 161,
			["eye"] = {0, 20, 1, 20, 2, 20, 4, 20, 3, 20, 6, 20, 5, 20, 7, 21}
		},
		["kw20_drowseA01"] = {
			frames = 61,
			["eye"] = {0, 27, 2, 34}
		},
		["kw20_drowseB01"] = {
			frames = 141,
			["eye"] = {2, 141}
		},
		["kw20_drowseC01"] = {
			frames = 161,
			["eye"] = {2, 114, 0, 47}
		},
		["kw30_hate01"] = {
			frames = 121,
			["eye"] = {0, 1, 1, 2, 5, 99, 0, 19}
		},
		["kw32_happyB01"] = {
			frames = 161,
			["eye"] = {0, 30, 6, 91, 0, 40}
		}
	}
}

