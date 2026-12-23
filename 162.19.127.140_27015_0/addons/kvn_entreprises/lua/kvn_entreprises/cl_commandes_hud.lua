-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/cl_commandes_hud.lua




















KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
E.Commandes = E.Commandes or {}
local CM = E.Commandes
CM.HUD = CM.HUD or {}
local H = CM.HUD

local floor, min, max, abs, Clamp = math.floor, math.min, math.max, math.abs, math.Clamp





local function decS(x)
	x = x / 255
	return x <= 0.04045 and x / 12.92 or ((x + 0.055) / 1.055) ^ 2.4
end
local LUT = {}
for i = 0, 255 do LUT[i] = Clamp(floor(255 * decS(i) ^ (1 / 2.2) + 0.5), 0, 255) end
H.LUT = LUT


local function alphaLin(a, c, f)
	if a >= 0.999 then return 1 end
	if a <= 0 then return 0 end
	local num, den = 0, 0
	for _, k in ipairs({ { c[1], f[1], 0.2126 }, { c[2], f[2], 0.7152 }, { c[3], f[3], 0.0722 } }) do
		local lc, lf = decS(k[1]), decS(k[2])
		local lr = decS(a * k[1] + (1 - a) * k[2])
		if abs(lc - lf) > 1e-5 then
			num = num + k[3] * (lr - lf)
			den = den + k[3] * (lc - lf)
		end
	end
	return den ~= 0 and Clamp(num / den, 0, 1) or a
end
H.AlphaLin = alphaLin

local VERRE = { 15, 42, 51 }
local MONDE = { 118, 124, 120 }
local function couleur(rgb, a, fond)
	return Color(LUT[rgb[1]], LUT[rgb[2]], LUT[rgb[3]], floor(alphaLin(a or 1, rgb, fond or VERRE) * 255 + 0.5))
end

local CREME = { 244, 247, 243 }
local P = {
	creme = { 244, 247, 243 }, jaune = { 255, 209, 102 }, sarcelle = { 34, 201, 190 }, menthe = { 127, 232, 220 },
	corail = { 240, 106, 90 }, orange = { 255, 159, 67 }, ["or"] = { 245, 195, 74 }, vert = { 155, 225, 93 },
	encre = { 15, 42, 51 },
}
H.P = P
local K = {
	c100 = couleur(CREME, 1), c66 = couleur(CREME, 0.66), c46 = couleur(CREME, 0.46),
	jaune = couleur(P.jaune, 1), sarcelle = couleur(P.sarcelle, 1), menthe = couleur(P.menthe, 1), corail = couleur(P.corail, 1),
	orange = couleur(P.orange, 1), ["or"] = couleur(P["or"], 1), vert = couleur(P.vert, 1, MONDE), encre = couleur(P.encre, 1),
	piste = couleur(CREME, 0.12), separateur = couleur(CREME, 0.08),
	mondeC = couleur(CREME, 1, MONDE), mondeC66 = couleur(CREME, 0.8, MONDE), mondeS = couleur(P.sarcelle, 1, MONDE),
	ombre = Color(0, 0, 0, 200), ombreDouce = Color(0, 0, 0, 150), touche = couleur({ 236, 242, 238 }, 0.96, VERRE),
}
H.K = K
H.Couleur = couleur



H.Pol = {
	titre = "KvnEnt.Cmd.Titre", titre2 = "KvnEnt.Cmd.Titre2", puce2 = "KvnEnt.Cmd.Puce2", consigne = "KvnEnt.Cmd.Consigne", consigne2 = "KvnEnt.Cmd.Consigne2", ligne = "KvnEnt.Cmd.Ligne",
	pied = "KvnEnt.Cmd.Pied", nouveauT = "KvnEnt.Cmd.NouveauT", nouveau = "KvnEnt.Cmd.Nouveau", puce = "KvnEnt.Cmd.Puce",
	compteur = "KvnEnt.Cmd.Compteur", note = "KvnEnt.Cmd.Note", gain = "KvnEnt.Cmd.Gain", recapL = "KvnEnt.Cmd.RecapL",
	recapF = "KvnEnt.Cmd.RecapF", prompt = "KvnEnt.Cmd.Prompt", touche = "KvnEnt.Cmd.Touche", repere = "KvnEnt.Cmd.Repere",
	repereE = "KvnEnt.Cmd.RepereE", flottant = "KvnEnt.Cmd.Flottant", flottantO = "KvnEnt.Cmd.FlottantO",
	repereO = "KvnEnt.Cmd.RepereO", repereEO = "KvnEnt.Cmd.RepereEO", plaque = "KvnEnt.Cmd.Plaque3D",
}
local F = H.Pol

