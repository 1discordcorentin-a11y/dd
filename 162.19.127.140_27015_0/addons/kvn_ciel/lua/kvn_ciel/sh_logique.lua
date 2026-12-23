-- oink.industries
-- lua source: addons/kvn_ciel/lua/kvn_ciel/sh_logique.lua










KvnCiel = KvnCiel or {}
local L = {}
KvnCiel.Logique = L

local floor, sin, exp, pi, huge = math.floor, math.sin, math.exp, math.pi, math.huge

local function nombre(x)
	return type(x) == "number" and x == x and x ~= huge and x ~= -huge
end
L.Nombre = nombre


local function borne(x, a, b, defaut)
	if not nombre(x) then return defaut or a end
	if x < a then return a end
	if x > b then return b end
	return x
end
L.Borne = borne


function L.Douce(u)
	u = borne(u, 0, 1)

	return borne(u * u * u * (u * (u * 6 - 15) + 10), 0, 1)
end


function L.Phase(maintenant, origine, periode)
	if not (nombre(maintenant) and nombre(origine) and nombre(periode)) or periode <= 0 then return 0 end
	local t = (maintenant - origine) / periode
	if not nombre(t) then return 0 end
	local p = t - floor(t)
	if p < 0 or p >= 1 then p = 0 end
	return p
end

local CIELS = { jour = true, doree = true, soir = true }



