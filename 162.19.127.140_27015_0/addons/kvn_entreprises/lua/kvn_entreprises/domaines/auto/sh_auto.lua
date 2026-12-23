-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/domaines/auto/sh_auto.lua











local E = KvnEntreprises
local C = E.Config
E.Auto = E.Auto or {}
local AU = E.Auto

AU.NET = "kvn_ent_auto"
if SERVER then util.AddNetworkString(AU.NET) end
AU.OP = { SCENE = 1, BULLE = 2, FIN = 3, ACHETEUR = 4 }
AU.ID = { preparation = "auto_preparation", essai = "auto_essai", exclusif = "auto_exclusif" }

AU.ANIM = { ATTENTE = 0, MARCHE = 1, ASSIS = 2, BRAVO = 3, SALUT = 4, NON = 5 }






C.Modeles = C.Modeles or {}
C.Modeles.auto = {
	pont = { "models/kaven/entreprises/pont_colonnes.mdl" },
	pont_bras = { "models/kaven/entreprises/pont_bras.mdl" },
	commande_pont = { "models/props_lab/reciever01b.mdl" },
	servante = { "models/kaven/entreprises/servante_atelier.mdl", "models/props_c17/furnituredrawer001a.mdl" },
	nettoyeur = { "models/kaven/entreprises/nettoyeur_hp.mdl", "models/props_junk/propane_tank001a.mdl" },

	lance = { "models/kaesar/kaesar_weapons/w_petrolgun.mdl", "models/props_c17/tools_wrench01a.mdl" },





	pistolet = { "models/kaven/entreprises/pistolet_peinture.mdl", "models/kaesar/kaesar_weapons/w_petrolgun.mdl",
		"models/props_junk/metal_paintcan001b.mdl" },
	outils = {
		choc = { "models/kaven/entreprises/perceuse.mdl", "models/props_c17/tools_wrench01a.mdl" },
		cle = { "models/props_c17/tools_wrench01a.mdl" },
		pince = { "models/props_c17/tools_pliers01a.mdl" },
	},
	nuancier = { "models/props_c17/furnituretable002a.mdl", "models/props_c17/furnituretable001a.mdl" },



	nuancier_panneau = { "models/kaven/entreprises/nuancier_auto.mdl" },

	bache = { "models/kaven/entreprises/bache_voiture.mdl" },
	pot = { "models/props_junk/metal_paintcan001a.mdl" },
	caisse = { "models/props_junk/wood_crate001a.mdl" },
	pieces = {
		jantes = { "models/props_vehicles/carparts_wheel01a.mdl" },
		bandes = { "models/props_junk/cardboard_box004a.mdl" },
		neons = { "models/props_c17/light_cagelight02_on.mdl" },
	},
	bureau = { "models/kaven/entreprises/bureau_2.mdl", "models/props_wasteland/controlroom_desk001b.mdl" },
	dossiers = { "models/props_lab/clipboard.mdl" },
	projecteur = { "models/props_wasteland/light_spotlight01_lamp.mdl" },

	pnj = {
		h = { "models/player/group01/male_02.mdl", "models/player/group01/male_04.mdl", "models/player/group01/male_07.mdl",
			"models/player/group01/male_09.mdl", "models/player/group02/male_02.mdl", "models/player/group02/male_06.mdl" },
		f = { "models/player/group01/female_01.mdl", "models/player/group01/female_02.mdl", "models/player/group01/female_04.mdl",
			"models/player/group01/female_06.mdl", "models/player/group01/female_05.mdl" },



		riche_h = { "models/player/suits/group2/male_02_open_tie.mdl",
			"models/player/suits/group1/male_07_open_tie.mdl", "models/player/suits/group1/male_04_open_tie.mdl",
			"models/player/suits/group2/male_08_open.mdl" },
		riche_f = { "models/player/group01/female_02.mdl", "models/player/group01/female_04.mdl", "models/player/group01/female_06.mdl",
			"models/player/group01/female_03.mdl" },
	},
	sons = {
		recul = "tools/ifm/beep.wav",
		moteur = "vehicles/v8/v8_start_loop1.wav",
		jet = "ambient/water/water_spray1.wav",
		peinture = "ambient/gas/steam2.wav",
		coulure = "ambient/water/drip1.wav",
		propre = "garrysmod/save_load1.wav",
		outil = "physics/metal/metal_box_impact_soft1.wav",
		visseuse = "ambient/machines/spinup.wav",
		repare = "physics/metal/metal_solid_impact_hard5.wav",
		pont = "vehicles/crane/crane_startengine1.wav",
		piece = "physics/metal/metal_box_impact_hard2.wav",
		klaxon = "ambient/alarms/klaxon1.wav",
		projecteur = "buttons/lightswitch2.wav",
		tambour = "ambient/machines/thumper_startup1.wav",
		ovation = "vo/coast/odessa/male01/nlo_cheer01.wav",
		ovation_f = "vo/coast/odessa/female01/nlo_cheer01.wav",
		polis = "physics/flesh/flesh_squishy_impact_hard1.wav",
		cles = "garrysmod/content_downloaded.wav",
		choc = "vehicles/v8/vehicle_impact_heavy1.wav",
		ravi = { h = "vo/npc/male01/yeah02.wav", f = "vo/npc/female01/yeah02.wav" },
		peur = { h = "vo/npc/male01/whoops01.wav", f = "vo/npc/female01/whoops01.wav" },
		decu = { h = "vo/npc/male01/uhoh.wav", f = "vo/npc/female01/uhoh.wav" },
	},

	vehicules_perso = {
		{ niveau = 1, nom = "Camionnette d'atelier", classes = { "merc_sprinter_swb_lw", "merc_sprinter_boxtruck_lw" } },
		{ niveau = 10, nom = "Sportive d'occasion", classes = { "bmw1mtdm", "c32amgtdm" } },
		{ niveau = 20, nom = "Sportive", classes = { "911_turbo_s", "audir8tdm" } },
		{ niveau = 30, nom = "GT", classes = { "crsk_aston_db11_2017", "ctv_bmw_m8" } },
		{ niveau = 40, nom = "Hypercar", classes = { "jesko_absolut", "senna_gtr" } },
	},
}



