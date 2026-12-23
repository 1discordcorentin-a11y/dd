-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/domaines/immo/sh_immo.lua
















local E = KvnEntreprises
local C = E.Config
E.Immo = E.Immo or {}
local IM = E.Immo

IM.NET = "kvn_ent_immo"


IM.MASQUE = MASK_PLAYERSOLID_BRUSHONLY or 81931
if SERVER then util.AddNetworkString(IM.NET) end

IM.OP = { DEBUT = 1, PNJ = 2, DIT = 3, PHOTO = 4, ETAT = 5, FIN = 6, ALERTE = 7, BRAQUE = 8 }
IM.GENRE = { VISITE = 1, PHOTO = 2, LOYERS = 3, STAGING = 4 }

IM.REACTION = { RIEN = 0, COEUR = 1, BOF = 2, MOUE = 3, QUESTION = 4, COLERE = 5, RIRE = 6, MERCI = 7 }

IM.PNJ = { ATTEND = 0, SUIT = 1, PART = 2, CHEMIN = 3, PERDU = 4 }

IM.ETAT = { VENDU = 1, REGARDE = 2, LAMPE = 3, RANGE = 4, APPAREIL = 5, MEUBLE = 6, POSE = 7, CRITERES = 8,
	SAC = 10, CHEMIN = 11, CARTON = 12, PRIX = 13, LOCATAIRE = 14 }

IM.ID = { visite = "visite", photo = "photos", loyers = "loyers", staging = "staging" }

IM.ID.rdv = "immo_rdv"






C.Modeles = C.Modeles or {}
C.Modeles.immo = {
	panneau = { "models/kaven/entreprises/panneau_a_vendre.mdl", "models/props_c17/signpole001.mdl" },
	appareil = { "models/kaven/entreprises/appareil_photo.mdl", "models/maxofs2d/camera.mdl" },
	lampe = { "models/highrise/tall_lamp_01.mdl", "models/props_interiors/lamp_table02.mdl", "models/props_c17/lamp001a.mdl" },
	desordre = { "models/props_junk/cardboard_box002a.mdl", "models/props_junk/garbage_newspaper001a.mdl" },
	sacoche = { "models/kaven/entreprises/sacoche_loyers.mdl", "models/props_c17/briefcase001a.mdl" },
	coffre = { "models/props_wasteland/controlroom_filecabinet002a.mdl", "models/props_lab/filecabinet02.mdl" },
	carton = { "models/props_junk/cardboard_box001a.mdl" },

	indices = {
		ecran = { "models/props_junk/cardboard_box001a.mdl" }, valises = { "models/kaven/entreprises/valise.mdl", "models/props_c17/briefcase001a.mdl" },
		lettre = { "models/props_lab/clipboard.mdl" }, medicaments = { "models/healthvial.mdl", "models/props_lab/jar01a.mdl" },
		factures = { "models/props_junk/garbage_newspaper001a.mdl" }, paie = { "models/props_lab/clipboard.mdl" },
		courses = { "models/props_junk/garbage_bag001a.mdl" }, champagne = { "models/props_junk/garbage_glassbottle003a.mdl" },
	},



	pnj = {
		m = { "models/player/suits/group3/male_06_shirt_tie.mdl", "models/player/suits/group2/male_02_open_tie.mdl",
			"models/player/suits/group2/male_08_open.mdl", "models/player/suits/group1/male_07_open_tie.mdl",

			"models/player/group01/male_02.mdl", "models/player/group01/male_04.mdl",
			"models/player/group01/male_07.mdl", "models/player/group01/male_09.mdl", "models/player/group01/male_08.mdl" },
		f = { "models/player/mossman.mdl", "models/player/group01/female_01.mdl", "models/player/group01/female_02.mdl",
			"models/player/group01/female_04.mdl", "models/player/group01/female_06.mdl", "models/player/group01/female_03.mdl" },
	},


	meubles = {
		{ id = "chic_canape", style = "chic", type = "canape", nom = "Canapé Chesterfield", rayon = 42, mur = true,
			modele = { "models/props_vtmb/sofa.mdl", "models/props_interiors/sofa02.mdl", "models/props_c17/furniturecouch001a.mdl" } },
		{ id = "chic_fauteuil", style = "chic", type = "fauteuil", nom = "Fauteuil club", rayon = 22,
			modele = { "models/props_vtmb/armchair.mdl", "models/props_interiors/sofa_chair02.mdl", "models/props_interiors/furniture_chair01a.mdl" } },
		{ id = "chic_table", style = "chic", type = "table_basse", nom = "Table basse en verre", rayon = 26,
			modele = { "models/props/slow/glass_table_low/slow_glass_table_low.mdl", "models/props_interiors/side_table_square.mdl" } },
		{ id = "chic_lampe", style = "chic", type = "lampe", nom = "Lampadaire trompette", rayon = 12, mur = true,
			modele = { "models/env/lighting/lamp_trumpet/lamp_trumpet_tall.mdl", "models/highrise/tall_lamp_01.mdl", "models/props_interiors/furniture_lamp01a.mdl" } },
		{ id = "chic_biblio", style = "chic", type = "rangement", nom = "Bibliothèque en noyer", rayon = 26, mur = true,
			modele = { "models/kaven/entreprises/bibliotheque_5.mdl", "models/props/cs_office/bookshelf1.mdl", "models/props_interiors/furniture_shelf01a.mdl" } },
		{ id = "chic_bureau", style = "chic", type = "bureau", nom = "Bureau de direction", rayon = 34, mur = true,
			modele = { "models/props_interiors/desk_executive.mdl", "models/kaven/entreprises/bureau_4.mdl", "models/props_combine/breendesk.mdl" } },
		{ id = "chic_lit", style = "chic", type = "lit", nom = "Lit capitonné", rayon = 46, mur = true,
			modele = { "models/env/furniture/bed_andrea/bed_andrea_1st.mdl", "models/props_interiors/bed.mdl" } },
		{ id = "chic_fleurs", style = "chic", type = "plante", nom = "Bouquet dans un vase", rayon = 12,
			modele = { "models/nita/ph_resortmadness/vase_flowers.mdl", "models/props_lab/cactus.mdl" } },
		{ id = "mod_canape", style = "moderne", type = "canape", nom = "Canapé d'angle", rayon = 44, mur = true,
			modele = { "models/props_warehouse/office_furniture_couch.mdl", "models/props/cs_office/sofa.mdl", "models/props_interiors/furniture_couch01a.mdl" } },
		{ id = "mod_fauteuil", style = "moderne", type = "fauteuil", nom = "Fauteuil design", rayon = 22,
			modele = { "models/highrise/lobby_chair_01.mdl", "models/props_interiors/chairlobby01.mdl", "models/props_interiors/furniture_chair01a.mdl" } },
		{ id = "mod_table", style = "moderne", type = "table_basse", nom = "Table basse laquée", rayon = 26,
			modele = { "models/props_warehouse/office_furniture_coffee_table.mdl", "models/nita/ph_resortmadness/coffeetable.mdl", "models/props_c17/furnituretable002a.mdl" } },


		{ id = "mod_lampe", style = "moderne", type = "lampe", nom = "Lampadaire design", rayon = 12, mur = true,
			modele = { "models/highrise/tall_lamp_01.mdl", "models/env/lighting/jelly_lamp/jellylamp.mdl" } },
		{ id = "mod_plante", style = "moderne", type = "plante", nom = "Plante haute", rayon = 14, mur = true,
			modele = { "models/mark2580/gtav/mp_apa_06/lobby/apa_mp_h_acc_plant_tall_01_high.mdl", "models/highrise/potted_plant_05.mdl", "models/props_lab/cactus.mdl" } },
		{ id = "mod_tapis", style = "moderne", type = "tapis", nom = "Tapis graphique", rayon = 40, sol = true,
			modele = { "models/mark2580/gtav/mp_apa_hi_garage/carpet02.mdl" } },
		{ id = "mod_bureau", style = "moderne", type = "bureau", nom = "Bureau d'angle", rayon = 34, mur = true,
			modele = { "models/props_warehouse/office_furniture_desk_corner.mdl", "models/kaven/entreprises/bureau_2.mdl", "models/props_interiors/furniture_desk01a.mdl" } },
		{ id = "mod_lit", style = "moderne", type = "lit", nom = "Lit double", rayon = 46, mur = true,
			modele = { "models/env/furniture/bed_secondclass/beddouble_group.mdl", "models/props_interiors/bed.mdl" } },
		{ id = "fam_canape", style = "familial", type = "canape", nom = "Canapé en bois", rayon = 42, mur = true,
			modele = { "models/env/furniture/decosofa_wood/decosofa_wood_dou.mdl", "models/props_interiors/sofa01.mdl", "models/props_c17/furniturecouch002a.mdl" } },
		{ id = "fam_pouf", style = "familial", type = "fauteuil", nom = "Pouf moelleux", rayon = 18,
			modele = { "models/props_interiors/ottoman01.mdl", "models/props_interiors/furniture_chair01a.mdl" } },
		{ id = "fam_table", style = "familial", type = "table", nom = "Table de repas", rayon = 38,
			modele = { "models/props_interiors/dinning_table_oval.mdl", "models/props_interiors/dining_table_round.mdl", "models/props_c17/furnituretable001a.mdl" } },
		{ id = "fam_commode", style = "familial", type = "rangement", nom = "Commode", rayon = 22, mur = true,
			modele = { "models/props_downtown/side_table.mdl", "models/props_c17/furnituredrawer001a.mdl" } },
		{ id = "fam_lampe", style = "familial", type = "lampe", nom = "Lampadaire à abat-jour", rayon = 10, mur = true,
			modele = { "models/props_interiors/furniture_lamp01a.mdl", "models/props_interiors/lamp_table02.mdl" } },
		{ id = "fam_fougere", style = "familial", type = "plante", nom = "Fougère", rayon = 14, mur = true,
			modele = { "models/env/decor/plant_decofern/plant_decofern.mdl", "models/props_plants/plantairport01.mdl", "models/props_lab/cactus.mdl" } },
		{ id = "fam_bureau", style = "familial", type = "bureau", nom = "Bureau d'écolier", rayon = 30, mur = true,

			modele = { "models/kaven/entreprises/bureau_1.mdl", "models/props_interiors/furniture_desk01a.mdl" } },
		{ id = "fam_lit", style = "familial", type = "lit", nom = "Lit familial", rayon = 46, mur = true,
			modele = { "models/props_interiors/bed.mdl", "models/props_interiors/bed_motel.mdl" } },

		{ id = "ext_chaise", style = "exterieur", type = "chaise", nom = "Chaise de jardin", rayon = 18,
			modele = { "models/props/de_tides/patio_chair2.mdl", "models/props_interiors/patio_chair2_white.mdl" } },
		{ id = "ext_table", style = "exterieur", type = "table", nom = "Table de jardin", rayon = 28,
			modele = { "models/props/de_tides/patio_table2.mdl", "models/props_interiors/table_picnic.mdl" } },
		{ id = "ext_jardiniere", style = "exterieur", type = "plante", nom = "Jardinière", rayon = 18, mur = true,
			modele = { "models/props/de_tides/planter.mdl", "models/props_lab/cactus.mdl" } },
		{ id = "ext_banc", style = "exterieur", type = "banc", nom = "Banc en teck", rayon = 30, mur = true,
			modele = { "models/models/props_resort/bench01a.mdl", "models/props_urban/bench001.mdl" } },
	},

	sons = {
		coeur = "garrysmod/balloon_pop_cute.wav", moue = "buttons/button16.wav", toc = "physics/wood/wood_crate_impact_hard2.wav",
		declic = "npc/scanner/scanner_photo1.wav", mise_au_point = "buttons/blip1.wav", lampe = "buttons/lightswitch2.wav",
		ranger = "physics/cardboard/cardboard_box_impact_soft2.wav", poser = "physics/wood/wood_furniture_impact_soft1.wav",
		reprendre = "physics/wood/wood_box_impact_soft2.wav", tourner = "buttons/button15.wav", cles = "ambient/levels/labs/coinslot1.wav",
		liasse = "ambient/levels/labs/coinslot1.wav", porte = "doors/door_latch3.wav", signature = "garrysmod/content_downloaded.wav",
		wow = "garrysmod/save_load4.wav", alarme = "ambient/alarms/klaxon1.wav",
	},
}
IM.Modeles = C.Modeles.immo
IM.MeubleParId = {}
for i, m in ipairs(IM.Modeles.meubles) do m.n = i IM.MeubleParId[m.id] = m end







