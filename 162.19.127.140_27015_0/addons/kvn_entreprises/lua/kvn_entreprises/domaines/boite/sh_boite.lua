-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/domaines/boite/sh_boite.lua















local E = KvnEntreprises
local C = E.Config
E.Boite = E.Boite or {}
local BT = E.Boite
local floor, max = math.floor, math.max



BT.NET = "kvn_ent_boite"
BT.NET_ORDRE = "kvn_ent_boite_ordre"
if SERVER then
	util.AddNetworkString(BT.NET)
	util.AddNetworkString(BT.NET_ORDRE)
end
BT.OP_BITS = 4










BT.OP = { SCENE = 1, FIN = 2, CLIENT = 3, VERRE = 4, VERSE = 5, SHAKER = 6, BULLE = 7, MIX = 8, VIP = 9, PROGRAMME = 10,
	BOUTEILLE = 11, FILE = 12 }



BT.ETAT = { ENTRE = 1, ATTEND = 2, SERVI = 3, PARTI = 4, PRIS = 5 }


BT.CMD = { comptoir = "boite_comptoir", rush = "boite_coup_de_feu", club = "boite_nuit_club", vip = "boite_soiree_vip" }






C.Modeles = C.Modeles or {}
C.Modeles.boite = {
	bouteille = { "models/kaven/entreprises/bouteille_bar.mdl", false },
	soda = { "models/kaven/entreprises/bouteille_bar.mdl", false },
	tireuse = { "models/kaven/entreprises/tireuse.mdl", false },
	glace = { "models/kaven/entreprises/bac_glace.mdl", false },
	verre = { false },
	shaker = { "models/kaven/entreprises/shaker.mdl", "models/props_junk/garbage_metalcan002a.mdl" },
	caisse = { "models/kaven/entreprises/caisse_bouteilles.mdl", "models/props_junk/wood_crate001a.mdl" },
	sono = { "models/kaven/entreprises/table_mixage.mdl", "models/props_lab/reciever_cart.mdl" },
	pupitre = { "models/props_lab/reciever01b.mdl", "models/props_c17/consolebox01a.mdl" },
	poteaux = { "models/kaven/entreprises/poteaux_vip.mdl", "models/freeman/owain_ropebarrier.mdl", "models/props_c17/signpole001.mdl" },


	seau = { "models/kaven/entreprises/seau_champagne.mdl", "models/kaven/entreprises/bouteille_vip.mdl", "models/props_junk/metalbucket01a.mdl" },

	echelle = { "models/props_c17/metalladder001.mdl" },



	champagne = { "models/kaven/entreprises/bouteille_champagne.mdl", "models/props_junk/glassbottle01a.mdl" },

	cabine = { "models/hunter/blocks/cube075x2x1.mdl" },
	cabine_petite = { "models/hunter/blocks/cube075x1x1.mdl" },



	cube = { "models/hunter/blocks/cube1x1x1.mdl" },
	bois_comptoir = "models/citizenprops/citizen_barcitizen_wood_bar/wood_clean01",
	facade_comptoir = "models/citizenprops/citizen_barcitizen_wood_bar/cabinets01a",
	metal_estrade = "props/pichot/se1_metal_flat_steel_01",

	table_carre = { "models/testmodels/coffee_table_long.mdl", "models/props_c17/furnituretable001a.mdl" },
	table_piste = { "models/unioncity2/props_fastfood/bar_table.mdl", "models/props_c17/furnituretable002a.mdl" },


	hommes = { "models/player/group01/male_02.mdl", "models/player/group01/male_04.mdl", "models/player/group01/male_07.mdl",
		"models/player/group01/male_09.mdl", "models/player/group02/male_06.mdl", "models/player/group02/male_08.mdl" },
	femmes = { "models/player/group01/female_01.mdl", "models/player/group01/female_02.mdl", "models/player/group01/female_04.mdl",
		"models/player/group01/female_06.mdl", "models/player/group01/female_03.mdl" },
	tenues = {
		costume = { "models/player/suits/group1/male_07_open_tie.mdl", "models/player/suits/group2/male_08_open.mdl", "models/player/breen.mdl" },




		soiree = { "models/player/mossman.mdl" },
		decontracte = { "models/player/group01/male_02.mdl", "models/player/group01/female_01.mdl", "models/player/group01/male_04.mdl",
			"models/player/group01/female_04.mdl" },
		travail = { "models/player/group03/male_07.mdl", "models/player/group03/female_02.mdl", "models/player/group03/male_04.mdl" },
	},
	barman = { "models/player/group02/male_04.mdl" },

	sons = {


		verre = "physics/glass/glass_sheet_impact_soft2.wav",
		verre_pose = "physics/glass/glass_impact_soft3.wav",
		glace = "physics/glass/glass_impact_soft2.wav",
		glace2 = "physics/glass/glass_impact_soft1.wav",
		verser = "ambient/water/water_run1.wav",
		gazeux = "ambient/water/water_spray1.wav",
		gargouille = "ambient/water/drip3.wav",
		vider = "ambient/water/water_splash1.wav",
		shaker = "physics/metal/soda_can_impact_soft1.wav",
		shaker2 = "physics/metal/soda_can_impact_soft3.wav",
		tchin = "physics/glass/glass_bottle_impact_hard3.wav",
		menthe = "physics/flesh/flesh_squishy_impact_hard1.wav",
		pourboire = "ambient/levels/labs/coinslot1.wav",
		grimace = { homme = "vo/npc/male01/ohno.wav", femme = "vo/npc/female01/ohno.wav" },
		merci = { homme = "vo/npc/male01/yeah02.wav", femme = "vo/npc/female01/yeah02.wav" },
		parti = { homme = "vo/npc/male01/answer37.wav", femme = "vo/npc/female01/answer37.wav" },
		caisse = "physics/glass/glass_bottle_impact_hard1.wav",
		raye = "buttons/button2.wav",
		drop = "ambient/levels/labs/electric_explosion1.wav",
		foule = "ambient/levels/streetwar/city_riot2.wav",
		cordon = "doors/door_latch1.wav",
		etincelle = "ambient/fire/ignite.wav",
		eteinte = "ambient/fire/mtov_flame2.wav",
		bouchon = "weapons/flaregun/fire.wav",
	},

	vehicules_perso = {
		{ niveau = 1, nom = "Citadine", classes = { "bmw1mtdm", "c32amgtdm" } },
		{ niveau = 10, nom = "Coupé", classes = { "ctv_bmw_m8", "auds5tdm" } },
		{ niveau = 20, nom = "Berline sport", classes = { "audi_rs7_2020_mlw", "2021_m5_competition" } },
		{ niveau = 30, nom = "Sportive", classes = { "911_turbo_s", "ferrari_458_lw" } },
		{ niveau = 40, nom = "Supercar", classes = { "ferrari_laferrari_lw", "lykan_hypersport_lw" } },
	},
}


