-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/87db-afk-vues.lua











KAVEN.AFKVues = KAVEN.AFKVues or {}
local V = KAVEN.AFKVues
local D = KAVEN.AFKDessin
local P = D.P



local function nb(n)
	local s = tostring(math.floor((tonumber(n) or 0) + 0.5))
	local r = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (r:gsub("^ ", ""))
end
V.nb = nb
local function argent(n) return nb(n) .. " $" end
V.argent = argent
local function mmss(s) s = math.max(0, math.ceil(s)) return string.format("%d:%02d", math.floor(s / 60), s % 60) end
local function duree(s)
	s = math.max(0, math.floor(s))
	local h, m = math.floor(s / 3600), math.floor((s % 3600) / 60)
	if h > 0 then return string.format("%d h %02d", h, m) end
	if m > 0 then return m .. " min" end
	return s .. " s"
end
local function dans(s)
	s = math.max(0, s)
	if s >= 3600 then
		local h, m = math.floor(s / 3600), math.ceil((s % 3600) / 60)
		if m == 60 then h, m = h + 1, 0 end
		return m > 0 and string.format("dans %d h %02d", h, m) or string.format("dans %d h", h)
	end
	if s >= 60 then return "dans " .. math.ceil(s / 60) .. " min" end
	return "dans " .. math.ceil(s) .. " s"
end
local function fois(x) return "×" .. (tostring(math.Round(x, 2)):gsub("%.", ",")) end




V.T = V.T or {}
local T = V.T
V.Sale = true


