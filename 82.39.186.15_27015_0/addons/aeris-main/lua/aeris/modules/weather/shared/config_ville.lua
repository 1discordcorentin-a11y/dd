-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/shared/config_ville.lua
if not AerisArenes.CITY then return end

local LAMPS = Aeris.Weather.Config.Lights.Lamps
LAMPS["models/aeris/ville/lampadaire.mdl"] = nil
LAMPS["models/aeris/ville/lampadaire_double.mdl"] = nil

Aeris.Weather.Config.City = {
	SectorSize = 1800,
	CourtSize = 600,
	CourtReach = 1350,
	BuildBudget = 0.0015,
	RefreshDelay = 0.6,
	StaleHours = 0.35,
	DuskBoost = 3,
	Strength = 2,
	Grade = 0.35,
	Kinds = {
		home = {
			gain = 0.95,
			frame = 0.34,
			share = {
				{20.5, 0}, {21, 0.2}, {21.7, 0.42}, {23, 0.46}, {24.3, 0.32}, {25.5, 0.18},
				{27, 0.1}, {28.5, 0.12}, {29.5, 0.24}, {30.5, 0.1}
			}
		},
		shop = {
			gain = 1,
			frame = 0.4,
			pool = 0.75,
			tint = Color(222, 148, 64),
			share = {{20.5, 0}, {20.8, 1}, {23, 0.95}, {24, 0.6}, {25, 0.35}, {29, 0.25}, {30, 0.6}, {30.5, 0.6}}
		},
		always = {
			gain = 1,
			frame = 0.3,
			pool = 0.45,
			tint = Color(214, 148, 72),
			share = {{20.5, 1}, {30.5, 1}}
		}
	},
	Neighbours = 0.55,
	Wander = 0.08,
	Tints = {
		{Color(214, 132, 48), 6},
		{Color(222, 154, 74), 5},
		{Color(206, 104, 28), 4},
		{Color(226, 178, 112), 3},
		{Color(210, 92, 46), 1},
		{Color(112, 146, 214), 1}
	},
	Frame = {MinSize = 16, MaxSize = 420},
	Pool = {MaxHeight = 150, MinWidth = 40, Side = 90, Reach = 150, Lift = 1.5, Glow = 0.65, Light = 3.2},
	Wall = {Reach = 280, Size = 230, Strength = 1},
	Uplights = {
		Spacing = 210,
		Width = 135,
		Height = 420,
		Strength = 0.78,
		Color = Color(255, 192, 116),
		Models = {
			"models/aeris/ville/za/cityhall.mdl",
			"models/aeris/ville/za/museum.mdl",
			"models/aeris/ville/za/miare_station.mdl",
			"models/aeris/ville/za/bank.mdl",
			"models/aeris/ville/za/hotelz.mdl",
			"models/aeris/ville/za/rouge_tower.mdl",
			"models/aeris/ville/za/hotel_surreal.mdl",
			"models/aeris/ville/za/platane_lab.mdl",
			"models/aeris/ville/plateau/rempart_porte.mdl",
			"models/aeris/ville/lieux/casino_murs.mdl"
		}
	},
	Lamps = {
		["models/aeris/ville/lampadaire.mdl"] = {
			lights = {Vector(0, 0, 158)},
			halo = 210,
			range = 340,
			strength = 0.72,
			cone = 190
		},
		["models/aeris/ville/lampadaire_double.mdl"] = {
			lights = {Vector(0, -34, 168), Vector(0, 34, 168)},
			halo = 190,
			range = 400,
			strength = 0.78,
			cone = 190
		},
		["models/aeris/ville/halles.mdl"] = {
			lights = {Vector(0, -290, 236), Vector(0, 0, 236), Vector(0, 290, 236)},
			isWide = true,
			halo = 120,
			range = 330,
			strength = 0.9,
			cone = 240
		},
		["models/aeris/ville/lieux/casino_entree.mdl"] = {
			lights = {Vector(560, -170, 150), Vector(600, 0, 150), Vector(560, 170, 150)},
			isWide = true,
			range = 270,
			strength = 0.7
		}
	},
	LampColor = Color(255, 194, 126),
	LampDistance = 6400,
	LampFade = 5000,
	Halo = {Strength = 0.75, Pull = 26},
	Cones = {Distance = 2200, Fade = 1300, Strength = 0.95, Lift = 6},
	Searchlights = {
		arene_rouge = {
			color = Color(255, 128, 96),
			strength = 0.42,
			width = 700,
			length = 2500,
			lights = {Vector(-1050, -760, 330), Vector(-1050, 760, 330), Vector(1050, -760, 330), Vector(1050, 760, 330)}
		},
		arene_bleue = {
			color = Color(112, 164, 255),
			strength = 0.42,
			width = 700,
			length = 2500,
			lights = {Vector(-1050, -760, 330), Vector(-1050, 760, 330), Vector(1050, -760, 330), Vector(1050, 760, 330)}
		},
		casino = {
			color = Color(255, 206, 120),
			strength = 0.42,
			width = 640,
			length = 2400,
			lights = {Vector(380, -470, 512), Vector(380, 470, 512)}
		}
	},
	Sweep = {Lean = 24, Turn = 0.11, Sway = 9, Halo = 150},
	Bulbs = {
		Size = 13,
		Strength = 0.95,
		Color = Color(240, 170, 88),
		Models = {
			["models/aeris/ville/arene/arene_guirlandes.mdl"] = {
				"models/aeris/ville/arene/arene_accent",
				"models/aeris/ville/arene/arene_creme",
				"models/aeris/ville/arene/arene_second"
			},
			["models/aeris/ville/guirlande.mdl"] = {"models/aeris/ville/hauss/globe"}
		}
	},
	Ring = {
		Count = 90,
		Radius = 892,
		Height = -14,
		Size = 24,
		GapYaw = 270,
		Gap = 7,
		Washes = 45,
		WashWidth = 95,
		WashHeight = 260,
		WashStrength = 1
	},
	Trees = {
		Reach = 330,
		Falloff = 1.5,
		Strength = 1,
		Size = 260,
		Cell = 1500,
		Color = Color(255, 178, 100),
		Models = {
			["models/aeris/ville/arbre_tilleul.mdl"] = true,
			["models/aeris/ville/arbre_dore.mdl"] = true,
			["models/aeris/ville/arbre_platane.mdl"] = true
		}
	},
	Shafts = {
		Angles = Angle(50, 46, 0),
		Strength = 0.7,
		HighColor = Color(255, 232, 188),
		LowColor = Color(255, 186, 112),
		SunHeight = {0.2, 0.75},
		SunBehind = 0.45,
		Clouds = {0.2, 0.6},
		Near = {110, 480},
		Far = {2600, 4600},
		Slant = {0.3, 0.8},
		Breath = 0.25,
		BreathRate = 0.35,
		LowestZ = 6000,
		List = {
			{2100, -2625, 6405, 1150, 450},
			{-1260, -1785, 6405, 1150, 450},
			{-840, -1365, 6405, 1060, 450},
			{420, 3150, 6405, 1060, 450},
			{6195, 945, 6405, 1060, 450},
			{2835, -1890, 6405, 1060, 450},
			{1365, 4515, 6405, 960, 450},
			{-2310, 2730, 6405, 960, 450},
			{4200, 2730, 6405, 960, 450},
			{1575, -2940, 6405, 960, 450},
			{-3045, 3465, 6405, 960, 450},
			{-2625, 2205, 6405, 960, 450},
			{1260, 2205, 6405, 860, 255},
			{3675, 2415, 6405, 860, 255},
			{-3360, -4620, 6405, 760, 450},
			{3045, 1260, 6405, 760, 450},
			{-2940, -4200, 6405, 760, 450},
			{420, -1260, 6405, 760, 345},
			{735, -3150, 6405, 660, 450},
			{5670, 630, 6405, 660, 450},
			{-2100, -3045, 6405, 560, 450},
			{-945, 3675, 6434, 560, 450},
			{-2835, 1680, 6405, 560, 450},
			{-105, 3675, 6405, 560, 450},
			{3990, 1470, 6405, 560, 450},
			{-1680, 4515, 6405, 560, 450},
			{1260, -1785, 6405, 560, 345},
			{4830, 1785, 6405, 560, 255},
			{4830, 3675, 6405, 460, 450},
			{-2310, 4095, 6405, 460, 450},
			{-2415, -3570, 6405, 460, 450},
			{-5985, 1890, 6405, 460, 450},
			{3465, -945, 6405, 460, 450},
			{1995, 3675, 6405, 460, 450},
			{4305, 4515, 6405, 460, 345},
			{2835, 3045, 6405, 460, 345},
			{-1995, -1365, 6405, 460, 345},
			{-5355, 525, 6405, 460, 345},
			{-315, -3465, 6405, 460, 255},
			{4091, 3233, 6402, 463, 260},
			{-897, -4573, 6402, 444, 260},
			{2700, 5388, 6402, 444, 260},
			{6011, -2901, 6402, 463, 260},
			{5365, -3891, 6402, 444, 260},
			{3861, -5121, 6402, 444, 260},
			{1576, 5007, 6402, 463, 260},
			{-3742, -2839, 6402, 463, 260},
			{5572, -344, 6402, 523, 260},
			{2115, 1031, 6402, 444, 260},
			{-921, -6503, 6402, 463, 260},
			{1058, 5638, 6402, 523, 260},
			{2011, 5772, 6402, 444, 260},
			{-4298, -2607, 6402, 523, 260},
			{-1813, -4936, 6402, 444, 260},
			{-83, 1975, 6402, 444, 260},
			{1478, 139, 6402, 444, 260},
			{-4044, -22, 6402, 523, 260},
			{3197, 3641, 6402, 523, 260},
			{-5677, -3047, 6402, 463, 260},
			{-5184, -198, 6402, 523, 260},
			{361, 6440, 6402, 444, 260},
			{-6293, -1835, 6402, 444, 260},
			{1154, 1135, 6402, 444, 260},
			{1269, -504, 6402, 444, 260},
			{-5200, -3891, 6402, 444, 260},
			{1833, 670, 6402, 444, 260},
			{1213, -4719, 6402, 444, 260},
			{-6315, 1493, 6402, 463, 260},
			{4927, -37, 6402, 523, 260},
			{3694, -4517, 6402, 444, 260},
			{5157, 341, 6402, 463, 260},
			{233, -6614, 6402, 444, 260},
			{2834, 5839, 6402, 523, 260},
			{-3309, -2286, 6402, 523, 260},
			{-3602, -4971, 6402, 444, 260},
			{-1292, -5097, 6402, 444, 260},
			{2628, 1002, 6402, 444, 260},
			{-989, 1135, 6402, 444, 260},
			{2375, -6063, 6402, 444, 260},
			{3443, -5560, 6402, 463, 260},
			{-1597, -2212, 6402, 444, 260},
			{606, 1534, 6402, 444, 260},
			{3753, 3532, 6402, 463, 260},
			{-1313, 139, 6402, 444, 260},
			{-6022, -665, 6402, 523, 260},
			{-2601, 876, 6402, 444, 260},
			{6730, -687, 6402, 463, 260},
			{1213, -5139, 6402, 444, 260},
			{-6421, -30, 6402, 463, 260},
			{-3707, 5514, 6402, 444, 260},
			{1406, -6503, 6402, 463, 260},
			{-6547, -687, 6402, 463, 260},
			{-953, -650, 6402, 444, 260},
			{1036, -1294, 6402, 444, 260}
		}
	},
	Floods = {},
	Crater = {pos = Vector(0, 0, 5900), color = Color(255, 220, 168), strength = 0.24, width = 1500, length = 3000}
}