C.Auto = {

	showroom = { pos = Vector(-8225, 7400, 0), rayon = 700, lacet = 0 },









	ateliers = {
		{ id = "salle", nom = "l'atelier de la concession", pos = Vector(-8384, 8202, 8), lacet = 90, actif = true, carte = "entreprises",
			boite = { min = Vector(-8696, 7744, -24), max = Vector(-7708, 8640, 480) }, tableau = { avant = -250, droite = 230 },
			entree = { Vector(-7520, 8400, 8), Vector(-8200, 8400, 8) }, rayon = 820, porte = "concession_atelier_garage",
			pont_carte = true, zone_concession = true,



			postes = { servante = { avant = -90, droite = -200 }, commande_pont = { avant = 24, droite = 136, z = 52, lacet = 0 },
				client = { avant = 70, droite = -175 } } },
		{ id = "parking", nom = "l'atelier provisoire (bout du parking)", pos = Vector(-6700, 7300, 0), lacet = 180, actif = true,
			entree = { Vector(-6060, 7300, 0) }, rayon = 820 },
	},
	atelier_rayon = 800,

	postes = {
		servante = { avant = 0, droite = -200 },
		nettoyeur = { avant = 60, droite = 200 },
		nuancier = { avant = 120, droite = 210 },
		nuancier_panneau = { avant = 120, droite = 246 },
		caisses = { avant = -340, droite = { -120, 0, 120 } },
		commande_pont = { avant = 40, droite = 78, z = 44, lacet = 180 },
		client = { avant = -40, droite = 330 },
	},

	vitrine = {
		client = { avant = 330, droite = -150 },
		bureau = { avant = 120, droite = 230 },
		devant_bureau = { avant = 120, droite = 160 },

		reprise = { avant = 300, droite = 260 },
		podium = { avant = 0, droite = 0 },
		projecteurs = { { avant = -230, droite = -260 }, { avant = -230, droite = 260 } },
		invites = { { avant = 260, droite = -200 }, { avant = 300, droite = 0 }, { avant = 260, droite = 200 } },



		porte = { avant = 465, droite = 204 },
		dehors = { avant = 570, droite = 204 },
	},

	places = {
		{ pos = Vector(-7536, 7570, 0), lacet = 180 }, { pos = Vector(-7213, 7570, 0), lacet = 180 },
		{ pos = Vector(-6904, 7571, 0), lacet = 180 }, { pos = Vector(-6582, 7571, 0), lacet = 180 },
	},

	parcours = {
		centre = { nom = "Centre-ville", points = { Vector(-7111, 6700, 0), Vector(-9250, 6700, 0), Vector(-9250, 4000, 0),
			Vector(-9250, 2000, 0), Vector(-8000, 2000, 0), Vector(-6000, 2000, 0), Vector(-4950, 2000, 0), Vector(-4950, 4000, 0),
			Vector(-5000, 6750, 0), Vector(-7111, 6700, 0) } },
		court = { nom = "Tour du quartier", points = { Vector(-7111, 6700, 0), Vector(-9250, 6700, 0), Vector(-9250, 4000, 0),
			Vector(-4950, 4000, 0), Vector(-5000, 6750, 0), Vector(-7111, 6700, 0) } },
		grand_tour = { nom = "Grand tour", points = { Vector(-5000, 6750, 0), Vector(2000, 6700, 0), Vector(4500, 6700, 0),
			Vector(4500, 4000, 0), Vector(4700, 2600, 0), Vector(6500, 2800, 0), Vector(7520, 1500, 0), Vector(7524, 0, 0),
			Vector(7000, -1950, 0), Vector(5000, -1800, 0), Vector(2000, -1950, 0), Vector(-1300, -1900, 0),
			Vector(-4950, -1500, 0), Vector(-4950, 2000, 0), Vector(-5000, 6750, 0) } },
		corniche = { nom = "Corniche", points = { Vector(-5000, 6750, 0), Vector(4500, 6700, 0), Vector(9000, 6700, 0),
			Vector(12600, 6500, 0), Vector(12600, 3000, 0), Vector(12600, -1000, 0), Vector(12500, -3500, 0),
			Vector(12600, 3000, 0), Vector(9000, 6700, 0), Vector(-5000, 6750, 0) } },
	},
	rayon_point = 480,




	acheteurs = {
		{ id = "castelmar", nom = "l'Hôtel Castelmar", pos = Vector(7600, -7090, 71) },
		{ id = "palais", nom = "la Ruelle des Palais", pos = Vector(9164, -6480, 72) },

		{ id = "oliviers", nom = "la villa Les Oliviers", pos = Vector(9652, -6385, 72), propriete = "Villa Les Oliviers" },
		{ id = "sienne", nom = "la villa Sienne", pos = Vector(11458, -6385, 72), propriete = "Villa Sienne" },
		{ id = "front_de_mer", nom = "le front de mer", pos = Vector(11000, -7680, 71), corniche = true },
		{ id = "station", nom = "la station de la corniche", pos = Vector(12600, 3000, 0), corniche = true },
	},

	lavage_s = 2.4, peinture_s = 1.6, luxe_facteur = 1.3,
	balayage_portee = 330,
	coulure_s = { [0] = 1.3, 1.3, 1.3, 1.9, 1.9, 2.2 },
	coulure_rayon = 9,
	tenir_s = { [0] = 2.4, 2.2, 2.0, 1.8, 1.6, 1.4 },
	levage = 62,


	parfait_s = { 120, 150 },

	etat_min = 70, choc_vitesse = 200, choc_part = 1 / 30, degats_part = 0.5,
	abandon_distance = 3500, abandon_s = 90,



	retour = { vitesse = 220, detour = 1.3, marge_s = 60, max_s = 420 },

	marche_pnj = 95,
	marche_vive = 125,



	portes_auto = {},


	parvis = { client = Vector(-7600, 7470, 0), reprise = Vector(-7520, 7380, 0), arrivee = Vector(-7300, 7330, 0) },

	invites_attente = { { avant = -220, droite = -160 }, { avant = -190, droite = -205 }, { avant = -255, droite = -210 } },







	bureau_ventes = { pos = Vector(-7880, 7842, 8), lacet = 270 },


	passage_hall = { dehors = Vector(-8632, 7690, 0), dedans = Vector(-8632, 7800, 8) },
	passage_garage = { dehors = Vector(-7610, 8372, 8), dedans = Vector(-7800, 8372, 8) },
	salon = { delai_patron_min = 120, delai_ville_min = 20, presence_s = 180, bonus = 0.04, bonus_max = 15, rayon = 1600 },
	vip = { offre_s = 60, chrono = 600, rappel_s = 8, heures_min = 10, commission_attente_s = 600,
		groupes = { "Motos et loisirs", "Berlines", "SUV", "Utilitaires", "Sportives", "Collection", "Supercars", "VIP" } },
}





