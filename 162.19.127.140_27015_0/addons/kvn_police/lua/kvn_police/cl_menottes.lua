-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_menottes.lua

















if SERVER then return end

KvnPolice = KvnPolice or {}
local KM = KvnPolice.Menottes
if not KM then return end
local RC = KM.C
local OP = KvnPolice.OP

local D
local Z
local VOILE = Color(3, 6, 12)




local X0, Y0, K = 0, 0, 1
local function ex(u) return X0 + u * K end
local function ey(u) return Y0 + u * K end
local function px(u) return u * K end

local function T(texte, fam, css, x, haut, c, align, a)
	return D.TexteHaut(texte, fam, css, ex(x), ey(haut), c or D.T.texte, align, a) / K
end
local function L(texte, fam, css) return D.Largeur(texte, fam, css) / K end
local function Cap(texte, css, x, haut, c, a, align)
	return D.Capitales(texte, css, ex(x), D.Base(ey(haut), css, "titre"), c or D.T.texte, 0.08, align, a) / K
end
local function Verre(x, y, w, h, r, aFond, aFilet, teinte) D.Verre(ex(x), ey(y), px(w), px(h), r, aFond, aFilet, teinte) end
local function Boite(x, y, w, h, r, c, a) D.Boite(ex(x), ey(y), px(w), px(h), r, c, a) end
local function Icone(nom, x, y, d, c, a) D.Icone(nom, ex(x), ey(y), px(d), c, a) end
local function Zone(id, x, y, w, h, action, arg) Z:Ajouter(id, ex(x), ey(y), px(w), px(h), action, arg) end
local function Bouton(id, x, y, w, h, texte, style, actif, action, arg, css)
	return D.Bouton(Z, id, ex(x), ey(y), px(w), px(h), texte, D.T, style, actif, action, arg, css)
end


local function TA(texte, fam, css, x, haut, largeur, cssMin, c, align, a)
	local cc = D.Ajuster(texte, fam, css, px(largeur), cssMin or css * 0.85)
	return T(D.Tronquer(texte, fam, cc, px(largeur)), fam, cc, x, haut, c, align, a)
end

local function argent(n) return KvnPolice.Argent and KvnPolice.Argent(n) or (tostring(n) .. " $") end



local function pastille(x, y, w, h, r, rouge)
	D.Ombre(x, y, w, h, r, 100, 4)
	D.Boite(x, y, w, h, r, D.T.fond, 232)
	if rouge then D.Boite(x, y, w, h, r, D.ROUGE, 46) end
	D.Filet(x, y, w, h, r, rouge and D.ROUGE_CLAIR or D.T.filet, rouge and 90 or 40)
end

local function moi() return LocalPlayer() end

local function enService()
	return KM.EnServiceLocal() and IsValid(moi()) and moi():Alive()
end



local function menotteur()
	local m = moi()
	if not (IsValid(m) and m:Alive()) then return false end
	if KM.EnServiceLocal() then return true end
	local t = m:Team()
	return (TEAM_STAFF ~= nil and t == TEAM_STAFF) or (TEAM_GARDE ~= nil and t == TEAM_GARDE)
		or (TEAM_CHASSEUR ~= nil and t == TEAM_CHASSEUR)
end





local F = { page = nil, panel = nil, t0 = 0, fermeture = nil, toast = nil, alpha = 0, enfants = {} }
KM.Page = F

local function placer(page)
	K = D.k

	X0 = page.aDroite and math.floor(ScrW() - (page.l + 70) * K) or math.floor((ScrW() - page.l * K) / 2)
	Y0 = math.floor((ScrH() - page.h * K) / 2)
end

local function detruire()
	local p = F.panel
	F.panel, F.page, F.fermeture, F.enfants = nil, nil, nil, {}
	if IsValid(p) then p:Remove() end
	if D then D.Fondu = 1 end
end

local function ouverte(id)
	return F.page ~= nil and not F.fermeture and IsValid(F.panel) and (id == nil or F.page.id == id)
end
KM.PageOuverte = ouverte


local function fermer(parUtilisateur)
	local page = F.page
	if not page or F.fermeture then return end
	F.fermeture = RealTime()
	if IsValid(F.panel) then
		F.panel:SetMouseInputEnabled(false)
		F.panel:SetKeyboardInputEnabled(false)
	end
	if page.fermee then pcall(page.fermee, parUtilisateur == true) end
	if D then D.Son("fermer") end
end
KM.FermerPage = fermer

local function toast(texte, ok)
	F.toast = { texte = texte, ok = ok, t = RealTime() }
	if D then D.Son(ok and "ok" or "erreur") end
end


local function entete(titre, sous)
	local page = F.page
	TA(titre, "titre", 28, 36, 28, page.l - 36 - (page.droiteEntete or 90), 22, nil, 0, D.T1)
	if sous and sous ~= "" then
		TA(sous, "fort", 15.5, 36, 68, page.l - 36 - (page.droiteEntete or 90), 13, nil, 0, D.T2)
	end

	if page.sansCroix then return end
	local cx = page.l - 36 - 36
	local sv = Z:Survol("croix")
	Verre(cx, 26, 36, 36, 18, 14 + 14 * sv, 40 + 30 * sv)
	Icone("croix", cx + 9, 35, 18, D.T.texte, 168 + 87 * sv)
	Zone("croix", cx, 26, 36, 36, function() fermer(true) end)