local POLICES = {
	{ F.titre, "Kaven Texte Fort", 20 }, { F.titre2, "Kaven Texte Fort", 17 }, { F.puce2, "Kaven Texte Moyen", 15 }, { F.consigne, "Kaven Texte Moyen", 24 }, { F.consigne2, "Kaven Texte Moyen", 21 },
	{ F.ligne, "Kaven Texte Moyen", 18 }, { F.pied, "Kaven Texte Moyen", 15 }, { F.nouveauT, "Kaven Texte Fort", 16 },
	{ F.nouveau, "Kaven Texte Moyen", 16 }, { F.puce, "Kaven Texte Moyen", 17 }, { F.compteur, "Kaven Texte Fort", 22 },
	{ F.note, "Kaven Titre", 54, 1.145 }, { F.gain, "Kaven Texte Fort", 34 }, { F.recapL, "Kaven Texte Moyen", 16 },
	{ F.recapF, "Kaven Texte Fort", 18 }, { F.prompt, "Kaven Texte Fort", 19 }, { F.touche, "Kaven Texte Fort", 17 },
	{ F.repere, "Kaven Texte Fort", 17 }, { F.repereE, "Kaven Texte Moyen", 15 }, { F.flottant, "Kaven Texte Fort", 22 },
	{ F.flottantO, "Kaven Texte Fort", 22, nil, 3 }, { F.repereO, "Kaven Texte Fort", 17, nil, 3 }, { F.repereEO, "Kaven Texte Moyen", 15, nil, 3 },
}
H.POLICES = POLICES

H.k = 1
function H.Polices()
	local k = min(ScrW() / 1920, ScrH() / 1080)
	H.k = k
	for _, p in ipairs(POLICES) do
		surface.CreateFont(p[1], { font = p[2], size = math.max(8, floor(p[3] * (p[4] or 1.251) * k + 0.5)), weight = 400,
			antialias = true, extended = true, blursize = p[5] and floor(p[5] * k + 0.5) or nil })
	end

	surface.CreateFont(F.plaque, { font = "Kaven Texte Fort", size = 44, weight = 400, antialias = true, extended = true })
	H.chiffres = {}
	H.layout = nil
end



H.Mat = H.Mat or {}
local MAT = H.Mat
local TR = {}


function H.Images()
	if H.imagesPretes then return end
	H.imagesPretes = true
	local imgs, tranches = KVN_ENT_CMD_IMAGES, KVN_ENT_CMD_TRANCHES
	if not istable(imgs) then return end
	file.CreateDir("kvn_entreprises")
	for nom, b64 in pairs(imgs) do
		local chemin = "kvn_entreprises/cmd_" .. nom .. ".png"
		local octets = util.Base64Decode(b64)
		if octets and file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end
		MAT[nom] = Material("data/" .. chemin, "smooth noclamp")
	end
	for k, v in pairs(tranches or {}) do TR[k] = v end
	KVN_ENT_CMD_IMAGES = nil
end



local XS, YS, US = { 0, 0, 0, 0 }, { 0, 0, 0, 0 }, { 0, 0, 0, 1 }

