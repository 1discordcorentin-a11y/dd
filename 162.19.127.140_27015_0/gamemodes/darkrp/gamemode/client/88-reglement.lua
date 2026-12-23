-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/88-reglement.lua




















local T = KAVEN.Terminal
local C = KAVEN.Charte
local I = KAVEN.Interface


local F = {
	sur = "Kaven.Minuscule",
	titre = "Menu.Logo",
	version = "Kaven.Petit",
	onglet = "Kaven.Fort",
	groupe = "F4.Ti16",
	carte = "F4.Ti19",
	texte = "Kaven.Moyen",
	petit = "Kaven.Petit",
	bouton = "Kaven.Fort",
	metier = "Kaven.Gras",
	fort = "Kaven.Fort",
}


local ACCENTS = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë", ["à"] = "À", ["â"] = "Â", ["î"] = "Î", ["ï"] = "Ï",
	["ô"] = "Ô", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["ç"] = "Ç" }
local function majuscules(s)
	s = string.upper(tostring(s or ""))
	for petit, grand in pairs(ACCENTS) do s = string.gsub(s, petit, grand) end
	return s
end

local function E(v) return I.E(v) end


local LARG, HAUT = 1120, 780
local MARGE = 36
local ENTETE = 186
local PIED = 88
local RAYON = 26
local PAD = 22


local VOILE = C.Alpha(C.EncreProfond, 150)
local VERRE = C.Alpha(C.Encre, 236)
local TEXTE = C.Alpha(C.Craie, 222)
local FILET = C.Alpha(C.Craie, 20)
local CARTE = C.Alpha(C.Craie, 10)
local CARTE_HAUT = C.Alpha(C.Craie, 14)
local PASTILLE = C.Alpha(C.Turquoise, 40)
local PUCE = C.Alpha(C.Craie, 16)
local OR_FOND = C.Alpha(C.Etincelle, 30)
local CURSEUR = C.Alpha(C.TurquoiseClair, 150)
local GRAD = Material("gui/gradient_down")
local GRAD_BAS = Material("gui/gradient_up")


local tmp = Color(0, 0, 0)
local function teinte(c, a)
	tmp.r, tmp.g, tmp.b, tmp.a = c.r, c.g, c.b, a
	return tmp
end

local ONGLETS = {
	{ id = "regles", zone = "onglet_regles", nom = "Les règles" },
	{ id = "armes", zone = "onglet_armes", nom = "Les armes par métier" },
}
local ANIMEES = { "fermer_x", "fermer", "site", "onglet_regles", "onglet_armes" }
local PROVISOIRE = "Version provisoire, en cours de validation : en cas de doute, c'est le règlement du site qui fait foi."

local function R() return T.Reglement or {} end






