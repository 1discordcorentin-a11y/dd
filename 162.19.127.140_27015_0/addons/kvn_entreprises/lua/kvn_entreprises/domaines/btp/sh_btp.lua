-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/domaines/btp/sh_btp.lua











local E = KvnEntreprises
local C = E.Config
E.BTP = E.BTP or {}
local BT = E.BTP

BT.NET = "kvn_ent_btp"
if SERVER then util.AddNetworkString(BT.NET) end

BT.OP = { DEBUT = 1, FIN = 2, ANIM = 3, EFFET = 4, RYTHME = 5, PEINTURE = 6, GRUE = 7, CHANTIERS = 8, POSE = 9,
	ANNONCE = 10, CASSE = 11, TOURNER = 12, VUE = 13, SOUVENIR = 14 }
BT.GENRE = { PETIT = 1, RENO = 2, TROIS = 3, GRAND = 4 }


BT.CMD = { petit = "btp_petit", reno = "btp_reno", trois = "btp_trois", grand = "btp_grand" }






C.Modeles = C.Modeles or {}
local K = "models/kaven/entreprises/"
C.Modeles.btp = {

	gravats = { K .. "gravats.mdl", "models/props_debris/concrete_chunk03a.mdl" },
	morceau = { "models/props_debris/concrete_chunk03a.mdl" },
	benne = { K .. "benne_chantier.mdl", "models/props_junk/trashdumpster01a.mdl" },
	brouette = { "models/props_junk/wheebarrow01a.mdl", "models/props_junk/pushcart01a.mdl" },
	pelle = { "models/props_junk/shovel01a.mdl" },
	heras = { K .. "barriere_heras.mdl", "models/props_wasteland/barricade002a.mdl" },
	cone = { "models/props_junk/trafficcone001a.mdl" },
	parpaing = { "models/props_junk/cinderblock01a.mdl" },
	palette = { "models/props_junk/wood_pallet001a.mdl" },
	muret_abime = { K .. "muret_abime.mdl", "models/props_debris/concrete_wall01a.mdl" },
	muret_repare = { K .. "muret_repare.mdl", "models/props_c17/concrete_barrier001a.mdl" },
	panneau = { "models/props_c17/signpole001.mdl" },

	cliente = { "models/player/group01/female_01.mdl", "models/player/group01/female_02.mdl", "models/player/group01/female_04.mdl",
		"models/player/group01/female_06.mdl" },
	perforateur = { K .. "perceuse.mdl", "models/props_c17/tools_wrench01a.mdl" },
	kit = { K .. "kit_peinture.mdl", "models/props_junk/metal_paintcan001a.mdl" },
	pot = { "models/props_junk/metal_paintcan001a.mdl" },
	escabeau = { K .. "escabeau.mdl", "models/props_c17/furnituretable001a.mdl" },
	nuancier = { K .. "nuancier_mural.mdl", "models/props_lab/clipboard.mdl" },
	lame = { K .. "lame_parquet.mdl", "models/hunter/plates/plate025x1.mdl" },
	carreau = { K .. "carreau.mdl", "models/hunter/plates/plate025x025.mdl" },
	raccord = { "models/props_pipes/valve003.mdl", "models/props_pipes/valve001.mdl" },
	vanne = { "models/props_pipes/valvewheel002a.mdl", "models/props_pipes/valvewheel001.mdl" },
	porte = { "models/props_c17/door01_left.mdl" },
	repere = { "models/hunter/blocks/cube025x025x025.mdl" },

	tableau = { "models/props_wasteland/controlroom_desk001b.mdl", "models/hunter/plates/plate1x2.mdl" },
	ouvriers = { "models/player/group03/male_02.mdl", "models/player/group03/male_04.mdl", "models/player/group03/male_06.mdl",
		"models/player/group03/male_07.mdl", "models/player/group03/male_09.mdl", "models/player/group03/female_02.mdl" },
	inspecteur = { "models/player/breen.mdl", "models/player/group01/male_07.mdl" },
	toupie = { K .. "toupie_beton.mdl", "models/props_wasteland/laundry_washer001a.mdl" },
	fuite = { "models/props_pipes/valvewheel002a.mdl" },
	garde_corps = { "models/props_c17/handrail04_long.mdl" },
	escabeau_chantier = { K .. "escabeau.mdl", "models/props_c17/furnituretable001a.mdl" },
	touret = { "models/props_c17/pulleywheels_large01.mdl" },
	echelle = { "models/props_c17/metalladder001.mdl" },

	grue_porteur = { K .. "grue_porteur.mdl" },
	grue_tourelle = { K .. "grue_tourelle.mdl" },
	grue_crochet = { K .. "grue_crochet.mdl" },
	cabine = { "models/hunter/blocks/cube025x025x025.mdl" },
	public = { "models/player/group01/male_01.mdl", "models/player/group01/female_03.mdl", "models/player/group01/male_05.mdl",
		"models/player/group01/female_05.mdl" },
	ruban = { "models/props_junk/trafficcone001a.mdl" },


	ruban_modele = { K .. "ruban_inauguration.mdl" },
	plaque = { K .. "plaque_inauguration.mdl" },


	projecteur = { "models/props_c17/light_floodlight02_off.mdl" },


	sons = {
		pelletee = "physics/concrete/rock_impact_soft2.wav", jette = "physics/concrete/concrete_impact_soft3.wav",
		benne = "physics/concrete/concrete_break2.wav", benne2 = "physics/metal/metal_box_impact_hard1.wav",
		brouette = "physics/metal/metal_box_impact_soft2.wav", prise = "physics/metal/metal_solid_impact_soft1.wav",
		grince = "physics/metal/metal_solid_strain3.wav", cale = "physics/metal/metal_box_impact_hard3.wav",
		marteau = "physics/metal/metal_solid_impact_hard5.wav", sourd = "physics/metal/metal_sheet_impact_soft2.wav",
		parpaing = "physics/concrete/concrete_block_impact_hard1.wav", travers = "physics/concrete/concrete_block_impact_hard3.wav",
		muret = "physics/concrete/concrete_break3.wav", rubalise = "physics/cardboard/cardboard_box_impact_soft2.wav",
		perfo = "npc/manhack/grind2.wav", eclats = "physics/concrete/concrete_impact_hard2.wav",
		enduit = "physics/flesh/flesh_squishy_impact_hard2.wav", rouleau = "physics/cardboard/cardboard_box_impact_soft1.wav",
		lame = "physics/wood/wood_plank_impact_hard1.wav", jour = "physics/wood/wood_plank_impact_soft2.wav",
		carreau = "physics/concrete/concrete_impact_hard1.wav", raccord = "physics/metal/metal_solid_impact_soft3.wav",
		eau = "ambient/water/water_spray1.wav", porte = "doors/door_metal_thin_open1.wav", etoile = "garrysmod/ui_click.wav",
		moteur = "ambient/machines/thumper_startup1.wav", vanne = "doors/door_metal_rusty_move1.wav", alarme = "ambient/alarms/klaxon1.wav",
		grue_moteur = "vehicles/airboat/fan_motor_start1.wav", grue_tourne = "vehicles/crane/crane_creak2.wav",
		grue_accroche = "vehicles/crane/crane_magnet_grab.wav", grue_lache = "vehicles/crane/crane_magnet_release.wav",
		grue_grince = "vehicles/crane/crane_creak4.wav", boulons = "physics/metal/metal_box_impact_hard2.wav",
		refus = "physics/metal/metal_sheet_impact_hard2.wav", ciseaux = "buttons/lightswitch2.wav",
		bravo = { "vo/coast/odessa/male01/nlo_cheer01.wav", "vo/coast/odessa/female01/nlo_cheer02.wav",
			"vo/coast/odessa/male01/nlo_cheer03.wav", "vo/coast/odessa/female01/nlo_cheer01.wav" },
		fanfare = "garrysmod/save_load2.wav", eclairage = "buttons/lightswitch2.wav",
	},

	vehicules_perso = {
		{ niveau = 1, nom = "Utilitaire", classes = { "merc_sprinter_openchassis", "merc_sprinter_swb_lw" } },
		{ niveau = 10, nom = "Pick-up", classes = { "kvn_gign_f150", "merc_sprinter_boxtruck_lw" } },
		{ niveau = 20, nom = "4x4", classes = { "kvn_gign_lc200", "mer_g65" } },
		{ niveau = 30, nom = "SUV premium", classes = { "mer_g65", "bmw_340itdm" } },
		{ niveau = 40, nom = "Voiture de luxe", classes = { "ctv_rr_cullinan", "r4_bentayga" } },
	},
}
local M = C.Modeles.btp



