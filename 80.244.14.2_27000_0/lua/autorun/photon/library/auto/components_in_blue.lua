-- oink.industries
-- lua source: lua/autorun/photon/library/auto/components_in_blue.lua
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


local name = "Whelen Ion Split Blue"
local COMPONENT = {}

COMPONENT.Model = "models/schmal/whelen_ion.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {}
COMPONENT.NotLegacy = true
COMPONENT.ColorInput = 1
COMPONENT.UsePhases = true
COMPONENT.Category = "Exterior"
COMPONENT.DefaultColors = {
	[1] = "BLUE",
	[2] = "BLUE"
}

COMPONENT.Meta = {
	auto_ion_left = {
		AngleOffset = 0,
		W = 6.9,
		H = 6.9,
		WMult = 1,
		Sprite = "sprites/emv/whelen_ion_left",
		Scale = 1,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = 90
	},
	auto_ion_right = {
		AngleOffset = 0,
		W = 6.9,
		H = 6.9,
		WMult = 1,
		Sprite = "sprites/emv/whelen_ion_right",
		Scale = 1,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = 90
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 1.46, 0.5, 0 ), Angle( 0, 0, 0 ), "auto_ion_left" },
	[2] = { Vector( -1.46, 0.5, 0 ), Angle( 0, 0, 0 ), "auto_ion_right" },

}

COMPONENT.Sections = {
	["auto_ion"] = {
		[1] = { { 1, "_1" }, { 2, "_2" } },
		[2] = { { 1, "_1" } },
		[3] = { { 2, "_2" } }
	},
}

COMPONENT.Patterns = {
	["auto_ion"] = {
		["code1"] = { 2, 0, 2, 0, 2, 2, 2, 0, 3, 0, 3, 0, 3, 3, 3, 0 },
		["code2"] = { 
			0, 
			3, 0, 3, 0,
			2, 0, 2, 0,
			3, 0, 3, 0,
			2, 0, 2, 0,
			3, 0, 3, 0,
			2, 0, 2, 0,
			3, 3, 3, 0, 2, 2, 2,
			3, 3, 3, 0, 2, 2, 2,
			3, 3, 3, 0, 2, 2, 2,
			3, 3, 0, 2, 2,
			3, 3, 0, 2, 2,
			3, 3, 0, 2, 2,
			3, 2, 3, 2, 3, 2, 3, 2, 3, 2, 3, 2, 3, 2, 3, 2, 
		}
	}
}

COMPONENT.Modes = {
	Primary = {
		M1 = { ["auto_ion"] = "code1", },
		M2 = { ["auto_ion"] = "code2", },
		M3 = { ["auto_ion"] = "code2", }
	},
	Auxiliary = {},
	Illumination = {}
}

EMVU:AddAutoComponent( COMPONENT, name )


name = "Whelen Ion Blue"
COMPONENT = {}

COMPONENT.Model = "models/schmal/whelen_ion.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {}
COMPONENT.NotLegacy = true
COMPONENT.ColorInput = 1
COMPONENT.UsePhases = true
COMPONENT.Category = "Exterior"
COMPONENT.DefaultColors = {
	[1] = "BLUE"
}

COMPONENT.Meta = {
	auto_ion_left = {
		AngleOffset = 0,
		W = 6.9,
		H = 6.9,
		WMult = 1.5,
		Sprite = "sprites/emv/whelen_ion_left",
		Scale = .66,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = 90
	},
	auto_ion_right = {
		AngleOffset = 0,
		W = 6.9,
		H = 6.9,
		WMult = 1.5,
		Sprite = "sprites/emv/whelen_ion_right",
		Scale = .66,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = 90
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 1.46, 0.5, 0 ), Angle( 0, 0, 0 ), "auto_ion_left" },
	[2] = { Vector( -1.46, 0.5, 0 ), Angle( 0, 0, 0 ), "auto_ion_right" },

}

COMPONENT.Sections = {
	["auto_ion"] = {
		[1] = { { 1, "_1", .88 }, { 2, "_1", .88 },  }
	},
}

COMPONENT.Patterns = {
	["auto_ion"] = {
		["code1CA"] = { 1 },
		["code2CA"] = { 1 },
		["code3CA"] = { 1 },
		["code1"] = { 1, 1, 1, 0, },
		["code1A"] = { 1, 1, 1, 0, 0, 0, 0, 0, },
		["code1B"] = { 0, 0, 0, 0, 1, 1, 1, 0 },
		["code1CHPA"] = { 1 },
		["code1CHPB"] = { 1 },
		["code1NYPDA"] = { 1, 1, 1, 1, 0, 0, 0, 0 },
		["code2NYPDA"] = { 1, 1, 1, 1, 0, 0, 0, 0 },
		["code3NYPDA"] = { 1, 1, 1, 1, 0, 0, 0, 0 },
		["code1NYPDB"] = { 0, 0, 0, 0, 1, 1, 1, 1 },
		["code2NYPDB"] = { 0, 0, 0, 0, 1, 1, 1, 1 },
		["code3NYPDB"] = { 0, 0, 0, 0, 1, 1, 1, 1 },
		["code2"] = { 1, 0, 1, 1, 1, 0, 0, 0 },
		["code2A"] = { 1, 0, 1, 1, 1, 0, 0, 0, 0, 0 },
		["code2B"] = { 0, 0, 0, 0, 0, 1, 0, 1, 1, 1, },
		["code2CHPA"] = { 1, 1, 1, 1, 1, 0, 0, 0, 0, 0 },
		["code3CHPA"] = { 1, 1, 1, 1, 1, 0, 0, 0, 0, 0 },
		["code2CHPB"] = { 0, 0, 0, 0, 0, 1, 1, 1, 1, 1 },
		["code3CHPB"] = { 0, 0, 0, 0, 0, 1, 1, 1, 1, 1 },
		["code3"] = { 1, 0 },
		["code3A"] = { 1, 0, 1, 0, 0, 0 },
		["code3B"] = { 0, 0, 0, 1, 0, 1 },
		["alert"] = { 1, 0 },
		["alertA"] = { 0, 1 },
		["alertB"] = { 1, 0 },
		["alertCHPA"] = { 0, 1 },
		["alertCHPB"] = { 1, 0 },
		["alertNYPDA"] = { 1, 0 },
		["alertNYPDB"] = { 0, 1 },
		["alertCA"] = { 1 },
		["all"] = { 1 },
		["allA"] = { 1 },
		["allB"] = { 1 },
	}
}

COMPONENT.Modes = {
	Primary = {
		M1 = { ["auto_ion"] = "code1", },
		M2 = { ["auto_ion"] = "code2", },
		M3 = { ["auto_ion"] = "code3", },
		ALERT = { ["auto_ion"] = "alert", },
	},
	Auxiliary = {},
	Illumination = {}
}

EMVU:AddAutoComponent( COMPONENT, name )


name = "TDMP Lightbar LED Blue"
COMPONENT = {}

COMPONENT.Model = "models/tdmcars/emergency/equipment/lightbar_low_led.mdl"
COMPONENT.Required = "489864412"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {}
COMPONENT.NotLegacy = true
COMPONENT.Category = "Lightbar"
COMPONENT.DefaultColors = {
	[1] = "BLUE",
	[2] = "BLUE"
}

