-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_menu.lua


















if SERVER then return end

KvnPolice = KvnPolice or {}
local K = KvnPolice
local D = K.Dessin
if not D then
	ErrorNoHalt("[Kaven Gendarmerie] menu F2 : cl_dessin.lua absent\n")
	return
end

K.Menu = K.Menu or {}
local M = K.Menu
K.Avis = K.Avis or {}
local A = K.Avis
K.Pages = K.Pages or {}
local P = K.Pages

local function C() return K.Config or {} end
local function OPde(nom) return K.OP and K.OP[nom] end

local NBSP = "\194\160"
local LF, HF = 1280, 800
local CY, CH = 104, 648

local NOIR, BLANC = D.NOIR, D.BLANC
local VOILE = Color(3, 6, 12)


local VIFS = {
	gendarmerie = Color(132, 172, 244), raid = Color(222, 186, 104), bac = Color(132, 164, 200),
	commissaire = Color(226, 190, 104), psig = Color(236, 134, 130),
}
M.VIFS = VIFS




local X0, Y0, KK = 0, 0, 1
local TH = D.Theme("gendarmerie")
local VIF = VIFS.gendarmerie
local Z = D.NouvellesZones()

local function px(u) return u * KK end
local function ex(u) return X0 + u * KK end
local function ey(u) return Y0 + u * KK end


local function T(texte, fam, css, x, base, c, align, a)
	return D.Texte(texte, fam, css, ex(x), ey(base), c or TH.texte, align, a) / KK
end
local function L(texte, fam, css) return D.Largeur(texte, fam, css) / KK end
local function Cap(texte, css, x, base, c, em, align, a)
	return D.Capitales(texte, css, ex(x), ey(base), c, em, align, a) / KK
end

local function milieu(y, h, css, fam) return y + h / 2 + css * (fam == "titre" and 0.3975 or 0.369) end
local function Tronq(texte, fam, css, w) return D.Tronquer(texte, fam, css, px(math.max(0, w))) end

local function Verre(x, y, w, h, r, aF, aFi, teinte) D.Verre(ex(x), ey(y), px(w), px(h), r, aF, aFi, teinte) end
local function Panneau(x, y, w, h) D.Verre(ex(x), ey(y), px(w), px(h), 20, 12, 36) end
local function Boite(x, y, w, h, r, c, a) D.Boite(ex(x), ey(y), px(w), px(h), r, c, a) end
local function Filet(x, y, w, h, r, c, a) D.Filet(ex(x), ey(y), px(w), px(h), r, c, a) end
local function Rect(x, y, w, h, c, a) D.Rect(ex(x), ey(y), px(w), px(h), c, a) end
local function Lueur(cx, cy, w, h, c, a) D.Lueur(ex(cx), ey(cy), px(w), px(h), c, a) end
local function Icone(nom, x, y, d, c, a) D.Icone(nom, ex(x), ey(y), px(d), c, a) end
local function Img(nom, x, y, w, h, c, a) D.Image(nom, ex(x), ey(y), px(w), px(h), c, a) end
local function Insigne(g, x, y, h, a, verrou) D.Insigne(g, ex(x), ey(y), px(h), a, verrou) end
local function Medaille(m, x, y, h, a, verrou) D.Medaille(m, ex(x), ey(y), px(h), a, verrou) end
local function Jauge(x, y, w, h, frac, c, a, aP, fine) D.Jauge(ex(x), ey(y), px(w), px(h), frac, c, a, aP, fine) end
local function Zone(id, x, y, w, h, action, arg) Z:Ajouter(id, ex(x), ey(y), px(w), px(h), action, arg) end
local function Bouton(id, x, y, w, h, texte, style, actif, action, arg, css)
	return D.Bouton(Z, id, ex(x), ey(y), px(w), px(h), texte, TH, style, actif, action, arg, css)
end
local function Label(texte, x, base) return Cap(texte, 12, x, base, TH.accent, 0.12, 0, D.T2) end


local function survolLibre(id, x, y, w, h)
	local mx, my = gui.MousePos()
	local dedans = M.panel ~= nil and mx >= ex(x) and mx <= ex(x + w) and my >= ey(y) and my <= ey(y + h)
	local v = D.Vers(Z.survols[id] or 0, dedans and 1 or 0, 18, Z.dt)
	if v < 0.002 then v = 0 end
	Z.survols[id] = v
	return v
end


local defilCible, defilVu, aires, nAires = {}, {}, {}, 0
local function debutListe(id, x, y, w, h, contenu)
	local max = math.max(0, contenu - h)
	nAires = nAires + 1
	local a = aires[nAires]
	if not a then a = {} aires[nAires] = a end
	a.id, a.x, a.y, a.w, a.h, a.max = id, ex(x), ey(y), px(w), px(h), max
	local cible = math.Clamp(defilCible[id] or 0, 0, max)
	defilCible[id] = cible
	local v = D.Vers(defilVu[id] or 0, cible, 16, Z.dt)
	if math.abs(v - cible) < 0.3 then v = cible end
	defilVu[id] = v
	render.SetScissorRect(math.floor(ex(x)), math.floor(ey(y)), math.ceil(ex(x + w)), math.ceil(ey(y + h)), true)
	return v, max
end
local function finListe(x, y, w, h, v, max)
	render.SetScissorRect(0, 0, 0, 0, false)

	if max > 0 then
		local hb = math.max(28, h * h / (h + max))
		Boite(x + w + 6, y + (h - hb) * (v / max), 3, hb, 1.5, TH.texte, 40)
	end
end

local function zoneListe(id, x, y, w, h, ly, lh, action, arg)
	local y0, y1 = math.max(y, ly), math.min(y + h, ly + lh)
	if y1 - y0 > 4 then Zone(id, x, y0, w, y1 - y0, action, arg) end
end



local function moi() return (M.demo and M.demo.moi) or K.Moi or {} end
local function service() return moi().service end
local function metier() local s = service() return s and s.metier or "policier" end
local function brancheDe() local s = service() return s and s.branche or nil end




local function kitDe() local s = service() return s and (s.kit or s.branche) or nil end

local function estPSIG() return metier() == "policier" and brancheDe() == "psig" end
local function nGrades() local g = C().Grades return (g and #g > 0) and #g or 10 end
local function grade() return math.Clamp(math.floor(tonumber(moi().grade) or 1), 1, nGrades()) end
local function defGrade(g)
	local l = C().Grades or {}
	return l[g] or { id = g, nom = "Grade " .. tostring(g), court = "", seuil = 0, heure = 0 }
end
local function maintenant() return K.Maintenant and K.Maintenant() or os.time() end
local function effectif() return (M.demo and M.demo.effectif) or K.Effectif or {} end
local function serveur() return (M.demo and M.demo.serveur) or M.serveur or {} end
local function avisListe() return (M.demo and M.demo.avis) or A.Liste or {} end


local function secondes()
	local m = moi()
	local s = tonumber(m.secondes) or 0
	if m.service and tonumber(m.recu) then s = s + math.max(0, RealTime() - m.recu) end
	return s
end

local function stat(cle)
	if cle == "secondes" then return secondes() end
	local st = istable(moi().stats) and moi().stats or {}
	return tonumber(st[cle]) or 0
end

local function salaire()
	local m = moi()
	if tonumber(m.salaireHeure) then return m.salaireHeure end
	if K.SalaireHeure then return K.SalaireHeure(metier(), grade(), brancheDe()) end
	return defGrade(grade()).heure or 0
end

local function nomMetier(cle) return (C().NomsMetiers or {})[cle] or "Gendarme" end
local function nomBranche(id)
	local b = id and C().Branches and C().Branches[id]
	return b and b.nom or ""
end
local function nomArme(classe) return (K.NomArme and K.NomArme(classe)) or (C().NomsArmes or {})[classe] or classe end
local function themeDu(cle) return D.Theme((C().Themes or {})[cle] or cle) end

local MOIS = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre",
	"novembre", "décembre" }
local function dateParlee(t)
	local d = os.date("*t", tonumber(t) or 0)
	return (d.day == 1 and "1er" or tostring(d.day)) .. NBSP .. MOIS[d.month]
end

local function envoyer(nom, t)
	if M.demo then return end
	local op = OPde(nom)
	if op and K.Envoyer then K.Envoyer(op, t or {}) end
end




local deblocages, deblocagesCle = {}, nil
local function debloque(n)
	local m, b = metier(), brancheDe()
	local cle = m .. "/" .. tostring(b)
	if cle ~= deblocagesCle then
		deblocagesCle, deblocages = cle, {}
		local function ajouter(g, icone, texte, accent)
			local l = deblocages[g]
			if not l then l = {} deblocages[g] = l end
			if #l < 3 then l[#l + 1] = { icone = icone, texte = texte, accent = accent } end
		end
		local cat = K.Catalogue and K.Catalogue(m == "bac" and "bac" or "policier", m == "policier" and b or nil) or {}
		for _, e in ipairs(cat) do ajouter(e.grade, e.emplacement == "poing" and "pistolet" or "fusil", e.nom, e.unite) end
		local gR, gB = C().GradeRAID or 4, C().GradeBAC or 5
		if C().PSIG then ajouter(C().PSIG.grade or 3, "bouclier", "PSIG") end
		ajouter(gR, "bouclier", "GIGN")
		ajouter(gB, "personne", "BAC")
		if m == "gipn" and K.Catalogue then
			for _, e in ipairs(K.Catalogue("gipn", b)) do
				if (e.grade or 1) > gR then

					local deja = false
					for _, it in ipairs(deblocages[e.grade] or {}) do
						if it.texte == e.nom then it.accent, deja = true, true end
					end
					if not deja then ajouter(e.grade, e.emplacement == "poing" and "pistolet" or "fusil", e.nom, true) end
				end
			end
		end
	end
	return deblocages[n] or {}
end



local NOMS_ONGLETS = { carriere = "Carrière", unite = "Unité", avis = "Avis de recherche", reglages = "Réglages",
	ceremonie = "Cérémonie", exclusion = "Exclusion" }

local function ceremonie() return (M.demo and M.demo.ceremonie) or K.Ceremonie end
local function presents() return (M.demo and M.demo.presents) or K.CeremoniePresents or {} end

local function absents() return (M.demo and M.demo.absents) or K.CeremonieAbsents or {} end
local function phaseCeremonie(c)
	if not c then return nil end
	if K.PhaseCeremonie then return K.PhaseCeremonie(c, maintenant()) end
	local t = maintenant()
	return t >= (c.fin or 0) and "finie" or (t >= (c.debut or 0) and "ouverte" or "attente")
end
local function ceremonieVisible()
	if metier() ~= "commissaire" then return false end
	local c = ceremonie()
	return c ~= nil and phaseCeremonie(c) ~= "finie"
end

