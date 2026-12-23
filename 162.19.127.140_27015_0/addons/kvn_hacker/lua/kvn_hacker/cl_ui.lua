-- oink.industries
-- lua source: addons/kvn_hacker/lua/kvn_hacker/cl_ui.lua










KvnHacker = KvnHacker or {}
local K = KvnHacker
local C = K.Config
local BF = K.BF
local T = K.Theme
local ISSUE, R = K.ISSUE, K.RAISON
K.UI = K.UI or {}
local U = K.UI

local W0, H0 = 1296, 810
local OX, OY, u = 0, 0, 1
local function X(v) return OX + v * u end
local function Y(v) return OY + v * u end
local function S(v) return v * u end




local zones, nZones = {}, 0
local function zone(x, y, w, h, quoi, idx)
	nZones = nZones + 1
	local z = zones[nZones]
	if not z then z = {} zones[nZones] = z end
	z.x, z.y, z.w, z.h, z.quoi, z.idx = x, y, w, h, quoi, idx
end
local souris = { x = -1, y = -1 }
local ciseau = { 0, 0, 0, 0 }
local function survole(x, y, w, h) return souris.x >= x and souris.x <= x + w and souris.y >= y and souris.y <= y + h end



local function feux(x, cy)
	for i = 1, 3 do T.Rond(X(x + (i - 1) * 21), Y(cy), S(6.5), T.Feux[i], 255) end
end



local function barres(x, yb, n, a, c)
	for i = 1, 4 do
		local h = 6 + 4.5 * i
		T.Rect(X(x + (i - 1) * 7.5), Y(yb - h), S(5), S(h), c or T.Blanc, i <= n and a or a * 0.22)
	end
end




local FX, FY, FW, FH = 0, 0, W0, H0

local function fenetre(titre, sousTitre)
	T.FondCourant = T.Fond
	T.Rect(X(0), Y(0), S(W0), S(H0), T.Fenetre, 255)
	T.FondCourant = T.Fenetre

	T.Degrade(X(0), Y(0), S(W0), S(140), T.Blanc, 9)
	T.Rect(X(0), Y(48), S(W0), math.max(1, S(1)), T.Blanc, 16)
	feux(22, 24)
	local tw = T.Texte(titre, "moyen", S(17), X(W0 / 2), Y(14), T.Blanc, T.A2, 1)
	if sousTitre then T.Mono(sousTitre, X(W0 / 2) + tw / 2 + S(8), Y(16), S(13), T.Blanc, T.A3) end
end

local function pastille(xd, cy, texte, c, aPoint, droite)
	local tw = T.MonoLargeur(texte, S(13)) / u
	local w = tw + 34
	local x = droite and xd - w or xd
	T.Boite("plein", X(x), Y(cy - 13), S(w), S(26), S(13), T.Blanc, 14)
	T.Rond(X(x + 13), Y(cy), S(3.5), c, aPoint or 255)
	T.Mono(texte, X(x + 24), Y(cy - 8.5), S(13), T.Blanc, T.A1)
	return w
end

local function mmss(s)
	s = math.max(0, math.ceil(s))
	return string.format("%02d:%02d", math.floor(s / 60), s % 60)
end


local adresses = {}
local function adresse(idx, nom)
	local cle = idx .. nom
	local a = adresses[cle]
	if a then return a end
	local h = tonumber(util.CRC(cle)) or 0
	a = string.format("%02x:%02x:%02x:%02x", h % 256, math.floor(h / 256) % 256, math.floor(h / 65536) % 256, (idx * 37) % 256)
	adresses[cle] = a
	return a
end



local RAISONS = {
	[R.STAFF] = "staff", [R.INACTIF] = "inactif", [R.ZONE_SURE] = "zone sûre", [R.A_TERRE] = "hors ligne",
	[R.MENOTTE] = "menotté", [R.CELLULE] = "en cellule", [R.HORS_RESEAU] = "hors réseau", [R.CIBLE] = "déjà ciblé",
}
local function raisonTexte(a)
	if a.raison == R.PROTEGE then return "protégé · " .. a.minutes .. " min" end
	return RAISONS[a.raison] or "indisponible"
