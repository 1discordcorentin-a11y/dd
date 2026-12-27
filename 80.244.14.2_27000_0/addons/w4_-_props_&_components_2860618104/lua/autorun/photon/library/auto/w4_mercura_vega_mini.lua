-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/w4_mercura_vega_mini.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"
local G = "GREEN"

local name = "W4 - Mini Mercura Vega FULL"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/mercura_vega_mini.mdl"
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
		W = 3.6,
		H = 3.1,
		Sprite = "sprites/emv/legacy_illum",
		Scale = .5,
		WMult = .5,
		EmitArray = {
            Vector( 1, 0, 0 ),
            Vector( 0, 0, 0 ),
            Vector( -1, 0, 0 )
        }
	},
	mercura_vega_corner_lights = {
		AngleOffset = -90,
		W = 3.6,
		H = 3.1,
		Sprite = "sprites/emv/mercura_vega_1",
		Scale = .5,
		WMult = .5,
		EmitArray = {
            Vector( 1, 0, 0 ),
            Vector( 0, 0, 0 ),
            Vector( -1, 0, 0 )
        }
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 8.475, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[2] = { Vector( -24.75+16.275, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[3] = { Vector( 24.75-16.275, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[4] = { Vector( -24.75+16.275, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[5] = { Vector( 28.6-16.275, 4.15-1.2, 0 ), Angle( 0, 180+125, 0 ), "mercura_vega_lights",2 },
	[6] = { Vector( -28.6+16.275, 4.15-1.2, 0 ), Angle( 0, 180-125, 0 ), "mercura_vega_lights",2 },

    [7] = { Vector( 28.6-16.275, -5.4, 0 ), Angle( 0, -125, 0 ), "mercura_vega_lights",2 },
	[8] = { Vector( -28.6+16.275,  -5.4, 0 ), Angle( 0, 125, 0 ), "mercura_vega_lights",2 },

	[9] = { Vector( 0, 4.2, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	
    [10] = { Vector( 26.95-16.275, -6.6, 0 ), Angle( 0, -167.5, 0 ), "mercura_vega_corner_lights",2 },
	[11] = { Vector( -26.95+16.275, -6.6, 0 ), Angle( 0, 167.5, 0 ), "mercura_vega_corner_lights",2 },

    [12] = { Vector( 26.95-16.275, 4.05, 0 ), Angle( 0, 180+167.5, 0 ), "mercura_vega_corner_lights",2 },
	[13] = { Vector( -26.95+16.275, 4.05, 0 ), Angle( 0, 180-167.5, 0 ), "mercura_vega_corner_lights",2 },

	[14] = { Vector( 0, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
}

COMPONENT.Sections = {
	["mercura_vega_lights_front"] = {
		[1] = {
			{ 10, "_1" },{ 7, "_1" },{ 1, "_1" },{ 2, "_1" },{ 8, "_1" },{ 11, "_1" },{ 14, "_1" },
		},
	},
	["mercura_vega_lights_rear"] = {
		[1] = {
			{ 12, "_1" },{ 5, "_1" },{ 3, "_1" },{ 9, "_1" },{ 4, "_1" },{ 6, "_1" },{ 13, "_1" },
		},
		[2] = {
			{ 12, "_1" },{ 5, "_1" },{ 3, "_1" },{ 4, "_1" },{ 6, "_1" },{ 13, "_1" },
		},
	}
}

COMPONENT.Patterns = {
	["mercura_vega_lights_front"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 1,1,1,1,0,0,0,0 },
		["code1A"] = { 1,1,1,1,0,0,0,0 },
		["code1B"] = { 0,0,0,0,1,1,1,1 },
		["code1C"] = { 1,1,1,1,0,0,0,0 },
		["code3"] = { 1,1,0,0 },
		["code3A"] = { 1,1,0,0 },
		["code3B"] = { 0,0,1,1 },
		["code3C"] = { 1,1,0,0 },
	},
	["mercura_vega_lights_rear"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 1,1,1,1,0,0,0,0 },
		["code1A"] = { 1,1,1,1,0,0,0,0 },
		["code1B"] = { 0,0,0,0,1,1,1,1 },
		["code1B"] = { 0,0,0,0,2,2,2,2 },
		["code1C"] = { 2,2,2,2,0,0,0,0 },
		["code3"] = { 1,1,0,0 },
		["code3A"] = { 1,1,0,0 },
		["code3B"] = { 0,0,1,1 },
		["code3C"] = { 2,2,0,0 },
	},
}

COMPONENT.Modes = {
	Primary = {
			C = {
				["mercura_vega_lights_front"] = "all",
				["mercura_vega_lights_rear"] = "all",				
			},
			M1 = {
				["mercura_vega_lights_front"] = "code1",
				["mercura_vega_lights_rear"] = "code1",
			},
			M2 = {
				["mercura_vega_lights_front"] = "code1",
				["mercura_vega_lights_rear"] = "code1",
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

local name = "W4 - Mini Mercura Vega"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/mercura_vega_mini.mdl"
COMPONENT.Skin = 0
COMPONENT.Lightbar = true
COMPONENT.NotLegacy = true
COMPONENT.Bodygroups = {
			{ 1, 1 }, -- front_led
}
COMPONENT.Category = "Lightbar"
COMPONENT.DefaultColors = {
	[1] = "BLUE",
}

COMPONENT.Meta = {
	mercura_vega_lights = {
		AngleOffset = -90,
		W = 3.6,
		H = 3.1,
		Sprite = "sprites/emv/legacy_illum",
		Scale = .5,
		WMult = .5,
		EmitArray = {
            Vector( 1, 0, 0 ),
            Vector( 0, 0, 0 ),
            Vector( -1, 0, 0 )
        }
	},
	mercura_vega_corner_lights = {
		AngleOffset = -90,
		W = 3.6,
		H = 3.1,
		Sprite = "sprites/emv/mercura_vega_1",
		Scale = .5,
		WMult = .5,
		EmitArray = {
            Vector( 1, 0, 0 ),
            Vector( 0, 0, 0 ),
            Vector( -1, 0, 0 )
        }
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 8.475, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[2] = { Vector( -24.75+16.275, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[3] = { Vector( 24.75-16.275, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[4] = { Vector( -24.75+16.275, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[5] = { Vector( 28.6-16.275, 4.15-1.2, 0 ), Angle( 0, 180+125, 0 ), "mercura_vega_lights",2 },
	[6] = { Vector( -28.6+16.275, 4.15-1.2, 0 ), Angle( 0, 180-125, 0 ), "mercura_vega_lights",2 },

    [7] = { Vector( 28.6-16.275, -5.4, 0 ), Angle( 0, -125, 0 ), "mercura_vega_lights",2 },
	[8] = { Vector( -28.6+16.275,  -5.4, 0 ), Angle( 0, 125, 0 ), "mercura_vega_lights",2 },

	[9] = { Vector( 0, 4.2, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	
    [10] = { Vector( 26.95-16.275, -6.6, 0 ), Angle( 0, -167.5, 0 ), "mercura_vega_corner_lights",2 },
	[11] = { Vector( -26.95+16.275, -6.6, 0 ), Angle( 0, 167.5, 0 ), "mercura_vega_corner_lights",2 },

    [12] = { Vector( 26.95-16.275, 4.05, 0 ), Angle( 0, 180+167.5, 0 ), "mercura_vega_corner_lights",2 },
	[13] = { Vector( -26.95+16.275, 4.05, 0 ), Angle( 0, 180-167.5, 0 ), "mercura_vega_corner_lights",2 },
}

COMPONENT.Sections = {
	["mercura_vega_lights_front"] = {
		[1] = {
			{ 10, "_1" },{ 7, "_1" },{ 1, "_1" },{ 2, "_1" },{ 8, "_1" },{ 11, "_1" },
		},
	},
	["mercura_vega_lights_rear"] = {
		[1] = {
			{ 12, "_1" },{ 5, "_1" },{ 3, "_1" },{ 9, "_1" },{ 4, "_1" },{ 6, "_1" },{ 13, "_1" },
		},
		[2] = {
			{ 12, "_1" },{ 5, "_1" },{ 3, "_1" },{ 4, "_1" },{ 6, "_1" },{ 13, "_1" },
		},
	}
}

COMPONENT.Patterns = {
	["mercura_vega_lights_front"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 1,1,1,1,0,0,0,0 },
		["code1A"] = { 1,1,1,1,0,0,0,0 },
		["code1B"] = { 0,0,0,0,1,1,1,1 },
		["code1C"] = { 1,1,1,1,0,0,0,0 },
		["code3"] = { 1,1,0,0 },
		["code3A"] = { 1,1,0,0 },
		["code3B"] = { 0,0,1,1 },
		["code3C"] = { 1,1,0,0 },
	},
	["mercura_vega_lights_rear"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 1,1,1,1,0,0,0,0 },
		["code1A"] = { 1,1,1,1,0,0,0,0 },
		["code1B"] = { 0,0,0,0,1,1,1,1 },
		["code1B"] = { 0,0,0,0,2,2,2,2 },
		["code1C"] = { 2,2,2,2,0,0,0,0 },
		["code3"] = { 1,1,0,0 },
		["code3A"] = { 1,1,0,0 },
		["code3B"] = { 0,0,1,1 },
		["code3C"] = { 2,2,0,0 },
	},
}

COMPONENT.Modes = {
	Primary = {
			C = {
				["mercura_vega_lights_front"] = "all",
				["mercura_vega_lights_rear"] = "all",				
			},
			M1 = {
				["mercura_vega_lights_front"] = "code1",
				["mercura_vega_lights_rear"] = "code1",
			},
			M2 = {
				["mercura_vega_lights_front"] = "code1",
				["mercura_vega_lights_rear"] = "code1",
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
