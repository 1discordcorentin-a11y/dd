-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/domaines/hotel/sh_hotel.lua














local E = KvnEntreprises
local C = E.Config
E.Hotel = E.Hotel or {}
local HO = E.Hotel

HO.NET = "kvn_ent_hot"
if SERVER then util.AddNetworkString(HO.NET) end


HO.OP = { SCENE = 1, FONDU = 2, VAPEUR = 3, POURBOIRE = 4, DISCOURS = 5, VIDE = 6 }




HO.DECOR = { CLE = 1, TICKET = 2, ASCENSEUR = 3, PORTE = 4, PLACE = 5, THEME = 6, ETIQUETTE = 7, REGISTRE = 8, INFOS = 9,
	PLATEAU = 10 }






C.Modeles = C.Modeles or {}
local T = "models/kaven/entreprises/"
C.Modeles.hotel = {
	chariot = { T .. "chariot_bagages.mdl", "models/props_wasteland/laundry_cart001.mdl" },
	valise = { T .. "valise.mdl", "models/props_c17/suitcase_passenger_physics.mdl" },
	plateau = { T .. "plateau_room_service.mdl", "models/props_c17/metalpot002a.mdl" },
	pile_plateaux = { T .. "plateau_room_service.mdl", "models/props_c17/metalpot002a.mdl" },



	carte_cle = { T .. "carte_cle.mdl", "models/sterling/enhanced_homekey.mdl", "models/props_lab/keypad.mdl" },
	pupitre = { T .. "pupitre_voiturier.mdl", "models/props_combine/breenconsole.mdl" },

	borne = { T .. "pupitre_voiturier.mdl", "models/props_combine/breenconsole.mdl" },
	etagere = { "models/props_wasteland/kitchen_shelf001a.mdl" },
	commode = { "models/props_c17/furnituredrawer002a.mdl", "models/props_c17/furnituredrawer001a.mdl" },



	bouton_ascenseur = { T .. "ascenseur_service.mdl", "models/props_equipment/elevator_buttons.mdl", "models/props_lab/keypad.mdl" },
	table_gala = { T .. "table_gala.mdl", "models/props_c17/furnituretable001a.mdl" },




	flutes = { T .. "seau_champagne.mdl", T .. "bouteille_vip.mdl", "models/props_junk/garbage_glassbottle003a.mdl" },




	cuvee = { "models/props_junk/garbage_glassbottle003a.mdl" },
	seau = { T .. "seau_champagne.mdl", T .. "bouteille_vip.mdl", "models/props_junk/metalbucket01a.mdl" },


	gateau = { T .. "gateau_mariage.mdl", T .. "plateau_room_service.mdl", "models/props_c17/metalpot001a.mdl" },

	lunettes = { T .. "lunettes.mdl", "models/modified/glasses02.mdl", "models/props_lab/huladoll.mdl" },




	articles = {
		club = { T .. "plat_club_sandwich.mdl", "models/food/burger.mdl" },
		pates = { T .. "plat_pates.mdl", "models/props_junk/garbage_takeoutcarton001a.mdl" },
		salade = { T .. "plat_salade.mdl", "models/props_junk/garbage_takeoutcarton001a.mdl" },
		salade_noix = { T .. "plat_salade.mdl", "models/props_junk/garbage_takeoutcarton001a.mdl" },
		oeufs = { T .. "plat_petit_dejeuner.mdl", "models/food/hotdog.mdl" },
		croissants = { "models/zerochain/props_growop2/zgo2_food_roll.mdl", "models/food/hotdog.mdl" },
		jus = { T .. "verre_jus.mdl", "models/props_junk/garbage_glassbottle001a.mdl" },
		cafe = { "models/props_junk/garbage_coffeemug001a.mdl" },
		the = { "models/props_junk/glassjug01.mdl" },





		champagne = { T .. "bouteille_champagne.mdl", "models/props_junk/glassbottle01a.mdl" },
		rose = { T .. "vase_rose.mdl", "models/props_junk/garbage_plasticbottle003a.mdl" },
		bougie = { T .. "bougie.mdl", "models/props_junk/garbage_metalcan001a.mdl" },
		journal = { "models/props_junk/garbage_newspaper001a.mdl" },
		macarons = { "models/zerochain/props_growop2/zgo2_food_cookie.mdl", "models/props_junk/garbage_takeoutcarton001a.mdl" },




		margaux = { T .. "bouteille_margaux.mdl", "models/props_junk/glassbottle01a.mdl" },
		chablis = { T .. "bouteille_chablis.mdl", "models/props_junk/garbage_glassbottle001a.mdl" },
		porto = { T .. "bouteille_porto.mdl", "models/props_junk/garbage_glassbottle002a.mdl" },
		glace = { "models/props_junk/metalbucket01a.mdl" },
		glacons = { T .. "bac_glace.mdl", "models/props_junk/metalbucket02a.mdl" },
		figaro = { "models/props_junk/garbage_newspaper001a.mdl" },
		echos = { "models/props_junk/garbage_newspaper001a.mdl" },
		times = { "models/props_junk/garbage_newspaper001a.mdl" },

		cocktail = { T .. "verre_cocktail.mdl", "models/props_junk/garbage_glassbottle001a.mdl" },


		eau = { "models/props_junk/glassjug01.mdl" },
	},

	verre_renverse = { T .. "verre_cocktail.mdl", "models/props_junk/garbage_glassbottle003a.mdl" },

	clients = {
		m = { "models/player/suits/group1/male_07_open_tie.mdl", "models/player/suits/group1/male_04_open_tie.mdl",
			"models/player/suits/group2/male_08_open.mdl", "models/player/suits/group2/male_02_open_tie.mdl",
			"models/player/suits/group3/male_03_open.mdl", "models/player/breen.mdl" },




		f = { "models/freeman/pcasino/owain_croupier_female01.mdl", "models/freeman/pcasino/owain_croupier_female02.mdl",
			"models/freeman/pcasino/owain_croupier_female03.mdl", "models/freeman/pcasino/owain_croupier_female04.mdl",
			"models/freeman/pcasino/owain_croupier_female05.mdl", "models/freeman/pcasino/owain_croupier_female06.mdl",
			"models/player/group01/female_02.mdl" },
		soiree = { "models/player/tuxmale_07player.mdl", "models/player/tuxmale_02player.mdl", "models/player/tuxmale_04player.mdl",
			"models/player/suits/group1/male_07_open_tie.mdl" },
		paparazzi = { "models/player/group01/male_09.mdl", "models/player/group03/male_04.mdl" },
	},
	sons = {
		sonnette = "buttons/bell1.wav",
		cle = "buttons/lever7.wav",
		frapper = "physics/wood/wood_crate_impact_hard2.wav",
		valise = "physics/cardboard/cardboard_box_impact_hard1.wav",
		chariot = "physics/metal/metal_box_scrape_smooth_loop1.wav",
		imprimante = "buttons/button17.wav",
		cloche = "physics/metal/metal_canister_impact_soft1.wav",
		ascenseur = "buttons/button4.wav",
		ding = "plats/elevbell1.wav",
		trousseau = "physics/metal/chain_impact_soft1.wav",
		bip = "buttons/blip2.wav",
		bouchon = "ambient/levels/canals/drip3.wav",
		applaudir = "ambient/levels/streetwar/city_riot2.wav",
		piece = "ambient/levels/labs/coinslot1.wav",
		clavier = "buttons/button14.wav",
	},

	vehicules_perso = {
		{ niveau = 1, nom = "Berline", classes = { "models_sgm", "mer300seltdm" } },
		{ niveau = 10, nom = "Berline premium", classes = { "ctv_mercedes_w213_brabus", "2021_m5_competition" } },
		{ niveau = 20, nom = "Limousine", classes = { "crsk_rolls-royce_phantom_viii_2018", "ctv_rr_cullinan", "r4_bentayga" } },
		{ niveau = 30, nom = "Voiture de luxe", classes = { "crsk_aston_db11_2017", "crsk_mercedes_gt63s_coupe_amg_2018_black" } },
		{ niveau = 40, nom = "Voiture de prestige", classes = { "crsk_rolls-royce_phantom_viii_2018", "ctv_rr_cullinan", "r4_bentayga" } },
	},


	voiturier = {
		groupes = { Berlines = true, SUV = true },
		groupes_sport = { Sportives = true },
		prix_min = { [0] = 300000, 400000, 600000, 900000, 1500000, 1800000 },
		repli = { "crsk_mercedes_gt63s_coupe_amg_2018_black", "r4_bentayga", "models_sgm", "bmw_340itdm", "mer_g65" },
		repli_sport = { "crsk_aston_db11_2017", "crsk_mercedes_gt63s_coupe_amg_2018_black" },
		lacet_classe = -90,
	},
}




