-- oink.industries
-- lua source: lua/autorun/photon/library/auto/tanmo_solex.lua
AddCSLuaFile()

local W = "WHITE"

local name = "Code 3 Solex Tanmo"

local COMPONENT = {}

COMPONENT.Model = "models/tdmcars/emergency/equipment/code3_solex.mdl"
COMPONENT.NotLegacy = true
COMPONENT.Skin = 0
COMPONENT.Category = "Lightbar"
COMPONENT.Bodygroups = {}
COMPONENT.DefaultColors = {
	[1] = "RED",
	[2] = "BLUE",
	[3] = "AMBER",
	[4] = "AMBER"
}

COMPONENT.Meta = {
	solex_main = {
		AngleOffset = -90,
		W = 8,
		H = 3.25,
		Sprite = "sprites/emv/solex_main",
		WMult = 1.25,
		Scale = 2.5,
		EmitArray = {
			Vector( 1.25, 0, 0 ),
			Vector( -1.25, 0, 0 )
		}
	},
	solex_takedown = {
		AngleOffset = -90,
		W = 3.1,
		H = 3.1,
		Sprite = "sprites/emv/legacy_illum",
		WMult = .9,
		Scale = .5,
		EmitArray = {
			Vector( 0, 0, 0 ),
			Vector( .95, 0, 0 ),
			Vector( -.95, 0, 0 ),
		}
	},
	solex_rear = {
		AngleOffset = 90,
		W = 6,
		H = 5.6,
		Sprite = "sprites/emv/solex_main",
		WMult = 1.25,
		Scale = 1,
		EmitArray = {
			Vector( 1.25, 0, 0 ),
			Vector( -1.25, 0, 0 )
		}
	}
}

COMPONENT.Positions = {

	[1] = { Vector( -3.66, 7, 2.52 ), Angle( 0, 0, 0 ), "solex_main", 1 },
	[2] = { Vector( 3.66, 7, 2.52 ), Angle( 0, 0, 0 ), "solex_main", 2 },

	[3] = { Vector( -12.72, 7, 2.52 ), Angle( 0, 0, 0 ), "solex_main", 3 },
	[4] = { Vector( 12.72, 7, 2.52 ), Angle( 0, 0, 0 ), "solex_main", 4 },

	[5] = { Vector( -19.12, 6.09, 2.52 ), Angle( 0, 0, 0 ), "solex_main", 5 },
	[6] = { Vector( 19.12, 6.09, 2.52 ), Angle( 0, 0, 0 ), "solex_main", 6 },

	[7] = { Vector( -25.09, 4.06, 2.52 ), Angle( 0, 42.8, 0 ), "solex_main", 7 },
	[8] = { Vector( 25.09, 4.06, 2.52 ), Angle( 0, -42.8, 0 ), "solex_main", 8 },

	[9] = { Vector( -25.09, -4.06, 2.52 ), Angle( 0, -42.8, 0 ), "solex_rear", 3 },
	[10] = { Vector( 25.09, -4.06, 2.52 ), Angle( 0, 42.8, 0 ), "solex_rear", 4 },

	[11] = { Vector( -19.12, -6.09, 2.52 ), Angle( 0, 0, 0 ), "solex_rear" },
	[12] = { Vector( 19.12, -6.09, 2.52 ), Angle( 0, 0, 0 ), "solex_rear" },

	[13] = { Vector( -12.72, -7, 2.52 ), Angle( 0, 0, 0 ), "solex_rear" },
	[14] = { Vector( 12.72, -7, 2.52 ), Angle( 0, 0, 0 ), "solex_rear" },

	[15] = { Vector( -3.66, -7, 2.52 ), Angle( 0, 0, 0 ), "solex_rear" },
	[16] = { Vector( 3.66, -7, 2.52 ), Angle( 0, 0, 0 ), "solex_rear" },

	[17] = { Vector( -3.66, -7, 4.05 ), Angle( 0, 0, 0 ), "solex_rear" },
	[18] = { Vector( 3.66, -7, 4.05 ), Angle( 0, 0, 0 ), "solex_rear" },

	[19] = { Vector( -1.86, 7.36, 4.12 ), Angle( 0, 0, 0 ), "solex_takedown" },
	[20] = { Vector( 1.86, 7.36, 4.12 ), Angle( 0, 0, 0 ), "solex_takedown" },

	[21] = { Vector( -5.26, 7.36, 4.12 ), Angle( 0, 0, 0 ), "solex_takedown" },
	[22] = { Vector( 5.26, 7.36, 4.12 ), Angle( 0, 0, 0 ), "solex_takedown" },

	[23] = { Vector( -27.32, 0, 2.6 ), Angle( 0, 90, 0 ), "solex_takedown" },
	[24] = { Vector( 27.32, 0, 2.6 ), Angle( 0, -90, 0 ), "solex_takedown" },

}

