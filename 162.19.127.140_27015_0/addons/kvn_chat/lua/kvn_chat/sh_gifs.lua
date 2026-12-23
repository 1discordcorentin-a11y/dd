-- oink.industries
-- lua source: addons/kvn_chat/lua/kvn_chat/sh_gifs.lua





















KvnChat = KvnChat or {}
KvnChat.Gif = KvnChat.Gif or {}
local G = KvnChat.Gif


G.Categories = {
	{ cle = "reactions", nom = "Réactions", icone = "astonished" },
	{ cle = "rire", nom = "Rire", icone = "joy" },
	{ cle = "ouinon", nom = "Oui, non", icone = "thumbsup" },
	{ cle = "salut", nom = "Salut, merci", icone = "wave" },
	{ cle = "fete", nom = "Bravo, fête", icone = "tada" },
	{ cle = "emotions", nom = "Émotions", icone = "sob" },
	{ cle = "ville", nom = "La ville", icone = "police_car" },
	{ cle = "chill", nom = "Chill", icone = "sunglasses" },
	{ cle = "culte", nom = "Culte français", icone = "flag_fr" },
}

local BANQUE = {

	{ "choque", "aWPGuTlDqq2yc", 380, "reactions", "choque choc oh mon dieu omg surpris" },
	{ "wow", "5VKbvrjxpVJCM", 250, "reactions", "wow choque surpris incroyable" },
	{ "chat_choque", "PUBxelwT57jsQ", 288, "reactions", "chat choque surpris bouche ouverte" },
	{ "mefiant", "Byz7OVPD5Q0lT1fwz2", 200, "reactions", "mefiant louche regard de cote quoi" },
	{ "louche", "ANbD1CCdA3iI8", 266, "reactions", "louche mefiant pas sur doute" },
	{ "malaise", "ZmM3OWeJ73016zKZ4x", 150, "reactions", "malaise genant gene regard" },
	{ "facepalm", "TJawtKM6OCKkvwCIqX", 272, "reactions", "facepalm honte desespoir consterne" },
	{ "yeux_ciel", "qmfpjpAT2fJRK", 262, "reactions", "yeux au ciel blase saoule" },
	{ "popcorn", "pUeXcg80cO8I8", 266, "reactions", "popcorn drama spectacle" },
	{ "malin", "d3mlE7uhX8KFgEmY", 358, "reactions", "malin reflechir astuce idee" },
	{ "calcul", "WRQBXSCnEFJIuxktnw", 314, "reactions", "calcul confus perdu comprends pas reflechir" },
	{ "tout_va_bien", "NTur7XlVDUdqM", 356, "reactions", "tout va bien feu incendie calme" },

	{ "rire", "BFYLNwlsSNtcc", 202, "rire", "rire mdr lol ptdr" },
	{ "fou_rire", "XBCJIv6xAyDfrajXoe", 240, "rire", "fou rire mdr lol" },
	{ "larmes", "CoDp6NnSmItoY", 302, "rire", "rire larmes mdr ptdr" },
	{ "omar", "nP68vWNLiNmnqAeyGB", 280, "rire", "omar sy rire content" },
	{ "moqueur", "27EbORLGRmOi4dLm27", 200, "rire", "moqueur moquerie rire louis de funes" },
	{ "nelson", "Q8OOs80Hb5Bj1qNA1d", 210, "rire", "ha ha moquerie nelson" },
	{ "ricane", "dtGIRL0FDp6nnOPGb5", 266, "rire", "ricane rire chien" },
	{ "jerry", "fUYhyT9IjftxrxJXcE", 244, "rire", "jerry souris rire mdr" },
	{ "explose", "7bWMaRbwFJwm1jlPCl", 202, "rire", "explose de rire mdr dessin" },
	{ "lezard", "j3zyLmBRIJDVLMQxcS", 356, "rire", "lezard mdr mort de rire" },
	{ "bebe_dino", "T3Vx6sVAXzuG4", 330, "rire", "bebe dinosaure rire mdr" },

	{ "yes", "89x4osEodHEoo", 148, "ouinon", "oui yes gagne" },
	{ "ouais", "DffShiJ47fPqM", 302, "ouinon", "ouais oui yes trop bien" },
	{ "ouiii", "JiUatNrAt4dhNJSJAW", 200, "ouinon", "oui yes gagne" },
	{ "kermit_oui", "pFuQkU1HWZ4khyVYFt", 266, "ouinon", "oui kermit content" },
	{ "pouce", "9Ai5dIk8xvBm0", 240, "ouinon", "ok pouce daccord bean" },
	{ "chat_ok", "rMEJyjch7L1tlRlCl3", 214, "ouinon", "ok pouce chat daccord" },
	{ "mouton_ok", "tIeCLkB8geYtW", 254, "ouinon", "ok daccord parfait mouton" },
	{ "non", "fXnRObM8Q0RkOmR5nf", 200, "ouinon", "non no" },
	{ "noooon", "JYZ397GsFrFtu", 244, "ouinon", "non noooon" },
	{ "pas_question", "23BST5FQOc8k8", 324, "ouinon", "non pas question refus" },

	{ "coucou", "Cmr1OMJ2FN0B2", 200, "salut", "salut coucou bonjour" },
	{ "ralph", "ASd0Ukj0y3qMM", 266, "salut", "salut coucou bonjour" },
	{ "groot", "3o7budMRwZvNGJ3pyE", 180, "salut", "salut coucou groot" },
	{ "chat_coucou", "FJ0yDY9uAHzxLeKfIn", 204, "salut", "salut coucou chat" },
	{ "bonjour", "C6AyxuZ4QjUzqzVZnj", 200, "salut", "bonjour salut france" },
	{ "merci", "RQh8FzNj0EUE6BCHqu", 200, "salut", "merci beaucoup" },
	{ "merci_chien", "ggnKdPO2HJqnm2uVbT", 206, "salut", "merci chien" },
	{ "touche", "fWfowxJtHySJ0SGCgN", 200, "salut", "merci touche emu" },
	{ "bisous", "iX4b147qK8pRfdVN4b", 250, "salut", "bisous coeur" },
	{ "au_revoir", "hwAn6MPeMgsp2", 356, "salut", "au revoir bye salut" },
	{ "prince", "Wx7wY2HQSqRyw", 248, "salut", "je men vais comme un prince au revoir bye" },

	{ "bravo", "QTAVEex4ANH1pcdg16", 240, "fete", "bravo applaudir" },
	{ "applaudir", "ytTYwIlbD1FBu", 200, "fete", "bravo applaudir clap" },
	{ "gg", "TYrch3lM9mHjLmJfAw", 200, "fete", "gg bien joue victoire" },
	{ "roi", "Jp4dchTKX6BzGkZ5DL", 200, "fete", "roi couronne champion fier" },
	{ "trop_content", "Na33dsU2umStO", 256, "fete", "content heureux joie" },
	{ "victoire", "kfRlTZDvhLCPvOEey8", 200, "fete", "fete victoire content" },
	{ "gru", "13Iu9mjLpXF0ek", 354, "fete", "danse fete gru" },
	{ "kermit_danse", "8m4R4pvViWtRzbloJ1", 166, "fete", "danse fete kermit" },
	{ "danse", "BlVnrxJgTGsUw", 166, "fete", "danse content joie" },
	{ "snoopy", "5xaOcLGvzHxDKjufnLW", 292, "fete", "danse fete snoopy" },
	{ "mario", "atQF1zaSGq8s8", 194, "fete", "danse fete mario" },

	{ "triste", "3oEjI80DSa1grNPTDq", 260, "emotions", "triste seul deprime" },
	{ "pleure", "10tIjpzIu8fe0", 334, "emotions", "pleure triste larmes" },
	{ "sanglots", "hppWdK8gcmzXq", 252, "emotions", "pleure triste sanglots" },
	{ "colere", "11tTNkNy1SdXGg", 360, "emotions", "colere rage enerve" },
	{ "grrr", "tZiLOffTNGoak", 292, "emotions", "colere enerve grrr" },
	{ "rage_quit", "M6TiHJCalbjaWzzBmv", 200, "emotions", "rage quit colere table" },
	{ "peur", "SUBxai0moNW7K", 298, "emotions", "peur terrifie cache" },
	{ "stress", "DUuyU3KyYGLNS", 268, "emotions", "stress angoisse ongles" },
	{ "calin", "EvYHHSntaIl5m", 222, "emotions", "calin amour" },
	{ "amour", "iY25xIloX4bkwhcJJG", 200, "emotions", "amour coeur mignon" },
	{ "coeur", "jWRnA7aBoUOvsiAzJB", 200, "emotions", "coeur amour" },

	{ "police", "x0GeFXErpcRk4", 266, "ville", "police voiture gyrophare sirene" },
	{ "gendarme", "G5CoKPt7xtiI8", 356, "ville", "gendarme police louis de funes" },
	{ "poursuite", "RYjnzPS8u0jAs", 268, "ville", "poursuite police voiture" },
	{ "menottes", "3o6nV7M3xzXKTOSZz2", 266, "ville", "menottes arrestation police" },
	{ "prison", "P2xf5nPyu5WP6", 264, "ville", "prison taule" },
	{ "braquage", "5kFzxJ85fSgCqSoPig", 255, "ville", "braquage casa de papel masque" },
	{ "fuite", "v4dMpDlTz7TtTshfsr", 200, "ville", "fuite courir sauve qui peut" },
	{ "parrain", "NZBpOC0ZD0aoU", 167, "ville", "parrain mafia boss" },
	{ "billets", "JpG2A9P3dPHXaTYrwu", 356, "ville", "argent billets riche" },
	{ "picsou", "26FPLMDDN5fJCir0A", 264, "ville", "argent riche picsou" },
	{ "tas_de_billets", "X8omQqfFyeq1a", 354, "ville", "argent riche tas billets" },
	{ "explosion", "GWir0luSQnBpbbvqwM", 190, "ville", "explosion boum" },
	{ "pompier", "iZ0tdFLjCgE3Y9wAvi", 356, "ville", "pompier feu incendie" },
	{ "ambulance", "76bLpDobEDBpnuIpdB", 200, "ville", "ambulance urgence medecin" },

	{ "piscine", "A6aHBCFqlE0Rq", 268, "chill", "chill detente vacances" },
	{ "chat_cool", "5gXYzsVBmjIsw", 273, "chill", "cool lunettes chat" },
	{ "attente", "QBd2kLB5qDmysEXre9", 334, "chill", "attendre attente" },
	{ "squelette", "QZyBvNVaMbIZ9yadec", 200, "chill", "attendre longtemps squelette" },
	{ "ennui", "tXL4FHPSnVJ0A", 298, "chill", "ennui attendre" },
	{ "blase", "RKS1pHGiUUZ2g", 308, "chill", "ennui blase" },
	{ "fatigue", "xchUhdPj5IRyw", 270, "chill", "fatigue epuise" },
	{ "dodo", "mkhMTALnrYRLnuoe5P", 266, "chill", "dodo dormir sommeil" },
	{ "endormi", "ZOrTflIqFmP0k", 260, "chill", "dodo dormir fatigue" },
	{ "faim", "vdbrUjzrUEGly", 268, "chill", "faim manger" },

	{ "pas_faux", "XknChYwfPnp04", 244, "culte", "cest pas faux kaamelott" },
	{ "on_en_a_gros", "zrCSvFfl2fP7W", 358, "culte", "on en a gros kaamelott" },
	{ "au_bucher", "bZHv7NWtiakmI", 362, "culte", "au bucher kaamelott" },
	{ "okay", "IRYJLJtMs0eOI", 374, "culte", "okay les visiteurs" },
	{ "jour_nuit", "l0MYKUoH722MdNJv2", 306, "culte", "jour nuit les visiteurs" },
	{ "tu_bluffes", "W3a9TG1jArCFcLFID6", 200, "culte", "tu bluffes martoni cite de la peur" },
	{ "carioca", "VSbPOON0GR3fq", 350, "culte", "carioca danse cite de la peur" },
	{ "hyper_content", "2Y9DAOIpfE74T41fCT", 200, "culte", "hyper content cite de la peur" },
	{ "pour_vous_servir", "XwYRccbV0jWkU", 234, "culte", "oss 117 pour vous servir" },
	{ "rabbi_jacob", "PjzEv0pSn85fM9OrEk", 200, "culte", "danse rabbi jacob louis de funes" },
}



