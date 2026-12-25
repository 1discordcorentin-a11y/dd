-- oink.industries
-- lua source: lua/sligwolf_addons/metrotrain/theme.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

local CONSTANTS = SligWolf_Addons.Constants

SLIGWOLF_ADDON:ThemeAddMap("train", {
	["ROOT"] = {
		color = "primary",
	},
	["Decor_SecondaryColorpart"] = {
		color = "secondary",
	},
	["Decor_ConsoleMain"] = {
		color = "console",
	},
	["Display_ExteriorFront"] = {
		color = "display",
	},
	["Display_InteriorFront"] = {
		color = "display",
	},
	["Display_InteriorBack"] = {
		color = "display",
	},
	["Display_Exterior01"] = {
		color = "display",
	},
	["Display_Exterior02"] = {
		color = "display",
	},
	["Display_Interior01"] = {
		color = "display",
	},
	["Display_Interior02"] = {
		color = "display",
	},
	["Door_CabindoorExteriorLeft"] = {
		color = "primary",
	},
	["Door_CabindoorInteriorMiddle"] = {
		color = "cabinintdoor",
	},
	["Door_CabindoorExteriorRight"] = {
		color = "primary",
	},
	["Door_DoubleRight01"] = {
		color = "doubledoors",
	},
	["Door_DoubleRight02"] = {
		color = "doubledoors",
	},
	["Door_DoubleRight03"] = {
		color = "doubledoors",
	},
	["Door_DoubleLeft01"] = {
		color = "doubledoors",
	},
	["Door_DoubleLeft02"] = {
		color = "doubledoors",
	},
	["Door_DoubleLeft03"] = {
		color = "doubledoors",
	},
	["SeatGroup"] = {
		color = "seats",
	},
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "traditional", {
	isDefault = true,
	button = {
		title = "Traditional",
		pieces = {
			Color(255, 220, 125, 255),
			Color(155, 0, 0, 255),
			Color(35, 35, 35, 255),
		},
	},
	theme = {
		primary = {
			color = Color(255, 220, 125, 255),
		},
		secondary = {
			color = Color(155, 0, 0, 255),
		},
		console = {
			color = Color(30, 30, 60, 255),
		},
		cabinintdoor = {
			color = Color(255, 255, 255, 255),
		},
		doubledoors = {
			color = Color(35, 35, 35, 255),
		},
		seats = {
			color = Color(0, 160, 255, 255),
		},
		display = {
			color = Color(230, 155, 10),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "ember_ash ", {
	button = {
		title = "Ember Ash",
		pieces = {
			Color(125, 0, 0, 255),
			Color(50, 50, 50, 255),
			Color(35, 35, 35, 255),
		},
	},
	theme = {
		primary = {
			color = Color(125, 0, 0, 255),
		},
		secondary = {
			color = Color(50, 50, 50, 255),
		},
		console = {
			color = Color(30, 30, 60, 255),
		},
		cabinintdoor = {
			color = Color(255, 255, 255, 255),
		},
		doubledoors = {
			color = Color(35, 35, 35, 255),
		},
		seats = {
			color = Color(255, 95, 0, 255),
		},
		display = {
			color = Color(230, 155, 10),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "iron_navy", {
	button = {
		title = "Iron Navy",
		pieces = {
			Color(50, 50, 50, 255),
			Color(35, 60, 88, 255),
			Color(35, 35, 35, 255),
		},
	},
	theme = {
		primary = {
			color = Color(50, 50, 50, 255),
		},
		secondary = {
			color = Color(35, 60, 88, 255),
		},
		console = {
			color = Color(30, 30, 60, 255),
		},
		cabinintdoor = {
			color = Color(255, 255, 255, 255),
		},
		doubledoors = {
			color = Color(35, 35, 35, 255),
		},
		seats = {
			color = Color(55, 95, 125, 255),
		},
		display = {
			color = Color(230, 155, 10),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "sand_shore", {
	button = {
		title = "Sand Shore",
		pieces = {
			Color(255, 230, 160, 255),
			Color(255, 255, 255, 255),
			Color(35, 35, 35, 255),
		},
	},
	theme = {
		primary = {
			color = Color(255, 230, 160, 255),
		},
		secondary = {
			color = Color(255, 255, 255, 255),
		},
		console = {
			color = Color(30, 30, 60, 255),
		},
		cabinintdoor = {
			color = Color(255, 255, 255, 255),
		},
		doubledoors = {
			color = Color(35, 35, 35, 255),
		},
		seats = {
			color = Color(128, 64, 64, 255),
		},
		display = {
			color = Color(230, 155, 10),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "crystal_breeze", {
	button = {
		title = "Crystal Breeze",
		pieces = {
			Color(160, 207, 255),
			Color(255, 255, 255, 255),
			Color(130, 162, 196),
		},
	},
	theme = {
		primary = {
			color = Color(160, 207, 255),
		},
		secondary = {
			color = Color(255, 255, 255, 255),
		},
		console = {
			color = Color(30, 30, 60, 255),
		},
		cabinintdoor = {
			color = Color(255, 255, 255, 255),
		},
		doubledoors = {
			color = Color(130, 162, 196),
		},
		seats = {
			color = Color(0, 160, 255, 255),
		},
		display = {
			color = Color(230, 155, 10),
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
			Color(35, 35, 35, 255),
		},
	},
	theme = {
		primary = {
			color = "playerMainColor",
		},
		secondary = {
			color = "playerWeaponColor",
		},
		console = {
			color = Color(30, 30, 60, 255),
		},
		cabinintdoor = {
			color = Color(255, 255, 255, 255),
		},
		doubledoors = {
			color = Color(35, 35, 35, 255),
		},
		seats = {
			color = Color(100, 100, 100, 255),
		},
		display = {
			color = Color(230, 155, 10),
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
				color = Color(255, 220, 125, 255),
			},
			{
				color = Color(125, 0, 0, 255),
			},
			{
				color = Color(50, 50, 50, 255),
			},
			{
				color = Color(255, 230, 160, 255),
			},
			{
				color = Color(160, 207, 255),
			},
		},
	},
	theme = {},
})

return true


