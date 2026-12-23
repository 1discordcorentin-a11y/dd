-- oink.industries
-- lua source: addons/kvn_hacker/lua/kvn_hacker/cl_theme.lua















KvnHacker = KvnHacker or {}
local K = KvnHacker
local T = K.Theme or {}
K.Theme = T

local n = 1
while file.Exists("kvn_hacker/cl_images_" .. n .. ".lua", "LUA") do
	include("kvn_hacker/cl_images_" .. n .. ".lua")
	n = n + 1
end



local function decS(x)
	x = x / 255
	return x <= 0.04045 and x / 12.92 or ((x + 0.055) / 1.055) ^ 2.4
end
local LUT, LIN = {}, {}
for i = 0, 255 do
	LUT[i] = math.Clamp(math.Round(255 * decS(i) ^ (1 / 2.2)), 0, 255)
	LIN[i] = decS(i)
end
T.LUT = LUT


T.Fond = Color(7, 19, 24)
T.FondHaut = Color(12, 34, 42)
T.Fenetre = Color(10, 27, 33)
T.Blanc = Color(244, 248, 246)
T.Noir = Color(0, 0, 0)
T.Vert = Color(70, 224, 138)
T.Rouge = Color(255, 70, 70)
T.Orange = Color(255, 172, 66)
T.Sarcelle = Color(34, 201, 190)
T.Feux = { Color(255, 95, 87), Color(254, 188, 46), Color(40, 200, 64) }

T.A1, T.A2, T.A3 = 255, 172, 110

local alphas = setmetatable({}, { __mode = "k" })

function T.AlphaLin(a, c, f)
	if a >= 0.999 then return 1 end
	if a <= 0 then return 0 end
	f = f or T.Fond
	local parC = alphas[c]
	if not parC then parC = {} alphas[c] = parC end
	local parF = parC[f]
	if not parF then parF = {} parC[f] = parF end
	local cle = math.floor(a * 1000 + 0.5)
	local v = parF[cle]
	if v then return v end
	local num, den = 0, 0
	for _, k in ipairs({ { c.r, f.r, 0.2126 }, { c.g, f.g, 0.7152 }, { c.b, f.b, 0.0722 } }) do
		local lc, lf = LIN[k[1]], LIN[k[2]]
		local lr = decS(a * k[1] + (1 - a) * k[2])
		if math.abs(lc - lf) > 1e-5 then
			num = num + k[3] * (lr - lf)
			den = den + k[3] * (lc - lf)
		end
	end
	v = den ~= 0 and math.Clamp(num / den, 0, 1) or a
	parF[cle] = v
	return v
end


T.A = 1
T.FondCourant = T.Fond


function T.Couleur(c, a)
	local al = T.AlphaLin(math.Clamp((a or 255) / 255, 0, 1), c, T.FondCourant) * T.A
	surface.SetDrawColor(LUT[c.r], LUT[c.g], LUT[c.b], math.Clamp(al * 255, 0, 255))
end
local couleurTexte = Color(0, 0, 0)
function T.CouleurTexte(c, a)
	local al = T.AlphaLin(math.Clamp((a or 255) / 255, 0, 1), c, T.FondCourant) * T.A
	couleurTexte.r, couleurTexte.g, couleurTexte.b, couleurTexte.a = LUT[c.r], LUT[c.g], LUT[c.b], math.Clamp(al * 255, 0, 255)
	return couleurTexte
end



local MAT = {}
T.Mat = MAT
local VERSION = "v2"

local function poserImages()
	local I, noms = K.Images, K.ImagesNoms
	if not (I and noms) then return end
	file.CreateDir("kvn_hacker")
	for _, nom in ipairs(noms) do
		local octets = I[nom] and util.Base64Decode(table.concat(I[nom]))
		if octets then
			local chemin = "kvn_hacker/" .. VERSION .. "_" .. nom .. ".png"
			if file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end


			MAT[nom] = Material("data/" .. chemin, "smooth")
		end
	end
	K.Images = nil
end
poserImages()


local function uvRect(x, y, w, h, u0, v0, u1, v1, tw, th)
	local du, dv = 0.5 / tw, 0.5 / th
	surface.DrawTexturedRectUV(x, y, w, h, (u0 - du) / (1 - 2 * du), (v0 - dv) / (1 - 2 * dv),
		(u1 - du) / (1 - 2 * du), (v1 - dv) / (1 - 2 * dv))
end




