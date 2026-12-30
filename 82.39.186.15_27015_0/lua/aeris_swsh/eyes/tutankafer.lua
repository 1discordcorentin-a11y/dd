-- oink.industries
-- lua source: lua/aeris_swsh/eyes/tutankafer.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/tutankafer.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle"] = "ba10_waitB01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 161,
			["eye"] = {0, 4, 1, 2, 3, 118, 1, 2, 0, 35}
		},
		["ba10_waitB01"] = {
			frames = 161,
			["eye"] = {0, 20, 1, 2, 2, 6, 1, 2, 0, 131}
		},
		["ba20_buturi01"] = {
			frames = 113,
			["eye"] = {0, 20, 3, 88, 0, 5}
		},
		["ba21_tokusyu01"] = {
			frames = 121,
			["eye"] = {0, 20, 3, 96, 0, 5}
		},
		["ba30_damageS01"] = {
			frames = 41,
			["eye"] = {4, 34, 1, 2, 0, 5}
		},
		["ba41_down01"] = {
			frames = 121,
			["eye"] = {0, 1, 4, 120}
		},
		["eye01"] = {
			frames = 161,
			["eye"] = {0, 20, 1, 20, 2, 20, 4, 20, 3, 20, 5, 20, 6, 20, 7, 21}
		},
		["kw20_drowseA01"] = {
			frames = 61,
			["eye"] = {0, 18, 1, 2, 2, 41}
		},
		["kw20_drowseB01"] = {
			frames = 201,
			["eye"] = {2, 201}
		},
		["kw20_drowseC01"] = {
			frames = 121,
			["eye"] = {2, 24, 1, 4, 0, 18, 1, 2, 2, 62, 1, 2, 0, 9}
		},
		["kw30_hate01"] = {
			frames = 121,
			["eye"] = {0, 4, 3, 96, 0, 21}
		},
		["kw32_happyB01"] = {
			frames = 111,
			["eye"] = {0, 4, 5, 80, 0, 27}
		},
		["kw33_moveC01"] = {
			frames = 161,
			["eye"] = {0, 10, 5, 140, 0, 11}
		},
		["kw36_mad01"] = {
			frames = 101,
			["eye"] = {0, 4, 1, 2, 3, 86, 1, 2, 0, 7}
		}
	}
}

