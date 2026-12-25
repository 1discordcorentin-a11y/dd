-- oink.industries
-- lua source: lua/sligwolf_addons/dieselemd/theme.lua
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
	["Door01"] = {
		color = "primary",
	},
	["Door02"] = {
		color = "primary",
	},
	["Display_FrontRight"] = {
		color = "display",
	},
	["Display_FrontLeft"] = {
		color = "display",
	},
	["Display_SideRight"] = {
		color = "display",
	},
	["Display_SideLeft"] = {
		color = "display",
	},
	["Display_BackRight"] = {
		color = "display",
	},
	["Display_BackLeft"] = {
		color = "display",
	},
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "canyon_orange", {
	isDefault = true,
	button = {
		title = "Canyon Orange",
		pieces = {
			Color(255, 95, 0, 255),
		},
	},
	theme = {
		primary = {
			color = Color(255, 95, 0, 255),
		},
		display = {
			color = Color(255, 255, 255, 255),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "marine_blue", {
	button = {
		title = "Marine Blue",
		pieces = {
			Color(35, 60, 88, 255),
		},
	},
	theme = {
		primary = {
			color = Color(35, 60, 88, 255),
		},
		display = {
			color = Color(255, 255, 255, 255),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "moss_green", {
	button = {
		title = "Moss Green",
		pieces = {
			Color(0, 125, 30, 255),
		},
	},
	theme = {
		primary = {
			color = Color(0, 125, 30, 255),
		},
		display = {
			color = Color(255, 255, 255, 255),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "slate_grey", {
	button = {
		title = "Slate Grey",
		pieces = {
			Color(50, 50, 50, 255),
		},
	},
	theme = {
		primary = {
			color = Color(50, 50, 50, 255),
		},
		display = {
			color = Color(255, 255, 255, 255),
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
		},
	},
	theme = {
		primary = {
			color = "playerMainColor",
		},
		display = {
			color = "playerWeaponColor",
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
				color = Color(255, 95, 0, 255),
			},
			{
				color = Color(35, 60, 88, 255),
			},
			{
				color = Color(0, 125, 30, 255),
			},
			{
				color = Color(50, 50, 50, 255),
			},
		},
	},
	theme = {},
})

return true


