-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_armurerie.lua



















if SERVER then return end

KvnPolice = KvnPolice or {}
KvnPolice.Armurerie = KvnPolice.Armurerie or {}
local AR = KvnPolice.Armurerie
AR.Menu = AR.Menu or {}
local M = AR.Menu

local D
local LF, HF = 1200, 720
local ONGLETS = { { id = "armes", nom = "Armes" }, { id = "munitions", nom = "Munitions" },
	{ id = "grenades", nom = "Grenades", raid = true }, { id = "accessoires", nom = "Accessoires" } }
local NBSP = "\194\160"
local VOILE = Color(3, 6, 12)
local Z




local X0, Y0, K = 0, 0, 1
local function ex(u) return X0 + u * K end
local function ey(u) return Y0 + u * K end
local function px(u) return u * K end

local function T(texte, fam, css, x, haut, c, align, a, lh)
	return D.TexteHaut(texte, fam, css, ex(x), ey(haut), c or D.T.texte, align, a, lh) / K
end
local function L(texte, fam, css) return D.Largeur(texte, fam, css) / K end
local function Cap(texte, css, x, haut, c, a, align)
	return D.Capitales(texte, css, ex(x), D.Base(ey(haut), css, "titre"), c or D.T.texte, 0.08, align, a) / K
end
local function Verre(x, y, w, h, r, aFond, aFilet, teinte) D.Verre(ex(x), ey(y), px(w), px(h), r, aFond, aFilet, teinte) end
local function Boite(x, y, w, h, r, c, a) D.Boite(ex(x), ey(y), px(w), px(h), r, c, a) end
local function Filet(x, y, w, h, r, c, a) D.Filet(ex(x), ey(y), px(w), px(h), r, c, a) end
local function Icone(nom, x, y, d, c, a) D.Icone(nom, ex(x), ey(y), px(d), c, a) end
local function Zone(id, x, y, w, h, action, arg) Z:Ajouter(id, ex(x), ey(y), px(w), px(h), action, arg) end
local function Bouton(id, x, y, w, h, texte, style, actif, action, arg, css)
	return D.Bouton(Z, id, ex(x), ey(y), px(w), px(h), texte, D.T, style, actif, action, arg, css)
end



local function moi() return KvnPolice.Moi or {} end
local function cfg() return KvnPolice.Config or {} end

