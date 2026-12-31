-- oink.industries
-- lua source: lua/autorun/photon/library/auto/gyroled_orange.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "AMBER"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"
local G = "GREEN"
local RB = "BLUE/RED"

local name = "Gyroled Orange"

local COMPONENT = {}

COMPONENT.Model = "models/mrssx/gyroled.mdl"
COMPONENT.Skin = 1
COMPONENT.Bodygroups = {}
COMPONENT.NotLegacy = true
COMPONENT.ForwardTranslation = true
COMPONENT.UsePhases = true
COMPONENT.Category = "vLife"

COMPONENT.Meta = {
	gyroledangler = {
		AngleOffset = 90,
		W = 1.5,
		H = 1.5,
		Sprite = "sprites/emv/light_half_circle",
		Scale = 2.5,
		WMult = 1,
	},
}

COMPONENT.Positions = {
	[1] = { Vector( 1.36, -1.3, 2.3 ), Angle( 0, 45, 0 ), "gyroledangler" },
	[2] = { Vector( 1.9, 0, 2.3 ), Angle( 0, 90, 0 ), "gyroledangler" },	
	[3] = { Vector( 1.3, 1.4, 2.3 ), Angle( 0, 135, 0 ), "gyroledangler" },	
	[4] = { Vector( 0, 1.9, 2.3 ), Angle( 0, 180, 0 ), "gyroledangler" },	
	[5] = { Vector( -1.4, 1.3, 2.3 ), Angle( 0, 225, 0 ), "gyroledangler" },	
	[6] = { Vector( -1.9, 0, 2.3 ), Angle( 0, 270, 0 ), "gyroledangler" },	
	[7] = { Vector( -1.3, -1.4, 2.3 ), Angle( 0, 315, 0 ), "gyroledangler" },	
	[8] = { Vector( 0, -1.9, 2.3 ), Angle( 0, 360, 0 ), "gyroledangler" },
}

COMPONENT.Sections = {
	["auto_light_dome"] = {
		{ {1,B} },
		{ {2,B} },
		{ {3,B} },
		{ {4,B} },
		{ {5,B} },
		{ {6,B} },
		{ {7,B} },
		{ {8,B} },
	},
	["auto_light_dome2"] = {
		{ {1,B} },
		{ {2,B} },
		{ {3,B} },
		{ {4,B} },
		{ {5,B} },
		{ {6,B} },
		{ {7,B} },
		{ {8,B} },
	},
}

COMPONENT.Patterns = {
	["auto_light_dome"] = {
		["mode1"] = { 1,2,3,4,5,6,7,8 },
	},
	["auto_light_dome2"] = {
		["mode12"] = { 5,6,7,8,1,2,3,4 },
	}
}

COMPONENT.Modes = {
	Primary = {
		M1 = { ["auto_light_dome"] = "mode1", ["auto_light_dome2"] = "mode12" },
		M2 = { ["auto_light_dome"] = "mode1",},
		M3 = { ["auto_light_dome"] = "mode1", }
	},
	Auxiliary = {},
	Illumination = {}
}

EMVU:AddAutoComponent( COMPONENT, name )

