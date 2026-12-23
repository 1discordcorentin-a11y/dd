-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/sh_hotdog.lua




KvnCosm.Declarer("hotdog", {
	nom = "Hot-dog sur l'épaule",
	commande = "hotdog",
	annonce = "Hot-dog sur l'épaule ! Attention, ça coule.",
	emplacements = { "epaule" },
})

KvnCosm.Hotdog = KvnCosm.Hotdog or {}
local H = KvnCosm.Hotdog
H.Modele = "models/kaven/cosmetiques/hotdog_t2.mdl"
H.ModeleFilet = "models/kaven/cosmetiques/hotdog_filet_t2.mdl"
H.ModeleGoutte = "models/kaven/cosmetiques/hotdog_goutte_t2.mdl"
H.ModeleTache = "models/kaven/cosmetiques/hotdog_tache_t2.mdl"