end

local function peindre(self, w, h)
	local page = F.page
	if not page or not D then return end
	local maintenant = RealTime()
	local t
	if F.fermeture then
		local f = math.Clamp((maintenant - F.fermeture) / 0.18, 0, 1)
		if f >= 1 then detruire() return end
		t = 1 - f * f
	else
		t = D.Sortie((maintenant - F.t0) / 0.26)
	end
	F.alpha = t
	D.PoserTheme(page.theme)
	D.Fondu = 1
	if not page.clavierLibre then
		D.FlouMonde(w, h, t)
		D.Rect(0, 0, w, h, VOILE, 0.38 * 255 * t)
		D.Image("vignette", -w * 0.1, -h * 0.1, w * 1.2, h * 1.2, VOILE, 0.5 * t)
	end
	D.Fondu = t
	placer(page)
	Z:Debut()
	D.Fenetre(ex(0), ey(0), px(page.l), px(page.h), D.T, 28)
	local ok, err = pcall(page.dessiner, maintenant)
	if not ok then
		ErrorNoHalt("[Kaven Police] page " .. tostring(page.id) .. " : " .. tostring(err) .. "\n")
		D.Fondu = 1
		detruire()
		return
	end

	local m = F.toast
	if m then
		local age = maintenant - m.t
		if age > 3 then
			F.toast = nil
		else
			D.Fondu = t * math.Clamp(math.min(age / 0.15, (3 - age) / 0.35), 0, 1)
			local c = m.ok and D.T.accent or D.ROUGE_CLAIR
			local texte = D.Tronquer(m.texte, "fort", 14.5, px(page.l - 160))
			local wt = L(texte, "fort", 14.5)
			local tx, ty = page.l / 2 - (wt + 62) / 2, page.h + 14
			pastille(ex(tx), ey(ty), px(wt + 62), px(38), 19, not m.ok)
			Icone(m.ok and "coche" or "alerte", tx + 14, ty + 10, 18, c, 255)
			T(texte, "fort", 14.5, tx + 40, ty + 8, nil, 0, 255)
		end
	end
	D.Fondu = 1
	Z:Fin(self)
end


local function ouvrir(page)
	D = KvnPolice.Dessin
	if not D or not D.NouvellesZones then return end
	if F.page then
		local ancienne, dejaFermee = F.page, F.fermeture ~= nil
		detruire()
		if ancienne.fermee and not dejaFermee then pcall(ancienne.fermee, false) end
	end
	F.page, F.t0, F.fermeture, F.toast, F.alpha, F.enfants = page, RealTime(), nil, nil, 0, {}
	Z = D.NouvellesZones()
	local p = vgui.Create("EditablePanel")
	p:SetSize(ScrW(), ScrH())
	p:SetPos(0, 0)
	p:MakePopup()

	p:SetKeyboardInputEnabled(not page.clavierLibre)
	p.Paint = peindre
	p.OnMousePressed = function(_, code)
		if code == MOUSE_LEFT and Z then Z:Clic() end
	end
	p.OnKeyCodePressed = function(_, code)
		if F.page ~= page or F.fermeture then return end
		if page.touche and page.touche(code) then return end
		if code == KEY_ESCAPE then fermer(true) end
	end
	p.Think = function()
		if F.page ~= page then return end
		for _, c in ipairs(F.enfants) do
			if IsValid(c) then c:SetAlpha(math.Clamp(255 * F.alpha, 0, 255)) end
		end
		if not F.fermeture and not (IsValid(moi()) and moi():Alive() and (not page.garde or page.garde())) then
			fermer(false)
		end
	end
	F.panel = p
	placer(page)
	if page.creer then
		local ok, err = pcall(page.creer, p)
		if not ok then ErrorNoHalt("[Kaven Police] page " .. tostring(page.id) .. " : " .. tostring(err) .. "\n") end
	end


	local Menus = KAVEN and KAVEN.Menus
	if Menus then
		if isfunction(Menus.Enregistrer) then
			Menus.Enregistrer("police_menottes",
				function() return ouverte() and not F.page.clavierLibre end,
				function() if F.page and not F.page.clavierLibre then fermer(true) end end)
		end
		if isfunction(Menus.FermerAutres) then Menus.FermerAutres("police_menottes") end
	end
	D.Son("ouvrir")
end


