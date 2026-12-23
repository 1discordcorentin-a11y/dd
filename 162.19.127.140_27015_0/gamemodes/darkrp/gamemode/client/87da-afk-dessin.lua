-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/87da-afk-dessin.lua













KAVEN.AFKDessin = KAVEN.AFKDessin or {}
local D = KAVEN.AFKDessin



D.Mat = D.Mat or {}
local MAT = D.Mat

function D.ChargerImages()
	if not KVN_AFK_IMAGES then return end
	file.CreateDir("kvn_afk")
	for nom, b64 in pairs(KVN_AFK_IMAGES) do
		local chemin = "kvn_afk/" .. nom .. "." .. (KVN_AFK_EXT and KVN_AFK_EXT[nom] or "png")
		local octets = util.Base64Decode(b64)
		if octets and file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end
		MAT[nom] = Material("data/" .. chemin, "smooth mips")
	end
	KVN_AFK_IMAGES = nil
end

D.Tranches = KVN_AFK_TRANCHES or D.Tranches or {}
D.Tailles = KVN_AFK_TAILLES or D.Tailles or {}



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

local alphas = setmetatable({}, { __mode = "k" })

function D.AlphaLin(a, c, f)
	if a >= 0.999 then return 1 end
	if a <= 0 then return 0 end
	f = f or D.FOND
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



D.Fondu = 1
function D.Couleur(c, a, f)
	local al = D.AlphaLin(math.Clamp((a or c.a or 255) / 255, 0, 1), c, f) * D.Fondu
	surface.SetDrawColor(LUT[c.r], LUT[c.g], LUT[c.b], math.Clamp(al * 255, 0, 255))
end

function D.CouleurTexte(c, a, f)
	local al = D.AlphaLin(math.Clamp((a or c.a or 255) / 255, 0, 1), c, f) * D.Fondu
	surface.SetTextColor(LUT[c.r], LUT[c.g], LUT[c.b], math.Clamp(al * 255, 0, 255))
end




function D.Mesurer()
	D.k = math.min(ScrW() / 1920, ScrH() / 1080)
	D.ox = math.floor((ScrW() - 1920 * D.k) / 2)
	D.oy = math.floor((ScrH() - 1080 * D.k) / 2)
	D.Polices = {}
	if D.ViderLargeurs then D.ViderLargeurs() end
end
D.Mesurer()


function D.X(x) return D.ox + x * D.k end
function D.Y(y) return D.oy + y * D.k end





local XS, YS, US = { 0, 0, 0, 0 }, { 0, 0, 0, 0 }, { 0, 0, 0, 1 }
function D.Neuf(nom, x, y, w, h, c, a, f)
	local m = MAT[nom]
	local t = D.Tranches[nom]
	if not m or not t then return end
	local k = D.k
	local o, cn = t.ombre * k, t.coin * k
	x, y, w, h = D.X(x) - o, D.Y(y) - o, w * k + 2 * o, h * k + 2 * o


	local u = (t.coin * 2) / (t.coin * 4 + 8)
	surface.SetMaterial(m)
	if c then D.Couleur(c, a, f) else surface.SetDrawColor(255, 255, 255, math.Clamp((a or 255) * D.Fondu, 0, 255)) end
	local xs, ys, us = XS, YS, US
	xs[1], xs[2], xs[3], xs[4] = x, x + cn, x + w - cn, x + w
	ys[1], ys[2], ys[3], ys[4] = y, y + cn, y + h - cn, y + h
	us[2], us[3] = u, 1 - u
	for i = 1, 3 do
		for j = 1, 3 do
			local x0, x1, y0, y1 = math.floor(xs[i] + 0.5), math.floor(xs[i + 1] + 0.5), math.floor(ys[j] + 0.5), math.floor(ys[j + 1] + 0.5)
			if x1 > x0 and y1 > y0 then surface.DrawTexturedRectUV(x0, y0, x1 - x0, y1 - y0, us[i], us[j], us[i + 1], us[j + 1]) end
		end
	end
end