IM.Bornes = {
	["models/kaven/entreprises/panneau_a_vendre.mdl"] = { -1.8, -17.3, -0.3, 1.9, 17.3, 63.2 },
	["models/props_c17/signpole001.mdl"] = { -1.4, -1.4, -0.3, 1.4, 1.4, 110.0 },
	["models/kaven/entreprises/appareil_photo.mdl"] = { -2.8, -2.8, -0.2, 2.8, 2.9, 4.2 },
	["models/maxofs2d/camera.mdl"] = { -5.0, -5.1, -0.2, 3.3, 4.7, 6.4 },
	["models/highrise/tall_lamp_01.mdl"] = { -7.6, -7.8, -51.5, 7.8, 8.2, 51.2 },
	["models/props_interiors/lamp_table02.mdl"] = { -7.9, -7.9, -0.3, 7.9, 7.9, 29.3 },
	["models/props_c17/lamp001a.mdl"] = { -4.2, -4.5, -11.2, 4.2, 4.5, 11.0 },
	["models/kaven/entreprises/sacoche_loyers.mdl"] = { -2.7, -8.2, -0.3, 3.2, 8.2, 12.3 },
	["models/props_c17/briefcase001a.mdl"] = { -9.8, -4.3, -8.9, 9.8, 4.3, 8.6 },
	["models/props_wasteland/controlroom_filecabinet002a.mdl"] = { -15.7, -11.7, -35.1, 14.6, 11.6, 35.2 },
	["models/props_lab/filecabinet02.mdl"] = { -16.9, -11.0, -15.2, 16.3, 11.0, 15.2 },
	["models/props_junk/cardboard_box001a.mdl"] = { -16.4, -19.6, -12.3, 16.4, 19.6, 12.3 },
	["models/props_junk/cardboard_box002a.mdl"] = { -16.4, -19.6, -12.3, 16.4, 19.6, 12.3 },
	["models/props_junk/garbage_newspaper001a.mdl"] = { -12.3, -12.0, -2.1, 12.2, 12.0, 2.0 },
	["models/healthvial.mdl"] = { -2.3, -2.6, -0.3, 2.6, 2.2, 10.6 },
	["models/props_lab/jar01a.mdl"] = { -4.8, -5.4, -7.7, 4.7, 5.4, 8.1 },
	["models/kaven/entreprises/valise.mdl"] = { -4.2, -7.9, -0.3, 4.2, 7.9, 27.8 },
	["models/props_lab/clipboard.mdl"] = { -6.9, -4.1, -0.3, 6.0, 4.1, 1.2 },
	["models/props_junk/garbage_glassbottle003a.mdl"] = { -2.3, -2.3, -8.4, 2.3, 2.3, 8.4 },
	["models/props_junk/garbage_bag001a.mdl"] = { -8.9, -6.9, -5.5, 9.4, 7.2, 5.6 },
	["models/props_vtmb/sofa.mdl"] = { -68.9, -28.2, -0.3, 68.9, 28.2, 46.9 },
	["models/props_interiors/sofa02.mdl"] = { -20.7, -54.4, -0.3, 21.7, 54.4, 39.0 },
	["models/props_c17/furniturecouch001a.mdl"] = { -22.6, -38.6, -16.9, 22.7, 38.8, 16.1 },
	["models/props_vtmb/armchair.mdl"] = { -32.1, -28.2, -0.1, 32.1, 14.9, 45.3 },
	["models/props_interiors/sofa_chair02.mdl"] = { -22.3, -21.6, -0.3, 24.6, 21.6, 40.3 },
	["models/props_interiors/furniture_chair01a.mdl"] = { -10.4, -10.4, -21.2, 10.4, 10.3, 21.3 },
	["models/props/slow/glass_table_low/slow_glass_table_low.mdl"] = { -23.8, -46.9, -0.3, 24.8, 46.7, 32.4 },
	["models/props_interiors/side_table_square.mdl"] = { -12.3, -12.3, -0.3, 12.3, 12.3, 30.2 },
	["models/env/lighting/lamp_trumpet/lamp_trumpet_tall.mdl"] = { -14.0, -14.0, -12.1, 14.0, 14.0, 67.3 },
	["models/props_interiors/furniture_lamp01a.mdl"] = { -9.5, -9.5, -33.6, 9.5, 9.5, 33.8 },
	["models/kaven/entreprises/bibliotheque_5.mdl"] = { -8.0, -31.5, -0.3, 8.0, 31.5, 82.9 },
	["models/props/cs_office/bookshelf1.mdl"] = { -6.9, -26.6, -0.3, 6.9, 26.6, 84.5 },
	["models/props_interiors/furniture_shelf01a.mdl"] = { -9.6, -24.5, -43.6, 9.4, 24.5, 43.7 },
	["models/props_interiors/desk_executive.mdl"] = { -27.2, -46.8, -0.3, 27.4, 46.8, 38.6 },
	["models/kaven/entreprises/bureau_4.mdl"] = { -22.2, -43.9, -0.3, 22.2, 43.9, 30.6 },
	["models/props_combine/breendesk.mdl"] = { -24.6, -46.3, -0.3, 23.0, 46.4, 31.3 },
	["models/env/furniture/bed_andrea/bed_andrea_1st.mdl"] = { -60.2, -0.3, -0.3, 60.2, 100.3, 44.0 },
	["models/props_interiors/bed.mdl"] = { -34.8, -50.5, -1.5, 35.8, 50.4, 48.1 },
	["models/nita/ph_resortmadness/vase_flowers.mdl"] = { -21.4, -20.0, -0.3, 7.4, 19.2, 40.3 },
	["models/props_lab/cactus.mdl"] = { -5.1, -5.1, -5.2, 5.0, 4.9, 7.2 },
	["models/props_warehouse/office_furniture_couch.mdl"] = { -30.3, -65.1, -20.7, 30.4, 65.3, 21.2 },
	["models/props/cs_office/sofa.mdl"] = { -22.4, -52.6, -0.3, 22.8, 52.6, 45.1 },
	["models/props_interiors/furniture_couch01a.mdl"] = { -21.4, -39.0, -21.6, 18.5, 39.0, 21.6 },
	["models/highrise/lobby_chair_01.mdl"] = { -20.1, -28.7, -24.4, 19.9, 28.7, 24.1 },
	["models/props_interiors/chairlobby01.mdl"] = { -17.5, -19.9, -0.2, 17.6, 17.1, 45.3 },
	["models/props_warehouse/office_furniture_coffee_table.mdl"] = { -17.2, -46.8, -10.5, 17.3, 46.7, 9.5 },
	["models/nita/ph_resortmadness/coffeetable.mdl"] = { -16.4, -31.0, -0.3, 16.4, 31.0, 19.4 },
	["models/props_c17/furnituretable002a.mdl"] = { -20.0, -34.2, -18.4, 20.1, 34.0, 18.9 },
	["models/env/lighting/jelly_lamp/jellylamp.mdl"] = { -17.8, -17.8, -6.3, 17.8, 17.8, 8.3 },
	["models/mark2580/gtav/mp_apa_06/lobby/apa_mp_h_acc_plant_tall_01_high.mdl"] = { -22.0, -21.0, -0.2, 21.2, 20.0, 120.9 },
	["models/highrise/potted_plant_05.mdl"] = { -41.8, -39.4, -0.8, 41.8, 37.0, 71.7 },
	["models/mark2580/gtav/mp_apa_hi_garage/carpet02.mdl"] = { -36.3, -58.7, -0.3, 36.2, 58.8, 0.8 },
	["models/props_warehouse/office_furniture_desk_corner.mdl"] = { -32.5, -32.4, -14.8, 32.3, 32.3, 15.3 },
	["models/kaven/entreprises/bureau_2.mdl"] = { -32.8, -31.9, -0.3, 32.8, 31.9, 29.8 },
	["models/props_interiors/furniture_desk01a.mdl"] = { -20.1, -36.2, -21.1, 20.4, 36.2, 21.1 },
	["models/env/furniture/bed_secondclass/beddouble_group.mdl"] = { -110.2, -48.3, -0.3, 62.2, 48.3, 124.3 },
	["models/env/furniture/decosofa_wood/decosofa_wood_dou.mdl"] = { -20.7, -41.3, -0.3, 21.0, 41.3, 35.3 },
	["models/props_interiors/sofa01.mdl"] = { -20.7, -54.5, -0.0, 21.8, 54.5, 39.0 },
	["models/props_c17/furniturecouch002a.mdl"] = { -16.2, -28.7, -19.0, 16.2, 28.7, 18.8 },
	["models/props_interiors/ottoman01.mdl"] = { -14.7, -15.4, -0.3, 14.7, 15.5, 18.1 },
	["models/props_interiors/dinning_table_oval.mdl"] = { -23.5, -47.5, -0.2, 23.5, 47.5, 32.3 },
	["models/props_interiors/dining_table_round.mdl"] = { -32.9, -32.8, -2.0, 32.9, 32.8, 34.0 },
	["models/props_c17/furnituretable001a.mdl"] = { -24.2, -24.9, -18.2, 25.4, 24.2, 18.8 },
	["models/props_downtown/side_table.mdl"] = { 0.0, 0.0, -0.3, 22.3, 22.0, 26.3 },
	["models/props_c17/furnituredrawer001a.mdl"] = { -14.6, -23.8, -20.3, 14.8, 23.3, 20.1 },
	["models/env/decor/plant_decofern/plant_decofern.mdl"] = { -35.1, -38.1, -0.3, 37.1, 37.1, 80.4 },
	["models/props_plants/plantairport01.mdl"] = { -25.4, -29.8, -0.2, 29.7, 24.1, 90.0 },
	["models/kaven/entreprises/bureau_1.mdl"] = { -16.7, -32.8, -0.3, 16.7, 32.8, 29.8 },
	["models/props_interiors/bed_motel.mdl"] = { -34.9, -51.9, -0.4, 35.9, 49.8, 48.1 },
	["models/props/de_tides/patio_chair2.mdl"] = { -14.7, -19.2, -0.3, 14.9, 19.2, 46.5 },
	["models/props_interiors/patio_chair2_white.mdl"] = { -14.7, -19.2, -0.3, 14.9, 19.2, 46.4 },
	["models/props/de_tides/patio_table2.mdl"] = { -42.6, -49.4, -0.3, 42.6, 49.5, 116.5 },
	["models/props_interiors/table_picnic.mdl"] = { -27.3, -40.2, -0.2, 27.4, 40.4, 34.3 },
	["models/props/de_tides/planter.mdl"] = { -12.0, -37.8, -1.6, 11.8, 37.5, 32.3 },
	["models/models/props_resort/bench01a.mdl"] = { -16.4, -74.6, -0.2, 16.1, 70.4, 24.3 },
	["models/props_urban/bench001.mdl"] = { -38.3, -16.3, -0.3, 38.3, 15.3, 46.1 },
}




IM.Faces = {
	["models/props_vtmb/sofa.mdl"] = 90, ["models/props_vtmb/armchair.mdl"] = 90,
	["models/props_warehouse/office_furniture_couch.mdl"] = 180, ["models/highrise/lobby_chair_01.mdl"] = 180,
	["models/env/furniture/bed_andrea/bed_andrea_1st.mdl"] = 90, ["models/props_interiors/bed.mdl"] = -90,
}


