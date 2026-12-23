-- oink.industries
-- lua source: addons/kvn_chat/lua/kvn_chat/cl_lignes.lua








local K = KvnChat
local D, C, E = K.D, K.C, K.Emojis
K.Lignes = K.Lignes or {}
local L = K.Lignes

K.Messages = K.Messages or {}
local MSG = K.Messages
L.N = L.N or 0





local NOMMEES = {
	red = C.Corail, rouge = C.Corail,
	pink = Color(255, 122, 198), rose = Color(255, 122, 198),
	purple = Color(183, 140, 242), violet = Color(183, 140, 242),
	blue = Color(78, 168, 240), bleu = Color(78, 168, 240),
	cyan = C.LagonClair, lagon = C.Lagon,
	green = Color(102, 214, 128), vert = Color(102, 214, 128),
	yellow = C.Or, jaune = C.Or, gold = C.Gold, ["or"] = C.Gold,
	orange = Color(255, 154, 90),
	brown = Color(196, 146, 98), marron = Color(196, 146, 98),
	grey = C.CraieFaible, gris = C.CraieFaible,
	white = C.Craie, blanc = C.Craie,
	black = Color(120, 130, 134), noir = Color(120, 130, 134),
}
L.Couleurs = NOMMEES

local hexas = {}
local function hexa(h)
	local c = hexas[h]
	if not c then
		c = D.Lisible(Color(tonumber(string.sub(h, 2, 3), 16), tonumber(string.sub(h, 4, 5), 16), tonumber(string.sub(h, 6, 7), 16)))
		hexas[h] = c
	end
	return c
end




