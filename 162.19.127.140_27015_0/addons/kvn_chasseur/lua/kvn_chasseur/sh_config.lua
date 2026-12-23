-- oink.industries
-- lua source: addons/kvn_chasseur/lua/kvn_chasseur/sh_config.lua



KvnChasseur = KvnChasseur or {}
KvnChasseur.Version = "1.0.0"

local C = {}
KvnChasseur.Config = C



C.Metier = "chasseur"





C.Grades = {
	{ id = 1, nom = "Bleu",       court = "Bleu",       seuil = 0 },
	{ id = 2, nom = "Pisteur",    court = "Pisteur",    seuil = 2 },
	{ id = 3, nom = "Traqueur",   court = "Traqueur",   seuil = 5 },
	{ id = 4, nom = "Chasseur",   court = "Chasseur",   seuil = 10 },
	{ id = 5, nom = "Limier",     court = "Limier",     seuil = 20 },
	{ id = 6, nom = "Fin limier", court = "Fin limier", seuil = 35 },
	{ id = 7, nom = "Vieux loup", court = "Vieux loup", seuil = 60 },
	{ id = 8, nom = "Légende",    court = "Légende",    seuil = 100 },
}







C.PrimeBase, C.PrimeParMinute = 4000, 2000
C.PrimeMin, C.PrimeMax, C.PrimeArrondi = 6000, 20000, 500
C.MinutesDefaut = 3
C.PartAbattu = 0.5
C.LegitimeDefense = 60
C.DelaiMemeCible = 20 * 60



C.PlafondHeure = 0
C.MotifMax = 120
C.Motif = "chasseur"
C.MotifTexte = "prime de chasseur"



C.PeineMin = 180
C.InfractionDefaut = "refus"
C.Kevlar = 100
C.GeolierRayon = 200
C.GeolierRayonChasseur = 150
C.GeolierRayonEscorte = 400



C.Localisation = 3
C.RayonLieu = 900
C.RayonZoneProche = 700
C.EtageZoneProche = 200
C.GardeFermees = 60
C.CacheProprietes = 10
C.Classement = 8




C.Textes = {
	PasRecherche = "Il n'est pas recherché.",
	PasDePrime = "Pas de prime sur lui.",
	AmeneCible = "Amène-moi ta cible menottée.",
	PlusDePrime = "Il n'a plus de prime sur la tête.",
	PersonneDedans = "Personne de recherché là-dedans.",
	AbattuSans = "Pas de prime : il ne t'avait pas tiré dessus.",
	CaisseGelee = "La caisse de la ville est gelée. Ta prime n'est pas passée.",
	PrimeFermee = "Cette prime est fermée.",
	Promotion = "%s passe %s.",

	Central = "Central",
	Automatique = "automatique",
	PoliceNationale = "Police nationale",
	RolePolice = "Police",
	Commissaire = "Commissaire",
	Maire = "Maire",
	GardeMaire = "Garde du maire",

	PleineRue = "En pleine rue",
	DansBatiment = "Dans un bâtiment",
	PartiesCommunes = "dans les parties communes",
	PresDe = "près de",
}


C.Raisons = {
	livre = "Livré par %s",
	abattu = "Abattu par %s",
	abattu_sans = "Abattu sans prime",
	arrete = "Arrêté par la police",
	leve = "Avis levé",
	expire = "Avis expiré",
	mort = "Mort",
	parti = "Parti de la ville",
}


C.PresDe = {
	station = "près de la", kappels = "près de", boite = "près de la", concession = "près de la",
	residence = "près de la", entrepot = "près du", mine = "près de la", centrale = "près de la",
	commissariat = "près du", hopital = "près de l'", mairie = "près de la", banque = "près de la",
	pompiers = "près de la", supermarche = "près du", pizzahut = "près du", starducks = "près du",
	bijouterie = "près de la", bar = "près du", fontaine = "près de la", fightclub = "près du",
	port_plaisance = "près du", ile = "près de l'", garage = "près du", chantier = "près du", ferme = "près de la",
	passage_ile = "près du",

	foret_bucheron = "près de la", revente_bois = "près de la", vignes = "près des",
}


C.PresDeMot = {
	["Résidence"] = "près de la", ["Villa"] = "près de la", ["Maison"] = "près de la", ["Boutique"] = "près de la",
	["Boîte"] = "près de la", ["Pizzeria"] = "près de la", ["Centre"] = "près du", ["Chalet"] = "près du",
	["Local"] = "près du", ["Bar"] = "près du", ["Chantier"] = "près du", ["Club"] = "près du",
	["Entrepôt"] = "près de l'", ["Appartement"] = "près de l'",
}