HO.ASSISE = {
	["models/props_junk/metalbucket01a.mdl"] = 8.3, ["models/props_junk/metalbucket02a.mdl"] = 7.7,
	["models/props_junk/garbage_newspaper001a.mdl"] = 2.1, ["models/props_junk/garbage_glassbottle001a.mdl"] = 8.7,
	["models/props_junk/garbage_glassbottle002a.mdl"] = 8.8, ["models/props_junk/garbage_glassbottle003a.mdl"] = 8.4,
	["models/props_junk/garbage_takeoutcarton001a.mdl"] = 5.8, ["models/props_junk/garbage_coffeemug001a.mdl"] = 3.1,
	["models/props_junk/garbage_plasticbottle003a.mdl"] = 11.1, ["models/props_junk/garbage_metalcan001a.mdl"] = 3.9,
	["models/props_c17/metalpot001a.mdl"] = 7.1, ["models/props_c17/metalpot002a.mdl"] = 1.7, ["models/food/burger.mdl"] = -11.8,
	["models/food/hotdog.mdl"] = -11.8, ["models/props_c17/furnituredrawer002a.mdl"] = 16.9,
	["models/props_c17/furnituredrawer001a.mdl"] = 20.3, ["models/props_c17/furnituretable001a.mdl"] = 18.2,

	["models/props_junk/glassjug01.mdl"] = 0.3, ["models/zerochain/props_growop2/zgo2_food_roll.mdl"] = 0.2,
	["models/zerochain/props_growop2/zgo2_food_cookie.mdl"] = 0.2,
}

function HO.Assise(modele) return HO.ASSISE[modele] or 0 end