local function icone(parent, modele, x, y, d)
	if not isstring(modele) or modele == "" then return nil end
	local mi = vgui.Create("ModelImage", parent)
	mi:SetMouseInputEnabled(false)
	mi:SetPos(math.floor(ex(x)), math.floor(ey(y)))
	mi:SetSize(math.floor(px(d)), math.floor(px(d)))
	mi:SetModel(modele)
	mi:SetAlpha(0)
	F.enfants[#F.enfants + 1] = mi
	return mi
end

hook.Add("OnScreenSizeChanged", "KvnPolice_Menottes", function() if F.page then detruire() end end)




local function poses()
	local n, h = 0, 0
	local m = moi()
	for _, e in ipairs(ents.FindByClass("prop_physics")) do
		if e:GetNW2Entity("kvn_coffre_par") == m then n = n + 1 end
	end
	for _, e in ipairs(ents.FindByClass(KM.ClasseHerse)) do
		if e:GetNW2Entity("kvn_coffre_par") == m then n, h = n + 1, h + 1 end
	end
	return n, h
end


local function objets()
	local l = {}
	for _, o in ipairs(KM.Coffre) do
		if util.IsValidModel(o.modele) then l[#l + 1] = o end
	end
	local h = KM.Herse()
	if h and util.IsValidModel(h.modele) then l[#l + 1] = h end
	return l
end


local procheT, procheOui = 0, false
local function voitureProche()
	local t = RealTime()
	if t < procheT then return procheOui end
	procheT = t + 0.5
	procheOui = false
	local m = moi()
	if not IsValid(m) then return false end
	local r2 = RC.CoffreRayon * RC.CoffreRayon
	for _, cl in ipairs({ "prop_vehicle_jeep*", "gmod_sent_vehicle_fphysics_base" }) do
		for _, v in ipairs(ents.FindByClass(cl)) do
			if v:GetPos():DistToSqr(m:GetPos()) <= r2 and KvnPolice.EstVehiculePolice(v) then
				procheOui = true
				return true
			end
		end
	end
	return false
end



local G = { actif = false }
KM.Apercu = G
local COUL_OK = Color(214, 228, 250, 150)
local COUL_NON = Color(232, 76, 72, 150)

local function apercuFin()
	hook.Remove("Think", "KvnPolice_CoffreApercu")
	hook.Remove("PlayerBindPress", "KvnPolice_CoffreApercu")
	hook.Remove("HUDPaint", "KvnPolice_CoffreApercu")
	if IsValid(G.ent) then G.ent:Remove() end
	G.ent, G.o, G.actif = nil, nil, false
end
KM.ApercuFin = apercuFin


local function verifier(o, tr)
	local m = moi()
	if not tr.Hit or tr.HitSky then return false, "Vise le sol devant toi." end
	if tr.HitPos:DistToSqr(m:GetPos()) > RC.PorteePose * RC.PorteePose then return false, "Trop loin : rapproche-toi." end
	local e = tr.Entity
	if tr.HitNormal.z < 0.6 or (IsValid(e) and (e:IsPlayer() or e:IsVehicle())) then return false, "Pose-le sur le sol." end
	if o.herse and (not tr.HitWorld or tr.HitNormal.z < 0.9) then return false, "La herse se pose à plat, sur la route." end
	if not voitureProche() then return false, "Reste près d'un véhicule de la gendarmerie." end
	return true
end

local function lacet()
	return moi():EyeAngles().y + (G.o.lacet or 90) + G.rot
end

local function poser()
	if not G.actif then return end
	if not G.ok then
		if D then D.Son("erreur") end
		G.secoue = RealTime()
		return
	end
	local t = RealTime()
	if t < (G.prochain or 0) then return end
	G.prochain = t + 0.45
	KvnPolice.Envoyer(OP.COF_POSER, { m = G.o.modele, l = math.floor(math.NormalizeAngle(lacet()) * 10 + 0.5) / 10 })
	G.derniere = t
	G.compteT = t + 0.6
	if D then D.Son("clic") end
end

local function apercuPenser()
	local m = moi()
	if not G.actif or not IsValid(m) then return apercuFin() end


	local menu = RealTime() - G.debut > 0.5 and vgui.CursorVisible()
	if not enService() or m:InVehicle() or menu or RealTime() - (G.derniere or G.debut) > 120 then
		return apercuFin()
	end
	local tr = m:GetEyeTrace()
	local ok, raison = verifier(G.o, tr)
	G.ok, G.raison = ok, raison
	local e = G.ent
	if not IsValid(e) then return apercuFin() end
	e:SetAngles(Angle(0, lacet(), 0))
	e:SetPos(tr.HitPos - Vector(0, 0, e:OBBMins().z) + Vector(0, 0, 1))
	e:SetColor(ok and COUL_OK or COUL_NON)
	if RealTime() > (G.compteT or 0) then
		G.compteT = RealTime() + 1
		G.n, G.h = poses()
	end
end


local function apercuTouches(ply, bind, presse)
	if not G.actif then return end
	if string.find(bind, "+attack2", 1, true) then
		if presse then apercuFin() end
		return true
	end
	if string.find(bind, "+attack", 1, true) then
		if presse then poser() end
		return true
	end
	if string.find(bind, "invprev", 1, true) then
		if presse then G.rot = G.rot - 15 end
		return true
	end
	if string.find(bind, "invnext", 1, true) then
		if presse then G.rot = G.rot + 15 end
		return true
	end
end


local function apercuDessin()
	D = KvnPolice.Dessin
	if not D or not G.actif then return end
	D.PoserTheme(D.ThemeDe(moi()))
	D.Fondu = math.Clamp((RealTime() - G.debut) / 0.2, 0, 1)
	local k = D.k
	local touches = { { "Clic gauche", "Poser" }, { "Molette", "Tourner" }, { "Clic droit", "Terminer" } }
	local nom = G.o.nom or "Objet"
	local compte = (G.n or 0) .. " / " .. RC.PropsMax
	local w = 28 * k + D.Largeur(nom, "titre", 17) + 14 * k + D.Largeur(compte, "fort", 14) + 26 * k
	for _, t in ipairs(touches) do
		w = w + D.LargeurTouche(t[1], 12, 24) + 8 * k + D.Largeur(t[2], "fort", 14.5) + 22 * k
	end
	w = w + 6 * k
	local h = 52 * k
	local x, y = math.floor((ScrW() - w) / 2), math.floor(ScrH() - 190 * k)
	local secoue = G.secoue and math.max(0, 0.35 - (RealTime() - G.secoue)) or 0
	if secoue > 0 then x = x + math.sin(RealTime() * 60) * 6 * k * secoue / 0.35 end
	pastille(x, y, w, h, 26)
	local cx = x + 28 * k
	local base = y + h / 2 + 17 * 0.36 * k
	cx = cx + D.Texte(nom, "titre", 17, cx, base, D.T.texte, 0, D.T1) + 14 * k
	cx = cx + D.Texte(compte, "fort", 14, cx, base - 1 * k, D.T.texte, 0, D.T3) + 26 * k
	for _, t in ipairs(touches) do
		cx = cx + D.Touche(t[1], cx, y + (h - 24 * k) / 2, 12, 24, 1) + 8 * k
		cx = cx + D.Texte(t[2], "fort", 14.5, cx, base, D.T.texte, 0, D.T2) + 22 * k
	end
	if not G.ok and G.raison then
		local wr = D.Largeur(G.raison, "fort", 15) + 56 * k
		local xr = math.floor((ScrW() - wr) / 2)
		local yr = y - 48 * k
		pastille(xr, yr, wr, 38 * k, 19, true)
		D.Icone("alerte", xr + 14 * k, yr + 10 * k, 18 * k, D.ROUGE_CLAIR, 255)
		D.Texte(G.raison, "fort", 15, xr + 40 * k, yr + 19 * k + 15 * 0.36 * k, D.T.texte, 0, 255)
	end
	D.Fondu = 1
end

local function apercuDebut(o)
	apercuFin()
	local e = ClientsideModel(o.modele, RENDERGROUP_TRANSLUCENT)
	if not IsValid(e) then return end
	e:SetRenderMode(RENDERMODE_TRANSCOLOR)
	e:DrawShadow(false)
	e:SetColor(COUL_OK)
	G.ent, G.o, G.actif, G.rot, G.ok, G.raison = e, o, true, 0, false, nil
	G.debut, G.derniere, G.prochain, G.secoue = RealTime(), nil, 0, nil
	G.n, G.h = poses()
	G.compteT = RealTime() + 1
	hook.Add("Think", "KvnPolice_CoffreApercu", function() apercuPenser() end)
	hook.Add("PlayerBindPress", "KvnPolice_CoffreApercu", apercuTouches)
	hook.Add("HUDPaint", "KvnPolice_CoffreApercu", apercuDessin)
end
KM.ApercuDebut = apercuDebut



local COLS, TUILE, ECART, MARGE, HAUT = 5, 148, 12, 34, 112

local function pageCoffre()
	local liste = objets()
	local lignes = math.max(1, math.ceil(#liste / COLS))
	local page = { id = "coffre", theme = D.ThemeDe(moi()) }
	page.l = MARGE * 2 + COLS * TUILE + (COLS - 1) * ECART
	page.h = HAUT + lignes * TUILE + (lignes - 1) * ECART + 86
	local n, h = poses()

	local function choisir(o)
		if n >= RC.PropsMax then return toast("Tu as déjà posé tout ton matériel.", false) end
		if o.herse and h >= RC.HersesMax then return toast("Deux herses à la fois, pas plus.", false) end
		fermer(false)
		apercuDebut(o)
	end

	local function position(i)
		local c, l = (i - 1) % COLS, math.floor((i - 1) / COLS)
		return MARGE + c * (TUILE + ECART), HAUT + l * (TUILE + ECART)
	end

	page.creer = function(p)
		for i, o in ipairs(liste) do
			local x, y = position(i)
			icone(p, o.modele, x + (TUILE - 96) / 2, y + 12, 96)
		end
	end

	page.dessiner = function()
		entete("Coffre", "Choisis ce que tu sors, puis vise le sol.")

		local droite = page.l - 36 - 36 - 22
		if KM.Herse() then
			droite = droite - T("Herses " .. h .. " / " .. RC.HersesMax, "fort", 14.5, droite, 38, nil, 2, D.T3) - 22
		end
		T("Posés " .. n .. " / " .. RC.PropsMax, "fort", 14.5, droite, 38, nil, 2, D.T3)
		for i, o in ipairs(liste) do
			local x, y = position(i)
			local id = "o" .. i
			local sv = Z:Survol(id)
			local plein = n >= RC.PropsMax or (o.herse and h >= RC.HersesMax)
			Verre(x, y, TUILE, TUILE, 14, 12 + 14 * sv, 30 + 44 * sv)
			if sv > 0 then
				D.Lueur(ex(x + TUILE / 2), ey(y + TUILE * 0.42), px(TUILE * 1.1), px(TUILE * 0.8), D.T.lueur, 26 * sv)
			end
			TA(o.nom or "Objet", "fort", 14.5, x + TUILE / 2, y + TUILE - 32, TUILE - 20, 12.5, nil, 1, plein and D.T3 or D.T1)
			Zone(id, x, y, TUILE, TUILE, choisir, o)
		end

		local yb = page.h - 58
		local cx = 36
		for _, t in ipairs({ { "Clic gauche", "poser" }, { "Molette", "tourner" }, { "Clic droit", "terminer" },
			{ "Échap", "fermer" } }) do
			cx = cx + D.Touche(t[1], ex(cx), ey(yb), 12, 24, 1) / K + 8
			cx = cx + T(t[2], "fort", 14.5, cx, yb + 2, nil, 0, D.T2) + 24
		end
	end

	page.garde = function()
		return enService() and not moi():InVehicle()
	end
	return page
end

function KM.OuvrirCoffre()
	D = KvnPolice.Dessin
	if not D or not enService() then return end
	if #objets() == 0 then return end
	ouvrir(pageCoffre())
end



local function coffreVise()
	local m = moi()
	if not IsValid(m) or m:InVehicle() then return nil end
	local e = m:GetEyeTrace().Entity
	if not IsValid(e) then return nil end
	local p = e:GetParent()
	if IsValid(p) and p:IsVehicle() then e = p end
	if not e:IsVehicle() and e:GetClass() ~= "gmod_sent_vehicle_fphysics_base" then return nil end
	if not KvnPolice.EstVehiculePolice(e) then return nil end
	local maxs = e:OBBMaxs()
	local point = e:LocalToWorld(Vector(0, -maxs.y, maxs.z * 0.5))
	if m:GetPos():DistToSqr(point) > 8000 then return nil end
	return e, point
end

local function toucheUtiliser()
	local b = input.LookupBinding("+use")
	local c = b and input.GetKeyCode(b)
	return (c and c > 0) and c or KEY_E
end


hook.Add("PlayerButtonDown", "KvnPolice_Coffre", function(ply, bouton)
	if ply ~= moi() or not IsFirstTimePredicted() then return end
	if bouton ~= toucheUtiliser() or G.actif or vgui.CursorVisible() or not enService() then return end
	if coffreVise() then KM.OuvrirCoffre() end
end)


hook.Add("HUDPaint", "KvnPolice_Coffre", function()
	if G.actif or ouverte() then return end
	if not KM.EnServiceLocal() then return end
	local e, point = coffreVise()
	if not e then return end
	D = KvnPolice.Dessin
	if not D then return end
	local s = point:ToScreen()
	if not s.visible then return end
	D.PoserTheme(D.ThemeDe(moi()))
	D.Fondu = 1
	local k = D.k
	local touche = input.LookupBinding("+use")
	touche = touche and string.upper(touche) or "E"
	local wt = D.LargeurTouche(touche, 12, 24)
	local w = 12 * k + wt + 10 * k + D.Largeur("Coffre", "fort", 15) + 16 * k
	local h = 40 * k
	local x, y = math.floor(s.x - w / 2), math.floor(s.y - h / 2)
	pastille(x, y, w, h, 20)
	D.Touche(touche, x + 12 * k, y + 8 * k, 12, 24, 1)
	D.Texte("Coffre", "fort", 15, x + 12 * k + wt + 10 * k, y + h / 2 + 15 * 0.36 * k, D.T.texte, 0, D.T1)
end)



local function pageFouille(t)
	local cible = Entity(tonumber(t.e) or 0)
	local armes, noms = {}, {}
	for i, c in ipairs(istable(t.armes) and t.armes or {}) do
		if isstring(c) and i <= 8 then
			armes[#armes + 1] = c
			noms[#armes] = istable(t.noms) and isstring(t.noms[i]) and t.noms[i] or c
		end
	end

	local perm, nomsPerm = {}, {}
	for i, c in ipairs(istable(t.perm) and t.perm or {}) do
		if isstring(c) and #armes + #perm < 8 then
			perm[#perm + 1] = c
			nomsPerm[#perm] = istable(t.nomsPerm) and isstring(t.nomsPerm[i]) and t.nomsPerm[i] or c
		end
	end
	local lignes = #armes + #perm
	local LIGNE = lignes > 6 and 64 or 76
	local page = { id = "fouille", theme = D.ThemeDe(moi()), l = 600 }
	page.h = 112 + math.max(1, lignes) * (LIGNE + 10) - 10 + 84
	local pris = {}

	local function confisquer(i)
		if pris[i] or not IsValid(cible) then return end
		pris[i] = RealTime()
		KvnPolice.Envoyer(OP.MEN_CONFISQUER, { e = cible:EntIndex(), c = armes[i] })
	end

	page.creer = function(p)
		for i, c in ipairs(armes) do
			local sw = weapons.GetStored(c)
			local m = sw and sw.WorldModel
			if isstring(m) and m ~= "" and util.IsValidModel(m) then
				local y = 112 + (i - 1) * (LIGNE + 10)
				local mi = icone(p, m, 46, y + 6, LIGNE - 12)
				if mi then mi.KvnArme = i end
			end
		end
		for j, c in ipairs(perm) do
			local sw = weapons.GetStored(c)
			local m = sw and sw.WorldModel
			if isstring(m) and m ~= "" and util.IsValidModel(m) then
				icone(p, m, 46, 112 + (#armes + j - 1) * (LIGNE + 10) + 6, LIGNE - 12)
			end
		end
	end

	page.dessiner = function(maintenant)
		entete("Fouille", "Sur " .. tostring(t.nom or (IsValid(cible) and cible:Nick() or "lui")) .. " :")
		local tout = true
		for i = 1, #armes do
			local y = 112 + (i - 1) * (LIGNE + 10)
			local a = 1
			if pris[i] then a = math.Clamp(1 - (maintenant - pris[i]) / 0.3, 0, 1) end
			if a > 0 then
				tout = false
				local f = D.Fondu
				D.Fondu = f * a
				Verre(36, y, page.l - 72, LIGNE, 14, 12, 32)
				TA(noms[i], "fort", 17, 36 + LIGNE + 24, y + LIGNE / 2 - 12, page.l - 72 - LIGNE - 24 - 190, 14, nil, 0, D.T1)
				Bouton("c" .. i, page.l - 36 - 16 - 150, y + (LIGNE - 42) / 2, 150, 42, "Confisquer", "plein",
					not pris[i], confisquer, i, 14.5)
				D.Fondu = f
			end
		end

		for _, mi in ipairs(F.enfants) do
			if IsValid(mi) and mi.KvnArme and pris[mi.KvnArme] then mi:SetVisible(false) end
		end
		for j = 1, #perm do
			local y = 112 + (#armes + j - 1) * (LIGNE + 10)
			Verre(36, y, page.l - 72, LIGNE, 14, 12, 32)
			TA(nomsPerm[j], "fort", 17, 36 + LIGNE + 24, y + LIGNE / 2 - 12, page.l - 72 - LIGNE - 24 - 190, 14, nil, 0, D.T1)
			T("Arme perm", "fort", 15, page.l - 36 - 16 - 75, y + LIGNE / 2 - 18, nil, 1, D.T2)
			T("ne se confisque pas", "moyen", 13, page.l - 36 - 16 - 75, y + LIGNE / 2 + 2, nil, 1, D.T3)
		end
		if tout and #armes > 0 then
			T("Plus rien à confisquer sur lui.", "fort", 16, page.l / 2, 112 + 18, nil, 1, D.T2)
		end
		T("Armes perm, de métier ou de service : jamais confisquées.", "moyen", 13.5, 36, page.h - 52, nil, 0, D.T3)
	end

	page.garde = function()
		local m = moi()
		return menotteur() and IsValid(cible) and cible:Alive() and KvnPolice.EstMenotte(cible)
			and m:GetPos():DistToSqr(cible:GetPos()) <= 250 * 250
	end
	return page
end







local COL_GAP, RANG, CAT = 24, 40, 34
local RECIDIVE = "×2 récidive"
local MOTS_MAX = { "Une amende au plus.", "Deux amendes au plus.", "Trois amendes au plus.", "Quatre amendes au plus." }


local function prixLigne(prix, double, x, y, h, couleur)
	local texte = argent(prix)
	if not double then
		T(texte, "gras", 15, x, y + (h - 19) / 2, nil, 2, couleur)
		return L(texte, "gras", 15)
	end
	T(texte, "gras", 15, x, y + (h - 34) / 2, nil, 2, couleur)
	T(RECIDIVE, "fort", 11.5, x, y + (h - 34) / 2 + 20, D.ROUGE_CLAIR, 2, 255)
	return math.max(L(texte, "gras", 15), L(RECIDIVE, "fort", 11.5))
end

local function pageCarnet(t)
	local vehicule = t.v == true
	local nCol = vehicule and 2 or 3
	local COL_L = vehicule and 470 or 440


	local recid = {}
	for _, n in ipairs(istable(t.recid) and t.recid or {}) do
		if isstring(n) and KM.AmendeParNom[n] then recid[n] = true end
	end

	local cats, parCat = {}, {}
	for _, a in ipairs(KM.Amendes) do
		if (a[4] == true) == vehicule then
			if not parCat[a[3]] then
				parCat[a[3]] = {}
				cats[#cats + 1] = a[3]
			end
			table.insert(parCat[a[3]], { nom = a[1], prix = KM.PrixAmende(a[1], recid[a[1]] == true), double = recid[a[1]] == true })
		end
	end
	local colonnes, hauteurs = {}, {}
	for i = 1, nCol do colonnes[i], hauteurs[i] = {}, 0 end
	for _, c in ipairs(cats) do
		local i = 1
		for j = 2, nCol do if hauteurs[j] < hauteurs[i] then i = j end end
		local hc = CAT + #parCat[c] * (RANG + 6) + (hauteurs[i] > 0 and 14 or 0)
		table.insert(colonnes[i], c)
		hauteurs[i] = hauteurs[i] + hc
	end
	local page = { id = "carnet", theme = D.ThemeDe(moi()) }
	page.l = 36 * 2 + COL_L * nCol + COL_GAP * (nCol - 1)
	page.h = 112 + math.max(unpack(hauteurs)) + 104
	local choix, nChoix = {}, 0
	local debut = RealTime()
	local envoye = false

	local function total()
		local s = 0
		for nom in pairs(choix) do s = s + KM.PrixAmende(nom, recid[nom] == true) end
		return s
	end

	local function cocher(nom)
		if choix[nom] then
			choix[nom], nChoix = nil, nChoix - 1
			return
		end
		if nChoix >= RC.MaxAmendes then return toast(MOTS_MAX[RC.MaxAmendes] or (RC.MaxAmendes .. " amendes au plus."), false) end
		choix[nom], nChoix = true, nChoix + 1
	end

	local function verbaliser()
		if nChoix == 0 then return toast("Coche au moins une amende.", false) end
		local l = {}
		for _, a in ipairs(KM.Amendes) do
			if choix[a[1]] then l[#l + 1] = a[1] end
		end
		envoye = true
		KvnPolice.Envoyer(OP.AMD_ENVOYER, { n = l })
		fermer(false)
	end

	page.fermee = function(parUtilisateur)



		if envoye or not parUtilisateur then return end
		KvnPolice.Envoyer(OP.AMD_ABANDON, {})
	end

	page.touche = function(code)
		if code == KEY_ENTER or code == KEY_PAD_ENTER then verbaliser() return true end
	end

	page.dessiner = function(maintenant)
		local sous
		if vehicule then
			sous = t.nom and ("Véhicule de " .. t.nom) or "Ce véhicule"
		else
			sous = "Pour " .. tostring(t.nom or "lui")
		end
		entete("Carnet d'amendes", sous)
		local droite = page.l - 36 - 36 - 22
		T(nChoix .. " / " .. RC.MaxAmendes .. " cochées", "fort", 14.5, droite, 30, nil, 2, D.T2)

		local gel = not vehicule and tonumber(t.gel)
		if gel then
			local reste = math.max(0, math.ceil(gel - (maintenant - debut)))
			T(reste > 0 and ("Retenu encore " .. reste .. " s") or "Il peut repartir", "fort", 13.5, droite, 52, nil, 2, D.T3)
		end
		for ci = 1, nCol do
			local x = 36 + (ci - 1) * (COL_L + COL_GAP)
			local y = 112
			for gi, c in ipairs(colonnes[ci]) do
				if gi > 1 then y = y + 14 end
				Cap(c, 12, x + 4, y + 8, nil, D.T3)
				y = y + CAT
				for _, a in ipairs(parCat[c]) do
					local id = "a" .. a.nom
					local sv = Z:Survol(id)
					local on = choix[a.nom] == true
					Verre(x, y, COL_L, RANG, 14, on and 26 or (10 + 12 * sv), on and 90 or (26 + 40 * sv), on and D.T.accent or nil)

					local yc = y + (RANG - 20) / 2
					if on then
						Boite(x + 14, yc, 20, 20, 10, D.T.accent, 255)
						Icone("coche", x + 16, yc + 2, 16, D.T.encre, 255)
					else
						D.Filet(ex(x + 14), ey(yc), px(20), px(20), 10, D.T.filet, 90 + 60 * sv)
					end
					local wp = prixLigne(a.prix, a.double, x + COL_L - 16, y, RANG, on and D.T1 or D.T2)
					TA(a.nom, "fort", 15, x + 46, y + (RANG - 19) / 2, COL_L - 46 - wp - 30, 12.5, nil, 0, D.T1)
					Zone(id, x, y, COL_L, RANG, cocher, a.nom)
					y = y + RANG + 6
				end
			end
		end

		local yb = page.h - 80
		D.Rect(ex(36), ey(yb - 14), px(page.l - 72), math.max(1, px(1)), D.T.filet, 26)
		Cap("Total", 12, 36, yb + 6, nil, D.T3)
		T(argent(total()), "titre", 24, 36, yb + 24, nil, 0, nChoix > 0 and D.T1 or D.T3)
		Bouton("verbaliser", page.l - 36 - 210, yb + 4, 210, 50, "Verbaliser", "plein", nChoix > 0, verbaliser, nil, 16)
		Bouton("annuler", page.l - 36 - 210 - 12 - 140, yb + 4, 140, 50, "Annuler", "discret", true, function() fermer(true) end, nil, 15)
	end

	page.garde = function()
		return enService() and RealTime() - debut < 125
	end
	return page
end



local LIG_A = 44

local function pagePaiement(t)
	local vehicule = t.vehicule == true
	local noms = {}
	for _, n in ipairs(istable(t.noms) and t.noms or {}) do
		if isstring(n) and #noms < 6 then noms[#noms + 1] = n end
	end

	local doubles = {}
	for _, n in ipairs(istable(t.doubles) and t.doubles or {}) do
		if isstring(n) then doubles[n] = true end
	end
	local total = tonumber(t.total)
	if not total then
		total = 0
		for _, n in ipairs(noms) do total = total + KM.PrixAmende(n, doubles[n] == true) end
	end
	local delai = tonumber(t.delai)
	local debut = RealTime()
	local page = { id = vehicule and "amende_vehicule" or "amende", theme = D.Theme("gendarmerie"), l = 560 }
	page.clavierLibre = not vehicule
	page.aDroite = not vehicule
	page.sansCroix = not vehicule
	page.h = 112 + #noms * (LIG_A + 6) + 76 + (delai and 44 or 0) + 40 + 86
	local repondu = false

	local function repondre(payer)
		if repondu then return end
		repondu = true
		KvnPolice.Envoyer(OP.AMD_REPONDRE, { payer = payer == true })
		fermer(false)
	end

	page.fermee = function(parUtilisateur)

		if vehicule and not repondu then
			repondu = true
			KvnPolice.Envoyer(OP.AMD_REPONDRE, { payer = false })
		end
	end


	page.touche = function(code)
		if code == KEY_ESCAPE and not vehicule then return true end
	end

	page.dessiner = function(maintenant)
		if vehicule then
			entete("Amende sur ce véhicule", "Paie-la pour monter.")
		else
			entete("Amende", "Remise par " .. tostring(t.par or "la gendarmerie"))
		end
		local y = 112
		for _, n in ipairs(noms) do
			Verre(36, y, page.l - 72, LIG_A, 14, 10, 26)
			local wp = prixLigne(KM.PrixAmende(n, doubles[n] == true), doubles[n] == true, page.l - 52, y, LIG_A, D.T2)
			TA(n, "fort", 15, 52, y + 12, page.l - 72 - wp - 46, 12.5, nil, 0, D.T1)
			y = y + LIG_A + 6
		end
		y = y + 10
		Cap("Total", 12, 36, y + 6, nil, D.T3)
		T(argent(total), "titre", 30, page.l - 36, y, nil, 2, D.T1)
		y = y + 66
		if delai then
			local reste = math.max(0, delai - (maintenant - debut))
			D.Barre(ex(36), ey(y), px(page.l - 72), px(8), reste / delai, reste < 15 and D.ROUGE or D.T.accent, 255, 22, true)
			T("Encore " .. math.ceil(reste) .. " s pour répondre.", "fort", 14, 36, y + 16, nil, 0, D.T2)
			y = y + 44
		end
		local a = argent(total)
		local riche = (tonumber(moi():getDarkRPVar("money")) or 0) >= total
		local note
		if not riche then
			note = vehicule and "Tu n'as pas assez d'argent sur toi." or "Pas assez d'argent sur toi : sans paiement, avis de recherche."
		elseif vehicule then
			note = "Payée, le véhicule est à nouveau libre."
		else
			note = "Refuser, ou laisser passer le temps : avis de recherche contre toi."
		end
		TA(note, "moyen", 14, 36, y, page.l - 72, 12, riche and D.T.texte or D.ROUGE_CLAIR, 0, riche and D.T2 or 255)
		local yb = page.h - 36 - 50
		if vehicule then
			Bouton("plustard", 36, yb, 170, 50, "Plus tard", "discret", true, function() fermer(true) end, nil, 15)
		else
			Bouton("refuser", 36, yb, 170, 50, "Refuser", "danger", true, repondre, false, 15)
		end
		Bouton("payer", page.l - 36 - 260, yb, 260, 50, "Payer " .. a, "plein", riche, repondre, true, 16)
	end

	page.garde = function()
		if vehicule then return true end
		return delai == nil or RealTime() - debut < delai + 3
	end
	return page
end




function KM.DessinMenotte()
	D = KvnPolice.Dessin
	if not D then return end
	D.PoserTheme(D.Theme("gendarmerie"))
	D.Fondu = 1
	local k = D.k
	local m = moi()
	local par = KvnPolice.EscorteurClient and KvnPolice.EscorteurClient(m)
	local titre = "Tu es menotté"
	local sous = IsValid(par) and "La gendarmerie t'escorte." or (m:InVehicle() and "Dans le véhicule de la gendarmerie." or nil)
	local w = 64 * k + D.Largeur(titre, "titre", 18) + 30 * k
	if sous then w = math.max(w, 64 * k + D.Largeur(sous, "fort", 14) + 30 * k) end
	local h = (sous and 66 or 48) * k
	local x, y = math.floor((ScrW() - w) / 2), math.floor(70 * k)
	pastille(x, y, w, h, 24)
	D.Icone("menottes", x + 20 * k, y + (h - 26 * k) / 2, 26 * k, D.T.accent, 255)
	local base = y + (sous and 28 or 30) * k
	D.Texte(titre, "titre", 18, x + 60 * k, base, D.T.texte, 0, D.T1)
	if sous then D.Texte(sous, "fort", 14, x + 60 * k, base + 22 * k, D.T.texte, 0, D.T2) end
end



KvnPolice.Recevoir = KvnPolice.Recevoir or {}
local R = KvnPolice.Recevoir

R[OP.MEN_FOUILLE] = function(t)
	D = KvnPolice.Dessin
	if not D or type(t) ~= "table" or not menotteur() then return end
	ouvrir(pageFouille(t))
end

R[OP.AMD_CARNET] = function(t)
	D = KvnPolice.Dessin
	if not D or type(t) ~= "table" then return end
	ouvrir(pageCarnet(t))
end

R[OP.AMD_AMENDE] = function(t)
	D = KvnPolice.Dessin
	if not D or type(t) ~= "table" then return end
	ouvrir(pagePaiement(t))
end

R[OP.MEN_FERMER] = function(t)
	local quoi = type(t) == "table" and t.quoi or nil
	if F.page and (quoi == nil or F.page.id == quoi) then fermer(false) end
end






local POIGNETS, ECHELLE = KM.Modeles.menottesW, 0.6
local poignets


hook.Add("PostPlayerDraw", "KvnPolice_Menottes", function(ply)
	if not ply:GetNW2Bool("kvn_menotte", false) then return end
	local g, d = ply:LookupBone("ValveBiped.Bip01_L_Hand"), ply:LookupBone("ValveBiped.Bip01_R_Hand")
	if not (g and d) then return end
	local pg, pd = ply:GetBonePosition(g), ply:GetBonePosition(d)
	if not (pg and pd) then return end
	if not IsValid(poignets) then
		poignets = ClientsideModel(POIGNETS, RENDERGROUP_OPAQUE)
		if not IsValid(poignets) then return end
		poignets:SetNoDraw(true)

		poignets:SetModelScale(ECHELLE)
	end


	local sens = pd - pg
	local angle = sens:Angle()
	angle:RotateAroundAxis(angle:Right(), -90)
	poignets:SetPos(pg + sens * 0.5)
	poignets:SetAngles(angle)
	poignets:SetupBones()
	poignets:DrawModel()
end)


hook.Add("OnReloaded", "KvnPolice_Menottes", function()
	if G.actif then apercuFin() end
end)