G.ParCode, G.Liste = {}, {}
do
	local categories = {}
	for _, c in ipairs(G.Categories) do
		c.liste = {}
		categories[c.cle] = c
	end
	for _, l in ipairs(BANQUE) do
		local g = { code = l[1], id = l[2], w = l[3], h = 200, cat = l[4],

			mots = " " .. l[5] .. " " .. string.gsub(l[1], "_", " ") .. " " }
		G.ParCode[g.code] = g
		G.Liste[#G.Liste + 1] = g
		local c = categories[g.cat]
		if c then c.liste[#c.liste + 1] = g end
	end
end




function G.Valide(code)
	return isstring(code) and G.ParCode[code] ~= nil
end

function G.Jeton(code)
	return "[gif:" .. code .. "]"
end


function G.Lire(texte)
	if not isstring(texte) then return nil end
	local debut = 1
	while true do
		local d, f, code = string.find(texte, "%[gif:([%w_]+)%]", debut)
		if not d then return nil end
		if G.ParCode[code] then return code, d, f end
		debut = f + 1
	end
end




function G.Url(code, grand)
	local g = G.ParCode[code]
	if not g then return nil end
	return "https://media.giphy.com/media/" .. g.id .. (grand and "/200.webp" or "/100.webp")
end


function G.Taille(code)
	local g = G.ParCode[code]
	if g then return g.w, g.h end
	return nil
end




local SANS_ACCENT = {
	["à"] = "a", ["â"] = "a", ["ä"] = "a", ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e", ["î"] = "i", ["ï"] = "i",
	["ô"] = "o", ["ö"] = "o", ["ù"] = "u", ["û"] = "u", ["ü"] = "u", ["ç"] = "c", ["œ"] = "oe",
	["À"] = "a", ["Â"] = "a", ["É"] = "e", ["È"] = "e", ["Ê"] = "e", ["Î"] = "i", ["Ô"] = "o", ["Û"] = "u", ["Ç"] = "c",
}
local function simple(s)
	return string.lower((string.gsub(s, "[\195\197][\128-\191]", SANS_ACCENT)))
end


function G.Chercher(q)
	local mots = {}
	for m in string.gmatch(simple(tostring(q or "")), "[%w]+") do mots[#mots + 1] = " " .. m end
	local sortie = {}
	if #mots == 0 then return sortie end
	for _, g in ipairs(G.Liste) do
		local ok = true
		for _, m in ipairs(mots) do
			if not string.find(g.mots, m, 1, true) then ok = false break end
		end
		if ok then sortie[#sortie + 1] = g end
	end
	return sortie
end

