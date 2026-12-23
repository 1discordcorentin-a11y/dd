-- oink.industries
-- lua source: addons/kvn_recompenses/lua/kvn_recompenses/cl_serie.lua





local C = KvnRec.C
local S = C.Serie
local OP = KvnRec.OP
local P = KvnRec.P
local Sx, R = KvnRec.S, KvnRec.R
local MAT = KvnRec.Mat

KvnRec.Serie = KvnRec.Serie or {}
local M = KvnRec.Serie



local PHRASES = {
	[1] = "Nouvelle semaine, c'est parti.", [2] = "Te revoilà.", [3] = "Content de te revoir.",
	[4] = "T'as pris tes habitudes.", [5] = "Cinq jours, la ville te connaît.", [6] = "Demain, c'est le gros jeton.",
	[7] = "Une semaine complète, chapeau.",
}
local PREMIERE = "Bienvenue à Kaven."
local PALIER_PHRASE = { [30] = "Un mois pile. Respect.", [100] = "Cent jours. T'es une figure de Kaven." }


local PIED_PALIER = {
	[7] = "Demain on repart au jour 1, ta série continue. Prochain palier : 30 jours.",
	[30] = "Ta série continue. Prochain palier : 100 jours.",
	[100] = "Ta série continue.",
}
local GRACE = "T'as sauté un jour, on te l'a gardé."


local TOUCHE = (C.Menu and C.Menu.NomTouche) or "F6"
local INVITE_AVANT, INVITE_APRES = "Appuie sur ", " pour voir toutes tes récompenses."



local MENTHE = Color(127, 232, 220)
local OR_FONCE = Color(183, 128, 31)
local OR_CLAIR = Color(255, 237, 184)
local AVENIR = Color(19, 47, 56)
local REFLET = Color(255, 237, 184, 204)
local OMBRE55 = Color(6, 24, 30, 140)
local OMBRE_RAIL = Color(6, 24, 30, 128)

local teintes = {}
local function teinte(c, a)
	a = math.Round(math.Clamp(a, 0, 1) * 255)
	local t = teintes[c]
	if not t then t = {} teintes[c] = t end
	local r = t[a]
	if not r then r = Color(c.r, c.g, c.b, a) t[a] = r end
	return r
end
local function creme(a) return teinte(P.creme, a) end
local function jaune(a) return teinte(P.jaune, a) end

local DEGRADE_RAIL = {}
for i = 0, 11 do
	local f = (i + 0.5) / 12
	DEGRADE_RAIL[i] = Color(Lerp(f, 34, 255), Lerp(f, 201, 209), Lerp(f, 190, 102))
end

local F = {}
local function police(nom, famille, css) KvnRec.Police("KvnRec.S." .. nom, famille, css) F[nom] = { "KvnRec.S." .. nom, css, famille } end
police("jour", "titre", 38)
police("phrase", "fort", 21)
police("chiffre", "titre", 46)
police("numero", "titre", 26)
police("montant", "fort", 15)
police("montantJour", "titre", 24)
police("montant7", "titre", 17)
police("montant7Jour", "titre", 30)
police("petit", "gras", 11)
police("pied", "moyen", 15)
police("grace", "fort", 15)
police("ruban", "titre", 21)


