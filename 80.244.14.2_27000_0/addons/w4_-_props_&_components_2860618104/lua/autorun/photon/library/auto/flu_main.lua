-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/flu_main.lua
AddCSLuaFile()

local A = "AMBER"

local name = "FLU Main w4nou"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/flu/FLU_main.mdl"
COMPONENT.Lightbar = true
COMPONENT.Skin = 0
COMPONENT.Category = "Auxiliary"
COMPONENT.Bodygroups = {}

COMPONENT.Meta = {
	FLU_main = {
		AngleOffset = -90,
		W = 5,
		H = 5,
		Sprite = "sprites/emv/light_circle",
		WMult = 1,
        Scale = 2,
        EmitArray = {
			Vector( 1.5, 0, 0 ),
			Vector( 0, 0, 0 ),
			Vector( -1.5, 0, 0 )
		}
	}
}

COMPONENT.Positions = {

	[1] = { Vector( -23, -115, 70 ), Angle( 0, 180, 0 ), "FLU_main" },
	[2] = { Vector( -14.75, -115, 70 ), Angle( 0, 180, 0 ), "FLU_main" },

    [3] = { Vector( -7, -115, 70 ), Angle( 0, 180, 0 ), "FLU_main" },
    [4] = { Vector( 0.75, -115, 70 ), Angle( 0, 180, 0 ), "FLU_main" },
    
    [5] = { Vector( 8.5, -115, 70 ), Angle( 0, 180, 0 ), "FLU_main" },
    [6] = { Vector( 15.75, -115, 70 ), Angle( 0, 180, 0 ), "FLU_main" },
    
    [7] = { Vector( 23.75, -115, 70 ), Angle( 0, 180, 0 ), "FLU_main" },

}

COMPONENT.Sections = {
	["FLU_main"] = {
        [1] = { { 1, A } } ,
		[2] = { { 2, A } },
        [3] = { { 3, A } },
        [4] = { { 4, A } },
        [5] = { { 5, A } },
        [6] = { { 6, A } },
        [7] = { { 7, A } },
    },
    ["FLU_left"] = {
        [1] = { { 1, A },{ 2, A } ,{ 3, A },{ 4, A } },
    },
    ["FLU_right"] = {
        [1] = { { 7, A },{ 6, A } ,{ 5, A },{ 4, A } },
    },
    ["FLU_all"] = {
        [1] = { { 1, A },{ 2, A } ,{ 3, A },{ 4, A },{ 5, A } ,{ 6, A },{ 7, A } },
	}
}

COMPONENT.Patterns = {
	["FLU_main"] = {
        ["none"] = { 0 },
        ["left"] = { 1,2,3,4,5,6,7,0 },
        ["right"] = { 7,6,5,4,3,2,1,0 }
    },
    ["FLU_all"] = {
        ["warn"] = {1,1,1,0,0,0 },
    },
    ["FLU_right"] = {
        ["FLU_right"] = {1,1,1,0,0,0, },
    },
    ["FLU_left"] = {
        ["FLU_left"] = {1,1,1,0,0,0 },
    },
}

COMPONENT.Modes = {
	Primary = {
		M1 = {
			["FLU_main"] = "none"
        },
        M2 = {
			["FLU_main"] = "none"
        },
        M3 = {
			["FLU_main"] = "none"
		}
	},
	Auxiliary = {
		W = {
			["FLU_all"] = "warn"
		},
		L = {
			["FLU_main"] = "left"
		},
        R = {
			["FLU_main"] = "right"
			},
		FL = {
			["FLU_left"] = "FLU_left"
        },
        FR = {
			["FLU_right"] = "FLU_right"
        }
	}
}

EMVU:AddAutoComponent( COMPONENT, name )