function BT.ModeleOuNil(liste)
	for _, m in ipairs(istable(liste) and liste or { liste }) do
		if isstring(m) and E.ModeleValide(m) then return m end
	end
	return nil
end

function BT.Modele(liste)
	local m = BT.ModeleOuNil(liste)
	if m then return m end
	local dernier
	for _, x in ipairs(istable(liste) and liste or {}) do if isstring(x) then dernier = x end end
	return dernier
end






C.Boite = C.Boite or {}
local CB = C.Boite
CB.pistes = {
	{ id = "minuit_rockford", nom = "Minuit à Rockford", style = "House", bpm = 124, energie = 2, niveau = 26 },
	{ id = "neon_avenue", nom = "Néon Avenue", style = "Deep house", bpm = 118, energie = 1, niveau = 26 },
	{ id = "sous_la_mairie", nom = "Sous la mairie", style = "Techno", bpm = 130, energie = 3, niveau = 26 },
	{ id = "boule_a_facettes", nom = "Boule à facettes", style = "Nu-disco", bpm = 120, energie = 2, niveau = 30 },
	{ id = "quai_nord", nom = "Quai Nord", style = "Électro", bpm = 128, energie = 3, niveau = 34 },
	{ id = "derniere_tournee", nom = "Dernière tournée", style = "Mélodique", bpm = 122, energie = 1, niveau = 38 },
	{ id = "club_premium", nom = "Club Premium", style = "Big room", bpm = 128, energie = 3, niveau = 44 },
}
CB.mesures = 48
CB.drops_mesures = { 17, 33 }
CB.dossier_sons = "sound/kvn_entreprises/boite/"
for i, p in ipairs(CB.pistes) do
	p.n = i
	p.temps = 60 / p.bpm
	p.mesure = p.temps * 4
	p.duree = p.mesure * CB.mesures
	p.drops = {}
	for k, m in ipairs(CB.drops_mesures) do p.drops[k] = (m - 1) * p.mesure end
	p.fichier = CB.dossier_sons .. p.id .. ".ogg"
end



C.Boite.cabine = { haut = 48, profondeur = 36, matiere = "phoenix_storms/black_brushes", decalage = Vector(6, 0, 24),
	larges = { sono = 95.4, lumieres = 48 }, neon = Color(255, 70, 160) }



