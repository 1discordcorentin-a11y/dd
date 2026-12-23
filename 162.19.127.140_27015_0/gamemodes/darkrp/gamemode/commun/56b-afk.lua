-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/56b-afk.lua






























local T = KAVEN.Terminal
local A = KAVEN.AFK or {}
KAVEN.AFK = A

A.Gain = 12750
A.Intervalle = 15 * 60


A.MinutesParJour = 10 * 60



A.Ouverture = nil
A.Fermeture = nil



A.Paliers = { { 0, 1 }, { 3600, 1.25 }, { 7200, 1.5 } }



A.Cles = {}
A.ClesParJour = 0
A.Jackpot = { chance = 1 / 18, fois = 5 }


function A.Ouvert(ts)
	if not (A.Ouverture and A.Fermeture) then return true end
	local h = KAVEN.Temps and KAVEN.Temps.Heure and KAVEN.Temps.Heure(ts)
	if not h then return true end
	return h >= A.Ouverture or h < A.Fermeture
end


function A.FermeDans(ts)
	if not (A.Ouverture and A.Fermeture) then return -1 end
	if not A.Ouvert(ts) then return -1 end
	local P = KAVEN.Temps and KAVEN.Temps.Paris and KAVEN.Temps.Paris(ts)
	if not P then return -1 end
	local maintenant = P.hour * 3600 + P.min * 60 + P.sec
	local fin = A.Fermeture * 3600
	if maintenant >= fin then fin = fin + 86400 end
	return fin - maintenant
end


function A.Palier(secondes)
	local m, suivant, dans = 1, nil, -1
	for i, p in ipairs(A.Paliers) do
		if secondes >= p[1] then
			m = p[2]
			local s = A.Paliers[i + 1]
			if s then suivant, dans = s[2], s[1] - secondes else suivant, dans = nil, -1 end
		end
	end
	return m, suivant, dans
end

A.TexteFerme = "Le Salon AFK est fermé de 16 h à 22 h. Il rouvre à 22 h."



if T then
	T.AfkRefusTerminal = T.AfkRefusTerminal or T.AfkRefus
	function T.AfkRefus(ply)
		local refus = T.AfkRefusTerminal and T.AfkRefusTerminal(ply)
		if refus then return refus end
		if not A.Ouvert() then return A.TexteFerme end
		return nil
	end
end




local N = KAVEN.Net
N.Declarer("kvn.afk.chat", { champs = {
	{ nom = "op", type = "entier", min = 1, max = 6 },
	{ nom = "nom", type = "chaine", max = 48 },
	{ nom = "a", type = "entier", min = 0, max = 2 ^ 31 },
	{ nom = "texte", type = "chaine", max = 48 },
} })

N.Declarer("kvn.afk.etat", { champs = {
	{ nom = "actif", type = "booleen" },
	{ nom = "prochain", type = "entier", min = 0, max = 86400 },
	{ nom = "montant", type = "entier", min = 0, max = 2 ^ 31 },
	{ nom = "gagne", type = "entier", min = 0, max = 2 ^ 31 },
	{ nom = "temps", type = "entier", min = 0, max = 864000 },
	{ nom = "mult", type = "reel" },
	{ nom = "multSuiv", type = "reel" },
	{ nom = "multDans", type = "entier", min = -1, max = 864000 },
	{ nom = "cleNom", type = "chaine", max = 32 },
	{ nom = "cleDans", type = "entier", min = -1, max = 864000 },
	{ nom = "clePeriode", type = "entier", min = 0, max = 864000 },
	{ nom = "cles", type = "entier", min = 0, max = 100 },
	{ nom = "fermeDans", type = "entier", min = -1, max = 86400 },
	{ nom = "jourReste", type = "entier", min = 0, max = 1000 },
	{ nom = "vip", type = "chaine", max = 24 },

	{ nom = "kristaux", type = "entier", min = 0, max = 100000 },
	{ nom = "kristalDans", type = "entier", min = -1, max = 864000 },
} })



N.Declarer("kvn.afk.evt", { champs = {
	{ nom = "op", type = "entier", min = 1, max = 5 },
	{ nom = "a", type = "entier", min = 0, max = 2 ^ 31 },
	{ nom = "jackpot", type = "booleen" },
	{ nom = "texte", type = "chaine", max = 160 },
} })






N.Declarer("kvn.afk.quitter", { cadence = 2, champs = {} })
N.Declarer("kvn.afk.serpent", { cadence = 4, champs = {
	{ nom = "op", type = "entier", min = 1, max = 2 },
	{ nom = "score", type = "entier", min = 0, max = 1000 },
} })

N.Declarer("kvn.afk.classement", { champs = {} })



N.Declarer("kvn.afk.metiers", { champs = {} })




A.Serpent = { SecondesParPomme = 0.35, ScoreMax = 445, Classement = 10 }







A.Rappels = {
	"Tu t'absentes ? Tape /afk : jusqu'à 76 500 $ de l'heure en AFK, et plus avec une carte VIP.",
	string.format("En AFK, tu gagnes même en dormant : jusqu'à 19 125 $ toutes les 15 min et %d Kristaux par heure. Tape /afk.",
		(KAVEN.VIP and KAVEN.VIP.Kristaux and KAVEN.VIP.Kristaux.AfkParHeure) or 15),
	"Bonus de fidélité en AFK : ×1,25 après 1 h, ×1,5 après 2 h. Tape /afk avant de partir.",
	"Pars pas sans taper /afk : jusqu'à 76 500 $ de l'heure, un jackpot qui peut tomber à tout moment, et un Snake pour passer le temps.",
	string.format("Tes Kristaux pour la boutique, en dormant : %d par heure en AFK. Tape /afk avant de partir.",
		(KAVEN.VIP and KAVEN.VIP.Kristaux and KAVEN.VIP.Kristaux.AfkParHeure) or 15),
}

