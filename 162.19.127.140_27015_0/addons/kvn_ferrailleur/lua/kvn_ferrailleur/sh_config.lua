-- oink.industries
-- lua source: addons/kvn_ferrailleur/lua/kvn_ferrailleur/sh_config.lua





KvnFerrailleur = KvnFerrailleur or {}
KvnFerrailleur.Version = "1.0.0"

local C = {}
KvnFerrailleur.Config = C





C.Categories = { ["Criminels"] = true, ["Farm illégal"] = true, ["Famille"] = true }



C.PoliceMin = 1



C.Commandes = 3
C.Renouveau = 240
C.ActivesMax = 4
C.Duree = 720


C.RechargeReussite = 0
C.RechargeEchec = 0
C.MemeProprio = 1800
C.JeuMin = 3600
C.AgeMin = 45



C.MetiersProteges = { ["Police"] = true, ["Gouvernement"] = true, ["Service public"] = true, ["Staff"] = true }





C.Paliers = {
	{ prix = 0,        prime = 40000 },
	{ prix = 1000000,  prime = 120000 },
	{ prix = 3000000,  prime = 200000 },
	{ prix = 6000000,  prime = 300000 },
	{ prix = 9000000,  prime = 370000 },
	{ prix = 10000000, prime = 400000 },
}





C.Tranches = {
	{ sous = 1000000,  points = 1, goupilles = 3, lettre = "C",  couleur = "8FA9B0" },
	{ sous = 3000000,  points = 2, goupilles = 4, lettre = "B",  couleur = "4EA8F0" },
	{ sous = 6000000,  points = 3, goupilles = 5, lettre = "A",  couleur = "B78CF2" },
	{ sous = 9000000,  points = 4, goupilles = 6, lettre = "S",  couleur = "FF8A4C" },
	{ sous = nil,      points = 5, goupilles = 6, lettre = "S+", couleur = "FFD166", rapide = true },
}


C.Rangs = {
	{ nom = "Classe C",  lettre = "C",  seuil = 0,  tranche = 1, couleur = "8FA9B0" },
	{ nom = "Classe B",  lettre = "B",  seuil = 6,  tranche = 2, couleur = "4EA8F0" },
	{ nom = "Classe A",  lettre = "A",  seuil = 16, tranche = 3, couleur = "B78CF2" },
	{ nom = "Classe S",  lettre = "S",  seuil = 32, tranche = 4, couleur = "FF8A4C" },
	{ nom = "Classe S+", lettre = "S+", seuil = 60, tranche = 5, couleur = "FFD166" },
}
C.PointsEchec = 1



C.ClassesOuvertes = true




C.Pnj = false





C.Signal = {
	premier = 3,
	periode = 30,
	rayons = { { loin = 6000, rayon = 2400 }, { loin = 3000, rayon = 1600 }, { loin = 1500, rayon = 1000 }, { loin = 0, rayon = 650 } },
	decalage = 0.55,
}
C.Cible = 600



C.Crochetage = {
	portee = 150,
	ratesAlarme = 3,
	minParGoupille = 0.3,
	vitesses = { 150, 175, 205, 235, 265, 295 },
	largeurs = { 48, 42, 36, 31, 27, 24 },
	rapide = 1.15,
}
C.Fils = { duree = 7, degats = 5 }










C.CrochetPortes = {
	goupilles = 8,

	boutique = 3,
	reference = 10,
	vitesses = { 125, 140, 155, 170, 185, 200, 215, 230 },
	largeurs = { 36, 33, 30, 28, 26, 24, 22, 20 },
	marge = 3,
	ecart = { 170, 320 },
	ratesMax = 3,
	echelle = 0.64,
}




C.Crochet = { classe = "dsr_lockpick", majoration = 1.25 }

C.Alarme = { duree = 14, klaxon = 0.45 }



C.Traceur = {
	delai = 20,
	periode = 10,
	arracher = 6,
	portee = 140,
}
C.Recherche = { motif = "Vol de véhicule", duree = 300 }



C.Broyeur = {
	duree = 40,
	rayon = 600,
	refroidir = 20,
	scan = 1,
}




C.Paie = {
	plancher = 1,
	arrondi = 10,
}
C.Motif = "vol_voiture"

C.Casse = 900



C.NomPnj = "Le Ferrailleur"
C.Lieu = "La casse du port"

C.ModelesPnj = { "models/player/group03/male_09.mdl", "models/player/group03/male_07.mdl", "models/player/eli.mdl" }
C.ModeleBroyeur = "models/craphead_scripts/chop_shop/ch_compactor.mdl"
C.ModeleBroyeurOuvert = "models/craphead_scripts/chop_shop/ch_compactor_open.mdl"
C.Atelier = "2249933067"










C.Positions = {
	rp_rockford_glife_new_v1b = {
		pnj = { pos = Vector(5925, -3540, 0), ang = Angle(0, 180, 0) },
		broyeur = { pos = Vector(5814, -3330, 84), ang = Angle(0, 180, 0) },
	},
}

C.Positions.rp_rockford_kaven = C.Positions.rp_rockford_glife_new_v1b




C.Repliques = {

	"Ramène-la, je paie cash.",
	"Choisis vite, mes clients attendent.",
	"Rayée ou pas, je la broie.",
	"Tu te fais prendre, on se connaît pas.",
}
C.RepliqueRecharge = "Repasse plus tard. Je ne bosse pas avec ceux qui se précipitent."
C.RepliqueRefus = "Je ne parle pas aux gens comme toi. Dégage."

C.PresDe = {
	station = "près de la", kappels = "près de", boite = "près de la", concession = "près de la",
	residence = "près de la", entrepot = "près du", mine = "près de la", centrale = "près de la",
	commissariat = "près du", hopital = "près de l'", mairie = "près de la", banque = "près de la",
	pompiers = "près de la", supermarche = "près du", pizzahut = "près du", starducks = "près du",
	bijouterie = "près de la", bar = "près du", fontaine = "près de la", fightclub = "près du",
	port_plaisance = "près du", ile = "près de l'", garage = "près du", chantier = "près du", ferme = "près de la",
	passage_ile = "près du", casino = "près du", armurerie = "près de l'",

	foret_bucheron = "près de la", revente_bois = "près de la", vignes = "près des",
}

