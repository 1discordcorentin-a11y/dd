-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/sh_config_monde.lua










KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
E.Config = E.Config or {}
local C = E.Config





C.MetiersCategories = { ["Légal"] = true }
C.MetiersExclus = { afk = true }



C.BureauClasse = "kvn_ent_bureau"
C.BureauPorteeOrdi = 110
C.BureauOrPrestige = 3
















C.Bureaux = {
	[1] = {
		nom = "Bureau de départ",
		modele = { "models/kaven/entreprises/bureau_1.mdl", "models/props_interiors/furniture_desk01a.mdl" },
		lacet = 0,
		ordi = Vector(-4, 0, 29.53),
		chaise = { modele = { "models/kaven/entreprises/fauteuil_1.mdl", "models/props_c17/chair_office01a.mdl" },
			pos = Vector(38, 0, 0), ang = Angle(0, 180, 0) },
		deco = {
			{ modele = { "models/kaven/entreprises/plante_bureau.mdl" }, pos = Vector(-6, 26, 0) },
		},
	},
	[2] = {
		nom = "Bureau pro",



		modele = { "models/kaven/entreprises/bureau_2.mdl", "models/props_wasteland/controlroom_desk001b.mdl" },
		lacet = 0,
		ordi = Vector(-27, -11.5, 29.53),
		chaise = { modele = { "models/kaven/entreprises/fauteuil_2.mdl", "models/props_c17/chair_office01a.mdl" },
			pos = Vector(36, 0, 0), ang = Angle(0, 180, 0) },
		deco = {

			{ modele = { "models/kaven/entreprises/lampe_architecte.mdl" }, pos = Vector(18, 33, 0), ang = Angle(0, 200, 0) },
			{ modele = { "models/kaven/entreprises/cadre_photo.mdl" }, pos = Vector(34, 27, 0), ang = Angle(0, -60, 0), logo = true },
			{ modele = { "models/kaven/entreprises/plante_bureau.mdl" }, pos = Vector(50, 36, 0) },
		},
	},
	[3] = {
		nom = "Bureau de direction",
		modele = { "models/kaven/entreprises/bureau_3.mdl", "models/props_combine/breendesk.mdl" },
		lacet = 0,
		ordi = Vector(-4, 0, 29.85),
		chaise = { modele = { "models/kaven/entreprises/fauteuil_3.mdl", "models/props_combine/breenchair.mdl" },
			pos = Vector(38, 0, 0), ang = Angle(0, 180, 0) },
		deco = {
			{ modele = { "models/kaven/entreprises/lampe_banquier.mdl" }, pos = Vector(-4, -27, 0) },
			{ modele = { "models/kaven/entreprises/plante_bureau.mdl" }, pos = Vector(13, -30, 0) },
			{ modele = { "models/kaven/entreprises/cadre_photo.mdl" }, pos = Vector(12, 27, 0), ang = Angle(0, -40, 0), logo = true },
			{ modele = { "models/kaven/entreprises/trophee.mdl" }, pos = Vector(-6, 30, 0), ang = Angle(0, 180, 0), skin = 0 },
		},
	},
	[4] = {
		nom = "Bureau de PDG",
		modele = { "models/kaven/entreprises/bureau_4.mdl", "models/props_combine/breendesk.mdl" },
		lacet = 0,
		ordi = Vector(-4, 0, 30.31),
		chaise = { modele = { "models/kaven/entreprises/fauteuil_4.mdl", "models/props_combine/breenchair.mdl" },
			pos = Vector(40, 0, 0), ang = Angle(0, 180, 0) },
		deco = {
			{ modele = { "models/kaven/entreprises/lampe_banquier.mdl" }, pos = Vector(-4, -32, 0) },
			{ modele = { "models/kaven/entreprises/plante_bureau.mdl" }, pos = Vector(14, -35, 0) },
			{ modele = { "models/kaven/entreprises/cadre_photo.mdl" }, pos = Vector(14, 31, 0), ang = Angle(0, -40, 0), logo = true },
			{ modele = { "models/kaven/entreprises/trophee.mdl" }, pos = Vector(-6, 35, 0), ang = Angle(0, 180, 0), skin = 1 },
		},
	},
	[5] = {
		nom = "Bureau Légende",
		modele = { "models/kaven/entreprises/bureau_5.mdl", "models/props_combine/breendesk.mdl" },
		lacet = 0,
		ordi = Vector(-5, 0, 30.71),
		chaise = { modele = { "models/kaven/entreprises/fauteuil_5.mdl", "models/props_combine/breenchair.mdl" },
			pos = Vector(43, 0, 0), ang = Angle(0, 180, 0) },


		deco = {
			{ modele = { "models/kaven/entreprises/lampe_banquier.mdl" }, pos = Vector(-6, -34, 0) },
			{ modele = { "models/kaven/entreprises/plante_bureau.mdl" }, pos = Vector(16, -37, 0) },
			{ modele = { "models/kaven/entreprises/cadre_photo.mdl" }, pos = Vector(16, 33, 0), ang = Angle(0, -40, 0), logo = true },
			{ modele = { "models/kaven/entreprises/trophee.mdl" }, pos = Vector(-8, 37, 0), ang = Angle(0, 180, 0), skin = 2, skin_or = 3 },
		},
	},
}


