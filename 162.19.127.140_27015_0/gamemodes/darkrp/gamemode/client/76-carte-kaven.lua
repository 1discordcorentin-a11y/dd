-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/76-carte-kaven.lua
































local CK = KAVEN.CarteKaven
local TEX = KAVEN.CarteKavenTex or {}
local ARME = CK.Arme
local VM_MODELE = "models/weapons/c_bugbait.mdl"




local STYLES = {
	carte_gold = {
		tex = "gold", encre = Color(42, 29, 5), clair = Color(255, 255, 255, 77), sombre = Color(0, 0, 0, 102),
		reflet = Vector(1, 0.84, 0.52), refletForce = 0.62, irise = 0,
		tranche = { Color(255, 232, 160), Color(236, 198, 104), Color(206, 162, 66), Color(168, 124, 40), Color(112, 82, 24) },
	},
	carte_platine = {
		tex = "platine", encre = Color(20, 35, 43), clair = Color(255, 255, 255, 77), sombre = Color(0, 0, 0, 102),
		reflet = Vector(1, 1, 1), refletForce = 0.55, irise = 0,
		tranche = { Color(246, 249, 251), Color(222, 229, 234), Color(196, 204, 211), Color(166, 174, 182), Color(118, 126, 134) },
	},
	carte_black = {
		tex = "black", encre = Color(243, 238, 223), sombre = Color(0, 0, 0, 179), clairBas = true,
		reflet = Vector(0.85, 0.88, 1), refletForce = 0.30, irise = 1,
		tranche = "irise",
	},
}
CK.Styles = STYLES


local MM = 1 / 25.4
local L, H, E = 85.6 * MM, 53.98 * MM, 1.2 * MM
local RC = 3.18 * MM
local RELIEF = 0.3 * MM
local HAUT = 0.08 * MM
CK.L, CK.H, CK.E = L, H, E


local TW, TH = 1024, 646
local G_TEXTE = {
	nom = { x = 76.8, y = 533.95, h = 41, max = 760 },
	membre = { droite = 947.2, y = 529.45, h = 19 },
	date = { droite = 947.2, y = 548.45, h = 31 },
	puce = { x = 76.8, y = 273.8, l = 130.55, h = 100.4, r = 16.4 },
	signature = { x = 76.8, y = 226, l = 560, h = 92 },
}


local RT_L, RT_H, RT_VERSO = 1024, 1300, 654




file.CreateDir("kvn_carte_kaven")
local fixes = {}
local function fixe(nom, drapeaux)
	local m = fixes[nom]
	if m ~= nil then return m or nil end
	fixes[nom] = false
	local t = TEX[nom]
	if not t or not t[2] then return nil end
	local b64 = table.concat(t, "", 2)
	local brut = util.Base64Decode(b64)
	if not brut or #brut < 16 then return nil end
	local p = "kvn_carte_kaven/" .. nom .. "_" .. util.CRC(b64) .. "." .. t[1]
	if file.Size(p, "DATA") ~= #brut then
		file.Write(p, brut)

		for _, f in ipairs(file.Find("kvn_carte_kaven/" .. nom .. "_*." .. t[1], "DATA") or {}) do
			if "kvn_carte_kaven/" .. f ~= p then file.Delete("kvn_carte_kaven/" .. f) end
		end
	end
	local mat = Material("../data/" .. p, drapeaux or "smooth mips")
	if not mat or mat:IsError() then return nil end
	fixes[nom] = mat
	return mat
end
local function fixeTexture(nom, drapeaux)
	local m = fixe(nom, drapeaux)
	return m and m:GetTexture("$basetexture") or nil
end





