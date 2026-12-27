-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/w4nou_federal_signal_lp_200.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"

local name = "Federal Signal - LP 200"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/federal_signal_lp_200.mdl"
COMPONENT.Lightbar = true
COMPONENT.Skin = 0
COMPONENT.Category = "Lightbar"
COMPONENT.NotLegacy = true
COMPONENT.Bodygroups = {}
COMPONENT.UsePhases = true
COMPONENT.DefaultColors = {
	[1] = "BLUE",
}

COMPONENT.Meta = {
	gyro_main = {
		AngleOffset = -90,
		W = 1,
		H = 1.6,
		Sprite = "sprites/emv/square_src.vtf",
		WMult = 1.5,
		Scale = 1.5,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = 90
    },
}

COMPONENT.Positions = {
	[1] = { Vector( 0 ,2.2 ,2 ), Angle( 0, 0, 0 ), "gyro_main",1 },

	[2] = { Vector( 1.1 ,1.9 ,2 ), Angle( 0, -30, 0 ), "gyro_main",1 },
	[3] = { Vector( 1.9, 1.1 ,2  ), Angle( 0, -60, 0 ), "gyro_main",1 },

	[4] = { Vector( 2.2,0,2 ), Angle( 0, -90, 0 ), "gyro_main",1 },

	[5] = { Vector(  1.9 ,-1.1 ,2 ), Angle( 0, -120, 0 ), "gyro_main",1 },
	[6] = { Vector( 1.1,-1.9,2 ), Angle( 0, -150, 00 ), "gyro_main",1 },

	[7] = { Vector( 0, -2.2 ,2  ), Angle( 0, 180, 0 ), "gyro_main",1 },

	[8] = { Vector( -1.1 ,-1.9 ,2 ), Angle( 0, 150, 0 ), "gyro_main",1 },
	[9] = { Vector( -1.9 ,-1.1 ,2 ), Angle( 0, 120, 0 ), "gyro_main",1 },

	[10] = { Vector( -2.2 ,0 ,2 ), Angle( 0, 90, 0 ), "gyro_main",1 },

	[11] = { Vector( -1.9, 1.1 ,2  ), Angle( 0, 60, 0 ), "gyro_main",1 },
	[12] = { Vector( -1.1,1.9,2 ), Angle( 0, 30, 0 ), "gyro_main",1 },
}

COMPONENT.Sections = {
	["gyro_main"] = {
		{
			{1,"_1"},{2,"_1"},
			{3,"_1"},{4,"_1"},
			{5,"_1"},{6,"_1"},
		}		
	},
	["gyro"] = {
		[1] = {{1,"_1"},{2,"_1"},{3,"_1"}},
		[2] = {{2,"_1"},{3,"_1"},{4,"_1"}},
		[3] = {{3,"_1"},{4,"_1"},{5,"_1"}},
		[4] = {{4,"_1"},{5,"_1"},{6,"_1"}},
		[5] = {{5,"_1"},{6,"_1"},{7,"_1"}},
		[6] = {{6,"_1"},{7,"_1"},{8,"_1"}},
		[7] = {{7,"_1"},{8,"_1"},{9,"_1"}},
		[8] = {{8,"_1"},{9,"_1"},{10,"_1"}},
		[9] = {{9,"_1"},{10,"_1"},{11,"_1"}},
		[10] = {{10,"_1"},{11,"_1"},{12,"_1"}},
		[11] = {{11,"_1"},{12,"_1"},{1,"_1"}},
		[12] = {{12,"_1"},{1,"_1"},{2,"_1"}},
		[17] = {{1,"_1"},{2,"_1"},{3,"_1"},{4,"_1"},{5,"_1"},{6,"_1"},{7,"_1"},{8,"_1"},{9,"_1"},{10,"_1"},{11,"_1"},{12,"_1"}},			
	}
}

COMPONENT.Patterns = {
	["gyro"] = {
		["code1"] = {
			1,2,3,4,5,6,7,8,9,10,11,12
		},
		["code1B"] = {
			17,17,0,0
		},
	}
}

COMPONENT.Modes = {
	Primary = {
			M1 = {
				["gyro"] = "code1",
			},
			M2 = {
				["gyro"] = "code1",
			},
			M3 = {
				["gyro"] = "code1",
			}
	},
	Auxiliary = {},
}

EMVU:AddAutoComponent( COMPONENT, name )
