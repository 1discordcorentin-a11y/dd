-- oink.industries
-- lua source: addons/kvn_bus/lua/kvn_bus/cl_guidage.lua










local C = KvnBus.Config
local CT = C.Trace
local MAT = KvnBus.Mat

KvnBus.Guidage = KvnBus.Guidage or {}
local G = KvnBus.Guidage

local VERT = C.Couleurs.vert
local VERT_CLAIR = C.Couleurs.vertClair




function KvnBus.CibleCourante()
	local t = KvnBus.Tour()
	local R = KvnBus.Reseau()
	if not t or not R then return nil end
	if t.etape > #t.arrets then
		return { pos = R.gare.pos, nom = R.gare.nom, gare = true, cle = "gare" }
	end
	local a = R.arrets[t.arrets[t.etape]]
	if not a then return nil end
	return { pos = a.quai, route = a.route, t = a.t, n = a.n, nom = a.nom, arret = a, indice = t.arrets[t.etape],
		cle = t.ligne .. ":" .. t.etape }
end



local function sol(x, y, z)
	local tr = util.TraceLine({ start = Vector(x, y, z + 150), endpos = Vector(x, y, z - 320), mask = MASK_SOLID_BRUSHONLY })
	return tr.Hit and tr.HitPos.z or z
end


