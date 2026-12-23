-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/cl_dessin.lua








































if SERVER then return end

KvnGangs = KvnGangs or {}
KvnGangs.Dessin = KvnGangs.Dessin or {}
local D = KvnGangs.Dessin




D.Mat = D.Mat or {}
D.Tranches = D.Tranches or {}
D.Tailles = D.Tailles or {}
local MAT = D.Mat




function D.ChargerImages()
	if KVN_GANGS_TRANCHES then
		for k, v in pairs(KVN_GANGS_TRANCHES) do D.Tranches[k] = v end
		KVN_GANGS_TRANCHES = nil
	end
	if KVN_GANGS_TAILLES then
		for k, v in pairs(KVN_GANGS_TAILLES) do D.Tailles[k] = v end
		KVN_GANGS_TAILLES = nil
	end
	if not KVN_GANGS_IMAGES then return end
	file.CreateDir("kvn_gangs")
	file.CreateDir("kvn_gangs/img")
	for nom, b64 in pairs(KVN_GANGS_IMAGES) do
		local octets = util.Base64Decode(b64)
		if octets then
			local chemin = "kvn_gangs/img/" .. nom .. "_" .. util.CRC(octets) .. ".png"
			if file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end
			local m = Material("data/" .. chemin, "smooth")
			if m and not m:IsError() then
				MAT[nom] = m
				if nom == "lueur" then MAT.lumiere = m end
			end
		end
	end
	KVN_GANGS_IMAGES = nil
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
D.LUT = LUT

D.FOND = Color(11, 20, 36)

local alphas = setmetatable({}, { __mode = "k" })
local CANAUX = { { "r", 0.2126 }, { "g", 0.7152 }, { "b", 0.0722 } }


function D.AlphaLin(a, c, f)
	if a >= 0.999 then return 1 end
	if a <= 0 then return 0 end
	f = f or D.FOND
	local parC = alphas[c]
	if not parC then parC = setmetatable({}, { __mode = "k" }) alphas[c] = parC end
	local parF = parC[f]
	if not parF then parF = {} parC[f] = parF end
	local cle = math.floor(a * 1000 + 0.5)
	local v = parF[cle]
	if v then return v end
	local num, den = 0, 0
	for i = 1, 3 do
		local k, poids = CANAUX[i][1], CANAUX[i][2]
		local cc, ff = math.Clamp(math.floor(c[k] or 0), 0, 255), math.Clamp(math.floor(f[k] or 0), 0, 255)
		local lc, lf = LIN[cc], LIN[ff]
		if math.abs(lc - lf) > 1e-5 then
			num = num + poids * (decS(a * cc + (1 - a) * ff) - lf)
			den = den + poids * (lc - lf)
		end
	end
	v = den ~= 0 and math.Clamp(num / den, 0, 1) or a
	parF[cle] = v
	return v
end

D.Fondu = 1
local function cl(v) return LUT[math.Clamp(math.floor(v or 0), 0, 255)] end


function D.Couleur(c, a, f)
	local al = D.AlphaLin(math.Clamp((a or c.a or 255) / 255, 0, 1), c, f) * D.Fondu
	surface.SetDrawColor(cl(c.r), cl(c.g), cl(c.b), math.Clamp(al * 255, 0, 255))
end
D.Teinte = D.Couleur

function D.CouleurTexte(c, a, f)
	local al = D.AlphaLin(math.Clamp((a or c.a or 255) / 255, 0, 1), c, f) * D.Fondu
	surface.SetTextColor(cl(c.r), cl(c.g), cl(c.b), math.Clamp(al * 255, 0, 255))
end

D.T1, D.T2, D.T3 = 255, 168, 117
D.BLANC = Color(255, 255, 255)
D.NOIR = Color(0, 0, 0)
D.ROUGE = Color(232, 76, 72)
D.ROUGE_CLAIR = Color(255, 150, 140)
D.VERT = Color(110, 214, 140)
D.CRAIE = Color(244, 247, 243)
D.ENCRE = Color(12, 20, 34)
D.TOUCHE_OMBRE = Color(143, 160, 176)






local function versTsl(c)
	local r, g, b = c.r / 255, c.g / 255, c.b / 255
	local mx, mn = math.max(r, g, b), math.min(r, g, b)
	local l = (mx + mn) / 2
	if mx == mn then return 0, 0, l end
	local d = mx - mn
	local s = l > 0.5 and d / (2 - mx - mn) or d / (mx + mn)
	local h
	if mx == r then h = (g - b) / d + (g < b and 6 or 0)
	elseif mx == g then h = (b - r) / d + 2
	else h = (r - g) / d + 4 end
	return h / 6, s, l