function IM.Lever(modele)
	local b = IM.Bornes[modele or ""]
	return b and -b[3] or 0
end





IM.EmpriseCache = IM.EmpriseCache or {}
function IM.Emprise(meuble)
	local mdl = E.Modele and E.Modele(meuble.modele) or meuble.modele[1]
	local c = IM.EmpriseCache[mdl]
	if c then return c end
	local b = IM.Bornes[mdl]
	local face = IM.Faces[mdl] or 0
	if b then
		local f = math.rad(face)
		local ca, sa = math.abs(math.cos(f)), math.abs(math.sin(f))
		local ex, ey = (b[4] - b[1]) / 2, (b[5] - b[2]) / 2
		c = { face = face, cx = (b[1] + b[4]) / 2, cy = (b[2] + b[5]) / 2, prof = ca * ex + sa * ey, larg = sa * ex + ca * ey,
			lever = -b[3], haut = b[6] - b[3] }
	else
		local r = meuble.rayon or 20
		c = { face = 0, cx = 0, cy = 0, prof = r, larg = r, lever = 0, haut = 40 }
	end
	IM.EmpriseCache[mdl] = c
	return c
end


function IM.OrigineMeuble(em, c, front)
	local lacet = front - em.face
	local a = math.rad(lacet)
	local ca, sa = math.cos(a), math.sin(a)
	return Vector(c.x - (ca * em.cx - sa * em.cy), c.y - (sa * em.cx + ca * em.cy), c.z + em.lever), lacet
end


function IM.CentreMeuble(em, o, lacet)
	local a = math.rad(lacet)
	local ca, sa = math.cos(a), math.sin(a)
	return Vector(o.x + (ca * em.cx - sa * em.cy), o.y + (sa * em.cx + ca * em.cy), o.z - em.lever), lacet + em.face
end













C.Immo = {

	recents = 5, proches = 4,
	visite = {
		duree_ref = 2.5, pieces = { 3, 5, 6 },
		conquis = 80,
		seul_s = 60,
		tenir_signature = 1.0,
	},
	photo = {
		duree_ref = 2.25, chrono = 360, pieces = { 3, 5 },
		cadence = 0.9,
		fov = 70, fov_grand_angle = 98,
		grand_angle_palier = 3, flash_palier = 2,
		bonus_max = 0.20,
		nuit_part = 0.4,
		lampe_sous = 0.6,
		facade_rayon = 70,
	},
	loyers = {
		duree_ref = 2.5, locataires = { 3, 4 },



		quartier = 2400,
		voisin_approche = 380,
		patience = { 28, 20 },
		perdue_s = 60,
		prime = 0.40,
	},
	staging = {
		duree_ref = 2.25, chrono = 480,
		par_piece = 3,
		max_piece = 7, cartons = 9,
		passage = 30,
		portee = 260,
	},
	braquage = { ouverture_s = 12, distance = 110, zone_floue = 600, rappel_s = 30 },



	rdv = { duree_ref = 1.5, propositions = 3 },
}














C.Immo.agence = {
	porte = "agence_immo_porte",
	interieur = nil,
	public = {
		nom = "l'agence, au pied de la résidence HLM",
		pos = Vector(-2220, 5364, 8), lacet = 180,
		coffre = { pos = Vector(-2220, 5424, 8), lacet = 180 },
		clients = { pos = Vector(-2276, 5340, 8), lacet = 0 },
	},
}


IM.CARTON = { pas = 46, rang = 40, demi = 12.3, ecart = 44 }















IM.Correctifs = IM.Correctifs or {}
local function V(x, y, z) return Vector(x, y, z) end