end

local defil = 0
local LIGNE, ECART_L, VISIBLES = 66, 8, 7
local survolIdx



local function radar(t, x, y, w, h, liste, libre)
	T.Boite("plein", X(x), Y(y), S(w), S(h), S(14), T.Blanc, 6)
	T.Boite("filet", X(x), Y(y), S(w), S(h), S(14), T.Blanc, 16)
	local ray = math.min(w - 64, h - 92) / 2

	local cx, cy = x + w / 2, y + (h - 36) / 2
	for i = 1, 4 do T.Anneau(X(cx), Y(cy), S(ray * i / 4), T.Blanc, i == 4 and 40 or 18) end
	T.Rect(X(cx - ray), Y(cy), S(2 * ray), math.max(1, S(1)), T.Blanc, 9)
	T.Rect(X(cx), Y(cy - ray), math.max(1, S(1)), S(2 * ray), T.Blanc, 9)
	local ang = (t * 90) % 360
	T.Balayage(X(cx), Y(cy), S(ray), ang, T.Vert, 80)
	T.Triangle(X(cx), Y(cy - 1), S(13), "h", T.Sarcelle, 255)
	local yaw = EyeAngles().y
	for i = 1, #liste do
		local a = liste[i]
		local rel = math.rad((a.cap or 0) - yaw)
		local r = math.min(1, a.d / C.RayonScan) * ray
		local px, py = cx - math.sin(rel) * r, cy - math.cos(rel) * r
		local ok = a.raison == R.OK and libre
		local depuis = (ang - math.deg(math.atan2(px - cx, cy - py))) % 360
		local ping = math.max(0, 1 - depuis / 140)
		local vu = survolIdx == a.idx
		if vu then T.Halo(X(px), Y(py), S(46), S(46), T.Sarcelle, 170, true) end
		T.Rond(X(px), Y(py), S(vu and 6 or 4.5), vu and T.Sarcelle or T.Blanc, ok and (140 + 115 * ping) or 60)
		if vu then T.Texte(a.nom, "moyen", S(14), X(px + 11), Y(py - 24), T.Blanc, T.A1) end
	end
	T.Mono("rayon 20 m · vue de dessus", X(cx), Y(cy + ray + 22), S(12), T.Blanc, T.A3, 1)
end

