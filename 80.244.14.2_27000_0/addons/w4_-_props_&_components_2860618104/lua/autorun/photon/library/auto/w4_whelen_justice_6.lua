-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/w4_whelen_justice_6.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local B = "BLUE"
local W = "WHITE"

local name = "W4 - Whelen Justice"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/whelen_justice.mdl"
COMPONENT.Skin = 0
COMPONENT.Lightbar = true
COMPONENT.Bodygroups = {}
COMPONENT.Category = "Lightbar"
COMPONENT.DefaultColors = {
	[1] = B
}

COMPONENT.Meta = {
	justice_forward = {
		AngleOffset = -90,
		W = 4.2,
		H = 4.2,
		Sprite = "sprites/emv/justice_1x3",
		Scale = .5,
		WMult = .5,
		EmitArray = {
			Vector( 1.35, 0, 0 ),
			Vector( 0, 0, 0 ),
			Vector( -1.35, 0, 0 )
		}
	},
	justice_corner = {
		AngleOffset = -90,
		W = 10,
		H = 10,
		Sprite = "sprites/emv/emv_whelen_corner",
		Scale = .5,
		WMult = .5,
	},
}

COMPONENT.Positions = {

	[1] = { Vector( -3.25, 6.5, 1.4 ), Angle( 0, 0, 0 ), "justice_forward",1 },
	[2] = { Vector( 3.25, 6.5, 1.4 ), Angle( 0, 0, 0 ), "justice_forward",1 },

	[3] = { Vector( -9.75, 6.5, 1.4 ), Angle( 0, 0, 0 ), "justice_forward",1 },
	[4] = { Vector( 9.75, 6.5, 1.4 ), Angle( 0, 0, 0 ), "justice_forward",1 },

	[5] = { Vector( -16, 6.5, 1.4 ), Angle( 0, 0, 0 ), "justice_forward",1 },
	[6] = { Vector( 16, 6.5, 1.4 ), Angle( 0, 0, 0 ), "justice_forward",1 },

	[7] = { Vector( -22.25, 3.75, 1.4 ), Angle( 0, 37, 0 ), "justice_corner", 1 },
	[8] = { Vector( 22.25, 3.75, 1.4 ), Angle( 0, -37, 0 ), "justice_corner", 1 },

	[9] = { Vector( -22.25, -3.75, 1.4  ), Angle( 0, 180-37, 0 ), "justice_corner", 1 },
	[10] = { Vector( 22.25, -3.75, 1.4 ), Angle( 0, 180+37, 0 ), "justice_corner", 1 },

	[11] = { Vector( -3.25, -6.5, 1.4 ), Angle( 0, 180, 0 ), "justice_forward",1 },
	[12] = { Vector( 3.25, -6.5, 1.4 ), Angle( 0, 180, 0 ), "justice_forward",1 },

	[13] = { Vector( -9.75, -6.5, 1.4 ), Angle( 0, 180, 0 ), "justice_forward",1 },
	[14] = { Vector( 9.75, -6.5, 1.4 ), Angle( 0, 180, 0 ), "justice_forward",1 },

	[15] = { Vector( -16, -6.5, 1.4 ), Angle( 0, 180, 0 ), "justice_forward",1 },
	[16] = { Vector( 16, -6.5, 1.4 ), Angle( 0, 180, 0 ), "justice_forward",1 },

}