C.BureauOr = { skin = 1, materiau = "models/shiny", couleur = Color(255, 205, 90) }





C.Exclusifs = {
	classes = { oneprint = true },
	prefixes = { "ch_bitminer_", "zmlab2_", "zrms_", "zrush_", "zyb_", "zfs_", "ztm_", "zgo2_", "wms_" },
}




C.LocauxDomaines = { logistique = true, btp = true, immo = true }

















C.Locaux = {






	logistique = {
		{ id = "log_hangar5", nom = "Hangar 5 (quai nord)", noms = { "hangar5_garage", "hangar5_porte" }, actif = true, carte = "entreprises",
			pos = Vector(4744, -3432, 4), quais = { { pos = Vector(4680, -3998, 0), lacet = 270 } }, profondeur = 620,
			debords = { { id = "log_hangar5_repli_1", pos = Vector(3784, -3990, 0), lacet = 270 },
				{ id = "log_hangar5_repli_2", pos = Vector(3440, -3990, 0), lacet = 270 } } },
	},



	btp = {
		{ id = "btp_depot_zino", nom = "Dépôt ZI nord-ouest", noms = { "depot_zi_no_portail" }, actif = true, carte = "entreprises",
			pos = Vector(-8208, -1760, 10), tableau = { pos = Vector(-7760, -1960, 10), lacet = 0 },
			camion = { pos = Vector(-7848, -1760, 10), lacet = 0 } },
	},




	immo = {
		{ id = "immo_lascaris", nom = "Cabinet Lascaris", noms = { "immeuble2_agence", "immeuble2_agence_archives", "immeuble2_agence_service" },
			pos = Vector(11396, -6764, 76), actif = false },
		{ id = "immo_local6", nom = "Local 6 (ancienne bijouterie, Quartier Nord)", noms = { "jewer_door_1", "jewer_door_2" },
			pos = Vector(-3990, 5700, 8), actif = false },
		{ id = "immo_boutique3", nom = "Boutique 3 (face à la mairie)", noms = { "shop_door2_a", "shop_door1_b" },
			pos = Vector(-5900, 3900, 64), actif = false },
		{ id = "immo_galerie", nom = "Galerie du Quai (Ponchettes)", noms = { "ponchettes_galerie_entree", "ponchettes_galerie_reserve" },
			pos = Vector(13680, -6854, 76), actif = false },
		{ id = "immo_floreal_glacier", nom = "Palais Floréal, ancien glacier", noms = { "immeuble2_glacier", "immeuble2_glacier_jardin",
			"immeuble2_glacier_labo", "immeuble2_glacier_service" }, pos = Vector(11144, -6764, 76), actif = false },
		{ id = "immo_tabac_bd", nom = "Tabac-presse du boulevard (Palais Bellevue)", noms = { "immeuble1_tabac_rue", "immeuble1_tabac_ruelle",
			"immeuble1_tabac_reserve" }, pos = Vector(8970, -6688, 73), actif = false },
		{ id = "immo_gare_bureau", nom = "Bureau de l'exploitant (gare routière)", noms = { "gare_bureau_cour", "gare_bureau_guichets" },
			pos = Vector(-11271, 5744, 8), actif = false },
		{ id = "immo_gare_tabac", nom = "Tabac-presse de la gare routière", noms = { "gare_presse_rue", "gare_presse_hall" },
			pos = Vector(-11144, 5972, 8), actif = false },

		{ id = "immo_residence_1", nom = "Résidence moderne, appartement 1", noms = { "tommy_doorA1", "tommy_doorb2", "tommy_doorb1" },
			pos = Vector(-6400, 1250, 8), actif = false },
		{ id = "immo_residence_2", nom = "Résidence moderne, appartement 2", noms = { "tommy_doorb3", "tommy_doorb4", "tommy_doorA2" },
			pos = Vector(-5500, 1250, 8), actif = false },
	},
}
C.LocauxNomsDomaines = { logistique = "Logistique", btp = "BTP", immo = "Immobilier" }






















