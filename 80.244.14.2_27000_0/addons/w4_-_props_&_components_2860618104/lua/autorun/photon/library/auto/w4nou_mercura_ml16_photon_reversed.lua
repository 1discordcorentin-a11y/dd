-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/w4nou_mercura_ml16_photon_reversed.lua
AddCSLuaFile()

local B = "BLUE"

local name = "Mercura ML16 Reversed"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/mercura_ml16.mdl"
COMPONENT.Lightbar = true
COMPONENT.Skin = 0
COMPONENT.Category = "Lightbar"
COMPONENT.Bodygroups = {}
COMPONENT.DefaultColors = {
	[1] = "BLUE",
	[2] = "AMBER",
}

COMPONENT.Meta = {
	gyro_main = {
		AngleOffset = 90,
		W = 1.75,
		H = 1.75,
		Sprite = "sprites/emv/small_led",
		WMult = 1.5,
		Scale = 1.5
    },
	traffic = {
		AngleOffset = 90,
		W = 4,
		H = 4,
		Sprite = "sprites/emv/square",
		WMult = 1.5,
		Scale = 1.5
    },
}

COMPONENT.Positions = {

	[1] = { Vector( 0.65, -30.45, 6.5 ), Angle( 0, 100, 0), "gyro_main" },
	[2] = { Vector( 1.85, -29.65, 6.5 ), Angle( 0, 145, 0 ), "gyro_main" },

	[3] = { Vector( 2.15, -28.1, 6.5 ), Angle( 0, 190, 0 ), "gyro_main" },
	[4] = { Vector( 1.3, -26.85, 6.5 ), Angle( 0, 230, 0 ), "gyro_main" },
	
	[5] = { Vector( -0.25, -26.55, 6.5 ), Angle( 0, -80, 0 ), "gyro_main" },
	[6] = { Vector( -1.45, -27.35, 6.5 ), Angle( 0, -35, 0 ), "gyro_main" },

	[7] = { Vector( -1.75, -28.85, 6.5 ), Angle( 0, 10, 0 ), "gyro_main" },
	[8] = { Vector( -1, -30.1, 6.5 ), Angle( 0, 60, 0), "gyro_main" },

	[9] = { Vector( 0.65, 30.45+0.20, 6.5 ), Angle( 0, -100, 0), "gyro_main" },
	[10] = { Vector( 1.85, 29.65+0.20, 6.5 ), Angle( 0, -145, 0 ), "gyro_main" },

	[11] = { Vector( 2.15, 28.1+0.20, 6.5 ), Angle( 0, -190, 0 ), "gyro_main" },
	[12] = { Vector( 1.3, 26.85+0.20, 6.5 ), Angle( 0, -230, 0 ), "gyro_main" },

    [13] = { Vector( -0.25, 26.55+0.20, 6.5 ), Angle( 0, 80, 0 ), "gyro_main" },
    [14] = { Vector( -1.45, 27.35+0.20, 6.5 ), Angle( 0, 35, 0 ), "gyro_main" },

    [15] = { Vector( -1.75, 28.85+0.20, 6.5 ), Angle( 0, -10, 0 ), "gyro_main" },
    [16] = { Vector( -1, 30.1+0.20, 6.5 ), Angle( 0, -60, 0), "gyro_main" },

	[17] = { Vector( 3.25, -16.55, 7.15 ), Angle( 0, 180, 0), "traffic" },
	[18] = { Vector( 3.25, -10.95, 7.15 ), Angle( 0, 180, 0 ), "traffic" },

	[19] = { Vector( 3.25, -5.4, 7.15 ), Angle( 0, 180, 0 ), "traffic" },
	[20] = { Vector( 3.25, -0+0.20, 7.15 ), Angle( 0, 180, 0 ), "traffic" },
	[21] = { Vector( 3.25, 5.4+0.20, 7.15 ), Angle( 0, 180, 0), "traffic" },

	[22] = { Vector( 3.25, 10.95+0.20, 7.15 ), Angle( 0, 180, 0), "traffic" },
	[23] = { Vector( 3.25, 16.55+0.20, 7.15 ), Angle( 0, 180, 0 ), "traffic" },

}

