-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/cl_page_classement.lua













local G = KvnGangs
local D = G.Dessin
local TB = G.Tablette

local P = { id = "classement", nom = "Classement", icone = "trophee", ordre = 45 }

local OR = Color(255, 209, 102)
local ARGENT = Color(206, 216, 228)
local BRONZE = Color(226, 160, 112)
local MEDAILLES = { OR, ARGENT, BRONZE }
local NBSP = "\194\160"

local H_HAUT = 104
local H_ENTETE_PAGE = 84
local H_BAREME = 40
local H_LIGNE = 48
local PAS = 54

P.vue = P.vue or "semaine"

local function enGeneral(cl) return P.vue == "general" and cl ~= nil and cl.general ~= nil end


local function liste(cl)
	if enGeneral(cl) then return cl.general end
	return cl.liste or {}
end

local function semaines(n) return G.Nombre(n) .. NBSP .. (n > 1 and "semaines gagnées" or "semaine gagnée") end

local function rangTexte(r) return r == 1 and "1re" or (r .. "e") end

local function argent(v)
	if v >= 1000000 then
		local s = string.format("%.1f", v / 1000000)
		s = string.gsub(s, "%.0$", "")
		s = string.gsub(s, "%.", ",")
		return s .. NBSP .. "M$"
	elseif v >= 10000 then
		return math.floor(v / 1000) .. NBSP .. "k$"
	end
	return G.Nombre(v) .. NBSP .. "$"
end

local function duree(m)
	if m >= 60 then return math.floor(m / 60) .. NBSP .. "h" end
	return math.floor(m) .. NBSP .. "min"
end

local function valeur(cle, v)
	if cle == "argent" then return argent(v) end
	if cle == "minutes" then return duree(v) end
	return G.Nombre(v)
end

local function restant(s)
	s = math.max(0, math.floor(s or 0))
	local j, h = math.floor(s / 86400), math.floor((s % 86400) / 3600)
	if j > 0 then return j .. NBSP .. "j" .. (h > 0 and (" " .. h .. NBSP .. "h") or "") end
	if h > 0 then return h .. NBSP .. "h" end
	return "moins d'une heure"
end

local function moiDans(cl, etat)
	local id = etat.orga and etat.orga.id
	for i, l in ipairs(liste(cl)) do
		if l.id == id then return l, i end
	end
end

function P.titre(etat)
	if enGeneral(etat.classement) then return "Classement général" end
	return "Classement de la semaine"
end
function P.sousTitre(etat)
	local cl = etat.classement
	if not cl then return "Les familles et les gangs, aux points." end
	if enGeneral(cl) then return "Tous les points, toutes les semaines · jamais remis à zéro" end
	return "Remise à zéro lundi à minuit · encore " .. restant(cl.reste)
end

P.defile = 0
function P.Entree() P.defile = 0 end
function P.Molette(p, delta) P.defile = math.max(0, (P.defile or 0) - delta * D.S(60)) end