end

local function depuisTsl(h, s, l)
	local function canal(p, q, t)
		if t < 0 then t = t + 1 end
		if t > 1 then t = t - 1 end
		if t < 1 / 6 then return p + (q - p) * 6 * t end
		if t < 1 / 2 then return q end
		if t < 2 / 3 then return p + (q - p) * (2 / 3 - t) * 6 end
		return p
	end
	local r, g, b
	if s == 0 then
		r, g, b = l, l, l
	else
		local q = l < 0.5 and l * (1 + s) or l + s - l * s
		local p = 2 * l - q
		r, g, b = canal(p, q, h + 1 / 3), canal(p, q, h), canal(p, q, h - 1 / 3)
	end
	return Color(math.Round(r * 255), math.Round(g * 255), math.Round(b * 255))
end
D.Tsl, D.DepuisTsl = versTsl, depuisTsl

local function luminance(c)
	local function v(x) x = x / 255 return x <= 0.04045 and x / 12.92 or ((x + 0.055) / 1.055) ^ 2.4 end
	return 0.2126 * v(c.r) + 0.7152 * v(c.g) + 0.0722 * v(c.b)
end

D.Themes = D.Themes or {}


function D.ThemeDe(couleur, cle)
	cle = cle or string.format("%d_%d_%d", couleur.r, couleur.g, couleur.b)
	local t = D.Themes[cle]
	if t then return t end
	local h, s, l = versTsl(couleur)
	local sat = math.min(s, 0.85)
	t = {
		cle = cle,
		fond = depuisTsl(h, math.min(s, 0.34), 0.072),
		fondHaut = depuisTsl(h, math.min(s, 0.30), 0.118),
		accent = Color(couleur.r, couleur.g, couleur.b),
		accent2 = depuisTsl(h, sat, math.max(0.28, l * 0.72)),
		lueur = depuisTsl(h, math.min(s, 0.75), 0.55),
		texte = depuisTsl(h, 0.14, 0.965),
		verre = depuisTsl(h, 0.22, 0.90),
		filet = depuisTsl(h, 0.30, 0.93),
		encre = depuisTsl(h, 0.30, 0.06),
		boutonHaut = depuisTsl(h, sat, math.min(0.80, l + 0.12)),
		boutonBas = depuisTsl(h, sat, math.max(0.32, l - 0.06)),
	}
	t.boutonTexte = luminance(t.boutonBas) > 0.28 and depuisTsl(h, 0.35, 0.08) or Color(250, 250, 252)
	D.Themes[cle] = t
	return t
end


D.THEME_STAFF = D.ThemeDe(Color(34, 201, 190), "staff")
D.THEME_STAFF.fond, D.THEME_STAFF.fondHaut = Color(10, 31, 38), Color(15, 42, 51)


function D.ThemeOrga(id)
	local G = KvnGangs
	local o = G.Orga and G.Orga(id)
	if not o then return D.THEME_STAFF end
	local c = (G.CouleurOrga and G.CouleurOrga(o)) or o.couleur or Color(240, 106, 90)
	return D.ThemeDe(c, "orga_" .. o.id .. "_" .. c.r .. "_" .. c.g .. "_" .. c.b)
end

D.T = D.THEME_STAFF
D.FOND = D.T.fond

function D.PoserTheme(t)
	D.T = t or D.THEME_STAFF
	D.FOND = D.T.fond
	return D.T
end




D.k = math.min(ScrW() / 1920, ScrH() / 1080)
function D.S(v) return v * D.k end
hook.Add("OnScreenSizeChanged", "KvnGangs_Dessin", function()
	D.k = math.min(ScrW() / 1920, ScrH() / 1080)
	if D.ViderLargeurs then D.ViderLargeurs() end
end)




local XS, YS, US = { 0, 0, 0, 0 }, { 0, 0, 0, 0 }, { 0, 0, 0, 1 }
local function rd(v) return math.floor(v + 0.5) end

local function al01(a)
	if a == nil then return 1 end
	if a > 1 then return a / 255 end
	return a
end
D.Alpha01 = al01




