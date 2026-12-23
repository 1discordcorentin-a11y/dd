-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/domaines/logistique/sh_logistique.lua













local E = KvnEntreprises
local C = E.Config
E.Logistique = E.Logistique or {}
local LG = E.Logistique

LG.NET = "kvn_ent_log"
if SERVER then util.AddNetworkString(LG.NET) end


LG.OP = { DECOR = 1, MAJ = 2, SON = 3, CABINE = 4, ALERTE = 5, BRAQUE = 6, CASSE = 7, FIN = 8 }

LG.GENRE = { VEHICULE = 1, PILE = 2, TABLEAU = 3, ZONE = 4, TRANSPALETTE = 5, MARQUAGE = 6 }

LG.MAJ = { VEHICULE = 1, TABLEAU = 2, ZONE = 3, TEINTES = 4, PORTE = 5, TRANSPALETTE = 6, CARISTE = 7, LIVREES = 8 }

LG.VEH = { GARE = 0, ARRIVE = 1, PART = 2, CACHE = 3 }





LG.COULEURS = {
	{ id = "rouge", nom = "rouge", pluriel = "rouges", c = Color(214, 74, 58) },
	{ id = "bleu", nom = "bleu", pluriel = "bleus", c = Color(58, 116, 214) },
	{ id = "vert", nom = "vert", pluriel = "verts", c = Color(64, 160, 92) },
	{ id = "fragile", nom = "fragile", pluriel = "fragiles", c = Color(240, 150, 40) },
	{ id = "lourd", nom = "lourde", pluriel = "lourdes", c = Color(70, 72, 80) },
	{ id = "leger", nom = "légère", pluriel = "légères", c = Color(222, 214, 190) },
	{ id = "froid", nom = "surgelée", pluriel = "surgelées", c = Color(80, 160, 245) },
}
LG.COULEUR = {}
for i, x in ipairs(LG.COULEURS) do LG.COULEUR[x.id] = i x.i = i end










