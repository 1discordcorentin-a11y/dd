-- oink.industries
-- lua source: addons/kvn_bateaux/lua/kvn_bateaux/sh_config.lua










KvnBateaux = KvnBateaux or {}
KvnBateaux.Version = "1.1.0"

KvnBateaux.Config = {







	Bateaux = {
		gtav_seashark = {
			nom = "Seashark", modele = "models/gta5/vehicles/seashark/chassis.mdl",
			longueur = 138, largeur = 50, hauteur = 54, rayon = 110, places = 2, vitesse = 1450,
		},
		gtav_dinghy = {
			nom = "Dinghy", modele = "models/gta5/vehicles/dinghy/chassis.mdl",
			longueur = 322, largeur = 116, hauteur = 145, rayon = 200, places = 4, vitesse = 1300,
		},
		blackterios_glide_sea_ray_l650_fly = {
			nom = "Sea Ray L650 Fly", modele = "models/blackterios_glide_vehicles/searayl650fly/searayl650fly.mdl",
			longueur = 747, largeur = 182, hauteur = 238, rayon = 450, places = 10, vitesse = 950, yacht = true,
		},



		kvn_bateau_police = {
			nom = "Semi-rigide de la police", modele = "models/gta5/vehicles/dinghy/chassis.mdl",
			longueur = 322, largeur = 116, hauteur = 145, rayon = 200, places = 4, vitesse = 1400,
		},
	},



	Port = {
		nom = "Concessionnaire bateaux",

		modele = "models/humans/group02/male_04.mdl",
		pnj = Vector(2560, -8530, 0), cap = 135,


		places = {
			{ pos = Vector(2280, -9830, -66), cap = 0 },
			{ pos = Vector(3350, -7800, -66), cap = 90 },
			{ pos = Vector(4350, -7800, -66), cap = 90 },
			{ pos = Vector(3350, -6800, -66), cap = 90 },
		},


		debarquement = { Vector(2580, -8380, 2), Vector(2440, -8420, 2), Vector(2300, -8450, 2) },
		rayonDebarquement = 1000,
	},



	RayonVehicules = 450,

	HauteurApparition = 30,

	ProfondeurMin = 60,

	DistanceRangement = 1000,

	MaxBateaux = 1,



	maxYachtsServeur = 3,


	SuivreTeleport = true,
	SautTeleport = 2000,

	Ateliers = { "3389728250", "3477803424", "2876282350" },
}

