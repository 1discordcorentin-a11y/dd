-- oink.industries
-- lua source: addons/kvn_serflex/lua/kvn_serflex/sh_gestes_vues.lua


KvnSerflex.Vues = {
	attente = { duree = 3.6 },
	sortir = { duree = 0.62 },
	ligoter = { duree = 2.0, sangle = { 1.06, 2.0 } },
	ligoter_fin = { duree = 0.62 },
	ruban = { duree = 1.6, rouleau = { 0.0, 1.6 }, bande = { 0.25, 0.8 } },
	ruban_face = { duree = 1.6, rouleau = { 0.0, 1.1 }, bande = { 0.25, 0.8 } },
	foulard = { duree = 1.8, foulard = { 0.0, 0.8 }, pan = { 1.02, 1.5 } },
	foulard_face = { duree = 1.8, foulard = { 0.0, 0.8 }, pan = { 1.0, 1.001 } },
	ruban_retirer = { duree = 0.9, bande = { 0.43, 0.9 } },
	foulard_retirer = { duree = 0.95, foulard = { 0.38, 0.95 } },
	cutter = { duree = 1.35, cutter = { 0.0, 1.35 } },
	defaire = { duree = 1.6 },
	saisir = { duree = 0.8 },
	saisir_s = { duree = 0.8 },
	accrocher = { duree = 1.25, anneau = { 0.0, 0.58 }, sangle = { 0.0, 1.02 } },
	pousser = { duree = 0.75 },
	palper = { duree = 1.25 },
	voler = { duree = 1.1 },
	manie = { duree = 1.3 },
}

KvnSerflex.Tenue = { Vector(4.121, -2.006, -1.272), Angle(-65.560, 168.621, 56.555) }

