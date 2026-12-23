-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/15b-terminal-carte.lua







KAVEN.Terminal = KAVEN.Terminal or {}
KAVEN.Terminal.Cartes = KAVEN.Terminal.Cartes or {}

KAVEN.Terminal.Cartes["rp_rockford_kaven"] = {
	presence = {
		point = Vector(0, -1088, -7472),
		sol = -7872,
	},
	terminal = {
		boite = { min = Vector(-1850, -1650, -8128), max = Vector(1850, 1650, -7100) },
		arrivee = {
			min = { -1000, -1256 },
			max = { 1000, -920 },
			sol = -7872,
			lacet = 90,
			pas = 48,
		},
	},
	portails = {
		mairie = {
			centre = Vector(-1280, 1024, -8000),
			normale = { 0.7071, -0.7071 },
			largeur = 448,
			hauteur = 480,
			declencheur = { 96, 200 },
			compteur = {
				pos = Vector(-1265.86, 1009.86, -7564),
				lacet = 315,
			},
			arrivee = {
				centre = Vector(-7008, 2488, 16),
				lacet = 90,
				rayon = 192,
				sol = 16,
			},
			quartier = { min = Vector(-13200, -200, -900), max = Vector(-500, 9000, 3000) },
		},
		riche = {
			centre = Vector(1280, 1024, -8000),
			normale = { -0.7071, -0.7071 },
			largeur = 448,
			hauteur = 480,
			declencheur = { 96, 200 },
			compteur = {
				pos = Vector(1265.86, 1009.86, -7564),
				lacet = 225,
			},
			arrivee = {
				centre = Vector(4300, 6300, 0),
				lacet = 90,
				rayon = 192,
				sol = 0,
			},
			quartier = { min = Vector(1800, 4600, -900), max = Vector(7600, 8500, 3000) },
		},
		indus = {
			centre = Vector(-1280, -1024, -8000),
			normale = { 0.7071, 0.7071 },
			largeur = 448,
			hauteur = 480,
			declencheur = { 96, 200 },
			compteur = {
				pos = Vector(-1265.86, -1009.86, -7564),
				lacet = 45,
			},
			arrivee = {
				centre = Vector(-5200, -2000, 0),
				lacet = 270,
				rayon = 192,
				sol = 0,
			},
			quartier = { min = Vector(-9600, -5200, -900), max = Vector(-800, -800, 3000) },
		},
		port = {
			centre = Vector(1280, -1024, -8000),
			normale = { -0.7071, 0.7071 },
			largeur = 448,
			hauteur = 480,
			declencheur = { 96, 200 },
			compteur = {
				pos = Vector(1265.86, -1009.86, -7564),
				lacet = 135,
			},
			arrivee = {
				centre = Vector(5200, -3850, 0),
				lacet = 270,
				rayon = 192,
				sol = 0,
			},
			quartier = { min = Vector(1400, -10600, -1200), max = Vector(8800, -800, 3000) },
		},
	},
	pnj = {
		boutique = {
			pos = Vector(-1760, 0, -8000),
			lacet = 0,
		},
		recompenses = {
			pos = Vector(1760, 0, -8000),
			lacet = 180,
		},
		reglement = {
			pos = Vector(0, -450, -8000),
			lacet = 270,
		},
	},
	salon = {
		centre = Vector(8000, -412, -8000),
		sol = -8000,
		dx = 96,
		dy = 96,
		lacet = 90,
		boite = { min = Vector(7872, -540, -8016), max = Vector(8128, -284, -7840) },
	},
	staff = {
		hall = {
			centre = Vector(-8000, 0, -8000),
			sol = -8000,
			dx = 235,
			dy = 235,
			lacet = 90,
		},
		boite = { min = Vector(-9074.02, -963.797, -8016), max = Vector(-6925.98, 1112, -7576) },
		salles = {
			{
				nom = "Audience 1",
				centre = Vector(-8000, 776, -8000),
				porte = "staff_porte_1",
				place_staff = Vector(-8000, 896, -8000),
				lacet_staff = 270,
			},
			{
				nom = "Audience 2",
				centre = Vector(-8738.02, 239.797, -8000),
				porte = "staff_porte_2",
				place_staff = Vector(-8852.15, 276.879, -8000),
				lacet_staff = 342,
			},
			{
				nom = "Audience 3",
				centre = Vector(-8456.12, -627.797, -8000),
				porte = "staff_porte_3",
				place_staff = Vector(-8526.66, -724.879, -8000),
				lacet_staff = 54,
			},
			{
				nom = "Audience 4",
				centre = Vector(-7543.88, -627.797, -8000),
				porte = "staff_porte_4",
				place_staff = Vector(-7473.34, -724.879, -8000),
				lacet_staff = 126,
			},
			{
				nom = "Audience 5",
				centre = Vector(-7261.98, 239.797, -8000),
				porte = "staff_porte_5",
				place_staff = Vector(-7147.85, 276.879, -8000),
				lacet_staff = 198,
			},
		},
		portes = {
			"staff_porte_1",
			"staff_porte_2",
			"staff_porte_3",
			"staff_porte_4",
			"staff_porte_5",
		},
	},
	zones_sures = {
		{
			nom = "Terminal",
			boite = { min = Vector(-1850, -1650, -8128), max = Vector(1850, 1650, -7100) },
		},
		{
			nom = "Salon",
			boite = { min = Vector(7872, -540, -8016), max = Vector(8128, -284, -7840) },
		},
		{
			nom = "Staff",
			boite = { min = Vector(-9074.02, -963.797, -8016), max = Vector(-6925.98, 1112, -7576) },
		},
	},
}

