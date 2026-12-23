-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/sh_gants_boxe.lua





KvnCosm.Declarer("gants_boxe", {
	nom = "Gants de boxe",
	commande = "gants",
	annonce = "Gants de boxe enfilés ! Chaque coup de poing fait POW.",
	emplacements = { "mains" },
})

KvnCosm.Gants = KvnCosm.Gants or {}
local G = KvnCosm.Gants


G.ModeleD = "models/kaven/cosmetiques/gant_boxe_wk5_d.mdl"
G.ModeleG = "models/kaven/cosmetiques/gant_boxe_wk5_g.mdl"
G.Poings = "weapon_fists"


G.EFFET_COUP = 1
G.EFFET_CROCHET = 2
G.EFFET_KO = 3