function V.Calculer(E, cfg)
	local e = E.Etat
	if not e then return end
	local ecoule = RealTime() - (E.Recu or RealTime())
	local seconde = math.floor(ecoule)
	if not V.Sale and seconde == V.Seconde then return end
	V.Sale, V.Seconde = false, seconde
	local reste = math.max(0, (e.prochain or 0) - ecoule)
	local temps = (e.temps or 0) + ecoule
	local finJour = (e.jourReste or 0) <= 0
	T.finJour = finJour
	T.decompte = finJour and "Demain" or mmss(reste)
	T.note = finJour and "Reprend" or "Paie dans"
	T.paieLib = finJour and ("Tes " .. cfg.heuresMax .. " h du jour sont payées") or "Ta prochaine paie"
	T.part = finJour and 0 or math.Clamp(1 - reste / cfg.intervalle, 0, 1)
	T.sous = "toutes les " .. math.floor(cfg.intervalle / 60) .. " min"
	T.montant = nb(e.montant or 0)
	T.fid = "Fidélité " .. fois(e.mult or 1)
	T.vip = (e.vip and e.vip ~= "") and ("Carte " .. e.vip) or nil
	T.gagne = argent(e.gagne or 0)
	T.kristaux = nb(e.kristaux or 0)
	T.temps = duree(temps)


	local p = cfg.paliers
	local actuel = 1
	for i = 1, #p do if temps >= p[i].t then actuel = i end end
	local vipF = (e.montant or 0) / math.max(1, math.floor(cfg.gain * (e.mult or 1)))
	T.actuel = actuel
	T.paliers = T.paliers or {}
	for i = 1, #p do
		local r = T.paliers[i] or {}
		T.paliers[i] = r

		r.paie = argent(math.floor(math.floor(cfg.gain * p[i].m) * vipF + 0.5))
		r.quand = i == 1 and "Dès maintenant" or ("Après " .. math.floor(p[i].t / 3600) .. " h")
		r.mult = fois(p[i].m)
		if i < actuel then r.etat, r.mot = "fait", "Acquis"
		elseif i == actuel then r.etat, r.mot = "actuel", (i == #p) and "Au maximum" or "En cours"
		elseif i == actuel + 1 then r.etat, r.mot = "prochain", dans(p[i].t - temps)
		else r.etat, r.mot = "avenir", dans(p[i].t - temps) end
	end

	local rempli = actuel - 1
	if p[actuel + 1] then rempli = rempli + math.Clamp((temps - p[actuel].t) / (p[actuel + 1].t - p[actuel].t), 0, 1) end
	T.ligne = rempli / math.max(1, #p - 1)
	local kd = (e.kristalDans or -1) >= 0 and math.max(0, e.kristalDans - ecoule) or -1
	T.kristalDans = kd >= 0 and ("Les prochains " .. dans(kd)) or "Plus aujourd'hui, reviens demain"
	T.kParHeure = "+" .. cfg.kristauxParHeure .. " Kristaux"
	local resteH = (e.jourReste or 0) * cfg.intervalle / 3600
	T.jourPart = math.Clamp(1 - resteH / cfg.heuresMax, 0, 1)
	if finJour then
		T.jour = "Tes " .. cfg.heuresMax .. " h payées sont faites"
	elseif resteH >= 1 then
		T.jour = (tostring(math.Round(resteH, 1)):gsub("%.", ",")) .. " h payées encore possibles"
	else
		T.jour = math.Round(resteH * 60) .. " min payées encore possibles"
	end
end




V.Zones = {
	sons = { 1508, 40, 68, 68 },
	revenir = { 1592, 40, 264, 68 },
	jouer = { 892, 934, 156, 54 },
	fermerJeu = { 1194, 156, 52, 52 },
}


local function boutonPrincipal(z, texte, icone, survol, appui, attente)
	local x, y, w, h = z[1], z[2], z[3], z[4]
	local dy = appui and 3 or 0
	D.Neuf("plein16", x, y + 5, w, h, P.contour)
	D.Neuf("plein16", x, y + dy, w, h, P.contour)
	local face = attente and P.piste or (survol and P.menthe or P.lagon)
	D.Neuf("plein13", x + 3, y + 3 + dy, w - 6, h - 6, face, nil, P.contour)
	local tw = D.Largeur(texte, "titre", 20) / D.k
	local gx = x + (w - (24 + 10 + tw)) / 2
	D.Image(icone, gx, y + h / 2 - 12 + dy, 24, 24, P.encre)
	D.Texte(texte, "titre", 20, gx + 34, y + h / 2 + 7 + dy, P.encre)
end


local function boutonSecondaire(z, texte, icone, survol, appui)
	local x, y, w, h = z[1], z[2], z[3], z[4]
	local dy = appui and 1 or 0
	D.Neuf("plein16", x, y, w, h, survol and P.filet or P.carte2)
	D.Neuf("contour16", x, y, w, h, P.lagon, survol and 230 or 140, P.carte2)
	local tw = D.Largeur(texte, "titre", 20) / D.k
	local iw = icone and 26 or 0
	local gx = x + (w - (iw + tw)) / 2
	if icone then D.Image(icone, gx, y + h / 2 - 9 + dy, 18, 18, P.lagon) end
	D.Texte(texte, "titre", 20, gx + iw, y + h / 2 + 7 + dy, P.lagon, 0, nil, P.carte2)
end


local function puce(x, y, texte, fond, encre, css, h, surFond)
	css, h = css or 19, h or 44
	local w = D.Largeur(texte, "fort", css) / D.k + 36
	D.Neuf("plein10", x, y, w, h, fond, nil, surFond)
	D.Texte(texte, "fort", css, x + 18, y + h / 2 + css * 0.36, encre, 0, nil, fond)
	return w
end
V.Puce = puce


local function touche(x, base, texte, css)
	css = css or 15
	local w = math.max(26, D.Largeur(texte, "fort", css) / D.k + 18)
	local h = css + 10
	local y = base - css * 0.36 - h / 2
	D.Neuf("plein7", x, y + 3, w, h, P.cellule)
	D.Neuf("plein7", x, y, w, h, P.carte2)
	D.Texte(texte, "fort", css, x + w / 2, base, P.blanc, 1, nil, P.carte2)
	return w
end
V.Touche = touche









V.FONDS = { "ville1", "ville2", "ville3", "ville4" }
V.DUREE, V.FONDU = 24, 1.6
V.VOILE = 92


local function vue(nom, w, h, p, sens, a)
	local m = D.Mat[nom]
	if not m then return end
	local t = D.Tailles[nom] or { 1280, 720 }
	local s = math.max(w / t[1], h / t[2]) * (1.03 + 0.05 * p)
	local dw, dh = t[1] * s, t[2] * s
	local mx, my = (dw - w) / 2, (dh - h) / 2
	surface.SetMaterial(m)
	surface.SetDrawColor(255, 255, 255, a)
	surface.DrawTexturedRect(-mx + sens * mx * (p * 2 - 1) * 0.8, -my, dw, dh)
end


function V.Fond(w, h, ville, t)
	surface.SetDrawColor(D.LUT[P.fond.r], D.LUT[P.fond.g], D.LUT[P.fond.b], 255)
	surface.DrawRect(0, 0, w, h)
	if not ville then return end
	local n, du, fo = #V.FONDS, V.DUREE, V.FONDU
	t = t or 0
	local k = math.floor(t / du)
	local f = t - k * du
	local i = k % n + 1

	vue(V.FONDS[i], w, h, (f + fo) / (du + fo), i % 2 == 0 and 1 or -1, 255)
	if f > du - fo then
		local j = (k + 1) % n + 1
		vue(V.FONDS[j], w, h, (f - (du - fo)) / (du + fo), j % 2 == 0 and 1 or -1, 255 * (f - (du - fo)) / fo)
	end
	D.Couleur(P.fond, V.VOILE)
	surface.DrawRect(0, 0, w, h)
end



local function texteVille(texte, famille, css, x, base, c, align, a)
	D.Texte(texte, famille, css, x, base + 2, P.contour, align, (a or 255) * 0.75)
	return D.Texte(texte, famille, css, x, base, c, align, a)
end









function V.Ecran(E, cfg)
	V.Calculer(E, cfg)
	local t = T
	if not t.montant then return end
	local maintenant = RealTime()


	D.Image("logo", 64, 40, 68, 68)
	texteVille("Mode AFK", "titre", 34, 156, 72, P.blanc)
	texteVille("Personne ne te voit en ville, et tes gains tombent.", "moyen", 19, 156, 99, P.blanc, 0, 225)

	local z = V.Zones.sons
	D.Neuf("plein16", z[1], z[2], z[3], z[4], E.Survol == "sons" and P.carte2 or P.carte)
	D.Image("ic_hp", z[1] + 20, z[2] + 20, 28, 28, P.blanc)
	if E.SonsOn then D.Image("ic_ondes", z[1] + 20, z[2] + 20, 28, 28, P.blanc) else D.Image("ic_muet", z[1] + 20, z[2] + 20, 28, 28, P.corail) end
	boutonPrincipal(V.Zones.revenir, "Revenir en ville", "ic_fleche", E.Survol == "revenir", E.Appui == "revenir", E.Attente)


	local X0, X1 = 1280, 1816
	D.Neuf("heros", 1240, 156, 616, 364)
	local craie = P.craie
	D.Anneau(X0, 196, 176, 14, 1, P.piste, nil, craie)
	D.Anneau(X0, 196, 176, 14, t.part, P.lagon, nil, craie)
	D.Texte(t.note, "moyen", 16, X0 + 88, 254, P.encre2, 1, nil, craie)
	D.Texte(t.decompte, "titre", t.finJour and 30 or 44, X0 + 88, t.finJour and 298 or 302, P.encre, 1, nil, craie)
	D.Texte(t.sous, "moyen", 14, X0 + 88, 330, P.encre3, 1, nil, craie)

	local TX = 1492
	D.Texte(t.paieLib, "fort", 18, TX, 232, P.encre2, 0, nil, craie)

	local cm, cs = t.finJour and P.encre3 or P.encre, t.finJour and P.encre3 or P.lagonF
	local xp = TX - 3
	xp = xp + D.Texte("+", "titre", 32, xp, 270, cs, 0, nil, craie) + 6
	xp = xp + D.Texte(t.montant, "titre", 62, xp, 298, cm, 0, nil, craie) + 8
	D.Texte("$", "titre", 32, xp, 270, cs, 0, nil, craie)

	local xc = TX + puce(TX, 320, t.fid, P.lagonP, P.lagonF, 16, 36, craie) + 10
	if t.vip then
		local wv = D.Largeur(t.vip, "fort", 16) / D.k + 36
		if xc + wv <= X1 then puce(xc, 320, t.vip, P.orP, P.orF, 16, 36, craie)
		else puce(TX, 364, t.vip, P.orP, P.orF, 16, 36, craie) end
	end

	D.Filet(X0, 398, X1 - X0, 1, P.trait, nil, craie)
	D.Filet(1500, 414, 1, 70, P.trait, nil, craie)
	D.Filet(1652, 414, 1, 70, P.trait, nil, craie)


	local ev = E.Evenement
	local fondu = 0
	if ev and maintenant < ev.fin then fondu = math.Clamp(math.min(maintenant - ev.debut, ev.fin - maintenant) / 0.25, 0, 1) end
	if fondu < 1 then D.Texte("Gagné en AFK", "moyen", 16, X0, 432, P.encre2, 0, (1 - fondu) * 255, craie) end
	if fondu > 0 then D.Texte(ev.texte, "fort", 16, X0, 432, ev.genre == "jackpot" and P.orF or P.lagonF, 0, fondu * 255, craie) end
	D.Texte(t.gagne, "titre", 30, X0, 476, P.encre, 0, nil, craie)
	D.Texte("Kristaux", "moyen", 16, 1524, 432, P.encre2, 0, nil, craie)
	D.Contenir("kristal", 1522, 448, 22, 32)
	D.Texte(t.kristaux, "titre", 30, 1550, 476, P.encre, 0, nil, craie)
	D.Texte("AFK depuis", "moyen", 16, 1676, 432, P.encre2, 0, nil, craie)
	D.Texte(t.temps, "titre", 30, 1676, 476, P.encre, 0, nil, craie)


	D.Neuf("carte", 1240, 544, 616, 472)
	local fc = P.carte
	D.Texte("Tes récompenses", "titre", 24, X0, 596, P.blanc, 0, nil, fc)
	local p = t.paliers or {}
	local RY, PAS = 624, 70

	D.Rect(X0 + 10, RY + 11, 2, (#p - 1) * PAS, P.filet, nil, fc)
	D.Rect(X0 + 10, RY + 11, 2, (#p - 1) * PAS * (t.ligne or 0), P.lagon, nil, fc)
	for i, r in ipairs(p) do
		local y = RY + (i - 1) * PAS
		if r.etat == "fait" or r.etat == "actuel" then
			D.Image("disque", X0, y, 22, 22, P.lagon, nil, fc)
		else
			D.Image("disque", X0, y, 22, 22, P.carte, nil, fc)
			D.Image("cercle26", X0, y, 22, 22, r.etat == "prochain" and P.or_ or P.filet, nil, fc)
		end
		local vx = X0 + 40
		D.Texte(r.quand, "moyen", 15, vx, y + 15, P.blanc, 0, 112, fc)
		if i == 1 then
			vx = vx + D.Texte(r.paie, "titre", 22, vx, y + 44, P.blanc, 0, nil, fc) + 8
			D.Texte(t.sous, "moyen", 16, vx, y + 44, P.blanc, 0, 163, fc)
		else
			local cm2 = (r.etat == "actuel") and P.or_ or P.blanc
			vx = vx + D.Texte(r.mult, "titre", 22, vx, y + 44, cm2, 0, nil, fc) + 8
			vx = vx + D.Texte(r.paie, "fort", 16, vx, y + 44, P.blanc, 0, nil, fc) + 5
			D.Texte("par paie", "moyen", 16, vx, y + 44, P.blanc, 0, 163, fc)
		end

		local css = 15
		local w = D.Largeur(r.mot, "fort", css) / D.k + 24
		local ex, ey = X1 - w, y - 2
		if r.etat == "fait" then
			D.Neuf("plein10", ex, ey, w, 30, P.lagon, 56, fc)
			D.Texte(r.mot, "fort", css, ex + 12, ey + 20, P.menthe, 0, nil, fc)
		elseif r.etat == "actuel" then
			D.Neuf("plein10", ex, ey, w, 30, P.or_, nil, fc)
			D.Texte(r.mot, "fort", css, ex + 12, ey + 20, P.encre, 0, nil, P.or_)
		elseif r.etat == "prochain" then
			D.Neuf("contour10", ex, ey, w, 30, P.or_, 128, fc)
			D.Texte(r.mot, "fort", css, ex + 12, ey + 20, P.or_, 0, nil, fc)
		else
			D.Neuf("contour10", ex, ey, w, 30, P.filet, nil, fc)
			D.Texte(r.mot, "fort", css, ex + 12, ey + 20, P.blanc, 0, 112, fc)
		end
	end


	D.Filet(X0, 834, X1 - X0, 1, P.filet, nil, fc)
	D.Contenir("coffre", X0 - 2, 850, 44, 40)
	local lx = X0 + 56
	lx = lx + D.Texte(t.kParHeure, "fort", 17, lx, 866, P.blanc, 0, nil, fc) + 5
	D.Texte("chaque heure payée", "moyen", 17, lx, 866, P.blanc, 0, 163, fc)
	D.Texte(t.kristalDans, "fort", 15, X0 + 56, 888, P.menthe, 0, nil, fc)
	D.Contenir("jackpot", X0 - 2, 906, 44, 40)
	lx = X0 + 56
	lx = lx + D.Texte("Jackpot ×5", "fort", 17, lx, 922, P.blanc, 0, nil, fc) + 5
	D.Texte("sur une paie", "moyen", 17, lx, 922, P.blanc, 0, 163, fc)
	D.Texte("1 chance sur 18, à chaque paie", "moyen", 15, X0 + 56, 944, P.blanc, 0, 112, fc)


	D.Texte("Aujourd'hui", "moyen", 15, X0, 980, P.blanc, 0, 112, fc)
	D.Texte(t.jour, "fort", 15, X1, 980, t.finJour and P.corail or P.blanc, 2, t.finJour and nil or 163, fc)
	D.Barre(X0, 990, X1 - X0, 8, P.filet, nil, fc)
	if t.jourPart > 0 then D.Barre(X0, 990, math.max(8, (X1 - X0) * t.jourPart), 8, t.finJour and P.corail or P.lagon, nil, fc) end


	D.Neuf("carte", 600, 756, 600, 260)

	D.Neuf("plein10", 626, 782, 236, 214, P.sapin, nil, fc)
	local S = KAVEN.AFKSerpent
	if S and S.Demo then S.Demo(634, 790, 22) end
	local SX = 892
	D.Texte("Snake", "titre", 26, SX, 812, P.blanc, 0, nil, fc)
	D.Texte("Mange les pommes, évite ta queue.", "moyen", 16, SX, 840, P.blanc, 0, 163, fc)

	local C = E.Classement
	D.Contenir("trophee", SX - 2, 860, 30, 30)
	local rx = SX + 36 + D.Texte(C and nb(C.record) or "0", "titre", 22, SX + 36, 884, P.or_, 0, nil, fc) + 8
	D.Texte("ton record", "moyen", 15, rx, 883, P.blanc, 0, 163, fc)
	D.Texte(C and C.rang > 0 and (C.rang .. (C.rang == 1 and "er" or "e") .. " cette semaine, avec " .. nb(C.semaine))
		or "Pas encore classé cette semaine", "moyen", 15, SX, 912, P.blanc, 0, 112, fc)

	z = V.Zones.jouer
	local dy = E.Appui == "jouer" and 2 or 0
	D.Neuf("plein16", z[1], z[2] + 4, z[3], z[4], P.sapin, nil, fc)
	D.Neuf("plein16", z[1], z[2] + dy, z[3], z[4] - 2, E.Survol == "jouer" and P.herbeC or P.herbe1, nil, fc)
	local tw = D.Largeur("Jouer", "titre", 22) / D.k
	local gx = z[1] + (z[3] - (tw + 28)) / 2
	D.Image("ic_jouer", gx, z[2] + z[4] / 2 - 10 + dy, 18, 18, P.sapinF, nil, P.herbe1)
	D.Texte("Jouer", "titre", 22, gx + 28, z[2] + z[4] / 2 + 7 + dy, P.sapinF, 0, nil, P.herbe1)


	local ax = 64
	ax = ax + touche(ax, 1054, "Y") + 8
	ax = ax + texteVille("pour écrire dans le chat", "moyen", 17, ax, 1054, P.blanc, 0, 200) + 16
	ax = ax + touche(ax, 1054, "TAB") + 8
	ax = ax + texteVille("pour voir qui est en ville", "moyen", 17, ax, 1054, P.blanc, 0, 200) + 16
	ax = ax + touche(ax, 1054, "/afk") + 8
	texteVille("marche aussi pour revenir", "moyen", 17, ax, 1054, P.blanc, 0, 200)


	local m = E.Message
	if m and maintenant < m.fin then
		local a = math.Clamp(math.min(maintenant - m.debut, m.fin - maintenant) / 0.25, 0, 1)
		local w = D.Largeur(m.texte, "fort", 18) / D.k + 48
		local x = math.min(1548 - w / 2, 1856 - w)

		D.Neuf("plein10", x, 114, w, 36, P.carte2, a * 255)
		D.Neuf("contour10", x, 114, w, 36, P.orange, a * 200, P.carte2)
		D.Texte(m.texte, "fort", 18, x + w / 2, 138, P.blanc, 1, a * 255, P.carte2)
	end
end






function V.Jeu(E)
	local S = KAVEN.AFKSerpent
	if not S then return end
	D.Couleur(P.fond, 235)
	surface.DrawRect(0, 0, ScrW(), ScrH())
	local BX, BY, W = 244, 214, 1008

	D.Neuf("plein16", BX - 12, 150, W + 24, 652, P.sapin)
	D.Contenir("pomme", BX + 20, 161, 40, 40)
	D.Texte(nb(S.Score), "titre", 30, BX + 72, 193, P.blanc, 0, nil, P.sapin)
	D.Contenir("trophee", BX + 170, 161, 40, 40)

	local rec = math.max(S.Record or 0, E.Classement and E.Classement.record or 0)
	D.Texte(nb(rec), "titre", 30, BX + 222, 193, P.blanc, 0, nil, P.sapin)
	D.Texte("Snake", "titre", 26, BX + W / 2, 192, P.blanc, 1, 200, P.sapin)
	local z = V.Zones.fermerJeu
	D.Neuf("plein10", z[1], z[2], z[3], z[4], E.Survol == "fermerJeu" and P.sapinC or P.sapinF, nil, P.sapin)
	D.Image("ic_fermer", z[1] + 14, z[2] + 14, 24, 24, P.blanc, nil, P.sapinF)
	S.Plateau(BX, BY)


	local fc = P.carte
	D.Neuf("carte", 1276, 150, 400, 652)
	D.Contenir("trophee", 1304, 174, 44, 44)
	D.Texte("Cette semaine", "titre", 26, 1360, 206, P.blanc, 0, nil, fc)
	local C = E.Classement
	local liste = C and C.liste or {}
	for i, l in ipairs(liste) do
		local y = 240 + (i - 1) * 46
		if l.moi then D.Neuf("plein10", 1296, y, 360, 42, P.lagon, 82, fc)
		elseif i % 2 == 1 then D.Neuf("plein10", 1296, y, 360, 42, P.carte2, nil, fc) end
		local cp = i == 1 and P.or_ or (i == 2 and P.craie or (i == 3 and P.bronze or P.blanc))
		D.Texte(tostring(i), "titre", 19, 1312, y + 28, cp, 0, i <= 3 and 255 or 112, fc)
		if not l.court then

			local n = l.nom
			while #n > 1 and D.Largeur(n, "fort", 19) / D.k > 236 do n = string.sub(n, 1, (utf8.offset(n, -1) or #n) - 1) end
			l.court = n == l.nom and n or (n .. "…")
		end
		D.Texte(l.court, "fort", 19, 1350, y + 28, P.blanc, 0, nil, fc)
		D.Texte(nb(l.score), "titre", 19, 1640, y + 28, i == 1 and P.or_ or P.blanc, 2, nil, fc)
	end
	if #liste == 0 then
		D.Texte("Personne cette semaine.", "moyen", 19, 1304, 266, P.blanc, 0, 163, fc)
		D.Texte("Le premier score prend la tête.", "moyen", 19, 1304, 294, P.blanc, 0, 163, fc)
	end
	D.Texte("Sans récompense, juste pour la gloire.", "moyen", 17, 1304, 750, P.blanc, 0, 112, fc)
	D.Texte("Remis à zéro chaque lundi.", "moyen", 17, 1304, 774, P.blanc, 0, 112, fc)
end

