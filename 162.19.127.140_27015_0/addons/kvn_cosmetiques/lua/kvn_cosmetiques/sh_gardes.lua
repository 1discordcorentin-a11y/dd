-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/sh_gardes.lua





KvnCosm.Declarer("gardes", {
	nom = "Gardes du corps de poche",
	commande = "gardes",
	annonce = "Deux gardes du corps de poche. Petits, mais très sérieux.",
	emplacements = { "sol" },
})

KvnCosm.Gardes = KvnCosm.Gardes or {}
local G = KvnCosm.Gardes
G.Modeles = { "models/humans/mafia/male_04.mdl", "models/humans/mafia/male_07.mdl" }
G.Arme = "models/weapons/w_pistol.mdl"
G.Echelle = 0.24