COMPONENT.Meta = {
	low_led_mains = {
		AngleOffset = 90,
		W = 7.35,
		H = 2,
		Sprite = "vcmod/lights/3d_4led",
		Scale = 1,
		WMult = 3,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = -90
	},
	low_led_mains_outer = {
		AngleOffset = 90,
		W = 7.8,
		H = 2,
		Sprite = "vcmod/lights/3d_4led",
		Scale = 1,
		WMult = 3,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = -90
	}
}

COMPONENT.Positions = {
	[1] = { Vector( 8.53, 3.593, 4.055 ), Angle( 0, 90, 0 ), "low_led_mains" },
	[2] = { Vector( 8.53, -3.593, 4.055 ), Angle( 0, 90, 0 ), "low_led_mains" },
	[3] = { Vector( 8.53, 10.763, 4.055 ), Angle( 0, 90, 0 ), "low_led_mains" },
	[4] = { Vector( 8.53, -10.763, 4.055 ), Angle( 0, 90, 0 ), "low_led_mains" },
	[5] = { Vector( 8.53, 17.96, 4.055 ), Angle( 0, 90, 0 ), "low_led_mains" },
	[6] = { Vector( 8.53, -17.96, 4.055 ), Angle( 0, 90, 0 ), "low_led_mains" },
	[7] = { Vector( 8.53, 25.289, 4.055 ), Angle( 0, 90, 0 ), "low_led_mains_outer" },
	[8] = { Vector( 8.53, -25.289, 4.055 ), Angle( 0, 90, 0 ), "low_led_mains_outer" },
	
	[9] = { Vector( 5.99, 31.49, 4.055 ), Angle( 0, 135, 0 ), "low_led_mains" },
	[10] = { Vector( 5.99, -31.49, 4.055 ), Angle( 0, 45, 0 ), "low_led_mains" },
	[11] = { Vector( 0, 34.057, 4.055 ), Angle( 0, 180, 0 ), "low_led_mains" },
	[12] = { Vector( 0, -34.057, 4.055 ), Angle( 0, 0, 0 ), "low_led_mains" },
	[13] = { Vector( -5.99, 31.49, 4.055 ), Angle( 0, -135, 0 ), "low_led_mains" },
	[14] = { Vector( -5.99, -31.49, 4.055 ), Angle( 0, -45, 0 ), "low_led_mains" },
	
	[15] = { Vector( -8.53, 3.593, 4.055 ), Angle( 0, -90, 0 ), "low_led_mains" },
	[16] = { Vector( -8.53, -3.593, 4.055 ), Angle( 0, -90, 0 ), "low_led_mains" },
	[17] = { Vector( -8.53, 10.763, 4.055 ), Angle( 0, -90, 0 ), "low_led_mains" },
	[18] = { Vector( -8.53, -10.763, 4.055 ), Angle( 0, -90, 0 ), "low_led_mains" },
	[19] = { Vector( -8.53, 17.96, 4.055 ), Angle( 0, -90, 0 ), "low_led_mains" },
	[20] = { Vector( -8.53, -17.96, 4.055 ), Angle( 0, -90, 0 ), "low_led_mains" },
	[21] = { Vector( -8.53, 25.289, 4.055 ), Angle( 0, -90, 0 ), "low_led_mains_outer" },
	[22] = { Vector( -8.53, -25.289, 4.055 ), Angle( 0, -90, 0 ), "low_led_mains_outer" },
}

COMPONENT.Sections = {

	["low_led_all"] = {
		[1] = {
			{ 1, "_2" }, { 3, "_2" }, { 5, "_2" }, { 7, "_2" }, { 9, "_1" }, { 11, CW }, { 13, "_1" }, { 15, "_2" }, { 17, "_2" }, { 19, "_2" }, { 21, "_2" }, 
		},
		[2] = {
			{ 2, "_1" }, { 4, "_1" }, { 6, "_1" }, { 8, "_1" }, { 10, "_2" }, { 12, CW }, { 14, "_2" }, { 16, "_1" }, { 18, "_1" }, { 20, "_1" }, { 22, "_1" }, 
		},
		[3] = {
			{ 5, "_2" }, { 6, "_1" }, { 7, "_2" }, { 8, "_1" }, { 19, "_2" }, { 20, "_1" }, { 21, "_2" }, { 22, "_1" },
		},
		[4] = {
			{ 1, "_2" }, { 2, "_1" }, { 3, "_2" }, { 4, "_1" },  { 10, "_2" },  { 9, "_1" }, { 13, "_1" }, { 14, "_2" }, { 15, "_2" }, { 16, "_1" }, { 17, "_2" }, { 18, "_1" },
		},
	},
	["seizure_1"] = {
		[1] = {
			{ 1, "_2" }, { 20, "_1" }, { 13, "_1" }, 
		},
		[2] = {
			{ 1, "_1" }, { 20, "_2" }, { 13, "_2" }, 
		},
	},
	["seizure_2"] = {
		[1] = {
			{ 4, "_1" }, { 16, "_1" }, { 7, "_2" }, 
		},
		[2] = {
			{ 4, "_2" }, { 16, "_2" }, { 7, "_1" }, 
		},
	},
	["seizure_3"] = {
		[1] = {
			{ 21, "_1" }, { 6, "_1" }, { 15, "_2" }, { 3, "_2" }, { 2, "_1" }, 
		},
		[2] = {
			{ 21, "_2" }, { 6, "_2" }, { 15, "_1" }, { 3, "_1" }, { 2, "_2" }, 
		},
	},
	["seizure_4"] = {
		[1] = {
			{ 9, "_1" }, { 10, "_2" }, { 18, "_1" }, { 19, "_2" }, 
		},
		[2] = {
			{ 9, "_2" }, { 10, "_1" }, { 18, "_2" }, { 19, "_1" }, 
		},
	},
	["seizure_5"] = {
		[1] = {
			{ 17, "_2" }, { 14, "_2" }, { 8, "_1" }, { 22, "_2" }, { 5, "_2" }, 
		},
		[2] = {
			{ 17, "_1" }, { 14, "_1" }, { 8, "_2" }, { 22, "_1" }, { 5, "_1" }, 
		},
	},
}

COMPONENT.Patterns = {
	["low_led_all"] = {
		["all_on"] = 
			{ 
				1,1,1,1,2,2,2,2,
				1,1,1,1,2,2,2,2,
				1,1,1,1,2,2,2,2,
				1,1,1,1,2,2,2,2,
				1,1,1,1,2,2,2,2,
				1,1,1,1,2,2,2,2,
				3,3,3,3,4,4,4,4,
				3,3,3,3,4,4,4,4,
				3,3,3,3,4,4,4,4,
				3,3,3,3,4,4,4,4,
				3,3,3,3,4,4,4,4,
				3,3,3,3,4,4,4,4,
				3,3,3,3,4,4,4,4,
				3,3,3,3,4,4,4,4,
			},
	},
	["seizure_1"] = {
		["flash"] = 
			{ 
				1,0,1,0,1,1,1,1,0,0,
				2,0,2,0,2,2,2,2,0,0,
			},
	},
	["seizure_2"] = {
		["flash"] = 
			{ 
				0,2,0,2,0,2,2,2,2,0,0,
				1,0,1,0,1,1,1,1,0,0,
			},
	},
	["seizure_3"] = {
		["flash"] = 
			{ 
				1,0,1,0,1,1,1,1,0,0,0,
				2,0,2,0,2,2,2,2,0,0,0,
			},
	},
	["seizure_3"] = {
		["flash"] = 
			{ 
				0,0,1,0,1,0,1,1,1,1,0,0,0,
				2,0,2,0,2,2,2,2,0,0,
			},
	},
	["seizure_4"] = {
		["flash"] = 
			{ 
				0,1,0,1,0,1,1,1,1,0,0,0,
				2,0,2,0,2,2,2,2,0,0,0,
			},
	},
	["seizure_5"] = {
		["flash"] = 
			{ 
				0,1,0,1,0,1,1,1,1,1,0,0,0,
				2,0,2,0,2,2,2,2,2,0,0,0,0,0,0
			},
	},
}

