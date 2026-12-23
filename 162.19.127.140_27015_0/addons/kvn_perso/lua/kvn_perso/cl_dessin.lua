-- oink.industries
-- lua source: addons/kvn_perso/lua/kvn_perso/cl_dessin.lua







local C = KvnPerso.Config
local R = KvnPerso.Regles
local Sc = KvnPerso.Scene
local M = KvnPerso.Mise
local K = KvnPerso.Carte
local D = {}
KvnPerso.Dessin = D
local E



local ENCRE0 = Color(6, 24, 30)
local ENCRE1 = Color(10, 31, 38)
local ENCRE2 = Color(15, 42, 51)
local PISTE = Color(27, 61, 72)
local CREME = Color(244, 247, 243)
local SARCELLE = Color(34, 201, 190)
local MENTHE = Color(127, 232, 220)
local JAUNE = Color(255, 209, 102)
local VERT = Color(155, 225, 93)
local CORAIL = Color(240, 106, 90)
local ENCRE_TAMPON = Color(11, 108, 101)
D.Couleurs = { Encre0 = ENCRE0, Encre1 = ENCRE1, Encre2 = ENCRE2, Creme = CREME, Sarcelle = SARCELLE, Menthe = MENTHE,
	Jaune = JAUNE, Vert = VERT, Corail = CORAIL }

local t1, t2 = Color(0, 0, 0), Color(0, 0, 0)
local function A(c, a) t1.r, t1.g, t1.b, t1.a = c.r, c.g, c.b, math.Round(a) return t1 end
local function B(c, a) t2.r, t2.g, t2.b, t2.a = c.r, c.g, c.b, math.Round(a) return t2 end

local X, XD, Y, L, Ep = M.X, M.XD, M.Y, M.L, M.E



local function c01(x) return x < 0 and 0 or (x > 1 and 1 or x) end
local function outCubic(x) x = c01(x) return 1 - (1 - x) ^ 3 end
local function inOutCubic(x) x = c01(x) return x < 0.5 and 4 * x * x * x or 1 - ((-2 * x + 2) ^ 3) / 2 end
local function outBack(x, s) x = c01(x) s = s or 1.70158 return 1 + (s + 1) * (x - 1) ^ 3 + s * (x - 1) ^ 2 end
D.OutCubic, D.InOutCubic, D.OutBack = outCubic, inOutCubic, outBack



local TITRE, TEXTE_MOY, TEXTE_FORT, TEXTE_GRAS = "Kaven Titre", "Kaven Texte Moyen", "Kaven Texte Fort", "Kaven Texte Gras"
local FACTEURS = { [TITRE] = 1.145, [TEXTE_MOY] = 1.251, [TEXTE_FORT] = 1.251, [TEXTE_GRAS] = 1.251 }
local POLICES = {
	{ "KvnPerso.Titre104", TITRE, 104 },
	{ "KvnPerso.Titre64", TITRE, 64 },
	{ "KvnPerso.Titre40", TITRE, 40 },
	{ "KvnPerso.Titre24", TITRE, 24 },
	{ "KvnPerso.Gras21", TEXTE_GRAS, 21 },
	{ "KvnPerso.Gras16", TEXTE_GRAS, 16 },
	{ "KvnPerso.Gras15", TEXTE_GRAS, 15 },
	{ "KvnPerso.Gras14", TEXTE_GRAS, 14 },
	{ "KvnPerso.Champ", TEXTE_FORT, 30 },
	{ "KvnPerso.Fort22", TEXTE_FORT, 22 },
	{ "KvnPerso.Fort21", TEXTE_FORT, 21 },
	{ "KvnPerso.Fort20", TEXTE_FORT, 20 },
	{ "KvnPerso.Fort19", TEXTE_FORT, 19 },
	{ "KvnPerso.Fort17", TEXTE_FORT, 17 },
	{ "KvnPerso.Fort16", TEXTE_FORT, 16 },
	{ "KvnPerso.Fort15", TEXTE_FORT, 15 },
	{ "KvnPerso.Moyen26", TEXTE_MOY, 26 },
	{ "KvnPerso.Moyen20", TEXTE_MOY, 20 },
	{ "KvnPerso.Moyen17", TEXTE_MOY, 17 },
}
local kPolices
function D.Polices()
	M.Calculer()
	if kPolices == M.k then return end
	kPolices = M.k

	local P = KAVEN and KAVEN.Polices and KAVEN.Polices.Facteurs
	for _, p in ipairs(POLICES) do
		local f = (P and P[p[2]]) or FACTEURS[p[2]]
		surface.CreateFont(p[1], { font = p[2], size = math.max(6, math.Round(p[3] * M.k * f)), weight = 400, antialias = true, extended = true })
	end
end




local ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyzÀÂÄÇÉÈÊËÎÏÔÖÙÛÜàâäçéèêëîïôöùûüœ0123456789 ?!.,;:'’-/€«»()"
local TEXTE_POLICE = { ["KvnPerso.Titre104"] = "Qui es-tu ?" }
function D.PrechaufferPolices(i)
	local p = POLICES[i]
	if not p then return true end
	surface.SetFont(p[1])
	surface.SetTextColor(255, 255, 255, 0)
	surface.SetTextPos(0, 0)
	surface.DrawText(TEXTE_POLICE[p[1]] or ALPHABET)
	return i >= #POLICES
end



local MAT = {}
function D.Images()
	if MAT.fait then return end
	MAT.fait = true
	file.CreateDir("kvn_perso")
	for nom, morceaux in pairs(KVN_PERSO_IMAGES or {}) do
		local octets = util.Base64Decode(table.concat(morceaux))
		if octets then
			local chemin = "kvn_perso/" .. nom .. ".png"
			if file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end
			MAT[nom] = Material("data/" .. chemin, "smooth mips")
		end
	end
	Sc.MatHalo = MAT.halo
	MAT.degradeBas = Material("gui/gradient_up")
end
D.MAT = MAT



local function hauteur(police) return draw.GetFontHeight(police) end

local function texte(t, police, x, y, c, align)
	surface.SetFont(police)
	local l = surface.GetTextSize(t)
	if align == 1 then x = x - l / 2 elseif align == 2 then x = x - l end
	surface.SetTextColor(c.r, c.g, c.b, c.a or 255)
	surface.SetTextPos(math.Round(x), math.Round(y))
	surface.DrawText(t)
	return l
end
D.Texte = texte


local function texteLigne(t, police, x, yHaut, hLigne, c, align)
	return texte(t, police, x, yHaut + (hLigne - hauteur(police)) / 2, c, align)
end

local function largeur(t, police)
	surface.SetFont(police)
	return (surface.GetTextSize(t))
end


local cacheLettres = {}
local function lettres(t)
	local l = cacheLettres[t]
	if not l then l = R.Caracteres(t) cacheLettres[t] = l end
	return l