CB.lieux = {

	bar = {
		boite = { Vector(-10260, 5280, 20), Vector(-9760, 5980, 260) },
		entree = Vector(-9814, 5890, 48),


		porte_dedans = Vector(-9824, 5856, 48),



		porte_sortie = Vector(-9855, 5885, 48),
		recul_sortie = 50,



		comptoir = Vector(-10058, 5614, 48),
		hauteur_comptoir = 31,
		plateau = { x = { -10071, -10045 }, troncons = { { 5509, 5571 }, { 5601, 5720 } }, retour = { x = { -10146, -10071 }, y = { 5509, 5539 } } },
		barman = Vector(-10092, 5658, 48),










		poste = {
			tapis = Vector(-10061, 5658, 79),
			devant = -10062, derriere = -10050,
			objets = {
				{ id = "pinte", genre = "verre", y = 5713 }, { id = "highball", genre = "verre", y = 5703 },
				{ id = "tumbler", genre = "verre", y = 5693 }, { id = "coupe", genre = "verre", y = 5683 },
				{ id = "glace", genre = "ajout", y = 5672 },
				{ id = "menthe", genre = "ajout", y = 5644 }, { id = "citron", genre = "dose", y = 5633 },
				{ id = "shaker", genre = "shaker", y = 5621 },
				{ id = "tireuse", genre = "dose", y = 5714, rang = "derriere" },
				{ id = "rhum", genre = "dose", y = 5703, rang = "derriere" }, { id = "vodka", genre = "dose", y = 5692, rang = "derriere" },
				{ id = "tequila", genre = "dose", y = 5681, rang = "derriere" }, { id = "triple", genre = "dose", y = 5670, rang = "derriere" },
				{ id = "sirop", genre = "dose", y = 5646, rang = "derriere" }, { id = "cranberry", genre = "dose", y = 5635, rang = "derriere" },
				{ id = "cola", genre = "dose", y = 5625, rang = "derriere" }, { id = "eau_gazeuse", genre = "dose", y = 5615, rang = "derriere" },
			},
		},


		client_seul = { pos = Vector(-10026, 5658, 48), lacet = 180 },
		clients = {
			{ pos = Vector(-10026, 5700, 48), lacet = 180 }, { pos = Vector(-10026, 5650, 48), lacet = 180 },
			{ pos = Vector(-10026, 5618, 48), lacet = 180 },
		},






		abattant = { centre = Vector(-10058, 5586, 79), x = { -10070, -10046 }, y = { 5570, 5602 },
			salle = Vector(-10020, 5586, 48), derriere = Vector(-10100, 5600, 48), lacet_salle = 0, lacet_derriere = 0 },



		reserve = { caisse = Vector(-10100, 5546, 48), lacet = 90, pres = Vector(-10100, 5580, 48),

			pile = { Vector(-11, 0, 0), Vector(11, 0, 0), Vector(-11, 0, 14), Vector(11, 0, 14), Vector(-11, 0, 28), Vector(11, 0, 28) } },


		employe = { pos = Vector(-10104, 5686, 48), lacet = 0 },
		rayon_sortie = 900,
	},

	club = {
		boite = { Vector(-8220, 1975, -560), Vector(-5990, 3275, -160) },
		zone = { centre = Vector(-7100, 2620, -480), rayon = 2200 },


		echelle = Vector(-8234, 1516, 8),
		plaque = "egout_enter_grille",
		piste = { centre = Vector(-6880, 2621, -504), min = Vector(-7450, 2300, -504), max = Vector(-6420, 2950, -504),


			danse = { Vector(-6700, 2420, -504), Vector(-6740, 2500, -504), Vector(-6700, 2745, -504), Vector(-6740, 2825, -504),
				Vector(-6850, 2420, -504), Vector(-6890, 2500, -504), Vector(-6850, 2745, -504), Vector(-6890, 2825, -504) } },
		boule = Vector(-6722, 2621, -330),



		boule_modele = "models/props/slow/spiegelkugel/slow_spiegelkugel.mdl",




		marches = {
			{ min = Vector(-6512, 2716, -504), max = Vector(-6462, 2756, -488) },
			{ min = Vector(-6512, 2486, -504), max = Vector(-6462, 2526, -488) },
		},




		sono = { pos = Vector(-6300, 2621, -472), lacet = 180 },
		pupitre_lumieres = { pos = Vector(-6300, 2549, -472), lacet = 180 },


		dj = Vector(-6266, 2621, -472), dj_lacet = 180,
		devant_dj = Vector(-6350, 2621, -472),




		disques = { Vector(-6291, 2607, -422), Vector(-6291, 2621, -422), Vector(-6291, 2635, -422) },


		pupitre_porte = { pos = Vector(-8030, 2650, -472), lacet = 90 },



		sas = {
			patron = Vector(-7928, 2706, -472), patron_lacet = 195,


			file = { Vector(-8050, 2668, -472), Vector(-8090, 2668, -472), Vector(-8130, 2668, -472), Vector(-8170, 2668, -472) },
			lacet = 0,
			cordon = Vector(-8008, 2668, -472),
			porte_club = Vector(-7880, 2668, -472),
			sortie = Vector(-8186, 2714, -472),




			couloir_y = 2714,
			arrivee = Vector(-8186, 2668, -472),


			portes = { "club_door_area", "club_door_area_2" },

			panneau = { pos = Vector(-7990, 2737, -428), lacet = 270, echelle = 0.075 },
		},


		comptoir = { seau = { pos = Vector(-7755, 2470, -472), lacet = 0 }, barman = Vector(-7860, 2397, -472),
			magnum = { pos = Vector(-7755, 2430, -472), lacet = 0 } },
















		salons = {
			{ id = "sud", nom = "Carré VIP sud", centre = Vector(-7331, 2045, -472),
				table = { pos = Vector(-7331, 2040, -472), lacet = 0, haut = 23.3 },
				places = { { pos = Vector(-7390.8, 2028, -447), lacet = 0, assis = true }, { pos = Vector(-7272, 2062, -447), lacet = 180, assis = true } } },
			{ id = "nord", nom = "Carré VIP nord", centre = Vector(-7331, 3197, -472),
				table = { pos = Vector(-7331, 3192, -472), lacet = 0, haut = 23.3 },
				places = { { pos = Vector(-7390.8, 3180, -447), lacet = 0, assis = true }, { pos = Vector(-7272, 3214, -447), lacet = 180, assis = true } } },
		},



		table_piste = { id = "piste", nom = "Table de la piste", centre = Vector(-7380, 2621, -504),
			table = { pos = Vector(-7380, 2621, -504), lacet = 0, haut = 36.8 },
			places = { { pos = Vector(-7380, 2588, -504), lacet = 90 }, { pos = Vector(-7380, 2654, -504), lacet = 270 } } },



		chemin = {
			rue = { pos = Vector(-8234, 1516, 8), lieu = "le club : plaque d'égout", etiquette = "Plaque d'égout" },
			palier = { pos = Vector(-8419, 1940, -472), lieu = "le club : porte des égouts", etiquette = "Porte des égouts" },
			canal = { pos = Vector(-8197, 2686, -472), lieu = "le club : le long du canal", etiquette = "Entrée du club" },


			dans_canal = { pos = Vector(-8270, 2300, -472), lieu = "le club : saute sur le quai", etiquette = "Saute sur le quai" },
		},
		canal = { x = { -8480, -8300 }, y = { 1930, 3330 }, z = -488 },


		egouts = { Vector(-8700, 1400, -620), Vector(-5900, 4100, -100) },




		sortie = {
			sas = { pos = Vector(-8197, 2686, -472), lieu = "le bar : sortie du club", etiquette = "Sortie du club" },
			porte = { pos = Vector(-8419, 1940, -472), lieu = "le bar : porte des égouts", etiquette = "Porte des égouts" },
			echelle = { pos = Vector(-8242, 1656, -440), lieu = "le bar : échelle de service", etiquette = "Échelle de service" },
			palier = { pos = Vector(-8234, 1516, 8), lieu = "le bar : remonte l'échelle", etiquette = "La rue" },
			dans_canal = { pos = Vector(-8270, 2300, -472), lieu = "le bar : saute sur le quai", etiquette = "Saute sur le quai" },
		},



		echelle_service = { pos = Vector(-8242, 1656, -479), lacet = 90, haut = Vector(-8242, 1620, -361) },
	},
}