COMPONENT.TrafficDisconnect = { 

}

COMPONENT.Modes = {
	Primary = {
		M1 = {
			["low_led_all"] = "all_on",
		},
		M2 = {
			["low_led_all"] = "all_on",
		},
		M3 = {
			["seizure_1"] = "flash",
			["seizure_2"] = "flash",
			["seizure_3"] = "flash",
			["seizure_4"] = "flash",
			["seizure_5"] = "flash",
		}
	},
	Auxiliary = {
			L = {
			},
			R = {
			},
			D = {
			}
	},
	Illumination = {
		L = {
			{ 12, CW }
		},
		R = {
			{ 11, CW }
		},
		F = {
			{ 11, CW }, { 12, CW }
		}
	}
}

EMVU:AddAutoComponent( COMPONENT, name )


name = "Federal Signal Viper Blue"
COMPONENT = {}

COMPONENT.Model = "models/tdmcars/emergency/equipment/fedsig_viper.mdl"
COMPONENT.Required = "489864412"
COMPONENT.Skin = 0
COMPONENT.Category = "Interior"
COMPONENT.Bodygroups = {}
COMPONENT.NotLegacy = true
COMPONENT.ForwardTranslation = true
COMPONENT.UsePhases = true
COMPONENT.DefaultColors = {
	[1] = "BLUE",
	[2] = "BLUE",
}

COMPONENT.Meta = {
	auto_viper = {
		AngleOffset = 0,
		W = 4.5,
		H = 4,
		WMult = 2,
		Sprite = "sprites/emv/tdm_viper",
		Scale = 1.5,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = -90
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 0.63, 0, 0.78 ), Angle( 0, 90, 0 ), "auto_viper" },

}

COMPONENT.Sections = {
	["auto_fedsig_viper"] = {
		[1] = { { 1, "_1" } },
		[2] = { { 1, "_2" } },
	},
}

COMPONENT.Patterns = {
	["auto_fedsig_viper"] = {
		["code1"] = { 1, 1, 1, 0, },
		["code1A"] = { 1, 1, 1, 0, 0, 0, 0, 0, },
		["code1B"] = { 0, 0, 0, 0, 1, 1, 1, 0 },
		["code2"] = { 1, 0, 1, 1, 1, 0, 0, 0 },
		["code2A"] = { 1, 0, 1, 1, 1, 0, 2, 2, 2, 0 },
		["code2B"] = { 0, 2, 2, 2, 0, 1, 0, 1, 1, 1 },
		["code3"] = { 1, 0 },
		["code3A"] = { 1, 1, 1, 0, 1, 0, 2, 0, 2, 0, 2, 0 },
		["code3B"] = { 2, 0, 2, 0, 2, 0, 1, 1, 1, 0, 1, 0 },
		["all"] = { 1 },
		["alert"] = { 1, 0 },
		["alertA"] = { 1, 0 },
		["alertB"] = { 0, 1 },
	}
}

COMPONENT.Modes = {
	Primary = {
		M1 = { ["auto_fedsig_viper"] = "code1", },
		M2 = { ["auto_fedsig_viper"] = "code2", },
		M3 = { ["auto_fedsig_viper"] = "code3", },
		ALERT = { ["auto_fedsig_viper"] = "alert" }
	},
	Auxiliary = {},
	Illumination = {}
}

EMVU:AddAutoComponent( COMPONENT, name )


name = "Federal Signal Viper Dual Blue"
COMPONENT = {}

COMPONENT.Model = "models/tdmcars/emergency/equipment/fedsig_viper_dual.mdl"
COMPONENT.Required = "489864412"
COMPONENT.Skin = 0
COMPONENT.Category = "Interior"
COMPONENT.Bodygroups = {}
COMPONENT.NotLegacy = true
COMPONENT.ForwardTranslation = true
COMPONENT.DefaultColors = {
	[1] = "BLUE",
	[2] = "BLUE",
}

COMPONENT.Meta = {
	auto_viper = {
		AngleOffset = 0,
		W = 4.5,
		H = 4,
		WMult = 2,
		Sprite = "sprites/emv/tdm_viper",
		Scale = 1.5,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = -90,
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 0.63, 2.1, 0.78 ), Angle( 0, 90, 0 ), "auto_viper" },
	[2] = { Vector( 0.63, -2.1, 0.78 ), Angle( 0, 90, 0 ), "auto_viper" },

}

COMPONENT.Sections = {
	["auto_fedsig_viper_dual"] = {
		[1] = { { 1, "_1" }, { 2, "_2" } },
		[2] = { { 1, "_1" } },
		[3] = { { 2, "_2" } },
	},
}

COMPONENT.Patterns = {
	["auto_fedsig_viper_dual"] = {
		["code1"] = { 2, 0, 2, 2, 2, 0, 0, 0, 3, 0, 3, 3, 3, 0, 0, 0, 1, 0, 1, 1, 1, 0, 0, 0 },
		["code1A"] = { 2, 0, 2, 2, 2, 0, 0, 0, 3, 0, 3, 3, 3, 0, 0, 0, 1, 0, 1, 1, 1, 0, 0, 0 },
		["code1B"] = { 3, 0, 3, 3, 3, 0, 0, 0, 2, 0, 2, 2, 2, 0, 0, 0, 1, 0, 1, 1, 1, 0, 0, 0 },
		["code1C"] = { 2, 2, 2, 2, 3, 3, 3, 3 },
		["code1D"] = { 3, 3, 3, 3, 2, 2, 2, 2 },
		["code1NYA"] = { 2, 2, 2, 2, 3, 3, 3, 3 },
		["code2NYA"] = { 2, 2, 2, 2, 3, 3, 3, 3 },
		["code3NYA"] = { 2, 2, 2, 2, 3, 3, 3, 3 },
		["code1NYB"] = { 3, 3, 3, 3, 2, 2, 2, 2 },
		["code2NYB"] = { 3, 3, 3, 3, 2, 2, 2, 2 },
		["code3NYB"] = { 3, 3, 3, 3, 2, 2, 2, 2 },
		["code2"] = { 2, 2, 0, 3, 3, 0 },
		["code2A"] = { 2, 2, 0, 3, 3, 0 },
		["code2B"] = { 3, 3, 0, 2, 2, 0 },
		["code2C"] = { 3, 3, 0, 3, 3, 0, 2, 2, 0, 2, 2, 0, 3, 3, 0, 2, 2, 0 },
		["code3A"] = { 3, 0, 3, 0, 2, 0, 2, 0 },
		["code3C"] = { 3, 0, 3, 0, 2, 0, 2, 0 },
		["code3B"] = { 0, 2, 0, 2, 0, 3, 0, 3 },
		["code3D"] = { 0, 2, 0, 2, 0, 3, 0, 3 },
		["code3"] = { 
			2, 0, 2, 0, 3, 0, 3, 0,
			2, 0, 2, 0, 3, 0, 3, 0,
			2, 0, 2, 0, 3, 0, 3, 0,
			2, 0, 2, 0, 3, 0, 3, 0,
			2, 3, 2, 3, 2, 3, 2, 3,
			2, 3, 2, 3, 2, 3, 2, 3,
		},
		["alert"] = { 2, 3 },
		["alertA"] = { 2, 3 },
		["alertB"] = { 3, 2 },
		["alertC"] = { 2, 3 },
		["alertD"] = { 2, 3 },
		["alertNYA"] = { 2, 3 },
		["alertNYB"] = { 3, 2 },
	}
}

