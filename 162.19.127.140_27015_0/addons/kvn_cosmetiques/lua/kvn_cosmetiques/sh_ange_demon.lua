-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/sh_ange_demon.lua











KvnCosm.Declarer("ange_demon", {
	nom = "L'ange et le démon",
	commande = "ange",
	annonce = "Un ange sur une épaule, un démon sur l'autre. À toi de choisir lequel tu nourris.",

	emplacements = { "epaule", "epaule_g" },
})

KvnCosm.AngeDemon = KvnCosm.AngeDemon or {}
local A = KvnCosm.AngeDemon
A.ModeleAnge = "models/kaven/cosmetiques/ange_v1.mdl"
A.ModeleDemon = "models/kaven/cosmetiques/demon_v1.mdl"
A.NW = "kvn_ange_demon"
A.Echelle = { 0.55, 1.45 }





A.PlancherPolice = 60

