-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/30-anticheat.lua
































KAVEN.AntiCheat = KAVEN.AntiCheat or {}
local AC = KAVEN.AntiCheat

AC.Version = 2





AC.Net = {
	cfg     = "kvn_s_cfg",
	defi    = "kvn_s_d",
	rapport = "kvn_s_r",
	capture = "kvn_s_c",
	image   = "kvn_s_i",
	avert   = "kvn_s_a",
	alerte  = "kvn_s_al",
	menu    = "kvn_s_m",
	data    = "kvn_s_dt",
	voir    = "kvn_s_v",
	leurreVoir = "kvn_s_lv",
}

if SERVER then
	for _, n in pairs(AC.Net) do util.AddNetworkString(n) end
end



AC.Actions = {
	liste = 1, dossier = 2, signaux = 3, captures = 4, voirCapture = 5,
	capturer = 6, direct = 7, directStop = 8, avertir = 9, renvoyer = 10,
	bannir = 11, blanchir = 12, noter = 13, outils = 14, reglages = 15,
	regler = 16, chercher = 17, vu = 18, garder = 19, alertes = 20,
	frein = 21, armer = 22, cobaye = 23, tireurs = 24, leurre = 25,
	leurrePreuve = 26,
	debloquer = 27,
}


AC.Image = { photo = 1, direct = 2 }



AC.MORCEAU = 30000





AC.Statuts = {
	propre    = { nom = "Propre",    rang = 0 },
	surveille = { nom = "A l'oeil",  rang = 1 },
	suspect   = { nom = "Suspect",   rang = 2 },
	flagrant  = { nom = "Flagrant",  rang = 3 },
}
AC.OrdreStatuts = { "propre", "surveille", "suspect", "flagrant" }


AC.Categories = {
	aim       = "Visée",
	mouvement = "Mouvement",
	client    = "Jeu modifié",
	props     = "Props",
	crash     = "Crash / lag",
	exploit   = "Exploit",
}
AC.OrdreCategories = { "aim", "mouvement", "client", "props", "crash", "exploit" }