COMPONENT.Modes = {
	Primary = {
		M1 = { ["auto_fedsig_viper_dual"] = "code1", },
		M2 = { ["auto_fedsig_viper_dual"] = "code2", },
		M3 = { ["auto_fedsig_viper_dual"] = "code3", },
		ALERT = { ["auto_fedsig_viper_dual"] = "alert", },
	},
	Auxiliary = {},
	Illumination = {}
}

EMVU:AddAutoComponent( COMPONENT, name )


name = "Whelen Legacy Blue"
COMPONENT = {}

COMPONENT.Model = "models/schmal/whelen_legacy/legacy_lightbar.mdl"
COMPONENT.Skin = 0
COMPONENT.Lightbar = true
COMPONENT.Bodygroups = {}
COMPONENT.Category = "Lightbar"
COMPONENT.DefaultColors = {
	[1] = "BLUE",
	[2] = "BLUE"
}

COMPONENT.Meta = {
	legacy_forward = {
		AngleOffset = -90,
		W = 3.35,
		H = 3.2,
		Sprite = "sprites/emv/legacy_direct",
		Scale = 1,
		WMult = 1.25,
	},
	legacy_illum = {
		AngleOffset = -90,
		W = 3.35,
		H = 3.2,
		Sprite = "sprites/emv/legacy_illum",
		Scale = 1.25,
		WMult = 1.25,
	},
	legacy_rear = {
		AngleOffset = 90,
		W = 3.35,
		H = 3.2,
		Sprite = "sprites/emv/legacy_direct",
		Scale = .85,
		WMult = 1.25,
	},
}

COMPONENT.Positions = {

	[1] = { Vector( -5.16, 6.18, 0.48 ), Angle( 0, 0, 0 ), "legacy_forward" },
	[2] = { Vector( 5.16, 6.18, 0.48 ), Angle( 0, 0, 0 ), "legacy_forward" },

	[3] = { Vector( -8.25, 6.18, 0.48 ), Angle( 0, 0, 0 ), "legacy_forward" },
	[4] = { Vector( 8.25, 6.18, 0.48 ), Angle( 0, 0, 0 ), "legacy_forward" },

	[5] = { Vector( -11.47, 6.18, 0.48 ), Angle( 0, 0, 0 ), "legacy_forward" },
	[6] = { Vector( 11.47, 6.18, 0.48 ), Angle( 0, 0, 0 ), "legacy_forward" },

	[7] = { Vector( -14.56, 6.18, 0.48 ), Angle( 0, 0, 0 ), "legacy_forward" },
	[8] = { Vector( 14.56, 6.18, 0.48 ), Angle( 0, 0, 0 ), "legacy_forward" },

	[9] = { Vector( -17.75, 6.18, 0.48 ), Angle( 0, 0, 0 ), "legacy_forward" },
	[10] = { Vector( 17.75, 6.18, 0.48 ), Angle( 0, 0, 0 ), "legacy_forward" },

	[11] = { Vector( -20.83, 6.18, 0.48 ), Angle( 0, 0, 0 ), "legacy_forward" },
	[12] = { Vector( 20.83, 6.18, 0.48 ), Angle( 0, 0, 0 ), "legacy_forward" },

	[13] = { Vector( -24, 6.18, 0.48 ), Angle( 0, 0, 0 ), "legacy_forward" },
	[14] = { Vector( 24, 6.18, 0.48 ), Angle( 0, 0, 0 ), "legacy_forward" },

	[15] = { Vector( -26.67, 5.09, 0.48 ), Angle( 0, 45, 0 ), "legacy_forward" },
	[16] = { Vector( 26.67, 5.09, 0.48 ), Angle( 0, -45, 0 ), "legacy_forward" },

	[17] = { Vector( -28.8, 2.88, 0.48 ), Angle( 0, 45, 0 ), "legacy_forward", 1 },
	[18] = { Vector( 28.8, 2.88, 0.48 ), Angle( 0, -45, 0 ), "legacy_forward", 2 },

	[19] = { Vector( -28.86, -2.79, 0.48 ), Angle( 0, -45, 0 ), "legacy_rear", 3 },
	[20] = { Vector( 28.86, -2.79, 0.48 ), Angle( 0, 45, 0 ), "legacy_rear", 4 },

	[21] = { Vector( -26.69, -4.97, 0.48 ), Angle( 0, -45, 0 ), "legacy_rear" },
	[22] = { Vector( 26.69, -4.97, 0.48 ), Angle( 0, 45, 0 ), "legacy_rear" },

	[23] = { Vector( -24.05, -6.08, 0.48 ), Angle( 0, 0, 0 ), "legacy_rear" },
	[24] = { Vector( 24.05, -6.08, 0.48 ), Angle( 0, 0, 0 ), "legacy_rear" },

	[25] = { Vector( -20.87, -6.08, 0.48 ), Angle( 0, 0, 0 ), "legacy_rear" },
	[26] = { Vector( 20.87, -6.08, 0.48 ), Angle( 0, 0, 0 ), "legacy_rear" },

	[27] = { Vector( -17.7, -6.08, 0.48 ), Angle( 0, 0, 0 ), "legacy_rear" },
	[28] = { Vector( 17.7, -6.08, 0.48 ), Angle( 0, 0, 0 ), "legacy_rear" },

	[29] = { Vector( -14.62, -6.08, 0.48 ), Angle( 0, 0, 0 ), "legacy_rear" },
	[30] = { Vector( 14.62, -6.08, 0.48 ), Angle( 0, 0, 0 ), "legacy_rear" },

	[31] = { Vector( -11.42, -6.08, 0.48 ), Angle( 0, 0, 0 ), "legacy_rear" },
	[32] = { Vector( 11.42, -6.08, 0.48 ), Angle( 0, 0, 0 ), "legacy_rear" },

	[33] = { Vector( -8.33, -6.08, 0.48 ), Angle( 0, 0, 0 ), "legacy_rear" },
	[34] = { Vector( 8.33, -6.08, 0.48 ), Angle( 0, 0, 0 ), "legacy_rear" },

	[35] = { Vector( -5.11, -6.08, 0.48 ), Angle( 0, 0, 0 ), "legacy_rear" },
	[36] = { Vector( 5.11, -6.08, 0.48 ), Angle( 0, 0, 0 ), "legacy_rear" },

	[37] = { Vector( -2.04, -6.08, 0.48 ), Angle( 0, 0, 0 ), "legacy_rear" },
	[38] = { Vector( 2.04, -6.08, 0.48 ), Angle( 0, 0, 0 ), "legacy_rear" },

	[39] = { Vector( -2.01, 6.18, 0.48 ), Angle( 0, 0, 0 ), "legacy_illum" },
	[40] = { Vector( 2.01, 6.18, 0.48 ), Angle( 0, 0, 0 ), "legacy_illum" },

	[41] = { Vector( -30.01, 0.05, 0.5 ), Angle( 0, 90, 0 ), "legacy_illum" },
	[42] = { Vector( 30.01, 0.05, 0.5 ), Angle( 0, -90, 0 ), "legacy_illum" },

}

