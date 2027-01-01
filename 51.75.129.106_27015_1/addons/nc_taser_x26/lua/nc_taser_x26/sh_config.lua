-- oink.industries
-- lua source: addons/nc_taser_x26/lua/nc_taser_x26/sh_config.lua
NcTaser.Config = {
	-- Cartouche X26 de 21 pieds (6,4 m) : 1 unité ≈ 1 pouce
	Portee = 252,
	-- Les fils cassent au-delà de Portee * RuptureFils (cible qui s'enfuit, agent qui recule)
	RuptureFils = 1.3,
	-- Sonde du haut dans l'axe du laser, sonde du bas 8° plus bas (écartement réel du X26)
	AngleSondeBas = 8,
	-- Vitesse des sondes : 55 m/s
	VitesseSonde = 2165,
	-- Un appui sur la gâchette = cycle de 5 s à 19 impulsions par seconde
	DureeCycle = 5,
	-- Cycles maximum par cartouche (tir compris) : empêche de garder quelqu'un au sol sans fin (0 = illimité)
	CyclesMax = 3,
	-- Temps au sol après la fin du cycle avant de se relever
	Relevement = 2,
	-- Cartouches : 1 sur l'arme + réserve à la prise de l'arme
	CartouchesReserve = 3,
	CartouchesMax = 10,
	-- Contact direct (« drive stun ») sans cartouche : douleur et ralentissement, pas de chute
	ContactPortee = 45,
	ContactDuree = 2,
	ContactVitesse = 0.3,
	-- Pourcentage affiché sur l'écran CID à l'arrière
	Batterie = 99,
	Lampe = {
		Distance = 900,
		Angle = 35,
		Luminosite = 5,
		Couleur = Color(235, 240, 255),
	},
	-- Touche qui allume / éteint la lampe LED (la touche lampe torche du jeu marche aussi)
	ToucheLampe = KEY_F,
	Laser = {
		Couleur = Color(255, 20, 20),
		Taille = 6,
		-- Point vert : impact prévu de la 2e sonde (visible seulement par le tireur, à portée)
		CouleurSondeBas = Color(40, 255, 60),
	},
	-- Couleur des deux fils (cuivre isolé)
	CouleurFil = Color(150, 110, 70),
	-- Les PNJ sont aussi neutralisés
	PNJ = true,
}

