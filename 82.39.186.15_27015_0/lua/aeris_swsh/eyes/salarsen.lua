-- oink.industries
-- lua source: lua/aeris_swsh/eyes/salarsen.lua
-- Généré par export.py (swsh_pkm) : expressions des yeux SwSh, case d'atlas = $frame du VTF des yeux
return {
	model = "models/aeris/swsh/salarsen.mdl",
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
		["battle_idle4"] = "ba02_roar01",
		["m_fall_vertical_loop"] = "ba01_landB01"
	},
	anims = {
		["ba01_landA01"] = {
			frames = 31,
			["leye"] = {2, 10, 1, 2, 3, 19},
			["reye"] = {2, 10, 1, 2, 3, 19}
		},
		["ba01_landB01"] = {
			frames = 41,
			["leye"] = {3, 41},
			["reye"] = {3, 41}
		},
		["ba01_landC01"] = {
			frames = 41,
			["leye"] = {3, 26, 2, 4, 1, 2, 0, 9},
			["reye"] = {3, 26, 2, 4, 1, 2, 0, 9}
		},
		["ba02_roar01"] = {
			frames = 181,
			["leye"] = {0, 10, 2, 4, 1, 2, 3, 144, 2, 4, 1, 2, 0, 15},
			["reye"] = {0, 10, 2, 4, 1, 2, 3, 144, 2, 4, 1, 2, 0, 15}
		},
		["ba20_buturi01"] = {
			frames = 171,
			["leye"] = {0, 152, 2, 6, 1, 2, 0, 11},
			["reye"] = {0, 152, 2, 6, 1, 2, 0, 11}
		},
		["ba21_tokusyu01"] = {
			frames = 161,
			["leye"] = {0, 4, 3, 82, 2, 6, 1, 2, 0, 40, 2, 8, 1, 2, 0, 17},
			["reye"] = {0, 4, 3, 82, 2, 6, 1, 2, 0, 40, 2, 8, 1, 2, 0, 17}
		},
		["ba30_damageS01"] = {
			frames = 41,
			["leye"] = {3, 30, 2, 4, 1, 2, 0, 5},
			["reye"] = {3, 30, 2, 4, 1, 2, 0, 5}
		},
		["ba41_down01"] = {
			frames = 101,
			["leye"] = {0, 4, 4, 97},
			["reye"] = {0, 4, 4, 97}
		},
		["cm10_bawait_fiwait01"] = {
			frames = 81,
			["leye"] = {0, 8, 2, 6, 1, 2, 0, 65},
			["reye"] = {0, 8, 2, 6, 1, 2, 0, 65}
		},
		["cm10_fiwait_bawait01"] = {
			frames = 65,
			["leye"] = {0, 16, 2, 6, 1, 2, 0, 41},
			["reye"] = {0, 16, 2, 6, 1, 2, 0, 41}
		},
		["eye01"] = {
			frames = 161,
			["leye"] = {0, 20, 1, 20, 2, 20, 4, 20, 3, 20, 5, 20, 6, 20, 7, 21},
			["reye"] = {0, 20, 1, 20, 2, 20, 4, 20, 3, 20, 5, 20, 6, 20, 7, 21}
		},
		["kw20_drowseA01"] = {
			frames = 61,
			["leye"] = {0, 10, 1, 50, 2, 1},
			["reye"] = {0, 10, 1, 50, 2, 1}
		},
		["kw20_drowseB01"] = {
			frames = 121,
			["leye"] = {2, 121},
			["reye"] = {2, 121}
		},
		["kw20_drowseC01"] = {
			frames = 121,
			["leye"] = {2, 8, 1, 36, 2, 66, 1, 2, 0, 9},
			["reye"] = {2, 8, 1, 36, 2, 66, 1, 2, 0, 9}
		},
		["kw30_hate01"] = {
			frames = 121,
			["leye"] = {0, 80, 2, 14, 1, 2, 0, 25},
			["reye"] = {0, 80, 2, 14, 1, 2, 0, 25}
		},
		["kw32_happyB01"] = {
			frames = 101,
			["leye"] = {0, 4, 5, 10, 1, 2, 0, 42, 2, 4, 1, 2, 0, 37},
			["reye"] = {0, 4, 5, 10, 1, 2, 0, 42, 2, 4, 1, 2, 0, 37}
		},
		["kw33_moveC01"] = {
			frames = 181,
			["leye"] = {0, 160, 2, 4, 1, 2, 0, 15},
			["reye"] = {0, 160, 2, 4, 1, 2, 0, 15}
		},
		["kw36_mad01"] = {
			frames = 101,
			["leye"] = {0, 4, 3, 86, 2, 4, 1, 2, 0, 5},
			["reye"] = {0, 4, 3, 86, 2, 4, 1, 2, 0, 5}
		},
		["kw50_eatC01"] = {
			frames = 41,
			["leye"] = {0, 20, 2, 4, 1, 2, 0, 15},
			["reye"] = {0, 20, 2, 4, 1, 2, 0, 15}
		}
	}
}