COMPONENT.Sections = {
	["auto_whelen_legacy"] = {
		{
			{ 1, "_1" },{ 2, "_2" },
			{ 3, "_1" },{ 4, "_2" },
			{ 5, "_1" },{ 6, "_2" },
			{ 7, "_1" },{ 8, "_2" },
			{ 9, "_1" },{ 10, "_2" },
			{ 11, "_1" },{ 12, "_2" },
			{ 13, "_1" },{ 14, "_2" },
			{ 15, "_1" },{ 16, "_2" },
			{ 17, "_1" },{ 18, "_2" },
			{ 19, "_1" },{ 20, "_2" },
			{ 21, "_1" },{ 22, "_2" },
			{ 23, "_1" },{ 24, "_2" },
			{ 25, "_1" },{ 26, "_2" },
			{ 27, "_1" },{ 28, "_2" },
			{ 29, "_1" },{ 30, "_2" },
			{ 31, "_1" },{ 32, "_2" },
			{ 33, "_1" },{ 34, "_2" },
			{ 35, "_1" },{ 36, "_2" },
			{ 37, "_1" },{ 38, "_2" },
			{ 39, W },{ 40, W },
			{ 41, W },{ 42, W },
		},
		{
			{ 1, "_1" }, { 3, "_1" }, { 5, "_1" }, { 7, "_1" }, { 9, "_1" }, { 11, "_1" }, { 13, "_1" }, { 15, "_1" }, { 17, "_1" }, { 19, "_1" }, { 21, "_1" }, { 23, "_1" }, { 25, "_1" }, { 27, "_1" }, { 29, "_1" }, { 31, "_1" }, { 33, "_1" }, { 35, "_1" }, { 37, "_1" }, 
		},
		{
			{ 2, "_2" }, { 4, "_2" }, { 6, "_2" }, { 8, "_2" }, { 10, "_2" }, { 12, "_2" }, { 14, "_2" }, { 16, "_2" }, { 18, "_2" }, { 20, "_2" }, { 22, "_2" }, { 24, "_2" }, { 26, "_2" }, { 28, "_2" }, { 30, "_2" }, { 32, "_2" }, { 34, "_2" }, { 36, "_2" }, { 38, "_2" }, 
		},
		[4] = {
			{ 9, "_1" }, { 11, "_1" }, { 25, "_1" }, { 27, "_1" }, { 29, "_1" }, { 2, "_2" }, { 4, "_2" }, { 36, "_2" }, { 38, "_2" }
		},
		[5] = {
			{ 5, "_1" }, { 7, "_1" }, { 31, "_1" }, { 33, "_1" }, { 6, "_2" }, { 8, "_2" }, { 32, "_2" }, { 34, "_2" },
		},
		[6] = {
			{ 1, "_1" }, { 3, "_1" }, { 35, "_1" }, { 37, "_1" }, { 10, "_2" }, { 12, "_2" },  { 26, "_2" }, { 28, "_2" }, { 30, "_2" },
		},
		[7] = {
			{ 9, "_1" }, { 11, "_1" }, 
			{ 1, "_1" }, { 3, "_1" }, 
			{ 25, "_1" }, { 27, "_1" }, { 29, "_1" }, 
			{ 35, "_1" }, { 37, "_1" }, 
			{ 6, W }, { 8, W }, 
			{ 32, A }, { 34, A }, 
		},
		[8] = {
			{ 2, "_2" }, { 4, "_2" }, 
			{ 10, "_2" }, { 12, "_2" },  
			{ 36, "_2" }, { 38, "_2" }, 
			{ 26, "_2" }, { 28, "_2" }, { 30, "_2" }, 
			{ 5, W }, { 7, W }, 
			{ 31, A }, { 33, A },
		},
		[9] = {
			{ 9, W }, { 11, W }, 
			{ 1, W }, { 3, W }, 
			{ 25, A }, { 27, A }, { 29, A }, 
			{ 35, A }, { 37, A }, 
			{ 6, "_2" }, { 8, "_2" }, 
			{ 32, "_2" }, { 34, "_2" }, 
		},
		[10] = {
			{ 2, W }, { 4, W }, 
			{ 10, W }, { 12, W },  
			{ 36, A }, { 38, A }, 
			{ 26, A }, { 28, A }, { 30, A }, 
			{ 5, "_1" }, { 7, "_1" }, 
			{ 31, "_1" }, { 33, "_1" },
		},
		[11] = {
			 { 5, "_1" }, { 7, "_1" }, { 9, "_1" }, { 11, "_1" }, { 25, "_1" }, { 27, "_1" }, { 29, "_1" }, { 31, "_1" }, { 33, "_1" },
		},
		[12] = {
			{ 5, "_1" }, { 7, "_1" }, { 31, "_1" }, { 33, "_1" }, { 1, "_1" }, { 3, "_1" }, { 35, "_1" }, { 37, "_1" },
		},
		[13] = {
			{ 35, "_1" }, { 37, "_1" }, { 1, "_1" }, { 3, "_1" }, { 2, "_2" }, { 4, "_2" }, { 36, "_2" }, { 38, "_2" },
		},
		[14] = {
			 { 2, "_2" }, { 4, "_2" }, { 36, "_2" }, { 38, "_2" }, { 6, "_2" }, { 8, "_2" }, { 32, "_2" }, { 34, "_2" }, 
		},
		[15] = {
			{ 6, "_2" }, { 8, "_2" }, { 32, "_2" }, { 34, "_2" }, { 10, "_2" }, { 12, "_2" },  { 26, "_2" }, { 28, "_2" }, { 30, "_2" },
		}
	},
	["auto_whelen_legacy_corner"] = {
		[1] = { { 13, "_1" }, { 15, "_1" }, { 17, "_1" }, { 19, "_1" }, { 21, "_1" }, { 23, "_1" } },
		[2] = { { 14, "_2" }, { 16, "_2" }, { 18, "_2" }, { 20, "_2" }, { 22, "_2" }, { 24, "_2" } },
		[3] = { { 13, "_1" }, { 15, "_1" }, { 17, "_1" }, { 19, "_1" }, { 21, "_1" }, { 23, "_1" }, { 14, W }, { 16, W }, { 18, W }, { 20, W }, { 22, W }, { 24, W } },
		[4] = { { 14, "_2" }, { 16, "_2" }, { 18, "_2" }, { 20, "_2" }, { 22, "_2" }, { 24, "_2" }, { 13, W }, { 15, W }, { 17, W }, { 19, W }, { 21, W }, { 23, W } },
		[5] = { { 14, "_2", .5 }, { 16, "_2", .5 }, { 18, "_2", .5 }, { 20, "_2", .5 }, { 22, "_2", .5 }, { 24, "_2", .5 }, { 13, "_1", .5 }, { 15, "_1", .5 }, { 17, "_1", .5 }, { 19, "_1", .5 }, { 21, "_1", .5 }, { 23, "_1", .5 } },
	},
	["auto_whelen_legacy_traffic"] = {
		[1] = { { 25, A }, { 27, A }, { 29, A } },
		[2] = { { 25, A }, { 27, A }, { 29, A }, { 31, A }, { 33, A } },
		[3] = { { 25, A }, { 27, A }, { 29, A }, { 31, A }, { 33, A }, { 35, A }, { 37, A } },
		[4] = { { 25, A }, { 27, A }, { 29, A }, { 31, A }, { 33, A }, { 35, A }, { 37, A }, { 38, A }, { 36, A } },
		[5] = { { 25, A }, { 27, A }, { 29, A }, { 31, A }, { 33, A }, { 35, A }, { 37, A }, { 38, A }, { 36, A }, { 34, A }, { 32, A } },
		[6] = { { 25, A }, { 27, A }, { 29, A }, { 31, A }, { 33, A }, { 35, A }, { 37, A }, { 38, A }, { 36, A }, { 34, A }, { 32, A }, { 30, A }, { 28, A }, { 26, A } },
		[7] = { { 30, A }, { 28, A }, { 26, A } },
		[8] = { { 34, A }, { 32, A }, { 30, A }, { 28, A }, { 26, A } },
		[9] = { { 38, A }, { 36, A }, { 34, A }, { 32, A }, { 30, A }, { 28, A }, { 26, A } },
		[10] = { { 35, A }, { 37, A }, { 38, A }, { 36, A }, { 34, A }, { 32, A }, { 30, A }, { 28, A }, { 26, A } },
		[11] = { { 31, A }, { 33, A }, { 35, A }, { 37, A }, { 38, A }, { 36, A }, { 34, A }, { 32, A }, { 30, A }, { 28, A }, { 26, A } },
		[12] = { { 35, A }, { 37, A }, { 38, A }, { 36, A } },
		[13] = { { 31, A }, { 33, A }, { 35, A }, { 37, A }, { 38, A }, { 36, A }, { 34, A }, { 32, A } },
	},
	["auto_whelen_legacy_td"] = {
		[1] = { { 39, W }, { 41, W } },
		[2] = { { 40, W }, { 42, W } },
		[3] = { { 40, W }, { 42, W }, { 39, W }, { 41, W } },
	}
}

