-- oink.industries
-- lua source: lua/sligwolf_addons/wagons/theme.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

local CONSTANTS = SligWolf_Addons.Constants

SLIGWOLF_ADDON:ThemeAddMap("wagon_gen1", {
	["ROOT"] = {
		color = "primary",
	},
	["Door_FrontRight"] = {
		color = "primary",
	},
	["Door_BackRight"] = {
		color = "primary",
	},
	["Door_FrontLeft"] = {
		color = "primary",
	},
	["Door_BackLeft"] = {
		color = "primary",
	},
	["Door_BackMiddle"] = {
		color = "primary",
	},
	["Door_FrontMiddle"] = {
		color = "primary",
	},
	["Door_Right01"] = {
		color = "primary",
	},
	["Door_Right02"] = {
		color = "primary",
	},
	["Door_Left01"] = {
		color = "primary",
	},
	["Door_Left02"] = {
		color = "primary",
	},
})

SLIGWOLF_ADDON:ThemeAddMap("wagon_gen2", {
	["ROOT"] = {
		color = "primary",
		skin = "void",
		bodygroups = "primary",
	},
	["Door_FrontRight"] = {
		color = "door",
	},
	["Door_BackRight"] = {
		color = "door",
	},
	["Door_FrontLeft"] = {
		color = "door",
	},
	["Door_BackLeft"] = {
		color = "door",
	},
	["Door_BackMiddle"] = {
		color = "black",
	},
	["Door_FrontMiddle"] = {
		color = "black",
	},
	["Decor_Detail"] = {
		color = "secondary",
	},
	["Door_D1"] = {
		color = "primary",
	},
	["Door_D2"] = {
		color = "primary",
	},
	["Prop_Tub"] = {
		color = "secondary",
	},
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "cozy_highland", {
	isDefault = true,
	button = {
		title = "Cozy Highland",
		pieces = {
			Color(0, 80, 15, 255),
			Color(210, 190, 145, 255),
		},
	},
	theme = {
		primary = {
			color = Color(0, 80, 15, 255),
		},
		secondary = {
			color = Color(210, 190, 145, 255),
		},
		door = {
			color = Color(0, 45, 10, 255),
		},
		black = {
			color = Color(35, 35, 35, 255),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "polished_pyrite", {
	button = {
		title = "Polished Pyrite",
		pieces = {
			Color(255, 190, 0, 255),
			Color(35, 35, 35, 255),
		},
	},
	theme = {
		primary = {
			color = Color(255, 190, 0, 255),
		},
		secondary = {
			color = Color(35, 35, 35, 255),
		},
		door = {
			color = Color(35, 35, 35, 255),
		},
		black = {
			color = Color(35, 35, 35, 255),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "intens_hematite", {
	button = {
		title = "Intens Hematite",
		pieces = {
			Color(35, 35, 35, 255),
			Color(125, 0, 0, 255),
		},
	},
	theme = {
		primary = {
			color = Color(35, 35, 35, 255),
		},
		secondary = {
			color = Color(125, 0, 0, 255),
		},
		door = {
			color = Color(125, 0, 0, 255),
		},
		black = {
			color = Color(35, 35, 35, 255),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "wine_red", {
	button = {
		title = "Wine Red",
		pieces = {
			Color(125, 0, 0, 255),
			Color(70, 0, 0, 255),
		},
	},
	theme = {
		primary = {
			color = Color(125, 0, 0, 255),
			bodygroups = {
				{
					name = "details",
					meshId = 1,
				},
				{
					name = "freight",
					meshId = 1,
				},
			},
		},
		secondary = {
			color = Color(125, 0, 0, 255),
		},
		door = {
			color = Color(125, 0, 0, 255),
		},
		black = {
			color = Color(35, 35, 35, 255),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "basalt_grey", {
	button = {
		title = "Basalt Grey",
		pieces = {
			Color(80, 80, 80, 255),
			Color(46, 46, 45, 255),
		},
	},
	theme = {
		primary = {
			color = Color(80, 80, 80, 255),
			bodygroups = {
				{
					name = "details",
					meshId = 1,
				},
			},
		},
		secondary = {
			color = Color(80, 80, 80, 255),
		},
		door = {
			color = Color(80, 80, 80, 255),
		},
		black = {
			color = Color(35, 35, 35, 255),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "night_black", {
	button = {
		title = "Night Black",
		pieces = {
			Color(35, 35, 35, 255),
			Color(15, 15, 15, 255),
		},
	},
	theme = {
		primary = {
			color = Color(35, 35, 35, 255),
		},
		secondary = {
			color = Color(35, 35, 35, 255),
		},
		door = {
			color = Color(35, 35, 35, 255),
		},
		black = {
			color = Color(35, 35, 35, 255),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "soil_brown", {
	button = {
		title = "Soil Brown",
		pieces = {
			Color(60, 30, 25, 255),
			Color(33, 11, 7, 255),
		},
	},
	theme = {
		primary = {
			color = Color(60, 30, 25, 255),
			bodygroups = {
				{
					name = "freight",
					meshId = 1,
				},
			},
		},
		secondary = {
			color = Color(60, 30, 25, 255),
		},
		door = {
			color = Color(60, 30, 25, 255),
		},
		black = {
			color = Color(35, 35, 35, 255),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "forest_green", {
	button = {
		title = "Forest Green",
		pieces = {
			Color(0, 80, 15, 255),
			Color(0, 43, 2, 255),
		},
	},
	theme = {
		primary = {
			color = Color(0, 80, 15, 255),
		},
		secondary = {
			color = Color(0, 80, 15, 255),
		},
		door = {
			color = Color(0, 80, 15, 255),
		},
		black = {
			color = Color(35, 35, 35, 255),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "ocean_blue", {
	button = {
		title = "Ocean Blue",
		pieces = {
			Color(0, 80, 130, 255),
			Color(0, 47, 80, 255),
		},
	},
	theme = {
		primary = {
			color = Color(0, 80, 130, 255),
		},
		secondary = {
			color = Color(0, 80, 130, 255),
		},
		door = {
			color = Color(0, 80, 130, 255),
		},
		black = {
			color = Color(35, 35, 35, 255),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "sunny_yellow", {
	button = {
		title = "Sunny Yellow",
		pieces = {
			Color(255, 190, 0, 255),
			Color(196, 141, 0, 255),
		},
	},
	theme = {
		primary = {
			color = Color(255, 190, 0, 255),
		},
		secondary = {
			color = Color(255, 190, 0, 255),
		},
		door = {
			color = Color(255, 190, 0, 255),
		},
		black = {
			color = Color(35, 35, 35, 255),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "player", {
	isPlayerColored = true,
	button = {
		title = "Player Color",
		overlayMaterial = CONSTANTS.matPngPlayerBlack,
		pieces = {
			"playerMainColor",
			"playerWeaponColor",
		},
	},
	theme = {
		primary = {
			color = "playerMainColor",
		},
		secondary = {
			color = "playerWeaponColor",
		},
		door = {
			color = "playerWeaponColor",
		},
		black = {
			color = Color(35, 35, 35, 255),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "random", {
	isRandom = true,
	button = {
		title = "Random",
		overlayMaterial = CONSTANTS.matPngRandomBlack,
		pieces = {
			{
				color = Color(0, 80, 15, 255),
			},
			{
				color = Color(255, 190, 0, 255),
			},
			{
				color = Color(35, 35, 35, 255),
			},
			{
				color = Color(125, 0, 0, 255),
			},
			{
				color = Color(80, 80, 80, 255),
			},
			{
				color = Color(35, 35, 35, 255),
			},
			{
				color = Color(60, 30, 25, 255),
			},
			{
				color = Color(0, 80, 130, 255),
			},
		},
	},
	theme = {},
})

return true