AU.Gammes = {
	occasion = { "clio", "340i", "1m", "models", "rs7", "e63", "m5" },
	luxe = { "m8", "gt63s", "db11", "g65", "cullinan", "phantom" },
	sportif = { "1m", "340i", "m5", "m8" },
	confort = { "e63", "rs7", "models", "phantom" },
	famille = { "g65", "cullinan", "models" },
	pilote = { "911", "gt63s", "db11", "laferrari" },
	prestige = { "phantom", "cullinan", "db11", "gt63s", "m8" },
	hypercar = { "jesko", "laferrari", "911" },
}





AU.JantesHorsPortee = { g65 = true, cullinan = true, laferrari = true }









AU.Complements = {
	["models/mlw/audi_rs7.mdl"] = { "models/mlw/1audi_rs7.mdl" },
}


function AU.Voiture(cle)
	local V = C.Vehicules and C.Vehicules.Modeles
	local m = V and V[cle]
	if not istable(m) or not istable(m.cadre) then return nil end
	return { cle = cle, nom = m.nom, classe = m.origine, modele = m.modele, cadre = m.cadre, carrosserie = m.carrosserie or {},
		jantes = not AU.JantesHorsPortee[cle] and m.jantes or {} }
end


function AU.NomVoiture(classe)
	local v = classe and (list.Get("Vehicles") or {})[classe]
	if istable(v) and isstring(v.Name) then return v.Name end
	local V = C.Vehicules and C.Vehicules.Modeles
	for _, m in pairs(V or {}) do if m.origine == classe then return m.nom end end
	return "voiture"
end


function AU.CleDeClasse(classe)
	local V = C.Vehicules and C.Vehicules.Modeles
	for k, m in pairs(V or {}) do if m.origine == classe and istable(m.cadre) then return k end end
	return nil
end




AU.Clients = {
	{ id = "lefevre", nom = "M. Lefèvre", g = "h" }, { id = "garnier", nom = "Mme Garnier", g = "f" },
	{ id = "karim", nom = "Karim", g = "h" }, { id = "sofia", nom = "Sofia", g = "f" },
	{ id = "morel", nom = "M. Morel", g = "h" }, { id = "lambert", nom = "Mme Lambert", g = "f" },
	{ id = "theo", nom = "Théo", g = "h" }, { id = "ines", nom = "Inès", g = "f" },
	{ id = "dubois", nom = "M. Dubois", g = "h" }, { id = "chen", nom = "Mme Chen", g = "f" },
	{ id = "yanis", nom = "Yanis", g = "h" }, { id = "clara", nom = "Clara", g = "f" },
}
AU.Riches = {
	{ id = "valmont", nom = "M. de Valmont", g = "h" }, { id = "rossi", nom = "Mme Rossi", g = "f" },
	{ id = "khalil", nom = "M. Khalil", g = "h" }, { id = "delaunay", nom = "Mme Delaunay", g = "f" },
	{ id = "sterling", nom = "M. Sterling", g = "h" }, { id = "nakamura", nom = "Mme Nakamura", g = "f" },
}



AU.Profils = {
	sportif = { nom = "Sportif", accroche = "J'aime quand ça pousse !", offre = "sport", oppose = "confort" },
	confort = { nom = "Confort", accroche = "Tout en douceur, s'il vous plaît.", offre = "confort", oppose = "sportif" },
	famille = { nom = "Famille", accroche = "Pas plus de 60 : on roule en famille.", offre = "famille", oppose = "sportif" },
	pilote = { nom = "Pilote", accroche = "Montrez-moi ce qu'elle a dans le ventre !", offre = "sport", oppose = "confort" },
}
AU.Offres = {
	{ id = "sport", texte = "Sport · location longue durée" },
	{ id = "confort", texte = "Confort · comptant" },
	{ id = "famille", texte = "Famille · crédit 60 mois" },
}



AU.Teintes = {
	{ id = "cerise", nom = "rouge cerise", c = { 168, 20, 34 } }, { id = "nuit", nom = "bleu nuit", c = { 22, 40, 92 } },
	{ id = "anglais", nom = "vert anglais", c = { 20, 72, 46 } }, { id = "nacre", nom = "blanc nacré", c = { 236, 234, 226 } },
	{ id = "onyx", nom = "noir intense", c = { 18, 18, 22 } }, { id = "soleil", nom = "jaune course", c = { 236, 178, 24 } },
}
AU.Outils = {
	{ id = "choc", nom = "la clé à chocs" }, { id = "cle", nom = "la clé plate" }, { id = "pince", nom = "la pince" },
}
AU.OUTIL = {}
for i, o in ipairs(AU.Outils) do o.i = i AU.OUTIL[o.id] = o end


AU.Pieces = {
	{ id = "phare", nom = "le phare", nom_court = "Phare", outil = "cle", l = { -0.62, 1, 0.62 } },
	{ id = "roue_av", nom = "la roue avant", nom_court = "Roue avant", outil = "choc", l = { 1, 0.66, 0.3 } },
	{ id = "retro", nom = "le rétroviseur", nom_court = "Rétroviseur", outil = "pince", l = { -1.08, 0.3, 1.02 } },
	{ id = "roue_ar", nom = "la roue arrière", nom_court = "Roue arrière", outil = "choc", l = { -1, -0.68, 0.3 } },
	{ id = "parechoc", nom = "le pare-chocs", nom_court = "Pare-chocs", outil = "cle", l = { 0.3, -1, 0.42 } },
	{ id = "feu", nom = "le feu arrière", nom_court = "Feu arrière", outil = "pince", l = { 0.66, -1, 0.7 } },
}
AU.Echappement = { id = "echappement", nom = "l'échappement", nom_court = "Échappement", outil = "choc", l = { 0.4, -0.78, -0.1 } }
AU.PIECE = {}
for i, p in ipairs(AU.Pieces) do p.i = i AU.PIECE[p.id] = p end
AU.Echappement.i = #AU.Pieces + 1
AU.PIECE.echappement = AU.Echappement