COMPONENT.Patterns = {
	["auto_whelen_legacy_traffic"] = {
		["left"] = { 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 6, 6, 6, 6, 0, 0 },
		["right"] = { 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 6, 6, 0, 0 },
		["diverge"] = { 12, 12, 12, 13, 13, 13, 6, 6, 6, 6, 0, 0 },
	},
	["auto_whelen_legacy"] = {
		["all"] = { 1 },
		["code1"] = { 2, 2, 2, 2, 0, 3, 3, 3, 3, 0 },
		["code2"] = { 4, 5, 6, 5 },
		["code3"] = { 
			4, 0, 5, 0, 6, 0, 5, 0,
			4, 0, 5, 0, 6, 0, 5, 0,
			4, 0, 5, 0, 6, 0, 5, 0,
			7, 0, 8, 0, 7, 0, 8, 0,
			7, 0, 8, 0, 7, 0, 8, 0,
			7, 0, 8, 0, 7, 0, 8, 0,
			10, 10, 9, 9, 10, 10, 9, 9, 
			10, 10, 9, 9, 10, 10, 9, 9, 
			10, 10, 9, 9, 10, 10, 9, 9, 0,
			7, 0, 8, 0, 7, 0, 8, 0,
			7, 0, 8, 0, 7, 0, 8, 0,
			7, 0, 8, 0, 7, 0, 8, 0,
			11, 12, 13, 14, 15, 14, 13, 12,
			11, 12, 13, 14, 15, 14, 13, 12,
			11, 12, 13, 14, 15, 14, 13, 12,
			7, 0, 8, 0, 7, 0, 8, 0,
			7, 0, 8, 0, 7, 0, 8, 0,
			7, 0, 8, 0, 7, 0, 8, 0,
		},
		["alert"] = { 2, 3 }
	},
	["auto_whelen_legacy_corner"] = {
		["cruise"] = { 5 },
		["code2"] = { 1, 1, 0, 2, 2, 0 },
		["code3"] = { 1, 2, 1, 2, 1, 2, 3, 4, 3, 4, 3, 4 },
	},
	["auto_whelen_legacy_td"] = {
		["code3"] = { 1, 1, 1, 2, 2, 2 }
	}
}

COMPONENT.TrafficDisconnect = { 
	["auto_whelen_legacy_traffic"] = {
		25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38
	},
	["auto_whelen_legacy_corner"] = {
		13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24
	}
}

COMPONENT.Modes = {
	Primary = {
			M1 = {
				["auto_whelen_legacy"] = "code1"
			},
			M2 = {
				["auto_whelen_legacy"] = "code2",
				["auto_whelen_legacy_corner"] = "code2"	
			},
			M3 = {
				["auto_whelen_legacy"] = "code3",
				["auto_whelen_legacy_corner"] = "code3",
				["auto_whelen_legacy_td"] = "code3"	
			}
		},
	Auxiliary = {
			C = {
				["auto_whelen_legacy_corner"] = "cruise"
			},
			L = {
				["auto_whelen_legacy_traffic"] = "left"
			},
			R = {
				["auto_whelen_legacy_traffic"] = "right"
			},
			D = {
				["auto_whelen_legacy_traffic"] = "diverge"
			}
		},
	Illumination = {
		T = {
			{ 39, W }, { 40, W }
		},
		F = {
			{ 1, W }, { 2, W }, { 3, W }, { 4, W }, { 5, W }, { 6, W }, { 7, W }, { 8, W }, { 9, W }, { 10, W }, { 11, W }, { 12, W }, { 13, W }, { 14, W }, { 39, W }, { 40, W }
		},
		R = {
			{ 42, W }
		},
		L = {
			{ 41, W }
		}	
	}
}

EMVU:AddAutoComponent( COMPONENT, name )


name = "Federal Signal Integrity Blue"
COMPONENT = {}

COMPONENT.Model = "models/schmal/fedsig_integrity/integrity_lightbar.mdl"
COMPONENT.Category = "Lightbar"
COMPONENT.Skin = 0
COMPONENT.Lightbar = true
COMPONENT.Bodygroups = {}
COMPONENT.ColorInput = 1
COMPONENT.DefaultColors = {
	[1] = "BLUE",
	[2] = "BLUE"
}

