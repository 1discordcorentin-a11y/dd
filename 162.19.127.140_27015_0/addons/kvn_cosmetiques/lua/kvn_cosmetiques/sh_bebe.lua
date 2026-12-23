-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/sh_bebe.lua






KvnCosm.Declarer("bebe", {
	nom = "Bébé en porte-bébé",
	commande = "bebe",
	annonce = "Un bébé dans un porte-bébé. Attention à ses petites oreilles quand tu tires.",
	emplacements = { "poitrine" },
})

KvnCosm.Bebe = KvnCosm.Bebe or {}
local B = KvnCosm.Bebe
B.Modele = "models/kaven/cosmetiques/bebe_v2.mdl"
B.ModeleOreilles = "models/kaven/cosmetiques/bebe_oreilles_v2.mdl"
B.Garde = 1.2