CB.ingredients = {
	rhum = { nom = "Rhum", court = "RHUM", genre = "dose", debit = 2, couleur = { 196, 120, 48 }, alcool = true, skin = 0 },
	vodka = { nom = "Vodka", court = "VODKA", genre = "dose", debit = 2, couleur = { 226, 236, 246 }, alcool = true, skin = 1 },
	tequila = { nom = "Tequila", court = "TEQUILA", genre = "dose", debit = 2, couleur = { 236, 206, 112 }, alcool = true, skin = 2 },
	triple = { nom = "Triple sec", court = "TRIPLE SEC", genre = "dose", debit = 2, couleur = { 250, 160, 48 }, alcool = true, skin = 3 },
	sirop = { nom = "Sirop de sucre", court = "SIROP", genre = "dose", debit = 2, couleur = { 246, 240, 214 }, skin = 4 },
	cranberry = { nom = "Cranberry", court = "CRANBERRY", genre = "dose", debit = 4, couleur = { 196, 24, 58 }, skin = 5 },
	cola = { nom = "Cola", court = "COLA", genre = "dose", debit = 4, couleur = { 66, 30, 18 }, gazeux = true },
	eau_gazeuse = { nom = "Eau gazeuse", court = "EAU GAZ.", genre = "dose", debit = 4, couleur = { 206, 232, 250 }, gazeux = true },
	citron = { nom = "Citron vert", court = "CITRON", genre = "dose", debit = 2, couleur = { 168, 214, 72 } },
	tireuse = { nom = "Pression", court = "PRESSION", genre = "dose", debit = 12.5, couleur = { 238, 178, 50 }, mousse = true },
	glace = { nom = "Glace", genre = "ajout" },
	menthe = { nom = "Menthe", genre = "ajout", couleur = { 60, 170, 80 } },
}
CB.verres = {
	coupe = { nom = "Coupe", article = "une coupe" }, tumbler = { nom = "Tumbler", article = "un tumbler" },
	highball = { nom = "Highball", article = "un highball" }, pinte = { nom = "Pinte", article = "une pinte" },
}



CB.recettes = {
	{ id = "mojito", nom = "Mojito", niveau = 1, verre = "highball",
		lignes = { { "glace" }, { "menthe" }, { "rhum", 4 }, { "citron", 2 }, { "sirop", 2 }, { "eau_gazeuse", 6 } } },
	{ id = "cuba", nom = "Cuba libre", niveau = 1, verre = "highball",
		lignes = { { "glace" }, { "rhum", 4 }, { "cola", 8 }, { "citron", 2 } } },
	{ id = "vodka_cranberry", nom = "Vodka cranberry", niveau = 1, verre = "highball", ma = true,
		lignes = { { "glace" }, { "vodka", 4 }, { "cranberry", 8 } } },
	{ id = "pression", nom = "Pression", niveau = 1, verre = "pinte", ma = true, lignes = { { "tireuse", 25 } } },
	{ id = "margarita", nom = "Margarita", niveau = 3, verre = "coupe", secoue = true, ma = true,
		lignes = { { "tequila", 4 }, { "triple", 2 }, { "citron", 2 } } },
	{ id = "cosmopolitan", nom = "Cosmopolitan", niveau = 5, verre = "coupe", secoue = true,
		lignes = { { "vodka", 4 }, { "triple", 2 }, { "cranberry", 4 }, { "citron", 2 } } },
	{ id = "caipiroska", nom = "Caïpiroska", niveau = 8, verre = "tumbler", ma = true,
		lignes = { { "glace" }, { "citron", 2 }, { "sirop", 2 }, { "vodka", 5 } } },
	{ id = "long_island", nom = "Long Island", niveau = 11, verre = "highball",
		lignes = { { "glace" }, { "rhum", 2 }, { "vodka", 2 }, { "tequila", 2 }, { "triple", 2 }, { "citron", 2 }, { "cola", 4 } } },
}
BT.Recettes = {}
for i, r in ipairs(CB.recettes) do r.n = i BT.Recettes[r.id] = r end