function D.Neuf(nom, x, y, w, h, c, a, f, rayon)
	local alpha



	if type(c) ~= "table" then alpha, c = al01(c), nil else alpha = math.Clamp((a or 255) / 255, 0, 1) end
	local m = MAT[nom]
	local t = D.Tranches[nom]
	if not m or not t or w <= 0 or h <= 0 then return end
	local k = D.k
	local echelle = rayon and t.rayon > 0 and (rayon / t.rayon) or 1
	local o = t.ombre * k * echelle
	local cc = t.coin * k * echelle
	x, y, w, h = x - o, y - o, w + 2 * o, h + 2 * o
	cc = math.min(cc, w / 2, h / 2)


	local uc = (t.coin * 2) / (t.coin * 4 + 8)
	surface.SetMaterial(m)
	if c then D.Couleur(c, alpha * 255, f) else surface.SetDrawColor(255, 255, 255, math.Clamp(alpha * D.Fondu * 255, 0, 255)) end
	local xs, ys, us = XS, YS, US
	xs[1], xs[2], xs[3], xs[4] = x, x + cc, x + w - cc, x + w
	ys[1], ys[2], ys[3], ys[4] = y, y + cc, y + h - cc, y + h
	us[2], us[3] = uc, 1 - uc
	for i = 1, 3 do
		for j = 1, 3 do
			local x0, x1, y0, y1 = rd(xs[i]), rd(xs[i + 1]), rd(ys[j]), rd(ys[j + 1])
			if x1 > x0 and y1 > y0 then
				surface.DrawTexturedRectUV(x0, y0, x1 - x0, y1 - y0, us[i], us[j], us[i + 1], us[j + 1])
			end
		end
	end
end


local RAYONS = { 10, 14, 20, 28 }
local function rayonImage(r)
	for _, v in ipairs(RAYONS) do if r <= v + 2 then return v end end
	return 28
end


function D.Boite(x, y, w, h, r, c, a, f)
	D.Neuf("plein_" .. rayonImage(r), x, y, w, h, c or D.BLANC, a or 255, f, r)
end


function D.Filet(x, y, w, h, r, c, a, f)
	D.Neuf("filet_" .. rayonImage(r), x, y, w, h, c or D.BLANC, a or 255, f, r)
end


local NOIR_OMBRE = Color(2, 5, 12)
function D.Ombre(x, y, w, h, r, a, dy, large, c)
	D.Neuf(large and "ombre_fen" or "ombre", x, y + (dy or 0) * D.k, w, h, c or NOIR_OMBRE, a or 120, nil, r)
end



function D.Verre(x, y, w, h, r, aFond, aFilet, teinte, aOmbre)
	local t = D.T
	if aOmbre and aOmbre > 0 then D.Ombre(x, y, w, h, r, aOmbre, 6) end
	D.Boite(x, y, w, h, r, teinte or t.verre, aFond or 12)
	if (aFilet or 38) > 0 then D.Filet(x, y, w, h, r, t.filet, aFilet or 38) end
end

local function troisTranches(m, bx, by, bw, bh)
	if not m or bw <= 0 then return end
	local bout = math.min(bh / 2, bw / 2)
	surface.SetMaterial(m)
	local u = 1 / 6
	local x0, x1, x2, x3 = rd(bx), rd(bx + bout), rd(bx + bw - bout), rd(bx + bw)
	local y0, y1 = rd(by), rd(by + bh)
	surface.DrawTexturedRectUV(x0, y0, x1 - x0, y1 - y0, 0, 0, u, 1)
	if x2 > x1 then surface.DrawTexturedRectUV(x1, y0, x2 - x1, y1 - y0, u, 0, 1 - u, 1) end
	surface.DrawTexturedRectUV(x2, y0, x3 - x2, y1 - y0, 1 - u, 0, 1, 1)
end




function D.Barre(nom, x, y, w, h, alpha, c, ...)
	if type(nom) ~= "string" then return D.Jauge(nom, x, y, w, h, alpha, c, ...) end
	local m = MAT[nom]
	if not m or w <= 0 then return end
	alpha = al01(alpha)
	if c then D.Couleur(c, alpha * 255) else surface.SetDrawColor(255, 255, 255, math.Clamp(alpha * D.Fondu * 255, 0, 255)) end
	troisTranches(m, x, y, w, h)
end