local function haut(x, y, w, h, cl, etat, t)
	local S = D.S
	D.Verre(x, y, w, h, 20, 12, 34, nil, 70)
	D.Masque(x, y, w, h, 20)
	D.Lueur(x + w * 0.1, y + h * 0.2, w * 0.7, h * 1.8, t.lueur, 34)
	D.FinMasque()
	local moi, i = moiDans(cl, etat)
	local general = enGeneral(cl)
	local liste = liste(cl)

	local rx = x + S(26)
	if moi and moi.pts > 0 then
		local c = MEDAILLES[moi.rang] or t.accent
		if moi.rang == 1 then D.Icone("couronne", rx, y + S(12), S(22), OR, 255) end
		D.Texte(rangTexte(moi.rang), "titre", 38, rx, y + S(68), c, 0)
		D.Texte("sur " .. #liste, "moyen", 13, rx, y + S(88), t.texte, 0, D.T3)
	else
		D.Texte("–", "titre", 38, rx, y + S(68), t.texte, 0, D.T3)
		D.Texte("pas classée", "moyen", 13, rx, y + S(88), t.texte, 0, D.T3)
	end
	D.Rect(x + S(124), y + S(20), math.max(1, S(1)), h - S(40), t.filet, 30)

	local mx = x + S(146)
	local droite = S(300)
	local lm = w - (mx - x) - droite - S(16)
	local pts = moi and moi.pts or 0
	D.Texte(G.Nombre(pts) .. " points", "titre", 26, mx, y + S(50), t.texte, 0)
	local phrase
	if pts <= 0 then
		local b = (cl.bareme or {})[1]
		phrase = b and (b.nom .. " : " .. G.Nombre(b.points) .. " points d'un coup.")
			or (general and "Pas encore de points." or "Pas encore de points cette semaine.")
	elseif moi.rang == 1 then
		local suivante
		for _, l in ipairs(liste) do if l.id ~= moi.id then suivante = l break end end
		if suivante and suivante.pts == pts then phrase = "À égalité en tête avec " .. suivante.nom .. "."
		elseif suivante and suivante.pts > 0 then phrase = "En tête, " .. G.Nombre(pts - suivante.pts) .. " points devant " .. suivante.nom .. "."
		else phrase = "En tête du classement." end
	else
		local devant
		for k = (i or 1) - 1, 1, -1 do
			if liste[k].pts > pts then devant = liste[k] break end
		end
		phrase = devant and (G.Nombre(devant.pts - pts) .. " points derrière " .. devant.nom .. ".") or ""
	end
	D.Texte(D.Tronquer(phrase, "moyen", 15, lm), "moyen", 15, mx, y + S(76), t.texte, 0, D.T2)
	local cx = x + w - droite
	D.Rect(cx - S(16), y + S(20), math.max(1, S(1)), h - S(40), t.filet, 30)

	if general then
		local roi
		for _, l in ipairs(liste) do
			if (l.couronnes or 0) > 0 and (not roi or l.couronnes > roi.couronnes) then roi = l end
		end
		D.Texte("LE PLUS DE COURONNES", "fort", 11, cx, y + S(32), t.texte, 0, D.T3)
		if roi then
			local d = S(34)
			D.Embleme(G.Sigle(roi.id), cx, y + S(42), d, D.ThemeOrga(roi.id))
			D.Icone("couronne", cx + d - S(8), y + S(34), S(18), OR, 255)
			D.Texte(D.Tronquer(roi.nom, "fort", 16, droite - S(70)), "fort", 16, cx + d + S(14), y + S(62), t.texte, 0)
			D.Texte(semaines(roi.couronnes), "moyen", 13, cx + d + S(14), y + S(81), OR, 0)
		else
			D.Texte("Pas encore de couronne.", "fort", 15, cx, y + S(62), t.texte, 0, D.T2)
			D.Texte("La première sera sacrée lundi.", "moyen", 13, cx, y + S(81), t.texte, 0, D.T3)
		end
		return
	end

	local ch = cl.champion
	D.Texte("SEMAINE DERNIÈRE", "fort", 11, cx, y + S(32), t.texte, 0, D.T3)
	if ch then
		local th = D.ThemeOrga(ch.id)
		local d = S(34)
		D.Embleme(G.Sigle(ch.id), cx, y + S(42), d, th)
		D.Icone("couronne", cx + d - S(8), y + S(34), S(18), OR, 255)
		D.Texte(D.Tronquer(ch.nom, "fort", 16, droite - S(70)), "fort", 16, cx + d + S(14), y + S(62), t.texte, 0)
		D.Texte(G.Nombre(ch.pts) .. " points", "moyen", 13, cx + d + S(14), y + S(81), OR, 0)
	else
		D.Texte("Pas encore de gagnante.", "fort", 15, cx, y + S(62), t.texte, 0, D.T2)
		D.Texte("La première sera sacrée lundi.", "moyen", 13, cx, y + S(81), t.texte, 0, D.T3)
	end
end



local function bareme(x, y, w, h, cl, t)
	local S = D.S
	local b = cl.bareme or {}
	if #b == 0 then return end
	local gap = S(8)
	local bord, ic, apresIc, entre = S(9), S(16), S(8), S(8)
	local nat, total = {}, 0
	for k, e in ipairs(b) do
		local pts = "+" .. G.Nombre(e.points)
		local lw, pw = D.Largeur(e.nom or "", "fort", 13), D.Largeur(pts, "titre", 15)
		nat[k] = { pts = pts, pw = pw, w = bord + lw + entre + pw + bord }
		total = total + nat[k].w
	end

	if total + #b * (ic + apresIc) + gap * (#b - 1) <= w then
		for _, n in ipairs(nat) do n.w = n.w + ic + apresIc end
		total = total + #b * (ic + apresIc)
	else
		ic, apresIc = 0, 0
	end
	local plus = (w - total - gap * (#b - 1)) / #b
	local base = y + h / 2 + 13 * 0.36 * D.k
	local bx = x
	for k, e in ipairs(b) do
		local n = nat[k]
		local cw = n.w + plus
		D.Boite(bx, y, cw, h, 12, t.verre, 10)
		D.Filet(bx, y, cw, h, 12, t.filet, 30)
		if ic > 0 then D.Icone(e.icone or "etoile", bx + bord, y + (h - ic) / 2, ic, t.accent, 230) end
		D.Texte(n.pts, "titre", 15, bx + cw - bord, y + h / 2 + 15 * 0.36 * D.k, OR, 2)
		local tx = bx + bord + ic + apresIc
		D.Texte(D.Tronquer(e.nom or "", "fort", 13, cw - (tx - bx) - entre - n.pw - bord), "fort", 13, tx, base, t.texte, 0, D.T2)
		bx = bx + cw + gap
	end
end


local function details(c, bar, x, base, wmax, t, general)
	local S = D.S
	local px = x
	local rien = true
	for _, e in ipairs(bar) do
		local v = c and c[e.cle] or 0
		if v > 0 then
			local txt = valeur(e.cle, v)
			local tw = D.Largeur(txt, "moyen", 13)
			if px + S(18) + tw > x + wmax then break end
			D.Icone(e.icone or "etoile", px, base - S(12), S(14), t.texte, 150)
			D.Texte(txt, "moyen", 13, px + S(18), base, t.texte, 0, D.T2)
			px = px + S(18) + tw + S(14)
			rien = false
		end
	end
	if rien then D.Texte(general and "Rien encore" or "Rien encore cette semaine", "moyen", 13, x, base, t.texte, 0, D.T3) end
end

function P.Dessiner(p, x, y, w, h, etat, Z)
	local t = D.T
	local S = D.S
	local cl = etat.classement
	if not cl or not cl.liste then
		D.Texte("Le classement arrive…", "moyen", 16, x + w / 2, y + h / 2, t.texte, 1, D.T2)
		return
	end


	if cl.general then
		local bw, bh, gap = S(118), S(38), S(8)
		local sx, sy = x + w - bw * 2 - gap, y - S(H_ENTETE_PAGE) + S(18)
		for k, v in ipairs({ { "semaine", "Semaine" }, { "general", "Général" } }) do
			local choisie = P.vue == v[1]
			D.Bouton(Z, "cl_vue_" .. v[1], sx + (k - 1) * (bw + gap), sy, bw, bh, v[2], t, choisie and "plein" or "verre", true,
				not choisie and function() P.vue = v[1] P.defile = 0 end or nil)
		end
	end
	local general = enGeneral(cl)
	haut(x, y, w, S(H_HAUT), cl, etat, t)
	local by = y + S(H_HAUT) + S(12)
	bareme(x, by, w, S(H_BAREME), cl, t)
	local ly = by + S(H_BAREME) + S(14)

	local moiId = etat.orga and etat.orga.id
	local ch = (not general) and cl.champion or nil
	local bar = cl.bareme or {}
	render.SetScissorRect(x - S(4), ly - S(2), x + w + S(4), y + h, true)
	local cy = ly - (P.defile or 0)
	local lh = S(H_LIGNE)
	local milieu = lh / 2
	for _, l in ipairs(liste(cl)) do
		if cy + lh >= ly - S(2) and cy <= y + h then
			local moi = l.id == moiId
			if moi then
				D.Verre(x, cy, w, lh, 14, 22, 0)
				D.Masque(x, cy, w, lh, 14)
				D.Lueur(x + S(40), cy + milieu, S(260), S(90), t.lueur, 34)
				D.FinMasque()
				D.Filet(x, cy, w, lh, 14, t.accent, 140)
			else
				D.Verre(x, cy, w, lh, 14, 8, 22)
			end
			local medaille = l.pts > 0 and MEDAILLES[l.rang] or nil
			D.Texte(l.pts > 0 and tostring(l.rang) or "–", "titre", 20, x + S(30), cy + milieu + 20 * 0.36 * D.k,
				medaille or t.texte, 1, medaille and 255 or D.T3)
			local d = S(30)
			D.Embleme(G.Sigle(l.id), x + S(56), cy + (lh - d * 1.16) / 2, d, D.ThemeOrga(l.id))
			local nx = x + S(100)
			local nomMax = w * 0.42
			local nw = D.Texte(D.Tronquer(l.nom or l.id, "fort", 16, nomMax), "fort", 16, nx, cy + S(21), t.texte, 0)
			if ch and ch.id == l.id then D.Icone("couronne", nx + nw + S(6), cy + S(6), S(16), OR, 255) end

			if general and (l.couronnes or 0) > 0 then
				D.Icone("couronne", nx + nw + S(6), cy + S(6), S(16), OR, 255)
				if l.couronnes > 1 then D.Texte("×" .. l.couronnes, "fort", 13, nx + nw + S(25), cy + S(21), OR, 0) end
			end
			details(l.c, bar, nx, cy + S(39), w - (nx - x) - S(120), t, general)
			D.Texte(G.Nombre(l.pts), "titre", 20, x + w - S(46), cy + milieu + 20 * 0.36 * D.k, moi and t.accent or t.texte, 2)
			D.Texte("pts", "moyen", 12, x + w - S(16), cy + milieu + 20 * 0.36 * D.k, t.texte, 2, D.T3)
		end
		cy = cy + S(PAS)
	end
	render.SetScissorRect(0, 0, 0, 0, false)
	local total = cy + (P.defile or 0) - ly
	P.defile = math.Clamp(P.defile or 0, 0, math.max(0, total - (y + h - ly)))
end

TB.AjouterPage(P)

