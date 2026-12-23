-- oink.industries
-- lua source: addons/kvn_bus/lua/kvn_bus/cl_menu.lua














local C = KvnBus.Config
local OP = KvnBus.OP

local function H() return KvnPolice and KvnPolice.Hud end

KvnBus.Menu = KvnBus.Menu or {}
local M = KvnBus.Menu
if IsValid(M.panel) then M.panel:Remove() end

local function hex(s, a)
	return Color(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16), a or 255)
end

local CRAIE, CRAIE70, CRAIE50, CRAIE35 = hex("F4F7F3"), hex("B4C3C0"), hex("7F9592"), hex("5A706E")
local VERT, VERT_CLAIR, VERT_PALE = C.Couleurs.vert, C.Couleurs.vertClair, C.Couleurs.vertPale
local ENCRE = hex("06150F")
local JAUNE = hex("FFD166")
local CORAIL_CLAIR = hex("FF9F8F")
local FILET = hex("1B3739")
local ROUTE = hex("1F3D3E")
local ARRET = hex("3A5C5B")
local RAIL = hex("08191A")
local VOILE = Color(3, 10, 11, 160)
local BLANC = Color(255, 255, 255)
local DISQUE, VERT_ETEINT, RAIL_LIGNE, ANNEAU_GRIS = hex("0B1F1D"), hex("2F6E4A"), hex("1E3B3B"), hex("2F5250")
local ORANGE, BLEU = hex("FF9F43"), hex("1A73E8")
local MAT_FLOU = Material("pp/blurscreen")

local W, HT = 1200, 740
local MARGE = 44

local function base(h, yHaut, lh, style, css) return yHaut + h.LigneDeBase(style, css, lh) end



local function etatMenu()
	local m = KvnBus.Moi
	if not (m and m.service) then return "hors" end
	if m.tour then return "ligne" end
	return "pret"
end

local function montantPrevu(sec)
	local P = C.Paie
	return math.floor(P.parHeure / 3600 * P.partArrets * sec + 0.5)
end


local cacheTuiles, cacheRecu
local function tuiles()
	local recu = KvnBus.Moi and KvnBus.Moi.recu
	if cacheTuiles and cacheRecu == recu then return cacheTuiles end
	cacheRecu = recu
	local s = (KvnBus.Moi and KvnBus.Moi.stats) or {}
	local t = tonumber(s.tournees) or 0
	local pc = t > 0 and math.floor(100 * (tonumber(s.alheure) or 0) / t + 0.5) or nil
	cacheTuiles = {
		{ ic = "drapeau", val = tostring(t), lib = "tournées", note = pc and (pc .. " % à l'heure") or nil },
		{ ic = "arret", val = tostring(tonumber(s.arrets) or 0), lib = "arrêts desservis" },
		{ ic = "route", val = KvnBus.Distance(tonumber(s.distance) or 0), lib = "parcourus" },
		{ ic = "pieces", val = KvnBus.Argent(tonumber(s.gains) or 0), lib = "gagnés au volant", jaune = true },
	}
	return cacheTuiles
end



local plan = { cle = nil }

local function cadrePlan(x, y, w, h)
	local P = KvnBus.PlanCadre
	if not P then return nil end
	local iw, ih = (P.x1 - P.x0) * P.echelle, (P.y1 - P.y0) * P.echelle
	local s = math.min(w / iw, h / ih)
	local dw, dh = iw * s, ih * s
	local ox, oy = x + (w - dw) / 2, y + (h - dh) / 2
	local f = s * P.echelle
	return function(px, py) return ox + (px - P.x0) * f, oy + (P.y1 - py) * f end, ox, oy, dw, dh, iw, ih
end


local function traceLigne(t)
	local R = KvnBus.Reseau()
	if not R or not t then return nil end
	local cle = t.ligne .. ":" .. table.concat(t.arrets, ",")
	if plan.cle == cle then return plan.trace end
	local morceaux = {}
	local precedent = R.gare.pos
	for k = 1, #t.arrets + 1 do
		local ci = k <= #t.arrets and t.arrets[k] or 0
		local ch = KvnBus.Chemin(precedent, KvnBus.Cible(ci), nil)
		morceaux[k] = ch and ch.pts or {}
		precedent = k <= #t.arrets and R.arrets[ci].route or R.gare.pos
	end
	plan.cle, plan.trace = cle, morceaux
	return morceaux
