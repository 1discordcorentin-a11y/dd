-- oink.industries
-- lua source: lua/autorun/photon/library/auto/w4nou_mercura_mlx4_securite.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"
local G = "GREEN"

local name = "Mercura MLX4 Sécurité"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/mercura_mlx4.mdl"
COMPONENT.Skin = 0
COMPONENT.Lightbar = true
COMPONENT.Category = "Lightbar"
COMPONENT.Bodygroups = {}
COMPONENT.DefaultColors = {
	[1] = "AMBER",
}

COMPONENT.SubMaterials = {
  ["8"] = "models/mercura_mlx4/mercura_mlx4_securite/transparent_amber",
  ["3"] = "models/mercura_mlx4/mercura_mlx4_securite/transparent_amber",
  ["7"] = "models/mercura_mlx4/mercura_mlx4_securite/securite"
}

COMPONENT.Meta = {
	gyro_main = {
		AngleOffset = -90,
		W = 1.75,
		H = 1.75,
		Sprite = "sprites/emv/small_led",
		WMult = 2,
		Scale = 1
    },
    traffic = {
		AngleOffset = 90,
		W = 6,
		H = 5,
		Sprite = "sprites/emv/led_1x4",
		WMult = 1,
		Scale = 0.75
    },
    side_light = {
		AngleOffset = -90,
		W = 6.75,
		H = 5.5,
		Sprite = "sprites/emv/led_1x4",
		WMult = 3,
		Scale = 1
    },
}

COMPONENT.Positions = {

	[1] = { Vector( 32.75, -2, 10 ), Angle( 0, 180, 0 ), "gyro_main" },
	[2] = { Vector( 31.2, -1.35, 10 ), Angle( 0, 135, 0 ), "gyro_main" },

	[3] = { Vector( 30.6, 0.1, 10 ), Angle( 0, 90, 0 ), "gyro_main" },
	[4] = { Vector( 31.2, 1.6, 10 ), Angle( 0, 45, 0 ), "gyro_main" },

	[5] = { Vector( 32.7, 2.2, 10 ), Angle( 0, 0, 0 ), "gyro_main" },
	[6] = { Vector( 34.2, 1.6, 10 ), Angle( 0, 315, 0 ), "gyro_main" },

	[7] = { Vector( 34.85, 0.1, 10 ), Angle( 0, 270, 0 ), "gyro_main" },
	[8] = { Vector( 34.2, -1.4, 10 ), Angle( 0, 225, 0 ), "gyro_main" },

	[9] = { Vector( 20, -2, 10 ), Angle( 0, 180, 0 ), "gyro_main" },
	[10] = { Vector( 18.45, -1.35, 10 ), Angle( 0, 135, 0 ), "gyro_main" },

	[11] = { Vector( 17.85, 0.1, 10 ), Angle( 0, 90, 0 ), "gyro_main" },
	[12] = { Vector( 18.45, 1.6, 10 ), Angle( 0, 45, 0 ), "gyro_main" },

	[13] = { Vector( 19.95, 2.2, 10 ), Angle( 0, 0, 0 ), "gyro_main" },
	[14] = { Vector( 21.45, 1.6, 10 ), Angle( 0, 315, 0 ), "gyro_main" },

	[15] = { Vector( 22.1, 0.1, 10 ), Angle( 0, 270, 0 ), "gyro_main" },
	[16] = { Vector( 21.45, -1.4, 10 ), Angle( 0, 225, 0 ), "gyro_main" },

	[17] = { Vector( -20, -2, 10 ), Angle( 0, 180, 0 ), "gyro_main" },
	[18] = { Vector( -18.45, -1.35, 10 ), Angle( 0, -135, 0 ), "gyro_main" },

	[19] = { Vector( -17.85, 0.1, 10 ), Angle( 0, -90, 0 ), "gyro_main" },
	[20] = { Vector( -18.45, 1.6, 10 ), Angle( 0, -45, 0 ), "gyro_main" },

	[21] = { Vector( -20.05, 2.2, 10 ), Angle( 0, 0, 0 ), "gyro_main" },
	[22] = { Vector( -21.55, 1.6, 10 ), Angle( 0, -315, 0 ), "gyro_main" },

	[23] = { Vector( -22.2, 0.1, 10 ), Angle( 0, -270, 0 ), "gyro_main" },
	[24] = { Vector( -21.55, -1.4, 10 ), Angle( 0, -225, 0 ), "gyro_main" },

	[25] = { Vector( -32.95, -2, 10 ), Angle( 0, 180, 0 ), "gyro_main" },
	[26] = { Vector( -31.4, -1.35, 10 ), Angle( 0, -135, 0 ), "gyro_main" },

	[27] = { Vector( -30.8, 0.1, 10 ), Angle( 0, -90, 0 ), "gyro_main" },
	[28] = { Vector( -31.4, 1.6, 10 ), Angle( 0, -45, 0 ), "gyro_main" },

	[29] = { Vector( -32.9, 2.2, 10 ), Angle( 0, 0, 0 ), "gyro_main" },
	[30] = { Vector( -34.4, 1.6, 10 ), Angle( 0, -315, 0 ), "gyro_main" },

	[31] = { Vector( -35.05, 0.1, 10 ), Angle( 0, -270, 0 ), "gyro_main" },
	[32] = { Vector( -34.4, -1.4, 10 ), Angle( 0, -225, 0 ), "gyro_main" },

	[33] = { Vector( 16.25, -5.15, 7.75 ), Angle( 0, 0, 0 ), "traffic" },
	[34] = { Vector( 9.75, -5.15, 7.75 ), Angle( 0, 0, 0 ), "traffic" },

	[35] = { Vector( 3.25, -5.15, 7.75 ), Angle( 0, 0, 0 ), "traffic" },
	[36] = { Vector( -3.25, -5.15, 7.75 ), Angle( 0, 0, 0 ), "traffic" },

	[37] = { Vector( -9.75, -5.15, 7.75 ), Angle( 0, 0, 0 ), "traffic" },
	[38] = { Vector( -16.25, -5.15, 7.75 ), Angle( 0, 0, 0 ), "traffic" },

	[39] = { Vector( -34.2, 0.1, 4.25 ), Angle( 0, 90, -12 ), "side_light" },
	[40] = { Vector( 34.2, 0.1, 4.25 ), Angle( 0, -90, -12 ), "side_light" },
}