local function infoGrade(g)
	local l = cfg().Grades or {}
	return l[math.Clamp(math.floor(tonumber(g) or 1), 1, math.max(1, #l))] or { nom = "Grade " .. tostring(g), seuil = 0 }
end


local function secondes()
	local m = moi()
	local s = tonumber(m.secondes) or 0
	if m.service and m.recu then s = s + math.min(90, RealTime() - m.recu) end
	return s
end

local function nomUnite(d)
	local C = cfg()
	local nom = (C.NomsMetiers or {})[d.metier] or "Gendarmerie"
	if d.metier == "gipn" and d.branche then
		local b = C.Branches and C.Branches[d.branche]
		if b and b.nom then nom = nom .. " · " .. b.nom end
	end
	if d.metier ~= "commissaire" then nom = nom .. " · " .. infoGrade(d.grade).nom end
	return nom
end





local chiffres = {}
local function chiffresDe(classe)
	local c = chiffres[classe]
	if c ~= nil then return c or nil end
	local A = KAVEN and KAVEN.Armes
	local d = A and A.Degats and A.Degats[classe]
	local st = weapons.Get(classe)
	if not (d and st) then chiffres[classe] = false return nil end
	local plombs = tonumber(st.Num) or 1
	c = { degats = math.floor(d[1] * plombs + 0.5), plombs = plombs, cadence = tonumber(st.RPM) or 0,
		portee = math.floor((d[3] or 0) * 0.0254 + 0.5) }
	chiffres[classe] = c
	return c
end




local apercus = {}

local function poserApercu(classe)
	local m = apercus[classe]
	if m ~= nil then return m or nil end
	local st = weapons.Get(classe)
	local mdl = st and (st.WorldModelMirror or st.ViewModel)
	if not (isstring(mdl) and mdl ~= "" and util.IsValidModel(mdl)) then apercus[classe] = false return nil end
	local ent = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
	if not IsValid(ent) then apercus[classe] = false return nil end
	ent:SetNoDraw(true)
	if isstring(st.DefaultBodygroups) and st.DefaultBodygroups ~= "" then ent:SetBodyGroups(st.DefaultBodygroups) end

	local source = st.Animations and st.Animations.idle and st.Animations.idle.Source or "idle"
	if istable(source) then source = source[1] end
	local seq = isnumber(source) and source or ent:LookupSequence(tostring(source))
	if not seq or seq < 0 then seq = ent:LookupSequence("idle") end
	if seq and seq >= 0 then ent:ResetSequence(seq) end
	ent:SetCycle(0)


	local cp = (st.CustomizePos or Vector(20, 32, 4)) + (st.CustomizeSnapshotPos or Vector(0, 0, 0))
	local ca = (st.CustomizeAng or Angle(90, 0, 0)) + (st.CustomizeSnapshotAng or Angle(0, 0, 0))
	local pos = Vector(cp.y, -cp.x, 1 + cp.z)
	local ang = Angle(0, 0, 0)
	ang:RotateAroundAxis(Vector(0, 0, 1), ca.p)
	ang:RotateAroundAxis(Vector(0, -1, 0), ca.y)
	ang:RotateAroundAxis(Vector(1, 0, 0), ca.r)
	ent:SetPos(pos)
	ent:SetAngles(ang)
	m = { ent = ent, pos = pos, ang = ang, fov = tonumber(st.CustomizeSnapshotFOV) or 60 }
	apercus[classe] = m
	return m
end

local function viderApercus()
	for _, m in pairs(apercus) do
		if m and IsValid(m.ent) then m.ent:Remove() end
	end
	apercus = {}
end

local icones = {}
local function iconeArc9(classe)
	local m = icones[classe]
	if m == nil then
		m = Material("entities/" .. classe .. ".png", "smooth")
		if not m or m:IsError() then m = false end
		icones[classe] = m
	end
	return m or nil
end



local ORIGINE, ANGLE0, VLUM = Vector(0, 0, 0), Angle(0, 0, 0), Vector(0.62, -0.42, -0.66)
local LUMIERE_CLE = { { type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1.6, 1.55, 1.5), dir = VLUM:GetNormalized() } }
local camPos = Vector()



local function dessinerArme(classe, x, y, w, h, zoom, a, dx, dy, sombre)
	local m = poserApercu(classe)
	if not m then
		local ic = iconeArc9(classe)
		if ic then
			surface.SetMaterial(ic)
			D.Couleur(D.T.texte, (a or 1) * (sombre and 110 or 230))
			local d = math.min(w * 0.8, h * 1.05)
			surface.DrawTexturedRectRotated(x + w / 2, y + h / 2, d, d, 45)
		end
		return false
	end
	local lu = D.T.lueur
	camPos:SetUnpacked(0, -(dx or 0), dy or 0)
	cam.Start3D(camPos, ANGLE0, m.fov * (zoom or 1), math.floor(x), math.floor(y), math.ceil(w), math.ceil(h), 1, 512)
		render.SuppressEngineLighting(true)
		render.SetLightingOrigin(m.pos)
		render.ResetModelLighting(0.16, 0.17, 0.19)
		render.SetModelLighting(BOX_BACK, 0.62, 0.64, 0.68)
		render.SetModelLighting(BOX_TOP, 0.95, 0.95, 0.97)
		render.SetModelLighting(BOX_BOTTOM, 0.08, 0.08, 0.1)
		render.SetModelLighting(BOX_LEFT, lu.r / 255 * 0.5, lu.g / 255 * 0.5, lu.b / 255 * 0.5)
		render.SetModelLighting(BOX_RIGHT, 0.22, 0.23, 0.26)
		render.SetLocalModelLights(LUMIERE_CLE)
		if sombre then render.SetColorModulation(0.38, 0.4, 0.44) else render.SetColorModulation(1, 1, 1) end
		render.SetBlend((a or 1) * D.Fondu)
		m.ent:DrawModel()
		render.SetBlend(1)
		render.SetColorModulation(1, 1, 1)
		render.SetLocalModelLights()
		render.SuppressEngineLighting(false)
	cam.End3D()
	return true
end
AR.DessinerArme = dessinerArme




local function etat() return M.d or {} end

local function egalSelection(a, b)
	for _, place in ipairs(AR.Emplacements) do
		if (a[place] or AR.Vide) ~= (b[place] or AR.Vide) then return false end
	end
	return true
end

local function contient(l, v)
	for _, x in ipairs(l or {}) do if x == v then return true end end
	return false
end

local function envoyer(op, t) if KvnPolice.Envoyer and op then KvnPolice.Envoyer(op, t or {}) end end

local function toast(texte, ok)
	if not texte or texte == "" then return end
	M.toast = { texte = texte, ok = ok, t = RealTime() }
	if D then D.Son(ok and "ok" or "erreur") end
end

local function choisir(arg)
	local place, classe = arg[1], arg[2]
	M.choix[place] = classe
	if classe ~= AR.Vide then M.vitrine = classe end
end

local function prendre()
	if M.attente and RealTime() < M.attente then return end
	M.attente = RealTime() + 1.5
	envoyer(KvnPolice.OP.ARM_CHOISIR, { poing = M.choix.poing, pm = M.choix.pm, fusil = M.choix.fusil })
end

local function recharger()
	if M.attente and RealTime() < M.attente then return end
	M.attente = RealTime() + 1
	envoyer(KvnPolice.OP.ARM_MUNITIONS)
end

local function grenades()
	if M.attente and RealTime() < M.attente then return end
	M.attente = RealTime() + 1
	envoyer(KvnPolice.OP.ARM_GRENADES)
end



local function ongletsVisibles()
	local l = {}
	for _, o in ipairs(ONGLETS) do
		if not o.raid or etat().grenades then l[#l + 1] = o end
	end
	return l
end

function M.Onglet(id)
	if M.onglet == id then return end
	M.onglet, M.tOnglet = id, RealTime()
end

local function entete()
	local d = etat()
	D.Embleme(D.T.cle, ex(30), ey(18), px(50))
	Cap("Armurerie", 21, 94, 19)

	local liste = ongletsVisibles()
	local total, larg = 8, M.largeursOnglets
	for i, o in ipairs(liste) do
		larg[i] = L(o.nom, "gras", 15.5) + 36
		total = total + larg[i] + (i > 1 and 4 or 0)
	end
	local x = LF / 2 - total / 2 + 60
	T(D.Tronquer(nomUnite(d), "fort", 14, px(x - 24 - 95)), "fort", 14, 95, 46, nil, 0, D.T2)
	Verre(x, 23, total, 40, 20, 8, 26)
	x = x + 4
	for i, o in ipairs(liste) do
		local w = larg[i]
		local actif = M.onglet == o.id
		local s = Z:Survol("onglet_" .. o.id)
		if actif then
			Verre(x, 27, w, 32, 16, 30, 70)
		elseif s > 0.01 then
			Verre(x, 27, w, 32, 16, 14 * s, 36 * s)
		end
		T(o.nom, "gras", 15.5, x + w / 2, 27, nil, 1, actif and 255 or (D.T2 + (235 - D.T2) * s), 32)
		Zone("onglet_" .. o.id, x, 27, w, 32, M.Onglet, o.id)
		x = x + w + 4
	end

	local wf = L("pour fermer", "fort", 13)
	T("pour fermer", "fort", 13, LF - 78, 34, nil, 2, D.T3)
	local wk = D.LargeurTouche("Échap", 12, 24) / K
	D.Touche("Échap", ex(LF - 78 - wf - 6 - wk), ey(31), 12, 24)
	local s = Z:Survol("fermer")
	Verre(LF - 66, 23, 40, 40, 20, 10 + 16 * s, 30 + 30 * s)
	draw.NoTexture()
	D.Couleur(D.T.texte, D.T2 + (240 - D.T2) * s)
	surface.DrawTexturedRectRotated(ex(LF - 46), ey(43), px(14), math.max(1, px(2)), 45)
	surface.DrawTexturedRectRotated(ex(LF - 46), ey(43), px(14), math.max(1, px(2)), -45)
	Zone("fermer", LF - 66, 23, 40, 40, M.Fermer)
	D.Rect(ex(0), ey(85), px(LF), 1, D.T.filet, 16)
end




local function vitrine(maintenant)
	local d = etat()
	local classe = M.survolArme or M.vitrine
	if not classe then
		for _, place in ipairs(AR.Emplacements) do
			if M.choix[place] and M.choix[place] ~= AR.Vide then classe = M.choix[place] break end
		end
	end
	local x, y, w, h = 28, 110, 430, 574
	Verre(x, y, w, h, 22, 9, 30)
	D.Masque(ex(x), ey(y), px(w), px(h), 22)
	D.Lueur(ex(x + w / 2), ey(y + 150), px(560), px(300), D.T.lueur, 46)
	D.Degrade(ex(x), ey(y + 236), px(w), px(80), D.T.fond, 120, true, true)
	D.FinMasque()
	if not classe then
		Icone("fusil", x + w / 2 - 32, y + 110, 64, nil, D.T3)
		T("Aucune arme choisie", "gras", 18, x + w / 2, y + 196, nil, 1, D.T2)
		T("Choisis à droite ce que tu emportes.", "moyen", 14, x + w / 2, y + 224, nil, 1, D.T3)
		return
	end

	local mx, my = gui.MousePos()
	M.px = D.Vers(M.px or 0, ((mx - ScrW() / 2) / ScrW()) * 2.2, 6, Z.dt)
	M.py = D.Vers(M.py or 0, ((my - ScrH() / 2) / ScrH()) * 1.2, 6, Z.dt)
	if M.vitrineVue ~= classe then M.vitrineVue, M.vitrineT = classe, maintenant end
	local apparition = D.Sortie((maintenant - (M.vitrineT or 0)) / 0.3)
	dessinerArme(classe, ex(x + 10), ey(y + 18 + (1 - apparition) * 8), px(w - 20), px(250), 0.92, apparition, M.px, -M.py)

	local yy = y + 290
	local nom = AR.NomArme(classe)
	T(D.Tronquer(nom, "titre", 34, px(w - 56)), "titre", 34, x + 28, yy)
	T(AR.GenreArme(classe), "fort", 15, x + 30, yy + 44, nil, 0, D.T2)
	local c = chiffresDe(AR.ClasseReelle(classe))
	if c then
		local lignes = {
			{ "Dégâts", c.plombs > 1 and (c.plombs .. NBSP .. "×" .. NBSP .. math.floor(c.degats / c.plombs + 0.5)) or tostring(c.degats), math.min(1, c.degats / 130) },
			{ "Cadence", c.cadence .. NBSP .. "coups/min", math.min(1, c.cadence / 900) },
			{ "Pleins dégâts jusqu'à", c.portee .. NBSP .. "m", math.min(1, c.portee / 30) },
		}
		for i, l in ipairs(lignes) do
			local ly = yy + 82 + (i - 1) * 40
			T(l[1], "moyen", 13.5, x + 30, ly, nil, 0, D.T2)
			T(l[2], "gras", 13.5, x + w - 30, ly, nil, 2)
			D.Barre(ex(x + 30), ey(ly + 22), px(w - 60), px(5), l[3] * apparition, D.T.accent, 230, 20, true)
		end
	end

	local info = M.infos[classe]
	if info then
		local fy = y + h - 46
		D.Rect(ex(x + 28), ey(fy - 12), px(w - 56), 1, D.T.filet, 14)
		if d.metier == "commissaire" then
			Icone("coche", x + 28, fy, 18, D.T.accent, 255)
			T("Toute l'armurerie t'est ouverte.", "fort", 14, x + 54, fy - 1, nil, 0, D.T2)
		elseif info.verrou then
			Icone("cadenas", x + 28, fy, 18, nil, D.T2)
			T("Au grade " .. infoGrade(info.grade).nom, "fort", 14, x + 54, fy - 1, nil, 0, D.T2)
		else
			Icone("coche", x + 28, fy, 18, D.T.accent, 255)
			local texte = info.grade and info.grade > 1 and ("Débloquée au grade " .. infoGrade(info.grade).nom) or "Arme de dotation"
			T(texte, "fort", 14, x + 54, fy - 1, nil, 0, D.T2)
		end
	end
end


local ids, args = {}, {}



local COURTS = { [1] = "Gendarme adjoint", [3] = "Mdl-chef" }
local function texteVerrou(grade, largeur)
	local info = infoGrade(grade)
	for _, t in ipairs({ info.nom, COURTS[grade], info.court }) do
		if isstring(t) and t ~= "" then
			local css = D.Ajuster(t, "moyen", 12, largeur, 10)
			if D.Largeur(t, "moyen", css) <= largeur then return t, css end
		end
	end
	return tostring(info.court or grade), 10
end

local function carte(place, classe, x, y, w, h, verrou, grade)
	local cle = place .. classe
	local id = ids[cle]
	if not id then
		id = "carte_" .. place .. "_" .. classe
		ids[cle], args[cle] = id, { place, classe }
	end
	local choisi = (M.choix[place] or AR.Vide) == classe
	local porte = (etat().selection or {})[place] == classe
	local s = Z:Survol(id)
	local sel = M.anim[id] or 0
	sel = D.Vers(sel, choisi and 1 or 0, 14, Z.dt)
	M.anim[id] = sel
	local a = verrou and 0.46 or 1
	if classe ~= AR.Vide then

		local mx, my = gui.MousePos()
		if s > 0.01 or (verrou and mx >= ex(x) and mx <= ex(x + w) and my >= ey(y) and my <= ey(y + h)) then M.survolArme = classe end
	end

	Verre(x, y, w, h, 16, (10 + 10 * s) * a, (30 + 26 * s) * a)
	if sel > 0.01 then
		D.Masque(ex(x), ey(y), px(w), px(h), 16)
		D.Lueur(ex(x + w / 2), ey(y + h + 10), px(w * 1.5), px(h * 1.3), D.T.lueur, 70 * sel)
		D.FinMasque()
		Filet(x, y, w, h, 16, D.T.accent, 150 * sel)
	end
	if classe == AR.Vide then
		Icone("moins", x + w / 2 - 14, y + 30, 28, nil, (D.T3 + 60 * sel) / 255 * a)
		T("Vide", "gras", 14.5, x + w / 2, y + h - 44, nil, 1, (D.T2 + 87 * sel) * a)
		T("Laisser vide", "moyen", 12, x + w / 2, y + h - 24, nil, 1, D.T3 * a)
	else
		dessinerArme(classe, ex(x + 6), ey(y + 6), px(w - 12), px(h - 56), 1.0, 1, nil, nil, verrou)
		local nom = D.Tronquer(AR.NomArme(classe), "gras", 14.5, px(w - 20))
		T(nom, "gras", 14.5, x + w / 2, y + h - 44, nil, 1, 255 * a)
		if verrou then
			local texte, css = texteVerrou(grade, px(w - 36))
			local wt = L(texte, "moyen", css)
			Icone("cadenas", x + w / 2 - wt / 2 - 9, y + h - 23, 13, nil, D.T2 / 255 * a)
			T(texte, "moyen", css, x + w / 2 + 9, y + h - 24, nil, 1, D.T2 * a)
		else
			T(D.Tronquer(AR.GenreArme(classe), "moyen", 12, px(w - 20)), "moyen", 12, x + w / 2, y + h - 24, nil, 1, D.T3)
		end
	end

	if porte and classe ~= AR.Vide then Cap("En main", 10, x + 12, y + 10, D.T.accent, 230 * a) end
	if not verrou then Zone(id, x, y, w, h, choisir, args[cle]) end
end

local function emplacements()
	local d = etat()
	local x0, w0 = 480, 692
	M.survolArme = nil



	local rangees, nmax = {}, 1
	for _, place in ipairs(AR.Emplacements) do
		local cartes = { { AR.Vide } }
		for _, c in ipairs(d.armes and d.armes[place] or {}) do cartes[#cartes + 1] = { c } end
		for _, e in ipairs(M.bientot[place] or {}) do cartes[#cartes + 1] = { e.classe, true, e.grade } end
		if #cartes > 1 then
			rangees[#rangees + 1] = { place = place, cartes = cartes }
			nmax = math.max(nmax, #cartes)
		end
	end
	local w = math.floor(math.min(160, (w0 - (nmax - 1) * 10) / nmax))
	for i, r in ipairs(rangees) do
		local y = 110 + (i - 1) * 182
		Cap(AR.NomsEmplacements[r.place] or r.place, 12, x0 + 2, y, nil, D.T3)
		for j, c in ipairs(r.cartes) do
			carte(r.place, c[1], x0 + (j - 1) * (w + 10), y + 24, w, 140, c[2], c[3])
		end
	end

	local change = not egalSelection(M.choix, d.selection or {})
	local by = 652
	if M.toast then

	elseif change then
		T("Tes armes changent tout de suite, chargeurs pleins.", "moyen", 14, x0 + 2, by + 12, nil, 0, D.T2)
	else
		T("C'est ce que tu portes.", "moyen", 14, x0 + 2, by + 12, nil, 0, D.T3)
	end

	Bouton("prendre", LF - 28 - 250, by, 250, 46, "Prendre ces armes", change and "plein" or "verre", change, prendre)
end






local function munitions()
	local d = etat()
	local moi_ = LocalPlayer()
	T("Chargeurs et réserves de tes armes de service.", "gras", 18, 30, 102)
	T("Gratuit, autant de fois qu'il faut.", "moyen", 14.5, 31, 130, nil, 0, D.T2)
	local parPlace, maxType, nType = {}, {}, {}
	for _, m in ipairs(d.munitions or {}) do
		local place = AR.PlaceArme(m.c)
		if place and not parPlace[place] then parPlace[place] = m end
		if isstring(m.type) then
			local t = string.lower(m.type)
			maxType[t] = (maxType[t] or 0) + (tonumber(m.max) or 0)
			nType[t] = (nType[t] or 0) + 1
		end
	end
	local plein, aucune = true, next(parPlace) == nil
	local cw, gap, y, h = 370, 17, 168, 452
	for i, place in ipairs(AR.Emplacements) do
		local x = 28 + (i - 1) * (cw + gap)
		local m = parPlace[place]
		Verre(x, y, cw, h, 20, m and 9 or 5, m and 28 or 16)
		Cap(AR.NomsEmplacements[place] or place, 12, x + 22, y + 22, nil, D.T3)
		if not m then
			Icone(place == "poing" and "pistolet" or "fusil", x + cw / 2 - 32, y + 140, 64, nil, D.T3)

			local prevu = #(d.armes and d.armes[place] or {}) > 0 or #(M.bientot and M.bientot[place] or {}) > 0
			T("Rien à cette place", "gras", 16, x + cw / 2, y + 222, nil, 1, D.T2)
			T(prevu and "Choisis une arme dans l'onglet Armes." or "Ton unité n'en porte pas.", "moyen", 13.5, x + cw / 2,
				y + 248, nil, 1, D.T3)
		else
			D.Masque(ex(x), ey(y), px(cw), px(h), 20)
			D.Lueur(ex(x + cw / 2), ey(y + 140), px(cw * 1.3), px(220), D.T.lueur, 26)
			D.FinMasque()
			dessinerArme(m.c, ex(x + 18), ey(y + 48), px(cw - 36), px(176), 1.0, 1)
			T(D.Tronquer(AR.NomArme(m.c), "titre", 26, px(cw - 44)), "titre", 26, x + 22, y + 246)
			T(AR.GenreArme(m.c), "fort", 14, x + 23, y + 282, nil, 0, D.T2)
			local t = isstring(m.type) and string.lower(m.type) or nil
			local arme = IsValid(moi_) and moi_:GetWeapon(m.c)
			local n = (IsValid(moi_) and t) and moi_:GetAmmoCount(m.type) or (tonumber(m.n) or 0)
			local clip = IsValid(arme) and arme:Clip1() or (tonumber(m.clip) or 0)
			local clipMax = IsValid(arme) and arme:GetMaxClip1() or (tonumber(m.clipMax) or 0)
			local max = t and maxType[t] or (tonumber(m.max) or 0)
			if clip < clipMax or n < max then plein = false end
			local lignes = {
				{ "Chargeur", math.max(0, clip) .. NBSP .. "/" .. NBSP .. math.max(0, clipMax), clipMax > 0 and clip / clipMax or 0, "chg" },
				{ (t and nType[t] > 1) and "Réserve commune" or "Réserve", math.min(n, 9999) .. NBSP .. "/" .. NBSP .. max,
					max > 0 and n / max or 0, "res" },
			}
			for j, l in ipairs(lignes) do
				local ly = y + 330 + (j - 1) * 50
				T(l[1], "moyen", 13.5, x + 23, ly, nil, 0, D.T2)
				T(l[2], "gras", 13.5, x + cw - 22, ly, nil, 2)
				local cle = l[4] .. place
				M.anim[cle] = D.Vers(M.anim[cle] or l[3], l[3], 8, Z.dt)
				D.Barre(ex(x + 23), ey(ly + 22), px(cw - 45), px(5), math.Clamp(M.anim[cle], 0, 1), D.T.accent, 230, 20, true)
			end
		end
	end

	local by = 652
	if not M.toast then
		local texte = aucune and "Rien à recharger." or (plein and "Tout est plein." or "Un clic remplit chargeurs et réserves.")
		T(texte, "moyen", 14, 30, by + 12, nil, 0, plein and D.T3 or D.T2)
	end
	local actif = not plein and not aucune
	Bouton("recharger", LF - 28 - 250, by, 250, 46, "Tout recharger", actif and "plein" or "verre", actif, recharger)
end






local matGrenade = {}
local function compteGrenade(g)
	local p = LocalPlayer()
	if not IsValid(p) then return tonumber(g.n) or 0 end
	local w = p:GetWeapon(g.c)
	if not IsValid(w) then return 0 end
	local t = g.type
	if not (isstring(t) or isnumber(t)) and w.GetPrimaryAmmoType and game.GetAmmoName then
		t = game.GetAmmoName(w:GetPrimaryAmmoType())
	end
	return ((isstring(t) or isnumber(t)) and p:GetAmmoCount(t) or 0) + math.max(0, w:Clip1())
end

local function grenadesOnglet(maintenant)
	local liste = etat().grenades
	if type(liste) ~= "table" or #liste == 0 then return end
	local x, y, w, h = LF / 2 - 340, 160, 680, 480
	Verre(x, y, w, h, 24, 9, 30)
	D.Masque(ex(x), ey(y), px(w), px(h), 24)
	D.Lueur(ex(x + w / 2), ey(y + 130), px(720), px(320), D.T.lueur, 40)
	D.FinMasque()
	local nc, manque = #liste, false
	for i, g in ipairs(liste) do
		local cx = x + w * (2 * i - 1) / (2 * nc)
		local n, max = compteGrenade(g), math.floor(tonumber(g.max) or 0)
		if n < max then manque = true end

		local m = matGrenade[g.c]
		if m == nil then m = iconeArc9(g.c) or false matGrenade[g.c] = m end
		if m then
			surface.SetMaterial(m)
			D.Couleur(D.T.texte, 235)
			surface.DrawTexturedRectRotated(ex(cx), ey(y + 118), px(124), px(124), -45)
		else
			Icone("grenade", cx - 40, y + 78, 80, nil, 235)
		end
		T(AR.NomArme(g.c), "fort", 15, cx, y + 196, nil, 1, D.T2)
		T(math.min(n, 99) .. NBSP .. "/" .. NBSP .. max, "titre", 40, cx, y + 224, nil, 1)

		local d0, ecart = 14, 10
		local total = max * d0 + math.max(0, max - 1) * ecart
		for j = 1, max do
			local bx = cx - total / 2 + (j - 1) * (d0 + ecart)
			if j <= n then
				D.Image("disque", ex(bx), ey(y + 290), px(d0), px(d0), D.T.accent, 255)
			else
				D.Image("anneau", ex(bx), ey(y + 290), px(d0), px(d0), D.T.texte, D.T3)
			end
		end

		if i > 1 then D.Rect(ex(x + w * (i - 1) / nc), ey(y + 64), math.max(1, math.floor(px(1))), px(250), D.T.filet, 14) end
	end

	local reste = (M.grenadesPret or 0) - maintenant
	local texte, actif = "Reprendre mes grenades", manque
	if reste > 0 then
		texte, actif = "Encore " .. math.ceil(reste) .. NBSP .. "s", false
	elseif not manque then
		texte = "Tu as toutes tes grenades"
	end
	Bouton("grenades", x + w / 2 - 170, y + 380, 340, 48, texte, actif and "plein" or "verre", actif, grenades)
	T("Un plein toutes les " .. (AR.Delais and AR.Delais.grenades or 30) .. NBSP .. "s.", "moyen", 13, x + w / 2, y + 442, nil, 1, D.T3)
end



local function accessoires(maintenant)
	local d = etat()
	local grade = tonumber(d.gradeAcc) or 1
	T("Gratuits sur tes armes de service, dès ton grade.", "gras", 18, 30, 102)
	local touche = string.upper(input.LookupBinding("+menu_context") or "c")
	local avant = "Sors ton arme, appuie sur "
	local w1 = T(avant, "moyen", 14.5, 31, 130, nil, 0, D.T2)
	local wk = D.Touche(touche, ex(31 + w1 + 2), ey(129), 11.5, 22) / K
	T("et pose ce que ton grade a débloqué. Avant, ils restent payants comme partout.", "moyen", 14.5, 31 + w1 + wk + 8, 130, nil, 0, D.T2)
	local sec = secondes()
	for i, f in ipairs(AR.Familles) do
		local y = 160 + (i - 1) * 50
		local x, w, h = 28, LF - 56, 46
		local ouvert = grade >= f.grade

		local ici = f.grade == math.min(grade, AR.GradeMax)
		local a = ouvert and 1 or 0.5
		if ici then
			Verre(x, y, w, h, 14, 18, 60)
			D.Masque(ex(x), ey(y), px(w), px(h), 14)
			D.Lueur(ex(x + 60), ey(y + h / 2), px(520), px(140), D.T.lueur, 60)
			D.FinMasque()
		elseif i % 2 == 0 then
			Boite(x, y, w, h, 14, D.T.verre, 5)
		end
		local g = infoGrade(f.grade)
		D.Insigne(f.grade, ex(x + 14), ey(y + 3), px(40), a, not ouvert)
		T(g.nom, "gras", 14.5, x + 48, y + 13, nil, 0, 255 * a)
		T(f.nom, "gras", 15.5, x + 300, y + 4, nil, 0, 255 * a)
		T(f.texte, "moyen", 13, x + 301, y + 25, nil, 0, D.T2 * a)

		for j, att in ipairs(f.exemples or {}) do
			local t = ARC9 and ARC9.Attachments and ARC9.Attachments[att]
			local ic = t and t.Icon
			local ix = x + 760 + (j - 1) * 50
			Boite(ix, y + 2, 42, 42, 10, D.T.verre, 8 * a)
			if ic and not ic:IsError() then
				surface.SetMaterial(ic)
				surface.SetDrawColor(255, 255, 255, 255 * a * D.Fondu)
				surface.DrawTexturedRect(ex(ix + 3), ey(y + 5), px(36), px(36))
			end
		end

		local xr = x + w - 20
		if ouvert then
			local wt = T("Débloqué", "fort", 14, xr, y + 13, D.T.accent, 2, 255)
			Icone("coche", xr - wt - 24, y + 14, 17, D.T.accent, 255)
		else
			local reste = (g.seuil or 0) - sec
			local texte = reste > 0 and ("Encore " .. D.Duree(reste)) or "Au prochain grade"

			if g.palier then texte = "Au grade de " .. g.nom elseif g.nomination then texte = "Sur nomination" end
			local wt = T(texte, "fort", 14, xr, y + 13, nil, 2, D.T2)
			Icone("cadenas", xr - wt - 24, y + 14, 16, nil, D.T2)
		end
	end
end



local function essai(fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok then ErrorNoHalt("[Kaven Gendarmerie] armurerie : " .. tostring(err) .. "\n") end
end

local ONGLET_FN = { armes = function(t) vitrine(t) emplacements() end, munitions = munitions,
	grenades = grenadesOnglet, accessoires = accessoires }

local function peindre(self, w, h)
	D = KvnPolice.Dessin
	if not D then return end
	local maintenant = RealTime()

	local t, glisse
	if M.fermeture then
		local f = math.Clamp((maintenant - M.fermeture) / 0.2, 0, 1)
		if f >= 1 then M.Detruire() return end
		t, glisse = 1 - f * f, 8 * f
	else
		t = D.Sortie((maintenant - M.t0) / 0.28)
		glisse = 14 * (1 - t)
	end
	D.PoserTheme(D.Theme(etat().theme))
	K = D.k
	D.Fondu = 1
	D.FlouMonde(w, h, t)
	D.Rect(0, 0, w, h, VOILE, 0.4 * 255 * t)
	D.Image("vignette", -w * 0.1, -h * 0.1, w * 1.2, h * 1.2, VOILE, 0.55 * t)
	D.Fondu = t
	X0 = math.floor((w - LF * K) / 2)
	Y0 = math.floor((h - HF * K) / 2 + glisse * K)
	Z:Debut()
	render.ClearDepth()
	D.Fenetre(ex(0), ey(0), px(LF), px(HF), D.T, 28)
	essai(entete)

	local ft = math.Clamp((maintenant - (M.tOnglet or 0)) / 0.15, 0, 1)
	D.Fondu = t * ft
	local y0 = Y0
	Y0 = Y0 + math.floor((1 - D.Sortie(ft)) * 6 * K)
	essai(ONGLET_FN[M.onglet] or ONGLET_FN.armes, maintenant)
	Y0 = y0


	local m = M.toast
	if m then
		local age = maintenant - m.t
		if age > 3.5 then
			M.toast = nil
		else
			D.Fondu = t * math.Clamp(math.min(age / 0.15, (3.5 - age) / 0.4), 0, 1)
			local c = m.ok and D.T.accent or D.ROUGE_CLAIR
			local texte = D.Tronquer(m.texte, "fort", 14.5, px(560))
			local wt = L(texte, "fort", 14.5)
			local tx, ty = 480, 652 + 4
			if M.onglet == "munitions" then
				tx = 28
			elseif M.onglet ~= "armes" then
				tx, ty = LF / 2 - (wt + 62) / 2, HF - 50
			end
			Verre(tx, ty, wt + 62, 38, 19, 16, 40, not m.ok and D.ROUGE or nil)
			Icone(m.ok and "coche" or "alerte", tx + 14, ty + 10, 18, c, 255)
			T(texte, "fort", 14.5, tx + 40, ty + 8, nil, 0, 255)
		end
	end
	D.Fondu = 1
	Z:Fin(self)
end




local function calculerBientot(d)
	local bientot, infos = { poing = {}, pm = {}, fusil = {} }, {}
	local grade = tonumber(d.grade) or 1
	for _, e in ipairs(AR.CatalogueDe(d.metier, d.branche)) do
		local place = e.place
		if place and bientot[place] then
			if contient(d.armes and d.armes[place], e.classe) then
				infos[e.classe] = { grade = e.grade }
			elseif not infos[e.classe] and grade < (e.grade or 1) and d.metier ~= "commissaire" then
				infos[e.classe] = { grade = e.grade, verrou = true }
				bientot[place][#bientot[place] + 1] = { classe = e.classe, grade = e.grade }
			end
		end
	end

	for _, place in ipairs(AR.Emplacements) do
		for _, c in ipairs(d.armes and d.armes[place] or {}) do infos[c] = infos[c] or {} end
	end

	for _, place in ipairs(AR.Emplacements) do
		while #bientot[place] > 3 do table.remove(bientot[place]) end
	end
	return bientot, infos
end

local function poser(d, garderChoix)
	M.d = d
	if not (garderChoix and M.choix) then
		M.choix = {}
		for _, place in ipairs(AR.Emplacements) do M.choix[place] = (d.selection or {})[place] or AR.Vide end
	end
	M.bientot, M.infos = calculerBientot(d)
	if d.delaiGrenades and d.delaiGrenades > 0 then M.grenadesPret = RealTime() + d.delaiGrenades end
	if not M.onglet or (M.onglet == "grenades" and not d.grenades) then M.onglet = "armes" end
end

function M.Ouvert() return IsValid(M.panel) and not M.fermeture end

function M.Ouvrir(d)
	poser(d)
	if IsValid(M.panel) and not M.fermeture then return end
	if IsValid(M.panel) then M.panel:Remove() end

	local Menus = KAVEN and KAVEN.Menus
	if Menus then
		if isfunction(Menus.Enregistrer) then Menus.Enregistrer("police_armurerie", M.Ouvert, function() M.Fermer() end) end
		if isfunction(Menus.FermerAutres) then Menus.FermerAutres("police_armurerie") end
	end
	M.onglet = "armes"
	M.t0, M.tOnglet, M.fermeture = RealTime(), 0, nil
	M.anim, M.vitrine, M.toast, M.attente, M.eLibre = {}, nil, nil, nil, false
	M.largeursOnglets = {}
	Z = KvnPolice.Dessin and KvnPolice.Dessin.NouvellesZones() or nil
	if not Z then return end
	local p = vgui.Create("EditablePanel")
	p:SetSize(ScrW(), ScrH())
	p:SetPos(0, 0)
	p:MakePopup()
	p:SetKeyboardInputEnabled(true)
	p.Paint = peindre
	p.OnMousePressed = function(_, code)
		if code == MOUSE_LEFT and Z then Z:Clic() end
	end
	p.OnKeyCodePressed = function(_, code)
		if code == KEY_ESCAPE or (code == KEY_E and M.eLibre) then M.Fermer()
		elseif code == KEY_ENTER and M.onglet == "armes" and not egalSelection(M.choix, etat().selection or {}) then prendre()
		elseif code >= KEY_1 and code <= KEY_4 then
			local o = ongletsVisibles()[code - KEY_1 + 1]
			if o then M.Onglet(o.id) end
		end
	end
	M.panel = p
	if KvnPolice.Dessin then KvnPolice.Dessin.Son("ouvrir") end
end

function M.Fermer()
	if not IsValid(M.panel) or M.fermeture then return end
	M.fermeture = RealTime()
	M.panel:SetMouseInputEnabled(false)
	M.panel:SetKeyboardInputEnabled(false)
	envoyer(KvnPolice.OP.ARM_FERMER)
	if KvnPolice.Dessin then KvnPolice.Dessin.Son("fermer") end
end

function M.Detruire()
	if IsValid(M.panel) then M.panel:Remove() end
	M.panel, M.fermeture = nil, nil
	viderApercus()
	if KvnPolice.Dessin then KvnPolice.Dessin.Fondu = 1 end
end



KvnPolice.Recevoir = KvnPolice.Recevoir or {}
local R = KvnPolice.Recevoir
local OP = KvnPolice.OP

R[OP.ARM_OUVRIR] = function(d)
	if type(d) ~= "table" then return end
	M.Ouvrir(d)
end

R[OP.ARM_RETOUR] = function(r)
	if type(r) ~= "table" then return end
	M.attente = nil
	if type(r.etat) == "table" then
		local onglet = M.onglet
		poser(r.etat, r.action ~= "armes")
		M.onglet = onglet
	end
	toast(r.message, r.ok)
end

R[OP.ARM_FERME] = function(r)
	if type(r) == "table" and isstring(r.message) and r.message ~= "" then notification.AddLegacy(r.message, NOTIFY_HINT, 4) end
	if M.Ouvert() then
		M.fermeture = RealTime()
		if IsValid(M.panel) then M.panel:SetMouseInputEnabled(false) M.panel:SetKeyboardInputEnabled(false) end
	end
end




hook.Add("OnPauseMenuShow", "KvnPolice_Armurerie", function()
	if M.Ouvert() then M.Fermer() return false end
end)


hook.Add("HUDShouldDraw", "KvnPolice_Armurerie", function(nom)
	if nom == "KvnPolice" and IsValid(M.panel) then return false end
end)


hook.Add("Think", "KvnPolice_Armurerie", function()
	if not M.panel or M.fermeture then return end
	if not M.eLibre and not input.IsKeyDown(KEY_E) then M.eLibre = true end
	local p = LocalPlayer()
	if not IsValid(p) or not p:Alive() or not moi().service then M.Fermer() return end
	local e = Entity(tonumber(etat().e) or 0)
	if IsValid(e) and e:GetPos():DistToSqr(p:GetPos()) > (AR.Distance + 60) ^ 2 then M.Fermer() end
end)


if KAVEN and KAVEN.Menus and isfunction(KAVEN.Menus.Enregistrer) then
	KAVEN.Menus.Enregistrer("police_armurerie", M.Ouvert, function() M.Fermer() end)
end