C.Modeles = C.Modeles or {}
C.Modeles.logistique = {
	carton = {
		rouge = { "models/kaven/entreprises/carton_rouge.mdl", "models/props_junk/cardboard_box001a.mdl" },
		bleu = { "models/kaven/entreprises/carton_bleu.mdl", "models/props_junk/cardboard_box002a.mdl" },
		vert = { "models/kaven/entreprises/carton_vert.mdl", "models/props_junk/cardboard_box001b.mdl" },
		fragile = { "models/kaven/entreprises/carton_fragile.mdl", "models/props_junk/cardboard_box001a.mdl" },
	},


	socles = {
		["models/props_junk/cardboard_box001a.mdl"] = 12.3, ["models/props_junk/cardboard_box002a.mdl"] = 12.3,
		["models/props_junk/cardboard_box001b.mdl"] = 13.7, ["models/props_junk/wood_pallet001a.mdl"] = 4.6,
		["models/props_junk/wood_crate002a.mdl"] = 20.3, ["models/props_junk/pushcart01a.mdl"] = 34.1,
		["models/props_wasteland/cargo_container01.mdl"] = 61.4, ["models/props_vehicles/van001a.mdl"] = 34.7,
		["models/props_vehicles/truck001a.mdl"] = 59.6, ["models/props_junk/popcan01a.mdl"] = 3.7,
	},
	carton_haut = 24.8, palette_vide_haut = 8.6,

	carton_teinte = { "models/props_junk/cardboard_box001a.mdl", "models/props_junk/cardboard_box002a.mdl",
		"models/props_junk/cardboard_box001b.mdl" },
	palette_vide = { "models/kaven/entreprises/palette_vide.mdl", "models/props_junk/wood_pallet001a.mdl" },
	palette_chargee = { "models/kaven/entreprises/palette_chargee.mdl", "models/props_junk/wood_crate002a.mdl" },
	transpalette = { "models/kaven/entreprises/transpalette.mdl", "models/props_junk/pushcart01a.mdl" },




	camionnette = {
		{ modele = "models/kaven/entreprises/camionnette_quai.mdl", arriere = 130, plancher = 24, largeur = 70, longueur = 150, coupe = 0 },



		{ modele = "models/lonewolfie/merc_sprinter_swb.mdl", arriere = 126, plancher = 24, largeur = 72, longueur = 140, coupe = 25, bas = 21 },
		{ modele = "models/props_vehicles/van001a.mdl", arriere = 113, plancher = 26, largeur = 70, longueur = 120, coupe = 0, lacet = 90 },
	},
	camion = {
		{ modele = "models/kaven/entreprises/porteur_quai.mdl", arriere = 150, plancher = 44, largeur = 86, longueur = 210, coupe = 0 },
		{ modele = "models/lonewolfie/merc_sprinter_boxtruck.mdl", arriere = 147, plancher = 44, largeur = 86, longueur = 210, coupe = 8 },
		{ modele = "models/props_vehicles/truck001a.mdl", arriere = 121, plancher = 40, largeur = 80, longueur = 160, coupe = 0, lacet = 90 },
	},

	camion_route = { "merc_sprinter_boxtruck_lw", "merc_sprinter_swb_lw" },

	flotte = {
		[0] = { teinte = Color(150, 146, 136), nom = "vieille" },
		[1] = { teinte = Color(236, 238, 240), nom = "neuve" },
		[5] = { teinte = Color(34, 201, 190), nom = "aux couleurs" },
	},

	cargo = { "models/kaven/entreprises/cargo.mdl", "models/props_canal/boat002b.mdl" },
	portique = { "models/kaven/entreprises/portique.mdl" },
	portique_chariot = { "models/kaven/entreprises/portique_chariot.mdl" },
	palonnier = { "models/kaven/entreprises/palonnier.mdl" },
	conteneur = { "models/kaven/entreprises/conteneur.mdl", "models/props_wasteland/cargo_container01.mdl" },

	repere = "models/props_junk/popcan01a.mdl",
	tableau = "models/hunter/plates/plate1x2.mdl",


	sons = {
		recul = "buttons/blip1.wav",
		klaxon = "ambient/alarms/klaxon1.wav",
		portes = "doors/door_metal_medium_close1.wav",
		carton = "physics/cardboard/cardboard_box_impact_hard1.wav",
		carton_prise = "physics/cardboard/cardboard_box_impact_soft2.wav",
		casse = "physics/glass/glass_bottle_break2.wav",
		palette = "physics/wood/wood_box_impact_hard3.wav",
		pompe = "physics/metal/metal_box_impact_soft2.wav",
		affaisse = "physics/metal/metal_solid_impact_soft1.wav",
		frein = "ambient/machines/steam_release_1.wav",
		klaxon_pl = "ambient/alarms/train_horn2.wav",
		verrous = "physics/metal/metal_box_impact_hard2.wav",
		boum = "physics/metal/metal_solid_impact_hard1.wav",
		corne = "ambient/alarms/train_horn_distant1.wav",
		chargement = "physics/wood/wood_crate_impact_hard2.wav",
		signature = "buttons/button14.wav",
		alarme = "ambient/alarms/alarm1.wav",
		moteur = "vehicles/v8/v8_idle_loop1.wav",
	},
}
LG.SONS = {}
LG.SONS_NOM = {}
do
	local noms = {}
	for k in pairs(C.Modeles.logistique.sons) do noms[#noms + 1] = k end
	table.sort(noms)
	for i, k in ipairs(noms) do LG.SONS[k] = i LG.SONS_NOM[i] = k end
end


function LG.Modele(liste) return E.Modele(liste) end


function LG.Socle(m) return C.Modeles.logistique.socles[m or ""] or 0 end


function LG.VehiculeQuai(genre)
	local lignes = C.Modeles.logistique[genre] or {}
	for _, l in ipairs(lignes) do
		if E.ModeleValide(l.modele) then return l end
	end
	return lignes[#lignes]
end





local ROUTE_GARDEE = C.Logistique and C.Logistique.port and C.Logistique.port.route or nil
C.Logistique = {

	poste = { rayon_local = 900, rayon_quai = 1100 },

	zone = 1700,
	porte = 200,
	ecart_porte = 90,



	chrono_quai = 340,





	arrivee = { duree = 4.2 },
	depart = { duree = 3.2 },
	trajet = { approche = 700, lateral = 210, recul = 60, sortie = 900, part_approche = 0.45, part_virage = 0.5 },

	camionnette = {


		duree_ref = 2, chrono = 180, chrono_12 = 165,
		n = { { 1, 8 }, { 4, 10 }, { 12, 12 } },
		vert = 6, fragile = 8, deux_clients = 10,
		piles = { ecart = 270, pas = 78 },
	},

	camion = {
		duree_ref = 1.5, chrono = 240, chrono_semi = 270, chrono_urgent = 210,
		n = 6, n_semi = 8, lourdes = 3, lourdes_semi = 4,
		froid = 16, semi = 19, electrique = 21, cariste = 23, urgent = 25, urgent_part = 0.25,
		froid_n = 2, froid_s = 25,
		poser_s = 0.6,
		bonus_plein = 0.25,
	},

	livraison = {
		duree_ref = 4, chrono_chargement = 200, palettes = 4, volant_s = 10,
		proches = 11500,
		deux_arrets = 29, fragile = 32, semi = 34, toutes = 36,
		limite_fragile = 440,


		vitesse_ref = 380, marge_s = 60, facteur_route = 1.3,
		rayon_zone = 170, garer = 60,
		decharger_s = 2,
		choc_vitesse = 260, choc_part = 1 / 45, degats_part = 0.5,
		abandon_s = 90, abandon_distance = 2500,
		retour_s = 60, retour_rayon = 700,
		parfait_etat = 95, bien_etat = 85,
		prime_risque = 0.4,
	},

	cargo = {





		duree_ref = 2.25, chrono = 360, parfait_base_s = 20, parfait_par_s = 18,
		n = { { 38, 8 }, { 44, 10 }, { 48, 12 } },
		travees = { { 38, 2 }, { 44, 3 }, { 48, 4 } },
		vent = 41, frigo = 45, nuit = 50,
		poids = { 3, 2, 1 },
		gite_par = 0.55,
		gite_parfait = 1, gite_bien = 2, gite_max = 3,
		vitesse = 340, levage_s = 1.6,
		vent_amplitude = 1, vent_tau = 1.4, vent_calme = 0.22,
		cabine_quittee_s = 120,
	},
	braquage = { ouverture_s = 20, distance = 150, zone_floue = 700, rappel_s = 30 },
}





local JAUNE_SOL, VERT_SOL = Color(214, 168, 22), Color(46, 140, 76)
C.Logistique.entrepot_sol = {
	z = 4.3,
	lignes = {
		{ 4512, -3560, 4512, -3186, 4, JAUNE_SOL },
		{ 4508, -3186, 4990, -3186, 4, JAUNE_SOL },
		{ 4420, -3770, 4548, -3770, 4, JAUNE_SOL },
		{ 4548, -3772, 4548, -3640, 4, JAUNE_SOL },
		{ 4550, -3640, 4420, -3640, 4, JAUNE_SOL },
		{ 4420, -3638, 4420, -3772, 4, JAUNE_SOL },
		{ 4902, -3776, 4902, -3680, 4, VERT_SOL },
		{ 4962, -3776, 4962, -3680, 4, VERT_SOL },
	},
	hachures = {
		{ 4426, -3764, 4542, -3646 },
		{ 4568, -3784, 4796, -3770 },
	},

	lampe = "models/kaven/entreprises/lampe_halle.mdl",
	lampes = { Vector(4551, -3432, 401), Vector(4744, -3432, 401), Vector(4937, -3432, 401) },
}







local SORTIE_PORT = { Vector(7050, -4000, 0), Vector(7050, -2900, 0) }







C.Logistique.postes = {
	log_hangar5 = { cote = 1, porte = 206, sortie = SORTIE_PORT, route = -1, deux_sens = true },
	log_hangar5_repli_1 = { cote = -1, porte = 198, sortie = SORTIE_PORT, route = -1, deux_sens = true },
	log_hangar5_repli_2 = { cote = -1, porte = 198, sortie = SORTIE_PORT, route = -1, deux_sens = true },
}


C.Logistique.clients = {
	{ id = "mcdo", nom = "McDonald's", phrase = "Pile à l'heure, merci !", contenu = "Emballages et sauces" },
	{ id = "motel", nom = "Motel", phrase = "Parfait, on range tout ça.", contenu = "Linge propre" },
	{ id = "hopital", nom = "Hôpital", phrase = "Merci, c'était urgent.", contenu = "Matériel médical" },
	{ id = "superette", nom = "Supérette de la station", phrase = "Les rayons étaient vides, tu nous sauves.", contenu = "Épicerie" },
	{ id = "garage", nom = "Garage du dépanneur", phrase = "Nickel, les pièces sont là.", contenu = "Pièces auto" },
	{ id = "gare", nom = "Gare routière", phrase = "Ça part dans le car de 18 h.", contenu = "Colis" },
	{ id = "bar", nom = "Bar", phrase = "Ce soir, on ne manquera de rien.", contenu = "Boissons" },
	{ id = "chantier", nom = "Le Chantier", phrase = "Les gars attendaient ça.", contenu = "Outillage" },
	{ id = "palace", nom = "Hôtel Castelmar", phrase = "Le palace vous remercie.", contenu = "Linge et produits d'accueil" },
	{ id = "brasserie", nom = "Brasserie des Palais", phrase = "Tout est là, merci beaucoup.", contenu = "Vins et fûts" },
	{ id = "casino", nom = "Casino", phrase = "Discret et rapide, c'est ce qu'on aime.", contenu = "Jetons et cartes" },
	{ id = "concession", nom = "Concession", phrase = "Parfait pour l'atelier.", contenu = "Pneus" },
}

C.Logistique.signees = {
	{ id = "mairie", nom = "Mairie de Rockford", phrase = "La mairie note votre sérieux.", contenu = "Urnes et dossiers" },
	{ id = "capital", nom = "Kaven Capital", phrase = "Excellent travail, comme toujours.", contenu = "Archives" },
	{ id = "banque", nom = "Banque de Rockford", phrase = "Tout est compté, merci.", contenu = "Coffres vides" },
}









C.Logistique.destinations = {
	{ id = "liv_mcdo", chez = "au McDonald's", type = "mcdo", nom = "McDonald's", pos = Vector(-2680, 7536, 0), lacet = 90, client = "M. Garnier · McDonald's" },
	{ id = "liv_hotel", chez = "à l'Hôtel Castelmar", type = "palace", nom = "Hôtel Castelmar", pos = Vector(8297, -6670, 64), lacet = 90, client = "M. Aubert · Castelmar" },
	{ id = "liv_superette", chez = "à la Supérette de la station", type = "superette", nom = "Supérette de la station", pos = Vector(12272, 6596, 0), lacet = 0, client = "Mme Roux · Supérette" },
	{ id = "liv_motel", chez = "au Motel", type = "motel", nom = "Motel", pos = Vector(9189, -2228, 0), lacet = 0, client = "Mme Lambert · Motel" },
	{ id = "liv_garage", chez = "au Garage du dépanneur", type = "garage", nom = "Garage du dépanneur", pos = Vector(-3586, 4527, 0), lacet = 0, client = "M. Morel · Garage" },
	{ id = "liv_hopital", chez = "à l'Hôpital", type = "hopital", nom = "Hôpital", pos = Vector(-2700, 2833, 0), lacet = 90, parking = true, client = "Mme Vidal · Hôpital" },
	{ id = "liv_gare", chez = "à la Gare routière", type = "gare", nom = "Gare routière", pos = Vector(-11566, 4840, 0), lacet = 90, client = "M. Perrin · Gare" },
	{ id = "liv_palais", chez = "dans la Ruelle des Palais", type = "brasserie", nom = "Ruelle des Palais", pos = Vector(9164, -6480, 72), lacet = 0, client = "M. Fabre · Brasserie" },
	{ id = "liv_bar", chez = "au Bar", type = "bar", nom = "Bar", pos = Vector(-9329, 5669, 0), lacet = 90, client = "Mme Colin · Bar" },
	{ id = "liv_chantier", chez = "au Chantier", type = "chantier", nom = "Le Chantier", pos = Vector(-2166, 6593, 0), lacet = 0, client = "M. Henry · Chantier" },
}


function LG.ClientDe(dest)
	for _, c in ipairs(C.Logistique.clients) do if c.id == dest.type then return c end end
	return C.Logistique.clients[1]
end






C.Logistique.port = {
	navire = Vector(4600, -4560, -229.9), lacet = 0,
	pont = 338.6,
	baies = { 1057.9, 804.3, 550.8, 297.2, -28.7, -282.3, -535.8, -789.4 },
	rangees = { -157.1, -52.4, 52.4, 157.1 },
	conteneur = { long = 239, large = 96, haut = 102 },


	portique = { pos = Vector(4600, -4024, 0), lacet = -90, echelle = 0.9, rail = 950.8, chariot_z = 816.9,
		course = { -216.5, 944.9 }, jambe_terre = Vector(-246.1, 220.5, 0), cables = Vector(51.2, 0, 124), attache = 42.9 },

	escalier = Vector(4855, -3850, 0),


	camera = Vector(4600, -4380, 1180),





	vue = { tangage = 85, cap = -90, fov = 90, du = 48, dv = 34 },

	parc = { y = { -3925, -4045 }, x0 = 3720, pas = 268 },


	brume = 15000, brume_fin = 24000,
	route = ROUTE_GARDEE,
}









LG.Effets = {
	A = { "Diable : +4 % sur tes commandes.", "Transpalette manuel : +4 % sur tes commandes.",
		"Transpalette électrique : tu poses les palettes plus vite, et +4 %.", "Chariot élévateur : +4 % sur tes commandes.",
		"Chariot télescopique : +4 % sur tes commandes." },
	B = { "Camionnettes neuves au quai (fini la vieille), et +4 %.", "Fourgons 20 m³ : +4 % sur tes commandes.",
		"Porteurs 19 t : +4 % sur tes commandes.", "Semi-remorques : +4 % sur tes commandes.",
		"Toute la flotte du quai aux couleurs de la maison, et +4 %." },
	C = { "Étagères : plus de marchandise en stock.", "Racks à palettes.", "Racks hauts.", "Mezzanine.", "Stockage automatisé." },
	stock = "Les cartons et palettes que tu charges sortent de ton stock : sans marchandise, aucun véhicule ne vient.",
}




function LG.Palier(ent, ligne)
	local m = istable(ent) and ent.materiel
	return math.Clamp(math.floor(tonumber(m and m[ligne]) or 0), 0, 5)
end


function LG.ParNiveau(t, niveau)
	local v = t[1] and t[1][2]
	for _, l in ipairs(t) do if niveau >= l[1] then v = l[2] end end
	return v
end


function LG.TeinteFlotte(palier)
	local F = C.Modeles.logistique.flotte
	local t = F[0]
	for p = 0, palier do if F[p] then t = F[p] end end
	return t
end





function LG.Repere(quai, profondeur)
	local a = math.rad(quai.lacet or 0)
	local avant = Vector(math.cos(a), math.sin(a), 0)
	local droite = Vector(math.sin(a), -math.cos(a), 0)
	local arriere = avant * -1
	local p = quai.pos
	local prof = profondeur or 620
	return {
		pos = p, avant = avant, arriere = arriere, droite = droite, lacet = quai.lacet or 0,
		pile1 = p + arriere * prof + droite * 90,
		pile2 = p + arriere * prof - droite * 90,
		tableau = p + arriere * (prof - 220) + droite * 230,
	}
end



function LG.Quai(def)
	local q = def.quais[1]
	local r = LG.Repere(q, def.profondeur)
	local P = C.Logistique.postes[def.id] or {}
	local cote = P.cote or 1
	local CL = C.Logistique
	local porte = q.pos + r.arriere * (P.porte or CL.porte)
	local arriere = porte + r.avant * CL.ecart_porte
	local cotev = r.droite * cote
	local ecart, pas = P.ecart or CL.camionnette.piles.ecart, P.pas or CL.camionnette.piles.pas
	return {
		id = def.id, lacet = r.lacet, avant = r.avant, droite = r.droite, cote = cotev, z = q.pos.z, ecart = ecart, pas = pas,
		quai = q.pos, porte = porte, arriere = arriere,

		chrono = arriere + r.avant * CL.chrono_quai,

		zone = arriere + r.avant * 110 + cotev * (ecart + 80),


		tableau = arriere - r.avant * 20 - cotev * 150,
		tableau_lacet = math.deg(math.atan2(cotev.y, cotev.x)),

		transpalette = porte + r.avant * 40 - cotev * 150,
	}
end


function LG.Pile(Q, k)
	return Q.arriere + Q.avant * 70 + Q.cote * (Q.ecart + (k - 1) * Q.pas)
end


function LG.PaletteSol(Q, k)
	local col, rang = (k - 1) % 4, math.floor((k - 1) / 4)
	return Q.arriere + Q.avant * (60 + rang * 70) + Q.cote * (Q.ecart - 30 + col * 62)
end




LG.LIVREES_PAL_S, LG.LIVREES_PAS_S, LG.LIVREES_MARCHE = 0.9, 0.55, 80
function LG.LivreesTemps(n, dist, i)
	if i then return 0.4 + (i - 1) * LG.LIVREES_PAS_S end
	local pal = 0.4 + (n - 1) * LG.LIVREES_PAS_S + LG.LIVREES_PAL_S
	local cli = dist and (0.6 + dist / LG.LIVREES_MARCHE) or 0
	return math.max(pal, cli) + 0.4
end






function LG.TrajetPose(cx, cy, ax, ay, sx, sy, part, p, T)
	T = T or C.Logistique.trajet
	local deg = math.deg
	if T.droit then


		local nez = deg(math.atan2(ay, ax))
		if not part then
			local u = 1 - p
			u = u * u * (3 - 2 * u)
			return cx + ax * T.droit * u, cy + ay * T.droit * u, nez, 1
		end
		local u = p * p
		return cx + ax * T.droit * u, cy + ay * T.droit * u, nez, 1
	end
	local kx, ky = cx + ax * T.recul, cy + ay * T.recul
	if not part then
		local f = T.part_approche
		local bx, by = kx - sx * T.lateral, ky - sy * T.lateral
		if p < f then

			local u = p / f
			u = 1 - (1 - u) * (1 - u)
			local x0, y0 = kx + sx * T.approche, ky + sy * T.approche
			return x0 + (bx - x0) * u, y0 + (by - y0) * u, deg(math.atan2(-sy, -sx)), 1
		end

		local u = (p - f) / (1 - f)
		u = u * u * (3 - 2 * u)
		local a, b, c = (1 - u) * (1 - u), 2 * (1 - u) * u, u * u
		local x, y = a * bx + b * kx + c * cx, a * by + b * ky + c * cy
		local dx, dy = 2 * (1 - u) * (kx - bx) + 2 * u * (cx - kx), 2 * (1 - u) * (ky - by) + 2 * u * (cy - ky)
		if dx * dx + dy * dy < 1e-6 then dx, dy = -ax, -ay end
		return x, y, deg(math.atan2(-dy, -dx)), 1
	end

	local ex, ey = kx + sx * T.lateral, ky + sy * T.lateral
	local f = T.part_virage
	if p < f then
		local u = p / f
		u = u * u * (3 - 2 * u)
		local a, b, c = (1 - u) * (1 - u), 2 * (1 - u) * u, u * u
		local x, y = a * cx + b * kx + c * ex, a * cy + b * ky + c * ey
		local dx, dy = 2 * (1 - u) * (kx - cx) + 2 * u * (ex - kx), 2 * (1 - u) * (ky - cy) + 2 * u * (ey - ky)
		if dx * dx + dy * dy < 1e-6 then dx, dy = ax, ay end
		return x, y, deg(math.atan2(dy, dx)), 1
	end
	local u = (p - f) / (1 - f)
	return ex + sx * T.sortie * u * u, ey + sy * T.sortie * u * u, deg(math.atan2(sy, sx)), 1
end


function LG.Route(def, Q)
	local P = C.Logistique.postes[def.id] or {}
	local r = P.route or 1
	return Q.droite.x * r, Q.droite.y * r
end


function LG.Trajet(def)
	local P = C.Logistique.postes[def.id] or {}
	local T = {}
	for k, v in pairs(C.Logistique.trajet) do T[k] = v end
	for k, v in pairs(P.trajet or {}) do T[k] = v end
	return T
end



function LG.PlaceVehicule(Q, l, demiLong)
	local pos = Q.arriere + Q.avant * (demiLong or 140)
	return Vector(pos.x, pos.y, Q.z), Angle(0, Q.lacet - 90 + (l and l.lacet or 0), 0)
end



function LG.Places(Q, l, n, colonnes, couches, pas, h)
	local out = {}
	local fond = Q.arriere + Q.avant * (l.longueur - pas / 2)
	local larg = l.largeur / colonnes
	local i = 0
	local rang = 0
	while i < n do
		for couche = 0, couches - 1 do
			for c = 1, colonnes do
				i = i + 1
				if i > n then break end
				local lat = (c - (colonnes + 1) / 2) * larg
				local p = fond - Q.avant * (rang * pas) + Q.droite * lat
				out[i] = { pos = Vector(p.x, p.y, Q.z + l.plancher + couche * h), ang = Angle(0, Q.lacet, 0) }
			end
			if i > n then break end
		end
		rang = rang + 1
	end
	return out
end



LG.Cargo = LG.Cargo or {}
local CG = LG.Cargo

CG.MODE = { AUCUN = 0, CABINE = 1, DEHORS = 2, DEPART = 3 }
CG.MODE_AUCUN, CG.MODE_CABINE, CG.MODE_DEHORS, CG.MODE_DEPART = 0, 1, 2, 3
CG.ACTION = { PRISE = 1, POSE = 2, RETOUR = 3 }


function CG.Place(b, r, t)
	local P = C.Logistique.port
	local a = math.rad(P.lacet)
	local x, y = P.baies[b], P.rangees[r]
	local c, s = math.cos(a), math.sin(a)
	local z = P.navire.z + P.pont + ((t or 1) - 1) * P.conteneur.haut
	return Vector(P.navire.x + x * c - y * s, P.navire.y + x * s + y * c, z)
end


function CG.Parc(k)
	local P = C.Logistique.port.parc
	local rang = k > 8 and 2 or 1
	local i = (k - 1) % 8
	return Vector(P.x0 + i * P.pas, P.y[rang], 0)
end




local function catmull(l, n, i, f, c)
	local j0, j1, j2, j3 = math.max(i - 1, 0), i, math.min(i + 1, n - 1), math.min(i + 2, n - 1)
	local p0, p1, p2, p3 = l[j0 * 3 + c], l[j1 * 3 + c], l[j2 * 3 + c], l[j3 * 3 + c]
	local f2 = f * f
	return 0.5 * (2 * p1 + (p2 - p0) * f + (2 * p0 - 5 * p1 + 4 * p2 - p3) * f2 + (3 * p1 - p0 - 3 * p2 + p3) * f2 * f)
end



function CG.PoseRoute(liste, t)
	local n = #liste / 3
	if n < 2 then return liste[1], liste[2], liste[3], 0 end
	local dt = C.Logistique.port.route.dt
	local u = math.Clamp(t / dt, 0, n - 1)
	local i = math.min(math.floor(u), n - 2)
	local f = u - i
	local vx = (liste[(i + 1) * 3 + 1] - liste[i * 3 + 1]) / dt
	local vy = (liste[(i + 1) * 3 + 2] - liste[i * 3 + 2]) / dt
	return catmull(liste, n, i, f, 1), catmull(liste, n, i, f, 2), catmull(liste, n, i, f, 3), math.sqrt(vx * vx + vy * vy)
end


function CG.DureeRoute(liste) return (#liste / 3 - 1) * C.Logistique.port.route.dt end


function CG.Baies(n)
	if n <= 2 then return { 4, 5 } end
	if n == 3 then return { 3, 4, 5 } end
	return { 2, 3, 5, 6 }
end


local BASE
function CG.BaseVue()
	if BASE then return BASE end
	local V = C.Logistique.port.vue
	local p, y = math.rad(V.tangage), math.rad(V.cap)
	BASE = {
		F = Vector(math.cos(p) * math.cos(y), math.cos(p) * math.sin(y), -math.sin(p)),
		R = Vector(math.sin(y), -math.cos(y), 0),
		U = Vector(math.sin(p) * math.cos(y), math.sin(p) * math.sin(y), math.cos(p)),

		tanV = math.tan(math.rad(V.fov / 2)) * 0.75,
	}
	return BASE
end



function CG.DirCabine(p, y)
	local V = C.Logistique.port.vue
	local B = CG.BaseVue()
	local du = math.rad(math.Clamp(math.NormalizeAngle(y - V.cap), -V.du, V.du))
	local dv = math.rad(math.Clamp(math.NormalizeAngle(p), -V.dv, V.dv))
	local a, b = math.tan(du), math.tan(dv)
	local d = Vector(B.F.x - a * B.R.x - b * B.U.x, B.F.y - a * B.R.y - b * B.U.y, B.F.z - a * B.R.z - b * B.U.z)
	return d:GetNormalized()
end


function CG.AnglesCabine(d)
	local V = C.Logistique.port.vue
	local B = CG.BaseVue()
	local f = d.x * B.F.x + d.y * B.F.y + d.z * B.F.z
	local r = d.x * B.R.x + d.y * B.R.y + d.z * B.R.z
	local u = d.x * B.U.x + d.y * B.U.y + d.z * B.U.z
	return math.deg(math.atan(-u / f)), V.cap + math.deg(math.atan(-r / f))
end


function CG.Gite(pont)
	local P = C.Logistique.port
	local m = 0
	for cle, w in pairs(pont) do
		local _, r = string.match(cle, "^(%d+):(%d+)")
		local y = P.rangees[tonumber(r) or 1] / 104.7
		m = m + (tonumber(w) or 0) * y
	end
	return m * C.Logistique.cargo.gite_par
end







function CG.Viser(o, d, etat)
	if not (o and d) then return nil end
	local P = C.Logistique.port
	local L, W, H = P.conteneur.long, P.conteneur.large, P.conteneur.haut
	local meilleur, bt, bk
	local function garder(t, genre, k)
		if not bt or t < bt then meilleur, bt, bk = genre, t, k end
	end

	local function boite(cx, cy, z0, z1, genre, k)
		local mn = { cx - L / 2, cy - W / 2, z0 }
		local mx = { cx + L / 2, cy + W / 2, z1 }
		local oo, dd = { o.x, o.y, o.z }, { d.x, d.y, d.z }
		local t0, t1 = 0, 1e6
		for ax = 1, 3 do
			if math.abs(dd[ax]) < 1e-9 then
				if oo[ax] < mn[ax] or oo[ax] > mx[ax] then return end
			else
				local a, b = (mn[ax] - oo[ax]) / dd[ax], (mx[ax] - oo[ax]) / dd[ax]
				if a > b then a, b = b, a end
				t0, t1 = math.max(t0, a), math.min(t1, b)
				if t0 > t1 then return end
			end
		end
		garder(t0, genre, k)
	end

	local function dessus(cx, cy, z, genre, k)
		if math.abs(d.z) < 1e-9 then return end
		local t = (z - o.z) / d.z
		if t <= 0 then return end
		local x, y = o.x + d.x * t, o.y + d.y * t
		if math.abs(x - cx) <= L / 2 and math.abs(y - cy) <= W / 2 then garder(t, genre, k) end
	end

	for k, la in pairs(etat.parc or {}) do
		if la then
			local p = CG.Parc(k)
			boite(p.x, p.y, p.z, p.z + H, "parc", k)
		end
	end
	for _, b in ipairs(etat.baies or {}) do
		for r = 1, #P.rangees do
			for t = 1, 2 do
				if etat.pont[b .. ":" .. r .. ":" .. t] then
					local p = CG.Place(b, r, t)
					boite(p.x, p.y, p.z, p.z + H, "pont", b .. ":" .. r .. ":" .. t)
				end
			end
		end
	end
	if not etat.tient then

		if meilleur == "pont" then
			local b, r, t = string.match(bk, "^(%d+):(%d+):(%d+)$")
			if t == "1" and etat.pont[b .. ":" .. r .. ":2"] then bk = b .. ":" .. r .. ":2" end
		end
		if meilleur then return meilleur, bk end
		return nil
	end

	local vu, tvu = meilleur, bt
	meilleur, bt, bk = nil, nil, nil
	for _, b in ipairs(etat.baies or {}) do
		for r = 1, #P.rangees do
			local t
			if not etat.pont[b .. ":" .. r .. ":1"] then t = 1 elseif not etat.pont[b .. ":" .. r .. ":2"] then t = 2 end
			if t then
				local p = CG.Place(b, r, t)
				dessus(p.x, p.y, p.z, "place", b .. ":" .. r .. ":" .. t)
			end
		end
	end
	if etat.origine then
		local p = CG.Parc(etat.origine)
		dessus(p.x, p.y, p.z, "retour", etat.origine)
	end

	if vu and tvu and bt and tvu < bt - 1 and vu == "pont" then return nil end
	return meilleur, bk
end



function CG.Permis(etat, cle, w, frigo, prises)
	local b, r, t = string.match(cle or "", "^(%d+):(%d+):(%d+)$")
	t = tonumber(t)
	if not t then return false, "Vise une place du pont" end
	if etat.pont[cle] then return false, "Cette place est prise" end
	if t == 2 then
		local dessous = etat.pont[b .. ":" .. r .. ":1"]
		if not dessous then return false, "Pose d'abord sur le pont" end
		if (tonumber(dessous) or 0) < w then return false, "Les lourds en bas" end
	end
	if frigo and not (prises and prises[b .. ":" .. r]) then return false, "Les frigos vont sur une prise bleue" end
	return true
end





LG.EnCabine = LG.EnCabine or {}
local GARDER = bit.bor(IN_ATTACK or 1, IN_ATTACK2 or 2048, IN_USE or 32, IN_RELOAD or 8192)


function LG.BornerVue(p, y)
	local V = C.Logistique.port.vue
	local d = math.NormalizeAngle(y - V.cap)
	return math.Clamp(math.NormalizeAngle(p), -V.dv, V.dv), V.cap + math.Clamp(d, -V.du, V.du)
end

function LG.CommandeCabine(ply, cmd)
	if not LG.EnCabine[ply] then return end
	cmd:ClearMovement()
	cmd:SetButtons(bit.band(cmd:GetButtons(), GARDER))

	if cmd.GetViewAngles then
		local a = cmd:GetViewAngles()
		local p, y = LG.BornerVue(a.p, a.y)
		if p ~= a.p or math.abs(math.NormalizeAngle(y - a.y)) > 0.01 then
			a.p, a.y = p, y
			cmd:SetViewAngles(a)
		end
	end
end
function LG.CrochetCabine()
	if next(LG.EnCabine) then
		hook.Add("StartCommand", "KvnEnt_LogCabine", LG.CommandeCabine)
	else
		hook.Remove("StartCommand", "KvnEnt_LogCabine")
	end
end




LG.Bonus = {
	[1] = "depart", [9] = "relance:1", [15] = "telephone", [17] = "enseigne", [20] = "contrats", [25] = "auto_stock",
	[35] = "relance:2", [47] = "insigne_vehicule", [49] = "titre_tab", [50] = "legende",
}

function LG.ConstruireDeblocages(def) return E.ConstruireDeblocages(def, LG.Bonus) end

local function brancher()
	local def = E.Domaines and E.Domaines.logistique
	if not def then return end
	local liste, cles = LG.ConstruireDeblocages(def)
	LG.Deblocages, LG.CleNiveau = liste, cles
	def.debloque = function(_, cle, n)
		local seuil = cles[cle]
		return seuil ~= nil and n >= seuil
	end
end
brancher()
hook.Add("KvnEnt_Domaine", "KvnEnt_Logistique", function(id) if id == "logistique" then brancher() end end)

