-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/w4nou_mercura_m80_dir.lua
AddCSLuaFile()

local B = "BLUE"

local name = "Mercura M80 Dir"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/mercura_m80.mdl"
COMPONENT.Lightbar = true
COMPONENT.Skin = 0
COMPONENT.Category = "Lightbar"
COMPONENT.Bodygroups = {}
COMPONENT.DefaultColors = {
	[1] = "BLUE",
}

COMPONENT.Meta = {
	gyro_main = {
		AngleOffset = -90,
		W = 1.75,
		H = 1.75,
		Sprite = "sprites/emv/small_led",
		WMult = 2,
		Scale = 2
    },
}

COMPONENT.Positions = {

	[1] = { Vector( -0.175, -2, 3 ), Angle( 0, 180, 0 ), "gyro_main" },
	[2] = { Vector( -1.55-0.175, -1.35, 3 ), Angle( 0, 135, 0 ), "gyro_main" },

	[3] = { Vector( -2.15-0.175, 0.1, 3 ), Angle( 0, 90, 0 ), "gyro_main" },
	[4] = { Vector( -1.55-0.175, 1.6, 3 ), Angle( 0, 45, 0 ), "gyro_main" },

	[5] = { Vector( 0-0.175, 2.2, 3 ), Angle( 0, 0, 0 ), "gyro_main" },
	[6] = { Vector( 1.45-0.175, 1.6, 3 ), Angle( 0, 315, 0 ), "gyro_main" },

	[7] = { Vector( 2.1-0.175, 0.1, 3 ), Angle( 0, 270, 0 ), "gyro_main" },
	[8] = { Vector( 1.45-0.175, -1.4, 3 ), Angle( 0, 225, 0 ), "gyro_main" },
}

COMPONENT.Sections = {
	["gyro_main"] = {
		{
			{1,"_1"},{2,"_1"},
			{3,"_1"},{4,"_1"},
			{5,"_1"},{6,"_1"},
			{7,"_1"},{8,"_1"},
		}		
	},
	["gyro"] = {
		[1] = {{1,"_1"},{2,"_1"}},
		[2] = {{2,"_1"},{3,"_1"}},
		[3] = {{3,"_1"},{4,"_1"}},
		[4] = {{4,"_1"},{5,"_1"}},
		[5] = {{5,"_1"},{6,"_1"}},
		[6] = {{6,"_1"},{7,"_1"}},
		[7] = {{7,"_1"},{8,"_1"}},
		[8] = {{8,"_1"},{1,"_1"}},
	}
}

COMPONENT.Patterns = {
	["gyro"] = {
		["auto"] = {
			6,7,8,1,2,3,4,5
		},
		["none"] = {
			0
		}
	}
}

COMPONENT.Modes = {
	Primary = {
			M1 = {
				["gyro"] = "none",
			},
			M2 = {
				["gyro"] = "none",
			},
			M3 = {
				["gyro"] = "auto",
			}
	},
	Auxiliary = {},
}

EMVU:AddAutoComponent( COMPONENT, name )
