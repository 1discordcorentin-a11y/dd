-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/biomes/shared/config.lua
Aeris.Biomes = Aeris.Biomes or {}

local AERIS = {
	Craters = {
		{pos = Vector(3600, 8300, -294), radius = 400, rim = 720, size = 3.2},
		{pos = Vector(7900, 4550, -2554), radius = 420, rim = 120, size = 1.8},
		{pos = Vector(-2893, 8406, -2571), radius = 380, rim = 215, size = 1.6},
		{pos = Vector(-3689, 10489, -2670), radius = 380, rim = 215, size = 1.6},
		{pos = Vector(4691, 3317, -2681), radius = 230, rim = 170, size = 1.3},
		{pos = Vector(-4629, 6752, -2684), radius = 230, rim = 170, size = 1.3},
		{pos = Vector(4378, 12145, -2459), radius = 230, rim = 170, size = 1.3},
		{pos = Vector(-8095, 11948, -2600), radius = 230, rim = 170, size = 1.3},
		{pos = Vector(-401, 6940, -2564), radius = 230, rim = 170, size = 1.3},
		{pos = Vector(1417, 4582, -2547), radius = 120, rim = 120, size = 1},
		{pos = Vector(9682, 5822, -2036), radius = 120, rim = 125, size = 1},
		{pos = Vector(-5193, 11239, -2795), radius = 120, rim = 120, size = 1},
		{pos = Vector(1796, 12483, -2568), radius = 120, rim = 110, size = 1},
		{pos = Vector(7703, 12300, -2580), radius = 120, rim = 120, size = 1},
		{pos = Vector(8158, 6662, -2477), radius = 120, rim = 120, size = 1},
		{pos = Vector(-9836, 11985, -2557), radius = 120, rim = 115, size = 1},
		{pos = Vector(-9291, 10222, -2509), radius = 120, rim = 110, size = 1},
		{pos = Vector(1421, 2849, -2505), radius = 150, rim = 360, size = 1.1},
		{pos = Vector(-257, 11368, -2862), radius = 150, rim = 350, size = 1.1},
		{pos = Vector(9379, 9015, -2939), radius = 150, rim = 370, size = 1.1},
		{pos = Vector(-27, 2643, -2948), radius = 150, rim = 285, size = 1.1},
		{pos = Vector(8120, 10459, -2872), radius = 150, rim = 360, size = 1.1},
	},
	Vents = {
		Vector(-4838, 3488, -2290),
		Vector(-6232, 5035, -2616),
		Vector(-624, 3909, -2538),
		Vector(9390, 10753, -2597),
		Vector(245, 5500, -2579),
		Vector(-9690, 6850, -2622),
	},
	Caves = {
		{pos = Vector(9600, 3000, -7560), dir = Vector(0, -1, 0)},
		{pos = Vector(1560, -9601, -7590), dir = Vector(1, 0, 0)},
		{pos = Vector(10680, -4224, -7550), dir = Vector(-1, 0, 0)},
	},
	Cliffs = {
		{pos = Vector(9456, -8112, -6831), dir = Vector(0, -1, 0)},
		{pos = Vector(10800, 1008, -6873), dir = Vector(0, -1, 0)},
		{pos = Vector(3120, -3984, -6905), dir = Vector(0, 1, 0)},
		{pos = Vector(8112, 2448, -6835), dir = Vector(0, 1, 0)},
		{pos = Vector(8016, -720, -6845), dir = Vector(0, -1, 0)},
		{pos = Vector(11376, -1392, -6866), dir = Vector(0, -1, 0)},
		{pos = Vector(8112, -11568, -6884), dir = Vector(0, 1, 0)},
		{pos = Vector(5712, -11856, -6743), dir = Vector(0, 1, 0)},
		{pos = Vector(1008, -3696, -7032), dir = Vector(1, 0, 0)},
		{pos = Vector(10128, -11760, -6914), dir = Vector(-1, 0, 0)},
		{pos = Vector(12144, -6384, -6834), dir = Vector(0, 1, 0)},
		{pos = Vector(7248, -9264, -6779), dir = Vector(-1, 0, 0)},
		{pos = Vector(1968, -8784, -6884), dir = Vector(0, -1, 0)},
		{pos = Vector(1776, -6672, -6800), dir = Vector(0, 1, 0)},
		{pos = Vector(816, -12528, -6684), dir = Vector(1, 0, 0)},
		{pos = Vector(2736, -11664, -7027), dir = Vector(-1, 0, 0)},
		{pos = Vector(4464, -5136, -7092), dir = Vector(1, 0, 0)},
		{pos = Vector(5232, 240, -7095), dir = Vector(1, 0, 0)},
		{pos = Vector(11856, 3888, -6889), dir = Vector(0, -1, 0)},
		{pos = Vector(12720, 432, -6656), dir = Vector(-1, 0, 0)},
		{pos = Vector(8112, -6864, -7055), dir = Vector(1, 0, 0)},
		{pos = Vector(3888, 1392, -6845), dir = Vector(0, -1, 0)},
		{pos = Vector(8784, 816, -6982), dir = Vector(1, 0, 0)},
		{pos = Vector(3600, -1200, -7144), dir = Vector(-1, 0, 0)},
	},
	Dunes = {
		{pos = Vector(8436, -5836, -2680), orbit = 400},
		{pos = Vector(6408, -10300, -2608), orbit = 320},
		{pos = Vector(7644, -8116, -2698), orbit = 320},
		{pos = Vector(3136, -9564, -2636), orbit = 480},
		{pos = Vector(4616, -8084, -2538), orbit = 240},
		{pos = Vector(5540, -1996, -2760), orbit = 320},
		{pos = Vector(7644, 320, -2657), orbit = 480},
		{pos = Vector(6352, 676, -2578), orbit = 240},
	},
}