COMPONENT.Sections = {
	["solex_full"] = {
		[1] = {
			{ 1, "BLUE" }, { 3, "BLUE" }, { 5, "BLUE" }, { 7, "BLUE" }, { 23, "BLUE" }, { 9, "BLUE" }, { 11, "BLUE" }, { 13, "BLUE" }, { 15, "BLUE" }, { 17, "BLUE" }, { 19, "BLUE" }, { 21, "BLUE" }, { 2, "RED" }, { 4, "RED" }, { 6, "RED" }, { 8, "RED" }, { 24, "RED" }, { 10, "RED" }, { 12, "RED" }, { 14, "RED" }, { 16, "RED" }, { 18, "RED" }, { 20, "RED" }, { 22, "RED" }
		}
	},
	["solex_first"] = {
		[1] = {
			{ 1, "BLUE" }, { 3, "BLUE" }, { 5, "BLUE" }, { 7, "BLUE" }, { 23, "BLUE" }, { 9, "BLUE" }, { 11, "BLUE" }, { 13, "BLUE" }, { 15, "BLUE" }, { 18, "AMBER" }
		},
		[2] = {
			{ 2, "RED" }, { 4, "RED" }, { 6, "RED" }, { 8, "RED" }, { 24, "RED" }, { 10, "RED" }, { 12, "RED" }, { 14, "RED" }, { 16, "RED" }, { 17, "AMBER" }
		}
	},
	["solex_flashrear"] = {
		[1] = {
			{ 18, "AMBER" }, { 17, "AMBER" }
		}
	},
	["solex_panic"] = {
		[1] = {
			{ 21, "RED" }
		},
		[2] = {
			{ 22, "RED" }
		}
	},
	["solex_panicrear"] = {
		[1] = {
			{ 18, "RED" }
		},
		[2] = {
			{ 17, "RED" }
		}
	},
	["solex_cruise"] = {
		[1] = {
			{ 8, "RED" }, { 10, "RED" }, { 7, "BLUE" }, { 9, "BLUE" }, { 24, "WHITE" }, { 23, "WHITE" }, { 22, "RED" }, { 21, "BLUE" }
		}
	},
	["solex_firstbis"] = {
		[1] = {
			{ 1, "BLUE" }, { 3, "BLUE" }, { 5, "BLUE" }, { 7, "BLUE" }, { 23, "BLUE" }, { 9, "BLUE" }, { 11, "BLUE" }, { 13, "BLUE" }, { 15, "BLUE" }, { 18, "AMBER" }, { 22, "WHITE" }, { 20, "WHITE" }
		},
		[2] = {
			{ 2, "RED" }, { 4, "RED" }, { 6, "RED" }, { 8, "RED" }, { 24, "RED" }, { 10, "RED" }, { 12, "RED" }, { 14, "RED" }, { 16, "RED" }, { 17, "AMBER" }, { 19, "WHITE" }, { 21, "WHITE" }
		}
	},
	["solex_firsttris"] = {
		[1] = {
			{ 1, "BLUE" }, { 3, "BLUE" }, { 5, "BLUE" }, { 7, "BLUE" }, { 23, "BLUE" }, { 9, "BLUE" }, { 11, "BLUE" }, { 13, "BLUE" }, { 15, "BLUE" }, { 18, "AMBER" }, { 22, "WHITE" }, { 20, "WHITE" }
		},
		[2] = {
			{ 2, "RED" }, { 4, "RED" }, { 6, "RED" }, { 8, "RED" }, { 24, "RED" }, { 10, "RED" }, { 12, "RED" }, { 14, "RED" }, { 16, "RED" }, { 17, "AMBER" }, { 19, "WHITE" }, { 21, "WHITE" }
		}
	},
	["solex_trafic"] = {
		[1] = {
			{ 11, "AMBER" }
		},
		[2] = {
			{ 12, "AMBER" }
		},
		[3] = {
			{ 13, "AMBER" }
		},
		[4] = {
			{ 14, "AMBER" }
		},
		[5] = {
			{ 15, "AMBER" }
		},
		[6] = {
			{ 16, "AMBER" }
		},
		[7] = {
			{ 15, "AMBER" }, { 16, "AMBER" }
		},
		[8] = {
			{ 13, "AMBER" }, { 14, "AMBER" }
		},
		[9] = {
			{ 12, "AMBER" }, { 11, "AMBER" }
		},
		[10] = {
			{ 11, "AMBER" }, { 12, "AMBER" }, { 13, "AMBER" }, { 14, "AMBER" }, { 15, "AMBER" }, { 16, "AMBER" }
		}
	},
	["solex_pullover"] = {
		[1] = {
			{ 1, "BLUE" }, { 3, "BLUE" }, { 5, "BLUE" }, { 7, "BLUE" }, { 23, "BLUE" }, { 2, "RED" }, { 4, "RED" }, { 6, "RED" }, { 8, "RED" }, { 24, "RED" }
		},
		[2] = {
			{ 11, "AMBER" }, { 12, "AMBER" }
		},
		[3] = {
			{ 13, "AMBER" }, { 14, "AMBER" }
		},
		[4] = {
			{ 15, "AMBER" }, { 16, "AMBER" }
		},
		[5] = {
			{ 11, "AMBER" }, { 12, "AMBER" }, { 13, "AMBER" }, { 14, "AMBER" }, { 15, "AMBER" }, { 16, "AMBER" }
		}
	},
	["solex_test"] = {
		[1] = {
			{ 1, "BLUE" }, { 3, "BLUE" }, { 5, "BLUE" }, { 7, "BLUE" }, { 23, "BLUE" }, { 2, "RED" }, { 4, "RED" }, { 6, "RED" }, { 8, "RED" }, { 24, "RED" }
		}
	}
}

