-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/cl_commandes_hud_dessin.lua






KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
local CM = E.Commandes
if not (CM and CM.HUD) then return end
local H = CM.HUD
local K, F = H.K, H.Pol
local floor, min, max, Clamp = math.floor, math.min, math.max, math.Clamp
local LEFT, CENTER, RIGHT, TOP, BOTTOM = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, TEXT_ALIGN_BOTTOM
local panneau, image, texte, texteMonde, chiffres = H.Panneau, H.Image, H.Texte, H.TexteMonde, H.Chiffres

local function imageTournee(nom, cx, cy, w, h, rot, c, a)
	local m = H.Mat[nom]
	if not m then return end
	surface.SetMaterial(m)
	surface.SetDrawColor(c.r, c.g, c.b, (c.a or 255) * (a or 1))
	surface.DrawTexturedRectRotated(cx, cy, w, h, rot)
end

local function sortie(t) t = Clamp(t, 0, 1) return 1 - (1 - t) ^ 3 end
H.Sortie = sortie


local function vie(age, duree)
	if age < 0 then return 0, 1 end
	local e = sortie(age / 0.2)
	local a = e
	if duree and age > duree - 0.4 then a = a * Clamp((duree - age) / 0.4, 0, 1) end
	return a, 1 - e
end
H.Vie = vie

local NOTE_MOT = { "RATÉ", "PASSABLE", "BIEN", "PARFAIT" }
local NOTE_COUL = { K.corail, K.c100, K.sarcelle, K["or"] }
H.NOTE_MOT = NOTE_MOT


local function cache(S, cle, valeur, f)
	local c = S._t[cle]
	if c and c.v == valeur then return c.s end
	local s = f(valeur)
	if c then c.v, c.s = valeur, s else S._t[cle] = { v = valeur, s = s } end
	return s
end
H.Cache = cache

local PISTE_FONDU = Color(0, 0, 0, 0)


