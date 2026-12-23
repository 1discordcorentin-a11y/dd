-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/sh_pq.lua





KvnCosm.Declarer("pq", {
	nom = "PQ coincé",
	commande = "pq",
	annonce = "Du PQ coincé dans le pantalon. Personne ne va te le dire.",
	emplacements = { "dos_bas" },
})

KvnCosm.PQ = KvnCosm.PQ or {}
local Q = KvnCosm.PQ
Q.Modele = "models/kaven/cosmetiques/pq_v1.mdl"
Q.Bande = "kaven/cosmetiques/pq_v1/pq_bande"
Q.SonFroisse = "kaven/cosmetiques/pq_froisse.wav"
Q.SonDechire = "kaven/cosmetiques/pq_dechire.wav"

