-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/photon/library/auto/gyro_rotation_bleu.lua
AddCSLuaFile()
-- Correction de bug au niveau du code 2 et 3 (Le code 2 et 3 fonctionne en code 1 dès à present)
local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"
local G = "GREEN"
local RB = "BLUE/RED"

local name = "Gyro Rotation Bleu"

local COMPONENT = {}

COMPONENT.Model = "models/whjemergency/rotatinglightblue.mdl"
COMPONENT.Required = "489864412"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {}
COMPONENT.Category = "Exterior"
COMPONENT.NotLegacy = true
COMPONENT.DefaultColors = {
	[1] = "BLUE"
}

COMPONENT.Meta = {
	rotating = {
		AngleOffset = 'R',
		Speed = 8,
		W = 6,
		H = 10,
		Sprite = "sprites/emv/circular_src",
		Scale = 2,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = -90
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 0, 0, -1.3 ), Angle( 0, 0, 0 ), "rotating" },

}

COMPONENT.Sections = {
	["light"] = {
		[1] = { { 1, "_1" } }
	},
}

COMPONENT.Patterns = {
	["light"] = {
		["code1"] = { 1,},
		["code2"] = { 1, 0, 1, 1, 1, 0, },
		["code3"] = { 1, 0 },
	}
}

COMPONENT.Modes = {
	Primary = {
			M1 = {
				["light"] = "code1",
			},
			M2 = {
				["light"] = "code1",
			},
			M3 = {
				["light"] = "code1",
			}
		},
	Auxiliary = {},
	Illumination = {

	}
}

EMVU:AddAutoComponent( COMPONENT, name )
