-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/sh_helico.lua





KvnCosm.Declarer("helico", {
	nom = "Hélico de poche",
	commande = "helico",
	annonce = "Hélico de poche ! Il ne te lâche plus.",
	emplacements = { "airs" },
})

KvnCosm.Helico = KvnCosm.Helico or {}
local H = KvnCosm.Helico

H.Modele = "models/kaven/cosmetiques/helico_v4.mdl"
H.ModeleRotor = "models/kaven/cosmetiques/helico_rotor_v4.mdl"
H.SonRotor = "kaven/cosmetiques/helico_rotor.wav"
H.SonBip = "kaven/cosmetiques/helico_bip.wav"
H.SonCrash = "kaven/cosmetiques/helico_crash.wav"