function D.Jauge(x, y, w, h, frac, c, a, aPiste, fine)
	if (aPiste or 22) > 0 then
		D.Couleur(D.T.texte, aPiste or 22)
		troisTranches(MAT[fine and "piste_fine" or "piste"], x, y, w, h)
	end
	frac = math.Clamp(frac or 0, 0, 1)
	if frac > 0 then
		D.Couleur(c or D.T.accent, a or 255)
		troisTranches(MAT[fine and "barre_fine" or "barre"], x, y, math.max(h, w * frac), h)
	end
end



function D.Image(nom, x, y, w, h, c, alpha, rot)
	local m = MAT[nom]
	if not m then return end
	surface.SetMaterial(m)
	alpha = al01(alpha)
	if c then
		D.Couleur(c, alpha * 255)
	else
		surface.SetDrawColor(255, 255, 255, math.Clamp(alpha * D.Fondu * 255, 0, 255))
	end
	if rot then
		surface.DrawTexturedRectRotated(x + w / 2, y + h / 2, w, h, rot)
	else
		surface.DrawTexturedRect(rd(x), rd(y), rd(x + w) - rd(x), rd(y + h) - rd(y))
	end
end


function D.Icone(nom, x, y, d, c, alpha, rot)
	D.Image("ic_" .. nom, x, y, d, d, c or D.T.texte, alpha, rot)
end


function D.Rect(x, y, w, h, c, a)
	D.Couleur(c, a)
	surface.DrawRect(rd(x), rd(y), math.max(1, rd(x + w) - rd(x)), math.max(1, rd(y + h) - rd(y)))
end



function D.Degrade(x, y, w, h, c, a, vertical, inverse)
	local m = MAT[vertical and "degrade_v" or "degrade_h"]
	if not m or w <= 0 or h <= 0 then return end
	surface.SetMaterial(m)
	D.Couleur(c, a)
	local x0, y0 = rd(x), rd(y)
	local w_, h_ = math.max(1, rd(x + w) - x0), math.max(1, rd(y + h) - y0)
	if vertical then
		if inverse then surface.DrawTexturedRectUV(x0, y0, w_, h_, 0, 1, 1, 0) else surface.DrawTexturedRectUV(x0, y0, w_, h_, 0, 0, 1, 1) end
	else
		if inverse then surface.DrawTexturedRectUV(x0, y0, w_, h_, 1, 0, 0, 1) else surface.DrawTexturedRectUV(x0, y0, w_, h_, 0, 0, 1, 1) end
	end
end


function D.Lueur(cx, cy, w, h, c, a, additif)
	if (a or 0) <= 0 then return end
	if additif then render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE, BLENDFUNC_ADD) end
	D.Image("lueur", cx - w / 2, cy - h / 2, w, h, c, math.min(1, (a or 255) / 255))
	if additif then render.OverrideBlend(false) end
end



local poly = {}
for i = 1, 4 * 9 do poly[i] = { x = 0, y = 0 } end
local COS, SIN = {}, {}
for i = 0, 8 do COS[i] = math.cos(math.rad(i * 90 / 8)) SIN[i] = math.sin(math.rad(i * 90 / 8)) end
local COINS = { { 0, -1, 1, 0 }, { 1, 0, 0, 1 }, { 0, 1, -1, 0 }, { -1, 0, 0, -1 } }
local CENTRES = { 0, 0, 0, 0, 0, 0, 0, 0 }
local function arrondi(x, y, w, h, r)
	r = math.max(0, math.min(r, w / 2, h / 2))
	local ce = CENTRES
	ce[1], ce[2], ce[3], ce[4] = x + w - r, y + r, x + w - r, y + h - r
	ce[5], ce[6], ce[7], ce[8] = x + r, y + h - r, x + r, y + r
	local n = 0
	for c = 1, 4 do
		local co = COINS[c]
		local cx, cy = ce[2 * c - 1], ce[2 * c]
		for i = 0, 8 do
			n = n + 1
			local p = poly[n]

			p.x = cx + r * (co[1] * COS[i] + co[3] * SIN[i])
			p.y = cy + r * (co[2] * COS[i] + co[4] * SIN[i])
		end
	end
	return poly
end

function D.Masque(x, y, w, h, r)
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.OverrideColorWriteEnable(true, false)
	draw.NoTexture()
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawPoly(arrondi(x, y, w, h, (r or 0) * D.k))
	render.OverrideColorWriteEnable(false, false)
	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
end

function D.FinMasque()
	render.SetStencilEnable(false)
	render.ClearStencil()
