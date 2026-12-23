-- oink.industries
-- lua source: addons/kvn_noel/lua/kvn_noel/sh_cadeaux.lua




KVN_NOEL = KVN_NOEL or {}
local N = KVN_NOEL

N.Cadeaux = {

	EcartMin = 360, EcartMax = 720,
	Premier = { 120, 480 },


	Duree = 1200,
	MaxEnMeme = 3,
	Tic = 5,
	LoinDesJoueurs = 700,
	LoinDesAutres = 1500,
	Recents = 12,









	Min = 10000, Max = 500000, Alpha = 1.2, Arrondi = 500,
	SeuilGros = 400000, GrosParJour = 3,
	PlafondJour = 9000000,
	SeuilAnnonce = 250000,



	Portee = 120,
	Delai = 0.5,
	Motif = "noel_cadeau",


	Modeles = { "models/kaven/noel/jeu/cadeau_rouge.mdl", "models/kaven/noel/jeu/cadeau_vert.mdl",
		"models/kaven/noel/jeu/cadeau_creme.mdl" },
	ModeleSecours = "models/props_junk/cardboard_box004a.mdl",
	Son = "kaven/noel/jeu/cadeau_pris.wav",
	SonScintille = "kaven/noel/jeu/scintille.wav",






	Morceaux = {
		{ base = "models/kaven/noel/jeu/cadeau_rouge", ruban = "models/kaven/noel/jeu/ruban_or" },
		{ base = "models/kaven/noel/jeu/cadeau_vert", ruban = "models/kaven/noel/jeu/ruban_satin" },
		{ base = "models/kaven/noel/jeu/cadeau_creme", ruban = "models/kaven/noel/jeu/ruban_satin" },
	},
	SonOuverture = "kaven/noel/jeu/ouverture.wav",
	SonTic = "kaven/noel/jeu/tic.wav",
	SonGros = "kaven/noel/jeu/gros_lot.wav",
}


function N.PapierDe(index)
	return (math.floor(tonumber(index) or 0) % 3) + 1
end



function N.TirerGain(grosPermis, alea)
	local C = N.Cadeaux
	alea = alea or math.random
	local umin = grosPermis and 0 or (C.Min / C.SeuilGros) ^ C.Alpha
	local u = umin + (1 - umin) * alea()
	if u <= 1e-12 then u = 1e-12 end
	local x = C.Min * u ^ (-1 / C.Alpha)
	x = math.floor(math.min(x, C.Max) / C.Arrondi + 0.5) * C.Arrondi
	x = math.Clamp(x, C.Min, C.Max)
	if not grosPermis and x >= C.SeuilGros then x = C.SeuilGros - C.Arrondi end
	return x, x >= C.SeuilGros
end

