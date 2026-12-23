-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_hud_moments.lua























if SERVER then return end

local K = KvnPolice
local H = K.Hud
local C = H.C
local D = K.Dessin or {}
local E = "\194\160"

local function cfg() return K.Config or {} end


local STYLE_BAS = { r = 18, contour = 3, ombre = 6, douceY = 14, douceFlou = 30, douceA = 0.4 }
local MG_BAS = { 18, 4, 18, 34 }
local MG_PETIT = { 6, 4, 6, 8 }
local CRAIE = C.craie
local CRAIE62, CRAIE55 = H.A(CRAIE, 158), H.A(CRAIE, 140)
local FOND_ASTUCE = Color(7, 17, 27, 219)

local function base(yHaut, lh, style, css) return yHaut + H.LigneDeBase(style, css, lh) end



local T2, T3 = 168, 117


local ox, oy, k = 0, 0, 1
local function X(u) return ox + u * k end
local function Y(u) return oy + u * k end
local function S(u) return u * k end


local function origine(w, y, depuisBas)
	k = D.k
	ox = math.floor(ScrW() / 2 - w * k / 2 + 0.5)
	oy = math.floor((depuisBas and (ScrH() - (1080 - y) * k) or (y * k)) + 0.5)
end

local function TH(texte, fam, css, x, y, c, align, a, lh)
	return D.TexteHaut(texte, fam, css, X(x), Y(y), c, align, a, lh) / k
end
local function L(texte, fam, css) return D.Largeur(texte, fam, css) / D.k end
local function LC(texte, css, em) return D.LargeurCapitales(texte, css, em) / D.k end
local function CAP(texte, css, x, y, c, em, a, lh)
	return D.Capitales(texte, css, X(x), D.Base(Y(y), css, "titre", lh), c, em, 0, a) / k
end
local function Tronquer(texte, fam, css, largeur) return D.Tronquer(texte, fam, css, largeur * D.k) end
local function Couper(texte, fam, css, largeur) return D.Couper(texte, fam, css, largeur * D.k) end




local function carte(w, h, th, r)
	local W, Hh = S(w), S(h)
	D.Ombre(ox, oy, W, Hh, r, 130, 12, true)
	D.Boite(ox, oy, W, Hh, r, th.fond, 236)
	D.Masque(ox, oy, W, Hh, r)
	D.Degrade(ox, oy, W, Hh * 0.6, th.fondHaut, 255, true)
end
local function finCarte(w, h, th, r)
	D.FinMasque()
	D.Filet(ox, oy, S(w), S(h), r, th.filet, 48)
end
local function lueur(cx, cy, w, h, c, a) D.Lueur(X(cx), Y(cy), S(w), S(h), c, a) end


local function bosse(age, debut, duree)
	local t = (age - debut) / duree
	if t <= 0 or t >= 1 then return 0 end
	return math.sin(t * math.pi)
end

local function themeDe(metier, branche)

	if metier == "policier" and branche == "psig" then metier = "psig" end
	local cle = metier and cfg().Themes and cfg().Themes[metier] or metier
	return D.Theme(cle or "gendarmerie")
end

local function metierActuel()
	local m = K.Moi and K.Moi.service
	return m and m.metier or "policier", m and m.branche or nil
end

local function nbGrades()
	local g = cfg().Grades
	return istable(g) and #g > 0 and #g or 10
end
local function bornerGrade(g) return math.Clamp(math.floor(tonumber(g) or 1), 1, nbGrades()) end
local function defGrade(g)
	local d = cfg().Grades and cfg().Grades[g]
	return d or { id = g, nom = "Gendarme", court = "GN", seuil = 0 }
end

local function heure()
	if KAVEN and KAVEN.Temps and KAVEN.Temps.Lisible then
		local ok, s = pcall(KAVEN.Temps.Lisible, nil, "%H h %M")
		if ok and isstring(s) then return (string.gsub(s, " ", E)) end
	end
	if K.HeureParlee then return K.HeureParlee(os.time()) end
	return os.date("%H") .. E .. "h" .. E .. os.date("%M")
end




local function iconeArme(classe)
	local P = K.Pages
	if P and P.IconeArme then return P.IconeArme(classe) end
	return "c2_pistolet", 1.333
end
local function nomArme(classe)
	local P = K.Pages
	if P and P.NomArme then return P.NomArme(classe) end
	local n = cfg().NomsArmes and cfg().NomsArmes[classe]
	return isstring(n) and n or classe
end

local function recue(classe)
	if K.ClasseArme then
		local ok, r = pcall(K.ClasseArme, classe)
		if ok and isstring(r) then return r end
	end
	local r = cfg().Remplacees and cfg().Remplacees[classe]
	return isstring(r) and r or classe
end
local function emplacement(classe)
	local e = cfg().EmplacementDe and cfg().EmplacementDe[classe]
	if e then return e end
	for _, a in ipairs(cfg().ArmesGN or {}) do
		if a.classe == classe then return a.emplacement end
	end
	return nil
end

local parNom
local function classeParNom(nom)
	if not parNom then
		parNom = {}
		for classe, n in pairs(cfg().NomsArmes or {}) do
			if isstring(n) and (emplacement(classe) or not parNom[n]) then parNom[n] = classe end
		end
	end
	return parNom[nom]
end

local ORDRE_EMPLACEMENT = { fusil = 1, pm = 2, poing = 3 }

local OUTILS_NOTABLES = { kvn_police_bouclier = 1, kvn_police_bouclier_leger = 1, kvn_defibrillateur = 2, dsr_medkit = 3 }