CB.clients = {
	{ id = "lea", nom = "Léa", genre = "femme", merci = "Parfait, exactement comme je l'aime !" },
	{ id = "karim", nom = "Karim", genre = "homme", merci = "Toi, tu connais ton métier." },
	{ id = "ines", nom = "Inès", genre = "femme", merci = "Il est magnifique, merci !" },
	{ id = "marco", nom = "Marco", genre = "homme", merci = "Santé ! Je reviens demain." },
	{ id = "chloe", nom = "Chloé", genre = "femme", merci = "Trop bon, je le prends en photo." },
	{ id = "yanis", nom = "Yanis", genre = "homme", merci = "Rapide et bon, j'adore." },
	{ id = "nora", nom = "Nora", genre = "femme", merci = "Meilleur bar de Rockford." },
	{ id = "hugo", nom = "Hugo", genre = "homme", merci = "Ça, c'est un vrai cocktail." },
	{ id = "jade", nom = "Jade", genre = "femme", merci = "Un délice, merci beaucoup." },
	{ id = "samir", nom = "Samir", genre = "homme", merci = "Pile ce qu'il me fallait." },
	{ id = "manon", nom = "Manon", genre = "femme", merci = "Je vais en recommander un !" },
	{ id = "enzo", nom = "Enzo", genre = "homme", merci = "Chapeau, barman." },
}

CB.habitue = { id = "marcel", nom = "Marcel", genre = "homme", merci = "Toujours parfait, mon grand." }









CB.comptoir = {
	duree_ref = 1.25, clients = 3, clients_niv8 = 4,
	patience = { 85, 65 },
	par_ligne = 4,
	marche_s = 3.5,
	apres_s = 3,
	memoire_s = 6,
	tap_s = 0.2,
	verse_max_s = 6,
	marge = { 0.18, 0.12 },
	marge_min = 0.5,
	pourboire = 0.12,
	presse = 0.3,
}








CB.rush = {
	duree_ref = 2.75, clients = 6, clients_happy = 8, places = 3,
	vague = 3,
	patience = { 90, 75 },
	par_ligne = 4,
	arrivee_s = 8,
	vague_max_s = 30,
	parfait_pourboire = 0.8,
	pourboire_plein = 0.6,
	pourboire = 0.2,
	employe_s = 7,
	pile_max = 6,
}

CB.club = {
	duree_ref = 1.75, file = 6,
	ambiance_depart = 45, juste = 8, faux = -6,
	fenetre = 0.22, fenetre_pro = 0.3,
	transitions = { 2, 3 }, drops = { 1, 2 },
	choix_avance_s = 4,
	inactif_s = 60,
	transition_ok = 12, transition_proche = 6, raye = -10, drop = 14, drop_filtre = 2,
	humeur_bonne = 6, humeur_proche = 0, humeur_mauvaise = -4,
	notes = { parfait = 80, bien = 60, passable = 40 },
	filtre_s = 1.2,
	danseurs_max = 8,


	cue_mesures = 8,
}
CB.dress_codes = {
	{ id = "chic", nom = "Chic : costume exigé", accepte = { costume = true, soiree = true } },
	{ id = "pas_travail", nom = "Pas de tenue de travail", accepte = { costume = true, soiree = true, decontracte = true } },
	{ id = "decontracte", nom = "Décontracté : pas de costume", accepte = { decontracte = true, soiree = true } },
}
CB.tenues_noms = { costume = "Costume", soiree = "Tenue de soirée", decontracte = "Décontractée", travail = "Tenue de travail" }

CB.vip = {
	duree_ref = 2.75, commandes = 8, commandes_max = 10,



	patience = 48,
	premiere_s = 6, entre_s = 11,
	vitesse_max = 200,
	grace_prise_s = 1.2,
	invite_s = 180, invites_max = 15, invite_part = 0.04,
	pourboire = 0.15,
	prix_bouteille = 15000, part_caisse = 0.5, joueur_delai_s = 600, confirmer_s = 6,
	porte_theme = 3,
	danseurs = 6,
}
CB.soiree = {
	duree = 360, dans_min = { 2, 30 }, dans_defaut = 2, nom_max = 32, message_max = 140,
	themes = {
		{ id = "chic", nom = "Chic", code = 1, couleurs = { Color(245, 195, 74), Color(244, 247, 243), Color(190, 150, 80) } },
		{ id = "neon", nom = "Néon", code = 2, couleurs = { Color(255, 70, 160), Color(80, 200, 255), Color(150, 110, 255) } },
		{ id = "annees80", nom = "Années 80", code = 3, couleurs = { Color(255, 90, 200), Color(60, 230, 255), Color(255, 209, 102) } },
		{ id = "tropical", nom = "Tropicale", code = 2, couleurs = { Color(80, 220, 140), Color(255, 159, 67), Color(255, 220, 90) } },
	},
}





