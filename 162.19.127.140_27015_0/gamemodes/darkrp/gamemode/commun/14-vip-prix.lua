-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/14-vip-prix.lua








KAVEN.VIP = KAVEN.VIP or {}


KAVEN.VIP.Prix = {
	accessoires = 899,
	ak47 = 899,
	argent_10m = 5499,
	argent_1m = 799,
	argent_3m = 1999,
	argent_5m = 2999,
	awp = 1199,
	couteau_baionnette = 199,
	couteau_karambit = 199,
	couteau_papillon = 199,
	crochet = 299,
	deagle = 699,
	digicode = 299,
	emotes = 199,
	faussaire = 299,
	fourche = 199,
	gilet_lourd = 699,
	gilet_moyen = 449,
	hachoir = 199,
	m4a1 = 899,
	m4a4 = 899,
	mac10 = 599,
	mp9 = 649,
	munitions_infinies = 749,
	nova = 649,
	os = 199,
	pack_builder = 999,
	pipi = 99,
	sawedoff = 599,
	urssaf = 299,
	vape_fruitee = 99,
	vape_hallu = 99,
	vape_papillon = 99,
	voiture_675lt = 549,
	voiture_brabus = 499,
	voiture_bugatti = 699,
	voiture_gt2rs = 399,
	voiture_kart = 199,
	voiture_m3 = 149,
	voiture_rs6 = 399,
	voiture_svj = 649,
	voiture_urus = 449,



	viseur_barska = 225, viseur_cmore = 225, viseur_eotech = 250, viseur_eotech_x2 = 250,
	viseur_kobra = 225, viseur_kobra_x2 = 225, viseur_okp7 = 225, viseur_okp7_x2 = 225,
}



KAVEN.VIP.PrixSocle = 799



KAVEN.VIP.PaliersBoutique = {
	{ nom = "VIP", seuil = 0 },
	{ nom = "VIP+", seuil = 1500 },
	{ nom = "VIP Élite", seuil = 3500 },
	{ nom = "VIP Légende", seuil = 7000 },
}



KAVEN.VIP.PrixVie = {
	accessoires = 4999,
	ak47 = 3599,
	argent_10m = 6899,
	argent_1m = 999,
	argent_3m = 2499,
	argent_5m = 3799,
	awp = 4799,
	couteau_baionnette = 1499,
	couteau_karambit = 1499,
	couteau_papillon = 1499,
	crochet = 1199,
	deagle = 2799,
	digicode = 1199,
	fourche = 1499,
	gilet_lourd = 2799,
	gilet_moyen = 1799,
	hachoir = 1499,
	m4a1 = 3599,
	m4a4 = 3599,
	mac10 = 2399,
	mp9 = 2599,
	munitions_infinies = 2999,
	nova = 2599,
	os = 1499,
	sawedoff = 2399,
	socle_vie = 14999,
	voiture_675lt = 2299,
	voiture_bugatti = 2799,
	voiture_gt2rs = 1999,
	voiture_svj = 2599,
	voiture_urus = 1799,
	viseur_barska = 899, viseur_cmore = 899, viseur_eotech = 999, viseur_eotech_x2 = 999,
	viseur_kobra = 899, viseur_kobra_x2 = 899, viseur_okp7 = 899, viseur_okp7_x2 = 899,
}




KAVEN.VIP.Kristaux = {
	Nom = { un = "Kristal", plusieurs = "Kristaux" },

	Objets = {
		accessoires = 6900,
		ak47 = 4900,
		argent_10m = 9600,
		argent_1m = 1300,
		argent_3m = 3400,
		argent_5m = 5200,
		awp = 6600,
		couteau_baionnette = 2000,
		couteau_karambit = 2000,
		couteau_papillon = 2000,
		crochet = 2300,
		deagle = 3800,
		digicode = 2300,
		fourche = 2000,
		gilet_lourd = 3800,
		gilet_moyen = 2400,
		hachoir = 2000,
		m4a1 = 4900,
		m4a4 = 4900,
		mac10 = 3200,
		mp9 = 3600,
		munitions_infinies = 4200,
		nova = 3600,
		os = 2000,
		pack_builder = 5400,
		sawedoff = 3200,
		voiture_675lt = 3200,
		voiture_bugatti = 3800,
		voiture_gt2rs = 2700,
		voiture_svj = 3600,
		voiture_urus = 2400,
		viseur_barska = 1150, viseur_cmore = 1190, viseur_eotech = 1420, viseur_eotech_x2 = 1380,
		viseur_kobra = 1240, viseur_kobra_x2 = 1210, viseur_okp7 = 1280, viseur_okp7_x2 = 1250,
	},
	Packs = {
		arsenal = 13800,
		braqueur = 9900,
		garage = 7400,
	},
	Familles = {
		famille = 4200,
		famille_plus = 9600,
	},

	Cartes = {
		carte_black = { mois = 6800, toujours = 13800 },
		carte_gold = { mois = 1200, toujours = 3400 },
		carte_platine = { mois = 3200, toujours = 6900 },
	},

	Cles = {
		gold_arabesque = 680,
		gungnir = 1000,
		kill_confirmed = 70,
		neo_noir = 390,
		printstream = 130,
		wild_lotus = 200,




		black_friday = 440,
		noel = 290,



		vice = 290,
		pandoras_box = 680,


		cosmetiques = 290,





		bloodsport = 600,
	},
	ClesRemises = { { n = 1, r = 0 }, { n = 5, r = 0.1 }, { n = 10, r = 0.15 }, { n = 25, r = 0.2 } },

	Recharges = {
		{ id = "c10", prix = 999, kristaux = 1100, bonus = 100 },
		{ id = "c35", prix = 3499, kristaux = 4100, bonus = 600 },
		{ id = "c90", prix = 8999, kristaux = 12600, bonus = 3600 },
		{ id = "c150", prix = 14999, kristaux = 22500, bonus = 7500 },
		{ id = "c250", prix = 24999, kristaux = 40000, bonus = 15000 },
	},

	BienvenueMax = 500,



	LotMinutes = 60,

	AfkParHeure = 15,






	Staff = { modoplus = 60, moderateur = 45, modotest = 23 },
	StaffSemaine = {},
}