function H.Carte(S, L, now, ct)
	local m, c = S.m, L.carte
	local k = L.k
	local a, glisse = vie(now - (S.mApparu or now))
	local x, y, w = c.x, c.y + glisse * 8 * k, c.w
	local dy = y - c.y
	local pad = 16 * k
	panneau(x, y, w, c.h, a)

	if (m.ench or 0) >= 5 then
		local D = KAVEN and KAVEN.Dessin
		if not (D and D.BoiteContour and D.BoiteContour(x, y, w, c.h, floor(16 * k), 1.5 * k, K["or"], 170 * a)) then
			surface.SetDrawColor(K["or"].r, K["or"].g, K["or"].b, 170 * a)
			surface.DrawOutlinedRect(x, y, w, c.h, 1)
		end
	end
	texte(c.titre, c.titrePolice, x + pad, c.titreY + dy + (c.titrePolice == F.titre and 0 or 2 * k), K.c100, LEFT, TOP, a)
	chiffres(m.etapeTexte, F.titre, x + w - pad, c.titreY + dy, K.c66, 2, a)

	local d, g = 8 * k, 6 * k
	for i = 1, m.n do
		local px = x + pad + (i - 1) * (d + g)
		if i < m.i then image("point", px, c.pointsY + dy, d, d, K.sarcelle, a)
		elseif i == m.i then image("point", px, c.pointsY + dy, d, d, K.jaune, a)
		else image("point_vide", px, c.pointsY + dy, d, d, K.c46, a) end
	end

	local coul, ea = K.c100, 1
	if S.erreurT and now - S.erreurT < 2 then
		coul = K.corail
		local t = now - S.erreurT
		if t > 0.12 and t < 0.3 then ea = 0.35 end
	end
	for i, l in ipairs(c.lignes) do
		texte(l, c.police, x + pad, c.consigneY + dy + (i - 1) * c.interligne, coul, LEFT, TOP, a * ea)
	end
	if c.compteurY then
		if (m.compteur or "") ~= "" then texte(m.compteur, F.ligne, x + pad, c.compteurY + dy, K.c66, LEFT, TOP, a) end
		if m.chrono then
			local reste, fige = m.chrono, false
			if reste < 0 then reste, fige = -reste, true else reste = reste - ct end
			local s = cache(S, "chrono", max(0, math.ceil(reste)), CM.Chrono)
			chiffres(s, F.ligne, x + w - pad, c.compteurY + dy, fige and K.c46 or (reste < 30 and K.orange or K.jaune), 2, a)
		end
	end
	if c.pastilleY and m.pastille then
		local s = 14 * k
		local D2 = KAVEN and KAVEN.Dessin
		if not (D2 and D2.Boite and D2.Boite(x + pad, c.pastilleY + dy + 2 * k, s, s, floor(4 * k), m.pastille.coul)) then
			surface.SetAlphaMultiplier(a)
			draw.RoundedBox(floor(4 * k), x + pad, c.pastilleY + dy + 2 * k, s, s, m.pastille.coul)
			surface.SetAlphaMultiplier(1)
		end
		texte(c.pastilleTexte, F.ligne, x + pad + s + 8 * k, c.pastilleY + dy, K.c100, LEFT, TOP, a)
	end
	if c.barres and m.barres then
		local bx = x + pad + (w - 2 * pad) * 0.46
		local bw = x + w - pad - bx
		for i, b in ipairs(c.barres) do
			local v = m.barres[i] and m.barres[i].v or 0
			texte(b.texte, F.pied, x + pad, b.y + dy, K.c66, LEFT, TOP, a)
			PISTE_FONDU.r, PISTE_FONDU.g, PISTE_FONDU.b, PISTE_FONDU.a = K.piste.r, K.piste.g, K.piste.b, K.piste.a * a
			draw.RoundedBox(floor(3 * k), bx, b.y + dy + 6 * k, bw, 6 * k, PISTE_FONDU)
			if v > 0 then
				surface.SetAlphaMultiplier(a)
				draw.RoundedBox(floor(3 * k), bx, b.y + dy + 6 * k, max(6 * k, bw * v / 100), 6 * k, v >= 100 and K.menthe or K.sarcelle)
				surface.SetAlphaMultiplier(1)
			end
		end
	end
	if c.jaugeY then
		local v = Clamp(m.jauge.v + m.jauge.pente * (ct - m.jauge.t), 0, 100)
		texte(m.jauge.nom, F.pied, x + pad, c.jaugeY + dy, K.c66, LEFT, TOP, a)
		chiffres(cache(S, "jauge", floor(v + 0.5), function(n) return n .. " %" end), F.pied, x + w - pad, c.jaugeY + dy, K.c66, 2, a)
		local bw = w - 2 * pad
		PISTE_FONDU.r, PISTE_FONDU.g, PISTE_FONDU.b, PISTE_FONDU.a = K.piste.r, K.piste.g, K.piste.b, K.piste.a * a
		draw.RoundedBox(floor(3 * k), x + pad, c.barreY + dy, bw, 6 * k, PISTE_FONDU)
		if v > 0 then
			surface.SetAlphaMultiplier(a)
			draw.RoundedBox(floor(3 * k), x + pad, c.barreY + dy, max(6 * k, bw * v / 100), 6 * k, v >= 60 and K.menthe or (v >= 30 and K.jaune or K.corail))
			surface.SetAlphaMultiplier(1)
		end
	end
	surface.SetDrawColor(K.separateur.r, K.separateur.g, K.separateur.b, K.separateur.a * a)
	surface.DrawRect(x + pad, c.sepY + dy, w - 2 * pad, 1)
	local enchT = cache(S, "ench", m.ench or 0, function(n) return "Enchaînement " .. CM.Ench(n) end)
	texte(enchT, F.pied, x + pad, c.piedY + dy, (m.ench or 0) >= 5 and K["or"] or K.c46, LEFT, TOP, a)

	local pr = S.abandonP or 0
	texte("R : quitter", F.pied, x + w - pad, c.piedY + dy, pr > 0 and K.c100 or K.c46, RIGHT, TOP, a)
	if pr > 0 then
		surface.SetFont(F.pied)
		local tw = surface.GetTextSize("R : quitter")
		H.Arc(x + w - pad - tw - 12 * k, c.piedY + dy + 9.5 * k, 7 * k, pr, K.corail, a)
	end
end


function H.Nouveau(S, L, now)
	local n, b = S.nouveau, L.nouveau
	local age = now - n.t
	if age > 6 then return false end
	local a, gl = vie(age, 6)
	local k = L.k
	local y = b.y + gl * 8 * k
	panneau(b.x, y, b.w, b.h, a)
	texte(b.titre, b.titrePolice, b.x + 14 * k, y + 14 * k, K.jaune, LEFT, TOP, a)
	for i, l in ipairs(b.lignes) do texte(l, F.nouveau, b.x + 14 * k, y + 38 * k + (i - 1) * 20 * k, K.c66, LEFT, TOP, a) end
	return true
