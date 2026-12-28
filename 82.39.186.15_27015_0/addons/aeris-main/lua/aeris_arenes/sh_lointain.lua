-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/sh_lointain.lua
AerisArenes.FAR = {
	Border = 14632,
	Columns = 256,
	Rings = {
		-14632, -12600, -10800, -9200, -7700, -6300, -5000, -4000, -3000, -2000, -1000, -240,
		0, 500, 1100, 1900, 2900, 4200, 5800, 7800, 10200, 13200,
		16800, 21000, 26000, 32000, 39000, 48000, 60000, 76000, 400000
	},
	MapView = 8700,
	Join = 5000,
	Rise = 11000,
	FadeStart = 34000,
	FadeEnd = 74000,
	TextureSize = 2048,
	SeaZ = -3008,
	SeaBed = -420,
	SeaBedSlope = 0.02,
	SeaRings = {0, 8000, 14500, 16000, 20000, 28000, 45000, 80000, 160000, 300000},
	SeaColor = Color(9, 78, 140),
	SeaCells = {
		{size = 420, color = Vector(1, 1, 1), rate = 0.016, angle = 28},
		{size = 591.6, color = Vector(1, 1, 1), rate = 0.011, angle = 205}
	},
	SeaCellsFade = 16000,
	SeaHaze = Color(176, 222, 244),
	SeaHazeStart = 9000,
	SeaHazeEnd = 160000,
	Floors = {
		{base = -8000, grid = "BIOMES", top = -4200, backdrop = Color(120, 125, 115), biomes = {"plaine", "glace", "roche"}},
		{base = -2700, grid = "BIOMES_UPPER", top = 800, sea = true, biomes = {"ocean", "volcan", "desert"}}
	},
	Biomes = {
		plaine = {
			letter = "P",
			shape = "hills",
			height = 5200,
			size = 8000,
			ground = "aeris/biomes/v6_herbe",
			cliff = "aeris/biomes/v6_falaise_net",
			slope = {0.3, 0.6}
		},
		glace = {
			letter = "G",
			shape = "peaks",
			height = 7800,
			size = 12000,
			ground = "aeris/biomes/v6_neige",
			cliff = "aeris/biomes/v6_neige_falaise_net",
			slope = {0.12, 0.35}
		},
		roche = {
			letter = "R",
			shape = "mesas",
			height = 4200,
			size = 9000,
			ground = "aeris/biomes/v6_roc_sol",
			cliff = "aeris/biomes/v6_roc_falaise_net",
			slope = {0.06, 0.25}
		},
		volcan = {
			letter = "V",
			shape = "peaks",
			height = 4200,
			size = 9000,
			ground = "aeris/etage2/volcan_sol",
			cliff = "aeris/etage2/volcan_falaise_net",
			slope = {0.15, 0.4}
		},
		desert = {
			letter = "D",
			shape = "dunes",
			height = 1500,
			size = 6000,
			ground = "aeris/etage2/desert_sable",
			cliff = "aeris/etage2/desert_falaise_net",
			slope = {0.45, 0.8}
		},
		ocean = {letter = "O", shape = "sea", ground = "aeris/etage2/ocean_sable"}
	}
}

