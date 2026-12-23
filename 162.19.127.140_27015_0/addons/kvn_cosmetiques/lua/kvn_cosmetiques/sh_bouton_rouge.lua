-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/sh_bouton_rouge.lua







KvnCosm.Declarer("bouton_rouge", {
	nom = "Gros bouton rouge",
	commande = "bouton",
	annonce = "Gros bouton rouge sur la poitrine. Surtout, que personne n'appuie dessus !",
	emplacements = { "poitrine" },
})

KvnCosm.Bouton = KvnCosm.Bouton or {}
local B = KvnCosm.Bouton
B.Modele = "models/kaven/cosmetiques/bouton_rouge_v2.mdl"
B.ModeleDome = "models/kaven/cosmetiques/bouton_rouge_dome_v2.mdl"
B.Sons = {
	clic = "kaven/cosmetiques/bouton_clic.wav",

	prout = "kaven/cosmetiques/bouton_prout.wav",
	trombone = "kaven/cosmetiques/bouton_trombone.wav",
	boing = "kaven/cosmetiques/bouton_boing.wav",
	confettis = "kaven/cosmetiques/bouton_confettis.wav",
	fusee = "kaven/cosmetiques/bouton_fusee.wav",
	gonfle = "kaven/cosmetiques/bouton_gonfle.wav",
}

B.EFFETS = { "confettis", "prout", "gonfle", "fusee", "trombone", "boing" }
B.Portee = 95
B.Recharge = 3
B.RechargeAppui = 1


B.ZoneX = { -6, 3 }
B.ZoneZ = { 1.5, 10 }

