-- oink.industries
-- lua source: addons/kvn_bus/lua/kvn_bus/cl_hud.lua














local C = KvnBus.Config
local G = KvnBus.Guidage

local function H() return KvnPolice and KvnPolice.Hud end

local function hex(s, a)
	return Color(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16), a or 255)
end
local CRAIE, CRAIE66, CRAIE46 = hex("F4F7F3"), hex("F4F7F3", 168), hex("F4F7F3", 117)
local VERT, VERT_CLAIR, VERT_PALE = C.Couleurs.vert, C.Couleurs.vertClair, C.Couleurs.vertPale
local ENCRE = hex("07111B")
local PISTE = hex("05141B")
local JAUNE = hex("FFD166")
local ORANGE = hex("FF9F43")
local CORAIL, CORAIL_CLAIR = hex("F06A5A"), hex("FF9F8F")
local OMBRE, ETIQUETTE = Color(0, 0, 0, 90), Color(7, 17, 27, 225)
local OMBRE_ETIQ = Color(0, 0, 0, 80)
local STYLE = { r = 16, contour = 3, ombre = 5, douceY = 12, douceFlou = 26, douceA = 0.35 }
local STYLE_PILULE = { r = 26, contour = 3, ombre = 5, douceY = 12, douceFlou = 26, douceA = 0.35 }
local MG = { 16, 4, 16, 30 }

local function base(h, yHaut, lh, style, css) return yHaut + h.LigneDeBase(style, css, lh) end




function KvnBus.Pictogramme(h, x, y, s, c, fond)

	h.Boite(x + s * 0.08, y + s * 0.16, s * 0.84, s * 0.60, s * 0.13, c)

	local vy, vh = y + s * 0.25, s * 0.20
	h.Boite(x + s * 0.16, vy, s * 0.20, vh, s * 0.04, fond)
	h.Boite(x + s * 0.40, vy, s * 0.20, vh, s * 0.04, fond)
	h.Boite(x + s * 0.64, vy, s * 0.20, vh, s * 0.04, fond)

	h.Boite(x + s * 0.16, y + s * 0.52, s * 0.12, s * 0.16, s * 0.02, fond)

	h.Cercle(x + s * 0.30, y + s * 0.78, s * 0.105, c)
	h.Cercle(x + s * 0.70, y + s * 0.78, s * 0.105, c)
	h.Cercle(x + s * 0.30, y + s * 0.78, s * 0.045, fond)
	h.Cercle(x + s * 0.70, y + s * 0.78, s * 0.045, fond)
end

local function pastille(h, cx, cy, r, u, couleur)
	h.Cercle(cx, cy, (r + 3) * u, ENCRE)
	h.Cercle(cx, cy, r * u, couleur or VERT)
	KvnBus.Icone("bus", cx, cy, r * 1.25 * u, ENCRE)
end



local LW, LH = 307, 132

local function dessinerLigne(ox, oy, u, d)
	local h = H()
	h.FondCarte(ox, oy, LW * u, LH * u, u, STYLE)
	pastille(h, ox + 32 * u, oy + 32 * u, 18, u)
	local x = ox + 62 * u
	h.TexteEspace(d.entete, "titre", 11.5, x, oy + base(h, 12, 14, "titre", 11.5) * u, VERT_CLAIR, 0.06, u)
	h.Texte(d.nom, "gras", 19, x, oy + base(h, 28, 24, "gras", 19) * u, CRAIE, 0, u)
	h.Texte(d.sous, "moyen", 12.5, x, oy + base(h, 53, 15, "moyen", 12.5) * u, CRAIE66, 0, u)

	local n = d.total
	local gx, gw, gy = 14, LW - 28, 80
	local ecart = 4
	local sw = (gw - ecart * (n - 1)) / n
	for i = 1, n do
		local sx = ox + (gx + (i - 1) * (sw + ecart)) * u
		if i < d.etape then
			h.BoiteDegrade(sx, oy + gy * u, sw * u, 7 * u, 3.5 * u, VERT_CLAIR, VERT)
		elseif i == d.etape then
			h.Boite(sx, oy + gy * u, sw * u, 7 * u, 3.5 * u, PISTE)
			h.Boite(sx, oy + gy * u, sw * 0.5 * u, 7 * u, 3.5 * u, VERT_PALE)
		else
			h.Boite(sx, oy + gy * u, sw * u, 7 * u, 3.5 * u, PISTE)
		end
	end

	KvnBus.Icone("horloge", ox + 20 * u, oy + 105 * u, 11 * u, CRAIE46)
	h.Texte("Temps", "moyen", 12, ox + 30 * u, oy + base(h, 98, 14, "moyen", 12) * u, CRAIE46, 0, u)
	local wg = h.Largeur("Gagné", "moyen", 12)
	KvnBus.Icone("pieces", ox + (LW - 14 - wg - 10) * u, oy + 105 * u, 11 * u, CRAIE46)
	h.Texte("Gagné", "moyen", 12, ox + (LW - 14) * u, oy + base(h, 98, 14, "moyen", 12) * u, CRAIE46, 2, u)