AU.Tunings = {
	jantes = { nom = "Jantes sport", prendre = "Prendre les jantes sport", poser = "Monter la jante", points = { { 1, 0.66, 0.3 },
		{ -1, 0.66, 0.3 }, { 1, -0.66, 0.3 }, { -1, -0.66, 0.3 } } },
	bandes = { nom = "Bandes de course", prendre = "Prendre le rouleau de bandes", poser = "Poser la bande", points = { { 0, 0.72, 1.1 },
		{ 0, 0, 1.45 }, { 0, -0.75, 1.15 } } },
	neons = { nom = "Néons de bas de caisse", prendre = "Prendre le kit néon", poser = "Fixer le néon", points = { { -1, 0, 0.18 },
		{ 1, 0, 0.18 } } },
}
AU.TUNING_ID = { jantes = 1, bandes = 2, neons = 3 }
AU.TUNING_NOM = { "jantes", "bandes", "neons" }


AU.Questions = {
	{ q = "Elle est garantie combien de temps ?", bonne = "Cinq ans, pièces et main-d'œuvre", fausse = "Elle n'a pas de garantie" },
	{ q = "On peut la personnaliser ?", bonne = "Couleur et cuir au choix", fausse = "Non, elle est vendue telle quelle" },
	{ q = "Elle est livrée quand ?", bonne = "Aujourd'hui, en main propre", fausse = "Dans six mois, peut-être" },
	{ q = "Combien d'exemplaires ?", bonne = "Une série très limitée", fausse = "Autant qu'on en voudra" },
}



local cos, sin, rad, floor = math.cos, math.sin, math.rad, math.floor


function AU.Point(base, lacet, avant, droite, z)
	local a = rad(lacet or 0)
	return Vector(base.x + cos(a) * (avant or 0) + sin(a) * (droite or 0),
		base.y + sin(a) * (avant or 0) - cos(a) * (droite or 0), base.z + (z or 0))
end


function AU.Vitrine(p, z) return AU.Point(C.Auto.showroom.pos, C.Auto.showroom.lacet, p.avant, p.droite, z) end




AU.PodiumR, AU.PodiumH = 150, 5


function AU.Cotes(cadre)
	cadre = cadre or {}
	local l = tonumber(cadre.largeur) or 42
	local av, ar = tonumber(cadre.avant) or 110, tonumber(cadre.arriere) or -110
	local ce, se = tonumber(cadre.ceinture) or 48, tonumber(cadre.seuil) or 10
	return l, av, ar, se - 10, ce + 22, ce
end


function AU.Monde(pos, lacet, x, y, z)
	local a = rad(lacet or 0)
	local fx, fy = cos(a), sin(a)
	return Vector(pos.x + fx * y + fy * x, pos.y + fy * y - fx * x, pos.z + z)
end


function AU.PlacePiece(pos, lacet, cadre, l)
	local L, av, ar, _, _, ce = AU.Cotes(cadre)
	local y = l[2] >= 0 and l[2] * av or -l[2] * ar
	return AU.Monde(pos, lacet, l[1] * L, y, l[3] * ce)
end


function AU.Zone(x, y, av, ar)
	local b = math.Clamp(floor((y - ar) / math.max(1, av - ar) * 3), 0, 2)
	return (x < 0 and 0 or 3) + b + 1
end
AU.ZONES_NOMS = { "arrière gauche", "flanc gauche", "avant gauche", "arrière droit", "flanc droit", "avant droit" }



function AU.Toucher(o, d, pos, lacet, cadre, portee)
	local L, av, ar, bas, toit = AU.Cotes(cadre)
	local a = rad(lacet or 0)
	local fx, fy = cos(a), sin(a)

	local ox, oy, oz = o.x - pos.x, o.y - pos.y, o.z - pos.z
	local lo = { ox * fy - oy * fx, ox * fx + oy * fy, oz }
	local ld = { d.x * fy - d.y * fx, d.x * fx + d.y * fy, d.z }
	local mn, mx = { -L, ar, bas }, { L, av, toit }
	local t0, t1 = 0, portee or 330
	for k = 1, 3 do
		if math.abs(ld[k]) < 1e-6 then
			if lo[k] < mn[k] or lo[k] > mx[k] then return nil end
		else
			local u, v = (mn[k] - lo[k]) / ld[k], (mx[k] - lo[k]) / ld[k]
			if u > v then u, v = v, u end
			if u > t0 then t0 = u end
			if v < t1 then t1 = v end
			if t0 > t1 then return nil end
		end
	end
	local hx, hy = lo[1] + ld[1] * t0, lo[2] + ld[2] * t0
	return AU.Zone(hx, hy, av, ar), Vector(o.x + d.x * t0, o.y + d.y * t0, o.z + d.z * t0), t0
end






local PLATEAU = 30.6
AU.MeublesBureau = {
	{ id = "bureau", modele = { "models/kaven/entreprises/bureau_4.mdl", "models/props_combine/breendesk.mdl" }, x = 0, y = 0, z = 0, lacet = 0 },
	{ id = "patron", modele = { "models/kaven/entreprises/fauteuil_4.mdl", "models/props_combine/breenchair.mdl" }, x = 40, y = 0, z = 0, lacet = 180 },
	{ id = "client1", modele = { "models/kaven/entreprises/fauteuil_2.mdl", "models/props_c17/chair_office01a.mdl" }, x = -50, y = -26, z = 0, lacet = 0 },
	{ id = "client2", modele = { "models/kaven/entreprises/fauteuil_2.mdl", "models/props_c17/chair_office01a.mdl" }, x = -50, y = 26, z = 0, lacet = 0 },
	{ id = "lampe", modele = { "models/kaven/entreprises/lampe_banquier.mdl" }, x = -4, y = -32, z = PLATEAU, lacet = 0 },
	{ id = "plante", modele = { "models/kaven/entreprises/plante_bureau.mdl" }, x = 14, y = -35, z = PLATEAU, lacet = 0 },
	{ id = "cadre", modele = { "models/kaven/entreprises/cadre_photo.mdl" }, x = 14, y = 31, z = PLATEAU, lacet = -40 },
	{ id = "trophee", modele = { "models/kaven/entreprises/trophee.mdl" }, x = -6, y = 35, z = PLATEAU, lacet = 180 },

	{ id = "contrat", modele = { "models/props_lab/clipboard.mdl" }, x = -12, y = 12, z = PLATEAU + 0.3, lacet = 75 },



	{ id = "lampadaire", modele = { "models/props_interiors/furniture_lamp01a.mdl" }, x = 64, y = -50, z = 33.7, lacet = 0 },
	{ id = "classeur", modele = { "models/props_wasteland/controlroom_filecabinet002a.mdl" }, x = 70, y = 52, z = 35.2, lacet = 180 },

	{ id = "plante1", modele = { "models/mark2580/gtav/mp_apa_06/lobby/apa_mp_h_acc_plant_tall_01_high.mdl", "models/highrise/potted_plant_05.mdl",
		"models/props_lab/cactus.mdl" }, x = 70, y = -88, z = 0, lacet = 0 },
	{ id = "plante2", modele = { "models/mark2580/gtav/mp_apa_06/lobby/apa_mp_h_acc_plant_tall_01_high.mdl", "models/highrise/potted_plant_05.mdl",
		"models/props_lab/cactus.mdl" }, x = 70, y = 88, z = 0, lacet = 0 },
}

