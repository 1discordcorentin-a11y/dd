-- oink.industries
-- lua source: lua/aeris_swsh/eyes/dolman.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/dolman.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 181,
			["eye"] = {0, 26, 1, 4, 2, 30, 3, 82, 1, 4, 2, 14, 0, 21}
		},
		["ba20_buturi01"] = {
			frames = 181,
			["eye"] = {0, 10, 2, 10, 1, 4, 3, 98, 2, 17, 0, 42}
		},
		["ba21_tokusyu01"] = {
			frames = 131,
			["eye"] = {0, 24, 1, 4, 2, 8, 3, 46, 1, 4, 2, 12, 0, 33}
		},
		["ba30_damageS01"] = {
			frames = 61,
			["eye"] = {0, 6, 4, 26, 1, 2, 0, 27}
		},
		["ba41_down01"] = {
			frames = 91,
			["eye"] = {0, 14, 5, 26, 4, 51}
		},
		["eye01"] = {
			frames = 161,
			["eye"] = {0, 20, 1, 20, 2, 20, 4, 20, 3, 20, 6, 20, 5, 20, 7, 21}
		},
		["kw30_hate01"] = {
			frames = 121,
			["eye"] = {0, 25, 5, 67, 0, 29}
		},
		["kw32_happyB01"] = {
			frames = 151,
			["eye"] = {0, 40, 6, 102, 0, 9}
		},
		["kw33_moveC01"] = {
			frames = 181,
			["eye"] = {0, 48, 6, 112, 0, 21}
		},
		["kw36_mad01"] = {
			frames = 121,
			["eye"] = {0, 22, 3, 78, 0, 21}
		}
	}
}

