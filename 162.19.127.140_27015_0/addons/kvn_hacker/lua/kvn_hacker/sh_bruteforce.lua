-- oink.industries
-- lua source: addons/kvn_hacker/lua/kvn_hacker/sh_bruteforce.lua













KvnHacker = KvnHacker or {}
local BF = KvnHacker.BF or {}
KvnHacker.BF = BF

local floor, abs = math.floor, math.abs
local bxor, lshift, rshift, tobit = bit.bxor, bit.lshift, bit.rshift, bit.tobit

BF.Alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"


local function suivant(x)
	x = bxor(x, lshift(x, 13))
	x = bxor(x, rshift(x, 17))
	return bxor(x, lshift(x, 5))
end



function BF.Partie(graine, r)
	local x = tobit(graine or 1)
	if x == 0 then x = 0x2545F491 end
	local function alea()
		x = suivant(x)
		return (x % 4294967296) / 4294967296
	end
	local function lettre(sauf)
		local n
		repeat n = 1 + floor(alea() * 26) until n ~= sauf
		return n
	end
	local L, cols, mdp = r.Boucle, {}, {}
	for k = 1, r.Colonnes do
		local v = r.Vitesses[k]
		local bonne = lettre()
		local j = 1 + floor(alea() * L)
		local bande, avant = {}, nil
		for i = 1, L do
			if i == j then
				bande[i] = bonne
			else

				local n
				repeat n = lettre(bonne) until n ~= avant
				bande[i] = n
			end
			avant = bande[i]
		end
		local premier = r.PremierMin + alea() * (r.PremierMax - r.PremierMin)
		cols[k] = { lettre = bonne, bande = bande, j = j, v = v, p0 = j - v * premier }
		mdp[k] = string.sub(BF.Alphabet, bonne, bonne)
	end
	return { mdp = table.concat(mdp), colonnes = cols, boucle = L }
end


function BF.Position(partie, k, t)
	local c = partie.colonnes[k]
	return c.p0 + c.v * t
end



function BF.Ecart(partie, k, t)
	local L = partie.boucle
	local d = BF.Position(partie, k, t) - partie.colonnes[k].j
	return d - L * floor(d / L + 0.5)
end


function BF.Lettre(partie, k, i)
	local c = partie.colonnes[k]
	return c.bande[(i - 1) % partie.boucle + 1]
end







local function ticks(s, ti) return floor(s / ti + 0.5) end

function BF.Etat(graine, depart, r, ti)
	return {
		partie = BF.Partie(graine, r), r = r, ti = ti, graine = graine,
		k = 1, debut = depart, depart = depart, fin = depart + ticks(r.VPN, ti),
		erreurs = 0, verrous = {},
	}
end



function BF.Frapper(e, tick)
	if e.fini or tick < e.debut or tick >= e.fin then return nil end
	local ecart = BF.Ecart(e.partie, e.k, (tick - e.debut) * e.ti)
	if abs(ecart) <= e.r.Viseur then
		e.verrous[e.k] = tick
		e.k = e.k + 1
		if e.k > e.r.Colonnes then
			e.fini = "reussite"
		else
			e.debut = tick + ticks(e.r.Pause, e.ti)
		end
		return "verrou", ecart
	end
	e.erreurs = e.erreurs + 1
	e.fin = e.fin - ticks(e.r.Penalite, e.ti)
	return "erreur", ecart
end


function BF.Tombe(e, tick)
	return not e.fini and tick >= e.fin
end


function BF.Avance(e, tick)
	local lettres = (e.k - 1) / e.r.Colonnes
	local duree = e.fin + e.erreurs * ticks(e.r.Penalite, e.ti) - e.depart
	local temps = duree > 0 and (tick - e.depart) / duree or 1
	return math.max(lettres, math.min(1, temps))
end


function BF.Saisie(e)
	local m = e.partie.mdp
	local n = math.min(e.k - 1, #m)
	return string.sub(m, 1, n) .. string.rep("_", #m - n)
end

