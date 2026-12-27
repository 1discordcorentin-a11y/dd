-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/w4_mercura_vega.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"
local G = "GREEN"
local P = "PINK"

local name = "W4 - Mercura Vega"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/mercura_vega.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {
	{ 2, 1 }, -- front_led
}
COMPONENT.Lightbar = true
COMPONENT.NotLegacy = true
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
	mercura_vega_illum_lights = {
		AngleOffset = -90,
		W = 3.6,
		H = 3.1,
		Sprite = "sprites/emv/mercura_vega_illum",
		Scale = 1,
		WMult = 1,
		EmitArray = {
            Vector( 1, 0, 0 ),
            Vector( 0, 0, 0 ),
            Vector( -1, 0, 0 )
        }
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 10.44, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[2] = { Vector( -10.44, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[3] = { Vector( 18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[4] = { Vector( -18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[5] = { Vector( 24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[6] = { Vector( -24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },


	[7] = { Vector( 9.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[8] = { Vector( -9.5, 4.15, 0), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[9] = { Vector( 19, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[10] = { Vector( -19, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[11] = { Vector( 24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[12] = { Vector( -24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[13] = { Vector( 28.6, 4.15-1.2, 0 ), Angle( 0, 180+125, 0 ), "mercura_vega_lights",2 },
	[14] = { Vector( -28.6, 4.15-1.2, 0 ), Angle( 0, 180-125, 0 ), "mercura_vega_lights",2 },

    [15] = { Vector( 28.6, -5.4, 0 ), Angle( 0, -125, 0 ), "mercura_vega_lights",2 },
	[16] = { Vector( -28.6,  -5.4, 0 ), Angle( 0, 125, 0 ), "mercura_vega_lights",2 },
   
    --[17] = { Vector( 0, -6.75, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },
	[17] = { Vector( 0, 4.2, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	
    [18] = { Vector( 26.95, -6.6, 0 ), Angle( 0, -167.5, 0 ), "mercura_vega_corner_lights",2 },
	[19] = { Vector( -26.95, -6.6, 0 ), Angle( 0, 167.5, 0 ), "mercura_vega_corner_lights",2 },

    [20] = { Vector( 26.95, 4.05, 0 ), Angle( 0, 180+167.5, 0 ), "mercura_vega_corner_lights",2 },
	[21] = { Vector( -26.95, 4.05, 0 ), Angle( 0, 180-167.5, 0 ), "mercura_vega_corner_lights",2 },

    [22] = { Vector( 29.15, -1.25, 0 ), Angle( 0, -90, 0 ), "mercura_vega_illum_lights" },
	[23] = { Vector( -29.15, -1.25, 0 ), Angle( 0, 90, 0 ), "mercura_vega_illum_lights" },
}

COMPONENT.Sections = {
	["mercura_vega_lights_front"] = {
		[1] = {
			{ 15, "_1" },{ 18, "_1" },{ 5, "_1" },{ 3, "_1" },{ 1, "_1" }, { 2, "_1" },{ 4, "_1" }, { 6, "_1" },{ 19, "_1" },{ 16, "_1" },
		},
		[2] = {
			{ 15, "_1" },{ 18, "_1" },{ 5, "_1" },{ 3, "_1" },{ 1, "_1" },	
		},
		[3] = {
			{ 2, "_1" },{ 19, "_1" },{ 4, "_1" }, { 6, "_1" },{ 16, "_1" },
		},
	},
	["mercura_vega_lights_rear"] = {
		[1] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },{ 9, "_1" },{ 7, "_1" },{ 17, "_1" }, { 8, "_1" },{ 10, "_1" },{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		},
		[2] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },{ 9, "_1" },{ 7, "_1" },
		},
		[3] = {
			{ 8, "_1" },{ 10, "_1" },{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		},
		[4] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },{ 9, "_1" },{ 7, "_1" },{ 17, "_1" },
		},
		[5] = {
			{ 17, "_1" }, { 8, "_1" },{ 10, "_1" },{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		}
	},
	["mercura_vega_lights_traffic"] = {
		[1] = {
			{ 7, A }, { 8, A },
			{ 9, A }, { 10, A },
            { 17, A }
		},
        [2] = {
			{ 7, A },
		},
		[3] = {
			{ 8, A }
		},
		[4] = {
			{ 9, A },
		},
		[5] = {
			{ 10, A },
		},
		[6] = {
			{ 17, A }
		},
        [7] = {
			{ 7, A },{ 8, A }
		},
        [8] = {
			{ 9, A },{ 10, A }
		},
	}
}

COMPONENT.Patterns = {
	["mercura_vega_lights_front"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0 },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0 }
	},
	["mercura_vega_lights_rear"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0,4,4,0,0,4,4,0,0,0,0,5,5,0,0,5,5,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0,4,4,0,0,4,4,0,0,0,0,5,5,0,0,5,5,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0,5,5,0,0,5,5,0,0,0,0,4,4,0,0,4,4,0,0,0,0, },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0,4,0,4,0,0,5,0,5,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0,4,0,4,0,0,5,0,5,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0,5,0,5,0,0,4,0,4,0,0 },
	},
	["mercura_vega_lights_traffic"] = {
		["warn"] = { 1,1,1,1 ,0,0,0,0, 1,1,1,1,0,0,0, 0, 1,1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
		["left"] = { 5, 5,5,5,5,3,3, 3, 3,3,6,6,6, 6, 6,6,2,2,2,2,2,2,4,4,4,4, 4,4,0,0,0,0, 1,1,1,1,0,0,0,0, 1,1,1,1,0,0,0,0 },
		["right"] = { 4, 4,4,4,4,2,2, 2, 2,2,6,6,6, 6, 6,6,3,3,3,3,3,3,5,5,5,5, 5,5,0,0,0,0, 1,1,1,1,0,0,0,0, 1,1,1,1,0,0,0,0  },
		["diverge"] = { 6,6,6,6,6,6,7,7,7,7, 7, 7,8,8,8, 8, 8, 8,0,0,0,0, 1,1,1,1,0,0,0,0, 1,1,1,1,0,0,0,0 }
	}
}

COMPONENT.TrafficDisconnect = {
	-- Multiple sections since I can't apply TrafficDisconnect on one pattern
	["mercura_vega_lights_traffic"] = {
		7, 8, 9, 10, 17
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
		W = {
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
	Illumination = {
		L = {
			{ 22, W },
		},
		R = {
			{ 23, W },
		},
		F = {
			{ 22, W },{ 23, W },
		}
	},
},

EMVU:AddAutoComponent( COMPONENT, name )

local name = "W4 - Mercura Vega FULL"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/mercura_vega.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {
	{ 2, 3 }, -- front_led
}
COMPONENT.Lightbar = true
COMPONENT.NotLegacy = true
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
	mercura_vega_illum_lights = {
		AngleOffset = -90,
		W = 3.6,
		H = 3.1,
		Sprite = "sprites/emv/mercura_vega_illum",
		Scale = 1,
		WMult = 1,
		EmitArray = {
            Vector( 1, 0, 0 ),
            Vector( 0, 0, 0 ),
            Vector( -1, 0, 0 )
        }
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 9.5, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[2] = { Vector( -9.5, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[3] = { Vector( 19, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[4] = { Vector( -19, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[5] = { Vector( 24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[6] = { Vector( -24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },


	[7] = { Vector( 9.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[8] = { Vector( -9.5, 4.15, 0), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[9] = { Vector( 19, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[10] = { Vector( -19, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[11] = { Vector( 24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[12] = { Vector( -24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[13] = { Vector( 28.6, 4.15-1.2, 0 ), Angle( 0, 180+125, 0 ), "mercura_vega_lights",2 },
	[14] = { Vector( -28.6, 4.15-1.2, 0 ), Angle( 0, 180-125, 0 ), "mercura_vega_lights",2 },

    [15] = { Vector( 28.6, -5.4, 0 ), Angle( 0, -125, 0 ), "mercura_vega_lights",2 },
	[16] = { Vector( -28.6,  -5.4, 0 ), Angle( 0, 125, 0 ), "mercura_vega_lights",2 },
   
	[17] = { Vector( 0, 4.2, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	
    [18] = { Vector( 26.95, -6.6, 0 ), Angle( 0, -167.5, 0 ), "mercura_vega_corner_lights",2 },
	[19] = { Vector( -26.95, -6.6, 0 ), Angle( 0, 167.5, 0 ), "mercura_vega_corner_lights",2 },

    [20] = { Vector( 26.95, 4.05, 0 ), Angle( 0, 180+167.5, 0 ), "mercura_vega_corner_lights",2 },
	[21] = { Vector( -26.95, 4.05, 0 ), Angle( 0, 180-167.5, 0 ), "mercura_vega_corner_lights",2 },

    [22] = { Vector( 29.15, -1.25, 0 ), Angle( 0, -90, 0 ), "mercura_vega_illum_lights" },
	[23] = { Vector( -29.15, -1.25, 0 ), Angle( 0, 90, 0 ), "mercura_vega_illum_lights" },

	[24] = { Vector( 0, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
}

COMPONENT.Sections = {
	["mercura_vega_lights_front"] = {
		[1] = {
			{ 15, "_1" },{ 18, "_1" },{ 5, "_1" },{ 3, "_1" },{ 1, "_1" },{ 24, "_1" },{ 2, "_1" },{ 4, "_1" }, { 6, "_1" },{ 19, "_1" },{ 16, "_1" },
		},
		[2] = {
			{ 15, "_1" },{ 18, "_1" },{ 5, "_1" },{ 3, "_1" },{ 1, "_1" },	
		},
		[3] = {
			{ 2, "_1" },{ 19, "_1" },{ 4, "_1" }, { 6, "_1" },{ 16, "_1" },
		},
		[4] = {
			{ 15, "_1" },{ 18, "_1" },{ 5, "_1" },{ 3, "_1" },{ 1, "_1" },{ 24, "_1" }	
		},
		[5] = {
			{ 24, "_1" },{ 2, "_1" },{ 19, "_1" },{ 4, "_1" }, { 6, "_1" },{ 16, "_1" },
		},
	},
	["mercura_vega_lights_rear"] = {
		[1] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },{ 9, "_1" },{ 7, "_1" },{ 17, "_1" }, { 8, "_1" },{ 10, "_1" },{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		},
		[2] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },{ 9, "_1" },{ 7, "_1" },
		},
		[3] = {
			{ 8, "_1" },{ 10, "_1" },{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		},
		[4] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },{ 9, "_1" },{ 7, "_1" },{ 17, "_1" },
		},
		[5] = {
			{ 17, "_1" }, { 8, "_1" },{ 10, "_1" },{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		}
	},
	["mercura_vega_lights_traffic"] = {
		[1] = {
			{ 7, A }, { 8, A },
			{ 9, A }, { 10, A },
            { 17, A }
		},
        [2] = {
			{ 7, A },
		},
		[3] = {
			{ 8, A }
		},
		[4] = {
			{ 9, A },
		},
		[5] = {
			{ 10, A },
		},
		[6] = {
			{ 17, A }
		},
        [7] = {
			{ 7, A },{ 8, A }
		},
        [8] = {
			{ 9, A },{ 10, A }
		},
	}
}

COMPONENT.Patterns = {
	["mercura_vega_lights_front"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0,4,4,0,0,4,4,0,0,0,0,5,5,0,0,5,5,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0,4,4,0,0,4,4,0,0,0,0,5,5,0,0,5,5,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0,5,5,0,0,5,5,0,0,0,0,4,4,0,0,4,4,0,0,0,0, },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0,4,0,4,0,0,5,0,5,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0,4,0,4,0,0,5,0,5,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0,5,0,5,0,0,4,0,4,0,0 },
	},
	["mercura_vega_lights_rear"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0,4,4,0,0,4,4,0,0,0,0,5,5,0,0,5,5,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0,4,4,0,0,4,4,0,0,0,0,5,5,0,0,5,5,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0,5,5,0,0,5,5,0,0,0,0,4,4,0,0,4,4,0,0,0,0, },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0,4,0,4,0,0,5,0,5,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0,4,0,4,0,0,5,0,5,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0,5,0,5,0,0,4,0,4,0,0 },
	},
	["mercura_vega_lights_traffic"] = {
		["warn"] = { 1,1,1,1 ,0,0,0,0, 1,1,1,1,0,0,0, 0, 1,1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
		["left"] = { 5, 5,5,5,5,3,3, 3, 3,3,6,6,6, 6, 6,6,2,2,2,2,2,2,4,4,4,4, 4,4,0,0,0,0, 1,1,1,1,0,0,0,0, 1,1,1,1,0,0,0,0 },
		["right"] = { 4, 4,4,4,4,2,2, 2, 2,2,6,6,6, 6, 6,6,3,3,3,3,3,3,5,5,5,5, 5,5,0,0,0,0, 1,1,1,1,0,0,0,0, 1,1,1,1,0,0,0,0  },
		["diverge"] = { 6,6,6,6,6,6,7,7,7,7, 7, 7,8,8,8, 8, 8, 8,0,0,0,0, 1,1,1,1,0,0,0,0, 1,1,1,1,0,0,0,0 }
	}
}

COMPONENT.TrafficDisconnect = {
	-- Multiple sections since I can't apply TrafficDisconnect on one pattern
	["mercura_vega_lights_traffic"] = {
		7, 8, 9, 10, 17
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
		W = {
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
	Illumination = {
		L = {
			{ 22, W },
		},
		R = {
			{ 23, W },
		},
		F = {
			{ 22, W },{ 23, W },
		}
	},
},

EMVU:AddAutoComponent( COMPONENT, name )

local name = "W4 - Mercura Vega SIDE"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/mercura_vega.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {
	{ 2, 0 }, -- front_led
}
COMPONENT.Lightbar = true
COMPONENT.NotLegacy = true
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
	mercura_vega_illum_lights = {
		AngleOffset = -90,
		W = 3.6,
		H = 3.1,
		Sprite = "sprites/emv/mercura_vega_illum",
		Scale = 1,
		WMult = 1,
		EmitArray = {
            Vector( 1, 0, 0 ),
            Vector( 0, 0, 0 ),
            Vector( -1, 0, 0 )
        }
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 10.44, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[2] = { Vector( -10.44, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[3] = { Vector( 18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[4] = { Vector( -18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[5] = { Vector( 24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[6] = { Vector( -24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },


	[7] = { Vector( 9.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[8] = { Vector( -9.5, 4.15, 0), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[9] = { Vector( 19, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[10] = { Vector( -19, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[11] = { Vector( 24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[12] = { Vector( -24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[13] = { Vector( 28.6, 4.15-1.2, 0 ), Angle( 0, 180+125, 0 ), "mercura_vega_lights",2 },
	[14] = { Vector( -28.6, 4.15-1.2, 0 ), Angle( 0, 180-125, 0 ), "mercura_vega_lights",2 },

    [15] = { Vector( 28.6, -5.4, 0 ), Angle( 0, -125, 0 ), "mercura_vega_lights",2 },
	[16] = { Vector( -28.6,  -5.4, 0 ), Angle( 0, 125, 0 ), "mercura_vega_lights",2 },
   
    --[17] = { Vector( 0, -6.75, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },
	[17] = { Vector( 0, 4.2, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	
    [18] = { Vector( 26.95, -6.6, 0 ), Angle( 0, -167.5, 0 ), "mercura_vega_corner_lights",2 },
	[19] = { Vector( -26.95, -6.6, 0 ), Angle( 0, 167.5, 0 ), "mercura_vega_corner_lights",2 },

    [20] = { Vector( 26.95, 4.05, 0 ), Angle( 0, 180+167.5, 0 ), "mercura_vega_corner_lights",2 },
	[21] = { Vector( -26.95, 4.05, 0 ), Angle( 0, 180-167.5, 0 ), "mercura_vega_corner_lights",2 },

    [22] = { Vector( 29.15, -1.25, 0 ), Angle( 0, -90, 0 ), "mercura_vega_illum_lights" },
	[23] = { Vector( -29.15, -1.25, 0 ), Angle( 0, 90, 0 ), "mercura_vega_illum_lights" },
}

COMPONENT.Sections = {
	["mercura_vega_lights_front"] = {
		[1] = {
			{ 15, "_1" },{ 18, "_1" },{ 5, "_1" }, { 6, "_1" },{ 19, "_1" },{ 16, "_1" },
		},
		[2] = {
			{ 15, "_1" },{ 18, "_1" },{ 5, "_1" },
		},
		[3] = {
			{ 19, "_1" }, { 6, "_1" },{ 16, "_1" },
		},
	},
	["mercura_vega_lights_rear"] = {
		[1] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },{ 9, "_1" },{ 7, "_1" },{ 17, "_1" }, { 8, "_1" },{ 10, "_1" },{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		},
		[2] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },{ 9, "_1" },{ 7, "_1" },
		},
		[3] = {
			{ 8, "_1" },{ 10, "_1" },{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		},
		[4] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },{ 9, "_1" },{ 7, "_1" },{ 17, "_1" },
		},
		[5] = {
			{ 17, "_1" }, { 8, "_1" },{ 10, "_1" },{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		}
	},
	["mercura_vega_lights_traffic"] = {
		[1] = {
			{ 7, A }, { 8, A },
			{ 9, A }, { 10, A },
            { 17, A }
		},
        [2] = {
			{ 7, A },
		},
		[3] = {
			{ 8, A }
		},
		[4] = {
			{ 9, A },
		},
		[5] = {
			{ 10, A },
		},
		[6] = {
			{ 17, A }
		},
        [7] = {
			{ 7, A },{ 8, A }
		},
        [8] = {
			{ 9, A },{ 10, A }
		},
	}
}

COMPONENT.Patterns = {
	["mercura_vega_lights_front"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0 },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0 }
	},
	["mercura_vega_lights_rear"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0,4,4,0,0,4,4,0,0,0,0,5,5,0,0,5,5,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0,4,4,0,0,4,4,0,0,0,0,5,5,0,0,5,5,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0,5,5,0,0,5,5,0,0,0,0,4,4,0,0,4,4,0,0,0,0, },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0,4,0,4,0,0,5,0,5,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0,4,0,4,0,0,5,0,5,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0,5,0,5,0,0,4,0,4,0,0 },
	},
	["mercura_vega_lights_traffic"] = {
		["warn"] = { 1,1,1,1 ,0,0,0,0, 1,1,1,1,0,0,0, 0, 1,1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
		["left"] = { 5, 5,5,5,5,3,3, 3, 3,3,6,6,6, 6, 6,6,2,2,2,2,2,2,4,4,4,4, 4,4,0,0,0,0, 1,1,1,1,0,0,0,0, 1,1,1,1,0,0,0,0 },
		["right"] = { 4, 4,4,4,4,2,2, 2, 2,2,6,6,6, 6, 6,6,3,3,3,3,3,3,5,5,5,5, 5,5,0,0,0,0, 1,1,1,1,0,0,0,0, 1,1,1,1,0,0,0,0  },
		["diverge"] = { 6,6,6,6,6,6,7,7,7,7, 7, 7,8,8,8, 8, 8, 8,0,0,0,0, 1,1,1,1,0,0,0,0, 1,1,1,1,0,0,0,0 }
	}
}

COMPONENT.TrafficDisconnect = {
	-- Multiple sections since I can't apply TrafficDisconnect on one pattern
	["mercura_vega_lights_traffic"] = {
		7, 8, 9, 10, 17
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
		W = {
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
	Illumination = {
		L = {
			{ 22, W },
		},
		R = {
			{ 23, W },
		},
		F = {
			{ 22, W },{ 23, W },
		}
	},
},

EMVU:AddAutoComponent( COMPONENT, name )

local name = "W4 - Mercura Vega SIDE NO BACK"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/mercura_vega.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {
	{ 2, 0 }, -- front_led
	{ 0, 3 }, -- front_led
}
COMPONENT.Lightbar = true
COMPONENT.NotLegacy = true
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
	mercura_vega_illum_lights = {
		AngleOffset = -90,
		W = 3.6,
		H = 3.1,
		Sprite = "sprites/emv/mercura_vega_illum",
		Scale = 1,
		WMult = 1,
		EmitArray = {
            Vector( 1, 0, 0 ),
            Vector( 0, 0, 0 ),
            Vector( -1, 0, 0 )
        }
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 10.44, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[2] = { Vector( -10.44, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[3] = { Vector( 18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[4] = { Vector( -18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[5] = { Vector( 24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[6] = { Vector( -24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },


	[7] = { Vector( 9.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[8] = { Vector( -9.5, 4.15, 0), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[9] = { Vector( 19, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[10] = { Vector( -19, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[11] = { Vector( 24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[12] = { Vector( -24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[13] = { Vector( 28.6, 4.15-1.2, 0 ), Angle( 0, 180+125, 0 ), "mercura_vega_lights",2 },
	[14] = { Vector( -28.6, 4.15-1.2, 0 ), Angle( 0, 180-125, 0 ), "mercura_vega_lights",2 },

    [15] = { Vector( 28.6, -5.4, 0 ), Angle( 0, -125, 0 ), "mercura_vega_lights",2 },
	[16] = { Vector( -28.6,  -5.4, 0 ), Angle( 0, 125, 0 ), "mercura_vega_lights",2 },
   
    --[17] = { Vector( 0, -6.75, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },
	[17] = { Vector( 0, 4.2, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	
    [18] = { Vector( 26.95, -6.6, 0 ), Angle( 0, -167.5, 0 ), "mercura_vega_corner_lights",2 },
	[19] = { Vector( -26.95, -6.6, 0 ), Angle( 0, 167.5, 0 ), "mercura_vega_corner_lights",2 },

    [20] = { Vector( 26.95, 4.05, 0 ), Angle( 0, 180+167.5, 0 ), "mercura_vega_corner_lights",2 },
	[21] = { Vector( -26.95, 4.05, 0 ), Angle( 0, 180-167.5, 0 ), "mercura_vega_corner_lights",2 },

    [22] = { Vector( 29.15, -1.25, 0 ), Angle( 0, -90, 0 ), "mercura_vega_illum_lights" },
	[23] = { Vector( -29.15, -1.25, 0 ), Angle( 0, 90, 0 ), "mercura_vega_illum_lights" },
}

COMPONENT.Sections = {
	["mercura_vega_lights_front"] = {
		[1] = {
			{ 15, "_1" },{ 18, "_1" },{ 5, "_1" }, { 6, "_1" },{ 19, "_1" },{ 16, "_1" },
		},
		[2] = {
			{ 15, "_1" },{ 18, "_1" },{ 5, "_1" },
		},
		[3] = {
			{ 19, "_1" }, { 6, "_1" },{ 16, "_1" },
		},
	},
	["mercura_vega_lights_rear"] = {
		[1] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		},
		[2] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },
		},
		[3] = {
			{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		},
		[4] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },
		},
		[5] = {
			{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		}
	},
}

COMPONENT.Patterns = {
	["mercura_vega_lights_front"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0 },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0 }
	},
	["mercura_vega_lights_rear"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0,4,4,0,0,4,4,0,0,0,0,5,5,0,0,5,5,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0,4,4,0,0,4,4,0,0,0,0,5,5,0,0,5,5,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0,5,5,0,0,5,5,0,0,0,0,4,4,0,0,4,4,0,0,0,0, },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0,4,0,4,0,0,5,0,5,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0,4,0,4,0,0,5,0,5,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0,5,0,5,0,0,4,0,4,0,0 },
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
	Auxiliary = {n},
	Illumination = {
		L = {
			{ 22, W },
		},
		R = {
			{ 23, W },
		},
		F = {
			{ 22, W },{ 23, W },
		}
	},
},

EMVU:AddAutoComponent( COMPONENT, name )

local name = "W4 - Mercura Vega SIDE 1"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/mercura_vega.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {
	{ 2, 2 }, -- front_led
}
COMPONENT.Lightbar = true
COMPONENT.NotLegacy = true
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
	mercura_vega_illum_lights = {
		AngleOffset = -90,
		W = 3.6,
		H = 3.1,
		Sprite = "sprites/emv/mercura_vega_illum",
		Scale = 1,
		WMult = 1,
		EmitArray = {
            Vector( 1, 0, 0 ),
            Vector( 0, 0, 0 ),
            Vector( -1, 0, 0 )
        }
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 13.75, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[2] = { Vector( -13.75, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[3] = { Vector( 18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[4] = { Vector( -18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[5] = { Vector( 24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[6] = { Vector( -24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },


	[7] = { Vector( 9.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[8] = { Vector( -9.5, 4.15, 0), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[9] = { Vector( 19, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[10] = { Vector( -19, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[11] = { Vector( 24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[12] = { Vector( -24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[13] = { Vector( 28.6, 4.15-1.2, 0 ), Angle( 0, 180+125, 0 ), "mercura_vega_lights",2 },
	[14] = { Vector( -28.6, 4.15-1.2, 0 ), Angle( 0, 180-125, 0 ), "mercura_vega_lights",2 },

    [15] = { Vector( 28.6, -5.4, 0 ), Angle( 0, -125, 0 ), "mercura_vega_lights",2 },
	[16] = { Vector( -28.6,  -5.4, 0 ), Angle( 0, 125, 0 ), "mercura_vega_lights",2 },
   
    --[17] = { Vector( 0, -6.75, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },
	[17] = { Vector( 0, 4.2, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	
    [18] = { Vector( 26.95, -6.6, 0 ), Angle( 0, -167.5, 0 ), "mercura_vega_corner_lights",2 },
	[19] = { Vector( -26.95, -6.6, 0 ), Angle( 0, 167.5, 0 ), "mercura_vega_corner_lights",2 },

    [20] = { Vector( 26.95, 4.05, 0 ), Angle( 0, 180+167.5, 0 ), "mercura_vega_corner_lights",2 },
	[21] = { Vector( -26.95, 4.05, 0 ), Angle( 0, 180-167.5, 0 ), "mercura_vega_corner_lights",2 },

    [22] = { Vector( 29.15, -1.25, 0 ), Angle( 0, -90, 0 ), "mercura_vega_illum_lights" },
	[23] = { Vector( -29.15, -1.25, 0 ), Angle( 0, 90, 0 ), "mercura_vega_illum_lights" },
}

COMPONENT.Sections = {
	["mercura_vega_lights_front"] = {
		[1] = {
			{ 15, "_1" },{ 18, "_1" },{ 5, "_1" },{ 1, "_1" }, { 2, "_1" }, { 6, "_1" },{ 19, "_1" },{ 16, "_1" },
		},
		[2] = {
			{ 15, "_1" },{ 18, "_1" },{ 5, "_1" },{ 1, "_1" },	
		},
		[3] = {
			{ 2, "_1" },{ 19, "_1" }, { 6, "_1" },{ 16, "_1" },
		},
	},
	["mercura_vega_lights_rear"] = {
		[1] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },{ 9, "_1" },{ 7, "_1" },{ 17, "_1" }, { 8, "_1" },{ 10, "_1" },{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		},
		[2] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },{ 9, "_1" },{ 7, "_1" },
		},
		[3] = {
			{ 8, "_1" },{ 10, "_1" },{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		},
		[4] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },{ 9, "_1" },{ 7, "_1" },{ 17, "_1" },
		},
		[5] = {
			{ 17, "_1" }, { 8, "_1" },{ 10, "_1" },{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		}
	},
	["mercura_vega_lights_traffic"] = {
		[1] = {
			{ 7, A }, { 8, A },
			{ 9, A }, { 10, A },
            { 17, A }
		},
        [2] = {
			{ 7, A },
		},
		[3] = {
			{ 8, A }
		},
		[4] = {
			{ 9, A },
		},
		[5] = {
			{ 10, A },
		},
		[6] = {
			{ 17, A }
		},
        [7] = {
			{ 7, A },{ 8, A }
		},
        [8] = {
			{ 9, A },{ 10, A }
		},
	}
}

COMPONENT.Patterns = {
	["mercura_vega_lights_front"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0 },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0 }
	},
	["mercura_vega_lights_rear"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0,4,4,0,0,4,4,0,0,0,0,5,5,0,0,5,5,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0,4,4,0,0,4,4,0,0,0,0,5,5,0,0,5,5,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0,5,5,0,0,5,5,0,0,0,0,4,4,0,0,4,4,0,0,0,0, },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0,4,0,4,0,0,5,0,5,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0,4,0,4,0,0,5,0,5,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0,5,0,5,0,0,4,0,4,0,0 },
	},
	["mercura_vega_lights_traffic"] = {
		["warn"] = { 1,1,1,1 ,0,0,0,0, 1,1,1,1,0,0,0, 0, 1,1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
		["left"] = { 5, 5,5,5,5,3,3, 3, 3,3,6,6,6, 6, 6,6,2,2,2,2,2,2,4,4,4,4, 4,4,0,0,0,0, 1,1,1,1,0,0,0,0, 1,1,1,1,0,0,0,0 },
		["right"] = { 4, 4,4,4,4,2,2, 2, 2,2,6,6,6, 6, 6,6,3,3,3,3,3,3,5,5,5,5, 5,5,0,0,0,0, 1,1,1,1,0,0,0,0, 1,1,1,1,0,0,0,0  },
		["diverge"] = { 6,6,6,6,6,6,7,7,7,7, 7, 7,8,8,8, 8, 8, 8,0,0,0,0, 1,1,1,1,0,0,0,0, 1,1,1,1,0,0,0,0 }
	}
}

COMPONENT.TrafficDisconnect = {
	-- Multiple sections since I can't apply TrafficDisconnect on one pattern
	["mercura_vega_lights_traffic"] = {
		7, 8, 9, 10, 17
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
		W = {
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
	Illumination = {
		L = {
			{ 22, W },
		},
		R = {
			{ 23, W },
		},
		F = {
			{ 22, W },{ 23, W },
		}
	},
},

EMVU:AddAutoComponent( COMPONENT, name )

local name = "W4 - Mercura Vega Service"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/mercura_vega.mdl"
COMPONENT.Skin = 1
COMPONENT.Bodygroups = {
	{ 2, 4 }, -- front_led
	{ 0, 1 }, -- front_led
}
COMPONENT.Lightbar = true
COMPONENT.NotLegacy = true
COMPONENT.Category = "Lightbar"
COMPONENT.DefaultColors = {
	[1] = "AMBER",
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
	mercura_vega_illum_lights = {
		AngleOffset = -90,
		W = 3.6,
		H = 3.1,
		Sprite = "sprites/emv/mercura_vega_illum",
		Scale = 1,
		WMult = 1,
		EmitArray = {
            Vector( 1, 0, 0 ),
            Vector( 0, 0, 0 ),
            Vector( -1, 0, 0 )
        }
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 16.5, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[2] = { Vector( -16.5, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[3] = { Vector( 18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[4] = { Vector( -18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[5] = { Vector( 24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[6] = { Vector( -24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },


	[7] = { Vector( 9.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[8] = { Vector( -9.5, 4.15, 0), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[9] = { Vector( 16.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[10] = { Vector( -16.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[11] = { Vector( 24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[12] = { Vector( -24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[13] = { Vector( 28.6, 4.15-1.2, 0 ), Angle( 0, 180+125, 0 ), "mercura_vega_lights",2 },
	[14] = { Vector( -28.6, 4.15-1.2, 0 ), Angle( 0, 180-125, 0 ), "mercura_vega_lights",2 },

    [15] = { Vector( 28.6, -5.4, 0 ), Angle( 0, -125, 0 ), "mercura_vega_lights",2 },
	[16] = { Vector( -28.6,  -5.4, 0 ), Angle( 0, 125, 0 ), "mercura_vega_lights",2 },
   
    --[17] = { Vector( 0, -6.75, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },
	[17] = { Vector( 0, 4.2, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	
    [18] = { Vector( 26.95, -6.6, 0 ), Angle( 0, -167.5, 0 ), "mercura_vega_corner_lights",2 },
	[19] = { Vector( -26.95, -6.6, 0 ), Angle( 0, 167.5, 0 ), "mercura_vega_corner_lights",2 },

    [20] = { Vector( 26.95, 4.05, 0 ), Angle( 0, 180+167.5, 0 ), "mercura_vega_corner_lights",2 },
	[21] = { Vector( -26.95, 4.05, 0 ), Angle( 0, 180-167.5, 0 ), "mercura_vega_corner_lights",2 },

    [22] = { Vector( 29.15, -1.25, 0 ), Angle( 0, -90, 0 ), "mercura_vega_illum_lights" },
	[23] = { Vector( -29.15, -1.25, 0 ), Angle( 0, 90, 0 ), "mercura_vega_illum_lights" },
}

COMPONENT.Sections = {
	["mercura_vega_lights_front"] = {
		[1] = {
			{ 15, "_1" },{ 18, "_1" },{ 5, "_1" },{ 1, "_1" }, { 2, "_1" }, { 6, "_1" },{ 19, "_1" },{ 16, "_1" },
		},
		[2] = {
			{ 15, "_1" },{ 18, "_1" },{ 5, "_1" },{ 1, "_1" },	
		},
		[3] = {
			{ 2, "_1" },{ 19, "_1" }, { 6, "_1" },{ 16, "_1" },
		},
	},
	["mercura_vega_lights_rear"] = {
		[1] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		},
		[2] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },
		},
		[3] = {
			{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		},
	},
	["mercura_vega_lights_rear_middle"] = {
		[1] = {
			{ 9, "_1" },{ 10, "_1" }
		},
		[2] = {
			{ 9, "_1" },
		},
		[3] = {
			{ 10, "_1" },
		},
		[4] = {
			{ 9, "RED" },{ 10, "RED" },
		},
	},
}

COMPONENT.Patterns = {
	["mercura_vega_lights_front"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0 },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0 }
	},
	["mercura_vega_lights_rear"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0 },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0 }
	},
	["mercura_vega_lights_rear_middle"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0 },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0 },
		["brake"] = { 4 },
	},
}

COMPONENT.Modes = {
	Primary = {
		C = {
			["mercura_vega_lights_front"] = "all",
			["mercura_vega_lights_rear"] = "all",
			["mercura_vega_lights_rear_middle"] = "all",
		},
		M1 = {
			["mercura_vega_lights_front"] = "code1",
			["mercura_vega_lights_rear"] = "code1",
			["mercura_vega_lights_rear_middle"] = "code1",
		},
		M2 = {
			["mercura_vega_lights_front"] = "code1",
			["mercura_vega_lights_rear"] = "code1",
			["mercura_vega_lights_rear_middle"] = "code1",
		},
		M3 = {
			["mercura_vega_lights_front"] = "code3",
			["mercura_vega_lights_rear"] = "code3",
			["mercura_vega_lights_rear_middle"] = "code3",
		},
		BRAKE = {
			["mercura_vega_lights_rear_middle"] = "brake",
		}
	},
	Auxiliary = {},
	Illumination = {
		L = {
			{ 22, W },
		},
		R = {
			{ 23, W },
		},
		F = {
			{ 22, W },{ 23, W },
		}
	},
},

EMVU:AddAutoComponent( COMPONENT, name )

local name = "W4 - Mercura Vega BACK Service"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/mercura_vega.mdl"
COMPONENT.Skin = 1
COMPONENT.Bodygroups = {
	{ 2, 1 }, -- front_led
	{ 0, 1 }, -- front_led
}
COMPONENT.Lightbar = true
COMPONENT.NotLegacy = true
COMPONENT.Category = "Lightbar"
COMPONENT.DefaultColors = {
	[1] = "AMBER",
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
	mercura_vega_illum_lights = {
		AngleOffset = -90,
		W = 3.6,
		H = 3.1,
		Sprite = "sprites/emv/mercura_vega_illum",
		Scale = 1,
		WMult = 1,
		EmitArray = {
            Vector( 1, 0, 0 ),
            Vector( 0, 0, 0 ),
            Vector( -1, 0, 0 )
        }
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 10.45, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[2] = { Vector( -10.45, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[3] = { Vector( 18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[4] = { Vector( -18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[5] = { Vector( 24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[6] = { Vector( -24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },


	[7] = { Vector( 9.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[8] = { Vector( -9.5, 4.15, 0), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[9] = { Vector( 16.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[10] = { Vector( -16.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[11] = { Vector( 24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[12] = { Vector( -24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[13] = { Vector( 28.6, 4.15-1.2, 0 ), Angle( 0, 180+125, 0 ), "mercura_vega_lights",2 },
	[14] = { Vector( -28.6, 4.15-1.2, 0 ), Angle( 0, 180-125, 0 ), "mercura_vega_lights",2 },

    [15] = { Vector( 28.6, -5.4, 0 ), Angle( 0, -125, 0 ), "mercura_vega_lights",2 },
	[16] = { Vector( -28.6,  -5.4, 0 ), Angle( 0, 125, 0 ), "mercura_vega_lights",2 },
   
    --[17] = { Vector( 0, -6.75, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },
	[17] = { Vector( 0, 4.2, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	
    [18] = { Vector( 26.95, -6.6, 0 ), Angle( 0, -167.5, 0 ), "mercura_vega_corner_lights",2 },
	[19] = { Vector( -26.95, -6.6, 0 ), Angle( 0, 167.5, 0 ), "mercura_vega_corner_lights",2 },

    [20] = { Vector( 26.95, 4.05, 0 ), Angle( 0, 180+167.5, 0 ), "mercura_vega_corner_lights",2 },
	[21] = { Vector( -26.95, 4.05, 0 ), Angle( 0, 180-167.5, 0 ), "mercura_vega_corner_lights",2 },

    [22] = { Vector( 29.15, -1.25, 0 ), Angle( 0, -90, 0 ), "mercura_vega_illum_lights" },
	[23] = { Vector( -29.15, -1.25, 0 ), Angle( 0, 90, 0 ), "mercura_vega_illum_lights" },
}

COMPONENT.Sections = {
	["mercura_vega_lights_front"] = {
		[1] = {
			{ 15, "_1" },{ 18, "_1" },{ 5, "_1" },{ 3, "_1" },{ 1, "_1" }, { 2, "_1" },{ 4, "_1" }, { 6, "_1" },{ 19, "_1" },{ 16, "_1" },
		},
		[2] = {
			{ 15, "_1" },{ 18, "_1" },{ 5, "_1" },{ 3, "_1" },{ 1, "_1" },	
		},
		[3] = {
			{ 4, "_1" },{ 2, "_1" },{ 19, "_1" }, { 6, "_1" },{ 16, "_1" },
		},
	},
	["mercura_vega_lights_rear"] = {
		[1] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		},
		[2] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },
		},
		[3] = {
			{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		},
	},
	["mercura_vega_lights_rear_middle"] = {
		[1] = {
			{ 9, "_1" },{ 10, "_1" }
		},
		[2] = {
			{ 9, "_1" },
		},
		[3] = {
			{ 10, "_1" },
		},
		[4] = {
			{ 9, "RED" },{ 10, "RED" },
		},
	},
}

COMPONENT.Patterns = {
	["mercura_vega_lights_front"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0 },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0 }
	},
	["mercura_vega_lights_rear"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0 },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0 }
	},
	["mercura_vega_lights_rear_middle"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0 },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0 },
		["brake"] = { 4 },
	},
}

COMPONENT.Modes = {
	Primary = {
		C = {
			["mercura_vega_lights_front"] = "all",
			["mercura_vega_lights_rear"] = "all",
			["mercura_vega_lights_rear_middle"] = "all",
		},
		M1 = {
			["mercura_vega_lights_front"] = "code1",
			["mercura_vega_lights_rear"] = "code1",
			["mercura_vega_lights_rear_middle"] = "code1",
		},
		M2 = {
			["mercura_vega_lights_front"] = "code1",
			["mercura_vega_lights_rear"] = "code1",
			["mercura_vega_lights_rear_middle"] = "code1",
		},
		M3 = {
			["mercura_vega_lights_front"] = "code3",
			["mercura_vega_lights_rear"] = "code3",
			["mercura_vega_lights_rear_middle"] = "code3",
		},
		BRAKE = {
			["mercura_vega_lights_rear_middle"] = "brake",
		}
	},
	Auxiliary = {},
	Illumination = {
		L = {
			{ 22, W },
		},
		R = {
			{ 23, W },
		},
		F = {
			{ 22, W },{ 23, W },
		}
	},
},

EMVU:AddAutoComponent( COMPONENT, name )

local name = "W4 - Mercura Vega Service NB"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/mercura_vega.mdl"
COMPONENT.Skin = 1
COMPONENT.Bodygroups = {
	{ 2, 4 }, -- front_led
	{ 0, 1 }, -- front_led
}
COMPONENT.Lightbar = true
COMPONENT.NotLegacy = true
COMPONENT.Category = "Lightbar"
COMPONENT.DefaultColors = {
	[1] = "AMBER",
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
	mercura_vega_illum_lights = {
		AngleOffset = -90,
		W = 3.6,
		H = 3.1,
		Sprite = "sprites/emv/mercura_vega_illum",
		Scale = 1,
		WMult = 1,
		EmitArray = {
            Vector( 1, 0, 0 ),
            Vector( 0, 0, 0 ),
            Vector( -1, 0, 0 )
        }
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 16.5, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[2] = { Vector( -16.5, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[3] = { Vector( 18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[4] = { Vector( -18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[5] = { Vector( 24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[6] = { Vector( -24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },


	[7] = { Vector( 9.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[8] = { Vector( -9.5, 4.15, 0), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[9] = { Vector( 16.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[10] = { Vector( -16.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[11] = { Vector( 24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[12] = { Vector( -24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[13] = { Vector( 28.6, 4.15-1.2, 0 ), Angle( 0, 180+125, 0 ), "mercura_vega_lights",2 },
	[14] = { Vector( -28.6, 4.15-1.2, 0 ), Angle( 0, 180-125, 0 ), "mercura_vega_lights",2 },

    [15] = { Vector( 28.6, -5.4, 0 ), Angle( 0, -125, 0 ), "mercura_vega_lights",2 },
	[16] = { Vector( -28.6,  -5.4, 0 ), Angle( 0, 125, 0 ), "mercura_vega_lights",2 },
   
    --[17] = { Vector( 0, -6.75, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },
	[17] = { Vector( 0, 4.2, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	
    [18] = { Vector( 26.95, -6.6, 0 ), Angle( 0, -167.5, 0 ), "mercura_vega_corner_lights",2 },
	[19] = { Vector( -26.95, -6.6, 0 ), Angle( 0, 167.5, 0 ), "mercura_vega_corner_lights",2 },

    [20] = { Vector( 26.95, 4.05, 0 ), Angle( 0, 180+167.5, 0 ), "mercura_vega_corner_lights",2 },
	[21] = { Vector( -26.95, 4.05, 0 ), Angle( 0, 180-167.5, 0 ), "mercura_vega_corner_lights",2 },

    [22] = { Vector( 29.15, -1.25, 0 ), Angle( 0, -90, 0 ), "mercura_vega_illum_lights" },
	[23] = { Vector( -29.15, -1.25, 0 ), Angle( 0, 90, 0 ), "mercura_vega_illum_lights" },
}

COMPONENT.Sections = {
	["mercura_vega_lights_front"] = {
		[1] = {
			{ 15, "_1" },{ 18, "_1" },{ 5, "_1" },{ 1, "_1" }, { 2, "_1" }, { 6, "_1" },{ 19, "_1" },{ 16, "_1" },
		},
		[2] = {
			{ 15, "_1" },{ 18, "_1" },{ 5, "_1" },{ 1, "_1" },	
		},
		[3] = {
			{ 2, "_1" },{ 19, "_1" }, { 6, "_1" },{ 16, "_1" },
		},
	},
	["mercura_vega_lights_rear"] = {
		[1] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		},
		[2] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },
		},
		[3] = {
			{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		},
	},
	["mercura_vega_lights_rear_middle"] = {
		[1] = {
			{ 9, "_1" },{ 10, "_1" }
		},
		[2] = {
			{ 9, "_1" },
		},
		[3] = {
			{ 10, "_1" },
		},
		[4] = {
			{ 9, "RED" },{ 10, "RED" },
		},
	},
}

COMPONENT.Patterns = {
	["mercura_vega_lights_front"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0 },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0 }
	},
	["mercura_vega_lights_rear"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0 },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0 }
	},
	["mercura_vega_lights_rear_middle"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0 },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0 },
	},
}

COMPONENT.Modes = {
	Primary = {
		C = {
			["mercura_vega_lights_front"] = "all",
			["mercura_vega_lights_rear"] = "all",
			["mercura_vega_lights_rear_middle"] = "all",
		},
		M1 = {
			["mercura_vega_lights_front"] = "code1",
			["mercura_vega_lights_rear"] = "code1",
			["mercura_vega_lights_rear_middle"] = "code1",
		},
		M2 = {
			["mercura_vega_lights_front"] = "code1",
			["mercura_vega_lights_rear"] = "code1",
			["mercura_vega_lights_rear_middle"] = "code1",
		},
		M3 = {
			["mercura_vega_lights_front"] = "code3",
			["mercura_vega_lights_rear"] = "code3",
			["mercura_vega_lights_rear_middle"] = "code3",
		},
	},
	Auxiliary = {},
	Illumination = {
		L = {
			{ 22, W },
		},
		R = {
			{ 23, W },
		},
		F = {
			{ 22, W },{ 23, W },
		}
	},
},

EMVU:AddAutoComponent( COMPONENT, name )

local name = "W4 - Mercura Vega BACK Service NB"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/mercura_vega.mdl"
COMPONENT.Skin = 1
COMPONENT.Bodygroups = {
	{ 2, 1 }, -- front_led
	{ 0, 1 }, -- front_led
}
COMPONENT.Lightbar = true
COMPONENT.NotLegacy = true
COMPONENT.Category = "Lightbar"
COMPONENT.DefaultColors = {
	[1] = "AMBER",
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
	mercura_vega_illum_lights = {
		AngleOffset = -90,
		W = 3.6,
		H = 3.1,
		Sprite = "sprites/emv/mercura_vega_illum",
		Scale = 1,
		WMult = 1,
		EmitArray = {
            Vector( 1, 0, 0 ),
            Vector( 0, 0, 0 ),
            Vector( -1, 0, 0 )
        }
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 10.45, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[2] = { Vector( -10.45, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[3] = { Vector( 18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[4] = { Vector( -18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	[5] = { Vector( 24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	[6] = { Vector( -24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },


	[7] = { Vector( 9.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[8] = { Vector( -9.5, 4.15, 0), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[9] = { Vector( 16.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[10] = { Vector( -16.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[11] = { Vector( 24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	[12] = { Vector( -24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	[13] = { Vector( 28.6, 4.15-1.2, 0 ), Angle( 0, 180+125, 0 ), "mercura_vega_lights",2 },
	[14] = { Vector( -28.6, 4.15-1.2, 0 ), Angle( 0, 180-125, 0 ), "mercura_vega_lights",2 },

    [15] = { Vector( 28.6, -5.4, 0 ), Angle( 0, -125, 0 ), "mercura_vega_lights",2 },
	[16] = { Vector( -28.6,  -5.4, 0 ), Angle( 0, 125, 0 ), "mercura_vega_lights",2 },
   
    --[17] = { Vector( 0, -6.75, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights" },
	[17] = { Vector( 0, 4.2, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	
    [18] = { Vector( 26.95, -6.6, 0 ), Angle( 0, -167.5, 0 ), "mercura_vega_corner_lights",2 },
	[19] = { Vector( -26.95, -6.6, 0 ), Angle( 0, 167.5, 0 ), "mercura_vega_corner_lights",2 },

    [20] = { Vector( 26.95, 4.05, 0 ), Angle( 0, 180+167.5, 0 ), "mercura_vega_corner_lights",2 },
	[21] = { Vector( -26.95, 4.05, 0 ), Angle( 0, 180-167.5, 0 ), "mercura_vega_corner_lights",2 },

    [22] = { Vector( 29.15, -1.25, 0 ), Angle( 0, -90, 0 ), "mercura_vega_illum_lights" },
	[23] = { Vector( -29.15, -1.25, 0 ), Angle( 0, 90, 0 ), "mercura_vega_illum_lights" },
}

COMPONENT.Sections = {
	["mercura_vega_lights_front"] = {
		[1] = {
			{ 15, "_1" },{ 18, "_1" },{ 5, "_1" },{ 3, "_1" },{ 1, "_1" }, { 2, "_1" },{ 4, "_1" }, { 6, "_1" },{ 19, "_1" },{ 16, "_1" },
		},
		[2] = {
			{ 15, "_1" },{ 18, "_1" },{ 5, "_1" },{ 3, "_1" },{ 1, "_1" },	
		},
		[3] = {
			{ 4, "_1" },{ 2, "_1" },{ 19, "_1" }, { 6, "_1" },{ 16, "_1" },
		},
	},
	["mercura_vega_lights_rear"] = {
		[1] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		},
		[2] = {
			{ 13, "_1" },{ 20, "_1" },{ 11, "_1" },
		},
		[3] = {
			{ 12, "_1" },{ 21, "_1" },{ 14, "_1" },
		},
	},
	["mercura_vega_lights_rear_middle"] = {
		[1] = {
			{ 9, "_1" },{ 10, "_1" }
		},
		[2] = {
			{ 9, "_1" },
		},
		[3] = {
			{ 10, "_1" },
		},
		[4] = {
			{ 9, "RED" },{ 10, "RED" },
		},
	},
}

COMPONENT.Patterns = {
	["mercura_vega_lights_front"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0 },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0 }
	},
	["mercura_vega_lights_rear"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0 },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0 }
	},
	["mercura_vega_lights_rear_middle"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0 },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0 },
	},
}

COMPONENT.Modes = {
	Primary = {
		C = {
			["mercura_vega_lights_front"] = "all",
			["mercura_vega_lights_rear"] = "all",
			["mercura_vega_lights_rear_middle"] = "all",
		},
		M1 = {
			["mercura_vega_lights_front"] = "code1",
			["mercura_vega_lights_rear"] = "code1",
			["mercura_vega_lights_rear_middle"] = "code1",
		},
		M2 = {
			["mercura_vega_lights_front"] = "code1",
			["mercura_vega_lights_rear"] = "code1",
			["mercura_vega_lights_rear_middle"] = "code1",
		},
		M3 = {
			["mercura_vega_lights_front"] = "code3",
			["mercura_vega_lights_rear"] = "code3",
			["mercura_vega_lights_rear_middle"] = "code3",
		},
	},
	Auxiliary = {},
	Illumination = {
		L = {
			{ 22, W },
		},
		R = {
			{ 23, W },
		},
		F = {
			{ 22, W },{ 23, W },
		}
	},
},

EMVU:AddAutoComponent( COMPONENT, name )

local rows = 6
local cols = 49

local letterCoords = {}
letterCoords.A = {{1, 7}, {1, 6}, {1, 5}, {1, 4}, {1, 3}, {1, 2}, {2, 1}, {2, 5}, {3, 1}, {3, 5}, {4, 2}, {4, 3}, {4, 4}, {4, 5}, {4, 6}, {4, 7}}
letterCoords.B = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 1}, {2, 4}, {2, 7}, {3, 1}, {3, 4}, {3, 7}, {4, 2}, {4, 3}, {4, 5}, {4, 6}}
letterCoords.C = {{1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {2, 1}, {2, 7}, {3, 1}, {3, 7}, {4, 2}, {4, 6}}
letterCoords.D = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 1}, {2, 7}, {3, 1}, {3, 7}, {4, 2}, {4, 3}, {4, 4}, {4, 5}, {4, 6}}
letterCoords.E = {{1, 1}, {2, 1}, {3, 1}, {1, 2}, {1, 3}, {1, 4}, {2, 4}, {3, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 7}, {3, 7}}
letterCoords.F = {{1, 1}, {2, 1}, {3, 1}, {1, 2}, {1, 3}, {1, 4}, {4, 1}, {2, 4}, {3, 4}, {1, 5}, {1, 6}, {1, 7}}
letterCoords.G = {{1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {2, 1}, {2, 7}, {3, 1}, {3, 7}, {4, 2}, {4, 6}, {4, 5}, {4, 4}, {3, 4}}
letterCoords.H = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 4}, {3, 1}, {3, 2}, {3, 3}, {3, 4}, {3, 5}, {3, 6}, {3, 7}}
letterCoords.I = {{1, 1}, {2, 1}, {3, 1}, {2, 2}, {2, 3}, {2, 4}, {2, 5}, {2, 6}, {2, 7}, {1, 7}, {3, 7}}
letterCoords.J = {{1, 8 - 3}, {1, 8 - 2}, {2, 8 - 1}, {3, 8 - 2}, {3, 8 - 3}, {3, 8 - 4}, {3, 8 - 5}, {3, 8 - 6}, {3, 8 - 7}, {2, 8 - 7}, {4, 8 - 7}}
letterCoords.K = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 3}, {2, 5}, {3, 2}, {3, 6}, {4, 1}}
letterCoords.L = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 7}, {3, 7}, {4, 7},}
letterCoords.M = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 2}, {3, 3},{3, 4}, {4, 2}, {5, 1}, {5, 2}, {5, 3}, {5, 4}, {5, 5}, {5, 6}, {5, 7}}
letterCoords.N = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 3}, {3, 4}, {4, 5}, {5, 1}, {5, 2}, {5, 3}, {5, 4}, {5, 5}, {5, 6}, {5, 7}}
letterCoords.O = {{3, 1},{3, 7},{1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {2, 1}, {2, 7}, {4, 2}, {4, 3}, {4, 4}, {4, 5}, {4, 6}}
letterCoords.P = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 1}, {2, 4}, {3, 1}, {3, 2}, {3, 3}, {3, 4}}
letterCoords.Q = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {2, 1}, {2, 4}, {3, 1}, {3, 2}, {3, 3}, {3, 4}, {3, 5}, {3, 6}, {3, 7},}
letterCoords.R = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 1}, {2, 4}, {3, 1}, {3, 2}, {3, 3}, {3, 4}, {2, 5}, {3, 6}, {3, 7}}
letterCoords.S = {{1, 7}, {2, 7}, {3, 6}, {3, 5}, {2, 4}, {1, 3}, {1, 2}, {2, 1}, {3, 1}}
letterCoords.T = {{1, 1}, {2, 1}, {3, 1}, {2, 2}, {2, 3}, {2, 4}, {2, 5}, {2, 6}, {2, 7}}
letterCoords.U = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {2, 7}, {3, 7}, {4, 1}, {4, 2}, {4, 3}, {4, 4}, {4, 5}, {4, 6}}
letterCoords.V = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {2, 6}, {3, 7}, {4, 6}, {5, 5}, {5, 4}, {5, 3}, {5, 2}, {5, 1}}
letterCoords.W = {{3, 4},{1, 8 - 1}, {1, 8 - 2}, {1, 8 - 3}, {1, 8 - 4}, {1, 8 - 5}, {1, 8 - 6}, {1, 8 - 7}, {2, 8 - 2}, {3, 8 - 3}, {4, 8 - 2}, {5, 8 - 1}, {5, 8 - 2}, {5, 8 - 3}, {5, 8 - 4}, {5, 8 - 5}, {5, 8 - 6}, {5, 8 - 7}}
letterCoords.X = {{1, 1}, {1, 2}, {1, 7}, {1, 6}, {2, 3}, {2, 5}, {3, 4}, {4, 3}, {4, 5}, {5, 1}, {5, 2}, {5, 6}, {5, 7}}
letterCoords.Y = {{1, 1}, {3, 1}, {1, 2}, {3, 2}, {1, 3}, {3, 3}, {2, 4}, {2, 5}, {2, 6}, {2, 7}}
letterCoords.Z = {{1, 1}, {2, 1}, {3, 1}, {3, 2}, {3, 3}, {2, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 7}, {3, 7}}
letterCoords["<"] = {{1, 4}, {2, 3}, {2, 5}, {3, 2}, {3, 6}, {4, 1}, {4, 7}}
letterCoords[">"] = {{5-1, 4}, {5-2, 3}, {5-2, 5}, {5-3, 2}, {5-3, 6}, {5-4, 1}, {5-4, 7}}
letterCoords["-"] = {{1, 3}, {1, 5},{1, 4},{2, 4},{3, 4},{4, 4},{4, 3}, {4, 5}}

local function letterToCoords(letter) return table.Copy(letterCoords[letter]) end
local function letterToGrid(letter, x)
	if letter == ' ' then return {width = 0} end
	if letter == '|' then return {width = 1} end

	if not x then x = 0 end
	local width = 0

	local nodes = letterToCoords(letter)
	if not nodes then return false end

	local out = {}
	for _, node in ipairs(nodes) do
		width = math.max(node[1], width)
		node[1] = node[1] + x
		node[2] = node[2] - 1
		if node[1] <= (cols + 1) and node[2] <= rows then
			table.insert(out, node)
		end
	end
	out.width = width

	return out
end
local function wordToGrid(word, x, gap)
	if not x then x = 0 end
	if not gap then gap = 1 end

	local coords = {}
	for i = 1, #word do
		local nodes = letterToGrid(word[i], x)
		if nodes then
			x = x + nodes.width + gap
			nodes.width = nil
			table.Add(coords, nodes)
		end
	end

	return coords
end

local function wordToSection(word, gap)
	local coords = wordToGrid(word, x, gap, max)
	for id, coord in ipairs(coords) do
		coords[id] = {(coord[2] * (cols + 1)) + coord[1], R}
	end

	return coords
end

local name = "W4 - Mercura Vega PMV"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/mercura_vega.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {
	{ 2, 1 }, -- front_led
	{ 0, 2 }, -- front_led
}
COMPONENT.Lightbar = true
COMPONENT.NotLegacy = true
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
	mercura_vega_illum_lights = {
		AngleOffset = -90,
		W = 3.6,
		H = 3.1,
		Sprite = "sprites/emv/mercura_vega_illum",
		Scale = 1,
		WMult = 1,
		EmitArray = {
            Vector( 1, 0, 0 ),
            Vector( 0, 0, 0 ),
            Vector( -1, 0, 0 )
        }
	},
	pmv_mercura_vega = {
		AngleOffset = 90,
		W = .6,
		H = .6,
		Sprite = "sprites/emv/circular_src",
		Scale = .05,
		WMult = .0075
	},
}

COMPONENT.Positions = {

	-- [1] = { Vector( 10.45, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	-- [2] = { Vector( -10.45, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	-- [3] = { Vector( 18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	-- [4] = { Vector( -18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },

	-- [5] = { Vector( 24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },
	-- [6] = { Vector( -24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 },


	-- [7] = { Vector( 9.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	-- [8] = { Vector( -9.5, 4.15, 0), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	-- [9] = { Vector( 16.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	-- [10] = { Vector( -16.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	-- [11] = { Vector( 24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	-- [12] = { Vector( -24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },

	-- [13] = { Vector( 28.6, 4.15-1.2, 0 ), Angle( 0, 180+125, 0 ), "mercura_vega_lights",2 },
	-- [14] = { Vector( -28.6, 4.15-1.2, 0 ), Angle( 0, 180-125, 0 ), "mercura_vega_lights",2 },

    -- [15] = { Vector( 28.6, -5.4, 0 ), Angle( 0, -125, 0 ), "mercura_vega_lights",2 },
	-- [16] = { Vector( -28.6,  -5.4, 0 ), Angle( 0, 125, 0 ), "mercura_vega_lights",2 },
   
	-- [17] = { Vector( 0, 4.2, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 },
	
    -- [18] = { Vector( 26.95, -6.6, 0 ), Angle( 0, -167.5, 0 ), "mercura_vega_corner_lights",2 },
	-- [19] = { Vector( -26.95, -6.6, 0 ), Angle( 0, 167.5, 0 ), "mercura_vega_corner_lights",2 },

    -- [20] = { Vector( 26.95, 4.05, 0 ), Angle( 0, 180+167.5, 0 ), "mercura_vega_corner_lights",2 },
	-- [21] = { Vector( -26.95, 4.05, 0 ), Angle( 0, 180-167.5, 0 ), "mercura_vega_corner_lights",2 },

    -- [22] = { Vector( 29.15, -1.25, 0 ), Angle( 0, -90, 0 ), "mercura_vega_illum_lights" },
	-- [23] = { Vector( -29.15, -1.25, 0 ), Angle( 0, 90, 0 ), "mercura_vega_illum_lights" },
}

for row = 0, rows do
	for col = 0, cols do
		table.insert(COMPONENT.Positions, {Vector(11.2 - (col * 0.4575), 3.9 , 1 - (row * 0.325)), Angle(0, 180, 0), "pmv_mercura_vega"})
	end
end

table.insert(COMPONENT.Positions,{ Vector( 10.45, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 }) // 301
table.insert(COMPONENT.Positions,{ Vector( -10.45, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 }) // 302

table.insert(COMPONENT.Positions,{ Vector( 18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 }) // 303
table.insert(COMPONENT.Positions,{ Vector( -18.54, -6.85, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 }) // 304

table.insert(COMPONENT.Positions,{ Vector( 24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 }) // 305
table.insert(COMPONENT.Positions,{ Vector( -24.75, -6.7, 0 ), Angle( 0, 180, 0 ), "mercura_vega_lights",2 }) // 306

table.insert(COMPONENT.Positions,{ Vector( 9.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 }) // 307
table.insert(COMPONENT.Positions,{ Vector( -9.5, 4.15, 0), Angle( 0, 0, 0 ), "mercura_vega_lights",2 }) // 308

table.insert(COMPONENT.Positions,{ Vector( 16.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 }) // 309
table.insert(COMPONENT.Positions,{ Vector( -16.5, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 }) // 310

table.insert(COMPONENT.Positions,{ Vector( 24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 }) // 311
table.insert(COMPONENT.Positions,{ Vector( -24.75, 4.15, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 }) // 312

table.insert(COMPONENT.Positions,{ Vector( 28.6, 4.15-1.2, 0 ), Angle( 0, 180+125, 0 ), "mercura_vega_lights",2 }) // 313
table.insert(COMPONENT.Positions,{ Vector( -28.6, 4.15-1.2, 0 ), Angle( 0, 180-125, 0 ), "mercura_vega_lights",2 }) // 314

table.insert(COMPONENT.Positions,{ Vector( 28.6, -5.4, 0 ), Angle( 0, -125, 0 ), "mercura_vega_lights",2 }) // 315
table.insert(COMPONENT.Positions,{ Vector( -28.6,  -5.4, 0 ), Angle( 0, 125, 0 ), "mercura_vega_lights",2 }) // 316

table.insert(COMPONENT.Positions,{ Vector( 0, 4.2, 0 ), Angle( 0, 0, 0 ), "mercura_vega_lights",2 }) // 317

table.insert(COMPONENT.Positions,{ Vector( 26.95, -6.6, 0 ), Angle( 0, -167.5, 0 ), "mercura_vega_corner_lights",2 }) // 318
table.insert(COMPONENT.Positions,{ Vector( -26.95, -6.6, 0 ), Angle( 0, 167.5, 0 ), "mercura_vega_corner_lights",2 }) // 319

table.insert(COMPONENT.Positions,{ Vector( 26.95, 4.05, 0 ), Angle( 0, 180+167.5, 0 ), "mercura_vega_lights",2 }) // 320
table.insert(COMPONENT.Positions,{ Vector( -26.95, 4.05, 0 ), Angle( 0, 180-167.5, 0 ), "mercura_vega_lights",2 }) // 321

table.insert(COMPONENT.Positions,{ Vector( 29.15, -1.25, 0 ), Angle( 0, -90, 0 ), "mercura_vega_illum_lights" }) // 322
table.insert(COMPONENT.Positions,{ Vector( -29.15, -1.25, 0 ), Angle( 0, 90, 0 ), "mercura_vega_illum_lights" }) // 323



COMPONENT.Sections = {
	["pmv"] = {{}},
	["mercura_vega_lights_front"] = {
		[1] = {
			{ 315+50, "_1" },{ 318+50, "_1" },{ 305+50, "_1" },{ 303+50, "_1" },{ 301+50, "_1" }, { 302+50, "_1" },{ 304+50, "_1" }, { 306+50, "_1" },{ 319+50, "_1" },{ 316+50, "_1" },
		},
		[2] = {
			{ 315+50, "_1" },{ 318+50, "_1" },{ 305+50, "_1" },{ 303+50, "_1" },{ 301+50, "_1" },	
		},
		[3] = {
			{ 302+50, "_1" },{ 319+50, "_1" },{ 304+50, "_1" }, { 306+50, "_1" },{ 316+50, "_1" },
		},
	},
	["mercura_vega_lights_rear"] = {
		[1] = {
			{ 313+50, "_1" },{ 320+50, "_1" },{ 311+50, "_1" },{ 309+50, "_1" },{ 310+50, "_1" },{ 312+50, "_1" },{ 321+50, "_1" },{ 314+50, "_1" },
		},
		[2] = {
			{ 313+50, "_1" },{ 320+50, "_1" },{ 311+50, "_1" },{ 309+50, "_1" },
		},
		[3] = {
			{ 310+50, "_1" },{ 312+50, "_1" },{ 321+50, "_1" },{ 314+50, "_1" },
		},
	},
}

for i = 1, #COMPONENT.Positions do
	COMPONENT.Sections.pmv[1][i] = {i, "RED"}
end

COMPONENT.Sections.pmv[2] = wordToSection("     ATTENTION")
COMPONENT.Sections.pmv[3] = wordToSection("||<|<|<|<|<|<|<")
COMPONENT.Sections.pmv[4] = wordToSection("<|<|<|<|<|<|<")
COMPONENT.Sections.pmv[5] = wordToSection(">|>|>|>|>|>|>")
COMPONENT.Sections.pmv[6] = wordToSection("||>|>|>|>|>|>|>")
COMPONENT.Sections.pmv[7] = wordToSection("| <|<|<||||>|>|>")
COMPONENT.Sections.pmv[8] = wordToSection("<|<|<|||||| >|>|>")
COMPONENT.Sections.pmv[9] = wordToSection("  SUIVEZ-MOI")
COMPONENT.Sections.pmv[10] = wordToSection(" GENDARMERIE")
COMPONENT.Sections.pmv[11] = wordToSection("||||||POLICE")
COMPONENT.Sections.pmv[12] = wordToSection("|||||DOUANE")
COMPONENT.Sections.pmv[13] = wordToSection("||||||||  STOP")
COMPONENT.Sections.pmv[14] = wordToSection("    FOLLOW  ME")

COMPONENT.Patterns = {
	["mercura_vega_lights_front"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0 },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0 }
	},
	["mercura_vega_lights_rear"] = {
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
		["code1"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1A"] = { 2,2,0,0,2,2,0,0,0,0,3,3,0,0,3,3,0,0,0,0 },
		["code1B"] = { 3,3,0,0,3,3,0,0,0,0,2,2,0,0,2,2,0,0,0,0 },
		["code3"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3A"] = { 2,0,2,0,0,3,0,3,0,0 },
		["code3B"] = { 3,0,3,0,0,2,0,2,0,0 }
	},
	["pmv"] = {
		["all"] = { 1 },
		["follow_me"] = { 14 },
		["attention"] = { 2 },
		["right"] = { 5,5,5,5,5,6,6,6,6,6 },
		["left"] = { 3,3,3,3,3,4,4,4,4,4},
		["diverge"] = { 7,7,7,7,7,8,8,8,8,8 },
		["stop_gn"] = { 13,13,13,13,13,13,13,13,10,10,10,10,10,10,10,10 },
		["stop_pn"] = { 13,13,13,13,13,13,13,13,11,11,11,11,11,11,11,11  },
		["stop_d"] = {13,13,13,13,13,13,13,13,12,12,12,12,12,12,12,12  },
		["suivez_moi"] = { 9 },
		["suivez_moi_gn"] = { 9,9,9,9,9,9,9,9,10,10,10,10,10,10,10,10 },
		["suivez_moi_pn"] = { 9,9,9,9,9,9,9,9,11,11,11,11,11,11,11,11 },
		["suivez_moi_d"] = { 9,9,9,9,9,9,9,9,12,12,12,12,12,12,12,12 },
	},
}

COMPONENT.Modes = {
	Primary = {
		C = {
			["mercura_vega_lights_front"] = "all",
			["mercura_vega_lights_rear"] = "all",
			["pmv"] = "none",
		},
		M1 = {
			["mercura_vega_lights_front"] = "code1",
			["mercura_vega_lights_rear"] = "code1",
			["pmv"] = "none",
		},
		M2 = {
			["mercura_vega_lights_front"] = "code1",
			["mercura_vega_lights_rear"] = "code1",
			["pmv"] = "none",
		},
		M3 = {
			["mercura_vega_lights_front"] = "code3",
			["mercura_vega_lights_rear"] = "code3",
			["pmv"] = "none",
		},
	},
	Auxiliary = {
		W = {
			["pmv"] = "attention",
		},
		L = {
			["pmv"] = "left",
		},
		D = {
			["pmv"] = "diverge",
		},
		R = {
			["pmv"] = "right",
		},
		SGN = {
			["pmv"] = "stop_gn",
		},
		SUGN = {
			["pmv"] = "suivez_moi_gn",
		},
		SPN = {
			["pmv"] = "stop_pn",
		},
		SUPN = {
			["pmv"] = "suivez_moi_pn",
		},
		SD = {
			["pmv"] = "stop_d",
		},
		SUD = {
			["pmv"] = "suivez_moi_d",
		},
		FW = {
			["pmv"] = "follow_me",
		},
	},
	Illumination = {
		L = {
			{ 322+50, W },
		},
		R = {
			{ 323+50, W },
		},
		F = {
			{ 322+50, W },{ 323+50, W },
		}
	},
},

EMVU:AddAutoComponent( COMPONENT, name )
