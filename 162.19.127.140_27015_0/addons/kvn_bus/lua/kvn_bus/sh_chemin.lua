-- oink.industries
-- lua source: addons/kvn_bus/lua/kvn_bus/sh_chemin.lua








local DEMI_TOUR = 6000
local DETOUR_MAX = 2500


local function morceau(tr, s0, s1, sortie)
	local pts, cum = tr.pts, tr.cum
	local function pointA(s)
		for j = 1, #pts - 1 do
			if s <= cum[j + 1] or j == #pts - 1 then
				local L = cum[j + 1] - cum[j]
				local f = L > 0 and math.Clamp((s - cum[j]) / L, 0, 1) or 0
				return LerpVector(f, pts[j], pts[j + 1])
			end
		end
		return pts[1]
	end
	sortie[#sortie + 1] = pointA(s0)
	if s1 >= s0 then
		for j = 1, #pts do
			if cum[j] > s0 and cum[j] < s1 then sortie[#sortie + 1] = pts[j] end
		end
	else
		for j = #pts, 1, -1 do
			if cum[j] < s0 and cum[j] > s1 then sortie[#sortie + 1] = pts[j] end
		end
	end
	sortie[#sortie + 1] = pointA(s1)
	return sortie
end
KvnBus.Morceau = morceau


function KvnBus.PointTroncon(tr, s)
	local t = {}
	morceau(tr, s, s, t)
	return t[1]
end



function KvnBus.Nez(car)
	if not IsValid(car) then return nil end
	local v = car:GetVelocity()
	if v:Length2DSqr() > 2500 then
		v.z = 0
		return v:GetNormalized()
	end
	local d = -car:GetRight()
	d.z = 0
	return d:GetNormalized()
end




function KvnBus.Chemin(depart, cible, cap)
	local R = KvnBus.Reseau()
	if not R or not depart or not cible then return nil end
	local ti, si, qi, _, dir = KvnBus.Projeter(depart)
	if not ti then return nil end
	local T = R.troncons
	local tr0 = T[ti]
	local function penalite(versB)
		if not cap or not dir then return 0 end
		local d = cap.x * dir.x + cap.y * dir.y
		if versB and d < -0.35 then return DEMI_TOUR end
		if not versB and d > 0.35 then return DEMI_TOUR end
		return 0
	end


	local arrivees = {}
	local direct
	if cible.noeud then
		arrivees[cible.noeud] = { cout = 0 }
	else
		local tf = T[cible.troncon]
		if not tf then return nil end



		local parA, parB = true, tf.sens ~= 1
		local bonA, bonB = true, true
		if cible.n and parB then
			local _, _, _, _, de = KvnBus.ProjeterTroncon(tf, KvnBus.PointTroncon(tf, cible.s))
			if de then

				local d = de.x * -cible.n.y + de.y * cible.n.x
				if d > 0 then bonB = false else bonA = false end
			end
		end
		if parA then arrivees[tf.a] = { cout = cible.s, s0 = 0, s1 = cible.s, bon = bonA } end
		if parB then arrivees[tf.b] = { cout = tf.long - cible.s, s0 = tf.long, s1 = cible.s, bon = bonB } end
		if cible.troncon == ti then
			if cible.s >= si then
				direct = { cout = cible.s - si + penalite(true), bon = bonA }
			elseif parB then
				direct = { cout = si - cible.s + penalite(false), bon = bonB }
			end
		end
	end


	local N = #R.noeuds
	local dist, prec, fait = {}, {}, {}
	for i = 1, N do dist[i] = math.huge end
	dist[tr0.b] = math.min(dist[tr0.b], tr0.long - si + penalite(true))
	prec[tr0.b] = { depart = true, versB = true }
	if tr0.sens ~= 1 then
		local c = si + penalite(false)
		if c < dist[tr0.a] then
			dist[tr0.a] = c
			prec[tr0.a] = { depart = true, versB = false }
		end
	end
	for _ = 1, N do
		local u, du = nil, math.huge
		for i = 1, N do
			if not fait[i] and dist[i] < du then u, du = i, dist[i] end
		end
		if not u then break end
		fait[u] = true
		for _, s in ipairs(R.sorties[u] or {}) do
			local c = du + s.cout
			if c < dist[s.vers] then
				dist[s.vers] = c
				prec[s.vers] = { de = u, t = s.t, sens = s.sens }
			end
		end
	end


	local function choisir(seulBon)
		local m, bt = math.huge, nil
		if direct and (direct.bon or not seulBon) then m = direct.cout end
		for n, a in pairs(arrivees) do
			if a.bon or not seulBon then
				local c = (dist[n] or math.huge) + a.cout
				if c < m then m, bt = c, n end
			end
		end
		return m, bt
	end
	local meilleur, bout = choisir(true)
	local libre, boutLibre = choisir(false)
	if meilleur - libre > DETOUR_MAX then meilleur, bout = libre, boutLibre end
	if meilleur == math.huge then return nil end

	local pts = {}
	if not bout then

		morceau(tr0, si, cible.s, pts)
		return { pts = pts, long = math.abs(cible.s - si), cout = meilleur }
	end

	local etapes = {}
	local n = bout
	local garde = 0
	while prec[n] and not prec[n].depart and garde < 200 do
		table.insert(etapes, 1, prec[n])
		n = prec[n].de
		garde = garde + 1
	end
	local p0 = prec[n]
	if not p0 then return nil end

	if p0.versB then morceau(tr0, si, tr0.long, pts) else morceau(tr0, si, 0, pts) end
	for _, e in ipairs(etapes) do
		local tr = T[e.t]
		if e.sens == 1 then morceau(tr, 0, tr.long, pts) else morceau(tr, tr.long, 0, pts) end
	end
	if not cible.noeud then
		local a = arrivees[bout]
		morceau(T[cible.troncon], a.s0, a.s1, pts)
	end

	local propre, long = { pts[1] }, 0
	for i = 2, #pts do
		local d = pts[i]:Distance2DSqr(propre[#propre])
		if d > 4 then
			long = long + math.sqrt(d)
			propre[#propre + 1] = pts[i]
		end
	end
	return { pts = propre, long = long, cout = meilleur }
end


function KvnBus.Cible(i)
	local R = KvnBus.Reseau()
	if not R then return nil end
	if i == 0 then return { noeud = R.gare.noeud } end
	local a = R.arrets[i]
	return a and { troncon = a.troncon, s = a.s, n = a.n } or nil
end