local function neuf(nom, x, y, w, h, alpha, kForce)
	local m, t = MAT[nom], TR[nom]
	if not m or not t then return false end
	local k = kForce or H.k
	local o, c = t.ombre * k, t.coin * k
	x, y, w, h = x - o, y - o, w + 2 * o, h + 2 * o
	local u = (t.coin * 2) / t.taille
	surface.SetMaterial(m)
	surface.SetDrawColor(255, 255, 255, Clamp((alpha or 1) * 255, 0, 255))
	XS[1], XS[2], XS[3], XS[4] = x, x + c, x + w - c, x + w
	YS[1], YS[2], YS[3], YS[4] = y, y + c, y + h - c, y + h
	US[2], US[3] = u, 1 - u
	for i = 1, 3 do
		for j = 1, 3 do
			local x0, x1, y0, y1 = floor(XS[i] + 0.5), floor(XS[i + 1] + 0.5), floor(YS[j] + 0.5), floor(YS[j + 1] + 0.5)
			if x1 > x0 and y1 > y0 then surface.DrawTexturedRectUV(x0, y0, x1 - x0, y1 - y0, US[i], US[j], US[i + 1], US[j + 1]) end
		end
	end
	return true
end
H.Neuf = neuf


local function panneau(x, y, w, h, alpha, pastille)
	alpha = alpha or 1
	neuf(pastille and "ombre_pastille" or "ombre", x, y + 4 * H.k, w, h, alpha)
	if not neuf(pastille and "verre_pastille" or "verre", x, y, w, h, alpha) then
		draw.RoundedBox(floor((pastille and 10 or 16) * H.k), x, y, w, h, Color(15, 42, 51, 235 * alpha))
	end
end
H.Panneau = panneau

local function image(nom, x, y, w, h, c, a)
	local m = MAT[nom]
	if not m then return end
	surface.SetMaterial(m)
	surface.SetDrawColor(c.r, c.g, c.b, (c.a or 255) * (a or 1))
	surface.DrawTexturedRect(x, y, w, h)
end
H.Image = image

local function imageTournee(nom, cx, cy, w, h, rot, c, a)
	local m = MAT[nom]
	if not m then return end
	surface.SetMaterial(m)
	surface.SetDrawColor(c.r, c.g, c.b, (c.a or 255) * (a or 1))
	surface.DrawTexturedRectRotated(cx, cy, w, h, rot)
end


local function texte(t, police, x, y, c, ax, ay, a)
	if a and a < 1 then surface.SetAlphaMultiplier(a) end
	draw.SimpleText(t, police, x, y, c, ax, ay)
	if a and a < 1 then surface.SetAlphaMultiplier(1) end
end
H.Texte = texte



local function texteMonde(t, police, policeO, x, y, c, ax, ay, a)
	a = a or 1
	surface.SetAlphaMultiplier(a)
	if policeO then draw.SimpleText(t, policeO, x, y + 1, K.ombreDouce, ax, ay) end
	draw.SimpleText(t, police, x + 1, y + 1, K.ombre, ax, ay)
	draw.SimpleText(t, police, x, y, c, ax, ay)
	surface.SetAlphaMultiplier(1)
end
H.TexteMonde = texteMonde


function H.LargeurChiffre(police)
	local c = H.chiffres and H.chiffres[police]
	if c then return c end
	surface.SetFont(police)
	local m = 0
	for i = 0, 9 do m = max(m, (surface.GetTextSize(tostring(i)))) end
	H.chiffres = H.chiffres or {}
	H.chiffres[police] = m
	return m
end

function H.LargeurFixe(s, police)
	local lc = H.LargeurChiffre(police)
	surface.SetFont(police)
	local w = 0
	for i = 1, #s do
		local ch = string.sub(s, i, i)
		if string.find(ch, "%d") then w = w + lc else w = w + (surface.GetTextSize(ch)) end
	end
	return w
end


