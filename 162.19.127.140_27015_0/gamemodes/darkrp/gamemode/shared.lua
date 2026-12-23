-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/shared.lua











DeriveGamemode("darkrp_socle")






GM.Name    = "DarkRP"
GM.Author  = "KAVEN"
GM.Version = "0.1.0"

KAVEN = KAVEN or {}
KAVEN.Version = GM.Version





KAVEN.ServerId = 1



KAVEN.Saison = 0




KAVEN.Textes = KAVEN.Textes or {}
KAVEN.Langue = "fr"

function KAVEN.T(cle, ...)
	local t = KAVEN.Textes[cle]
	if not t then return "[" .. cle .. "]" end
	if select("#", ...) == 0 then return t end
	return string.format(t, ...)
end

KAVEN.Textes["ville"]            = "la ville"
KAVEN.Textes["regie"]            = "la Regie"




KAVEN.Textes["argent_jeu"]       = "$"
KAVEN.Textes["monnaie_achetee"]  = "Kristaux"
KAVEN.Textes["monnaie_gagnee"]   = "Echos"
KAVEN.Textes["journal_ouvert"]   = "Journal de l'argent ouvert, %d ecritures deja en base."
KAVEN.Textes["journal_ecriture"] = "%s : %+d %s, solde %d, motif %s"

