-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/biome_food/shared/config.lua
Aeris.BiomeFood.Config = {
	CheckInterval = 10,
	DropChance = 0.35,
	CellSize = 1200,
	MaxPerCell = 3,
	MaxActive = 60,
	TreeDelay = 600,

	LandingTries = 4,
	MaxFall = 700,
	MinFlatness = 0.75,

	Drops = {
		iles = {palm = "coconut"},
		desert = {palm = "coconut", cactus = "petaya"},
		roche = {palm = "coconut", cactus = "charti"},
		plaine = {palm = "coconut", berryTree = "leppa", oak = "chesto"},
		glace = {pine = "yache"}
	},

	KindNames = {
		palm = "les palmiers",
		cactus = "les cactus",
		berryTree = "les arbres à baies",
		oak = "les grands arbres",
		pine = "les sapins"
	},

	Trees = {
		["models/aeris/nature/arbre_grand_02.mdl"] = {
			kind = "palm", fruit = Vector(3, -15, 385), minRadius = 22, maxRadius = 42
		},
		["models/aeris/nature/arbre_grand_03.mdl"] = {
			kind = "palm", fruit = Vector(-57, 104, 330), minRadius = 22, maxRadius = 42
		},
		["models/aeris/nature/arbre_grand_04.mdl"] = {
			kind = "palm", fruit = Vector(36, -70, 280), minRadius = 22, maxRadius = 42
		},
		["models/aeris/nature/arbre_petit_02.mdl"] = {
			kind = "palm", fruit = Vector(0, -11, 238), minRadius = 18, maxRadius = 34
		},
		["models/aeris/nature/arbre_05.mdl"] = {
			kind = "berryTree", fruit = Vector(0, 0, 90), minRadius = 45, maxRadius = 75
		},
		["models/aeris/nature/arbre_grand_01.mdl"] = {
			kind = "berryTree", fruit = Vector(0, 0, 90), minRadius = 45, maxRadius = 75
		},
		["models/aeris/nature/arbre_01.mdl"] = {
			kind = "oak", fruit = Vector(0, 0, 130), minRadius = 90, maxRadius = 200
		},
		["models/aeris/nature/arbre_02.mdl"] = {
			kind = "oak", fruit = Vector(0, 0, 130), minRadius = 60, maxRadius = 150
		},
		["models/aeris/nature/arbre_04.mdl"] = {
			kind = "oak", fruit = Vector(0, 0, 170), minRadius = 110, maxRadius = 280
		},
		["models/aeris/nature/arbre_07.mdl"] = {
			kind = "oak", fruit = Vector(0, 0, 90), minRadius = 40, maxRadius = 90
		},
		["models/aeris/nature/cactus_01.mdl"] = {
			kind = "cactus", fruit = Vector(0, 0, 60), minRadius = 24, maxRadius = 34
		},
		["models/aeris/nature/cactus_02.mdl"] = {
			kind = "cactus", fruit = Vector(0, 0, 60), minRadius = 24, maxRadius = 34
		},
		["models/aeris/nature/cactus_03.mdl"] = {
			kind = "cactus", fruit = Vector(0, 0, 60), minRadius = 38, maxRadius = 46
		},
		["models/aeris/nature/cactus_06.mdl"] = {
			kind = "cactus", fruit = Vector(8, 0, 100), minRadius = 44, maxRadius = 56
		},
		["models/aeris/nature/cactus_07.mdl"] = {
			kind = "cactus", fruit = Vector(0, 0, 110), minRadius = 46, maxRadius = 58
		},
		["models/props_foliage/tree_pine_extrasmall_snow.mdl"] = {
			kind = "pine", fruit = Vector(0, 0, 110), minRadius = 90, maxRadius = 130
		},
		["models/props_foliage/tree_pine_small_snow.mdl"] = {
			kind = "pine", fruit = Vector(0, 0, 150), minRadius = 130, maxRadius = 185
		}
	}
}

