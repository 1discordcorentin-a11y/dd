-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/sh_config_vehicules.lua






























KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
E.Config = E.Config or {}
E.Config.Vehicules = {}
local C = E.Config.Vehicules


C.Couleurs = {
	{ nom = "Blanc", c = Color(244, 247, 243) },
	{ nom = "Anthracite", c = Color(27, 42, 51) },
	{ nom = "Turquoise", c = Color(34, 201, 190) },
	{ nom = "Bleu", c = Color(45, 107, 216) },
	{ nom = "Corail", c = Color(240, 106, 90) },
	{ nom = "Jaune", c = Color(255, 209, 102) },
	{ nom = "Gris", c = Color(122, 138, 146) },
	{ nom = "Vert", c = Color(30, 91, 58) },
}
C.Or = Color(217, 180, 90)


C.Klaxons = {
	{ id = "normal", nom = "Classique" },
	{ id = "light", nom = "Léger" },
	{ id = "heavy", nom = "Poids lourd" },
}


C.Achats = {
	flocage = "flocage_vehicule",
	pack = "flocage_pack_5",
	jantes = "jantes",
	neons = "neons_vehicule",
	klaxon = "klaxon",
}


C.Delai = 20
C.DistanceLocal = 2500
C.DistanceLieu = 1500
C.Recul = { 230, 300 }
C.Boite = { mins = Vector(-60, -140, 0), maxs = Vector(60, 140, 110) }


C.SortieCercle = { 380, 520, 700, 900 }
C.SortieMargeBureau = 90
C.SortieCiel = 1200
C.RangerMort = true







C.Sorties = {

	logistique = { ou = "sur le terre-plein à côté du Hangar 5", places = {
		{ pos = Vector(5290, -3640, 0), lacet = 270 }, { pos = Vector(5450, -3640, 0), lacet = 270 },
		{ pos = Vector(5610, -3640, 0), lacet = 270 } } },

	btp = { ou = "dans la rue, devant le portail de ton dépôt", places = {
		{ pos = Vector(-7320, -1830, 0), lacet = 0 }, { pos = Vector(-7040, -1830, 0), lacet = 0 } } },


	auto = { ou = "sur le parking de la concession, devant l'atelier", places = {
		{ pos = Vector(-7200, 8372, 0), lacet = 0 }, { pos = Vector(-7200, 8172, 0), lacet = 0 },
		{ pos = Vector(-7200, 8572, 0), lacet = 0 } } },

	hotel = { ou = "sur le boulevard, en face de l'entrée du Castelmar", places = {
		{ pos = Vector(7600, -7450, 64), lacet = 180 }, { pos = Vector(7870, -7450, 64), lacet = 180 },
		{ pos = Vector(7330, -7450, 64), lacet = 180 } } },

	boite = { ou = "dans la rue du Bar", public = true, places = {
		{ pos = Vector(-9400, 5800, 0), lacet = 90 }, { pos = Vector(-9400, 5520, 0), lacet = 90 },
		{ pos = Vector(-9400, 6080, 0), lacet = 90 } } },
}


C.RayonLivree = 2600
C.LivreesMax = 8
C.CarrosseriesMax = 5
C.GarderS = 120
C.BudgetMs = 2.5
C.LettragesMax = 6
C.RepeindreS = 10
C.RayonNeons = 950
C.NeonsMax = 2
C.Ronde = 0.5


