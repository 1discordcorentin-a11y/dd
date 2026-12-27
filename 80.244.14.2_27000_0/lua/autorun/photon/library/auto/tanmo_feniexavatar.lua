-- oink.industries
-- lua source: lua/autorun/photon/library/auto/tanmo_feniexavatar.lua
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

local name = "Tanmo Feniex Avatar"

local COMPONENT = {}

COMPONENT.Model = "models/tdmcars/emergency/equipment/lightbar_low_led.mdl"
COMPONENT.Lightbar = true
-- COMPONENT.NotLegacy = true
COMPONENT.Skin = 0
COMPONENT.Category = "Lightbar"
COMPONENT.Bodygroups = {}
COMPONENT.DefaultColors = {
	[1] = "RED",
	[2] = "BLUE"
}

COMPONENT.Meta = {
	avatar_front = {
		AngleOffset = -90,
		W = 6.75,
		H = 6.75,
		Sprite = "sprites/emv/feniex_avatar",
		Scale = .5,
		WMult = 1,
		EmitArray = {
			Vector( 2.2, 0, 0 ),
			Vector( .72, 0, 0 ),
			Vector( -.72, 0, 0 ),
			Vector( -2.15, 0, 0 )
		}
	},
	avatar_rear = {
		AngleOffset = 90,
		W = 6.75,
		H = 6.75,
		Sprite = "sprites/emv/feniex_avatar",
		Scale = .5,
		WMult = 1,
		EmitArray = {
			Vector( 2.2, 0, 0 ),
			Vector( .72, 0, 0 ),
			Vector( -.72, 0, 0 ),
			Vector( -2.15, 0, 0 )
		}
	},
}

COMPONENT.Positions = {

	[1] = { Vector( -3.58, 8.63, 4.07 ), Angle( 0, 0, 0 ), "avatar_front" },
	[2] = { Vector( 3.58, 8.63, 4.07 ), Angle( 0, 0, 0 ), "avatar_front" },

	[3] = { Vector( -10.76, 8.63, 4.07 ), Angle( 0, 0, 0 ), "avatar_front" },
	[4] = { Vector( 10.76, 8.63, 4.07 ), Angle( 0, 0, 0 ), "avatar_front" },

	[5] = { Vector( -17.92, 8.63, 4.07 ), Angle( 0, 0, 0 ), "avatar_front" },
	[6] = { Vector( 17.92, 8.63, 4.07 ), Angle( 0, 0, 0 ), "avatar_front" },

	[7] = { Vector( -25.25, 8.63, 4.07 ), Angle( 0, 0, 0 ), "avatar_front" },
	[8] = { Vector( 25.25, 8.63, 4.07 ), Angle( 0, 0, 0 ), "avatar_front" },

	[9] = { Vector( -31.48, 5.96, 4.07 ), Angle( 0, 45, 0 ), "avatar_front" },
	[10] = { Vector( 31.48, 5.96, 4.07 ), Angle( 0, -45, 0 ), "avatar_front" },

	[11] = { Vector( -34.01, -0.04, 4.07 ), Angle( 0, 90, 0 ), "avatar_front" },
	[12] = { Vector( 34.01, -0.04, 4.07 ), Angle( 0, -90, 0 ), "avatar_front" },

	[13] = { Vector( -31.48, -5.96, 4.07 ), Angle( 0, -45, 0 ), "avatar_rear" },
	[14] = { Vector( 31.48, -5.96, 4.07 ), Angle( 0, 45, 0 ), "avatar_rear" },

	[15] = { Vector( -25.25, -8.63, 4.07 ), Angle( 0, 0, 0 ), "avatar_rear" },
	[16] = { Vector( 25.25, -8.63, 4.07 ), Angle( 0, 0, 0 ), "avatar_rear" },

	[17] = { Vector( -17.92, -8.63, 4.07 ), Angle( 0, 0, 0 ), "avatar_rear" },
	[18] = { Vector( 17.92, -8.63, 4.07 ), Angle( 0, 0, 0 ), "avatar_rear" },

	[19] = { Vector( -10.76, -8.63, 4.07 ), Angle( 0, 0, 0 ), "avatar_rear" },
	[20] = { Vector( 10.76, -8.63, 4.07 ), Angle( 0, 0, 0 ), "avatar_rear" },

	[21] = { Vector( -3.58, -8.63, 4.07 ), Angle( 0, 0, 0 ), "avatar_rear" },
	[22] = { Vector( 3.58, -8.63, 4.07 ), Angle( 0, 0, 0 ), "avatar_rear" },

}