function D.Barre(x, y, w, h, c, a, f)
	local m = MAT.barre10
	if not m or w <= 0 then return end
	local k = D.k
	local X, Y, W, H = D.X(x), D.Y(y), w * k, h * k
	local bout = math.min(H / 2, W / 2)
	surface.SetMaterial(m)
	D.Couleur(c, a, f)
	local u = 1 / 6
	surface.DrawTexturedRectUV(X, Y, bout, H, 0, 0, u, 1)
	if W > 2 * bout then surface.DrawTexturedRectUV(X + bout, Y, W - 2 * bout, H, u, 0, 1 - u, 1) end
	surface.DrawTexturedRectUV(X + W - bout, Y, bout, H, 1 - u, 0, 1, 1)
end


function D.Image(nom, x, y, w, h, c, a, f, rot)
	local m = MAT[nom]
	if not m then return false end
	surface.SetMaterial(m)
	if c then D.Couleur(c, a, f) else surface.SetDrawColor(255, 255, 255, math.Clamp((a or 255) * D.Fondu, 0, 255)) end
	local k = D.k
	if rot then
		surface.DrawTexturedRectRotated(D.X(x + w / 2), D.Y(y + h / 2), w * k, h * k, rot)
	else
		surface.DrawTexturedRect(D.X(x), D.Y(y), w * k, h * k)
	end
	return true
end


function D.Contenir(nom, x, y, w, h, a, rot)
	local m = MAT[nom]
	if not m then return false end

	local t = D.Tailles[nom]
	local iw, ih = t and t[1] or m:Width(), t and t[2] or m:Height()
	local s = math.min(w / iw, h / ih)
	return D.Image(nom, x + (w - iw * s) / 2, y + (h - ih * s) / 2, iw * s, ih * s, nil, a, nil, rot)
end


function D.Rect(x, y, w, h, c, a, f)
	D.Couleur(c, a, f)
	local X, Y = math.floor(D.X(x) + 0.5), math.floor(D.Y(y) + 0.5)
	surface.DrawRect(X, Y, math.floor(D.X(x + w) + 0.5) - X, math.floor(D.Y(y + h) + 0.5) - Y)
end


function D.Filet(x, y, w, h, c, a, f)
	D.Couleur(c, a, f)
	local X, Y = math.floor(D.X(x) + 0.5), math.floor(D.Y(y) + 0.5)
	surface.DrawRect(X, Y, math.max(1, math.floor(w * D.k + 0.5)), math.max(1, math.floor(h * D.k + 0.5)))
end



local POINTS, eventail = {}, {}
for i = 1, 67 do POINTS[i] = { x = 0, y = 0 } end
function D.Anneau(x, y, diam, epaisseur, p, c, a, f)
	local m = MAT.anneau
	if not m or p <= 0 then return end
	local k = D.k
	local cx, cy, R = D.X(x + diam / 2), D.Y(y + diam / 2), diam / 2 * k
	local partiel = p < 0.999


	if partiel and MAT.disque then
		local rm, e = (diam / 2 - epaisseur / 2) * k, epaisseur * k
		surface.SetMaterial(MAT.disque)
		D.Couleur(c, a, f)
		for i = 0, 1 do
			local ang = -math.pi / 2 + i * p * 2 * math.pi
			surface.DrawTexturedRect(cx + math.cos(ang) * rm - e / 2, cy + math.sin(ang) * rm - e / 2, e, e)
		end
	end
	if partiel then

		local n = math.max(2, math.ceil(p * 64))
		POINTS[1].x, POINTS[1].y = cx, cy
		eventail[1] = POINTS[1]
		for i = 0, n do
			local ang = -math.pi / 2 + (i / n) * p * 2 * math.pi
			local pt = POINTS[i + 2]
			pt.x, pt.y = cx + math.cos(ang) * (R + 4), cy + math.sin(ang) * (R + 4)
			eventail[i + 2] = pt
		end
		for i = n + 3, #eventail do eventail[i] = nil end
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
		surface.DrawPoly(eventail)
		render.OverrideColorWriteEnable(false, false)
		render.SetStencilCompareFunction(STENCIL_EQUAL)
		render.SetStencilPassOperation(STENCIL_KEEP)
	end
	surface.SetMaterial(m)
	D.Couleur(c, a, f)
	surface.DrawTexturedRect(cx - R, cy - R, 2 * R, 2 * R)
	if partiel then render.SetStencilEnable(false) end