BT.Echelles = { lame = 1.5 }


function BT.M(cle) return E.Modele(M[cle], true) end


function BT.MPresent(cle)
	for _, m in ipairs(M[cle] or {}) do if E.ModeleValide(m) then return m end end
	return nil
end




C.BTP = {
	petit = {



		pelletees = 4,
		brouettes = { [1] = 3, [11] = 4 },
		evacuer = 1,
		pelle = { periode = 1.0, fenetre = { [0] = 0.30, 0.30, 0.31, 0.32, 0.38, 0.40 } },
		parfait_ratees = 1,


		benne = { [0] = 280, 280, 220, 220, 220, 220 },
		barrieres = 4, coups = 3,
		double = { brouettes = 1, barrieres = 2 },
		relever = { [0] = 1.5, 1.4, 1.3, 1.2, 1.1, 1.0 },
		relever_ecart = 40,
		marteau = { periode = 1.15, fenetre = { [0] = 0.25, 0.25, 0.26, 0.27, 0.33, 0.34 } },
		rangs = { [1] = 2, [11] = 3 }, par_rang = 4, en_main = 4,
		mortier = { periode = 1.3, fenetre = { [0] = 0.24, 0.24, 0.25, 0.26, 0.33, 0.34 } },

		parfait_s = { [1] = 70, [11] = 85 }, bien_s = { [1] = 110, [11] = 130 },



		rate_defauts = 3, rate_part = 1 / 3,
		rayon_site = 900,
	},
	reno = {
		fissures = 6, casser = { [0] = 1.0, 0.95, 0.9, 0.85, 0.8, 0.75 },
		trous = 4, reboucher = { [0] = 1.2, 1.1, 1.0, 0.95, 0.9, 0.85 },


		rouleau = { [0] = 11, 11.5, 12, 13, 14, 15 },
		charge = 0.4,
		couvert = 0.97,
		lames = { [13] = 8, [24] = 10 }, carreaux = 8,
		lame = { periode = 1.25, fenetre = { [0] = 0.24, 0.24, 0.25, 0.26, 0.32, 0.33 } },


		raccords = 3, travail_s = 165, presse_s = 135, rayon = 330,
	},
	trois = {
		chantiers = 3, chrono = 420,
		vitesse = 0.5,

		mult = { juste = 2.0, chef = 1.5, autre = 1.0, interim = 0.85, interim_juste = 1.6 },


		coup_main_tenir = 2, coup_main_pct = 12, coup_main_s = 12,
		grades = { 1, 1.25, 1.5 },
		incidents = { [26] = 2, [29] = 3 }, incident_a = { 25, 55, 75 },


		incident_tenir = 3, incident_oubli_s = 75, parfait_incident_s = 60, parfait_s = 270,
		ecart = { [26] = 5200, [34] = 9000 },
	},
	grand = {





		chrono = 480, parfait_s = 165, bien_refus = 2,
		finitions = 3, finir = { [0] = 1.5, 1.45, 1.4, 1.3, 1.2, 1.1 },
		pivote = { [0] = 38, 42, 46, 50, 58, 70 },
		saisir_deg = 7, poser_deg = 4, calme_deg = 2.5,

		inertie = { doux = 24, gain = 0.4, max = 14 },

		hauteur = { haut = 15, bas = 55, poser = 0.8, cogner = 0.6, cogner_vitesse = 14 },


		public_s = 1200, public_cede_s = 600,

		presence_s = 60, bonus_joueur = 0.04, joueurs_max = 15, rayon_public = 1400,
	},
}
