C.Modeles = {
	["sprinter"] = { nom = "Mercedes Sprinter", modele = "models/lonewolfie/merc_sprinter_swb.mdl", script = "scripts/vehicles/LWCars/merc_sprinter_swb.txt", origine = "merc_sprinter_swb_lw",
		carrosserie = { "skin" }, gabarit = true, livrees = { logistique = true, auto = true },
		jantes = {  },
		cadre = { seuil = 25, ceinture = 58, arriere = -116, avant = 135.9, largeur = 40.9 },
		places = {
			{ nom = "flanc_g", pos = Vector(-41.12, -2, 72), ang = Angle(0, -90, 85.9), taille = 21 },
			{ nom = "flanc_d", pos = Vector(41.12, -2, 72), ang = Angle(0, 90, 85.9), taille = 21 },
			{ nom = "porte_g", pos = Vector(-42.09, 85.79, 44.82), ang = Angle(-0, -91.7, 88.4), taille = 14 },
			{ nom = "porte_d", pos = Vector(42.09, 85.79, 44.82), ang = Angle(-0, 91.7, 88.4), taille = 14 },
			{ nom = "hayon", pos = Vector(0, -114.6, 68), ang = Angle(0, 0, 90), taille = 18 },
		},
	},
	["sprinter_caisse"] = { nom = "Mercedes Sprinter caisse", modele = "models/lonewolfie/merc_sprinter_boxtruck.mdl", script = "scripts/vehicles/kaven/merc_sprinter_boxtruck_lw.txt", origine = "merc_sprinter_boxtruck_lw",
		carrosserie = { "skin", "box" }, gabarit = false, livrees = {  },
		jantes = {  },
		cadre = { seuil = 25, ceinture = 58, arriere = -146.7, avant = 180.1, largeur = 51.6 },
		places = {
			{ nom = "flanc_g", pos = Vector(-53.3, -20, 82), ang = Angle(0, -90, 90), taille = 34 },
			{ nom = "flanc_d", pos = Vector(53.3, -20, 82), ang = Angle(0, 90, 90), taille = 34 },
			{ nom = "porte_g", pos = Vector(-42.03, 114.46, 44.82), ang = Angle(-0, -90, 88.4), taille = 14 },
			{ nom = "porte_d", pos = Vector(42.32, 114.46, 44.82), ang = Angle(-0, 90, 88.4), taille = 14 },
			{ nom = "hayon", pos = Vector(0, -147.4, 80), ang = Angle(0, 0, 90), taille = 22 },
		},
	},
	["f150"] = { nom = "Ford F-150", modele = "models/lb/ford/ford_f150.mdl", script = "scripts/vehicles/lb/2020_f150.txt", origine = "kvn_gign_f150",
		carrosserie = { "skin" }, gabarit = true, livrees = { logistique = true, btp = true },
		jantes = { ["f150_rim2"] = true },
		cadre = { seuil = 21.2, ceinture = 65.7, arriere = -142.9, avant = 141.4, largeur = 48 },
		places = {
			{ nom = "porte_g", pos = Vector(-48.98, 21.95, 47.89), ang = Angle(-0, -90.5, 90.8), taille = 15 },
			{ nom = "porte_d", pos = Vector(48.98, 21.95, 47.89), ang = Angle(-0, 90.5, 90.8), taille = 15 },
			{ nom = "capot", pos = Vector(0.01, 106.39, 64.99), ang = Angle(-1.3, 179.9, 6.4), taille = 18 },
			{ nom = "hayon", pos = Vector(0.03, -142.11, 57.23), ang = Angle(0, 0.6, 83.6), taille = 14 },
		},
	},
	["5008"] = { nom = "Peugeot 5008", modele = "models/w4nou/peugeot_5008_2021.mdl", script = "scripts/vehicles/kaven/kvn_psig_5008.txt", origine = "kvn_psig_5008",
		carrosserie = { "skin" }, gabarit = true, livrees = { logistique = true },
		jantes = {  },
		cadre = { seuil = 22.5, ceinture = 54.6, arriere = -113, avant = 122, largeur = 46 },
		places = {
			{ nom = "porte_g", pos = Vector(-46.41, 17.07, 41.89), ang = Angle(-0, -91.1, 85.1), taille = 13 },
			{ nom = "porte_d", pos = Vector(46.36, 17.07, 41.89), ang = Angle(-0, 91, 84.9), taille = 13 },
			{ nom = "capot", pos = Vector(0, 89.3, 51.46), ang = Angle(-0, 180, 8), taille = 15 },
			{ nom = "hayon", pos = Vector(0, -111.6, 41.43), ang = Angle(-0, 0, 90.5), taille = 10 },
		},
	},
	["340i"] = { nom = "BMW 340i", modele = "models/tdmcars/bmw_340i.mdl", script = "scripts/vehicles/TDMCars/bmw_340i.txt", origine = "bmw_340itdm",
		carrosserie = { "skin" }, gabarit = true, livrees = { logistique = true },
		jantes = {  },
		cadre = { seuil = 3.5, ceinture = 34.8, arriere = -113.9, avant = 113.9, largeur = 43.6 },
		places = {
			{ nom = "porte_g", pos = Vector(-45.45, 11.39, 22.32), ang = Angle(-0, -90.1, 88.6), taille = 13 },
			{ nom = "porte_d", pos = Vector(45.52, 11.39, 22.34), ang = Angle(-0, 90.2, 87.7), taille = 13 },
			{ nom = "capot", pos = Vector(-0, 82.08, 33.47), ang = Angle(0.3, -180, 9), taille = 15 },
			{ nom = "hayon", pos = Vector(-0.05, -110.64, 34.77), ang = Angle(-0, -4.7, 82.5), taille = 10 },
		},
	},
	["gt63s"] = { nom = "Mercedes-AMG GT 63 S", modele = "models/crsk_autos/mercedes-benz/gt63s_coupe_amg_2018_black.mdl", script = "scripts/vehicles/crsk_autos/crsk_mercedes_gt63s_coupe_amg_2018.txt", origine = "crsk_mercedes_gt63s_coupe_amg_2018_black",
		carrosserie = { "skin" }, gabarit = true, livrees = { logistique = true },
		jantes = {  },
		cadre = { seuil = 9.1, ceinture = 48.1, arriere = -125.4, avant = 126.8, largeur = 46.2 },
		places = {
			{ nom = "porte_g", pos = Vector(-46.48, 12.98, 32.52), ang = Angle(-0, -90.8, 88.5), taille = 13 },
			{ nom = "porte_d", pos = Vector(46.48, 12.98, 32.52), ang = Angle(-0, 90.8, 88.5), taille = 13 },
			{ nom = "capot", pos = Vector(-0, 91.08, 43.11), ang = Angle(0.2, -180, 10), taille = 15 },
			{ nom = "hayon", pos = Vector(0, -117.24, 47.2), ang = Angle(0, 0.6, 122), taille = 10 },
		},
	},
	["lc200"] = { nom = "Toyota Land Cruiser 200", modele = "models/crsk_autos/toyota/landcruiser_200_2013_black.mdl", script = "scripts/vehicles/kaven/kvn_gign_lc200_origine.txt", origine = "kvn_gign_lc200",
		carrosserie = { "skin" }, gabarit = true, livrees = { btp = true },
		jantes = {  },
		cadre = { seuil = 19.9, ceinture = 65.5, arriere = -115.7, avant = 131, largeur = 48.6 },
		places = {
			{ nom = "porte_g", pos = Vector(-47.94, 27.39, 47.28), ang = Angle(-0, -89.4, 89), taille = 15 },
			{ nom = "porte_d", pos = Vector(47.94, 27.39, 47.28), ang = Angle(0, 89.4, 89), taille = 15 },
			{ nom = "capot", pos = Vector(0.01, 101.49, 61.09), ang = Angle(-0.7, 179.9, 7.8), taille = 18 },
			{ nom = "hayon", pos = Vector(-0.01, -113.29, 54.41), ang = Angle(-0, -0.6, 97.5), taille = 14 },
		},
	},
	["g65"] = { nom = "Mercedes-AMG G65", modele = "models/lonewolfie/mer_g65.mdl", script = "scripts/vehicles/LWCars/mer_g65.txt", origine = "mer_g65",
		carrosserie = { "skin" }, gabarit = true, livrees = { btp = true },
		jantes = { ["wheel1"] = true },
		cadre = { seuil = 30, ceinture = 70.4, arriere = -113.8, avant = 112.4, largeur = 39.5 },
		places = {
			{ nom = "porte_g", pos = Vector(-40.03, 17.27, 54.27), ang = Angle(-0, -89.9, 88.1), taille = 15 },
			{ nom = "porte_d", pos = Vector(39.98, 17.27, 54.26), ang = Angle(0, 90, 88.4), taille = 15 },
			{ nom = "capot", pos = Vector(-0.01, 85.08, 66.93), ang = Angle(1, -179.9, 5), taille = 18 },
			{ nom = "hayon", pos = Vector(-0, -114.28, 67.89), ang = Angle(-0, -0.1, 90.5), taille = 14 },
		},
	},
	["cullinan"] = { nom = "Rolls-Royce Cullinan", modele = "models/ctvehicles/rolls_royce/cullinan.mdl", script = "scripts/vehicles/ctvehicles/ctv_rr_cullinan.txt", origine = "ctv_rr_cullinan",
		carrosserie = { "skin" }, gabarit = false, livrees = {  },
		jantes = { ["shiny_rims"] = true },
		cadre = { seuil = 24, ceinture = 62.7, arriere = -125.6, avant = 129.9, largeur = 45.9 },
		places = {
			{ nom = "porte_g", pos = Vector(-47.42, -17.24, 47.19), ang = Angle(-0, -89.2, 92.5), taille = 12 },
			{ nom = "porte_d", pos = Vector(47.42, -17.24, 47.19), ang = Angle(0, 89.2, 92.5), taille = 12 },
			{ nom = "hayon", pos = Vector(-0.01, -122.78, 65.37), ang = Angle(-0, -1.5, 67), taille = 10 },
		},
	},
	["m8"] = { nom = "BMW M8 Competition", modele = "models/ctvehicles/bmw/m8_f92.mdl", script = "scripts/vehicles/ctvehicles/ctv_bmw_m8.txt", origine = "ctv_bmw_m8",
		carrosserie = { "skin" }, gabarit = false, livrees = {  },
		jantes = {  },
		cadre = { seuil = 9.3, ceinture = 44.9, arriere = -112, avant = 120.5, largeur = 44.6 },
		places = {
			{ nom = "porte_g", pos = Vector(-45.5, 16.08, 30.6), ang = Angle(-0, -89.7, 95.6), taille = 13 },
			{ nom = "porte_d", pos = Vector(45.5, 16.08, 30.6), ang = Angle(0, 89.7, 95.6), taille = 13 },
			{ nom = "capot", pos = Vector(-0.01, 88.14, 42.18), ang = Angle(0.6, -179.9, 9.3), taille = 15 },
			{ nom = "hayon", pos = Vector(-0.03, -109.43, 40.88), ang = Angle(-0, -0.9, 79.7), taille = 10 },
		},
	},
	["rs7"] = { nom = "Audi RS7", modele = "models/mlw/audi_rs7.mdl", script = "scripts/vehicles/mlw/audirs7.txt", origine = "audi_rs7_2020_mlw",
		carrosserie = { "skin0" }, gabarit = false, livrees = {  },
		jantes = {  },
		cadre = { seuil = 11.6, ceinture = 51.9, arriere = -130.6, avant = 117.6, largeur = 47.8 },
		places = {
			{ nom = "porte_g", pos = Vector(-36.09, -4.44, 33.69), ang = Angle(-0, -96.2, 110.1), taille = 13 },
			{ nom = "porte_d", pos = Vector(36.06, -4.46, 33.65), ang = Angle(-0, 95.3, 110.5), taille = 13 },
			{ nom = "capot", pos = Vector(0.01, 29.86, 62.06), ang = Angle(-0.7, 179.6, 26.6), taille = 15 },
			{ nom = "hayon", pos = Vector(0, -109.27, 54.31), ang = Angle(0, 0, 90), taille = 10 },
		},
	},
	["m5"] = { nom = "BMW M5 Competition", modele = "models/rwcars/2021_m5_competition.mdl", script = "scripts/vehicles/rwcars/2021_m5_competition.txt", origine = "2021_m5_competition",
		carrosserie = { "skin" }, gabarit = true, livrees = {  },
		jantes = {  },
		cadre = { seuil = 27, ceinture = 64.5, arriere = -116.8, avant = 126.2, largeur = 44.9 },
		places = {
			{ nom = "porte_g", pos = Vector(-45.84, 17.16, 49.53), ang = Angle(-0, -90.5, 86.8), taille = 13 },
			{ nom = "porte_d", pos = Vector(45.84, 17.16, 49.53), ang = Angle(-0, 90.5, 86.8), taille = 13 },
			{ nom = "capot", pos = Vector(0.01, 92.44, 59.31), ang = Angle(-0.7, 179.8, 14.3), taille = 15 },
			{ nom = "hayon", pos = Vector(0.01, -114.34, 62.22), ang = Angle(0, 0.8, 95.2), taille = 10 },
		},
	},
	["911"] = { nom = "Porsche 911 Turbo S", modele = "models/rwcars/911_turbo_s.mdl", script = "scripts/vehicles/rwcars/911_turbo_s.txt", origine = "911_turbo_s",
		carrosserie = { "skin" }, gabarit = false, livrees = {  },
		jantes = {  },
		cadre = { seuil = 24, ceinture = 60.5, arriere = -109.3, avant = 108.6, largeur = 47.8 },
		places = {
			{ nom = "porte_g", pos = Vector(-42.45, 10.23, 45.85), ang = Angle(-0, -89.1, 94.5), taille = 13 },
			{ nom = "porte_d", pos = Vector(42.45, 10.23, 45.85), ang = Angle(0, 89.1, 94.5), taille = 13 },
			{ nom = "capot", pos = Vector(0.01, 77.8, 54.67), ang = Angle(-0.6, 179.9, 14.5), taille = 15 },
			{ nom = "hayon", pos = Vector(0, -103.54, 57.77), ang = Angle(0, 0, 89.7), taille = 10 },
		},
	},
	["laferrari"] = { nom = "Ferrari LaFerrari", modele = "models/lonewolfie/ferrari_laferrari.mdl", script = "scripts/vehicles/LWCars/ferrari_laferrari.txt", origine = "ferrari_laferrari_lw",
		carrosserie = { "skin" }, gabarit = true, livrees = { boite = true },
		jantes = { ["rim"] = true },
		cadre = { seuil = 9.3, ceinture = 43.3, arriere = -109.7, avant = 126.5, largeur = 47.5 },
		places = {
			{ nom = "porte_g", pos = Vector(-41.68, 20.49, 29.61), ang = Angle(-0, -98.7, 96), taille = 13 },
			{ nom = "porte_d", pos = Vector(41.68, 20.49, 29.61), ang = Angle(-0, 98.7, 96), taille = 13 },
			{ nom = "capot", pos = Vector(0.01, 86.64, 34.95), ang = Angle(-1.1, 179.6, 20.7), taille = 15 },
			{ nom = "hayon", pos = Vector(0.02, -107.9, 38.42), ang = Angle(0, 1.4, 83.1), taille = 10 },
		},
	},
	["models"] = { nom = "Tesla Model S", modele = "models/sentry/models.mdl", script = "scripts/vehicles/sentry/models.txt", origine = "models_sgm",
		carrosserie = { "skin0" }, gabarit = false, livrees = {  },
		jantes = {  },
		cadre = { seuil = 4, ceinture = 38, arriere = -126.3, avant = 119, largeur = 46.2 },
		places = {
			{ nom = "porte_g", pos = Vector(-46.83, 7.95, 24.39), ang = Angle(-0, -89.5, 90.7), taille = 13 },
			{ nom = "porte_d", pos = Vector(46.83, 7.95, 24.39), ang = Angle(0, 89.5, 90.7), taille = 13 },
			{ nom = "capot", pos = Vector(0.01, 83.75, 38.2), ang = Angle(-0.6, 179.9, 10.8), taille = 15 },
			{ nom = "hayon", pos = Vector(0, -122.41, 41.66), ang = Angle(-0, -0, 83.9), taille = 10 },
		},
	},
	["e63"] = { nom = "Mercedes Brabus E63 S", modele = "models/ctvehicles/mercedes/w213_brabus.mdl", script = "scripts/vehicles/ctvehicles/ctv_mercedes_w213_brabus.txt", origine = "ctv_mercedes_w213_brabus",
		carrosserie = { "skin" }, gabarit = false, livrees = {  },
		jantes = {  },
		cadre = { seuil = 12.5, ceinture = 50.2, arriere = -122.1, avant = 124.3, largeur = 43.5 },
		places = {
			{ nom = "porte_g", pos = Vector(-44.62, 13.37, 35.14), ang = Angle(-0, -90.1, 87.8), taille = 13 },
			{ nom = "porte_d", pos = Vector(44.59, 13.37, 35.14), ang = Angle(-0, 90.1, 87.8), taille = 13 },
			{ nom = "capot", pos = Vector(-0.02, 89.8, 46.89), ang = Angle(1.7, -179.8, 7.9), taille = 15 },
			{ nom = "hayon", pos = Vector(0.06, -119.22, 44.2), ang = Angle(0, 1.3, 80.5), taille = 10 },
		},
	},
	["db11"] = { nom = "Aston Martin DB11", modele = "models/crsk_autos/aston_martin/db11_2017.mdl", script = "scripts/vehicles/crsk_autos/crsk_aston_db11_2017.txt", origine = "crsk_aston_db11_2017",
		carrosserie = { "skin" }, gabarit = true, livrees = { hotel = true, auto = true },
		jantes = {  },
		cadre = { seuil = 8.8, ceinture = 41.8, arriere = -110.9, avant = 122.4, largeur = 49.6 },
		places = {
			{ nom = "porte_g", pos = Vector(-46.22, 16.88, 28.57), ang = Angle(-0, -87.3, 92.7), taille = 13 },
			{ nom = "porte_d", pos = Vector(46.21, 16.88, 28.57), ang = Angle(0, 87.3, 92.7), taille = 13 },
			{ nom = "capot", pos = Vector(0, 89.06, 39.71), ang = Angle(-0.3, 179.9, 10.5), taille = 15 },
			{ nom = "hayon", pos = Vector(-0.02, -109.42, 39.97), ang = Angle(-0, -1.5, 86.3), taille = 10 },
		},
	},
	["phantom"] = { nom = "Rolls-Royce Phantom VIII", modele = "models/crsk_autos/rolls-royce/phantom_viii_2018.mdl", script = "scripts/vehicles/crsk_autos/crsk_rolls-royce_phantom_viii_2018.txt", origine = "crsk_rolls-royce_phantom_viii_2018",
		carrosserie = { "skin", "skin_dop" }, gabarit = false, livrees = {  },
		jantes = {  },
		cadre = { seuil = 12.1, ceinture = 48.5, arriere = -154.1, avant = 85.1, largeur = 45 },
		places = {
			{ nom = "porte_g", pos = Vector(-45.55, -53.64, 34), ang = Angle(-0, -89.1, 85.4), taille = 12 },
			{ nom = "porte_d", pos = Vector(45.63, -53.64, 33.98), ang = Angle(0, 89.1, 87), taille = 12 },
			{ nom = "hayon", pos = Vector(-0, -151.08, 45.15), ang = Angle(-0, -0, 80), taille = 10 },
		},
	},
	["1m"] = { nom = "BMW 1M", modele = "models/tdmcars/bmw_1m.mdl", script = "scripts/vehicles/TDMCars/bmw_1m.txt", origine = "bmw1mtdm",
		carrosserie = { "skin" }, gabarit = true, livrees = { auto = true },
		jantes = { ["wheel"] = true },
		cadre = { seuil = 11, ceinture = 47.6, arriere = -100.1, avant = 115.1, largeur = 42 },
		places = {
			{ nom = "porte_g", pos = Vector(-41.35, 14.68, 33.02), ang = Angle(-0, -91.1, 84.3), taille = 13 },
			{ nom = "porte_d", pos = Vector(41.35, 14.68, 33.02), ang = Angle(-0, 91.1, 84.3), taille = 13 },
			{ nom = "capot", pos = Vector(-0.02, 79.44, 43.78), ang = Angle(2, -179.7, 9.4), taille = 15 },
			{ nom = "hayon", pos = Vector(-0.05, -97.38, 45.18), ang = Angle(-0, -1.9, 84.1), taille = 10 },
		},
	},
	["jesko"] = { nom = "Koenigsegg Jesko Absolut", modele = "models/rwcars/jesko_absolut.mdl", script = "scripts/vehicles/rwcars/jesko_absolut.txt", origine = "jesko_absolut",
		carrosserie = { "skin" }, gabarit = false, livrees = {  },
		jantes = {  },
		cadre = { seuil = 13.2, ceinture = 42.1, arriere = -111.7, avant = 109.2, largeur = 46.8 },
		places = {
			{ nom = "porte_g", pos = Vector(-46.31, 9.21, 30.54), ang = Angle(-0, -91.2, 90.1), taille = 13 },
			{ nom = "porte_d", pos = Vector(46.55, 9.22, 30.54), ang = Angle(-0, 91.4, 90.1), taille = 13 },
			{ nom = "capot", pos = Vector(-0.01, 77.54, 38.06), ang = Angle(0.8, -179.7, 17.4), taille = 15 },
		},
	},
	["clio"] = { nom = "Renault Clio 4", modele = "models/azok30/renault_clio_4.mdl", script = "scripts/vehicles/azok30/renault_clio_4.txt", origine = "azok30_renault_clio_4",
		carrosserie = { "skin" }, gabarit = true, livrees = { boite = true, immo = true },
		jantes = {  },
		cadre = { seuil = 8, ceinture = 40, arriere = -93.7, avant = 99.9, largeur = 39.6 },
		places = {
			{ nom = "porte_g", pos = Vector(-40.46, 12.63, 27.19), ang = Angle(-0, -89.5, 90.7), taille = 13 },
			{ nom = "porte_d", pos = Vector(40.46, 12.63, 27.19), ang = Angle(0, 89.5, 90.7), taille = 13 },
			{ nom = "capot", pos = Vector(-0.01, 72.7, 39.21), ang = Angle(1.3, -179.7, 13), taille = 15 },
			{ nom = "hayon", pos = Vector(-0, -91.61, 37.32), ang = Angle(-0, -0.1, 71.4), taille = 10 },
		}, workshop = "2004873784",
	},
}
C.Paliers = {
	logistique = { "sprinter", "f150", "5008", "340i", "gt63s" },
	btp = { "sprinter_caisse", "f150", "lc200", "g65", "cullinan" },
	boite = { "clio", "m8", "m5", "911", "laferrari" },
	immo = { "clio", "models", "e63", "cullinan", "phantom" },
	hotel = { "models", "e63", "phantom", "db11", "cullinan" },
	auto = { "sprinter", "1m", "911", "db11", "jesko" },
}
C.Livrees = {
	logistique = { nom = "Flux", carrosserie = 1, bande = 3,
		texte = "Blanc, grande vague turquoise qui monte sur l'arrière et fait le tour du hayon, trois traits de vitesse anthracite." },
	btp = { nom = "Chantier", carrosserie = 1, bande = 6,
		texte = "Blanc, bas de caisse jaune signalisation, hachures sur l'aile arrière, chevrons de chantier à l'arrière, filet anthracite." },
	boite = { nom = "Néon", carrosserie = 2, bande = 5,
		texte = "Anthracite, deux tubes de néon (cœur blanc, halo corail) le long des portes, qui s'envolent sur l'aile arrière et brillent la nuit." },
	immo = { nom = "Skyline", carrosserie = 2, bande = 3,
		texte = "Anthracite, la ligne d'horizon de Rockford sur l'arrière des flancs, double filet sarcelle sous les vitres." },
	hotel = { nom = "Palace", carrosserie = 1, bande = 6,
		texte = "Blanc nacré, bas de caisse or, filet champagne et filet de carrossier qui s'effile vers l'avant sous les vitres." },
	auto = { nom = "Course", carrosserie = 1, bande = 4,
		texte = "Blanc, double bande de course bleue capot-toit-coffre, liserés anthracite, filet de bas de caisse et damier dégradé." },
}



C.Metiers = {
	logistique = "Transport & logistique",
	btp = "Bâtiment & travaux publics",
	boite = "Club & événements",
	immo = "Agence immobilière",
	hotel = "Hôtel & palace",
	auto = "Concession automobile",
}


C.LivreesNeon = { boite = true }



C.CouleurSansGabarit = {}




C.Replis = { clio = "5008" }







C.Couvrir = {
	rs7 = { ["material #1012"] = "mlw/audi_rs7/black" },
}





C.Valeurs = {
	clio = 60000,
	f150 = 100000,
	["5008"] = 120000,
	lc200 = 300000,
	phantom = 2500000,
}


function C.ModeleDe(domaine, n)
	local l = C.Paliers and C.Paliers[domaine]
	local id = l and l[n]
	return id and C.Modeles[id], id
end


function C.Classe(id) return "kvn_ent_" .. tostring(id) end