COMPONENT.Sections = {
	["gyro"] = {
		[1] = {{1,"_1"},{2,"_1"}},
		[2] = {{2,"_1"},{3,"_1"}},
		[3] = {{3,"_1"},{4,"_1"}},
		[4] = {{4,"_1"},{5,"_1"}},
		[5] = {{5,"_1"},{6,"_1"}},
		[6] = {{6,"_1"},{7,"_1"}},
		[7] = {{7,"_1"},{8,"_1"}},
		[8] = {{8,"_1"},{1,"_1"}},
		[9] = {{1,"_1"},{2,"_1"},{3,"_1"},{4,"_1"},{5,"_1"},{6,"_1"},{7,"_1"},{8,"_1"}},
	},
	["gyro2"] = {
		[1] = {{16,"_1"},{15,"_1"}},
		[2] = {{15,"_1"},{14,"_1"}},
		[3] = {{14,"_1"},{13,"_1"}},
		[4] = {{13,"_1"},{12,"_1"}},
		[5] = {{12,"_1"},{11,"_1"}},
		[6] = {{11,"_1"},{10,"_1"}},
		[7] = {{10,"_1"},{9,"_1"}},
		[8] = {{9,"_1"},{16,"_1"}},
		[9] = {{9,"_1"},{10,"_1"},{11,"_1"},{4,"_1"},{5,"_1"},{6,"_1"},{7,"_1"},{8,"_1"}},
	},
	["traffic"] = {
		[1] = {{17,"_2"},{18,"_2"},{19,"_2"},{20,"_2"},{21,"_2"},{22,"_2"},{23,"_2"}},
		[2] = {{17,"_2"}},
		[3] = {{18,"_2"}},
		[4] = {{19,"_2"}},
		[5] = {{20,"_2"}},
		[6] = {{21,"_2"}},
		[7] = {{22,"_2"}},
		[8] = {{23,"_2"}},
		[9] = {{19,"_2"},{21,"_2"}},
		[10] = {{18,"_2"},{22,"_2"}},
		[11] = {{17,"_2"},{23,"_2"}},
	},
}

COMPONENT.Patterns = {
	["gyro"] = {
		["auto"] = {
			9
		},
		["rota"] = {
			1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8
		},
		["rota_fast"] = {
			1,2,3,4,5,6,7,8
		},
		["none"] = {
			0
		}
	},
	["gyro_main"] = {
		["full"] = {
			1
		},
	},
	["gyro2"] = {
		["auto"] = {
			9
		},
		["rota"] = {
			1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8
		},
		["rota_fast"] = {
			1,2,3,4,5,6,7,8
		},
		["none"] = {
			0
		}
	},
	["traffic"] = {
		["warn"] = {
			1,1,1,0,0,0
		},
		["left"] = {
			2,2,3,3,4,4,5,5,6,6,7,7,8,8
		},
		["right"] = {
			8,8,7,7,6,6,5,5,4,4,3,3,2,2
		},
		["diverge"] = {
			5,5,9,9,10,10,11,11
		},
		["none"] = {
			0
		},
	},
}

COMPONENT.Modes = {
	Primary = {
			M1 = {
				["gyro"] = "rota",
				["gyro2"] = "rota",
				["traffic"] = "none",
			},
			M2 = {
				["gyro"] = "rota",
				["gyro2"] = "rota",
				["traffic"] = "none",
			},
			M3 = {
				["gyro"] = "rota",
				["gyro2"] = "rota",
				["traffic"] = "none",
			}
	},
	Auxiliary = {
			W = {
				["traffic"] = "warn",
			},
			L = {
				["traffic"] = "left",
			},
			D = {
				["traffic"] = "diverge",
			},
			R = {
				["traffic"] = "right",
			}
	},
}

EMVU:AddAutoComponent( COMPONENT, name )