end


function H.Fin(S, L, now)
	local f, b = S.f, L.fin
	local age = now - f.t
	if age > 3 then return false end
	local a, gl = vie(age, 3)
	local k = L.k
	local y = b.y + gl * 8 * k
	panneau(b.x, y, b.w, b.h, a)
	for i, l in ipairs(b.lignes) do texte(l, F.puce, b.x + 16 * k, y + 14 * k + (i - 1) * 22 * k, K.c66, LEFT, TOP, a) end
	return true
end

local PUCE_COUL = { K.sarcelle, K.jaune, K.c46, K.orange, K.jaune }



local function puceOffre(S, b, k, a)
	panneau(b.x, b.y, b.w, b.h, a, true)
	image("point", b.x + 14 * k, b.y + 19 * k, 8 * k, 8 * k, K.jaune, a)
	texte(b.l1, b.p1, b.x + 14 * k + 16 * k, b.y + 23 * k, K.c66, LEFT, CENTER, a)
	texte(b.titre, b.police, b.x + 14 * k + 16 * k, b.y + 43 * k, K.c100, LEFT, CENTER, a)
	local ts = b.ts
	local tx, ty = b.x + b.w - 14 * k - ts, b.y + (b.h - ts) / 2
	local D = KAVEN and KAVEN.Dessin

	if not (D and D.Boite and D.Boite(tx, ty, ts, ts, floor(7 * k), K.touche, (K.touche.a or 255) * a)) then draw.RoundedBox(floor(7 * k), tx, ty, ts, ts, K.touche) end
	texte("R", F.touche, tx + ts / 2, ty + ts / 2, K.encre, CENTER, CENTER, a)
	local pr = S.offreP or 0
	if pr > 0 then H.Arc(tx + ts / 2, ty + ts / 2, ts * 0.78, pr, K.jaune, a) end
	S._boitePuce = S._boitePuce or {}
	S._boitePuce[1], S._boitePuce[2], S._boitePuce[3], S._boitePuce[4] = b.x, b.y, b.w, b.h
end


function H.Puce(S, L, now, ct, distance)
	local p, b = S.puce, L.puce
	local k = L.k
	local a = vie(now - p.recu)
	if b.offre then return puceOffre(S, b, k, a) end
	local s = b.texte
	if p.genre == CM.PUCE.SERVICE and p.t > ct then
		s = cache(S, L.puceCourte and "pucec" or "puce", math.ceil(p.t - ct), L.puceCourte
			and function(n) return "Prochaine commande dans " .. n .. " s" end
			or function(n) return "En service · Prochaine commande dans " .. n .. " s" end)
	elseif p.genre == CM.PUCE.REJOINDRE and distance then
		s = cache(S, "pucem", floor(distance / 39.37), function(n) return b.texte .. " · " .. CM.Distance(n * 39.37) end)
	end
	surface.SetFont(b.police)
	local w = min(b.w, surface.GetTextSize(s) + 2 * 14 * k + 16 * k)
	panneau(b.x, b.y, w, b.h, a, true)
	image("point", b.x + 14 * k, b.y + b.h / 2 - 4 * k, 8 * k, 8 * k, PUCE_COUL[p.genre] or K.c46, a)
	texte(s, b.police, b.x + 14 * k + 16 * k, b.y + b.h / 2, K.c100, LEFT, CENTER, a)
	S._boitePuce = S._boitePuce or {}
	S._boitePuce[1], S._boitePuce[2], S._boitePuce[3], S._boitePuce[4] = b.x, b.y, w, b.h
end

local HP = Vector()



