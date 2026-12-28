-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/current/shared/config.lua
Aeris.Current = Aeris.Current or {}

local PLAINE = {
	level = -8192,
	depth = 500,
	path = {
		{x = -2357, y = -4178, width = 420, speed = 170},
		{x = -2650, y = -4500, width = 480, speed = 130},
		{x = -2850, y = -4800, width = 500, speed = 90},
		{x = -3250, y = -5200, width = 520, speed = 75},
		{x = -3750, y = -5600, width = 560, speed = 75},
		{x = -4500, y = -6000, width = 600, speed = 75},
		{x = -5450, y = -6400, width = 580, speed = 75},
		{x = -5850, y = -6800, width = 540, speed = 75},
		{x = -6350, y = -7200, width = 540, speed = 75},
		{x = -6850, y = -7600, width = 540, speed = 75},
		{x = -7400, y = -8000, width = 560, speed = 75},
		{x = -8000, y = -8400, width = 580, speed = 70},
		{x = -8500, y = -8750, width = 800, speed = 45},
		{x = -9300, y = -9350, width = 1200, speed = 0},
	},
}

Aeris.Current.Config = {
	Rivers = {
		rp_aeris_v1 = PLAINE,
		rp_aeris_v2 = PLAINE,
		rp_aeris_test = PLAINE,
	},
	SwimLevel = 2,
	LeavesCount = 260,
	LeavesDistance = 3000,
}