BT.Petits = {
	{ id = "pc_mairie", nom = "Parvis de la mairie", genre = "barriere", pos = Vector(-7008, 2650, 8), cote = 0,
		aire = { -7633, 2525, -6383, 2775 },
		client = "Mairie de Rockford", phrase = "Le parvis est de nouveau impeccable, merci !" },
	{ id = "pc_quai", nom = "Quai nord du port", genre = "gravats", pos = Vector(3025, -4062, 0), cote = 0,
		aire = { 2600, -4250, 3550, -3875 },
		client = "Port de Rockford", phrase = "Le quai est dégagé, les camions peuvent charger !" },
	{ id = "pc_hopital", nom = "Parking de l'hôpital", genre = "gravats", pos = Vector(-3981, 2010, 0), cote = 0,
		aire = { -4481, 1615, -3481, 2472 },
		client = "Hôpital de Rockford", phrase = "Merci, le parking des urgences est dégagé !" },
	{ id = "pc_gare", nom = "Parvis de la gare routière", genre = "barriere", pos = Vector(-11675, 6450, 0), cote = 0,
		aire = { -11950, 6225, -11400, 6675 },
		client = "Gare routière", phrase = "Les voyageurs vous disent merci." },
	{ id = "pc_mcdo", nom = "Parking du McDonald's", genre = "gravats", pos = Vector(-2735, 7238, 0), cote = 0,
		aire = { -2960, 6725, -2510, 7750 },
		client = "McDonald's", phrase = "Parfait, le parking rouvre ce soir !" },
	{ id = "pc_villa1", nom = "Allée de la Villa 1", genre = "muret", pos = Vector(12200, 2940, 8), cote = 270, propriete = "Villa 1",
		aire = { 11990, 2625, 12348, 2975 }, decor = { { 11990, 2625, 12348, 2975 }, { 11990, 2975, 12348, 3000 } },
		client = "Propriétaire de la Villa 1", phrase = "Impeccable. Je recommanderai votre entreprise." },
	{ id = "pc_station", nom = "Cour de la station essence", genre = "gravats", pos = Vector(12025, 7938, 8), cote = 0,
		aire = { 11075, 7775, 12975, 8100 },
		client = "Station essence", phrase = "La cour est propre, les livreurs repassent !" },
	{ id = "pc_motel", nom = "Parking du motel", genre = "barriere", pos = Vector(9632, -2467, 0), cote = 0,
		aire = { 8970, -2792, 10369, -2142 },
		client = "Motel", phrase = "Merci, les clients se garent enfin." },



	{ id = "pc_quai_est", nom = "Quai est du port", genre = "gravats", pos = Vector(4350, -4045, 0), cote = 0,
		aire = { 3800, -4200, 4900, -3890 },
		client = "Port de Rockford", phrase = "Le quai est propre, les dockers vous disent merci !" },
	{ id = "pc_quai_ouest", nom = "Quai ouest du port", genre = "barriere", pos = Vector(2090, -4045, 0), cote = 0,
		aire = { 1700, -4200, 2480, -3890 },
		client = "Capitainerie", phrase = "Le chantier est sécurisé, parfait." },
	{ id = "pc_boulevard", nom = "Promenade du front de mer", genre = "muret", pos = Vector(10080, -8140, 72), cote = 90,
		aire = { 9800, -8205, 10360, -7905 }, temoins = { "fdm_cabanon_entree" },
		client = "Office du tourisme", phrase = "Les touristes ne verront que du beau." },
	{ id = "pc_ponchettes", nom = "Place des Ponchettes", genre = "muret", pos = Vector(13700, -7530, 72), cote = 90,


		aire = { 13435, -7590, 13875, -7095 }, temoins = { "ponchettes_galerie_entree" },
		client = "Comité des Ponchettes", phrase = "Le muret de la place est comme neuf, bravo !" },
	{ id = "pc_jardin", nom = "Jardin de la rue du bar", genre = "muret", pos = Vector(-8500, 4655, 8), cote = 270,
		aire = { -8680, 4200, -8200, 4690 }, decor = { { -8680, 4200, -8200, 4690 }, { -8680, 4690, -8150, 4780 } },
		client = "Riverains de la rue du bar", phrase = "Notre muret est comme neuf, merci !" },
}