end
local function largeurEspacee(t, police, espace)
	surface.SetFont(police)
	local total, ls = 0, lettres(t)
	for i, ch in ipairs(ls) do total = total + surface.GetTextSize(ch) + (i < #ls and espace or 0) end
	return total
end
local function texteEspace(t, police, x, y, c, espace)
	surface.SetFont(police)
	surface.SetTextColor(c.r, c.g, c.b, c.a or 255)
	for _, ch in ipairs(lettres(t)) do
		surface.SetTextPos(math.Round(x), math.Round(y))
		surface.DrawText(ch)
		x = x + surface.GetTextSize(ch) + espace
	end
	return x
end


local COURONNE = {}
for i = 0, 23 do local a = i / 24 * math.pi * 2 COURONNE[#COURONNE + 1] = { math.cos(a), math.sin(a) } end
local function texteAutocollant(t, police, x, y, rempl, contour, e, ombre)
	surface.SetFont(police)
	surface.SetTextColor(contour.r, contour.g, contour.b, contour.a or 255)
	for _, dy in ipairs((ombre and ombre ~= 0) and { ombre, 0 } or { 0 }) do
		for _, d in ipairs(COURONNE) do
			surface.SetTextPos(math.Round(x + d[1] * e), math.Round(y + dy + d[2] * e))
			surface.DrawText(t)
		end
		for _, d in ipairs(COURONNE) do
			surface.SetTextPos(math.Round(x + d[1] * e * 0.5), math.Round(y + dy + d[2] * e * 0.5))
			surface.DrawText(t)
		end
	end
	surface.SetTextColor(rempl.r, rempl.g, rempl.b, rempl.a or 255)
	surface.SetTextPos(math.Round(x), math.Round(y))
	surface.DrawText(t)
end







local IF = KvnPerso.Interface
local ui = {}
local function UI()
	if not IF then return false end
	local e = (M.k or 1) > 1.15 and 2 or 1
	if ui.e ~= e then
		ui.e = e
		local m = Material("kaven/perso/interface_" .. e .. "x.png", "smooth")
		ui.mat = (m and not m:IsError()) and m or nil
	end
	return ui.mat ~= nil
end
D.UI = UI

local function rnd(v) return math.floor(v + 0.5) end



local function piece(nom, x, y, w, h, c, a)
	local p = IF.Pieces[nom]
	if not p or not ui.mat or a <= 0.004 then return end
	local sc = h / p.hb
	local m = p.m * sc
	local X0, Y0, W, H = x - m, y - m, w + 2 * m, h + 2 * m
	local cap = math.min(p.b * sc, W / 2)
	local capT = cap / sc
	local LA, HA = IF.Largeur, IF.Hauteur
	local v0, v1 = p.y / HA, (p.y + p.h) / HA
	surface.SetMaterial(ui.mat)
	if c then surface.SetDrawColor(c.r, c.g, c.b, 255 * a) else surface.SetDrawColor(255, 255, 255, 255 * a) end
	local xa, xb, xc, xd = rnd(X0), rnd(X0 + cap), rnd(X0 + W - cap), rnd(X0 + W)
	local ya, yb = rnd(Y0), rnd(Y0 + H)
	surface.DrawTexturedRectUV(xa, ya, xb - xa, yb - ya, p.x / LA, v0, (p.x + capT) / LA, v1)
	if xc > xb then
		surface.DrawTexturedRectUV(xb, ya, xc - xb, yb - ya, (p.x + p.b + 1) / LA, v0, (p.x + p.b + IF.Milieu - 1) / LA, v1)
	end
	surface.DrawTexturedRectUV(xc, ya, xd - xc, yb - ya, (p.x + p.l - capT) / LA, v0, (p.x + p.l) / LA, v1)
end
D.Piece = piece



local function ombresBouton(famille, x, y, w, h, s, p, a)
	a = a or 1
	piece("ombre_" .. famille, x, y + L(9) + L(4) * s - L(6) * p, w, h, ENCRE0, (0.80 + 0.15 * s - 0.35 * p) * a)
	piece("contact_" .. famille, x, y + L(2) * (1 - p) + L(1), w, h, ENCRE0, (0.60 - 0.25 * p) * a)
end
local function levee(s, p) return -L(2) * s * (1 - p) + L(2) * p end


local function focusPiece(famille, x, y, w, h, a)
	piece("lueur_" .. famille, x, y, w, h, SARCELLE, 0.55 * a)
	piece("anneau_" .. famille, x, y, w, h, SARCELLE, a)
end




local function autocollant(x, y, w, h, r, fond, contour, ep, ombre, contourCouleur)
	x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
	r, ep = math.Round(r), math.max(1, math.Round(ep))
	local cc = contourCouleur or ENCRE0
	if ombre and ombre > 0 then draw.RoundedBox(r, x, y + math.Round(ombre), w, h, ENCRE0) end
	draw.RoundedBox(r, x, y, w, h, cc)
	draw.RoundedBox(math.max(0, r - ep), x + ep, y + ep, w - 2 * ep, h - 2 * ep, fond)
end
D.Autocollant = autocollant



local trq = { {}, {}, {}, {} }
local function trait(x1, y1, x2, y2, ep, c)
	local dx, dy = x2 - x1, y2 - y1
	local l = math.sqrt(dx * dx + dy * dy)
	if l < 0.01 then return end
	local nx, ny = -dy / l * ep / 2, dx / l * ep / 2
	trq[1].x, trq[1].y = x1 - nx, y1 - ny
	trq[2].x, trq[2].y = x2 - nx, y2 - ny
	trq[3].x, trq[3].y = x2 + nx, y2 + ny
	trq[4].x, trq[4].y = x1 + nx, y1 + ny
	draw.NoTexture()
	surface.SetDrawColor(c.r, c.g, c.b, c.a or 255)
	surface.DrawPoly(trq)
end
local function point(x, y, r, c)
	draw.RoundedBox(math.Round(r), math.Round(x - r), math.Round(y - r), math.Round(r * 2), math.Round(r * 2), c)
end


local function chevron(cx, cy, taille, sens, c)
	local u = taille / 24
	local ep = 3.4 * u

	local m = sens < 0 and 1 or -1
	local ax, ay = cx + (14.5 - 12) * m * u, cy + (5.5 - 12) * u
	local bx, by = cx + (8 - 12) * m * u, cy
	local dx, dy = cx + (14.5 - 12) * m * u, cy + (18.5 - 12) * u
	trait(ax, ay, bx, by, ep, c)
	trait(bx, by, dx, dy, ep, c)
	point(ax, ay, ep / 2, c)
	point(bx, by, ep / 2, c)
	point(dx, dy, ep / 2, c)
end


local polys = {}
local function imageArrondie(cle, mat, x, y, w, h, r, u0, v0, u1, v1, a)
	local p = polys[cle]
	if not p then p = {} polys[cle] = p end
	local n, SEG = 0, 5
	r = math.min(r, w / 2, h / 2)
	for coin = 0, 3 do
		local ccx = (coin == 0 or coin == 3) and (x + r) or (x + w - r)
		local ccy = coin <= 1 and (y + r) or (y + h - r)
		local depart = (180 + coin * 90) % 360
		for i = 0, SEG do
			local ang = math.rad(depart + 90 * i / SEG)
			local px, py = ccx + math.cos(ang) * r, ccy + math.sin(ang) * r
			n = n + 1
			local v = p[n]
			if not v then v = {} p[n] = v end
			v.x, v.y = px, py
			v.u, v.v = u0 + (px - x) / w * (u1 - u0), v0 + (py - y) / h * (v1 - v0)
		end
	end
	for i = n + 1, #p do p[i] = nil end
	surface.SetMaterial(mat)
	surface.SetDrawColor(255, 255, 255, 255 * (a or 1))
	surface.DrawPoly(p)
end





local etoile = { rot = nil }
local function construireEtoile(cx, cy, re, ri, ep, rot)
	local n = 24
	local pts = {}
	for i = 0, n * 2 - 1 do
		local r = i % 2 == 0 and re or ri
		local a = -math.pi / 2 + i * math.pi / n + math.rad(rot)
		pts[#pts + 1] = { cx + r * math.cos(a), cy + r * math.sin(a) }
	end
	local fan = { { x = cx, y = cy } }
	for _, p in ipairs(pts) do fan[#fan + 1] = { x = p[1], y = p[2] } end
	fan[#fan + 1] = { x = pts[1][1], y = pts[1][2] }

	local ext, int = {}, {}
	local m = #pts
	for i = 1, m do
		local p0, p1, p2 = pts[(i - 2) % m + 1], pts[i], pts[i % m + 1]
		local d1x, d1y = p1[1] - p0[1], p1[2] - p0[2]
		local d2x, d2y = p2[1] - p1[1], p2[2] - p1[2]
		local l1, l2 = math.sqrt(d1x * d1x + d1y * d1y), math.sqrt(d2x * d2x + d2y * d2y)
		local n1x, n1y = d1y / l1, -d1x / l1
		local n2x, n2y = d2y / l2, -d2x / l2
		local bx, by = n1x + n2x, n1y + n2y
		local bl = math.sqrt(bx * bx + by * by)
		bx, by = bx / bl, by / bl
		local cosA = bx * n1x + by * n1y
		local k = (ep / 2) / math.max(cosA, 0.3)
		ext[i] = { p1[1] - bx * k, p1[2] - by * k }
		int[i] = { p1[1] + bx * k, p1[2] + by * k }
	end
	local bande = {}
	for i = 1, m do
		local j = i % m + 1
		bande[i] = { { x = ext[i][1], y = ext[i][2] }, { x = ext[j][1], y = ext[j][2] }, { x = int[j][1], y = int[j][2] }, { x = int[i][1], y = int[i][2] } }
	end
	etoile.fan, etoile.bande, etoile.cle = fan, bande, cx .. "|" .. cy .. "|" .. re .. "|" .. rot
end

local function dessinerEtoile(alpha, rot)
	local cx, cy = XD(1180), Y(470)
	local cle = cx .. "|" .. cy .. "|" .. L(340) .. "|" .. rot
	if etoile.cle ~= cle then construireEtoile(cx, cy, L(340), L(300), math.max(1, 3 * M.k), rot) end
	draw.NoTexture()
	surface.SetDrawColor(34, 201, 190, 0.07 * 255 * alpha)
	surface.DrawPoly(etoile.fan)
	surface.SetDrawColor(127, 232, 220, 0.20 * 255 * alpha)
	for _, q in ipairs(etoile.bande) do surface.DrawPoly(q) end
end

local function radial(mat, cx, cy, w, h, c, a)
	if not mat then return end
	surface.SetMaterial(mat)
	surface.SetDrawColor(c.r, c.g, c.b, a)
	surface.DrawTexturedRect(cx - w / 2, cy - h / 2, w, h)
end


local function couchesFond(a)
	local W, H = M.W, M.H
	surface.SetDrawColor(10, 31, 38, 0.62 * 255 * a)
	surface.DrawRect(0, 0, W, H)
	surface.SetDrawColor(34, 201, 190, 0.10 * 255 * a)
	surface.DrawRect(0, 0, W, H)

	if MAT.vignette then
		local rx, ry = W * 0.85, H * 0.80
		radial(MAT.vignette, W * 0.58, H * 0.45, rx * 2, ry * 2, ENCRE0, 0.85 * 255 * a)
	end
	if MAT.degrade then
		surface.SetMaterial(MAT.degrade)
		surface.SetDrawColor(6, 24, 30, 255 * a)
		surface.DrawTexturedRectUV(0, 0, X(980), H, 0, 0, 1, 1)
	end
end


local function couchesStudio(a, rot)
	radial(MAT.halo, XD(1180), Y(470), L(840), L(840), SARCELLE, 0.34 * 255 * a)
	radial(MAT.cle, XD(1080), Y(330), L(520), L(420), JAUNE, 0.12 * 255 * a)
	dessinerEtoile(a, rot or 0)
	if MAT.sol then
		surface.SetMaterial(MAT.sol)
		surface.SetDrawColor(255, 255, 255, 255 * a)
		surface.DrawTexturedRect(XD(1180) - L(300), Y(1020) - L(55), L(600), L(110))
	end
	radial(MAT.contact, XD(1180), Y(1012), L(260), L(34), ENCRE0, 0.55 * 255 * a)
end




local function enTete(dx, a)
	if a <= 0 then return end
	local y0, h0 = Y(84), L(44)
	local x = X(120) + dx
	if MAT.logo_k then
		surface.SetMaterial(MAT.logo_k)
		surface.SetDrawColor(255, 255, 255, 255 * a)
		surface.DrawTexturedRect(x, y0, L(44), L(44))
	end
	x = x + L(44) + L(14)
	local yT = y0 + (h0 - hauteur("KvnPerso.Gras16")) / 2
	x = texteEspace("MAIRIE DE KAVEN", "KvnPerso.Gras16", x, yT, A(MENTHE, 255 * a), L(4)) - L(4) + L(14)
	draw.RoundedBox(L(3), x, y0 + h0 / 2 - L(2.5), L(5), L(5), A(CREME, 0.35 * 255 * a))
	x = x + L(5) + L(14)
	texteEspace("ÉTAT CIVIL", "KvnPerso.Fort16", x, yT, A(CREME, 0.6 * 255 * a), L(4))
end

local function titre(dx, a)
	if a <= 0 then return end
	local police = "KvnPerso.Titre104"
	local y = Y(150) + (L(118) - hauteur(police)) / 2


	if D.DessinerTitreCuit("creation", X(116) + dx, y, a) then return end
	texteAutocollant("Qui es-tu ?", police, X(116) + dx, y, A(CREME, 255 * a), B(ENCRE0, 255 * a), math.max(1, 5 * M.k), L(8))
end

local SOUS_TITRE = { "Ton nom et ta dégaine, pour toute la ville.", "Pas de pression : nom à la mairie, tenue au vestiaire." }
local SOUS_TITRE_GUICHET = { "Nouveau nom, nouvelle carte.", "" }
local function sousTitre(dx, a)
	if a <= 0 then return end
	local lignes = SOUS_TITRE
	local st = E and E.Etat()
	if st and st.mode == "guichet" then

		if not st.sousTitreGuichet then
			local prix = st.o and st.o.prix or C.Prix
			st.sousTitreGuichet = prix > 0 and (KvnPerso.Argent(prix) .. " prélevés quand tu valides.") or "Gratuit, autant de fois que tu veux."
		end
		SOUS_TITRE_GUICHET[2] = st.sousTitreGuichet
		lignes = SOUS_TITRE_GUICHET
	end
	for i, l in ipairs(lignes) do
		texteLigne(l, "KvnPerso.Moyen26", X(120) + dx, Y(282) + (i - 1) * L(36), L(36), A(CREME, 0.82 * 255 * a))
	end
end

local function etiquettesChamps(dx, a)
	if a <= 0 then return end
	texteLigne("Prénom", "KvnPerso.Fort22", X(120) + dx, Y(404), L(28), A(CREME, 0.88 * 255 * a))
	texteLigne("Nom", "KvnPerso.Fort22", X(436) + dx, Y(404), L(28), A(CREME, 0.88 * 255 * a))
	texteLigne("au hasard", "KvnPerso.Fort15", X(792) + dx, Y(534), L(20), A(CREME, 0.6 * 255 * a), 1)
end

local function etiquetteTenue(dx, a)
	if a <= 0 then return end
	texteLigne("Tenue", "KvnPerso.Fort22", X(120) + dx, Y(586), L(28), A(CREME, 0.88 * 255 * a))
end



local OUV = {
	fond = { 0, 0.40 }, studio = { 0.15, 0.50 }, perso = { 0.25, 0.50 }, entete = { 0.15, 0.32 }, sous = { 0.22, 0.32 },
	champs = { 0.29, 0.32 }, tenue = { 0.36, 0.32 }, bande = { 0.43, 0.32 }, bouton = { 0.50, 0.32 }, carte = { 0.55, 0.45 },
	cuisson = 1.0,
}
D.OUV = OUV
local function prog(t, cle) local o = OUV[cle] return c01((t - o[1]) / o[2]) end
local function glisse(t, cle)
	local u = outCubic(prog(t, cle))
	return -L(24) * (1 - u), u
end


function D.Statique()
	couchesFond(1)
	couchesStudio(1, 0)
	enTete(0, 1)
	titre(0, 1)
	sousTitre(0, 1)
	etiquettesChamps(0, 1)
	etiquetteTenue(0, 1)
end



local function zone(id, x, y, w, h, action, curseur) E.Zone(id, x, y, w, h, action, curseur) end
local function survole(id) return E.Survol() == id end


local function anim(st, cle, cible, dureeMonte, dureeDescend)
	local a = st.anims
	if not a then a = {} st.anims = a end
	local v = a[cle]
	if v == nil then v = cible end
	local dt = math.min(RealFrameTime(), 0.1)
	if v < cible then v = math.min(cible, v + dt / math.max(dureeMonte, 0.001))
	elseif v > cible then v = math.max(cible, v - dt / math.max(dureeDescend or dureeMonte, 0.001)) end
	a[cle] = v
	return v
end


local function etatBouton(st, id, actif)
	local s = anim(st, "s" .. id, (actif and survole(id)) and 1 or 0, 0.12)
	local p = anim(st, "p" .. id, (actif and E.Appuye() == id) and 1 or 0, 0.08)
	return outCubic(s), outCubic(p)
end

local function faceBouton(s, p, o)
	local dy = -2 * M.k * s * (1 - p) + (o - 2) * M.k * p
	local ombre = o * M.k + 2 * M.k * s * (1 - p) - (o - 2) * M.k * p
	return dy, math.max(2 * M.k, ombre)
end

local function anneau(x, y, w, h, r, c, a)
	if a <= 0.004 then return end
	draw.RoundedBox(math.Round(r), math.Round(x - L(8)), math.Round(y - L(8)), math.Round(w + L(16)), math.Round(h + L(16)), A(c, 255 * a))
end

local function melange(c1, c2, u, dest)
	dest.r = Lerp(u, c1.r, c2.r)
	dest.g = Lerp(u, c1.g, c2.g)
	dest.b = Lerp(u, c1.b, c2.b)
	dest.a = 255
	return dest
end
local tmpC1, tmpC2 = Color(0, 0, 0), Color(0, 0, 0)


local function pastille(cx, cy, echelle)
	if echelle <= 0.01 then return end
	local r = L(14) * echelle
	if UI() then
		piece("ombre_rond", cx - r, cy - r + L(1.5) * echelle, 2 * r, 2 * r, ENCRE0, 0.7)
		piece("vert", cx - r, cy - r, 2 * r, 2 * r, nil, 1)
	else
		point(cx, cy, r, ENCRE0)
		point(cx, cy, r - Ep(3) * echelle, VERT)
	end
	local u = L(16) / 24 * echelle
	local ep = math.max(1, 4 * u)
	local x0, y0 = cx - 12 * u, cy - 12 * u
	trait(x0 + 5.5 * u, y0 + 12.5 * u, x0 + 9.7 * u, y0 + 16.7 * u, ep, ENCRE2)
	trait(x0 + 9.7 * u, y0 + 16.7 * u, x0 + 18.5 * u, y0 + 7.8 * u, ep, ENCRE2)
	point(x0 + 5.5 * u, y0 + 12.5 * u, ep / 2, ENCRE2)
	point(x0 + 9.7 * u, y0 + 16.7 * u, ep / 2, ENCRE2)
	point(x0 + 18.5 * u, y0 + 7.8 * u, ep / 2, ENCRE2)
end


local PLACEHOLDER = { prenom = "Ex. Hugo", nom = "Ex. Delmas" }
local function champ(st, cle, x, dx, a)
	local y, w, h = Y(440), L(300), L(80)
	local tr = st.tremble[cle]
	if tr then
		local t = RealTime() - tr
		if t < 0.4 then dx = dx + L(7) * math.exp(-9 * t) * math.sin(48 * t) end
	end
	x = x + dx
	local focus = st.focus == cle
	local fo = outCubic(anim(st, "focus" .. cle, focus and 1 or 0, 0.15))
	local ro = outCubic(anim(st, "rouge" .. cle, E.Rouge(cle) and 1 or 0, 0.15))
	local va = anim(st, "valide" .. cle, st.valide[cle] and 1 or 0, 0.22, 0.12)
	surface.SetAlphaMultiplier(a)
	if UI() then

		piece("lueur_champ", x, y, w, h, SARCELLE, 0.50 * fo * (1 - ro))
		piece("lueur_champ", x, y, w, h, CORAIL, 0.50 * ro)
		piece("ombre_champ", x, y + L(10), w, h, ENCRE0, 0.80)
		piece("contact_champ", x, y + L(2), w, h, ENCRE0, 0.60)
		piece("champ", x, y, w, h, nil, 1)
		piece("anneau_champ", x, y, w, h, SARCELLE, fo * (1 - ro))
		piece("anneau_champ", x, y, w, h, CORAIL, ro)
	else
		anneau(x, y, w, h, L(28), SARCELLE, 0.32 * fo * (1 - ro))
		anneau(x, y, w, h, L(28), CORAIL, 0.30 * ro)
		local contour = melange(ENCRE0, SARCELLE, fo, tmpC1)
		contour = melange(contour, CORAIL, ro, tmpC2)
		autocollant(x, y, w, h, L(20), CREME, ENCRE0, Ep(5), L(7), contour)
	end

	local echelle = st.valide[cle] and outBack(va, 2.4) or outCubic(va)
	pastille(x + L(253) + L(14), y + L(26) + L(14), echelle)
	local t = E.Champs()[cle]
	local police = "KvnPerso.Champ"
	local hp = hauteur(police)
	local margeDroite = va > 0.01 and L(64) or L(29)
	if IsValid(t) then
		t:SetPos(math.Round(x + L(29)), math.Round(y + (h - hp) / 2))
		t:SetSize(math.Round(w - L(29) - margeDroite), math.Round(hp))
		t:SetAlpha(255 * a)
		if not t:IsVisible() then t:SetVisible(true) end
	end
	if st[cle] == "" and not (IsValid(t) and t:GetValue() ~= "") then

		texte(PLACEHOLDER[cle], police, x + L(29), y + (h - hp) / 2, A(ENCRE2, (UI() and 0.52 or 0.38) * 255))
	end

	if focus and IsValid(t) and (RealTime() - (st.frappe[cle] or 0) < 0.53 or (RealTime() % 1.06) < 0.53) then
		local valeur = t:GetValue()
		local n = math.min(t:GetCaretPos(), R.Longueur(valeur))
		local avant = n > 0 and table.concat(R.Caracteres(valeur), "", 1, n) or ""
		local cx = x + L(28) + (avant ~= "" and largeur(avant, police) or 0)
		draw.RoundedBox(math.max(1, L(2)), math.Round(cx), math.Round(y + L(22)), math.max(2, L(3)), L(36), ENCRE2)
	end
	surface.SetAlphaMultiplier(1)
	zone("champ_" .. cle, x, y, w, h, function()
		if IsValid(t) then t:RequestFocus() t:SetCaretPos(R.Longueur(t:GetValue())) end
	end, "beam")
end


local function messageRefus(st, dx, a)
	local m = (st.affiche and st.affiche.message) or st.refus
	if not m then return end

	local enRetape = st.affiche and st.affiche.message and not (E.Rouge("prenom") or E.Rouge("nom")) and not st.refus
	local f = anim(st, "message", enRetape and 0 or 1, 0.15)
	local u = outCubic((RealTime() - (st.messageT or 0)) / 0.18)
	local alpha = a * f * u
	if alpha <= 0.01 then return end
	local x, y = X(120) + dx, Y(538) - L(8) * (1 - u)
	surface.SetAlphaMultiplier(alpha)
	local cy = y + L(13)
	if UI() then piece("corail", x, cy - L(12), L(24), L(24), nil, 1) else point(x + L(12), cy, L(12), CORAIL) end
	local k = L(24) / 24
	trait(x + 12 * k, cy - 12 * k + 5.2 * k, x + 12 * k, cy - 12 * k + 13.4 * k, 4 * k * 15 / 24, ENCRE2)
	point(x + 12 * k, cy - 12 * k + 18.6 * k, 2.3 * k * 15 / 24 * 1.4, ENCRE2)
	texteLigne(m, "KvnPerso.Fort20", x + L(24) + L(10), y, L(26), CORAIL)
	surface.SetAlphaMultiplier(1)
end


local DE_POINTS = { { 8.4, 8.4 }, { 15.6, 8.4 }, { 12, 12 }, { 8.4, 15.6 }, { 15.6, 15.6 } }
local function de(st, dx, a)
	local x, y, w = X(752) + dx, Y(440), L(80)
	local s, p = etatBouton(st, "de", st.phase == "saisie")
	local dy, ombre = faceBouton(s, p, 7)
	local nav = st.focusNav == "de"
	local jaune = math.max(s, nav and 1 or 0)
	surface.SetAlphaMultiplier(a)
	local fond = melange(CREME, JAUNE, jaune, tmpC1)
	if UI() then
		dy = levee(s, p)
		if nav then focusPiece("champ", x, y + dy, w, w, 1) end
		ombresBouton("champ", x, y + dy, w, w, s, p)
		piece("creme", x, y + dy, w, w, nil, 1)
		piece("jaune_de", x, y + dy, w, w, nil, jaune)
	else
		if nav then anneau(x, y + dy, w, w, L(28), SARCELLE, 0.32) end
		autocollant(x, y + dy, w, w, L(20), fond, ENCRE0, Ep(5), ombre)
	end
	local cx, cy = x + w / 2, y + dy + w / 2
	local rot = (st.de and st.de.debut) and 360 * outCubic((RealTime() - st.de.debut) / 0.4) or 0
	local m = Matrix()
	m:Translate(Vector(cx, cy, 0))
	m:Rotate(Angle(0, rot, 0))
	m:Translate(Vector(-cx, -cy, 0))
	cam.PushModelMatrix(m, true)
	local u = L(38) / 24
	local cote = 17.2 * u
	local ep = math.max(1, 2.6 * u)
	draw.RoundedBox(math.Round(4.2 * u + ep / 2), math.Round(cx - cote / 2 - ep / 2), math.Round(cy - cote / 2 - ep / 2), math.Round(cote + ep), math.Round(cote + ep), ENCRE2)
	draw.RoundedBox(math.Round(math.max(0, 4.2 * u - ep / 2)), math.Round(cx - cote / 2 + ep / 2), math.Round(cy - cote / 2 + ep / 2), math.Round(cote - ep), math.Round(cote - ep), fond)
	for _, q in ipairs(DE_POINTS) do point(cx + (q[1] - 12) * u, cy + (q[2] - 12) * u, 1.7 * u, ENCRE2) end
	cam.PopModelMatrix()
	surface.SetAlphaMultiplier(1)
	zone("de", x, y, w, w, function() E.Hasard() end, "hand")
end



local NOTE_TENUE = "Se change au vestiaire, gratuitement."
local function compteur(st, dx, a)
	if st.mode == "guichet" then
		texteLigne(NOTE_TENUE, "KvnPerso.Moyen17", X(832) + dx, Y(586), L(28), A(CREME, 0.6 * 255 * a), 2)
		return
	end
	local liste = C.Modeles[st.sexe]
	local police = "KvnPerso.Titre24"
	local y = Y(586) + (L(28) - hauteur(police)) / 2
	local total = " / " .. #liste
	local droite = X(832) + dx
	local lt = largeur(total, police)
	texte(total, police, droite - lt, y, A(CREME, 0.45 * 255 * a))
	texte(tostring(st.choix[st.sexe]), police, droite - lt, y, A(CREME, 255 * a), 2)
end


local function bascule(st, dx, a)

	if #(C.Modeles.F or {}) == 0 then return end
	local verrou = st.mode == "guichet"
	if verrou then a = a * 0.4 end
	local x, y, w, h = X(120) + dx, Y(626), L(300), L(60)
	surface.SetAlphaMultiplier(a)
	local avecUI = UI()
	local pos = outCubic(anim(st, "pastille", st.sexe == "F" and 1 or 0, 0.2))
	local x0, py = x + Ep(4) + L(5), y + Ep(4) + L(5)
	if avecUI then

		piece("piste", x, y, w, h, nil, 1)
		piece("ombre_pastille", x0 + pos * L(141), py + L(3), L(141), L(42), ENCRE0, 0.85)
		piece("pastille", x0 + pos * L(141), py, L(141), L(42), nil, 1)
	else
		autocollant(x, y, w, h, L(30), ENCRE2, ENCRE0, Ep(4), L(6))
		autocollant(x0 + pos * L(141), py, L(141), L(42), L(21), SARCELLE, ENCRE0, Ep(3), 0)
	end
	for i, sexe in ipairs({ "M", "F" }) do
		local bx = x0 + (i - 1) * L(141)
		local id = sexe == "M" and "homme" or "femme"
		if st.focusNav == id then
			if avecUI then focusPiece("pastille", bx, py, L(141), L(42), 1) else anneau(bx, py, L(141), L(42), L(29), SARCELLE, 0.32) end
		end
		local nom = sexe == "M" and "Homme" or "Femme"
		if st.sexe == sexe then
			texte(nom, "KvnPerso.Gras21", bx + L(70.5), py + (L(42) - hauteur("KvnPerso.Gras21")) / 2, ENCRE2, 1)
		else
			texte(nom, "KvnPerso.Fort21", bx + L(70.5), py + (L(42) - hauteur("KvnPerso.Fort21")) / 2, A(CREME, (survole(id) and not verrou and 1 or 0.7) * 255), 1)
		end
		zone(id, bx, py, L(141), L(42), function() E.ChoisirSexe(sexe) end, verrou and "arrow" or "hand")
	end
	surface.SetAlphaMultiplier(1)
end



local function bande(st, dx, a)
	local verrou = st.mode == "guichet"
	if verrou then a = a * 0.4 end
	local liste = C.Modeles[st.sexe]
	local choisi = st.choix[st.sexe]
	local yc = Y(766)
	local avecUI = UI()
	surface.SetAlphaMultiplier(a)
	for _, sens in ipairs({ -1, 1 }) do
		local id = sens < 0 and "gauche" or "droite"
		local fx = (sens < 0 and X(120) or X(744)) + dx
		local possible = not verrou and ((sens < 0 and choisi > 1) or (sens > 0 and choisi < #liste))
		local s, p = etatBouton(st, id, possible)
		local dy, ombre = faceBouton(s, p, 5)
		local nav = st.focusNav == id
		if avecUI then

			dy = possible and levee(s, p) or 0
			local fy = yc - L(32) + dy
			if nav then focusPiece("fleche", fx, fy, L(64), L(64), 1) end
			if possible then
				ombresBouton("fleche", fx, fy, L(64), L(64), s, p)
				piece("creme_fleche", fx, fy, L(64), L(64), nil, 1)
				piece("jaune_fleche", fx, fy, L(64), L(64), nil, math.max(s, nav and 1 or 0))
			else
				piece("verre_fleche", fx, fy, L(64), L(64), nil, 1)
			end
			chevron(fx + L(32), yc + dy, L(28), sens, possible and ENCRE2 or A(CREME, 0.22 * 255))
		else
			if nav then anneau(fx, yc - L(32) + dy, L(64), L(64), L(40), SARCELLE, 0.32) end
			autocollant(fx, yc - L(32) + dy, L(64), L(64), L(32), melange(CREME, JAUNE, math.max(s, nav and 1 or 0), tmpC1), ENCRE0, Ep(4), ombre)
			chevron(fx + L(32), yc + dy, L(28), sens, possible and ENCRE2 or A(ENCRE2, 90))
		end
		zone(id, fx, yc - L(32), L(64), L(64), function() E.ChoisirModele(choisi + sens) end, possible and "hand" or "arrow")
	end
	local defil = choisi
	local ba = st.bandeAnim
	if ba then
		local u = outCubic((RealTime() - ba.t) / 0.22)
		defil = Lerp(u, ba.de, ba.vers)
		if u >= 1 then st.bandeAnim = nil end
	end
	local pas = L(96) + L(12)
	local centre = X(200) + dx + 2 * pas + L(54)
	if st.focusNav == "vignettes" and not avecUI then anneau(centre - L(54), yc - L(58), L(108), L(108), L(28), SARCELLE, 0.32) end
	zone("vignettes", X(200) + dx, yc - L(58), 4 * pas + L(108), L(116), nil, verrou and "arrow" or "hand")

	render.SetScissorRect(X(190) + math.Round(dx), yc - L(100), X(734) + math.Round(dx), yc + L(100), true)
	local base = math.floor(defil + 0.5)
	for k = -3, 3 do
		local i = base + k
		if i >= 1 and i <= #liste then
			local ecart = i - defil
			local dist = math.abs(ecart)
			local sel = i == choisi
			local g = 1
			if sel and st.bandeGrandit then g = outBack((RealTime() - st.bandeGrandit) / 0.22, 1.6) end
			local taille = sel and Lerp(g, L(96), L(108)) or L(96)
			local vx = centre + ecart * pas
			if dist <= 2.6 then
				local alpha = sel and 1 or (dist <= 1.5 and 0.60 or 0.38)
				local monte = sel and L(4) * g or 0
				local bx, by = vx - taille / 2, yc - taille / 2 - monte
				local r = sel and L(20) or L(18)
				surface.SetAlphaMultiplier(a * alpha)
				if avecUI then


					local fam = sel and "vignette_choisie" or "vignette"
					if sel then piece("lueur_vignette", bx, by, taille, taille, SARCELLE, (st.focusNav == "vignettes" and 0.75 or 0.45) * g) end
					piece("ombre_" .. fam, bx, by + L(8) + monte, taille, taille, ENCRE0, 0.85)
					local u0, v0, u1, v1, matV = Sc.Vignette(st.sexe, i, dist < 3)
					if u0 then
						imageArrondie("v" .. k, matV or Sc.MatAtlas(), bx, by, taille, taille, r, u0, v0, u1, v1, 1)
					else
						draw.RoundedBox(math.Round(r), math.Round(bx), math.Round(by), math.Round(taille), math.Round(taille), ENCRE1)
					end
					piece("cadre_" .. fam, bx, by, taille, taille, nil, 1)
					if sel then piece("anneau_vignette", bx, by, taille, taille, SARCELLE, g) end
				else
					if sel then
						draw.RoundedBox(math.Round(r + L(5)), math.Round(bx - L(5)), math.Round(by - L(5) + L(7)), math.Round(taille + L(10)), math.Round(taille + L(10)), ENCRE0)
						draw.RoundedBox(math.Round(r + L(5)), math.Round(bx - L(5)), math.Round(by - L(5)), math.Round(taille + L(10)), math.Round(taille + L(10)), A(SARCELLE, 0.25 * 255))
					end
					local ep = sel and Ep(5) or Ep(4)
					draw.RoundedBox(math.Round(r), math.Round(bx), math.Round(by), math.Round(taille), math.Round(taille), sel and SARCELLE or ENCRE0)
					local u0, v0, u1, v1, matV = Sc.Vignette(st.sexe, i, dist < 3)
					if u0 then
						imageArrondie("v" .. k, matV or Sc.MatAtlas(), bx + ep, by + ep, taille - 2 * ep, taille - 2 * ep, math.max(0, r - ep), u0, v0, u1, v1, 1)
					else
						draw.RoundedBox(math.Round(math.max(0, r - ep)), math.Round(bx + ep), math.Round(by + ep), math.Round(taille - 2 * ep), math.Round(taille - 2 * ep), ENCRE1)
					end
				end
				zone("vignette" .. i, bx, by, taille, taille, function() E.ChoisirModele(i) end, verrou and "arrow" or "hand")
			end
		end
	end
	render.SetScissorRect(0, 0, 0, 0, false)
	surface.SetAlphaMultiplier(1)
end


local function toucheEntree(xDroite, cy, a)
	local police = "KvnPerso.Gras15"
	local lt = largeur("Entrée", police)
	local w, h = lt + L(24), L(34)
	local x, y = xDroite - w, cy - h / 2
	if UI() then

		piece("touche", x, y, w, h, nil, a)
	else
		draw.RoundedBox(L(10), math.Round(x), math.Round(y), math.Round(w), math.Round(h), A(ENCRE2, 0.35 * 255 * a))
		draw.RoundedBox(math.max(0, L(10) - Ep(2)), math.Round(x + Ep(2)), math.Round(y + Ep(2)), math.Round(w - 2 * Ep(2)), math.Round(h - 2 * Ep(2)), A(JAUNE, 255 * a))
		draw.RoundedBox(math.max(0, L(10) - Ep(2)), math.Round(x + Ep(2)), math.Round(y + Ep(2)), math.Round(w - 2 * Ep(2)), math.Round(h - 2 * Ep(2)), A(ENCRE2, 0.10 * 255 * a))
	end
	texte("Entrée", police, x + w / 2, y + (h - hauteur(police)) / 2, A(ENCRE2, 255 * a), 1)
end


local JAUNE_SURVOL = Color(255, 218, 128)
local function boutonPrincipal(st, id, libelle, x, y, w, h, actif, apparition, action)
	local s, p = etatBouton(st, id, actif)
	local dy, ombre = faceBouton(s, p, 8)
	local av = outCubic(anim(st, "actif" .. id, actif and 1 or 0, 0.24))
	local echelle = 1
	local saut = st["saut" .. id]
	if saut then
		local t = (RealTime() - saut) / 0.26
		if t < 1 then echelle = t < 0.35 and (1 + 0.05 * outCubic(t / 0.35)) or (1.05 - 0.05 * outBack((t - 0.35) / 0.65, 2)) end
	end

	if apparition then echelle = echelle * Lerp(outBack(apparition, 2), 0.8, 1) end
	local cx, cy = x + w / 2, y + h / 2
	local m = Matrix()
	m:Translate(Vector(cx, cy, 0))
	m:Scale(Vector(echelle, echelle, 1))
	m:Translate(Vector(-cx, -cy, 0))
	cam.PushModelMatrix(m, true)
	local avecUI = UI()
	if avecUI then

		dy = actif and levee(s, p) or 0
		if st.focusNav == id then focusPiece("bouton", x, y + dy, w, h, 1) end
		piece("verre", x, y + dy, w, h, nil, 1 - av)
		ombresBouton("bouton", x, y + dy, w, h, s, p, av)
		piece("lueur_bouton", x, y + dy + L(8), w, h, JAUNE, (0.14 + 0.10 * s) * av)
		piece("jaune", x, y + dy, w, h, nil, av)
	else
		if st.focusNav == id then anneau(x, y + dy, w, h, L(34), SARCELLE, 0.32) end
		local fond = melange(PISTE, JAUNE, av, tmpC1)
		if s > 0 and actif then fond = melange(fond, JAUNE_SURVOL, s, tmpC2) end
		autocollant(x, y + dy, w, h, L(26), fond, ENCRE0, Ep(5), ombre)
	end
	local police = "KvnPerso.Titre40"
	local ty = y + dy + (h - hauteur(police)) / 2
	local centre = x + w / 2 - largeur(libelle, police) / 2
	local gauche = x + L(34)
	local tc = melange(CREME, ENCRE2, av, tmpC2)

	tc.a = Lerp(av, (avecUI and 0.2 or 0.32) * 255, 255)
	texte(libelle, police, Lerp(av, centre, gauche), ty, tc)
	if av > 0.01 then toucheEntree(x + w - L(22), y + dy + h / 2, av) end
	cam.PopModelMatrix()
	zone(id, x, y, w, h, action, actif and "hand" or "no")
end




local function largeurBouton(libelle, base)
	local lt = largeur(libelle, "KvnPerso.Titre40")
	local lc = largeur("Entrée", "KvnPerso.Gras15") + L(24)
	return math.max(base, L(34) + lt + L(28) + lc + L(22))
end
D.LargeurBouton = largeurBouton

local function bouton(st, dx, a)
	local libelle = st.libelleValider
	if not libelle then
		local prix = st.o and st.o.prix or C.Prix
		libelle = st.mode == "guichet" and (prix > 0 and ("Valider · " .. KvnPerso.Argent(prix)) or "Valider") or "C'est moi"
		st.libelleValider = libelle
	end
	local x, y, w, h = X(120) + dx, Y(880), largeurBouton(libelle, L(400)), L(96)
	local possible = E.PeutValider()

	local envoi = st.phase == "revelation" or st.phase == "fin"
	if possible and st.boutonActif and st.sautvalider ~= st.boutonActif then st.sautvalider = st.boutonActif end
	surface.SetAlphaMultiplier(a)
	boutonPrincipal(st, "valider", libelle, x, y, w, h, possible or envoi, nil, function() E.Valider() end)
	local aide = E.AideBouton()
	local fa = anim(st, "aide", (aide and not possible and not envoi) and 1 or 0, 0.15)
	if aide and fa > 0.01 then
		st.derniereAide = aide
	end
	if fa > 0.01 and st.derniereAide then
		texteLigne(st.derniereAide, "KvnPerso.Fort19", x, Y(992), L(24), A(CREME, 0.6 * 255 * fa))
	end
	surface.SetAlphaMultiplier(1)
end


local function arc(cx, cy, r, a0, a1, ep, c)
	local n = 8
	for i = 0, n - 1 do
		local p0 = math.rad(a0 + (a1 - a0) * i / n)
		local p1 = math.rad(a0 + (a1 - a0) * (i + 1) / n)
		trait(cx + math.cos(p0) * r, cy + math.sin(p0) * r, cx + math.cos(p1) * r, cy + math.sin(p1) * r, ep, c)
	end
end
local function aideRotation(st, a)
	if Sc.AFaitTourner() and not st.rotationVue then st.rotationVue = RealTime() end
	local f = st.rotationVue and (1 - c01((RealTime() - st.rotationVue) / 0.3)) or 1
	a = a * f
	if a <= 0.01 then return end
	local tx = "Glisse sur ton perso pour le faire tourner"
	local police = "KvnPerso.Fort17"
	local lt = largeur(tx, police)
	local x0 = XD(1180) - (L(20) + L(10) + lt) / 2
	local y0 = Y(1026)
	local c = A(CREME, 0.55 * 255 * a)
	local u = L(20) / 24
	local cx, cy = x0 + 12 * u, y0 + L(11)
	local ep = math.max(1, 2.4 * u)
	arc(cx, cy, 7.5 * u, 180, 315, ep, c)
	arc(cx, cy, 7.5 * u, 0, 135, ep, c)
	trait(cx + 5.8 * u, cy - 8.8 * u, cx + 5.8 * u, cy - 4.9 * u, ep, c)
	trait(cx + 5.8 * u, cy - 4.9 * u, cx + 1.9 * u, cy - 4.9 * u, ep, c)
	trait(cx - 5.8 * u, cy + 8.8 * u, cx - 5.8 * u, cy + 4.9 * u, ep, c)
	trait(cx - 5.8 * u, cy + 4.9 * u, cx - 1.9 * u, cy + 4.9 * u, ep, c)
	texteLigne(tx, police, x0 + L(20) + L(10), y0, L(22), c)
end





local function ombresCarte(cx, cy, w, rot, a, finale)
	local k = w / L(384)
	local d1, a1, d2, a2 = L(22) * k, 0.6, L(6) * k, 0.45
	if finale then
		local s = w / 899
		d1, a1, d2, a2 = 40 * s, 0.65, 12 * s, 0.5
	end
	if MAT.ombre44 then
		surface.SetMaterial(MAT.ombre44)
		surface.SetDrawColor(6, 24, 30, a1 * 255 * a)
		surface.DrawPoly(K.Quad(cx, cy + d1, L(560) * k, L(418) * k, rot, 1, 1))
	end
	if MAT.ombre12 then
		surface.SetMaterial(MAT.ombre12)
		surface.SetDrawColor(6, 24, 30, a2 * 255 * a)
		surface.DrawPoly(K.Quad(cx, cy + d2, L(432) * k, L(290) * k, rot, 1, 1))
	end
end


local function carteUnie(cx, cy, w, h, rot, a)
	draw.NoTexture()
	surface.SetDrawColor(226, 232, 240, 255 * a)
	surface.DrawPoly(K.Quad(cx, cy, w, h, rot, 1, 1))
end



local function carte(st, a)
	if K.Disponible() and not K.Pret() then return end
	st.carteT = st.carteT or math.max(RealTime(), (st.decorT or RealTime()) + OUV.carte[1])
	local p = c01((RealTime() - st.carteT) / OUV.carte[2])
	if p <= 0 then return end
	local u = outBack(p, 1.4)
	local w = L(384)
	local cx, cy = XD(1500) + L(60) * (1 - outCubic(p)), Y(780)
	local rot = Lerp(u, -12, -5)
	if st.frappeCarte then
		local f = (RealTime() - st.frappeCarte) / 0.16
		if f < 1 then cy = cy - L(3) * outCubic(1 - math.abs(f * 2 - 1)) end
	end

	local r = st.phase == "retour" and st.retourPose
	if r then
		local v = inOutCubic((RealTime() - st.tPhase) / 0.4)
		cx, cy, w, rot = Lerp(v, r[1], cx), Lerp(v, r[2], cy), Lerp(v, r[3], w), Lerp(v, r[4], rot)
	end
	local alpha = c01(p * 1.6)
	texteEspace("TA CARTE", "KvnPerso.Gras14", XD(1316), Y(604) + (L(18) - hauteur("KvnPerso.Gras14")) / 2, A(MENTHE, 255 * alpha * a), L(3))
	ombresCarte(cx, cy, w, rot, alpha)
	if not K.Dessiner(cx, cy, w, rot, alpha) then carteUnie(cx, cy, w, w * K.H / K.L, rot, alpha) end
	texteLigne("Date et lieu de naissance : tirés au sort à l'impression.", "KvnPerso.Moyen17", XD(1320), Y(928), L(23), A(CREME, 0.58 * 255 * alpha * a))
end



local CHAUD = Color(255, 236, 190)

local function fondRevelation(W, H, tr)
	Sc.DessinerDecor(1, true)
	local af = outCubic(math.min(tr, 0.4) / 0.4)
	surface.SetDrawColor(10, 31, 38, 0.62 * 255)
	surface.DrawRect(0, 0, W, H)

	surface.SetDrawColor(10, 31, 38, 0.474 * 255 * af)
	surface.DrawRect(0, 0, W, H)
	surface.SetDrawColor(34, 201, 190, 0.10 * 255)
	surface.DrawRect(0, 0, W, H)
	radial(MAT.halo, W / 2, Y(500), L(1300), L(820), SARCELLE, 0.24 * 255 * af)
	radial(MAT.cle, W / 2, Y(428), L(1100), L(720), CHAUD, 0.12 * 255 * af)
	radial(MAT.vignette_rev, W / 2, Y(497), W * 1.6, H * 1.6, ENCRE0, 0.85 * 255 * af)
end



function D.Ecran(st, W, H)
	E = E or KvnPerso.Ecran
	if not st then return end
	E.ViderZones()
	if not Sc.DecorPret() then return end
	local maintenant = RealTime()
	local t = maintenant - (st.decorT or maintenant)
	local ph = st.phase
	local rev = ph == "revelation" or ph == "fin"
	local tr = rev and (maintenant - st.tRev) or 0

	local reste = 1
	if rev then reste = 1 - outCubic(tr / 0.25)
	elseif ph == "retour" then reste = outCubic((maintenant - st.tPhase) / 0.25) end

	local aFond = outCubic(prog(t, "fond"))
	local cuit = Sc.DecorCuit()
	if reste < 1 then
		fondRevelation(W, H, rev and tr or 0.4)
		if cuit and reste > 0.004 then Sc.DessinerDecor(reste) end
	else
		Sc.DessinerDecor(st.relais and aFond or 1)
	end
	if not cuit and reste > 0.004 then
		couchesFond(aFond * reste)
		local ps = outCubic(prog(t, "studio"))
		couchesStudio(ps * reste, 6 * (1 - ps))
	end

	local pp = outCubic(prog(t, "perso")) * reste
	if pp > 0.01 then
		Sc.DessinerPerso(pp, Lerp(outCubic(prog(t, "perso")), 0.96, 1))
		aideRotation(st, pp)
	elseif rev and tr >= 0.25 and not st.persoRetire then

		st.persoRetire = true
		Sc.RetirerPerso()
	end

	if reste > 0.01 then
		local dxT, aT = glisse(t, "entete")
		local dxS, aS = glisse(t, "sous")
		local dxC, aC = glisse(t, "champs")
		local dxN, aN = glisse(t, "tenue")
		local dxB, aB = glisse(t, "bande")
		local dxV, aV = glisse(t, "bouton")
		if not cuit then
			enTete(dxT, aT * reste)
			titre(dxT, aT * reste)
			sousTitre(dxS, aS * reste)
			etiquettesChamps(dxC, aC * reste)
			etiquetteTenue(dxN, aN * reste)
		end
		champ(st, "prenom", X(120), dxC, aC * reste)
		champ(st, "nom", X(436), dxC, aC * reste)
		de(st, dxC, aC * reste)
		messageRefus(st, dxC, aC * reste)
		compteur(st, dxN, aN * reste)
		bascule(st, dxN, aN * reste)
		bande(st, dxB, aB * reste)
		bouton(st, dxV, aV * reste)
	else
		for _, c in pairs(E.Champs()) do if IsValid(c) and c:IsVisible() then c:SetVisible(false) end end
	end

	if rev then D.Revelation(st, W, H, tr) else carte(st, reste) end

	if not cuit and t >= OUV.cuisson and not rev then st.cuire = true end
	E.MajCurseur()
end



local GRAD_HAUT = Material("gui/gradient_up")
local GRAD_BAS = Material("gui/gradient_down")
local function inCubic(x) x = c01(x) return x * x * x end


local GOUTTES = {}
for i, g in ipairs({ { 12, 150, 10 }, { 58, 205, 7 }, { 101, 128, 12 }, { 147, 176, 6 }, { 196, 214, 9 }, { 238, 140, 5 }, { 284, 190, 11 }, { 331, 122, 8 } }) do
	GOUTTES[i] = { math.cos(math.rad(g[1])), math.sin(math.rad(g[1])), g[2], g[3] }
end

local ONDES = { { 115, 210, 6, 2, ENCRE_TAMPON, 0.45 }, { 150, 260, 3, 3, MENTHE, 0.25 } }


local COS48, SIN48 = {}, {}
for i = 0, 48 do COS48[i], SIN48[i] = math.cos(i / 48 * math.pi * 2), math.sin(i / 48 * math.pi * 2) end
local anq = { {}, {}, {}, {} }
local function anneau48(x, y, r, ep, c)
	if c.a <= 0.5 then return end
	draw.NoTexture()
	surface.SetDrawColor(c.r, c.g, c.b, c.a)
	local ro, ri = r + ep / 2, math.max(0, r - ep / 2)
	for i = 0, 47 do
		anq[1].x, anq[1].y = x + COS48[i] * ro, y + SIN48[i] * ro
		anq[2].x, anq[2].y = x + COS48[i + 1] * ro, y + SIN48[i + 1] * ro
		anq[3].x, anq[3].y = x + COS48[i + 1] * ri, y + SIN48[i + 1] * ri
		anq[4].x, anq[4].y = x + COS48[i] * ri, y + SIN48[i] * ri
		surface.DrawPoly(anq)
	end
end


local function ligneY(n) return K.LIGNES[math.Clamp(n, 1, #K.LIGNES)][4] + 2 end



local function poseVol(W, tr)
	local T = E.T
	local v = c01(tr / T.vol)
	local p = inOutCubic(v)
	local cx = Lerp(p, XD(1500), W / 2)
	local cy = Lerp(p, Y(780), Y(500))
	local w = Lerp(p, L(384), L(899) * 1.02)
	if tr > T.vol then w = L(899) * Lerp(outCubic((tr - T.vol) / 0.1), 1.02, 1) end
	local rot = Lerp(outCubic(v), -5, 0)
	local tour = math.cos(inOutCubic(v) * math.pi * 2)
	return cx, cy, w, rot, tour
end



local function faceCarte(cx, cy, w, rot, tour, a, tp)
	local h = w * K.H / K.L
	local wx = w * math.abs(tour)
	if wx < 0.5 or a <= 0.004 then return end
	if tour < 0 then
		if not K.Dessiner(cx, cy, w, rot, a, wx, "verso") then carteUnie(cx, cy, wx, h, rot, a) end
		return
	end
	local T = E.T
	if (tp and tp >= T.signature + 0.44) or not K.Fige("vierge") then
		if not K.Dessiner(cx, cy, w, rot, a, wx) then carteUnie(cx, cy, wx, h, rot, a) end
		return
	end
	K.Dessiner(cx, cy, w, rot, a, wx, "vierge")
	if not tp or tour < 0.999 then return end
	for i, z in ipairs(K.LIGNES) do
		local f = outCubic((tp - T.lignes[i]) / 0.12)
		if f > 0 then K.DessinerPartie(nil, cx, cy, w, rot, a, z[1], z[2], Lerp(f, z[1], z[3]), z[4]) end
	end
	local z = K.SIGNATURE
	local fs = inOutCubic((tp - T.signature) / 0.44)
	if fs > 0 then K.DessinerPartie(nil, cx, cy, w, rot, a, z[1], z[2], Lerp(fs, z[1], z[3]), z[4]) end
	z = K.FANTOME
	local ff = inOutCubic((tp - T.signature) / 0.30)
	if ff > 0 then K.DessinerPartie(nil, cx, cy, w, rot, a * ff, z[1], z[2], z[3], z[4]) end
end




local function teteImpression(cx, cy, w, tp, tr)
	local T = E.T
	local s, k = w / 899, w / K.L
	local y, alpha, lueur
	if not tp then
		if tr < T.lignes[1] then return end
		local ta = tr - T.lignes[1]
		y, alpha = ligneY(1), c01(ta / 0.15)
		lueur = 0.25 - 0.10 * math.cos(ta / 0.8 * math.pi * 2)
	else
		if tp < T.lignes[1] or tp > T.teteFin + 0.15 then return end
		local pas = T.lignes[2] - T.lignes[1]
		local n = math.min(#K.LIGNES, math.floor((tp - T.lignes[1]) / pas) + 1)
		y = n == 1 and ligneY(1) or Lerp(inOutCubic((tp - T.lignes[n]) / 0.08), ligneY(n - 1), ligneY(n))
		alpha, lueur = 1 - c01((tp - T.teteFin) / 0.15), 0.30
	end
	if alpha <= 0.01 then return end
	local x0, yy = cx - w / 2, cy + (y - K.H / 2) * k
	surface.SetMaterial(GRAD_HAUT)
	surface.SetDrawColor(34, 201, 190, lueur * 255 * alpha)
	surface.DrawTexturedRect(x0, yy - 19 * s, w, 19 * s)
	surface.SetDrawColor(127, 232, 220, 0.9 * 255 * alpha)
	surface.DrawTexturedRect(x0, yy - 11.5 * s, w, 10 * s)
	surface.SetMaterial(GRAD_BAS)
	surface.SetDrawColor(34, 201, 190, lueur * 255 * alpha)
	surface.DrawTexturedRect(x0, yy, w, 19 * s)
	surface.SetDrawColor(127, 232, 220, 0.9 * 255 * alpha)
	surface.DrawTexturedRect(x0, yy + 1.5 * s, w, 10 * s)
	surface.SetDrawColor(255, 255, 255, 0.95 * 255 * alpha)
	surface.DrawRect(x0, yy - 1.5 * s, w, 3 * s)
end



local function film(cx, cy, w, rot, position, a)
	if a <= 0.01 or not MAT.film then return end
	local h = w * K.H / K.L
	local marge = 10 * w / 899
	local x0, y0 = cx - w / 2, cy - h / 2
	render.SetScissorRect(math.Round(x0 + marge), math.Round(y0 + marge), math.Round(x0 + w - marge), math.Round(y0 + h - marge), true)
	render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE, BLENDFUNC_ADD)
	local G = w * 0.9063 + h * 0.4226
	local bx, by = K.Point(cx, cy, w, rot, position * K.L, K.H / 2)
	surface.SetMaterial(MAT.film)
	surface.SetDrawColor(255, 255, 255, 255 * a)
	surface.DrawPoly(K.Quad(bx, by, G * 0.34, G * 1.3, 25 + rot, 1, 1))
	render.OverrideBlend(false)
	render.SetScissorRect(0, 0, 0, 0, false)
end



local function tampon(cx, cy, w, rot, tt)
	if tt <= 0 or not MAT.tampon then return end
	local ech = 1
	if tt < 0.18 then ech = Lerp(inCubic(tt / 0.18), 2.2, 0.92)
	elseif tt < 0.26 then ech = Lerp(outCubic((tt - 0.18) / 0.08), 0.92, 1.04)
	elseif tt < 0.34 then ech = Lerp(outCubic((tt - 0.26) / 0.08), 1.04, 1) end
	local sx, sy = K.Point(cx, cy, w, rot, 171, 267)
	local taille = 158 * (w / K.L) * ech
	surface.SetMaterial(MAT.tampon)
	surface.SetDrawColor(ENCRE_TAMPON.r, ENCRE_TAMPON.g, ENCRE_TAMPON.b, 0.92 * 255 * c01(tt / 0.06))
	surface.DrawPoly(K.Quad(sx, sy, taille, taille, rot - 14, 1, 1))
end


local function choc(cx, cy, w, rot, tc)
	if tc <= 0 or tc >= 0.4 then return end
	local s = w / 899
	local sx, sy = K.Point(cx, cy, w, rot, 171, 267)
	local e = outCubic(tc / 0.4)
	for _, o in ipairs(ONDES) do
		anneau48(sx, sy, Lerp(e, o[1], o[2]) * s, math.max(1, Lerp(e, o[3], o[4]) * s), A(o[5], o[6] * 255 * (1 - e)))
	end
	local c = A(ENCRE_TAMPON, 0.8 * 255 * (1 - e))
	if c.a <= 0.5 then return end
	for _, g in ipairs(GOUTTES) do
		local d = g[3] * s * Lerp(e, 0.9, 1)
		point(sx + g[1] * d, sy + g[2] * d, math.max(1, g[4] / 2 * s), c)
	end
end




local function morceauxTitre(st)
	return { { st.mode == "guichet" and "Nouvelle carte, " or "Bienvenue à Kaven, ", CREME }, { st.d.prenom, JAUNE }, { ".", CREME } }
end


local function titreMulticolore(morceaux, police, x0, y, e, ombre, a)
	surface.SetFont(police)
	surface.SetTextColor(6, 24, 30, 255 * a)
	for _, dy in ipairs((ombre and ombre ~= 0) and { ombre, 0 } or { 0 }) do
		for _, r in ipairs({ e, e * 0.5 }) do
			for _, d in ipairs(COURONNE) do
				local x = x0
				for _, m in ipairs(morceaux) do
					surface.SetTextPos(math.Round(x + d[1] * r), math.Round(y + dy + d[2] * r))
					surface.DrawText(m[1])
					x = x + surface.GetTextSize(m[1])
				end
			end
		end
	end
	local x = x0
	for _, m in ipairs(morceaux) do
		surface.SetTextColor(m[2].r, m[2].g, m[2].b, 255 * a)
		surface.SetTextPos(math.Round(x), math.Round(y))
		surface.DrawText(m[1])
		x = x + surface.GetTextSize(m[1])
	end
end

local function mesureTitre(st)
	local police = "KvnPerso.Titre64"
	local morceaux = morceauxTitre(st)
	surface.SetFont(police)
	local total = 0
	for _, m in ipairs(morceaux) do total = total + surface.GetTextSize(m[1]) end
	return police, morceaux, total, math.max(1, 4 * M.k), L(7)
end






local ANNEAUX = {}
for _, an in ipairs({ { 0, 0, 1 }, { 0.6, 0, 8 }, { 1, 0, 12 }, { 1, 3, 12 }, { 1, 6, 16 }, { 1, 9, 20 }, { 1, 12, 24 } }) do
	local dirs = {}
	for i = 0, an[3] - 1 do
		local t = i / an[3] * math.pi * 2 + an[2] * 0.37
		dirs[#dirs + 1] = { math.cos(t), math.sin(t) }
	end
	ANNEAUX[#ANNEAUX + 1] = { an[1], an[2], dirs }
end
local function ombreEmpilee(morceaux, police, x0, y0, e, dy)
	surface.SetFont(police)
	surface.SetTextColor(6, 24, 30, 4)
	for _, an in ipairs(ANNEAUX) do
		local r = an[1] * e + an[2] * M.k
		for _, d in ipairs(an[3]) do
			local x, y = x0 + d[1] * r, y0 + dy + d[2] * r
			for _, m in ipairs(morceaux) do
				surface.SetTextPos(math.Round(x), math.Round(y))
				surface.DrawText(m[1])
				x = x + surface.GetTextSize(m[1])
			end
		end
	end
end

local cibles = {}
local function cibleTexte(cle, l, h)
	local c = cibles[cle]
	if not c then
		c = { L = l, H = h }
		c.rt = GetRenderTargetEx("kvn_perso_titre_" .. cle, l, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 4 + 8 + 256 + 512, 0, IMAGE_FORMAT_RGBA8888)
		c.mat = CreateMaterial("kvn_perso_titre_" .. cle, "UnlitGeneric", {
			["$basetexture"] = c.rt:GetName(), ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1,
		})
		cibles[cle] = c
	end
	return c
end



local function cuireTexte(cle, l, h, morceaux, police, e, dy)
	surface.SetFont(police)
	local total = 0
	for _, m in ipairs(morceaux) do total = total + surface.GetTextSize(m[1]) end
	local marge = math.ceil(e + 12 * M.k) + 2
	local wT, hT = math.ceil(total + 2 * marge), math.ceil(hauteur(police) + dy + 2 * marge)
	if wT > l or hT > h then return nil end
	local c = cibleTexte(cle, l, h)
	render.PushRenderTarget(c.rt)

	render.Clear(0, 0, 0, 0)
	cam.Start2D()
	render.OverrideAlphaWriteEnable(true, true)
	render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	ombreEmpilee(morceaux, police, marge, marge, e, dy)
	titreMulticolore(morceaux, police, marge, marge, e, 0, 1)
	render.OverrideBlend(false)
	render.OverrideAlphaWriteEnable(false)
	cam.End2D()
	render.PopRenderTarget()
	return { w = wT, h = hT, marge = marge, total = total, mat = c.mat, L = l, H = h, k = M.k }
end


local function dessinerCuit(c, x, y, a)
	render.OverrideBlend(true, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	surface.SetMaterial(c.mat)
	local v = 255 * a
	surface.SetDrawColor(v, v, v, v)
	surface.DrawTexturedRectUV(math.Round(x - c.marge), math.Round(y - c.marge), c.w, c.h, 0, 0, c.w / c.L, c.h / c.H)
	render.OverrideBlend(false)
end


local titresCuits = {}
local TITRE_CREATION = { { "Qui es-tu ?", CREME } }
function D.PreparerTitres()
	local c = titresCuits.creation
	if c ~= nil and (c == false or c.k == M.k) then return end
	D.Polices()
	titresCuits.creation = cuireTexte("creation", 2048, 512, TITRE_CREATION, "KvnPerso.Titre104", math.max(1, 5 * M.k), L(8)) or false
end

function D.OublierTitres() titresCuits.creation = nil end
function D.DessinerTitreCuit(cle, x, y, a)
	local c = titresCuits[cle]
	if not c or c.k ~= M.k then return false end
	if a > 0.004 then dessinerCuit(c, x, y, a) end
	return true
end


function D.CuireTitre(st)
	st.titreCuit = nil
	if not st.d then return end
	local police, morceaux, total, e, ombre = mesureTitre(st)
	st.titreCuit = cuireTexte("revelation", 4096, 256, morceaux, police, e, ombre)
end


local function titreRevelation(st, W, dy, a)
	if a <= 0.004 then return end
	local police, morceaux, total, e, ombre = mesureTitre(st)
	local y = Y(108) + (L(74) - hauteur(police)) / 2 + dy
	local c = st.titreCuit
	if c then
		dessinerCuit(c, W / 2 - c.total / 2, y, a)
	else
		titreMulticolore(morceaux, police, W / 2 - total / 2, y, e, ombre, a)
	end
end



function D.Revelation(st, W, H, tr)
	local T = E.T
	local fin = st.phase == "fin"
	local tf = fin and (RealTime() - st.tPhase) or 0
	local tp = E.TempsImpression()


	for i, retard in ipairs({ 0.12, 0.06 }) do
		local tt = tr - retard
		if tt > 0 and tt < T.vol then
			local cx, cy, w, rot, tour = poseVol(W, tt)
			faceCarte(cx, cy, w, rot, tour, i == 1 and 0.10 or 0.18, nil)
		end
	end


	local cx, cy, w, rot, tour = poseVol(W, tr)
	local s = w / 899
	if tp then
		local tc = tp - T.choc
		if tc > 0 and tc < 0.16 then cy = cy + 6 * s * (1 - outBack(tc / 0.16, 2)) end
		local tz = tp - (T.tampon + 0.34)
		if tz > 0 then
			cy = cy + 3 * s * math.sin(1.2 * tz)
			rot = rot + 0.6 * math.sin(0.8 * tz)
		end
	end
	if fin then
		local p = st.finPose
		if not p then p = { cx, cy, w, rot } st.finPose = p end
		local q = inCubic(tf / T.poche)
		cx, cy = Lerp(q, p[1], XD(1640)), Lerp(q, p[2], Y(960))
		w, rot = Lerp(q, p[3], p[3] * 0.38), Lerp(q, p[4], 18)
	end
	st.poseCarte = st.poseCarte or {}
	st.poseCarte[1], st.poseCarte[2], st.poseCarte[3], st.poseCarte[4] = cx, cy, w, rot
	ombresCarte(cx, cy, w, rot, math.abs(tour), true)
	faceCarte(cx, cy, w, rot, tour, 1, tp)

	if tour > 0.999 then
		teteImpression(cx, cy, w, tp, tr)
		if tp then


			local th = tp - T.reflet
			if th > 0 then
				local cible = Lerp(inOutCubic(th / 0.6), 0.1, 0.9)
				if th >= 0.6 then
					local mx = input.GetCursorPos()
					local voulu = 0.2 + 0.6 * c01(mx / W)
					st.refletX = Lerp(math.min(1, RealFrameTime() * 8), st.refletX or 0.9, voulu)
					cible = st.refletX
				end
				film(cx, cy, w, rot, cible, 1 - c01(tf / 0.15))
			end
			tampon(cx, cy, w, rot, tp - T.tampon)
			choc(cx, cy, w, rot, tp - T.choc)
		end
	end


	if st.d and tp then
		local sortie = 1 - c01(tf / 0.2)
		local u = c01((tp - T.titre) / 0.36)
		if u > 0 then titreRevelation(st, W, -L(20) * (1 - outBack(u, 1.4)), outCubic(u) * sortie) end
		local ba = c01((tp - T.bouton) / 0.3)
		if ba > 0 then
			local libelle = st.mode == "guichet" and "Retour en ville" or "Entrer en ville"
			local bw = largeurBouton(libelle, L(440))
			local bx, by = W / 2 - bw / 2, Y(836)
			surface.SetAlphaMultiplier(outCubic(ba) * sortie)
			boutonPrincipal(st, "entrer", libelle, bx, by, bw, L(96), not fin, ba, function() E.EntrerEnVille() end)
			surface.SetAlphaMultiplier(1)
			local aa = outCubic((tp - T.bouton - 0.1) / 0.25) * sortie
			if aa > 0.004 then
				local sous = "Ta carte est rangée avec tes affaires. Clic gauche pour la montrer à quelqu'un."
				texteLigne(sous, "KvnPerso.Moyen20", W / 2, Y(954), L(26), A(CREME, 0.7 * 255 * aa), 1)
			end
		end
	end
end



function D.Champ(t, cle, w, h)

	t:DrawTextEntryText(ENCRE2, A(SARCELLE, 110), B(ENCRE2, 0))
end


function D.Encre(st, W, H)
	local a = st.encre or 0
	if a <= 0.001 then return end
	local c = st.encreCouleur or ENCRE1
	surface.SetDrawColor(c.r, c.g, c.b, 255 * a)
	surface.DrawRect(0, 0, W, H)
end

