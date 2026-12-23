-- oink.industries
-- lua source: addons/kvn_familles/lua/kvn_familles/sh_config.lua








KvnFamilles = KvnFamilles or {}
KvnFamilles.Config = KvnFamilles.Config or {}
local C = KvnFamilles.Config






C.Couleurs = {
	vendetta = Color(203, 32, 48),
	mocro = Color(38, 194, 129),
	mache = Color(214, 184, 120),
	jackson = Color(65, 105, 225),
	conseil = Color(160, 90, 230),
}






C.Palette = {
	Color(236, 128, 40),
	Color(150, 200, 60),
	Color(120, 196, 245),
	Color(242, 200, 46),
	Color(110, 226, 170),
	Color(222, 64, 170),
	Color(250, 128, 104),
	Color(176, 186, 200),
}
C.Reserve = Color(34, 201, 190)
C.EcartMin = 100



C.Sigles = {}





C.Grades = {
	chef = { rang = 5, nom = "Chef", icone = "couronne" },
	bras_droit = { rang = 4, nom = "Bras droit", icone = "etoile" },
	lieutenant = { rang = 3, nom = "Lieutenant", icone = "bouclier" },
	membre = { rang = 2, nom = "Membre", icone = "personne" },
	recrue = { rang = 1, nom = "Recrue", icone = "personne" },
}

C.Echelle = { "recrue", "membre", "lieutenant" }




C.NomGrade = {
	Min = 2,
	Max = 20,
	Repos = 600,
}



C.Lancement = 1792101600



C.Avert = {
	Max = 3,
	Duree = 30 * 86400,
	RaisonMin = 5,
	RaisonMax = 120,
	Repos = 60,
}




C.OP = {
	RECRUTER = 40,
	AVERTIR = 41,
	RETIRER_AVERT = 42,
	RENVOYER = 43,
	GRADE = 44,
	BRAS_DROIT = 45,
	NOM_GRADE = 46,
	QUITTER = 47,
	RETOUR = 50,
}
C.Cadence = 0.25










C.Scene = {
	Chef = { 0, 0 },
	BrasDroit = { -30, -38 },
	Arc = {
		{ -70, 40 }, { -86, -64 }, { -98, 66 },
		{ -128, -18 }, { -136, 56 }, { -148, 20 }, { -156, -58 }, { -164, 90 },
	},
	Visibles = 8,
	Champ = 18,
	Plongee = 7,
	TailleChef = 0.57,
	TailleChefMin = 0.45,
	Recul = 0.28,


	PosesChef = { "pose_standing_02", "idle_all_01" },
	PosesBrasDroit = { "idle_all_angry", "pose_standing_01", "idle_all_01" },
	Poses = {
		{ "idle_all_01" }, { "pose_standing_01", "idle_all_02" }, { "idle_all_02", "idle_all_01" },
		{ "idle_passive", "idle_all_01" }, { "pose_standing_03", "idle_all_02" }, { "idle_subtle", "idle_all_01" },
		{ "pose_standing_04", "idle_all_02" }, { "idle_all_angry", "idle_all_01" },
	},
	Repli = "models/player/gman_high.mdl",
}