COMPONENT.Sections = {
	["avatar_full"] = {
		[1] = {
			{ 1, R }, { 2, B }, { 3, R }, { 4, B }, { 5, R }, { 6, B }, { 7, R }, { 8, B }, { 9, R }, { 10, B }, { 11, R }, { 12, B }, { 13, R }, { 14, B }, { 15, R }, { 16, B }, { 17, R }, { 18, B }, { 19, R }, { 20, B }, { 21, R }, { 22, B }
		},
		[2] = {
			{ 1, R }, { 3, R }, { 5, R }, { 7, R }, { 21, R }, { 19, R }, { 17, R }, { 15, R }
		},
		[3] = {
			{ 2, B }, { 4, B }, { 6, B }, { 8, B }, { 22, B }, { 20, B }, { 18, B }, { 16, B }
		},
		[4] = {
			{ 7, R }, { 9, R }, { 11, W }, { 13, R }, { 15, R}, { 8, B }, { 10, B }, { 12, W }, { 14, B }, { 16, B }
		},
		[5] = {
			{ 15, A }
		},
		[6] = {
			{ 16, A }
		},
		[7] = {
			{ 17, A }
		},
		[8] = {
			{ 18, A }
		},
		[9] = {
			{ 19, A }
		},
		[10] = {
			{ 20, A }
		},
		[11] = {
			{ 21, A }
		},
		[12] = {
			{ 22, A }
		},
	},
	["avatar_roule"] = {
		[1] = {
			{ 1, B }, { 2, R }, { 21, B }, { 22, R }
		},
		[2] = {
			{ 3, B }, { 4, R }, { 19, B }, { 20, R }
		},
		[3] = {
			{ 5, B }, { 6, R }, { 17, B }, { 18, R }
		},
		[4] = {
			{ 7, B }, { 8, R }, { 15, B }, { 16, R }
		},
		[5] = {
			{ 9, B }, { 10, R }, { 13, B }, { 14, R }
		},
		[6] = {
			{ 11, W }, { 12, W }
		},
		[7] = {
			{ 21, A }, { 22, A }
		},
		[8] = {
			{ 19, A }, { 20, A }
		},
		[9] = {
			{ 17, A }, { 18, A }
		},
		[10] = {
			{ 15, A }, { 16, A }
		},
		[11] = {
			{ 13, A }, { 14, A }
		}
	},
	["avatar_flash"] = {
		[1] = {
			{ 9, W }, { 10, W }, { 13, W }, { 14, W }
		}
	},
	["avatar_flashe"] = {
		[1] = {
			{ 9, W }, { 10, W }, { 13, A }, { 14, A }
		},
		[2] =  {
			{ 5, W }, { 6, W }, { 19, A }, { 20, A }
		}
	},
	["avatar_pullover"] = {
		[1] = {
			{ 2, B }, { 4, B }, { 6, B }, { 8, B }
		},
		[2] = {
			{ 1, R }, { 3, R }, { 5, R }, { 7, R }
		}
	},
	["avatar_watch"] = {
		[1] = {
			{ 15, A }, { 16, A }
		},
		[2] = {
			{ 17, A }, { 18, A }
		},
		[3] = {
			{ 19, A }, { 20, A }
		},
		[4] = {
			{ 21, A }, { 22, A }
		}
	},
	["avatar_code"] = {
		[1] = {
			{ 1, R }, { 3, R }, { 7, R }, { 9, R }, { 11, R }, { 13, R }, { 15, R }, { 17, R }, { 21, R }
		},
		[2] = {
			{ 2, B }, { 4, B }, { 8, B }, { 10, B }, { 12, B }, { 14, B }, { 16, B }, { 18, B }, { 22, B }
		}
	},
	["avatar_warning"] = {
		[1] = {
			{ 15, A }, { 17, A }, { 18, A }, { 16, A }
		},
		[2] = {
			{ 19, A }, { 21, A }, { 22, A }, { 20, A }
		}
	}
}

