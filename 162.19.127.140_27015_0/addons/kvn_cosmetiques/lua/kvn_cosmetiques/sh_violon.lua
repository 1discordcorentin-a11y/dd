-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/sh_violon.lua






KvnCosm.Declarer("violon", {
	nom = "Le plus petit violon du monde",
	commande = "violon",
	annonce = "Le plus petit violon du monde est sur ton épaule. Il attend ton prochain malheur.",
	emplacements = { "epaule_g" },
})

KvnCosm.Violon = KvnCosm.Violon or {}
local V = KvnCosm.Violon
V.Modele = "models/kaven/cosmetiques/violon_v1.mdl"
V.Son = "kaven/cosmetiques/violon_triste.wav"
V.Duree = 9.6

V.MORT, V.MENOTTES, V.ARRETE = 1, 2, 3

