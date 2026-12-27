-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/flu_police.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"

local name = "Flu Police Nationale"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/flu_police.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {}
COMPONENT.Category = "LIGHTBAR"
COMPONENT.NotLegacy = true
COMPONENT.RotationEnabled = true


COMPONENT.Meta = {
	led_single_orange = {
		AngleOffset = 90,
		W = 7,
		H = 7,
		Sprite = "sprites/emv/small_led",
        Scale = .5,
		WMult = .5,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = 90
	},
	led_single_orange_flu = {
		AngleOffset = -90,
		W = 7,
		H = 7,
		Sprite = "sprites/emv/small_led",
        Scale = .5,
		WMult = .5,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = 90
	},
	led_single_blue_flu = {
		AngleOffset = 90,
		W = 9,
		H = 9,
		Sprite = "sprites/emv/small_led",
        Scale = 2,
		WMult = 1,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = 90
	},
}

COMPONENT.Bones = {
    ["MAIN"] = {
        Bone = 1,
        AxisP = "p",
        AxisY = "r",
        AxisR = "y"
    },
}

-- Angle, Speed
COMPONENT.BoneOperations = {
    [1] = {
        Default = { "S", 90, 1 },
        Auxiliary = {
            L = { "S", 0, 1 },
            D = { "S", 0, 1 },
            R = { "S", 0, 1 },
        },
    },
}

COMPONENT.Positions = {
	[1] = { Vector( -12, 22.5, 0 ), Angle( 0, 90, 0 ), "led_single_orange" },
	[2] = {Vector( -12, 13.5, 0 ), Angle( 0, 90, 0), "led_single_orange" },
	[3] = {Vector( -12, 4.5 ,0 ), Angle( 0, 90, 0 ), "led_single_orange" },
	[4] = {Vector( -12, -4.5,0), Angle( 0, 90, 0 ), "led_single_orange" },
	[5] = {Vector( -12, -13.5,0), Angle( 0, 90, 0 ), "led_single_orange" },
	[6] = {Vector( -12, -22.5,0), Angle( 0, 90, 0 ), "led_single_orange" },

    [7] = {{"RE", "MAIN", Vector( 22, 2, 10.65), Angle( 0, 0, -90 )}, nil, "led_single_orange_flu" },
	[8] = {{"RE", "MAIN", Vector( 22, 2, 19.5 ), Angle( 0, 0, -90)}, nil, "led_single_orange_flu" },
	[9] = {{"RE", "MAIN", Vector( 22, 2, 28.5 ), Angle( 0, 0, -90 )}, nil, "led_single_orange_flu" },

	[10] = {{"RE", "MAIN", Vector( -22, 2, 10.65 ), Angle( 0, 0, -90 )}, nil, "led_single_orange_flu" },
	[11] = {{"RE", "MAIN", Vector( -22, 2, 19.5 ), Angle( 0, 0, -90 )}, nil, "led_single_orange_flu" },
	[12] = {{"RE", "MAIN", Vector( -22, 2, 28.5 ), Angle( 0, 0, -90)}, nil, "led_single_orange_flu" },

	[13] = {{"RE", "MAIN", Vector( 0, 2, 27 ), Angle( 0, 0, -90 )}, nil, "led_single_orange_flu" },
	[14] = {{"RE", "MAIN", Vector( 6.3, 2, 20.6 ), Angle( 0, 0, -90 )}, nil, "led_single_orange_flu" },
	[15] = {{"RE", "MAIN", Vector( -6.3, 2, 20.6 ), Angle( 0, 0, -90 )}, nil, "led_single_orange_flu" },
	[16] = {{"RE", "MAIN", Vector( 6.3, 2, 33.4 ), Angle( 0, 0, -90 )}, nil, "led_single_orange_flu" },
    [17] = {{"RE", "MAIN", Vector( -6.3, 2, 33.4 ), Angle( 0, 0, -90 )}, nil, "led_single_orange_flu" },
	[18] = {{"RE", "MAIN", Vector( 12.6, 2, 14.4 ), Angle( 0, 0, -90)}, nil, "led_single_orange_flu" },
	[19] = {{"RE", "MAIN", Vector( -12.6, 2, 14.4 ), Angle( 0, 0, -90 )}, nil, "led_single_orange_flu" },
	[20] = {{"RE", "MAIN", Vector( 12.6, 2, 39.5 ), Angle( 0, 0, -90 )}, nil, "led_single_orange_flu" },
	[21] = {{"RE", "MAIN", Vector( -12.6, 2, 39.5 ), Angle( 0, 0, -90)}, nil, "led_single_orange_flu" },
	[22] = {{"RE", "MAIN", Vector( 19, 2, 46 ), Angle( 0, 0, -90 )}, nil, "led_single_orange_flu" },
	[23] = {{"RE", "MAIN", Vector( -19, 2, 46 ), Angle( 0, 0, -90 )}, nil, "led_single_orange_flu" },

	[24] = {{"RE", "MAIN", Vector( 22, 2.75, 37.5), Angle( 0, 0, -90 )}, nil, "led_single_blue_flu" },
	[25] = {{"RE", "MAIN", Vector( -22, 2.75, 37.5 ), Angle( 0, 0, -90 )}, nil, "led_single_blue_flu" },
}

