-- oink.industries
-- lua source: addons/micka's_content_1640661274/lua/autorun/photon/library/auto/micka_gyro_bac.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"
local G = "GREEN"

local name = "Mini gyro Micka"

local COMPONENT = {}

COMPONENT.Model = "models/codeandmodeling_mickael_peterson2/mini_gyro.mdl"
COMPONENT.Skin = 2
COMPONENT.Bodygroups = {}
COMPONENT.NotLegacy = true
COMPONENT.ForwardTranslation = true
COMPONENT.UsePhases = true
COMPONENT.Category = "Exterior"

COMPONENT.Meta = {
	auto_dome_a = {
		NoLegacy = true,
		AngleOffset = "R",
		DirAxis = "Up",
		DirOffset = -90,
		Speed = 10,
		W = 6,
		H = 8,
		Sprite = "sprites/emv/visionslr",
		Scale = 2.75,
		WMult = 1,
	},
	auto_dome_b = {
		NoLegacy = true,
		AngleOffset = "R",
		DirAxis = "Up",
		DirOffset = 90,
		Speed = -10,
		W = 6,
		H = 8,
		Sprite = "sprites/emv/visionslr",
		Scale = 2.75,
		WMult = 1,
	},
	auto_dome_c = {
		NoLegacy = true,
		AngleOffset = "R",
		DirAxis = "Up",
		DirOffset = -90,
		Speed = 10,
		W = 6,
		H = 8,
		Sprite = "sprites/emv/visionslr",
		Scale = 2.75,
		WMult = 1,
	},
	auto_dome_d = {
		NoLegacy = true,
		AngleOffset = "R",
		DirAxis = "Up",
		DirOffset = 90,
		Speed = -10,
		W = 6,
		H = 8,
		Sprite = "sprites/emv/visionslr",
		Scale = 2.75,
		WMult = 1,
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 0, 5, 0 ), Angle( 0, -90, 0 ), "auto_dome_a" },
	[2] = { Vector( 0, 5, 0 ), Angle( 0, -90, 0 ), "auto_dome_b" },
	[3] = { Vector( 0, -5, 0 ), Angle( 0, -90, 0 ), "auto_dome_c" },
	[4] = { Vector( 0, -5, 0 ), Angle( 0, -90, 0 ), "auto_dome_d" },

}

COMPONENT.Sections = {
	["auto_light_dome"] = {
		[1] = { { 1, B } },
		[2] = { { 2, B } },
		[3] = { { 3, B } },
		[4] = { { 4, B } },
	},
}

COMPONENT.Patterns = {
	["auto_light_dome"] = {
		["mode1"] = { 1, 3},
		["mode1A"] = { 1, 3},
		["mode1B"] = { 2, 4},
	}
}

COMPONENT.Modes = {
	Primary = {
		M1 = { ["auto_light_dome"] = "mode1", },
		M2 = { ["auto_light_dome"] = "mode1", },
		M3 = { ["auto_light_dome"] = "mode1", }
	},
	Auxiliary = {},
	Illumination = {}
}

EMVU:AddAutoComponent( COMPONENT, name )