local TEXTES, LETTRES = {}, {}
do
	for nom, m in pairs(K.ImagesMeta or {}) do
		local famille = string.match(nom, "^mono_(%a)%d+$")
		if famille then
			local index, i = {}, 0
			for c in string.gmatch(m.glyphes, "[%z\1-\127\194-\244][\128-\191]*") do
				index[c] = i
				i = i + 1
			end
			local a = { nom = string.sub(nom, 6), m = m, index = index }
			if famille == "l" then LETTRES[#LETTRES + 1] = a else TEXTES[#TEXTES + 1] = a end
		end
	end
	table.sort(TEXTES, function(a, b) return a.m.taille < b.m.taille end)
	table.sort(LETTRES, function(a, b) return a.m.taille < b.m.taille end)
end


local function plusProche(liste, taille)
	for _, a in ipairs(liste) do
		if a.m.taille >= taille * 0.95 then return a end
	end
	return liste[#liste]
end

local function choisirAtlas(taille)
	if taille > 32 and #LETTRES > 0 then return plusProche(LETTRES, taille), true end
	return plusProche(TEXTES, taille), false
end


function T.MonoLargeur(texte, taille)
	taille = math.max(taille, 10)
	local a = choisirAtlas(taille)
	if not a then return 0 end
	return (utf8.len(texte) or #texte) * a.m.avance * taille / a.m.taille
end


function T.MonoHauteur(taille)
	local a = choisirAtlas(taille)
	return a and (a.m.asc + a.m.desc) * taille / a.m.taille or taille
end


function T.Mono(texte, x, y, taille, c, a, ax)
	taille = math.max(taille, 10)
	local A, grand = choisirAtlas(taille)
	if not A or texte == "" then return end
	local m, mat = A.m, MAT["mono_" .. A.nom]
	if not mat then return end
	local k = taille / m.taille
	local av = m.avance * k
	if ax == 1 then x = x - (utf8.len(texte) or #texte) * av / 2 elseif ax == 2 then x = x - (utf8.len(texte) or #texte) * av end
	surface.SetMaterial(mat)
	T.Couleur(c or T.Blanc, a)
	local cw, ch, pad = m.cw * k, m.ch * k, m.pad * k
	local i = 0
	for car in string.gmatch(texte, "[%z\1-\127\194-\244][\128-\191]*") do
		local g = A.index[car]
		if not g and grand then

			local B = TEXTES[#TEXTES]
			g = B and B.index[car]
			if g then
				local mb = B.m
				local kb = taille / mb.taille
				surface.SetMaterial(MAT["mono_" .. B.nom])
				T.Couleur(c or T.Blanc, a)
				local col, lig = g % mb.cols, math.floor(g / mb.cols)
				uvRect(x + i * av - mb.pad * kb, y - mb.pad * kb, mb.cw * kb, mb.ch * kb, col * mb.cw / mb.w, lig * mb.ch / mb.h,
					(col + 1) * mb.cw / mb.w, (lig + 1) * mb.ch / mb.h, mb.w, mb.h)
				surface.SetMaterial(mat)
				T.Couleur(c or T.Blanc, a)
			end
		elseif g and car ~= " " then
			local col, lig = g % m.cols, math.floor(g / m.cols)
			uvRect(x + i * av - pad, y - pad, cw, ch, col * m.cw / m.w, lig * m.ch / m.h, (col + 1) * m.cw / m.w,
				(lig + 1) * m.ch / m.h, m.w, m.h)
		end
		i = i + 1
	end
end





local POLICES = { texte = "Kaven Texte", moyen = "Kaven Texte Moyen", fort = "Kaven Texte Fort", titre = "Kaven Titre" }
local faites = {}

function T.Police(famille, taille)
	taille = math.max(10, math.Round(taille))
	local nom = "KvnHack_" .. famille .. "_" .. taille
	if not faites[nom] then
		surface.CreateFont(nom, { font = POLICES[famille] or POLICES.texte, size = taille, weight = 400, antialias = true, extended = true })
		faites[nom] = true
	end
	return nom
end


function T.Texte(texte, famille, taille, x, y, c, a, ax)
	local p = T.Police(famille, taille)
	surface.SetFont(p)
	local w = surface.GetTextSize(texte)
	if ax == 1 then x = x - w / 2 elseif ax == 2 then x = x - w end
	surface.SetTextColor(T.CouleurTexte(c or T.Blanc, a))
	surface.SetTextPos(math.Round(x), math.Round(y))
	surface.DrawText(texte)
	return w
end

function T.Largeur(texte, famille, taille)
	surface.SetFont(T.Police(famille, taille))
	return (surface.GetTextSize(texte))
end



local R_TEX = 32




local XS, YS, US = { 0, 0, 0, 0 }, { 0, 0, 0, 0 }, { 0, 0, 0, 1 }

function T.Boite(nom, x, y, w, h, r, c, a)
	local mat = MAT[nom]
	if not mat or w <= 0 or h <= 0 then return end
	r = math.min(r, w / 2, h / 2)
	surface.SetMaterial(mat)
	T.Couleur(c or T.Blanc, a)
	local tw = 2 * R_TEX + 2
	local u1, u2 = R_TEX / tw, (R_TEX + 2) / tw
	local xs, ys, us = XS, YS, US
	xs[1], xs[2], xs[3], xs[4] = x, x + r, x + w - r, x + w
	ys[1], ys[2], ys[3], ys[4] = y, y + r, y + h - r, y + h
	us[2], us[3] = u1, u2
	for i = 1, 3 do
		for j = 1, 3 do
			local w_, h_ = xs[i + 1] - xs[i], ys[j + 1] - ys[j]
			if w_ > 0 and h_ > 0 then uvRect(xs[i], ys[j], w_, h_, us[i], us[j], us[i + 1], us[j + 1], tw, tw) end
		end
	end
end


function T.Ombre(x, y, w, h, r, a, k)
	local mat = MAT.ombre
	local meta = K.ImagesMeta and K.ImagesMeta.ombre
	if not (mat and meta) then return end
	k = (k or 1) * math.max(r, 4) / R_TEX
	local m = meta.marge * k
	local coin = (R_TEX + meta.marge) * k
	local x0, y0, x3, y3 = x - m, y - m, x + w + m, y + h + m
	local tw = 2 * R_TEX + 2 + 2 * meta.marge
	local u1, u2 = (R_TEX + meta.marge) / tw, (R_TEX + meta.marge + 2) / tw
	local xs, ys, us = XS, YS, US
	xs[1], xs[2], xs[3], xs[4] = x0, x0 + coin, x3 - coin, x3
	ys[1], ys[2], ys[3], ys[4] = y0, y0 + coin, y3 - coin, y3
	us[2], us[3] = u1, u2
	surface.SetMaterial(mat)
	T.Couleur(T.Noir, a)
	for i = 1, 3 do
		for j = 1, 3 do
			local w_, h_ = xs[i + 1] - xs[i], ys[j + 1] - ys[j]
			if w_ > 0 and h_ > 0 then uvRect(xs[i], ys[j], w_, h_, us[i], us[j], us[i + 1], us[j + 1], tw, tw) end
		end
	end
end


function T.Halo(cx, cy, w, h, c, a, additif)
	local mat = MAT.halo
	if not mat or (a or 0) <= 0 then return end
	if additif then render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE, BLENDFUNC_ADD) end
	surface.SetMaterial(mat)
	T.Couleur(c, a)
	surface.DrawTexturedRect(cx - w / 2, cy - h / 2, w, h)
	if additif then render.OverrideBlend(false) end
end


function T.Degrade(x, y, w, h, c, a, inverse)
	local mat = MAT.degrade
	if not mat then return end
	surface.SetMaterial(mat)
	T.Couleur(c, a)
	if inverse then surface.DrawTexturedRectUV(x, y, w, h, 0, 1, 1, 0) else surface.DrawTexturedRectUV(x, y, w, h, 0, 0, 1, 1) end
end

function T.Rect(x, y, w, h, c, a)
	T.Couleur(c, a)
	surface.DrawRect(x, y, math.max(1, w), math.max(1, h))
end


local tri = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }

function T.Triangle(cx, cy, s, sens, c, a)
	draw.NoTexture()
	T.Couleur(c, a)
	local h = s * 0.5
	if sens == "d" then
		tri[1].x, tri[1].y, tri[2].x, tri[2].y, tri[3].x, tri[3].y = cx + h, cy, cx - h, cy + h, cx - h, cy - h
	elseif sens == "g" then
		tri[1].x, tri[1].y, tri[2].x, tri[2].y, tri[3].x, tri[3].y = cx - h, cy, cx + h, cy - h, cx + h, cy + h
	elseif sens == "h" then
		tri[1].x, tri[1].y, tri[2].x, tri[2].y, tri[3].x, tri[3].y = cx, cy - h, cx + h, cy + h, cx - h, cy + h
	else
		tri[1].x, tri[1].y, tri[2].x, tri[2].y, tri[3].x, tri[3].y = cx, cy + h, cx - h, cy - h, cx + h, cy - h
	end
	surface.DrawPoly(tri)
end


function T.Fleche(cx, cy, s, angle, c, a)
	draw.NoTexture()
	T.Couleur(c, a)
	local r = math.rad(angle)
	local fx, fy = math.sin(r), -math.cos(r)
	local lx, ly = -fy, fx

	tri[1].x, tri[1].y = cx + fx * s * 0.6, cy + fy * s * 0.6
	tri[2].x, tri[2].y = cx - fx * s * 0.4 + lx * s * 0.38, cy - fy * s * 0.4 + ly * s * 0.38
	tri[3].x, tri[3].y = cx - fx * s * 0.4 - lx * s * 0.38, cy - fy * s * 0.4 - ly * s * 0.38
	surface.DrawPoly(tri)
end


function T.Rond(cx, cy, r, c, a)
	T.Boite("plein", cx - r, cy - r, 2 * r, 2 * r, r, c, a)
end


function T.Anneau(cx, cy, r, c, a)
	local mat = MAT.anneau
	if not mat or r <= 0 then return end
	surface.SetMaterial(mat)
	T.Couleur(c, a)
	surface.DrawTexturedRect(cx - r, cy - r, 2 * r, 2 * r)
end


function T.Balayage(cx, cy, r, angle, c, a)
	local mat = MAT.balayage
	if not mat or r <= 0 then return end
	surface.SetMaterial(mat)
	T.Couleur(c, a)
	surface.DrawTexturedRectRotated(cx, cy, 2 * r, 2 * r, -angle)
end