COMPONENT.Patterns = {
	["solex_full"] = {
		["full"] = { 1 }
	},
	["solex_first"] = {
		["code1"] = { 1, 1, 1, 0, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 0, 0 },
		["code2"] = { 1, 1, 0, 0, 1, 1, 0, 0, 2, 2, 0, 0, 2, 2, 0, 0 },
	},
	["solex_flashrear"] = {
		["rearflash"] = { 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0 }
	},
	["solex_panic"] = {
		["off"] = { },
		["panic"] = { 1, 2 }
	},
	["solex_panicrear"] = {
		["off1"] = { },
		["panic1"] = { 1, 2 }
	},
	["solex_cruise"] = {
		["off2"] = { },
		["cruise"] = { 1 }
	},
	["solex_firstbis"] = {
		["code2"] = { 1, 1, 0, 0, 1, 1, 0, 0, 2, 2, 0, 0, 2, 2, 0, 0 }
	},
	["solex_firsttris"] = {
		["code3"] = { 1, 0, 1, 0, 2, 0 }
	},
	["solex_trafic"] = {
		["off3"] = { },
		["left"] = { 1, 1, 1, 1, 3, 3, 3, 3, 5, 5, 5, 5, 6, 6, 6, 6, 4, 4, 4, 4, 2, 2, 2, 2 },
		["right"] = { 2, 2, 2, 2, 4, 4, 4, 4, 6, 6, 6, 6, 5, 5, 5, 5, 3, 3, 3, 3, 1, 1, 1, 1 },
		["diverse"] = { 7, 7, 7, 7, 8, 8, 8, 8, 9, 9, 9, 9 },
		["flashing"] = { 10, 10, 0, 0 },
	},
	["solex_pullover"] = {
		["front"] = { 1, 1, 0, 0, 1, 1 },
		["back"] = { 2, 2, 2, 4, 4, 4, 3, 3, 3, 5, 5, 5, 0, 0, 0, 5, 5, 5, 0, 0, 0, 5, 5, 5, 0, 0, 0, 5, 5, 5 },
	},
	["solex_test"] = {
		["test"] = { 1, 1, 1, 0, 0, 1, 1, 1, 0, 0, 0 },
	}
}

COMPONENT.TrafficDisconnect = {
	["solex_panic"] = {
		22, 20, 19, 21, 18, 17
	},
	["solex_cruise"] = {
		24, 23, 22, 21, 10, 8, 9, 7
	},
	["solex_trafic"] = {
		11, 12, 13, 14, 15, 16
	}
}

COMPONENT.Modes = {
	Primary = {
			F1 = {
				["solex_panic"] = "off",
				["solex_panicrear"] = "off1",
				["solex_cruise"] = "off2",
				["solex_trafic"] = "off3",
				["solex_full"] = "full",
			},
			M1 = {
				["solex_panic"] = "off",
				["solex_panicrear"] = "off1",
				["solex_cruise"] = "off2",
				["solex_trafic"] = "off3",
				["solex_first"] = "code1",
			},
			M2 = {
				["solex_panic"] = "off",
				["solex_panicrear"] = "off1",
				["solex_cruise"] = "off2",
				["solex_trafic"] = "off3",
				["solex_firstbis"] = "code2",
			},
			M3 = {
				["solex_panic"] = "off",
				["solex_panicrear"] = "off1",
				["solex_cruise"] = "off2",
				["solex_trafic"] = "off3",
				["solex_firsttris"] = "code3",
			},
			M4 = {
				["solex_panic"] = "off",
				["solex_panicrear"] = "off1",
				["solex_cruise"] = "off2",
				["solex_pullover"] = "back",
				["solex_test"] = "test",
			}
	},
	Auxiliary = {
			C = {
				["solex_cruise"] = "cruise",
			},
			P = {
				["solex_panic"] = "panic",
				["solex_panicrear"] = "panic1",
			},
			L = {
				["solex_trafic"] = "right",
			},
			R = {
				["solex_trafic"] = "left",
			},
			D = {
				["solex_trafic"] = "diverse",
			},
			F = {
				["solex_trafic"] = "flashing",
			}
	},
	Illumination = {
		R = {
			{ 24, W }
		},
		L = {
			{ 23, W }
		},
		F = {},
		T = {}
	}
}

EMVU:AddAutoComponent( COMPONENT, name )
