-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/triflash_support_photon.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"

local name = "Support Triflash"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/support_triflash.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {}
COMPONENT.Category = "AUXILIARY"
COMPONENT.NotLegacy = true
COMPONENT.RotationEnabled = true


COMPONENT.Meta = {
	triflash_led_front = {
		AngleOffset = -90,
		W = 3.25,
		H = 3.25,
		Sprite = "sprites/emv/triflash_led",
        Scale = 1.25,
		WMult = 1.25,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = -90
	},
	triflash_led_back = {
		AngleOffset = 90,
		W = 3.25,
		H = 3.25,
		Sprite = "sprites/emv/triflash_led",
        Scale = 1.25,
		WMult = 1.25,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = 90
	},
}

COMPONENT.Bones = {
    ["MAIN"] = {
        Bone = 1,
        AxisP = "p",
        AxisY = "y",
        AxisR = "r"
    },
}

-- Angle, Speed
COMPONENT.BoneOperations = {
    [1] = {
        Default = { "S", 90, 10 },
        Auxiliary = {
			W = { "S", 0, 10 },
            L = { "S", 0, 10 },
            D = { "S", 0, 10 },
            R = { "S", 0, 10 },
        },
    },
}

COMPONENT.Positions = {
	[1] = {{"RE", "MAIN", Vector( 6.4, -1, 12.7), Angle( 0, 0, 0 )}, nil, "triflash_led_front" },
	[2] = {{"RE", "MAIN",Vector( 14.2, -1, 2.325 ), Angle( 0, 0, 0)}, nil,  "triflash_led_front" },
	[3] = {{"RE", "MAIN",Vector( -1.4, -1 ,2.325 ), Angle( 0, 0, 0 )}, nil,  "triflash_led_front" },

	[4] = {{"RE", "MAIN",Vector( 6.4, 1, 12.7), Angle( 0, 0, 0 )}, nil,  "triflash_led_back" },
	[5] = {{"RE", "MAIN",Vector( 14.2,1,2.325), Angle( 0, 0, 0 )}, nil,  "triflash_led_back" },
	[6] = {{"RE", "MAIN",Vector( -1.4, 1,2.325), Angle( 0, 0, 0 )}, nil,  "triflash_led_back" },
}

COMPONENT.Sections = {
    ["triflash"] = {
        [1] =  {{ 1, "AMBER"}, { 2, "AMBER"}, { 3, "AMBER"},{ 4, "AMBER"}, { 5, "AMBER"}, { 6, "AMBER"}},
	},
}

COMPONENT.Patterns = {
    ["triflash"] = {
		["warn"] = { 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0 },
		["none"] = { 0 },
	},
}

COMPONENT.Modes = {
	Primary = {
			M1 = {
				["triflash"] = "none",
			},
			M2 = {
				["triflash"] = "none",
			},
			M3 = {
				["triflash"] = "none",
			}
		},
	Auxiliary = {
        L = {
            ["triflash"] = "warn",
        },
        D = {
            ["triflash"] = "warn",
        },
        R = {
            ["triflash"] = "warn",
        },
		W = {
            ["triflash"] = "warn",
        }
    },
}	

EMVU:AddAutoComponent( COMPONENT, name )