local Z = { [0] = 88, 344, 552, 744, 920 }
C.Hotel = {
	etages = Z,
	palace = { min = Vector(7140, -7060, 40), max = Vector(8160, -6420, 1260) },
	abords = { min = Vector(7100, -7720, 0), max = Vector(8420, -6260, 420) },
	rez = { min = Vector(7140, -7060, 40), max = Vector(8160, -6420, 330) },







	accueil = {
		comptoir = Vector(7642, -6870, 88),
		patron = Vector(7676, -6871, 88),




		passages = { Vector(7688, -6952, 88), Vector(7688, -6788, 88) },
		derriere = { min = Vector(7664, -6944, 40), max = Vector(7716, -6792, 200) },
		client = { pos = Vector(7598, -6870, 88), lacet = 0 },
		couple = { pos = Vector(7596, -6904, 88), lacet = 10 },
		entree = Vector(7600, -6950, 88),
		depart = Vector(7624, -6640, 88),



		monte_bar = { Vector(7336, -6712, 88), Vector(7344, -6728, 88), Vector(7400, -6776, 88), Vector(7472, -6784, 88),
			Vector(7488, -6768, 88) },
		monte_couple = { Vector(7508, -6834, 88), Vector(7500, -6800, 88), Vector(7508, -6776, 88) },


		cles = { x = 7718.6, y0 = -6910, pas = 26, z = { 90, 70 }, face = 180, rayon = 5, portee = 130 },

		registre = { pos = Vector(7642, -6858, 136), pas = 8, face = 0 },



		infos = { pos = Vector(7642, -6884, 131), face = 0, reponses = Vector(7634, -6884, 144), pas = 8 },
		chariot = { pos = Vector(7596, -6800, 88), lacet = 90 },


		bagagerie = { x = { 7552, 7534 }, y = { -6786, -6804, -6822 }, lacet = 0 },
	},





	ascenseur = {
		bouton = { x = 8015, y = -6626, haut = 50, face = 180 },
		arrivee = { x = 7978, y = -6588, lacet = 270 },
		duree = 1.6, noir = 0.3,
	},





	cuisine = {
		entree = Vector(7978, -6600, 88),
		etagere = { pos = Vector(7976, -6524, 88), lacet = 270 },
		commode = { pos = Vector(7956, -6556, 88), lacet = 0 },
		postes = { plats = 36, boissons = 75, finitions = 12 },
		colonnes = { -20, 0, 20 },

		colonnes4 = { -25.5, -8.5, 8.5, 25.5 },



		colonnes_bas = { -5, 10, 25 },
		colonnes4_bas = { -6, 4.5, 15, 25.5 },
		y_articles = -6530,
		plateau = Vector(7956, -6564, 122),
		pile = Vector(7956, -6548, 122),
		ticket = { pos = Vector(7945, -6556, 152), face = 0 },
		glace = Vector(7956, -6556, 122),
		desserte = { pos = Vector(7985, -6690, 88), lacet = 90 },
	},




	chambres = {
		{ numero = 102, etage = 1, vue = "mer", lit = "lit double", porte = Vector(7505, -6738, 344), face = 90, patron = true },
		{ numero = 202, etage = 2, vue = "mer", lit = "lits jumeaux", porte = Vector(7505, -6738, 552), face = 90 },
		{ numero = 204, etage = 2, vue = "jardin", lit = "lit double", porte = Vector(7297, -6646, 552), face = 270 },
		{ numero = 302, etage = 3, vue = "mer", lit = "lit king size", porte = Vector(7505, -6738, 744), face = 90, suite = true },
		{ numero = 304, etage = 3, vue = "jardin", lit = "lits jumeaux", porte = Vector(7297, -6646, 744), face = 270 },

		{ numero = 401, etage = 4, vue = "mer", lit = "lit double", porte = Vector(7428, -6738, 920), face = 90, rotonde = true },
		{ numero = 402, etage = 4, vue = "mer", lit = "lit king size", porte = Vector(7505, -6738, 920), face = 90, suite = true },
		{ numero = 404, etage = 4, vue = "jardin", lit = "lit king size", porte = Vector(7297, -6646, 920), face = 270 },
	},
	meublees = {
		[102] = { lit = "lits jumeaux", plan = "A" }, [202] = { lit = "lits jumeaux", plan = "A" },
		[302] = { lit = "lits jumeaux", plan = "A" }, [402] = { lit = "lits jumeaux", plan = "A" },
		[204] = { lit = "lit simple", plan = "B" }, [304] = { lit = "lit simple", plan = "B" },
		[404] = { lit = "lit simple", plan = "B" }, [401] = { lit = "lits jumeaux", plan = "R" },
	},

	plans_chambre = {
		A = { linge = Vector(7508, -6775, 0), serviette = Vector(7648, -6800, 0), seau = Vector(7646, -6835, 0),
			lampe = Vector(7631, -6880, 0), chaise = Vector(7615, -6918, 0), plante = Vector(7592, -6958, 0),
			tableau = Vector(7575, -6800, 0), plateau = Vector(7580, -6880, 0) },
		B = { linge = Vector(7310, -6615, 0), serviette = Vector(7221, -6601, 0), seau = Vector(7225, -6555, 0),
			lampe = Vector(7300, -6550, 0), chaise = Vector(7340, -6530, 0), tableau = Vector(7365, -6590, 0),
			plante = Vector(7420, -6625, 0), plateau = Vector(7420, -6520, 0) },
		R = { linge = Vector(7430, -6775, 0), serviette = Vector(7236, -6780, 0), seau = Vector(7250, -6815, 0),
			lampe = Vector(7330, -6940, 0), chaise = Vector(7262, -6900, 0), plante = Vector(7290, -6950, 0),
			tableau = Vector(7310, -6820, 0), plateau = Vector(7411, -6889, 0) },
	},
	plaques_chambre = { A = Vector(7565, -6756, 0), B = Vector(7365, -6628, 0), R = Vector(7310, -6756, 0) },




	bar = { bouteilles = Vector(7390, -6620, 134.5), pas = 12,



		bienvenue = Vector(7392, -6738, 134.5), bienvenue_pas = 12, service = Vector(7426, -6716, 88),
		client = { pos = Vector(7340, -6678, 88), lacet = 0 },
		via = { Vector(7480, -6834, 88), Vector(7400, -6832, 88), Vector(7340, -6800, 88) } },




	lingerie = { x = 7966, y = -6545, lacet = 90, dessus = 33.8, places = { 7956, 7966, 7976 } },
	salon = { pos = Vector(7548, -6772, 88), lacet = 0 },
	journaux = Vector(7642, -6898, 130.5),





	marquise = {
		depose = {
			{ pos = Vector(7600, -7190, 64), lacet = 0 },
			{ pos = Vector(7330, -7190, 64), lacet = 0 },
			{ pos = Vector(7870, -7190, 64), lacet = 0 },
		},
		places = {
			{ pos = Vector(8226, -6960, 64), lacet = 90 },
			{ pos = Vector(8226, -6730, 64), lacet = 90 },
			{ pos = Vector(8226, -6500, 64), lacet = 90 },
		},
		place = { longueur = 210, largeur = 104 },
		porte = Vector(7600, -7022, 72),
	},








	salle_gala = {
		tables = {
			Vector(7830, -6805, 89), Vector(7950, -6805, 89), Vector(7830, -6915, 89),
			Vector(7950, -6915, 89), Vector(7830, -6695, 89), Vector(7950, -6695, 89),
		},
		via = {
			{ Vector(7604, -6782, 88), Vector(7728, -6728, 88), Vector(7752, -6752, 88) },
			{ Vector(7604, -6782, 88), Vector(7728, -6728, 88), Vector(7848, -6752, 88), Vector(7864, -6760, 88), Vector(7880, -6776, 88) },
			{ Vector(7604, -6782, 88), Vector(7728, -6728, 88), Vector(7752, -6752, 88) },
			{ Vector(7604, -6782, 88), Vector(7728, -6728, 88), Vector(7760, -6752, 88), Vector(7776, -6832, 88),
				Vector(7808, -6864, 88), Vector(7856, -6864, 88), Vector(7880, -6888, 88) },
			{ Vector(7604, -6782, 88) },
			{ Vector(7604, -6782, 88), Vector(7728, -6728, 88), Vector(7848, -6752, 88), Vector(7888, -6720, 88) },
		},
		place_invite = Vector(-58, 0, 0),


		visite = Vector(7890, -6860, 88),








		chaise_invite = { x = -25.4, y = -25.4, lacet = 45, tables = 5, haut = 24 },


		jardin = {
			Vector(7000, -6780, 75), Vector(7090, -6860, 75), Vector(7040, -6660, 75),
			Vector(6990, -6560, 75), Vector(7090, -6480, 75), Vector(6990, -6410, 75),
		},
		via_jardin = { {}, { Vector(7008, -6912, 75) }, {}, { Vector(6992, -6632, 75) }, {}, {} },
		place_invite_jardin = Vector(0, -58, 0),
		pupitre = { pos = Vector(7762, -6672, 88), face = 0 },
		pupitre_jardin = { pos = Vector(7060, -6760, 75), face = 180 },
		entree = Vector(7600, -6950, 88),
		entree_jardin = Vector(6944, -7032, 71),
		porte_jardin = Vector(6940, -6958, 72),
		attente = { Vector(7560, -6910, 88), Vector(7600, -6920, 88), Vector(7605, -6870, 88), Vector(7560, -6865, 88),
			Vector(7520, -6845, 88), Vector(7600, -6830, 88) },
		attente_jardin = { Vector(6944, -6905, 75), Vector(6944, -6870, 75), Vector(6944, -6835, 75), Vector(6944, -6800, 75) },
		champagne = Vector(7390, -6715, 134.5),
		gateau = Vector(7956, -6556, 122),
		paparazzis = { Vector(7560, -6760, 88), Vector(7660, -6660, 88) },

		sortie_salle = { Vector(7570, -6790, 88), Vector(7560, -6880, 88) },

		paparazzis_jardin = { Vector(6990, -6905, 75), Vector(7040, -6905, 75) },
		sortie_jardin = Vector(6960, -6915, 75),
	},

	borne = { pos = Vector(7512, -6896, 88), face = 0 },

	ville = {
		{ id = "mcdo", nom = "McDonald's", au = "au McDonald's", pos = Vector(-3060, 8452, 8) },
		{ id = "motel", nom = "Motel", au = "au motel", pos = Vector(9250, -2080, 8) },
		{ id = "gare", nom = "Gare routière", au = "à la gare", pos = Vector(-11300, 4730, 0) },
	},
}