function H.Repere(S, L, pos, etiquette, vehicule, eye, right, up, dist)
	local k = L.k
	if dist <= (E.Config.Commandes.repere_efface or 118) then return end
	HP:SetUnpacked(pos.x, pos.y, pos.z + 47)
	local sc = HP:ToScreen()
	local dTexte = cache(S, "dist", floor(dist / 39.37 + 0.5), function(n) return CM.Distance(n * 39.37) end)
	local echelle = vehicule and 1.3 or 1
	local W, Hh = L.W, L.H
	S._boiteRepere, S._boiteFleche = nil, nil
	local zr = L.zRepere
	zr[1], zr[2], zr[3], zr[4] = 0, 0, 0, 0
	if sc.visible and sc.x >= 0 and sc.x <= W and sc.y >= 0 and sc.y <= Hh then
		local lw, lh = 14 * k * echelle, 22 * k * echelle
		surface.SetFont(F.repere)
		local tw = surface.GetTextSize(dTexte)
		local ew = 0
		if etiquette and etiquette ~= "" then surface.SetFont(F.repereE) ew = surface.GetTextSize(etiquette) end
		local bw = max(lw, tw, ew) + 8 * k
		local haut = ew > 0 and 22 * k or 0
		local bh = haut + lh + 4 * k + 22 * k
		local bx, by = H.Ecarter(sc.x - bw / 2, sc.y - lh / 2 - haut, bw, bh, L.zones, W, Hh, 4 * k)
		local cx, cy = bx + bw / 2, by + haut + lh / 2
		image("losange_ombre", cx - lw * 11 / 14, cy - lh * 15 / 22, lw * 22 / 14, lh * 30 / 22, K.ombre, 0.9)
		image("losange", cx - lw / 2, cy - lh / 2, lw, lh, K.mondeS, 1)
		texteMonde(dTexte, F.repere, F.repereO, cx, cy + lh / 2 + 4 * k, K.mondeC, CENTER, TOP)
		if ew > 0 then texteMonde(etiquette, F.repereE, F.repereEO, cx, cy - lh / 2 - 4 * k, K.mondeC66, CENTER, BOTTOM) end
		S._br = S._br or {}
		S._br[1], S._br[2], S._br[3], S._br[4] = bx, by, bw, bh
		S._boiteRepere = S._br
		zr[1], zr[2], zr[3], zr[4] = bx, by, bw, bh
		return
	end

	local dx, dy, dz = HP.x - eye.x, HP.y - eye.y, HP.z - eye.z
	local vx = dx * right.x + dy * right.y + dz * right.z
	local vy = dx * up.x + dy * up.y + dz * up.z
	if sc.visible == false and math.abs(vx) < 1 and math.abs(vy) < 1 then vy = -1 end
	local fx, fy, ang = H.Fleche(L.bord, W, Hh, vx, -vy)
	local s = 18 * k * echelle
	image("chevron_ombre", fx - s * 0.75, fy - s * 0.75, s * 1.5, s * 1.5, K.ombre, 0.9)
	imageTournee("chevron", fx, fy, s * 40 / 36, s * 40 / 36, ang, K.mondeS, 1)
	local bx, by, bw, bh, lx, ly = H.BoiteFleche(L.bord, fx, fy, k)
	texteMonde(dTexte, F.repere, F.repereO, lx, ly, K.mondeC, CENTER, CENTER)
	S._bf = S._bf or {}
	S._bf[1], S._bf[2], S._bf[3], S._bf[4] = bx, by, bw, bh
	S._boiteFleche = S._bf
	zr[1], zr[2], zr[3], zr[4] = bx, by, bw, bh
end


function H.Prompt(S, L, cible)
	local k = L.k
	local sc = cible.pos:ToScreen()
	S._boitePrompt = nil
	local zp = L.zPrompt
	zp[1], zp[2], zp[3], zp[4] = 0, 0, 0, 0
	if not sc.visible then return end
	local verbe = cible.choix and "Choisir" or (cible.verbe ~= "" and cible.verbe or "Utiliser")
	surface.SetFont(F.prompt)
	local tw = surface.GetTextSize(verbe)
	local x, y, w, h = H.PlaquePrompt(L, sc.x, sc.y, tw)
	panneau(x, y, w, h, 1, true)
	local ts = 26 * k
	local tx, ty = x + 12 * k, y + (h - ts) / 2
	local D = KAVEN and KAVEN.Dessin
	if not (D and D.Boite and D.Boite(tx, ty, ts, ts, floor(7 * k), K.touche)) then draw.RoundedBox(floor(7 * k), tx, ty, ts, ts, K.touche) end
	if cible.touche == CM.TOUCHE.E then
		texte("E", F.touche, tx + ts / 2, ty + ts / 2, K.encre, CENTER, CENTER)
	else
		image(cible.touche == CM.TOUCHE.CLIC_G and "souris_g" or "souris_d", tx + ts / 2 - 7 * k, ty + ts / 2 - 9.5 * k, 14 * k, 19 * k, K.encre, 1)
	end
	texte(verbe, F.prompt, tx + ts + 10 * k, y + h / 2, K.c100, LEFT, CENTER)
	S._bp = S._bp or {}
	S._bp[1], S._bp[2], S._bp[3], S._bp[4] = x, y, w, h
	S._boitePrompt = S._bp
	zp[1], zp[2], zp[3], zp[4] = x, y, w, h