function BT.FormeTache(graine, rayon, ex, ey, angle)
	local g = math.floor(tonumber(graine) or 0) % 256
	local p1, p2, p3 = g * 0.61, g * 1.37 + 1, g * 2.11 + 2
	local a0 = math.rad(angle or 0)
	local ca, sa = math.cos(a0), math.sin(a0)
	local pts = {}
	for i = 0, 35 do
		local t = i / 36 * math.pi * 2
		local r = rayon * (1 + 0.10 * math.sin(2 * t + p1) + 0.07 * math.sin(3 * t + p2) + 0.05 * math.sin(5 * t + p3))
		local x, y = math.cos(t) * r * ex, math.sin(t) * r * ey
		pts[#pts + 1] = { x = x * ca - y * sa, y = x * sa + y * ca }
	end
	return pts
end





function BT.FormePate(graine)
	local g = math.floor(tonumber(graine) or 0) % 256
	local geste = (g * 37) % 180 - 90
	return BT.FormeTache(g, 24, 1.45, 0.7, geste), geste
end



function BT.FormeTrou(graine)
	return BT.FormeTache((math.floor(tonumber(graine) or 0) + 101) % 256, 19, 1.1, 0.9, (graine or 0) * 53 % 180)
end




function BT.DeuxLignes(s, n)
	s = tostring(s or "")
	local len = utf8 and utf8.len(s) or #s
	if len <= n then return s, nil end
	local l1, reste = "", nil
	for mot in string.gmatch(s, "%S+") do
		if reste then
			reste = reste .. " " .. mot
		else
			local essai = l1 == "" and mot or (l1 .. " " .. mot)
			if (utf8 and utf8.len(essai) or #essai) <= n or l1 == "" then l1 = essai else reste = mot end
		end
	end
	if not reste then return l1, nil end
	if (utf8 and utf8.len(reste) or #reste) > n then reste = E.Couper(reste, n - 1) .. "…" end
	return l1, reste
end


BT.Signatures = {
	{ nom = "M. Lascaris", phrase = "Lascaris n'oublie jamais un travail bien fait." },
	{ nom = "Mme Castelmar", phrase = "Le Castelmar vous fera signe, c'est promis." },
	{ nom = "Le maire de Rockford", phrase = "La ville vous doit une fière chandelle." },
	{ nom = "Mme Ferrand, notaire", phrase = "Travail soigné, je note votre nom." },
	{ nom = "M. Okonkwo, promoteur", phrase = "Vous, je vous rappelle pour mon prochain projet." },
}















local function bellevue(n, z)
	return { id = "reno_bellevue_" .. n .. "b", etage = n, nom = "Bellevue " .. n .. "B", porte = Vector(9426, -6804, z), dedans = 0,
		pos = Vector(9570, -6898, z), palais = "Bellevue", mur = { lacet = 0, a = Vector(9708, -6976, z), b = Vector(9708, -6820, z) },
		temoins = { "immeuble1_" .. n .. "b_entree" } }
end
local function floreal(n, z)
	if n == 4 then
		return { id = "reno_floreal_4e", etage = 4, nom = "Floréal 4E", porte = Vector(11716, -6785, z), dedans = 0, niveau = 24,
			pos = Vector(11960, -6624, z), palais = "Floréal", mur = { lacet = 0, a = Vector(12048, -6708, z), b = Vector(12048, -6540, z) },
			temoins = { "immeuble2_r4e_entree" } }
	end
	return { id = "reno_floreal_" .. n .. "e", etage = n, nom = "Floréal " .. n .. "E", porte = Vector(11716, -6785, z), dedans = 0, niveau = 24,
		pos = Vector(11849, -6892, z), palais = "Floréal", mur = { lacet = 0, a = Vector(11978, -6988, z), b = Vector(11978, -6796, z) },
		temoins = { "immeuble2_r" .. n .. "e_entree" } }
end







local function caserne(n, porte, dedans, pos, mur)
	return { id = "reno_caserne_" .. n, etage = 1, nom = "Caserne, chambre " .. n, piece = "la chambre", porte = porte, dedans = dedans,
		pos = pos, palais = "Caserne", mur = mur, temoins = { "firedoor1" } }
end
local function mairie(n, porte, pos, mur, temoin)
	return { id = "reno_mairie_" .. n, etage = 1, nom = "Mairie, bureau " .. n, piece = "le bureau", porte = porte, dedans = 90,
		pos = pos, palais = "Mairie", mur = mur, temoins = { temoin } }
end
BT.Appartements = {
	bellevue(1, 328), bellevue(2, 536), bellevue(3, 728), bellevue(4, 912),
	floreal(1, 340), floreal(2, 516), floreal(3, 692), floreal(4, 868),
	caserne(1, Vector(-7730, 5692, 272), 90, Vector(-7684, 5850, 272), { lacet = 90, a = Vector(-7867, 6000, 272), b = Vector(-7503, 6000, 272) }),
	caserne(2, Vector(-7334, 5692, 272), 90, Vector(-7304, 5850, 272), { lacet = 90, a = Vector(-7483, 6000, 272), b = Vector(-7127, 6000, 272) }),
	caserne(3, Vector(-7090, 5692, 272), 90, Vector(-6984, 5850, 272), { lacet = 90, a = Vector(-7107, 6000, 272), b = Vector(-6863, 6000, 272) }),
	caserne(4, Vector(-7730, 5428, 272), 270, Vector(-7716, 5254, 272), { lacet = 270, a = Vector(-7565, 5088, 272), b = Vector(-7865, 5088, 272) }),
	caserne(5, Vector(-7090, 5428, 272), 270, Vector(-7008, 5254, 272), { lacet = 270, a = Vector(-6861, 5088, 272), b = Vector(-7153, 5088, 272) }),
	mairie(1, Vector(-6772, 3692, 720), Vector(-6784, 3974, 720), { lacet = 90, a = Vector(-6971, 4248, 720), b = Vector(-6599, 4248, 720) }, "gc5"),
	mairie(2, Vector(-6404, 3692, 720), Vector(-6376, 3974, 720), { lacet = 90, a = Vector(-6571, 4248, 720), b = Vector(-6183, 4248, 720) }, "gc6"),
}





BT.Palais = {
	Bellevue = { nom = "Palais Bellevue", hall = Vector(9140, -6880, 72), boite = { 8810, -7000, 9905, -6520 }, mur_max = 230 },
	["Floréal"] = { nom = "Palais Floréal", hall = Vector(11616, -7040, 72), boite = { 11000, -7000, 12240, -6510 }, mur_max = 260,
		nouveau = { cle = "btp_floreal", titre = "Palais Floréal", texte = "Des pièces plus grandes : 10 lames de parquet." } },

	Caserne = { nom = "Ancienne caserne", de = "de l'ancienne caserne", hall = Vector(-8640, 5560, 8), boite = { -8580, 5080, -6850, 6010 },
		mur_max = 230, clientes = {
			{ id = "morel", nom = "Lieutenant Morel", phrase = "Mes gars vont enfin dormir dans une chambre propre !" },
			{ id = "roux", nom = "Adjudante Roux", phrase = "Du travail carré, comme à la caserne." },
		} },

	Mairie = { nom = "Mairie", de = "de la mairie", hall = Vector(-6960, 2950, 64), boite = { -7900, 3068, -6100, 4300 },
		mur_max = 230, sans_sdb = true, clientes = {
			{ id = "lambert", nom = "Mme Lambert", phrase = "Le bureau est prêt pour le conseil, merci !" },
			{ id = "perrin", nom = "Mme Perrin", phrase = "La mairie n'a jamais été aussi belle." },
		} },
}

BT.Clientes = {
	{ id = "rossi", nom = "Mme Rossi", phrase = "C'est exactement ce que je voulais !" },
	{ id = "garnier", nom = "Mme Garnier", phrase = "Mon salon est méconnaissable, merci !" },
	{ id = "lefevre", nom = "Mme Lefèvre", phrase = "Quelle lumière ! Bravo à votre équipe." },
	{ id = "dubois", nom = "Mme Dubois", phrase = "Je vais inviter toutes mes amies." },
	{ id = "moreau", nom = "Mme Moreau", phrase = "Propre, rapide, impeccable." },
	{ id = "bertin", nom = "Mme Bertin", phrase = "Vous avez des doigts de fée." },
	{ id = "caron", nom = "Mlle Caron", phrase = "Mon premier appartement, et il est parfait !" },
	{ id = "fabre", nom = "Mme Fabre", phrase = "Je n'en reviens pas, quel changement !" },
}


BT.Peintures = {
	{ id = "canard", nom = "Bleu canard", rgb = { 31, 111, 120 } },
	{ id = "sauge", nom = "Vert sauge", rgb = { 150, 172, 136 } },
	{ id = "terracotta", nom = "Terracotta", rgb = { 196, 106, 74 } },
	{ id = "moutarde", nom = "Jaune moutarde", rgb = { 214, 162, 40 } },
	{ id = "perle", nom = "Gris perle", rgb = { 196, 197, 190 } },
	{ id = "poudre", nom = "Rose poudré", rgb = { 226, 178, 172 } },
	{ id = "nuit", nom = "Bleu nuit", rgb = { 38, 50, 82 } },
	{ id = "lin", nom = "Blanc lin", rgb = { 236, 230, 216 } },
}

BT.Parquets = { { nom = "Chêne clair", skin = 0 }, { nom = "Chêne naturel", skin = 1 }, { nom = "Noyer", skin = 2 }, { nom = "Chêne gris", skin = 3 } }





BT.SpecPoste = { [1] = "tout", [2] = "maconnerie", [3] = "peinture", [4] = "electricite", [5] = "engins", [6] = "levage" }
BT.Specialites = {
	maconnerie = { nom = "Maçonnerie", chantier = "Mur à monter", icone = "M" },
	electricite = { nom = "Électricité", chantier = "Réseau à tirer", icone = "É" },
	peinture = { nom = "Peinture", chantier = "Façade à peindre", icone = "P" },
	engins = { nom = "Terrassement", chantier = "Tranchée à creuser", icone = "T" },
	levage = { nom = "Levage", chantier = "Charpente à lever", icone = "L" },
}
BT.Besoins = { "maconnerie", "electricite", "peinture", "engins", "levage" }
BT.Interimaires = { "Kévin", "Dylan", "Steve" }
BT.Incidents = {
	toupie = { texte = "la toupie est bloquée", verbe = "Débloquer la toupie", fait = "La toupie repart." },
	fuite = { texte = "une conduite fuit", verbe = "Fermer la vanne", fait = "Fuite coupée." },
	inspecteur = { texte = "l'inspecteur est là", verbe = "Montrer le permis", fait = "L'inspecteur est satisfait." },
	securite = { texte = "contrôle sécurité", verbe = "Poser le garde-corps", fait = "Chantier en règle." },
}






BT.Grue = {
	couronne = Vector(-63, 0, 74.8),
	tete = Vector(653.8, 0, 812.3),
	crochet_attache = 47.2, crochet_charge = 6.5,
	cabine = Vector(-80, -150, 0),
	porteur = { -245, -130, 250, 130 },
}





local function P(id, nom, ox, oy, oz, l, p, h) return { id = id, mdl = K .. id .. ".mdl", nom = nom, o = Vector(ox, oy, oz), l = l / 2.54, p = p / 2.54, h = h / 2.54 } end
BT.Ouvrages = {
	kiosque = { nom = "Kiosque à musique", ce = "ce kiosque", titre = "KIOSQUE INAUGURÉ", echelle = 0.65, pieces = {
		P("ouvrage_kiosque_1_socle", "le socle", 15.04, 0, 0, 787.1, 863.6, 112),
		P("ouvrage_kiosque_2_colonnes", "les colonnes", 0, 0, 40.55, 747.2, 746.5, 419),
		P("ouvrage_kiosque_3_garde_corps", "le garde-corps", 21.43, 0, 19.69, 720.2, 829.1, 247),
		P("ouvrage_kiosque_4_toit", "le toit", 0, 0, 188.98, 898, 898, 295) } },
	fontaine = { nom = "Fontaine", ce = "cette fontaine", titre = "FONTAINE INAUGURÉE", fem = true, sym = 4, echelle = 0.55, pieces = {
		P("ouvrage_fontaine_1_bassin", "le bassin", 0, 0, 0, 600, 600, 64),
		P("ouvrage_fontaine_2_pied", "le pied", 0, 0, 14.96, 124, 124, 166),
		P("ouvrage_fontaine_3_vasque", "la vasque", 0, 0, 17.95, 318.7, 318.7, 214.4),
		P("ouvrage_fontaine_4_couronnement", "le couronnement", 0, 0, 98.82, 124, 124, 166) } },
	tribune = { nom = "Tribune", ce = "cette tribune", titre = "TRIBUNE INAUGURÉE", fem = true, echelle = 0.6, pieces = {
		P("ouvrage_tribune_1_ossature", "l'ossature", 8.3, 0, 0, 1010, 411.1, 213.1),
		P("ouvrage_tribune_2_gradins", "les gradins", 7.87, 0, 21.26, 1000, 400, 210),
		P("ouvrage_tribune_3_garde_corps", "le garde-corps", 5.81, 0, 23.62, 995, 403.5, 262.3),
		P("ouvrage_tribune_4_auvent", "l'auvent", 3.05, 0, 0, 1004, 597.5, 560) } },
	abri = { nom = "Abri voyageurs", ce = "cet abri voyageurs", titre = "ABRI INAUGURÉ", echelle = 0.8, pieces = {
		P("ouvrage_abri_1_dalle_bancs", "la dalle", 0, 0, 0, 900, 260, 110),
		P("ouvrage_abri_2_ossature", "l'ossature", 1.53, 0, 5.91, 908, 233.6, 289),
		P("ouvrage_abri_3_vitrages", "les vitrages", -17.09, 0, 10.63, 885.6, 114.8, 227),
		P("ouvrage_abri_4_toit", "le toit", 2.17, 0, 108.9, 910, 261, 46.4) } },
	scene = { nom = "Scène de festival", ce = "cette scène de festival", titre = "SCÈNE INAUGURÉE", fem = true, echelle = 1.0, pieces = {
		P("ouvrage_scene_1_plateau", "le plateau", 1.18, 0, 0, 1112, 706, 150.5),
		P("ouvrage_scene_2_escaliers", "les escaliers", -66.93, 0, 1.11, 1389.9, 150.8, 244.1),
		P("ouvrage_scene_3_pieds_structure", "la structure", 0, 0, 0, 1344.5, 944.5, 740),
		P("ouvrage_scene_4_poutre_toit", "la poutre", 0, 0, 276.88, 1200, 800, 81.7),
		P("ouvrage_scene_5_toit", "le toit", 0, 0, 307.09, 1250, 904, 120),
		P("ouvrage_scene_6_enceintes", "les enceintes", 155.48, 0, 0, 1390, 101.4, 766) } },
	ponton = { nom = "Ponton du feu d'artifice", ce = "ce ponton du feu d'artifice", titre = "PONTON INAUGURÉ", echelle = 0.6, ordre = true, pieces = {
		P("ouvrage_ponton_1_pieux", "les pieux", 0, 1.33, 0, 1155.3, 390, 120),
		P("ouvrage_ponton_2_plancher", "le plancher", 0, 0, 46.46, 1206, 406, 30),
		P("ouvrage_ponton_3_garde_corps", "le garde-corps", 0, 0, 55.91, 1199, 399, 115),
		P("ouvrage_ponton_4_mats_tir", "les mâts de tir", -11.81, 0, 55.91, 720, 200, 180) } },
}
























BT.Grands = {
	{ id = "gc_place_mairie", nom = "Place de la mairie", pos = Vector(-7800, 1275, 0), lacet = 90,
		aire = { { -8075, 825, -6825, 1625 }, { -7900, 825, -6925, 1775 } }, ouvrages = { fontaine = 38 }, cotes = { 180, -90 } },
	{ id = "gc_parc_est", nom = "Parc de la route est", pos = Vector(10900, 4300, 8), lacet = 90, zone = "parc_est",
		aire = { { 10675, 3700, 12300, 6100 } }, ouvrages = { kiosque = 38, tribune = 41 }, cotes = { -90 } },
	{ id = "gc_parc_est_scene", nom = "Parc de la route est", pos = Vector(10800, 4300, 8), lacet = 90, zone = "parc_est",
		aire = { { 10675, 3700, 12300, 6100 } }, ouvrages = { scene = 41 }, cotes = { -90 } },
	{ id = "gc_gare", nom = "Gare routière", pos = Vector(-11175, 4725, 0), lacet = 90,
		aire = { { -11375, 4575, -10825, 5425 } }, ouvrages = { abri = 38 }, cotes = { -90 } },
}




function BT.Palier(ent, ligne)
	local m = istable(ent) and ent.materiel
	return math.Clamp(math.floor(tonumber(m and m[ligne]) or 0), 0, 5)
end


function BT.ParPalier(ent, ligne, t) return t[BT.Palier(ent, ligne)] or t[0] end


function BT.ParNiveau(t, n)
	local best, bv
	for seuil, v in pairs(t) do
		if n >= seuil and (not best or seuil > best) then best, bv = seuil, v end
	end
	return bv
end


function BT.Repere(pos, lacet)
	local a = math.rad(lacet or 0)
	return { pos = pos, avant = Vector(math.cos(a), math.sin(a), 0), gauche = Vector(-math.sin(a), math.cos(a), 0), lacet = lacet or 0 }
end
function BT.Local(r, v)
	return Vector(r.pos.x + r.avant.x * v.x + r.gauche.x * v.y, r.pos.y + r.avant.y * v.x + r.gauche.y * v.y, r.pos.z + v.z)
end












function BT.Rythme(genre, t0, periode, t)
	local ph = (((t or CurTime()) - t0) % periode) / periode
	local ecart
	if genre == "cercle" then
		ecart = math.abs(ph - 0.75) * periode
	else
		local d = ph % 0.5
		ecart = math.min(d, 0.5 - d) * periode
	end
	return ph, ecart
end


function BT.Juste(genre, t0, periode, fenetre, t, marge)
	marge = marge or 0
	t = t or CurTime()
	local _, ecart = BT.Rythme(genre, t0, periode, t)
	return t >= t0 - marge and ecart <= fenetre / 2 + marge, ecart
end

function BT.MargeRythme()
	local tick = engine and engine.TickInterval and engine.TickInterval() or 0.015
	return math.Clamp(tick, 0.005, 0.034) + 0.03
end

function BT.Cercle(ph) return ph <= 0.75 and (2.6 - 1.6 * ph / 0.75) or (1 - 0.4 * (ph - 0.75) / 0.25) end
function BT.Trait(ph) return math.sin(ph * math.pi * 2) end



function BT.Inertie(amp, v, dt, doux)
	local I = C.BTP.grand.inertie
	doux = doux or I.doux
	amp = (amp or 0) * math.exp(-math.max(0, dt) / 1.6)
	if v > doux then amp = math.max(amp, math.min(I.max, (v - doux) * I.gain)) end
	return amp
end


function BT.SeuilBalance(pivote)
	return math.max(C.BTP.grand.inertie.doux, 0.63 * (pivote or 0))
end

function BT.HauteurCharge(p)
	local H = C.BTP.grand.hauteur
	return math.Clamp(((p or 0) - H.haut) / (H.bas - H.haut), 0, 1)
end




local function rafale(graine, t, t0)
	local d = t - (t0 or 0)
	if d < 0 then return 0, 0 end
	local periode = 8 + graine % 5
	local k = math.floor(d / periode)
	local force = 7 + ((graine * 31 + k * 17) % 6)
	return d - k * periode, force
end
function BT.Vent(graine, t, t0)
	if not graine or graine == 0 then return 0 end
	local depuis, force = rafale(graine, t, t0)
	return force * math.exp(-depuis / 1.6) * math.sin(depuis * 2.6)
end
function BT.Calme(graine, t, t0, seuil)
	if not graine or graine == 0 then return true end
	local depuis, force = rafale(graine, t, t0)
	return force * math.exp(-depuis / 1.6) <= (seuil or 2.5)
end


function BT.Lacet(v) return (math.deg(math.atan2(v.y, v.x)) + 360) % 360 end

function BT.Ecart(a, b) return ((a - b + 180) % 360) - 180 end




BT.Effets = {
	A = { "Outils neufs : pelletées et coups d'outil plus courts.", "Outillage électrique : perforateur et enduit plus rapides.",
		"Outillage sans fil pro : rouleau plus large, tout va plus vite.", "Laser et nivellement : fenêtre plus large pour le marteau, les parpaings et le parquet.",
		"Outillage connecté : le plus rapide de la ville." },
	B = { "Mini-pelle : ta grue des grands chantiers tourne un peu plus vite.", "Camion benne : la benne se gare plus près du tas de gravats.",
		"Chargeuse : ta grue tourne plus vite.", "Grue mobile : ta grue tourne encore plus vite.",
		"Grue à tour : la grue la plus rapide, peinte en rouge." },
	C = { "Dépôt bâché : plus de matériaux en stock.", "Racks à matériaux.", "Silo à ciment.", "Hangar chauffé.", "Centrale à béton." },
	stock = "Chaque commande consomme des matériaux : sans stock, aucune commande n'arrive.",
}




BT.Bonus = {
	[1] = "depart", [9] = "relance:1", [15] = "telephone", [17] = "enseigne", [20] = "contrats", [25] = "auto_stock",
	[35] = "relance:2", [47] = "insigne_vehicule", [49] = "titre_tab", [50] = "legende",
}

BT.NiveauxCommandes = {
	btp_petit = 1, btp_barrieres = 3, btp_muret = 6, btp_double = 9, btp_gros = 11,
	btp_reno = 13, btp_sdb = 16, btp_accent = 19, btp_pressee = 22, btp_floreal = 24,
	btp_trois = 26, btp_trois3 = 29, btp_securite = 32, btp_loin = 34, btp_grades = 36,
	btp_grand = 38, btp_scene = 41, btp_vent = 44, btp_ordre = 47,
}

function BT.ConstruireDeblocages(def) return E.ConstruireDeblocages(def, BT.Bonus) end

local function brancher()
	local def = E.Domaines and E.Domaines.btp
	if not def then return end
	local liste, cles = BT.ConstruireDeblocages(def)
	for k, n in pairs(BT.NiveauxCommandes) do cles[k] = n end
	BT.Deblocages, BT.CleNiveau = liste, cles
	def.debloque = function(_, cle, n)
		local seuil = cles[cle]
		return seuil ~= nil and n >= seuil
	end
end
brancher()
hook.Add("KvnEnt_Domaine", "KvnEnt_BTP", function(id) if id == "btp" then brancher() end end)





BT.GardeCorps = {
	plancher = { x = { -1440, -1088 }, y = { 7113, 7153 }, z = 392 },
	rampes = {
		{ modele = "models/props_c17/handrail04_long.mdl", pos = Vector(-1376, 7115, 412.3), lacet = 90 },
		{ modele = "models/props_c17/handrail04_long.mdl", pos = Vector(-1248, 7115, 412.3), lacet = 90 },
		{ modele = "models/props_c17/handrail04_medium.mdl", pos = Vector(-1152, 7115, 412.3), lacet = 90 },
		{ modele = "models/props_c17/handrail04_short.mdl", pos = Vector(-1106, 7115, 412.3), lacet = 90 },
		{ modele = "models/props_c17/handrail04_short.mdl", pos = Vector(-1438, 7134, 412.3), lacet = 0 },
	},
}

