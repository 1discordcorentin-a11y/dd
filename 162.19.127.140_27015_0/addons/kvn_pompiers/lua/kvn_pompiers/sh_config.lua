-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/sh_config.lua











KvnPompiers = KvnPompiers or {}

local C = {}
KvnPompiers.Config = C

C.Commande = "pompier"







C.Grades = {
	{ id = 1,  nom = "Sapeur",        court = "Sapeur",      seuil = 0 },
	{ id = 2,  nom = "Caporal",       court = "Caporal",     seuil = 1 * 3600 },
	{ id = 3,  nom = "Caporal-chef",  court = "Cal-chef",    seuil = 3 * 3600 },
	{ id = 4,  nom = "Sergent",       court = "Sergent",     seuil = 6 * 3600 },
	{ id = 5,  nom = "Sergent-chef",  court = "Sgt-chef",    seuil = 10 * 3600 },
	{ id = 6,  nom = "Adjudant",      court = "Adjudant",    seuil = 20 * 3600 },
	{ id = 7,  nom = "Adjudant-chef", court = "Adj-chef",    seuil = 40 * 3600 },
	{ id = 8,  nom = "Lieutenant",    court = "Lieutenant",  seuil = 80 * 3600 },
	{ id = 9,  nom = "Capitaine",     court = "Capitaine",   seuil = 150 * 3600 },
	{ id = 10, nom = "Commandant",    court = "Commandant",  seuil = 300 * 3600 },
}


C.SalaireBase, C.SalaireParGrade = 60000, 3000
C.PaieDefaut = 160
C.Tick = 15






C.Deblocages = {
	{ grade = 1, cle = "lance",       nom = "Lance du fourgon",         sous = "E à l'arrière du camion" },
	{ grade = 1, cle = "extincteur",  nom = "Extincteur",               sous = "voitures et petits feux" },
	{ grade = 1, cle = "hache",       nom = "Hache",                    sous = "force une porte devant un feu" },
	{ grade = 3, cle = "diffuse",     nom = "Jet diffusé",              sous = "clic droit sur la lance" },
	{ grade = 4, cle = "ari",         nom = "Appareil respiratoire",    sous = "plus de fumée, moins de brûlures" },
	{ grade = 6, cle = "grosseLance", nom = "Lance grand débit",        sous = "+50 % d'eau, +25 % de portée" },
}









C.Modeles = {}
for i = 1, 9 do C.Modeles[i] = string.format("models/pompiers_aalderson/male_%02d.mdl", i) end




local CASQUE = { rouge = 5, orange = 4, blanc = 6 }
local function casque(g) return g >= 8 and CASQUE.blanc or (g >= 4 and CASQUE.orange or CASQUE.rouge) end
local TENUE = {
	groupes = {
		Casque = casque,
		Equipement = function(g) return g >= 4 and 1 or 0 end,


		Dos = 1,
		Veste = 0,
	},
	skin = 0,
}
C.Tenue = {}
for _, m in ipairs(C.Modeles) do C.Tenue[m] = TENUE end







C.Inscriptions = {
	decl_diff_000 = { matiere = "!kvn_pompiers_dos", secours = 11 },
	accs_diff_001 = { matiere = "!kvn_pompiers_ari1", secours = 8 },
	accs_diff_002 = { matiere = "!kvn_pompiers_ari2", secours = 9 },
}



C.Ateliers = { "3811847222" }



C.Places = 6
C.ToucheRadio = KEY_B or 12
C.ConvarRadio = "kvn_pompiers_radio"
C.RadioMax = 60






C.Caserne = {
	rp_rockford_glife_new_v1b = {
		nom = "Caserne de Kaven",
		mins = Vector(-8000, 5150, -16), maxs = Vector(-6976, 5940, 260),
		centre = Vector(-7488, 5544, 8),
	},
}





C.Lance = {
	longueur = 1181,
	debit = 1000 / 60,
	vitesse = 1150,
	gravite = 386,
	frein = 0.9,
	rayon = 70,
	diffuse = { vitesse = 700, rayon = 130, efficacite = 0.75, protection = 0.5 },
	grosse = { debit = 1.5, vitesse = 1.25 },
	frequence = 0.1,
	segments = 7,
	pasSegment = 0.07,
	usageArriere = 110,
	detache = 300,
}
C.Extincteur = {
	duree = 14,
	portee = 170,
	cone = 0.86,
	efficace = 22,
	recharge = 25,
	rechargeRayon = 260,
}
C.Hache = {
	portee = 80,
	coups = 3,



	rayonFeu = 400,
	cadence = 0.9,
}
C.Borne = {
	rayonCamion = 650,
	debit = 220,
	usage = 90,
}
C.CaserneDebit = 400



