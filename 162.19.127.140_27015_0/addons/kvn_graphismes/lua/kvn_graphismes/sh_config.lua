-- oink.industries
-- lua source: addons/kvn_graphismes/lua/kvn_graphismes/sh_config.lua






KvnGraphismes = KvnGraphismes or {}

local C = {}
KvnGraphismes.Config = C

C.Reglage = "kaven"
C.Dossier = "kvn_graphismes"





KvnGraphismes.Reglages = {

	kaven = {
		contraste = 0.22,
		pivot = 0.43,
		ombres = 0.05,
		luminosite = 0.03,
		vibrance = 1.25,
		saturation = 0.22,
		chromaRef = 0.26,
		neutresBas = 0.012, neutres = 0.045,
		clairs = { depuis = 0.62, jusqua = 0.8, chroma = 0.03 },
		peau = 0.4,
		peauTeinte = 48,
		peauLargeur = 30,
		noirSeuil = 0.08,
		genou = 0.86,

		teinteLumieres = { a = 0, b = 0.012, depuis = 0.5, fin = 0.9, surCouleurs = true, couleurDe = 0.035, couleurA = 0.07 },
		intensite = 1,
	},

	doux = {
		contraste = 0.18, pivot = 0.42, ombres = 0.04, luminosite = 0.02,
		vibrance = 0.95, saturation = 0.18, chromaRef = 0.26,
		neutresBas = 0.012, neutres = 0.045, clairs = { depuis = 0.62, jusqua = 0.8, chroma = 0.03 },
		peau = 0.4, peauTeinte = 48, peauLargeur = 30, noirSeuil = 0.08, genou = 0.84,
		intensite = 1,
	},
}






C.Repli = {
	["$pp_colour_addr"] = 0.0045, ["$pp_colour_addg"] = 0.0069, ["$pp_colour_addb"] = 0.0078,
	["$pp_colour_brightness"] = 0.032, ["$pp_colour_contrast"] = 1.073, ["$pp_colour_colour"] = 1.68,
	["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}





function KvnGraphismes.Fichier(copie)
	local p = KvnGraphismes.Reglages[C.Reglage]
	local empreinte = util.CRC(KvnGraphismes.LUT.Empreinte(p))
	local nom = C.Dossier .. "/" .. C.Reglage .. "_" .. empreinte .. "_" .. (copie or "a") .. ".dat"
	return nom, "data/" .. nom
end