local ARENA_FLOOD = {
	color = Color(255, 232, 196),
	halo = 230,
	haze = 0.35,
	width = 620,
	volumes = {
		{
			mins = Vector(-1175, -940, -12),
			maxs = Vector(1175, 940, 430),
			steps = 3,
			inset = 55,
			light = Color(110, 95, 55)
		},
		{
			mins = Vector(-830, 530, -12),
			maxs = Vector(830, 940, 430),
			steps = 1,
			inset = 0,
			light = Color(255, 215, 150)
		},
		{
			mins = Vector(-830, -940, -12),
			maxs = Vector(830, -530, 430),
			steps = 1,
			inset = 0,
			light = Color(255, 215, 150)
		},
		{
			mins = Vector(-1080, -590, -12),
			maxs = Vector(1080, 590, 140),
			steps = 4,
			inset = 36,
			light = Color(130, 105, 30)
		}
	},
	beams = {
		{Vector(-764, -926, 440), Vector(-380, -60, 10)}, {Vector(764, -926, 440), Vector(380, -60, 10)},
		{Vector(-764, 926, 440), Vector(-380, 60, 10)}, {Vector(764, 926, 440), Vector(380, 60, 10)}
	}
}

for _, name in ipairs({"arene_rouge", "arene_bleue"}) do
	Aeris.Weather.Config.City.Floods[name] = ARENA_FLOOD
end

Aeris.Weather.Config.City.Floods.tatoueur = {
	volumes = {
		{
			mins = Vector(-320, -374, -4),
			maxs = Vector(280, 374, 210),
			steps = 2,
			inset = 0,
			light = Color(255, 220, 180)
		}
	}
}

Aeris.Weather.Config.City.Floods.restaurant_gastronomique = {
	volumes = {
		{
			mins = Vector(-312, -362, 10),
			maxs = Vector(242, 362, 206),
			steps = 1,
			inset = 0,
			light = Color(130, 105, 75)
		}
	}
}

