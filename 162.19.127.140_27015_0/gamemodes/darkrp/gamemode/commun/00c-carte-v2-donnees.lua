-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/00c-carte-v2-donnees.lua




KAVEN.V2 = KAVEN.V2 or {}
KAVEN.V2.Donnees = {
	commissariat = {
		centre = { -9590, 3140, 8 },
		zone = {
			min = { -11264, 2356, -232 },
			max = { -9472, 3904, 312 },
		},
		zone_gign = {
			min = { -11264, 3200, -232 },
			max = { -10304, 3904, 248 },
		},
		zone_gign_sous_sol = {
			min = { -11264, 2356, -232 },
			max = { -10320, 3904, -24 },
		},
		apparitions = {
			gendarmerie = {
				centre = { -10140, 2700, 8 },
				dx = 120,
				dy = 88,
				lacet = 90,
			},
			gign = {
				centre = { -10988, 3382, 8 },
				dx = 120,
				dy = 72,
				lacet = 90,
			},
		},
		prison = {
			{ -10070, 2966, -216 },
			{ -10070, 3026, -216 },
			{ -9690, 2966, -216 },
			{ -9690, 3026, -216 },
			{ -10070, 3150, -216 },
			{ -10070, 3210, -216 },
			{ -9690, 3150, -216 },
			{ -9690, 3210, -216 },
			{ -10070, 3334, -216 },
			{ -10070, 3394, -216 },
			{ -9690, 3334, -216 },
			{ -9690, 3394, -216 },
			{ -10070, 3518, -216 },
			{ -10070, 3578, -216 },
			{ -9690, 3518, -216 },
			{ -9690, 3578, -216 },
		},
		cellules = { "gend_cellule_1", "gend_cellule_2", "gend_cellule_3", "gend_cellule_4", "gend_cellule_5", "gend_cellule_6", "gend_cellule_7", "gend_cellule_8" },
		portes = {
			temoin = "gend_porte_accueil",
			publiques = { "gend_accueil_entree" },
			gendarmerie = { "gend_porte_accueil", "gend_porte_dispatch", "gend_porte_commissaire", "gend_porte_briefing", "gend_porte_armurerie", "gend_porte_identite", "gend_porte_observation", "gend_porte_audition", "gend_porte_geoles", "gend_porte_service", "gend_porte_scelles", "gend_portail_parking" },
			gign = { "gign_porte_liaison", "gign_porte_parking", "gign_porte_vestiaire", "gign_porte_crise", "gign_porte_escalier", "gign_porte_chef", "gign_porte_stand" },
		},
		objets = {
			geolier = {
				pos = { -9880, 3684, -216 },
				lacet = 90,
			},
			infirmier = {
				pos = { -9790, 3040, 8 },
				lacet = 0,
			},
			bureau_commissaire = {
				pos = { -9580, 3700, 8 },
				lacet = 180,
				meuble = true,
			},
			armurerie = {
				pos = { -10262, 3016, 8 },
				lacet = 0,
			},
			ecran_lois = {
				centre = { -9592, 2894.9, 104 },
				normale = { 0, 1, 0 },
				largeur = 96,
				hauteur = 54,
			},
			distributeur = {
				pos = { -9540, 3372, 8 },
				lacet = 270,
			},
			vestiaire = {
				pos = { -10010, 2890, 8 },
				lacet = 270,
			},
		},
		lieux = {
			briefing = { -10120, 2700, 8 },
			crise = { -10620, 3260, 8 },
			hall = { -9590, 3140, 8 },
			parking = { -10900, 2640, 0 },
			dispatch = { -9664, 2640, 8 },
			mugshot = { -10200, 3224, 8 },
			interrogatoire = { -10190, 3500, 8 },
			armurerie = { -10120, 3016, 8 },
			bureau_commissaire = { -9660, 3600, 8 },
			gign_entrainement = { -10580, 3320, -216 },
			stand_de_tir = { -11048, 3520, -216 },
			geoles = { -9880, 3280, -216 },
		},
		garage = {
			pnj = {
				pos = { -11220, 2760, 0 },
				lacet = 0,
			},
			places = {
				{
					pos = { -11016, 3040, 0 },
					lacet = 90,
				},
				{
					pos = { -10776, 3040, 0 },
					lacet = 90,
				},
			},
			pnj_gendarmerie = {
				pos = { -10344, 3120, 0 },
				lacet = 180,
			},
			places_gendarmerie = {
				{
					pos = { -10536, 3040, 0 },
					lacet = 90,
				},
				{
					pos = { -10464, 2494, 0 },
					lacet = 0,
				},
				{
					pos = { -10464, 2714, 0 },
					lacet = 0,
				},
			},
		},
	},
	casino = {
		centre = { -10016, 1690, 8 },
		zone = {
			min = { -11584, 696, 0 },
			max = { -8768, 1448, 1040 },
		},
		objets = {
			{
				classe = "pcasino_slot_machine",
				pos = { -10584, 1267.5, 16 },
				lacet = 180,
				role = "mise_2000",
			},
			{
				classe = "pcasino_chair",
				pos = { -10622, 1267.5, 16 },
				lacet = 0,
				role = "",
			},
			{
				classe = "pcasino_slot_machine",
				pos = { -10584, 1220, 16 },
				lacet = 180,
				role = "mise_2000",
			},
			{
				classe = "pcasino_chair",
				pos = { -10622, 1220, 16 },
				lacet = 0,
				role = "",
			},
			{
				classe = "pcasino_slot_machine",
				pos = { -10584, 1172.5, 16 },
				lacet = 180,
				role = "mise_5000",
			},
			{
				classe = "pcasino_chair",
				pos = { -10622, 1172.5, 16 },
				lacet = 0,
				role = "",
			},
			{
				classe = "pcasino_slot_machine",
				pos = { -10528, 1267.5, 16 },
				lacet = 0,
				role = "mise_1000",
			},
			{
				classe = "pcasino_chair",
				pos = { -10490, 1267.5, 16 },
				lacet = 180,
				role = "",
			},
			{
				classe = "pcasino_slot_machine",
				pos = { -10528, 1220, 16 },
				lacet = 0,
				role = "mise_1000",
			},
			{
				classe = "pcasino_chair",
				pos = { -10490, 1220, 16 },
				lacet = 180,
				role = "",
			},
			{
				classe = "pcasino_slot_machine",
				pos = { -10528, 1172.5, 16 },
				lacet = 0,
				role = "mise_1000",
			},
			{
				classe = "pcasino_chair",
				pos = { -10490, 1172.5, 16 },
				lacet = 180,
				role = "",
			},
			{
				classe = "pcasino_slot_machine",
				pos = { -9824, 1267.5, 16 },
				lacet = 180,
				role = "mise_1000",
			},
			{
				classe = "pcasino_chair",
				pos = { -9862, 1267.5, 16 },
				lacet = 0,
				role = "",
			},
			{
				classe = "pcasino_slot_machine",
				pos = { -9824, 1220, 16 },
				lacet = 180,
				role = "mise_1000",
			},
			{
				classe = "pcasino_chair",
				pos = { -9862, 1220, 16 },
				lacet = 0,
				role = "",
			},
			{
				classe = "pcasino_slot_machine",
				pos = { -9824, 1172.5, 16 },
				lacet = 180,
				role = "mise_1000",
			},
			{
				classe = "pcasino_chair",
				pos = { -9862, 1172.5, 16 },
				lacet = 0,
				role = "",
			},
			{
				classe = "pcasino_slot_machine",
				pos = { -9768, 1267.5, 16 },
				lacet = 0,
				role = "mise_2000",
			},
			{
				classe = "pcasino_chair",
				pos = { -9730, 1267.5, 16 },
				lacet = 180,
				role = "",
			},
			{
				classe = "pcasino_slot_machine",
				pos = { -9768, 1220, 16 },
				lacet = 0,
				role = "mise_2000",
			},
			{
				classe = "pcasino_chair",
				pos = { -9730, 1220, 16 },
				lacet = 180,
				role = "",
			},
			{
				classe = "pcasino_slot_machine",
				pos = { -9768, 1172.5, 16 },
				lacet = 0,
				role = "mise_5000",
			},
			{
				classe = "pcasino_chair",
				pos = { -9730, 1172.5, 16 },
				lacet = 180,
				role = "",
			},
			{
				classe = "pcasino_wheel_slot_machine",
				pos = { -10594, 880, 16 },
				lacet = 180,
				role = "mise_1000",
			},
			{
				classe = "pcasino_chair",
				pos = { -10628, 880, 16 },
				lacet = 0,
				role = "",
			},
			{
				classe = "pcasino_wheel_slot_machine",
				pos = { -10518, 880, 16 },
				lacet = 0,
				role = "mise_2000",
			},
			{
				classe = "pcasino_chair",
				pos = { -10484, 880, 16 },
				lacet = 180,
				role = "",
			},
			{
				classe = "pcasino_wheel_slot_machine",
				pos = { -9834, 880, 16 },
				lacet = 180,
				role = "mise_1000",
			},
			{
				classe = "pcasino_chair",
				pos = { -9868, 880, 16 },
				lacet = 0,
				role = "",
			},
			{
				classe = "pcasino_wheel_slot_machine",
				pos = { -9758, 880, 16 },
				lacet = 0,
				role = "mise_2000",
			},
			{
				classe = "pcasino_chair",
				pos = { -9724, 880, 16 },
				lacet = 180,
				role = "",
			},
			{
				classe = "pcasino_mystery_wheel",
				pos = { -10176, 960, 32 },
				lacet = 90,
				role = "",
			},
			{
				classe = "pcasino_roulette_table",
				pos = { -9400, 1180, 16 },
				lacet = 180,
				role = "petite",
			},
			{
				classe = "pcasino_npc",
				pos = { -9340, 1180, 16 },
				lacet = 180,
				role = "petite",
			},
			{
				classe = "pcasino_blackjack_table",
				pos = { -9160, 1180, 16 },
				lacet = 0,
				role = "",
			},
			{
				classe = "pcasino_roulette_table",
				pos = { -9400, 930, 16 },
				lacet = 180,
				role = "grosse",
			},
			{
				classe = "pcasino_npc",
				pos = { -9340, 930, 16 },
				lacet = 180,
				role = "grosse",
			},
			{
				classe = "pcasino_blackjack_table",
				pos = { -9160, 930, 16 },
				lacet = 0,
				role = "",
			},
			{
				classe = "pcasino_sign_interior_wall",
				pos = { -9400, 714, 186 },
				lacet = 90,
				role = "Roulette",
			},
			{
				classe = "pcasino_sign_interior_wall",
				pos = { -9160, 714, 186 },
				lacet = 90,
				role = "Blackjack",
			},
			{
				classe = "pcasino_sign_wall_logo",
				pos = { -8951, 1144, 286 },
				lacet = 180,
				role = "",
			},
			{
				classe = "pcasino_sign_interior_standing",
				pos = { -10026, 1350, 16 },
				lacet = 90,
				role = "Joue ce que t'es prêt à perdre.",
			},
			{
				classe = "pcasino_sign_stand",
				pos = { -9944, 1612, 16 },
				lacet = 90,
				role = "Casino",
			},
		},
		apparition_gerant = {
			centre = { -8856, 1160, 16 },
			dx = 48,
			dy = 80,
			lacet = 180,
		},
		portes = {
			temoin = "casino_entree",
			publiques = { "casino_entree" },
			privees = { "casino_caisse" },
		},
		pompiers = {
			repere = { -10336, 1690, 8 },
			foyers = {
				{ { -10902, 1110, 16 }, "grand" },
				{ { -10556, 1060, 16 }, "petit" },
				{ { -10176, 1250, 16 }, "grand" },
				{ { -9280, 1055, 16 }, "petit" },
				{ { -11400, 1150, 16 }, "petit" },
			},
		},
		camera_accueil = {
			A = { -8722, 1257, 760 },
			B = { -7920, 794, 760 },
		},
		distributeur = {
			pos = { -8787, 1362, 16 },
			lacet = 180,
		},
	},
}

