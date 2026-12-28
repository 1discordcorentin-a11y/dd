-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/bushes/shared/config.lua
Aeris.Bushes.Config = {
	Reach = 45,
	MaxHeightGap = 90,
	AimRange = 260,
	MoveTolerance = 12,
	CheckInterval = 0.2,
	RustleInterval = 1.2,

	SearchTime = 4,
	EmptyTime = 1200,
	RetryDelay = 0.5,
	FindChance = 0.45,

	Loot = {
		{class = "oran", weight = 6, min = 1, max = 2},
		{class = "pecha", weight = 5, min = 1, max = 2},
		{class = "cheri", weight = 5, min = 1, max = 2},
		{class = "razz", weight = 5, min = 1, max = 2},
		{class = "rawst", weight = 4, min = 1, max = 1},
		{class = "nanab", weight = 4, min = 1, max = 1},
		{class = "sitrus", weight = 1, min = 1, max = 1}
	},

	Models = {
		["models/aeris/nature/buisson_01.mdl"] = {radius = 100, height = 100},
		["models/aeris/nature/buisson_02.mdl"] = {radius = 58, height = 78},
		["models/aeris/nature/buisson_03.mdl"] = {radius = 38, height = 62},
		["models/aeris/nature/buisson_petit_01.mdl"] = {radius = 50, height = 52},
		["models/aeris/nature/buisson_grand_01.mdl"] = {radius = 68, height = 70},
		["models/aeris/etage2/buisson_sec_epineux.mdl"] = {radius = 29, height = 35},
		["models/aeris/etage2/buisson_sec_etale.mdl"] = {radius = 33, height = 46},
		["models/pokemon/swamp/bush_01.mdl"] = {radius = 30, height = 35},
		["models/pokemon/swamp/bush_02.mdl"] = {radius = 36, height = 25}
	}
}

