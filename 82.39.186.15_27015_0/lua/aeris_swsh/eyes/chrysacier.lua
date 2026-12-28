-- oink.industries
-- lua source: lua/aeris_swsh/eyes/chrysacier.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/chrysacier.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle4"] = "ba02_roar01"
	},
	anims = {
		["ba02_roar01"] = {
			frames = 141,
			["eye"] = {0, 14, 1, 4, 2, 22, 3, 86, 2, 10, 0, 5}
		},
		["ba20_buturi01"] = {
			frames = 41,
			["eye"] = {0, 4, 1, 2, 2, 2, 3, 23, 0, 10}
		},
		["ba21_tokusyu01"] = {
			frames = 48,
			["eye"] = {0, 7, 1, 2, 2, 11, 3, 20, 2, 5, 0, 3}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["eye"] = {0, 2, 1, 1, 4, 10, 0, 8}
		},
		["ba41_down01"] = {
			frames = 56,
			["eye"] = {0, 7, 1, 2, 2, 47}
		},
		["eye01"] = {
			frames = 81,
			["eye"] = {0, 10, 1, 10, 2, 10, 0, 51}
		},
		["kw20_drowseC01"] = {
			frames = 61,
			["eye"] = {0, 3, 2, 2, 0, 56}
		}
	}
}