end

local survolArret
local function dessinerPlan(h, x, y, w, hh, k, mx, my, etat)
	KvnBus.Neuf("plan_fond", x, y, w, hh, k)

	KvnBus.Lueur(x + w / 2, y + hh / 2, math.max(w, hh) * 0.62, ROUTE, 0.35)
	local P, ox, oy, dw, dh, iw, ih = cadrePlan(x + 14 * k, y + 14 * k, w - 28 * k, hh - 28 * k)
	if not P then return end

	local img = KvnBus.Img.plan
	if img then
		surface.SetMaterial(img)
		surface.SetDrawColor(ROUTE.r, ROUTE.g, ROUTE.b, 255)
		surface.DrawTexturedRectUV(ox, oy, dw, dh, 0, 0, iw / 1024, ih / 1024)
	end
	local R = KvnBus.Reseau()
	if not R then return end
	local t = KvnBus.Tour()
	local dansLigne = {}

	if t and etat == "ligne" then
		local tr = traceLigne(t)
		for passe = 1, 2 do
			for kk, pts in ipairs(tr or {}) do
				local fait = kk < t.etape
				local c = (kk <= t.etape) and VERT or VERT_ETEINT
				for i = 1, #pts - 1 do
					local x1, y1 = P(pts[i].x, pts[i].y)
					local x2, y2 = P(pts[i + 1].x, pts[i + 1].y)
					if passe == 1 then
						if kk == t.etape then KvnBus.Trait(x1, y1, x2, y2, 14 * k, VERT, 0.22) end
					else
						KvnBus.Trait(x1, y1, x2, y2, (kk == t.etape and 5 or 4) * k, fait and VERT_CLAIR or c)
					end
				end
			end
		end
		for i, ai in ipairs(t.arrets) do dansLigne[ai] = i end
	end

	survolArret = nil
	for i, a in ipairs(R.arrets) do
		local px, py = P(a.route.x, a.route.y)
		if not dansLigne[i] then
			KvnBus.Point(px, py, 4 * k, ARRET)
		end
		if (mx - px) ^ 2 + (my - py) ^ 2 < (11 * k) ^ 2 then survolArret = { x = px, y = py, nom = a.nom } end
	end

	local gx, gy = P(R.gare.pos.x, R.gare.pos.y)
	KvnBus.Lueur(gx, gy, 40 * k, VERT, etat == "pret" and 0.55 or 0.25)
	KvnBus.Point(gx, gy, 12 * k, DISQUE)
	KvnBus.Anneau(gx, gy, 12 * k, VERT_CLAIR)
	KvnBus.Icone("drapeau", gx + 0.5 * k, gy, 13 * k, VERT_CLAIR)
	if (mx - gx) ^ 2 + (my - gy) ^ 2 < (14 * k) ^ 2 then survolArret = { x = gx, y = gy, nom = R.gare.nom } end

	if t and etat == "ligne" then
		for i, ai in ipairs(t.arrets) do
			local a = R.arrets[ai]
			local px, py = P(a.route.x, a.route.y)
			local courant = i == t.etape
			if courant then KvnBus.Lueur(px, py, 34 * k, VERT, 0.6) end
			if i < t.etape then
				KvnBus.Point(px, py, 9 * k, VERT)
				KvnBus.Icone("check", px, py, 10 * k, ENCRE)
			else
				KvnBus.Point(px, py, (courant and 11 or 9) * k, courant and VERT_CLAIR or DISQUE)
				if not courant then KvnBus.Anneau(px, py, 9 * k, VERT_ETEINT) end
				h.Texte(tostring(i), "titre", courant and 12 or 10.5, px, py + (h.LigneDeBase("titre", courant and 12 or 10.5, 0) - 0.5) * k,
					courant and ENCRE or VERT_CLAIR, 1, k)
			end
		end
	end

	local p = LocalPlayer()
	local qui = KvnBus.MonBus() or p
	if IsValid(qui) then
		local pos = qui:GetPos()
		local px, py = P(pos.x, pos.y)
		px, py = math.Clamp(px, ox, ox + dw), math.Clamp(py, oy, oy + dh)
		KvnBus.Lueur(px, py, 26 * k, BLANC, 0.35)
		KvnBus.Point(px, py, 7 * k, BLANC)
		KvnBus.Point(px, py, 4.5 * k, BLEU)
	end

	local lx, ly = x + 22 * k, y + hh - 24 * k
	KvnBus.Point(lx, ly, 6 * k, BLANC)
	KvnBus.Point(lx, ly, 4 * k, BLEU)
	h.Texte(KvnBus.MonBus() and "ton bus" or "toi", "moyen", 12.5, lx + 12 * k, ly + h.LigneDeBase("moyen", 12.5, 0) * k, CRAIE50, 0, k)
	local wl = h.Largeur(KvnBus.MonBus() and "ton bus" or "toi", "moyen", 12.5)
	local gx2 = lx + (12 + wl + 22) * k
	KvnBus.Icone("drapeau", gx2, ly, 12 * k, VERT_CLAIR)
	h.Texte("gare routière", "moyen", 12.5, gx2 + 11 * k, ly + h.LigneDeBase("moyen", 12.5, 0) * k, CRAIE50, 0, k)

	if survolArret then
		local nom = survolArret.nom
		local tw = h.Largeur(nom, "fort", 13) + 20
		local bx, by = survolArret.x - tw / 2 * k, survolArret.y - 40 * k
		KvnBus.Neuf("puce_gris", bx, by, tw * k, 26 * k, k)
		h.Texte(nom, "fort", 13, survolArret.x, by + base(h, 0, 26, "fort", 13) * k, CRAIE, 1, k)
	end