AU.DossiersBureau = { { x = 8, y = -14 }, { x = 8, y = 0 }, { x = 8, y = 14 } }




function AU.BureauVentes(b)
	b = b or C.Auto.bureau_ventes
	local p, a = b.pos, b.lacet or 0
	local function pt(x, y, z) return AU.Point(p, a, x, -y, z) end
	local r = { meubles = {}, chaises = {}, dossiers = {}, lacet = a }
	for _, m in ipairs(AU.MeublesBureau) do
		r.meubles[#r.meubles + 1] = { id = m.id, modele = m.modele, pos = pt(m.x, m.y, m.z), ang = Angle(m.pitch or 0, a + m.lacet, m.roll or 0),
			materiau = m.materiau, couleur = m.couleur, sans_collision = m.sans_collision }
		if m.id == "lampe" then r.lampe = pt(m.x, m.y, m.z + 14) end
	end
	for k, y in ipairs({ -26, 26 }) do
		r.chaises[k] = { pos = pt(-50, y, 0), lacet = a, porte = pt(-56, y + (y < 0 and -40 or 40), 0) }
	end
	for k, d in ipairs(AU.DossiersBureau) do r.dossiers[k] = pt(d.x, d.y, PLATEAU) end
	r.patron = pt(40, 0, 0)
	r.lacet_patron = a + 180
	r.enseigne = pt(98, 0, 98)
	r.debout = pt(26, -64, 0)
	return r
end







C.Auto.salle_atelier = { x0 = -8680, x1 = -7716, y0 = 7744, y1 = 8640, sol = 8, plafond = 480 }


