C.Bornes = {
	rp_rockford_glife_new_v1b = {
		Vector(-8816, 3449, 8), Vector(-8257, 2246, 8), Vector(-6081, 2246, 8), Vector(-11857, 3864, 8),
		Vector(-11856, 5528, 8), Vector(-8464, 6726, 8), Vector(-5654, 6184, 8), Vector(-8816, 5241, 8),
		Vector(-4518, 1414, 8), Vector(-1928, 6185, 8),
	},
}


C.Caserne.rp_rockford_kaven = C.Caserne.rp_rockford_glife_new_v1b
C.Bornes.rp_rockford_kaven = C.Bornes.rp_rockford_glife_new_v1b










C.Vehicules = {
	{ classe = "kvn_pompiers_fpt", nom = "Fourgon pompe-tonne", court = "FPT", grade = 1,
		modele = "models/azok30/renault_midlum_fpt.mdl", citerne = 3000,
		arriere = Vector(0, -132, 40), entree = Vector(-40, -60, 30) },
	{ classe = "kvn_pompiers_fptsr", nom = "Fourgon secours routier", court = "FPTSR", grade = 5,
		modele = "models/azok30/renault_midlum_fptsr.mdl", citerne = 3500,
		arriere = Vector(0, -146, 40), entree = Vector(-42, -60, 30) },
}



C.Ateliers = C.Ateliers or {}
for _, id in ipairs({ "1629805676", "1646068425", "1565789469" }) do C.Ateliers[#C.Ateliers + 1] = id end









C.Outils = {
	lance = { vue = "models/weapons/c_firehose.mdl", monde = "models/weapons/w_firehose.mdl", tenue = "shotgun", fov = 60,
		seq = { repos = "idle", sortie = "draw", ouvre = "use", jet = "hold", ferme = "stop" } },
	extincteur = { vue = "models/weapons/c_fire_extinguisher.mdl", monde = "models/weapons/w_fire_extinguisher.mdl",
		tenue = "slam", fov = 62,
		seq = { repos = "idle", sortie = "draw", ouvre = "fire_start", jet = "fire_hold", vide = "fire_hold_empty", ferme = "fire_stop" } },
	hache = { vue = "models/weapons/tacint_melee/v_fireaxe.mdl", monde = "models/weapons/tacint_melee/w_fireaxe.mdl",
		tenue = "melee2", fov = 62,
		seq = { repos = "idle", sortie = "deploy", range = "holster", coups = { "slash_right1", "slash_left1", "slash_forward1" } } },
}
for _, id in ipairs({ "1753095750", "104607228", "3539805876" }) do C.Ateliers[#C.Ateliers + 1] = id end
C.Sirene = "french_firetruck"



C.Feux = {


	intervalle = { 8 * 60, 15 * 60 },
	parPompier = 0.25,
	premier = { 4 * 60, 7 * 60 },
	max = 2,
	repos = 30 * 60,


	duree = 10 * 60,
	extinctionSeule = 40,
	croissance = 1 / 140,
	propagation = 45,
	departPropage = 0.25,
	reprise = 22,
	repriseRayon = 320,
	mouille = 25,
	pense = 0.25,
	degatsPas = 0.5,

	tailles = {
		petit = { rayon = 70,  litres = 150, brulure = 4, fumee = 220 },
		moyen = { rayon = 120, litres = 420, brulure = 6, fumee = 340 },
		grand = { rayon = 180, litres = 760, brulure = 8, fumee = 460 },
	},
	pompierBrulure = 0.5,
	ariBrulure = 0.35,


	fumeeDegats = 0,


	prime = { batiment = 2500, voiture = 1000, partMin = 0.08 },


	voiture = { duree = 10 * 60, epave = 60 },
}
C.MaxIncidents = 6



C.Alerte = { duree = 7 }
C.Repere = { procheMasque = 260 }

