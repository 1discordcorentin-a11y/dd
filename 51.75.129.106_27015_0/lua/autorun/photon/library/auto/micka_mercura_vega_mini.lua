-- oink.industries
-- lua source: lua/autorun/photon/library/auto/micka_mercura_vega_mini.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"
local G = "GREEN"

local name = "Mercura Vega Mini"

local COMPONENT = {}

COMPONENT.Model = "models/micka/micka_mercura_vega_mini.mdl"
COMPONENT.Skin = 0
COMPONENT.Lightbar = true
COMPONENT.NotLegacy = true
COMPONENT.Bodygroups = {}
COMPONENT.Category = "Lightbar"
COMPONENT.DefaultColors = {
	[1] = "BLUE",
}

COMPONENT.Meta = {
	mercura_vega_lights = {
		AngleOffset = -90,
		W = 4,
		H = 3.5,
		Sprite = "sprites/emv/legacy_illum",
		Scale = 1,
		WMult = 10,
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 7.3, -5.1, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },--FACE
	[2] = { Vector( -7.3, -5.1, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },--FACE

	[3] = { Vector( 19.8, -5.75, 4.65 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },
	[4] = { Vector( -19, -5.4, 4.67 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },

	[5] = { Vector( 30.1, -6, 4.7 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },
	[6] = { Vector( -29.7, -5.45, 4.65 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },


	[7] = { Vector( 0, 3.5, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights" },--REAR CENTER

	[8] = { Vector( -6.5, 3.5, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights" },--REAR
	[9] = { Vector( 6.5, 3.5, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights" },--REAR

	[10] = { Vector( -19.4, 5.9, 4.75 ), Angle( 0, 0, 0 ), "mercura_vega_lights" },

	[11] = { Vector( 30.1, 5.57, 4.7 ), Angle( 0, 0, 0 ), "mercura_vega_lights" },
	[12] = { Vector( -29.65, 6.1, 4.78 ), Angle( 0, 0, 0 ), "mercura_vega_lights" },

	[13] = { Vector( 12, -0.5, 0 ), Angle( 0, -90, 0 ), "mercura_vega_lights" },--CORNER
	[14] = { Vector( -11.9, -0.4, 0 ), Angle( 0, 90, 0 ), "mercura_vega_lights" },--CORNER

}

COMPONENT.Sections = {
	["mercura_vega_lights_front"] = {
		[1] = {
			{ 1, B }, { 2, B },
			{ 13, B }, { 14, B }
		},
		[2] = {
			{ 1, B },
		},
		[3] = {
			{ 2, B },

			{ 14, B }
		},
		[4] = {
			{ 13, B },
			{ 1, B }
		},
		[5] = {
			{ 14, B },
			{ 2, B }
		},
	},
	["mercura_vega_lights_rear"] = {
		[1] = {
			{ 7, B }, { 8, B },
			{ 9, B },
		},
		[2] = {
			{ 7, B },
			{ 9, B },
		},
		[3] = {
			{ 8, B },
		},
		[4] = {
			{ 9, B },
		},
		[5] = {
			{ 8, B },
		}
	},
}

COMPONENT.Patterns = {
	["mercura_vega_lights_front"] = {
		["all"] = { 1 },
		["code1"] = { 4, 4, 4, 4, 4, 4, 5, 5, 5, 5, 5, 5 },
		["code2"] = { 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0 },
		["code3"] = { 1, 0, 1, 0, 0 },
	},
	["mercura_vega_lights_rear"] = {
		["all"] = { 1 },
		["code1"] = { 4, 4, 4, 4, 4, 4, 5, 5, 5, 5, 5, 5 },
		["code2"] = { 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0 },
		["code3"] = { 1, 0, 1, 0, 0 },
	},
}

COMPONENT.Modes = {
	Primary = {
			M1 = {
				["mercura_vega_lights_front"] = "code1",
				["mercura_vega_lights_rear"] = "code1",
			},
			M2 = {
				["mercura_vega_lights_front"] = "code2",
				["mercura_vega_lights_rear"] = "code2",
			},
			M3 = {
				["mercura_vega_lights_front"] = "code3",
				["mercura_vega_lights_rear"] = "code3",
			}
	},
	Auxiliary = {
	},
}

EMVU:AddAutoComponent( COMPONENT, name )
