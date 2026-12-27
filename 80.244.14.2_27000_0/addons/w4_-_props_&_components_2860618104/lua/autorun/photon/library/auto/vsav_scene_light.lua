-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/vsav_scene_light.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"

local name = "LED VSAV Scene Light"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/led_scene_light_vsav.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {}
COMPONENT.Category = "LIGHTBAR"
COMPONENT.NotLegacy = true
COMPONENT.DefaultColors = {
	[1] = "S_WHITE",
	[2] = "S_WHITE"
}

COMPONENT.Meta = {
	led = {
		AngleOffset = 0,
		W = 1,
		H = 1,
		Sprite = "sprites/emv/circular_src",
		Scale = .5,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = 0
	},
	led_ = {
		AngleOffset = 0,
		W = 1,
		H = 1,
		Sprite = "sprites/emv/circular_src",
		Scale = 0.25,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = -45
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 2.1, .85, -0.6 ), Angle( 0, 180, 40 ), "led" },
	[2] = { Vector( 1.2, .85, -0.6 ), Angle( 0, 180, 40), "led" },
	[3] = { Vector( 0.3, .85, -0.6 ), Angle( 0, 180, 40 ), "led" },
	[4] = { Vector( -0.3, .85, -0.6 ), Angle( 0, 180, 40 ), "led" },
	[5] = { Vector( -1.2, .85, -0.6 ), Angle( 0, 180, 40 ), "led" },
	[6] = { Vector( -2.1, .85, -0.6 ), Angle( 0, 180, 40 ), "led" },
	[7] = { Vector( 2.1, .85, -0.6 ), Angle( 0, 180, 40 ), "led_" },
	[8] = { Vector( 1.2, .85, -0.6 ), Angle( 0, 180, 40), "led_" },
	[9] = { Vector( 0.3, .85, -0.6 ), Angle( 0, 180, 40 ), "led_" },
	[10] = { Vector( -0.3, .85, -0.6 ), Angle( 0, 180, 40 ), "led_" },
	[11] = { Vector( -1.2, .85, -0.6 ), Angle( 0, 180, 40 ), "led_" },
	[12] = { Vector( -2.1, .85, -0.6 ), Angle( 0, 180, 40 ), "led_" },
	
}

COMPONENT.Sections = {
	["section"] = {

 		[1] =  {{ 1, "_1"}, { 2, "_1"}, { 3, "_2"}, { 4, "_2"}, { 5, "_2"}, { 6, "_1"},{ 7, "_1"}, { 8, "_1"}, { 9, "_2"}, { 10, "_2"}, { 11, "_2"}, { 12, "_1"} },

	}
}

COMPONENT.Patterns = {
	["section"] = {
		["code1"] = { 1 },
		["code1A"] = { 0 },
		["code2"] = { 1,1,0,0 },
		["code2A"] = { 0 },
		["code3"] = { 1,0 },
		["code3A"] = { 0 },
	}
}

COMPONENT.Modes = {
	Primary = {
			M1 = {
				["section"] = "code1",
				
			},
			M2 = {
				["section"] = "code2",
			},
			M3 = {
				["section"] = "code3",
			}
		},
	Auxiliary = {},
	Illumination = {
		F = {
			{ 1, SW }, { 2, SW }, { 3, SW }, { 4, SW }, { 5, SW }, { 6, SW },{ 7, SW }, { 8, SW }, { 9, SW }, { 10, SW }, { 11, SW }, { 12, SW },
		},
		T = {
			{ 1, SW }, { 2, SW }, { 3, SW }, { 4, SW }, { 5, SW }, { 6, SW },{ 7, SW }, { 8, SW }, { 9, SW }, { 10, SW }, { 11, SW }, { 12, SW },
		},
	},
}
		
			

EMVU:AddAutoComponent( COMPONENT, name )
