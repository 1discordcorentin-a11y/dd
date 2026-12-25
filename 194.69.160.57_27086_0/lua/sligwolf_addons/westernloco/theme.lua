-- oink.industries
-- lua source: lua/sligwolf_addons/westernloco/theme.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

local CONSTANTS = SligWolf_Addons.Constants

SLIGWOLF_ADDON:ThemeAddMap("train26", {
	["ROOT"] = {
		color = "body",
		bodygroups = "void",
	},
	["AnimatedWheel"] = {
		color = "smallwheels",
	},
	["Animatable_WhistleModel"] = {
		color = "details",
	},
	["Animatable_Bell"] = {
		color = "details",
	},
	["Animatable_Brake"] = {
		color = "brake",
	},
	["AnimatedWheel_Big"] = {
		color = "bigwheels",
	},
	["AnimatedWheel_Big/Decor_Cylinders"] = {
		color = "rods",
	},
	["Bogie_Front"] = {
		color = "bogie",
	},
	["Bogie_Front/AnimatedWheel"] = {
		color = "smallwheels",
	},
	["Decor_Part"] = {
		color = "details",
	},
	["Decor_Cabin"] = {
		color = "cabin",
	},
	["Decor_CowCatcher"] = {
		color = "cowcatcher",
	},
	["Decor_Lamp"] = {
		color = "lamp",
	},
	["Decor_CabinPipes"] = {
		color = "pipes",
	},
	["Decor_CabinValves"] = {
		color = "cabinvalves",
	},
	["Decor_DecoPipes"] = {
		color = "pipes",
	},
	["Decor_CounterCaps"] = {
		color = "pipes",
	},
	["Decor_Handrails"] = {
		color = "handrails",
	},
	["Prop_Tender"] = {
		color = "body",
	},
	["Prop_Tender/Decor_Part"] = {
		color = "details",
	},
	["Prop_Tender/Decor_Bogies"] = {
		color = "bogie",
	},
	["Prop_Tender/Decor_WheelHolder"] = {
		color = "rods",
	},
	["Prop_Tender/AnimatedWheel_Front"] = {
		color = "smallwheels",
	},
	["Prop_Tender/AnimatedWheel_Back"] = {
		color = "smallwheels",
	},
	["SeatGroup"] = {
		color = "seat",
	},
})

SLIGWOLF_ADDON:ThemeAddMap("train13", {
	["ROOT"] = {
		color = "body",
		bodygroups = "void",
	},
	["Animatable_Bell"] = {
		color = "bell_wl13",
	},
	["AnimatedWheel_Big"] = {
		color = "wheels_wl13",
	},
	["AnimatedWheel_Small"] = {
		color = "wheels_wl13",
	},
	["AnimatedWheel"] = {
		color = "wheels_wl13",
	},
	["Decor_Part"] = {
		color = "decor_wl13",
	},
	["Decor_TenderPart"] = {
		color = "bell_wl13",
	},
	["SeatGroup"] = {
		color = "body",
	},
})

SLIGWOLF_ADDON:ThemeAddMap("wagon", {
	["ROOT"] = {
		color = "body",
		bodygroups = "void",
	},
	["AnimatedWheel"] = {
		color = "wheels",
	},
	["Bogie01"] = {
		color = "decor",
	},
	["Bogie02"] = {
		color = "decor",
	},
	["Bogie01/AnimatedWheel"] = {
		color = "wheels",
	},
	["Bogie02/AnimatedWheel"] = {
		color = "wheels",
	},
	["Bogie01/Decor_Holder"] = {
		color = "decor",
	},
	["Bogie02/Decor_Holder"] = {
		color = "decor",
	},
	["Decor_Base"] = {
		color = "bottombody",
	},
	["Decor_Holder"] = {
		color = "body",
	},
	["Decor_Part"] = {
		color = "inside",
	},
	["Decor_Roof"] = {
		color = "decor",
	},
	["Decor_Inside"] = {
		color = "body",
	},
	["Door01"] = {
		color = "body",
		bodygroups = "void",
	},
	["Door02"] = {
		color = "body",
		bodygroups = "void",
	},
	["Door_Inside"] = {
		color = "decor",
		bodygroups = "void",
	},
	["Door03"] = {
		color = "body",
		bodygroups = "void",
	},
	["Door04"] = {
		color = "body",
		bodygroups = "void",
	},
	["Door05"] = {
		color = "body",
		bodygroups = "void",
	},
	["Door06"] = {
		color = "body",
		bodygroups = "void",
	},
	["SeatGroup"] = {
		color = "seat",
	},
})

