-- oink.industries
-- lua source: lua/sligwolf_addons/cranetrain/theme.lua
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
	["AnimatedWheel"] = {
		color = "primary",
	},
})

SLIGWOLF_ADDON:ThemeAddMap("crane", {
	["ROOT"] = {
		color = "primary",
		bodygroups = "void",
	},
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "marine_blue", {
	isDefault = true,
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
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "wine_red", {
	button = {
		title = "Wine Red",
		pieces = {
			Color(125, 0, 0, 255),
		},
	},
	theme = {
		primary = {
			color = Color(125, 0, 0, 255),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "sunny_yellow", {
	button = {
		title = "Sunny Yellow",
		pieces = {
			Color(255, 190, 0, 255),
		},
	},
	theme = {
		primary = {
			color = Color(255, 190, 0, 255),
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
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "random", {
	isRandom = true,
	button = {
		title = "Random",
		overlayMaterial = CONSTANTS.matPngRandomBlack,
		pieces = {
			{
				color = Color(35, 60, 88, 255),
			},
			{
				color = Color(125, 0, 0, 255),
			},
			{
				color = Color(255, 190, 0, 255),
			},
		},
	},
	theme = {},
})

return true


