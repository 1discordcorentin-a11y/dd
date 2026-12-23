-- oink.industries
-- lua source: addons/kvn_bus/lua/kvn_bus/sh_reseau.lua










local C = KvnBus.Config

local function V(t) return Vector(t[1] or 0, t[2] or 0, t[3] or 0) end



local function projeter(tr, p)
	local best, bs, bq, bj, bd = math.huge, 0, nil, 1, nil
	local pts = tr.pts
	for j = 1, #pts - 1 do
		local a, b = pts[j], pts[j + 1]
		local dx, dy = b.x - a.x, b.y - a.y
		local L2 = dx * dx + dy * dy
		if L2 > 0 then
			local t = math.Clamp(((p.x - a.x) * dx + (p.y - a.y) * dy) / L2, 0, 1)
			local qx, qy = a.x + t * dx, a.y + t * dy
			local e = (p.x - qx) ^ 2 + (p.y - qy) ^ 2
			if e < best then
				local L = math.sqrt(L2)
				best, bs, bj = e, tr.cum[j] + t * L, j
				bq = Vector(qx, qy, a.z + t * (b.z - a.z))
				bd = Vector(dx / L, dy / L, 0)
			end
		end
	end
	return bs, bq, math.sqrt(best), bj, bd
end
KvnBus.ProjeterTroncon = projeter

local function construire(def)
	local R = { noeuds = {}, troncons = {}, sorties = {}, arrets = {}, parId = {} }
	for i, n in ipairs(def.noeuds or {}) do
		R.noeuds[i] = V(n)
		R.sorties[i] = {}
	end
	for i, t in ipairs(def.troncons or {}) do
		local tr = { a = t.a, b = t.b, sens = t.s or 0, largeur = t.l or 400, pts = {}, cum = {} }
		local p = t.p or {}
		for k = 1, #p, 3 do tr.pts[#tr.pts + 1] = Vector(p[k], p[k + 1], p[k + 2]) end
		local cum = 0
		tr.cum[1] = 0
		for j = 2, #tr.pts do
			local a, b = tr.pts[j - 1], tr.pts[j]
			cum = cum + math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2)
			tr.cum[j] = cum
		end
		tr.long = math.max(1, cum)
		R.troncons[i] = tr
		if R.sorties[tr.a] and R.sorties[tr.b] then
			table.insert(R.sorties[tr.a], { t = i, vers = tr.b, cout = tr.long, sens = 1 })
			if tr.sens ~= 1 then table.insert(R.sorties[tr.b], { t = i, vers = tr.a, cout = tr.long, sens = -1 }) end
		end
	end
	local g = def.gare or {}
	R.gare = { noeud = g.noeud, nom = g.nom or "Gare routière", pos = V(g.pos or {}), rayon = g.rayon or 420 }

	local cales = KvnBus.ArretsCales and KvnBus.ArretsCales[game.GetMap()] or {}
	for _, a in ipairs(def.arrets or {}) do
		local c = cales[a.id] or {}
		local route = V(c.route or a.route)
		local t = Vector((c.t or a.t)[1], (c.t or a.t)[2], 0)
		local n = Vector((c.n or a.n)[1], (c.n or a.n)[2], 0)
		local bord = c.bord or a.bord or 250
		local arret = {
			id = a.id, nom = a.nom, route = route, t = t, n = n, bord = bord,
			abri = V(c.abri or a.abri), lacet = c.lacet or a.lacet or 0, cale = c.abri ~= nil,
			quai = route + n * (bord - C.Arret.recul),
		}
		arret.quai.z = route.z

		local best, bt, bs = math.huge, nil, 0
		for i, tr in ipairs(R.troncons) do
			local s, _, e = projeter(tr, route)
			if e < best then best, bt, bs = e, i, s end
		end
		arret.troncon, arret.s = bt, bs
		R.arrets[#R.arrets + 1] = arret
		R.parId[a.id] = #R.arrets
	end
	return R
end

local cache, cacheCarte

function KvnBus.Reseau()
	local carte = game.GetMap()
	if cacheCarte == carte and cache then return cache end
	local def = KvnBus.Cartes and KvnBus.Cartes[carte]
	if not def then return nil end
	cache, cacheCarte = construire(def), carte
	return cache
end


function KvnBus.ViderReseau() cache, cacheCarte = nil, nil end


function KvnBus.Projeter(p)
	local R = KvnBus.Reseau()
	if not R then return nil end
	local best, bi, bs, bq, bd = math.huge
	for i, tr in ipairs(R.troncons) do
		local s, q, e, _, d = projeter(tr, p)
		if e < best then best, bi, bs, bq, bd = e, i, s, q, d end
	end
	return bi, bs, bq, best, bd
end



function KvnBus.DansZone(arret, p)
	local d = p - arret.route
	if math.abs(d.z) > C.Arret.hauteur then return false end
	local long = d.x * arret.t.x + d.y * arret.t.y
	local lat = d.x * arret.n.x + d.y * arret.n.y
	return math.abs(long) <= C.Arret.demiLongueur and lat <= arret.bord + C.Arret.margeLaterale
		and lat >= -(arret.bord + C.Arret.margeLaterale)
end


function KvnBus.DansGare(p)
	local R = KvnBus.Reseau()
	if not R then return false end
	local d = p - R.gare.pos
	return math.abs(d.z) < C.Arret.hauteur and (d.x * d.x + d.y * d.y) <= R.gare.rayon * R.gare.rayon
end