C.Hotel.jeu = {
	arrivee = {


		patience_s = { [1] = 90, [6] = 75, [10] = 65 },




		express_s = 120, express_couple_s = 15,
		chariot = { [0] = 140, 150, 160, 170, 180, 190 },
		couple = 0.88, cles_libres = { 4, 5 }, registre_part = 0.5,
	},



	room_service = { chaleur_s = 100, chrono = 360, chaleur_par_palier = 0.12, parfait = 70, bien = 40, course_delai = 3,
		vapeur_s = 90, dnd_part = 0.33 },


	exigeant = {
		chrono = 540, parfait_s = 150, parfait_voiture_s = 60, rayon_place = 64, angle_place = 25, rayon_depose = 130,
		vitesse_arret = 20, choc_vitesse = 220, choc_part = 1 / 40, degats_part = 0.5, bien_etat = 90, loin = 7874, loin_s = 60,
		route = 1.3, vitesse_route = 380, lunettes_marge_s = 45,
	},


	gala = { chrono = 480, quitter_s = 60, invites = 4, presence_part = 0.6, presence_min_s = 30 },




	vip = { chrono = 300, parfait_s = 150, rayon_invite = 180, loin = 2500, loin_s = 30, sejour_s = 1800, demande_s = 180,
		valises = 4, visite = 300, redemande_s = 20 },
}


HO.Effets = {
	A = { "Chariot doré : tu pousses les bagages plus vite.", "Plateaux en argent : le room service refroidit moins vite.",
		"Cuisine de chef : le chariot et le plateau encore meilleurs.", "Clés d'or : les clients patientent plus longtemps au comptoir.",
		"Oreillette de majordome : le chariot le plus rapide, les plats les plus chauds, la patience au maximum." },
	B = { "Literie neuve : des clients plus aisés au voiturier.", "Suites rénovées : des voitures plus chères à garer.",
		"Spa : la clientèle monte encore en gamme.", "Rooftop : des voitures de luxe à la marquise.",
		"Suite présidentielle : les plus belles voitures de la ville à la marquise." },
	C = { "Réserve : plus de fournitures.", "Lingerie.", "Cave à vins.", "Économat.", "Réserve du palace." },
	stock = "Chaque client consomme des fournitures (linge, minibar, cuisine) : sans fournitures, plus aucun client ne vient.",
}