local SMALL_FLOWER = {Vector(3.5, 3.6, 25.6), Vector(4.3, -3.6, 20.2), Vector(-5.7, 3.8, 20)}
local BIG_FLOWER = {Vector(5.2, 5.4, 38.4), Vector(6.4, -5.4, 30.3), Vector(-8.5, 5.7, 30)}
local WIDE_FLOWER = {Vector(14.7, -1.9, 29.2), Vector(0.2, 8.9, 28.8), Vector(-16.5, 15, 26.6)}

Aeris.Biomes.Config = {
	Maps = {
		rp_aeris_v1 = AERIS,
		rp_aeris_v2 = AERIS,
		rp_aeris_test = AERIS,
	},
	LowestZ = -8800,
	MaxParticles = 480,
	FadeTime = 3,
	Butterflies = {
		Count = 28,
		MinSize = 2.4,
		MaxSize = 3.6,
		Speed = 48,
		RestChance = 0.3,
		MinRest = 5,
		MaxRest = 12,
		ViewDistance = 1000,
		Perches = {
			["models/aeris/nature/fleur_01.mdl"] = SMALL_FLOWER,
			["models/aeris/nature/fleur_02.mdl"] = BIG_FLOWER,
			["models/aeris/nature/fleur_03.mdl"] = WIDE_FLOWER,
			["models/aeris/nature/fleur_04.mdl"] = BIG_FLOWER,
			["models/aeris/nature/fleur_05.mdl"] = WIDE_FLOWER,
		},
	},
	Eruption = {
		MinDelay = 120,
		MaxDelay = 240,
		CheckDelay = 10,
		LeadTime = 1,
		Warning = 7,
		Burst = 13,
		Duration = 36,
		ViewDistance = 8000,
		MinDistance = 900,
		MaxDistance = 5500,
		CombatDistance = 1500,
		MaxBombs = 14,
		TerrainMargin = 200,
	},
}

Aeris.Biomes.Map = Aeris.Biomes.Config.Maps[game.GetMap()]

