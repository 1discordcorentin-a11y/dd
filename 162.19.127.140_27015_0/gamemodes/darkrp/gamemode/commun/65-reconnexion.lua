-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/65-reconnexion.lua

















KAVEN.Reconnexion = KAVEN.Reconnexion or {}
local R = KAVEN.Reconnexion



R.Coupe = { 5, 59, 57 }
R.Annonce = 60


R.Adresse = "https://kaven-etat.vercel.app/api/etat"




function R.CoupeDuJour(ts)
	local T = KAVEN.Temps
	ts = ts or os.time()
	local c = T.Minuit(ts) + R.Coupe[1] * 3600 + R.Coupe[2] * 60 + R.Coupe[3]
	for _, essai in ipairs({ c, c - 3600, c + 3600 }) do
		local p = T.Paris(essai)
		if p.hour == R.Coupe[1] and p.min == R.Coupe[2] then return essai end
	end
	return c
end

KAVEN.Net.Declarer("kvn.reco.annonce", {
	cadence = 1,
	champs = {
		{ nom = "dans", type = "entier", min = 0, max = 3600 },
	},
})