local function contour(l, h, r, pas, cx, cy)
	cx, cy = cx or 0, cy or 0
	local pts = {}
	local coins = { { l / 2 - r, h / 2 - r, 0 }, { -l / 2 + r, h / 2 - r, 90 }, { -l / 2 + r, -h / 2 + r, 180 }, { l / 2 - r, -h / 2 + r, 270 } }
	for _, c in ipairs(coins) do
		for i = 0, pas do
			local a = math.rad(c[3] + 90 * i / pas)
			local nx, ny = math.cos(a), math.sin(a)
			pts[#pts + 1] = { cx + c[1] + nx * r, cy + c[2] + ny * r, nx, ny }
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


local function face(pts, z, sens, uv, cx, cy)
	local n = Vector(0, 0, sens)
	local c = Vector(cx or 0, cy or 0, z)
	local uc, vc = uv(cx or 0, cy or 0)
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



local function uvRecto(x, y) return (x + L / 2) / L, (H / 2 - y) / H end
local function uvVerso(x, y) return (L / 2 - x) / L, (H / 2 - y) / H end



local IRISE = { Color(255, 122, 198), Color(255, 211, 110), Color(122, 242, 214), Color(138, 180, 255) }
local function couleurTranche(style, j, p)
	if style.tranche == "irise" then
		if j == 1 or j == 5 then return Color(34, 34, 40) end
		local a = (math.deg(math.atan2(p[2] / H, p[1] / L)) + 360) % 360 / 90
		local i = math.floor(a) % 4 + 1
		local f = a - math.floor(a)
		local c1, c2 = IRISE[i], IRISE[i % 4 + 1]
		local k = (j == 3) and 0.62 or 0.4
		return Color(Lerp(f, c1.r, c2.r) * k, Lerp(f, c1.g, c2.g) * k, Lerp(f, c1.b, c2.b) * k)
	end
	local c = style.tranche[j]
	local k = 0.9 + 0.1 * p[4]
	return Color(math.Clamp(c.r * k, 0, 255), math.Clamp(c.g * k, 0, 255), math.Clamp(c.b * k, 0, 255))
end


local function tranche(pts, style, haut, bas)
	local anneaux = {}
	for j = 0, 4 do
		local a = math.rad(90 - 180 * j / 4)
		local nz, k = math.sin(a), math.cos(a)
		local retrait = (1 - k) * (haut - bas) * 0.28
		local z = Lerp((nz + 1) / 2, bas, haut)
		local an = {}
		for i, p in ipairs(pts) do
			an[i] = { p = Vector(p[1] - p[3] * retrait, p[2] - p[4] * retrait, z), n = Vector(p[3] * k, p[4] * k, nz):GetNormalized(), c = couleurTranche(style, j + 1, p) }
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
end

local maillages
local function construire()
	local mg = { tranches = {} }
	local pts = contour(L, H, RC, 10)
	tris = {} face(pts, E / 2, 1, uvRecto) mg.recto = maillage(tris)
	tris = {} face(pts, -E / 2, -1, uvVerso) mg.verso = maillage(tris)



	tris = {} face(pts, E / 2 + HAUT, 1, uvRecto) mg.rectoHaut = maillage(tris)
	tris = {} face(pts, -E / 2 - HAUT, -1, uvVerso) mg.versoHaut = maillage(tris)
	for id, st in pairs(STYLES) do
		tris = {} tranche(pts, st, E / 2, -E / 2) mg.tranches[id] = maillage(tris)
	end


	local P = G_TEXTE.puce
	local pl, ph = P.l / TW * L, P.h / TH * H
	local pcx = ((P.x + P.l / 2) / TW - 0.5) * L
	local pcy = (0.5 - (P.y + P.h / 2) / TH) * H
	local ppts = contour(pl, ph, P.r / TW * L, 4, pcx, pcy)
	tris = {} face(ppts, E / 2 + RELIEF, 1, uvRecto, pcx, pcy) mg.puce = maillage(tris)
	tris = {} face(ppts, E / 2 + RELIEF + HAUT, 1, uvRecto, pcx, pcy) mg.puceHaut = maillage(tris)

	tris = {}
	for i, a in ipairs(ppts) do
		local b = ppts[i % #ppts + 1]
		local n = Vector(a[3], a[4], 0)
		local c1, c2 = Color(246, 222, 150), Color(150, 112, 40)
		local a1, b1 = Vector(a[1], a[2], E / 2 + RELIEF), Vector(b[1], b[2], E / 2 + RELIEF)
		local a0, b0 = Vector(a[1], a[2], E / 2 - 0.01 * MM), Vector(b[1], b[2], E / 2 - 0.01 * MM)
		sommet(a1, n, 0, 0, c1) sommet(b0, n, 0, 0, c2) sommet(a0, n, 0, 0, c2)
		sommet(a1, n, 0, 0, c1) sommet(b1, n, 0, 0, c1) sommet(b0, n, 0, 0, c2)
	end
	mg.puceBord = maillage(tris)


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


local mat
local function unlit(nom, cles)
	cles = cles or {}
	cles["$basetexture"] = cles["$basetexture"] or "color/white"
	return CreateMaterial("kvn_ck_" .. nom .. "_v2", "UnlitGeneric", cles)
end

local function materiaux()
	if mat then return mat end
	mat = {}
	mat.recto = unlit("recto")
	mat.verso = unlit("verso")
	mat.puce = unlit("puce")
	mat.tranche = unlit("tranche", { ["$vertexcolor"] = 1 })
	mat.reflet = unlit("reflet", { ["$additive"] = 1 })
	mat.irise = unlit("irise", { ["$additive"] = 1 })


	mat.refletZ = unlit("refletz", { ["$additive"] = 1, ["$ignorez"] = 1 })
	mat.iriseZ = unlit("irisez", { ["$additive"] = 1, ["$ignorez"] = 1 })
	mat.ombre = unlit("ombre", { ["$translucent"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1 })
	mat.main = unlit("main", { ["$translucent"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1 })
	local t = fixeTexture("reflet", "smooth")
	if t then mat.reflet:SetTexture("$basetexture", t) end
	if t then mat.refletZ:SetTexture("$basetexture", t) end
	t = fixeTexture("irise", "smooth")
	if t then mat.irise:SetTexture("$basetexture", t) mat.iriseZ:SetTexture("$basetexture", t) end
	t = fixeTexture("ombre", "smooth")
	if t then mat.ombre:SetTexture("$basetexture", t) end
	t = fixeTexture("degrade", "smooth")
	if t then mat.main:SetTexture("$basetexture", t) end
	return mat
end


local poses = {}
local function poserTexture(m, cle, tex, v0, vs)
	local e = poses[cle]
	if not e then e = {} poses[cle] = e end
	if e.tex ~= tex then
		m:SetTexture("$basetexture", tex)
		e.tex = tex
	end
	if e.v0 ~= v0 or e.vs ~= vs then
		local t = Matrix()
		t:Translate(Vector(0, v0, 0))
		t:Scale(Vector(1, vs, 1))
		m:SetMatrix("$basetexturetransform", t)
		e.v0, e.vs = v0, vs
	end
end


surface.CreateFont("KvnCK.Nom1", { font = "Courier New", size = 42, weight = 700, antialias = true, extended = true })
surface.CreateFont("KvnCK.Nom2", { font = "Courier New", size = 36, weight = 700, antialias = true, extended = true })
surface.CreateFont("KvnCK.Nom3", { font = "Courier New", size = 30, weight = 700, antialias = true, extended = true })
surface.CreateFont("KvnCK.Membre", { font = "Courier New", size = 19, weight = 700, antialias = true, extended = true })
surface.CreateFont("KvnCK.Date", { font = "Courier New", size = 33, weight = 700, antialias = true, extended = true })
surface.CreateFont("KvnCK.Signature", { font = "Segoe Script", size = 50, weight = 400, antialias = true, extended = true })


local ACCENTS = {
	["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç", ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë",
	["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["œ"] = "Œ",
	["æ"] = "Æ", ["ÿ"] = "Ÿ",
}
local function majuscules(s)
	return (string.gsub(string.upper(tostring(s or "")), "[\195\197][\128-\191]", function(c) return ACCENTS[c] or c end))
end


local function caracteres(s)
	local t = {}
	for c in string.gmatch(tostring(s or ""), "[%z\1-\127\194-\244][\128-\191]*") do t[#t + 1] = c end
	return t
end


local function espace(chars, police, x, y, esp, col)
	surface.SetFont(police)
	local cx = x
	for _, ch in ipairs(chars) do
		local w = surface.GetTextSize(ch)
		if col then
			surface.SetTextColor(col.r, col.g, col.b, col.a)
			surface.SetTextPos(math.Round(cx), math.Round(y))
			surface.DrawText(ch)
		end
		cx = cx + w + esp
	end
	return cx - x - esp
end


local function grave(st, chars, police, x, y, esp, alpha)
	alpha = alpha or 1
	if st.clair then
		local c = st.clair
		espace(chars, police, x, y + 1, esp, Color(c.r, c.g, c.b, c.a * alpha))
	end
	local s = st.sombre
	if st.clairBas then
		espace(chars, police, x, y + 1, esp, Color(s.r, s.g, s.b, s.a * alpha))
	else
		espace(chars, police, x, y - 1, esp, Color(s.r, s.g, s.b, s.a * alpha))
	end
	espace(chars, police, x, y, esp, Color(st.encre.r, st.encre.g, st.encre.b, 255 * alpha))
end


local function nomAjuste(nom)
	local chars = caracteres(majuscules(nom))
	for _, police in ipairs({ "KvnCK.Nom1", "KvnCK.Nom2", "KvnCK.Nom3" }) do
		local taille = police == "KvnCK.Nom1" and 42 or (police == "KvnCK.Nom2" and 36 or 30)
		local esp = 0.16 * taille
		if espace(chars, police, 0, 0, esp) <= G_TEXTE.nom.max then return chars, police, esp, taille end
	end
	local esp = 0.16 * 30
	while #chars > 1 and espace(chars, "KvnCK.Nom3", 0, 0, esp) > G_TEXTE.nom.max do
		table.remove(chars)
		chars[#chars] = "…"
	end
	return chars, "KvnCK.Nom3", esp, 30
end

local function composer(rt, d)
	local st = STYLES[d.carte]
	local fr, fv = fixe(st.tex .. "_r"), fixe(st.tex .. "_v")
	render.PushRenderTarget(rt)
		render.Clear(0, 0, 0, 255)
		cam.Start2D()
			surface.SetDrawColor(255, 255, 255, 255)
			if fr then
				surface.SetMaterial(fr)
				surface.DrawTexturedRect(0, 0, TW, TH)

				surface.DrawTexturedRectUV(0, TH, TW, 4, 0, 0.998, 1, 1)
			end
			if fv then
				surface.SetMaterial(fv)
				surface.DrawTexturedRect(0, RT_VERSO, TW, TH)
				surface.DrawTexturedRectUV(0, RT_VERSO - 4, TW, 4, 0, 0, 1, 0.002)
			end


			local N = G_TEXTE.nom
			local chars, police, esp, taille = nomAjuste(d.nom)
			surface.SetFont(police)
			local _, hT = surface.GetTextSize("M")
			grave(st, chars, police, N.x, N.y + N.h / 2 - hT / 2, esp)
			local M, D = G_TEXTE.membre, G_TEXTE.date
			local cm = caracteres("MEMBRE")
			local wm = espace(cm, "KvnCK.Membre", 0, 0, 0.2 * 19)
			surface.SetFont("KvnCK.Membre")
			local _, hm = surface.GetTextSize("M")

			grave(st, cm, "KvnCK.Membre", M.droite - 0.2 * 19 - wm, M.y + M.h / 2 - hm / 2, 0.2 * 19, 0.7)
			local cd = caracteres(d.membre)
			local wd = espace(cd, "KvnCK.Date", 0, 0, 0.08 * 33)
			surface.SetFont("KvnCK.Date")
			local _, hd = surface.GetTextSize("0")
			grave(st, cd, "KvnCK.Date", D.droite - 0.08 * 33 - wd, D.y + D.h / 2 - hd / 2, 0.08 * 33)


			local S = G_TEXTE.signature
			local sig = caracteres(d.nom)
			surface.SetFont("KvnCK.Signature")
			local ws, hs = surface.GetTextSize(table.concat(sig))
			while #sig > 1 and ws > S.l - 50 do
				table.remove(sig)
				ws, hs = surface.GetTextSize(table.concat(sig))
			end
			local cx, cy = S.x + 26 + ws / 2, RT_VERSO + S.y + S.h / 2
			local m = Matrix()
			m:Translate(Vector(cx, cy, 0))
			m:Rotate(Angle(0, -3, 0))
			m:Translate(Vector(-cx, -cy, 0))
			cam.PushModelMatrix(m, true)
				surface.SetTextColor(24, 36, 96, 235)
				surface.SetTextPos(math.Round(S.x + 26), math.Round(cy - hs / 2))
				surface.DrawText(table.concat(sig))
			cam.PopModelMatrix()
		cam.End2D()
	render.PopRenderTarget()
end



local taches = {}
local function auRendu(f)
	taches[#taches + 1] = f
	if #taches == 1 then
		hook.Add("PostRender", "KvnCK_Composer", function()
			local t = table.remove(taches, 1)
			if t then
				local ok, err = pcall(t)
				if not ok then ErrorNoHalt("[KAVEN carte] " .. tostring(err) .. "\n") end
			end
			if #taches == 0 then hook.Remove("PostRender", "KvnCK_Composer") end
		end)
	end
end

local NB_FENTES = 6
local fentes = {}
for i = 1, NB_FENTES do fentes[i] = { vu = 0 } end
CK.Fentes = fentes

local function cleDe(d) return d.carte .. "\0" .. d.nom .. "\0" .. d.membre end






function CK.Texture(d)
	local cle = cleDe(d)
	local t = RealTime()
	local f
	for _, x in ipairs(fentes) do
		if x.cle == cle then f = x break end
	end
	if f then


		if (f.pret and t - f.vu > 5) or (not f.pret and t - f.demande > 2) then
			f.pret, f.demande = false, t
			local dd = { carte = d.carte, nom = d.nom, membre = d.membre }
			auRendu(function() if f.cle == cle then composer(f.rt, dd) f.pret, f.deja = true, true end end)
		end
		f.vu = t
		return (f.pret or f.deja) and f.rt or nil
	end

	for _, x in ipairs(fentes) do
		if (not f or x.vu < f.vu) and t - x.vu > 0.5 then f = x end
	end
	if not f then return nil end
	local i = 1
	for k, x in ipairs(fentes) do if x == f then i = k end end
	f.rt = f.rt or GetRenderTargetEx("kvn_ck_carte_" .. i, RT_L, RT_H, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 0, 0, IMAGE_FORMAT_RGBA8888)
	f.cle, f.vu, f.pret, f.deja, f.demande = cle, t, false, false, t
	local dd = { carte = d.carte, nom = d.nom, membre = d.membre }
	auRendu(function() if f.cle == cle then composer(f.rt, dd) f.pret, f.deja = true, true end end)
	return nil
end

hook.Add("OnScreenSizeChanged", "KvnCK_Fentes", function()
	for _, x in ipairs(fentes) do x.pret, x.deja, x.cle = false, false, nil end
end)


function CK.Donnees(ply, arme)
	arme = arme or (IsValid(ply) and ply:GetActiveWeapon())
	if not IsValid(arme) or arme:GetClass() ~= ARME then return nil end
	local carte = arme:GetNW2String(CK.NW_CARTE, "")
	if not STYLES[carte] then return nil end
	local m = arme:GetNW2String(CK.NW_MEMBRE, "")
	if m == "" then m = os.date("%m/%y") end
	return { carte = carte, nom = IsValid(ply) and ply:Nick() or "", membre = m }
end


local R = {
	lumBase = 0.40, lumGain = 0.8, lumMax = 1.0, plancher = 0.40, teinte = 0.15,

	refletFace = 0.32, refletCiel = 0.68, refletCourse = 2.6,

	iriseFace = 0.16, iriseBiais = 0.5, iriseCourse = 2.2,

	mainLargeur = 90 / 416, mainForce = 0.30,
}
CK.Rendu = R


local function ton(l)
	local lum = (l.x + l.y + l.z) / 3
	local niveau = math.Clamp(R.lumBase + lum * R.lumGain, R.plancher, R.lumMax)
	local s = math.max(lum, 0.0001)


	local tx = math.Clamp(1 + (l.x / s - 1) * R.teinte, 0.9, 1.1)
	local ty = math.Clamp(1 + (l.y / s - 1) * R.teinte, 0.9, 1.1)
	local tz = math.Clamp(1 + (l.z / s - 1) * R.teinte, 0.9, 1.1)
	return Vector(tx * niveau, ty * niveau, tz * niveau), niveau
end


local mTrans = Matrix()


local function carreSurFace(maill, recto, x, y, l, h, a)
	mTrans:Identity()
	mTrans:SetTranslation(Vector(x, y, (recto and 1 or -1) * (E / 2 + HAUT * 1.5)))
	if a and a ~= 0 then mTrans:Rotate(Angle(0, a, 0)) end
	mTrans:Scale(Vector(l, h, 1))
	cam.PushModelMatrix(mTrans, true)
		;(recto and maill.carreHaut or maill.carreBas):Draw()
	cam.PopModelMatrix()
end


local function bande(m, decal, angle)
	local tb = Matrix()
	tb:Translate(Vector(0.5, 0.5, 0))
	tb:Rotate(Angle(0, angle, 0))
	tb:Translate(Vector(-0.5 - decal, -0.5, 0))
	m:SetMatrix("$basetexturetransform", tb)
end









function CK.Dessiner(m, o)
	local st = STYLES[o.d and o.d.carte or ""]
	if not st then return end
	local mt = materiaux()
	if not maillages then return end
	local centre = m:GetTranslation()
	local X, Y, Z = m:GetForward(), -m:GetRight(), m:GetUp()

	X:Normalize() Y:Normalize() Z:Normalize()
	local pl = o.posLumiere or centre
	local cR, nR = ton(render.ComputeLighting(pl, Z))
	local cV, nV = ton(render.ComputeLighting(pl, -Z))

	local pf = o.plancher
	if pf then
		if nR < pf then cR = cR * (pf / nR) nR = pf end
		if nV < pf then cV = cV * (pf / nV) nV = pf end
	end


	local rt = o.rt
	if rt then
		poserTexture(mt.recto, "r", rt, 0, TH / RT_H)
		poserTexture(mt.verso, "v", rt, RT_VERSO / RT_H, TH / RT_H)
		poserTexture(mt.puce, "p", rt, 0, TH / RT_H)
	else
		local fr, fv = fixeTexture(st.tex .. "_r"), fixeTexture(st.tex .. "_v")
		if not fr or not fv then return end
		poserTexture(mt.recto, "r", fr, 0, 1)
		poserTexture(mt.verso, "v", fv, 0, 1)
		poserTexture(mt.puce, "p", fr, 0, 1)
	end
	local surcouches = o.surcouches ~= false



	cam.PushModelMatrix(m)
		mt.recto:SetVector("$color", cR)
		render.SetMaterial(mt.recto)
		maillages.recto:Draw()
		mt.verso:SetVector("$color", cV)
		render.SetMaterial(mt.verso)
		maillages.verso:Draw()
		mt.tranche:SetVector("$color", (cR + cV) * 0.5)
		render.SetMaterial(mt.tranche)
		maillages.tranches[o.d.carte]:Draw()

		if surcouches then

			mt.puce:SetVector("$color", cR)
			render.SetMaterial(mt.puce)
			maillages.puce:Draw()
			mt.tranche:SetVector("$color", cR)
			render.SetMaterial(mt.tranche)
			maillages.puceBord:Draw()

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
							local dd = inv * (c.pos + c.dir) - p
							a = math.deg(math.atan2(dd.y, dd.x))
						end
						local x = math.Clamp(p.x + (c.dx or 0), -L / 2, L / 2)
						local y = math.Clamp(p.y + (c.dy or 0), -H / 2, H / 2)
						carreSurFace(maillages, p.z > 0, x, y, s * (c.etire or 1), s, a)
					end
				end
			end



			local Nf = recto and Z or -Z
			local Rf = Nf * (2 * V:Dot(Nf)) - V
			local ciel = math.Clamp(Rf.z * 0.5 + 0.5, 0, 1) ^ 2
			local sx = recto and 1 or -1
			local decal = math.Clamp((vx * sx + vy * 0.6) * R.refletCourse, -0.95, 0.95)
			local k = st.refletForce * niveau * (R.refletFace + R.refletCiel * ciel)
			local mRef = o.sansProfondeur and mt.refletZ or mt.reflet
			mRef:SetVector("$color", st.reflet * k)
			bande(mRef, decal, -32)
			render.SetMaterial(mRef)
			;(recto and maillages.rectoHaut or maillages.versoHaut):Draw()

			if recto then
				local kp = niveau * (0.18 + 0.5 * ciel)
				mRef:SetVector("$color", Vector(1, 0.86, 0.55) * kp)
				bande(mRef, decal * 1.7 + 0.15, -32)
				maillages.puceHaut:Draw()
			end


			if st.irise > 0 then
				local biais = math.Clamp((1 - math.abs(vz)) * 3, 0, 1)
				local ki = st.irise * math.min(niveau * 1.1, 1) * (R.iriseFace + R.iriseBiais * biais)
				local mIr = o.sansProfondeur and mt.iriseZ or mt.irise
				mIr:SetVector("$color", Vector(ki, ki, ki))
				bande(mIr, math.Clamp((vx * sx * 1.2 - vy * 0.8) * R.iriseCourse - 0.25, -0.95, 0.95), 52)
				render.SetMaterial(mIr)
				;(recto and maillages.rectoHaut or maillages.versoHaut):Draw()
			end
		end
	cam.PopModelMatrix()
end







local G = {
	prise = { pos = Vector(3.538, -4.468, -2.164), ang = Angle(-14.78, 88.88, -134.36), rot = 0, decal = Vector(-0.2, -0.8, 0) },
	doigts = { { -26, -8, -8 }, { -31, -12, -10 }, { -36, -45, -35 }, { -40, -48, -38 } },
	pouce = { Angle(15, 10, 0), Angle(0, 0, 0), Angle(0, 0, 0) },
	ouverture = { -16, 18 },
	poses = {
		poche = { o = Vector(6.0, -9.2, 10.5), t = 55, l = -24, r = 30 },
		repos = { o = Vector(2.78, -2.72, 11.82), t = 26, l = -16, r = 0.7 },
		lecture = { o = Vector(-0.04, -0.08, 7.86), t = 5, l = -7, r = -2.9 },
		montrer = { o = Vector(2.22, -0.64, 13.12), t = 4, l = -26, r = -0.7 },
	},
	fov = { repos = 54, lecture = 47 },
	durees = { sortie = 0.35, lever = 0.30, baisser = 0.42, montrer = 0.38, tenir = 1.1, retour = 0.42, retourner = 0.45 },
	bob = 1, souffle = 1, retard = 1, balancier = 1,
	assombrir = 41,
	contacts = {
		{ os = "ValveBiped.Bip01_R_Finger02", bout = 0.35, r = 0.45, etire = 2.15, force = 0.35, dx = -0.08, dy = -0.08 },
		{ os = "ValveBiped.Bip01_R_Finger12", bout = 0.45, r = 0.30, etire = 1.6, force = 0.25 },
		{ os = "ValveBiped.Bip01_R_Finger22", bout = 0.45, r = 0.28, etire = 1.6, force = 0.20 },
	},








	tiers = { echelle = 1.75, lacet = 25, tangage = 18, roulis = 8, pince = Vector(0.36, 0.10, 0), enfonce = 0.04 },
}
CK.Reglages = G
G.version = 0

function CK.Regler(t)
	for k, v in pairs(t) do G[k] = v end
	G.version = G.version + 1
end

local A = {
	sortie = { de = 0, vers = 1, debut = 0, duree = 0 },
	lecture = { de = 0, vers = 0, debut = 0, duree = 0 },
	face = { de = 0, vers = 0, debut = 0, duree = 0 },
	montrerDebut = nil,
	retardY = 0, retardP = 0, angPrec = nil,
}
CK.Etat = A

local function easeOut(x) return 1 - (1 - x) ^ 3 end
local function easeInOut(x) return x < 0.5 and 4 * x * x * x or 1 - (-2 * x + 2) ^ 3 / 2 end

local function valeur(tw)
	if tw.duree <= 0 then return tw.vers end
	local k = math.Clamp((RealTime() - tw.debut) / tw.duree, 0, 1)
	return Lerp((tw.courbe or easeInOut)(k), tw.de, tw.vers)
end

local function lancer(tw, vers, duree, courbe)
	tw.de = valeur(tw)
	tw.vers = vers
	tw.debut = RealTime()
	tw.duree = duree
	tw.courbe = courbe or easeInOut
end

local function valeurMontrer()
	local d0 = A.montrerDebut
	if not d0 then return 0 end
	local t = RealTime() - d0
	local D = G.durees
	if t < D.montrer then return easeOut(t / D.montrer) end
	t = t - D.montrer
	if t < D.tenir then return 1 end
	t = t - D.tenir
	if t < D.retour then return 1 - easeInOut(t / D.retour) end
	A.montrerDebut = nil
	A.aideDebut = RealTime()
	return 0
end


local function repereYeux(pos, ang)
	local F, Rt, U = ang:Forward(), ang:Right(), ang:Up()
	local m = Matrix()
	m:SetUnpacked(Rt.x, U.x, -F.x, pos.x, Rt.y, U.y, -F.y, pos.y, Rt.z, U.z, -F.z, pos.z, 0, 0, 0, 1)
	return m
end

local function matricePose(p)
	local m = Matrix()
	m:SetTranslation(Vector(p.o.x, p.o.y, -p.o.z))
	m:Rotate(Angle(p.l, 0, 0))
	m:Rotate(Angle(0, 0, -p.t))
	m:Rotate(Angle(0, p.r, 0))
	return m
end

local function melanger(a, b, k)
	if k <= 0 then return a end
	if k >= 1 then return b end
	return { o = LerpVector(k, a.o, b.o), t = Lerp(k, a.t, b.t), l = Lerp(k, a.l, b.l), r = Lerp(k, a.r, b.r) }
end

local function matricePrise(p)
	local m = Matrix()
	m:SetTranslation(p.pos)
	m:SetAngles(p.ang)
	if p.rot and p.rot ~= 0 then m:Rotate(Angle(0, p.rot, 0)) end
	if p.tourne then m:Rotate(p.tourne) end
	if p.decal then m:Translate(p.decal) end
	return m
end

local function poseCourante()
	local P = G.poses
	local eS = valeur(A.sortie)
	local eL = valeur(A.lecture)
	local eM = valeurMontrer()
	local p = melanger(P.repos, P.lecture, eL)
	p = melanger(p, P.montrer, eM)
	local ct = RealTime()
	local ply = LocalPlayer()
	local q = { o = Vector(p.o.x, p.o.y, p.o.z), t = p.t, l = p.l, r = p.r }
	local calme = (1 - eM)
	local v = math.min(ply:GetVelocity():Length2D() / 220, 1) * (1 - 0.65 * eL) * calme * G.bob
	if not ply:OnGround() then v = 0 end
	local ph = ct * 5.6
	q.o.x = q.o.x + math.cos(ph) * 0.32 * v
	q.o.y = q.o.y - math.abs(math.sin(ph)) * 0.42 * v
	q.r = q.r + math.cos(ph) * 1.4 * v
	q.o.y = q.o.y + math.sin(ct * 1.15) * 0.05 * G.souffle
	q.t = q.t + math.sin(ct * 0.8) * 0.5 * G.souffle

	q.l = q.l + math.sin(ct * 0.85) * 3.2 * eL * G.balancier * calme
	q.t = q.t + math.sin(ct * 0.63 + 1.3) * 2.2 * eL * G.balancier * calme
	q.l = q.l + math.Clamp(A.retardY * 0.55, -7, 7) * G.retard
	q.t = q.t + math.Clamp(A.retardP * 0.45, -6, 6) * G.retard
	q.o.x = q.o.x - math.Clamp(A.retardY * 0.035, -0.5, 0.5) * G.retard
	q.o.y = q.o.y + math.Clamp(A.retardP * 0.03, -0.4, 0.4) * G.retard
	if eS < 1 then q = melanger(G.poses.poche, q, eS) end
	return q, eL, eM
end

local function suivreRegard()
	local img = FrameNumber()
	if A.image == img then return end
	A.image = img
	local ang = EyeAngles()
	local dt = FrameTime()
	if A.angPrec then
		local dy = math.AngleDifference(ang.y, A.angPrec.y)
		local dp = math.AngleDifference(ang.p, A.angPrec.p)
		local amort = math.exp(-dt * 9)
		A.retardY = A.retardY * amort + dy
		A.retardP = A.retardP * amort + dp
	end
	A.angPrec = ang
end


local osManip, cleDoigts
local nomsDoigts = {}
for d = 1, 4 do
	nomsDoigts[d] = { "ValveBiped.Bip01_R_Finger" .. d, "ValveBiped.Bip01_R_Finger" .. d .. "1", "ValveBiped.Bip01_R_Finger" .. d .. "2" }
end
local nomsPouce = { "ValveBiped.Bip01_R_Finger0", "ValveBiped.Bip01_R_Finger01", "ValveBiped.Bip01_R_Finger02" }

local function angleDoigt(v)
	if type(v) == "number" then return Angle(0, v, 0) end
	return v
end

local poserDoigts




local function squeletteBugbait(vm)
	return vm:LookupBone("ValveBiped.cube") ~= nil and vm:LookupBone("ValveBiped.Bip01_R_Hand") ~= nil
		and vm:LookupBone("ValveBiped.Bip01_R_Finger11") ~= nil
end



local UN = Vector(1, 1, 1)
local function reparerSquelette(vm)
	local repare = false
	for i = 0, vm:GetBoneCount() - 1 do
		if string.find(vm:GetBoneName(i), "^ValveBiped%.Bip01") and vm:GetManipulateBoneScale(i) ~= UN then
			vm:ManipulateBoneScale(i, UN)
			repare = true
		end
	end
	return repare
end

function poserDoigts(vm, ouvre)
	ouvre = ouvre or 0
	if vm:GetModel() ~= VM_MODELE or not squeletteBugbait(vm) then return end



	local bm = vm:LookupBone("ValveBiped.Bip01_R_Hand")
	if bm and vm:GetManipulateBoneScale(bm).x < 0.5 then
		reparerSquelette(vm)
		osManip = nil
	end
	local bc = vm:LookupBone("ValveBiped.cube")
	if osManip and bc and vm:GetManipulateBoneScale(bc).x > 0 then osManip = nil end
	if not osManip then
		osManip = {}
		cleDoigts = nil
		reparerSquelette(vm)
		for i = 0, vm:GetBoneCount() - 1 do
			local n = vm:GetBoneName(i)
			if n ~= "__INVALIDBONE__" and not string.find(n, "^ValveBiped%.Bip01") then
				vm:ManipulateBoneScale(i, Vector(0, 0, 0))
				osManip[i] = true
			end
		end
	end
	local cle = G.version * 1000 + math.floor(ouvre * 60 + 0.5)


	local b1 = vm:LookupBone(nomsDoigts[2][2])
	if b1 and cleDoigts and vm:GetManipulateBoneAngles(b1) == angle_zero then
		osManip = nil
		return poserDoigts(vm, ouvre)
	end
	if cleDoigts == cle then return end
	cleDoigts = cle
	for d = 1, 4 do
		for j = 1, 3 do
			local b = vm:LookupBone(nomsDoigts[d][j])
			if b then
				local a = angleDoigt(G.doigts[d][j])
				if j == 1 and d <= 2 then a = a + Angle(0, G.ouverture[2] * ouvre, 0) end
				vm:ManipulateBoneAngles(b, a)
				osManip[b] = true
			end
		end
	end
	for j = 1, 3 do
		local b = vm:LookupBone(nomsPouce[j])
		if b then
			local a = angleDoigt(G.pouce[j])
			if j == 1 then a = a + Angle(G.ouverture[1] * ouvre, 0, 0) end
			vm:ManipulateBoneAngles(b, a)
			osManip[b] = true
		end
	end
end

local function relacher()
	A.Bh, A.BhInv = nil, nil
	local vm = LocalPlayer():GetViewModel()
	if IsValid(vm) and osManip then
		for b in pairs(osManip) do
			vm:ManipulateBoneAngles(b, Angle(0, 0, 0))
			vm:ManipulateBoneScale(b, Vector(1, 1, 1))
		end
	end
	osManip, cleDoigts = nil, nil
end

local DIRS = { Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1) }
local function dessinerMains()
	local ply = LocalPlayer()
	local h = ply:GetHands()
	if not IsValid(h) or not IsValid(h:GetParent()) then return end
	local o = ply:EyePos()
	render.SuppressEngineLighting(true)
	for i = 0, 5 do
		local l = render.ComputeLighting(o, DIRS[i + 1])
		render.SetModelLighting(i, math.max(l.x, 0.05), math.max(l.y, 0.05), math.max(l.z, 0.05))
	end
	h:DrawModel()
	render.SuppressEngineLighting(false)
end


local SONS = {
	sortie = { "npc/combine_soldier/zipline_clothing1.wav", 45, 135, 0.25 },
	lire = { "physics/metal/weapon_impact_soft1.wav", 40, 165, 0.10 },
	retourner = { "physics/metal/weapon_impact_soft2.wav", 40, 175, 0.12 },
	montrer = { "npc/combine_soldier/zipline_clothing2.wav", 45, 140, 0.2 },
}
for nom, son in pairs(SONS) do
	if not file.Exists("sound/" .. son[1], "GAME") then SONS[nom] = nil end
end
local function jouer(nom)
	local son = SONS[nom]
	if son then LocalPlayer():EmitSound(son[1], son[2], son[3], son[4], CHAN_STATIC) end
end


local suivi = false
local function rangee()
	suivi = false
	relacher()



	local w = LocalPlayer():GetActiveWeapon()
	if IsValid(w) and w:GetClass() == "kvn_telephone" and KvnTel and KvnTel.Tenir and KvnTel.Tenir.Relacher then
		KvnTel.Tenir.Relacher()
	end
	A.montrerDebut = nil
	A.lecture.de, A.lecture.vers, A.lecture.duree = 0, 0, 0
	A.face.de, A.face.vers, A.face.duree = 0, 0, 0
	A.angPrec = nil
	A.retardY, A.retardP = 0, 0
end

local function suivre()
	if suivi then return end
	suivi = true
	hook.Add("Think", "KvnCK_Suivi", function()
		local p = LocalPlayer()
		local w = IsValid(p) and p:GetActiveWeapon()
		if IsValid(w) and w:GetClass() == ARME and p:Alive() then return end
		hook.Remove("Think", "KvnCK_Suivi")
		rangee()
	end)
end



function CK.Sortie(arme)
	if suivi then return end
	suivre()
	relacher()
	A.sortie = { de = 0, vers = 1, debut = RealTime(), duree = G.durees.sortie, courbe = easeOut }
	A.aideDebut = RealTime()
	jouer("sortie")
end

function CK.Lire()
	if A.montrerDebut then return end

	if LocalPlayer():ShouldDrawLocalPlayer() then
		if CK.VueMoi then CK.VueMoi() end
		A.aideDebut = RealTime()
		jouer("lire")
		return
	end
	if A.lecture.vers < 0.5 then
		lancer(A.lecture, 1, G.durees.lever, easeOut)
	else
		lancer(A.lecture, 0, G.durees.baisser, easeInOut)
		if A.face.vers > 0.5 then lancer(A.face, 0, G.durees.baisser, easeInOut) end
	end
	A.aideDebut = RealTime()
	jouer("lire")
end

function CK.Retourner()
	if CK.RetournerMoi and CK.RetournerMoi() then
		A.aideDebut = RealTime()
		jouer("retourner")
		return
	end
	if A.montrerDebut or A.lecture.vers < 0.5 then return end
	lancer(A.face, A.face.vers > 0.5 and 0 or 1, G.durees.retourner, easeInOut)
	A.aideDebut = RealTime()
	jouer("retourner")
end

function CK.MontrerAnim()
	if A.montrerDebut then return end
	A.montrerDebut = RealTime()
	if A.face.vers > 0.5 then lancer(A.face, 0, G.durees.montrer, easeInOut) end
	jouer("montrer")
end

local function mesurerMain(vm)
	if not IsValid(vm) or vm:GetModel() ~= VM_MODELE or not squeletteBugbait(vm) then return false end
	local b = vm:LookupBone("ValveBiped.Bip01_R_Hand")
	if not b then return false end
	vm:SetupBones()
	local h = vm:GetBoneMatrix(b)
	vm:InvalidateBoneCache()
	if not h then return false end
	local v = Matrix()
	v:SetTranslation(vm:GetPos())
	v:SetAngles(vm:GetAngles())
	local Bh = v:GetInverseTR() * h
	local inv = Bh:GetInverse()
	if not inv then return false end
	A.Bh, A.BhInv = Bh, inv
	return true
end

function CK.PositionVue(arme, pos, ang)
	if not suivi then CK.Sortie(arme) end
	suivreRegard()
	local p, eL, eM = poseCourante()
	arme.ViewModelFOV = Lerp(eL, G.fov.repos, G.fov.lecture)
	local cible = repereYeux(pos, ang) * matricePose(p)
	local f = valeur(A.face)
	f = f + (1 - f) * eM
	A.eL, A.eM, A.f = eL, eM, f
	if not A.BhInv and not mesurerMain(LocalPlayer():GetViewModel()) then return pos, ang end
	local P = matricePrise(G.prise)
	A.P = P
	local vm = cible * P:GetInverse() * A.BhInv
	return vm:GetTranslation(), vm:GetAngles()
end

local function voile()
	local a = (A.eL or 0) * G.assombrir
	if a < 1 then return end
	cam.Start2D()
		surface.SetDrawColor(6, 24, 30, a)
		surface.DrawRect(0, 0, ScrW(), ScrH())
	cam.End2D()
end

function CK.AvantVue(arme, vm)

	if vm:GetModel() ~= VM_MODELE or not squeletteBugbait(vm) then return true end
	poserDoigts(vm, math.sin(math.pi * math.Clamp(A.f or 0, 0, 1)))
	voile()
end

local function contacts(vm)
	local t = {}
	for _, c in ipairs(G.contacts) do
		local b = vm:LookupBone(c.os)
		local m = b and vm:GetBoneMatrix(b)
		if m then
			local dir = m:GetForward()
			t[#t + 1] = { pos = m:GetTranslation() + dir * c.bout, dir = dir, r = c.r, etire = c.etire, force = c.force, dx = c.dx, dy = c.dy, portee = 0.3 }
		end
	end
	return t
end

function CK.ApresVue(arme, vm)
	local b = vm:LookupBone("ValveBiped.Bip01_R_Hand")
	local h = b and vm:GetBoneMatrix(b)
	if not h then return end
	local v = Matrix()
	v:SetTranslation(vm:GetPos())
	v:SetAngles(vm:GetAngles())
	local Bh = v:GetInverseTR() * h
	local inv = Bh:GetInverse()
	if inv then A.Bh, A.BhInv = Bh, inv end
	local m = h * (A.P or matricePrise(G.prise))

	local f = A.f or 0
	if f > 0.001 then
		local r = Matrix()
		local arc = math.sin(math.pi * f)
		r:Translate(Vector(-arc * 0.25, 0, arc * 0.35))
		r:Rotate(Angle(180 * f, 0, 0))
		m = m * r
	end
	A.matrice = m
	local d = CK.Donnees(LocalPlayer(), arme)
	if d then
		CK.Dessiner(m, {
			d = d, rt = CK.Texture(d),
			posLumiere = LocalPlayer():EyePos(),
			contacts = contacts(vm),
			main = h:GetTranslation(),
			plancher = R.plancher + 0.16 * (A.eL or 0),


			sansProfondeur = true,
		})
	end
	dessinerMains()
end




local kA = math.min(ScrW() / 1920, ScrH() / 1080)
local function px(v) return math.Round(v * kA) end
surface.CreateFont("KvnCK.Touche", { font = "Kaven Titre", size = math.max(11, math.Round(13 * kA * 1.145)), weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnCK.Libelle", { font = "Kaven Texte Fort", size = math.max(13, math.Round(18 * kA * 1.251)), weight = 400, antialias = true, extended = true })

local AIDES = {
	repos = { { "CLIC DROIT", "Lire" }, { "CLIC GAUCHE", "Montrer" } },
	lecture = { { "R", "Retourner" }, { "CLIC DROIT", "Baisser" }, { "CLIC GAUCHE", "Montrer" } },
	verso = { { "R", "Recto" }, { "CLIC DROIT", "Baisser" } },
}
local largeurs = {}
local function largeur(police, t)
	local cle = police .. t
	local w = largeurs[cle]
	if not w then
		surface.SetFont(police)
		w = surface.GetTextSize(t)
		largeurs[cle] = w
	end
	return w
end

local function touche(t, x, y, a)
	local w, h, c = largeur("KvnCK.Touche", t) + px(24), px(30), math.max(1, px(3))
	draw.RoundedBox(px(8), x, y + px(3), w, h, Color(6, 24, 30, a))
	draw.RoundedBox(px(8), x, y, w, h, Color(6, 24, 30, a))
	draw.RoundedBox(math.max(px(8) - c, 0), x + c, y + c, w - c * 2, h - c * 2, Color(244, 247, 243, a))
	draw.SimpleText(t, "KvnCK.Touche", x + w / 2, y + h / 2, Color(15, 42, 51, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	return w
end

function CK.AideHUD(arme)
	local debut = A.aideDebut
	if not debut or A.montrerDebut then return end
	local e = RealTime() - debut
	local a = math.Clamp(e / 0.15, 0, 1) * math.Clamp(1 - (e - 4) / 0.3, 0, 1)
	if a <= 0 then return end
	local liste = AIDES.repos
	local moi = CK.EtatMoi and CK.EtatMoi()
	if moi then
		liste = moi > 0.5 and AIDES.verso or AIDES.lecture
	elseif (A.lecture.vers or 0) > 0.5 then
		liste = (A.face.vers or 0) > 0.5 and AIDES.verso or AIDES.lecture
	end
	local gap = px(12)
	local total = 0
	for i, g in ipairs(liste) do
		total = total + largeur("KvnCK.Touche", g[1]) + px(24) + gap + largeur("KvnCK.Libelle", g[2])
		if i < #liste then total = total + gap * 2 + px(4) end
	end
	local wP, hP = total + px(18) * 2, px(46)
	local x, y = math.Round(ScrW() / 2 - wP / 2), ScrH() - px(102)
	draw.RoundedBox(px(24), x, y, wP, hP, Color(6, 24, 30, 140 * a))
	local A255 = 255 * a
	local cx = x + px(18)
	for i, g in ipairs(liste) do
		cx = cx + touche(g[1], cx, y + px(8), A255) + gap
		draw.SimpleText(g[2], "KvnCK.Libelle", cx, y + hP / 2, Color(244, 247, 243, A255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		cx = cx + largeur("KvnCK.Libelle", g[2])
		if i < #liste then
			draw.RoundedBox(px(2), cx + gap, y + hP / 2 - px(2), px(4), px(4), Color(244, 247, 243, 77 * a))
			cx = cx + gap * 2 + px(4)
		end
	end
end


local porteurs, nPorteurs = {}, 0


local POUCE = { "ValveBiped.Bip01_R_Finger02", "ValveBiped.Bip01_R_Finger01", "ValveBiped.Bip01_R_Finger0" }
local INDEX = { "ValveBiped.Bip01_R_Finger12", "ValveBiped.Bip01_R_Finger11", "ValveBiped.Bip01_R_Finger1" }
local function posOs(ply, noms)
	for _, n in ipairs(noms) do
		local b = ply:LookupBone(n)
		local m = b and ply:GetBoneMatrix(b)
		if m then return m:GetTranslation() end
	end
end

local mTiers = Matrix()

function CK.MatriceTiers(ply, h)
	local T = G.tiers
	local s = T.echelle
	local hp = h:GetTranslation()
	local pouce, index = posOs(ply, POUCE), posOs(ply, INDEX)
	local P
	if pouce and index and pouce:DistToSqr(hp) < 144 and index:DistToSqr(hp) < 144 then
		P = (pouce + index) * 0.5
	else
		P = hp + h:GetForward() * 3
	end

	local a = Angle(0, ply:GetRenderAngles().y, 0)
	local F, Rt, U = a:Forward(), a:Right(), Vector(0, 0, 1)
	local cl, sl = math.cos(math.rad(T.lacet)), math.sin(math.rad(T.lacet))
	local ct, st = math.cos(math.rad(T.tangage)), math.sin(math.rad(T.tangage))
	local Z = (F * cl + Rt * sl) * ct + U * st
	local X = U:Cross(Z) X:Normalize()
	local Y = Z:Cross(X)
	local cr, sr = math.cos(math.rad(T.roulis)), math.sin(math.rad(T.roulis))
	X, Y = X * cr + Y * sr, Y * cr - X * sr


	local px, py = T.pince.x * L * s, T.pince.y * H * s
	local C = P - X * px - Y * py - Z * (T.enfonce * s)
	mTiers:SetUnpacked(X.x, Y.x, Z.x, C.x, X.y, Y.y, Z.y, C.y, X.z, Y.z, Z.z, C.z, 0, 0, 0, 1)
	mTiers:Scale(Vector(s, s, s))
	return mTiers
end

local function dessinerTiers(ply)
	if not porteurs[ply] then return end
	local w = ply:GetActiveWeapon()
	if not IsValid(w) or w:GetClass() ~= ARME or not ply:Alive() then return end
	if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
	local b = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	local h = b and ply:GetBoneMatrix(b)
	if not h then return end
	local d2 = EyePos():DistToSqr(h:GetTranslation())
	if d2 > 1200 * 1200 then return end
	local d = CK.Donnees(ply, w)
	if not d then return end
	local pres = d2 < 250 * 250
	CK.Dessiner(CK.MatriceTiers(ply, h), {
		d = d, rt = pres and CK.Texture(d) or nil,
		posLumiere = h:GetTranslation(),
		surcouches = pres,
	})
end

local function nettoyer()
	local t = RealTime()
	nPorteurs = 0
	for p, vu in pairs(porteurs) do
		if not IsValid(p) or t - vu > 0.6 then porteurs[p] = nil else nPorteurs = nPorteurs + 1 end
	end
	if nPorteurs == 0 then
		hook.Remove("PostPlayerDraw", "KvnCK_EnMain")
		timer.Remove("kvn_ck_porteurs")
	end
end


function CK.Porteur(ply)
	if not IsValid(ply) then return end
	local neuf = not porteurs[ply]
	porteurs[ply] = RealTime()
	if neuf and nPorteurs == 0 then
		hook.Add("PostPlayerDraw", "KvnCK_EnMain", dessinerTiers)
		timer.Create("kvn_ck_porteurs", 1, 0, nettoyer)
	end
	if neuf then nPorteurs = nPorteurs + 1 end
end





local vue
local kV = math.min(ScrW() / 1920, ScrH() / 1080)
local function pxv(v) return math.Round(v * kV) end
surface.CreateFont("KvnCK.VueEtiq", { font = "Kaven Texte Gras", size = math.max(11, math.Round(13 * kV * 1.251)), weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnCK.VueNom", { font = "Kaven Texte Gras", size = math.max(16, math.Round(22 * kV * 1.251)), weight = 400, antialias = true, extended = true })

local ENTREE, SORTIE, FOV_VUE = 0.55, 0.35, 40
local ENCRE0, ENCRE2, CREME = Color(6, 24, 30), Color(15, 42, 51), Color(244, 247, 243)
local TEINTES = { carte_gold = Color(245, 195, 74), carte_platine = Color(227, 238, 244), carte_black = Color(255, 154, 213) }

local function easeOutBack(x, s)
	s = s or 1.2
	return 1 + (s + 1) * (x - 1) ^ 3 + s * (x - 1) ^ 2
end
local function easeIn(x) return x * x * x end
local function largeurVue() return math.floor(math.Clamp(580 * kV, 400, 1000)) end

local function espaceHUD(t, police, x, y, esp, col)
	surface.SetFont(police)
	local cx = x
	for _, ch in ipairs(caracteres(t)) do
		local w = surface.GetTextSize(ch)
		if col then draw.SimpleText(ch, police, cx, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
		cx = cx + w + esp
	end
	return cx - x - esp
end

local function dessinerVue()
	if not vue then hook.Remove("HUDPaint", "KvnCK_Vue") return end
	local t = RealTime()
	local e = t - vue.debut
	local de = vue.de
	if not vue.fin then
		if vue.moi then

			local w = LocalPlayer():GetActiveWeapon()
			if not LocalPlayer():Alive() or not IsValid(w) or w:GetClass() ~= ARME or not LocalPlayer():ShouldDrawLocalPlayer() then vue.fin = t end
		else
			local loin = not IsValid(de) or not de:Alive() or de:GetPos():DistToSqr(LocalPlayer():GetPos()) > CK.DistanceVue ^ 2
			if e > CK.DureeVue or loin or not LocalPlayer():Alive() then vue.fin = t end
		end
	end
	local sortie = vue.fin and math.Clamp((t - vue.fin) / SORTIE, 0, 1) or 0
	if sortie >= 1 then vue = nil hook.Remove("HUDPaint", "KvnCK_Vue") return end
	local entree = math.Clamp(e / ENTREE, 0, 1)
	local k = easeOutBack(entree)
	local ks = easeIn(sortie)
	local a = math.Clamp(entree * 1.6, 0, 1) * (1 - ks)
	if a <= 0 then return end

	local W, Hh = ScrW(), ScrH()
	local w = largeurVue()
	local hc = w * H / L
	local dyPx = (1 - k) * Hh * 0.55 + ks * Hh * 0.6
	local cy = Hh * 0.704


	surface.SetDrawColor(6, 24, 30, 60 * a)
	surface.SetMaterial(vue.voile)
	surface.DrawTexturedRect(0, pxv(560), W, Hh - pxv(560))

	local oeil, ang = EyePos(), EyeAngles()
	local tanf = math.tan(math.rad(FOV_VUE / 2))
	local D = L * W / (2 * w * tanf)
	local parPx = 2 * D * tanf / W
	local dy = (Hh / 2 - cy - dyPx) * parPx
	local F, Rt, U = ang:Forward(), ang:Right(), ang:Up()
	local c = oeil + F * D + U * dy
	local m = Matrix()
	m:SetUnpacked(Rt.x, U.x, -F.x, c.x, Rt.y, U.y, -F.y, c.y, Rt.z, U.z, -F.z, c.z, 0, 0, 0, 1)


	local lacet = Lerp(k, 38, -6) + math.sin(t * 1.1) * 6 * entree + ks * 18
	local tangage = Lerp(k, -24, 4) + math.sin(t * 0.8 + 1.1) * 4 * entree - ks * 20
	local roulis = Lerp(k, -12, -1.5) + math.sin(t * 0.6) * 0.8 - ks * 8
	m:Rotate(Angle(lacet, 0, 0))
	m:Rotate(Angle(0, 0, -tangage))
	m:Rotate(Angle(0, roulis, 0))

	if vue.face then
		local f = valeur(vue.face)
		if f > 0.001 then m:Rotate(Angle(180 * f, 0, 0)) end
	end

	cam.Start3D(oeil, ang, FOV_VUE, 0, 0, W, Hh, 1, 400)
		render.ClearDepth(false)
		CK.Dessiner(m, { d = vue.d, rt = CK.Texture(vue.d), posLumiere = oeil, oeil = oeil, plancher = 0.62, sansProfondeur = true })
	cam.End3D()


	local etiq = vue.moi and "TA CARTE" or "MONTRÉE PAR"
	local esp = 2.5 * kV
	local w1 = espaceHUD(etiq, "KvnCK.VueEtiq", 0, 0, esp)
	surface.SetFont("KvnCK.VueNom")
	local w2 = surface.GetTextSize(vue.nom)
	local pad, gap, bh = pxv(22), pxv(12), pxv(48)
	local c3 = math.max(1, pxv(3))
	local bw = pad * 2 + w1 + gap + w2
	local bx = math.Round(W / 2 - bw / 2)
	local by = math.Round(cy - hc / 2 - pxv(25) + dyPx)
	draw.RoundedBox(pxv(24), bx, by + pxv(5), bw, bh, Color(6, 24, 30, 140 * a))
	draw.RoundedBox(pxv(24), bx, by, bw, bh, Color(ENCRE0.r, ENCRE0.g, ENCRE0.b, 255 * a))
	draw.RoundedBox(pxv(24) - c3, bx + c3, by + c3, bw - c3 * 2, bh - c3 * 2, Color(ENCRE2.r, ENCRE2.g, ENCRE2.b, 255 * a))
	local ce = TEINTES[vue.d.carte] or CREME
	espaceHUD(etiq, "KvnCK.VueEtiq", bx + pad, by + bh / 2 + pxv(1), esp, Color(ce.r, ce.g, ce.b, 255 * a))
	draw.SimpleText(vue.nom, "KvnCK.VueNom", bx + pad + w1 + gap, by + bh / 2, Color(CREME.r, CREME.g, CREME.b, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end



function CK.VueMoi()
	if vue and vue.moi and not vue.fin then vue.fin = RealTime() return end
	local d = CK.Donnees(LocalPlayer())
	if not d then return end
	CK.Texture(d)
	vue = { d = d, de = LocalPlayer(), nom = (CK.Dessins[d.carte] or {}).nom or "Carte KAVEN", debut = RealTime(), moi = true,
		face = { de = 0, vers = 0, debut = 0, duree = 0 }, voile = Material("gui/gradient_up") }
	hook.Add("HUDPaint", "KvnCK_Vue", dessinerVue)
end

function CK.RetournerMoi()
	if not (vue and vue.moi and not vue.fin) then return false end
	lancer(vue.face, vue.face.vers > 0.5 and 0 or 1, G.durees.retourner, easeInOut)
	return true
end


function CK.EtatMoi()
	if vue and vue.moi and not vue.fin then return vue.face.vers end
	return nil
end

local SON_VUE = "physics/metal/weapon_impact_soft3.wav"
if not file.Exists("sound/" .. SON_VUE, "GAME") then SON_VUE = nil end

local function tronquer(s, max)
	local t = caracteres(s)
	while #t > max do table.remove(t) end
	return table.concat(t)
end

net.Receive(CK.Net, function()
	local op = net.ReadUInt(4)
	if op ~= 1 then return end
	local de = net.ReadEntity()
	local carte = net.ReadString()
	local nom = tronquer(net.ReadString(), 40)
	local membre = net.ReadString()
	if not STYLES[carte] or not IsValid(de) then return end
	if not string.match(membre, "^%d%d/%d%d$") then membre = os.date("%m/%y") end
	local d = { carte = carte, nom = nom, membre = membre }
	CK.Texture(d)
	local g = Material("gui/gradient_up")
	vue = { d = d, de = de, nom = nom, debut = RealTime(), voile = g }
	hook.Add("HUDPaint", "KvnCK_Vue", dessinerVue)
	if SON_VUE then surface.PlaySound(SON_VUE) end
end)




maillages, mat, poses = nil, nil, {}
timer.Simple(0, function() maillages = maillages or construire() end)

