-- oink.industries
-- lua source: addons/kvn_pnj/lua/kvn_pnj/sh_config.lua



KvnPnj = KvnPnj or {}
local C = {}
KvnPnj.Config = C

C.Version = "1.0.0"


C.Genres = {
	hopital = {
		classe = "kvn_pnj_hopital",
		nom = "Accueil de l'hôpital",


		modeles = { "models/player/paramed/m_pmd_2.mdl", "models/player/paramed/m_pmd_5.mdl",
			"models/player/group03m/male_02.mdl", "models/player/mossman.mdl" },
	},
	armurier = {
		classe = "kvn_pnj_armurier",
		nom = "Armurier",


		modeles = { "models/player/suits/group1/male_07_open_tie.mdl", "models/player/suits/group2/male_08_open.mdl",
			"models/player/monk.mdl" },
	},



	coffre = {
		classe = "kvn_pnj_coffre",
		nom = "Coffres de la banque",
		modeles = { "models/player/suits/group3/male_06_shirt_tie.mdl", "models/player/suits/group1/male_05_open_tie.mdl",
			"models/player/breen.mdl" },
	},



	kevlar = {
		classe = "kvn_pnj_kevlar",
		nom = "Kevlar de la boutique",
		modeles = { "models/player/paramed/m_pmd_5.mdl", "models/player/paramed/m_pmd_2.mdl",
			"models/player/group03m/male_04.mdl", "models/player/barney.mdl" },
	},
}
C.Ordre = { "hopital", "armurier", "coffre", "kevlar" }
C.KevlarCombat = 30



C.Positions = {
	rp_rockford_glife_new_v1b = {

		hopital = { pos = Vector(-2436, 1918, 64), ang = Angle(0, 180, 0) },


		kevlar = { candidats = {
			{ pos = Vector(-2436, 2008, 64), ang = Angle(0, 180, 0) },
			{ pos = Vector(-2436, 1828, 64), ang = Angle(0, 180, 0) },
			{ pos = Vector(-2436, 2038, 64), ang = Angle(0, 180, 0) },
		} },

		armurier = { pos = Vector(-5300, 3750, 64), ang = Angle(0, 270, 0) },





		coffre = { candidats = {
			{ pos = Vector(-6290, 5940, 32), ang = Angle(0, 0, 0) },
			{ pos = Vector(-6290, 5662, 32), ang = Angle(0, 0, 0) },
			{ pos = Vector(-5900, 5940, 32), ang = Angle(0, 270, 0) },
		} },
	},
}




C.Decor = {
	rp_rockford_glife_new_v1b = {
		armurier = {
			{ "models/citiprops/citicomptoirhopital.mdl", Vector(-5302, 3700, 92), Angle(0, 0, 0) },
			{ "models/props/cs_militia/gun_cabinet.mdl", Vector(-5436, 3815, 64), Angle(0, 270, 0) },
			{ "models/props/cs_militia/gun_cabinet.mdl", Vector(-5398, 3815, 64), Angle(0, 270, 0) },
			{ "models/props/cs_militia/gun_cabinet.mdl", Vector(-5360, 3815, 64), Angle(0, 270, 0) },
		},
	},
}



C.Zones = {
	rp_rockford_glife_new_v1b = {
		armurier = { Vector(-5470, 3678, 64), Vector(-5134, 3830, 150) },
	},
}



C.Portes = {
	rp_rockford_glife_new_v1b = {
		armurier = { 3492, 3493 },
	},
}




C.Positions.rp_rockford_kaven = C.Positions.rp_rockford_glife_new_v1b
C.Decor.rp_rockford_kaven = C.Decor.rp_rockford_glife_new_v1b
C.Zones.rp_rockford_kaven = C.Zones.rp_rockford_glife_new_v1b
C.Portes.rp_rockford_kaven = { armurier = { 3375, 3376 } }



C.Boite = { Vector(-14, -14, 0), Vector(24, 14, 76) }

C.PrixSoin = 10000
C.Majoration = 1.25
C.Distance = 160
C.DistanceMenu = 230
C.Delai = 1
C.RotationApercu = 24












C.Familles = {
	{ categorie = "Pistolets", titre = "PISTOLETS", singulier = "Pistolet", colonne = 1, armes = "arme" },
	{ categorie = "Mitraillettes", titre = "MITRAILLETTES", singulier = "Mitraillette", colonne = 1, armes = "arme" },
	{ categorie = "Fusils à pompe", titre = "FUSILS À POMPE", singulier = "Fusil à pompe", colonne = 2, armes = "arme" },
	{ categorie = "Fusils d'assaut", titre = "FUSILS D'ASSAUT", singulier = "Fusil d'assaut", colonne = 2, armes = "arme" },
	{ categorie = "Fusils de précision", titre = "PRÉCISION", singulier = "Fusil de précision", colonne = 2, armes = "arme" },
	{ categorie = "Braquage", titre = "BRAQUAGE", singulier = "Braquage", colonne = 1, armes = "outil", objets = "objet" },
	{ categorie = "Protection", titre = "GILETS PARE-BALLES", singulier = "Gilet pare-balles", colonne = 2, objets = "gilet" },
}


C.Notes = {
	outil = "Il arrive direct dans tes mains.",
	gilet = "Tu l'enfiles sur place.",
	objet = "Posé à tes pieds, à ton nom.",
}


KvnPnj.OP = {
	OUVRIR = 0,
	RESULTAT = 1,
	SOIGNER = 0,
	ACHETER = 1,
}