local function texteSimple(sortie, texte, couleur, effet, police)
	local tampon = {}
	local function vider()
		if #tampon > 0 then
			sortie[#sortie + 1] = { k = "t", t = table.concat(tampon), c = couleur, f = police or "texte", fx = effet }
			tampon = {}
		end
	end
	local i, n = 1, #texte
	while i <= n do
		local b = string.byte(texte, i)
		if b == 58 then
			local nom = string.match(texte, "^:([%w_%+%-]+):", i)
			if nom and E.Existe(string.lower(nom)) then
				vider()
				sortie[#sortie + 1] = { k = "e", nom = string.lower(nom) }
				i = i + #nom + 2
			else
				tampon[#tampon + 1] = ":"
				i = i + 1
			end
		elseif (b == 104 or b == 72) and string.find(texte, "^[hH][tT][tT][pP][sS]?://", i) then
			local url = string.match(texte, "^%S+", i)
			vider()
			sortie[#sortie + 1] = { k = "t", t = url, c = C.LagonClair, f = police or "texte", fx = "lien", url = url }
			i = i + #url
		else
			local j = string.find(texte, "[:hH]", i + 1) or (n + 1)
			tampon[#tampon + 1] = string.sub(texte, i, j - 1)
			i = j
		end
	end
	vider()
	return sortie
end
L.TexteSimple = texteSimple



function L.Analyser(texte, couleur, droits, sortie)
	sortie = sortie or {}
	couleur = couleur or C.Craie
	local i, n = 1, #texte
	while i <= n do
		local d = string.find(texte, "{", i, true)
		local f = d and string.find(texte, "}", d + 1, true)
		if not (d and f) then
			texteSimple(sortie, string.sub(texte, i), couleur)
			break
		end
		if d > i then texteSimple(sortie, string.sub(texte, i, d - 1), couleur) end
		local contenu = string.sub(texte, d + 1, f - 1)
		local mod, reste = string.match(contenu, "^([%*!])%s*(.*)$")
		local c2, effet = nil, nil
		if mod then
			if mod == "*" and droits and droits.couleurs then effet = "arc" end
			contenu = reste
		else
			local h, r1 = string.match(contenu, "^(#%x%x%x%x%x%x)%s+(.+)$")
			local nom, r2 = string.match(contenu, "^(%a+)%s+(.+)$")
			if h then c2, contenu = hexa(h), r1
			elseif nom and NOMMEES[string.lower(nom)] then c2, contenu = NOMMEES[string.lower(nom)], r2 end
			if not (droits and droits.couleurs) then c2 = nil end
		end
		texteSimple(sortie, contenu, c2 or couleur, effet)
		i = f + 1
	end
	return sortie
end


function L.Brut(pieces)
	local t = {}
	for _, p in ipairs(pieces) do
		if p.k == "t" or p.k == "p" then t[#t + 1] = p.t
		elseif p.k == "r" then t[#t + 1] = p.t .. " "
		elseif p.k == "c" then t[#t + 1] = "[" .. p.t .. "] "
		elseif p.k == "e" then t[#t + 1] = ":" .. p.nom .. ":"
		elseif p.k == "g" then t[#t + 1] = "[GIF]" end
	end
	return table.concat(t)
end



local DUREE_FONDU = 0.6



function L.Ajouter(pieces, o)
	o = o or {}
	local maintenant = RealTime()
	local brut = o.brut or L.Brut(pieces)

	local der = MSG[#MSG]
	if der and der.brut == brut and der.joueur == o.joueur and maintenant - der.t0 < 6 and not der.aGif then
		der.nb = der.nb + 1
		der.t0 = maintenant
		der.mise = nil
		if K.Nouveau then K.Nouveau(der, true) end
		return der
	end
	L.N = L.N + 1
	local m = {
		id = L.N, t0 = maintenant, pieces = pieces, brut = brut, nb = 1,
		duree = math.max(o.duree or 0, math.Clamp(K.Reglages.duree:GetFloat(), 4, 60)),
		joueur = o.joueur, sid = o.sid, nom = o.nom, mention = o.mention, heure = os.date("%H:%M"),
	}
	for _, p in ipairs(pieces) do
		if p.k == "g" then m.aGif = true end
	end
	MSG[#MSG + 1] = m
	while #MSG > K.Config.Historique do table.remove(MSG, 1) end
	if K.Nouveau then K.Nouveau(m, false) end
	return m
end


function L.Opacite(m, maintenant)
	local age = maintenant - m.t0
	if age >= m.duree then return 0 end
	local a = math.min(1, (m.duree - age) / DUREE_FONDU)
	if age < 0.12 then a = a * (age / 0.12) end
	return a
end



local CAR = "[%z\1-\127\194-\244][\128-\191]*"
local NBSP = "\194\160"


local CELLULES = { petit = "petitCellule", role = "roleCellule", canal = "canalCellule" }
local function cellule(f) return D.M[CELLULES[f] or "cellule"] end



function L.Mise(m, l)
	local heure = K.Reglages.heure:GetBool()
	local photos = K.Reglages.photos:GetBool()
	local mise = m.mise
	if mise and mise.l == l and mise.gen == D.Gen and mise.heure == heure and mise.photos == photos then
		return mise
	end
	local M = D.M
	local k = D.k
	local LH = M.ligne
	local lignes, ligne = {}, nil
	local x, y = 0, 0
	local espaceEnAttente = false

	local function nouvelle(h)
		if ligne then y = y + ligne.h end
		ligne = { y = y, h = h or LH, el = {} }
		lignes[#lignes + 1] = ligne
		x = 0
		espaceEnAttente = false
	end
	nouvelle()

	local function ecart()
		if espaceEnAttente and x > 0 then return D.Largeur(" ", D.Police("texte")) end
		return 0
	end

	local pieces = m.pieces
	if heure then

		pieces = { { k = "h", t = m.heure } }
		for _, p in ipairs(m.pieces) do pieces[#pieces + 1] = p end
	end
	if m.nb > 1 then
		local copie = {}
		for _, p in ipairs(pieces) do copie[#copie + 1] = p end
		copie[#copie + 1] = { k = "t", t = "  ×" .. m.nb, c = C.CraieFaible, f = "petit" }
		pieces = copie
	end

	for _, p in ipairs(pieces) do
		if p.k == "t" then
			local police = D.Police(p.f or "texte")
			local espace = D.Largeur(" ", police)
			local run = nil
			local function fermer()
				if run then
					surface.SetFont(police)
					run.w = surface.GetTextSize(run.t)
					x = run.x + run.w
					run = nil
				end
			end
			local function poser(mot, w, avecEspace)
				if not run then
					run = { k = "t", x = x, t = "", c = p.c, f = police, fx = p.fx, url = p.url, joueur = p.joueur,
						cel = cellule(p.f) }
					ligne.el[#ligne.el + 1] = run
					if avecEspace then run.t = " " end
				elseif avecEspace then
					run.t = run.t .. " "
				end
				run.t = run.t .. mot
				x = x + (avecEspace and espace or 0) + w
			end
			local texte = p.t
			local debut = string.find(texte, "^%s") ~= nil
			local premier = true
			for blanc, mot in string.gmatch(texte, "(%s*)(%S+)") do
				local avecEspace = x > 0 and (blanc ~= "" or (premier and espaceEnAttente))
				premier = false
				espaceEnAttente = false
				local vu = string.gsub(mot, NBSP, " ")
				local w = D.Largeur(vu, police)
				if x > 0 and x + (avecEspace and espace or 0) + w > l then
					fermer()
					nouvelle()
					avecEspace = false
				end
				if w > l then

					for ch in string.gmatch(vu, CAR) do
						local cw = D.Largeur(ch, police)
						if x > 0 and x + cw > l then fermer() nouvelle() end
						poser(ch, cw, false)
					end
				else
					poser(vu, w, avecEspace)
				end
			end
			if debut and premier and x > 0 then espaceEnAttente = true end
			fermer()
			if string.find(texte, "%s$") then espaceEnAttente = true end
		elseif p.k == "h" then
			local police = D.Police("petit")
			local w = D.Largeur(p.t, police)
			ligne.el[#ligne.el + 1] = { k = "t", x = x, w = w, t = p.t, c = C.CraieFaible, f = police, cel = M.petitCellule }
			x = x + w + math.Round(7 * k)
			espaceEnAttente = false
		elseif p.k == "e" then
			local w = M.emoji
			local e = ecart()
			if x > 0 and x + e + w > l then nouvelle() e = 0 end
			ligne.el[#ligne.el + 1] = { k = "e", x = x + e, w = w, nom = p.nom }
			x = x + e + w + math.max(1, math.Round(k))
			espaceEnAttente = false
		elseif p.k == "a" or p.k == "i" then

			if p.k == "i" or photos then
				local w = p.k == "a" and M.photo or M.insigne
				local e = ecart()
				if x > 0 and x + e + w > l then nouvelle() e = 0 end
				ligne.el[#ligne.el + 1] = { k = p.k, x = x + e, w = w, sid = p.sid, chemin = p.chemin }
				x = x + e + w + math.Round((p.k == "a" and 6 or 5) * k)
				espaceEnAttente = false
			end
		elseif p.k == "r" then



			local police = D.Police("role")
			local w = D.Largeur(p.t, police)
			local e = ecart()
			if x > 0 and x + e + w > l then nouvelle() e = 0 end
			ligne.el[#ligne.el + 1] = { k = "t", x = x + e, w = w, t = p.t, c = p.c, f = police, fx = p.fx, cel = M.roleCellule }
			x = x + e + w + math.Round(7 * k)
			espaceEnAttente = false
		elseif p.k == "c" then

			local police = D.Police("canal")
			local tw = D.Largeur(p.t, police)
			local pad = math.Round(6 * k)
			local w = tw + 2 * pad
			local e = ecart()
			if x > 0 and x + e + w > l then nouvelle() e = 0 end

			local lum = (0.2126 * p.c.r + 0.7152 * p.c.g + 0.0722 * p.c.b) / 255
			ligne.el[#ligne.el + 1] = { k = "c", x = x + e, w = w, t = p.t, c = p.c, f = police, pad = pad,
				ct = lum > 0.7 and C.Nuit or C.Craie }
			x = x + e + w + math.Round(6 * k)
			espaceEnAttente = false
		elseif p.k == "p" then
			local police = D.Police("tag")
			local tw = D.Largeur(p.t, police)
			local pad = math.Round(6 * k)
			local w = tw + 2 * pad
			local e = ecart()
			if x > 0 and x + e + w > l then nouvelle() e = 0 end
			ligne.el[#ligne.el + 1] = { k = "p", x = x + e, w = w, tw = tw, t = p.t, c = p.c, fx = p.fx, f = police, pad = pad }
			x = x + e + w + math.Round(5 * k)
			espaceEnAttente = false
		elseif p.k == "g" then
			local gw, gh = K.Gif.Taille(p.code)
			local h = M.gifH
			local w = (gw and gh and gh > 0) and math.Round(h * gw / gh) or math.Round(h * 1.33)
			w = math.min(w, M.gifLMax, l)
			if x > 0 or #ligne.el > 0 then nouvelle() end
			ligne.h = h + math.Round(6 * k)
			ligne.el[#ligne.el + 1] = { k = "g", x = 0, w = w, h = h, code = p.code, joueur = p.joueur }
			x = l + 1
		end
	end


	if #ligne.el == 0 and #lignes > 1 then
		lignes[#lignes] = nil
		ligne = lignes[#lignes]
	end

	for _, li in ipairs(lignes) do
		for _, el in ipairs(li.el) do
			if el.fx == "arc" and not el.lettres then
				el.lettres = {}
				local dx = 0
				for ch in string.gmatch(el.t, CAR) do
					el.lettres[#el.lettres + 1] = { ch, dx }
					dx = dx + D.Largeur(ch, el.f)
				end
			end
		end
	end
	mise = { l = l, gen = D.Gen, heure = heure, photos = photos, lignes = lignes,
		h = ligne.y + ligne.h + math.Round(3 * k) }
	m.mise = mise
	return mise
end



local SetFont, SetTextColor, SetTextPos, DrawText = surface.SetFont, surface.SetTextColor, surface.SetTextPos, surface.DrawText

L.Survol = nil


local tIrise, imageIrise = 0, -1
local function instant()
	local n = FrameNumber()
	if n ~= imageIrise then
		imageIrise = n
		tIrise = K.Reglages.effets:GetBool() and RealTime() or 0
	end
	return tIrise
end


local function cible(cibles, x, y, w, h, el, m)
	local n = cibles.n + 1
	cibles.n = n
	local c = cibles[n]
	if not c then c = {} cibles[n] = c end
	c[1], c[2], c[3], c[4], c[5], c[6] = x, y, w, h, el, m
end

local function texteIrise(el, x, y, a, ombre, t)
	SetFont(el.f)
	if ombre then

		SetTextColor(0, 0, 0, 215 * a)
		SetTextPos(x + 1, y + 1)
		DrawText(el.t)
		SetTextColor(0, 0, 0, 75 * a)
		SetTextPos(x + 1, y + 2)
		DrawText(el.t)
	end
	for i, l in ipairs(el.lettres) do
		local r, g, b = D.Irise(i, t)
		SetTextColor(r, g, b, 255 * a)
		SetTextPos(x + l[2], y)
		DrawText(l[1])
	end
end




function L.Dessiner(m, x0, y0, a, ombre, haut, bas, cibles)
	local mise = m.mise
	if not mise then return end
	local M = D.M
	local LH, cell = M.ligne, M.cellule
	local t = instant()
	local survol = L.Survol

	if m.mention then
		local c = C.Lagon
		surface.SetDrawColor(c.r, c.g, c.b, 230 * a)
		surface.DrawRect(x0 - math.Round(7 * D.k), y0 + 2, math.max(2, math.Round(2 * D.k)), mise.h - 5)
	end

	for _, ligne in ipairs(mise.lignes) do
		local ly = y0 + ligne.y
		if (not haut or ly + ligne.h >= haut) and (not bas or ly <= bas) then
			for _, el in ipairs(ligne.el) do
				local k = el.k
				local x = x0 + el.x
				if k == "t" then
					local ty = ly + math.floor((LH - (el.cel or cell)) / 2)
					if el.fx == "arc" and el.lettres then
						texteIrise(el, x, ty, a, ombre, t)
					else
						D.Texte(el.t, el.f, x, ty, el.c, a, ombre)
						if survol == el and (el.fx == "lien" or el.joueur) then
							surface.SetDrawColor(el.c.r, el.c.g, el.c.b, 200 * a)
							surface.DrawRect(x, ty + cell - math.max(2, math.Round(2 * D.k)), el.w, 1)
						end
					end
					if cibles and (el.fx == "lien" or el.joueur) then
						cible(cibles, x, ly, el.w, LH, el, m)
					end
				elseif k == "e" then
					local mat = E.Materiau(el.nom)
					local ey = ly + math.floor((LH - el.w) / 2)
					if mat then
						surface.SetMaterial(mat)
						surface.SetDrawColor(255, 255, 255, 255 * a)
						surface.DrawTexturedRect(x, ey, el.w, el.w)
					elseif E.Absent(el.nom) then
						D.Texte(":" .. el.nom .. ":", D.Police("petit"), x, ly + math.floor((LH - M.petitCellule) / 2), C.CraieFaible, a, ombre)
					end
				elseif k == "a" then
					if K.Avatars then K.Avatars.Dessiner(el.sid, x, ly + math.floor((LH - el.w) / 2), el.w, a) end
				elseif k == "i" then
					local mat = D.Materiau(el.chemin)
					if mat then
						surface.SetMaterial(mat)
						surface.SetDrawColor(255, 255, 255, 255 * a)
						surface.DrawTexturedRect(x, ly + math.floor((LH - el.w) / 2), el.w, el.w)
					end
				elseif k == "c" then

					local ph = M.tagH
					local py = ly + math.floor((LH - ph) / 2)
					local r = math.Round(5 * D.k)
					D.Boite(x, py, el.w, ph, r, C.Nuit, (ombre and 0.55 or 0.35) * a)
					D.Boite(x, py, el.w, ph, r, el.c, 0.7 * a)
					D.Texte(el.t, el.f, x + el.pad, py + math.floor((ph - M.canalCellule) / 2), el.ct or C.Craie, a, false)
				elseif k == "p" then
					local ph = M.tagH
					local py = ly + math.floor((LH - ph) / 2)
					local c = el.fx == "arc" and C.Iris[4] or el.c

					D.Boite(x, py, el.w, ph, ph / 2, C.Nuit, (ombre and 0.74 or 0.5) * a)
					D.Boite(x, py, el.w, ph, ph / 2, c, 0.16 * a)
					local tx, ty = x + el.pad, py + math.floor((ph - M.tagCellule) / 2)
					if el.fx == "arc" then
						texteIrise(el, tx, ty, a, false, t)
					else
						D.Texte(el.t, el.f, tx, ty, el.c, a, false)
					end
				elseif k == "g" then
					local gy = ly + math.Round(2 * D.k)
					if K.Gifs then K.Gifs.Dessiner(el, x, gy, a, survol == el) end
					if cibles then cible(cibles, x, gy, el.w, el.h, el, m) end
				end
			end
		end
	end
end

