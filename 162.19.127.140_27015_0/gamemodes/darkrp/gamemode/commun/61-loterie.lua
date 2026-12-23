-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/61-loterie.lua








local N = KAVEN.Net
KAVEN.Loterie = KAVEN.Loterie or {}



N.Declarer("kvn.loterie", {
	champs = {
		{ nom = "etat",    type = "chaine", max = 8 },
		{ nom = "mise",    type = "entier", min = 0, max = 2 ^ 31 },
		{ nom = "joueurs", type = "entier", min = 0, max = 1000 },
		{ nom = "duree",   type = "entier", min = 0, max = 600 },
		{ nom = "maire",   type = "chaine", max = 64 },
		{ nom = "gagnant", type = "chaine", max = 64 },
		{ nom = "gain",    type = "entier", min = 0, max = 2 ^ 31 },
		{ nom = "toi",     type = "booleen" },
	},
})