end


function H.Souris(S, L)
	local k = L.k
	for i, b in ipairs(L.souris) do
		panneau(b.x, b.y, b.w, b.h, 1, true)
		image(i == 1 and "souris_g" or "souris_d", b.x + 14 * k, b.y + b.h / 2 - 10 * k, 15 * k, 20 * k, K.c100, 1)
		texte(S.m.souris[i] or "", F.prompt, b.x + 14 * k + 22 * k, b.y + b.h / 2, K.c100, LEFT, CENTER)
	end
end


function H.Compteur(S, L)
	local b = L.compteur
	panneau(b.x, b.y, b.w, b.h, 1, true)
	local s = cache(S, "cumul", floor(S.cumulAffiche or 0), E.Somme)
	local lw = b.lw or 0

	texte("Commande", F.prompt, b.x + 18 * L.k, b.y + b.h / 2, K.c46, LEFT, CENTER)
	local x0 = b.x + 18 * L.k + lw + 10 * L.k
	chiffres(s, F.compteur, (x0 + b.x + b.w - 18 * L.k) / 2, b.y + (b.h - 28 * L.k) / 2, K.c100, 1)
end


function H.Gains(S, L, now)
	local k = L.k
	for i = #S.gains, 1, -1 do
		local g = S.gains[i]
		local age = now - g.t
		if age > 0.9 then
			table.remove(S.gains, i)
		else
			local sc = g.pos:ToScreen()
			if sc.visible then

				if not g.w then surface.SetFont(F.flottant) g.w = surface.GetTextSize(g.texte) end


				local bx, by, libre = H.Ecarter(sc.x - g.w / 2 - 2 * k, sc.y - sortie(age / 0.9) * 40 * k - 30 * k, g.w + 4 * k, 32 * k, L.zones, L.W, L.H, 4 * k)
				if libre then
					texteMonde(g.texte, F.flottant, F.flottantO, bx + g.w / 2 + 2 * k, by + 30 * k, K.vert, CENTER, BOTTOM,
						age > 0.6 and (0.9 - age) / 0.3 or 1)
				end
			end
		end
	end
end


local PLUIE = {}
for i = 1, 18 do PLUIE[i] = { (i * 0.6180339) % 1, ((i * 0.381966) % 1) * 0.5, 0.6 + (i % 5) * 0.12 } end


