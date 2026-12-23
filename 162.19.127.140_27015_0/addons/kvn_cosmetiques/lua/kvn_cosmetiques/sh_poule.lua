-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/sh_poule.lua





KvnCosm.Declarer("poule", {
	nom = "Poule sur la tête",
	commande = "poule",
	annonce = "Une poule sur la tête. Saute, et tu verras.",

	emplacements = { "tete" },
})

KvnCosm.Poule = KvnCosm.Poule or {}
local P = KvnCosm.Poule
P.Modele = "models/kaven/cosmetiques/poule_v2.mdl"
P.ModeleOeuf = "models/kaven/cosmetiques/oeuf_v1.mdl"
P.Tache = "kaven/cosmetiques/poule_v1/oeuf_tache"
P.SonCot = "kaven/cosmetiques/poule_cot.wav"
P.SonPonte = "kaven/cosmetiques/poule_ponte.wav"
P.SonCasse = "kaven/cosmetiques/oeuf_casse.wav"
P.Recharge = 2