C.CasseLieux = {
	logistique = { actif = false, id = 900001, nom = "Hangar 5 (quai nord)", scenario = "remorque", pos = Vector(5030, -3900, 0), ang = Angle(0, 180, 0),
		rayon = 500, accroche = "La marchandise d'un patron de la Logistique attend dans une remorque, sur le quai du Hangar 5. Entrez par la porte du hangar." },
	btp = { actif = false, id = 900002, nom = "Dépôt ZI nord-ouest", scenario = "remorque", pos = Vector(-8220, -1760, 10), ang = Angle(0, 0, 0),
		rayon = 500, accroche = "Les matériaux d'un patron du BTP attendent dans une remorque, dans la cour du dépôt ZI nord-ouest. Entrez par le portail." },
}












C.PortesPartagees = {

	{ id = "chantier", titre = "BTP · Le Chantier", portes = { 3071 }, actif = true, carte = "entreprises", ouvrir = true },

	{ id = "concession_atelier", titre = "Automobile · atelier de la concession", noms = { "concession_atelier_garage" },
		actif = true, carte = "entreprises", ouvrir = true, instance = "auto" },




	{ id = "palace_chambres", titre = "Hôtel Castelmar · chambre %s", cles = "hotel", rotation = 90, fermer = true, actif = true,
		instance = "hotel", carte = "entreprises", noms = { "palace_ch102" } },
	{ id = "palace_chambres_clients", titre = "Hôtel Castelmar · chambre %s", rotation = 90, fermer = true, actif = true,
		carte = "entreprises", noms = { "palace_ch202", "palace_ch204", "palace_ch302", "palace_ch304", "palace_ch401",
			"palace_ch402", "palace_ch404" } },


	{ id = "palace_sdb", titre = "Hôtel Castelmar · salle de bains %s", cles = "hotel", actif = true, carte = "entreprises",
		ouvrir = true, noms = { "palace_ch102_sdb" } },



	{ id = "agence_lascaris", titre = "Agence immobilière · Cabinet Lascaris", actif = true, carte = "entreprises",
		ouvrir = true, noms = { "immeuble2_agence" } },
	{ id = "agence_lascaris_fermee", titre = "Agence immobilière · Cabinet Lascaris", actif = true, carte = "entreprises",
		fermer = true, noms = { "immeuble2_agence_archives", "immeuble2_agence_service" } },
}

























