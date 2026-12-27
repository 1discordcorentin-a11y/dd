-- oink.industries
-- lua source: addons/micka's_content_1640661274/lua/autorun/photon/library/auto/micka_liberty_ii_white_blue.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"
local G = "GREEN"
local RB = "BLUE/RED"

local name = "Micka Whelen Liberty II White Blue"

local COMPONENT = {}

COMPONENT.Model = "models/schmal/liberty_ii.mdl"
COMPONENT.Lightbar = true
COMPONENT.Skin = 7
COMPONENT.Category = "Lightbar"
COMPONENT.Bodygroups = {}
COMPONENT.DefaultColors = {
	[1] = "BLUE",
	[2] = "BLUE",
	[3] = "BLUE",
	[4] = "BLUE",
	[5] = "BLUE",
}

COMPONENT.Meta = {
	liberty2_f_main = {
		AngleOffset = -90,
		W = 7.9,
		H = 7.5,
		Sprite = "sprites/emv/emv_whelen_src",
		WMult = 2,
		Scale = 1.4
	},
	liberty2_takedown = {
		AngleOffset = -90,
		W = 4.7,
		H = 4.7,
		Sprite = "sprites/emv/emv_whelen2_takedown",
		WMult = 1.4,
		Scale = 1.5
	},
	liberty2_alley = {
		AngleOffset = -90,
		W = 3,
		H = 3,
		Sprite = "sprites/emv/emv_whelen2_alley",
		WMult = .5,
		Scale = 1
	},
	liberty2_f_ang = {
		AngleOffset = -90,
		W = 17,
		H = 15,
		Sprite = "sprites/emv/emv_whelen2_corner",
		WMult = 3,
		Scale = 1.6,
		VisRadius = 0
	},
	liberty2_f2_ang = {
		AngleOffset = -90,
		W = 17,
		H = 15,
		Sprite = "sprites/emv/emv_whelen2_corner2",
		WMult = 3,
		Scale = 1.6,
		VisRadius = 0
	},
	liberty2_r_ang = {
		AngleOffset = 90,
		W = 16,
		H = 15,
		Sprite = "sprites/emv/emv_whelen2_corner",
		WMult = 3,
		Scale = 1.6
	},
	liberty2_r2_ang = {
		AngleOffset = 90,
		W = 16,
		H = 15,
		Sprite = "sprites/emv/emv_whelen2_corner2",
		WMult = 3,
		Scale = 1.6
	},
	liberty2_r_main = {
		AngleOffset = 90,
		W = 7.9,
		H = 7.5,
		Sprite = "sprites/emv/emv_whelen_src",
		WMult = 2,
		Scale = 1.4
	},
}

COMPONENT.Positions = {

	[1] = { Vector( -10.18, 6.51, 0.67 ), Angle( 0, 0, 0 ), "liberty2_f_main" },
	[2] = { Vector( 10.18, 6.51, 0.67 ), Angle( 0, 0, 0 ), "liberty2_f_main" },

	[3] = { Vector( -16.96, 6.51, 0.67 ), Angle( 0, 0, 0 ), "liberty2_f_main" },
	[4] = { Vector( 16.96, 6.51, 0.67 ), Angle( 0, 0, 0 ), "liberty2_f_main" },

	[5] = { Vector( -23.85, 3.87, 0.64 ), Angle( 0, 38.4, 0 ), "liberty2_f_ang", 1 },
	[6] = { Vector( 24.25, 3.67, 0.64 ), Angle( 0, -38.4, 0 ), "liberty2_f2_ang", 2 },

	[7] = { Vector( -23.85, -4.22, 0.64 ), Angle( 0, -38.4, 0 ), "liberty2_r_ang", 3 },
	[8] = { Vector( 23.85, -4.02, 0.64 ), Angle( 0, 38.4, 0 ), "liberty2_r2_ang", 4 },

	[9] = { Vector( -16.94, -7.06, 0.59 ), Angle( 0, 0, 0 ), "liberty2_r_main" },
	[10] = { Vector( 16.94, -7.06, 0.59 ), Angle( 0, 0, 0 ), "liberty2_r_main" },

	[11] = { Vector( -10.18, -7.06, 0.59 ), Angle( 0, 0, 0 ), "liberty2_r_main" },
	[12] = { Vector( 10.18, -7.06, 0.59 ), Angle( 0, 0, 0 ), "liberty2_r_main" },

	[13] = { Vector( -3.4, -7.06, 0.59 ), Angle( 0, 0, 0 ), "liberty2_r_main" },
	[14] = { Vector( 3.4, -7.06, 0.59 ), Angle( 0, 0, 0 ), "liberty2_r_main" },

	[15] = { Vector( -3.37, 6.28, 0.6 ), Angle( 0, 0, 0 ), "liberty2_takedown" },
	[16] = { Vector( 3.37, 6.28, 0.6 ), Angle( 0, 0, 0 ), "liberty2_takedown" },

	[17] = { Vector( -27.9, -0.23, 0.58 ), Angle( 0, 90, 0 ), "liberty2_alley" },
	[18] = { Vector( 27.9, -0.23, 0.58 ), Angle( 0, -90, 0 ), "liberty2_alley" },


}

