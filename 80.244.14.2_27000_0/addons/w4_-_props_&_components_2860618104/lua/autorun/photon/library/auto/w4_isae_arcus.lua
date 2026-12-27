-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/w4_isae_arcus.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"
local G = "GREEN"

local name = "Isae Arcus"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/isae_electronica_arcus.mdl"
COMPONENT.Skin = 0
COMPONENT.Lightbar = true
COMPONENT.NotLegacy = true
COMPONENT.Bodygroups = {}
COMPONENT.Category = "Lightbar"
COMPONENT.DefaultColors = {
	[1] = "BLUE",
	[2] = "AMBER",
}

COMPONENT.Meta = {
	isae_blue = {
		AngleOffset = -90,
		W = 2.75,
		H = 2.75,
		Sprite = "sprites/emv/circular_src.vtf",
		Scale = 1,
		WMult = 0.5,
	},
	isae_blue_bottom_front = {
		AngleOffset = -90,
		W = 3,
		H = 3,
		Sprite = "sprites/emv/legacy_illum",
		Scale = 1,
		WMult = 1,
	},
	isae_amber_back = {
		AngleOffset = -90,
		W = 3,
		H = 2,
		Sprite = "sprites/emv/circular_src.vtf",
		Scale = 2,
		WMult = 1,
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 4.5, 2.5, 0 ), Angle( 0, -90, 0 ), "isae_amber_back" },
	[2] = { Vector(  4.5, -2.5, 0 ), Angle( 0, -90, 0 ), "isae_amber_back" },

	[3] = { Vector( 5.75, 8, 0 ), Angle( 0, -95, 0 ), "isae_amber_back" },
	[4] = { Vector(  5.75, -8, 0 ), Angle( 0, -85, 0 ), "isae_amber_back" },

	[5] = { Vector( 7, 13, 0 ), Angle( 0, -105, 0 ), "isae_amber_back" },
	[6] = { Vector(  7, -13, 0 ), Angle( 0, -75, 0 ), "isae_amber_back" },

	[7] = { Vector( 9, 17.5, 0 ), Angle( 0, -120, 0 ), "isae_amber_back" },
	[8] = { Vector(  9, -17.5, 0 ), Angle( 0, -60, 0 ), "isae_amber_back" },


	[9] = { Vector( -9, 8, 0 ), Angle( 0, 90, 0 ), "isae_blue_bottom_front" },
	[10] = { Vector( -9, -8, 0 ), Angle( 0, 90, 0 ), "isae_blue_bottom_front" },

	[11] = { Vector( -8, 12.75, 0 ), Angle( 0, 90, 0 ), "isae_blue_bottom_front" },
	[12] = { Vector( -8, -12.75, 0 ), Angle( 0, 90, 0), "isae_blue_bottom_front" },

	[13] = { Vector( -6, 17.25, 0 ), Angle( 0, 90, 0 ), "isae_blue_bottom_front" },
	[14] = { Vector( -6, -17.25, 0 ), Angle( 0, 90, 0 ), "isae_blue_bottom_front" },


    [15] = { Vector( -3.5, 6.3, 2.75 ), Angle( 0, 90, 0 ), "isae_blue" },
	[16] = { Vector( -3.5, 8, 2.75 ), Angle( 0, 90, 0 ), "isae_blue" },
   
    [17] = { Vector( -3.5, 9.7, 2.75 ), Angle( 0, 90, 0 ), "isae_blue" },
	[18] = { Vector( -3.5, 11.3, 2.75 ), Angle( 0, 90, 0 ), "isae_blue" },

    [19] = { Vector( -3.5, 13, 2.75 ), Angle( 0, 90, 0 ), "isae_blue" },
	[20] = { Vector( -3.5, 14.7, 2.75 ), Angle( 0, 90, 0 ), "isae_blue" },

    [21] = { Vector( -3.5, 16.4, 2.75 ), Angle( 0, 90, 0 ), "isae_blue" },
	[22] = { Vector( -3.35, 18.1, 2.75 ), Angle( 0, 80, 0 ), "isae_blue" },

    [23] = { Vector( -3, 19.75, 2.75 ), Angle( 0, 55, 0 ), "isae_blue" },
	[24] = { Vector( -1.75, 21, 2.75 ), Angle( 0, 30, 0 ), "isae_blue" },

    [25] = { Vector( -0.15, 21.5, 2.75 ), Angle( 0, 10, 0 ), "isae_blue" },
	[26] = { Vector( 1.5, 21.5, 2.75 ), Angle( 0, -15, 0 ), "isae_blue" },
   
    [27] = { Vector( 2.8, 20.5, 2.75 ), Angle( 0, -45, 0 ), "isae_blue" },
	[28] = { Vector( 3.75, 19.25, 2.75 ), Angle( 0, -70, 0 ), "isae_blue" },

    [29] = { Vector( 4.2, 17.5, 2.75 ), Angle( 0, -90, 0 ), "isae_blue" },
	[30] = { Vector( 4.2, 15.85, 2.75 ), Angle( 0, -90, 0 ), "isae_blue" },

    [31] = { Vector( 4.2, 14.25, 2.75 ), Angle( 0, -90, 0 ), "isae_blue" },
	[32] = { Vector( 4.2, 12.5, 2.75 ), Angle( 0, -90, 0 ), "isae_blue" },

    [33] = { Vector( 4.2, 10.75, 2.75 ), Angle( 0, -90, 0 ), "isae_blue" },
	[34] = { Vector( 4.2, 9.25, 2.75 ), Angle( 0, -90, 0 ), "isae_blue" },

    [35] = { Vector( 4.2, 7.5, 2.75), Angle( 0, -90, 0 ), "isae_blue" },
	[36] = { Vector( 4.2, 5.75, 2.75 ), Angle( 0, -90, 0 ), "isae_blue" },


    [37] = { Vector( -3.5, -6.3, 2.75 ), Angle( 0, 90, 0 ), "isae_blue" },
	[38] = { Vector( -3.5, -8, 2.75 ), Angle( 0, 90, 0 ), "isae_blue" },
   
    [39] = { Vector( -3.5, -9.7, 2.75 ), Angle( 0, 90, 0 ), "isae_blue" },
	[40] = { Vector( -3.5, -11.3, 2.75 ), Angle( 0, 90, 0 ), "isae_blue" },

    [41] = { Vector( -3.5, -13, 2.75 ), Angle( 0, 90, 0 ), "isae_blue" },
	[42] = { Vector( -3.5, -14.7, 2.75 ), Angle( 0, 90, 0 ), "isae_blue" },

    [43] = { Vector( -3.5, -16.4, 2.75 ), Angle( 0, 90, 0 ), "isae_blue" },
	[44] = { Vector( -3.35, -18.1, 2.75 ), Angle( 0, 100, 0 ), "isae_blue" },

    [45] = { Vector( -3, -19.75, 2.75 ), Angle( 0, 120, 0 ), "isae_blue" },
	[46] = { Vector( -1.75, -21, 2.75 ), Angle( 0, 145, 0 ), "isae_blue" },

    [47] = { Vector( -0.15, -21.5, 2.75 ), Angle( 0, 165, 0 ), "isae_blue" },
	[48] = { Vector( 1.5, -21.5, 2.75 ), Angle( 0, 195, 0 ), "isae_blue" },
   
    [49] = { Vector( 2.8, -20.5, 2.75 ), Angle( 0, -135, 0 ), "isae_blue" },
	[50] = { Vector( 3.75, -19.25, 2.75 ), Angle( 0, -110, 0 ), "isae_blue" },

    [51] = { Vector( 4.2, -17.5, 2.75 ), Angle( 0, -90, 0 ), "isae_blue" },
	[52] = { Vector( 4.2, -15.85, 2.75 ), Angle( 0, -90, 0 ), "isae_blue" },

    [53] = { Vector( 4.2, -14.25, 2.75 ), Angle( 0, -90, 0 ), "isae_blue" },
	[54] = { Vector( 4.2, -12.5, 2.75 ), Angle( 0, -90, 0 ), "isae_blue" },

    [55] = { Vector( 4.2, -10.75, 2.75 ), Angle( 0, -90, 0 ), "isae_blue" },
	[56] = { Vector( 4.2, -9.25, 2.75 ), Angle( 0, -90, 0 ), "isae_blue" },

    [57] = { Vector( 4.2, -7.5, 2.75), Angle( 0, -90, 0 ), "isae_blue" },
	[58] = { Vector( 4.2, -5.75, 2.75 ), Angle( 0, -90, 0 ), "isae_blue" },
}