C.Instances = {
	logistique = {
		actif = true, carte = "entreprises", domaine = "logistique", nom = "ton entrepôt", titre = "Logistique · Hangar 5",
		interieur = "log_hangar5",


		boite = { Vector(4080, -4275, -40), Vector(5130, -3070, 470) },

		scelle = { Vector(4400, -3792, -16), Vector(5088, -3072, 420) },



		arrivee = { pos = Vector(4990, -3650, 4), ang = Angle(0, 170, 0) },


		entrees = { noms = { "hangar5_garage", "hangar5_porte" } },
		sorties = { "hangar5_porte" },
		cachees = { "hangar5_garage" },
		zone = 3000,



		repechage = { Vector(4180, -4200, 0), Vector(4430, -4200, 0), Vector(4680, -4200, 0), Vector(4930, -4200, 0),
			Vector(5080, -4200, 0) },
		bassin_marge = 600,











		decor = {
			{ modele = { "models/kaven/entreprises/rack_palettes.mdl", "models/props_wasteland/kitchen_shelf001a.mdl" },
				pos = Vector(4440, -3215, 4), ang = Angle(0, 0, 0) },
			{ modele = { "models/kaven/entreprises/rack_palettes.mdl", "models/props_wasteland/kitchen_shelf001a.mdl" },
				pos = Vector(4615, -3110, 4), ang = Angle(0, -90, 0) },
			{ modele = { "models/kaven/entreprises/rack_palettes.mdl", "models/props_wasteland/kitchen_shelf001a.mdl" },
				pos = Vector(4846, -3110, 4), ang = Angle(0, -90, 0) },
			{ modele = { "models/kaven/entreprises/palette_chargee.mdl", "models/props_junk/wood_crate002a.mdl" },
				pos = Vector(4454, -3705, 4.2), ang = Angle(0, 0, 0) },
			{ modele = { "models/kaven/entreprises/palette_chargee.mdl", "models/props_junk/wood_crate002a.mdl" },
				pos = Vector(4514, -3705, 4.2), ang = Angle(0, 0, 0) },
			{ modele = { "models/kaven/entreprises/transpalette.mdl", "models/props_junk/pushcart01a.mdl" },
				pos = Vector(4548, -3480, 4.2), ang = Angle(0, 90, 0) },
			{ modele = { "models/props_junk/wood_pallet001a.mdl" }, pos = Vector(4448, -3600, 8.6), ang = Angle(0, 90, 0) },
			{ modele = { "models/props_junk/wood_pallet001a.mdl" }, pos = Vector(4448, -3600, 17.2), ang = Angle(0, 84, 0) },
			{ modele = { "models/props_junk/wood_pallet001a.mdl" }, pos = Vector(4448, -3600, 25.8), ang = Angle(0, 93, 0) },


			{ modele = { "models/kaven/entreprises/palette_cartons_plats.mdl" }, pos = Vector(5044, -3175, 4), ang = Angle(0, 180, 0) },
			{ modele = { "models/kaven/entreprises/palette_cartons_plats.mdl" }, pos = Vector(5052, -3110, 4), ang = Angle(0, 180, 0) },
			{ modele = { "models/kaven/entreprises/vestiaire_metal.mdl", "models/props_lab/lockers.mdl" },
				pos = Vector(5064, -3280, 4), ang = Angle(0, 180, 0) },
			{ modele = { "models/kaven/entreprises/vestiaire_metal.mdl", "models/props_lab/lockers.mdl" },
				pos = Vector(5064, -3330, 4), ang = Angle(0, 180, 0) },
			{ modele = { "models/kaven/entreprises/poste_expedition.mdl", "models/props_c17/shelfunit01a.mdl" },
				pos = Vector(5060, -3470, 4), ang = Angle(0, 180, 0) },
			{ modele = { "models/props_c17/oildrum001.mdl" }, pos = Vector(5056, -3560, 4.3), ang = Angle(0, 0, 0) },
			{ modele = { "models/props_c17/oildrum001.mdl" }, pos = Vector(5056, -3604, 4.3), ang = Angle(0, 40, 0) },
		},

		limites = {
			{ Vector(4080, -3800, 0), Vector(4080, -4255, 0) },
			{ Vector(5130, -3800, 0), Vector(5130, -4005, 0) },
			{ Vector(5130, -4140, 0), Vector(5130, -4255, 0) },
		},
	},


	btp = {
		actif = true, carte = "entreprises", domaine = "btp", nom = "ton dépôt", titre = "BTP · dépôt ZI nord-ouest",
		interieur = "btp_depot_zino",
		boite = { Vector(-9216, -2080, -40), Vector(-7648, -1440, 420) },
		arrivee = { pos = Vector(-7760, -1860, 10), ang = Angle(0, 180, 0) },
		entrees = { noms = { "depot_zi_no_portail" } },
		sorties = { "depot_zi_no_portail" },
		zone = 3000,











		decor = {
			{ modele = { "models/kaven/entreprises/casiers_granulats.mdl" }, pos = Vector(-8500, -2004, 10.2), ang = Angle(0, 90, 0) },
			{ modele = { "models/kaven/entreprises/palette_parpaings.mdl", "models/kaven/entreprises/palette_chargee.mdl" },
				pos = Vector(-8262, -2030, 10.2), ang = Angle(0, 0, 0) },
			{ modele = { "models/kaven/entreprises/palette_parpaings.mdl", "models/kaven/entreprises/palette_chargee.mdl" },
				pos = Vector(-8204, -2030, 10.2), ang = Angle(0, 0, 0) },
			{ modele = { "models/kaven/entreprises/benne_chantier.mdl" }, pos = Vector(-8040, -2010, 10.2), ang = Angle(0, 0, 0) },
			{ modele = { "models/kaven/entreprises/gravats.mdl" }, pos = Vector(-7900, -2022, 10.2), ang = Angle(0, 30, 0) },
			{ modele = { "models/kaven/entreprises/barriere_heras.mdl" }, pos = Vector(-8292, -1468, 10.2), ang = Angle(0, 90, 0) },
			{ modele = { "models/kaven/entreprises/barriere_heras.mdl" }, pos = Vector(-8292, -1500, 10.2), ang = Angle(0, 90, 0) },
			{ modele = { "models/kaven/entreprises/barriere_heras.mdl" }, pos = Vector(-8292, -1532, 10.2), ang = Angle(0, 90, 0) },
			{ modele = { "models/kaven/entreprises/bungalow_chantier.mdl" }, pos = Vector(-8040, -1506, 10.2), ang = Angle(0, 270, 0) },
		},
	},



	auto = {
		actif = true, carte = "entreprises", domaine = "auto", nom = "ton atelier", titre = "Automobile · atelier",
		interieur_def = { id = "auto_atelier", nom = "Atelier de la concession", pos = Vector(-8200, 8330, 8) },
		boite = { Vector(-8680, 7744, -40), Vector(-7700, 8640, 480) },
		arrivee = { pos = Vector(-7820, 8372, 8), ang = Angle(0, 180, 0) },
		entrees = { noms = { "concession_atelier_garage" } },
		sorties = { "concession_atelier_garage" },
		cachees = { "concession_atelier_garage" },






		posees = {
			{ id = "hall", entree = true, sortie = true,
				arrivee = { pos = Vector(-8632, 7800, 8), ang = Angle(0, 90, 0) },
				pieces = {
					{ modele = "models/props/steinman/door_frame_black_double.mdl", pos = Vector(-8632, 7740, 56), ang = Angle(0, 90, 0) },
					{ modele = "models/anthon/door_new.mdl", pos = Vector(-8679, 7740, 54), ang = Angle(0, 270, 0), vantail = true },
					{ modele = "models/anthon/door_new.mdl", pos = Vector(-8585, 7740, 54), ang = Angle(0, 90, 0), vantail = true },



					{ modele = "models/hunter/plates/plate025x3.mdl", pos = Vector(-8690, 7740, 60), ang = Angle(0, 0, 90),
						materiau = "models/debug/debugwhite", couleur = Color(20, 20, 22) },
					{ modele = "models/hunter/plates/plate025x3.mdl", pos = Vector(-8574, 7740, 60), ang = Angle(0, 0, 90),
						materiau = "models/debug/debugwhite", couleur = Color(20, 20, 22) },
					{ modele = "models/hunter/plates/plate025x3.mdl", pos = Vector(-8632, 7740, 118.2), ang = Angle(90, 0, 90),
						materiau = "models/debug/debugwhite", couleur = Color(20, 20, 22) },
				} },
		},
		zone = 2500,
	},



	hotel = {
		actif = true, carte = "entreprises", domaine = "hotel", nom = "ton bureau", titre = "Hôtel Castelmar · chambres",
		interieur_def = { id = "hotel_ch102", nom = "Chambre 102", pos = Vector(7576, -6864, 344) },
		boite = { Vector(7472, -6975, 330), Vector(7680, -6748, 540) },
		arrivee = { pos = Vector(7520, -6800, 344), ang = Angle(0, 270, 0) },
		entrees = { noms = { "palace_ch102" } },
		sorties = { "palace_ch102" },


		ouvertes = { "palace_ch102_sdb" },
		zone = 1200,
	},






	immo = {
		actif = true, carte = "entreprises", temoin = "agence_immo_porte", domaine = "immo", nom = "ton agence",
		titre = "Agence immobilière",
		interieur_def = { id = "immo_agence", nom = "Agence immobilière", pos = Vector(10984, -6860, 72) },
		boite = { Vector(10840, -6988, 40), Vector(11128, -6732, 300) },
		arrivee = { pos = Vector(10984, -6880, 80), ang = Angle(0, 90, 0) },
		entrees = { noms = { "agence_immo_porte" } },
		sorties = { "agence_immo_porte" },
		zone = 1200,








		decor = {
			{ modele = { "models/kaven/entreprises/claustra_tasseaux.mdl" }, pos = Vector(10930, -6732, 72), ang = Angle(0, 270, 0) },
			{ modele = { "models/kaven/entreprises/chaise_visiteur.mdl", "models/props_c17/chair_office01a.mdl" },
				pos = Vector(10876, -6838, 72), ang = Angle(0, 90, 0) },
			{ modele = { "models/kaven/entreprises/chaise_visiteur.mdl", "models/props_c17/chair_office01a.mdl" },
				pos = Vector(10924, -6838, 72), ang = Angle(0, 90, 0) },

			{ modele = { "models/kaven/entreprises/canape_agence.mdl" }, pos = Vector(10858, -6924, 72), ang = Angle(0, 0, 0) },
			{ modele = { "models/kaven/entreprises/fauteuil_lounge.mdl" }, pos = Vector(10955, -6948, 72), ang = Angle(0, 160, 0) },
			{ modele = { "models/kaven/entreprises/table_basse.mdl" }, pos = Vector(10915, -6930, 72), ang = Angle(0, 0, 0) },
			{ modele = { "models/kaven/entreprises/tapis_berbere.mdl" }, pos = Vector(10912, -6932, 72), ang = Angle(0, 0, 0),
				sans_collision = true },
			{ modele = { "models/kaven/entreprises/enfilade_chene.mdl" }, pos = Vector(11110, -6830, 72), ang = Angle(0, 180, 0) },
			{ modele = { "models/kaven/entreprises/maquette_immeuble.mdl" }, pos = Vector(11110, -6830, 101.5), ang = Angle(0, 180, 0) },
			{ modele = { "models/kaven/entreprises/presentoir_vitrine.mdl" }, pos = Vector(10920, -6976, 72), ang = Angle(0, 270, 0) },
			{ modele = { "models/kaven/entreprises/olivier_pot.mdl" }, pos = Vector(11105, -6755, 72), ang = Angle(0, 0, 0) },
			{ modele = { "models/kaven/entreprises/suspension_globe.mdl" }, pos = Vector(10915, -6930, 236.7), ang = Angle(0, 0, 0),
				sans_collision = true },
			{ modele = { "models/kaven/entreprises/suspension_globe.mdl" }, pos = Vector(11060, -6830, 236.7), ang = Angle(0, 0, 0),
				sans_collision = true },
			{ modele = { "models/kaven/entreprises/suspension_globe.mdl" }, pos = Vector(10900, -6815, 236.7), ang = Angle(0, 0, 0),
				sans_collision = true },
		},
	},
}

