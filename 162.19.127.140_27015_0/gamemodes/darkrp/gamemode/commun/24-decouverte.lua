-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/24-decouverte.lua








KAVEN.Decouverte = KAVEN.Decouverte or {}
local D = KAVEN.Decouverte
local N = KAVEN.Net






D.Choix = {
	{ id = "topserveurs", titre = "Top-Serveurs", sous = "Le classement des serveurs", couleur = "#FFD166", icone = "trophee" },
	{ id = "tiktok", titre = "TikTok", sous = "Une vidéo m'a donné envie", couleur = "#F49AC1", icone = "tiktok" },
	{ id = "youtube", titre = "YouTube", sous = "Une vidéo ou un live", couleur = "#F06A5A", icone = "youtube" },
	{ id = "liste", titre = "La liste des serveurs", sous = "Dans le jeu, en cherchant un serveur", couleur = "#4EA8F0", icone = "liste" },
	{ id = "pote", titre = "Un pote", sous = "On m'en a parlé", couleur = "#22C9BE", icone = "pote",
		champTitre = "Qui ça\194\160?", champ = "Son pseudo, si tu veux" },
	{ id = "autre", titre = "Autre chose", sous = "Discord, forum, pub…", couleur = "#B78CF2", icone = "autre",
		champTitre = "Où ça\194\160?", champ = "Dis-nous où, si tu veux" },
}

D.Prime = 10000
D.Delai = 9
D.PassagesMax = 2
D.DetailMax = 40


N.Declarer("kvn.decouverte.ouvrir", {
	champs = { { nom = "prime", type = "entier", min = 0, max = 1000000 } },
})
N.Declarer("kvn.decouverte.reponse", {
	cadence = 1,
	champs = {
		{ nom = "choix",  type = "chaine", max = 20 },
		{ nom = "detail", type = "chaine", max = 40 },
	},
})
N.Declarer("kvn.decouverte.passer", { cadence = 1 })
N.Declarer("kvn.decouverte.merci", {
	champs = { { nom = "prime", type = "entier", min = 0, max = 1000000 } },
})