COMPONENT.Sections = {
	["auto_whelen_liberty_ii"] = {
		{
			{ 1, "_1" }, { 2, "_2" },
			{ 3, "_1" }, { 4, "_2" },
			{ 5, "_1" }, { 6, "_2" },
			{ 7, "_1" }, { 8, "_2" },
			{ 9, "_1" }, { 10, "_2" },
			{ 11, A }, { 12, A },
			{ 13, A }, { 14, A },
			{ 15, W }, { 16, W },
			{ 17, W }, { 18, W },
		},
	},
	["auto_whelen_liberty_ii_norwegian"] = {
		[1] = { {1,B }, { 3, B }, {5, B}, {7, B} },
		[2] = { {2,B }, { 4, B }, {6, B}, {8, B} },
		[3] = { {1,B }, { 3, B }, {5, B}, {7, B}, {16, W}, {15, W} },
		[4] = { {2,B }, { 4, B }, {6, B}, {8, B}, {16, W}, {15, W} },
		[5] = { {1,B }, { 3, B }, {5, B}, {7, B}, {9, B}, {11, B}, {13, B} },
		[6] = { {2,B }, { 4, B }, {6, B}, {8, B}, {10, B}, {12, B}, {14, B} },
		[7] = { {1,B }, { 3, B }, {5, B}, {7, B}, {9, B}, {11, B}, {13, B}, {16, W}, {15, W} },
		[8] = { {2,B }, { 4, B }, {6, B}, {8, B}, {10, B}, {12, B}, {14, B}, {16, W}, {15, W} },
		[9] = { {2,B},{1,B},{11,B},{12,B},{13,B},{14,B},{9,B},{10,B} },
		[10] = { {3,B},{4,B},{5,B},{6,B},{7,B},{8,B}, }
	},
	["auto_whelen_liberty_ii_takedown"] = {
		[1] = { { 15, W }, { 17, W } },
		[2] = { { 16, W }, { 18, W } },
	},
	["auto_whelen_liberty_ii_traffic"] = {
		[1] = { { 9, A }, { 11, A }, { 13, A}, { 14, A }, { 12, A }, { 10, A } },
		[2] = { { 9, A } },
		[3] = { { 9, A }, { 11, A } },
		[4] = { { 9, A }, { 11, A }, { 13, A } },
		[5] = { { 9, A }, { 11, A }, { 13, A }, { 14, A } },
		[6] = { { 9, A }, { 11, A }, { 13, A }, { 14, A }, { 12, A } },

		[7] = { { 11, A }, { 13, A }, { 14, A }, { 12, A }, { 10, A } },
		[8] = { { 13, A }, { 14, A }, { 12, A }, { 10, A } },
		[9] = { { 14, A }, { 12, A }, { 10, A } },
		[10] = { { 12, A }, { 10, A } },
		[11] = { { 10, A } },

		[12] = { { 13, A }, { 14, A } },
		[13] = { { 11, A }, { 13, A }, { 14, A }, { 12, A } },
		[14] = { { 9, A }, { 11, A },  { 12, A }, { 10, A } },
		[15] = { { 9, A }, { 10, A } },

		[16] = { { 9, A}, {11, A}, {12, A}, {10, A} },

		[17] = { { 10, A}, {12, A} },
		[18] = { { 14, A}, {13,A} },
		[19] = { { 9, A}, {11,A} },
		[20] = {{ 10, A}, {12, A},{ 14, A}, {13,A}  },
		[21] = { { 9, A}, {11,A},{ 14, A}, {13,A} },
		[22] = { { 6, B, .35 }, { 8, B, .35 }, { 5, B, .35 }, { 7, B, .35 },{3,B,.35}, {4,B,.35} },
		[23] = { { 6, B, .35 }, { 8, B, .35 }, { 5, B, .35 }, { 7, B, .35 },{3,B,.35}, {4,B,.35} },
	}
}

