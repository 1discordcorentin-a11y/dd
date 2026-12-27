-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/w4nou_pare_soleil_gendarmerie.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"
local G = "GREEN"
local RB = "BLUE/RED"

local name = "W4nou - Pare Soleil Gendarmerie"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/pare_soleil_gendarmerie.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {}
COMPONENT.NotLegacy = true
COMPONENT.Category = "Equipment"

COMPONENT.Meta = {
	pare_soleil = {
		AngleOffset = -90,
		W = 2.5,
		H = 2.5,
		Sprite = "sprites/emv/led_4",
		Scale = 1.5,
		WMult = .25
    },
}

COMPONENT.Positions = {

    [1] = { Vector( 2.5, .55, -0.4 ), Angle( 0, 0, 0 ), "pare_soleil" },
    [2] = { Vector( -3.6, .55, -0.4 ), Angle( 0, 0, 0 ), "pare_soleil" },

}

COMPONENT.Sections = {
	["led"] = { 
        [1] = {{1, "BLUE"}},
        [2] = {{2, "BLUE"}},
	},
}

COMPONENT.Patterns = {
	["led"] = {
        ["M1"] = {1,1,1,2,2,2},
        ["M2"] = {1,1,0,1,1,2,2,0,2,2},
        ["M3"] = {1,0,1,2,0,2,0},
    },
}

COMPONENT.Modes = {
	Primary = {
		M1 = { 
			["led"] = "M1",
		},
		M2 = { 
			["led"] = "M2",
		},
		M3 = { 
            ["led"] = "M3",
		}
	},
	Auxiliary = {
		L = {		},
		R = {		},
		D = {		},
	},
	Illumination = {
		T = {		},
		F = {		}
	}
}

EMVU:AddAutoComponent( COMPONENT, name )