end


local matFlou = Material("pp/blurscreen")
function D.FlouMonde(w, h, t)
	t = t or 1
	if t <= 0 then return end
	surface.SetMaterial(matFlou)
	surface.SetDrawColor(255, 255, 255, 255 * t)
	for i = 1, 3 do
		matFlou:SetFloat("$blur", i * 2.2 * t)
		matFlou:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(0, 0, w, h)
	end
end




function D.Fenetre(x, y, w, h, t, r)
	t = t or D.T
	r = r or 28
	D.Ombre(x, y, w, h, r, 190, 14, true)
	D.Boite(x, y, w, h, r, t.fond, 246)
	D.Masque(x, y, w, h, r)
	D.Degrade(x, y, w, h * 0.55, t.fondHaut, 255, true)
	D.Lueur(x + w * 0.12, y - h * 0.05, w * 0.95, h * 0.9, t.lueur, 34)
	D.Lueur(x + w * 0.96, y + h * 1.02, w * 0.7, h * 0.7, t.lueur, 12)
	D.FinMasque()
	D.Filet(x, y, w, h, r, t.filet, 46)
end




function D.LargeurTouche(texte, css, h, grande)
	local min = grande and 62 or (h >= 28 and 32 or (h >= 24 and 30 or 24))
	local pad = grande and 16 or (h >= 24 and 8 or 6)
	return math.max(min * D.k, D.Largeur(texte, "titre", css) + 2 * pad * D.k)
end

function D.Touche(texte, x, y, css, h, grande, alpha)
	if type(grande) ~= "boolean" then alpha, grande = grande, false end
	local k = D.k
	local w = D.LargeurTouche(texte, css, h, grande)
	local bas = grande and 5 or (h >= 28 and 3 or 2)
	local r = grande and 14 or 8
	local a = al01(alpha) * 255
	D.Boite(x, y + bas * k, w, h * k, r, D.TOUCHE_OMBRE, a)
	D.Boite(x, y, w, h * k, r, D.CRAIE, a)

	D.Texte(texte, "titre", css, x + w / 2, y + (h / 2 + css * 0.3975) * k, D.ENCRE, 1, a)
	return w
end






