-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/flu_up.lua
AddCSLuaFile()

local A = "AMBER"

local name = "FLU Up w4nou"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/flu/FLU_croix_up.mdl"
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

	[1] = { Vector( -23, -112, 94 ), Angle( 0, 180, 0 ), "FLU_main" },
	[2] = { Vector( -23, -112, 86 ), Angle( 0, 180, 0 ), "FLU_main" },

    [3] = { Vector( -23, -112, 78 ), Angle( 0, 180, 0 ), "FLU_main" },
    [4] = { Vector( 24, -112, 94 ), Angle( 0, 180, 0 ), "FLU_main" },
    
    [5] = { Vector( 24, -112, 86 ), Angle( 0, 180, 0 ), "FLU_main" },
    [6] = { Vector( 24, -112, 78 ), Angle( 0, 180, 0 ), "FLU_main" },
    
    [7] = { Vector(  1.2, -112, 90.75 ), Angle( 0, 180, 0 ), "FLU_main" },
    [8] = { Vector(  8, -112, 97 ), Angle( 0, 180, 0 ), "FLU_main" },
    
    [9] = { Vector( 8, -112, 84.75), Angle( 0, 180, 0 ), "FLU_main" },
    [10] = { Vector( -6.25, -112, 84.75 ), Angle( 0, 180, 0 ), "FLU_main" },

    [11] = { Vector( -6.25, -112, 97 ), Angle( 0, 180, 0 ), "FLU_main" },
    [12] = { Vector( 15.5, -112, 104.25 ), Angle( 0, 180, 0 ), "FLU_main" },
    
    [13] = { Vector( 15.25 , -112, 77.75 ), Angle( 0, 180, 0 ), "FLU_main" },
    [14] = { Vector( -13.5, -112, 77.75 ), Angle( 0, 180, 0 ), "FLU_main" },
    
    [15] = { Vector( -13.5, -112, 104.25 ), Angle( 0, 180, 0 ), "FLU_main" },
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
        [8] = { { 8, A } } ,
		[9] = { { 9, A } },
        [10] = { { 10, A } },
        [11] = { { 11, A } },
        [12] = { { 12, A } },
        [13] = { { 13, A } },
        [14] = { { 14, A } },
        [15] = { { 15, A } },
    },
    ["FLU_left"] = {
        [1] = { { 1, A },{ 2, A } ,{ 3, A },{ 14, A },{ 10, A },{ 7, A },{ 8, A },{ 12, A } },
    },
    ["FLU_right"] = {
        [1] = { { 4, A },{ 5, A } ,{ 6, A },{ 13, A },{ 9, A },{ 7, A },{ 11, A },{ 15, A } },
    },
    ["FLU_croix"] = {
        [1] = { { 14, A },{ 10, A } ,{ 7, A },{ 15, A },{ 11, A },{ 8, A },{ 12, A },{ 9, A },{ 13, A } },
    },
    ["FLU_all"] = {
        [1] = { { 1, A },{ 2, A } ,{ 3, A },{ 4, A },{ 5, A },{ 6, A },{ 7, A },{ 8, A },{ 9, A },{ 10, A } ,{ 11, A },{ 12, A },{ 13, A },{ 14, A },{ 15, A } },
	}
}

COMPONENT.Patterns = {
	["FLU_main"] = {
        ["none"] = { 0 },
    },
    ["FLU_all"] = {
        ["warn"] = { 1,1,1,0,0,0 },
    },
    ["FLU_right"] = {
        ["FLU_right"] = {1,1,1,0,0,0 },
    },
    ["FLU_left"] = {
        ["FLU_left"] = {1,1,1,0,0,0 },
    },
    ["FLU_croix"] = {
        ["FLU_croix"] = {1,1,1,0,0,0 },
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
		FL = {
			["FLU_left"] = "FLU_left"
        },
        FR = {
			["FLU_right"] = "FLU_right"
        },
        FD = {
            ["FLU_croix"] = "FLU_croix"
        }
	}
}

EMVU:AddAutoComponent( COMPONENT, name )
