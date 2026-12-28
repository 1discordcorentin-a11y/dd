-- oink.industries
-- lua source: lua/aeris_swsh/eyes/baggaid.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/baggaid.mdl",
	blink = {1, 1, 2, 2, 2, 1, 1},
	blinkFps = 30,
	sequences = {
		["Jump"] = "ba01_landB01",
		["Jump_AR2"] = "ba01_landB01",
		["Jump_CAMERA"] = "ba01_landB01",
		["Jump_CROSSBOW"] = "ba01_landB01",
		["Jump_DUEL"] = "ba01_landB01",
		["Jump_FIST"] = "ba01_landB01",
		["Jump_GRENADE"] = "ba01_landB01",
		["Jump_KNIFE"] = "ba01_landB01",
		["Jump_MELEE"] = "ba01_landB01",
		["Jump_MELEE2"] = "ba01_landB01",
		["Jump_PASSIVE"] = "ba01_landB01",
		["Jump_PHYSGUN"] = "ba01_landB01",
		["Jump_PISTOL"] = "ba01_landB01",
		["Jump_REVOLVER"] = "ba01_landB01",
		["Jump_RPG"] = "ba01_landB01",
		["Jump_SHOTGUN"] = "ba01_landB01",
		["Jump_SLAM"] = "ba01_landB01",
		["Jump_SMG1"] = "ba01_landB01",
		["attack_AR1"] = "ba21_tokusyu01",
		["attack_FIST"] = "ba20_buturi01",
		["battle_idle"] = "ba10_waitB01",
		["battle_idle4"] = "ba02_roar01",
		["m_fall_vertical_loop"] = "ba01_landB01"
	},
	anims = {
		["ba01_landA01"] = {
			frames = 26,
			["leye"] = {0, 1, 2, 3, 3, 22},
			["reye"] = {0, 1, 2, 3, 3, 22}
		},
		["ba01_landB01"] = {
			frames = 16,
			["leye"] = {3, 16},
			["reye"] = {3, 16}
		},
		["ba01_landC01"] = {
			frames = 26,
			["leye"] = {3, 8, 2, 3, 0, 15},
			["reye"] = {3, 8, 2, 3, 0, 15}
		},
		["ba02_roar01"] = {
			frames = 181,
			["leye"] = {0, 20, 2, 4, 3, 124, 2, 4, 1, 2, 0, 27},
			["reye"] = {0, 20, 2, 4, 3, 124, 2, 4, 1, 2, 0, 27}
		},
		["ba10_waitB01"] = {
			frames = 101,
			["leye"] = {0, 13, 2, 3, 0, 56, 2, 3, 0, 26},
			["reye"] = {0, 13, 2, 3, 0, 56, 2, 3, 0, 26}
		},
		["ba20_buturi01"] = {
			frames = 61,
			["leye"] = {0, 2, 2, 2, 3, 34, 2, 3, 0, 20},
			["reye"] = {0, 2, 2, 2, 3, 34, 2, 3, 0, 20}
		},
		["ba21_tokusyu01"] = {
			frames = 61,
			["leye"] = {0, 10, 2, 2, 3, 32, 2, 3, 0, 14},
			["reye"] = {0, 10, 2, 2, 3, 32, 2, 3, 0, 14}
		},
		["ba30_damageS01"] = {
			frames = 21,
			["leye"] = {4, 14, 0, 7},
			["reye"] = {4, 14, 0, 7}
		},
		["ba41_down01"] = {
			frames = 51,
			["leye"] = {0, 2, 2, 2, 1, 1, 4, 46},
			["reye"] = {0, 2, 2, 2, 1, 1, 4, 46}
		},
		["eye01"] = {
			frames = 81,
			["leye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11},
			["reye"] = {0, 10, 1, 10, 2, 10, 4, 10, 3, 10, 5, 10, 6, 10, 7, 11}
		},
		["kw20_drowseA01"] = {
			frames = 31,
			["leye"] = {0, 2, 2, 3, 0, 6, 2, 20},
			["reye"] = {0, 2, 2, 3, 0, 6, 2, 20}
		},
		["kw20_drowseB01"] = {
			frames = 61,
			["leye"] = {2, 61},
			["reye"] = {2, 61}
		},
		["kw20_drowseC01"] = {
			frames = 61,
			["leye"] = {2, 3, 3, 23, 2, 2, 1, 1, 4, 10, 2, 3, 0, 19},
			["reye"] = {2, 3, 3, 23, 2, 2, 1, 1, 4, 10, 2, 3, 0, 19}
		},
		["kw30_hate01"] = {
			frames = 61,
			["leye"] = {0, 8, 2, 3, 3, 27, 2, 3, 0, 20},
			["reye"] = {0, 8, 2, 3, 3, 27, 2, 3, 0, 20}
		},
		["kw32_happyB01"] = {
			frames = 71,
			["leye"] = {0, 10, 2, 2, 1, 1, 5, 41, 2, 3, 0, 14},
			["reye"] = {0, 10, 2, 2, 1, 1, 5, 41, 2, 3, 0, 14}
		},
		["kw36_mad01"] = {
			frames = 51,
			["leye"] = {0, 1, 2, 3, 3, 30, 2, 2, 1, 2, 0, 13},
			["reye"] = {0, 1, 2, 3, 3, 30, 2, 2, 1, 2, 0, 13}
		},
		["kw50_eatC01"] = {
			frames = 21,
			["leye"] = {0, 7, 2, 3, 0, 11},
			["reye"] = {0, 7, 2, 3, 0, 11}
		}
	}
}

