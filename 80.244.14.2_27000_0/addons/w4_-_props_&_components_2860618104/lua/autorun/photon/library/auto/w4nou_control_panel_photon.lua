-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/w4nou_control_panel_photon.lua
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

local name = "W4nou - Control Panel"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/panel_control.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {}
COMPONENT.NotLegacy = true
COMPONENT.Category = "Equipment"

COMPONENT.Meta = {
	auto_cencom_led = {
		AngleOffset = 0,
		W = .20,
		H = .20,
		WMult = .8,
		Sprite = "sprites/emv/small_led",
		Scale = .10,
		NoLegacy = true,
		DirAxis = "Right",
		DirOffset = -90
	},
}

COMPONENT.Positions = {

    [1] = { Vector( -1.60, -1.455, 1.535 ), Angle( 90, 90, -90 ), "auto_cencom_led" },
	[2] = { Vector( 0.29, -1.455, 1.535 ), Angle( 90, 90, -90 ), "auto_cencom_led" },
	[3] = { Vector( 2.25, -1.455, 1.535 ), Angle( 90, 90, -90 ), "auto_cencom_led" },
	[4] = { Vector( -1.60, -1.455, -0.48 ), Angle( 90, 90, -90 ), "auto_cencom_led" },
	[5] = { Vector( 0.29, -1.455, -0.48 ), Angle( 90, 90, -90 ), "auto_cencom_led" },
    [6] = { Vector( 2.25, -1.455, -0.48 ), Angle( 90, 90, -90 ), "auto_cencom_led" },

}

COMPONENT.Sections = {
    ["auto"] = {
		[1] = { { 1, G },{ 2, G },{ 3, G },{ 4, G },{ 5, G },{ 6, G } },
    },
    ["siren_button"] = {
		[1] = { { 1, R } },
    },
    ["emergency_button"] = {
		[1] = { { 2, G } },
    },
    ["left_button"] = {
		[1] = { { 4, A } },
    },
    ["diverge_button"] = {
		[1] = { { 5, A } },
    },
    ["right_button"] = {
		[1] = { { 6, A } },
	},
}

COMPONENT.Patterns = {
    ["siren_button"] = {
		["on"] = { 1 },
		["off"] = { 0 },
    },
	["emergency_button"] = {
		["on"] = { 1 },
		["m2"] = { 1,1,0,0},
		["m3"] = { 1,0},
		["off"] = { 0 },
    },
    ["diverge_button"] = {
		["on"] = { 1,1,1,0,0,0 },
		["off"] = { 0 },
    },
    ["left_button"] = {
		["on"] = { 1,1,1,0,0,0 },
		["off"] = { 0 },
    },
    ["right_button"] = {
		["on"] = { 1,1,1,0,0,0 },
		["off"] = { 0 },
	}
    
}

COMPONENT.Modes = {
	Primary = {
		M1 = { 
			["emergency_button"] = "on",
            ["diverge_button"] = "off",
            ["left_button"] = "off",
            ["right_button"] = "off",
		},
		M2 = { 
			["emergency_button"] = "m2",
            ["diverge_button"] = "off",
            ["left_button"] = "off",
            ["right_button"] = "off",
		},
		M3 = { 
            ["emergency_button"] = "m3",
            ["siren_button"] = "on",
            ["diverge_button"] = "off",
            ["left_button"] = "off",
            ["right_button"] = "off",
		}
	},
	Auxiliary = {
		L = {
			["left_button"] = "on",
		},
		R = {
			["right_button"] = "on",
		},
		D = {
			["diverge_button"] = "on",
		},
	},
	Illumination = {
		T = {
			{ 3, G }
		},
		F = {
			{ 3, G }
		}
	}
}

EMVU:AddAutoComponent( COMPONENT, name )