COMPONENT.Sections = {
    ["orange"] = {
        [1] =  {{ 1, "AMBER"}, { 2, "AMBER"}, { 3, "AMBER"}, { 4, "AMBER"}, { 5, "AMBER"}, { 6, "AMBER"}, { 7, "AMBER"}, { 8, "AMBER"}, { 9, "AMBER"}, { 10, "AMBER"}, { 11, "AMBER"}, { 12, "AMBER"},{ 13, "AMBER"}, { 14, "AMBER"}, { 15, "AMBER"}, { 16, "AMBER"}, { 17, "AMBER"}, { 18, "AMBER"}, { 19, "AMBER"}, { 20, "AMBER"}, { 21, "AMBER"}, { 22, "AMBER"}, { 23, "AMBER"}},
        [2] =  {{ 1, "AMBER"}, { 2, "AMBER"}, { 3, "AMBER"}, { 7, "AMBER"}, { 8, "AMBER"}, { 9, "AMBER"}, { 13, "AMBER"}, { 14, "AMBER"}, { 18, "AMBER"}, { 17, "AMBER"}, { 21, "AMBER"}, { 23, "AMBER"}},
		[3] =  {{ 4, "AMBER"}, { 5, "AMBER"}, { 6, "AMBER"}, { 10, "AMBER"}, { 11, "AMBER"}, { 12, "AMBER"}, { 13, "AMBER"}, { 15, "AMBER"}, { 16, "AMBER"}, { 19, "AMBER"}, { 20, "AMBER"}, { 22, "AMBER"}},
		[4] =  {{ 13, "AMBER"}, { 14, "AMBER"}, { 15, "AMBER"}, { 16, "AMBER"}, { 17, "AMBER"}, { 18, "AMBER"}, { 19, "AMBER"}, { 20, "AMBER"}, { 21, "AMBER"}},
	},
	["blue"] = {
		[1] =  {{ 24, "BLUE"}, { 25, "BLUE"}},
    },
}

COMPONENT.Patterns = {
    ["orange"] = {
		["none"] = { 0 },
		["left"] = { 2,2,2,2,2,2,0,0,0,0,0,0},
		["diverge"] = { 4,4,4,4,4,4,0,0,0,0,0,0 },
		["right"] = { 3,3,3,3,3,3,0,0,0,0,0,0 },
	},
	["blue"] = {
		["none"] = { 0 },
		["code1"] = { 1,1,1,1,0,0,0,0 },
		["code2"] = { 1,1,1,1,0,0,0,0 },
		["code3"] = { 1,1,1,1,0,0,0,0 },
	}
}

COMPONENT.Modes = {
	Primary = {
			M1 = {
				["orange"] = "none",
				["blue"] = "code1",
			},
			M2 = {
				["orange"] = "none",
				["blue"] = "code2",
			},
			M3 = {
				["orange"] = "none",
				["blue"] = "code3",
			}
		},
	Auxiliary = {
        L = {
            ["orange"] = "left",
        },
        D = {
            ["orange"] = "diverge",
        },
        R = {
            ["orange"] = "right",
        }
    },
}	

EMVU:AddAutoComponent( COMPONENT, name )