function H.Recap(S, L, now)
	local r, b = S.r, L.recap
	local k = L.k
	local age = now - r.t
	if age > 5 then return false end
	local a, gl = vie(age, 5)
	local x, y, w = b.x, b.y + gl * 8 * k, b.w
	panneau(x, y, w, b.h, a)
	local cx = x + w / 2
	local yy = y + 22 * k
	local na, ngl = vie(age)
	texte(NOTE_MOT[r.note] or "", F.note, cx, yy + ngl * 6 * k, NOTE_COUL[r.note] or K.c100, CENTER, TOP, a * na)
	if r.note == 4 and age < 1.6 then
		surface.SetAlphaMultiplier(a * Clamp((1.6 - age) / 0.6, 0, 1))
		surface.SetDrawColor(K["or"].r, K["or"].g, K["or"].b, 230)
		for _, p in ipairs(PLUIE) do
			surface.DrawRect(cx + (p[1] - 0.5) * 300 * k, yy - 10 * k + ((age * p[3] + p[2]) % 1) * 90 * k, max(1, 2 * k), max(2, 4 * k))
		end
		surface.SetAlphaMultiplier(1)
	end
	yy = yy + 62 * k + 4 * k
	if r.gain > 0 then





		local de = r.depuis or 0
		if de > r.gain then de = 0 end
		local v = math.min(r.gain, floor(de + (r.gain - de) * sortie((age - 0.25) / 0.6) + 0.5))
		chiffres(cache(S, "gain", v, function(n) return "+" .. E.Somme(n) end), F.gain, cx, yy, K.c100, 1, a)
		yy = yy + 43 * k + 6 * k
	end
	local la = a * Clamp((age - 0.4) / 0.25, 0, 1)
	for i, l in ipairs(b.lignes) do texte(l, F.recapL, cx, yy + (i - 1) * 20 * k, K.c66, CENTER, TOP, la) end
	yy = yy + #b.lignes * 20 * k + 12 * k
	if r.note ~= 1 then

		local ra = a * Clamp((age - 0.6) / 0.25, 0, 1)
		surface.SetFont(F.recapF)

		local monte = r.ench_apres ~= r.ench_avant
		local w1, w2 = surface.GetTextSize(r.xpTexte), surface.GetTextSize(r.e1Texte)
		local w3 = monte and surface.GetTextSize(r.e2Texte) or 0
		local sep, fl = 22 * k, 14 * k
		local xx = cx - (w1 + sep + w2 + (monte and (6 * k + fl + 6 * k + w3) or 0)) / 2
		texte(r.xpTexte, F.recapF, xx, yy, K.menthe, LEFT, TOP, ra)
		xx = xx + w1 + sep
		texte(r.e1Texte, F.recapF, xx, yy, (not monte and r.ench_avant >= 5) and K["or"] or K.c66, LEFT, TOP, ra)
		if monte then
			xx = xx + w2 + 6 * k
			imageTournee("chevron", xx + fl / 2, yy + 11.5 * k, fl, fl, 0, K.c46, ra)
			xx = xx + fl + 6 * k
			texte(r.e2Texte, F.recapF, xx, yy, r.ench_apres > r.ench_avant and K["or"] or K.corail, LEFT, TOP, ra)
		end
		yy = yy + 23 * k + 6 * k
		local ta = a * Clamp((age - 0.9) / 0.25, 0, 1)
		if r.nouveau then
			surface.SetFont(F.recapL)
			local wr = surface.GetTextSize(r.recordTexte)
			image("etoile", cx - wr / 2 - 24 * k, yy + 1 * k, 18 * k, 18 * k, K["or"], ta)
			texte(r.recordTexte, F.recapL, cx, yy, K["or"], CENTER, TOP, ta)
		else
			texte(r.recordTexte, F.recapL, cx, yy, K.c66, CENTER, TOP, ta)
		end
		yy = yy + 21 * k
	end
	if #b.phrase > 0 then
		yy = yy + 10 * k
		local pa = a * Clamp((age - 1.1) / 0.25, 0, 1)
		for i, l in ipairs(b.phrase) do texte(l, F.recapL, cx, yy + (i - 1) * 20 * k, r.note == 1 and K.c66 or K.c46, CENTER, TOP, pa) end
	end
	return true
end

local PORTE_ANG = Angle(26, 14, 0)
local PORTE_CAM, PORTE_C = Vector(), Vector()




function H.Porte(csm, b, decalage)
	if not IsValid(csm) then return end
	local mn, mx = csm:GetModelBounds()
	PORTE_C:SetUnpacked((mn.x + mx.x) / 2, (mn.y + mx.y) / 2, (mn.z + mx.z) / 2)
	local taille = math.max(8, mn:Distance(mx))
	local f = PORTE_ANG:Forward()


	local cx, cy, cz = PORTE_C.x, PORTE_C.y, PORTE_C.z + taille * 0.12
	PORTE_CAM:SetUnpacked(cx - f.x * taille * 1.05, cy - f.y * taille * 1.05, cz - f.z * taille * 1.05)
	cam.Start3D(PORTE_CAM, PORTE_ANG, 50, b.x + (decalage or 0), b.y, b.w, b.h, 1, taille * 4)
	render.SuppressEngineLighting(true)
	render.SetLightingOrigin(PORTE_C)
	render.ResetModelLighting(0.42, 0.45, 0.46)
	render.SetModelLighting(BOX_TOP, 1.05, 1.02, 0.96)
	render.SetModelLighting(BOX_FRONT, 0.8, 0.8, 0.78)

	local t = csm.KvnTeinte
	if t then render.SetColorModulation(t[1], t[2], t[3]) else render.SetColorModulation(1, 1, 1) end
	render.SetBlend(1)
	csm:DrawModel()
	render.SetColorModulation(1, 1, 1)
	render.SuppressEngineLighting(false)
	cam.End3D()
end