local liste = {}
local function onglets()
	for i = #liste, 1, -1 do liste[i] = nil end
	liste[1], liste[2], liste[3] = "carriere", "unite", "avis"

	if metier() ~= "commissaire" and K.Exclusion and K.Exclusion.DessinerOnglet then liste[#liste + 1] = "exclusion" end
	liste[#liste + 1] = "reglages"
	if ceremonieVisible() then liste[#liste + 1] = "ceremonie" end
	return liste
end

local function avisEnCours()
	local n, t = 0, maintenant()
	for _, a in ipairs(avisListe()) do
		if istable(a) and (not tonumber(a.fin) or a.fin > t) then n = n + 1 end
	end
	return n
end



local largeursOng = {}
local function croix(cx, cy, d, c, a)
	draw.NoTexture()
	D.Couleur(c, a)
	surface.DrawTexturedRectRotated(ex(cx), ey(cy), px(d), math.max(1, px(2)), 45)
	surface.DrawTexturedRectRotated(ex(cx), ey(cy), px(d), math.max(1, px(2)), -45)
end

local function entete(t)
	local m = metier()
	D.Embleme(TH.cle, ex(30), ey(18), px(52))
	local titres = { policier = "Gendarmerie", gipn = "GIGN", bac = "BAC",
		commissaire = (K.Config and K.Config.NomsMetiers and K.Config.NomsMetiers.commissaire) or "Commissaire" }
	local n = #effectif()
	local sous
	if m == "commissaire" then
		sous = n .. (n > 1 and " agents" or " agent") .. " en service"
	else
		sous = defGrade(grade()).nom .. " · " .. n .. " en service"
		if m == "gipn" and brancheDe() then sous = nomBranche(brancheDe()) .. " · " .. sous end
		if m == "bac" then sous = "En civil · " .. sous end
	end
	local wT = Cap(titres[m] or "Gendarmerie", 20, 96, 46, TH.texte, 0.07, 0, 255)
	local wS = T(sous, "fort", 14, 96, 69, TH.texte, 0, D.T2)
	local gauche = 96 + math.max(wT, wS) + 28


	local nomTouche = K.ToucheMenuNom and K.ToucheMenuNom() or "F2"
	local xC = LF - 24 - 40
	local wPour = L("pour fermer", "fort", 13)
	local wK = D.LargeurTouche(nomTouche, 12, 24) / KK
	local xK = xC - 18 - wPour - 8 - wK
	D.Touche(nomTouche, ex(xK), ey(32), 12, 24, 255)
	T("pour fermer", "fort", 13, xK + wK + 8, 48.5, TH.texte, 0, D.T3)
	local s = Z:Survol("fermer")
	Boite(xC, 24, 40, 40, 20, TH.verre, 12 + 18 * s)
	Filet(xC, 24, 40, 40, 20, TH.filet, 34 + 34 * s)
	croix(xC + 20, 44, 13, TH.texte, D.T2 + (235 - D.T2) * s)
	Zone("fermer", xC, 24, 40, 40, M.Fermer)
	local droite = xK - 28


	local l = onglets()
	local nAvis = avisEnCours()
	local css = 15.5
	local function mesurer(c)
		local total = 8
		for i, cle in ipairs(l) do
			local w = L(NOMS_ONGLETS[cle], "gras", c) + 36
			if cle == "avis" and nAvis > 0 then w = w + 8 + math.max(20, L(tostring(nAvis), "titre", 11.5) + 12) end
			if cle == "ceremonie" then w = w + 14 end
			largeursOng[i] = w
			total = total + w + (i > 1 and 2 or 0)
		end
		return total
	end
	local total = mesurer(css)
	while total > droite - gauche and css > 12.5 do css = css - 0.5 total = mesurer(css) end
	local x = math.floor((LF - total) / 2)
	x = math.max(gauche, math.min(x, droite - total))
	Boite(x, 24, total, 40, 20, TH.verre, 7)
	Filet(x, 24, total, 40, 20, TH.filet, 20)
	local cx = x + 4
	for i, cle in ipairs(l) do
		local w = largeursOng[i]
		local actif = M.onglet == cle
		local so = Z:Survol("ong_" .. cle)
		if actif then
			D.Ombre(ex(cx), ey(28), px(w), px(32), 16, 70, 2)
			Boite(cx, 28, w, 32, 16, TH.verre, 30)
			Filet(cx, 28, w, 32, 16, TH.filet, 66)
		elseif so > 0.01 then
			Boite(cx, 28, w, 32, 16, TH.verre, 13 * so)
		end
		local a = actif and 255 or (D.T2 + (235 - D.T2) * so)
		local wt = T(NOMS_ONGLETS[cle], "gras", css, cx + 18, milieu(28, 32, css, "gras"), TH.texte, 0, a)
		if cle == "avis" and nAvis > 0 then
			local txt = tostring(nAvis)
			local bw = math.max(20, L(txt, "titre", 11.5) + 12)
			local bx = cx + 18 + wt + 8
			Boite(bx, 34, bw, 20, 10, VIF, actif and 70 or 46)
			T(txt, "titre", 11.5, bx + bw / 2, milieu(34, 20, 11.5, "titre"), TH.texte, 1, 255)
		elseif cle == "ceremonie" then
			local bat = 0.55 + 0.45 * math.sin(RealTime() * 3)
			local dx = cx + 18 + wt + 9
			Lueur(dx + 3, 44, 18, 18, VIF, 120 * bat)
			Img("disque", dx, 41, 6, 6, VIF, 1)
		end
		Zone("ong_" .. cle, cx, 28, w, 32, M.Onglet, cle)
		cx = cx + w + 2
	end
	Rect(28, 88, LF - 56, 1, TH.filet, 14)
end



local TUILES = {
	{ "arrestations", "arrestation", "arrestations" }, { "appels", "appel au 17", "appels au 17" },
	{ "braquages", "braquage déjoué", "braquages déjoués" }, { "amendes", "amende", "amendes" },
}

local function heros(maint, ouv)
	local x, y, w = 28, CY, 376
	local m = moi()
	local g, sec = grade(), secondes()
	local def, suiv = defGrade(g), (C().Grades or {})[g + 1]
	local cx, x0, pw = x + w / 2, x + 24, w - 48
	Label("Ton grade", x0, y + 38)

	local ih, iy = 224, y + 52
	local respire = 0.93 + 0.07 * math.sin(maint * 1.1)
	Lueur(cx, iy + ih * 0.47, 360, 330, TH.lueur, 66 * respire)
	Lueur(cx, iy + ih * 0.985, 122, 24, NOIR, 160)
	Insigne(g, cx - ih / 4, iy, ih)

	local nom = def.nom or ""
	local css = D.Ajuster(nom, "titre", 30, px(pw), 23)
	local yG
	if L(nom, "titre", css) <= pw + 0.5 then
		T(nom, "titre", css, cx, y + 316, TH.texte, 1)
		yG = y + 344
	else
		local lignes = D.Couper(nom, "titre", 24, px(pw))
		for i = 1, math.min(2, #lignes) do T(lignes[i], "titre", 24, cx, y + 306 + (i - 1) * 28, TH.texte, 1) end
		yG = y + 360
	end

	local sousGrade = "Grade " .. g .. " sur " .. nGrades()
	local CI = C().Instructeur
	if m.instructeur and CI then sousGrade = sousGrade .. " · " .. CI.nom end
	T(Tronq(sousGrade, "moyen", 14, pw), "moyen", 14, cx, yG, TH.texte, 1, D.T3)
	if isstring(m.nomCode) and m.nomCode ~= "" and metier() == "gipn" then
		T(Tronq("Nom de code : " .. m.nomCode, "fort", 13.5, pw), "fort", 13.5, cx, yG + 21, TH.accent, 1)
	end


	local yP = y + 398
	local frac = 1
	if suiv and suiv.nomination and not tonumber(m.prochain) then

		local texte = suiv.nom .. " : sur nomination"
		local c2 = 17
		while c2 > 13 and L(texte, "gras", c2) > pw do c2 = c2 - 0.5 end
		T(Tronq(texte, "gras", c2, pw), "gras", c2, x0, yP, TH.texte)
	elseif suiv then

		local base = tonumber(m.depart) or tonumber(def.seuil) or 0
		local cible = tonumber(m.prochain) or tonumber(suiv.seuil) or base
		frac = math.Clamp((sec - base) / math.max(1, cible - base), 0, 1)
		local duree = K.Temps(math.max(0, cible - sec))
		local pct = math.floor(frac * 100) .. NBSP .. "%"
		local dispo = pw - L(pct, "titre", 14) - 14
		local c2 = 17
		if suiv.ceremonie and sec >= cible then

			local texte = suiv.nom .. " : en cérémonie"
			while c2 > 13 and L(texte, "gras", c2) > dispo do c2 = c2 - 0.5 end
			T(Tronq(texte, "gras", c2, dispo), "gras", c2, x0, yP, VIF)
		else
			local avant = suiv.nom .. (suiv.ceremonie and " en cérémonie, dans " or " dans ")
			if suiv.ceremonie and L(avant .. duree, "gras", 13) > dispo then avant = (suiv.court or suiv.nom) .. " en cérémonie, dans " end
			while c2 > 13 and L(avant .. duree, "gras", c2) > dispo do c2 = c2 - 0.5 end
			local w1 = T(Tronq(avant, "gras", c2, dispo - L(duree, "gras", c2)), "gras", c2, x0, yP, TH.texte)
			T(duree, "gras", c2, x0 + w1, yP, VIF)
		end
		T(pct, "titre", 14, x0 + pw, yP, TH.texte, 2, D.T2)
	else
		T("Tu es au sommet de la gendarmerie", "gras", 17, x0, yP, TH.texte)
	end
	local by = yP + 14
	Jauge(x0, by, pw, 10, 0, nil, nil, 24)
	local wf = pw * frac * D.Sortie(ouv / 0.7)
	if wf > 0.5 then
		Lueur(x0 + wf / 2, by + 5, wf + 70, 44, TH.lueur, 64)
		Jauge(x0, by, math.max(10, wf), 10, 1, TH.accent, 255, 0)

		local tr = ((maint % 5) - 1.4) / 1.3
		if tr > 0 and tr < 1 then
			render.SetScissorRect(math.floor(ex(x0)), math.floor(ey(by)), math.ceil(ex(x0 + math.max(10, wf))), math.ceil(ey(by + 10)), true)
			Img("lueur", x0 - 46 + (wf + 92) * tr, by - 8, 46, 26, BLANC, 0.32 * math.sin(tr * math.pi))
			render.SetScissorRect(0, 0, 0, 0, false)
		end
	end
	T(K.Temps(sec) .. " de service", "moyen", 13.5, x0, by + 32, TH.texte, 0, D.T3)
	T(K.Argent(salaire()) .. " de l'heure", "moyen", 13.5, x0 + pw, by + 32, TH.texte, 2, D.T3)


	local tw, th = (pw - 10) / 2, 64
	for i, tu in ipairs(TUILES) do
		local col, lig = (i - 1) % 2, math.floor((i - 1) / 2)
		local tx, ty = x0 + col * (tw + 10), y + 484 + lig * (th + 10)
		Verre(tx, ty, tw, th, 14, 9, 24)
		local n = math.floor(stat(tu[1]))
		local txt = D.Nombre(n)
		T(txt, "titre", D.Ajuster(txt, "titre", 24, px(tw - 32), 16), tx + 16, ty + 33, TH.texte)
		T(n == 1 and tu[2] or tu[3], "fort", 12.5, tx + 16, ty + 52, TH.texte, 0, D.T2)
	end
end

local function echelle(maint, ouv)
	local x, y, w = 420, CY, 520
	local g, sec = grade(), secondes()
	local n = nGrades()
	Label("Ton échelle", x + 24, y + 38)
	local g1, g2 = defGrade(1), defGrade(2)
	local pas = (tonumber(g2.heure) or 0) - (tonumber(g1.heure) or 0)
	if pas > 0 then T("+" .. K.Argent(pas) .. " de l'heure à chaque grade", "moyen", 13, x + w - 24, y + 38, TH.texte, 2, D.T3) end
	local top0, rh = y + 56, 50
	local pasY = (CH - 56 - 16 - rh) / math.max(1, n - 1)
	local function haut(i) return top0 + (n - i) * pasY end
	local sx = x + 34
	local yBas, yHaut = haut(1) + rh / 2, haut(n) + rh / 2

	Rect(sx - 1, yHaut, 2, yBas - yHaut, TH.texte, 14)
	local yG = haut(g) + rh / 2
	local lit = (yBas - yG) * D.Sortie(ouv / 0.8)
	if lit > 0.5 then
		Lueur(sx, yBas - lit / 2, 24, lit + 34, TH.lueur, 58)
		Rect(sx - 1, yBas - lit, 2, lit, TH.accent, 220)
	end
	local rx, rw = x + 58, w - 58 - 18
	local xD = rx + rw - 16
	for i = n, 1, -1 do
		local gd = defGrade(i)
		local ry = haut(i)
		local cy = ry + rh / 2
		local etat = i < g and "fait" or (i == g and "ici" or "verrou")
		local s = survolLibre("marche" .. i, rx, ry, rw, rh)

		if etat == "ici" then
			local bat = 0.5 + 0.5 * math.sin(maint * 2.4)
			Lueur(sx, cy, 34, 34, TH.lueur, 80 + 70 * bat)
			Img("anneau", sx - 9, cy - 9, 18, 18, TH.accent, 0.3 + 0.35 * bat)
			Img("disque", sx - 5, cy - 5, 10, 10, TH.accent, 1)
		elseif etat == "fait" and yBas - cy <= lit + 1 then
			Img("disque", sx - 4, cy - 4, 8, 8, TH.accent, 1)
		else
			Img("anneau", sx - 4.5, cy - 4.5, 9, 9, TH.texte, 0.38)
		end

		if etat == "ici" then
			Boite(rx, ry, rw, rh, 14, TH.verre, 15)
			D.Masque(ex(rx), ey(ry), px(rw), px(rh), 14)
			Lueur(rx + 36, cy, 320, 150, TH.lueur, 64)
			D.FinMasque()
			Filet(rx, ry, rw, rh, 14, TH.filet, 60)
		elseif s > 0.01 then
			Boite(rx, ry, rw, rh, 14, TH.verre, 11 * s)
		end
		local hi = rh - 8
		Insigne(i, rx + 12, ry + 4, hi, etat == "verrou" and 0.45 or 1)
		local tx = rx + 12 + hi / 2 + 12
		local limite = xD - 128
		local deb = debloque(i)
		local cssN = etat == "ici" and 16.5 or 15.5
		local baseN = #deb > 0 and (ry + 21) or milieu(ry, rh, cssN, "gras")
		local an = etat == "ici" and D.T1 or (etat == "fait" and D.T2 or D.T3)
		local tag = etat == "ici" and "tu es ici" or nil
		local wTag = tag and (L(tag, "fort", 12) + 10) or 0
		local wn = T(Tronq(gd.nom, "gras", cssN, limite - tx - wTag), "gras", cssN, tx, baseN, TH.texte, 0, an)
		if tag then T(tag, "fort", 12, tx + wn + 10, baseN, VIF) end
		local cxp = tx
		for _, it in ipairs(deb) do
			local cw = 7 + 11 + 5 + L(it.texte, "fort", 11.5) + 9
			if cxp + cw > limite then break end
			Boite(cxp, ry + 27, cw, 17, 8.5, it.accent and VIF or TH.verre,
				it.accent and (etat == "verrou" and 20 or 34) or (etat == "verrou" and 9 or 15))
			Icone(it.icone, cxp + 7, ry + 30, 11, TH.texte, etat == "verrou" and 0.42 or 0.78)
			T(it.texte, "fort", 11.5, cxp + 7 + 11 + 5, ry + 39.5, TH.texte, 0, etat == "verrou" and D.T3 or D.T2)
			cxp = cxp + cw + 5
		end

		if etat == "ici" then

			local suiv = i < n and defGrade(i + 1) or nil
			local mm = moi()
			if suiv and (not suiv.nomination or tonumber(mm.prochain)) then

				local base = tonumber(mm.depart) or (gd.seuil or 0)
				local cible = tonumber(mm.prochain) or (suiv.seuil or 0)
				local fr = math.Clamp((sec - base) / math.max(1, cible - base), 0, 1)
				T(math.floor(fr * 100) .. NBSP .. "%", "titre", 13, xD, ry + 21, TH.texte, 2, D.T2)
				Jauge(xD - 104, ry + 29, 104, 6, fr * D.Sortie(ouv / 0.7), TH.accent, 255, 22, true)
			elseif not suiv then
				T("sommet", "titre", 14, xD, milieu(ry, rh, 14, "titre"), VIF, 2)
			end
		elseif etat == "fait" then
			Icone("coche", xD - 14, cy - 7, 14, TH.accent, 0.85)
			T(i == 1 and "départ" or (gd.nomination and "acquis" or K.Temps(gd.seuil)), "titre", 13, xD - 22, milieu(ry, rh, 13, "titre"), TH.texte, 2, D.T3)
		elseif gd.palier and gd.ceremonie then

			T("+" .. K.Temps(gd.palier), "titre", 13, xD, ry + 21, TH.texte, 2, D.T3)
			T("en cérémonie", "fort", 12, xD, ry + 38, TH.texte, 2, D.T3)
		elseif gd.palier then

			T("+" .. K.Temps(gd.palier), "titre", 13, xD, milieu(ry, rh, 13, "titre"), TH.texte, 2, D.T3)
		elseif gd.nomination then

			T("nomination", "titre", 13, xD, milieu(ry, rh, 13, "titre"), TH.texte, 2, D.T3)
		else
			local enc = s > 0.4
			T(K.Temps(gd.seuil), "titre", 13, xD, enc and (ry + 21) or milieu(ry, rh, 13, "titre"), TH.texte, 2, D.T3)
			if enc then T("encore " .. K.Temps(math.max(0, (gd.seuil or 0) - sec)), "fort", 12, xD, ry + 38, VIF, 2, 255 * s) end
		end
	end
end

local NOMS_STATS = {
	arrestations = { "arrestation", "arrestations" }, braquages = { "braquage déjoué", "braquages déjoués" },
	appels = { "appel au 17", "appels au 17" }, amendes = { "amende", "amendes" }, ceremonies = { "cérémonie", "cérémonies" },
}


local function resteMedaille(m)
	local v = stat(m.stat)
	local r = math.max(0, (m.seuil or 0) - v)
	if m.stat == "secondes" then return "Encore " .. K.Temps(r) .. " de service" end
	local noms = NOMS_STATS[m.stat]
	r = math.ceil(r)
	if not noms then return "Encore " .. r end
	return "Encore " .. r .. " " .. (r > 1 and noms[2] or noms[1])
end


local function prochaineMedaille(l, mes)
	local meilleur, fMax = nil, -1
	for i, m in ipairs(l) do
		if not mes[m.id] and m.stat and tonumber(m.seuil) then
			local f = stat(m.stat) / math.max(1, m.seuil)
			if f > fMax and f < 1 then meilleur, fMax = i, f end
		end
	end
	return meilleur or 1
end

local function choisirMedaille(i) M.medChoisie = (M.medChoisie ~= i) and i or nil end

local function detailMedaille(m, mes, x, y, w, h, titre)
	Verre(x, y, w, h, 16, 10, 28)
	local gagnee = mes[m.id]
	local mh = 60
	Medaille(m, x + 14, y + 14, mh, gagnee and 1 or 0.6, not gagnee)
	local tx = x + 14 + mh * 40 / 68 + 14
	local tw = x + w - 14 - tx
	Cap(titre, 10.5, tx, y + 27, TH.accent, 0.12, 0, D.T3)
	local lignes = D.Couper(m.nom or "", "gras", 15, px(tw))
	local yy = y + 47
	for i = 1, math.min(2, #lignes) do
		T(i == 2 and #lignes > 2 and Tronq(lignes[2] .. "…", "gras", 15, tw) or lignes[i], "gras", 15, tx, yy, TH.texte)
		yy = yy + 19
	end
	local statut, cs
	if gagnee then
		statut, cs = "Gagnée le " .. dateParlee(gagnee), VIF
	elseif m.main then
		statut, cs = "Remise en cérémonie", TH.texte
	elseif m.stat then
		statut, cs = resteMedaille(m), VIF
	end
	if statut then T(Tronq(statut, "fort", 12.5, tw), "fort", 12.5, tx, yy + 1, cs, 0, cs == VIF and 255 or D.T2) end
	local lt = D.Couper(m.texte or "", "moyen", 13, px(w - 28))
	for i = 1, math.min(2, #lt) do
		local l = lt[i]
		if i == 2 and #lt > 2 then l = Tronq(l .. " …", "moyen", 13, w - 28) end
		T(l, "moyen", 13, x + 14, y + 104 + (i - 1) * 18, TH.texte, 0, D.T2)
	end
	if not gagnee and m.stat and tonumber(m.seuil) then
		Jauge(x + 14, y + h - 22, w - 28, 6, stat(m.stat) / math.max(1, m.seuil), TH.accent, 255, 22, true)
	end
end

local function medailles(maint, ouv)
	local x, y, w = 956, CY, 296
	local l = K.Medailles or {}
	local mes = istable(moi().medailles) and moi().medailles or {}
	local gagnees = 0
	for _, m in ipairs(l) do if mes[m.id] then gagnees = gagnees + 1 end end
	Label("Tes médailles", x + 24, y + 38)
	T(gagnees .. " sur " .. #l, "titre", 13, x + w - 24, y + 38, TH.texte, 2, D.T2)
	local cols, mh = 4, 72
	local mw = mh * 40 / 68
	local cw = (w - 40) / cols
	local pas = 92
	local vise
	for i, m in ipairs(l) do
		local c, r = (i - 1) % cols, math.floor((i - 1) / cols)
		local dansLigne = math.min(cols, #l - r * cols)
		local zx, zy = x + 20 + (cols - dansLigne) * cw / 2 + c * cw, y + 58 + r * pas
		if zy + mh > y + 444 then break end
		local mx = zx + (cw - mw) / 2
		local id = "med" .. i
		local s = Z:Survol(id)
		if s > 0.5 then vise = i end
		local dy = -3 * s
		if mes[m.id] then
			Lueur(mx + mw / 2, zy + mh * 0.64 + dy, 74, 74, TH.lueur, 36 + 34 * s)
			Medaille(m, mx, zy + dy, mh, 1)
		else
			Medaille(m, mx, zy + dy, mh, 0.2 + 0.3 * s)
			if m.stat and tonumber(m.seuil) then
				local fr = math.Clamp(stat(m.stat) / math.max(1, m.seuil), 0, 1)
				if fr > 0 then Jauge(mx + 5, zy + mh + 7, mw - 10, 3, fr, TH.accent, 220, 18, true) end
			end
		end
		if M.medChoisie == i then Img("disque", mx + mw / 2 - 2.5, zy + mh + 7, 5, 5, VIF, 1) end
		Zone(id, zx, zy - 4, cw, mh + 16, choisirMedaille, i)
	end
	local i = vise or M.medChoisie
	local titre = i and "Médaille" or "Ta prochaine"
	i = i or prochaineMedaille(l, mes)
	if l[i] then detailMedaille(l[i], mes, x + 16, y + 452, w - 32, CH - 452 - 16, titre) end
end

local function carriere(maint, ouv)
	Panneau(28, CY, 376, CH)
	Panneau(420, CY, 520, CH)
	Panneau(956, CY, 296, CH)
	heros(maint, ouv)
	echelle(maint, ouv)
	medailles(maint, ouv)
end



local EMPLACEMENTS = { { "poing", "Arme de poing", "pistolet" }, { "pm", "PM ou fusil à pompe", "fusil" },
	{ "fusil", "Fusil", "fusil" } }
local ICONES_OUTILS = { kvn_menottes = "menottes", kvn_police_bouclier = "bouclier",
	kvn_police_bouclier_leger = "bouclier", dsr_medkit = "plus", kvn_defibrillateur = "plus", kvn_police_radar = "repere", weaponchecker = "cible",
	badge_police_nationale = "insigne", dsr_megaphone = "radio", kvn_jumelles = "repere", kvn_police_herse = "repere" }
local ICONES_BRANCHES = { assaut = "fusil", tireur = "cible", brecheur = "bouclier", medecin = "plus" }

local function selection()
	local m = moi()
	if istable(m.selection) then return m.selection end
	if K.SelectionPour then return K.SelectionPour(metier(), grade(), brancheDe(), nil) end
	return {}
end


local outils, outilsCle = {}, nil
local function listeOutils()
	local kit = istable(moi().kit) and moi().kit or {}
	local cle = ""
	for _, c in ipairs(kit) do cle = cle .. tostring(c) .. "," end
	if cle == outilsCle then return outils end
	outilsCle, outils = cle, {}
	local noms, vus = C().NomsArmes or {}, {}
	local armes, grenades = C().EmplacementDe or {}, C().Grenades or {}
	for _, classe in ipairs(kit) do
		local nom = noms[classe]
		if isstring(classe) and nom and not armes[classe] and not grenades[classe] and not vus[nom] then
			vus[nom] = true
			outils[#outils + 1] = { nom = nom }
		end
	end
	return outils
end

local function puces(items, x, y, wMax, alpha)
	local cx, cy = x, y
	for _, it in ipairs(items) do
		local wt = L(it.nom, "fort", 12.5)
		local cw = 12 + (it.icone and 16 or 0) + wt + 12
		if cx + cw > x + wMax and cx > x then cx, cy = x, cy + 34 end
		Boite(cx, cy, cw, 28, 14, TH.verre, 13)
		Filet(cx, cy, cw, 28, 14, TH.filet, 18)
		if it.icone then Icone(it.icone, cx + 11, cy + 7, 14, TH.texte, 0.7 * (alpha or 1)) end
		T(Tronq(it.nom, "fort", 12.5, wMax - 24), "fort", 12.5, cx + 12 + (it.icone and 16 or 0), milieu(cy, 28, 12.5, "fort"),
			TH.texte, 0, D.T2 * (alpha or 1))
		cx = cx + cw + 6
	end
	return cy + 28
end


local function ligneEquipement(x, y, w, icone, quoi, nom, eteinte)
	Verre(x, y, w, 58, 14, 10, 24)
	Boite(x + 12, y + 11, 36, 36, 18, TH.verre, 15)
	Icone(icone, x + 20, y + 19, 20, TH.texte, eteinte and 0.32 or 0.88)
	T(quoi, "fort", 12, x + 62, y + 24, TH.texte, 0, D.T3)
	T(Tronq(nom, "gras", 16.5, w - 74), "gras", 16.5, x + 62, y + 44, TH.texte, 0, eteinte and D.T3 or D.T1)
end


local function prochaineArme()
	if not K.Catalogue then return nil end
	local m, g = metier(), grade()
	if m == "commissaire" then return nil end
	local cat = m == "gipn" and K.Catalogue("gipn", brancheDe())
		or K.Catalogue(m == "bac" and "bac" or "policier", m == "policier" and brancheDe() or nil)
	local mieux
	for _, e in ipairs(cat) do
		if (e.grade or 1) > g and (not mieux or e.grade < mieux.grade) then mieux = e end
	end
	return mieux
end

local function blocProchaine(x, y, w)
	local e = prochaineArme()
	if not e then return y end
	local h = 86
	Verre(x, y, w, h, 16, 10, 28)
	D.Masque(ex(x), ey(y), px(w), px(h), 16)
	Lueur(x + 38, y + h / 2, 210, 130, TH.lueur, 50)
	D.FinMasque()
	Boite(x + 16, y + 21, 44, 44, 22, TH.verre, 16)
	Icone(e.emplacement == "poing" and "pistolet" or "fusil", x + 27, y + 32, 22, VIF, 1)
	local gd = defGrade(e.grade)
	Cap("Prochaine arme", 10.5, x + 76, y + 29, TH.accent, 0.12, 0, D.T3)
	T(Tronq(e.nom, "gras", 18, w - 92), "gras", 18, x + 76, y + 53, TH.texte)
	local reste = math.max(0, (gd.seuil or 0) - secondes())

	local quand = gd.ceremonie and ", remis en cérémonie" or gd.palier and ", au temps passé dans tes grades" or (gd.nomination and ", sur nomination" or (", dans " .. K.Temps(reste)))
	T(Tronq(gd.nom .. quand, "moyen", 13.5, w - 92), "moyen", 13.5, x + 76, y + 72, TH.texte, 0, D.T2)
	return y + h + 14
end


local function blocPrimes(x, y, w)
	local l = {
		{ "menottes", K.Argent(C().PrimeParMinute or 150) .. " par minute de peine", "pour qui écroue au geôlier" },
		{ "radio", K.Argent(C().PrimeAppel or 1000) .. " par appel au 17", "quand tu arrives sur place" },
		{ "alerte", K.Argent(C().PrimeBraquage or 5000) .. " par braquage déjoué", "partagés entre les agents présents" },
	}
	if metier() == "bac" then table.remove(l, 2) end
	local h = 46 + #l * 32
	Verre(x, y, w, h, 16, 10, 28)
	Cap("Tes primes", 10.5, x + 18, y + 29, TH.accent, 0.12, 0, D.T3)
	local yy = y + 44
	for _, li in ipairs(l) do
		Icone(li[1], x + 18, yy + 3, 17, VIF, 0.9)
		local wv = T(li[2], "gras", 14.5, x + 46, yy + 16, TH.texte)
		T(Tronq(li[3], "moyen", 13, w - 46 - wv - 26), "moyen", 13, x + 46 + wv + 10, yy + 16, TH.texte, 0, D.T3)
		yy = yy + 32
	end
	return y + h + 14
end

local function blocEquipement(x, y, w, h, titre, note, avecPrimes)
	Label(titre or "Ton équipement", x + 24, y + 38)
	local sel = selection()
	local yy = y + 56
	local m = metier()
	if m == "gipn" then
		local b = C().Branches and C().Branches[kitDe() or ""]
		if b then
			local noms = C().NomsEmplacements or {}
			for _, classe in ipairs(b.armes and b.armes(grade()) or {}) do
				local em = (C().EmplacementDe or {})[classe]
				local icone = em and (em == "poing" and "pistolet" or "fusil") or (ICONES_OUTILS[classe] or "plus")
				ligneEquipement(x + 20, yy, w - 40, icone, em and (noms[em] or "Arme") or "Outil",
					nomArme(K.ClasseArme and K.ClasseArme(classe) or classe))
				yy = yy + 66
			end
			local ng = K.GrenadesPour and K.GrenadesPour("gipn", kitDe()) or 0
			if ng > 0 then
				ligneEquipement(x + 20, yy, w - 40, "grenade", "Flash et fumigènes", ng .. " grenades")
				yy = yy + 66
			end
		end
	else
		local debl = K.ArmesPour and K.ArmesPour(m, grade(), brancheDe()) or {}
		for _, e in ipairs(EMPLACEMENTS) do
			if m ~= "bac" or e[1] == "poing" then
				local classe = sel[e[1]]
				local vide = (istable(debl[e[1]]) and #debl[e[1]] > 0) and "Laissé vide" or "Pas encore"
				ligneEquipement(x + 20, yy, w - 40, e[3], e[2], classe and nomArme(classe) or vide, not classe)
				yy = yy + 66
			end
		end
	end
	local bas = y + h - (note and 52 or 18)
	local o = listeOutils()
	if #o > 0 and yy + 68 <= bas then
		Label("Tes outils", x + 24, yy + 26)
		yy = puces(o, x + 20, yy + 40, w - 40) + 18
	end
	if yy + 86 <= bas then yy = blocProchaine(x + 20, yy, w - 40) end
	if avecPrimes and yy + 142 <= bas then yy = blocPrimes(x + 20, yy, w - 40) end
	if note then
		Icone("info", x + 24, y + h - 37, 16, TH.texte, 0.5)
		T(Tronq(note, "moyen", 13.5, w - 72), "moyen", 13.5, x + 48, y + h - 24, TH.texte, 0, D.T3)
	end
	return yy
end

local function blocUnites(x, y, w)
	Label("Les unités", x + 24, y + 38)
	local m, g, sec = moi(), grade(), secondes()
	local gR, gB = C().GradeRAID or 4, C().GradeBAC or 5
	local function encore(gr) return "Encore " .. K.Temps(math.max(0, (defGrade(gr).seuil or 0) - sec)) end
	local places = istable(m.places) and m.places or {}
	local function libres(p)
		if not istable(p) or not tonumber(p.max) then return nil end
		local n = math.max(0, p.max - (tonumber(p.prises) or 0))
		return n == 0 and "complet" or (n .. (n > 1 and " places libres" or " place libre"))
	end

	local gP = C().PSIG and C().PSIG.grade or 5
	if m.psigListe and m.psigAncienne then gP = C().PSIG.gradeAvant or gP end

	if m.raidListe and m.raidAncienne then gR = C().GradeRAIDAvant or gR end
	local lignes = {

		{ "psig", "PSIG", defGrade(gP).nom .. ", puis la liste du commandement",
			(m.psigListe and g >= gP) and "Ouvert pour toi" or (g >= gP and "Grade atteint : demande la liste à ton chef"
				or (defGrade(gP).nomination and ("Il te faut le grade de " .. defGrade(gP).nom) or encore(gP))),
			(m.psigListe and g >= gP), (g < gP and not defGrade(gP).nomination) and sec / math.max(1, defGrade(gP).seuil or 1) or nil,
			libres(places.psig) },
		{ "raid", "GIGN", defGrade(gR).nom .. ", puis candidature sur le Discord",
			(m.raidListe and g >= gR) and "Ouvert pour toi" or (g >= gR and "Grade atteint : candidature sur le Discord, salon wl-gign"
				or encore(gR)), (m.raidListe and g >= gR), g < gR and sec / math.max(1, defGrade(gR).seuil or 1) or nil,
			libres(places.gipn) },
		{ "bac", "BAC", defGrade(gB).nom .. ", en civil", g >= gB and "Ouverte pour toi" or encore(gB), g >= gB,
			g < gB and sec / math.max(1, defGrade(gB).seuil or 1) or nil, libres(places.bac) },
		{ "commissaire", (K.Config and K.Config.NomsMetiers and K.Config.NomsMetiers.commissaire) or "Commissaire", "Sans condition de grade",
			m.listeBlanche and "Tu es sur la liste" or "Le staff choisit les commissaires", m.listeBlanche == true, nil,
			libres(places.commissaire) },
	}
	local yy = y + 56
	for _, li in ipairs(lignes) do
		Verre(x + 20, yy, w - 40, 98, 16, 10, 26)
		D.Embleme(li[1], ex(x + 36), ey(yy + 23), px(52), li[5] and 1 or 0.7)
		local tx = x + 104
		local twMax = x + w - 40 - 20 - tx
		local wn = T(li[2], "gras", 18, tx, yy + 32, TH.texte)
		if li[7] then T(li[7], "fort", 12, tx + wn + 10, yy + 32, TH.texte, 0, D.T3) end
		T(Tronq(li[3], "moyen", 13.5, twMax), "moyen", 13.5, tx, yy + 54, TH.texte, 0, D.T2)
		local wBarre = li[6] and 132 or 0
		T(Tronq(li[4], "fort", 13.5, twMax - wBarre), "fort", 13.5, tx, yy + 78, li[5] and VIF or TH.texte, 0, li[5] and 255 or D.T2)
		if li[6] then Jauge(x + w - 40 - 16 - 120, yy + 73, 120, 5, math.Clamp(li[6], 0, 1), TH.accent, 230, 20, true) end
		yy = yy + 108
	end
	return yy
end


local function blocNote(x, y, w, h)
	local s = serveur()
	local note = istable(s.note) and isstring(s.note.texte) and s.note or nil
	local agenda = isstring(s.agenda) and s.agenda ~= "" and s.agenda or nil
	if (not note and not agenda) or h < 90 then return false end
	Verre(x, y, w, h, 16, 10, 26)
	local yy = y + 30
	local function texte(t, titre, pied)
		Cap(titre, 10.5, x + 18, yy, TH.accent, 0.12, 0, D.T3)
		yy = yy + 22
		local lignes = D.Couper(t, "moyen", 14, px(w - 36))
		local nMax = math.max(1, math.floor((y + h - yy - (pied and 26 or 8)) / 19))
		for i = 1, math.min(#lignes, nMax) do
			local l = lignes[i]
			if i == nMax and #lignes > nMax then l = Tronq(l .. " …", "moyen", 14, w - 36) end
			T(l, "moyen", 14, x + 18, yy, TH.texte, 0, D.T1)
			yy = yy + 19
		end
		if pied then T(pied, "moyen", 12.5, x + 18, yy + 4, TH.texte, 0, D.T3) yy = yy + 24 end
		yy = yy + 16
	end
	if note then
		local quand = tonumber(note.t) and K.Temps(math.max(0, maintenant() - note.t)) or nil
		texte(note.texte, "Note de service", (note.auteur or "Le commissaire") .. (quand and (", il y a " .. quand) or ""))
	end
	if agenda and yy < y + h - 50 then texte(agenda, "Consigne du maire") end
	return true
end


local function carteHaut(x, y, w, h, icone)
	Panneau(x, y, w, h)
	local cy = y + h / 2
	D.Masque(ex(x), ey(y), px(w), px(h), 20)
	Lueur(x + 80, cy, 320, 250, TH.lueur, 72)
	D.FinMasque()
	Boite(x + 32, cy - 44, 88, 88, 44, TH.verre, 16)
	Filet(x + 32, cy - 44, 88, 88, 44, TH.filet, 40)
	Icone(icone, x + 54, cy - 22, 44, TH.accent, 1)
	return x + 144, cy
end


local function libreSpecialite()
	local s = service()
	local libre = tonumber(C().ChoixGIPNLibre) or 300
	local reste = s and tonumber(s.debut) and (libre - (maintenant() - s.debut)) or -1
	if reste > 0 then return true, reste end
	if M.demo then return true, nil end
	local p = LocalPlayer()
	if not IsValid(p) then return false, nil end

	if K.PeutChangerPoste then return K.PeutChangerPoste(p) == true, nil end
	return K.PresDuCommissariat and K.PresDuCommissariat(p:GetPos()) == true, nil
end

local function changerSpecialite()
	M.Fermer()
	if P.OuvrirGIPNLocal then P.OuvrirGIPNLocal(M.demo ~= nil) end
end

local function carteSpecialite(x, y, w, h)
	local b = kitDe()
	local tx, cy = carteHaut(x, y, w, h, ICONES_BRANCHES[b or ""] or "bouclier")
	local bw = 250
	local xb = x + w - 32 - bw
	Label("Ta spécialité", tx, cy - 32)
	local nom = b and nomBranche(b) or "Aucune"
	T(nom, "titre", D.Ajuster(nom, "titre", 34, px(xb - 24 - tx), 22), tx, cy + 10, TH.texte)
	local bdef = b and C().Branches and C().Branches[b]
	local sous = "GIGN · " .. defGrade(grade()).nom
	if bdef and tonumber(bdef.places) then sous = sous .. " · " .. bdef.places .. (bdef.places > 1 and " postes" or " poste") end
	T(Tronq(sous, "fort", 14, xb - 24 - tx), "fort", 14, tx, cy + 36, TH.texte, 0, D.T2)
	local ok, reste = libreSpecialite()
	Bouton("specialite", xb, cy - 30, bw, 46, "Changer de spécialité", "verre", ok, changerSpecialite)
	local txt = (ok and reste) and ("Encore " .. K.Temps(reste) .. " pour changer d'ici.")
		or (ok and "Tu peux la changer ici." or "Commissariat ou véhicule du GIGN.")
	T(txt, "moyen", 13, xb + bw / 2, cy + 40, ok and VIF or TH.texte, 1, ok and 255 or D.T2)
end



M.psig = M.psig or { motif = "" }
local PS = M.psig


local champ, placeholder
local function motifPSIG() return string.Trim(PS.motif or "") end
local function demandeOuverte()
	local dm = C().PSIG and C().PSIG.demande or {}
	local reste = (tonumber(PS.prochaine) or 0) - maintenant()
	local long = K.Longueur and K.Longueur(motifPSIG()) or #motifPSIG()
	return reste <= 0 and long >= (dm.motifMin or 4) and not (PS.envoye and RealTime() - PS.envoye < 1.5), reste
end
local function demanderGIGN()
	if not demandeOuverte() then return end
	envoyer("PSIG_GIGN", { motif = motifPSIG() })
	PS.envoye = RealTime()
	if M.demo then PS.retour = { ok = true, message = "Demande envoyée : 3 agents du GIGN prévenus.", t = RealTime() } end
end

local function cartePSIG(x, y, w, h)
	local tx, cy = carteHaut(x, y, w, h, "bouclier")
	local bw = 236
	local xb = x + w - 32 - bw
	Label("PSIG · besoin du GIGN ?", tx, cy - 30)
	local c = champ("psig_motif", tx, cy - 16, xb - 20 - tx, 46)
	placeholder(c, "En quelques mots : forcené, otages, tirs…", tx, cy - 16, 46)
	local pret, reste = demandeOuverte()
	Bouton("psig_gign", xb, cy - 16, bw, 46, "Demander le GIGN", "plein", pret, demanderGIGN)
	local r = PS.retour
	local txt, cr, ar
	if r and RealTime() - r.t < 6 then
		txt, cr, ar = r.message, r.ok and VIF or D.ROUGE_CLAIR, 255
	elseif reste > 0 then
		txt, cr, ar = "Nouvelle demande dans " .. K.Temps(reste) .. ".", TH.texte, D.T2
	else
		txt, cr, ar = "Le GIGN en service reçoit ta position et ton motif.", TH.texte, D.T3
	end
	T(Tronq(txt or "", "moyen", 13, w - (tx - x) - 32), "moyen", 13, tx, cy + 48, cr, 0, ar)
end



local ETATS_HELICO = {
	libre = "Disponible", decollage = "Décollage", route = "En route", zone = "Sur zone", retour = "Retour à la base",
}
local function helicoAction(action)
	if M.demo then return end
	if (M.helicoEnvoi or 0) > RealTime() then return end
	M.helicoEnvoi = RealTime() + 1
	if K.HelicoDemander then K.HelicoDemander(action) end
end

local function carteHelico(x, y, w, h)
	local tx, cy = carteHaut(x, y, w, h, "cible")
	local e = (M.demo and M.demo.helico) or K.HelicoEtat or { etat = "libre" }
	local t = maintenant()
	local recharge = tonumber(e.recharge) and math.max(0, e.recharge - t) or 0
	local libre = e.etat == "libre" and recharge <= 0
	local etat = (e.etat == "libre" and recharge > 0) and "Ravitaillement" or (ETATS_HELICO[e.etat] or "Disponible")
	Label("Hélicoptère · " .. ((C().Helico and C().Helico.immat) or "F-MJDV"), tx, cy - 36)
	local lw = x + w - 28 - tx
	T(Tronq(etat, "gras", 20, lw), "gras", 20, tx, cy - 8, libre and VIF or TH.texte)
	local detail
	if libre then
		detail = "Vise le suspect ou un point, puis appelle."
	elseif e.etat == "libre" then
		detail = "De nouveau là dans " .. K.Temps(math.ceil(recharge)) .. "."
	else
		local reste = tonumber(e.fin) and math.max(0, e.fin - t) or nil
		detail = (e.cible and ("Suit " .. e.cible) or "Sans cible") .. (reste and (" · " .. K.Temps(math.ceil(reste))) or "")
	end
	T(Tronq(detail, "moyen", 13, lw), "moyen", 13, tx, cy + 13, TH.texte, 0, D.T2)
	local by, bh = cy + 24, 38
	if libre then
		Bouton("helico_appeler", tx, by, lw, bh, "Appeler sur ma visée", "plein", true, helicoAction, "appeler", 14)
	elseif e.etat == "decollage" or e.etat == "route" or e.etat == "zone" then
		local b1 = math.floor(lw * 0.6)
		Bouton("helico_cibler", tx, by, b1 - 6, bh, "Suivre ma visée", "plein", true, helicoAction, "cibler", 14)
		Bouton("helico_renvoyer", tx + b1 + 6, by, lw - b1 - 6, bh, "Renvoyer", "verre", true, helicoAction, "renvoyer", 14)
	else
		Bouton("helico_attente", tx, by, lw, bh, e.etat == "retour" and "Il rentre" or "Indisponible", "verre", false, nil, nil, 14)
	end
end

local function blocEquipe(x, y, w, h)
	Label("L'équipe", x + 24, y + 38)
	local br = istable(serveur().gipn) and istable(serveur().gipn.branches) and serveur().gipn.branches or nil
	local yy = y + 56
	for _, id in ipairs(C().OrdreBranches or {}) do
		local b = C().Branches[id]
		local noms = {}
		if br and istable(br[id]) and istable(br[id].prisPar) then
			for _, n in ipairs(br[id].prisPar) do if isstring(n) then noms[#noms + 1] = n end end
		else
			for _, a in ipairs(effectif()) do
				if a.metier == "gipn" and a.branche == id and isstring(a.nom) then noms[#noms + 1] = a.nom end
			end
		end
		local moiIci = brancheDe() == id
		Verre(x + 20, yy, w - 40, 64, 14, moiIci and 16 or 10, moiIci and 52 or 24)
		Icone(ICONES_BRANCHES[id] or "bouclier", x + 38, yy + 21, 22, moiIci and TH.accent or TH.texte, moiIci and 1 or 0.6)
		T(b.nom, "gras", 16, x + 76, yy + 28, TH.texte)
		local libres = math.max(0, (b.places or 1) - #noms)
		T(libres > 0 and (libres .. (libres > 1 and " places libres" or " place libre")) or "complet", "fort", 12.5,
			x + w - 40 - 16, yy + 28, libres > 0 and VIF or TH.texte, 2, libres > 0 and 255 or D.T3)
		local qui = #noms > 0 and table.concat(noms, ", ") or "Personne pour l'instant"
		T(Tronq(qui, "moyen", 13.5, w - 40 - 76 - 16), "moyen", 13.5, x + 76, yy + 48, TH.texte, 0, #noms > 0 and D.T2 or D.T3)
		yy = yy + 72
	end
	return yy
end


local function changerCouverture()
	M.Fermer()
	if P.OuvrirBACLocal then P.OuvrirBACLocal(M.demo ~= nil) end
end
local function finBac()
	if M.finBac and RealTime() - M.finBac < 4 then
		envoyer("FIN_BAC", {})
		M.finBac = nil
		M.Fermer()
		return
	end
	M.finBac = RealTime()
end

local function carteCouverture(x, y, w, h)
	local tx, cy = carteHaut(x, y, w, h, "personne")
	local bw, ecart = 236, 12
	local xb2 = x + w - 32 - bw
	local xb1 = xb2 - ecart - bw
	Label("Ta couverture", tx, cy - 32)
	local b = istable(moi().bac) and moi().bac or {}
	local nom = string.Trim((b.prenom or "") .. " " .. (b.nom or ""))
	if nom == "" then nom = IsValid(LocalPlayer()) and LocalPlayer():Nick() or "Inconnu" end
	T(nom, "titre", D.Ajuster(nom, "titre", 34, px(xb1 - 24 - tx), 20), tx, cy + 10, TH.texte)
	T(Tronq("Le nom que voient les autres joueurs", "fort", 14, xb1 - 24 - tx), "fort", 14, tx, cy + 36, TH.texte, 0, D.T2)
	Bouton("couverture", xb1, cy - 23, bw, 46, "Changer de couverture", "verre", true, changerCouverture)
	local conf = M.finBac and RealTime() - M.finBac < 4
	Bouton("finbac", xb2, cy - 23, bw, 46, conf and "Clique encore pour finir" or "Finir le service BAC",
		conf and "danger" or "verre", true, finBac)
	if conf then T("Tu reprends ta vraie identité.", "moyen", 13, xb2 + bw / 2, cy + 46, TH.texte, 1, D.T2) end
end

local function blocEffectif(x, y, w, h)
	local l = effectif()
	Label("En service", x + 24, y + 38)
	T(tostring(#l), "titre", 13, x + w - 24, y + 38, TH.texte, 2, D.T2)
	local ly, lh = y + 56, h - 56 - 18
	local rh = 50
	local v, max = debutListe("effectif", x + 20, ly, w - 40, lh, #l * rh)
	for i, a in ipairs(l) do
		local ry = ly + (i - 1) * rh - v
		if ry + rh > ly - rh and ry < ly + lh + rh then
			local g = math.Clamp(math.floor(tonumber(a.grade) or 1), 1, nGrades())
			if i > 1 then Rect(x + 32, ry, w - 64, 1, TH.filet, 10) end
			Insigne(g, x + 30, ry + 6, 38)
			T(Tronq(a.nom or "?", "gras", 15, w - 40 - 60 - 130), "gras", 15, x + 62, ry + 23, TH.texte)
			T(defGrade(g).nom, "moyen", 12.5, x + 62, ry + 41, TH.texte, 0, D.T3)
			local unite = a.metier == "gipn" and ("GIGN" .. (a.branche and (" · " .. nomBranche(a.branche)) or ""))
				or (a.bac and "BAC" or nomMetier(a.metier))
			T(Tronq(unite, "fort", 12.5, 128), "fort", 12.5, x + w - 20 - 12, ry + 31, TH.texte, 2, D.T2)
		end
	end
	finListe(x + 20, ly, w - 40, lh, v, max)
	if #l == 0 then T("Personne en service.", "moyen", 14, x + w / 2, y + 120, TH.texte, 1, D.T3) end
end

local function unite(maint, ouv)
	local m = metier()
	if m == "gipn" or m == "bac" then

		local hh = 150

		if m == "gipn" then
			carteSpecialite(28, CY, 820, hh)
			carteHelico(864, CY, LF - 28 - 864, hh)
		else
			carteCouverture(28, CY, LF - 56, hh)
		end
		local y2, h2 = CY + hh + 16, CH - hh - 16
		Panneau(28, y2, 600, h2)
		Panneau(644, y2, 608, h2)
		if m == "gipn" then
			blocEquipement(28, y2, 600, h2, "À ton grade")
			local yy = blocEquipe(644, y2, 608, h2)
			blocNote(664, yy + 4, 568, y2 + h2 - 20 - yy - 4)
		else
			blocEquipement(28, y2, 600, h2, "Ton équipement", nil, true)
			if not blocNote(664, y2 + 20, 568, h2 - 40) then blocEffectif(644, y2, 608, h2) end
		end
		return
	end
	if estPSIG() then

		local hh = 150
		cartePSIG(28, CY, LF - 56, hh)
		local y2, h2 = CY + hh + 16, CH - hh - 16
		Panneau(28, y2, 600, h2)
		Panneau(644, y2, 608, h2)
		blocEquipement(28, y2, 600, h2, "Ton équipement", "Tes armes se changent au casier du commissariat.", true)
		if not blocNote(664, y2 + 20, 568, h2 - 40) then blocEffectif(644, y2, 608, h2) end
		return
	end
	Panneau(28, CY, 600, CH)
	Panneau(644, CY, 608, CH)
	if m == "commissaire" then
		local yy = blocEquipement(28, CY, 600, CH, "Ton équipement", "Ton PC est au commissariat : sanctions, promotions, cérémonies.")
		blocNote(48, yy + 4, 560, CY + CH - 52 - yy - 4)
		blocEffectif(644, CY, 608, CH)
	else
		blocEquipement(28, CY, 600, CH, "Ton équipement", "Tes armes se changent au casier du commissariat.", true)
		local yy = blocUnites(644, CY, 608)
		blocNote(664, yy + 4, 568, CY + CH - 20 - yy - 4)
	end
end





local champs, champsVus = {}, {}
local COUL_CHAMP, COUL_SEL, COUL_CURSEUR = Color(240, 244, 250), Color(90, 130, 200, 160), Color(240, 244, 250)

local function creerChamp(cle, maxCar, quandChange)
	local c = champs[cle]
	if not IsValid(c) and IsValid(M.panel) then
		c = vgui.Create("DTextEntry", M.panel)
		c:SetDrawLanguageID(false)
		c:SetUpdateOnType(true)
		c:SetHistoryEnabled(false)
		c:SetPaintBackground(false)
		c.Paint = function(self, cw, chh)
			COUL_CHAMP.a = 255 * (M.fondu or 1)
			COUL_CURSEUR.a = COUL_CHAMP.a
			self:DrawTextEntryText(COUL_CHAMP, COUL_SEL, COUL_CURSEUR)
		end
		c.OnValueChange = function(self, v)
			if K.Longueur and K.Longueur(v) > maxCar then
				self:SetText(K.Tronquer(v, maxCar))
				self:SetCaretPos(K.Longueur(self:GetText()))
			end
			if quandChange then quandChange(self:GetText()) end
		end
		c:SetVisible(false)
		champs[cle] = c
	end
	return c
end

function champ(cle, x, y, w, h)
	local c = champs[cle]
	if not IsValid(c) then return nil end
	champsVus[cle] = true
	local fx, fy = math.floor(ex(x + 14)), math.floor(ey(y))
	local fw, fh = math.floor(px(w - 28)), math.floor(px(h))
	local ax, ay = c:GetPos()
	if ax ~= fx or ay ~= fy then c:SetPos(fx, fy) end
	local aw, ah = c:GetSize()
	if aw ~= fw or ah ~= fh then c:SetSize(fw, fh) end
	local police = D.Police("moyen", 15)
	if c.kvnPolice ~= police then c:SetFont(police) c.kvnPolice = police end
	if not c:IsVisible() then c:SetVisible(true) end

	local focus = c:HasFocus()
	Boite(x, y, w, h, 12, TH.verre, focus and 20 or 12)
	Filet(x, y, w, h, 12, focus and VIF or TH.filet, focus and 110 or 30)
	return c
end

local function cacherChampsNonVus()
	for cle, c in pairs(champs) do
		if IsValid(c) and not champsVus[cle] and c:IsVisible() then
			if c:HasFocus() then c:KillFocus() end
			c:SetVisible(false)
		end
		champsVus[cle] = nil
	end
end

function placeholder(c, texte, x, y, h)
	if IsValid(c) and c:GetText() == "" then
		T(texte, "moyen", 15, x + 14 + 3 / KK, milieu(y, h, 15, "moyen"), TH.texte, 0, D.T3)
	end
end



M.av = M.av or { recherche = "", detail = "" }
local AV = M.av
local joueursVus, joueursCle = {}, nil

local function sansAccents(s)
	s = string.lower(s or "")
	s = string.gsub(s, "[\195][\160-\165]", "a")
	s = string.gsub(s, "[\195][\168-\171]", "e")
	s = string.gsub(s, "[\195][\172-\175]", "i")
	s = string.gsub(s, "[\195][\178-\182]", "o")
	s = string.gsub(s, "[\195][\185-\188]", "u")
	s = string.gsub(s, "\195\167", "c")
	s = string.gsub(s, "[\195][\128-\133]", "a")
	s = string.gsub(s, "[\195][\136-\139]", "e")
	s = string.gsub(s, "[\195][\140-\143]", "i")
	s = string.gsub(s, "[\195][\146-\150]", "o")
	s = string.gsub(s, "[\195][\153-\156]", "u")
	s = string.gsub(s, "\195\135", "c")
	return s
end


local function joueurs()
	local brut = (M.demo and M.demo.joueurs) or AV.joueurs or {}
	local cle = tostring(brut) .. "\1" .. (AV.recherche or "")
	if cle == joueursCle then return joueursVus end
	joueursCle, joueursVus = cle, {}
	local r = sansAccents(AV.recherche)
	for _, j in ipairs(brut) do
		if istable(j) and tonumber(j.e) and (r == "" or string.find(sansAccents(j.nom), r, 1, true)) then
			joueursVus[#joueursVus + 1] = j
		end
	end

	return joueursVus
end


local motifsLignes, motifsN = {}, -1
local function motifs()
	local l = A.Motifs or {}
	if #l == motifsN then return motifsLignes end
	motifsN, motifsLignes = #l, {}
	local minutes = {}
	for _, inf in ipairs(C().Infractions or {}) do minutes[inf[1]] = inf[4] end
	local autres = false
	for _, mo in ipairs(l) do
		if not mo.frequent and not autres then
			autres = true
			motifsLignes[#motifsLignes + 1] = { titre = "Autres motifs" }
		end
		motifsLignes[#motifsLignes + 1] = { id = mo.id, nom = mo.nom, minutes = minutes[mo.id] }
	end
	return motifsLignes
end

local function choisirJoueur(e) AV.cible = (AV.cible ~= e) and e or nil end
local function choisirMotif(id) AV.motif = (AV.motif ~= id) and id or nil end

local function nomCible()
	for _, j in ipairs((M.demo and M.demo.joueurs) or AV.joueurs or {}) do
		if istable(j) and j.e == AV.cible then return j.nom end
	end
	return nil
end

local function lancerAvis()
	if not AV.cible or not AV.motif then return end
	local detail = K.Texte and K.Texte(AV.detail or "", A.DetailMax or 60) or nil
	envoyer("AVIS_LANCER", { cible = AV.cible, motif = AV.motif, detail = detail })
	AV.envoye = RealTime()
	if M.demo then
		AV.retour = { ok = true, message = "Avis lancé.", t = RealTime() }
	end
end

local function leverAvis(e)
	envoyer("AVIS_LEVER", { cible = e })
	AV.leve = AV.leve or {}
	AV.leve[e] = RealTime()
end

local ETATS_JOUEUR = { recherche = "recherché", cellule = "en cellule", mort = "à terre" }

local function formulaireAvis(x, y, w, h)
	Label("Qui ?", x + 24, y + 38)
	local cw = (w - 48 - 20) / 2
	local xa, xb = x + 24, x + 24 + cw + 20

	local c = champ("recherche", xa, y + 52, cw, 40)
	placeholder(c, "Cherche un nom", xa, y + 52, 40)
	local l = joueurs()
	local ly, lh, rh = y + 102, 372, 42
	local v, max = debutListe("joueurs", xa, ly, cw, lh, #l * rh)
	for i, j in ipairs(l) do
		local ry = ly + (i - 1) * rh - v
		if ry + rh > ly and ry < ly + lh then
			local id = "j" .. j.e
			local s = Z:Survol(id)
			local choisi = AV.cible == j.e
			if choisi then
				Boite(xa, ry, cw, rh - 4, 12, VIF, 26)
				Filet(xa, ry, cw, rh - 4, 12, VIF, 120)
			elseif s > 0.01 then
				Boite(xa, ry, cw, rh - 4, 12, TH.verre, 12 * s)
			end

			local droite = ETATS_JOUEUR[j.etat]
			local wd = droite and L(droite, "fort", 12.5) or 0
			local wNom = T(Tronq(j.nom or "?", "gras", 15, cw - 28 - wd - 70), "gras", 15, xa + 12, milieu(ry, rh - 4, 15, "gras"), TH.texte)
			T(Tronq(j.metier or "", "moyen", 12.5, cw - 28 - wd - wNom - 18), "moyen", 12.5, xa + 12 + wNom + 8,
				milieu(ry, rh - 4, 15, "gras"), TH.texte, 0, D.T3)
			if droite then
				T(droite, "fort", 12.5, xa + cw - 12, milieu(ry, rh - 4, 12.5, "fort"), j.etat == "recherche" and VIF or TH.texte, 2,
					j.etat == "recherche" and 255 or D.T3)
			end
			zoneListe(id, xa, ry, cw, rh - 4, ly, lh, choisirJoueur, j.e)
		end
	end
	finListe(xa, ly, cw, lh, v, max)
	if #l == 0 then
		local vide = (AV.recherche or "") ~= "" and "Personne ne porte ce nom." or "La liste arrive…"
		T(vide, "moyen", 14, xa + cw / 2, ly + 40, TH.texte, 1, D.T3)
	end


	Label("Pour quoi ?", xb, y + 38)
	local lm = motifs()
	local mly, mlh, mrh = y + 52, 422, 38
	local vm, maxm = debutListe("motifs", xb, mly, cw, mlh, #lm * mrh)
	for i, mo in ipairs(lm) do
		local ry = mly + (i - 1) * mrh - vm
		if ry + mrh > mly and ry < mly + mlh then
			if mo.titre then
				Cap(mo.titre, 10.5, xb + 12, ry + 26, TH.accent, 0.12, 0, D.T3)
				local wc = D.LargeurCapitales(mo.titre, 10.5, 0.12) / KK
				Rect(xb + 12 + wc + 10, ry + 22, cw - 24 - wc - 10, 1, TH.filet, 14)
			else
				local id = "m_" .. mo.id
				local s = Z:Survol(id)
				local choisi = AV.motif == mo.id
				if choisi then
					Boite(xb, ry, cw, mrh - 4, 12, VIF, 26)
					Filet(xb, ry, cw, mrh - 4, 12, VIF, 120)
				elseif s > 0.01 then
					Boite(xb, ry, cw, mrh - 4, 12, TH.verre, 12 * s)
				end
				local dur = mo.minutes and (KvnPolice.TempsPeine and KvnPolice.TempsPeine(mo.minutes) or (math.floor(mo.minutes / 60) .. NBSP .. "min")) or ""
				local wd = L(dur, "fort", 12)
				T(Tronq(mo.nom, "fort", 14, cw - 24 - wd - 12), "fort", 14, xb + 12, milieu(ry, mrh - 4, 14, "fort"), TH.texte, 0,
					choisi and 255 or D.T1)
				T(dur, "fort", 12, xb + cw - 12, milieu(ry, mrh - 4, 12, "fort"), TH.texte, 2, D.T3)
				zoneListe(id, xb, ry, cw, mrh - 4, mly, mlh, choisirMotif, mo.id)
			end
		end
	end
	finListe(xb, mly, cw, mlh, vm, maxm)


	Label("Un détail ? (facultatif)", x + 24, y + 508)
	local cd = champ("detail", x + 24, y + 522, w - 48, 42)
	placeholder(cd, "Tenue, véhicule, direction…", x + 24, y + 522, 42)
	local by, bw = y + h - 24 - 46, 210
	local pret = AV.cible ~= nil and AV.motif ~= nil and not (AV.envoye and RealTime() - AV.envoye < 1.5)
	Bouton("lancer", x + w - 24 - bw, by, bw, 46, "Lancer l'avis", "plein", pret, lancerAvis, nil, 16)
	local resume, cr, ar
	local r = AV.retour
	if r and RealTime() - r.t < 6 then
		resume, cr, ar = r.message, r.ok and VIF or D.ROUGE_CLAIR, 255
	elseif AV.cible and AV.motif then
		local mo = A.MotifParId and A.MotifParId[AV.motif]
		resume, cr, ar = (nomCible() or "Ce joueur") .. " · " .. (mo and mo.nom or AV.motif), TH.texte, D.T1
	else
		resume, cr, ar = "Choisis un joueur et un motif.", TH.texte, D.T3
	end
	T(Tronq(resume or "", "fort", 14, w - 48 - bw - 20), "fort", 14, x + 24, milieu(by, 46, 14, "fort"), cr, 0, ar)
end

local function avisEnCoursPanneau(x, y, w, h)
	local t = maintenant()
	local l = {}
	for _, a in ipairs(avisListe()) do
		if istable(a) and (not tonumber(a.fin) or a.fin > t) then l[#l + 1] = a end
	end
	Label("En cours", x + 24, y + 38)
	T(tostring(#l), "titre", 13, x + w - 24, y + 38, TH.texte, 2, D.T2)
	local ly, lh, rh = y + 56, h - 56 - 18, 96
	local v, max = debutListe("avis", x + 20, ly, w - 40, lh, #l * rh)
	local duree = (M.demo and 600) or A.Duree or 600
	for i, a in ipairs(l) do
		local ry = ly + (i - 1) * rh - v
		if ry + rh > ly and ry < ly + lh then
			local cx, cw = x + 20, w - 40
			Verre(cx, ry, cw, rh - 10, 14, 10, 26)
			local reste = tonumber(a.fin) and (a.fin - t) or nil
			local txtReste = reste and K.Temps(reste) or "sans fin"
			local wr = L(txtReste, "titre", 14)
			T(Tronq(a.nom or "?", "gras", 16.5, cw - 32 - wr - 12), "gras", 16.5, cx + 16, ry + 29, TH.texte)
			T(txtReste, "titre", 14, cx + cw - 16, ry + 29, VIF, 2)
			local leve = AV.leve and AV.leve[a.e] and RealTime() - AV.leve[a.e] < 2
			local bw = 92
			T(Tronq(a.motif or "", "moyen", 14, cw - 32 - bw - 12), "moyen", 14, cx + 16, ry + 52, TH.texte, 0, D.T2)
			T(Tronq("par " .. (a.par or "le Central"), "moyen", 12.5, cw - 32 - bw - 12), "moyen", 12.5, cx + 16, ry + 72, TH.texte, 0,
				D.T3)
			if ry + rh - 10 <= ly + lh + 1 and ry >= ly - 1 then
				Bouton("lever" .. tostring(a.e), cx + cw - 16 - bw, ry + 40, bw, 32, leve and "Levé" or "Lever", "verre",
					not leve and tonumber(a.e) ~= nil, leverAvis, a.e, 13.5)
			end
			if reste then Jauge(cx + 16, ry + rh - 10 - 7, cw - 32, 3, math.Clamp(reste / duree, 0, 1), VIF, 160, 14, true) end
		end
	end
	finListe(x + 20, ly, w - 40, lh, v, max)
	if #l == 0 then
		Icone("coche", x + w / 2 - 14, y + 250, 28, TH.texte, 0.25)
		T("Aucun avis en cours.", "moyen", 15, x + w / 2, y + 306, TH.texte, 1, D.T3)
	end
end

local function avis(maint, ouv)

	if not M.demo and RealTime() - (AV.demande or 0) > 5 then
		AV.demande = RealTime()
		envoyer("AVIS_DEMANDER", { joueurs = true })
	end
	Panneau(28, CY, 740, CH)
	Panneau(784, CY, 468, CH)
	formulaireAvis(28, CY, 740, CH)
	avisEnCoursPanneau(784, CY, 468, CH)
end



local NOMS_TOUCHES = {
	MOUSE3 = "Molette", MOUSE4 = "Souris 4", MOUSE5 = "Souris 5", ALT = "Alt", LALT = "Alt", RALT = "Alt Gr",
	SHIFT = "Maj", LSHIFT = "Maj", RSHIFT = "Maj droite", CTRL = "Ctrl", LCONTROL = "Ctrl", RCTRL = "Ctrl droite",
	RCONTROL = "Ctrl droite", SPACE = "Espace", CAPSLOCK = "Verr. Maj", TAB = "Tab", ENTER = "Entrée",
	BACKSPACE = "Retour", INS = "Inser", DEL = "Suppr", HOME = "Début", ["END"] = "Fin", PGUP = "Page haut",
	PGDN = "Page bas", UPARROW = "Haut", DOWNARROW = "Bas", LEFTARROW = "Gauche", RIGHTARROW = "Droite",
}
local function nomTouche(code)
	code = tonumber(code)
	if not code or code <= 0 then return "?" end
	local n = input.GetKeyName(code)
	if not isstring(n) or n == "" then return "?" end
	local maj = string.upper(n)
	if NOMS_TOUCHES[maj] then return NOMS_TOUCHES[maj] end
	local pave = string.match(maj, "^KP_(.+)$")
	if pave then return "Pavé " .. pave end
	return maj
end
P.NomTouche = nomTouche

local function toucheRadio()
	if K.Hud and K.Hud.ToucheRadio then return K.Hud.ToucheRadio() end
	local cv = GetConVar(C().ConvarRadio or "kvn_police_radio")
	local v = cv and cv:GetInt() or 0
	return v > 0 and v or (C().ToucheRadio or KEY_B or 12)
end


local INTERDITES = {}
for _, n in ipairs({ "KEY_ESCAPE", "KEY_F1", "KEY_F2", "KEY_F3", "KEY_F4", "KEY_ENTER", "KEY_PAD_ENTER", "KEY_BACKQUOTE",
	"KEY_TAB", "MOUSE_LEFT", "MOUSE_RIGHT" }) do
	if _G[n] then INTERDITES[_G[n]] = true end
end

local function retourReglage(ok, message)
	M.retourReglage = { ok = ok, message = message, t = RealTime() }
	D.Son(ok and "ok" or "erreur")
end

local function poserTouche(code)
	M.capture = false
	if INTERDITES[code] then retourReglage(false, "Cette touche est réservée. Prends-en une autre.") return end
	local lien = input.LookupKeyBinding(code)
	if isstring(lien) and string.Trim(lien) ~= "" and code ~= toucheRadio() then
		retourReglage(false, "Cette touche sert déjà dans le jeu. Prends-en une autre.")
		return
	end
	local nom = C().ConvarRadio or "kvn_police_radio"
	local cv = GetConVar(nom)
	if cv then cv:SetInt(code) else RunConsoleCommand(nom, tostring(code)) end
	retourReglage(true, "Radio : touche " .. nomTouche(code) .. ".")
end

local function basculerCapture() M.capture = not M.capture M.retourReglage = nil end

local function sonsActifs()
	local cv = GetConVar("kvn_police_sons")
	return not cv or cv:GetBool()
end
local function basculerSons()
	local on = not sonsActifs()
	RunConsoleCommand("kvn_police_sons", on and "1" or "0")
	if M.demo then M.sonsDemo = on end
end


local function interrupteur(id, x, y, on, action)
	local w, h = 56, 32
	local v = D.Vers(Z.survols["inter_" .. id] or (on and 1 or 0), on and 1 or 0, 16, Z.dt)
	Z.survols["inter_" .. id] = v
	Boite(x, y, w, h, 16, TH.verre, 16)
	if v > 0.01 then Boite(x, y, w, h, 16, VIF, 235 * v) end
	Filet(x, y, w, h, 16, TH.filet, 40)
	local kx = x + 3 + (w - h) * v
	D.Ombre(ex(kx), ey(y + 3), px(h - 6), px(h - 6), 13, 90, 2)
	Boite(kx, y + 3, h - 6, h - 6, 13, BLANC, 255)
	Zone(id, x - 6, y - 6, w + 12, h + 12, action)
end

local function carteReglage(x, y, w, h, icone, titre, texte, droite)
	Panneau(x, y, w, h)
	Boite(x + 24, y + 26, 48, 48, 24, TH.verre, 15)
	Filet(x + 24, y + 26, 48, 48, 24, TH.filet, 34)
	Icone(icone, x + 36, y + 38, 24, TH.accent, 1)
	T(titre, "gras", 18, x + 92, y + 47, TH.texte)
	local lignes = D.Couper(texte, "moyen", 14, px(w - 92 - (droite or 0) - 24))
	for i = 1, math.min(3, #lignes) do T(lignes[i], "moyen", 14, x + 92, y + 71 + (i - 1) * 19, TH.texte, 0, D.T2) end
end

local function reglages(maint)
	local w = 820
	local x = (LF - w) / 2
	local h1, h2, h3 = 218, 110, 232
	local y1 = CY + math.floor((CH - (h1 + h2 + h3 + 28)) / 2)

	carteReglage(x, y1, w, h1, "radio", "Radio de la gendarmerie",
		"Maintiens la touche pour parler à tous les agents en service, où qu'ils soient. Ceux qui sont près de toi t'entendent aussi.")
	local nt = nomTouche(toucheRadio())
	local ky = y1 + 132
	local wk = D.LargeurTouche(nt, 22, 58, true) / KK
	D.Touche(nt, ex(x + 92), ey(ky), 22, 58, true, 255)
	local bx, bw = x + 92 + wk + 20, 230
	Bouton("capture", bx, ky + 6, bw, 46, M.capture and "Appuie sur une touche" or "Changer la touche",
		M.capture and "plein" or "verre", true, basculerCapture)
	local r = M.retourReglage
	local mx = bx + bw + 18
	if M.capture then
		T("Échap pour annuler", "moyen", 13.5, mx, milieu(ky + 6, 46, 13.5, "moyen"), TH.texte, 0, D.T3)
	elseif r and RealTime() - r.t < 5 then
		T(Tronq(r.message, "fort", 13.5, x + w - 24 - mx), "fort", 13.5, mx, milieu(ky + 6, 46, 13.5, "fort"),
			r.ok and VIF or D.ROUGE_CLAIR)
	end

	local y2 = y1 + h1 + 14
	carteReglage(x, y2, w, h2, "alerte", "Sons des alertes", "Le son d'une alerte, d'un appel au 17 ou d'une convocation.", 170)
	local on = sonsActifs()
	if M.demo and M.sonsDemo ~= nil then on = M.sonsDemo end
	T(on and "Activés" or "Coupés", "fort", 14, x + w - 24 - 56 - 14, milieu(y2 + 39, 32, 14, "fort"), TH.texte, 2, D.T2)
	interrupteur("sons", x + w - 24 - 56, y2 + 39, on, basculerSons)

	local y3 = y2 + h2 + 14
	Panneau(x, y3, w, h3)
	Label("Les touches du métier", x + 24, y3 + 40)
	local nm = K.ToucheMenuNom and K.ToucheMenuNom() or "F2"
	local lignes = {
		{ nm, "Ce menu. Sur une carte d'appel, " .. nm .. " prend l'appel." },
		{ nt, "Allume ou coupe la radio : tu parles ensuite avec ta touche micro." },
		{ "E", "Sur le casier du commissariat : l'armurerie." },
	}
	local yy = y3 + 64
	for _, li in ipairs(lignes) do
		local wk2 = D.LargeurTouche(li[1], 13, 28, false) / KK
		D.Touche(li[1], ex(x + 24 + 76 - wk2), ey(yy), 13, 28, 255)
		T(li[2], "moyen", 14.5, x + 24 + 76 + 18, milieu(yy, 28, 14.5, "moyen"), TH.texte, 0, D.T1)
		yy = yy + 50
	end
end



local function presentChoisi(l)
	for _, p in ipairs(l) do if p.sid == M.cerChoix then return p end end
	M.cerChoix = l[1] and l[1].sid or nil
	return l[1]
end

local function remettre(arg)
	if M.cerAttente and RealTime() - M.cerAttente < 1.2 then return end
	M.cerAttente = RealTime()
	envoyer("CEREMONIE_REMETTRE", { cible = arg.sid, genre = arg.genre, medaille = arg.medaille })
	if M.demo then
		M.retourCer = { ok = true, message = arg.genre == "promotion" and "Promotion remise." or "Médaille remise.", t = RealTime() }
	end
end

local function choisirPresent(sid) M.cerChoix = sid end
local function basculerListe(cle)
	if M.cerListe == cle then return end
	M.cerListe, M.cerChoix = cle, nil
end

local function ceremoniePanneau(maint)
	local c = ceremonie()
	if not c then return end
	local xg, wg, xd, wd = 28, 500, 544, 708
	Panneau(xg, CY, wg, CH)
	Panneau(xd, CY, wd, CH)
	local t = maintenant()
	local phase = phaseCeremonie(c)
	Label("La cérémonie", xg + 24, CY + 38)
	local lieu = c.nom or c.lieu or "Commissariat"
	T(Tronq(lieu, "titre", 26, wg - 48), "titre", 26, xg + 24, CY + 80, TH.texte)
	if isstring(c.sous) and c.sous ~= "" then T(Tronq(c.sous, "moyen", 14, wg - 48), "moyen", 14, xg + 24, CY + 104, TH.texte, 0, D.T2) end
	local etat = phase == "attente" and ("Commence dans " .. K.Temps(math.max(0, (c.debut or t) - t)))
		or ("Ouverte · encore " .. K.Temps(math.max(0, (c.fin or t) - t)))
	if phase == "ouverte" then
		local bat = 0.55 + 0.45 * math.sin(maint * 3)
		Lueur(xg + 30, CY + 134, 22, 22, VIF, 110 * bat)
		Img("disque", xg + 27, CY + 131, 6, 6, VIF, 1)
	end
	T(etat, "fort", 14.5, xg + 24 + (phase == "ouverte" and 16 or 0), CY + 139, VIF)

	local p = LocalPlayer()
	local surPlace = M.demo ~= nil or (IsValid(p) and c.pos and p:GetPos():DistToSqr(c.pos) <= 600 * 600)
	Rect(xg + 24, CY + 162, wg - 48, 1, TH.filet, 14)

	local lp, la = presents(), absents()
	local enAbsents = M.cerListe == "absents"
	local l = enAbsents and la or lp
	local bw2 = (wg - 48 - 8) / 2
	Bouton("cer_presents", xg + 24, CY + 176, bw2, 34, "Présents · " .. #lp, enAbsents and "verre" or "plein", true, basculerListe, "presents", 14)
	Bouton("cer_absents", xg + 24 + bw2 + 8, CY + 176, bw2, 34, "Absents · " .. #la, enAbsents and "plein" or "verre", true, basculerListe, "absents", 14)
	local ly, lh, rh = CY + 222, CH - 222 - 18, 54
	local v, max = debutListe(enAbsents and "absents" or "presents", xg + 20, ly, wg - 40, lh, #l * rh)
	local choisi = presentChoisi(l)
	for i, a in ipairs(l) do
		local ry = ly + (i - 1) * rh - v
		if ry + rh > ly and ry < ly + lh then
			local id = "p" .. i
			local s = Z:Survol(id)
			local sel = choisi and a.sid == choisi.sid
			if sel then
				Boite(xg + 20, ry, wg - 40, rh - 6, 12, VIF, 24)
				Filet(xg + 20, ry, wg - 40, rh - 6, 12, VIF, 110)
			elseif s > 0.01 then
				Boite(xg + 20, ry, wg - 40, rh - 6, 12, TH.verre, 12 * s)
			end
			local g = math.Clamp(math.floor(tonumber(a.grade) or 1), 1, nGrades())
			Insigne(g, xg + 32, ry + 5, rh - 16)
			T(Tronq(a.nom or "?", "gras", 15, wg - 40 - 70 - 90), "gras", 15, xg + 64, ry + 22, TH.texte)
			T(defGrade(g).nom, "moyen", 12.5, xg + 64, ry + 39, TH.texte, 0, D.T3)
			if enAbsents then

				local etatA = a.du and "promotion due" or (a.metier and "en service" or (a.enLigne and "en ligne" or "hors ligne"))
				T(etatA, "fort", 12, xg + wg - 20 - 12, milieu(ry, rh - 6, 12, "fort"), a.du and VIF or TH.texte, 2, a.du and 255 or D.T3)
			else
				local compte = tonumber(a.compte) or 0
				local acquis = compte >= ((K.CeremonieConfig and K.CeremonieConfig.presence) or 180)
				T(acquis and "15 min gagnées" or K.Temps(compte), "fort", 12, xg + wg - 20 - 12, milieu(ry, rh - 6, 12, "fort"),
					acquis and VIF or TH.texte, 2, acquis and 255 or D.T3)
			end
			zoneListe(id, xg + 20, ry, wg - 40, rh - 6, ly, lh, choisirPresent, a.sid)
		end
	end
	finListe(xg + 20, ly, wg - 40, lh, v, max)
	if #l == 0 then
		local vide = enAbsents and "Aucun absent à promouvoir pour l'instant."
			or (phase == "attente" and "Les agents sur place s'afficheront ici dès le début." or "Personne sur place pour l'instant.")
		local lignes = D.Couper(vide, "moyen", 14, px(wg - 80))
		for i, li in ipairs(lignes) do T(li, "moyen", 14, xg + wg / 2, ly + 40 + (i - 1) * 20, TH.texte, 1, D.T3) end
	end


	if not choisi then
		Icone("groupe", xd + wd / 2 - 20, CY + 250, 40, TH.texte, 0.22)
		T(enAbsents and "Choisis un agent." or "Choisis un agent présent.", "moyen", 15, xd + wd / 2, CY + 322, TH.texte, 1, D.T3)
		return
	end
	local g = math.Clamp(math.floor(tonumber(choisi.grade) or 1), 1, nGrades())
	Lueur(xd + 104, CY + 130, 260, 230, TH.lueur, 60)
	Insigne(g, xd + 64, CY + 34, 160)
	local tx = xd + 170
	T(Tronq(choisi.nom or "?", "titre", 28, wd - 170 - 24), "titre", 28, tx, CY + 92, TH.texte)
	T(defGrade(g).nom, "gras", 16, tx, CY + 120, TH.texte, 0, D.T2)
	local unite = choisi.metier == "gipn" and ("GIGN" .. (choisi.branche and (" · " .. nomBranche(choisi.branche)) or ""))
		or (choisi.metier and nomMetier(choisi.metier)) or (choisi.enLigne and "En ligne, hors service" or "Hors ligne")
	if enAbsents then unite = unite .. " · absent" .. (choisi.du and " · promotion due" or "") end
	T(Tronq(unite, "moyen", 14, wd - 170 - 24), "moyen", 14, tx, CY + 144, TH.texte, 0, D.T3)
	local actif = phase == "ouverte" and surPlace
	local raison = phase ~= "ouverte" and "Les remises commencent à l'heure de la cérémonie."
		or (not surPlace and "Rejoins le lieu de la cérémonie pour remettre." or nil)
		or (enAbsents and "Un absent reçoit sa promotion. Les médailles se remettent sur place." or nil)

	local py = CY + 214
	Verre(xd + 20, py, wd - 40, 96, 16, 10, 28)
	Label("Promotion", xd + 40, py + 32)
	local suiv = g < nGrades() and defGrade(g + 1) or nil
	T(suiv and ("Passer " .. suiv.nom) or "Déjà au plus haut grade", "gras", 17, xd + 40, py + 66, TH.texte, 0, suiv and D.T1 or D.T3)
	local bw = 190
	Bouton("promouvoir", xd + wd - 40 - bw, py + 25, bw, 46, "Promouvoir", "plein", actif and suiv ~= nil, remettre,
		{ sid = choisi.sid, genre = "promotion" }, 15.5)

	local my = py + 112
	local mains = {}
	for _, m in ipairs(K.Medailles or {}) do if m.main then mains[#mains + 1] = m end end
	local mw = (wd - 40 - 12 * (math.max(1, #mains) - 1)) / math.max(1, #mains)
	local mh = CY + CH - 52 - my
	for i, m in ipairs(mains) do
		local cx = xd + 20 + (i - 1) * (mw + 12)
		Verre(cx, my, mw, mh, 16, 10, 28)
		Lueur(cx + 62, my + 92, 150, 150, TH.lueur, 54)
		Medaille(m, cx + 24, my + 26, 126)
		local ttx = cx + 24 + 126 * 40 / 68 + 18
		local tw = cx + mw - 18 - ttx
		local lignes = D.Couper(m.nom or "", "gras", 16, px(tw))
		for k2 = 1, math.min(2, #lignes) do T(lignes[k2], "gras", 16, ttx, my + 44 + (k2 - 1) * 21, TH.texte) end
		local lt = D.Couper(m.texte or "", "moyen", 13, px(tw))
		local yt = my + 44 + math.min(2, #lignes) * 21 + 6
		for k2 = 1, math.min(3, #lt) do T(lt[k2], "moyen", 13, ttx, yt + (k2 - 1) * 18, TH.texte, 0, D.T2) end
		Bouton("med_" .. m.id, cx + 18, my + mh - 18 - 44, mw - 36, 44, "Remettre", "verre", actif and not enAbsents, remettre,
			{ sid = choisi.sid, genre = "medaille", medaille = m.id }, 15)
	end

	local r = M.retourCer
	local msg, cm, am
	if r and RealTime() - r.t < 6 then msg, cm, am = r.message, r.ok and VIF or D.ROUGE_CLAIR, 255
	elseif raison then msg, cm, am = raison, TH.texte, D.T2 end
	if msg then T(Tronq(msg, "fort", 14, wd - 48), "fort", 14, xd + wd / 2, CY + CH - 26, cm, 1, am) end
end



local PIEDS = {
	carriere = "Le temps compte seulement en service, jamais quand tu es AFK.",
	avis = "Un avis tombe seul au bout de 10 min. Le geôlier coche le motif d'avance.",
	ceremonie = "Chaque agent présent 3 min gagne 15 min de service.",
}

local function abandonnerAppel(id)
	envoyer("APPEL_ABANDONNER", { id = id })
	M.abandon = RealTime()
end

local function pied()
	local yb = HF - 24

	local id = (M.demo and M.demo.mission) or K.Mission
	local appel = id and ((M.demo and M.demo.appel) or (K.Appels and K.Appels[id]))
	if appel and not (M.abandon and RealTime() - M.abandon < 2) then
		local p = LocalPlayer()
		local pos = appel.pos
		if istable(pos) and not isvector(pos) and tonumber(pos.x) then pos = Vector(pos.x, pos.y, pos.z or 0) end
		local dist = (isvector(pos) and IsValid(p)) and (", " .. K.Distance(p:GetPos():Distance(pos))) or ""
		local txt = "Tu es sur l'appel de " .. (appel.nom or "quelqu'un") .. dist .. "."
		local bw, by = 120, HF - 44
		local wt = L(txt, "fort", 13.5)
		local x0 = (LF - wt - 14 - bw) / 2
		Img("disque", x0 - 14, by + 11.5, 7, 7, VIF, 1)
		T(txt, "fort", 13.5, x0, milieu(by, 30, 13.5, "fort"), TH.texte, 0, D.T1)
		Bouton("abandon", x0 + wt + 14, by, bw, 30, "Abandonner", "verre", true, abandonnerAppel, id, 13)
		return
	end
	local txt = PIEDS[M.onglet]
	if M.onglet == "unite" then
		local m = metier()
		txt = m == "gipn" and "La spécialité se choisit à la prise de service, au commissariat ou à un véhicule du GIGN."
			or (m == "policier" and "Le GIGN et la BAC se rejoignent depuis le F4, au bon grade." or nil)
	end
	if txt then T(txt, "moyen", 13.5, LF / 2, yb, TH.texte, 1, D.T3) end
end





M.Outils = {
	T = T, L = L, Label = Label, Tronq = Tronq, milieu = milieu, Panneau = Panneau, Boite = Boite, Filet = Filet,
	Icone = Icone, Img = Img, Bouton = Bouton, champ = champ, creerChamp = creerChamp, placeholder = placeholder,
	debutListe = debutListe, finListe = finListe, zoneListe = zoneListe, ex = ex, ey = ey, px = px, CY = CY, CH = CH,
	kk = function() return KK end, theme = function() return TH end, vif = function() return VIF end,
	demo = function() return M.demo end, survol = function(id) return Z:Survol(id) end,
	appui = function(id) return Z:Appui(id) end,
	zoneEcran = function(id, x, y, w, h, action, arg) Z:Ajouter(id, x, y, w, h, action, arg) end,
}
local function exclusion(maint) if K.Exclusion and K.Exclusion.DessinerOnglet then K.Exclusion.DessinerOnglet(M.Outils, maint) end end

local DESSINS = { carriere = carriere, unite = unite, avis = avis, reglages = reglages, ceremonie = ceremoniePanneau,
	exclusion = exclusion }

local function essai(fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok then
		render.SetScissorRect(0, 0, 0, 0, false)
		D.FinMasque()
		if not M.erreurDite then
			M.erreurDite = true
			ErrorNoHalt("[Kaven Gendarmerie] menu F2 : " .. tostring(err) .. "\n")
		end
	end
end

local function peindre(self, w, h)
	local maint = RealTime()
	local k = math.min(w / 1920, h / 1080)

	local t, glisse
	if M.fermeture then
		local f = math.Clamp((maint - M.fermeture) / 0.2, 0, 1)
		if f >= 1 then M.Detruire() return end
		t, glisse = 1 - f * f, 8 * f
	else
		t = D.Sortie((maint - M.t0) / 0.28)
		glisse = 14 * (1 - t)
	end
	local ouv = maint - M.t0
	D.k, D.Fondu = k, 1

	local Menus = KAVEN and KAVEN.Menus
	if Menus and Menus.Fond then Menus.Fond(w, h, t, D.FlouMonde, M.Ouvert) else D.FlouMonde(w, h, t) end
	surface.SetDrawColor(VOILE.r, VOILE.g, VOILE.b, 0.36 * 255 * t)
	surface.DrawRect(0, 0, w, h)
	D.Fondu = t
	D.PoserTheme(TH)
	D.Image("vignette", -w * 0.1, -h * 0.1, w * 1.2, h * 1.2, VOILE, 0.55)
	KK = k
	X0 = math.floor((w - LF * k) / 2)
	Y0 = math.floor((h - HF * k) / 2 + glisse * k)
	Z:Debut()
	nAires = 0
	M.fondu = t
	D.Fenetre(ex(0), ey(0), px(LF), px(HF), TH, 28)
	essai(entete, t)

	local l = onglets()
	local trouve = false
	for _, cle in ipairs(l) do if cle == M.onglet then trouve = true end end
	if not trouve then M.onglet, M.tOnglet = "carriere", maint end
	local ft = D.Sortie((maint - (M.tOnglet or 0)) / 0.16)
	D.Fondu = t * ft
	M.fondu = t * ft
	local y0 = Y0
	Y0 = Y0 + math.floor((1 - ft) * 8 * k)
	essai(DESSINS[M.onglet] or carriere, maint, ouv)
	Y0 = y0
	D.Fondu = t
	essai(pied)
	cacherChampsNonVus()
	D.Fondu = 1
	if not M.fermeture then Z:Fin(self) end
end

function M.Onglet(cle)
	if M.onglet == cle then return end
	M.onglet, M.tOnglet = cle, RealTime()
	M.capture, M.medChoisie, M.finBac = false, nil, nil
	if cle == "avis" then
		AV.demande = 0
	elseif cle == "ceremonie" and not M.demo and K.DemanderCeremonie then
		K.DemanderCeremonie()
	end
end

function M.Ouvert() return IsValid(M.panel) and not M.fermeture end

function M.Ouvrir(onglet, demo)
	if IsValid(M.panel) then M.panel:Remove() end
	for cle, c in pairs(champs) do
		if IsValid(c) then c:Remove() end
		champs[cle] = nil
	end
	M.demo = demo

	local Menus = KAVEN and KAVEN.Menus
	if Menus then
		if isfunction(Menus.Enregistrer) then Menus.Enregistrer("police_menu", M.Ouvert, M.Fermer) end
		if isfunction(Menus.FermerAutres) then Menus.FermerAutres("police_menu") end
	end
	if K.PageOuverte and K.PageOuverte() and K.FermerPage then K.FermerPage() end
	local m = metier()
	TH = themeDu(estPSIG() and "psig" or m)
	VIF = VIFS[TH.cle] or VIFS.gendarmerie
	COUL_CHAMP.r, COUL_CHAMP.g, COUL_CHAMP.b = D.LUT[TH.texte.r], D.LUT[TH.texte.g], D.LUT[TH.texte.b]
	COUL_CURSEUR.r, COUL_CURSEUR.g, COUL_CURSEUR.b = COUL_CHAMP.r, COUL_CHAMP.g, COUL_CHAMP.b
	M.onglet = onglet or M.onglet or "carriere"
	if M.onglet == "ceremonie" and not ceremonieVisible() then M.onglet = "carriere" end
	M.t0, M.tOnglet, M.fermeture = RealTime(), 0, nil
	M.capture, M.medChoisie, M.finBac, M.retourReglage, M.erreurDite = false, nil, nil, nil, nil
	AV.retour, AV.demande = nil, 0
	for id in pairs(defilCible) do defilCible[id], defilVu[id] = nil, nil end
	local p = vgui.Create("EditablePanel")
	p:SetPos(0, 0)
	p:SetSize(ScrW(), ScrH())
	p:MakePopup()
	p:SetKeyboardInputEnabled(true)
	p.Paint = peindre
	p.OnMousePressed = function(self, code)
		if M.fermeture then return end

		if M.capture and code ~= MOUSE_LEFT then poserTouche(code) return end
		if code ~= MOUSE_LEFT then return end
		local f = vgui.GetKeyboardFocus()
		if IsValid(f) and f ~= self then f:KillFocus() self:RequestFocus() end
		Z:Clic()
	end
	p.OnMouseWheeled = function(self, delta)
		local mx, my = gui.MousePos()
		for i = 1, nAires do
			local a = aires[i]
			if mx >= a.x and mx <= a.x + a.w and my >= a.y and my <= a.y + a.h then
				defilCible[a.id] = math.Clamp((defilCible[a.id] or 0) - delta * 46, 0, a.max)
				return true
			end
		end
	end
	p.OnKeyCodePressed = function(self, code)
		if M.fermeture then return end
		if M.capture then
			if code == KEY_ESCAPE then M.capture = false return end
			poserTouche(code)
			return
		end
		local codeMenu = (K.ToucheMenuCode and K.ToucheMenuCode()) or KEY_F2
		if code == KEY_ESCAPE or code == codeMenu then M.Fermer() end
	end
	M.panel = p
	creerChamp("recherche", 24, function(v) AV.recherche = v end)
	creerChamp("detail", A.DetailMax or 60, function(v) AV.detail = v end)
	creerChamp("psig_motif", C().PSIG and C().PSIG.demande and C().PSIG.demande.motifMax or 80, function(v) PS.motif = v end)
	if IsValid(champs.psig_motif) then champs.psig_motif:SetText(PS.motif or "") end
	if IsValid(champs.recherche) then champs.recherche:SetText(AV.recherche or "") end
	if IsValid(champs.detail) then champs.detail:SetText(AV.detail or "") end
	D.Son("ouvrir")


	envoyer("ETAT_DEMANDE", {})
	envoyer("MENU_DEMANDER", {})
	envoyer("AVIS_DEMANDER", {})
	if m == "commissaire" and not M.demo and K.DemanderCeremonie then K.DemanderCeremonie() end
end

function M.Fermer()
	if not IsValid(M.panel) or M.fermeture then return end
	M.fermeture = RealTime()
	M.capture = false
	for _, c in pairs(champs) do if IsValid(c) and c:HasFocus() then c:KillFocus() end end
	M.panel:SetMouseInputEnabled(false)
	M.panel:SetKeyboardInputEnabled(false)
	D.Son("fermer")
end

function M.Detruire()
	if IsValid(M.panel) then M.panel:Remove() end
	for cle, c in pairs(champs) do
		if IsValid(c) then c:Remove() end
		champs[cle] = nil
	end
	M.panel, M.fermeture, M.demo = nil, nil, nil
	D.Fondu, D.k = 1, math.min(ScrW() / 1920, ScrH() / 1080)
end


function K.OuvrirMenu(onglet)
	if M.Ouvert() then M.Fermer() return true end
	local m = K.Moi
	if not (m and m.service) then return false end
	M.Ouvrir(isstring(onglet) and NOMS_ONGLETS[onglet] and onglet or nil)
	return true
end
K.MenuOuvert = M.Ouvert




hook.Add("Think", "KvnPolice_MenuF2", function()
	if not M.panel or M.fermeture then return end
	local p = LocalPlayer()
	if not IsValid(p) or not p:Alive() or gui.IsGameUIVisible() then M.Fermer() return end
	if not M.demo and not (K.Moi and K.Moi.service) then M.Fermer() end
end)


hook.Add("OnPauseMenuShow", "KvnPolice_MenuF2", function()
	if M.Ouvert() then
		if M.capture then M.capture = false else M.Fermer() end
		return false
	end
end)


hook.Add("HUDShouldDraw", "KvnPolice_MenuF2", function(nom)
	if nom == "KvnPolice" and M.panel then return false end
end)

hook.Add("KvnPolice_CeremonieRetour", "KvnPolice_MenuF2", function(t)
	if istable(t) and isstring(t.message) then M.retourCer = { ok = t.ok == true, message = t.message, t = RealTime() } end
end)



local function recepteur(nom, f)
	local op = OPde(nom)
	if not op then return end
	K.Recevoir = K.Recevoir or {}
	K.Recevoir[op] = function(t)
		local ok, err = pcall(f, istable(t) and t or {})
		if not ok then ErrorNoHalt("[Kaven Gendarmerie] menu F2, réception " .. nom .. " : " .. tostring(err) .. "\n") end
	end
end


recepteur("MENU", function(t) M.serveur = t end)


recepteur("PSIG_RETOUR", function(t)
	PS.retour = { ok = t.ok == true, message = isstring(t.message) and t.message or (t.ok and "Demande envoyée." or "Refusé."),
		t = RealTime() }
	PS.envoye = nil
	if tonumber(t.prochaine) then PS.prochaine = tonumber(t.prochaine) end
	if t.ok then
		PS.motif = ""
		if IsValid(champs.psig_motif) then champs.psig_motif:SetText("") end
	end
	D.Son(t.ok and "ok" or "erreur")
end)



recepteur("AVIS_LISTE", function(t)
	A.Liste = istable(t.avis) and t.avis or {}
	A.Duree = tonumber(t.duree) or 600
	hook.Run("KvnPolice_Avis", A.Liste)
end)
recepteur("AVIS_JOUEURS", function(t)
	AV.joueurs = istable(t.joueurs) and t.joueurs or {}
end)
recepteur("AVIS_RETOUR", function(t)
	AV.retour = { ok = t.ok == true, message = isstring(t.message) and t.message or (t.ok and "C'est fait." or "Refusé."),
		t = RealTime() }
	AV.envoye = nil
	if t.ok and t.action == "lancer" then
		AV.cible, AV.motif, AV.detail = nil, nil, ""
		if IsValid(champs.detail) then champs.detail:SetText("") end
	end
	D.Son(t.ok and "ok" or "erreur")
end)



local POLICES = { { "titre", 20 }, { "fort", 14 }, { "gras", 15.5 }, { "fort", 13 }, { "titre", 12 }, { "titre", 30 },
	{ "titre", 24 }, { "moyen", 14 }, { "gras", 17 }, { "titre", 14 }, { "moyen", 13.5 }, { "fort", 12.5 },
	{ "moyen", 13 }, { "gras", 16.5 }, { "gras", 15 }, { "fort", 11.5 }, { "titre", 13 }, { "fort", 12 },
	{ "titre", 11.5 }, { "titre", 10.5 }, { "gras", 16 }, { "gras", 18 }, { "fort", 14.5 }, { "moyen", 15 },
	{ "moyen", 12.5 }, { "gras", 19 }, { "moyen", 14.5 }, { "titre", 26 }, { "titre", 28 } }
hook.Add("KvnPolice_Etat", "KvnPolice_MenuPolices", function(t)
	if M.polices or not (istable(t) and t.service) then return end
	M.polices = true

	D.ChaufferImages()
	local i = 0
	timer.Create("KvnPolice_MenuPolices", 0.05, #POLICES, function()
		i = i + 1
		local f = POLICES[i]
		if f then D.Chauffer(D.Police(f[1], f[2])) end
	end)
end)




P.Demos = P.Demos or {}
P.Demos.menu = function(args)
	args = args or {}
	local onglet = NOMS_ONGLETS[args[1] or ""] and args[1] or "carriere"
	local m = ({ policier = true, gipn = true, bac = true, commissaire = true })[args[2] or ""] and args[2] or "policier"
	local t = maintenant()
	local g = m == "bac" and 5 or (m == "gipn" and 6 or (m == "commissaire" and 7 or 4))
	local sec = ({ 0, 5400, 16200, 9 * 3600, 15 * 3600, 30 * 3600, 60 * 3600, 110 * 3600, 180 * 3600, 300 * 3600 })[g] + 4 * 3600 + 1260
	local d = {
		moi = {
			service = { metier = m, branche = m == "gipn" and "assaut" or nil, debut = t - 140 },
			grade = g, secondes = sec, recu = RealTime(), prochain = defGrade(g + 1).seuil,
			stats = { arrestations = 14, appels = 9, braquages = 2, amendes = 31, ceremonies = 1 },
			medailles = { arrestation_1 = t - 6 * 86400, arrestation_10 = t - 2 * 86400, braquage_1 = t - 86400,
				ceremonie_1 = t - 3 * 86400 },
			raidListe = false, listeBlanche = m == "commissaire",
			bac = m == "bac" and { prenom = "Karim", nom = "Benali" } or nil,
			kit = { "kvn_menottes", "dsr_taser", "stunstick", "kvn_carnet", "kvn_police_radar" },
			places = { gipn = { prises = 3, max = 5 }, bac = { prises = 1, max = 2 } },
		},
		effectif = {
			{ e = 1, nom = "Julien Martin", grade = 4, metier = "policier" }, { e = 2, nom = "Paul Morel", grade = 8, metier = "commissaire" },
			{ e = 3, nom = "Marc Lefèvre", grade = 6, metier = "gipn", branche = "assaut" },
			{ e = 4, nom = "Sofia Roux", grade = 5, metier = "gipn", branche = "medecin" },
			{ e = 5, nom = "Karim Benali", grade = 5, metier = "bac", bac = true },
			{ e = 6, nom = "Léa Dubois", grade = 2, metier = "policier" }, { e = 7, nom = "Hugo Lambert", grade = 3, metier = "policier" },
		},
		serveur = {
			note = { texte = "Contrôles renforcés autour de la banque jusqu'à minuit. Deux patrouilles minimum au centre.",
				auteur = "Paul Morel", t = t - 5400 },
			agenda = "Couvre-feu à 23 h dans le quartier de la gare.",
			gipn = { branches = { assaut = { libres = 1, prisPar = { "Marc Lefèvre" } }, tireur = { libres = 1, prisPar = {} },
				brecheur = { libres = 0, prisPar = { "Yanis Roux" } }, medecin = { libres = 0, prisPar = { "Sofia Roux" } } } },
		},
		avis = {
			{ e = 3, nom = "Kevin Durand", motif = "Braquage (devant la banque, veste rouge)", par = "le Central", fin = t + 432 },
			{ e = 5, nom = "Yanis Roux", motif = "Tirs en ville", par = "Brigadier Julien Martin", fin = t + 160 },
		},
		joueurs = {
			{ e = 7, nom = "Nina Morel", metier = "Citoyen", f = true },
			{ e = 8, nom = "Enzo Garcia", metier = "Mafieux" },
			{ e = 9, nom = "Tom Leroy", metier = "Mineur" },
			{ e = 3, nom = "Kevin Durand", metier = "Citoyen", etat = "recherche" },
			{ e = 10, nom = "Sarah Benali", metier = "Journaliste", f = true },
			{ e = 11, nom = "Mathis Fontaine", metier = "Dealer" },
			{ e = 12, nom = "Inès Girard", metier = "Médecin", f = true },
		},
		ceremonie = { id = 4, lieu = "briefing", nom = "Salle de briefing", sous = "commissariat, 1er étage",
			pos = Vector(0, 0, 0), debut = t - 200, fin = t + 700, par = "Paul Morel" },
		presents = {
			{ sid = "1", e = 1, nom = "Julien Martin", grade = 4, metier = "policier", compte = 200 },
			{ sid = "6", e = 6, nom = "Léa Dubois", grade = 2, metier = "policier", compte = 95 },
			{ sid = "3", e = 3, nom = "Marc Lefèvre", grade = 6, metier = "gipn", branche = "assaut", compte = 240 },
		},
		absents = {
			{ sid = "21", nom = "Hugo Lambert", grade = 7, du = true },
			{ sid = "22", nom = "Clara Petit", grade = 9, du = true, enLigne = true },
			{ sid = "23", nom = "Nathan Blanc", grade = 3, enLigne = true, metier = "policier" },
		},
	}
	M.Ouvrir(onglet, d)
	return M
end

