-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/w4_phare_recherche.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"

local name = "Phare Recherche"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/phare_recherche.mdl"
COMPONENT.Bodygroups = {}
COMPONENT.Category = "EXTERIOR"
COMPONENT.NotLegacy = true
COMPONENT.RotationEnabled = true


COMPONENT.Meta = {
	phare_meta = {
		AngleOffset = 0,
		W = 4,
		H = 4,
		Sprite = "sprites/emv/small_led",
        Scale = .5,
		WMult = .5,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = 90
	}
}

COMPONENT.Bones = {
    ["MAIN"] = {
        Bone = 1,
        AxisP = "y",
        AxisY = "y",
        AxisR = "y"
    },
}

-- Angle, Speed
COMPONENT.BoneOperations = {
    [1] = {
        Default = { "S", 0, 10 },
        Illumination = {
            F = { "S", 0, 10 },
            L = { "S", 90, 10 },
            R = { "S", 180, 10 },
            B = { "S", -90, 10 },
        },
    },
}

COMPONENT.Positions = {
	[1] = {{"RE", "MAIN", Vector( 0,0.25, 0 ), Angle( 0, 0, 0 )}, nil, "phare_meta" },
}

COMPONENT.Sections = {
	["phare"] = {
		[1] =  {{ 1, "WHITE"}},
    },
}

COMPONENT.Patterns = {
	["phare"] = {
		["full"] = { 1 },
	}
}

COMPONENT.Modes = {
	Primary = {
		M1 = {["phare"] = "full",},
	},
	Auxiliary = {},
	Illumination = {
		F = {
			{ 1, W },
		},
		L = {
			{ 1, W },
		},
		R = {
			{ 1, W },
		},
		B = {
			{ 1, W },
		},
	},
}	

EMVU:AddAutoComponent( COMPONENT, name )