C.InstancesReglages = {
	fondu = 0.3,
	delai_e = 1,
	ronde = 0.25,
	balayage = 4,
	alerte_limite = 100,
	voix = 1000,
	portee_invite = 250,
	porte_invite = 400,
	portee_e = 110,
	invites_max = 8,
	portee_suite = 400,
	portee_staff = 700,
	orphelin = 150,



	refuge = {
		entrave = true,
		escorte = true,
		combat_s = 20,
		belier = 110,
		vehicule = true,
		mort_courte = true,
		casse_police = true,
		braqueur = true,
		braquage_s = 300,
	},

	exclues = { kvn_ent_client = true, kvn_ent_hotel_client = true, gmod_hands = true, predicted_viewmodel = true, viewmodel = true },
}





C.TenueRepos = 0.3



C.PnjClasse = "kvn_ent_client"
C.PnjMaxParPatron = 4
C.PnjMaxTotal = 40
C.PnjVieMax = 1800
C.PnjMargeEdicts = 400
C.PnjModeles = {
	"models/player/group01/male_02.mdl", "models/player/group01/female_01.mdl", "models/player/group01/male_04.mdl",
	"models/player/group01/female_04.mdl", "models/player/group01/male_09.mdl",
}
C.PnjBoite = { Vector(-13, -13, 0), Vector(13, 13, 72) }