AU.DecorAtelier = {
	{ id = "vente_sol", modele = { "models/hunter/plates/plate6x6.mdl" }, pos = Vector(-7859.1, 7887.1, 6.6), ang = Angle(0, 0, 0), materiau = "phoenix_storms/concrete3", couleur = Color(104, 106, 112), enfoui = true },
	{ id = "vitre_o1", modele = { "models/props_phx/construct/glass/glass_plate2x2.mdl" }, pos = Vector(-8007.6, 7816, 32), ang = Angle(0, 90, 90) },
	{ id = "vitre_o2", modele = { "models/props_phx/construct/glass/glass_plate2x2.mdl" }, pos = Vector(-8007.6, 7911.5, 32), ang = Angle(0, 90, 90) },
	{ id = "vitre_o3", modele = { "models/props_phx/construct/glass/glass_plate2x2.mdl" }, pos = Vector(-8007.6, 8007, 32), ang = Angle(0, 90, 90) },
	{ id = "vitre_n1", modele = { "models/props_phx/construct/glass/glass_plate2x2.mdl" }, pos = Vector(-7936.2, 8034.5, 32), ang = Angle(0, 0, 90) },
	{ id = "vitre_n2", modele = { "models/props_phx/construct/glass/glass_plate1x2.mdl" }, pos = Vector(-7888.1, 8034.6, 32), ang = Angle(0, 0, 90) },
	{ id = "lisse_o", modele = { "models/hunter/plates/plate025x6.mdl" }, pos = Vector(-8005.9, 7887.2, 109.8), ang = Angle(90, 0, 0), materiau = "models/debug/debugwhite", couleur = Color(38, 40, 44) },
	{ id = "lisse_n", modele = { "models/hunter/plates/plate025x3.mdl" }, pos = Vector(-7936.3, 8032.8, 109.8), ang = Angle(90, 0, 90), materiau = "models/debug/debugwhite", couleur = Color(38, 40, 44) },
	{ id = "rail_o", modele = { "models/hunter/plates/plate025x6.mdl" }, pos = Vector(-8005.9, 7887.2, 6.5), ang = Angle(0, 0, 0), materiau = "models/debug/debugwhite", couleur = Color(38, 40, 44), enfoui = true },
	{ id = "rail_n", modele = { "models/hunter/plates/plate025x3.mdl" }, pos = Vector(-7928.3, 8032.8, 6.5), ang = Angle(0, 90, 0), materiau = "models/debug/debugwhite", couleur = Color(38, 40, 44), enfoui = true },
	{ id = "etabli", modele = { "models/pichot/bureau_garage.mdl" }, pos = Vector(-8250, 8608.9, 27.2), ang = Angle(0, 0, 0) },
	{ id = "panneau_outils1", modele = { "models/hunter/plates/plate2x4.mdl" }, pos = Vector(-8560, 8637.7, 114.1), ang = Angle(90, 0, 90), materiau = "models/debug/debugwhite", couleur = Color(46, 52, 58) },
	{ id = "outil1_1", modele = { "models/props_c17/tools_wrench01a.mdl" }, pos = Vector(-8631.9, 8635.5, 116.6), ang = Angle(0, 0, 90) },
	{ id = "outil1_2", modele = { "models/props_c17/tools_pliers01a.mdl" }, pos = Vector(-8604, 8635.7, 118.4), ang = Angle(0, 0, 90) },
	{ id = "outil1_3", modele = { "models/props_c17/tools_wrench01a.mdl" }, pos = Vector(-8575.9, 8635.5, 116.6), ang = Angle(0, 0, 90) },
	{ id = "outil1_4", modele = { "models/props_c17/tools_pliers01a.mdl" }, pos = Vector(-8544, 8635.7, 118.4), ang = Angle(0, 0, 90) },
	{ id = "outil1_5", modele = { "models/props_c17/tools_wrench01a.mdl" }, pos = Vector(-8515.9, 8635.5, 116.6), ang = Angle(0, 0, 90) },
	{ id = "outil1_6", modele = { "models/props_c17/tools_pliers01a.mdl" }, pos = Vector(-8488, 8635.7, 118.4), ang = Angle(0, 0, 90) },
	{ id = "reglette1", modele = { "models/props_interiors/lights_florescent01a.mdl" }, pos = Vector(-8560.1, 8635, 171.1), ang = Angle(0, 90, 0) },
	{ id = "panneau_outils2", modele = { "models/hunter/plates/plate2x4.mdl" }, pos = Vector(-8250, 8637.7, 114.1), ang = Angle(90, 0, 90), materiau = "models/debug/debugwhite", couleur = Color(46, 52, 58) },
	{ id = "outil2_1", modele = { "models/props_c17/tools_wrench01a.mdl" }, pos = Vector(-8321.9, 8635.5, 116.6), ang = Angle(0, 0, 90) },
	{ id = "outil2_2", modele = { "models/props_c17/tools_pliers01a.mdl" }, pos = Vector(-8294, 8635.7, 118.4), ang = Angle(0, 0, 90) },
	{ id = "outil2_3", modele = { "models/props_c17/tools_wrench01a.mdl" }, pos = Vector(-8265.9, 8635.5, 116.6), ang = Angle(0, 0, 90) },
	{ id = "outil2_4", modele = { "models/props_c17/tools_pliers01a.mdl" }, pos = Vector(-8234, 8635.7, 118.4), ang = Angle(0, 0, 90) },
	{ id = "outil2_5", modele = { "models/props_c17/tools_wrench01a.mdl" }, pos = Vector(-8205.9, 8635.5, 116.6), ang = Angle(0, 0, 90) },
	{ id = "outil2_6", modele = { "models/props_c17/tools_pliers01a.mdl" }, pos = Vector(-8178, 8635.7, 118.4), ang = Angle(0, 0, 90) },
	{ id = "reglette2", modele = { "models/props_interiors/lights_florescent01a.mdl" }, pos = Vector(-8250.1, 8635, 171.1), ang = Angle(0, 90, 0) },
	{ id = "servante_mur", modele = { "models/props_warehouse/toolbox.mdl" }, pos = Vector(-8112, 8623.3, 8.3), ang = Angle(0, 90, 0) },

	{ id = "pneu1", modele = { "models/props_vehicles/tire001c_car.mdl" }, pos = Vector(-8044, 8623.7, 12.3), ang = Angle(90, 0, 0) },
	{ id = "pneu2", modele = { "models/props_vehicles/tire001c_car.mdl" }, pos = Vector(-8044, 8623.7, 20.9), ang = Angle(90, 0, 0) },
	{ id = "pneu3", modele = { "models/props_vehicles/tire001c_car.mdl" }, pos = Vector(-8044, 8623.7, 29.5), ang = Angle(90, 0, 0) },
	{ id = "pneu4", modele = { "models/props_vehicles/tire001c_car.mdl" }, pos = Vector(-8044, 8623.7, 38.1), ang = Angle(90, 0, 0) },
	{ id = "pneu5", modele = { "models/props_vehicles/tire001c_car.mdl" }, pos = Vector(-8012, 8623.7, 12.3), ang = Angle(90, 0, 0) },
	{ id = "pneu6", modele = { "models/props_vehicles/tire001c_car.mdl" }, pos = Vector(-8012, 8623.7, 20.9), ang = Angle(90, 0, 0) },
	{ id = "pneu7", modele = { "models/props_vehicles/tire001c_car.mdl" }, pos = Vector(-8012, 8623.7, 29.5), ang = Angle(90, 0, 0) },
	{ id = "pneu8", modele = { "models/props_vehicles/tire001c_car.mdl" }, pos = Vector(-8012, 8623.7, 38.1), ang = Angle(90, 0, 0) },
	{ id = "roue1_1", modele = { "models/props_vehicles/carparts_wheel01a.mdl" }, pos = Vector(-7963.8, 8621.5, 13.6), ang = Angle(0, 0, 90) },
	{ id = "roue1_2", modele = { "models/props_vehicles/carparts_wheel01a.mdl" }, pos = Vector(-7963.8, 8621.5, 24.2), ang = Angle(0, 0, 90) },
	{ id = "roue1_3", modele = { "models/props_vehicles/carparts_wheel01a.mdl" }, pos = Vector(-7963.8, 8621.5, 34.8), ang = Angle(0, 0, 90) },
	{ id = "roue1_4", modele = { "models/props_vehicles/carparts_wheel01a.mdl" }, pos = Vector(-7963.8, 8621.5, 45.4), ang = Angle(0, 0, 90) },
	{ id = "roue2_1", modele = { "models/props_vehicles/carparts_wheel01a.mdl" }, pos = Vector(-7921.8, 8621.5, 13.6), ang = Angle(0, 0, 90) },
	{ id = "roue2_2", modele = { "models/props_vehicles/carparts_wheel01a.mdl" }, pos = Vector(-7921.8, 8621.5, 24.2), ang = Angle(0, 0, 90) },
	{ id = "roue2_3", modele = { "models/props_vehicles/carparts_wheel01a.mdl" }, pos = Vector(-7921.8, 8621.5, 34.8), ang = Angle(0, 0, 90) },
	{ id = "roue2_4", modele = { "models/props_vehicles/carparts_wheel01a.mdl" }, pos = Vector(-7921.8, 8621.5, 45.4), ang = Angle(0, 0, 90) },
	{ id = "marquage_x1", modele = { "models/hunter/plates/plate025x8.mdl" }, pos = Vector(-8385, 8053.2, 6.5), ang = Angle(0, 90, 0), materiau = "models/debug/debugwhite", couleur = Color(226, 182, 34), enfoui = true },
	{ id = "marquage_x2", modele = { "models/hunter/plates/plate025x8.mdl" }, pos = Vector(-8385, 8350.8, 6.5), ang = Angle(0, 90, 0), materiau = "models/debug/debugwhite", couleur = Color(226, 182, 34), enfoui = true },
	{ id = "marquage_y1", modele = { "models/hunter/plates/plate025x6.mdl" }, pos = Vector(-8568.8, 8202, 6.6), ang = Angle(0, 0, 0), materiau = "models/debug/debugwhite", couleur = Color(226, 182, 34), enfoui = true },
	{ id = "marquage_y2", modele = { "models/hunter/plates/plate025x6.mdl" }, pos = Vector(-8201.2, 8202, 6.6), ang = Angle(0, 0, 0), materiau = "models/debug/debugwhite", couleur = Color(226, 182, 34), enfoui = true },
	{ id = "soub_sud1", modele = { "models/hunter/plates/plate2x8.mdl" }, pos = Vector(-8358, 7745.8, 55.7), ang = Angle(90, 0, 90), materiau = "models/debug/debugwhite", couleur = Color(52, 55, 60) },
	{ id = "bande_sud1", modele = { "models/hunter/plates/plate025x8.mdl" }, pos = Vector(-8358, 7745.8, 109.6), ang = Angle(90, 0, 90), materiau = "models/debug/debugwhite", couleur = Color(34, 201, 190) },
	{ id = "soub_sud2", modele = { "models/hunter/plates/plate2x3.mdl" }, pos = Vector(-8096.4, 7745.8, 55.7), ang = Angle(90, 0, 90), materiau = "models/debug/debugwhite", couleur = Color(52, 55, 60) },
	{ id = "bande_sud2", modele = { "models/hunter/plates/plate025x3.mdl" }, pos = Vector(-8096.4, 7745.8, 109.6), ang = Angle(90, 0, 90), materiau = "models/debug/debugwhite", couleur = Color(34, 201, 190) },
	{ id = "soub_ouest1", modele = { "models/hunter/plates/plate2x8.mdl" }, pos = Vector(-8678.2, 7946, 55.7), ang = Angle(90, 0, 0), materiau = "models/debug/debugwhite", couleur = Color(52, 55, 60) },
	{ id = "bande_ouest1", modele = { "models/hunter/plates/plate025x8.mdl" }, pos = Vector(-8678.2, 7946, 109.6), ang = Angle(90, 0, 0), materiau = "models/debug/debugwhite", couleur = Color(34, 201, 190) },
	{ id = "soub_ouest2", modele = { "models/hunter/plates/plate2x2.mdl" }, pos = Vector(-8678.2, 8183.9, 55.7), ang = Angle(0, 90, 90), materiau = "models/debug/debugwhite", couleur = Color(52, 55, 60) },
	{ id = "bande_ouest2", modele = { "models/hunter/plates/plate025x2.mdl" }, pos = Vector(-8678.2, 8183.9, 109.6), ang = Angle(90, 0, 0), materiau = "models/debug/debugwhite", couleur = Color(34, 201, 190) },


	{ id = "soub_est_n1", modele = { "models/hunter/plates/plate2x4.mdl" }, pos = Vector(-7717.8, 8136.1, 55.7), ang = Angle(90, 0, 0), materiau = "models/debug/debugwhite", couleur = Color(52, 55, 60) },
	{ id = "bande_est_n1", modele = { "models/hunter/plates/plate025x4.mdl" }, pos = Vector(-7717.8, 8136.1, 109.6), ang = Angle(90, 0, 0), materiau = "models/debug/debugwhite", couleur = Color(34, 201, 190) },
	{ id = "soub_est_ne1", modele = { "models/hunter/plates/plate2x2.mdl" }, pos = Vector(-7717.8, 8577.7, 55.7), ang = Angle(0, 90, 90), materiau = "models/debug/debugwhite", couleur = Color(52, 55, 60) },
	{ id = "bande_est_ne1", modele = { "models/hunter/plates/plate025x2.mdl" }, pos = Vector(-7717.8, 8577.7, 109.6), ang = Angle(90, 0, 0), materiau = "models/debug/debugwhite", couleur = Color(34, 201, 190) },
	{ id = "soub_est_vente1", modele = { "models/hunter/plates/plate2x5.mdl" }, pos = Vector(-7717.8, 7898.9, 55.7), ang = Angle(90, 0, 0), materiau = "models/debug/debugwhite", couleur = Color(52, 55, 60) },
	{ id = "bande_est_vente1", modele = { "models/hunter/plates/plate025x5.mdl" }, pos = Vector(-7717.8, 7898.9, 109.6), ang = Angle(90, 0, 0), materiau = "models/debug/debugwhite", couleur = Color(34, 201, 190) },
	{ id = "gaine_o_ouest", modele = { "models/hunter/plates/plate05x5.mdl" }, pos = Vector(-8533.8, 8202, 126.9), ang = Angle(0, 90, 90), materiau = "models/debug/debugwhite", couleur = Color(172, 34, 30) },
	{ id = "gaine_o_est", modele = { "models/hunter/plates/plate05x5.mdl" }, pos = Vector(-8506.2, 8202, 126.9), ang = Angle(0, 90, 90), materiau = "models/debug/debugwhite", couleur = Color(172, 34, 30) },
	{ id = "gaine_o_sud", modele = { "models/hunter/plates/plate05x5.mdl" }, pos = Vector(-8520, 8188.2, 126.9), ang = Angle(0, 0, 90), materiau = "models/debug/debugwhite", couleur = Color(172, 34, 30) },
	{ id = "gaine_o_nord", modele = { "models/hunter/plates/plate05x5.mdl" }, pos = Vector(-8520, 8215.8, 126.9), ang = Angle(0, 0, 90), materiau = "models/debug/debugwhite", couleur = Color(172, 34, 30) },
	{ id = "gaine_o_chapeau", modele = { "models/hunter/plates/plate05x05.mdl" }, pos = Vector(-8520, 8202, 244), ang = Angle(0, 0, 0), materiau = "models/debug/debugwhite", couleur = Color(52, 55, 60) },
	{ id = "gaine_e_ouest", modele = { "models/hunter/plates/plate05x5.mdl" }, pos = Vector(-8261.8, 8202, 126.9), ang = Angle(0, 90, 90), materiau = "models/debug/debugwhite", couleur = Color(172, 34, 30) },
	{ id = "gaine_e_est", modele = { "models/hunter/plates/plate05x5.mdl" }, pos = Vector(-8234.2, 8202, 126.9), ang = Angle(0, 90, 90), materiau = "models/debug/debugwhite", couleur = Color(172, 34, 30) },
	{ id = "gaine_e_sud", modele = { "models/hunter/plates/plate05x5.mdl" }, pos = Vector(-8248, 8188.2, 126.9), ang = Angle(0, 0, 90), materiau = "models/debug/debugwhite", couleur = Color(172, 34, 30) },
	{ id = "gaine_e_nord", modele = { "models/hunter/plates/plate05x5.mdl" }, pos = Vector(-8248, 8215.8, 126.9), ang = Angle(0, 0, 90), materiau = "models/debug/debugwhite", couleur = Color(172, 34, 30) },
	{ id = "gaine_e_chapeau", modele = { "models/hunter/plates/plate05x05.mdl" }, pos = Vector(-8248, 8202, 244), ang = Angle(0, 0, 0), materiau = "models/debug/debugwhite", couleur = Color(52, 55, 60) },
	{ id = "attente_sieges", modele = { "models/props_trainstation/traincar_seats001.mdl" }, pos = Vector(-8290, 7762.4, 8.3), ang = Angle(0, 90, 0) },
	{ id = "attente_plante", modele = { "models/props_plants/plantairport01.mdl" }, pos = Vector(-8391.7, 7777.9, 8.2), ang = Angle(0, 0, 0) },
	{ id = "poutre1_1", modele = { "models/hunter/blocks/cube025x8x025.mdl" }, pos = Vector(-8507.2, 7901.9, 467.9), ang = Angle(0, 90, 0), materiau = "models/debug/debugwhite", couleur = Color(58, 62, 68) },
	{ id = "poutre1_2", modele = { "models/hunter/blocks/cube025x8x025.mdl" }, pos = Vector(-8127, 7901.9, 467.9), ang = Angle(0, 90, 0), materiau = "models/debug/debugwhite", couleur = Color(58, 62, 68) },
	{ id = "poutre1_3", modele = { "models/hunter/blocks/cube025x4x025.mdl" }, pos = Vector(-7841.7, 7901.9, 467.9), ang = Angle(0, 90, 0), materiau = "models/debug/debugwhite", couleur = Color(58, 62, 68) },
	{ id = "poutre2_1", modele = { "models/hunter/blocks/cube025x8x025.mdl" }, pos = Vector(-8507.2, 8253.9, 467.9), ang = Angle(0, 90, 0), materiau = "models/debug/debugwhite", couleur = Color(58, 62, 68) },
	{ id = "poutre2_2", modele = { "models/hunter/blocks/cube025x8x025.mdl" }, pos = Vector(-8127, 8253.9, 467.9), ang = Angle(0, 90, 0), materiau = "models/debug/debugwhite", couleur = Color(58, 62, 68) },
	{ id = "poutre2_3", modele = { "models/hunter/blocks/cube025x4x025.mdl" }, pos = Vector(-7841.7, 8253.9, 467.9), ang = Angle(0, 90, 0), materiau = "models/debug/debugwhite", couleur = Color(58, 62, 68) },
	{ id = "poutre3_1", modele = { "models/hunter/blocks/cube025x8x025.mdl" }, pos = Vector(-8507.2, 8605.9, 467.9), ang = Angle(0, 90, 0), materiau = "models/debug/debugwhite", couleur = Color(58, 62, 68) },
	{ id = "poutre3_2", modele = { "models/hunter/blocks/cube025x8x025.mdl" }, pos = Vector(-8127, 8605.9, 467.9), ang = Angle(0, 90, 0), materiau = "models/debug/debugwhite", couleur = Color(58, 62, 68) },
	{ id = "poutre3_3", modele = { "models/hunter/blocks/cube025x4x025.mdl" }, pos = Vector(-7841.7, 8605.9, 467.9), ang = Angle(0, 90, 0), materiau = "models/debug/debugwhite", couleur = Color(58, 62, 68) },
}




