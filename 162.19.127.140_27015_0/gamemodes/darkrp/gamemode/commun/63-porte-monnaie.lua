-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/63-porte-monnaie.lua


















KAVEN.Credits = KAVEN.Credits or {}
local K = KAVEN.Credits
local N = KAVEN.Net

local function grille() return KAVEN.VIP and KAVEN.VIP.Kristaux or {} end

K.Monnaie = { un = "Kristal", plusieurs = "Kristaux" }
if istable(grille().Nom) then K.Monnaie = grille().Nom end



K.Packs = {}
for _, r in ipairs(grille().Recharges or {}) do
	K.Packs[#K.Packs + 1] = { id = r.id, prix = r.prix, kristaux = r.kristaux, bonus = r.bonus or 0 }
end
K.PackParId = {}
for _, p in ipairs(K.Packs) do K.PackParId[p.id] = p end
K.BienvenueMax = grille().BienvenueMax or 500


function K.Nombre(n)
	n = math.floor(tonumber(n) or 0)
	local s = tostring(math.abs(n)):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
	return (n < 0 and "-" or "") .. s
end


function K.Texte(n)
	n = math.floor(tonumber(n) or 0)
	return K.Nombre(n) .. " " .. (math.abs(n) > 1 and K.Monnaie.plusieurs or K.Monnaie.un)
end


function K.Euros(c)
	c = math.floor(tonumber(c) or 0)
	return string.format("%d,%02d €", math.floor(c / 100), c % 100)
end


function K.Dollars(n)
	n = math.floor(tonumber(n) or 0)
	local s = tostring(math.abs(n)):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
	return s .. " $"
end














K.Promo = { r = 30, debut = 1797656400, fin = 1798239600, nom = "Noël", jusqua = "jusqu'au 25 décembre à 23 h 59" }






function KAVEN.Caisses.PrixDollars(c)
	if not (c and c.dollars) then return nil end
	local P, C = K.Promo, KAVEN.Caisses
	local t = C.Maintenant and C.Maintenant() or os.time()
	if not (P and (P.r or 0) > 0 and t >= P.debut and t < P.fin) then return c.dollars end
	return math.floor(c.dollars * (100 - P.r) / 100 / 5000 + 1e-6) * 5000
end


function K.PrixObjet(id) return (grille().Objets or {})[id] end

function K.PrixPackVie(id) return (grille().Packs or {})[id] end
function K.PrixFamille(id) return (grille().Familles or {})[id] end

function K.PrixCarte(id) return (grille().Cartes or {})[id] end

function K.ClesRemises() return grille().ClesRemises or { { n = 1, r = 0 } } end

function K.PrixCles(caisse, n)
	local base = (grille().Cles or {})[caisse]
	if not base then return nil end
	for _, q in ipairs(K.ClesRemises()) do
		if q.n == n then return math.floor(base * n * (1 - q.r) / 10 + 1e-6) * 10 end
	end
	return nil
end





K.Armes = {
	arc9_go_ak47 = "ak47", arc9_go_m4a1 = "m4a1", arc9_go_m4a4 = "m4a4", arc9_go_awp = "awp", arc9_go_deagle = "deagle",
	arc9_go_mac10 = "mac10", arc9_go_mp9 = "mp9", arc9_go_nova = "nova", arc9_go_sawedoff = "sawedoff",
	dsr_lockpick = "crochet", keypad_cracker = "digicode",
}
K.Gilets = { [150] = "gilet_moyen", [250] = "gilet_lourd" }


K.Noms = { gilet_moyen = "Gilet moyen", gilet_lourd = "Gilet lourd" }
function K.Nom(module)
	local P = KAVEN.Perm
	return K.Noms[module] or (P and P.Noms and P.Noms[module]) or module
end

K.Ou = { gilet_moyen = "sur toi", gilet_lourd = "sur toi", crochet = "dans tes poches", digicode = "dans tes poches" }
function K.OuEst(module) return K.Ou[module] or "dans ta main" end

function K.ModuleDeLarme(classe) return isstring(classe) and K.Armes[classe] or nil end
function K.ModuleDuGilet(armure) return K.Gilets[tonumber(armure) or 0] end





N.Declarer("kvn.credits.demander", {
	cadence = 2,
	champs = {
		{ nom = "genre", type = "chaine", max = 8 },
		{ nom = "quoi", type = "chaine", max = 160 },
	},
})

N.Declarer("kvn.credits.acheter", {
	cadence = 1,
	champs = {
		{ nom = "genre", type = "chaine", max = 8 },
		{ nom = "quoi", type = "chaine", max = 160 },
		{ nom = "source", type = "chaine", max = 30 },
		{ nom = "majeur", type = "booleen" },
	},
})

N.Declarer("kvn.credits.recharger", {
	cadence = 1,
	champs = { { nom = "pack", type = "chaine", max = 4 } },
})


N.Declarer("kvn.credits.etat", { champs = { { nom = "json", type = "chaine", max = 4000 } } })
N.Declarer("kvn.credits.resultat", { champs = { { nom = "json", type = "chaine", max = 2000 } } })
N.Declarer("kvn.credits.ouvrir", { champs = {} })

N.Declarer("kvn.rachats.etat", { champs = { { nom = "json", type = "chaine", max = 2000 } } })