local function echantillonner(pts, pas, max)
	local out, dist = { pts[1] }, { 0 }
	local acc, total = 0, 0
	for i = 2, #pts do
		local a, b = pts[i - 1], pts[i]
		local seg = math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2)
		local pos = 0
		while seg - pos > pas - acc do
			pos = pos + (pas - acc)
			acc = 0
			total = total + pas
			out[#out + 1] = LerpVector(pos / seg, a, b)
			dist[#dist + 1] = total
			if total >= max then return out, dist end
		end
		acc = acc + (seg - pos)
	end
	out[#out + 1] = pts[#pts]
	dist[#dist + 1] = total + acc
	return out, dist
end

local function detruireMaillage()
	if G.maillage then G.maillage:Destroy() end
	G.maillage = nil
end

local function construire(bus, cible)
	local R = KvnBus.Reseau()
	if not R then return end

	local nez = -bus:GetRight()
	nez.z = 0
	nez:Normalize()
	local depart = bus:GetPos() + nez * 280
	local ch = KvnBus.Chemin(depart, cible.gare and KvnBus.Cible(0) or KvnBus.Cible(cible.indice), KvnBus.Nez(bus))
	detruireMaillage()
	G.longueur, G.centres = nil, nil
	if not ch or #ch.pts < 2 then return end



	local pts = { Vector(depart.x, depart.y, depart.z) }
	local fin = cible.route or cible.pos
	for i, p in ipairs(ch.pts) do
		if i == 1 or p:Distance2DSqr(fin) > 380 * 380 then pts[#pts + 1] = p end
	end
	pts[#pts + 1] = cible.pos
	local ech, dist = echantillonner(pts, CT.pas, CT.longueurMax)
	local n = #ech
	if n < 2 then return end
	G.longueur = ch.long + depart:Distance(ch.pts[1])



	local voie = CT.voieMax
	local total = dist[n]
	local centres, droites = {}, {}
	for i = 1, n do
		local a = ech[math.max(1, i - 2)]
		local b = ech[math.min(n, i + 2)]
		local dx, dy = b.x - a.x, b.y - a.y
		local L = math.sqrt(dx * dx + dy * dy)
		if L < 1e-3 then dx, dy, L = 1, 0, 1 end
		dx, dy = dx / L, dy / L
		local droite = Vector(dy, -dx, 0)
		local f = math.min(1, dist[i] / 160) * math.min(1, (total - dist[i]) / 360)
		local c = ech[i] + droite * (voie * f)
		c.z = sol(c.x, c.y, (i == 1) and depart.z or ech[i].z) + 3
		centres[i], droites[i] = c, droite
	end
	G.centres = centres


	local demi = CT.largeur / 2
	local tris = {}
	local function sommet(p, u, v, a)
		return { pos = p, u = u, v = v, color = Color(VERT.r, VERT.g, VERT.b, a) }
	end
	for i = 1, n - 1 do
		local a1 = 255 * math.min(1, dist[i] / 120) * math.Clamp((CT.longueurMax - dist[i]) / 2000, 0, 1)
		local a2 = 255 * math.min(1, dist[i + 1] / 120) * math.Clamp((CT.longueurMax - dist[i + 1]) / 2000, 0, 1)
		local v1, v2 = dist[i] / 72, dist[i + 1] / 72
		local g1, d1 = centres[i] - droites[i] * demi, centres[i] + droites[i] * demi
		local g2, d2 = centres[i + 1] - droites[i + 1] * demi, centres[i + 1] + droites[i + 1] * demi
		tris[#tris + 1] = sommet(g1, 0, v1, a1)
		tris[#tris + 1] = sommet(d1, 1, v1, a1)
		tris[#tris + 1] = sommet(d2, 1, v2, a2)
		tris[#tris + 1] = sommet(g1, 0, v1, a1)
		tris[#tris + 1] = sommet(d2, 1, v2, a2)
		tris[#tris + 1] = sommet(g2, 0, v2, a2)
	end
	if #tris == 0 then return end
	G.maillage = Mesh(MAT.ruban)
	G.maillage:BuildFromTriangles(tris)
end



local function posePlace(cible)
	if cible.gare then
		G.place = { pos = cible.pos + Vector(0, 0, 3), gare = true }
		return
	end
	local p = cible.pos
	local z = sol(p.x, p.y, p.z) + 3
	G.place = { pos = Vector(p.x, p.y, z), t = cible.t, n = cible.n }
end



local mTex = Matrix()
local vDec = Vector(0, 0, 0)
local derniere = { pos = nil, cle = nil, t = 0 }

local function actif()
	if not KvnBus.Tour() then return nil end
	local bus = KvnBus.MonBus()
	if not bus then return nil end
	return bus
end

hook.Add("Think", "KvnBus_Guidage", function()
	local bus = actif()
	if not bus then
		if G.maillage then detruireMaillage() end
		G.place, G.cible, derniere.cle = nil, nil, nil
		return
	end
	local cible = KvnBus.CibleCourante()
	if not cible then return end
	KvnBus.PreparerMatieres()
	local maintenant = RealTime()
	if maintenant - derniere.t < CT.recalcul then return end
	local pos = bus:GetPos()
	if derniere.cle ~= cible.cle or not derniere.pos or pos:DistToSqr(derniere.pos) > CT.ecartRecalcul ^ 2 then
		derniere.cle, derniere.pos, derniere.t = cible.cle, pos, maintenant
		G.cible = cible
		construire(bus, cible)
		posePlace(cible)
	end
end)

local function dessinerColonne(p, alpha)
	local oeil = EyePos()
	local d = Vector(p.x - oeil.x, p.y - oeil.y, 0)
	local dist = d:Length()
	if dist < 1 then return end

	local droite = Vector(-d.y / dist, d.x / dist, 0)
	local larg, haut = 70, 1100
	local a = alpha * math.Clamp((dist - 500) / 900, 0, 1)
	if a <= 0.01 then return end
	render.SetMaterial(MAT.colonne)
	local col = Color(VERT.r, VERT.g, VERT.b, 255 * a)
	render.DrawQuad(p + droite * larg + Vector(0, 0, haut), p - droite * larg + Vector(0, 0, haut), p - droite * larg,
		p + droite * larg, col)
	render.SetMaterial(MAT.halo)
	render.DrawQuadEasy(p + Vector(0, 0, 2), Vector(0, 0, 1), 420, 420, Color(VERT.r, VERT.g, VERT.b, 200 * a), 0)
end

local function dessinerPlace(pl, alpha)
	if pl.gare then
		render.SetMaterial(MAT.halo)
		render.DrawQuadEasy(pl.pos, Vector(0, 0, 1), 900, 900, Color(VERT_CLAIR.r, VERT_CLAIR.g, VERT_CLAIR.b, 220 * alpha), 0)
		return
	end

	local t, n = pl.t, pl.n
	local L, l = 280, 85
	local c = pl.pos
	local p1, p2 = c - t * L - n * l, c + t * L - n * l
	local p3, p4 = c + t * L + n * l, c - t * L + n * l
	render.SetMaterial(MAT.zone)
	render.DrawQuad(p1, p2, p3, p4, Color(VERT_CLAIR.r, VERT_CLAIR.g, VERT_CLAIR.b, 255 * alpha))
end

hook.Add("PostDrawTranslucentRenderables", "KvnBus_Guidage", function(profondeur, ciel)
	if profondeur or ciel then return end
	if not G.cible then return end

	if MAT.ruban then
		vDec.y = -(RealTime() / 0.9) % 1
		mTex:Identity()
		mTex:Translate(vDec)
		MAT.ruban:SetMatrix("$basetexturetransform", mTex)
	end
	if G.maillage and MAT.ruban then
		render.SetMaterial(MAT.ruban)
		G.maillage:Draw()
	end

	if G.place and MAT.zone then
		local s = 0.85 + 0.15 * math.sin(RealTime() * 2.2)
		dessinerPlace(G.place, s)
		dessinerColonne(G.place.pos, 0.9)
	end
end)


hook.Add("KvnBus_Etat", "KvnBus_Guidage", function(m)
	if not (m and m.tour) then
		detruireMaillage()
		G.place, G.cible, derniere.cle = nil, nil, nil
	end
end)