HO.Clients = {
	{ id = "dubois", nom = "M. Dubois", g = "m", merci = "Parfait, merci infiniment.", fache = "Ce n'est pas ce que j'ai demandé." },
	{ id = "martin", nom = "Mme Martin", g = "f", merci = "Charmant, vraiment charmant.", fache = "Non, non, relisez ma demande." },
	{ id = "lefevre", nom = "M. Lefèvre", g = "m", merci = "Voilà un service digne de ce nom.", fache = "Vous plaisantez, j'espère ?" },
	{ id = "moreau", nom = "Mme Moreau", g = "f", merci = "Merci, c'est parfait.", fache = "Ce n'est pas du tout ça." },
	{ id = "laurent", nom = "M. Laurent", g = "m", merci = "Excellent. Je reviendrai.", fache = "Je vous ai dit autre chose." },
	{ id = "garnier", nom = "Mme Garnier", g = "f", merci = "Quel accueil ! Merci.", fache = "Vous m'avez mal entendue." },
	{ id = "rousseau", nom = "M. Rousseau", g = "m", merci = "Rien à redire.", fache = "Ce n'est pas la bonne." },
	{ id = "fontaine", nom = "Mme Fontaine", g = "f", merci = "Exactement ce qu'il me fallait.", fache = "Ah non, pas celle-ci." },
	{ id = "chevalier", nom = "M. Chevalier", g = "m", merci = "Bravo, jeune homme.", fache = "Reprenez, s'il vous plaît." },
	{ id = "mercier", nom = "M. Mercier", g = "m", merci = "Impeccable.", fache = "Vous avez mal noté." },
	{ id = "blanc", nom = "Mme Blanc", g = "f", merci = "Merci, vous êtes un ange.", fache = "Je n'ai pas demandé ça." },
	{ id = "faure", nom = "M. Faure", g = "m", merci = "Le palace porte bien son nom.", fache = "Ce n'est pas ce que j'ai dit." },
	{ id = "bonnet", nom = "Mme Bonnet", g = "f", merci = "Parfait, à tout à l'heure.", fache = "Vous me fatiguez." },
	{ id = "vasseur", nom = "M. Vasseur", g = "m", merci = "Merci, c'est très bien.", fache = "Mauvaise pioche." },
	{ id = "marchand", nom = "Mme Marchand", g = "f", merci = "Merveilleux.", fache = "Ce n'est pas la chambre." },
	{ id = "girard", nom = "M. Girard", g = "m", merci = "Je vous recommanderai.", fache = "Relisez ma réservation." },
}

HO.Signes = {
	{ id = "castelli", nom = "M. Castelli", g = "m", titre = "l'armateur", merci = "Castelli n'oublie jamais un bon service.",
		fache = "Castelli n'a pas dit ça." },
	{ id = "delacroix", nom = "Mme Delacroix", g = "f", titre = "la cantatrice", merci = "Bravissimo !", fache = "Quelle fausse note !" },
	{ id = "vidal", nom = "M. Vidal", g = "m", titre = "le maire adjoint", merci = "La ville vous remercie.", fache = "Ce n'est pas sérieux." },
}


function HO.ClientPar(id)
	for _, l in ipairs({ HO.Clients, HO.Signes }) do
		for _, c in ipairs(l) do if c.id == id then return c end end
	end
end




function HO.Modele(liste) return E.Modele(liste, true) end


function HO.Palier(ent, ligne)
	local m = istable(ent) and ent.materiel
	return math.Clamp(math.floor(tonumber(m and m[ligne]) or 0), 0, 5)
end

local function dansBoite(p, b)
	return p.x >= b.min.x and p.x <= b.max.x and p.y >= b.min.y and p.y <= b.max.y and p.z >= b.min.z and p.z <= b.max.z
end
HO.DansBoite = dansBoite

function HO.DansPalace(p) return isvector(p) and dansBoite(p, C.Hotel.palace) end

function HO.DerriereComptoir(p) return isvector(p) and dansBoite(p, C.Hotel.accueil.derriere) end
function HO.ALHotel(p) return isvector(p) and (dansBoite(p, C.Hotel.palace) or dansBoite(p, C.Hotel.abords)) end
function HO.AuRez(p) return isvector(p) and dansBoite(p, C.Hotel.rez) end


function HO.EtageDe(z)
	local best, bd = 0, math.huge
	for n, zz in pairs(C.Hotel.etages) do
		local d = math.abs(z - zz)
		if d < bd then best, bd = n, d end
	end
	return best
end

function HO.Chambre(numero)
	for _, ch in ipairs(C.Hotel.chambres) do if ch.numero == numero then return ch end end
end


