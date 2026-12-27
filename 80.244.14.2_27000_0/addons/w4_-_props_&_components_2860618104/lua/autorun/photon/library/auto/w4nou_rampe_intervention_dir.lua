-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/w4nou_rampe_intervention_dir.lua
AddCSLuaFile()

local B = "BLUE"

local name = "Rampe Intervention DIR"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/rampe_intervention_dir.mdl"
COMPONENT.Lightbar = true
COMPONENT.Skin = 0
COMPONENT.NotLegacy = true
COMPONENT.Category = "Lightbar"
COMPONENT.Bodygroups = {}
COMPONENT.DefaultColors = {
	[1] = "BLUE",
	[2] = "AMBER",
}

COMPONENT.Meta = {
	gyro_main_a = {
		NoLegacy = true,
		AngleOffset = "R",
		DirAxis = "Up",
		DirOffset = -90,
		Speed = 10,
		W = 6,
		H = 8,
		Sprite = "sprites/emv/visionslr",
		Scale = 2,
		WMult = 2,
    },
	gyro_main_b = {
		NoLegacy = true,
		AngleOffset = "R",
		DirAxis = "Up",
		DirOffset = 90,
		Speed = -10,
		W = 6,
		H = 8,
		Sprite = "sprites/emv/visionslr",
		Scale = 2,
		WMult = 2,
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 27.5, 0, 4 ), Angle( 0, 90, 0 ), "gyro_main_a" },
	[2] = { Vector( 17.5, 0, 4 ), Angle( 0, -90, 0 ), "gyro_main_b" },

	[3] = { Vector( -17.5, 0, 4 ), Angle( 0, 90, 0 ), "gyro_main_a" },
	[4] = { Vector( -27.5, 0, 4 ), Angle( 0, -90, 0 ), "gyro_main_b" },
}

COMPONENT.Sections = {
	["gyro"] = {
		[1] = {{1,"_2"},{2,"_1"},{3,"_1"},{4,"_2"}},
		[2] = {{1,"_2"},{4,"_2"}},
		[3] = {{2,"_1"},{3,"_1"}},
	}
}

COMPONENT.Patterns = {
	["gyro"] = {
		["orangebleu"] = {
			1
		},
		["orange"] = {
			2
		},
		["bleu"] = {
			3
		},
		["none"] = {
			0
		}
	}
}

COMPONENT.Modes = {
	Primary = {
			M1 = {
				["gyro"] = "orange",
			},
			M2 = {
				["gyro"] = "orangebleu",
			},
			M3 = {
				["gyro"] = "bleu",
			}
	},
	Auxiliary = {},
}

EMVU:AddAutoComponent( COMPONENT, name )