function D.Embleme(sigle, x, y, d, t, alpha)
	t = t or D.T
	local h = d * 1.16

	local p = (d < 72 and MAT.blason_p) and "_p" or ""
	D.Image("blason" .. p, x, y, d, h, t.accent2, alpha)
	D.Image("blason_filet" .. p, x, y, d, h, t.boutonHaut, alpha)
	sigle = tostring(sigle or "")
	if sigle == "" then return end
	local css = (#sigle >= 2 and 0.34 or 0.44) * d / D.k
	css = D.Ajuster(sigle, "titre", css, d * 0.62, css * 0.6)
	D.Texte(sigle, "titre", css, x + d / 2, y + h * 0.47 + css * 0.36 * D.k, t.texte, 1, al01(alpha) * 255)
end







local FAMILLES = {
	titre = { "Kaven Titre", 1.145, 0.970, "Trebuchet MS" },
	texte = { "Kaven Texte", 1.251, 0.999, "Segoe UI" },
	moyen = { "Kaven Texte Moyen", 1.251, 0.999, "Segoe UI" },
	fort = { "Kaven Texte Fort", 1.251, 0.999, "Segoe UI Semibold" },
	gras = { "Kaven Texte Gras", 1.251, 0.999, "Segoe UI Bold" },
}

local HHEA = { titre = { 0.970, 0.175 }, texte = { 0.974, 0.236 }, moyen = { 0.974, 0.236 }, fort = { 0.974, 0.236 },
	gras = { 0.974, 0.236 } }

local function familleReelle(f)
	local P = KAVEN and KAVEN.Polices
	if P and istable(P.Absentes) then
		for _, a in ipairs(P.Absentes) do if a == f[1] then return f[4] end end
	end
	return f[1]
end

local polices = {}

function D.Police(famille, css)
	local f = FAMILLES[famille] or FAMILLES.fort
	local px = math.max(6, math.Round(css * f[2] * D.k))
	local nom = "KvnGG." .. famille .. "." .. px
	if not polices[nom] then
		surface.CreateFont(nom, { font = familleReelle(f), size = px, weight = 400, antialias = true, extended = true })
		polices[nom] = true
	end
	return nom
end


local NBSP = "\194\160"
local sansNbsp, nSans = {}, 0
local function propre(texte, famille)
	if famille ~= "titre" then return texte end
	local r = sansNbsp[texte]
	if r then return r end
	r = string.gsub(texte, NBSP, " ")
	nSans = nSans + 1
	if nSans > 2000 then sansNbsp, nSans = {}, 1 end
	sansNbsp[texte] = r
	return r
end



function D.Texte(texte, famille, css, x, base, c, align, a, f)
	if texte == nil or texte == "" then return 0 end
	texte = propre(tostring(texte), famille)
	local nom = D.Police(famille, css)
	local fam = FAMILLES[famille] or FAMILLES.fort
	surface.SetFont(nom)
	local w = surface.GetTextSize(texte)
	if align == 1 then x = x - w / 2 elseif align == 2 then x = x - w end
	D.CouleurTexte(c or D.T.texte, a, f)
	surface.SetTextPos(rd(x), rd(base - fam[3] * css * D.k))
	surface.DrawText(texte)
	return w
end



function D.Base(haut, css, famille, lh)
	local m = HHEA[famille] or HHEA.fort
	local cell = (FAMILLES[famille] or FAMILLES.fort)[2]
	lh = lh or cell * css
	return haut + ((lh - (m[1] + m[2]) * css) / 2 + m[1] * css) * D.k
end


function D.TexteHaut(texte, famille, css, x, haut, c, align, a, lh)
	return D.Texte(texte, famille, css, x, D.Base(haut, css, famille, lh), c, align, a)
end

local largeurs, nLargeurs = {}, 0
function D.Largeur(texte, famille, css)
	if texte == nil or texte == "" then return 0 end
	texte = propre(tostring(texte), famille)
	local nom = D.Police(famille, css)
	local cle = nom .. "\1" .. texte
	local w = largeurs[cle]
	if w then return w end
	surface.SetFont(nom)
	w = surface.GetTextSize(texte)
	nLargeurs = nLargeurs + 1
	if nLargeurs > 4000 then largeurs, nLargeurs = {}, 1 end
	largeurs[cle] = w
	return w
end

local coupes, nCoupes = {}, 0

function D.Couper(texte, famille, css, largeur)
	texte = tostring(texte or "")
	local cle = texte .. "\1" .. famille .. "\1" .. css .. "\1" .. math.floor(largeur) .. "\1" .. D.k
	local l = coupes[cle]
	if l then return l end
	l = {}
	local ligne = ""
	for mot in string.gmatch(texte, "%S+") do
		local essai = ligne == "" and mot or (ligne .. " " .. mot)
		if ligne ~= "" and D.Largeur(essai, famille, css) > largeur then
			l[#l + 1] = ligne
			ligne = mot
		else
			ligne = essai
		end
	end
	if ligne ~= "" then l[#l + 1] = ligne end
	for i, li in ipairs(l) do
		if D.Largeur(li, famille, css) > largeur then l[i] = D.Tronquer(li, famille, css, largeur) end
	end
	nCoupes = nCoupes + 1
	if nCoupes > 600 then coupes, nCoupes = {}, 1 end
	coupes[cle] = l
	return l
end

local tronques, nTronques = {}, 0

function D.Tronquer(texte, famille, css, largeur)
	texte = tostring(texte or "")
	if D.Largeur(texte, famille, css) <= largeur then return texte end
	local cle = texte .. "\1" .. famille .. "\1" .. css .. "\1" .. math.floor(largeur) .. "\1" .. D.k
	local r = tronques[cle]
	if r then return r end
	local t = texte
	while #t > 1 and D.Largeur(t .. "…", famille, css) > largeur do
		t = string.sub(t, 1, -2)

		t = string.gsub(t, "[\192-\255][\128-\191]*$", function(c)
			local n = string.byte(c)
			local attendu = n >= 240 and 4 or (n >= 224 and 3 or 2)
			return #c < attendu and "" or c
		end)
	end
	r = string.TrimRight(t) .. "…"
	nTronques = nTronques + 1
	if nTronques > 600 then tronques, nTronques = {}, 1 end
	tronques[cle] = r
	return r
end


function D.Ajuster(texte, famille, css, largeur, cssMin)
	cssMin = cssMin or css * 0.75
	local c = css
	while c > cssMin and D.Largeur(texte, famille, c) > largeur do c = c - 0.5 end
	return math.max(c, cssMin)
end

function D.ViderLargeurs()
	largeurs, nLargeurs = {}, 0
	coupes, nCoupes = {}, 0
	tronques, nTronques = {}, 0
end


local ACCENTS = {
	["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç", ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë",
	["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["œ"] = "Œ",
}
local majuscules, nMaj = {}, 0
function D.Majuscules(s)
	s = tostring(s or "")
	local r = majuscules[s]
	if r then return r end
	r = string.gsub(string.upper(s), "[\195\197][\128-\191]", function(c) return ACCENTS[c] or c end)
	nMaj = nMaj + 1
	if nMaj > 1000 then majuscules, nMaj = {}, 1 end
	majuscules[s] = r
	return r
end


local lettres, nLettres = {}, 0
local function decouper(texte)
	local l = lettres[texte]
	if l then return l end
	l = {}
	for ch in string.gmatch(D.Majuscules(propre(texte, "titre")), "[%z\1-\127\194-\244][\128-\191]*") do l[#l + 1] = ch end
	nLettres = nLettres + 1
	if nLettres > 800 then lettres, nLettres = {}, 1 end
	lettres[texte] = l
	return l
end

function D.LargeurCapitales(texte, css, em)
	local l = decouper(texte)
	surface.SetFont(D.Police("titre", css))
	local esp = (em or 0.08) * css * D.k
	local total = 0
	for i, ch in ipairs(l) do total = total + surface.GetTextSize(ch) + (i < #l and esp or 0) end
	return total
end

function D.Capitales(texte, css, x, base, c, em, align, a)
	local l = decouper(texte)
	local total = D.LargeurCapitales(texte, css, em)
	local esp = (em or 0.08) * css * D.k
	if align == 1 then x = x - total / 2 elseif align == 2 then x = x - total end
	surface.SetFont(D.Police("titre", css))
	D.CouleurTexte(c or D.T.texte, a)
	local y = rd(base - 0.970 * css * D.k)
	for _, ch in ipairs(l) do
		surface.SetTextPos(rd(x), y)
		surface.DrawText(ch)
		x = x + surface.GetTextSize(ch) + esp
	end
	return total
end


function D.Duree(sec)
	sec = math.max(0, math.floor(tonumber(sec) or 0))
	if sec < 60 then return sec .. NBSP .. "s" end
	local m = math.floor(sec / 60)
	if m < 60 then return m .. NBSP .. "min" end
	local h, r = math.floor(m / 60), m % 60
	if r == 0 then return h .. NBSP .. "h" end
	return h .. NBSP .. "h" .. NBSP .. string.format("%02d", r)
end


function D.Nombre(n)
	local s = tostring(math.floor(math.abs(tonumber(n) or 0)))
	local r = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1" .. string.reverse(NBSP))))
	r = string.gsub(r, "^" .. NBSP, "")
	return ((tonumber(n) or 0) < 0 and "-" or "") .. r
end





local Zones = {}
Zones.__index = Zones

function D.NouvellesZones()
	return setmetatable({ liste = {}, n = 0, survols = {}, appuis = {}, survolId = nil, appuiId = nil, dt = 0 }, Zones)
end

function Zones:Debut()
	local maintenant = RealTime()
	self.dt = math.Clamp(maintenant - (self.derniere or maintenant), 0, 0.1)
	self.derniere = maintenant
	self.n = 0
end

function Zones:Ajouter(id, x, y, w, h, action, arg)
	self.n = self.n + 1
	local z = self.liste[self.n]
	if not z then z = {} self.liste[self.n] = z end
	z.id, z.x, z.y, z.w, z.h, z.action, z.arg = id, x, y, w, h, action, arg
	return z
end

function Zones:Sous(mx, my)
	for i = self.n, 1, -1 do
		local z = self.liste[i]
		if mx >= z.x and mx <= z.x + z.w and my >= z.y and my <= z.y + z.h then return z end
	end
end

function Zones:Survol(id)
	local v = self.survols[id] or 0
	v = D.Vers(v, self.survolId == id and 1 or 0, 18, self.dt)
	if v < 0.002 then v = 0 end
	self.survols[id] = v
	return v
end

function Zones:Appui(id)
	local v = self.appuis[id] or 0
	local presse = self.appuiId == id and input.IsMouseDown(MOUSE_LEFT)
	v = D.Vers(v, presse and 1 or 0, 26, self.dt)
	if v < 0.002 then v = 0 end
	self.appuis[id] = v
	return v
end


function Zones:Fin(panel)
	local mx, my = gui.MousePos()
	local z = self:Sous(mx, my)
	local nouveau = z and z.action and z.id or nil
	if nouveau ~= self.survolId then
		self.survolId = nouveau
		if nouveau then D.Son("survol") end
	end
	if not input.IsMouseDown(MOUSE_LEFT) then self.appuiId = nil end
	if IsValid(panel) then panel:SetCursor(nouveau and "hand" or "arrow") end
end


function Zones:Clic()
	local z = self:Sous(gui.MousePos())
	if z and z.action then
		self.appuiId = z.id
		D.Son("clic")
		z.action(z.arg)
		return true
	end
	return false
end




function D.Bouton(Z, id, x, y, w, h, texte, t, style, actif, action, arg, css)
	t = t or D.T
	style = style or "verre"
	if actif == nil then actif = true end
	local sv = Z and Z:Survol(id) or 0
	local ap = Z and Z:Appui(id) or 0
	local k = D.k
	local r = math.min(14, h / k / 2)
	local by = y - (actif and (sv - ap) * k or 0)
	local aa = actif and 1 or 0.42
	css = css or 15
	local couleurTexte = t.texte
	if style == "plein" then
		D.Ombre(x, by, w, h, r, (70 + 50 * sv) * aa, 4, false, t.lueur)
		D.Boite(x, by, w, h, r, t.boutonBas, 255 * aa)
		D.Masque(x, by, w, h, r)
		D.Degrade(x, by, w, h * 0.7, t.boutonHaut, 255 * aa, true)
		if sv > 0 then D.Rect(x, by, w, h, D.BLANC, 26 * sv * aa) end
		D.FinMasque()
		D.Filet(x, by, w, h, r, D.BLANC, 90 * aa)
		couleurTexte = t.boutonTexte
	elseif style == "danger" then
		D.Boite(x, by, w, h, r, D.ROUGE, (40 + 26 * sv) * aa)
		D.Filet(x, by, w, h, r, D.ROUGE_CLAIR, (90 + 60 * sv) * aa)
		couleurTexte = D.ROUGE_CLAIR
	elseif style == "discret" then
		if sv > 0 then D.Boite(x, by, w, h, r, t.verre, 10 * sv) end
	else
		D.Boite(x, by, w, h, r, t.verre, (16 + 14 * sv - 6 * ap) * aa)
		D.Filet(x, by, w, h, r, t.filet, (44 + 30 * sv) * aa)
	end
	if texte and texte ~= "" then
		local marge = 14 * k
		local c = D.Ajuster(texte, "titre", css, w - 2 * marge, css * 0.8)
		local tx = D.Tronquer(texte, "titre", c, w - 2 * marge)
		local alpha = (style == "discret" and (168 + 87 * sv) or 255) * aa
		D.Texte(tx, "titre", c, x + w / 2, by + h / 2 + c * 0.3975 * k, couleurTexte, 1, alpha)
	end
	if Z and actif and action then Z:Ajouter(id, x, y, w, h, action, arg) end
	return sv
end




function D.Sortie(t) t = 1 - math.Clamp(t, 0, 1) return 1 - t * t * t * t end
function D.Entree(t) t = math.Clamp(t, 0, 1) return t * t * t end
function D.Vers(actuel, cible, vitesse, dt) return actuel + (cible - actuel) * (1 - math.exp(-vitesse * dt)) end


local SONS = {
	survol = { "ui/buttonrollover.wav", 0.25, 120 },
	clic = { "ui/buttonclick.wav", 0.4, 105 },
	ouvrir = { "ui/buttonclickrelease.wav", 0.45, 90 },
	fermer = { "ui/buttonclickrelease.wav", 0.35, 75 },
	erreur = { "buttons/button10.wav", 0.35, 110 },
	ok = { "buttons/button14.wav", 0.4, 115 },
}
local derniersSons = {}
function D.Son(genre)
	local s = SONS[genre]
	if not s then return end
	local maintenant = RealTime()
	if (derniersSons[genre] or -1) > maintenant - 0.05 then return end
	derniersSons[genre] = maintenant
	local p = LocalPlayer()
	if IsValid(p) then p:EmitSound(s[1], 0, s[3], s[2], CHAN_AUTO) else surface.PlaySound(s[1]) end
end

D.ChargerImages()

