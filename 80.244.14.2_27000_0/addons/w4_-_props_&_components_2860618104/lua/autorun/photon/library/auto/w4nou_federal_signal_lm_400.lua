-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/w4nou_federal_signal_lm_400.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"

local name = "Federal Signal - LM 400"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/federal_signal_lm_400.mdl"
COMPONENT.Lightbar = true
COMPONENT.Skin = 0
COMPONENT.Category = "Lightbar"
COMPONENT.Bodygroups = {}
COMPONENT.UsePhases = true
COMPONENT.NotLegacy = true
COMPONENT.DefaultColors = {
	[1] = "BLUE",
}

COMPONENT.Meta = {
	gyro_main = {
		AngleOffset = -90,
		W = 1.5,
		H = 1.75,
		Sprite = "sprites/emv/square_src.vtf",
		WMult = 2,
		Scale = 2,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = 90
    },
}

COMPONENT.Positions = {

	[1] = { Vector( 0 ,3.5 ,2 ), Angle( 0, -90+90, 0 ), "gyro_main",1 },
	[2] = { Vector( 1.4,3.225,2 ), Angle( 0, -112.5+90, 0 ), "gyro_main",1 },
	[3] = { Vector( 2.625, 2.475 ,2  ), Angle( 0, -135+90, 0 ), "gyro_main",1 },
	[4] = { Vector( 3.45 ,1.35 ,2 ), Angle( 0, -157.5+90, 0 ), "gyro_main",1 },
	
	[5] = { Vector( 3.75 ,0 ,2 ), Angle( 0, 180+90, 0 ), "gyro_main",1 },
	[6] = { Vector( 3.45 ,-1.35 ,2 ), Angle( 0, 157.5+90, 0 ), "gyro_main",1 },
	[7] = { Vector( 2.625, -2.475 ,2  ), Angle( 0, 135+90, 0 ), "gyro_main",1 },
	[8] = { Vector( 1.4,-3.225,2 ), Angle( 0, 112.5+90, 00 ), "gyro_main",1 },

	[9] = { Vector(  0 ,-3.5 ,2 ), Angle( 0, 90+90, 0 ), "gyro_main",1 },
	[10] = { Vector( -1.4,-3.225,2 ), Angle( 0, 62.5+90, 0 ), "gyro_main",1 },
	[11] = { Vector( -2.625, -2.475 ,2  ), Angle( 0, 45+90, 0 ), "gyro_main",1 },
	[12] = { Vector( -3.45 ,-1.35 ,2 ), Angle( 0, 22.5+90, 0 ), "gyro_main",1 },

	[13] = { Vector( -3.75 ,0 ,2 ), Angle( 0, 0+90, 0 ), "gyro_main",1 },
	[14] = { Vector( -3.45 ,1.35 ,2 ), Angle( 0, -22.5+90, 0 ), "gyro_main",1 },
	[15] = { Vector( -2.625, 2.475 ,2  ), Angle( 0, -45+90, 0 ), "gyro_main",1 },
	[16] = { Vector( -1.4,3.225,2 ), Angle( 0, -62.5+90, 0 ), "gyro_main",1 },

	-- [1] = { Vector( 0 ,3.5 ,2 ), Angle( 0, -90, 0 ), "gyro_main" },
	-- [2] = { Vector( 1.4,3.225,2 ), Angle( 0, -112.5, 0 ), "gyro_main" },
	-- [3] = { Vector( 2.625, 2.475 ,2  ), Angle( 0, -135, 0 ), "gyro_main" },
	-- [4] = { Vector( 3.45 ,1.35 ,2 ), Angle( 0, -157.5, 0 ), "gyro_main" },
	
	-- [5] = { Vector( 3.75 ,0 ,2 ), Angle( 0, 180, 0 ), "gyro_main" },
	-- [6] = { Vector( 1.4,-3.225,2 ), Angle( 0, 112.5, 0 ), "gyro_main" },
	-- [7] = { Vector( 2.625, -2.475 ,2  ), Angle( 0, 135, 0 ), "gyro_main" },
	-- [8] = { Vector( 3.45 ,-1.35 ,2 ), Angle( 0, 157.5, 0 ), "gyro_main" },

	-- [9] = { Vector( -3.75 ,0 ,2 ), Angle( 0, 0, 0 ), "gyro_main" },
	-- [10] = { Vector( -1.4,3.225,2 ), Angle( 0, -62.5, 0 ), "gyro_main" },
	-- [11] = { Vector( -2.625, 2.475 ,2  ), Angle( 0, -45, 0 ), "gyro_main" },
	-- [12] = { Vector( -3.45 ,1.35 ,2 ), Angle( 0, -22.5, 0 ), "gyro_main" },

	-- [13] = { Vector( 0 ,-3.5 ,2 ), Angle( 0, 90, 0 ), "gyro_main" },
	-- [14] = { Vector( -1.4,-3.225,2 ), Angle( 0, 62.5, 0 ), "gyro_main" },
	-- [15] = { Vector( -2.625, -2.475 ,2  ), Angle( 0, 45, 0 ), "gyro_main" },
	-- [16] = { Vector( -3.45 ,-1.35 ,2 ), Angle( 0, 22.5, 0 ), "gyro_main" },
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
		[11] = {{11,"_1"},{12,"_1"},{13,"_1"}},
		[12] = {{12,"_1"},{13,"_1"},{14,"_1"}},	
		[13] = {{13,"_1"},{14,"_1"},{15,"_1"}},
		[14] = {{14,"_1"},{15,"_1"},{16,"_1"}},
		[15] = {{15,"_1"},{16,"_1"},{1,"_1"}},
		[16] = {{16,"_1"},{1,"_1"},{2,"_1"}},
		[17] = {{1,"_1"},{2,"_1"},{3,"_1"},{4,"_1"},{5,"_1"},{6,"_1"},{7,"_1"},{8,"_1"},{9,"_1"},{10,"_1"},{11,"_1"},{12,"_1"},{13,"_1"},{14,"_1"},{15,"_1"},{16,"_1"}},			
	}
}

COMPONENT.Patterns = {
	["gyro"] = {
		["code1"] = {
			1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13,14,14,15,15,16,16
		},
		["code1A"] = {
			1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13,14,14,15,15,16,16
		},
		["code1B"] = {
			10,10,11,11,12,12,13,13,14,14,15,15,16,16,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9
		},
		["code2"] = {
			1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16
		},
		["code2A"] = {
			1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16
		},
		["code2B"] = {
			10,11,12,13,14,15,16,1,2,3,4,5,6,7,8,9
		},
		["code3"] = {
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
				["gyro"] = "code2",
			},
			M3 = {
				["gyro"] = "code3",
			}
	},
	Auxiliary = {},
}

EMVU:AddAutoComponent( COMPONENT, name )

AddCSLuaFile()
