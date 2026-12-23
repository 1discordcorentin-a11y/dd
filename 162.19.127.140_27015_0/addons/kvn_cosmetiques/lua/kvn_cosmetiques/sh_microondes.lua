-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/sh_microondes.lua





KvnCosm.Declarer("microondes", {
	nom = "Micro-ondes sur la tête",
	commande = "microondes",
	annonce = "Micro-ondes sur la tête ! Attention, ça chauffe.",



	emplacements = { "tete", "epaule", "epaule_g" },
})

KvnCosm.Microondes = KvnCosm.Microondes or {}
local M = KvnCosm.Microondes

M.Modele = "models/kaven/cosmetiques/microondes_t4.mdl"
M.MatiereAllumee = "kaven/cosmetiques/microondes_t4/interieur_allume"
M.SonBourdon = "kaven/cosmetiques/microondes_bourdon.wav"
M.SonDing = "kaven/cosmetiques/microondes_ding.wav"

