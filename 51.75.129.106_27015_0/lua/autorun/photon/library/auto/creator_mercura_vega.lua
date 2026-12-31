-- oink.industries
-- lua source: lua/autorun/photon/library/auto/creator_mercura_vega.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"
local G = "GREEN"

local name = "Mercura Vega"

local COMPONENT = {}

COMPONENT.Model = "models/creator_2013/mercura_vega.mdl"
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
		W = 5,
		H = 4,
		Sprite = "sprites/emv/legacy_illum",
		Scale = 1.5,
		WMult = 2.5,
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 9.1, -5.75, 4.6 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },
	[2] = { Vector( -8.7, -5.7, 4.7 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },

	[3] = { Vector( 19.8, -5.75, 4.65 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },
	[4] = { Vector( -19, -5.4, 4.67 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },

	[5] = { Vector( 30.1, -6, 4.7 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },
	[6] = { Vector( -29.7, -5.45, 4.65 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },


	[7] = { Vector( 9.15, 5.78, 4.8 ), Angle( 0, 0, 0 ), "mercura_vega_lights" },
	[8] = { Vector( -8.7, 5.9, 4.7 ), Angle( 0, 0, 0 ), "mercura_vega_lights" },

	[9] = { Vector( 19.45, 5.59, 4.75 ), Angle( 0, 0, 0 ), "mercura_vega_lights" },
	[10] = { Vector( -19.4, 5.9, 4.75 ), Angle( 0, 0, 0 ), "mercura_vega_lights" },

	[11] = { Vector( 30.1, 5.57, 4.7 ), Angle( 0, 0, 0 ), "mercura_vega_lights" },
	[12] = { Vector( -29.65, 6.1, 4.78 ), Angle( 0, 0, 0 ), "mercura_vega_lights" },

	[13] = { Vector( 34.85, 0, 4.65 ), Angle( 0, -90, 0 ), "mercura_vega_lights" },
	[14] = { Vector( -34.66, 0.3, 4.8 ), Angle( 0, 90, 0 ), "mercura_vega_lights" },

}

COMPONENT.Sections = {
	["mercura_vega_lights_front"] = {
		[1] = {
			{ 1, B }, { 2, B },
			{ 3, B }, { 4, B },
			{ 5, B }, { 6, B },

			{ 13, B }, { 14, B }
		},
		[2] = {
			{ 1, B },
			{ 3, B },
			{ 5, B },

			{ 13, B },	
		},
		[3] = {
			{ 2, B },
			{ 4, B },
			{ 6, B },

			{ 14, B }
		},
		[4] = {
			{ 5, B },
			{ 13, B },
		},
		[5] = {
			{ 6, B },
			{ 14, B }
		},
	},
	["mercura_vega_lights_rear"] = {
		[1] = {
			{ 7, B }, { 8, B },
			{ 9, B }, { 10, B },
			{ 11, B }, { 12, B },
		},
		[2] = {
			{ 7, B },
			{ 9, B },
			{ 11, B },
		},
		[3] = {
			{ 8, B },
			{ 10, B },
			{ 12, B },
		},
		[4] = {
			{ 11, B },
		},
		[5] = {
			{ 12, B },
		}
	},
	["mercura_vega_lights_warn"] = {
		[1] = {
			{ 9, A }, { 10, A },
		},
	},
	["mercura_vega_lights_traffic"] = {
		[1] = {
			{ 7, A }, { 8, A },
			{ 9, A }, { 10, A },
		},
		[2] = {
			{ 9, A }
		},
		[3] = {
			{ 9, A }, { 7, A }
		},
		[4] = {
			{ 9, A }, { 7, A },
			{ 8, A },
		},
		[5] = {
			{ 10, A }
		},
		[6] = {
			{ 10, A }, { 8, A }
		},
		[7] = {
			{ 10, A }, { 8, A },
			{ 7, A },
		},
		[8] = {
			{ 7, A }, { 8, A }
		},
		[9] = {
			{ 9, A }, { 10, A}
		}
	}
}

COMPONENT.Patterns = {
	["mercura_vega_lights_front"] = {
		["all"] = { 1 },
		["code1"] = { 4, 4, 4, 4, 4, 4, 5, 5, 5, 5, 5, 5 },
		["code2"] = { 2, 0, 2, 0, 2, 0, 3, 0, 3, 0, 3, 0 },
		["code3"] = { 2, 0, 2, 0, 2, 0, 3, 0, 3, 0, 3, 0 }
	},
	["mercura_vega_lights_rear"] = {
		["all"] = { 1 },
		["code1"] = { 4, 4, 4, 4, 4, 4, 5, 5, 5, 5, 5, 5 },
		["code2"] = { 4, 4, 4, 4, 4, 4, 5, 5, 5, 5, 5, 5 },
		["code3"] = { 2, 0, 2, 0, 2, 0, 3, 0, 3, 0, 3, 0 }
	},
	["mercura_vega_lights_warn"] = {
		["on"] = { 1, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0 },
	},
	["mercura_vega_lights_traffic"] = {
		["warn"] = { 1, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0 },
		["left"] = { 5, 5, 5, 6, 6, 6, 7, 7, 7, 1, 1, 1, 1, 1, 0, 0, 0, 0 },
		["right"] = { 2, 2, 2, 3, 3, 3, 4, 4, 4, 1, 1, 1, 1, 1, 0, 0, 0, 0 },
		["diverge"] = { 8, 8, 8, 1, 1, 1, 9, 9, 9, 0, 0, 0, 0 }
	},
}

COMPONENT.TrafficDisconnect = {
	-- Multiple sections since I can't apply TrafficDisconnect on one pattern
	["mercura_vega_lights_warn1"] = {
		9, 10
	},
	["mercura_vega_lights_traffic"] = {
		7, 8, 9, 10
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
			W1 = {
				["mercura_vega_lights_warn"] = "on",
			},
			W2 = {
				["mercura_vega_lights_traffic"] = "warn",
			},
			L = {
				["mercura_vega_lights_traffic"] = "left",
			},
			D = {
				["mercura_vega_lights_traffic"] = "diverge",
			},
			R = {
				["mercura_vega_lights_traffic"] = "right",
			}
	},
}

EMVU:AddAutoComponent( COMPONENT, name )
