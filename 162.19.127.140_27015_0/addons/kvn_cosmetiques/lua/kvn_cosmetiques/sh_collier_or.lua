-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/sh_collier_or.lua






KvnCosm.Declarer("collier_or", {
	nom = "Collier en or",
	commande = "collier",
	annonce = "Collier en or au cou, médaillon KAVEN serti. Ça brille, ça pèse, ça fait cling cling.",
	emplacements = { "cou" },
})

KvnCosm.Collier = KvnCosm.Collier or {}
local C = KvnCosm.Collier
C.ModeleChaine = "models/kaven/cosmetiques/collier_chaine_t3.mdl"
C.ModelePendentif = "models/kaven/cosmetiques/collier_pendentif_t3.mdl"
C.TeteOr = false