BT.Effets = {
	A = { "Shaker pro : le shaker chromé, 5 coups suffisent.", "Tireuse double : la pression coule 50 % plus vite.",
		"Comptoir rétroéclairé : ton comptoir s'allume.", "Glace pilée : la glace se met d'elle-même dans le verre.",
		"Bar à champagne : deux bouteilles VIP à la fois." },
	B = { "Enceintes : la musique porte dans tout le club.", "Platines pro : la fenêtre « sur le temps » s'élargit.",
		"Lasers : le drop lance les lasers.", "Mur LED : un mur d'images derrière la cabine.",
		"Étincelles froides : des gerbes à chaque drop." },
	C = { "Frigo : plus de bouteilles en stock.", "Chambre froide.", "Cave.", "Cave à millésimes.", "Réserve climatisée." },
	stock = "Chaque verre servi sort de ton stock de bouteilles : sans bouteilles, aucun client ne vient.",
}





local VISE = { verre = { 4.5, 4.5 }, glace = { 4, 6 }, menthe = { 2.5, 4.5 }, citron = { 6, 4 }, shaker = { 6, 4 },
	tireuse = { 15, 6 }, dose = { 9, 4.5 } }

function BT.ObjetsPoste()
	if BT._poste then return BT._poste, BT._posteParId end
	local P = CB.lieux.bar.poste
	local l, par = {}, {}
	for _, o in ipairs(P.objets) do
		local x = o.rang == "derriere" and P.derriere or P.devant
		local v = VISE[o.id] or VISE[o.genre] or VISE.dose
		local it = { id = o.id, genre = o.genre, base = Vector(x, o.y, P.tapis.z), pos = Vector(x, o.y, P.tapis.z + v[1]),
			rayon = v[2], portee = 100, cle = o.id }
		l[#l + 1] = it
		par[o.id] = it
	end
	BT._poste, BT._posteParId = l, par
	return l, par
end


function BT.Buste(pos) return Vector(pos.x, pos.y, pos.z + 46) end
function BT.Tete(pos) return Vector(pos.x, pos.y, pos.z + 80) end

function BT.BusteInvite(place)
	if not place.assis then return BT.Buste(place.pos) end
	return Vector(place.pos.x, place.pos.y, place.pos.z + 14)
end



function BT.Palier(ent, ligne)
	local m = istable(ent) and ent.materiel
	return math.Clamp(floor(tonumber(m and m[ligne]) or 0), 0, 5)
end

function BT.Dans(pos, boite)
	if not (isvector(pos) and boite) then return false end
	local a, b = boite[1], boite[2]
	return pos.x >= a.x and pos.x <= b.x and pos.y >= a.y and pos.y <= b.y and pos.z >= a.z and pos.z <= b.z
end




function BT.GuideClub(pos)
	local LC = CB.lieux.club
	if not isvector(pos) or BT.Dans(pos, LC.boite) then return nil end

	if pos.z > -100 or not BT.Dans(pos, LC.egouts) then return LC.chemin.rue end
	if pos.y < 1925 then return LC.chemin.palier end
	local K = LC.canal
	if K and pos.z < K.z and pos.x > K.x[1] and pos.x < K.x[2] and pos.y > K.y[1] and pos.y < K.y[2] then
		return LC.chemin.dans_canal
	end
	return LC.chemin.canal
end



function BT.GuideSortie(pos)
	local LC = CB.lieux.club
	if not isvector(pos) or pos.z > -100 or not BT.Dans(pos, LC.egouts) then return nil end
	local S = LC.sortie
	if pos.z > -420 then return S.palier end
	if BT.Dans(pos, LC.boite) then return S.sas end
	local K = LC.canal
	if K and pos.z < K.z and pos.x > K.x[1] and pos.x < K.x[2] and pos.y > K.y[1] and pos.y < K.y[2] then return S.dans_canal end
	if pos.y >= 1925 then return S.porte end
	return S.echelle
end


function BT.DerriereBar(pos)
	if not isvector(pos) then return false end
	local B = CB.lieux.bar
	return BT.Dans(pos, B.boite) and pos.x < B.abattant.x[1] - 10 and pos.y > B.reserve.caisse.y - 20 and pos.y < 5720
end



local ABAT
function BT.ViseAbattant(o, d)
	local CM = KvnEntreprises.Commandes
	if not (CM and CM.Meilleure and isvector(o) and isvector(d)) then return false end
	local A = CB.lieux.bar.abattant
	ABAT = ABAT or { { pos = Vector(A.centre.x, A.centre.y, A.centre.z - 8), rayon = 18, portee = 110 } }
	return CM.Meilleure(o, d, ABAT, 6, 110) ~= nil
end













BT.Barmen = BT.Barmen or setmetatable({}, { __mode = "k" })
local function crochetsBarmen()
	if next(BT.Barmen) == nil then
		hook.Remove("ShouldCollide", "KvnEnt_BoiteBarmen")
		hook.Remove("PrePlayerDraw", "KvnEnt_BoiteBarmen")
		return
	end
	hook.Add("ShouldCollide", "KvnEnt_BoiteBarmen", function(a, b)
		if a.kvnBarSeul then
			if a ~= b and b:IsPlayer() then return false end
		elseif b.kvnBarSeul then
			if a:IsPlayer() then return false end
		elseif a.kvnBarman and b.kvnBarman then
			return false
		end
	end)

	if CLIENT then
		hook.Add("PrePlayerDraw", "KvnEnt_BoiteBarmen", function(p)
			local moi = LocalPlayer()
			if p ~= moi and p.kvnBarman and IsValid(moi) and moi.kvnBarman then return true end
		end)
	end
end
function BT.EstBarman(e) return IsValid(e) and e.kvnBarman == true end



function KvnEntreprises.Traversent(a, b)
	return a.kvnBarSeul == true or b.kvnBarSeul == true or (a.kvnBarman == true and b.kvnBarman == true)
end



local function regles(ply)
	local actif = ply.kvnBarman == true or ply.kvnBarSeul == true
	BT.Barmen[ply] = actif or nil
	crochetsBarmen()
	local I = KvnEntreprises.Instances
	local enInstance = SERVER and I and I.Tag and I.Tag[ply] ~= nil
	if enInstance or not ply.SetCustomCollisionCheck then return end
	if actif and ply.kvnBarmanColl == nil then
		ply.kvnBarmanColl = ply.GetCustomCollisionCheck and ply:GetCustomCollisionCheck() or false
		ply:SetCustomCollisionCheck(true)
	elseif not actif and ply.kvnBarmanColl ~= nil then
		ply:SetCustomCollisionCheck(ply.kvnBarmanColl == true)
		ply.kvnBarmanColl = nil
	else
		return
	end
	if ply.CollisionRulesChanged then ply:CollisionRulesChanged() end
end



function BT.Barman(ply, oui)
	if not (IsValid(ply) and ply:IsPlayer()) then return end
	oui = oui == true
	if SERVER and ply:GetNW2Bool("kvn_ent_barman", false) ~= oui then ply:SetNW2Bool("kvn_ent_barman", oui) end
	if (ply.kvnBarman == true) == oui then return end
	ply.kvnBarman = oui or nil
	regles(ply)
end



function BT.Seul(ply, oui)
	if not (IsValid(ply) and ply:IsPlayer()) then return end
	oui = oui == true
	if SERVER and ply:GetNW2Bool("kvn_ent_bar_seul", false) ~= oui then ply:SetNW2Bool("kvn_ent_bar_seul", oui) end
	if (ply.kvnBarSeul == true) == oui then return end
	ply.kvnBarSeul = oui or nil
	regles(ply)
end


if CLIENT then
	hook.Add("EntityNetworkedVarChanged", "KvnEnt_BoiteBarmen", function(ent, nom, _, nouveau)
		if not (IsValid(ent) and ent:IsPlayer()) then return end
		if nom == "kvn_ent_barman" then BT.Barman(ent, nouveau == true)
		elseif nom == "kvn_ent_bar_seul" then BT.Seul(ent, nouveau == true) end
	end)
end



function BT.GuideBar(pos)
	if BT.DerriereBar(pos) then return nil end
	local A = CB.lieux.bar.abattant
	return { pos = A.centre, etiquette = "Abattant · E pour passer" }
end



function BT.PatienceClient(cfg, niveau, n0, n1, recette)
	local base = BT.Echelle(niveau, n0, n1, cfg.patience[1], cfg.patience[2])
	local lignes = recette and recette.lignes and #recette.lignes or 3
	return base + (cfg.par_ligne or 0) * max(0, lignes - 3) + ((recette and recette.secoue) and (cfg.par_ligne or 0) or 0)
end


function BT.Echelle(n, n0, n1, v0, v1)
	local t = math.Clamp(((tonumber(n) or n0) - n0) / max(1, n1 - n0), 0, 1)
	return v0 + (v1 - v0) * t
end


function BT.Marge(cible, n)
	local m = CB.comptoir.marge
	return max(CB.comptoir.marge_min, cible * BT.Echelle(n, 1, 25, m[1], m[2]))
end


function BT.Dose(cible, dose, n)
	local m = BT.Marge(cible, n)
	dose = tonumber(dose) or 0
	if dose < cible - m then return "court" end
	if dose > cible + m then return "trop" end
	return "juste"
end


function BT.Debit(id, ent)
	local x = CB.ingredients[id]
	if not x then return 0 end
	if id == "tireuse" and BT.Palier(ent, "A") >= 2 then return x.debit * 1.5 end
	return x.debit
end


function BT.Coups(ent) return BT.Palier(ent, "A") >= 1 and 5 or 6 end


function BT.RecettesOuvertes(n)
	local l = {}
	for _, r in ipairs(CB.recettes) do if n >= r.niveau then l[#l + 1] = r end end
	return l
end



function BT.Maison(entId)
	local h = E.Hash and E.Hash("maison:" .. tostring(entId)) or 7
	local verres = { "highball", "tumbler", "coupe" }
	local alcools = { "rhum", "vodka", "tequila", "triple" }
	local softs = { "cranberry", "citron", "sirop", "cola", "eau_gazeuse" }
	local v = verres[h % 3 + 1]
	local i1 = floor(h / 3) % 4
	local a1 = alcools[i1 + 1]
	local a2 = alcools[(i1 + 1 + floor(h / 12) % 3) % 4 + 1]
	local s = softs[floor(h / 36) % 5 + 1]
	local lignes = {}
	if v ~= "coupe" then lignes[#lignes + 1] = { "glace" } end
	lignes[#lignes + 1] = { a1, 4 }
	lignes[#lignes + 1] = { a2, 2 }
	lignes[#lignes + 1] = { s, (s == "cola" or s == "eau_gazeuse" or s == "cranberry") and 6 or 2 }
	return { id = "maison", nom = "Cocktail de la maison", niveau = 12, verre = v, secoue = v == "coupe", lignes = lignes, maison = true }
end



function BT.NoteVerre(ecarts, ratio, parti)
	if parti then return 1 end
	ecarts = tonumber(ecarts) or 0
	if ecarts == 0 and (tonumber(ratio) or 0) >= 0.5 then return 4 end
	if ecarts <= 1 then return 3 end
	if ecarts <= 2 then return 2 end
	return 1
end

local NOTES = { "echec", "passable", "bien", "parfait" }
BT.NOTES = NOTES

function BT.Moyenne(notes)
	if #notes == 0 then return "echec" end
	local s = 0
	for _, n in ipairs(notes) do s = s + n end
	return NOTES[math.Clamp(floor(s / #notes + 0.5), 1, 4)]
end


function BT.Accepte(code, client, double)
	if client.ivre then return false, "Il a trop bu" end
	local dc = CB.dress_codes[code] or CB.dress_codes[1]
	if not dc.accepte[client.tenue] then return false, CB.tenues_noms[client.tenue] or "Pas la bonne tenue" end
	if double and client.casquette then return false, "Pas de casquette ce soir" end
	return true
end


function BT.PosPiste(p, debut, t)
	if not p then return 0 end
	return ((t - debut) % p.duree + p.duree) % p.duree
end


function BT.TempsFort(p, debut, t)
	local pos = BT.PosPiste(p, debut, t)
	local k = floor(pos / p.mesure + 0.5)
	return k, pos - k * p.mesure
end


function BT.ProchaineMesure(p, debut, t, avance)
	local x = (t + (avance or 0)) - debut
	return debut + math.ceil(x / p.mesure) * p.mesure
end


function BT.ProchainDrop(p, debut, t, avance)
	local x = (t + (avance or 0)) - debut
	local tour = floor(x / p.duree)
	for k = tour, tour + 1 do
		for _, d in ipairs(p.drops) do
			if k * p.duree + d >= x then return debut + k * p.duree + d end
		end
	end
	return debut + (tour + 2) * p.duree + p.drops[1]
end


function BT.ProchainePhrase(p, debut, t, avance, mesures)
	local ph = p.mesure * (mesures or 8)
	local x = (t + (avance or 0)) - debut
	return debut + math.ceil(x / ph) * ph
end

function BT.Piste(n) return CB.pistes[n] end

function BT.PistesOuvertes(n)
	local l = {}
	for i, p in ipairs(CB.pistes) do if n >= p.niveau then l[#l + 1] = i end end
	return l
end



BT.Bonus = {
	[1] = "depart", [9] = "relance:1", [15] = "telephone", [17] = "enseigne", [20] = "contrats", [25] = "auto_stock",
	[35] = "relance:2", [47] = "insigne_vehicule", [49] = "titre_tab", [50] = "legende",
}

function BT.ConstruireDeblocages(def)
	return E.ConstruireDeblocages(def, BT.Bonus, function(n, ajouter)
		for _, r in ipairs(CB.recettes) do
			if r.niveau == n and n > 1 then ajouter("recette", "recette:" .. r.id, "Recette : " .. r.nom) end
		end
		if n == 12 then ajouter("recette", "recette:maison", "Recette : le cocktail de la maison") end
		for _, p in ipairs(CB.pistes) do
			if p.niveau == n and n > 26 then ajouter("piste", "piste:" .. p.id, "Playlist : « " .. p.nom .. " »") end
		end
	end)
end



local OUVERTURE = { [BT.CMD.comptoir] = 1, [BT.CMD.rush] = 13, [BT.CMD.club] = 26, [BT.CMD.vip] = 38 }
BT.Ouverture = OUVERTURE
local function brancher()
	local def = E.Domaines and E.Domaines.boite
	if not def then return end
	local liste, cles = BT.ConstruireDeblocages(def)
	BT.Deblocages, BT.CleNiveau = liste, cles
	def.debloque = function(_, cle, n)
		if OUVERTURE[cle] then return n >= OUVERTURE[cle] end
		local seuil = cles[cle]
		if seuil == nil then
			local r = string.match(cle, "^recette:(.+)$")
			if r == "maison" then return n >= 12 end
			if r and BT.Recettes[r] then return n >= BT.Recettes[r].niveau end
			local p = string.match(cle, "^piste:(.+)$")
			for _, x in ipairs(CB.pistes) do if x.id == p then return n >= x.niveau end end
			return false
		end
		return n >= seuil
	end
end
brancher()
hook.Add("KvnEnt_Domaine", "KvnEnt_Boite", function(id) if id == "boite" then brancher() end end)

