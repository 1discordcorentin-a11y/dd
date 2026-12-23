-- oink.industries
-- lua source: addons/kvn_carte/lua/kvn_carte/cl_modele.lua




















local K = KvnCarte
local M = {}
K.Modele = M

local MM = 1 / 25.4
local L, H, E = 85.6 * MM, 53.98 * MM, 1.2 * MM
local RC = 3.18 * MM
M.L, M.H, M.E = L, H, E


local R = {
	lumBase = 0.34, lumGain = 0.78, lumMax = 0.94, plancher = 0.34, teinte = 0.3,

	holo = 1, holoBase = 0.06, holoDe = 10, holoA = 15, holoPlein = 0.62, holoFlash = 0.2,
	arcEchelle = 1.35, arcVitesse = 1.6,

	refletMin = 0.18, refletMax = 0.30, refletCourse = 3.2,

	mainLargeur = 90 / 416, mainForce = 0.30,
}
M.Reglages = R




local function contour(l, h, r, pas)
	local pts = {}
	local coins = { { l / 2 - r, h / 2 - r, 0 }, { -l / 2 + r, h / 2 - r, 90 }, { -l / 2 + r, -h / 2 + r, 180 }, { l / 2 - r, -h / 2 + r, 270 } }
	for _, c in ipairs(coins) do
		for i = 0, pas do
			local a = math.rad(c[3] + 90 * i / pas)
			local nx, ny = math.cos(a), math.sin(a)
			pts[#pts + 1] = { c[1] + nx * r, c[2] + ny * r, nx, ny }
		end
	end
	return pts
end

local tris
local function sommet(p, n, u, v, c)
	tris[#tris + 1] = { pos = p, normal = n, u = u or 0, v = v or 0, color = c or color_white }
end


local function maillage(t)
	for i = 1, #t, 3 do t[i + 1], t[i + 2] = t[i + 2], t[i + 1] end
	local m = Mesh()
	m:BuildFromTriangles(t)
	return m
end


local function face(pts, z, sens, uv)
	local n = Vector(0, 0, sens)
	local c = Vector(0, 0, z)
	local uc, vc = uv(0, 0)
	for i = 1, #pts do
		local a, b = pts[i], pts[i % #pts + 1]
		local ua, va = uv(a[1], a[2])
		local ub, vb = uv(b[1], b[2])
		local pa, pb = Vector(a[1], a[2], z), Vector(b[1], b[2], z)
		if sens > 0 then
			sommet(c, n, uc, vc) sommet(pa, n, ua, va) sommet(pb, n, ub, vb)
		else
			sommet(c, n, uc, vc) sommet(pb, n, ub, vb) sommet(pa, n, ua, va)
		end
	end
end



local TRANCHE = { Color(0xEE, 0xF2, 0xF6), Color(0xE4, 0xE9, 0xEF), Color(0xDC, 0xE2, 0xE8), Color(0xC6, 0xCE, 0xD8), Color(0x9A, 0xA6, 0xB2) }
local function couleurTranche(j, ny)
	local c = TRANCHE[j]
	local k = 0.9 + 0.1 * ny
	return Color(math.Clamp(c.r * k, 0, 255), math.Clamp(c.g * k, 0, 255), math.Clamp(c.b * k, 0, 255))
end

local maillages
local function construire()
	local mg = {}
	local pts = contour(L, H, RC, 10)

	local function uvRecto(x, y) return (x + L / 2) / L, (H / 2 - y) / H end

	local function uvVerso(x, y) return (L / 2 - x) / L, (H / 2 - y) / H end

	tris = {}
	face(pts, E / 2, 1, uvRecto)
	mg.recto = maillage(tris)
	tris = {}
	face(pts, -E / 2, -1, uvVerso)
	mg.verso = maillage(tris)

	tris = {}
	face(pts, E / 2 + 0.02 * MM, 1, uvRecto)
	mg.rectoHaut = maillage(tris)
	tris = {}
	face(pts, -E / 2 - 0.02 * MM, -1, uvVerso)
	mg.versoHaut = maillage(tris)


	tris = {}
	local anneaux = {}
	for j = 0, 4 do
		local a = math.rad(90 - 180 * j / 4)
		local nz = math.sin(a)
		local k = math.cos(a)
		local retrait = (1 - k) * E * 0.28
		local an = {}
		for i, p in ipairs(pts) do
			local n = Vector(p[3] * k, p[4] * k, nz):GetNormalized()
			an[i] = { p = Vector(p[1] - p[3] * retrait, p[2] - p[4] * retrait, nz * E / 2), n = n, c = couleurTranche(j + 1, p[4]) }
		end
		anneaux[#anneaux + 1] = an
	end
	for j = 1, #anneaux - 1 do
		local A, B = anneaux[j], anneaux[j + 1]
		for i = 1, #A do
			local i2 = i % #A + 1
			sommet(A[i].p, A[i].n, 0, 0, A[i].c) sommet(B[i2].p, B[i2].n, 0, 0, B[i2].c) sommet(B[i].p, B[i].n, 0, 0, B[i].c)
			sommet(A[i].p, A[i].n, 0, 0, A[i].c) sommet(A[i2].p, A[i2].n, 0, 0, A[i2].c) sommet(B[i2].p, B[i2].n, 0, 0, B[i2].c)
		end
	end
	mg.tranche = maillage(tris)


	for _, s in ipairs({ 1, -1 }) do
		tris = {}
		local n = Vector(0, 0, s)
		local a, b, c, d = Vector(-0.5, 0.5, 0), Vector(0.5, 0.5, 0), Vector(0.5, -0.5, 0), Vector(-0.5, -0.5, 0)
		if s > 0 then
			sommet(a, n, 0, 0) sommet(b, n, 1, 0) sommet(c, n, 1, 1)
			sommet(a, n, 0, 0) sommet(c, n, 1, 1) sommet(d, n, 0, 1)
		else
			sommet(a, n, 0, 0) sommet(c, n, 1, 1) sommet(b, n, 1, 0)
			sommet(a, n, 0, 0) sommet(d, n, 0, 1) sommet(c, n, 1, 1)
		end
		mg[s > 0 and "carreHaut" or "carreBas"] = maillage(tris)
	end
	tris = nil
	return mg
end



file.CreateDir("kvn_carte")
local function textureFixe(nom, drapeaux)
	local t = K.Textures and K.Textures[nom]
	local brut = t and util.Base64Decode(t[2])
	if not brut then return nil end
	local p = "kvn_carte/t_" .. nom .. "." .. t[1]
	if file.Size(p, "DATA") ~= #brut then file.Write(p, brut) end
	local m = Material("../data/" .. p, drapeaux)
	if not m or m:IsError() then return nil end
	return m:GetTexture("$basetexture")
end

local mat
local function unlit(nom, cles)
	cles = cles or {}
	cles["$basetexture"] = cles["$basetexture"] or "color/white"
	return CreateMaterial("kvn_carte_" .. nom .. "_v2", "UnlitGeneric", cles)
end

local function materiaux()
	if mat then return mat end
	mat = {}
	mat.recto = unlit("recto")
	mat.verso = unlit("verso")
	mat.tranche = unlit("tranche", { ["$vertexcolor"] = 1 })
	mat.holo = unlit("holo", { ["$translucent"] = 1, ["$detail"] = "color/white", ["$detailscale"] = 1, ["$detailblendmode"] = 0 })
	mat.reflet = unlit("reflet", { ["$additive"] = 1, ["$detail"] = "color/white", ["$detailscale"] = 1, ["$detailblendmode"] = 0 })
	mat.ombre = unlit("ombre", { ["$translucent"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1 })
	mat.main = unlit("main", { ["$translucent"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1 })
	local t = textureFixe("holo", "smooth mips")
	if t then mat.holo:SetTexture("$basetexture", t) end
	t = textureFixe("arc", "smooth noclamp")
	if t then mat.holo:SetTexture("$detail", t) end
	t = textureFixe("reflet", "smooth")
	if t then mat.reflet:SetTexture("$basetexture", t) end
	t = textureFixe("brillance", "smooth mips")
	if t then mat.reflet:SetTexture("$detail", t) end
	t = textureFixe("ombre", "smooth")
	if t then mat.ombre:SetTexture("$basetexture", t) end
	t = textureFixe("degrade", "smooth")
	if t then mat.main:SetTexture("$basetexture", t) end

	K.Materiaux = { generique = {} }
	for _, f in ipairs({ "recto", "verso" }) do
		local tex = textureFixe("gen_" .. f, "smooth mips")
		local g = unlit("gen_" .. f)
		if tex then g:SetTexture("$basetexture", tex) end
		K.Materiaux.generique[f] = g
		mat["gen_" .. f] = g
	end
	return mat
end
M.Materiaux = materiaux




local function ton(l)
	local lum = (l.x + l.y + l.z) / 3
	local niveau = math.Clamp(R.lumBase + lum * R.lumGain, R.plancher, R.lumMax)
	local s = math.max(lum, 0.0001)
	local tx, ty, tz = l.x / s, l.y / s, l.z / s

	tx = math.Clamp(1 + (tx - 1) * R.teinte, 0.8, 1.2)
	ty = math.Clamp(1 + (ty - 1) * R.teinte, 0.8, 1.2)
	tz = math.Clamp(1 + (tz - 1) * R.teinte, 0.8, 1.2)
	return Vector(tx * niveau, ty * niveau, tz * niveau), niveau
end
M.Ton = ton



local mTrans = Matrix()
local COS_DE, COS_A = 0, 0


local poses = {}
local function poserTexture(m, cle, tex, u1, v1)
	local e = poses[cle]
	if not e then e = {} poses[cle] = e end
	if e.tex ~= tex then
		m:SetTexture("$basetexture", tex)
		e.tex = tex
	end
	if e.u1 ~= u1 or e.v1 ~= v1 then
		local t = Matrix()
		t:Scale(Vector(u1, v1, 1))
		m:SetMatrix("$basetexturetransform", t)
		e.u1, e.v1 = u1, v1
	end
end


local function carreSurFace(maill, recto, x, y, l, h, a)
	mTrans:Identity()
	mTrans:SetTranslation(Vector(x, y, (recto and 1 or -1) * (E / 2 + 0.03 * MM)))
	if a and a ~= 0 then mTrans:Rotate(Angle(0, a, 0)) end
	mTrans:Scale(Vector(l, h, 1))
	cam.PushModelMatrix(mTrans, true)
		;(recto and maill.carreHaut or maill.carreBas):Draw()
	cam.PopModelMatrix()
end













function M.Dessiner(m, o)
	o = o or {}
	local mt = materiaux()
	maillages = maillages or construire()
	local centre = m:GetTranslation()
	local X, Y, Z = m:GetForward(), -m:GetRight(), m:GetUp()
	local pl = o.posLumiere or centre
	local cR, nR = ton(render.ComputeLighting(pl, Z))
	local cV, nV = ton(render.ComputeLighting(pl, -Z))
	M.DerniereLumiere = nR


	local r, v = o.recto, o.verso
	local mr, mv
	if r and r.tex then mr = mt.recto poserTexture(mr, "r", r.tex, r.u1 or 1, r.v1 or 1) else mr = mt.gen_recto end
	if v and v.tex then mv = mt.verso poserTexture(mv, "v", v.tex, v.u1 or 1, v.v1 or 1) else mv = mt.gen_verso end

	cam.PushModelMatrix(m, true)
		mr:SetVector("$color", cR)
		render.SetMaterial(mr)
		maillages.recto:Draw()
		mv:SetVector("$color", cV)
		render.SetMaterial(mv)
		maillages.verso:Draw()
		mt.tranche:SetVector("$color", (cR + cV) * 0.5)
		render.SetMaterial(mt.tranche)
		maillages.tranche:Draw()

		if o.surcouches ~= false then
			local oeil = o.oeil or EyePos()
			local V = oeil - centre
			V:Normalize()
			local vx, vy, vz = V:Dot(X), V:Dot(Y), V:Dot(Z)
			local recto = vz >= 0
			local niveau = recto and nR or nV
			local inv = m:GetInverseTR()


			if o.main then
				local pm = inv * o.main
				local cote = pm.x >= 0 and 1 or -1
				local lg = L * R.mainLargeur
				mt.main:SetVector("$color", Vector(1, 1, 1))
				mt.main:SetFloat("$alpha", R.mainForce * math.min(niveau * 1.1, 1))
				render.SetMaterial(mt.main)

				carreSurFace(maillages, recto, cote * (L / 2 - lg / 2), 0, lg, H, cote > 0 and 0 or 180)
			end


			if o.contacts then
				render.SetMaterial(mt.ombre)
				for _, c in ipairs(o.contacts) do
					local p = inv * c.pos
					local dz = math.abs(p.z) - E / 2
					local portee = c.portee or 0.3
					if dz < portee and math.abs(p.x) < L / 2 + 0.2 and math.abs(p.y) < H / 2 + 0.2 then
						local k = (1 - math.max(dz, 0) / portee) * (c.force or 0.3)
						mt.ombre:SetFloat("$alpha", math.Clamp(k * math.min(niveau * 1.1, 1), 0, 1))
						local s = (c.r or 0.4) * (1 + math.max(dz, 0) * 1.5)
						local a = 0
						if c.dir then
							local d = inv * (c.pos + c.dir) - p
							a = math.deg(math.atan2(d.y, d.x))
						end
						local x = math.Clamp(p.x + (c.dx or 0), -L / 2, L / 2)
						local y = math.Clamp(p.y + (c.dy or 0), -H / 2, H / 2)
						carreSurFace(maillages, p.z > 0, x, y, s * (c.etire or 1), s, a)
					end
				end
			end


			local fh = (o.holo or 1) * R.holo
			if recto and fh > 0 then
				if COS_DE == 0 then COS_DE, COS_A = math.cos(math.rad(R.holoDe)), math.cos(math.rad(R.holoA)) end
				local k = math.Clamp((COS_DE - vz) / math.max(COS_DE - COS_A, 0.0001), 0, 1)
				k = k * k * (3 - 2 * k)

				local Rf = Z * (2 * V:Dot(Z)) - V
				local eclat = math.max(Rf.z, 0) ^ 4
				local a = fh * (R.holoBase + (R.holoPlein + R.holoFlash * eclat) * k)
				mt.holo:SetFloat("$alpha", math.Clamp(a * math.min(nR * 1.1, 1), 0, 0.85))
				local td = Matrix()
				td:Translate(Vector(vx * R.arcVitesse + vy * R.arcVitesse * 0.6 + 0.3, 0, 0))
				td:Rotate(Angle(0, 38, 0))
				td:Scale(Vector(R.arcEchelle, R.arcEchelle, 1))
				mt.holo:SetMatrix("$detailtexturetransform", td)
				render.SetMaterial(mt.holo)
				maillages.rectoHaut:Draw()
			end


			local fr = o.reflet or 1
			if fr > 0 then
				local incl = math.Clamp((1 - math.abs(vz)) * 8, 0, 1)
				local k = fr * niveau * Lerp(incl, R.refletMin, R.refletMax)
				mt.reflet:SetVector("$color", Vector(k, k, k))
				local tb = Matrix()
				local sx = recto and 1 or -1
				local decal = math.Clamp((vx * sx + vy * 0.6) * R.refletCourse, -0.75, 0.75)
				tb:Translate(Vector(0.5, 0.5, 0))
				tb:Rotate(Angle(0, -32, 0))
				tb:Translate(Vector(-0.5 - decal, -0.5, 0))
				mt.reflet:SetMatrix("$basetexturetransform", tb)
				render.SetMaterial(mt.reflet)
				;(recto and maillages.rectoHaut or maillages.versoHaut):Draw()
			end
		end
	cam.PopModelMatrix()
end



function M.FilmDe(carte)
	local g = type(carte) == "table" and carte.gamme
	return (g == nil or g == "grandemaison") and 1 or 0
end


function M.Coins()
	return Vector(-L / 2, H / 2, E / 2), Vector(L / 2, H / 2, E / 2), Vector(L / 2, -H / 2, E / 2), Vector(-L / 2, -H / 2, E / 2)
end

function M.Reconstruire()
	maillages = nil
	mat = nil
	poses = {}
	COS_DE, COS_A = 0, 0
end