local function chiffres(s, police, x, y, c, ax, a)
	local w = H.LargeurFixe(s, police)
	local lc = H.LargeurChiffre(police)
	if ax == 1 then x = x - w / 2 elseif ax == 2 then x = x - w end
	if a and a < 1 then surface.SetAlphaMultiplier(a) end
	surface.SetFont(police)
	for i = 1, #s do
		local ch = string.sub(s, i, i)
		if string.find(ch, "%d") then
			draw.SimpleText(ch, police, x + lc / 2, y, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			x = x + lc
		else
			draw.SimpleText(ch, police, x, y, c, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			x = x + (surface.GetTextSize(ch))
		end
	end
	if a and a < 1 then surface.SetAlphaMultiplier(1) end
	return w
end
H.Chiffres = chiffres


function H.Couper(s, police, w, n)
	surface.SetFont(police)
	local lignes, cur = {}, ""
	for mot in string.gmatch(s, "%S+") do
		local essai = cur == "" and mot or (cur .. " " .. mot)
		if (surface.GetTextSize(essai)) <= w then
			cur = essai
		else
			if cur ~= "" then lignes[#lignes + 1] = cur end
			cur = mot
		end
	end
	if cur ~= "" then lignes[#lignes + 1] = cur end
	local tient = #lignes <= n
	for i = 1, #lignes do if (surface.GetTextSize(lignes[i])) > w then tient = false end end
	return lignes, tient
end



function H.Ajuster(s, polices, w)
	s = tostring(s or "")
	for _, p in ipairs(polices) do
		surface.SetFont(p)
		if (surface.GetTextSize(s)) <= w then return s, p end
	end
	local p = polices[#polices]
	surface.SetFont(p)
	local n = CM.Longueur(s)
	while n > 1 do
		n = n - 1
		local t = string.gsub(CM.CouperCar(s, n), "%s+$", "") .. "…"
		if (surface.GetTextSize(t)) <= w then return t, p end
	end
	return "…", p
end


function H.CouperSuite(s, police, w, n)
	surface.SetFont(police)
	local lignes, cur = {}, ""
	for bout in string.gmatch(s .. " · ", "(.-) · ") do
		local essai = cur == "" and bout or (cur .. " · " .. bout)
		if (surface.GetTextSize(essai)) <= w then cur = essai
		else
			if cur ~= "" then lignes[#lignes + 1] = cur end
			cur = bout
		end
	end
	if cur ~= "" then lignes[#lignes + 1] = cur end
	while #lignes > n do table.remove(lignes) end
	return lignes
end





function H.Arc(cx, cy, r, p, c, a)
	local d = r * 2 * (128 / 112)
	imageTournee("anneau", cx, cy, d, d, 0, K.piste, a)
	if p <= 0 then return end
	p = min(p, 1)
	local th = p * 360
	local x0, y0, x1, y1 = floor(cx - d / 2), floor(cy - d / 2), floor(cx + d / 2 + 1), floor(cy + d / 2 + 1)
	render.SetScissorRect(floor(cx), y0, x1, y1, true)
	imageTournee("demi_anneau", cx, cy, d, d, th <= 180 and (180 - th) or 0, c, a)
	render.SetScissorRect(0, 0, 0, 0, false)
	if th > 180 then
		render.SetScissorRect(x0, y0, floor(cx), y1, true)
		imageTournee("demi_anneau", cx, cy, d, d, 180 - th, c, a)
		render.SetScissorRect(0, 0, 0, 0, false)
	end
end






function H.Zones(W, Hh, avecMunitions)
	local k = min(W / 1920, Hh / 1080)
	local z = {
		{ nom = "niveau", 0, 0, 372 * k, 160 * k },
		{ nom = "bandeau", W / 2 - 280 * k, 0, 560 * k, 96 * k },
		{ nom = "portefeuille", W - 400 * k, 0, 400 * k, 132 * k },
		{ nom = "notifications", W - 340 * k, 160 * k, 340 * k, 560 * k },
		{ nom = "vie", 0, Hh - 200 * k, 380 * k, 200 * k },
	}
	local KC = KvnChat
	local g = KC and isfunction(KC.Geometrie) and KC.Geometrie()
	if istable(g) and g.w then z[#z + 1] = { nom = "chat", g.x, g.y, g.w, g.h }
	else z[#z + 1] = { nom = "chat", 0.0094 * W, 0.543 * Hh, 0.2708 * W, 0.27 * Hh } end
	if avecMunitions ~= false then z[#z + 1] = { nom = "munitions", W - 520 * k, Hh - 240 * k, 520 * k, 240 * k } end
	return z
end

local function croise(ax, ay, aw, ah, bx, by, bw, bh)
	return ax < bx + bw and bx < ax + aw and ay < by + bh and by < ay + ah
end
H.Croise = croise

local function libreDe(x, y, w, h, zones, W, Hh, marge)
	if x < marge - 0.01 or y < marge - 0.01 or x + w > W - marge + 0.01 or y + h > Hh - marge + 0.01 then return false end
	for i = 1, #zones do
		local z = zones[i]
		if z[3] > 0 and croise(x, y, w, h, z[1], z[2], z[3], z[4]) then return false end
	end
	return true
end
H.Libre = libreDe


local function cote(z, j, x, y, w, h)
	if j == 1 then return x, z[2] - h - 2 elseif j == 2 then return x, z[2] + z[4] + 2 elseif j == 3 then return z[1] - w - 2, y end
	return z[1] + z[3] + 2, y
end


local function aCote(px, py, x0, y0, w, h, zones, W, Hh, marge, bx, by, bd)
	for i = 1, #zones do
		local z = zones[i]
		if z[3] > 0 then
			for j = 1, 4 do
				local cx, cy = cote(z, j, px, py, w, h)
				local d = abs(cx - x0) + abs(cy - y0)
				if (not bd or d < bd) and libreDe(cx, cy, w, h, zones, W, Hh, marge) then bx, by, bd = cx, cy, d end
			end
		end
	end
	return bx, by, bd
end




function H.Ecarter(x, y, w, h, zones, W, Hh, marge)
	marge = marge or 0
	x, y = Clamp(x, marge, max(marge, W - w - marge)), Clamp(y, marge, max(marge, Hh - h - marge))
	if libreDe(x, y, w, h, zones, W, Hh, marge) then return x, y, true end
	local bx, by, bd = aCote(x, y, x, y, w, h, zones, W, Hh, marge)
	if bx then return bx, by, true end
	for i = 1, #zones do
		local z = zones[i]
		for j = 1, (z[3] > 0 and 4 or 0) do
			local cx, cy = cote(z, j, x, y, w, h)
			bx, by, bd = aCote(cx, cy, x, y, w, h, zones, W, Hh, marge, bx, by, bd)
		end
	end
	if bx then return bx, by, true end

	return x, y, false
end







H.RANG_ZONE = 22
function H.ZoneVille(L)
	local Z = KAVEN and KAVEN.Zones
	if not (Z and Z.Poser and L) then return end
	local x0, y0, x1, y1
	for i = 1, 4 do
		local b = (i == 1 and L.carte) or (i == 2 and L.nouveau) or (i == 3 and L.fin) or (i == 4 and L.puce) or nil
		if b and b.h then
			local bx, by = b.x, b.y
			if not x0 or bx < x0 then x0 = bx end
			if not y0 or by < y0 then y0 = by end
			if not x1 or bx + b.w > x1 then x1 = bx + b.w end
			if not y1 or by + b.h > y1 then y1 = by + b.h end
		end
	end
	if x0 then Z.Poser("kvn_ent_commande", x0, y0, x1 - x0, y1 - y0, H.RANG_ZONE) end
end





H.ZonesDomaines = H.ZonesDomaines or {}
function H.Zone(nom, f)
	if not isstring(nom) then return end
	H.ZonesDomaines[nom] = isfunction(f) and f or nil
	H.Redisposer()
end


function H.Redisposer()
	if CM.cl then CM.cl.L = nil end
end





function H.Disposer(S, W, Hh)
	local k = min(W / 1920, Hh / 1080)
	local L = { W = W, H = Hh, k = k }
	local m = S.m
	local x0, y0, wc = floor(24 * k), floor(172 * k), floor(340 * k)
	local pad = 16 * k
	if m then
		local c = { x = x0, y = y0, w = wc }

		local etW = H.LargeurFixe(m.etapeTexte or "9/9", F.titre)
		c.titre, c.titrePolice = H.Ajuster(m.titre, { F.titre, F.titre2 }, wc - 2 * pad - etW - 12 * k)
		local yy = y0 + 14 * k
		c.titreY = yy
		yy = yy + 26 * k + 8 * k
		c.pointsY = yy
		yy = yy + 8 * k + 10 * k
		local wi = wc - 2 * pad
		local lignes, tient = H.Couper(m.consigne or "", F.consigne, wi, 2)
		c.police = F.consigne
		c.interligne = 30 * k
		if not tient then
			lignes = H.Couper(m.consigne or "", F.consigne2, wi, 2)
			c.police, c.interligne = F.consigne2, 26 * k
		end
		c.lignes = lignes
		c.consigneY = yy
		yy = yy + max(1, #lignes) * c.interligne
		if (m.compteur or "") ~= "" or m.chrono then
			yy = yy + 6 * k
			c.compteurY = yy
			yy = yy + 23 * k
		end

		if m.pastille then
			yy = yy + 6 * k
			c.pastilleY = yy
			c.pastilleTexte = H.Ajuster(m.pastille.texte or "", { F.ligne }, wi - 22 * k)
			yy = yy + 22 * k
		end

		if m.barres then
			c.barres = {}
			for i, b in ipairs(m.barres) do
				yy = yy + 6 * k
				c.barres[i] = { y = yy, texte = (H.Ajuster(b.texte or "", { F.pied }, wi * 0.42)) }
				yy = yy + 17 * k
			end
		end
		if m.jauge then
			yy = yy + 10 * k
			c.jaugeY = yy
			yy = yy + 19 * k + 6 * k
			c.barreY = yy
			yy = yy + 6 * k
		end
		yy = yy + 12 * k
		c.sepY = yy
		yy = yy + 1 + 10 * k
		c.piedY = yy
		yy = yy + 19 * k + 14 * k
		c.h = yy - y0
		L.carte = c

		if S.nouveau then
			local n = { x = x0, y = y0 + c.h + 8 * k, w = wc }
			n.lignes = H.Couper(S.nouveau.texte or "", F.nouveau, wc - 2 * 14 * k, 3)
			n.titre, n.titrePolice = H.Ajuster(S.nouveau.titreTexte or "", { F.nouveauT }, wc - 2 * 14 * k)
			n.h = 14 * k + 20 * k + 4 * k + #n.lignes * 20 * k + 14 * k


			if not libreDe(n.x, n.y, n.w, n.h, H.Zones(W, Hh, true), W, Hh, 0) then
				n.x, n.y = x0 + wc + floor(12 * k), y0
			end
			L.nouveau = n
		end
	elseif S.f then
		local lignes = H.Couper(S.f.texte or "", F.puce, wc - 2 * pad, 2)
		L.fin = { x = x0, y = y0, w = wc, h = 14 * k + #lignes * 22 * k + 14 * k, lignes = lignes }
	elseif S.puce and S.puce.genre == CM.PUCE.OFFRE and S.puce.texte ~= "" and not S.r then



		local ts = floor(30 * k)
		local dispo = wc - 2 * 14 * k - 16 * k - ts - 12 * k
		local titre, pt = H.Ajuster(S.puce.texte, { F.titre, F.titre2 }, dispo)
		local l1, p1 = H.Ajuster("Commande proposée · maintiens R", { F.puce, F.puce2 }, dispo)
		L.puce = { x = x0, y = y0, w = wc, h = floor(62 * k), offre = true, titre = titre, texte = titre, police = pt, l1 = l1, p1 = p1, ts = ts }
	elseif S.puce and S.puce.texte ~= "" and not S.r then

		local base = S.puce.texte
		local dispo = wc - 2 * 14 * k - 16 * k
		local tp, police
		if S.puce.genre == CM.PUCE.SERVICE then


			local long, p = H.Ajuster("En service · Prochaine commande dans 88 s", { F.puce, F.puce2 }, dispo)
			tp, police = base, p
			L.puceCourte = long ~= "En service · Prochaine commande dans 88 s"
		else
			local suffixe = S.puce.genre == CM.PUCE.REJOINDRE and " · 9 999 m" or ""
			local t, p = H.Ajuster(base .. suffixe, { F.puce, F.puce2 }, dispo)
			if t == base .. suffixe then tp, police = base, p
			else
				surface.SetFont(p)
				tp, police = H.Ajuster(base, { p }, dispo - (suffixe ~= "" and (surface.GetTextSize(suffixe)) or 0))
			end
		end
		L.puce = { x = x0, y = y0, w = wc, h = 34 * k, police = police, texte = tp }
	end

	if m and (m.cumul or 0) > 0 then

		surface.SetFont(F.prompt)
		local lw = surface.GetTextSize("Commande")
		local w = H.LargeurFixe("999 999 $", F.compteur) + lw + 10 * k + 2 * 18 * k
		L.compteur = { x = floor(W / 2 - w / 2), y = floor(Hh - 96 * k - 40 * k), w = floor(w), h = floor(40 * k), lw = lw }
	end

	if m and m.souris then
		surface.SetFont(F.prompt)
		local w1 = surface.GetTextSize(m.souris[1] or "") + 2 * 14 * k + 22 * k
		local w2 = surface.GetTextSize(m.souris[2] or "") + 2 * 14 * k + 22 * k
		local gap = 16 * k
		local tot = w1 + gap + w2
		local y = Hh - 96 * k - 40 * k - 16 * k - 44 * k
		L.souris = { { x = floor(W / 2 - tot / 2), y = floor(y), w = floor(w1), h = floor(44 * k) },
			{ x = floor(W / 2 - tot / 2 + w1 + gap), y = floor(y), w = floor(w2), h = floor(44 * k) } }
	end

	if S.r then
		local r = S.r
		local w = floor(520 * k)
		local wi = w - 2 * 24 * k
		local lignes = H.CouperSuite(r.lignes or "", F.recapL, wi, 3)
		local phrase = H.Couper(r.phrase or "", F.recapL, wi, 2)
		local h = 22 * k + 62 * k + 4 * k + (r.gain > 0 and (43 * k + 6 * k) or 0) + #lignes * 20 * k + 12 * k
		if r.note ~= 1 then h = h + 23 * k + 6 * k + 21 * k end
		if #phrase > 0 then h = h + 10 * k + #phrase * 20 * k end
		h = h + 22 * k
		L.recap = { x = floor(W / 2 - w / 2), y = floor(Hh * 0.38 - h / 2), w = w, h = floor(h), lignes = lignes, phrase = phrase }
	end

	L.anneau = { x = W / 2 - 30 * k, y = Hh / 2 - 30 * k, w = 60 * k, h = 60 * k }

	local enPlus = {}
	for nom, f in pairs(H.ZonesDomaines) do
		local ok, x, y, w, h = pcall(f, W, Hh, k, S)
		if ok and tonumber(x) and tonumber(y) and tonumber(w) and tonumber(h) then enPlus[#enPlus + 1] = { nom = nom, x, y, w, h } end
	end



	if m and (m.porte or "") ~= "" then
		local h = floor(Hh * 0.34)
		local w = floor(h * 1.45)
		L.porte = { x = floor(W - 16 * k - w), y = Hh - h, w = w, h = h }
	end

	local zones = H.Zones(W, Hh, not L.porte)
	L.zonesKaven = #zones
	for _, nom in ipairs({ "carte", "nouveau", "fin", "puce", "compteur", "recap", "porte" }) do
		local b = L[nom]

		if b then zones[#zones + 1] = { nom = nom, b.x - 10 * k, b.y - 10 * k, b.w + 20 * k, b.h + 20 * k } end
	end
	for _, b in ipairs(L.souris or {}) do zones[#zones + 1] = { nom = "souris", b.x - 10 * k, b.y - 10 * k, b.w + 20 * k, b.h + 20 * k } end
	for _, z in ipairs(enPlus) do zones[#zones + 1] = z end
	L.bord = H.Bord(W, Hh, zones, k)


	zones[#zones + 1] = { nom = "repere", 0, 0, 0, 0 }
	L.zRepere = zones[#zones]
	zones[#zones + 1] = { nom = "prompt", 0, 0, 0, 0 }
	L.zPrompt = zones[#zones]
	L.zones = zones
	return L
end






local N_BORD = 720
function H.Bord(W, Hh, zones, k)
	local m = 40 * k
	local b = { x0 = m, y0 = m, x1 = W - m, y1 = Hh - m, libre = {}, n = N_BORD }
	b.lw, b.lh = b.x1 - b.x0, b.y1 - b.y0
	b.per = 2 * (b.lw + b.lh)
	for i = 0, N_BORD - 1 do
		local x, y = H.PointBord(b, (i + 0.5) * b.per / N_BORD)
		local bx, by, bw, bh = H.BoiteFleche(b, x, y, k)
		local ok = true
		for _, z in ipairs(zones) do
			if croise(bx, by, bw, bh, z[1], z[2], z[3], z[4]) then ok = false break end
		end
		b.libre[i] = ok
	end
	return b
end


function H.PointBord(b, s)
	s = s % b.per
	if s <= b.lw then return b.x0 + s, b.y0 end
	s = s - b.lw
	if s <= b.lh then return b.x1, b.y0 + s end
	s = s - b.lh
	if s <= b.lw then return b.x1 - s, b.y1 end
	s = s - b.lw
	return b.x0, b.y1 - s
end


function H.BoiteFleche(b, x, y, k)
	local cx, cy = (b.x0 + b.x1) / 2, (b.y0 + b.y1) / 2
	local dx, dy = cx - x, cy - y
	local l = math.sqrt(dx * dx + dy * dy)
	if l < 1 then l = 1 end
	local lx, ly = x + dx / l * 34 * k, y + dy / l * 34 * k
	local x0, y0 = min(x - 14 * k, lx - 30 * k), min(y - 14 * k, ly - 12 * k)
	local x1, y1 = max(x + 14 * k, lx + 30 * k), max(y + 14 * k, ly + 12 * k)
	return x0, y0, x1 - x0, y1 - y0, lx, ly
end



function H.Fleche(b, W, Hh, dx, dy)
	local cx, cy = W / 2, Hh / 2
	if abs(dx) < 1e-6 and abs(dy) < 1e-6 then dy = 1 end
	local tx = dx > 0 and (b.x1 - cx) / dx or (dx < 0 and (b.x0 - cx) / dx or math.huge)
	local ty = dy > 0 and (b.y1 - cy) / dy or (dy < 0 and (b.y0 - cy) / dy or math.huge)
	local t = min(tx, ty)
	local px, py = cx + dx * t, cy + dy * t
	local s
	if abs(py - b.y0) < 0.5 and px <= b.x1 then s = px - b.x0
	elseif abs(px - b.x1) < 0.5 then s = b.lw + (py - b.y0)
	elseif abs(py - b.y1) < 0.5 then s = b.lw + b.lh + (b.x1 - px)
	else s = 2 * b.lw + b.lh + (b.y1 - py) end
	local n = b.n
	local i = floor(Clamp(s, 0, b.per - 0.001) / b.per * n) % n
	if not b.libre[i] then
		local trouve
		for j = 1, n / 2 do
			if b.libre[(i + j) % n] then trouve = (i + j) % n break end
			if b.libre[(i - j) % n] then trouve = (i - j) % n break end
		end
		if trouve then s = (trouve + 0.5) * b.per / n end
	end
	local x, y = H.PointBord(b, s)
	return x, y, math.deg(math.atan2(-dy, dx))
end




function H.PlaquePrompt(L, ax, ay, largeurTexte, souris)
	local k = L.k
	local h = floor(40 * k)
	local w = floor(12 * k + 26 * k + 10 * k + largeurTexte + 14 * k)
	local x, y = ax - w / 2, ay - h - 10 * k
	local a = L.anneau
	if croise(x, y, w, h, a.x, a.y, a.w, a.h) then y = a.y - h - 8 * k end
	x, y = H.Ecarter(x, y, w, h, L.zones, L.W, L.H, 8 * k)
	return floor(x), floor(y), w, h
end

