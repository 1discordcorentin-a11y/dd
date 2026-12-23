-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/cl_objets_base.lua









KvnMairie = KvnMairie or {}
local O = KvnMairie.Objets or {}
KvnMairie.Objets = O
local VERSION = "v1"

O.C = {
	sarcelle = Color(34, 201, 190), menthe = Color(127, 232, 220), encre = Color(15, 42, 51), craie = Color(244, 247, 243),
	or_ = Color(255, 209, 102), rouge = Color(240, 106, 90), fond = Color(10, 31, 38), nuit = Color(7, 20, 26),
}




local polices = {}
function O.Police(famille, px)
	local cle = famille .. px
	if polices[cle] then return polices[cle] end
	local nom = "KvnMairieObj." .. cle
	local fontes = { titre = { "Kaven Titre", 1.145 }, fort = { "Kaven Texte Fort", 1.251 }, moyen = { "Kaven Texte Moyen", 1.251 },
		gras = { "Kaven Texte Gras", 1.251 } }
	local f = fontes[famille] or fontes.moyen
	surface.CreateFont(nom, { font = f[1], size = math.max(8, math.Round(px * f[2])), weight = 400, antialias = true, extended = true })
	polices[cle] = nom
	return nom
end


function O.TexteEspace(txt, police, x, y, col, espace, alignDroite)
	surface.SetFont(police)
	local chars = {}
	for c in string.gmatch(txt, "[%z\1-\127\194-\244][\128-\191]*") do chars[#chars + 1] = c end
	local total = 0
	for i, c in ipairs(chars) do total = total + surface.GetTextSize(c) + (i < #chars and espace or 0) end
	if alignDroite then x = x - total end
	surface.SetTextColor(col.r, col.g, col.b, col.a or 255)
	for _, c in ipairs(chars) do
		surface.SetTextPos(x, y)
		surface.DrawText(c)
		x = x + surface.GetTextSize(c) + espace
	end
	return total
end

function O.Texte(txt, police, x, y, col, ax, ay)
	draw.SimpleText(txt, police, x, y, col, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
end

function O.Barre(x, y, l, h, frac, col, fond)
	draw.RoundedBox(math.floor(h / 2), x, y, l, h, fond or Color(244, 247, 243, 26))
	local w = math.floor(l * math.Clamp(frac, 0, 1))
	if w >= h then draw.RoundedBox(math.floor(h / 2), x, y, w, h, col) elseif w > 0 then draw.RoundedBox(math.floor(w / 2), x, y, w, h, col) end
end

function O.Duree(s)
	s = math.max(0, math.floor(s))
	if s >= 3600 then return string.format("%d h %02d", math.floor(s / 3600), math.floor(s % 3600 / 60)) end
	if s >= 60 then return math.ceil(s / 60) .. " min" end
	return s .. " s"
end

function O.Euros(n)
	if KvnMairie.Euros then return KvnMairie.Euros(n) end
	local s = tostring(math.floor(tonumber(n) or 0))
	local k
	repeat s, k = string.gsub(s, "^(%d+)(%d%d%d)", "%1\194\160%2") until k == 0
	return s .. "\194\160$"
end

function O.Maintenant()
	return KvnMairie.Maintenant and KvnMairie.Maintenant() or os.time()
end



local textures = {}
function O.Texture(nom)
	if textures[nom] ~= nil then return textures[nom] or nil end
	textures[nom] = false
	local t = KvnMairie.Textures and KvnMairie.Textures[nom]
	local brut = t and util.Base64Decode(t.b64)
	if not brut then return nil end
	file.CreateDir("kvn_mairie_obj")
	local chemin = "kvn_mairie_obj/" .. VERSION .. "_" .. nom .. "." .. t.ext
	if file.Size(chemin, "DATA") ~= #brut then file.Write(chemin, brut) end
	local m = Material("../data/" .. chemin, "smooth mips")
	if not m or m:IsError() then return nil end
	textures[nom] = m:GetTexture("$basetexture")
	return textures[nom]
end


local materiaux = {}
function O.Materiau(nom, tex, cles, shader)
	if materiaux[nom] then return materiaux[nom] end
	cles = table.Copy(cles or {})
	cles["$basetexture"] = cles["$basetexture"] or "color/white"
	local m = CreateMaterial("kvn_mairie_obj_" .. nom .. "_" .. VERSION, shader or "VertexLitGeneric", cles)
	if tex then
		local t = O.Texture(tex)
		if t then m:SetTexture("$basetexture", t) end
	end
	materiaux[nom] = m
	return m
end



local function sommet(t, p, n, u, v, tg)
	t[#t + 1] = { pos = p, normal = n, u = u, v = v, userdata = { tg.x, tg.y, tg.z, 1 }, color = color_white }
end


local function projeter(p, n, echelle)
	local ax, ay, az = math.abs(n.x), math.abs(n.y), math.abs(n.z)
	if ax >= ay and ax >= az then
		local s = n.x >= 0 and 1 or -1
		return p.y * s / echelle, -p.z / echelle, Vector(0, s, 0)
	elseif ay >= az then
		local s = n.y >= 0 and -1 or 1
		return p.x * s / echelle, -p.z / echelle, Vector(s, 0, 0)
	else
		return p.y / echelle, p.x / echelle, Vector(0, 1, 0)
	end
end


function O.Tri(t, a, b, c, n, uv)
	local nf = (b - a):Cross(c - a)
	if nf:Dot(n) > 0 then b, c = c, b end
	local ua, va, tg = projeter(a, n, uv or 24)
	local ub, vb = projeter(b, n, uv or 24)
	local uc, vc = projeter(c, n, uv or 24)
	sommet(t, a, n, ua, va, tg) sommet(t, b, n, ub, vb, tg) sommet(t, c, n, uc, vc, tg)
end


function O.Quad(t, a, b, c, d, n, uvs, tg)
	n = n or (b - a):Cross(c - a):GetNormalized()
	if not uvs then
		O.Tri(t, a, b, c, n) O.Tri(t, a, c, d, n)
		return
	end
	tg = tg or (b - a):GetNormalized()
	local function tri(p1, q1, p2, q2, p3, q3)
		local nf = (p2 - p1):Cross(p3 - p1)
		if nf:Dot(n) > 0 then p2, q2, p3, q3 = p3, q3, p2, q2 end
		sommet(t, p1, n, q1[1], q1[2], tg) sommet(t, p2, n, q2[1], q2[2], tg) sommet(t, p3, n, q3[1], q3[2], tg)
	end
	tri(a, uvs[1], b, uvs[2], c, uvs[3])
	tri(a, uvs[1], c, uvs[3], d, uvs[4])
end


function O.Boite(t, mn, mx, c, uv, sauf)
	sauf = sauf or {}
	c = math.min(c or 0, (mx.x - mn.x) / 2 - 0.01, (mx.y - mn.y) / 2 - 0.01, (mx.z - mn.z) / 2 - 0.01)
	local ctr, h = (mn + mx) / 2, (mx - mn) / 2
	local H = { h.x, h.y, h.z }
	local function P(a) return ctr + Vector(a[1], a[2], a[3]) end
	local function axe(i, s) local v = { 0, 0, 0 } v[i] = s return Vector(v[1], v[2], v[3]) end
	local noms = { "x", "y", "z" }

	for i = 1, 3 do
		local j, k = i % 3 + 1, (i + 1) % 3 + 1
		for _, s in ipairs({ -1, 1 }) do
			if not sauf[noms[i] .. (s > 0 and "+" or "-")] then
				local pts = {}
				for _, q in ipairs({ { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } }) do
					local a = { 0, 0, 0 }
					a[i] = s * H[i] a[j] = q[1] * (H[j] - c) a[k] = q[2] * (H[k] - c)
					pts[#pts + 1] = P(a)
				end
				O.Quad(t, pts[1], pts[2], pts[3], pts[4], axe(i, s), nil)
			end
		end
	end
	if c <= 0 then return end

	for i = 1, 3 do
		local j, k = i % 3 + 1, (i + 1) % 3 + 1
		for _, si in ipairs({ -1, 1 }) do
			for _, sj in ipairs({ -1, 1 }) do
				local n = (axe(i, si) + axe(j, sj)):GetNormalized()
				local q = {}
				for _, sk in ipairs({ -1, 1 }) do
					local a1 = { 0, 0, 0 } a1[i] = si * H[i] a1[j] = sj * (H[j] - c) a1[k] = sk * (H[k] - c)
					local a2 = { 0, 0, 0 } a2[i] = si * (H[i] - c) a2[j] = sj * H[j] a2[k] = sk * (H[k] - c)
					q[#q + 1] = P(a1) q[#q + 1] = P(a2)
				end
				O.Quad(t, q[1], q[2], q[4], q[3], n)
			end
		end
	end

	for _, sx in ipairs({ -1, 1 }) do for _, sy in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
		local S = { sx, sy, sz }
		local pts = {}
		for i = 1, 3 do
			local a = {}
			for m = 1, 3 do a[m] = S[m] * (m == i and H[m] or (H[m] - c)) end
			pts[i] = P(a)
		end
		O.Tri(t, pts[1], pts[2], pts[3], Vector(sx, sy, sz):GetNormalized())
	end end end
end


local function base(axe)
	local a = axe:GetNormalized()
	local ref = math.abs(a.z) < 0.9 and Vector(0, 0, 1) or Vector(1, 0, 0)
	local b1 = a:Cross(ref):GetNormalized()
	local b2 = a:Cross(b1):GetNormalized()
	return a, b1, b2
end


function O.Cylindre(t, p, axe, r, seg, capDebut, capFin, arrondi)
	seg = seg or 24
	local a, b1, b2 = base(axe)
	local L = axe:Length()
	for i = 0, seg - 1 do
		local t0, t1 = i / seg * math.pi * 2, (i + 1) / seg * math.pi * 2
		local d0 = b1 * math.cos(t0) + b2 * math.sin(t0)
		local d1 = b1 * math.cos(t1) + b2 * math.sin(t1)
		local p00, p10 = p + d0 * r, p + d1 * r
		local p01, p11 = p00 + a * L, p10 + a * L
		local tg = a:Cross(d0)
		local function tri(x1, n1, u1, v1, x2, n2, u2, v2, x3, n3, u3, v3)
			local nm = (n1 + n2 + n3):GetNormalized()
			local nf = (x2 - x1):Cross(x3 - x1)
			if nf:Dot(nm) > 0 then x2, n2, u2, v2, x3, n3, u3, v3 = x3, n3, u3, v3, x2, n2, u2, v2 end
			sommet(t, x1, n1, u1, v1, tg) sommet(t, x2, n2, u2, v2, tg) sommet(t, x3, n3, u3, v3, tg)
		end
		tri(p00, d0, i / seg, 0, p10, d1, (i + 1) / seg, 0, p11, d1, (i + 1) / seg, 1)
		tri(p00, d0, i / seg, 0, p11, d1, (i + 1) / seg, 1, p01, d0, i / seg, 1)
		for _, cap in ipairs({ { capDebut, p, -a }, { capFin, p + a * L, a } }) do
			if cap[1] then
				local c0, c1 = cap[2] + d0 * r, cap[2] + d1 * r
				local nf = (c0 - cap[2]):Cross(c1 - cap[2])
				local u0, v0 = 0.5 + math.cos(t0) * 0.5, 0.5 + math.sin(t0) * 0.5
				local u1, v1 = 0.5 + math.cos(t1) * 0.5, 0.5 + math.sin(t1) * 0.5
				if nf:Dot(cap[3]) > 0 then c0, c1, u0, v0, u1, v1 = c1, c0, u1, v1, u0, v0 end
				sommet(t, cap[2], cap[3], 0.5, 0.5, b1) sommet(t, c0, cap[3], u0, v0, b1) sommet(t, c1, cap[3], u1, v1, b1)
			end
		end
	end
end


function O.Tore(t, ctr, axe, R, r, segR, segr)
	segR, segr = segR or 36, segr or 12
	local a, b1, b2 = base(axe)
	local function pt(i, j)
		local th, ph = i / segR * math.pi * 2, j / segr * math.pi * 2
		local d = b1 * math.cos(th) + b2 * math.sin(th)
		local n = d * math.cos(ph) + a * math.sin(ph)
		return ctr + d * R + n * r, n, j / segr, i / segR
	end
	for i = 0, segR - 1 do for j = 0, segr - 1 do
		local p1, n1, u1, v1 = pt(i, j)
		local p2, n2, u2, v2 = pt(i + 1, j)
		local p3, n3, u3, v3 = pt(i + 1, j + 1)
		local p4, n4, u4, v4 = pt(i, j + 1)
		local tg = (p2 - p1):GetNormalized()
		local function tri(x1, m1, s1, w1, x2, m2, s2, w2, x3, m3, s3, w3)
			local nm = (m1 + m2 + m3)
			local nf = (x2 - x1):Cross(x3 - x1)
			if nf:Dot(nm) > 0 then x2, m2, s2, w2, x3, m3, s3, w3 = x3, m3, s3, w3, x2, m2, s2, w2 end
			sommet(t, x1, m1, s1, w1, tg) sommet(t, x2, m2, s2, w2, tg) sommet(t, x3, m3, s3, w3, tg)
		end
		tri(p1, n1, u1, v1, p2, n2, u2, v2, p3, n3, u3, v3)
		tri(p1, n1, u1, v1, p3, n3, u3, v3, p4, n4, u4, v4)
	end end
end


function O.Sphere(t, ctr, r, seg)
	seg = seg or 12
	local function pt(i, j)
		local th, ph = i / seg * math.pi * 2, (j / seg - 0.5) * math.pi
		local n = Vector(math.cos(ph) * math.cos(th), math.cos(ph) * math.sin(th), math.sin(ph))
		return ctr + n * r, n, i / seg, j / seg
	end
	for i = 0, seg - 1 do for j = 0, seg - 1 do
		local p1, n1, u1, v1 = pt(i, j)
		local p2, n2, u2, v2 = pt(i + 1, j)
		local p3, n3, u3, v3 = pt(i + 1, j + 1)
		local p4, n4, u4, v4 = pt(i, j + 1)
		local tg = Vector(-math.sin(i / seg * math.pi * 2), math.cos(i / seg * math.pi * 2), 0)
		for _, tr in ipairs({ { p1, n1, u1, v1, p2, n2, u2, v2, p3, n3, u3, v3 }, { p1, n1, u1, v1, p3, n3, u3, v3, p4, n4, u4, v4 } }) do
			local x1, m1, s1, w1, x2, m2, s2, w2, x3, m3, s3, w3 = unpack(tr)
			if (x2 - x1):Cross(x3 - x1):LengthSqr() > 1e-8 then
				if (x2 - x1):Cross(x3 - x1):Dot(m1 + m2 + m3) > 0 then x2, m2, s2, w2, x3, m3, s3, w3 = x3, m3, s3, w3, x2, m2, s2, w2 end
				sommet(t, x1, m1, s1, w1, tg) sommet(t, x2, m2, s2, w2, tg) sommet(t, x3, m3, s3, w3, tg)
			end
		end
	end end
end

function O.Maillage(t)
	if #t == 0 then return nil end
	local m = Mesh()
	m:BuildFromTriangles(t)
	return m
end



local DIRS = { Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1) }



function O.Eclairer(pos, gain, plancher, lampes, ajout)
	gain, plancher = gain or 1, plancher or 0.03
	render.SuppressEngineLighting(true)
	for i, d in ipairs(DIRS) do
		local c = render.ComputeLighting(pos, d) * gain
		if ajout then c = c + ajout[i] end
		render.SetModelLighting(i - 1, math.max(c.x, plancher), math.max(c.y, plancher), math.max(c.z, plancher))
	end
	render.SetLocalModelLights(lampes or {})
end


function O.EclairageFixe(cube, lampes)
	render.SuppressEngineLighting(true)
	for i = 1, 6 do local c = cube[i] render.SetModelLighting(i - 1, c.x, c.y, c.z) end
	render.SetLocalModelLights(lampes or {})
end

function O.FinEclairage()
	render.SetLocalModelLights({})
	render.SuppressEngineLighting(false)
end


function O.Angle3D2D(n, haut)
	local a = n:Angle()
	a:RotateAroundAxis(a:Up(), 90)
	a:RotateAroundAxis(a:Forward(), 90)
	if haut then

		local r = a:Right()
		local ang = math.deg(math.atan2((-r):Cross(haut):Dot(n), (-r):Dot(haut)))
		a:RotateAroundAxis(n, ang)
	end
	return a
end


local modeles = {}
function O.ModeleClient(chemin)
	local e = modeles[chemin]
	if IsValid(e) then return e end
	e = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
	if not IsValid(e) then return nil end
	e:SetNoDraw(true)
	modeles[chemin] = e
	return e
end