COMPONENT.Patterns = {
	["auto_whelen_liberty_ii_traffic"] = {
		["right"] = { 19,19,19,19,19,19,21,21,21,21,21,21,1,1,1,1,1,0,0,0 },
		["left"] = { 17,17,17,17,17,20,20,20,20,20,1,1,1,1,1,0,0,0 },
		["diverge"] = { 18,18,18,18,18,1,1,1,1,1,0,0,0 },
		["caution"] = {16, 16, 16, 16, 16, 12, 12, 12, 12, 12},
		["cruise"] = { 22, 22, 23, 23 },
	},
	["auto_whelen_liberty_ii_norwegian"] = {
		["stage_1"] = { 1, 1, 1, 2, 2, 2 },
		["stage_2"] = { 9,9,0,9,9,0,10,10,0,10,10,0},
		["stage_3"] = { 6,6,6,5,5,5,6,6,6,5,5,5,6,6,6,5,5,5,6,6,6,5,5,5,0,6,0,6,0,6,0,6,0,5,0,5,0,5,0,5,0,6,0,6,0,6,0,6,0,5,0,5,0,5,0,5,0 },
	},
	["auto_whelen_liberty_ii_takedown"] = {
		["stage_3"] = { 1, 1, 2, 2 },
		["off"] = { 0 }
	}
}


COMPONENT.TrafficDisconnect = {
	["auto_whelen_liberty_ii_traffic"] = {
		9, 11, 13, 14, 12, 10, 22, 22, 23, 23
	}
}

COMPONENT.Modes = {
	Primary = {
			M1 = {
				["auto_whelen_liberty_ii_norwegian"] = "stage_1",
			},
			M2 = {
				["auto_whelen_liberty_ii_norwegian"] = "stage_2",
			},
			M3 = {
				["auto_whelen_liberty_ii_norwegian"] = "stage_3",
			}
		},
	Auxiliary = {
			C = {
				["auto_whelen_liberty_ii_traffic"] = "caution"
			},
			L = {
				["auto_whelen_liberty_ii_traffic"] = "left"
			},
			R = {
				["auto_whelen_liberty_ii_traffic"] = "right"
			},
			D = {
				["auto_whelen_liberty_ii_traffic"] = "diverge"
			},
			CR = {
				["auto_whelen_liberty_ii_traffic"] = "cruise"
			}
		},
	Illumination = {
		T = {
			{ 15, SW }, { 16, SW }
		},
		F = {
			{ 15, W }, { 16, W }, { 1, W }, { 2, W }, { 3, W }, { 4, W }
		},
		L = {
			{ 17, W }
		},
		R = {
			{ 18, W }
		},
	}
}

EMVU:AddAutoComponent( COMPONENT, name )

