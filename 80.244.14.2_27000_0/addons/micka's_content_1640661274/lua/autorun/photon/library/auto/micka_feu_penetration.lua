-- oink.industries
-- lua source: addons/micka's_content_1640661274/lua/autorun/photon/library/auto/micka_feu_penetration.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"
local G = "GREEN"

local name = "Feu de penetration Micka"

local COMPONENT = {}

COMPONENT.Model = "models/micka/gyro_calendre.mdl"
COMPONENT.Skin = 0
COMPONENT.Lightbar = true
COMPONENT.NotLegacy = true
COMPONENT.Bodygroups = {}
COMPONENT.Category = "Lightbar"
COMPONENT.DefaultColors = {
	[1] = "BLUE",
}

COMPONENT.Meta = {
	feu_penetration = {
		AngleOffset = -90,
		W = 5,
		H = 4,
		Sprite = "sprites/emv/legacy_illum",
		Scale = 1.5,
		WMult = 2.5,
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 1, 0, -1.1 ), Angle( 0, -90, 0 ), "feu_penetration" },

}

COMPONENT.Sections = {
	["feu_penetration"] = {
		[1] = {
			{ 1, B },
		},
	}
}

COMPONENT.Patterns = {
	["feu_penetration"] = {
		["all"] = { 1 },
		["code1"] = { 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0 },
		["code2"] = { 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0 },
		["code3"] = { 1, 0, 1, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0 }
	}
}

COMPONENT.Modes = {
	Primary = {
			M1 = {
				["feu_penetration"] = "code1",
			},
			M2 = {
				["feu_penetration"] = "code2",
			},
			M3 = {
				["feu_penetration"] = "code3",
			}
	},
}

EMVU:AddAutoComponent( COMPONENT, name )