IM.Correctifs[1] = { pieces = { [1] = { V(-6496, 1232, 8), V(-6732, 852, 4), V(-6252, 1620, 104) }, [3] = { V(-6128, 968, 8), V(-6228, 844, 4), V(-6020, 1100, 104) } }, facade = V(-5880, 744, 0), entree = V(-6221, 933, 8), tournee = false }
IM.Correctifs[2] = { pieces = { [2] = { V(-5392, 984, 8), V(-5628, 852, 4), V(-5148, 1116, 104) }, [3] = { V(-5760, 968, 8), V(-5860, 844, 4), V(-5660, 1100, 104) } }, facade = V(-5333, 1857, 0), seuil = { V(-5299, 1652.5, 62), V(0, 1, 0), V(-5299, 1682.5, 0) } }
IM.Correctifs[3] = { pieces = { [1] = { V(-1664, 4816, 80), V(-2076, 4596, 76), V(-1252, 5036, 176) }, [2] = { V(-1408, 4568, 80), V(-1564, 4412, 76), V(-1252, 4724, 176) }, [3] = { V(-1632, 4496, 80), V(-1692, 4412, 76), V(-1580, 4588, 176), "Salle de bain" }, [4] = { V(-1896, 4568, 80), V(-2076, 4412, 76), V(-1708, 4724, 176), "Chambre 2" } }, facade = V(-2140, 5200, 16), seuil = { V(-1798, 5042, 132.4), V(0, 1, 0), V(-1798, 5072, 80.4) } }
IM.Correctifs[4] = { pieces = { [1] = { V(-1664, 5528, 80), V(-2076, 5308, 76), V(-1252, 5748, 176) }, [2] = { V(-1408, 5776, 80), V(-1564, 5620, 76), V(-1252, 5932, 176) }, [3] = { V(-1632, 5848, 80), V(-1692, 5756, 76), V(-1580, 5932, 176), "Salle de bain" }, [4] = { V(-1888, 5776, 80), V(-2076, 5620, 76), V(-1708, 5932, 176), "Chambre 2" } }, facade = V(-2140, 5144, 16), seuil = { V(-1798, 5302, 132.4), V(-0, -1, 0), V(-1798, 5272, 80.4) } }
IM.Correctifs[5] = { pieces = { [1] = { V(-1664, 4816, 216), V(-2076, 4596, 212), V(-1252, 5036, 312) }, [2] = { V(-2136, 4880, 216), V(-2196, 4732, 212), V(-2084, 5036, 312) }, [3] = { V(-1408, 4568, 216), V(-1564, 4412, 212), V(-1252, 4724, 312) }, [4] = { V(-1632, 4496, 216), V(-1692, 4412, 212), V(-1580, 4588, 312), "Salle de bain" }, [5] = { V(-1896, 4568, 216), V(-2076, 4412, 212), V(-1708, 4724, 312), "Chambre 2" } }, facade = V(-2204, 5200, 8), seuil = { V(-1798, 5042, 268.4), V(0, 1, 0), V(-1798, 5072, 216.4) } }
IM.Correctifs[6] = { pieces = { [1] = { V(-1664, 5528, 216), V(-2076, 5308, 212), V(-1252, 5748, 312) }, [2] = { V(-2144, 5464, 216), V(-2196, 5308, 212), V(-2084, 5612, 312) }, [3] = { V(-1408, 5776, 216), V(-1564, 5620, 212), V(-1252, 5932, 312) }, [4] = { V(-1632, 5848, 216), V(-1692, 5756, 212), V(-1580, 5932, 312), "Salle de bain" }, [5] = { V(-1888, 5776, 216), V(-2076, 5620, 212), V(-1708, 5932, 312), "Chambre 2" } }, facade = V(-2204, 5144, 8), seuil = { V(-1798, 5302, 268.4), V(-0, -1, 0), V(-1798, 5272, 216.4) } }
IM.Correctifs[7] = { pieces = { [1] = { V(-1664, 4816, 352), V(-2076, 4596, 348), V(-1252, 5036, 448) }, [2] = { V(-2136, 4880, 352), V(-2196, 4732, 348), V(-2084, 5036, 448) }, [3] = { V(-1408, 4568, 352), V(-1564, 4412, 348), V(-1252, 4724, 448) }, [4] = { V(-1632, 4496, 352), V(-1692, 4412, 348), V(-1580, 4588, 448), "Salle de bain" }, [5] = { V(-1896, 4568, 352), V(-2076, 4412, 348), V(-1708, 4724, 448), "Chambre 2" } }, facade = V(-2204, 5200, 8), seuil = { V(-1798, 5042, 404.4), V(0, 1, 0), V(-1798, 5072, 352.4) } }
IM.Correctifs[8] = { pieces = { [1] = { V(-1664, 5528, 352), V(-2076, 5308, 348), V(-1252, 5748, 448) }, [2] = { V(-2144, 5464, 352), V(-2196, 5308, 348), V(-2084, 5612, 448) }, [3] = { V(-1408, 5776, 352), V(-1564, 5620, 348), V(-1252, 5932, 448) }, [4] = { V(-1632, 5848, 352), V(-1692, 5756, 348), V(-1580, 5932, 448), "Salle de bain" }, [5] = { V(-1888, 5776, 352), V(-2076, 5620, 348), V(-1708, 5932, 448), "Chambre 2" } }, facade = V(-2204, 5144, 8), seuil = { V(-1798, 5302, 404.4), V(-0, -1, 0), V(-1798, 5272, 352.4) } }
IM.Correctifs[40] = { pieces = { [1] = { V(7232, 5864, 31), V(7076, 5700, 27), V(7380, 6020, 127) }, [2] = { V(7080, 5576, 31), V(6892, 5268, 27), V(7260, 5884, 127) }, [3] = { V(7264, 5384, 31), V(7148, 5268, 27), V(7380, 5500, 127) } }, facade = V(7128, 5072, 0), seuil = { V(7094, 5260, 83.4), V(-0, -1, 0), V(7094, 5230, 31.4) } }
IM.Correctifs[41] = { pieces = { [1] = { V(2688, 5304, 4), V(2532, 4964, 0), V(2836, 5652, 100) }, [2] = { V(3576, 5312, 27), V(3420, 5156, 23), V(3724, 5460, 123) }, [3] = { V(2992, 5312, 27), V(2844, 5156, 23), V(3148, 5460, 123) }, [4] = { V(3224, 5144, 27), V(2844, 4964, 23), V(3604, 5332, 123) } }, facade = V(2640, 4824, 0), entree = V(2844, 5086, 27), tournee = false }
IM.Correctifs[42] = { pieces = { [1] = { V(5608, 5280, 32), V(5500, 5084, 28), V(5724, 5468, 128) }, [2] = { V(5368, 5320, 32), V(5244, 5196, 28), V(5484, 5436, 128) }, [3] = { V(5376, 5096, 32), V(5268, 5004, 28), V(5484, 5196, 128) } }, facade = V(5472, 4760, 0), entree = V(5490, 5001, 32), tournee = false }
IM.Correctifs[46] = { pieces = { [1] = { V(-6456, 1328, 224), V(-6732, 1164, 220), V(-6180, 1500, 320) }, [2] = { V(-6608, 992, 224), V(-6756, 844, 220), V(-6460, 1132, 320) }, [3] = { V(-6104, 1408, 224), V(-6180, 1308, 220), V(-6036, 1500, 320) } }, facade = V(-6952, 1176, 0), entree = V(-6702, 1112, 224), tournee = false }
IM.Correctifs[47] = { pieces = { [1] = { V(-5448, 1400, 224), V(-5748, 1308, 220), V(-5148, 1500, 320) }, [2] = { V(-5424, 1232, 224), V(-5700, 1164, 220), V(-5148, 1308, 320) }, [3] = { V(-5280, 984, 224), V(-5420, 844, 220), V(-5132, 1132, 320) } }, facade = V(-4928, 1176, 0), entree = V(-5183, 1112, 224), tournee = false }
IM.Correctifs[48] = { pieces = { [1] = { V(11672, 2800, 8), V(11420, 2620, 4), V(11924, 2988, 104) }, [2] = { V(11048, 3120, -55), V(10932, 2892, -59), V(11172, 3348, 41) }, [3] = { V(11160, 3064, 72), V(10908, 2748, 68), V(11412, 3372, 168) }, [4] = { V(11256, 2744, 72), V(11108, 2620, 68), V(11412, 2868, 168) }, [5] = { V(11256, 2744, -55), V(11108, 2620, -59), V(11412, 2868, 41) }, [6] = { V(11280, 3256, -55), V(11172, 3156, -59), V(11388, 3348, 41) }, [7] = { V(11008, 2744, -55), V(10916, 2620, -59), V(11100, 2868, 41) } }, facade = V(10741, 2606, 0), tournee = false }
IM.Correctifs[49] = { pieces = { [2] = { V(3208, 7368, 168), V(2956, 7068, 164), V(3460, 7668, 264) }, [3] = { V(3208, 7320, 8), V(2956, 7068, 4), V(3460, 7572, 104) }, [5] = { V(3112, 7728, 32), V(2772, 7668, 28), V(3444, 7788, 128) }, [6] = { V(2416, 7416, 32), V(2268, 7284, 28), V(2556, 7548, 128) }, [7] = { V(2416, 7728, 32), V(2268, 7596, 28), V(2556, 7860, 128) } }, retirer = { 1, 4 }, tournee = false }
IM.Correctifs[50] = { pieces = { [1] = { V(5704, 7344, 168), V(5268, 6932, 164), V(6148, 7756, 264) }, [2] = { V(5648, 7184, 8), V(5268, 6932, 4), V(6028, 7436, 104) }, [3] = { V(6376, 7184, 32), V(6228, 6948, 28), V(6516, 7428, 128) }, [4] = { V(6104, 7864, 32), V(5916, 7716, 28), V(6324, 8052, 128) }, [5] = { V(6096, 7880, 168), V(5852, 7692, 164), V(6340, 8068, 264) }, [6] = { V(5712, 7880, 32), V(5556, 7716, 28), V(5868, 8052, 128) }, [7] = { V(6144, 7216, 32), V(6060, 6948, 28), V(6228, 7476, 128) } }, facade = V(6648, 8208, 0), tournee = false }
IM.Correctifs[51] = { pieces = { [1] = { V(11352, 808, 8), V(11220, 564, 4), V(11484, 1044, 104) }, [2] = { V(11448, 1184, 8), V(11204, 1068, 4), V(11692, 1300, 104) }, [4] = { V(11576, 736, 8), V(11484, 564, 4), V(11676, 900, 104) } }, retirer = { 3, 5, 6, 7 }, facade = V(11029, 1173, 0), seuil = { V(11196, 1089, 61.8), V(-1, -0, 0), V(11166, 1089, 0.2) } }
IM.Correctifs[52] = { pieces = { [3] = { V(-10856, -13128, 216), V(-10988, -13228, 212), V(-10724, -13020, 312) } }, facade = V(-11409, -13119, 99), entree = V(-10985, -13167, 216), tournee = false }
IM.Correctifs[77] = { pieces = { [1] = { V(9128, -6776, 328), V(8836, -6972, 324), V(9420, -6556, 424) }, [2] = { V(8912, -6896, 328), V(8836, -6972, 324), V(8988, -6820, 424) }, [3] = { V(8912, -6648, 328), V(8836, -6740, 324), V(8988, -6556, 424) }, [4] = { V(9056, -6648, 328), V(9004, -6740, 324), V(9100, -6556, 424) } }, facade = V(9615, -7047, 71), seuil = { V(9278, -6780, 382.1), V(1, 0, 0), V(9308, -6780, 328.1) } }
IM.Correctifs[78] = { pieces = { [1] = { V(9128, -6776, 536), V(8836, -6972, 532), V(9420, -6556, 632) }, [2] = { V(8912, -6896, 536), V(8836, -6972, 532), V(8988, -6820, 632) }, [3] = { V(8912, -6648, 536), V(8836, -6740, 532), V(8988, -6556, 632) }, [4] = { V(9056, -6648, 536), V(9004, -6740, 532), V(9100, -6556, 632) } }, facade = V(9615, -7047, 71), seuil = { V(9278, -6780, 590.1), V(1, 0, 0), V(9308, -6780, 536.1) } }
IM.Correctifs[79] = { pieces = { [1] = { V(9128, -6776, 728), V(8836, -6972, 724), V(9420, -6556, 824) }, [2] = { V(8912, -6896, 728), V(8836, -6972, 724), V(8988, -6820, 824) }, [3] = { V(8912, -6648, 728), V(8836, -6740, 724), V(8988, -6556, 824) }, [4] = { V(9056, -6648, 728), V(9004, -6740, 724), V(9100, -6556, 824) } }, facade = V(9615, -7047, 71), seuil = { V(9278, -6780, 782.1), V(1, 0, 0), V(9308, -6780, 728.1) } }
IM.Correctifs[80] = { pieces = { [1] = { V(9128, -6776, 912), V(8836, -6972, 908), V(9420, -6556, 1008) }, [2] = { V(8912, -6896, 912), V(8836, -6972, 908), V(8988, -6820, 1008) }, [3] = { V(8912, -6648, 912), V(8836, -6740, 908), V(8988, -6556, 1008) }, [4] = { V(9056, -6648, 912), V(9004, -6740, 908), V(9100, -6556, 1008) } }, facade = V(9615, -7047, 71), seuil = { V(9278, -6780, 966.1), V(1, 0, 0), V(9308, -6780, 912.1) } }
IM.Correctifs[84] = { pieces = { [1] = { V(11368, -6784, 340), V(11020, -7028, 336), V(11708, -6540, 436) }, [2] = { V(11160, -7024, 340), V(11026, -7052, 336), V(11286, -6912, 436) }, [3] = { V(11328, -7024, 340), V(11308, -7052, 336), V(11532, -6912, 436) }, [4] = { V(11128, -6888, 340), V(11012, -6988, 336), V(11252, -6796, 436) }, [5] = { V(11280, -6624, 340), V(11188, -6708, 336), V(11364, -6540, 436) }, [6] = { V(11448, -6624, 340), V(11372, -6708, 336), V(11516, -6540, 436) } }, facade = V(11903, -6472, 72), seuil = { V(11516, -6762, 393.7), V(1, 0, 0), V(11546, -6762, 340.2) } }
IM.Correctifs[85] = { pieces = { [1] = { V(11368, -6784, 516), V(11020, -7028, 512), V(11708, -6540, 612) }, [2] = { V(11160, -7024, 516), V(11026, -7052, 512), V(11286, -6912, 612) }, [3] = { V(11328, -7024, 516), V(11308, -7052, 512), V(11532, -6912, 612) }, [4] = { V(11128, -6888, 516), V(11012, -6988, 512), V(11252, -6796, 612) }, [5] = { V(11280, -6624, 516), V(11188, -6708, 512), V(11364, -6540, 612) }, [6] = { V(11448, -6624, 516), V(11372, -6708, 512), V(11516, -6540, 612) } }, facade = V(11903, -6472, 72), seuil = { V(11516, -6762, 569.7), V(1, 0, 0), V(11546, -6762, 516.2) } }
IM.Correctifs[86] = { pieces = { [1] = { V(11368, -6784, 692), V(11020, -7028, 688), V(11708, -6540, 788) }, [2] = { V(11160, -7024, 692), V(11026, -7052, 688), V(11286, -6912, 788) }, [3] = { V(11328, -7024, 692), V(11308, -7052, 688), V(11532, -6912, 788) }, [4] = { V(11128, -6888, 692), V(11012, -6988, 688), V(11252, -6796, 788) }, [5] = { V(11280, -6624, 692), V(11188, -6708, 688), V(11364, -6540, 788) }, [6] = { V(11448, -6624, 692), V(11372, -6708, 688), V(11516, -6540, 788) } }, facade = V(11903, -6472, 72), seuil = { V(11516, -6762, 745.7), V(1, 0, 0), V(11546, -6762, 692.2) } }
IM.Correctifs[87] = { pieces = { [1] = { V(11480, -6720, 868), V(11260, -6900, 864), V(11708, -6540, 964) }, [2] = { V(11272, -6936, 868), V(11143, -7004, 864), V(11403, -6816, 964) }, [3] = { V(11392, -6936, 868), V(11263, -7004, 864), V(11523, -6816, 964) }, [4] = { V(11280, -6624, 868), V(11188, -6708, 864), V(11364, -6540, 964) }, [5] = { V(11136, -6808, 868), V(11020, -6900, 864), V(11252, -6716, 964) }, [6] = { V(11096, -6624, 868), V(11020, -6708, 864), V(11180, -6540, 964) } }, facade = V(11903, -6448, 72), seuil = { V(11516, -6762, 921.7), V(1, 0, 0), V(11546, -6762, 868.2) } }
IM.Correctifs[92] = { pieces = { [1] = { V(13152, -6880, 252), V(13020, -6988, 248), V(13284, -6724, 348) }, [2] = { V(13072, -6784, 252), V(13020, -6844, 248), V(13132, -6724, 348) }, [3] = { V(13176, -6768, 252), V(13140, -6844, 248), V(13204, -6724, 348) } }, facade = V(13456, -6548, 72), seuil = { V(13290, -6754.2, 306), V(1, 0, 0), V(13320, -6754.2, 252) } }
IM.Correctifs[96] = { pieces = { [2] = { V(10272, -5672, 608), V(10180, -5796, 604), V(10356, -5556, 704) }, [3] = { V(10640, -5728, 608), V(10548, -5796, 604), V(10724, -5660, 704) }, [4] = { V(10640, -5608, 608), V(10548, -5652, 604), V(10724, -5556, 704) } }, retirer = { 1 }, facade = V(10450, -6156, 219), seuil = { V(10450, -5914.9, 463), V(-0, -1, 0), V(10450, -5944.9, 408) } }
IM.Correctifs[97] = { pieces = { [1] = { V(9504, -6128, 241), V(8804, -6332, 237), V(10212, -5932, 337) }, [2] = { V(9344, -6064, 416), V(9260, -6180, 412), V(9436, -5948, 512) }, [3] = { V(9664, -6112, 416), V(9572, -6180, 412), V(9748, -6052, 512) }, [4] = { V(9656, -5992, 416), V(9572, -6044, 412), V(9748, -5948, 512) } }, facade = V(10307, -6173, 232), tournee = false }
IM.Correctifs[98] = { pieces = { [1] = { V(11456, -6128, 246), V(10684, -6332, 242), V(12228, -5932, 342) }, [2] = { V(11424, -6064, 416), V(11340, -6180, 412), V(11516, -5948, 512) }, [3] = { V(11744, -6112, 416), V(11652, -6180, 412), V(11828, -6052, 512) }, [4] = { V(11736, -5992, 416), V(11652, -6044, 412), V(11828, -5948, 512) } }, facade = V(10593, -6192, 232), tournee = false }
IM.Correctifs[99] = { pieces = { [1] = { V(7480, -6128, 224), V(6924, -6332, 220), V(8036, -5932, 320) }, [2] = { V(7368, -5712, 592), V(7252, -5780, 588), V(7476, -5644, 688) }, [3] = { V(7360, -5592, 592), V(7252, -5636, 588), V(7476, -5548, 688) } }, facade = V(8231, -6378, 62), seuil = { V(7664, -6128, 287), V(-0, -1, 0), V(7664, -6158, 217.5) } }
IM.Correctifs[100] = { pieces = { [1] = { V(13488, -6128, 224), V(12996, -6332, 220), V(13980, -5932, 320) }, [2] = { V(13488, -5792, 416), V(12996, -5996, 412), V(13980, -5532, 512) }, [3] = { V(13768, -5592, 416), V(13684, -5644, 412), V(13860, -5548, 512) } }, facade = V(12809, -6341, 59), seuil = { V(13128, -6128, 287), V(-0, -1, 0), V(13128, -6158, 217.5) } }




