COMPONENT.Sections = {
	["auto_whelen_justice"] = {
		[1] = {
			{ 1,  "_1" }, { 2, "_1" },
			{ 3, "_1" }, { 4, "_1" },
			{ 5, "_1" }, { 6, "_1" },
			{ 11, "_1" }, { 12, "_1" },
			{ 13, "_1" }, { 14, "_1" },
			{ 15, "_1" }, { 16,  "_1" },
		},
        [2] = {
			{ 15, "_1" },{ 5, "_1" },
		},
        [3] = {
			{ 13, "_1" },{ 3, "_1" },
		},
        [4] = {
			{ 11, "_1" },{ 1, "_1" },
		},
        [5] = {
			{ 12, "_1" },{ 2, "_1" },
		},
        [6] = {
			{ 14, "_1" },{ 4, "_1" },
		},
        [7] = {
			{ 16, "_1" },{ 6, "_1" },
		},
        [8] = {
			{ 15, "_1" },{ 12, "_1" },{ 5, "_1" },{ 2, "_1" },
		},
        [9] = {
			{ 13, "_1" },{ 14, "_1" },{ 3, "_1" },{ 4, "_1" },
		},
        [10] = {
			{ 11, "_1" },{ 16, "_1" },{ 1, "_1" },{ 6, "_1" },
		},
	},
    ["whelen_justice_corner"] = {
		[1] = {
			{ 7, "_1" }, { 8,  "_1" },
			{ 9, "_1" }, { 10,  "_1" }
		},
		[2] = {
			{ 7, "_1" },
			{ 9, "_1" }
		},
		[3] = {
			{ 8, "_1" },
			{ 10, "_1" }
		},
	},
    ["whelen_justice_traffic"] = {
		[1] = {
			{ 11, A }, { 12,  A },
			{ 13, A }, { 14,  A },
			{ 15, A }, { 16,  A }
		},
        [2] = {
			{ 15, A },
		},
        [3] = {
			{ 15, A },{ 13, A },
		},
        [4] = {
			{ 15, A },{ 13, A },{ 11, A },
		},
        [5] = {
			{ 15, A },{ 13, A },{ 11, A },{ 12, A },
		},
        [6] = {
			{ 15, A },{ 13, A },{ 11, A },{ 12, A },{ 14, A },
		},
        [7] = {
			{ 15, A },{ 13, A },{ 11, A },{ 12, A },{ 14, A },{ 16, A },
		},
        [8] = {
			{ 16, A },
		},
        [9] = {
			{ 16, A },{ 14, A },
		},
        [10] = {
			{ 16, A },{ 14, A },{ 12, A },
		},
        [11] = {
			{ 16, A },{ 14, A },{ 12, A },{ 11, A },
		},
        [12] = {
			{ 16, A },{ 14, A },{ 12, A },{ 11, A },{ 13, A },
		},
        [13] = {
			{ 15, A },{ 13, A },{ 11, A },{ 12, A },{ 14, A },{ 16, A },
		},
        [14] = {
			{ 11, A },{ 12, A },
		},
        [15] = {
			{ 11, A },{ 12, A },{ 13, A },{ 14, A },
		},
        [16] = {
			{ 11, A },{ 12, A },{ 13, A },{ 14, A },{ 15, A },{ 16, A },
		},
	}
}

COMPONENT.Patterns = {
	["auto_whelen_justice"] = {
		["all"] = { 1 },
        ["on"] = { 1,1,0,1,1,0,0,0,0,1,1,0,1,1,0,0,2,2,3,3,4,4,5,5,6,6,7,7,0,0,0,0  },
        ["test"] = { 2,3,4,5,6,7,10,7,9,8,10,8,10,7,9,8,10,8,10,9,8,10,8,10,9,8,10,8,0,0,0,0,1,1,0,1,1,0,0,0,0,1,1,0,1,1,0,0 },
    },
	["whelen_justice_corner"] = {
		["all"] = { 1 },
		["on"] = { 2,2,2,2,3,3,3,3 },
    },
	["whelen_justice_traffic"] = {
		["all"] = { 1 },
		["warn"] = { 0,0,0,0,1,1,0,1,1,0,0,0,0,1,1,0,1,1,0,0 },
		["right"] = { 2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,6,6,6,6,7,7,7,7,0,0,0,0,1,1,0,1,1,0,0,0,0,1,1,0,1,1,0,0 },
		["left"] = { 8,8,8,8,9,9,9,9,10,10,10,10,11,11,11,11,12,12,12,12,13,13,13,13,0,0,0,0,1,1,0,1,1,0,0,0,0,1,1,0,1,1,0,0 },
		["divergence"] = { 14,14,14,14,15,15,15,15,16,16,16,16,0,0,0,0,1,1,0,1,1,0,0,0,0,1,1,0,1,1,0,0 },
    },
}

COMPONENT.TrafficDisconnect = {
	["whelen_justice_traffic"] = {
		11,12,13,14,15,16
	}
}

COMPONENT.Modes = {
	Primary = {
			M1 = {
				["auto_whelen_justice"] = "test",
                ["whelen_justice_corner"] = "on"
			},
			M2 = {
				["auto_whelen_justice"] = "all",
                ["whelen_justice_corner"] = "all"
			},
			M3 = {
				["auto_whelen_justice"] = "all",
                ["whelen_justice_corner"] = "all"
			},
		},
	Auxiliary = {
			W = {
				["whelen_justice_traffic"] = "warn"
			},
			L = {
				["whelen_justice_traffic"] = "left"
			},
			R = {
				["whelen_justice_traffic"] = "right"
			},
			D = {
				["whelen_justice_traffic"] = "divergence"
			}
	}
}

EMVU:AddAutoComponent( COMPONENT, name )