local function lignesKit(t)
	local armes, outils, vus = {}, {}, {}
	for _, c in ipairs(istable(t.kit) and t.kit or {}) do
		if isstring(c) then
			c = recue(c)
			if not vus[c] then
				vus[c] = true
				local e = emplacement(c)
				if e then armes[#armes + 1] = { c, ORDRE_EMPLACEMENT[e] or 4 }
				elseif OUTILS_NOTABLES[c] then outils[#outils + 1] = { c, OUTILS_NOTABLES[c] } end
			end
		end
	end
	table.sort(armes, function(a, b) return a[2] < b[2] end)
	table.sort(outils, function(a, b) return a[2] < b[2] end)
	local l = {}
	for _, a in ipairs(armes) do
		if #l >= 3 then break end
		local ic, pr = iconeArme(a[1])
		l[#l + 1] = { icone = ic, prop = pr, texte = nomArme(a[1]) }
	end
	if #l < 3 and outils[1] then
		local ic, pr = iconeArme(outils[1][1])
		l[#l + 1] = { icone = ic, prop = pr, texte = nomArme(outils[1][1]) }
	end
	if #l < 3 and t.metier == "gipn" and isstring(t.branche) then
		local b = cfg().Branches and cfg().Branches[t.branche]
		local P = K.Pages
		local g = b and P and P.LigneGrenades and P.LigneGrenades(b.grenades, bornerGrade(t.grade))
		if g then l[#l + 1] = { icone = "c2_grenade", prop = 1, texte = g } end
	end
	local kev = math.floor(tonumber(t.kevlar) or 0)
	if kev > 0 then l[#l + 1] = { icone = "ic_gilet", prop = 1, texte = "Gilet " .. kev } end
	return l
end


local function ligneObjet(x, y, o, th, a)
	local h = o.icone == "ic_gilet" and 17 or 13
	local w = h * (o.prop or 1)
	D.Image(o.icone, X(x + (28 - w) / 2), Y(y + (22 - h) / 2), S(w), S(h), th.texte, 0.78 * (a or 1))
	return TH(o.texte, "fort", 14, x + 36, y, th.texte, 0, 235 * (a or 1), 22)
end



local file = {}
local courant = nil
local version = 0


function H.ViderMoments()
	for i = #file, 1, -1 do file[i] = nil end
	courant = nil
	H.BasVisible = false
end

local function ajouter(m)
	version = version + 1
	m.version = version

	if #file >= 4 then table.remove(file, 1) end
	file[#file + 1] = m
end


function H.MomentPrise(t)
	t = istable(t) and t or {}
	local bac = t.metier == "bac"
	ajouter({ type = bac and "bac" or "prise", d = t, duree = bac and 7 or (t.premiereFois == true and 9 or 5),
		premiere = t.premiereFois == true, son = "prise" })
end


function H.MomentPromotion(t)
	ajouter({ type = "promotion", d = istable(t) and t or {}, duree = 6, son = "promotion" })
end


function H.MomentMedaille(t)
	ajouter({ type = "medaille", d = istable(t) and t or {}, duree = 6, son = "promotion" })
end



local function ligneUnite(t)
	local noms = cfg().NomsMetiers or {}
	if t.metier == "gipn" then
		local b = isstring(t.branche) and cfg().Branches and cfg().Branches[t.branche]
		return (noms.gipn or "GIGN") .. (b and b.nom and (" · " .. b.nom) or "")
	end
	if t.metier == "policier" and t.branche == "psig" then return noms.psig or "PSIG" end
	return cfg().NomInstitution or "Gendarmerie"
end

local function mesurerPrise(m)
	local t = m.d
	m.th = themeDe(t.metier, t.branche)
	m.grade = bornerGrade(t.grade)
	local p = LocalPlayer()
	local nom = isstring(t.nom) and t.nom ~= "" and t.nom or (IsValid(p) and p:Nick() or "")
	local famille = string.match(nom, "(%S+)%s*$") or nom
	local def = defGrade(m.grade)
	local commissaire = t.metier == "commissaire"
	local nomChef = (K.Config and K.Config.NomsMetiers and K.Config.NomsMetiers.commissaire) or "Commissaire"
	local gNom = commissaire and nomChef or (isstring(t.gradeNom) and t.gradeNom or def.nom)
	local gCourt = commissaire and nomChef or (isstring(t.gradeCourt) and t.gradeCourt or def.court or gNom)
	m.objets = lignesKit(t)
	local kw = 0
	for _, o in ipairs(m.objets) do kw = math.max(kw, 36 + L(o.texte, "fort", 14)) end
	m.kw = kw
	m.ligne = ligneUnite(t) .. " · " .. heure()

	local fixe = 104 + (kw > 0 and (30 + 22 + kw + 26) or 34)
	local place = 900 - fixe
	m.nomAffiche = nil
	for _, n in ipairs({ gNom .. " " .. nom, gNom .. " " .. famille, gCourt .. " " .. famille }) do
		for css = 30, 24, -1 do
			if L(n, "titre", css) <= place then m.nomAffiche, m.css = n, css break end
		end
		if m.nomAffiche then break end
	end
	if not m.nomAffiche then m.nomAffiche, m.css = Tronquer(gCourt .. " " .. famille, "titre", 24, place), 24 end
	local tw = math.max(L(m.nomAffiche, "titre", m.css), L(m.ligne, "fort", 14.5), LC("PRISE DE SERVICE", 12, 0.14))
	m.w = math.Clamp(math.ceil(fixe + tw), 660, 900)
	m.h = 128
end

local function dessinerPrise(m, age)
	local th, w, h = m.th, m.w, m.h
	carte(w, h, th, 22)

	local respire = 0.94 + 0.06 * math.sin(RealTime() * 1.4)
	lueur(54, 64, 250, 220, th.lueur, (28 + 24 * bosse(age, 0.1, 1.0)) * respire)
	finCarte(w, h, th, 22)
	if m.d.metier == "commissaire" then
		D.Embleme("commissaire", X(16), Y(28), S(72), 1)
	else
		D.Insigne(m.grade, X(30), Y(16), S(96), 1)
	end
	CAP("PRISE DE SERVICE", 12, 104, 25, th.accent, 0.14, 255, 16)
	TH(m.nomAffiche, "titre", m.css, 104, 43, th.texte, 0, 255, 38)
	TH(m.ligne, "fort", 14.5, 104, 85, th.texte, 0, T2, 20)
	local n = #m.objets
	if n > 0 then
		local kx = w - 26 - m.kw
		D.Rect(X(kx - 22), Y(26), 1, S(h - 52), th.filet, 20)
		local y0 = (h - (n * 22 + (n - 1) * 3)) / 2
		for i, o in ipairs(m.objets) do

			ligneObjet(kx, y0 + (i - 1) * 25, o, th, D.Sortie(math.Clamp((age - 0.18 - i * 0.06) / 0.3, 0, 1)))
		end
	end
end


local gestes = { liste = {} }
local function majGestes()
	local radio = H.ToucheRadio and H.NomTouche and H.NomTouche(H.ToucheRadio()) or "B"
	local menu = K.ToucheMenuNom and K.ToucheMenuNom() or "F2"
	local e = H.ToucheDe and H.ToucheDe("+use", "E") or "E"
	local cle = menu .. "\1" .. radio .. "\1" .. e .. "\1" .. D.k
	if gestes.cle == cle then return gestes end
	gestes.cle = cle
	gestes.liste = { { menu, "ton menu" }, { radio, "allume la radio" }, { e, "sur le geôlier : la cellule" } }
	local total = 0
	for i, g in ipairs(gestes.liste) do
		g.kw = D.LargeurTouche(g[1], 13, 24) / D.k
		g.w = 8 + g.kw + 10 + L(g[2], "fort", 14) + 16
		total = total + g.w + (i > 1 and 10 or 0)
	end
	gestes.w = total
	return gestes
end

local function dessinerGestes(th, y, a)
	local g = majGestes()
	origine(g.w, y, true)
	local x = 0
	for _, p in ipairs(g.liste) do
		D.Ombre(X(x), Y(0), S(p.w), S(40), 12, 90 * a, 4)
		D.Boite(X(x), Y(0), S(p.w), S(40), 12, th.fond, 228 * a)
		D.Filet(X(x), Y(0), S(p.w), S(40), 12, th.filet, 36 * a)
		D.Touche(p[1], X(x + 8), Y(8), 13, 24, a)
		TH(p[2], "fort", 14, x + 8 + p.kw + 10, 0, th.texte, 0, 235 * a, 40)
		x = x + p.w + 10
	end
end



local TEXTE_BAC = "Pour la ville, tu es un citoyen : nom, tenue, TAB, F4 et chat. Ton badge est dans ta poche, sors-le quand tu interpelles."
local function mesurerBac(m)
	local t = m.d
	m.th = D.Theme("bac")
	local b = (K.Moi and K.Moi.bac) or t.bac or {}
	local prenom, nom = b.prenom or "", b.nom or ""
	if prenom == "" and nom == "" then
		local n = string.Explode(" ", t.nom or "")
		prenom, nom = n[1] or "", n[#n] or ""
	end
	m.prenom, m.nomFamille = prenom, nom
	m.ville, m.ans = b.ville, b.age
	m.modele = b.modele or (IsValid(LocalPlayer()) and LocalPlayer():GetModel()) or nil
	local h24 = tonumber(os.date("%H")) or 20
	local soir = h24 >= 18 or h24 < 5
	m.titre = (soir and "Ce soir, tu es " or "Aujourd'hui, tu es ") .. string.Trim(prenom .. " " .. nom)
	m.w, m.h = 880, 176
	local place = m.w - 280 - 30
	m.css = 28
	while m.css > 22 and L(m.titre, "titre", m.css) > place do m.css = m.css - 1 end
	m.titreAffiche = Tronquer(m.titre, "titre", m.css, place)
	m.lignes = {}
	for i, l in ipairs(Couper(TEXTE_BAC, "moyen", 15, place)) do if i <= 3 then m.lignes[i] = l end end
	m.colonne = 16 + 6 + 34 + 6 + 21 * #m.lignes
	m.ident = { prenom = prenom, nom = nom, ville = m.ville, ans = m.ans }
	m.skin = tonumber(b.skin) or (IsValid(LocalPlayer()) and LocalPlayer():GetSkin()) or 0
end

local function dessinerBac(m, age)
	local th, w, h = m.th, m.w, m.h
	carte(w, h, th, 24)
	lueur(140, 92, 380, 260, th.lueur, 26 + 20 * bosse(age, 0.1, 1.0))
	finCarte(w, h, th, 24)

	local P = K.Pages
	if P and P.CarteIdentite then
		m.ident.portrait = P.PortraitCarte and P.PortraitCarte(m.modele, m.skin) or nil
		P.CarteIdentite(X(26), Y((h - 136) / 2), k, m.ident, -3)
	end
	local tx = 280
	local y = (h - m.colonne) / 2
	CAP("BAC · prise de service", 12, tx, y, th.accent2, 0.14, 255, 16)
	TH(m.titreAffiche, "titre", m.css, tx, y + 22, th.texte, 0, 255, 34)
	for i, l in ipairs(m.lignes) do
		TH(l, "moyen", 15, tx, y + 62 + (i - 1) * 21, th.texte, 0, T2 + 20, 21)
	end
end



local function mesurerPromotion(m)
	local t = m.d
	m.th = themeDe(metierActuel())
	m.ancien, m.nouveau = bornerGrade(t.ancien), bornerGrade(t.nouveau)
	m.n = nbGrades()
	local def = defGrade(m.nouveau)
	m.nom = isstring(t.nouveauNom) and t.nouveauNom ~= "" and t.nouveauNom or def.nom
	if isstring(t.par) and t.par ~= "" then
		m.phrase = "Promu par " .. t.par .. "."
	else
		m.phrase = H.Temps(tonumber(def.seuil) or 0) .. " de service."
	end
	local gains = {}
	for _, g in ipairs(istable(t.debloque) and t.debloque or {}) do
		if #gains >= 3 then break end
		g = tostring(g)
		local o = { texte = g }
		if string.find(g, "$", 1, true) then
			o.accent = true
		else
			local classe = classeParNom(g)
			if classe then o.icone, o.prop = iconeArme(classe) end
		end
		o.w = 14 + (o.icone and 28 or 0) + L(g, "gras", 14) + 16
		gains[#gains + 1] = o
	end
	m.gains = gains
	local gw = 0
	for _, o in ipairs(gains) do gw = math.max(gw, o.w) end
	m.gw = gw
	local droite = gw > 0 and (36 + gw + 26) or 34
	local place = 940 - 120 - droite
	m.css = 34
	while m.css > 26 and L(m.nom, "titre", m.css) > place do m.css = m.css - 1 end
	m.nomAffiche = Tronquer(m.nom, "titre", m.css, place)
	m.capsW = LC("PROMOTION", 12, 0.14)
	local tw = math.max(L(m.nomAffiche, "titre", m.css), L(m.phrase, "fort", 15), m.capsW + 16 + m.n * 13 - 4)
	m.w = math.Clamp(math.ceil(120 + tw + droite), 680, 940)
	m.h = 150
end

local function dessinerPromotion(m, age)
	local th, w, h = m.th, m.w, m.h

	local bascule = math.Clamp((age - 0.55) / 0.35, 0, 1)
	carte(w, h, th, 24)
	lueur(62, 75, 290, 260, th.lueur, 26 + 54 * bosse(age, 0.45, 1.2))
	finCarte(w, h, th, 24)
	local gh = 122
	if bascule < 1 then D.Insigne(m.ancien, X(32), Y(14), S(gh), 1 - D.Sortie(bascule)) end
	if bascule > 0 then
		local e = D.Sortie(bascule)
		local hh = gh * (1.07 - 0.07 * e)
		D.Insigne(m.nouveau, X(32 + (gh - hh) / 4), Y(14 + (gh - hh) / 2), S(hh), e)
	end
	local tx = 120
	CAP("PROMOTION", 12, tx, 31, th.accent, 0.14, 255, 16)

	local mx = tx + m.capsW + 16
	local allume = D.Sortie(math.Clamp((age - 0.75) / 0.3, 0, 1))
	for i = 1, m.n do
		local x = mx + (i - 1) * 13
		if i < m.nouveau then
			D.Rect(X(x), Y(37), S(9), S(4), th.accent, 150)
		elseif i == m.nouveau then
			D.Rect(X(x), Y(37), S(9), S(4), th.texte, 40 * (1 - allume))
			D.Rect(X(x), Y(37), S(9), S(4), th.accent, 255 * allume)
		else
			D.Rect(X(x), Y(37), S(9), S(4), th.texte, 40)
		end
	end
	TH(m.nomAffiche, "titre", m.css, tx, 51, th.texte, 0, 255, 40)
	TH(m.phrase, "fort", 15, tx, 97, th.texte, 0, T2, 21)

	local n = #m.gains
	if n > 0 then
		local gx = w - 26 - m.gw
		local hc, ec = 32, 8
		local gy = (h - (n * hc + (n - 1) * ec)) / 2
		D.Rect(X(gx - 36 + 14), Y(28), 1, S(h - 56), th.filet, 20)
		for i, o in ipairs(m.gains) do
			local y = gy + (i - 1) * (hc + ec)
			local a = D.Sortie(math.Clamp((age - 0.85 - i * 0.08) / 0.3, 0, 1))
			D.Boite(X(gx), Y(y), S(m.gw), S(hc), 11, th.verre, 14 * a)
			D.Filet(X(gx), Y(y), S(m.gw), S(hc), 11, th.filet, 34 * a)
			local x = gx + 14
			if o.icone then
				local ih = 12
				local iw = ih * (o.prop or 1)
				D.Image(o.icone, X(x + (22 - iw) / 2), Y(y + (hc - ih) / 2), S(iw), S(ih), th.texte, 0.85 * a)
				x = x + 28
			end
			TH(o.texte, "gras", 14, x, y, o.accent and th.accent or th.texte, 0, 255 * a, hc)
		end
	end
end




local METAUX = {
	bronze = { "bronze", Color(214, 150, 98) },
	argent = { "argent", Color(208, 216, 228) },
	["or"] = { "or", Color(228, 190, 100) },
}

local function mesurerMedaille(m)
	local t = m.d
	m.th = themeDe(metierActuel())
	local e = K.MedailleParId and isstring(t.id) and K.MedailleParId[t.id] or nil
	m.entree = e or ((t.famille and t.metal) and { id = t.id, famille = t.famille, metal = t.metal }) or t.id or 1
	local mt = METAUX[t.metal or (e and e.metal) or "bronze"] or METAUX.bronze
	m.metal = mt[2]
	m.caps = "Médaille · " .. mt[1]
	m.nom = isstring(t.nom) and t.nom ~= "" and t.nom or (e and e.nom) or "Médaille"
	local texte = isstring(t.texte) and t.texte or (e and e.texte) or ""
	local place = 560
	m.css = 28
	while m.css > 22 and L(m.nom, "titre", m.css) > place do m.css = m.css - 1 end
	m.nomAffiche = Tronquer(m.nom, "titre", m.css, place)
	m.lignes = {}
	for i, l in ipairs(Couper(texte, "fort", 14.5, place)) do if i <= 2 then m.lignes[i] = l end end
	m.par = isstring(t.par) and t.par ~= "" and ("Remise par " .. t.par .. ".") or nil
	local tw = math.max(LC(m.caps, 12, 0.14), L(m.nomAffiche, "titre", m.css))
	for _, l in ipairs(m.lignes) do tw = math.max(tw, L(l, "fort", 14.5)) end
	if m.par then tw = math.max(tw, L(m.par, "fort", 13.5)) end
	m.w = math.Clamp(math.ceil(124 + tw + 36), 560, 800)
	local n = #m.lignes + (m.par and 1 or 0)
	m.bloc = 16 + 4 + 34 + 4 + n * 20
	m.h = math.max(136, m.bloc + 52)
end

local function dessinerMedaille(m, age)
	local th, w, h = m.th, m.w, m.h
	carte(w, h, th, 24)

	lueur(66, h / 2, 250, 240, m.metal, 22 + 46 * bosse(age, 0.25, 1.1))
	finCarte(w, h, th, 24)
	local pose = D.Sortie(math.Clamp((age - 0.08) / 0.45, 0, 1))
	local mh = 108
	D.Medaille(m.entree, X(34), Y((h - mh) / 2 - 8 * (1 - pose)), S(mh), pose)
	local tx = 124
	local y = (h - m.bloc) / 2
	CAP(m.caps, 12, tx, y, m.metal, 0.14, 255, 16)
	TH(m.nomAffiche, "titre", m.css, tx, y + 20, th.texte, 0, 255, 34)
	y = y + 58
	for _, l in ipairs(m.lignes) do
		TH(l, "fort", 14.5, tx, y, th.texte, 0, T2, 20)
		y = y + 20
	end
	if m.par then TH(m.par, "fort", 13.5, tx, y, th.texte, 0, T3, 20) end
end



local MESURER = { prise = mesurerPrise, bac = mesurerBac, promotion = mesurerPromotion, medaille = mesurerMedaille }
local DESSINER = { prise = dessinerPrise, bac = dessinerBac, promotion = dessinerPromotion, medaille = dessinerMedaille }
local BAS = 950

H.Couche("bas", 40, function(maintenant, dt)
	if not D.Boite then return end
	if not courant then
		courant = table.remove(file, 1)
		if not courant then H.BasVisible = false return end
		courant.age = 0
	end
	local m = courant
	if not m.mesure then
		local ok, err = pcall(MESURER[m.type] or mesurerPrise, m)
		if not ok then
			courant = nil
			error(err)
		end
		m.mesure = true
		if m.son and H.Son then H.Son(m.son) end
	end

	m.age = m.age + dt
	if H.Demo and H.Demo.fige then m.age = math.min(m.age, 1.8) end
	local age, duree = m.age, m.duree
	if age > duree + 0.4 then
		courant = nil
		H.BasVisible = false
		return
	end
	local entree = D.Sortie(age / 0.38)
	local sortie = math.Clamp((duree + 0.4 - age) / 0.4, 0, 1)
	local alpha = math.min(math.Clamp(age / 0.22, 0, 1), sortie)
	local y0 = BAS - m.h - (m.premiere and 54 or 0)
	local tAvant, f0 = D.T, D.Fondu
	D.PoserTheme(m.th)
	D.Fondu = f0 * alpha
	origine(m.w, y0 + (1 - entree) * 16, true)
	local ok, err = pcall(DESSINER[m.type] or dessinerPrise, m, age)
	if ok and m.premiere then
		ok, err = pcall(dessinerGestes, m.th, y0 + m.h + 14 + (1 - entree) * 16, D.Sortie(math.Clamp((age - 0.5) / 0.4, 0, 1)))
	end
	D.Fondu = f0
	D.PoserTheme(tAvant)
	H.BasVisible = true
	H.BasHaut = y0
	if not ok then
		render.SetStencilEnable(false)
		error(err)
	end
end)





local cer = { alpha = 0, presence = 0, id = nil, gagne = false, demo = false, annonces = {}, sec = -1 }

local function cfgCeremonie() return K.CeremonieConfig or {} end

local function maintenantServeur(c)
	if isnumber(c.maintenant) and isnumber(c.recu) then return c.maintenant + (RealTime() - c.recu) end
	return H.Horloge and H.Horloge() or os.time()
end

local function phaseDe(c, t)
	if K.PhaseCeremonie then return K.PhaseCeremonie(c, t) end
	if t >= (tonumber(c.fin) or 0) then return "finie" end
	if t >= (tonumber(c.debut) or 0) then return "ouverte" end
	return "attente"
end

local function enService()
	if cer.demo then return true end
	return K.Moi ~= nil and K.Moi.service ~= nil
end

timer.Create("KvnPolice_CeremoniePresence", 1, 0, function()
	local c = K.Ceremonie
	if not c or cer.gagne or not isvector(c.pos) or not enService() then return end
	local p = LocalPlayer()
	if not IsValid(p) or not p:Alive() then return end
	if phaseDe(c, maintenantServeur(c)) ~= "ouverte" then return end
	local r = tonumber(cfgCeremonie().rayon) or 600
	if p:GetPos():DistToSqr(c.pos) <= r * r then cer.presence = cer.presence + 1 end
end)

hook.Add("KvnPolice_Ceremonie", "KvnPolice_Moments", function(c)
	local id = istable(c) and c.id or nil
	if id ~= cer.id then
		cer.id, cer.presence, cer.gagne = id, 0, false
	end
end)


hook.Add("KvnPolice_CeremoniePresence", "KvnPolice_Moments", function(t)
	cer.gagne = istable(t) and (tonumber(t.secondes) or 0) > 0 and "temps" or "notee"
	cer.sec = -1
end)

hook.Add("KvnPolice_CeremonieAnnonce", "KvnPolice_Moments", function(t)
	if H.MomentAnnonce then H.MomentAnnonce(t) end
end)


local function dureeCourte(s)
	s = math.max(0, math.ceil(s))
	if s < 60 then return s .. E .. "s" end
	local m, r = math.floor(s / 60), s % 60
	return m .. E .. "min" .. (r > 0 and (E .. string.format("%02d", r)) or "")
end


local function textesCeremonie(c, phase, t)
	local s = math.floor(t)
	local p = LocalPlayer()
	local d = IsValid(p) and isvector(c.pos) and p:GetPos():Distance(c.pos) or 0
	local surPlace = d <= (tonumber(cfgCeremonie().rayon) or 600)
	local cle = s * 8 + (surPlace and 1 or 0) + (cer.gagne == "temps" and 2 or (cer.gagne == "notee" and 4 or 0))
	if cer.sec == cle and cer.phase == phase and cer.cid == c.id then return end
	cer.sec, cer.phase, cer.cid = cle, phase, c.id
	cer.lieu = isstring(c.nom) and c.nom ~= "" and c.nom or "Au commissariat"
	local loin = H.Distance and H.Distance(d) or (math.floor(d * 0.0254) .. E .. "m")
	cer.accent = false
	if phase == "attente" then
		local reste = math.max(0, (tonumber(c.debut) or 0) - t)
		cer.grand = string.format("%d:%02d", math.floor(reste / 60), math.floor(reste % 60))
		cer.petit = "avant le début"
		cer.sous = "Rendez-vous à " .. (K.HeureParlee and K.HeureParlee(c.debut) or "l'heure dite") .. " · " .. (surPlace and "tu y es" or loin)
	else
		local reste = math.max(0, (tonumber(c.fin) or 0) - t)
		cer.grand = "En cours"
		cer.petit = "encore " .. math.max(1, math.ceil(reste / 60)) .. E .. "min"
		local besoin = tonumber(cfgCeremonie().presence) or 180
		if cer.gagne == "temps" then
			cer.sous, cer.accent = math.floor((tonumber(cfgCeremonie().gain) or 900) / 60) .. E .. "min de service gagnées", true
		elseif cer.gagne == "notee" then
			cer.sous = "Présence notée, pas de gain cette fois"
		elseif surPlace then
			cer.sous = cer.presence >= besoin and "Présence comptée" or ("Encore " .. dureeCourte(besoin - cer.presence) .. " sur place")
		else
			cer.sous = "À " .. loin .. " · 15" .. E .. "min de service à gagner"
		end
	end
end

local CW_CER, CH_CER = 540, 84

local function dessinerCeremonie(c, phase, t, y0)
	textesCeremonie(c, phase, t)
	local th = D.Theme("commissaire")
	D.PoserTheme(th)
	local w, h = CW_CER, CH_CER
	origine(w, y0, false)
	carte(w, h, th, 20)
	lueur(42, 42, 170, 150, th.lueur, 30)
	finCarte(w, h, th, 20)
	D.Icone("medaille", X(22), Y(22), S(40), th.accent, 1)
	local droite = 124
	local place = w - 78 - droite - 22
	CAP("Cérémonie", 11.5, 78, 15, th.accent, 0.14, 255, 15)
	TH(Tronquer(cer.lieu, "titre", 19, place), "titre", 19, 78, 32, th.texte, 0, 255, 24)
	local sx = 78
	if cer.accent then
		D.Icone("coche", X(sx), Y(60), S(14), th.accent, 1)
		sx = sx + 19
	end
	TH(Tronquer(cer.sous, "fort", 13, place - (sx - 78)), "fort", 13, sx, 58, cer.accent and th.accent or th.texte, 0,
		cer.accent and 255 or T2, 18)
	if phase == "attente" then
		TH(cer.grand, "titre", 30, w - 24, 12, th.accent, 2, 255, 38)
		TH(cer.petit, "fort", 12, w - 24, 52, th.texte, 2, T3, 16)
	else
		TH(cer.grand, "titre", 20, w - 24, 17, th.texte, 2, 255, 26)
		TH(cer.petit, "fort", 12.5, w - 24, 47, th.texte, 2, T3, 16)
	end
end





function H.MomentAnnonce(t)
	if not istable(t) or t.ecran ~= true then return end
	local cible = istable(t.cible) and t.cible or {}
	local p = LocalPlayer()
	if IsValid(p) and isstring(cible.sid) and cible.sid == p:SteamID64() then return end
	local l = cer.annonces
	if #l >= 4 then table.remove(l, 1) end
	l[#l + 1] = { d = t, duree = 6, age = 0 }
end

local function mesurerAnnonce(a)
	local t = a.d
	local cible = istable(t.cible) and t.cible or {}
	a.th = D.Theme("commissaire")
	a.promo = t.genre == "promotion"
	a.grade = bornerGrade(cible.grade)
	a.medaille = istable(t.medaille) and t.medaille or {}
	a.caps = a.promo and "Cérémonie · promotion" or "Cérémonie · médaille"
	a.nom = isstring(cible.nom) and cible.nom ~= "" and cible.nom or "Un gendarme"
	if a.promo then
		a.ligne = "passe " .. (isstring(cible.gradeNom) and cible.gradeNom or defGrade(a.grade).nom)
	else
		a.ligne = "reçoit «" .. E .. (isstring(a.medaille.nom) and a.medaille.nom or "une médaille") .. E .. "»"
	end
	a.par = isstring(t.par) and t.par ~= "" and ("remise par " .. t.par) or nil
	local place = 640
	a.css = 25
	while a.css > 20 and L(a.nom, "titre", a.css) > place do a.css = a.css - 1 end
	a.nomAffiche = Tronquer(a.nom, "titre", a.css, place)
	local lw = L(a.ligne, "fort", 15) + (a.par and (L(" · " .. a.par, "fort", 15)) or 0)
	if lw > place then a.par, lw = nil, L(a.ligne, "fort", 15) end
	a.ligne = Tronquer(a.ligne, "fort", 15, place)
	local tw = math.max(LC(a.caps, 11.5, 0.14), L(a.nomAffiche, "titre", a.css), lw)
	a.w = math.Clamp(math.ceil(100 + tw + 30), 460, 760)
	a.h = 112
	a.mesure = true
end

local function dessinerAnnonce(a, y0)
	local th, w, h = a.th, a.w, a.h
	local age = a.age
	D.PoserTheme(th)
	origine(w, y0, false)
	carte(w, h, th, 22)
	lueur(52, 56, 220, 200, th.lueur, 26 + 40 * bosse(age, 0.2, 1.1))
	finCarte(w, h, th, 22)
	local pose = D.Sortie(math.Clamp((age - 0.1) / 0.45, 0, 1))
	if a.promo then
		D.Insigne(a.grade, X(28), Y(12 - 6 * (1 - pose)), S(88), pose)
	else
		D.Medaille(a.medaille.id or 1, X(29), Y(14 - 6 * (1 - pose)), S(84), pose)
	end
	CAP(a.caps, 11.5, 100, 20, th.accent, 0.14, 255, 15)
	TH(a.nomAffiche, "titre", a.css, 100, 37, th.texte, 0, 255, 30)
	local wl = TH(a.ligne, "fort", 15, 100, 70, th.texte, 0, T2 + 30, 20)
	if a.par then TH(" · " .. a.par, "fort", 15, 100 + wl, 70, th.texte, 0, T3, 20) end
end




local function hautLibre()
	local y = 86
	if GetGlobalBool and GetGlobalBool("DarkRP_LockDown") then y = y + 72 end
	local V = KAVEN and KAVEN.Ville
	if V and V.Annonce and V.AnnonceFin and RealTime() < V.AnnonceFin then y = y + 72 end
	return y
end

H.Couche("ceremonie", 45, function(maintenant, dt)
	if not D.Boite then return end
	local c = K.Ceremonie
	local phase, t
	if c and enService() then
		t = maintenantServeur(c)
		phase = phaseDe(c, t)
		if phase == "finie" then phase = nil end
	end
	cer.alpha = D.Vers(cer.alpha, phase and 1 or 0, 9, dt)
	if phase then
		cer.dc, cer.dphase, cer.dt = c, phase, t
	elseif cer.dc then

		c, phase, t = cer.dc, cer.dphase, cer.dt
		if cer.alpha < 0.01 then cer.dc = nil end
	end
	local a1 = cer.annonces[1]
	if cer.alpha < 0.01 and not a1 then return end
	local tAvant, f0 = D.T, D.Fondu
	local y = hautLibre()
	local ok, err = true, nil
	if cer.alpha >= 0.01 and c and phase then
		D.Fondu = f0 * cer.alpha
		ok, err = pcall(dessinerCeremonie, c, phase, t, y - (1 - cer.alpha) * 10)

		local Zr = KAVEN and KAVEN.Zones
		if Zr and Zr.Poser then
			Zr.Poser("police_ceremonie", math.floor((ScrW() - CW_CER * D.k) / 2), math.floor(y * D.k), math.ceil(CW_CER * D.k),
				math.ceil(CH_CER * D.k), 22)
		end
		y = y + CH_CER * cer.alpha + 12
	end
	if ok and a1 then
		if not a1.mesure then
			ok, err = pcall(mesurerAnnonce, a1)
			if a1.mesure and H.Son then H.Son("info") end
		end
		if ok then
			a1.age = a1.age + dt
			if H.Demo and H.Demo.fige then a1.age = math.min(a1.age, 1.8) end
			if a1.age > a1.duree + 0.4 then
				table.remove(cer.annonces, 1)
			else
				local entree = D.Sortie(a1.age / 0.38)
				local alpha = math.min(math.Clamp(a1.age / 0.22, 0, 1), math.Clamp((a1.duree + 0.4 - a1.age) / 0.4, 0, 1))
				D.Fondu = f0 * alpha
				ok, err = pcall(dessinerAnnonce, a1, y + (1 - entree) * 10)
			end
		else
			table.remove(cer.annonces, 1)
		end
	end
	D.Fondu = f0
	D.PoserTheme(tAvant)
	if not ok then
		render.SetStencilEnable(false)
		error(err)
	end
end)





hook.Add("KvnPolice_Medaille", "KvnPolice_Moments", function(t)
	if istable(t) then H.MomentMedaille(t) end
end)





function H.DemoMoment(args)
	local quoi = args and args[1] or "prise"
	local p = LocalPlayer()
	local nom = IsValid(p) and p:Nick() or "Kevin Martin"
	if quoi == "prise" or quoi == "premiere" then
		H.MomentPrise({ metier = "policier", grade = 3, nom = nom, kit = { "arc9_go_usp", "arc9_go_ump", "arc9_go_mp5sd" },
			kevlar = 150, premiereFois = quoi == "premiere" })
	elseif quoi == "raid" then
		H.MomentPrise({ metier = "gipn", branche = "brecheur", grade = 6, nom = nom,
			kit = { "arc9_go_xm1014", "arc9_go_usp", "kvn_police_bouclier" }, kevlar = 175 })
	elseif quoi == "bac" then
		H.MomentPrise({ metier = "bac", grade = 5, nom = "Karim Benali", kevlar = 150 })
	elseif quoi == "commissaire" then
		H.MomentPrise({ metier = "commissaire", grade = 10, nom = nom,
			kit = { "arc9_go_m4a1", "arc9_go_nova", "arc9_go_deagle" }, kevlar = 150 })
	elseif quoi == "promotion" then
		H.MomentPromotion({ ancien = 2, nouveau = 3, nouveauNom = "Maréchal des logis",
			debloque = { "MP5-SD", "+3" .. E .. "000" .. E .. "$ de l'heure" } })
	elseif quoi == "medaille" then
		H.MomentMedaille({ id = "arrestation_10", nom = "10 arrestations", texte = "Dix suspects remis au geôlier.",
			famille = "arrestation", metal = "bronze" })
	elseif quoi == "ceremonie" then
		local pos = IsValid(p) and (p:GetPos() + p:GetForward() * 5500) or Vector(0, 0, 0)
		local t = os.time()
		cer.demo = true
		K.Ceremonie = { id = -1, nom = "Salle de briefing", pos = pos, debut = t + 492, fin = t + 492 + 900, par = "Roux",
			maintenant = t, recu = RealTime() }
		hook.Run("KvnPolice_Ceremonie", K.Ceremonie)
	elseif quoi == "annonce" then
		H.MomentAnnonce({ genre = "promotion", ecran = true, par = "CMD Roux",
			cible = { nom = "Julien Martin", grade = 2, gradeNom = "Brigadier" } })
	elseif quoi == "stop" then
		H.ViderMoments()
		cer.annonces = {}
		if cer.demo then
			cer.demo = false
			K.Ceremonie = nil
		end
	end
end



local STYLE_DETENU = STYLE_BAS
local dD = { version = 0 }

local function resteDetenu(p)
	local V = KAVEN and KAVEN.Ville
	if V and isnumber(V.PrisonFin) then
		local r = V.PrisonFin - CurTime()
		if r > -2 then return math.max(0, r) end
	end
	if isnumber(p.fin) then return math.max(0, p.fin - H.Horloge()) end
	if isnumber(p.total) and p.recu then return math.max(0, p.total - (RealTime() - p.recu)) end
	return 0
end


function H.DetenuActif()
	local p = (H.Demo and H.Demo.prison) or K.Prison
	if not p then return false end
	if H.Demo and H.Demo.prison then return true end
	return resteDetenu(p) > 0
end

local function nomAgent(a)
	if isstring(a) then return a end
	if isnumber(a) then
		local e = Entity(a)
		if IsValid(e) and e:IsPlayer() then return e:Nick() end
	end
	return nil
end

local function majDetenu(p)
	if dD.p == p then return dD end
	dD.p = p
	dD.version = dD.version + 1
	local total = tonumber(p.total) or 0
	local agent = nomAgent(p.agent)
	dD.ligne = "sur " .. H.Temps(total) .. (agent and (" · arrêté par " .. agent) or "")
	dD.ligne = H.Tronquer(dD.ligne, "fort", 14, 580 - 6 - 42 - 18 - 170)
	local puces = {}
	local par = cfg().InfractionParId or {}
	for _, id in ipairs(p.infractions or {}) do
		local inf = par[id]
		if inf then puces[#puces + 1] = { inf.nom, KvnPolice.TempsPeine and KvnPolice.TempsPeine(inf.secondes) or (inf.minutes .. E .. "min") } end
	end

	local largeur = 580 - 6 - 42
	local rang, lx = 1, 0
	for _, pu in ipairs(puces) do
		pu.w = H.Largeur(pu[1] .. " ", "fort", 14) + H.Largeur(pu[2], "gras", 14) + 20
		if lx > 0 and lx + 8 + pu.w > largeur then rang, lx = rang + 1, 0 end
		pu.rang = rang
		pu.x = lx > 0 and lx + 8 or 0
		lx = pu.x + pu.w
	end
	dD.puces = puces
	dD.rangs = #puces > 0 and rang or 0
	dD.h = 3 + 16 + 16.3 + 10 + 64 + (dD.rangs > 0 and (10 + dD.rangs * 26.9 + (dD.rangs - 1) * 8) or 0) + 16 + 3
	return dD
end

local function dessinerDetenu(ox, oy, u, d)
	local w = 580
	H.FondCarte(ox, oy, w * u, d.h * u, u, STYLE_DETENU)
	local x, y = ox + (3 + 22) * u, oy + (3 + 16) * u
	local rx = ox + (w - 3 - 20) * u
	H.TexteEspace("EN CELLULE", "titre", 14, x, y + base(0, 16.3, "titre", 14) * u, C.corailClair, 0.07, u)
	H.Texte("tu sors tout seul à la fin", "fort", 13.5, rx, y + base(0, 16.3, "fort", 13.5) * u, CRAIE55, 2, u)
	y = y + (16.3 + 10) * u

	H.TexteEspace(d.minuteur, "titre", 64, x, y + base(0, 64, "titre", 64) * u, CRAIE, 0.02, u)
	local mx = x + (H.LargeurEspacee(d.minuteur, "titre", 64, 0.02) + 18) * u
	local largeurBarre = (w - 3 - 20) - (mx - ox) / u
	local by = y + (64 - 33.9) / 2 * u
	H.Boite(mx, by, largeurBarre * u, 10 * u, 5 * u, C.piste)
	if d.frac > 0 then H.Boite(mx, by, math.max(10, largeurBarre * d.frac) * u, 10 * u, 5 * u, C.corail) end
	H.Texte(d.ligne, "fort", 14, mx, by + (10 + 7 + H.LigneDeBase("fort", 14)) * u, CRAIE62, 0, u)
	if d.rangs > 0 then
		y = y + (64 + 10) * u
		for _, pu in ipairs(d.puces) do
			local py = y + (pu.rang - 1) * (26.9 + 8) * u
			H.Boite(x + pu.x * u, py, pu.w * u, 26.9 * u, 10 * u, C.contour)
			local wn = H.Texte(pu[1] .. " ", "fort", 14, x + (pu.x + 10) * u, py + base(5, nil, "fort", 14) * u, CRAIE, 0, u)
			H.Texte(pu[2], "gras", 14, x + (pu.x + 10) * u + wn, py + base(5, nil, "gras", 14) * u, C.jaune, 0, u)
		end
	end
end

H.Couche("detenu", 50, function(maintenant)
	local p = (H.Demo and H.Demo.prison) or K.Prison
	if not p then H.DetenuVisible = false return end
	local d = majDetenu(p)
	local reste = resteDetenu(p)
	if H.Demo and H.Demo.prison then reste = H.Demo.prison.reste or 522 end
	if reste <= 0 and not (H.Demo and H.Demo.prison) then H.DetenuVisible = false return end
	local total = math.max(1, tonumber(p.total) or 1)
	d.minuteur = string.format("%02d:%02d", math.floor(math.ceil(reste) / 60), math.ceil(reste) % 60)
	d.frac = math.Clamp(1 - reste / total, 0, 1)

	local y = 86
	if GetGlobalBool and GetGlobalBool("DarkRP_LockDown") then y = y + 72 end
	local V = KAVEN and KAVEN.Ville
	if V and V.Annonce and V.AnnonceFin and RealTime() < V.AnnonceFin then y = y + 72 end
	local sp = H.Sprite("detenu", d.version, math.ceil(reste) * 1000 + math.floor(d.frac * 200), 580, d.h, MG_BAS, dessinerDetenu, d)
	H.Poser(sp, 670 * H.k, y * H.k, 1)
	H.DetenuVisible = true
end)



local indice = { texte = nil, fin = 0, debut = 0, version = 0 }
local contexte = { texte = nil, jusqua = 0 }


function H.Indice(texte, duree)
	texte = tostring(texte or "")
	if texte == "" then indice.texte = nil return end
	indice.texte = texte
	indice.debut = RealTime()
	indice.fin = RealTime() + (duree or 3)
end


function H.IndiceContexte(texte)
	contexte.texte = texte
	contexte.jusqua = RealTime() + 0.15
end


local analyses = {}
local function analyser(texte)
	local r = analyses[texte]
	if r then return r end
	r = {}
	local segments = string.Explode(" · ", texte, false)
	for si, seg in ipairs(segments) do
		local i = 1
		while i <= #seg do
			local a, b, t = string.find(seg, "%[(.-)%]", i)
			local brut = string.Trim(a and string.sub(seg, i, a - 1) or string.sub(seg, i))
			if brut ~= "" then r[#r + 1] = { texte = brut } end
			if not a then break end
			r[#r + 1] = { touche = t }
			i = b + 1
		end
		if si < #segments and #r > 0 then r[#r].apres = true end
	end
	local w = 0
	for j, m in ipairs(r) do
		if m.touche then m.w = H.LargeurTouche(m.touche) else m.w = H.Largeur(m.texte, "fort", 14.5) end
		w = w + m.w + (j > 1 and 9 or 0)
		if m.apres and j < #r then w = w + H.Largeur("·", "fort", 14.5) + 9 end
	end
	r.gauche = (r[1] and r[1].touche) and 8 or 14
	r.w = w + r.gauche + 14
	analyses[texte] = r
	return r
end

local function dessinerIndice(ox, oy, u, r)
	H.Boite(ox, oy, r.w * u, 44 * u, 14 * u, FOND_ASTUCE)
	local x = ox + r.gauche * u
	for j, m in ipairs(r) do
		if j > 1 then x = x + 9 * u end
		if m.touche then
			H.DessinerTouche(m.touche, x, oy + 8 * u, u)
		else
			H.Texte(m.texte, "fort", 14.5, x, oy + base(0, 44, "fort", 14.5) * u, CRAIE, 0, u)
		end
		x = x + m.w * u
		if m.apres and j < #r then
			x = x + 9 * u
			H.Texte("·", "fort", 14.5, x, oy + base(0, 44, "fort", 14.5) * u, CRAIE55, 0, u)
			x = x + H.Largeur("·", "fort", 14.5) * u
		end
	end
end

H.Couche("indice", 60, function(maintenant)
	local texte, alpha
	if indice.texte and maintenant < indice.fin + 0.3 then
		texte = indice.texte
		alpha = math.min(math.Clamp((maintenant - indice.debut) / 0.15, 0, 1), math.Clamp((indice.fin + 0.3 - maintenant) / 0.3, 0, 1))
	elseif contexte.texte and maintenant < contexte.jusqua then
		texte, alpha = contexte.texte, 1
	end
	if not texte then return end
	local r = analyser(texte)
	local sp = H.Sprite("indice", r, 0, r.w, 44, MG_PETIT, dessinerIndice, r)
	local y = H.BasVisible and ((H.BasHaut or 790) - 16 - 44) or 940
	H.Poser(sp, (960 - r.w / 2) * H.k, y * H.k, alpha)
end)