COMPONENT.Sections = {
	["isae_arcus_traffic"] = {
		[1] = {
			{ 1,"_2" }, { 2, "_2" },
			{ 3, "_2" }, { 4, "_2" },
			{ 5, "_2" }, { 6, "_2" },
			{ 7, "_2" }, { 8, "_2" },
		},
		[2] = {
			{ 7, "_2" },
		},
		[3] = {
			{ 8, "_2" },
		},
	},
	["isae_blue_bottom_front"] = {
		[1] = {
			{ 9,"_1" }, { 11, "_1" }, { 13, W }
		},
		[2] = {
			{ 10,"_1" }, { 12, "_1" }, { 14, W }
		},
	},
	["isae_blue"] = {
		[1] = {
			{ 15,"_1" }, { 16, "_1" },
			{ 17, "_1" }, { 18,"_1" },
			{ 19,"_1" }, { 20, "_1" },
			{ 21, "_1" }, { 22,"_1" },
			{ 23, "_1" }, { 24, "_1" },
			{ 25,"_1" }, { 26, "_1" },
			{ 27, "_1" }, { 28,"_1" },
			{ 29, "_1" }, { 30, "_1" },
			{ 31,"_1" }, { 32, "_1" },
			{ 33, "_1" }, { 34,"_1" },
			{ 35, "_1" }, { 36, "_1" }
		},
		[2] = {
			{ 37,"_1" }, { 38, "_1" },
			{ 39, "_1" }, { 40,"_1" },
			{ 41,"_1" }, { 42, "_1" },
			{ 43, "_1" }, { 44,"_1" },
			{ 45, "_1" }, { 46, "_1" },
			{ 47,"_1" }, { 48, "_1" },
			{ 49, "_1" }, { 50,"_1" },
			{ 51, "_1" }, { 52, "_1" },
			{ 53,"_1" }, { 54, "_1" },
			{ 55, "_1" }, { 56,"_1" },
			{ 57, "_1" }, { 58, "_1" }
		},
		[3] = {
			{ 15,"_1" }, { 16, "_1" },
			{ 17, "_1" }, { 18,"_1" },
			{ 19,"_1" }, { 20, "_1" },
			{ 21, "_1" }, { 22,"_1" },
			{ 23, "_1" }, { 24, "_1" },
			{ 25,"_1" }, { 26, "_1" },
			{ 27, "_1" }, { 28,"_1" },
			{ 29, "_1" }, { 30, "_1" },
			{ 31,"_1" }, { 32, "_1" },
			{ 33, "_1" }, { 34,"_1" },
			{ 35, "_1" }, { 36, "_1" },
			{ 37,"_1" }, { 38, "_1" },
			{ 39, "_1" }, { 40,"_1" },
			{ 41,"_1" }, { 42, "_1" },
			{ 43, "_1" }, { 44,"_1" },
			{ 45, "_1" }, { 46, "_1" },
			{ 47,"_1" }, { 48, "_1" },
			{ 49, "_1" }, { 50,"_1" },
			{ 51, "_1" }, { 52, "_1" },
			{ 53,"_1" }, { 54, "_1" },
			{ 55, "_1" }, { 56,"_1" },
			{ 57, "_1" }, { 58, "_1" }
		},
	},
}

