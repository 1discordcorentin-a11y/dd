-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/20-messages.lua








local N = KAVEN.Net






N.Declarer("kvn.ui.notif", {
	champs = {
		{ nom = "texte",  type = "chaine", max = 96 },
		{ nom = "genre",  type = "chaine", max = 16 },
		{ nom = "montant", type = "entier", min = -2 ^ 31, max = 2 ^ 31 },
	},
})





N.Declarer("kvn.ui.etat", {
	champs = {
		{ nom = "numero",     type = "entier", min = 0, max = 9999999 },
		{ nom = "niveau",     type = "entier", min = 0, max = 100 },
		{ nom = "xp",         type = "entier", min = 0, max = 2 ^ 31 },
		{ nom = "xp_palier",  type = "entier", min = 1, max = 2 ^ 31 },
		{ nom = "metier",     type = "chaine", max = 32 },
		{ nom = "famille",    type = "chaine", max = 16 },
		{ nom = "solde",      type = "entier", min = 0, max = 2 ^ 31 },
	},
})



N.Declarer("kvn.ui.lois", {
	champs = {
		{ nom = "texte", type = "chaine", max = 128 },
	},
})







N.Declarer("kvn.guide.nouveau", {
	champs = {
		{ nom = "joueur", type = "joueur" },
	},
})






N.Declarer("kvn.boutique.demande", {
	cadence = 1,
	champs = {
		{ nom = "modules", type = "chaine", max = 400 },
		{ nom = "source",  type = "chaine", max = 40 },
	},
})
N.Declarer("kvn.boutique.lien", {
	champs = { { nom = "url", type = "chaine", max = 800 } },
})


N.Declarer("kvn.boutique.jeu", {
	cadence = 1,
	champs = {
		{ nom = "modules", type = "chaine", max = 400 },
		{ nom = "source",  type = "chaine", max = 40 },
	},
})
N.Declarer("kvn.boutique.jeu.lien", {
	champs = { { nom = "url", type = "chaine", max = 800 } },
})
N.Declarer("kvn.boutique.jeu.achat", {
	cadence = 1,
	champs = {},
})

N.Declarer("kvn.boutique.jeu.vue", {
	cadence = 2,
	champs = {
		{ nom = "modules", type = "chaine", max = 400 },
		{ nom = "source",  type = "chaine", max = 40 },
	},
})


N.Declarer("kvn.boutique.proposer", {
	champs = {
		{ nom = "texte",   type = "chaine", max = 160 },
		{ nom = "modules", type = "chaine", max = 400 },
		{ nom = "source",  type = "chaine", max = 40 },
	},
})


N.Declarer("kvn.boutique.vue", {
	cadence = 2,
	champs = { { nom = "source", type = "chaine", max = 40 } },
})


N.Declarer("kvn.boutique.ouvrir", {
	champs = { { nom = "source", type = "chaine", max = 40 } },
})

N.Declarer("kvn.boutique.annonce", {
	champs = {
		{ nom = "nom",      type = "chaine", max = 40 },
		{ nom = "palier",   type = "chaine", max = 24 },
		{ nom = "articles", type = "chaine", max = 150 },
		{ nom = "premier",  type = "booleen" },

		{ nom = "vie",      type = "booleen" },
	},
})








N.Declarer("kvn.annonce", {
	champs = {
		{ nom = "id",      type = "chaine", max = 24 },
		{ nom = "montant", type = "entier", min = 0, max = 2 ^ 31 },
		{ nom = "nombre",  type = "entier", min = 0, max = 10000 },
		{ nom = "duree",   type = "entier", min = 0, max = 100000 },
		{ nom = "lieu",    type = "booleen" },
		{ nom = "x",       type = "entier", min = -65536, max = 65536 },
		{ nom = "y",       type = "entier", min = -65536, max = 65536 },
		{ nom = "z",       type = "entier", min = -65536, max = 65536 },
	},
})







N.Declarer("kvn_cadence", { cadence = 1, champs = {} })