COMPONENT.Patterns = {
	["avatar_full"] = {
		["full"] = { 1 },
		["code1"] = { 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3 },
		["code2"] = { 2, 2, 2, 3, 3, 3 },
		["alert"] = { 2, 3 },
		["cruise"] = { 4 },
		["left"] = { 6, 6, 8, 8, 10, 10, 12, 12, 11, 11, 9, 9, 7, 7, 5, 5 },
		["right"] = { 5, 5, 7, 7, 9, 9, 11, 11, 12, 12, 10, 10, 8, 8, 6, 6 },
	},
	["avatar_flash"] = {
		["flashcote"] = { 1, 1, 1, 1, 1, 1, 0, 0, 0 },
		["flashcote2"] = { 1, 1, 0, 0, 0, 0 },
	},
	["avatar_flashe"] = {
		["flashe"] = { 1, 1, 1, 1, 0, 0, 0, 0 },
		["flashe3"] = { 2, 0, 0, 2, 2, 0, 0 },
	},
	["avatar_pullover"] = {
		["pullover"] = { 1, 1, 1, 0, 0, 0, 2, 2, 2, 0, 0, 0 },
	},
	["avatar_watch"] = {
		["watch"] = { 1, 1, 2, 2, 3, 3, 4, 4 },
	},
	["avatar_roule"] = {
		["roule"] = { 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6 },
		["diverse"] = { 7, 7, 8, 8, 9, 9, 10, 10, 11, 11 },
	},
	["avatar_code"] = {
		["code3"] = { 1, 1, 2, 2 },
	},
	["avatar_warning"] = {
		["warning"] = { 1, 1, 2, 2 },
		["off"] = {  }
	}
}

COMPONENT.TrafficDisconnect = { 
	["avatar_full"] = {
		15, 17, 19, 21, 22, 20, 18, 16
	},
	["avatar_roule"] = {
		15, 16, 17, 18, 19, 20, 21, 22, 13, 14
	},
	["avatar_warning"] = {
		15, 16, 17, 18, 19, 20, 21, 22, 13, 14
	}
}

COMPONENT.Modes = {
	Primary = {
			F1 = {
				["avatar_full"] = "full",
				["avatar_warning"] = "off"
			},
			M1 = {
				["avatar_full"] = "code1",
				["avatar_flash"] = "flashcote",
			},
			P1 = {
				["avatar_pullover"] = "pullover",
				["avatar_watch"] = "watch",
				["avatar_flashe"] = "flashe",
			},
			M2 = {
				["avatar_roule"] = "roule",
				["avatar_flash"] = "flashcote2",
			},
			M3 = {
				["avatar_code"] = "code3",
				["avatar_flashe"] = "flashe3",
			},
			ALERT = {
				["avatar_full"] = "alert"
			}
		},
	Auxiliary = {
			C = {
				["avatar_full"] = "cruise",
			},
			W2 = {
				["avatar_warning"] = "warning",
			},
			L = {
				["avatar_full"] = "left",
			},
			R = {
				["avatar_full"] = "right",
			},
			D = {
				["avatar_roule"] = "diverse",
			}
		},
	Illumination = {
		L = {
			
		},
		R = {
			
		},
		F = {
			
		},
		T = {
			
		}
	}
}

EMVU:AddAutoComponent( COMPONENT, name )
