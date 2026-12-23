-- oink.industries
-- lua source: addons/kvn_ciel/lua/kvn_ciel/sh_config.lua










KvnCiel = KvnCiel or {}

local C = {}
KvnCiel.Config = C

C.Carte = "rp_rockford_kaven"
C.Periode = 7200
C.PeriodeMin, C.PeriodeMax = 120, 86400





C.Etapes = {
	{ cle = "plein_jour", titre = "plein jour", duree = 72, de = "jour", a = "jour" },
	{ cle = "montee", titre = "l'heure dorée monte", duree = 12, de = "jour", a = "doree" },
	{ cle = "doree", titre = "heure dorée", duree = 6, de = "doree", a = "doree" },
	{ cle = "coucher", titre = "coucher du soleil", duree = 8, de = "doree", a = "soir" },
	{ cle = "soiree", titre = "soirée", duree = 16, de = "soir", a = "soir" },
	{ cle = "aube", titre = "aube", duree = 6, de = "soir", a = "jour", bosse = 0.35 },
}
C.Jour = { plein_jour = true, montee = true, doree = true }






C.CielsNatifs = { kaven_jour = "dessus", sky_venice = "fond" }


C.Matieres = "kaven/ciel/"
C.Faces = { "n", "s", "e", "o", "haut", "bas" }
C.Rayon = 1000






C.Couleurs = {
	jour = { horizon = { 206, 228, 246 }, zenith = { 88, 146, 214 }, brouillard = { 213, 237, 255 } },
	doree = { horizon = { 250, 205, 150 }, zenith = { 118, 150, 200 }, brouillard = { 240, 204, 160 } },
	soir = { horizon = { 236, 148, 112 }, zenith = { 70, 72, 128 }, brouillard = { 214, 146, 128 } },
}





C.Brouillard = {
	jour = { debut = 500, fin = 74079.23, densite = 0.8 },
	doree = { debut = 420, fin = 62000, densite = 0.82 },
	soir = { debut = 320, fin = 48000, densite = 0.85 },
}




C.Ciel3D = {
	jour = { debut = 500, fin = 74079.23, densite = 0.8 },
	doree = { debut = 400, fin = 58000, densite = 0.84 },
	soir = { debut = 300, fin = 44000, densite = 0.9 },
}






C.Teinte = {
	jour = { gain = { 1, 1, 1 }, releve = 0 },
	doree = { gain = { 1, 0.955, 0.87 }, releve = 0.03 },
	soir = { gain = { 0.93, 0.82, 0.75 }, releve = 0.07 },
}




C.Dehors = {
	intervalle = 0.4,
	lissage = 1.2,
	saut = 600,
	hauteur = 8000,
	inclinaison = 80,
	lateral = 220,
	sortie = 180,
	gainLateral = 1.6,


	sousLaVille = -4000,
}


CreateConVar("kvn_ciel_actif", "1", FCVAR_REPLICATED, "KAVEN : cycle du ciel jour / soirée (1 oui, 0 non)")