COMPONENT.Patterns = {
	["isae_arcus_traffic"] = {
		["warn"] = { 1,1, 0,0, 1,1,0, 0, 1, 0, 0, 0, 0, 0, 0, 0 },
		["code1"] = { 2,2,2,2,2,3,3,3,3,3 },
		["code2"] = { 2,2,2,3,3,3 },
		["code3"] = { 2,2,3,3 },
		["none"] = { 0 },
	},
	["isae_blue_bottom_front"] = {
		["code1"] = { 1,1,1,1,1,2,2,2,2,2 },
		["code2"] = { 1,1,1,2,2,2 },
		["code3"] = { 1,1,2,2 },
		["none"] = { 0 },
	},
	["isae_blue"] = {
		["cruise"] = { 3 },
		["code1"] = { 1,1,1,1,1,2,2,2,2,2 },
		["code2"] = { 1,1,1,2,2,2 },
		["code3"] = { 1,1,2,2 },
		["none"] = { 0 },
	},
}

COMPONENT.TrafficDisconnect = {
	-- Multiple sections since I can't apply TrafficDisconnect on one pattern
	["isae_arcus_traffic"] = {
		1, 2, 3, 4, 5, 6, 7, 8
	},
}

COMPONENT.Modes = {
	Primary = {
			C = {
				["isae_arcus_traffic"] = "none",
				["isae_blue"] = "cruise",
				["isae_blue_bottom_front"] = "none",
			},
			M1 = {
				["isae_arcus_traffic"] = "code1",
				["isae_blue"] = "code1",
				["isae_blue_bottom_front"] = "code1",
			},
			M2 = {
				["isae_arcus_traffic"] = "code2",
				["isae_blue"] = "code2",
				["isae_blue_bottom_front"] = "code2",
			},
			M3 = {
				["isae_arcus_traffic"] = "code3",
				["isae_blue"] = "code3",
				["isae_blue_bottom_front"] = "code3",
			}
	},
	Auxiliary = {
			W = {
				["isae_arcus_traffic"] = "warn",
			},
			L = {
			},
			D = {
			},
			R = {
			}
	},
}

EMVU:AddAutoComponent( COMPONENT, name )