IM.BiensAjoutes = {
}


function IM.BienValide(b)
	if not istable(b) then return false, "pas une table" end
	local r = tonumber(b.rang)
	if not r or r < 1 or r > 255 or r ~= math.floor(r) then return false, "rang (1 à 255)" end
	if not isstring(b.nom) or b.nom == "" then return false, "nom" end
	if b.type ~= "appartement" and b.type ~= "maison" and b.type ~= "villa" then return false, "type" end
	for _, k in ipairs({ "entree", "mn", "mx" }) do if not isvector(b[k]) then return false, k end end
	if not istable(b.pieces) or #b.pieces < 2 then return false, "pieces (2 au moins)" end
	for i, pc in ipairs(b.pieces) do
		if not istable(pc) or not isstring(pc.nom) or not isvector(pc.pos) then return false, "pieces[" .. i .. "]" end
	end
	if b.seuil and not (isvector(b.seuil.frappe) and isvector(b.seuil.n) and isvector(b.seuil.pos)) then return false, "seuil" end
	return true
end


local function completer(b)
	if not istable(b.zones) or #b.zones == 0 then b.zones = { { b.mn, b.mx } } end
	for _, pc in ipairs(b.pieces) do
		pc.mn = pc.mn or Vector(pc.pos.x - 130, pc.pos.y - 130, pc.pos.z - 4)
		pc.mx = pc.mx or Vector(pc.pos.x + 130, pc.pos.y + 130, pc.pos.z + 104)
		pc.lum = tonumber(pc.lum) or 0.5
	end
end