COMPONENT.Sections = {
	["gyro_main"] = {
		{
			{1,A},{2,A},
			{3,A},{4,A},
			{5,A},{6,A},
			{7,A},{8,A},
			{9,A},{10,A},
			{11,A},{12,A},
			{13,A},{14,A},
			{15,A},{16,A},
			{17,A},{18,A},
			{19,A},{20,A},
			{21,A},{22,A},
			{23,A},{24,A},
			{25,A},{26,A},
			{27,A},{28,A},
			{29,A},{30,A},
			{31,A},{32,A},
			{33,A},{34,A},
			{35,A},{36,A},
			{37,A},{38,A},
			{39,A},{40,A}
		}		
	},
	["gyro_left"] = {
		[1] = {{1,A},{2,A},{9,A},{10,A}},
		[2] = {{2,A},{3,A},{10,A},{11,A}},
		[3] = {{3,A},{4,A},{11,A},{12,A}},
		[4] = {{4,A},{5,A},{12,A},{13,A}},
		[5] = {{5,A},{6,A},{13,A},{14,A}},
		[6] = {{6,A},{7,A},{14,A},{15,A}},
		[7] = {{7,A},{8,A},{15,A},{16,A}},
		[8] = {{8,A},{1,A},{16,A},{1,A}},
	},
	["gyro_right"] = {
		[1] = {{21,A},{22,A},{29,A},{30,A}},
		[2] = {{20,A},{21,A},{28,A},{29,A}},
		[3] = {{19,A},{20,A},{27,A},{28,A}},
		[4] = {{18,A},{19,A},{26,A},{27,A}},
		[5] = {{17,A},{18,A},{25,A},{26,A}},
		[6] = {{24,A},{17,A},{32,A},{25,A}},
		[7] = {{23,A},{24,A},{31,A},{32,A}},
		[8] = {{22,A},{23,A},{30,A},{31,A}},
	},
	["traffic"] = {
		[1] = {{33,A},{34,A},{37,A},{38,A}},
		[2] = {{35,A},{36,A}},
		[3] = {{33,A}},
		[4] = {{33,A},{34,A}},
		[5] = {{33,A},{34,A},{35,A}},
		[6] = {{33,A},{34,A},{35,A},{36,A}},
		[7] = {{33,A},{34,A},{35,A},{36,A},{37,A}},
		[8] = {{33,A},{34,A},{35,A},{36,A},{37,A},{38,A}},
		[9] = {{38,A}},
		[10] = {{38,A},{37,A}},
		[11] = {{38,A},{37,A},{36,A}},
		[12] = {{38,A},{37,A},{36,A},{35,A}},
		[13] = {{38,A},{37,A},{36,A},{35,A},{34,A}},
		[14] = {{38,A},{37,A},{36,A},{35,A},{34,A},{33,A}},		
		[15] = {{35,A},{36,A}},
		[16] = {{34,A},{35,A},{36,A},{37,A}},
		[17] = {{33,A},{34,A},{35,A},{36,A},{37,A},{38,A}},
	},
}

COMPONENT.Patterns = {
	["gyro_right"] = {
		["auto"] = {
			1,2,3,4,5,6,7,8
		}
	},
	["gyro_left"] = {
		["auto"] = {
			1,2,3,4,5,6,7,8
		}
	},
	["traffic"] = {
		["auto"] = {
			1,1,1,2,2,2
		},
		["left"] = {
			3,3,4,4,5,5,6,6,7,7,0,0,0,8,8,8,0,0,8,8,8,0,0,0
		},
		["right"] = {
			9,9,10,10,11,11,12,12,13,13,0,0,0,14,14,14,0,0,14,14,14,0,0,0
		},
		["diverge"] = {
			15,15,16,16,0,0,0,17,17,17,0,0,17,17,17,0,0,0
		},
		["auto_bis"] = {
		},
	}
}

COMPONENT.TrafficDisconnect = {
	["traffic"] = {
		33,34,35,36,37,38
	}
}

COMPONENT.Modes = {
	Primary = {
			M1 = {
				["gyro_right"] = "auto",
				["gyro_left"] = "auto",
				["traffic"] = "auto_bis",
			},
			M2 = {
				["gyro_right"] = "auto",
				["gyro_left"] = "auto",
				["traffic"] = "auto_bis",
			},
			M3 = {
				["gyro_right"] = "auto",
				["gyro_left"] = "auto",
				["traffic"] = "auto",
			}
	},
	Auxiliary = {
			C = {
				["traffic"] = "auto",
			},
			L = {
				["traffic"] = "left",
            },
			R = {
				["traffic"] = "right",
            },
			D = {
				["traffic"] = "diverge",
            }
	},
	Illumination = {
		R = {
			{ 40, W }
		},
		L = {
			{ 39, W }
		},
		F = {
			{ 39, W },{ 40, W }
		},
		T = {
			{ 39, W },{ 40, W }
		}
	}
}

EMVU:AddAutoComponent( COMPONENT, name )