function L.Decouper(etapes)
	local total = 0
	for i = 1, #(etapes or {}) do
		local e = etapes[i]
		if type(e) == "table" and CIELS[e.de] and CIELS[e.a] then total = total + borne(e.duree, 0, 1e6, 0) end
	end
	local d = {}
	if total <= 0 then
		d[1] = { cle = "plein_jour", titre = "plein jour", debut = 0, fin = 1, de = "jour", a = "jour", bosse = 0 }
		return d
	end
	local t = 0
	for i = 1, #etapes do
		local e = etapes[i]
		local duree = (type(e) == "table" and CIELS[e.de] and CIELS[e.a]) and borne(e.duree, 0, 1e6, 0) or 0
		if duree > 0 then
			local f = duree / total
			d[#d + 1] = { cle = tostring(e.cle or ("etape" .. i)), titre = tostring(e.titre or e.cle or ("étape " .. i)),
				debut = t, fin = t + f, de = e.de, a = e.a, bosse = borne(e.bosse, 0, 1, 0) }
			t = t + f
		end
	end
	d[#d].fin = 1
	return d
end


function L.Etape(p, decoupage)
	p = borne(p, 0, 1)
	local n = #decoupage
	for i = 1, n do
		local e = decoupage[i]
		if p < e.fin or i == n then
			local largeur = e.fin - e.debut
			local u = largeur > 0 and (p - e.debut) / largeur or 1
			return i, borne(u, 0, 1)
		end
	end
	return n, 1
end


function L.Poids(p, decoupage)
	local i, u = L.Etape(p, decoupage)
	local e = decoupage[i]
	local s = (e.de == e.a) and 0 or L.Douce(u)
	local wj, wd, ws = 0, 0, 0
	local de, a = 1 - s, s
	if e.de == "jour" then wj = wj + de elseif e.de == "doree" then wd = wd + de else ws = ws + de end
	if e.a == "jour" then wj = wj + a elseif e.a == "doree" then wd = wd + a else ws = ws + a end
	if e.bosse > 0 then

		local sn = sin(pi * u)
		local b = e.bosse * sn * sn
		wj, wd, ws = wj * (1 - b), wd * (1 - b) + b, ws * (1 - b)
	end
	return wj, wd, ws
end



function L.Alphas(wj, wd, ws)
	local as = borne(ws, 0, 1)
	local ad = 0
	if as < 1 then ad = borne(borne(wd, 0, 1) / (1 - as), 0, 1) end
	return ad, as
end




function L.Direction(face, u, v)
	if face == "n" then return 2 * u - 1, 1, 1 - 2 * v end
	if face == "s" then return 1 - 2 * u, -1, 1 - 2 * v end
	if face == "e" then return 1, 1 - 2 * u, 1 - 2 * v end
	if face == "o" then return -1, 2 * u - 1, 1 - 2 * v end
	if face == "haut" then return 2 * u - 1, 1 - 2 * v, 1 end
	if face == "bas" then return 2 * u - 1, 2 * v - 1, -1 end
	return 0, 0, 0
end


local function melange(wj, wd, ws, a, b, c)
	return wj * a + wd * b + ws * c
end
L.Melange = melange



function L.PreparerBrouillard(distances, couleurs, cleCouleur)
	local P = {}
	for ciel in pairs(CIELS) do
		local d = (distances or {})[ciel] or {}
		local c = ((couleurs or {})[ciel] or {})[cleCouleur] or {}
		local debut = borne(d.debut, 0, 1e6, 0)
		P[ciel] = {
			debut = debut,
			fin = borne(d.fin, debut + 1, 1e7, debut + 1),
			densite = borne(d.densite, 0, 1, 0),
			r = borne(c[1], 0, 255, 255), g = borne(c[2], 0, 255, 255), b = borne(c[3], 0, 255, 255),
		}
	end
	return P
end


function L.Brouillard(wj, wd, ws, P, sortie)
	local j, d, s = P.jour, P.doree, P.soir
	sortie.debut = melange(wj, wd, ws, j.debut, d.debut, s.debut)
	sortie.fin = melange(wj, wd, ws, j.fin, d.fin, s.fin)
	sortie.densite = melange(wj, wd, ws, j.densite, d.densite, s.densite)
	sortie.r = melange(wj, wd, ws, j.r, d.r, s.r)
	sortie.g = melange(wj, wd, ws, j.g, d.g, s.g)
	sortie.b = melange(wj, wd, ws, j.b, d.b, s.b)
	return sortie
end



function L.PreparerTeintes(teintes, couleurs)
	local T = {}
	for ciel in pairs(CIELS) do
		local t = (teintes or {})[ciel] or {}
		local g = t.gain or {}
		local z = ((couleurs or {})[ciel] or {}).zenith or {}
		local k = borne(t.releve, 0, 1, 0)
		T[ciel] = {
			gr = borne(g[1], 0.5, 1, 1), gg = borne(g[2], 0.5, 1, 1), gb = borne(g[3], 0.5, 1, 1),
			lr = borne(borne(z[1], 0, 255, 0) / 255 * k, 0, 0.25),
			lg = borne(borne(z[2], 0, 255, 0) / 255 * k, 0, 0.25),
			lb = borne(borne(z[3], 0, 255, 0) / 255 * k, 0, 0.25),
		}
	end
	return T
end



function L.Teinte(wj, wd, ws, dehors, T, sortie)
	local k = borne(dehors, 0, 1)
	local j, d, s = T.jour, T.doree, T.soir
	sortie.gr = 1 + (melange(wj, wd, ws, j.gr, d.gr, s.gr) - 1) * k
	sortie.gg = 1 + (melange(wj, wd, ws, j.gg, d.gg, s.gg) - 1) * k
	sortie.gb = 1 + (melange(wj, wd, ws, j.gb, d.gb, s.gb) - 1) * k
	sortie.lr = melange(wj, wd, ws, j.lr, d.lr, s.lr) * k
	sortie.lg = melange(wj, wd, ws, j.lg, d.lg, s.lg) * k
	sortie.lb = melange(wj, wd, ws, j.lb, d.lb, s.lb) * k
	return sortie
end



function L.Lisser(valeur, cible, dt, tau)
	if not nombre(cible) then return borne(valeur, 0, 1) end
	if not nombre(valeur) then return cible end
	if not nombre(dt) or dt <= 0 then return valeur end
	if not nombre(tau) or tau <= 0 then return cible end
	return valeur + (cible - valeur) * (1 - exp(-dt / tau))
end



function L.DehorsBrut(v, l, gainLateral)
	v = borne(v, 0, 1)
	local lat = borne(borne(l, 0, 1) * borne(gainLateral, 0, 10, 1), 0, 1)
	return v > lat and v or lat
end



function L.AvantBascule(p, decoupage, groupes)
	local i = L.Etape(p, decoupage)
	local n = #decoupage
	local jour = groupes[decoupage[i].cle] == true
	local reste = decoupage[i].fin - borne(p, 0, 1)
	for k = 1, n - 1 do
		local e = decoupage[(i + k - 1) % n + 1]
		if (groupes[e.cle] == true) ~= jour then return reste, jour end
		reste = reste + (e.fin - e.debut)
	end
	return reste, jour
end