local function bureau(t)
	local fx, fy, fw, fh = FX, FY, FW, FH
	local delai = math.max(0, U.Scan.delai - (RealTime() - U.Scan.recu))
	local libre = delai <= 0.5
	fenetre("kvn-shell", "~/scan")

	if not K.Actif() then
		pastille(fx + fw - 18, fy + 24, "Réseau coupé", T.Orange, 255, true)
	elseif libre then
		pastille(fx + fw - 18, fy + 24, "VPN prêt", T.Vert, 255, true)
	else
		pastille(fx + fw - 18, fy + 24, "Prochain piratage dans " .. mmss(delai), T.Orange, 255, true)
	end

	local liste = U.Scan.appareils
	local n = #liste
	local cx, y = fx + 40, fy + 78
	local RW = 420
	local LW = fw - 80 - RW - 32
	local ty = fy + fh - 112
	radar(t, fx + fw - 40 - RW, y, RW, ty - 18 - y, liste, libre)

	T.Texte("APPAREILS À PORTÉE", "fort", S(14), X(cx), Y(y + 2), T.Blanc, T.A2)
	T.Mono(n == 0 and "aucun" or (n .. (n > 1 and " appareils" or " appareil")), X(cx + LW), Y(y + 3), S(13), T.Blanc, T.A3, 2)
	y = y + 32
	survolIdx = nil
	if n == 0 then
		local hy = y + (ty - 18 - y) / 2 - 40
		barres(cx + LW / 2 - 13, hy, 0, 255)
		T.Texte("Aucun appareil à portée.", "moyen", S(22), X(cx + LW / 2), Y(hy + 18), T.Blanc, T.A1, 1)
		T.Texte("Rapproche-toi.", "texte", S(17), X(cx + LW / 2), Y(hy + 50), T.Blanc, T.A2, 1)
	else
		defil = math.Clamp(defil, 0, math.max(0, n - VISIBLES))
		for i = defil + 1, math.min(n, defil + VISIBLES) do
			local a = liste[i]
			local ry = y + (i - defil - 1) * (LIGNE + ECART_L)
			local ok = a.raison == R.OK and libre
			local hover = survole(cx, ry, LW, LIGNE)
			if hover then survolIdx = a.idx end
			local actif = ok and hover
			local aR = ok and 1 or 0.45
			T.Boite("plein", X(cx), Y(ry), S(LW), S(LIGNE), S(12), T.Blanc, actif and 16 or 8)
			T.Boite("filet", X(cx), Y(ry), S(LW), S(LIGNE), S(12), T.Blanc, actif and 36 or 15)
			local m = a.d * 0.01905
			barres(cx + 20, ry + LIGNE / 2 + 11, m <= 5 and 4 or m <= 10 and 3 or m <= 15 and 2 or 1, 230 * aR)
			T.Texte("iPhone de " .. a.nom, "moyen", S(20), X(cx + 64), Y(ry + 11), T.Blanc, T.A1 * aR)
			T.Mono(adresse(a.idx, a.nom), X(cx + 64), Y(ry + 39), S(13), T.Blanc, T.A3 * aR)
			local dx = cx + LW - 18
			if a.raison ~= R.OK then
				local txt = raisonTexte(a)
				local w = T.MonoLargeur(txt, S(13)) / u + 28
				T.Boite("plein", X(dx - w), Y(ry + LIGNE / 2 - 14), S(w), S(28), S(14), T.Blanc, 12)
				T.Mono(txt, X(dx - w / 2), Y(ry + LIGNE / 2 - 8.5), S(13), T.Blanc, T.A2, 1)
			else

				local bx = dx - 18
				T.Rond(X(bx), Y(ry + LIGNE / 2), S(18), T.Sarcelle, actif and 255 or (libre and 40 or 14))
				T.Triangle(X(bx + 1.5), Y(ry + LIGNE / 2), S(11), "d", actif and T.Fond or T.Sarcelle, libre and 255 or 90)
				T.Mono(string.format("%d m", math.max(1, math.Round(m))), X(bx - 32), Y(ry + LIGNE / 2 - 10), S(16), T.Blanc, T.A2 * aR, 2)
				if ok then zone(cx, ry, LW, LIGNE, "cibler", a.idx) end
			end
		end
		if n > VISIBLES then
			T.Mono(string.format("%d-%d sur %d · molette", defil + 1, math.min(n, defil + VISIBLES), n), X(cx + LW / 2),
				Y(y + VISIBLES * (LIGNE + ECART_L) + 2), S(12), T.Blanc, T.A3, 1)
		end
	end


	T.Rect(X(fx + 1), Y(ty), S(fw - 2), S(1), T.Blanc, 14)
	T.FondCourant = T.Fond
	T.Rect(X(fx + 1), Y(ty + 1), S(fw - 2), S(110), T.Noir, 70)
	T.FondCourant = T.Fenetre
	local lh = 24
	T.Mono("> vpn --etat", X(cx), Y(ty + 16), S(14), T.Vert, 150)
	local tunnel = not K.Actif() and "réseau coupé · aucun tunnel"
		or (libre and "tunnel prêt · 5 rebonds · aes-256" or ("tunnel en refroidissement · " .. mmss(delai)))
	T.Mono(tunnel, X(cx + 200), Y(ty + 16), S(14), T.Vert, 110)
	local ligne = "> scan --rayon 20m ... " .. (n == 0 and "aucun appareil" or (n .. (n > 1 and " appareils" or " appareil")))
	T.Mono(ligne, X(cx), Y(ty + 16 + lh), S(14), T.Vert, 230)
	if (t % 1) < 0.55 then
		local lx = X(cx) + T.MonoLargeur(ligne .. " ", S(14))
		T.Rect(lx, Y(ty + 16 + lh + 2), S(9), S(16), T.Vert, 200)
	end
	T.Mono("clic sur un appareil pour lancer le piratage · clic droit ou Échap pour fermer", X(cx), Y(ty + 16 + 2 * lh + 6), S(12), T.Blanc, T.A3)