COMPONENT.Meta = {
	integrity_forward = {
		AngleOffset = -90,
		W = 6.1,
		H = 4.4,
		Sprite = "sprites/emv/fs_valor",
		Scale = 1.25,
		WMult = 1.5,
	},
	integrity_forward_outer = {
		AngleOffset = -90,
		W = 5.8,
		H = 4.4,
		Sprite = "sprites/emv/fs_valor",
		Scale = 1.25,
		WMult = 1.5,
	},
	integrity_forward_corner = {
		AngleOffset = -90,
		W = 6,
		H = 4.4,
		Sprite = "sprites/emv/fs_valor",
		Scale = 1.25,
		WMult = 1.75,
	},
	integrity_side = {
		AngleOffset = -90,
		W = 6.8,
		H = 4.4,
		Sprite = "sprites/emv/fs_valor",
		Scale = 1.25,
		WMult = 1.5,
	},
	integrity_rear = {
		AngleOffset = 90,
		W = 5.5,
		H = 4.4,
		Sprite = "sprites/emv/fs_valor",
		Scale = 1.25,
		WMult = 1.5,
	},
	integrity_rear_inner = {
		AngleOffset = 90,
		W = 6.35,
		H = 4.4,
		Sprite = "sprites/emv/fs_valor",
		Scale = 1.25,
		WMult = 1.5,
	}

}

COMPONENT.Positions = {

	[1] = { Vector( 3.1, 7.97, 0.87 ), Angle( 0, 0, 0 ), "integrity_forward" },
	[2] = { Vector( -3.1, 7.97, 0.87 ), Angle( 0, 0, 0 ), "integrity_forward" },

	[3] = { Vector( 9.11, 7.97, 0.87 ), Angle( 0, 0, 0 ), "integrity_forward" },
	[4] = { Vector( -9.11, 7.97, 0.87 ), Angle( 0, 0, 0 ), "integrity_forward" },

	[5] = { Vector( 15.07, 7.97, 0.87 ), Angle( 0, 0, 0 ), "integrity_forward" },
	[6] = { Vector( -15.07, 7.97, 0.87 ), Angle( 0, 0, 0 ), "integrity_forward" },

	[7] = { Vector( 20.87, 7.97, 0.87 ), Angle( 0, 0, 0 ), "integrity_forward_outer" },
	[8] = { Vector( -20.87, 7.97, 0.87 ), Angle( 0, 0, 0 ), "integrity_forward_outer" },

	[9] = { Vector( 25.87, 5.97, 0.87 ), Angle( 0, -44, 0 ), "integrity_forward_corner", 1 },
	[10] = { Vector( -25.87, 5.97, 0.87 ), Angle( 0, 44, 0 ), "integrity_forward_corner", 2 },

	[11] = { Vector( 28.55, 0.6, 0.87 ), Angle( 0, -79.8, 0 ), "integrity_side" },
	[12] = { Vector( -28.55, 0.6, 0.87 ), Angle( 0, 79.8, 0 ), "integrity_side" },

	[13] = { Vector( 25.61, -4.93, 0.87 ), Angle( 0, 0, 0 ), "integrity_rear", 3 },
	[14] = { Vector( -25.61, -4.93, 0.87 ), Angle( 0, 0, 0 ), "integrity_rear", 4 },

	[15] = { Vector( 20.13, -4.93, 0.87 ), Angle( 0, 0, 0 ), "integrity_rear" },
	[16] = { Vector( -20.13, -4.93, 0.87 ), Angle( 0, 0, 0 ), "integrity_rear" },

	[17] = { Vector( 14.64, -4.93, 0.87 ), Angle( 0, 0, 0 ), "integrity_rear" },
	[18] = { Vector( -14.64, -4.93, 0.87 ), Angle( 0, 0, 0 ), "integrity_rear" },

	[19] = { Vector( 9.17, -4.93, 0.87 ), Angle( 0, 0, 0 ), "integrity_rear" },
	[20] = { Vector( -9.17, -4.93, 0.87 ), Angle( 0, 0, 0 ), "integrity_rear" },

	[21] = { Vector( 3.24, -4.93, 0.87 ), Angle( 0, 0, 0 ), "integrity_rear_inner" },
	[22] = { Vector( -3.24, -4.93, 0.87 ), Angle( 0, 0, 0 ), "integrity_rear_inner" },

}