function AU.AngleAffiche(lecteur)
	return Angle(0, (lecteur or 0) + 90, 90)
end




AU.VitresAtelier = {
	{ centre = Vector(-8005.9, 7887.75, 55.75), normale = Vector(-1, 0, 0), largeur = 286.5, hauteur = 95.5, joints = { 7840, 7935.5 } },
	{ centre = Vector(-7935.9, 8032.8, 55.75), normale = Vector(0, 1, 0), largeur = 143.6, hauteur = 95.5, joints = { -7912.2 } },
}





AU.LettragesAtelier = {
	{ id = "vitrine", pos = Vector(-7960, 8035.2, 70), lecteur = 90, echelle = 0.08, sous_titre = "Espace ventes" },
	{ id = "mur", pos = Vector(-8205, 8639.2, 215), lecteur = 270, echelle = 0.28, sous_titre = "Atelier · Préparation · Carrosserie" },
}



local function decorBureau()
	local t = C.Instances and C.Instances.auto
	if not istable(t) then return end
	t.decor = t.decor or {}
	for i = #t.decor, 1, -1 do if t.decor[i].bureau_ventes or t.decor[i].auto_atelier then table.remove(t.decor, i) end end
	for _, m in ipairs(AU.BureauVentes().meubles) do
		t.decor[#t.decor + 1] = { id = m.id, modele = m.modele, pos = m.pos, ang = m.ang, materiau = m.materiau, couleur = m.couleur, bureau_ventes = true }
	end
	for _, m in ipairs(AU.DecorAtelier) do
		t.decor[#t.decor + 1] = { id = m.id, modele = m.modele, pos = m.pos, ang = m.ang, materiau = m.materiau, couleur = m.couleur,
			enfoui = m.enfoui, auto_atelier = true }
	end
end
decorBureau()





AU.Bonus = {
	[1] = "depart", [9] = "relance:1", [15] = "telephone", [16] = "enseigne", [20] = "contrats", [25] = "auto_stock",
	[35] = "relance:2", [47] = "insigne_vehicule", [49] = "titre_tab", [50] = "legende",
}
AU.NiveauxCles = {
	auto_preparation = 1, auto_essai = 17, auto_exclusif = 34, livraison_vip = 34, salon = 34,
	deux_reparations = 4, peinture = 7, tuning = 10, dessous = 12, luxe = 15,
	reprise = 20, grand_tour = 23, portes_ouvertes = 27, pilote = 30,
	corniche = 37, hypercar = 40, question = 43, edition = 46, nuit = 50,
}

function AU.ConstruireDeblocages(def) return E.ConstruireDeblocages(def, AU.Bonus) end

local function brancher()
	local def = E.Domaines and E.Domaines.auto
	if not def then return end
	local liste, cles = AU.ConstruireDeblocages(def)
	for k, n in pairs(AU.NiveauxCles) do cles[k] = n end
	AU.Deblocages, AU.CleNiveau = liste, cles
	def.debloque = function(_, cle, n)
		local seuil = cles[cle]
		return seuil ~= nil and n >= seuil
	end
end
brancher()
hook.Add("KvnEnt_Domaine", "KvnEnt_Auto", function(id) if id == "auto" then brancher() end end)