end



local VILLES = { "FR", "IS", "EE", "PA", "KR", "NO", "SG", "PE", "GE", "CA", "NG", "AR" }

local function montee(t, j)
	local fx, fy, fw, fh = FX, FY, FW, FH
	fenetre("vpn", "connexion")
	local reste = j.depart * engine.TickInterval() - CurTime()
	local k = math.Clamp(1 - reste / C.MonteeVPN, 0, 1)

	local cy = fy + fh / 2 - 40
	local x0, x1 = fx + 230, fx + fw - 230
	local etapes = 5
	for i = 1, etapes do
		local px = x0 + (x1 - x0) * (i - 1) / (etapes - 1)
		local allume = k >= (i - 1) / etapes
		if i > 1 then
			local qx = x0 + (x1 - x0) * (i - 2) / (etapes - 1)
			local f = math.Clamp((k - (i - 2) / etapes) * etapes, 0, 1)
			T.Rect(X(qx + 22), Y(cy), S((px - qx - 44)), S(2), T.Blanc, 22)
			T.Rect(X(qx + 22), Y(cy), S((px - qx - 44) * f), S(2), T.Vert, 200)
		end
		T.Boite("plein", X(px - 22), Y(cy - 22), S(44), S(44), S(22), allume and T.Vert or T.Blanc, allume and 40 or 10)
		T.Boite("filet", X(px - 22), Y(cy - 22), S(44), S(44), S(22), allume and T.Vert or T.Blanc, allume and 200 or 40)
		local v = VILLES[(j.etat.graine + i * 7) % #VILLES + 1]
		T.Mono(v, X(px), Y(cy - 9), S(15), allume and T.Vert or T.Blanc, allume and 255 or T.A3, 1)
	end
	T.Texte("Tunnel chiffré, " .. etapes .. " rebonds", "moyen", S(22), X(fx + fw / 2), Y(cy + 64), T.Blanc, T.A1, 1)
	T.Texte("Connexion à l'iPhone de " .. j.nom, "texte", S(17), X(fx + fw / 2), Y(cy + 98), T.Blanc, T.A2, 1)
end



local CW, CG = 96, 14
local PAS = 52
local DEMI = 4.4
local secousse = 0
local moins = {}
local verrouA = {}


function U.Retour(res, j)
	local t = RealTime()
	if res == "erreur" then
		secousse = t
		moins[#moins + 1] = t
		if #moins > 4 then table.remove(moins, 1) end
		if U.Son then U.Son("erreur") end
	else
		verrouA[j.dernier and j.dernier.k or 0] = t
		if U.Son then U.Son(j.etat.fini and "verrou_fin" or "verrou") end
	end
end

local function lettre(n) return string.sub(BF.Alphabet, n, n) end

local function colonne(e, k, x, yc, maintenant, ti)
	local partie = e.partie
	local actif = k == e.k and not e.fini
	local trouve = k < e.k or (e.fini and true)
	local top, bas = yc - DEMI * PAS, yc + DEMI * PAS

	T.Boite("plein", X(x), Y(top), S(CW), S(bas - top), S(10), T.Blanc, actif and 10 or 5)
	if actif then
		T.Boite("filet", X(x), Y(top), S(CW), S(bas - top), S(10), k == e.r.Colonnes and T.Rouge or T.Blanc, k == e.r.Colonnes and 120 or 60)
	elseif trouve then
		T.Boite("filet", X(x), Y(top), S(CW), S(bas - top), S(10), T.Vert, 70)
	end
	if trouve then

		local c = partie.colonnes[k]
		for off = -4, 4 do
			if off ~= 0 then
				local n = c.bande[(c.j - off - 1) % partie.boucle + 1]
				T.Mono(lettre(n), X(x + CW / 2), Y(yc + off * PAS - 24), S(48), T.Blanc, 10 * math.Clamp((DEMI - math.abs(off)) / 1.2, 0, 1), 1)
			end
		end
		local vt = verrouA[k]
		local f = vt and math.Clamp((RealTime() - vt) / 0.25, 0, 1) or 1
		if f < 1 then T.Halo(X(x + CW / 2), Y(yc), S(220 * (1 - f) + 120), S(220 * (1 - f) + 120), T.Vert, 120 * (1 - f), true) end
		T.Mono(lettre(c.lettre), X(x + CW / 2), Y(yc - 24 - 6 * (1 - f)), S(48 + 10 * (1 - f)), T.Vert, 255, 1)
		return
	end
	local c = partie.colonnes[k]
	render.SetScissorRect(math.max(ciseau[1], math.floor(X(x))), math.max(ciseau[2], math.floor(Y(top))),
		math.min(ciseau[3], math.ceil(X(x + CW))), math.min(ciseau[4], math.ceil(Y(bas))), true)
	local t
	if actif then
		t = maintenant - e.debut * ti
	else

		t = maintenant - e.depart * ti
	end
	local p = c.p0 + c.v * t
	local i0 = math.floor(p - DEMI)
	local L = partie.boucle
	for i = i0, i0 + math.ceil(2 * DEMI) + 1 do
		local off = p - i
		if math.abs(off) <= DEMI then
			local ly = yc + off * PAS

			local bord = math.Clamp((DEMI - math.abs(off)) / 1.2, 0, 1)
			local n = c.bande[(i - 1) % L + 1]
			local estBonne = actif and ((i - c.j) % L == 0)
			if estBonne then

				local avance = -off / c.v
				local rouge = avance <= e.r.Annonce and avance >= -0.25
				if rouge then
					local dedans = math.abs(off) <= e.r.Viseur
					local ab = math.Clamp(1 - avance / e.r.Annonce, 0.35, 1)
					if dedans then T.Halo(X(x + CW / 2), Y(ly), S(150), S(110), T.Rouge, 150, true) end
					T.Mono(lettre(n), X(x + CW / 2), Y(ly - 24), S(48), T.Rouge, 255 * bord, 1)

					T.Mono("[", X(x + 10), Y(ly - 17), S(30), T.Rouge, 230 * ab * bord)
					T.Mono("]", X(x + CW - 10), Y(ly - 17), S(30), T.Rouge, 230 * ab * bord, 2)
				else
					T.Mono(lettre(n), X(x + CW / 2), Y(ly - 24), S(48), T.Blanc, T.A1 * bord, 1)
				end
			else
				T.Mono(lettre(n), X(x + CW / 2), Y(ly - 24), S(48), T.Blanc, (actif and T.A1 or 30) * bord, 1)
			end
		end
	end
	render.SetScissorRect(ciseau[1], ciseau[2], ciseau[3], ciseau[4], true)
end

local function brute(t, j)
	local e = j.etat
	local ti = engine.TickInterval()
	local maintenant = CurTime()
	local fx, fy, fw, fh = FX, FY, FW, FH

	fenetre("BRUTEFORCE.EXE", "· iPhone de " .. j.nom)
	local dt = RealTime() - secousse
	local dx = dt < 0.12 and math.sin(dt * 120) * 7 * (1 - dt / 0.12) or 0
	local ox = OX
	OX = OX + S(dx)


	local reste = e.fin * ti - maintenant
	local cVPN = reste < 5 and T.Rouge or reste < 10 and T.Orange or T.Blanc
	local pouls = reste < 5 and (0.6 + 0.4 * math.abs(math.sin(t * 6))) or 1
	local px = fx + fw - 18
	local txt = "VPN " .. mmss(reste)
	local w = T.MonoLargeur(txt, S(15)) / u + 46
	T.Boite("plein", X(px - w), Y(fy + 11), S(w), S(26), S(13), cVPN, reste < 10 and 40 or 14)
	T.Triangle(X(px - w + 17), Y(fy + 24), S(9), "h", cVPN, 255 * pouls)
	T.Mono(txt, X(px - w + 30), Y(fy + 15), S(15), cVPN, 255 * pouls)
	for i = #moins, 1, -1 do
		local f = (RealTime() - moins[i]) / 0.9
		if f >= 1 then
			table.remove(moins, i)
		else
			T.Mono("-" .. math.floor(e.r.Penalite) .. " s", X(px - w / 2), Y(fy + 44 + 20 * f), S(16), T.Rouge, 255 * (1 - f), 1)
		end
	end


	local nC = e.r.Colonnes
	local largeur = nC * CW + (nC - 1) * CG
	local x0 = fx + (fw - largeur) / 2

	local bloc = 2 * DEMI * PAS + 22 + 42
	local yc = fy + 48 + ((fh - 52 - 20 - 48) - bloc) / 2 + DEMI * PAS
	local hv = 2 * e.r.Viseur * PAS
	for k = 1, nC do colonne(e, k, x0 + (k - 1) * (CW + CG), yc, maintenant, ti) end

	T.Rect(X(x0 - 6), Y(yc - hv / 2), S(largeur + 12), S(hv), T.Blanc, 16)
	T.Rect(X(x0 - 6), Y(yc - hv / 2), S(largeur + 12), math.max(1, S(1.5)), T.Blanc, 120)
	T.Rect(X(x0 - 6), Y(yc + hv / 2), S(largeur + 12), math.max(1, S(1.5)), T.Blanc, 120)
	T.Triangle(X(x0 - 22), Y(yc), S(16), "d", T.Blanc, 230)
	T.Triangle(X(x0 + largeur + 22), Y(yc), S(16), "g", T.Blanc, 230)
	if e.k == nC and not e.fini then
		local cx = x0 + (nC - 1) * (CW + CG) + CW / 2
		T.Texte("DERNIÈRE", "fort", S(12), X(cx), Y(yc - DEMI * PAS - 22), T.Rouge, 230, 1)
	end


	local my = yc + DEMI * PAS + 22
	local lbl = "mot de passe :"
	local lw = T.MonoLargeur(lbl, S(16)) / u
	local cases = nC * 34 + (nC - 1) * 8
	local mx = fx + (fw - (lw + 18 + cases)) / 2
	T.Mono(lbl, X(mx), Y(my + 11), S(16), T.Blanc, T.A2)
	local sx = mx + lw + 18
	for k = 1, nC do
		local bx = sx + (k - 1) * 42
		local trouvee = k < e.k or e.fini
		local vt = verrouA[k]
		local f = vt and math.Clamp((RealTime() - vt) / 0.18, 0, 1) or 1
		local gonfle = (1 - f) * 5
		T.Boite("plein", X(bx - gonfle), Y(my - gonfle), S(34 + 2 * gonfle), S(42 + 2 * gonfle), S(8), trouvee and T.Vert or T.Blanc, trouvee and 34 or 9)
		if trouvee then
			T.Mono(lettre(e.partie.colonnes[k].lettre), X(bx + 17), Y(my + 6), S(26), T.Vert, 255, 1)
		elseif k == e.k and (t % 1) < 0.55 then
			T.Rect(X(bx + 9), Y(my + 33), S(16), S(2.5), T.Blanc, T.A1)
		else
			T.Mono("_", X(bx + 17), Y(my + 6), S(26), T.Blanc, T.A3, 1)
		end
	end


	local by = fy + fh - 52
	local cib = Entity(j.cible)
	if IsValid(cib) then
		local moi = LocalPlayer():GetPos()
		local p = cib:GetPos()
		local d = moi:Distance(p)
		local c = d > C.RayonSignal and T.Rouge or d > C.RayonScan and T.Orange or T.Blanc
		local n = d <= 525 and 4 or d <= 790 and 3 or d <= 1050 and 2 or 1
		barres(fx + 36, by + 21, n, 235, c)
		T.Mono(string.format("%d m", math.Round(d * 0.01905)), X(fx + 74), Y(by + 3), S(15), c, 235)
		local cap = math.deg(math.atan2(p.y - moi.y, p.x - moi.x))
		T.Anneau(X(fx + 138), Y(by + 12), S(15), c, 90)
		T.Fleche(X(fx + 138), Y(by + 12), S(15), EyeAngles().y - cap, c, 235)
	end

	if U.Abandon then
		local m = "Rappuie sur Échap ou clic droit pour abandonner : la police sera prévenue."
		local mw = T.Largeur(m, "moyen", S(17)) / u + 40
		T.Boite("plein", X(fx + fw / 2 - mw / 2), Y(by - 8), S(mw), S(36), S(18), T.Rouge, 60)
		T.Texte(m, "moyen", S(17), X(fx + fw / 2), Y(by - 1), T.Blanc, 255, 1)
	elseif U.Signal then
		local r = math.max(0, U.Signal.fin - RealTime())
		local m = string.format("SIGNAL FAIBLE · rapproche-toi · %.1f s", r)
		m = string.gsub(m, "%.", ",", 1)
		local mw = T.MonoLargeur(m, S(15)) / u + 64
		local p = 0.55 + 0.45 * math.abs(math.sin(t * 5))
		T.Boite("plein", X(fx + fw / 2 - mw / 2), Y(by - 8), S(mw), S(36), S(18), T.Orange, 50 * p)
		barres(fx + fw / 2 - mw / 2 + 18, by + 21, 1, 255)
		T.Mono(m, X(fx + fw / 2 - mw / 2 + 52), Y(by + 1), S(15), T.Orange, 255)
	else
		local m1, m2, m3 = " quand la lettre ", "ROUGE", " passe dans le viseur"
		local wk = T.MonoLargeur("ESPACE", S(14)) / u + 26
		local w1, w2, w3 = T.Largeur(m1, "texte", S(17)) / u, T.Largeur(m2, "fort", S(17)) / u, T.Largeur(m3, "texte", S(17)) / u
		local x = fx + (fw - (wk + w1 + w2 + w3)) / 2
		T.Boite("plein", X(x), Y(by - 4), S(wk), S(28), S(7), T.Blanc, 22)
		T.Boite("filet", X(x), Y(by - 4), S(wk), S(28), S(7), T.Blanc, 70)
		T.Mono("ESPACE", X(x + wk / 2), Y(by + 2), S(14), T.Blanc, T.A1, 1)
		x = x + wk
		T.Texte(m1, "texte", S(17), X(x), Y(by), T.Blanc, T.A2)
		T.Texte(m2, "fort", S(17), X(x + w1), Y(by), T.Rouge, 255)
		T.Texte(m3, "texte", S(17), X(x + w1 + w2), Y(by), T.Blanc, T.A2)
	end
	OX = ox
end



local function fin(t, f)
	local fx, fy, fw, fh = FX, FY, FW, FH
	local age = RealTime() - f.t
	local apparait = math.Clamp(age / 0.35, 0, 1)
	local reussi = f.issue == ISSUE.REUSSITE
	local echec = K.EstEchec(f.issue)
	fenetre("BRUTEFORCE.EXE", reussi and "terminé" or "interrompu")
	local cx, cy = fx + fw / 2, fy + fh / 2 - 30
	local c = reussi and T.Vert or echec and T.Rouge or T.Blanc
	T.Halo(X(cx), Y(cy), S(760), S(420), c, 70 * apparait, true)
	local titre = reussi and "ACCÈS AUTORISÉ" or echec and "TRACE DÉTECTÉE" or "APPAREIL HORS LIGNE"
	T.Texte(titre, "titre", S(56), X(cx), Y(cy - 54 + 8 * (1 - apparait)), c, 255 * apparait, 1)
	if reussi then
		T.Texte("+" .. string.gsub(string.format("%d", f.gain), "(%d)(%d%d%d)$", "%1 %2") .. " $", "fort", S(34), X(cx), Y(cy + 24), T.Blanc, 255 * apparait, 1)
		T.Mono("trousseau ouvert · virement passé · trace effacée", X(cx), Y(cy + 84), S(14), T.Vert, 200 * apparait, 1)
	elseif echec then
		local pourquoi = f.issue == ISSUE.VPN and "Le VPN est tombé." or f.issue == ISSUE.SIGNAL and "Signal perdu : la cible s'est éloignée."
			or "Connexion abandonnée."
		T.Texte(pourquoi, "moyen", S(22), X(cx), Y(cy + 24), T.Blanc, 255 * apparait, 1)
		T.Texte("La police te suit pendant " .. C.Trace .. " s, et tu es recherché.", "texte", S(18), X(cx), Y(cy + 58), T.Blanc, T.A2 * apparait, 1)
		T.Mono("ip exposée · traçage en cours · " .. mmss(C.Trace - age), X(cx), Y(cy + 100), S(14), T.Rouge, 210 * apparait, 1)
	else
		T.Texte("Piratage annulé. Rien n'est perdu, rien n'est gagné.", "moyen", S(20), X(cx), Y(cy + 24), T.Blanc, T.A2 * apparait, 1)
	end
end





function U.Peindre(x, y, w, h, alpha)
	if not T or not T.Mat then return end
	OX, OY = x, y
	u = h / H0
	T.A = math.Clamp(alpha or 1, 0, 1)
	local t = RealTime()

	local P = K.PC
	local rx, ry
	if P and P.Rect then rx, ry = P.Rect() end
	souris.x, souris.y = -1, -1
	if rx == x and ry == y and vgui.CursorVisible() then
		local mx, my = input.GetCursorPos()
		souris.x, souris.y = (mx - x) / u, (my - y) / u
	end
	nZones = 0
	ciseau[1], ciseau[2], ciseau[3], ciseau[4] = math.floor(x), math.floor(y), math.ceil(x + w), math.ceil(y + h)
	render.SetScissorRect(ciseau[1], ciseau[2], ciseau[3], ciseau[4], true)
	local j = U.Jeu
	if j then
		if CurTime() < j.depart * engine.TickInterval() then montee(t, j) else brute(t, j) end
	elseif U.Fin and U.EcranFin() then
		fin(t, U.Fin)
	else
		bureau(t)
	end
	render.SetScissorRect(0, 0, 0, 0, false)
	T.A = 1
	T.FondCourant = T.Fond
	surface.SetDrawColor(255, 255, 255, 255)
	draw.NoTexture()
end




hook.Add("GUIMousePressed", "KvnHacker_Clic", function(code)
	if code ~= MOUSE_LEFT or U.Phase() ~= "bureau" or U.EcranFin() then return end
	for i = 1, nZones do
		local z = zones[i]
		if souris.x >= z.x and souris.x <= z.x + z.w and souris.y >= z.y and souris.y <= z.y + z.h then
			if z.quoi == "cibler" then U.Cibler(z.idx) end
			return
		end
	end
end)



hook.Add("InitPostEntity", "KvnHacker_Molette", function()
	local monde = vgui.GetWorldPanel()
	if not IsValid(monde) or monde.KvnHackerMolette then return end
	monde.KvnHackerMolette = true
	local origine = monde.OnMouseWheeled
	monde.OnMouseWheeled = function(self, delta)
		if U.Phase() == "bureau" and not U.EcranFin() then
			defil = math.max(0, defil - delta)
			return true
		end
		if origine then return origine(self, delta) end
	end
end)