end



local zones = {}
local function bouton(h, nom, x, y, w, hh, k, texte, genre, action, mx, my, icone)
	local survol = action and mx >= x and mx <= x + w and my >= y and my <= y + hh
	local img = ({ principal = "btn_vert", second = "btn_ghost", danger = "btn_danger", inactif = "btn_inactif" })[genre]
	if survol and genre ~= "inactif" then img = img .. "_survol" end
	KvnBus.Neuf(img, x, y, w, hh, k)
	local style, css = genre == "principal" and "titre" or "gras", genre == "principal" and 17 or 14.5
	local c = genre == "principal" and ENCRE or (genre == "danger" and CORAIL_CLAIR or (genre == "inactif" and CRAIE50 or CRAIE))
	local tw = h.Largeur(texte, style, css) * k
	local ix = icone and (22 * k + 8 * k) or 0
	local tx = x + w / 2 - (tw + ix) / 2
	if icone then KvnBus.Icone(icone, tx + 11 * k, y + hh / 2, 22 * k, c) end
	h.Texte(texte, style, css, tx + ix, y + base(h, 0, hh / k, style, css) * k, c, 0, k)
	if action then zones[#zones + 1] = { x = x, y = y, w = w, h = hh, action = action } end
	return survol
end



local confirmerAbandon = false

local function dessiner(self, sw, sh)
	local h = H()
	if not h then return end
	local k = math.min(sw / 1920, sh / 1080)
	local t0 = RealTime() - (M.t0 or 0)
	local a = h.Sortie(t0 / 0.2)
	if M.fermeture then
		a = 1 - math.Clamp((RealTime() - M.fermeture) / 0.14, 0, 1)
		if a <= 0 then self:Remove() M.panel, M.fermeture = nil, nil return end
	end

	local Menus = KAVEN and KAVEN.Menus
	local function flou(w, hh, t)
		local mat = MAT_FLOU
		surface.SetMaterial(mat)
		surface.SetDrawColor(255, 255, 255, 255)
		for i = 1, 3 do
			mat:SetFloat("$blur", i * 2 * t)
			mat:Recompute()
			render.UpdateScreenEffectTexture()
			surface.DrawTexturedRect(0, 0, w, hh)
		end
		surface.SetDrawColor(VOILE.r, VOILE.g, VOILE.b, VOILE.a * t)
		surface.DrawRect(0, 0, w, hh)
	end
	if Menus and Menus.Fond then
		Menus.Fond(sw, sh, a, flou, M.Ouvert)
	else
		flou(sw, sh, a)
	end

	surface.SetAlphaMultiplier(a)
	local ox = math.floor((sw - W * k) / 2)
	local oy = math.floor((sh - HT * k) / 2 + (1 - a) * 12 * k)
	local mx, my = self:CursorPos()
	zones = {}
	local etat = etatMenu()
	local m = KvnBus.Moi or {}
	local t = m.tour
	local R = KvnBus.Reseau()


	KvnBus.Neuf("fen", ox, oy, W * k, HT * k, k)
	KvnBus.Lueur(ox + 60 * k, oy + 48 * k, 260 * k, VERT, 0.10)


	KvnBus.Lueur(ox + 60 * k, oy + 46 * k, 50 * k, VERT, 0.45)
	KvnBus.Neuf("tuile_ligne", ox + 32 * k, oy + 18 * k, 56 * k, 56 * k, k)
	KvnBus.Icone("bus", ox + 60 * k, oy + 46 * k, 32 * k, ENCRE)
	h.TexteEspace("CHAUFFEUR DE BUS", "titre", 23, ox + 106 * k, oy + base(h, 20, 28, "titre", 23) * k, CRAIE, 0.03, k)
	h.Texte("Réseau de Rockford · " .. (R and #R.arrets or 0) .. " arrêts · départs de la gare routière", "moyen", 14,
		ox + 106 * k, oy + base(h, 52, 18, "moyen", 14) * k, CRAIE50, 0, k)

	local fx = ox + (W - 32 - 40) * k
	local survolX = mx >= fx and mx <= fx + 40 * k and my >= oy + 26 * k and my <= oy + 66 * k
	KvnBus.Neuf(survolX and "btn_ghost_survol" or "btn_ghost", fx, oy + 26 * k, 40 * k, 40 * k, k)
	KvnBus.Icone("fermer", fx + 20 * k, oy + 46 * k, 16 * k, survolX and CRAIE or CRAIE70)
	zones[#zones + 1] = { x = fx, y = oy + 26 * k, w = 40 * k, h = 40 * k, action = "fermer" }
	local touche = KvnPolice.ToucheMenuNom and KvnPolice.ToucheMenuNom() or "F2"
	local wF = h.Largeur("pour fermer", "fort", 13)
	local tx = fx - (16 + wF) * k
	h.Texte("pour fermer", "fort", 13, tx, oy + base(h, 26, 40, "fort", 13) * k, CRAIE50, 0, k)
	local wT = math.max(28, h.Largeur(touche, "titre", 12) + 14)
	KvnBus.Neuf("touche", tx - (wT + 8) * k, oy + 33 * k, wT * k, 26 * k, k)
	h.Texte(touche, "titre", 12, tx - (wT / 2 + 8) * k, oy + base(h, 33, 26, "titre", 12) * k, ENCRE, 1, k)

	local libEtat = etat == "hors" and "HORS SERVICE" or (etat == "pret" and "EN SERVICE" or ("EN LIGNE · " .. t.ligne))
	local wE = h.LargeurEspacee(libEtat, "titre", 11.5, 0.06) + (etat == "hors" and 28 or 42)
	local ex = tx - (wT + 8 + 24 + wE) * k
	KvnBus.Neuf(etat == "hors" and "puce_gris" or "puce_vert", ex, oy + 32 * k, wE * k, 28 * k, k)
	if etat ~= "hors" then
		KvnBus.Lueur(ex + 16 * k, oy + 46 * k, 12 * k, VERT_CLAIR, 0.7)
		KvnBus.Point(ex + 16 * k, oy + 46 * k, 4 * k, VERT_CLAIR)
	end
	h.TexteEspace(libEtat, "titre", 11.5, ex + (etat == "hors" and 14 or 28) * k, oy + base(h, 32, 28, "titre", 11.5) * k,
		etat == "hors" and CRAIE70 or VERT_PALE, 0.06, k)

	surface.SetDrawColor(FILET.r, FILET.g, FILET.b, 255)
	surface.DrawRect(ox + 28 * k, oy + 92 * k, (W - 56) * k, math.max(1, math.floor(k)))


	local px, py, pw, ph = ox + 28 * k, oy + 112 * k, 616 * k, 470 * k
	KvnBus.Neuf("plateau", px, py, pw, ph, k)
	KvnBus.Icone("repere", px + 30 * k, py + 30 * k, 16 * k, VERT_CLAIR)
	h.TexteEspace("PLAN DU RÉSEAU", "titre", 11.5, px + 46 * k, py + base(h, 20, 20, "titre", 11.5) * k, VERT_CLAIR, 0.06, k)
	local legende = etat == "ligne" and "ta ligne en vert · survole un arrêt" or "survole un arrêt pour son nom"
	h.Texte(legende, "moyen", 13, px + pw - 22 * k, py + base(h, 20, 20, "moyen", 13) * k, CRAIE35, 2, k)
	dessinerPlan(h, px + 16 * k, py + 52 * k, pw - 32 * k, ph - 68 * k, k, mx, my, etat)


	local tl = tuiles()
	local tw = (616 - 3 * 12) / 4
	for i, d in ipairs(tl) do
		local x = ox + (28 + (i - 1) * (tw + 12)) * k
		local y = oy + 598 * k
		KvnBus.Neuf("tuile", x, y, tw * k, 118 * k, k)
		KvnBus.Icone(d.ic, x + 28 * k, y + 30 * k, 20 * k, d.jaune and JAUNE or VERT_CLAIR)
		if d.note then
			h.Texte(d.note, "fort", 12, x + (tw - 16) * k, y + base(h, 22, 16, "fort", 12) * k, VERT_CLAIR, 2, k)
		end
		local val = h.Tronquer(d.val, "titre", 22, tw - 32)
		h.Texte(val, "titre", 22, x + 18 * k, y + base(h, 52, 28, "titre", 22) * k, d.jaune and JAUNE or CRAIE, 0, k)
		h.Texte(h.Tronquer(d.lib, "moyen", 12.5, tw - 32), "moyen", 12.5, x + 18 * k, y + base(h, 84, 16, "moyen", 12.5) * k, CRAIE50, 0, k)
	end


	local rx, ry, rw, rh = ox + 664 * k, oy + 112 * k, 508 * k, 604 * k
	KvnBus.Neuf("plateau", rx, ry, rw, rh, k)
	if etat == "ligne" and t and R then

		KvnBus.Lueur(rx + 56 * k, ry + 50 * k, 60 * k, VERT, 0.35)
		KvnBus.Neuf("tuile_ligne", rx + 24 * k, ry + 24 * k, 64 * k, 52 * k, k)
		h.Texte(tostring(t.ligne), "titre", 26, rx + 56 * k, ry + base(h, 24, 52, "titre", 26) * k, ENCRE, 1, k)
		h.TexteEspace("LIGNE " .. t.ligne, "titre", 11.5, rx + 104 * k, ry + base(h, 26, 16, "titre", 11.5) * k, VERT_CLAIR, 0.06, k)
		h.Texte(h.Tronquer("vers " .. (t.terminus or ""), "gras", 20, 260), "gras", 20, rx + 104 * k,
			ry + base(h, 44, 26, "gras", 20) * k, CRAIE, 0, k)

		local ecoule = CurTime() - t.debut
		local retard = ecoule > t.conseille
		h.Texte(KvnBus.Chrono(ecoule), "titre", 20, rx + rw - 24 * k, ry + base(h, 26, 24, "titre", 20) * k,
			retard and ORANGE or CRAIE, 2, k)
		h.Texte(retard and "en retard" or ("conseillé " .. KvnBus.Chrono(t.conseille)), "moyen", 12.5, rx + rw - 24 * k,
			ry + base(h, 52, 16, "moyen", 12.5) * k, retard and ORANGE or CRAIE50, 2, k)

		local n = #t.arrets + 1
		local f = math.Clamp((t.etape - 1) / n, 0, 1)
		local by = ry + 98 * k
		local bw = rw - 48 * k
		KvnBus.Neuf("btn_inactif", rx + 24 * k, by, bw, 10 * k, k)
		if f > 0 then
			KvnBus.Trait(rx + 29 * k, by + 5 * k, rx + 24 * k + bw * f - 5 * k, by + 5 * k, 6 * k, VERT)
			KvnBus.Lueur(rx + 24 * k + bw * f - 5 * k, by + 5 * k, 16 * k, VERT_CLAIR, 0.8)
			KvnBus.Point(rx + 24 * k + bw * f - 5 * k, by + 5 * k, 5 * k, VERT_PALE)
		end
		h.Texte(t.etape > #t.arrets and "Retour au terminus" or ("Arrêt " .. t.etape .. " sur " .. #t.arrets), "fort", 13,
			rx + 24 * k, ry + base(h, 116, 18, "fort", 13) * k, CRAIE70, 0, k)
		h.Texte("+" .. KvnBus.Argent(t.gagne), "titre", 14, rx + rw - 24 * k, ry + base(h, 116, 18, "titre", 14) * k, JAUNE, 2, k)


		local lignes = {}
		for i, ai in ipairs(t.arrets) do
			local a = R.arrets[ai]
			lignes[i] = { nom = a and a.nom or "?", fait = i < t.etape, courant = i == t.etape, montant = montantPrevu(t.prevus[i] or 0) }
		end
		lignes[n] = { nom = R.gare.nom, gare = true, fait = false, courant = t.etape >= n }
		local y0 = ry + 148 * k
		local dispo = 512 - 148 - 8
		local pas = math.min(36, dispo / n)
		local lx = rx + 44 * k

		for i = 1, n - 1 do
			local ya, yb = y0 + ((i - 1) * pas + pas / 2) * k, y0 + (i * pas + pas / 2) * k
			KvnBus.Trait(lx, ya, lx, yb, 3 * k, lignes[i].fait and VERT or RAIL_LIGNE)
		end
		for i, l in ipairs(lignes) do
			local cy = y0 + ((i - 1) * pas + pas / 2) * k
			if l.courant then
				KvnBus.Neuf("ici", rx + 20 * k, cy - (pas / 2 - 1) * k, rw - 40 * k, (pas - 2) * k, k)
			end
			if l.fait then
				KvnBus.Point(lx, cy, 9 * k, VERT)
				KvnBus.Icone("check", lx, cy, 11 * k, ENCRE)
			elseif l.courant then
				KvnBus.Lueur(lx, cy, 26 * k, VERT, 0.7)
				KvnBus.Point(lx, cy, 9 * k, VERT_CLAIR)
				KvnBus.Point(lx, cy, 3.5 * k, ENCRE)
			elseif l.gare then
				KvnBus.Point(lx, cy, 10 * k, DISQUE)
				KvnBus.Anneau(lx, cy, 10 * k, VERT_ETEINT)
				KvnBus.Icone("drapeau", lx + 0.5 * k, cy, 11 * k, VERT_CLAIR)
			else
				KvnBus.Point(lx, cy, 7 * k, DISQUE)
				KvnBus.Anneau(lx, cy, 7 * k, ANNEAU_GRIS)
			end
			local style = l.courant and "gras" or "moyen"
			local cc = l.courant and CRAIE or (l.fait and CRAIE50 or CRAIE70)
			local nom = h.Tronquer(l.nom, style, 15, 230)
			h.Texte(nom, style, 15, lx + 26 * k, cy + (h.LigneDeBase(style, 15, 0)) * k, cc, 0, k)
			if l.courant then
				local wn = h.Largeur(nom, "gras", 15)
				local lib = l.gare and "terminus" or "prochain"
				local wl = h.LargeurEspacee(string.upper(lib), "titre", 9.5, 0.06) + 16
				KvnBus.Neuf("puce_vert", lx + (26 + wn + 10) * k, cy - 10 * k, wl * k, 20 * k, k)
				h.TexteEspace(string.upper(lib), "titre", 9.5, lx + (26 + wn + 18) * k, cy - 10 * k + base(h, 0, 20, "titre", 9.5) * k,
					VERT_PALE, 0.06, k)
			end
			local mt = l.gare and "+ prime" or ((l.fait and "+" or "") .. KvnBus.Argent(l.montant))
			h.Texte(mt, l.fait and "titre" or "fort", 13.5, rx + rw - 36 * k, cy + h.LigneDeBase(l.fait and "titre" or "fort", 13.5, 0) * k,
				l.fait and JAUNE or (l.courant and CRAIE or CRAIE35), 2, k)
		end

		local ay = ry + (rh / k - 24 - 48) * k
		local bw2 = (508 - 48 - 12) / 2
		bouton(h, "abandon", rx + 24 * k, ay, bw2 * k, 48 * k, k, confirmerAbandon and "Oui, abandonner" or "Abandonner la ligne",
			"danger", confirmerAbandon and "abandon" or "abandon?", mx, my)
		bouton(h, "fin", rx + (24 + bw2 + 12) * k, ay, bw2 * k, 48 * k, k, "Finir le service", "second", "fin", mx, my)
	else


		local iy, ih = ry + 2 * k, 188 * k
		local ent = KvnBus.Img.entete
		local D = KAVEN and KAVEN.Dessin
		if ent and D and D.DecouperDebut then
			D.DecouperDebut(rx + 2 * k, iy, rw - 4 * k, ih + 30 * k, 17 * k)
			surface.SetMaterial(ent)
			surface.SetDrawColor(255, 255, 255, 255)
			surface.DrawTexturedRect(rx + 2 * k, iy, rw - 4 * k, ih)
			D.DecouperFin()
		else
			KvnBus.Lueur(rx + rw * 0.72, ry + 70 * k, 260 * k, VERT, 0.18)
			KvnBus.Lueur(rx + rw * 0.72, ry + 70 * k, 70 * k, VERT_CLAIR, 0.35)
			KvnBus.Icone("bus", rx + rw * 0.72, ry + 78 * k, 96 * k, VERT_PALE)
		end
		local bus = KvnBus.MonBus()
		local titre, sous
		if etat == "hors" then
			titre = "Prends ton service"
			sous = { "Une ligne t'est donnée dès que tu t'assois au volant", "d'un bus. Chaque arrêt desservi est payé." }
		elseif bus then
			titre = "Ta ligne arrive"
			sous = { "Reste au volant : elle démarre toute seule.", "Le tracé vert te mène au premier arrêt." }
		else
			titre = "Va chercher ton bus"
			sous = { "Les bus se prennent au dépôt de la gare routière,", "auprès de l'agent du quai. C'est gratuit." }
		end
		h.Texte(titre, "titre", 27, rx + 28 * k, ry + base(h, 196, 34, "titre", 27) * k, CRAIE, 0, k)
		for i, l in ipairs(sous) do
			h.Texte(l, "moyen", 15, rx + 28 * k, ry + base(h, 236 + (i - 1) * 21, 20, "moyen", 15) * k, CRAIE70, 0, k)
		end
		local gestes = {
			{ "arret", "Prends un bus au dépôt", "Gare routière, auprès de l'agent du quai" },
			{ "route", "Suis le tracé vert", "Il t'emmène d'arrêt en arrêt, voie de droite" },
			{ "check", "Arrête-toi 3 secondes", "Portes ouvertes : l'arrêt est payé" },
		}
		for i, g in ipairs(gestes) do
			local gy = ry + (300 + (i - 1) * 62) * k
			local fait = (etat ~= "hors" and i == 1 and bus ~= nil)
			KvnBus.Neuf("tuile", rx + 28 * k, gy, 46 * k, 46 * k, k)
			KvnBus.Icone(g[1], rx + 51 * k, gy + 23 * k, 22 * k, VERT_CLAIR)
			h.Texte(g[2], "gras", 15.5, rx + 90 * k, gy + base(h, 2, 22, "gras", 15.5) * k, fait and CRAIE50 or CRAIE, 0, k)
			h.Texte(g[3], "moyen", 13, rx + 90 * k, gy + base(h, 24, 18, "moyen", 13) * k, CRAIE50, 0, k)
		end

		local ay = ry + (rh / k - 24 - 58) * k
		if etat == "hors" then
			bouton(h, "service", rx + 24 * k, ay, rw - 48 * k, 58 * k, k, "Prendre mon service", "principal", "service", mx, my, "bus")
		else
			local bw1 = 508 - 48 - 12 - 170
			if bus then
				bouton(h, "nouvelle", rx + 24 * k, ay, bw1 * k, 58 * k, k, "Lancer ma ligne", "principal", "nouvelle", mx, my, "route")
			else
				bouton(h, "attente", rx + 24 * k, ay, bw1 * k, 58 * k, k, "Monte dans un bus du dépôt", "inactif", nil, mx, my)
			end
			bouton(h, "fin", rx + (24 + bw1 + 12) * k, ay, 170 * k, 58 * k, k, "Finir le service", "second", "fin", mx, my)
		end
	end
	surface.SetAlphaMultiplier(1)


	local surZone = false
	for _, z in ipairs(zones) do
		if mx >= z.x and mx <= z.x + z.w and my >= z.y and my <= z.y + z.h then surZone = true break end
	end
	self:SetCursor(surZone and "hand" or "arrow")
end



local function agir(action)
	if action == "fermer" then M.Fermer() return end
	if action == "service" then
		KvnBus.Demander(OP.SERVICE, function() net.WriteBool(true) end)
	elseif action == "fin" then
		KvnBus.Demander(OP.SERVICE, function() net.WriteBool(false) end)
	elseif action == "nouvelle" then
		KvnBus.Demander(OP.NOUVELLE)
	elseif action == "abandon?" then
		confirmerAbandon = true
		surface.PlaySound("garrysmod/ui_click.wav")
		return
	elseif action == "abandon" then
		KvnBus.Demander(OP.ABANDON)
	end
	confirmerAbandon = false
	surface.PlaySound("garrysmod/ui_click.wav")
end

function M.Ouvert() return IsValid(M.panel) and not M.fermeture end

function M.Ouvrir()
	if IsValid(M.panel) then M.panel:Remove() end
	local Menus = KAVEN and KAVEN.Menus
	if Menus and isfunction(Menus.FermerAutres) then
		if isfunction(Menus.Enregistrer) then Menus.Enregistrer("bus", M.Ouvert, function() M.Fermer() end) end
		Menus.FermerAutres("bus")
	end
	if not H() then return end
	confirmerAbandon = false
	M.t0, M.fermeture = RealTime(), nil
	local p = vgui.Create("EditablePanel")
	p:SetSize(ScrW(), ScrH())
	p:SetPos(0, 0)
	p:MakePopup()
	p:SetKeyboardInputEnabled(true)
	p.Paint = dessiner
	p.OnMousePressed = function(self, code)
		if code ~= MOUSE_LEFT or M.fermeture then return end
		local mx, my = self:CursorPos()
		for _, z in ipairs(zones) do
			if mx >= z.x and mx <= z.x + z.w and my >= z.y and my <= z.y + z.h then agir(z.action) return end
		end
	end
	p.OnKeyCodePressed = function(self, code)
		local codeMenu = KvnPolice and KvnPolice.ToucheMenuCode and KvnPolice.ToucheMenuCode() or KEY_F2
		if code == KEY_ESCAPE or code == codeMenu then M.Fermer() end
	end
	M.panel = p
	surface.PlaySound("garrysmod/ui_return.wav")
	KvnBus.Demander(OP.ETAT)
end

function M.Fermer()
	if not IsValid(M.panel) or M.fermeture then return end
	M.fermeture = RealTime()
	M.panel:SetMouseInputEnabled(false)
	M.panel:SetKeyboardInputEnabled(false)
	surface.PlaySound("garrysmod/ui_click.wav")
end


hook.Add("OnPauseMenuShow", "KvnBus_Menu", function()
	if M.Ouvert() then M.Fermer() return false end
end)


hook.Add("HUDShouldDraw", "KvnBus_Menu", function(nom)
	if nom == "KvnPolice" and IsValid(M.panel) then return false end
end)


hook.Add("PlayerBindPress", "KvnBus_Menu", function(ply, bind, presse)
	if not presse or not IsValid(ply) or not ply:Alive() or not KvnBus.EstChauffeur(ply) then return end
	local estMenu
	if KvnPolice and KvnPolice.EstToucheMenu then
		estMenu = KvnPolice.EstToucheMenu(bind)
	else
		estMenu = isstring(bind) and string.find(string.lower(bind), "gm_showteam", 1, true) ~= nil
	end
	if not estMenu then return end
	if KvnPolice and KvnPolice.ToucheMenuPourPorte and KvnPolice.ToucheMenuPourPorte() then return end
	if M.Ouvert() then M.Fermer() else M.Ouvrir() end
	return true
end)


hook.Add("Think", "KvnBus_Menu", function()
	if M.panel and not M.fermeture then
		local p = LocalPlayer()
		if not KvnBus.EstChauffeur(p) or (IsValid(p) and not p:Alive()) then M.Fermer() end
	end
end)


hook.Add("KvnBus_Etat", "KvnBus_Menu", function() confirmerAbandon = false end)