end

local dL = { version = 0 }
local function majLigne(h, t)
	local R = KvnBus.Reseau()
	if not R then return nil end
	local etape, n = t.etape, #t.arrets + 1
	local cle = t.ligne .. ":" .. etape .. ":" .. #t.arrets
	if dL.cle == cle then return dL end
	dL.cle = cle
	dL.etape, dL.total = etape, n
	local gare = etape > #t.arrets
	local nom = gare and R.gare.nom or (R.arrets[t.arrets[etape]] and R.arrets[t.arrets[etape]].nom or "?")
	dL.nom = h.Tronquer(nom, "gras", 19, 150)
	dL.entete = h.Tronquer("LIGNE " .. t.ligne .. " · " .. KvnBus.Majuscules(t.terminus or ""), "titre", 11.5, 228)
	dL.sous = gare and "Retour au dépôt · terminus" or ("Prochain arrêt · " .. etape .. " sur " .. #t.arrets)
	dL.version = dL.version + 1
	return dL
end



local function dessinerInfo(ox, oy, u, d)
	local h = H()
	h.FondCarte(ox, oy, LW * u, 76 * u, u, STYLE)
	pastille(h, ox + 32 * u, oy + 38 * u, 18, u, d.couleur)
	local x = ox + 62 * u
	h.TexteEspace(d.titre, "titre", 12, x, oy + base(h, 12, 15, "titre", 12) * u, d.couleurTitre, 0.06, u)
	for i, l in ipairs(d.lignes) do
		h.Texte(l, "moyen", 13, x, oy + base(h, 30 + (i - 1) * 17, 16, "moyen", 13) * u, i == 1 and CRAIE or CRAIE66, 0, u)
	end
end

local dI = { version = 0 }
local function majInfo(h, titre, couleurTitre, couleur, l1, l2)
	local cle = titre .. (l1 or "") .. (l2 or "")
	if dI.cle == cle then return dI end
	dI.cle, dI.titre, dI.couleurTitre, dI.couleur = cle, titre, couleurTitre, couleur
	dI.lignes = { h.Tronquer(l1 or "", "moyen", 13, 228), h.Tronquer(l2 or "", "moyen", 13, 228) }
	dI.version = dI.version + 1
	return dI
end

local function dessinerFin(ox, oy, u, d)
	local h = H()
	h.FondCarte(ox, oy, LW * u, 100 * u, u, STYLE)
	pastille(h, ox + 32 * u, oy + 38 * u, 18, u, d.alheure and VERT or JAUNE)
	local x = ox + 62 * u
	h.TexteEspace("TOURNÉE TERMINÉE", "titre", 12, x, oy + base(h, 12, 15, "titre", 12) * u, VERT_CLAIR, 0.06, u)
	h.Texte(d.total, "titre", 22, x, oy + base(h, 29, 26, "titre", 22) * u, JAUNE, 0, u)
	h.Texte(d.detail, "moyen", 12.5, x, oy + base(h, 57, 15, "moyen", 12.5) * u, CRAIE66, 0, u)
	h.Texte(d.note, "fort", 12.5, x, oy + base(h, 74, 15, "fort", 12.5) * u, d.couleurNote, 0, u)
end

local dF = { version = 0 }



local function repere(h, k, maintenant)
	local cible, pos, nom, dist
	local t = KvnBus.Tour()
	local p = LocalPlayer()
	if not t or not IsValid(p) then return end
	local bus = KvnBus.MonBus()
	if bus and G.cible then
		pos = G.cible.pos + Vector(0, 0, 170)
		nom = G.cible.nom
		dist = G.longueur and KvnBus.Distance(G.longueur) or KvnBus.Distance(p:GetPos():Distance(G.cible.pos))
	elseif not bus then
		local car = p:GetNW2Entity("kvn_bus_bus")
		if not IsValid(car) then return end
		pos = car:GetPos() + Vector(0, 0, 150)
		nom = "Ton bus"
		dist = KvnBus.Distance(p:GetPos():Distance(car:GetPos()))
	else
		return
	end
	cible = pos:ToScreen()
	local W, Hh = h.W or ScrW(), h.Hh or ScrH()
	local x, y = cible.x, cible.y
	local dehors = not cible.visible or x < 0 or x > W or y < 0 or y > Hh
	local mx, my = 90 * k, 120 * k
	local angle
	if dehors then

		local cx, cy = W / 2, Hh / 2
		local dx, dy = x - cx, y - cy
		if not cible.visible then dx, dy = -dx, -dy end
		if math.abs(dx) < 1 and math.abs(dy) < 1 then dy = 1 end
		local s = math.min((cx - mx) / math.max(1e-3, math.abs(dx)), (cy - my) / math.max(1e-3, math.abs(dy)))
		x, y = cx + dx * s, cy + dy * s
		angle = math.atan2(dy, dx)
	end
	local r = 17 * k

	KvnBus.Lueur(x, y, 52 * k, VERT, 0.45)
	KvnBus.Point(x, y + 2 * k, r + 4 * k, OMBRE)
	KvnBus.Point(x, y, r + 3 * k, ENCRE)
	KvnBus.Point(x, y, r, VERT)
	KvnBus.Icone("bus", x, y, r * 1.25, ENCRE)
	if angle then

		local ax, ay = math.cos(angle), math.sin(angle)
		local px, py = -ay, ax
		local b = r + 10 * k
		local pointe = { x + ax * (b + 9 * k), y + ay * (b + 9 * k) }
		KvnBus.Trait(x + ax * b + px * 8 * k, y + ay * b + py * 8 * k, pointe[1], pointe[2], 4.5 * k, VERT_CLAIR)
		KvnBus.Trait(x + ax * b - px * 8 * k, y + ay * b - py * 8 * k, pointe[1], pointe[2], 4.5 * k, VERT_CLAIR)
	end

	local nomL = h.Tronquer(nom, "gras", 15, 220)
	local wN = h.Largeur(nomL, "gras", 15)
	local wD = h.Largeur(dist, "fort", 13)
	local wT = wN + wD + 40
	local lx, ly = x - wT / 2 * k, y + (r / k + 12) * k
	KvnBus.Neuf("puce_gris", lx, ly, wT * k, 30 * k, k)
	h.Texte(nomL, "gras", 15, lx + 14 * k, ly + base(h, 0, 30, "gras", 15) * k, CRAIE, 0, k)
	h.Texte(dist, "fort", 13, lx + (wT - 14) * k, ly + base(h, 0, 30, "fort", 13) * k, VERT_CLAIR, 2, k)
end



local dP = {}
local function dessinerPortes(ox, oy, u, d)
	local h = H()
	h.FondCarte(ox, oy, 330 * u, 62 * u, u, STYLE_PILULE)
	h.TexteEspace(d.gare and "TERMINUS" or "PORTES OUVERTES", "titre", 12.5, ox + 24 * u, oy + base(h, 11, 16, "titre", 12.5) * u,
		VERT_CLAIR, 0.06, u)
end

local function portes(h, k, maintenant)
	local t = KvnBus.Tour()
	if not t or not t.portes or t.absentDepuis or not KvnBus.MonBus() then return end
	local f = math.Clamp((CurTime() - t.portes.debut) / math.max(0.1, t.portes.duree), 0, 1)
	local w, hh = 330, 62
	local x, y = h.W / 2 - w / 2 * k, 786 * k

	dP.gare = t.etape > #t.arrets
	h.Poser(h.Sprite("bus_portes", dP.gare and 1 or 0, 0, 330, 62, MG, dessinerPortes, dP), x, y, 1)
	local reste = math.max(0, t.portes.duree - (CurTime() - t.portes.debut))
	h.Texte(string.format("%.1f s", reste):gsub("%.", ","), "fort", 13, x + (w - 24) * k, y + base(h, 11, 16, "fort", 13) * k,
		CRAIE66, 2, k)
	local bx, by, bw = x + 24 * k, y + 40 * k, (w - 48) * k
	KvnBus.Trait(bx, by, bx + bw, by, 8 * k, PISTE)
	if f > 0 then
		local fx = bx + bw * f
		KvnBus.Trait(bx, by, fx, by, 8 * k, VERT)
		KvnBus.Lueur(fx, by, 18 * k, VERT_CLAIR, 0.8)
		KvnBus.Point(fx, by, 5 * k, VERT_PALE)
	end
end



local Y0 = 128
local function decalage()
	local NV = KAVEN and KAVEN.Niveaux
	if NV and isfunction(NV.EnAttente) then
		local ok, n = pcall(NV.EnAttente, LocalPlayer())
		if ok and (tonumber(n) or 0) > 0 then return 44 end
	end
	return 0
end

local function couche(maintenant, dt)
	if not KvnBus.EnService() then return end
	local h = H()
	local k = h.k
	local p = LocalPlayer()
	local y = (Y0 + decalage()) * k
	local t = KvnBus.Tour()
	local bus = KvnBus.MonBus()

	if t then
		if t.absentDepuis then
			local reste = math.max(0, C.Absence - (CurTime() - t.absentDepuis))
			local d = majInfo(h, "REMONTE DANS TON BUS", CORAIL_CLAIR, CORAIL, "Ta tournée t'attend.",
				"Annulée dans " .. KvnBus.Chrono(reste))
			h.Poser(h.Sprite("bus_info", d.version, 0, LW, 76, MG, dessinerInfo, d), 40 * k, y, 1)
		else
			local d = majLigne(h, t)
			if d then
				local sp = h.Sprite("bus_ligne", d.version, 0, LW, LH, MG, dessinerLigne, d)
				h.Poser(sp, 40 * k, y, 1)

				local ox, oy = 40 * k, y
				local dist = G.longueur and KvnBus.Distance(G.longueur) or ""
				if bus and dist ~= "" then
					h.Texte(dist, "titre", 16, ox + (LW - 14) * k, oy + base(h, 31, 20, "titre", 16) * k, VERT_CLAIR, 2, k)
				end
				local ecoule = CurTime() - t.debut
				local retard = ecoule > t.conseille
				h.Texte(KvnBus.Chrono(ecoule), "titre", 15, ox + 14 * k, oy + base(h, 110, 18, "titre", 15) * k,
					retard and ORANGE or CRAIE, 0, k)
				local wC = h.Largeur(KvnBus.Chrono(ecoule), "titre", 15)
				h.Texte(retard and "en retard" or ("sur " .. KvnBus.Chrono(t.conseille)), "moyen", 12.5,
					ox + (14 + wC + 6) * k, oy + base(h, 112, 16, "moyen", 12.5) * k, retard and ORANGE or CRAIE46, 0, k)
				h.Texte(KvnBus.Argent(t.gagne), "titre", 15, ox + (LW - 14) * k, oy + base(h, 110, 18, "titre", 15) * k, JAUNE, 2, k)
			end
		end
	else
		local fin = KvnBus.DerniereFin
		local depuisFin = fin and (RealTime() - fin.recu) or math.huge
		if depuisFin < 8 then
			if dF.r ~= fin then
				dF.r = fin
				dF.total = "+" .. KvnBus.Argent(fin.total)
				dF.detail = "Ligne " .. fin.ligne .. " · " .. fin.arrets .. " arrêts · " .. KvnBus.Chrono(fin.duree)
				if fin.abime then
					dF.note, dF.couleurNote = "Bus abîmé : prime divisée par deux", CORAIL_CLAIR
				elseif fin.alheure then
					dF.note, dF.couleurNote = "À l'heure : prime +25 %", VERT_CLAIR
				else
					dF.note, dF.couleurNote = "En retard : pas de bonus", ORANGE
				end
				dF.alheure = fin.alheure
				dF.version = dF.version + 1
			end
			local a = math.min(1, depuisFin / 0.25) * math.Clamp((8 - depuisFin) / 0.3, 0, 1)
			h.Poser(h.Sprite("bus_fin", dF.version, 0, LW, 100, MG, dessinerFin, dF), (40 - 20 * (1 - math.min(1, depuisFin / 0.25))) * k, y, a)
		else
			local d
			if bus then
				d = majInfo(h, "EN SERVICE", VERT_CLAIR, VERT, "Ta ligne arrive.", "Prépare-toi à partir.")
			else
				d = majInfo(h, "EN SERVICE", VERT_CLAIR, VERT, "Monte au volant de ton bus.", "Dépôt des bus : gare routière.")
			end
			h.Poser(h.Sprite("bus_info", d.version, 0, LW, 76, MG, dessinerInfo, d), 40 * k, y, 1)
		end
	end

	if t then
		repere(h, k, maintenant)
		portes(h, k, maintenant)

		if bus and not t.portes and G.cible and h.IndiceContexte then
			local R = KvnBus.Reseau()
			local dedans
			if G.cible.gare then dedans = KvnBus.DansGare(bus:GetPos())
			elseif G.cible.arret then dedans = KvnBus.DansZone(G.cible.arret, bus:GetPos()) end
			if dedans and R then h.IndiceContexte("Arrête le bus : les portes s'ouvrent à l'arrêt complet") end
		end
	end
end

local function poser()
	local h = H()
	if not (h and h.Couche and h.Sprite) then return false end
	h.Couche("bus", 13, couche)
	return true
end
if not poser() then
	hook.Add("InitPostEntity", "KvnBus_Hud", function()
		if not poser() then MsgC(C.Couleurs.vert, "[Kaven Bus] ", color_white, "HUD : la boîte à outils de kvn_police est absente\n") end
	end)
end