function HO.ChambresClients(filtre)
	local l = {}
	for _, ch in ipairs(C.Hotel.chambres) do
		if not ch.patron and (not filtre or filtre(ch)) then l[#l + 1] = ch end
	end
	return l
end


function HO.ChambreClientePres(pos, r)
	if not isvector(pos) then return nil end
	r = r or 48
	for _, ch in ipairs(C.Hotel.chambres) do
		local dx, dy = pos.x - ch.porte.x, pos.y - ch.porte.y
		if not ch.patron and math.abs(pos.z - ch.porte.z) < 140 and dx * dx + dy * dy < r * r then return ch end
	end
	return nil
end


function HO.Etage(n)
	if n == 0 then return "Rez-de-chaussée" end
	return n == 1 and "1er étage" or (n .. "e étage")
end


function HO.Lit(ch)
	local m = (C.Hotel.meublees or {})[ch.numero]
	if m and E.CarteEntreprises and E.CarteEntreprises() then return m.lit end
	return ch.lit_plan or ch.lit
end


function HO.AccorderChambres()
	for _, ch in ipairs(C.Hotel.chambres or {}) do
		ch.lit_plan = ch.lit_plan or ch.lit
		ch.lit = HO.Lit(ch)
	end
end


function HO.Ascenseur(etage)
	local A = C.Hotel.ascenseur
	local z = C.Hotel.etages[etage] or C.Hotel.etages[0]
	return Vector(A.bouton.x, A.bouton.y, z + A.bouton.haut), Vector(A.arrivee.x, A.arrivee.y, z), A.arrivee.lacet
end



function HO.Pronom(le)
	local a = string.match(tostring(le or ""), "^(%a+)")
	return (a == "la" or a == "les") and a or "le"
end



function HO.NomLieu()
	local d = C.Instances and C.Instances.hotel
	return (d and isstring(d.nom) and d.nom ~= "") and d.nom or "ta chambre"
end











HO.EnService = HO.EnService or setmetatable({}, { __mode = "k" })
HO.PRES_CACHE = 64 * 64


function HO.Cache(moi, p)
	return IsValid(moi) and IsValid(p) and p ~= moi and moi.kvnHotService == true and p.kvnHotService == true
		and p:GetPos():DistToSqr(moi:GetPos()) < HO.PRES_CACHE
end

local function crochetsService()
	if next(HO.EnService) == nil then
		hook.Remove("ShouldCollide", "KvnEnt_HotelService")
		hook.Remove("PrePlayerDraw", "KvnEnt_HotelService")
		return
	end

	hook.Add("ShouldCollide", "KvnEnt_HotelService", function(a, b)
		if a.kvnHotService and b.kvnHotService then return false end
	end)
	if CLIENT then
		hook.Add("PrePlayerDraw", "KvnEnt_HotelService", function(p)
			if HO.Cache(LocalPlayer(), p) then return true end
		end)
	end
end



function HO.Service(ply, oui)
	if not (IsValid(ply) and ply:IsPlayer()) then return end
	oui = oui == true
	if SERVER and ply:GetNW2Bool("kvn_hot_service", false) ~= oui then ply:SetNW2Bool("kvn_hot_service", oui) end
	if (ply.kvnHotService == true) == oui then return end
	ply.kvnHotService = oui or nil
	HO.EnService[ply] = oui or nil
	crochetsService()
	local I = E.Instances
	local enInstance = SERVER and I and I.Tag and I.Tag[ply] ~= nil
	if not enInstance and ply.SetCustomCollisionCheck then
		if oui then
			ply.kvnHotColl = ply.GetCustomCollisionCheck and ply:GetCustomCollisionCheck() or false
			ply:SetCustomCollisionCheck(true)
		else
			ply:SetCustomCollisionCheck(ply.kvnHotColl == true)
			ply.kvnHotColl = nil
		end
		if ply.CollisionRulesChanged then ply:CollisionRulesChanged() end
	end
end


if CLIENT then
	hook.Add("EntityNetworkedVarChanged", "KvnEnt_HotelService", function(ent, nom, _, nouveau)
		if nom == "kvn_hot_service" and IsValid(ent) and ent:IsPlayer() then HO.Service(ent, nouveau == true) end
	end)
end


function HO.Seuil(ch, recul)
	local f = math.rad(ch.face)
	local n = Vector(math.cos(f), math.sin(f), 0)
	return ch.porte - n * (recul or 14), ch.face
end







HO.CHARIOT = { plateau = 8, valise = { 4.2, 7.9 } }

function HO.PlateauChariot(tripo) return tripo and HO.CHARIOT.plateau or 34 end
function HO.PlaceValise(i, tripo)
	if tripo then
		local k, rang = (i - 1) % 3, math.floor((i - 1) / 3)
		return (k - 1) * 16.5, rang == 0 and -5 or 7, HO.CHARIOT.plateau
	end
	local k = (i - 1) % 2
	return k * 22 - 11, 2, 34 + math.floor((i - 1) / 2) * 26
end


function HO.Local(pos, lacet, droite, avant, haut)
	local a = math.rad(lacet or 0)
	local fx, fy = math.cos(a), math.sin(a)
	local rx, ry = math.sin(a), -math.cos(a)
	return Vector(pos.x + rx * droite + fx * avant, pos.y + ry * droite + fy * avant, pos.z + (haut or 0))
end




function HO.Traits(ch)
	return { vue = ch.vue, lit = HO.Lit(ch), etage = ch.etage, suite = ch.suite == true, rotonde = ch.rotonde == true }
end

local ORDRE_CRITERES = { "vue", "lit", "etage", "suite", "rotonde" }


function HO.Convient(ch, crit)
	local t = HO.Traits(ch)
	if crit.vue and t.vue ~= crit.vue then return false, "Je voulais la vue " .. crit.vue .. "." end
	if crit.lit and t.lit ~= crit.lit then return false, "Je voulais " .. (crit.lit == "lit simple" and "un lit simple" or
		(crit.lit == "lits jumeaux" and "des lits jumeaux" or "un " .. crit.lit)) .. "." end
	if crit.etage and t.etage ~= crit.etage then return false, "Je voulais le " .. HO.Etage(crit.etage) .. "." end
	if crit.suite and not t.suite then return false, "Ce n'est pas une suite !" end
	if crit.rotonde and not t.rotonde then return false, "Je voulais la chambre ronde." end
	return true
end



function HO.Criteres(cible, libres)
	local t = HO.Traits(cible)
	local crit = { vue = t.vue, lit = t.lit }
	local function seule()
		for _, ch in ipairs(libres) do
			if ch ~= cible and HO.Convient(ch, crit) then return false end
		end
		return true
	end
	for i = 3, #ORDRE_CRITERES do
		if seule() then break end
		local k = ORDRE_CRITERES[i]
		if k == "etage" then crit.etage = t.etage
		elseif k == "suite" and t.suite then crit.suite = true
		elseif k == "rotonde" and t.rotonde then crit.rotonde = true end
	end
	return crit, seule()
end


HO.Phrases = {
	vue = { mer = { "On vient pour le coucher de soleil.", "Je veux voir la mer au réveil.", "Ma femme adore le bruit des vagues." },
		jardin = { "La mer m'empêche de dormir.", "Côté jardin, au calme.", "Je veux voir les palmiers." } },
	lit = { ["lits jumeaux"] = { "Mon mari ronfle : deux lits, pitié.", "On voyage entre collègues." },
		["lit simple"] = { "Je voyage seul.", "Un seul petit lit suffira." },
		["lit double"] = { "C'est notre anniversaire de mariage.", "Un grand lit pour deux." },
		["lit king size"] = { "Il me faut un très, très grand lit.", "Le plus grand lit que vous ayez." } },
	etage = { [1] = { "Pas plus haut que le 1er, le vertige.", "Le 1er, mes genoux vous remercient." },
		[2] = { "Au 2e, comme chaque année.", "Le 2e, ni trop haut ni trop bas." },
		[3] = { "Le 3e, mon chiffre porte-bonheur.", "Au 3e, s'il vous plaît." },
		[4] = { "Tout en haut, au 4e.", "Le dernier étage, rien de moins." } },
	suite = { "Votre plus belle suite, évidemment.", "Une suite. Rien d'autre." },
	rotonde = { "La chambre ronde, celle de la tour.", "Je veux dormir dans la rotonde." },
}



local COURT = { ["lit simple"] = "1 lit", ["lits jumeaux"] = "2 lits", ["lit double"] = "lit double", ["lit king size"] = "grand lit" }
local function ecrit(crit)
	local l = { "Vue " .. crit.vue, COURT[crit.lit] or crit.lit }
	if crit.etage then l[#l + 1] = HO.Etage(crit.etage) end
	if crit.suite then l[#l + 1] = "suite" end
	if crit.rotonde then l[#l + 1] = "rotonde" end
	return table.concat(l, " · ")
end



function HO.Bulle(client, nuits, crit, niveau, alea)
	alea = alea or math.random
	local nom = string.gsub(client.nom, "^M%.%s", "")
	nom = string.gsub(nom, "^Mme%s", "")
	local l = { "Bonsoir ! " .. nom .. ", " .. nuits .. (nuits > 1 and " nuits." or " nuit.") }
	if (niveau or 1) < 10 then
		l[#l + 1] = ecrit(crit)
	else
		local function une(liste) return liste[alea(#liste)] end
		l[#l + 1] = une(HO.Phrases.vue[crit.vue])
		l[#l + 1] = une(HO.Phrases.lit[crit.lit] or { crit.lit })
		if crit.etage then l[#l + 1] = une(HO.Phrases.etage[crit.etage]) end
		if crit.suite then l[#l + 1] = une(HO.Phrases.suite) end
		if crit.rotonde then l[#l + 1] = une(HO.Phrases.rotonde) end
	end
	return l
end




HO.Infos = {
	{ id = "petit_dej", titre = "Petit-déjeuner", question = "Le petit-déjeuner, c'est à quelle heure ?",
		valeurs = { "7 h à 10 h 30", "6 h 30 à 10 h", "7 h 30 à 11 h" } },
	{ id = "spa", titre = "Spa", question = "Le spa, c'est à quel étage ?", valeurs = { "Rez-de-chaussée", "1er étage", "3e étage" } },
	{ id = "depart", titre = "Départ", question = "Je libère la chambre à quelle heure ?", valeurs = { "Avant 11 h", "Avant midi", "Avant 13 h" } },
	{ id = "diner", titre = "Restaurant", question = "Le restaurant ouvre à quelle heure ?", valeurs = { "19 h", "19 h 30", "20 h" } },
}


function HO.TirerInfos(alea)
	alea = alea or math.random
	local lignes, vals = {}, {}
	for i, x in ipairs(HO.Infos) do
		vals[i] = x.valeurs[alea(#x.valeurs)]
		lignes[i] = x.titre .. " : " .. vals[i]
	end
	local q = alea(#HO.Infos)
	local x = HO.Infos[q]
	local choix = {}
	for i, v in ipairs(x.valeurs) do choix[i] = v end
	for i = #choix, 2, -1 do local j = alea(i) choix[i], choix[j] = choix[j], choix[i] end
	return { lignes = lignes, id = x.id, question = x.question, bonne = vals[q], choix = choix }
end





HO.Verres = {
	cocktail = { nom = "Cocktail maison", le = "le cocktail maison", un = "un cocktail maison", dit = "Un cocktail maison, si possible." },
	jus = { nom = "Jus d'orange", le = "le jus d'orange", un = "un jus d'orange", dit = "Un jus d'orange frais, s'il vous plaît." },
	the = { nom = "Thé glacé", le = "le thé glacé", un = "un thé glacé", dit = "Un thé glacé, avec cette chaleur !" },
}
HO.VERRES = { "cocktail", "jus", "the" }
HO.Minibar = {
	eau = { nom = "Carafe d'eau", le = "la carafe d'eau", un = "de l'eau", dit = "une carafe d'eau fraîche" },
	cafe = { nom = "Café", le = "le café", un = "un café", dit = "un café bien serré" },
	journal = { nom = "Journal", le = "le journal", un = "le journal", dit = "le journal du jour" },
}
HO.MINIBAR = { "eau", "cafe", "journal" }


HO.Cuvees = {
	brut = { nom = "Brut", le = "le brut", couleur = { 255, 255, 255 }, modele = T .. "bouteille_champagne_brut.mdl" },
	rose = { nom = "Rosé", le = "le rosé", couleur = { 255, 160, 185 }, modele = T .. "bouteille_champagne.mdl" },
	millesime = { nom = "Millésimé", le = "le millésimé", couleur = { 235, 200, 120 }, modele = T .. "bouteille_champagne_millesime.mdl" },
}
HO.CUVEES = { "brut", "rose", "millesime" }


function HO.ListeDemande(ids)
	local l = {}
	for _, id in ipairs(ids) do l[#l + 1] = (HO.Minibar[id] or {}).un or id end
	return table.concat(l, " et ")
end

function HO.ConsigneDemande(ids) return "Apporte-lui " .. HO.ListeDemande(ids) end



function HO.Garee(pos, nez, place, rayon, angle)
	local dx, dy = pos.x - place.pos.x, pos.y - place.pos.y
	local d = math.sqrt(dx * dx + dy * dy)
	local a = (nez - place.lacet) % 180
	a = math.min(a, 180 - a)
	return d <= rayon and a <= angle, d, a
end






HO.Articles = {
	club = { poste = "plats", nom = "Club sandwich", le = "le club sandwich", chaud = true },
	pates = { poste = "plats", nom = "Pâtes aux truffes", le = "les pâtes aux truffes", chaud = true },
	salade = { poste = "plats", nom = "Salade niçoise", le = "la salade niçoise" },
	salade_noix = { poste = "plats", nom = "Salade aux noix", le = "la salade aux noix" },
	oeufs = { poste = "plats", nom = "Œufs brouillés", le = "les œufs brouillés", chaud = true },
	croissants = { poste = "plats", nom = "Viennoiseries", le = "les viennoiseries" },
	jus = { poste = "boissons", nom = "Jus d'orange", le = "le jus d'orange" },
	cafe = { poste = "boissons", nom = "Café", le = "le café" },
	the = { poste = "boissons", nom = "Thé glacé", le = "le thé glacé" },
	champagne = { poste = "boissons", nom = "Champagne", le = "le champagne" },
	rose = { poste = "finitions", nom = "Rose", le = "la rose" },
	bougie = { poste = "finitions", nom = "Bougie", le = "la bougie" },
	journal = { poste = "finitions", nom = "Journal du jour", le = "le journal" },
	macarons = { poste = "finitions", nom = "Mignardises", le = "les mignardises" },
}
HO.Postes = { "plats", "boissons", "finitions" }


function HO.VerbeArticle(id)
	local a = HO.Articles[id]
	if not a then return "Prendre" end
	return "Prendre " .. (a.le or string.lower(a.nom))
end





function HO.Ticket(niveau, alea, court)
	alea = alea or math.random
	local function un(l) return l[alea(#l)] end
	local function deux(l)
		local i = alea(#l)
		local j = alea(#l - 1)
		if j >= i then j = j + 1 end
		return l[i], l[j]
	end
	local genres = { "simple" }
	if niveau >= 16 then genres[#genres + 1] = "petit_dej" end
	if niveau >= 22 then genres[#genres + 1] = "chandelles" end
	if niveau >= 24 then genres[#genres + 1] = "allergie" end
	local g = un(genres)
	if g == "petit_dej" then return { genre = g, lignes = { "croissants", "oeufs", "jus", "cafe", "rose" } } end
	if g == "chandelles" then return { genre = g, lignes = { un({ "pates", "club" }), "champagne", "bougie" } } end
	if g == "allergie" then return { genre = g, lignes = { "salade", un({ "jus", "the" }), un({ "rose", "journal" }) }, allergie = "noix" } end
	local plat = un({ "club", "pates", "salade" })


	if court then return { genre = g, lignes = { plat, un({ "jus", "cafe", "the" }), un({ "rose", "macarons" }) } } end
	if alea(2) == 1 then
		local b1, b2 = deux({ "jus", "cafe", "the" })
		return { genre = g, lignes = { plat, b1, b2, un({ "rose", "journal", "macarons" }) } }
	end
	local f1, f2 = deux({ "rose", "journal", "macarons" })
	return { genre = g, lignes = { plat, un({ "jus", "cafe", "the" }), f1, f2 } }
end




function HO.Etalage(ticket, alea)
	alea = alea or math.random
	local out = {}
	for _, poste in ipairs(HO.Postes) do
		local l, vu = {}, {}
		for _, id in ipairs(ticket.lignes) do
			if HO.Articles[id].poste == poste and not vu[id] then l[#l + 1] = id vu[id] = true end
		end
		local voulus = #l
		if ticket.allergie and poste == "plats" and not vu.salade_noix then l[#l + 1] = "salade_noix" vu.salade_noix = true end
		local autres = {}
		for id, a in pairs(HO.Articles) do
			if a.poste == poste and not vu[id] and id ~= "salade_noix" then autres[#autres + 1] = id end
		end
		table.sort(autres)
		local n = math.min(4, math.max(3, voulus + 2))
		while #l < n and #autres > 0 do l[#l + 1] = table.remove(autres, alea(#autres)) end
		for i = #l, 2, -1 do local j = alea(i) l[i], l[j] = l[j], l[i] end
		out[poste] = l
	end
	return out
end


function HO.LigneTicket(ticket, id)
	local a = HO.Articles[id]
	if ticket.allergie and id == "salade" then return "Salade · sans noix" end
	return a and a.nom or id
end




HO.Discours = {
	{ theme = "Gala de charité de l'hôpital", bonne = "Chaque coupe levée ce soir soigne un enfant.",
		autres = { "Buvez, c'est l'hôpital qui régale !", "Les malades nous attendent : faites vite." } },
	{ theme = "Centenaire du Castelmar", bonne = "Cent ans d'élégance face à la mer : merci.",
		autres = { "Cent ans ! Le papier peint aussi, d'ailleurs.", "Fêtons ça avant que tout s'écroule." } },
	{ theme = "Festival du film de Rockford", bonne = "Ce soir, les étoiles sont dans cette salle.",
		autres = { "Le film était long, le buffet sera court.", "Je n'ai vu aucun film, mais santé !" } },
	{ theme = "Bal des armateurs du port", bonne = "À ceux qui font tourner le port : santé !",
		autres = { "Qui a garé son cargo devant l'hôtel ?", "Le port sent le poisson, pas ce soir." } },
	{ theme = "Lancement d'un grand parfum", bonne = "Une fragrance née sur cette plage. Respirez.",
		autres = { "Ça sent fort, mais c'est voulu.", "Achetez-en, j'ai des actions." } },
}



HO.Bonus = {
	[1] = "depart", [9] = "relance:1", [15] = "telephone", [17] = "enseigne", [20] = "contrats", [25] = "auto_stock",
	[35] = "relance:2", [47] = "insigne_vehicule", [49] = "titre_tab", [50] = "legende",
}

function HO.ConstruireDeblocages(def) return E.ConstruireDeblocages(def, HO.Bonus) end

local function brancher()
	local def = E.Domaines and E.Domaines.hotel
	if not def then return end
	local liste, cles = HO.ConstruireDeblocages(def)
	HO.Deblocages, HO.CleNiveau = liste, cles
	def.debloque = function(_, cle, n)
		local seuil = cles[cle]
		return seuil ~= nil and n >= seuil
	end
end
brancher()
hook.Add("KvnEnt_Domaine", "KvnEnt_Hotel", function(id) if id == "hotel" then brancher() end end)


function HO.Etoiles(ent)
	local def = E.Domaines and E.Domaines.hotel
	local r = E.Rang(ent)
	return def and def.etoiles and def.etoiles[r] or "", def and def.rangs and def.rangs[r] and def.rangs[r].nom or ""
end