do
	local CHIFFRES = "+0123456789 $€"
	local function ch(nom, texte) KvnRec.Chauffer(F[nom][1], texte) end
	local phrases = { PREMIERE }
	for _, p in pairs(PHRASES) do phrases[#phrases + 1] = p end
	for _, p in pairs(PALIER_PHRASE) do phrases[#phrases + 1] = p end
	local pieds = {}
	for _, p in pairs(PIED_PALIER) do pieds[#pieds + 1] = p end
	ch("jour", "Jour 0123456789")
	ch("phrase", table.concat(phrases, " "))
	ch("chiffre", "123456") ch("numero", "1234567")
	ch("montant", CHIFFRES) ch("montantJour", CHIFFRES) ch("montant7", CHIFFRES) ch("montant7Jour", CHIFFRES)
	ch("petit", "DEMAIN PALIER 7 JOURS")
	ch("pied", table.concat(pieds, " ") .. " " .. INVITE_AVANT .. INVITE_APRES)
	ch("grace", GRACE .. " " .. TOUCHE)
	ch("ruban", "PALIER 0123456789 JOURS")
end


local function haut(y, lh, f) return KvnRec.Base(y, lh, f[2], f[3]) - (f[3] == "titre" and 0.970 or 0.999) * f[2] end



local function disque(cx, cy, d, couleur)
	draw.RoundedBox(d / 2, cx - d / 2, cy - d / 2, d, d, couleur)
end


local function jeton(cx, cy, d, face, contour, ombre)
	local c = math.max(1, math.Round(Sx(contour)))
	disque(cx, cy + math.Round(Sx(ombre)), d, P.encreN)
	disque(cx, cy, d, P.encreN)
	disque(cx, cy, d - c * 2, face)
end

local function image(mat, cx, cy, w, h, couleur, a, rot)
	if not mat then return end
	surface.SetMaterial(mat)
	surface.SetDrawColor(couleur and couleur.r or 255, couleur and couleur.g or 255, couleur and couleur.b or 255, a or 255)
	surface.DrawTexturedRectRotated(cx, cy, w, h, rot or 0)
end


local tampons = {}
local function rayons(cx, cy, branches, rExt, rInt, rot, couleur)
	local n = branches * 2
	local v = tampons[n]
	if not v then v = {} for i = 1, n + 2 do v[i] = { x = 0, y = 0 } end tampons[n] = v end
	v[1].x, v[1].y = cx, cy
	for i = 0, n - 1 do
		local r = i % 2 == 0 and rExt or rInt
		local a = math.rad(rot) + math.pi * 2 * i / n - math.pi / 2
		v[i + 2].x, v[i + 2].y = cx + math.cos(a) * r, cy + math.sin(a) * r
	end
	v[n + 2].x, v[n + 2].y = v[2].x, v[2].y
	surface.SetDrawColor(couleur.r, couleur.g, couleur.b, couleur.a)
	draw.NoTexture()
	surface.DrawPoly(v)
end

local function easeInOutCubic(t) t = math.Clamp(t, 0, 1) return t < 0.5 and 4 * t * t * t or 1 - (-2 * t + 2) ^ 3 / 2 end
local mX, vX, aX = Matrix(), Vector(), Angle()
local DEGRADE = Material("gui/gradient_up")
local function echelleAutour(cx, cy, sx, sy)
	mX:Identity()
	vX:SetUnpacked(cx, cy, 0) mX:Translate(vX)
	vX:SetUnpacked(sx, sy or sx, 1) mX:Scale(vX)
	vX:SetUnpacked(-cx, -cy, 0) mX:Translate(vX)
	cam.PushModelMatrix(mX, true)
end



M.Carte = nil

KvnRec.Recepteurs[OP.SERIE] = function()
	local d = {
		serie = net.ReadUInt(16), montant = net.ReadUInt(32), grace = net.ReadBool(), repart = net.ReadBool(),
		total = net.ReadUInt(16), verse = net.ReadBool(),
	}
	M.Montrer(d)
end

function M.Montrer(d)
	d.debut = RealTime()
	d.pos = ((d.serie - 1) % #S.Montants) + 1
	d.palier = S.Paliers[d.serie] and d.serie or nil
	d.septieme = d.pos == #S.Montants
	d.haute = d.palier ~= nil or d.grace
	d.duree = d.palier and 8 or 6
	d.sonne = false
	M.Carte = d
	KvnRec.Calque("serie", M.Dessiner, "hud", function() M.Carte = nil end)
end



local CENTRES = { 112, 228, 344, 460, 576, 692, 808 }

local ETINCELLES = { { -53, -53, 18 }, { 54.5, -47.5, 13 }, { 66, 30, 16 }, { -68.5, 27.5, 11 }, { 11, -79, 10 } }
local ETINCELLES7 = { { -68, -70, 20 }, { 60, -40, 16 }, { 78, 56, 12 }, { -77.5, 36.5, 13 }, { -2.5, -96.5, 11 }, { -143, -5, 10 } }

function M.Dessiner(maintenant)
	local d = M.Carte
	if not d then return false end
	local t = maintenant - d.debut
	if t > d.duree + 0.4 then M.Carte = nil return false end



	if not d.sonne and t >= 0.78 then
		d.sonne = true
		if d.palier or d.septieme then KvnRec.Son("plats/elevbell1.wav", 0.5, 100)
		else KvnRec.Son("ambient/levels/labs/coinslot1.wav", 0.45, 100) end
	end


	local L, H = 920, d.haute and 292 or 268
	local w, h = Sx(L), Sx(H)
	local x = math.Round(ScrW() / 2 - w / 2)
	local yBas = ScrH() - Sx(80)

	local entree = KvnRec.SortieDos(math.Clamp(t / 0.38, 0, 1), 1.3)
	local sortie = math.Clamp((t - d.duree) / 0.32, 0, 1)
	local dy = (1 - entree) * Sx(40) + KvnRec.EntreeCube(sortie) * Sx(30)
	local alpha = math.Clamp(t / 0.12, 0, 1) * (1 - sortie)
	local y = math.Round(yBas - h + dy)


	local vy = Sx(d.palier and 600 or 640)
	surface.SetMaterial(DEGRADE)
	surface.SetDrawColor(6, 24, 30, 255 * (d.palier and 0.42 or 0.38) * alpha)
	surface.DrawTexturedRect(0, vy, ScrW(), ScrH() - vy)

	local ix, iy = x + Sx(4), y + Sx(4)
	local rangY = d.palier and 140 or 128
	local sept = d.septieme
	local cx7 = ix + Sx(CENTRES[7])
	local cy = iy + Sx(rangY)


	local allume = math.Clamp((t - 0.78) / 0.3, 0, 1)
	if sept and allume > 0 then
		image(MAT.lueur, cx7, cy, Sx(520), Sx(520), P.jaune, 255 * 0.30 * allume * alpha)
	end

	surface.SetAlphaMultiplier(alpha)

	if d.palier and allume > 0 then
		local a = Sx(3)
		draw.RoundedBox(Sx(29), x - a, y - a, w + a * 2, h + a * 2, jaune(0.22 * allume))
	end
	KvnRec.Autocollant(x, y, w, h, Sx(26), P.encre, 4, 7, P.encreN, OMBRE55)


	local aTete = KvnRec.SortieCube(math.Clamp((t - 0.12) / 0.25, 0, 1))
	local hy = d.palier and 30 or 22
	local phrase = PALIER_PHRASE[d.palier] or ((d.pos == 1 and d.total == 1) and PREMIERE) or PHRASES[d.pos]
	local titre = "Jour " .. d.serie
	surface.SetFont(F.jour[1])
	local wT = surface.GetTextSize(titre)
	surface.SetFont(F.phrase[1])
	local wP = surface.GetTextSize(phrase)
	local gx = ix + Sx(456) - (wT + Sx(14) + Sx(6) + Sx(14) + wP) / 2
	surface.SetAlphaMultiplier(alpha * aTete)
	draw.SimpleText(titre, F.jour[1], gx, iy + Sx(haut(hy, 44, F.jour)), P.creme)
	disque(gx + wT + Sx(14) + Sx(3), iy + Sx(hy + 22), Sx(6), creme(0.35))
	draw.SimpleText(phrase, F.phrase[1], gx + wT + Sx(34), iy + Sx(haut(hy + 8, 28, F.phrase)), creme(0.8))
	surface.SetAlphaMultiplier(alpha)


	local rx0, rx1 = ix + Sx(108), ix + Sx(812)
	local rh = Sx(10)
	local ry = cy - rh / 2
	draw.RoundedBox(rh / 2, rx0, ry, rx1 - rx0, rh, P.piste)
	draw.RoundedBox(rh / 2, rx0, ry, rx1 - rx0, Sx(2), OMBRE_RAIL)
	local hier = d.pos > 1 and (ix + Sx(CENTRES[d.pos - 1])) or rx0
	local auj = ix + Sx(CENTRES[d.pos])
	local fin = Lerp(easeInOutCubic((t - 0.48) / 0.3), hier, auj)
	if sept and t >= 0.78 then

		local mid = rx0 + (rx1 - rx0) * 0.78
		draw.RoundedBox(rh / 2, rx0, ry, mid - rx0 + rh, rh, P.sarcelle)
		local pas = 12
		for i = 0, pas - 1 do
			local a0 = mid + (rx1 - mid) * i / pas
			draw.RoundedBox(0, a0, ry, (rx1 - mid) / pas + 1, rh, DEGRADE_RAIL[i])
		end
		draw.RoundedBox(rh / 2, rx1 - rh, ry, rh, rh, P.jaune)
	elseif fin > rx0 then
		draw.RoundedBox(rh / 2, rx0, ry, fin - rx0, rh, P.sarcelle)
	end


	local flipT = t - 0.78
	if allume > 0 then
		if sept then
			image(MAT.lueur, cx7, cy, Sx(300), Sx(280), P.jaune, 255 * 0.40 * allume)
			rayons(cx7, cy, 20, Sx(133), Sx(78), maintenant * 10, jaune(0.24 * allume))
		else
			image(MAT.lueur, auj, cy, Sx(280), Sx(190), P.jaune, 255 * 0.34 * allume)
			rayons(auj, cy, 16, Sx(98), Sx(58), maintenant * 10, jaune(0.20 * allume))
		end
	end


	local montants = S.Montants
	local amtY = d.palier and 196 or 186
	for i = 1, 7 do
		local ta = t - 0.2 - (i - 1) * 0.04
		if ta > 0 then
			local jx = ix + Sx(CENTRES[i])
			local sc = 0.7 + 0.3 * KvnRec.SortieDos(math.Clamp(ta / 0.22, 0, 1), 1.8)
			local aJ = math.Clamp(ta / 0.1, 0, 1)
			local etat = i < d.pos and "fait" or (i == d.pos and "jour" or (i == d.pos + 1 and "demain" or "avenir"))
			surface.SetAlphaMultiplier(alpha * aJ)
			echelleAutour(jx, cy, sc)
			if etat == "fait" then
				jeton(jx, cy, Sx(68), P.sarcelle, 4, 5)
				KvnRec.Icone("check", jx, cy, Sx(32), P.encre)
			elseif etat == "jour" then


				local lx, dore = 1, false
				if flipT >= 0 then
					if flipT < 0.12 then lx = 1 - KvnRec.EntreeCube(flipT / 0.12)
					else dore = true lx = KvnRec.SortieDos(math.Clamp((flipT - 0.12) / 0.18, 0, 1), 2) end
				end
				local gros = 1
				if sept and flipT > 0 and flipT < 0.4 then gros = 1 + 0.18 * math.sin(flipT / 0.4 * math.pi) end
				local dJ = Sx(sept and 116 or 100)
				echelleAutour(jx, cy, math.max(0.001, lx) * gros, gros)
				if dore then
					disque(jx, cy + Sx(sept and 7 or 6), dJ, P.encreN)
					image(MAT.p_or, jx, cy, dJ, dJ)
					if sept then
						image(MAT.etoile_or, jx, cy, Sx(60), Sx(60))
					else
						local chiffre = tostring(d.pos)

						draw.SimpleText(chiffre, F.chiffre[1], jx, cy + Sx(2), REFLET, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
						draw.SimpleText(chiffre, F.chiffre[1], jx, cy, OR_FONCE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				else
					if sept then
						disque(jx, cy + Sx(6), Sx(84), P.encreN)
						image(MAT.p_ombre84, jx, cy, Sx(94), Sx(94))
						image(MAT.etoile, jx, cy, Sx(42), Sx(42), P.jaune, 153)
					else
						jeton(jx, cy, dJ, AVENIR, 5, 6)
						draw.SimpleText(tostring(d.pos), F.chiffre[1], jx, cy, creme(0.32), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				end
				cam.PopModelMatrix()
			elseif i == 7 then

				disque(jx, cy + Sx(6), Sx(84), P.encreN)
				image(MAT.p_ombre84, jx, cy, Sx(94), Sx(94))
				image(MAT.etoile, jx, cy, Sx(42), Sx(42), P.jaune, 153)
			elseif etat == "demain" then
				jeton(jx, cy, Sx(68), P.piste, 4, 5)

				local pa = 0.5
				local tp = t - 1.2
				if tp > 0 and tp < 1.2 then pa = 0.5 + 0.5 * math.sin(easeInOutCubic((tp % 0.6) / 0.6) * math.pi) end
				image(MAT.pointilles, jx, cy, Sx(68), Sx(68), P.jaune, 255 * pa)
				draw.SimpleText(tostring(i), F.numero[1], jx, cy, creme(0.6), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				jeton(jx, cy, Sx(68), AVENIR, 4, 5)
				draw.SimpleText(tostring(i), F.numero[1], jx, cy, creme(0.32), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			cam.PopModelMatrix()


			local m = KvnRec.Argent(montants[i])


			local sousLabel = not d.palier
			if etat == "jour" then
				local ta2 = t - 0.8
				if ta2 > 0 then
					local f = sept and F.montant7Jour or F.montantJour
					local yy = sept and (d.palier and 200 or 190) or (amtY - 2)
					local s2 = 0.6 + 0.4 * KvnRec.SortieDos(math.Clamp(ta2 / 0.32, 0, 1), 2.2)
					local lh = sept and 34 or 28
					local ty = iy + Sx(haut(yy, lh, f))
					echelleAutour(jx, iy + Sx(yy + lh / 2), s2)
					draw.SimpleText("+" .. m, f[1], jx, ty, P.jaune, TEXT_ALIGN_CENTER)
					cam.PopModelMatrix()
				end
			elseif i == 7 then

				draw.SimpleText(m, F.montant7[1], jx, iy + Sx(haut(amtY - 2, 22, F.montant7)), jaune(0.85), TEXT_ALIGN_CENTER)
				if sousLabel then
					if etat == "demain" then KvnRec.Espace("DEMAIN", F.petit[1], jx, iy + Sx(haut(amtY + 21, 14, F.petit)), MENTHE, 2, TEXT_ALIGN_CENTER)
					else KvnRec.Espace("PALIER 7 JOURS", F.petit[1], jx, iy + Sx(haut(amtY + 21, 14, F.petit)), jaune(0.7), 1.5, TEXT_ALIGN_CENTER) end
				end
			elseif etat == "fait" then
				draw.SimpleText(m, F.montant[1], jx, iy + Sx(haut(amtY, 20, F.montant)), creme(0.45), TEXT_ALIGN_CENTER)
			elseif etat == "demain" then
				draw.SimpleText(m, F.montant[1], jx, iy + Sx(haut(amtY, 20, F.montant)), creme(0.72), TEXT_ALIGN_CENTER)
				if sousLabel then KvnRec.Espace("DEMAIN", F.petit[1], jx, iy + Sx(haut(amtY + 21, 14, F.petit)), MENTHE, 2, TEXT_ALIGN_CENTER) end
			else
				draw.SimpleText(m, F.montant[1], jx, iy + Sx(haut(amtY, 20, F.montant)), creme(0.35), TEXT_ALIGN_CENTER)
			end
			surface.SetAlphaMultiplier(alpha)
		end
	end


	local ex = sept and cx7 or auj
	for i, e in ipairs(sept and ETINCELLES7 or ETINCELLES) do
		local te = t - 0.8 - (i - 1) * 0.06
		if te > 0 and te < 0.6 then
			local s2 = te < 0.3 and KvnRec.SortieCube(te / 0.3) or 1 - KvnRec.EntreeCube((te - 0.3) / 0.3)
			local e2 = Sx(e[3]) * s2
			image(MAT.etincelle, ex + Sx(e[1]), cy + Sx(e[2]), e2, e2, OR_CLAIR)
		end
	end


	if sept and t >= 0.8 and t < 1.6 then
		if not d.confettis then
			d.confettis = {}
			for i = 1, 9 do
				local a = math.rad(math.Rand(-80, -15))
				d.confettis[i] = { dist = math.Rand(60, 140), a = a, w = math.Rand(11, 20), h = math.Rand(7, 12), rot = math.Rand(0, 360), vr = math.Rand(-300, 300) }
			end
		end
		local tc = t - 0.8
		for _, c in ipairs(d.confettis) do
			local p = KvnRec.SortieCube(math.min(1, tc / 0.5))
			local chute = tc > 0.2 and 0.5 * 300 * (tc - 0.2) ^ 2 or 0
			local px = cx7 + math.cos(c.a) * Sx(c.dist) * p
			local py = cy + math.sin(c.a) * Sx(c.dist) * p + Sx(chute)
			local ac = 255 * math.Clamp((1.6 - t) / 0.25, 0, 1)
			image(MAT.p_or, px, py, Sx(c.w), Sx(c.h), nil, ac, c.rot + c.vr * tc)
		end
	end


	if d.palier then
		draw.SimpleText(PIED_PALIER[d.palier] or "", F.pied[1], ix + Sx(456), iy + Sx(haut(226, 20, F.pied)), creme(0.62), TEXT_ALIGN_CENTER)
	elseif d.grace then
		draw.SimpleText(GRACE, F.grace[1], ix + Sx(456), iy + Sx(haut(226, 20, F.grace)), MENTHE, TEXT_ALIGN_CENTER)
	end
	do

		local iyT = d.haute and 250 or 226
		surface.SetFont(F.pied[1])
		local w1 = surface.GetTextSize(INVITE_AVANT)
		local w3 = surface.GetTextSize(INVITE_APRES)
		surface.SetFont(F.grace[1])
		local w2 = surface.GetTextSize(TOUCHE)
		local tx = ix + Sx(456) - (w1 + w2 + w3) / 2
		draw.SimpleText(INVITE_AVANT, F.pied[1], tx, iy + Sx(haut(iyT, 20, F.pied)), creme(0.62))
		draw.SimpleText(TOUCHE, F.grace[1], tx + w1, iy + Sx(haut(iyT, 20, F.grace)), MENTHE)
		draw.SimpleText(INVITE_APRES, F.pied[1], tx + w1 + w2, iy + Sx(haut(iyT, 20, F.pied)), creme(0.62))
	end
	local bw = Sx(872)
	local bh = math.max(2, R(3))
	local by = iy + Sx(H - 8) - Sx(8) - bh
	draw.RoundedBox(Sx(2), ix + Sx(20), by, bw, bh, P.piste)
	local reste = math.Clamp(1 - t / d.duree, 0, 1)
	if reste > 0 then draw.RoundedBox(Sx(2), ix + Sx(20), by, bw * reste, bh, d.palier and P.jaune or P.sarcelle) end


	if d.palier then
		local tr = t - 0.7
		if tr > 0 then
			local e = KvnRec.SortieDos(math.Clamp(tr / 0.42, 0, 1), 1.6)
			local texte = "PALIER " .. d.palier .. " JOURS"
			surface.SetFont(F.ruban[1])
			local wt = surface.GetTextSize(texte)
			local pw, ph = Sx(24) + Sx(22) + Sx(10) + wt + Sx(24), Sx(48)
			local pcx = x + w / 2
			local pcy = y - Sx(24) + ph / 2 - (1 - e) * Sx(40)
			local sc = 1.3 - 0.3 * e
			mX:Identity()
			vX:SetUnpacked(pcx, pcy, 0) mX:Translate(vX)
			aX:SetUnpacked(0, -2, 0) mX:Rotate(aX)
			vX:SetUnpacked(sc, sc, 1) mX:Scale(vX)
			cam.PushModelMatrix(mX, true)
			surface.SetAlphaMultiplier(alpha * math.Clamp(tr / 0.1, 0, 1))
			KvnRec.Autocollant(-pw / 2, -ph / 2, pw, ph, Sx(24), P.jaune, 4, 5)
			image(MAT.etoile, -pw / 2 + Sx(24) + Sx(11), 0, Sx(22), Sx(22), P.encre)
			draw.SimpleText(texte, F.ruban[1], -pw / 2 + Sx(24) + Sx(22) + Sx(10), 0, P.encre, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			cam.PopModelMatrix()
		end
	end
	surface.SetAlphaMultiplier(1)
end




concommand.Add("kvn_rec_serie_demo", function(_, _, args)
	local serie = math.max(1, math.floor(tonumber(args[1]) or 3))
	M.Montrer({ serie = serie, montant = KvnRec.MontantSerie(serie), grace = args[2] == "grace", repart = args[2] == "repart",
		total = args[2] == "premier" and 1 or serie, verse = true })
end)

