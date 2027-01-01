-- oink.industries
-- lua source: lua/autorun/photon/library/auto/whelen_l31.lua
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

local name = "Whelen L31"

local COMPONENT = {}

COMPONENT.Model = "models/metrohd/whelen_l31.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {}
COMPONENT.NotLegacy = true
COMPONENT.ColorInput = 1
COMPONENT.UsePhases = true
COMPONENT.Category = "Lightbar"
COMPONENT.DefaultColors = {
	[1] = "BLUE"
}

COMPONENT.Meta = {
	whelen_l31 = {
		AngleOffset = -90,
		W = 6.4,
		H = 4.5,
		Sprite = "sprites/emv/tdm_dome",
		WMult = 3,
		Scale = 2
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 0, 2.11, 2.47 ), Angle( 0, 0, 0 ), "whelen_l31" },
	[2] = { Vector( -2.11, 0, 2.47 ), Angle( 0, 90, 0 ), "whelen_l31" },
	[3] = { Vector( 0, -2.11, 2.47 ), Angle( 0, 180, 0 ), "whelen_l31" },	 
	[4] = { Vector( 2.11, 0, 2.47 ), Angle( 0, -90, 0 ), "whelen_l31" },
}

COMPONENT.Sections = {
	["whelen_l31"] = {
		[1] = {{1,B},{2,B},{3,B},{4,B},},
		[2] = {{1,B,.8},{2,B,.8},{3,B,.8},{4,B,.8},}
	},
}

COMPONENT.Patterns = {
	["whelen_l31"] = {
		["code2"] = { 0,0,1,1,0,0,1,1,0,0,0,0 },
		["code2A"] = { 1,1,0,1,1,0,0,0,0,0,0,0,0,0 },
		["code2B"] = { 0,0,0,0,0,0,0,1,1,0,1,1,0,0 },
		["code3"] = { 1, 0 },
		["code3A"] = { 1, 0, 1, 0, 0, 0 },
		["code3B"] = { 0, 0, 0, 1, 0, 1 },
		["all"] = { 1 },
	}
}

COMPONENT.Modes = {
	Primary = {
		M1 = { ["whelen_l31"] = "code2", },
		M2 = { ["whelen_l31"] = "code3", },
		M3 = { ["whelen_l31"] = "code3", }
	},
	Auxiliary = {},
	Illumination = {}
}

EMVU:AddAutoComponent( COMPONENT, name )