end





local FAMILLES = {
	titre = { "Kaven Titre", 1.145, 0.970 },
	moyen = { "Kaven Texte Moyen", 1.251, 0.999 },
	fort = { "Kaven Texte Fort", 1.251, 0.999 },
	gras = { "Kaven Texte Gras", 1.251, 0.999 },
}
D.Polices = D.Polices or {}

function D.Police(famille, css)
	local f = FAMILLES[famille] or FAMILLES.fort
	local px = math.max(6, math.Round(css * f[2] * D.k))
	local nom = "KvnAfk." .. famille .. "." .. px
	if not D.Polices[nom] then
		surface.CreateFont(nom, { font = f[1], size = px, weight = 400, antialias = true, extended = true })
		D.Polices[nom] = true
	end
	return nom
end


local NBSP = "\194\160"
local sansNbsp, nSans = {}, 0
local function titre(texte)
	local r = sansNbsp[texte]
	if r then return r end
	r = string.gsub(texte, NBSP, " ")
	nSans = nSans + 1
	if nSans > 2000 then sansNbsp, nSans = {}, 1 end
	sansNbsp[texte] = r
	return r
end

local largeurs, nLargeurs = {}, 0
function D.Largeur(texte, famille, css)
	if texte == nil or texte == "" then return 0 end
	if famille == "titre" then texte = titre(texte) end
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
function D.ViderLargeurs() largeurs, nLargeurs = {}, 0 end



function D.Texte(texte, famille, css, x, base, c, align, a, f)
	if texte == nil or texte == "" then return 0 end
	if famille == "titre" then texte = titre(texte) end
	local nom = D.Police(famille, css)
	local fam = FAMILLES[famille] or FAMILLES.fort
	local w = D.Largeur(texte, famille, css)
	local X = D.X(x)
	if align == 1 then X = X - w / 2 elseif align == 2 then X = X - w end
	surface.SetFont(nom)
	D.CouleurTexte(c, a, f)
	surface.SetTextPos(math.floor(X + 0.5), math.floor(D.Y(base) - fam[3] * css * D.k + 0.5))
	surface.DrawText(texte)
	return w / D.k
end



function D.Sortie(t) t = 1 - math.Clamp(t, 0, 1) return 1 - t * t * t end
function D.Vers(actuel, cible, vitesse, dt) return actuel + (cible - actuel) * (1 - math.exp(-vitesse * dt)) end



D.P = {
	fond = Color(13, 38, 46), carte = Color(20, 54, 64), carte2 = Color(26, 67, 80), filet = Color(36, 80, 93),
	craie = Color(244, 247, 243), encre = Color(15, 42, 51), encre2 = Color(90, 114, 121), encre3 = Color(141, 160, 165),
	trait = Color(220, 229, 227), piste = Color(227, 235, 233), contour = Color(10, 31, 38),
	lagon = Color(34, 201, 190), lagonF = Color(11, 140, 132), lagonP = Color(211, 242, 238), menthe = Color(127, 232, 220),
	or_ = Color(255, 209, 102), orF = Color(138, 91, 0), orP = Color(251, 235, 196), corail = Color(240, 106, 90),
	orange = Color(255, 159, 67), blanc = Color(244, 247, 243), cellule = Color(11, 33, 40), bronze = Color(242, 178, 122),

	herbe1 = Color(160, 212, 88), herbe2 = Color(150, 202, 80), sapin = Color(47, 93, 39), sapinF = Color(37, 75, 31),
	sapinC = Color(63, 117, 52), herbeC = Color(178, 228, 106),
}
D.FOND = D.P.fond

D.ChargerImages()