local function lignes(texte, police, largeur, fort)
	surface.SetFont(police)
	local marque = {}
	for _, f in ipairs(fort or {}) do
		local debut = 1
		while true do
			local a, b = string.find(texte, f, debut, true)
			if not a then break end
			for k = a, b do marque[k] = true end
			debut = b + 1
		end
	end
	local mots = {}
	for a, mot in string.gmatch(texte, "()(%S+)") do
		local prec = mots[#mots]
		if prec and (string.find(mot, "^[%$:;!%?»]") or prec.t == "«"
			or (string.find(prec.t, "%d$") and string.find(mot, "^%d"))) then
			prec.t = prec.t .. " " .. mot
		else
			mots[#mots + 1] = { t = mot, fort = marque[a] == true }
		end
	end
	local espace = surface.GetTextSize(" ")
	local res, ligne, x = {}, nil, 0
	for _, m in ipairs(mots) do
		local l = surface.GetTextSize(m.t)
		if ligne and x + espace + l > largeur then ligne = nil end
		if ligne then
			x = x + espace
		else
			ligne, x = {}, 0
			res[#res + 1] = ligne
		end
		local s = ligne[#ligne]
		if s and s.fort == m.fort then
			s.t = s.t .. " " .. m.t
		else
			ligne[#ligne + 1] = { t = m.t, x = x, fort = m.fort }
		end
		x = x + l
	end
	return res
end



local function bande(el, y, l)
	local lt = lignes(PROVISOIRE, F.texte, l - E(PAD) * 2 - E(40), nil)
	local h = math.max(E(54), E(16) * 2 + #lt * E(24))
	el[#el + 1] = { genre = "bande", x = 0, y = y, l = l, h = h, lignes = lt }
	return y + h + E(26)
end


local function doute(texte, largeur)
	if not (R().aValider and texte) then return {} end
	return lignes("À confirmer : " .. texte, F.petit, largeur, nil)
end

local function carte(c, l)
	local pad = E(PAD)
	local et = c.etiquette and majuscules(c.etiquette) or nil
	surface.SetFont(F.sur)
	local le = et and (surface.GetTextSize(et) + E(22)) or 0
	local corps = lignes(c.texte or "", F.texte, l - pad * 2, c.fort)
	local d = doute(c.aConfirmer, l - pad * 2)
	return { genre = "carte", titre = c.titre or "", etiquette = et, le = le, corps = corps, doute = d,
		h = pad + E(30) + E(10) + #corps * E(25) + (#d > 0 and E(8) + #d * E(21) or 0) + pad - E(4) }
end

local function pageRegles(l)
	local el, y = {}, 0
	if R().aValider then y = bande(el, y, l) end
	local ecart = E(16)
	local col = math.floor((l - ecart) / 2)
	for _, g in ipairs(R().regles or {}) do
		el[#el + 1] = { genre = "groupe", x = 0, y = y, l = l, texte = majuscules(g.groupe) }
		y = y + E(36)
		local cartes = g.cartes or {}
		for i = 1, #cartes, 2 do
			local a = carte(cartes[i], col)
			local b = cartes[i + 1] and carte(cartes[i + 1], col)
			local h = math.max(a.h, b and b.h or 0)
			a.x, a.y, a.l, a.h = 0, y, col, h
			el[#el + 1] = a
			if b then
				b.x, b.y, b.l, b.h = col + ecart, y, col, h
				el[#el + 1] = b
			end
			y = y + h + ecart
		end
		y = y + E(18)
	end
	return { h = y, el = el }
end


local function couleurCategorie(nom)
	local cats = nom and DarkRP and DarkRP.getCategories and DarkRP.getCategories()
	for _, c in ipairs(cats and cats.jobs or {}) do
		if c.name == nom and istable(c.color) then return c.color end
	end
	return C.Turquoise
end


local function puces(liste, largeur)
	surface.SetFont(F.petit)
	local t, x, y = {}, 0, 0
	local hp, ep = E(30), E(8)
	for _, nom in ipairs(liste or {}) do
		local texte, w = nom, surface.GetTextSize(nom) + E(28)
		if w > largeur then texte, w = I.Tronquer(nom, F.petit, largeur - E(28)), largeur end
		if x > 0 and x + w > largeur then x, y = 0, y + hp + ep end
		t[#t + 1] = { t = texte, x = x, y = y, l = w }
		x = x + w + ep
	end
	return t, #t > 0 and (y + hp) or 0
end

local SECTIONS = { { "dotation", "AU DÉPART" }, { "achat", "PEUT ACHETER" } }



local function ligneArmes(a, l)
	local pad = E(PAD)
	local gauche = math.floor(l * 0.34)
	local droite = l - gauche - pad * 2
	local metiers = lignes(table.concat(a.metiers or {}, ", "), F.metier, gauche - pad - E(26), nil)
	local blocs, y = {}, 0
	local function bloc(b, h)
		b.y = y
		blocs[#blocs + 1] = b
		y = y + h
	end
	local function texte(t, police, couleur, pas, apres)
		local ls = lignes(t, police, droite, nil)
		bloc({ quoi = "texte", lignes = ls, police = police, couleur = couleur, pas = pas }, #ls * pas + (apres or 0))
	end
	if a.permises then
		bloc({ quoi = "titre", t = "ARMES PERMISES" }, E(22))
		texte(a.permises, F.fort, C.Etincelle, E(24), E(12))
	end
	for _, s in ipairs(SECTIONS) do
		local liste = a[s[1]]
		if liste and #liste > 0 then
			bloc({ quoi = "titre", t = s[2] }, E(22))
			local p, h = puces(liste, droite)
			bloc({ quoi = "puces", puces = p }, h + E(12))
		end
	end
	if a.note and a.note ~= "" then texte(a.note, F.petit, C.CraieFaible, E(22), E(6)) end
	local d = doute(a.aConfirmer, droite)
	if #d > 0 then bloc({ quoi = "texte", lignes = d, police = F.petit, couleur = C.Etincelle, pas = E(22) }, #d * E(22)) end
	local categorie = a.categorie and majuscules(a.categorie) or nil
	local hGauche = (categorie and E(24) or 0) + #metiers * E(26)
	return { genre = "armes", categorie = categorie, couleur = couleurCategorie(a.categorie), metiers = metiers,
		blocs = blocs, gauche = gauche, h = pad * 2 + math.max(hGauche, y) }
end

local function pageArmes(l)
	local el, y = {}, 0
	if R().aValider then y = bande(el, y, l) end
	for _, a in ipairs(R().armes or {}) do
		local e = ligneArmes(a, l)
		e.x, e.y, e.l = 0, y, l
		el[#el + 1] = e
		y = y + e.h + E(12)
	end
	if R().pied then
		local p = lignes(R().pied, F.petit, l, nil)
		el[#el + 1] = { genre = "pied", x = 0, y = y + E(6), lignes = p }
		y = y + E(6) + #p * E(22)
	end
	return { h = y + E(8), el = el }
end


local pages, pagesL, pagesH, pagesR = {}, 0, 0, nil
hook.Add("Kaven_PolicesRefaites", "kaven_reglement", function() pages = {} end)

local function page(onglet, l)
	if ScrW() ~= pagesL or ScrH() ~= pagesH or T.Reglement ~= pagesR then
		pages, pagesL, pagesH, pagesR = {}, ScrW(), ScrH(), T.Reglement
	end
	local p = pages[onglet]
	if not p then
		p = onglet == "armes" and pageArmes(l) or pageRegles(l)
		local lien = R().lien
		p.lien = lien and ("Le règlement complet, avec les sanctions : " .. (string.gsub(lien, "^https?://", ""))) or nil
		pages[onglet] = p
	end
	return p
end



local function dessinerSegments(ligne, police, x, y, couleur)
	for _, s in ipairs(ligne) do
		draw.SimpleText(s.t, police, x + s.x, y, s.fort and C.Etincelle or couleur)
	end
end

local DESSIN = {}

function DESSIN.bande(e, x, y)
	draw.RoundedBox(E(16), x, y, e.l, e.h, OR_FOND)
	draw.RoundedBox(E(2), x, y + E(14), E(4), e.h - E(28), C.Etincelle)
	local d = E(26)
	local cx, cy = x + E(PAD) + d / 2, y + e.h / 2
	draw.RoundedBox(d / 2, cx - d / 2, cy - d / 2, d, d, C.Etincelle)
	draw.SimpleText("!", F.carte, cx, cy, C.Encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	local ty = y + (e.h - #e.lignes * E(24)) / 2
	for _, ligne in ipairs(e.lignes) do
		dessinerSegments(ligne, F.texte, x + E(PAD) + E(40), ty, C.Etincelle)
		ty = ty + E(24)
	end
end

function DESSIN.groupe(e, x, y)
	local l = I.TexteEspace(e.texte, F.groupe, x, y, C.TurquoiseClair, E(2))
	surface.SetDrawColor(FILET)
	surface.DrawRect(x + l + E(16), y + E(10), math.max(0, e.l - l - E(16)), 1)
end

function DESSIN.carte(e, x, y)
	local pad = E(PAD)
	draw.RoundedBox(E(18), x, y, e.l, e.h, CARTE)
	surface.SetDrawColor(CARTE_HAUT)
	surface.DrawRect(x + E(18), y, e.l - E(36), 1)
	draw.SimpleText(e.titre, F.carte, x + pad, y + pad, C.Craie)
	if e.etiquette then
		local px, ph = x + e.l - pad - e.le, E(26)
		draw.RoundedBox(ph / 2, px, y + pad + E(1), e.le, ph, PASTILLE)
		draw.SimpleText(e.etiquette, F.sur, px + e.le / 2, y + pad + E(1) + ph / 2, C.TurquoiseClair,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	local ty = y + pad + E(40)
	for _, ligne in ipairs(e.corps) do
		dessinerSegments(ligne, F.texte, x + pad, ty, TEXTE)
		ty = ty + E(25)
	end
	ty = ty + E(8)
	for _, ligne in ipairs(e.doute) do
		dessinerSegments(ligne, F.petit, x + pad, ty, C.Etincelle)
		ty = ty + E(21)
	end
end

DESSIN.armes = function(e, x, y)
	local pad = E(PAD)
	draw.RoundedBox(E(18), x, y, e.l, e.h, CARTE)
	surface.SetDrawColor(CARTE_HAUT)
	surface.DrawRect(x + E(18), y, e.l - E(36), 1)

	local gx, gy = x + pad, y + pad
	draw.RoundedBox(E(2), gx, gy + E(2), E(4), e.h - pad * 2 - E(4), e.couleur)
	gx = gx + E(18)
	if e.categorie then
		I.TexteEspace(e.categorie, F.sur, gx, gy, e.couleur, E(2))
		gy = gy + E(24)
	end
	for _, ligne in ipairs(e.metiers) do
		dessinerSegments(ligne, F.metier, gx, gy, C.Craie)
		gy = gy + E(26)
	end

	local dx, dy = x + e.gauche + pad, y + pad
	for _, b in ipairs(e.blocs) do
		local by = dy + b.y
		if b.quoi == "titre" then
			I.TexteEspace(b.t, F.sur, dx, by, C.CraieFaible, E(2))
		elseif b.quoi == "texte" then
			for i, ligne in ipairs(b.lignes) do dessinerSegments(ligne, b.police, dx, by + (i - 1) * b.pas, b.couleur) end
		else
			local hp = E(30)
			for _, pu in ipairs(b.puces) do
				draw.RoundedBox(hp / 2, dx + pu.x, by + pu.y, pu.l, hp, PUCE)
				draw.SimpleText(pu.t, F.petit, dx + pu.x + pu.l / 2, by + pu.y + hp / 2, C.Craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
	end
end

function DESSIN.pied(e, x, y)
	for _, ligne in ipairs(e.lignes) do
		dessinerSegments(ligne, F.petit, x, y, C.CraieTresFaible)
		y = y + E(22)
	end
end



local fond
local onglet = "regles"
local defil, defilCible, defilMax = 0, 0, 0
local zones, nZones = {}, 0
local survol, appui
local anim = {}
local derniere = 0

local function zone(id, x, y, l, h)
	nZones = nZones + 1
	local z = zones[nZones]
	if not z then z = {} zones[nZones] = z end
	z.id, z.x1, z.y1, z.x2, z.y2 = id, x, y, x + l, y + h
end

local function zoneSous(mx, my)
	for i = nZones, 1, -1 do
		local z = zones[i]
		if mx >= z.x1 and mx <= z.x2 and my >= z.y1 and my <= z.y2 then return z end
	end
	return nil
end

local function survolDe(id)
	return anim[id] or 0
end

local function bouton(id, texte, x, y, l, h, principal)
	local s = survolDe(id)
	if principal then
		draw.RoundedBox(h / 2, x, y, l, h, C.Turquoise)
		if s > 0 then draw.RoundedBox(h / 2, x, y, l, h, teinte(C.TurquoiseClair, 70 * s)) end
		draw.SimpleText(texte, F.bouton, x + l / 2, y + h / 2, C.Encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	else
		draw.RoundedBox(h / 2, x, y, l, h, teinte(C.Craie, 16 + 18 * s))
		draw.SimpleText(texte, F.bouton, x + l / 2, y + h / 2, C.Craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	zone(id, x, y, l, h)
end

local function taille()
	return math.min(E(LARG), ScrW() - E(48)), math.min(E(HAUT), ScrH() - E(48))
end

local function peindre(self, w, h)
	local maintenant = RealTime()
	local dt = math.min(maintenant - derniere, 0.1)
	derniere = maintenant


	local a
	if self.fermeture then
		a = 1 - math.Clamp((maintenant - self.fermeture) / 0.12, 0, 1)
		if a <= 0 then return end
	else
		local t = 1 - math.Clamp((maintenant - self.ouverture) / 0.18, 0, 1)
		a = 1 - t * t * t
	end
	nZones = 0
	local D = KAVEN.Dessin
	local Rg = R()

	surface.SetAlphaMultiplier(a)
	surface.SetDrawColor(VOILE)
	surface.DrawRect(0, 0, w, h)

	local l, ht = taille()
	local px = math.floor((w - l) / 2)
	local py = math.floor((h - ht) / 2 + E(10) * (1 - a))
	local r = E(RAYON)
	self.kx, self.ky, self.kl, self.kh = px, py, l, ht


	if D and D.OmbreDouce then D.OmbreDouce(r, px, py, l, ht, E(18), E(40), 0.45) end
	if D and D.Flou then D.Flou(px, py, l, ht, r, 6) end
	draw.RoundedBox(r, px, py, l, ht, VERRE)
	if D and D.DecouperDebut then
		D.DecouperDebut(px, py, l, ht, r)
		surface.SetMaterial(GRAD)
		surface.SetDrawColor(C.Turquoise.r, C.Turquoise.g, C.Turquoise.b, 26)
		surface.DrawTexturedRect(px, py, l, E(ENTETE))
		if D.Halo then D.Halo(px + E(140), py + E(20), E(320), C.Turquoise, 0.10, 1) end
		D.DecouperFin()
	end
	if D and D.Anneau then D.Anneau(px, py, l, ht, r, 1, C.VerreLisere) end


	local x0 = px + E(MARGE)
	I.TexteEspace("LE TERMINAL · KAVEN RP", F.sur, x0, py + E(30), C.TurquoiseClair, E(2.5))
	draw.SimpleText("Le règlement", F.titre, x0, py + E(48), C.Craie)
	draw.SimpleText(Rg.version or "", F.version, x0, py + E(94), C.CraieFaible)

	local dF = E(42)
	local fx, fy = px + l - E(MARGE) - dF, py + E(30)
	local sf = survolDe("fermer_x")
	draw.RoundedBox(dF / 2, fx, fy, dF, dF, teinte(C.Craie, 16 + 20 * sf))
	draw.NoTexture()
	surface.SetDrawColor(C.Craie)
	surface.DrawTexturedRectRotated(fx + dF / 2, fy + dF / 2, E(16), math.max(2, E(2.5)), 45)
	surface.DrawTexturedRectRotated(fx + dF / 2, fy + dF / 2, E(16), math.max(2, E(2.5)), -45)
	zone("fermer_x", fx, fy, dF, dF)
	if Rg.aValider then
		local t = "VERSION PROVISOIRE"
		surface.SetFont(F.sur)
		local lp = surface.GetTextSize(t) + E(28)
		local hp = E(30)
		local ppx = fx - E(14) - lp
		draw.RoundedBox(hp / 2, ppx, fy + (dF - hp) / 2, lp, hp, OR_FOND)
		draw.SimpleText(t, F.sur, ppx + lp / 2, fy + dF / 2, C.Etincelle, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end


	local ox, oy, oh = x0, py + E(128), E(42)
	surface.SetFont(F.onglet)
	for _, o in ipairs(ONGLETS) do
		local lo = surface.GetTextSize(o.nom) + E(44)
		if o.id == onglet then
			draw.RoundedBox(oh / 2, ox, oy, lo, oh, C.Turquoise)
			draw.SimpleText(o.nom, F.onglet, ox + lo / 2, oy + oh / 2, C.Encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			draw.RoundedBox(oh / 2, ox, oy, lo, oh, teinte(C.Craie, 14 + 18 * survolDe(o.zone)))
			draw.SimpleText(o.nom, F.onglet, ox + lo / 2, oy + oh / 2, TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			zone(o.zone, ox, oy, lo, oh)
		end
		surface.SetFont(F.onglet)
		ox = ox + lo + E(10)
	end
	surface.SetDrawColor(FILET)
	surface.DrawRect(x0, py + E(ENTETE) - 1, l - E(MARGE) * 2, 1)


	local bx, by = x0, py + E(ENTETE)
	local bl, bh = l - E(MARGE) * 2, ht - E(ENTETE) - E(PIED)
	local p = page(onglet, bl)
	local haut = p.h + E(44)
	defilMax = math.max(0, haut - bh)
	defilCible = math.Clamp(defilCible, 0, defilMax)
	defil = Lerp(math.min(1, dt * 14), defil, defilCible)
	if math.abs(defil - defilCible) < 0.5 then defil = defilCible end
	render.SetScissorRect(px, by, px + l, by + bh, true)
	local cy = by + E(22) - math.floor(defil)
	for _, e in ipairs(p.el) do
		local ey = cy + e.y
		if ey + (e.h or E(40)) >= by and ey <= by + bh then DESSIN[e.genre](e, bx + e.x, ey) end
	end
	if defil < defilMax - 1 then
		surface.SetMaterial(GRAD_BAS)
		surface.SetDrawColor(VERRE)
		surface.DrawTexturedRect(px, by + bh - E(36), l, E(36))
	end
	render.SetScissorRect(0, 0, 0, 0, false)
	if defilMax > 0 then
		local rx, ry, rh = px + l - E(16), by + E(14), bh - E(28)
		draw.RoundedBox(E(2), rx, ry, E(4), rh, FILET)
		local th = math.max(E(40), rh * bh / haut)
		draw.RoundedBox(E(2), rx, ry + (rh - th) * (defil / defilMax), E(4), th, CURSEUR)
	end


	local pyp = py + ht - E(PIED)
	surface.SetDrawColor(FILET)
	surface.DrawRect(x0, pyp, l - E(MARGE) * 2, 1)
	local hb = E(46)
	local yb = pyp + (E(PIED) - hb) / 2
	surface.SetFont(F.bouton)
	local lf = surface.GetTextSize("Fermer") + E(48)
	local ls = surface.GetTextSize("Lire sur le site") + E(48)
	local xb = px + l - E(MARGE) - lf
	bouton("fermer", "Fermer", xb, yb, lf, hb, false)
	if Rg.lien then
		bouton("site", "Lire sur le site", xb - E(12) - ls, yb, ls, hb, true)
		draw.SimpleText(p.lien or "", F.petit, x0, pyp + E(PIED) / 2, C.CraieFaible, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	surface.SetAlphaMultiplier(1)


	local mx, my = input.GetCursorPos()
	local z = not self.fermeture and zoneSous(mx, my) or nil
	survol = z and z.id or nil
	for _, o in ipairs(ANIMEES) do
		anim[o] = math.Approach(anim[o] or 0, o == survol and 1 or 0, dt / 0.12)
	end
	local curseur = survol and "hand" or "arrow"
	if self.kcurseur ~= curseur then self:SetCursor(curseur) self.kcurseur = curseur end
end

local function peutOuvrir()
	local lp = LocalPlayer()
	if not IsValid(lp) or not lp:Alive() then return false end
	if gui.IsGameUIVisible() then return false end
	if KvnAccueil and KvnAccueil.Ecran and KvnAccueil.Ecran.Actif and KvnAccueil.Ecran.Actif() then return false end
	if KvnPerso and KvnPerso.EcranActif and KvnPerso.EcranActif() then return false end
	return true
end

function T.ReglementOuvert() return IsValid(fond) and not fond.fermeture end

function T.FermerReglement()
	if not IsValid(fond) or fond.fermeture then return end
	fond.fermeture = RealTime()
	fond:SetMouseInputEnabled(false)
	fond:SetKeyboardInputEnabled(false)
	hook.Remove("OnPauseMenuShow", "kaven_reglement")
end

local function agir(id)
	if id == "fermer" or id == "fermer_x" then T.FermerReglement()
	elseif id == "site" then
		local lien = R().lien
		if lien then gui.OpenURL(lien) end
	elseif string.sub(id, 1, 7) == "onglet_" then
		onglet = string.sub(id, 8)
		defil, defilCible = 0, 0
	end
end

local function toucheUtiliser()
	local b = input.LookupBinding("+use")
	return b and input.GetKeyCode(b) or KEY_E
end

function T.OuvrirFenetreReglement()
	if T.ReglementOuvert() or not peutOuvrir() then return end
	if IsValid(fond) then fond:Remove() end
	derniere = RealTime()
	defil, defilCible = 0, 0
	survol, appui = nil, nil
	fond = vgui.Create("EditablePanel")
	fond.ouverture = RealTime()
	fond:SetPos(0, 0)
	fond:SetSize(ScrW(), ScrH())
	fond:MakePopup()
	fond:SetKeyboardInputEnabled(true)
	fond.Paint = peindre
	fond.Think = function(self)
		if self.fermeture and RealTime() - self.fermeture >= 0.12 then self:Remove() return end

		if self:GetWide() ~= ScrW() or self:GetTall() ~= ScrH() then self:SetSize(ScrW(), ScrH()) end
	end
	fond.OnRemove = function(self)
		if fond == self then fond = nil end
		hook.Remove("OnPauseMenuShow", "kaven_reglement")
	end
	fond.OnMouseWheeled = function(_, delta)
		defilCible = math.Clamp(defilCible - delta * E(90), 0, defilMax)
	end
	fond.OnKeyCodePressed = function(_, k)
		if k == toucheUtiliser() or k == KEY_ESCAPE then T.FermerReglement()
		elseif k == KEY_DOWN or k == KEY_PAGEDOWN then defilCible = math.Clamp(defilCible + E(k == KEY_DOWN and 90 or 400), 0, defilMax)
		elseif k == KEY_UP or k == KEY_PAGEUP then defilCible = math.Clamp(defilCible - E(k == KEY_UP and 90 or 400), 0, defilMax)
		end
	end
	fond.OnMousePressed = function(self, code)
		if code ~= MOUSE_LEFT then return end
		local mx, my = input.GetCursorPos()
		local z = zoneSous(mx, my)
		if z then
			appui = z.id
			self:MouseCapture(true)
			return
		end

		if self.kx and (mx < self.kx or mx > self.kx + self.kl or my < self.ky or my > self.ky + self.kh) then
			T.FermerReglement()
		end
	end
	fond.OnMouseReleased = function(self, code)
		if code ~= MOUSE_LEFT then return end
		self:MouseCapture(false)
		local id = appui
		appui = nil
		local z = id and zoneSous(input.GetCursorPos())
		if z and z.id == id then
			surface.PlaySound("garrysmod/ui_click.wav")
			agir(id)
		end
	end

	hook.Add("OnPauseMenuShow", "kaven_reglement", function()
		if T.ReglementOuvert() then T.FermerReglement() return false end
	end)
end


local derniereRedirection = -1e9
function T.OuvrirReglement()
	if not peutOuvrir() or RealTime() - derniereRedirection < 2 then return end
	derniereRedirection = RealTime()
	local lien = R().lien
	gui.OpenURL(isstring(lien) and string.match(lien, "^https://") and lien or "https://kavenrp.fr/reglement")
end

concommand.Add("kvn_reglement", function() T.OuvrirReglement() end)