SLIGWOLF_ADDON:ThemeAddMap("bogie", {
	["ROOT"] = {
		color = Color(35, 35, 35, 255),
	},
	["AnimatedWheel"] = {
		color = Color(70, 70, 70, 255),
	},
	["Decor_Holder"] = {
		color = Color(35, 35, 35, 255),
	},
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "general", {
	isDefault = true,
	button = {
		title = "The General",
		pieces = {
			Color(35, 35, 35, 255),
			Color(165, 0, 0, 255),
			Color(255, 225, 130, 255),
		},
	},
	theme = {
		primary = {
			color = Color(35, 35, 35, 255),
		},
		secondary = {
			color = Color(165, 0, 0, 255),
		},
		tertiary = {
			color = Color(130, 90, 75, 255),
		},
		quaternary = {
			color = Color(70, 70, 70, 255),
		},
		quinary = {
			color = Color(255, 225, 130, 255),
		},

		bell_wl13 = {
			color = "quinary",
		},
		bigwheels = {
			color = "secondary",
		},
		body = {
			color = "primary",
		},
		bottombody = {
			color = "secondary",
		},
		bogie = {
			color = "primary",
		},
		brake = {
			color = "primary",
		},
		cabin = {
			color = "secondary",
		},
		cabinvalves = {
			color = "secondary",
		},
		cowcatcher = {
			color = "secondary",
		},
		decor = {
			color = "secondary",
		},
		decor_wl13 = {
			color = "secondary",
		},
		details = {
			color = "quinary",
		},
		handrails = {
			color = "tertiary",
		},
		inside = {
			color = "quinary",
		},
		lamp = {
			color = "primary",
		},
		pipes = {
			color = "tertiary",
		},
		rods = {
			color = Color(145, 145, 145, 255),
		},
		seat = {
			color = "quaternary",
		},
		smallwheels = {
			color = "quaternary",
		},
		wheels = {
			color = "quaternary",
		},
		wheels_wl13 = {
			color = "secondary",
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "lieutenant", {
	button = {
		title = "The Lieutenant",
		pieces = {
			Color(35, 60, 88, 255),
			Color(185, 135, 0, 255),
			Color(35, 35, 35, 255),
		},
	},
	theme = {
		primary = {
			color = Color(35, 60, 88, 255),
		},
		secondary = {
			color = Color(35, 35, 35, 255),
		},
		tertiary = {
			color = Color(185, 135, 0, 255),
		},
		quaternary = {
			color = Color(70, 70, 70, 255),
		},
		quinary = {
			color = Color(255, 225, 130, 255),
		},

		bell_wl13 = {
			color = "tertiary",
		},
		bigwheels = {
			color = "quaternary",
		},
		body = {
			color = "primary",
		},
		bottombody = {
			color = "secondary",
		},
		bogie = {
			color = "secondary",
		},
		brake = {
			color = "tertiary",
		},
		cabin = {
			color = "secondary",
		},
		cabinvalves = {
			color = Color(165, 0, 0, 255),
		},
		cowcatcher = {
			color = "secondary",
		},
		decor = {
			color = "secondary",
		},
		decor_wl13 = {
			color = "tertiary",
		},
		details = {
			color = "tertiary",
		},
		handrails = {
			color = "secondary",
		},
		inside = {
			color = "quinary",
		},
		lamp = {
			color = "secondary",
		},
		pipes = {
			color = "tertiary",
		},
		rods = {
			color = Color(145, 145, 145, 255),
		},
		seat = {
			color = "quaternary",
		},
		smallwheels = {
			color = "secondary",
		},
		wheels = {
			color = "quaternary",
		},
		wheels_wl13 = {
			color = "tertiary",
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "colonel", {
	button = {
		title = "The Colonel",
		pieces = {
			Color(0, 50, 10, 255),
			Color(35, 35, 35, 255),
			Color(255, 225, 130, 255),
		},
	},
	theme = {
		primary = {
			color = Color(0, 50, 10, 255),
		},
		secondary = {
			color = Color(35, 35, 35, 255),
		},
		tertiary = {
			color = Color(145, 145, 145, 255),
		},
		quaternary = {
			color = Color(70, 70, 70, 255),
		},
		quinary = {
			color = Color(255, 225, 130, 255),
		},

		bell_wl13 = {
			color = "quinary",
		},
		bigwheels = {
			color = "secondary",
		},
		body = {
			color = "primary",
		},
		bottombody = {
			color = "secondary",
		},
		bogie = {
			color = "secondary",
		},
		brake = {
			color = "tertiary",
		},
		cabin = {
			color = "secondary",
		},
		cabinvalves = {
			color = "secondary",
		},
		cowcatcher = {
			color = Color(0, 30, 5, 255),
		},
		decor = {
			color = "secondary",
		},
		decor_wl13 = {
			color = "primary",
		},
		details = {
			color = "quinary",
		},
		handrails = {
			color = "tertiary",
		},
		inside = {
			color = "quinary",
		},
		lamp = {
			color = "secondary",
		},
		pipes = {
			color = "tertiary",
		},
		rods = {
			color = "tertiary",
		},
		seat = {
			color = "quaternary",
		},
		smallwheels = {
			color = "secondary",
		},
		wheels = {
			color = "quaternary",
		},
		wheels_wl13 = {
			color = Color(165, 0, 0, 255),
		},
	}
})

SLIGWOLF_ADDON:ThemeAddConfig("vehicle", "major", {
	button = {
		title = "The Major",
		pieces = {
			Color(255, 220, 125, 255),
			Color(35, 35, 35, 255),
			Color(70, 70, 70, 255),
		},
	},
	theme = {
		primary = {
			color = Color(255, 220, 125, 255),
		},
		secondary = {
			color = Color(35, 35, 35, 255),
		},
		tertiary = {
			color = Color(70, 70, 70, 255),
		},
		quaternary = {
			color = Color(255, 225, 130, 255),
		},

		bell_wl13 = {
			color = "secondary",
		},
		bigwheels = {
			color = "tertiary",
		},
		body = {
			color = "primary",
		},
		bottombody = {
			color = "secondary",
		},
		bogie = {
			color = "secondary",
		},
		brake = {
			color = "secondary",
		},
		cabin = {
			color = "secondary",
		},
		cabinvalves = {
			color = Color(165, 0, 0, 255),
		},
		cowcatcher = {
			color = "secondary",
		},
		decor = {
			color = "secondary",
		},
		decor_wl13 = {
			color = "secondary",
		},
		details = {
			color = "secondary",
		},
		handrails = {
			color = "secondary",
		},
		inside = {
			color = "quaternary",
		},
		lamp = {
			color = "secondary",
		},
		pipes = {
			color = "secondary",
		},
		rods = {
			color = Color(145, 145, 145, 255),
		},
		seat = {
			color = "quaternary",
		},
		smallwheels = {
			color = "tertiary",
		},
		wheels = {
			color = "tertiary",
		},
		wheels_wl13 = {
			color = "secondary",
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
		tertiary = {
			color = Color(35, 35, 35, 255),
		},
		quaternary = {
			color = Color(70, 70, 70, 255),
		},
		quinary = {
			color = Color(255, 225, 130, 255),
		},

		bell_wl13 = {
			color = "tertiary",
		},
		bigwheels = {
			color = "tertiary",
		},
		body = {
			color = "primary",
		},
		bottombody = {
			color = "secondary",
		},
		bogie = {
			color = "tertiary",
		},
		brake = {
			color = "secondary",
		},
		cabin = {
			color = "tertiary",
		},
		cabinvalves = {
			color = "secondary",
		},
		cowcatcher = {
			color = "secondary",
		},
		decor = {
			color = "tertiary",
		},
		decor_wl13 = {
			color = "secondary",
		},
		details = {
			color = "tertiary",
		},
		handrails = {
			color = "tertiary",
		},
		inside = {
			color = "quinary",
		},
		lamp = {
			color = "tertiary",
		},
		pipes = {
			color = "secondary",
		},
		rods = {
			color = Color(145, 145, 145, 255),
		},
		seat = {
			color = "quaternary",
		},
		smallwheels = {
			color = "quaternary",
		},
		wheels = {
			color = "quaternary",
		},
		wheels_wl13 = {
			color = "tertiary",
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
				color = Color(35, 35, 35, 255),
			},
			{
				color = Color(35, 60, 88, 255),
			},
			{
				color = Color(0, 50, 10, 255),
			},
			{
				color = Color(255, 220, 125, 255),
			},
		},
	},
	theme = {},
})

return true