function IM.Corriger(biens)
	if not istable(biens) or biens._corriges then return end
	biens._corriges = true

	local pris = {}
	for _, b in ipairs(biens) do pris[b.rang] = true end
	for _, b in ipairs(IM.BiensAjoutes or {}) do
		local ok, manque = IM.BienValide(b)
		if ok and pris[b.rang] then ok, manque = false, "rang " .. tostring(b.rang) .. " déjà pris" end
		if ok then
			pris[b.rang] = true
			biens[#biens + 1] = b
		else
			ErrorNoHalt("[Entreprises] immo, bien ajouté refusé (" .. tostring(istable(b) and b.nom or b) .. ") : " .. tostring(manque) .. "\n")
		end
	end
	for _, b in ipairs(biens) do completer(b) end
	for k = #biens, 1, -1 do
		local b = biens[k]
		local c = IM.Correctifs[b.rang]
		if c then
			for i, x in pairs(c.pieces or {}) do
				local pc = b.pieces[i]
				if pc then
					pc.pos, pc.mn, pc.mx = x[1], x[2], x[3]
					if x[4] then pc.nom = x[4] end
				end
			end
			if c.retirer then
				table.sort(c.retirer, function(a, z) return a > z end)
				for _, i in ipairs(c.retirer) do if b.pieces[i] then table.remove(b.pieces, i) end end
			end
			if c.facade then b.facade = c.facade end
			if c.entree then b.entree = c.entree end
			if c.tournee == false then b.tournee = false end


			if c.seuil then b.seuil = { frappe = c.seuil[1], n = c.seuil[2], pos = c.seuil[3] } end
			if c.exclu or #b.pieces < 3 then table.remove(biens, k) end
		end
	end
end
IM.Corriger(C.Biens)



function IM.Biens()
	local l = C.Biens
	if not istable(l) then return {} end
	if not l._corriges then IM.Corriger(l) end
	return l
end

local parRang

function IM.Bien(rang)
	local biens = IM.Biens()
	if not parRang or parRang._src ~= biens then
		parRang = { _src = biens }
		for _, b in ipairs(biens) do parRang[b.rang] = b end
	end
	return parRang[tonumber(rang) or -1]
end

local function dansBoite(p, mn, mx, m, mz)
	return p.x >= mn.x - m and p.x <= mx.x + m and p.y >= mn.y - m and p.y <= mx.y + m and p.z >= mn.z - mz and p.z <= mx.z + 60
end


function IM.DansBien(bien, p)
	if not (bien and p) then return false end
	if not dansBoite(p, bien.mn, bien.mx, 24, 24) then return false end
	for _, z in ipairs(bien.zones) do
		if dansBoite(p, z[1], z[2], 16, 24) then return true end
	end
	return false
end


function IM.Dedans(bien, p)
	return IM.DansBien(bien, p) or IM.PieceDe(bien, p) ~= nil
end





local TRP = { mask = MASK_PLAYERSOLID_BRUSHONLY or 81931 }
local function voitMilieu(p, pc)
	if not (util and util.TraceLine) then return true end
	TRP.start = Vector(p.x, p.y, p.z + 40)
	TRP.endpos = Vector(pc.pos.x, pc.pos.y, pc.pos.z + 40)
	local tr = util.TraceLine(TRP)
	return not tr.Hit or (tr.Fraction or 0) >= 0.98 or (tr.HitPos and tr.HitPos:DistToSqr(TRP.endpos) < 24 * 24)
end
function IM.PieceDe(bien, p)
	if not (bien and p) then return nil end
	local best, bd, n, vu, vd, etage = nil, nil, 0, nil, nil, false
	for i, pc in ipairs(bien.pieces) do
		if dansBoite(p, pc.mn, pc.mx, 4, 24) then
			n = n + 1
			if math.abs(p.z - pc.pos.z) <= 48 then etage = true end
			local dx, dy = p.x - pc.pos.x, p.y - pc.pos.y
			local d = dx * dx + dy * dy
			if not bd or d < bd then best, bd = i, d end
		end
	end
	if n <= 1 then return best end

	local proche, pd
	for i, pc in ipairs(bien.pieces) do
		if dansBoite(p, pc.mn, pc.mx, 4, 24) and (not etage or math.abs(p.z - pc.pos.z) <= 48) then
			local dx, dy = p.x - pc.pos.x, p.y - pc.pos.y
			local d = dx * dx + dy * dy
			if not pd or d < pd then proche, pd = i, d end
			if (not vd or d < vd) and voitMilieu(p, pc) then vu, vd = i, d end
		end
	end
	return vu or proche or best
end


function IM.CentreBien(bien)
	return Vector((bien.mn.x + bien.mx.x) / 2, (bien.mn.y + bien.mx.y) / 2, (bien.mn.z + bien.mx.z) / 2)
end


function IM.Court(bien)
	local n = bien and bien.nom or "bien"

	if bien and isstring(bien.court) then return bien.court, isstring(bien.article) and bien.article or "à " end
	local a, num = string.match(n, "^Palais (%a+), appartement (%w+)$")
	if a then return "Palais " .. a .. " " .. num, "au " end
	num = string.match(n, "^Résidence moderne, appartement (%d+)$")
	if num then return "Résidence moderne " .. num, "à la " end
	if string.find(n, "^Ponchettes") then return "Ponchettes", "aux " end
	if string.find(n, "^Appartement") then return n, "à l'" end
	if string.find(n, "^Maison") or string.find(n, "^Villa") then return n, "à la " end
	return n, "à "
end





function IM.Etage(bien)
	if not (bien and bien.type == "appartement" and bien.facade and bien.entree) then return 0 end
	local dz = bien.entree.z - bien.facade.z
	if dz < 100 then return 0 end
	return math.max(1, math.floor(dz / 190 + 0.5))
end


function IM.TexteEtage(bien)
	local n = IM.Etage(bien)
	if n <= 0 then return "" end
	return "au " .. (n == 1 and "1er" or (n .. "e")) .. " étage"
end



function IM.AvecEtage(texte, bien, max)
	local e = IM.TexteEtage(bien)
	if e == "" then return texte end
	local t = texte .. ", " .. e
	local L = E.Commandes and E.Commandes.Longueur
	if L and L(t) > (max or 40) then return texte end
	return t
end


local ARTICLES = { ["Séjour"] = "le séjour", ["Cuisine"] = "la cuisine", ["Chambre"] = "la chambre", ["Salle de bain"] = "la salle de bain",
	["Balcon"] = "le balcon", ["Bureau"] = "le bureau" }
function IM.LaPiece(nom)
	local base, num = string.match(nom or "", "^(.-)%s*(%d*)$")
	local a = ARTICLES[base] or ("la pièce « " .. tostring(nom) .. " »")
	if num ~= "" then a = a .. " " .. num end
	return a
end


function IM.TypePiece(nom)
	nom = string.lower(nom or "")
	if string.find(nom, "cuisine") then return "cuisine" end
	if string.find(nom, "chambre") then return "chambre" end
	if string.find(nom, "salle") then return "sdb" end
	if string.find(nom, "balcon") then return "balcon" end
	if string.find(nom, "bureau") then return "bureau" end
	return "sejour"
end


function IM.OrdrePieces(bien, n)
	local reste, ordre = {}, { 1 }
	for i = 2, #bien.pieces do reste[#reste + 1] = i end
	while #ordre < n and #reste > 0 do
		local der = bien.pieces[ordre[#ordre]].pos
		local bi, bd
		for k, i in ipairs(reste) do
			local p = bien.pieces[i].pos
			local dx, dy = der.x - p.x, der.y - p.y
			local d = math.sqrt(dx * dx + dy * dy) + math.abs(der.z - p.z) * 2
			if not bd or d < bd then bi, bd = k, d end
		end
		ordre[#ordre + 1] = table.remove(reste, bi)
	end
	return ordre
end


function IM.PrixBien(bien)
	if not bien then return 0 end
	local m2 = math.max(15, tonumber(bien.m2) or 50)
	local parM2 = bien.type == "villa" and 5200 or (bien.type == "maison" and 4300 or 3600)
	return math.floor(m2 * parM2 / 1000 + 0.5) * 1000
end







IM.SUIVI = { ecart = 58, vitesse = 150, rattrape = 300, pas = 14, attente = 950, reprise = 260, raccourci = 150, max = 160, recul = 34 }

local function d2(a, b) local x, y, z = a.x - b.x, a.y - b.y, a.z - b.z return x * x + y * y + z * z end
local function dist(a, b) return math.sqrt(d2(a, b)) end


function IM.NouveauSuiveur(pos)
	return { pos = Vector(pos.x, pos.y, pos.z), piste = {}, attend = false, lacet = 0, vitesse = 0 }
end


function IM.Reste(s, m)
	local p, prec, L = s.piste, s.pos, 0
	for i = 1, #p do L = L + dist(prec, p[i]) prec = p[i] end
	return L + dist(prec, m)
end



local PORTES_CL = { prop_door_rotating = true, func_door = true, func_door_rotating = true }
local function filtrePorte(e) return IsValid(e) and PORTES_CL[e:GetClass()] == true end
local TRD = { mask = MASK_SOLID or 33570827, ignoreworld = true, filter = filtrePorte }
function IM.PorteEntre(a, b)
	if not (util and util.TraceLine) then return false end
	local dx, dy = b.x - a.x, b.y - a.y
	local l = math.sqrt(dx * dx + dy * dy)
	if l < 0.5 then return false end
	TRD.start = Vector(a.x, a.y, a.z + 40)
	TRD.endpos = Vector(b.x + dx / l * 16, b.y + dy / l * 16, b.z + 40)
	local tr = util.TraceLine(TRD)
	return tr ~= nil and tr.Hit == true and IsValid(tr.Entity) and PORTES_CL[tr.Entity:GetClass()] == true
end



function IM.Suivre(s, m, dt, vue, porte)
	local K = IM.SUIVI
	local p = s.piste
	local der = p[#p] or s.pos
	if d2(der, m) > K.pas * K.pas then
		p[#p + 1] = Vector(m.x, m.y, m.z)
		if #p > K.max then table.remove(p, 1) end
	end
	local L = IM.Reste(s, m)
	if s.attend then
		if dist(s.pos, m) <= K.reprise and math.abs(s.pos.z - m.z) < 72 and (not vue or vue(s.pos, m)) then
			s.attend = false
			s.piste = { Vector(m.x, m.y, m.z) }
			p = s.piste
			L = dist(s.pos, m)
		else
			s.vitesse = 0
			return 0
		end
	elseif L > K.attente then
		s.attend = true
		s.vitesse = 0
		return 0
	end


	s.recule = nil
	local rx, ry = s.pos.x - m.x, s.pos.y - m.y
	local rd = math.sqrt(rx * rx + ry * ry)
	if rd < K.recul and math.abs(s.pos.z - m.z) < 60 then
		local nx, ny
		if rd > 0.5 then nx, ny = rx / rd, ry / rd else local a = math.rad(s.lacet + 180) nx, ny = math.cos(a), math.sin(a) end
		local f = math.min(K.recul - rd, K.vitesse * dt)
		local q = Vector(s.pos.x + nx * f, s.pos.y + ny * f, s.pos.z)
		if not vue or vue(s.pos, Vector(q.x + nx * 16, q.y + ny * 16, q.z)) then
			s.pos = q
			s.recule = true
			s.lacet = math.deg(math.atan2(-ny, -nx))
			s.vitesse = K.vitesse * 0.5
			return s.vitesse
		end
	end

	if #p >= 2 and d2(s.pos, p[2]) < K.raccourci * K.raccourci and (not vue or vue(s.pos, p[2])) and not (porte and porte(s.pos, p[2])) then
		table.remove(p, 1)
	end
	local reste = L - K.ecart
	if reste <= 1 then s.vitesse = 0 return 0 end


	s.porte = nil
	if porte and porte(s.pos, p[1] or m) then
		s.porte = true
		s.vitesse = 0
		return 0
	end
	local v = reste > 200 and K.rattrape or K.vitesse
	local d = math.min(reste, v * dt)
	local x0, y0 = s.pos.x, s.pos.y
	while d > 0.01 do
		local q = p[1] or m
		local seg = dist(s.pos, q)
		if seg <= d and p[1] then
			s.pos = Vector(q.x, q.y, q.z)
			d = d - seg
			table.remove(p, 1)
		else
			local f = seg > 0 and math.min(1, d / seg) or 0
			s.pos = Vector(s.pos.x + (q.x - s.pos.x) * f, s.pos.y + (q.y - s.pos.y) * f, s.pos.z + (q.z - s.pos.z) * f)
			d = 0
		end
	end
	local dx, dy = s.pos.x - x0, s.pos.y - y0
	if dx * dx + dy * dy > 0.04 then s.lacet = math.deg(math.atan2(dy, dx)) end
	s.vitesse = v
	return v
end


function IM.Present(s, m, bien, piece)
	if not s or s.attend then return false end
	if IM.Reste(s, m) <= 200 and math.abs(s.pos.z - m.z) < 80 then return true end
	return piece ~= nil and bien ~= nil and IM.PieceDe(bien, s.pos) == piece
end






IM.Envies = {
	lumineux = { mot = "Lumineux", veut = "de la lumière", icone = "soleil", indices = { "Je peins, il me faut du soleil", "Je déteste allumer en journée" } },
	calme = { mot = "Au calme", veut = "du calme", icone = "lune", indices = { "Je travaille de nuit", "Je ne supporte pas le bruit" } },
	spacieux = { mot = "Spacieux", veut = "de l'espace", icone = "volume", exclut = "cosy", indices = { "J'ai un piano à queue", "On reçoit toute la famille" } },
	cosy = { mot = "Cosy", veut = "un endroit cosy", icone = "tasse", exclut = "spacieux", indices = { "Je veux un petit nid douillet", "J'aime les soirées au coin du feu" } },
	vue = { mot = "Belle vue", veut = "une belle vue", icone = "montagne", indices = { "J'aime regarder la mer le soir", "Je veux voir loin au réveil" } },
	pratique = { mot = "Pratique", veut = "du pratique", icone = "epingle", indices = { "Je n'ai pas de voiture", "Je fais tout à pied" } },
	renove = { mot = "Refait à neuf", veut = "du refait à neuf", icone = "etincelle", indices = { "Je n'ai pas le temps de bricoler", "Aucun chantier, j'emménage vite" } },
	famille = { mot = "Pour une famille", veut = "de la place pour la famille", icone = "maison", indices = { "On a trois enfants", "Un bébé arrive cet été" } },
}
IM.EnviesOrdre = { "lumineux", "calme", "spacieux", "cosy", "vue", "pratique", "renove", "famille" }






IM.Arguments = {
	{ t = "Plein sud, du soleil tout le jour", oui = { lumineux = true }, ext = true },
	{ t = "De grandes baies vitrées", oui = { lumineux = true }, pieces = { sejour = true, cuisine = true }, ext = true },
	{ t = "Réveil avec le soleil levant", oui = { lumineux = true }, pieces = { chambre = true }, ext = true },
	{ t = "Balcon plein sud", oui = { lumineux = true }, pieces = { balcon = true } },
	{ t = "Aucun bruit, même le soir", oui = { calme = true } },
	{ t = "Chambre côté cour, très calme", oui = { calme = true }, pieces = { chambre = true } },
	{ t = "Double vitrage phonique", oui = { calme = true } },
	{ t = "Au calme, loin des commerces", oui = { calme = true }, non = { pratique = true } },
	{ t = "Des volumes généreux", oui = { spacieux = true }, si = { m2 = 20 } },
	{ t = "Séjour de plus de 40 m²", oui = { spacieux = true }, non = { cosy = true }, pieces = { sejour = true }, si = { m2 = 40 } },
	{ t = "Cuisine ouverte, très spacieuse", oui = { spacieux = true }, pieces = { cuisine = true }, si = { m2 = 14 } },
	{ t = "Une ambiance chaleureuse", oui = { cosy = true } },
	{ t = "Un vrai petit cocon", oui = { cosy = true }, non = { spacieux = true }, si = { m2_max = 30 } },
	{ t = "Un coin salon très cosy", oui = { cosy = true }, pieces = { sejour = true } },
	{ t = "Vue dégagée sur la ville", oui = { vue = true }, si = { haut = true }, ext = true },
	{ t = "Le séjour donne sur la baie", oui = { vue = true }, pieces = { sejour = true }, si = { mer = true }, ext = true },
	{ t = "Vue sur la mer du balcon", oui = { vue = true }, pieces = { balcon = true }, si = { mer = true }, ext = true },
	{ t = "Commerces au pied de l'immeuble", oui = { pratique = true }, si = { appart = true } },
	{ t = "Écoles et marché à pied", oui = { pratique = true, famille = true } },
	{ t = "Cuisine équipée, tout est rangé", oui = { pratique = true }, pieces = { cuisine = true } },
	{ t = "Bars et vie de quartier en bas", oui = { pratique = true }, non = { calme = true } },
	{ t = "Entièrement refait à neuf", oui = { renove = true } },
	{ t = "Salle de bain neuve", oui = { renove = true }, pieces = { sdb = true } },
	{ t = "Cuisine neuve, jamais servie", oui = { renove = true }, pieces = { cuisine = true } },
	{ t = "Rien à faire, posez vos valises", oui = { renove = true } },
	{ t = "Les enfants vont adorer", oui = { famille = true } },
	{ t = "Assez grande pour deux enfants", oui = { famille = true }, pieces = { chambre = true } },
	{ t = "Grand séjour pour les repas", oui = { famille = true, spacieux = true }, pieces = { sejour = true } },

	{ t = "Peu de fenêtres, ambiance tamisée", non = { lumineux = true }, ext = true },
	{ t = "Exposé plein nord", non = { lumineux = true }, ext = true },

	{ t = "Voisins du dessus bruyants", non = { calme = true }, si = { appart = true } },
	{ t = "Compact : chaque mètre compte", non = { spacieux = true }, si = { m2_max = 25 } },
	{ t = "Immense, presque vide", non = { cosy = true }, si = { m2 = 45 } },
	{ t = "Donne sur la cour intérieure", non = { vue = true }, si = { appart = true } },
	{ t = "Vis-à-vis sur l'immeuble d'en face", non = { vue = true }, si = { appart = true }, ext = true },
	{ t = "Loin de tout, il faut une voiture", non = { pratique = true }, si = { maison = true } },
	{ t = "Beau potentiel, travaux à prévoir", non = { renove = true } },
	{ t = "Parfait pour un célibataire", non = { famille = true } },

	{ t = "Parquet d'origine" }, { t = "Placards intégrés" }, { t = "Prises électriques partout" }, { t = "Bien entretenu" },
	{ t = "Chauffage au sol" }, { t = "Volets roulants électriques" }, { t = "Cave privative" }, { t = "Interphone vidéo" },
	{ t = "Fibre optique installée" }, { t = "Belle hauteur sous plafond" },
}


IM.Clients = {
	{ nom = "Mme Laurent", g = "f", profil = "Retraitée", bonjour = "Bonjour ! Je vous suis." },
	{ nom = "M. Fontaine", g = "m", profil = "Cadre pressé", bonjour = "Bonjour. J'ai vingt minutes, on y va ?" },
	{ nom = "Mme Garnier", g = "f", profil = "Infirmière", bonjour = "Enchantée ! On commence par où ?" },
	{ nom = "M. Rousseau", g = "m", profil = "Jeune papa", bonjour = "Salut ! Ma femme m'a dit de tout regarder." },
	{ nom = "Mme Chevalier", g = "f", profil = "Avocate", bonjour = "Bonjour. Montrez-moi l'essentiel." },
	{ nom = "M. Moreau", g = "m", profil = "Étudiant", bonjour = "Salut ! C'est mon premier appart." },
	{ nom = "Mme Lefèvre", g = "f", profil = "Retraitée", bonjour = "Bonjour jeune homme, allons-y doucement." },
	{ nom = "M. Girard", g = "m", profil = "Investisseur", bonjour = "Bonjour. Voyons si ça vaut le prix." },
	{ nom = "Mme Bonnet", g = "f", profil = "Photographe", bonjour = "Bonjour ! J'ai hâte de voir la lumière." },
	{ nom = "M. Mercier", g = "m", profil = "Chef cuisinier", bonjour = "Bonjour ! Commençons, je suis curieux." },
	{ nom = "Mme Dupuis", g = "f", profil = "Professeure", bonjour = "Bonjour, merci de me recevoir." },
	{ nom = "M. Lambert", g = "m", profil = "Pilote de ligne", bonjour = "Bonjour ! Je repars demain, faisons vite." },
	{ nom = "Mme Roux", g = "f", profil = "Médecin", bonjour = "Bonjour. Je vous écoute." },
	{ nom = "M. Petit", g = "m", profil = "Artiste peintre", bonjour = "Bonjour ! Alors, ce bien ?" },
}

IM.ClientsSignes = {
	{ nom = "Mme Castelmar", g = "f", profil = "Propriétaire du palace", bonjour = "Bonjour. On m'a dit le plus grand bien de vous." },
	{ nom = "M. Lascaris", g = "m", profil = "Notaire de la ville", bonjour = "Bonjour, cher confrère. Je vous suis." },
}
IM.Couples = {
	{ nom = "M. et Mme Bernard", a = { nom = "M. Bernard", g = "m" }, b = { nom = "Mme Bernard", g = "f" } },
	{ nom = "M. et Mme Faure", a = { nom = "M. Faure", g = "m" }, b = { nom = "Mme Faure", g = "f" } },
	{ nom = "M. et Mme Morel", a = { nom = "M. Morel", g = "m" }, b = { nom = "Mme Morel", g = "f" } },
	{ nom = "M. et Mme Blanc", a = { nom = "M. Blanc", g = "m" }, b = { nom = "Mme Blanc", g = "f" } },
}




function IM.SurfacePiece(pc)
	return math.max(0, (pc.mx.x - pc.mn.x) * 0.0254) * math.max(0, (pc.mx.y - pc.mn.y) * 0.0254)
end
function IM.FrontDeMer(bien) return bien ~= nil and bien.entree.y < -5400 and bien.entree.x > 6500 end
function IM.ArgumentVrai(a, bien, pc, fenetre)



	if a.ext and fenetre == false then return false end
	local si = a.si
	if not si then return true end
	if si.m2 and not (pc and IM.SurfacePiece(pc) >= si.m2) then return false end
	if si.m2_max and not (pc and IM.SurfacePiece(pc) <= si.m2_max) then return false end
	if si.mer and not IM.FrontDeMer(bien) then return false end
	if si.appart and not (bien and bien.type == "appartement") then return false end
	if si.maison and not (bien and (bien.type == "maison" or bien.type == "villa")) then return false end
	if si.haut then
		local rue = bien and bien.facade and bien.facade.z or (pc and pc.pos.z) or 0
		if not (pc and pc.pos.z - rue >= 150) and not IM.FrontDeMer(bien) then return false end
	end
	return true
end

IM.Questions = {
	{ q = "Les charges sont élevées ?", bon = "Je vous montre le détail", mal = "Ne vous en faites pas" },
	{ q = "Il y a eu des travaux ?", bon = "Oui, factures à l'appui", mal = "Je ne sais pas trop" },
	{ q = "Le prix est négociable ?", bon = "J'en parle au vendeur", mal = "Non, c'est ce prix-là" },
	{ q = "On peut abattre un mur ?", bon = "Oui, il n'est pas porteur", mal = "Faites ce que vous voulez" },
	{ q = "Les voisins sont comment ?", bon = "Discrets, immeuble calme", mal = "Je ne les ai jamais vus" },
	{ q = "Pourquoi le vendeur part ?", bon = "Une mutation, c'est tout", mal = "Ça ne vous regarde pas" },
	{ q = "Ça chauffe bien l'hiver ?", bon = "Chauffage récent, isolé", mal = "Mettez un pull" },
	{ q = "Et pour se garer ?", bon = "Parking public à 2 minutes", mal = "Vous trouverez bien" },
}

IM.Reactions = {
	coeur = { "Oh, j'adore !", "C'est exactement ça !", "Ça, ça me plaît.", "Parfait pour moi !" },
	bof = { "D'accord.", "Hmm, pourquoi pas.", "C'est noté." },
	moue = { "Ah… ce n'est pas pour moi.", "Hmm, ça me gêne.", "Ce n'est pas ce que je cherche." },
	bon = { "Parfait, merci.", "Merci, c'est clair.", "Très bien, ça me rassure." },
	mal = { "Hmm…", "Ce n'est pas très rassurant.", "Bon…" },
	signe = { "On le prend !", "Je signe !", "Coup de cœur, je signe !" },
	refuse = { "On va réfléchir…", "Je vais y penser.", "Ce n'est pas pour nous." },
	attendre = { "Attendez-moi !", "Pas si vite !", "Vous allez où ?" },
}





IM.Situations = {
	honnete = { bon = "encaisser", dit = { "Bonjour ! Tout est prêt, comme chaque mois.", "Ah, l'agence ! J'ai le chèque.", "Pile à l'heure, comme d'habitude." },
		indices = { { "courses", "Courses du jour, rien d'anormal" }, { "paie", "Fiche de paie bien rangée" } } },
	bluff = { bon = "encaisser", dit = { "Le mois a été très dur, je n'ai rien…", "Je ne peux pas payer, désolé…", "Revenez la semaine prochaine…" },
		indices = { { "ecran", "Écran géant neuf, encore emballé" }, { "valises", "Valises : croisière aux Caraïbes" }, { "champagne", "Champagne : la fête d'hier soir" } } },
	difficulte = { bon = "delai", dit = { "Je viens de perdre mon travail…", "Ma fille est à l'hôpital, je n'y arrive plus…", "Je suis malade depuis un mois…" },
		indices = { { "lettre", "Lettre de licenciement" }, { "medicaments", "Ordonnances et médicaments" }, { "factures", "Factures impayées, en pile" } } },
	partiel = { bon = "echeancier", dit = { "J'ai la moitié, le reste à la paie.", "Je peux payer une partie aujourd'hui." },
		indices = { { "paie", "Fiche de paie : virement le 5" } } },
}
IM.Plaques = { encaisser = "Encaisser le loyer", delai = "Accorder un délai", echeancier = "Proposer un échéancier" }


IM.LeverIndice = setmetatable({}, { __index = function(_, k)
	local l = IM.Modeles.indices[k]
	return l and IM.Lever(IM.Modele(l)) or 0
end })
IM.RepLoyer = {
	encaisser = { honnete = { "Voilà, bonne journée !", 1, IM.REACTION.MERCI }, bluff = { "Bon… d'accord, voilà.", 1, IM.REACTION.MOUE },
		difficulte = { "Vous n'avez pas de cœur !", 0, IM.REACTION.COLERE }, partiel = { "Je n'ai que la moitié !", 0.5, IM.REACTION.COLERE } },
	delai = { honnete = { "Euh… je peux payer, vous savez.", 0, IM.REACTION.BOF }, bluff = { "Merci, c'est trop gentil !", 0, IM.REACTION.RIRE },
		difficulte = { "Merci… voici la moitié.", 0.5, IM.REACTION.MERCI }, partiel = { "Bon, je garde tout alors.", 0, IM.REACTION.BOF } },
	echeancier = { honnete = { "Pourquoi ? J'ai tout ici.", 0.5, IM.REACTION.BOF }, bluff = { "Ah, ça m'arrange bien !", 0.5, IM.REACTION.RIRE },
		difficulte = { "Je ne peux même pas ça…", 0, IM.REACTION.COLERE }, partiel = { "Parfait, c'est réglé.", 0.5, IM.REACTION.MERCI } },
}
IM.Impatience = { "Alors ? J'ai pas toute la journée.", "Bon, vous vous décidez ?", "Je vais refermer, hein." }
IM.Locataires = { "M. Garnier", "Mme Petit", "M. Durand", "Mme Leroy", "M. Morin", "Mme Simon", "M. Michel", "Mme David",
	"M. Bertrand", "Mme Robert", "M. Richard", "Mme Thomas" }
IM.Voisins = {
	{ nom = "Un voisin", g = "m", dit = "Ça fait trois nuits que je ne dors pas !", bon = "Je m'en occupe dès demain",
		mal = "Ce n'est pas mon problème", rep_bon = "Merci, enfin quelqu'un !", rep_mal = "Je vais porter plainte !" },
	{ nom = "Une voisine", g = "f", dit = "L'eau coule chez moi depuis hier !", bon = "J'envoie un plombier",
		mal = "Voyez avec l'assurance", rep_bon = "Ouf, merci beaucoup.", rep_mal = "Vous êtes sérieux ?!" },
}





IM.Lettres = { { 85, "A" }, { 70, "B" }, { 55, "C" }, { 40, "D" }, { 0, "F" } }
function IM.Lettre(score)
	for _, l in ipairs(IM.Lettres) do if (score or 0) >= l[1] then return l[2] end end
	return "F"
end


IM.MOTS = { "hors", "desordre", "hors_cadre", "penche", "trop_pres", "lampe", "contre_jour", "sombre" }
IM.MOT = {}
for i, m in ipairs(IM.MOTS) do IM.MOT[m] = i end
IM.Conseils = {
	hors = "Entre dans une pièce de la liste", desordre = "Range la pièce d'abord (E)", hors_cadre = "Vise le centre de la pièce",
	penche = "Redresse l'appareil", trop_pres = "Recule dans un coin", lampe = "Allume la lampe (E)",
	contre_jour = "Tourne le dos à la lumière", sombre = "Pièce sombre : allume une lampe", parfait = "Parfait : déclenche !",
}







function IM.NoterPhoto(pc, eye, dir, fov, o)
	if not pc then return 0, 0, 0, 0, "hors" end
	o = o or {}
	local cx, cy, cz = pc.pos.x - eye.x, pc.pos.y - eye.y, pc.pos.z + 40 - eye.z
	local d = math.sqrt(cx * cx + cy * cy + cz * cz)
	if d < 20 then return 0, 0, 0, 0, "trop_pres" end
	local cosA = (cx * dir.x + cy * dir.y + cz * dir.z) / d
	local ang = math.deg(math.acos(math.Clamp(cosA, -1, 1)))
	local demi = (fov or 70) / 2
	local cadre = 0
	if ang < demi * 0.9 then cadre = 40 * (1 - math.Clamp((ang - 6) / (demi * 0.9 - 6), 0, 1)) end
	local penche = math.deg(math.asin(math.Clamp(dir.z, -1, 1)))
	cadre = cadre * (1 - math.Clamp((math.abs(penche) - 10) / 25, 0, 1))

	local hx, hy = (pc.mx.x - pc.mn.x) / 2, (pc.mx.y - pc.mn.y) / 2
	local diag = math.max(60, math.sqrt(hx * hx + hy * hy))
	local r = math.Clamp(math.sqrt(cx * cx + cy * cy) / (0.8 * diag), 0, 1)
	if (fov or 70) >= 90 then r = math.min(1, r * 1.3) end
	local recul = 30 * r

	local ambiance = (pc.lum or 0) * (o.nuit and 0.2 or 1)
	if (o.lampes_n or 0) > 0 then ambiance = ambiance + 0.6 * (o.lampes or 0) / o.lampes_n end
	if o.flash then ambiance = math.max(ambiance, o.nuit and 0.35 or 0.6) end
	local contre = false
	if pc.lampe then
		local lx, ly, lz = pc.lampe.x - eye.x, pc.lampe.y - eye.y, pc.lampe.z - eye.z
		local dl = math.sqrt(lx * lx + ly * ly + lz * lz)
		if dl > 1 and (lx * dir.x + ly * dir.y + lz * dir.z) / dl > math.cos(math.rad(16)) then contre = true end
	end
	local lumiere = 30 * math.Clamp(ambiance / 0.75, 0, 1)


	if contre and not o.flash then lumiere = math.min(lumiere * 0.4, 12) end
	local score = cadre + recul + lumiere
	if o.desordre then score = math.min(score, 69) end
	score = math.Clamp(math.floor(score + 0.5), 0, 100)


	local mot
	if o.desordre then mot = "desordre"
	elseif score >= IM.Lettres[1][1] then mot = "parfait"
	elseif cadre < 14 then mot = "hors_cadre"
	elseif math.abs(penche) > 14 then mot = "penche"
	elseif recul < 21 then mot = "trop_pres"
	elseif (o.lampes_n or 0) > (o.lampes or 0) and lumiere < 26 then mot = "lampe"
	elseif contre and not o.flash then mot = "contre_jour"
	elseif lumiere < 20 then mot = "sombre"
	else mot = "parfait" end
	return score, math.floor(cadre + 0.5), math.floor(recul + 0.5), math.floor(lumiere + 0.5), mot
end


function IM.NoterFacade(cercle, centre, eye, dir)
	local K = C.Immo.photo
	local dx, dy = eye.x - cercle.x, eye.y - cercle.y
	local dansCercle = 50 * math.Clamp(1.25 - math.sqrt(dx * dx + dy * dy) / K.facade_rayon, 0, 1)
	local cx, cy, cz = centre.x - eye.x, centre.y - eye.y, centre.z - eye.z
	local l = math.max(1, math.sqrt(cx * cx + cy * cy + cz * cz))
	local a = math.deg(math.acos(math.Clamp((cx * dir.x + cy * dir.y + cz * dir.z) / l, -1, 1)))
	local vise = 50 * math.Clamp(1 - (a - 4) / 22, 0, 1)
	local score = math.Clamp(math.floor(dansCercle + vise + 0.5), 0, 100)
	local mot = dansCercle < 40 and "hors" or (vise < 35 and "hors_cadre" or "parfait")
	return score, math.floor(vise * 0.8 + 0.5), math.floor(dansCercle * 0.6 + 0.5), 30, mot
end



IM.Styles = { chic = "Chic", moderne = "Moderne", familial = "Familial", exterieur = "Extérieur" }
IM.StylesOrdre = { "chic", "moderne", "familial" }









IM.MotsStaging = {
	vise = "Vise le sol ou un mur", loin = "Trop loin : approche-toi", hors = "Pose-le dans une pièce à meubler",
	place = "Pas de place : un meuble est là", passage = "Ça bloque le passage", plein = "Cette pièce est pleine",
	mur = "Ça touche un mur",
	va_chambre = "Ça va dans la chambre", va_sejour = "Ça va dans le séjour", va_balcon = "Ça va sur le balcon",
}





IM.PiecesDuType = {
	lit = { "chambre" }, canape = { "sejour" }, table_basse = { "sejour" },
	table = { "balcon", "sejour" }, chaise = { "balcon" }, banc = { "balcon" },
}

function IM.VaDans(m, typePiece)
	local l = m and IM.PiecesDuType[m.type]
	if not l then return true end
	for _, t in ipairs(l) do if t == typePiece then return true end end
	return false
end

local function rad(d) return d * math.pi / 180 end


local BORD = { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 }, { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
local TRM = {}


function IM.Murs(c, front, em)
	if not (util and util.TraceLine) then return nil end
	local a = rad(front)
	local ux, uy = math.cos(a), math.sin(a)
	local vx, vy = -uy, ux
	local px, py, touche = 0, 0, false
	TRM.mask = IM.MASQUE
	for _, h in ipairs({ 6, math.min(36, math.max(8, em.haut - 4)) }) do
		for _, k in ipairs(BORD) do
			local lx, ly = k[1] * em.prof, k[2] * em.larg
			local wx, wy = ux * lx + vx * ly, uy * lx + vy * ly
			local l = math.sqrt(wx * wx + wy * wy)
			if l > 1 then
				local dx, dy = wx / l, wy / l
				TRM.start = Vector(c.x, c.y, c.z + h)
				TRM.endpos = Vector(c.x + dx * (l + 2), c.y + dy * (l + 2), c.z + h)
				local tr = util.TraceLine(TRM)
				if tr and tr.Hit and not tr.StartSolid then
					local dedans = (1 - (tr.Fraction or 1)) * (l + 2)
					px, py = px - dx * dedans, py - dy * dedans
					touche = true
				end
			end
		end
	end
	if not touche then return nil end
	return px, py
end



function IM.Chevauche(A, B, marge)
	local aa, ab = rad(A.front), rad(B.front)
	local au, av = { math.cos(aa), math.sin(aa) }, { -math.sin(aa), math.cos(aa) }
	local bu, bv = { math.cos(ab), math.sin(ab) }, { -math.sin(ab), math.cos(ab) }
	local dx, dy = B.c.x - A.c.x, B.c.y - A.c.y
	for _, ax in ipairs({ au, av, bu, bv }) do
		local d = math.abs(dx * ax[1] + dy * ax[2])
		local ra = A.prof * math.abs(au[1] * ax[1] + au[2] * ax[2]) + A.larg * math.abs(av[1] * ax[1] + av[2] * ax[2])
		local rb = B.prof * math.abs(bu[1] * ax[1] + bu[2] * ax[2]) + B.larg * math.abs(bv[1] * ax[1] + bv[2] * ax[2])
		if d >= ra + rb - (marge or 0) then return false end
	end
	return true
end

function IM.PlacerMeuble(bien, cibles, tr, meuble, rot, lacetJoueur, poses, chemin, eye)
	if not (tr and meuble) then return nil, "vise" end

	if not tr.Hit then return nil, "loin" end
	if not tr.HitNormal then return nil, "vise" end
	local K = C.Immo.staging
	local em = IM.Emprise(meuble)
	local p, n = tr.HitPos, tr.HitNormal
	local cx, cy, z, front
	if n.z > 0.7 then

		cx, cy, z = p.x, p.y, p.z
		front = math.floor((((lacetJoueur or 0) + 180 + (rot or 0) * 45) % 360) / 15 + 0.5) * 15
	elseif math.abs(n.z) < 0.35 and meuble.mur and not meuble.sol then

		local nl = math.sqrt(n.x * n.x + n.y * n.y)
		if nl < 0.5 then return nil, "vise" end
		local nx, ny = n.x / nl, n.y / nl
		local an = math.deg(math.atan2(ny, nx))
		front = math.floor(((an + (rot or 0) * 45) % 360) / 15 + 0.5) * 15
		local d = rad(front - an)
		local en = math.abs(math.cos(d)) * em.prof + math.abs(math.sin(d)) * em.larg
		cx, cy = p.x + nx * (en + 1.5), p.y + ny * (en + 1.5)
	else
		return nil, "vise"
	end
	local q = Vector(cx, cy, z or p.z)
	local i = IM.PieceDe(bien, q)
	if i then q.z = z or bien.pieces[i].pos.z end

	local mur = true
	for _ = 1, 3 do
		local dx, dy = IM.Murs(q, front, em)
		if not dx then mur = false break end
		q = Vector(q.x + dx * 1.1, q.y + dy * 1.1, q.z)
	end
	local o, lacet = IM.OrigineMeuble(em, q, front)
	if eye and (eye.x - q.x) ^ 2 + (eye.y - q.y) ^ 2 > K.portee * K.portee then return nil, "loin", o, lacet end
	i = IM.PieceDe(bien, q) or i
	if not (i and cibles[i]) then return nil, "hors", o, lacet end
	if math.abs(q.z - bien.pieces[i].pos.z) > 60 then return nil, "vise", o, lacet end
	if not IM.VaDans(meuble, IM.TypePiece(bien.pieces[i].nom)) then return nil, "va_" .. IM.PiecesDuType[meuble.type][1], o, lacet end
	if mur then return nil, "mur", o, lacet end
	local moi = { c = q, front = front, prof = em.prof, larg = em.larg }
	local nPiece = 0
	for _, m in ipairs(poses or {}) do
		if m.piece == i then nPiece = nPiece + 1 end
		if not (meuble.sol or m.sol) then
			local ici = m.c or m.pos
			if math.abs(ici.z - q.z) < 60 then
				local gene
				if m.c and m.front and m.prof then
					gene = IM.Chevauche(moi, m, 4)
				else
					local r = em.prof + (m.rayon or 20) - 6
					gene = (ici.x - q.x) ^ 2 + (ici.y - q.y) ^ 2 < r * r
				end
				if gene then return nil, "place", o, lacet end
			end
		end
	end
	if nPiece >= K.max_piece then return nil, "plein", o, lacet end
	if not meuble.sol and IM.BloquePassage(q, math.min(em.prof, em.larg), chemin, moi) then return nil, "passage", o, lacet end
	return o, lacet, i, q, front
end



function IM.BloquePassage(q, r, chemin, R)
	local K = C.Immo.staging
	local ux0, uy0
	if R then local a = rad(R.front) ux0, uy0 = math.cos(a), math.sin(a) end

	local function dist(x, y)
		if not R then return math.sqrt((x - q.x) ^ 2 + (y - q.y) ^ 2) - r end
		local dx, dy = x - R.c.x, y - R.c.y
		local lx, ly = math.abs(dx * ux0 + dy * uy0) - R.prof, math.abs(-dx * uy0 + dy * ux0) - R.larg
		lx, ly = math.max(lx, 0), math.max(ly, 0)
		return math.sqrt(lx * lx + ly * ly)
	end
	for k = 1, #(chemin or {}) - 1 do
		local a, b = chemin[k], chemin[k + 1]
		if math.abs(a.z - q.z) < 80 then
			local ux, uy = b.x - a.x, b.y - a.y
			local l = math.sqrt(ux * ux + uy * uy)
			local n = math.max(1, math.ceil(l / 8))
			for s = 0, n do
				local t = s / n
				if dist(a.x + ux * t, a.y + uy * t) < K.passage then return true end
			end
		end
	end
	return false
end




function IM.NoteStaging(poses, cibles, style, demande, strict)
	local K = C.Immo.staging
	local parPiece, types = {}, {}
	local duStyle, total, horsStyle = 0, #poses, 0
	for _, m in ipairs(poses) do
		local c = IM.MeubleParId[m.id]
		parPiece[m.piece] = (parPiece[m.piece] or 0) + 1
		types[m.piece] = types[m.piece] or {}
		if c then
			types[m.piece][c.type] = true
			if c.style == style or c.style == "exterieur" then duStyle = duStyle + 1 else horsStyle = horsStyle + 1 end
		end
	end
	local meublees = 0
	for _, i in ipairs(cibles) do if (parPiece[i] or 0) >= K.par_piece then meublees = meublees + 1 end end
	local nc = math.max(1, #cibles)
	local demandeOk = not demande or (types[demande.piece] and types[demande.piece][demande.type]) == true
	local ratio = total > 0 and duStyle / total or 0
	local score = 50 * ratio * math.min(1, total / (K.par_piece * nc)) + 40 * meublees / nc + (demandeOk and 10 or 0)
	score = math.Clamp(math.floor(score + 0.5), 0, 100)
	local et = score >= 90 and 5 or (score >= 75 and 4 or (score >= 55 and 3 or (score >= 35 and 2 or 1)))
	if strict and horsStyle > 0 then et = math.min(et, 4) end
	return score, et, { du_style = duStyle, total = total, meublees = meublees, n_pieces = #cibles, demande_ok = demandeOk, hors_style = horsStyle }
end




IM.Effets = {
	A = { "Appareil compact : tes premières photos d'annonce.", "Reflex : le flash éclaire les pièces sombres.",



		"Objectif grand-angle : clic droit, toute la pièce dans le cadre.", "Drone.", "Visite virtuelle 3D." },
	B = { "Vitrine éclairée.", "Écrans d'annonces.", "Site premium.", "Campagne d'affichage.", "Showroom de prestige." },
	C = { "Classeur : plus de mandats.", "Logiciel de mandats.", "Réseau de notaires.", "Fichier clients.", "Exclusivités." },
	stock = "Chaque commande consomme des mandats : sans mandat, aucun rendez-vous.",
}





function IM.DureeRef(id, repli)
	local a = E.Action and E.Action("immo", id)
	local m = a and tonumber(a.minutes_ref)
	return (m and m > 0) and m or repli
end
function IM.NiveauOuverture(id, repli)
	local a = E.Action and E.Action("immo", id)
	local n = a and tonumber(a.niveau)
	return (n and n >= 1) and n or repli
end


function IM.Couper(s, n) return E.Couper(s, n) end
function IM.Modele(liste) return E.Modele(liste) end


function IM.Palier(ent, ligne)
	local m = istable(ent) and ent.materiel
	return math.Clamp(math.floor(tonumber(m and m[ligne]) or 0), 0, 5)
end


IM.Bonus = {
	[1] = "depart", [9] = "relance:1", [15] = "telephone", [17] = "enseigne", [20] = "contrats", [25] = "auto_stock",
	[35] = "relance:2", [47] = "insigne_vehicule", [49] = "titre_tab", [50] = "legende",
}
function IM.ConstruireDeblocages(def) return E.ConstruireDeblocages(def, IM.Bonus) end

local function brancher()
	local def = E.Domaines and E.Domaines.immo
	if not def then return end
	local liste, cles = IM.ConstruireDeblocages(def)
	IM.Deblocages, IM.CleNiveau = liste, cles
	def.debloque = function(_, cle, n)
		local seuil = cles[cle]
		return seuil ~= nil and n >= seuil
	end
end
brancher()
hook.Add("KvnEnt_Domaine", "KvnEnt_Immo", function(id) if id == "immo" then brancher() end end)