COMPONENT.Sections = {
	["auto_fedsig_integrity"] = {
		{
			{ 1, "_2" }, { 2, "_1"},
			{ 3, "_2" }, { 4, "_1"},
			{ 5, "_2" }, { 6, "_1"},
			{ 7, "_2" }, { 8, "_1"},
			{ 9, "_2" }, { 10, "_1"},
			{ 11, "_2" }, { 12, "_1"},
			{ 13, "_2" }, { 14, "_1"},
			{ 15, "_2" }, { 16, "_1"},
			{ 17, "_2" }, { 18, "_1"},
			{ 19, "_2" }, { 20, "_1"},
			{ 21, "_2" }, { 22, "_1"},
		},
		{
			{ 1, "_2" }, { 3, "_2" }, { 5, "_2" }, { 7, "_2" }, { 9, "_2" },
			{ 11, "_2" }, { 13, "_2" }, { 15, "_2" }, { 17, "_2" }, { 19, "_2" }, { 21, "_2" }
		},
		{
			{ 2, "_1"}, { 4, "_1"}, { 6, "_1"}, { 8, "_1"}, { 10, "_1"}, { 12, "_1"},
			{ 14, "_1"}, { 16, "_1"}, { 18, "_1"}, { 20, "_1"}, { 22, "_1"}
		},
		{
			{ 8, "_1"}, { 10, "_1"}, { 12, "_1"}, { 14, "_1"}
		},
		{ 
			{ 7, "_2" }, { 9, "_2" }, { 11, "_2" }, { 13, "_2" }
		},
		{
			{ 2, "_1"}, { 4, "_1"}, { 6, "_1"},
			{ 22, "_1"}, { 16, "_1"}, { 18, "_1"}, { 20, "_1"}
		},
		{
			{ 1, "_2" }, { 3, "_2" }, { 5, "_2" },
			{ 21, "_2" }, { 19, "_2" }, { 17, "_2" }, { 15, "_2" }
		},
		[8] = {
			{ 6, "_1"}, { 2, "_1"}, { 16, "_1"}, { 22, "_1"}
		},
		[9] = {
			{ 1, "_2" }, { 5, "_2" }, { 21, "_2" }, { 15, "_2" }
		},
		[10] = {
			{ 4, "_1"}, { 18, "_1"}, { 20, "_1"},
		},
		[11] = {
			{ 3, "_2" }, { 17, "_2" }, { 19, "_2" }
		},
		[12] = {
			{ 6, "_1"}, { 4, "_1"}, { 3, "_2" }, { 5, "_2" },
			{ 16, "_1"}, { 18, "_1"}, { 15, "_2" }, { 17, "_2" }
		},
		[13] = {
			{ 2, W }, { 1, W },
			{ 20, "_1"}, { 22, "_1"},
			{ 21, "_2" }, { 19, "_2" }
		},
		[14] = {
			{ 2, W }, { 4, W }, { 6, W }, { 8, W }, { 10, W }, { 12, W },
			{ 14, A }, { 16, A }, { 18, A }, { 20, A }, { 22, A },
		},
		[15] = {
			{ 1, W }, { 3, W }, { 5, W }, { 7, W }, { 9, W },
			{ 11, A }, { 13, A }, { 15, A }, { 17, A }, { 19, A }, { 21, A }
		},
	},
	["auto_fedsig_integrity_corner"] = {
		{
			{ 8, "_1"}, { 10, "_1"}, { 12, "_1"}, { 14, "_1"}
		},
		{
			{ 7, "_2" }, { 9, "_2" }, { 11, "_2" }, { 13, "_2" }
		},
		{
			{ 7, "_2" }, { 9, "_2" }, { 11, "_2" }, { 13, "_2" },
			{ 8, "_1"}, { 10, "_1"}, { 12, "_1"}, { 14, "_1"}
		},
		{
			{ 7, "_2", .55 }, { 9, "_2", .55 }, { 11, "_2", .55 }, { 13, "_2", .55 },
			{ 8, "_1", .66}, { 10, "_1", .66, .66, .66}, { 12, "_1", .66, .66}, { 14, "_1", .66}
		}
		,
		{
			{ 7, "_2", .66 }, { 9, "_2", .66 }, { 11, "_2", .66 }, { 13, "_2", .66 },
			{ 8, "_1", .55}, { 10, "_1", .55, .55, .55}, { 12, "_1", .55, .55}, { 14, "_1", .55}
		}
	},
	["auto_fedsig_integrity_signalmaster"] = {
		-- right
		[1] = { { 16, A }, },
		[2] = { { 16, A }, { 18, A }, },
		[3] = { { 16, A }, { 18, A }, { 20, A } },
		[4] = { { 16, A }, { 18, A }, { 20, A }, { 22, A }, },
		[5] = { { 16, A }, { 18, A }, { 20, A }, { 22, A }, { 21, A }, },
		[6] = { { 16, A }, { 18, A }, { 20, A }, { 22, A }, { 21, A }, { 19, A }, },
		-- all
		[7] = { { 16, A }, { 18, A }, { 20, A }, { 22, A }, { 21, A }, { 19, A }, { 17, A }, { 15, A }, },
		-- left
		[8] = { { 15, A }, },
		[9] = { { 17, A }, { 15, A }, },
		[10] = { { 19, A }, { 17, A }, { 15, A }, },
		[11] = { { 21, A }, { 19, A }, { 17, A }, { 15, A }, },
		[12] = { { 22, A }, { 21, A }, { 19, A }, { 17, A }, { 15, A }, },
		[13] = { { 18, A }, { 20, A }, { 22, A }, { 21, A }, { 19, A }, { 17, A }, { 15, A }, },
		-- center out
		[14] = { { 22, A }, { 21, A }, },
		[15] = { { 20, A }, { 22, A }, { 21, A }, { 19, A }, },
		[16] = { { 18, A }, { 20, A }, { 22, A }, { 21, A }, { 19, A }, { 17, A }, },
	}
}

COMPONENT.Patterns = {
	["auto_fedsig_integrity_signalmaster"] = {
		["left"] = {
			8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13, 7, 7, 7, 7, 0, 0, 0, 0,
		},
		["right"] = {
			1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 7, 7, 0, 0, 0, 0,
		},
		["diverge"] = {
			14, 14, 15, 15, 16, 16, 7, 7, 7, 7, 0, 0, 0, 0
		}
	},
	["auto_fedsig_integrity"] = {
		["all"] = { 1, 0, 1, 0, 1, 0 },
		["pattern_1"] = { 2, 2, 2, 2, 3, 3, 3, 3, },
		["code2"] = { 
			6, 6, 0, 7, 7, 0,
			6, 6, 0, 7, 7, 0,
			6, 6, 0, 7, 7, 0,
			6, 6, 0, 7, 7, 0,
			6, 0, 6, 0, 6, 0, 7, 0, 7, 0, 7, 0,
			6, 0, 6, 0, 6, 0, 7, 0, 7, 0, 7, 0,
			6, 0, 6, 0, 6, 0, 7, 0, 7, 0, 7, 0,
			6, 0, 6, 0, 6, 0, 7, 0, 7, 0, 7, 0,
		},
		["code3"] = {
			0, 6, 0, 7, 0,
			6, 0, 7, 0,
			6, 0, 7, 0,
			6, 0, 7, 0,
			6, 0, 7, 0,
			6, 0, 6, 0, 6, 0,
			7, 0, 7, 0, 7, 0,
			6, 0, 6, 0, 6, 0,
			7, 0, 7, 0, 7, 0,
			6, 0, 6, 0, 6, 0,
			7, 0, 7, 0, 7, 0,
			8, 8, 0, 9, 9, 0,
			8, 8, 0, 9, 9, 0,
			{ 8, 11 }, { 9, 10 },
			{ 8, 11 }, { 9, 10 },
			{ 8, 11 }, { 9, 10 },
			{ 8, 11 }, { 9, 10 },
			{ 8, 11 }, { 9, 10 },
			{ 8, 11 }, { 9, 10 },
			12, 0, 12, 0, 12, 0,
			13, 0, 13, 0, 13, 0,
			12, 0, 12, 0, 12, 0,
			13, 0, 13, 0, 13, 0,
			12, 0, 12, 0, 12, 0,
			13, 0, 13, 0, 13, 0,
		},
		["alert"] = { 3, 15, 14, 2 }
	},
	["auto_fedsig_integrity_corner"] = {
		["cruise"] = {
			4, 4, 4, 5, 5, 5
		},
		["alt_slow"] = { 1, 1, 1, 1, 2, 2, 2, },
		["code3"] = { 
			1, 0, 1, 0, 1,
			2, 0, 2, 0, 2,
		}
	}
}

COMPONENT.TrafficDisconnect = { 
	["auto_fedsig_integrity_signalmaster"] = {
		15, 16, 17, 18, 19, 20, 21, 22 
	}
}

COMPONENT.Modes = {
	Primary = {
		M1 = {
			["auto_fedsig_integrity"] = "pattern_1",
		},
		M2 = {
			["auto_fedsig_integrity"] = "code2",
			["auto_fedsig_integrity_corner"] = "alt_slow"
		},
		M3 = {
			["auto_fedsig_integrity"] = "code3",
			["auto_fedsig_integrity_corner"] = "code3"
		},
		ALERT = {
			["auto_fedsig_integrity"] = "alert",
		}
	},
	Auxiliary = {
		C = {
			["auto_fedsig_integrity_corner"] = "cruise"
		},
		L = {
			["auto_fedsig_integrity_signalmaster"] = "left"
		},
		R = {
			["auto_fedsig_integrity_signalmaster"] = "right"
		},
		D = {
			["auto_fedsig_integrity_signalmaster"] = "diverge"
		}
	},
	Illumination = {
		F = {
			{ 8, W }, { 6, W }, { 4, W }, { 2, W }, { 1, W }, { 3, W }, { 5, W }, { 7, W }, 
			},
		R = {
			{ 11, W }
		},
		L = {
			{ 12, W }
		},
		T = {
			{ 1, W }, { 2, W }
		}
	}
}

EMVU:AddAutoComponent( COMPONENT, name )
