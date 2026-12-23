-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_enquete.lua









local E = KvnPolice.Enquete
local OP = KvnPolice.OP
local R = KvnPolice.Recevoir


if E.Modeles then
	for _, m in pairs(E.Modeles) do
		if IsValid(m) then m:Remove() end
	end
end
if IsValid(E.Panneau) then E.Panneau:Remove() end
hook.Remove("PostDrawTranslucentRenderables", "KvnEnquete")

E.Modeles = {}
E.Vus = {}
E.VusEmpreintes = {}



local POLICES = {}
local function police(style, taille)
	taille = math.max(10, math.floor(taille + 0.5))
	local k = style .. taille
	if POLICES[k] then return POLICES[k] end
	local nom = "KvnEnq_" .. k
	local familles = { titre = "Kaven Titre", gras = "Kaven Texte Gras", fort = "Kaven Texte Fort", texte = "Kaven Texte" }
	surface.CreateFont(nom, { font = familles[style] or "Kaven Texte", size = taille, weight = 400, antialias = true, extended = true })
	POLICES[k] = nom
	return nom
end
E.Police = police



local BLEU_GN = Color(18, 42, 98)
local BLANC = Color(246, 247, 244)

local function cible(nom, w, h)
	return GetRenderTargetEx(nom, w, h, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_NONE, 0, 0, IMAGE_FORMAT_RGBA8888)
end

local function matiere(nom, rt, translucide)
	return CreateMaterial(nom, "UnlitGeneric", {
		["$basetexture"] = rt:GetName(), ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1,
		["$translucent"] = translucide and 1 or 0,
	})
end

local function disque(cx, cy, r, n)
	local p = {}
	for k = 0, n - 1 do
		local a = k / n * math.pi * 2
		p[#p + 1] = { x = cx + math.cos(a) * r, y = cy + math.sin(a) * r }
	end
	return p
end



local function peindreBande()
	local rt = cible("kvn_enq_bande_v1", 1024, 64)
	render.PushRenderTarget(rt)
	render.Clear(BLANC.r, BLANC.g, BLANC.b, 255)
	cam.Start2D()
	draw.NoTexture()
	surface.SetDrawColor(BLEU_GN)
	for x = -64, 1024 + 64, 44 do
		if x < 196 or x > 806 then
			surface.DrawPoly({ { x = x, y = 0 }, { x = x + 22, y = 0 }, { x = x - 42, y = 64 }, { x = x - 64, y = 64 } })
		end
	end
	surface.DrawRect(0, 0, 1024, 5)
	surface.DrawRect(0, 59, 1024, 5)
	surface.SetDrawColor(BLANC)
	surface.DrawRect(204, 5, 616, 54)
	draw.SimpleText("GENDARMERIE – ZONE INTERDITE", police("gras", 40), 512, 33, BLEU_GN, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End2D()
	render.PopRenderTarget()
	return matiere("kvn_enq_bande_v1", rt, false)
end


local function peindreTache()
	local rt = cible("kvn_enq_tache_v1", 128, 128)
	render.PushRenderTarget(rt)
	render.Clear(0, 0, 0, 0)
	cam.Start2D()
	draw.NoTexture()
	local gouttes = { { 64, 64, 30 }, { 44, 54, 18 }, { 86, 74, 20 }, { 70, 92, 13 }, { 30, 84, 8 }, { 100, 40, 7 },
		{ 96, 100, 5 }, { 22, 40, 5 } }
	for _, g in ipairs(gouttes) do
		surface.SetDrawColor(92, 6, 8, 225)
		surface.DrawPoly(disque(g[1], g[2], g[3], 24))
		surface.SetDrawColor(120, 12, 12, 140)
		surface.DrawPoly(disque(g[1] - g[3] * 0.2, g[2] - g[3] * 0.2, g[3] * 0.55, 18))
	end
	cam.End2D()
	render.PopRenderTarget()
	return matiere("kvn_enq_tache_v1", rt, true)
end


local function peindreEmpreinte()
	local rt = cible("kvn_enq_empreinte_v1", 128, 128)
	render.PushRenderTarget(rt)
	render.Clear(0, 0, 0, 0)
	cam.Start2D()
	surface.SetDrawColor(255, 255, 255, 255)
	for r = 6, 54, 6 do
		local trou = (r * 37) % 360
		local px, py
		for a = 0, 360, 8 do
			local x = 64 + math.cos(math.rad(a)) * r * 0.78
			local y = 64 + math.sin(math.rad(a)) * r
			if px and math.abs(a - trou) > 18 then
				surface.DrawLine(px, py, x, y)
				surface.DrawLine(px + 1, py, x + 1, y)
			end
			px, py = x, y
		end
	end
	cam.End2D()
	render.PopRenderTarget()
	return matiere("kvn_enq_empreinte_v1", rt, true)
end


local function peindrePlots()
	local rt = cible("kvn_enq_plots_v1", 1024, 512)
	render.PushRenderTarget(rt)
	render.Clear(255, 198, 0, 255)
	cam.Start2D()
	for k = 0, 31 do
		local x, y = (k % 8) * 128, math.floor(k / 8) * 128
		surface.SetDrawColor(20, 20, 20, 255)
		surface.DrawRect(x, y, 128, 6)
		surface.DrawRect(x, y + 122, 128, 6)
		surface.DrawRect(x, y, 4, 128)
		surface.DrawRect(x + 124, y, 4, 128)
		draw.SimpleText(tostring(k + 1), police("gras", 84), x + 64, y + 58, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("GENDARMERIE", police("gras", 13), x + 64, y + 107, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	cam.End2D()
	render.PopRenderTarget()
	return matiere("kvn_enq_plots_v1", rt, false)
end

local MATIERES = {}
local PEINTRES = { bande = peindreBande, tache = peindreTache, empreinte = peindreEmpreinte, plots = peindrePlots }

function E.Matiere(nom)
	local m = MATIERES[nom]
	if m then return m end
	m = PEINTRES[nom]()
	MATIERES[nom] = m
	return m
end



local HALO = Material("sprites/light_glow02_add")
local HALO_C = Color(255, 205, 40, 90)
local SANG_C = Color(255, 255, 255, 235)
local EMPREINTE_C = Color(150, 230, 255, 220)
local HAUT = Vector(0, 0, 1)

local function kitEnMain()
	local p = LocalPlayer()
	if not IsValid(p) then return false end
	local w = p:GetActiveWeapon()
	return IsValid(w) and w:GetClass() == E.Kit
end
E.KitEnMain = kitEnMain

local function dessiner(profondeur, ciel)
	if ciel or profondeur then return end
	local kit = kitEnMain()
	if #E.Vus > 0 then
		render.SetMaterial(E.Matiere("tache"))
		for _, i in ipairs(E.Vus) do
			if i.g ~= 1 then
				render.DrawQuadEasy(i.pos + HAUT * 0.4, HAUT, i.g == 3 and 9 or 18, i.g == 3 and 9 or 18, SANG_C, i.a)
			end
		end
		if kit then
			local pulse = 0.6 + 0.4 * math.abs(math.sin(CurTime() * 2.4))
			HALO_C.a = 70 * pulse
			render.SetMaterial(HALO)
			for _, i in ipairs(E.Vus) do render.DrawSprite(i.pos + HAUT * 2, 14, 14, HALO_C) end
		end
	end
	if kit and #E.VusEmpreintes > 0 then
		render.SetMaterial(E.Matiere("empreinte"))
		for _, idx in ipairs(E.VusEmpreintes) do
			local e = Entity(idx)
			if IsValid(e) then render.DrawSprite(e:WorldSpaceCenter(), 7, 8, EMPREINTE_C) end
		end
	end
end

local function brancher()
	if #E.Vus > 0 or #E.VusEmpreintes > 0 then
		hook.Add("PostDrawTranslucentRenderables", "KvnEnquete", dessiner)
	else
		hook.Remove("PostDrawTranslucentRenderables", "KvnEnquete")
	end
end

R[OP.ENQ_INDICES] = function(t)
	local vus, garder = {}, {}
	for _, l in ipairs(istable(t.i) and t.i or {}) do
		local id, g, x, y, z, a, m = tonumber(l[1]), tonumber(l[2]), tonumber(l[3]), tonumber(l[4]), tonumber(l[5]),
			tonumber(l[6]) or 0, tonumber(l[7]) or 1
		if id and g and x and y and z then
			local i = { id = id, g = g, pos = Vector(x, y, z), a = a, m = m }
			vus[#vus + 1] = i
			if g == 1 then
				garder[id] = true
				local mdl = E.Modeles[id]
				if not IsValid(mdl) then
					mdl = ClientsideModel(E.Douilles[m] or E.Douilles[1], RENDERGROUP_OPAQUE)
					if IsValid(mdl) then
						mdl:SetPos(i.pos + HAUT * 0.6)
						mdl:SetAngles(Angle(0, a, 90))
						mdl:SetModelScale(1.15, 0)
						E.Modeles[id] = mdl
					end
				end
			end
		end
	end
	for id, mdl in pairs(E.Modeles) do
		if not garder[id] then
			if IsValid(mdl) then mdl:Remove() end
			E.Modeles[id] = nil
		end
	end
	local e = {}
	for _, v in ipairs(istable(t.e) and t.e or {}) do
		local n = tonumber(v)
		if n then e[#e + 1] = n end
	end
	E.Vus, E.VusEmpreintes = vus, e
	brancher()
end



local FOND = Color(13, 19, 33, 250)
local CARTE = Color(22, 31, 52, 255)
local CARTE_H = Color(30, 42, 70, 255)
local LIGNE = Color(255, 255, 255, 18)
local TEXTE = Color(232, 236, 244)
local DOUX = Color(150, 163, 188)
local OR = Color(226, 186, 92)
local ROUGE = Color(232, 84, 72)
local BOUTON = Color(52, 96, 190)
local BOUTON_H = Color(70, 118, 220)
local GRIS = Color(60, 66, 82)

E.Donnees = E.Donnees or nil
E.RecuT = 0

local function echelle()
	return math.max(0.72, math.min(ScrW() / 1920, ScrH() / 1080))
end

local function bouton(parent, texte, s, rappel, actif)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.Texte, b.Actif = texte, actif ~= false
	b.Paint = function(self, w, h)
		local c = not self.Actif and GRIS or (self:IsHovered() and BOUTON_H or BOUTON)
		draw.RoundedBox(math.floor(6 * s), 0, 0, w, h, c)
		draw.SimpleText(self.Texte, police("gras", 15 * s), w / 2, h / 2, self.Actif and TEXTE or DOUX, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function(self)
		if self.Actif then
			surface.PlaySound("buttons/button14.wav")
			rappel()
		end
	end
	return b
end

local function minutes(sec)
	sec = math.max(0, math.floor(sec))
	return string.format("%d min %02d", math.floor(sec / 60), sec % 60)
end


local function carteDossier(parent, d, s, seuil)
	local c = vgui.Create("DPanel", parent)
	c:Dock(TOP)
	c:DockMargin(0, 0, 0, math.floor(10 * s))
	c:DockPadding(math.floor(16 * s), math.floor(46 * s), math.floor(16 * s), math.floor(12 * s))
	local entete = "Dossier n° " .. d.id .. "  ·  " .. (d.agent or "?") .. "  ·  " .. os.date("%H:%M", d.t or 0) ..
		"  ·  " .. (d.nb or 0) .. " scellé" .. ((d.nb or 0) > 1 and "s" or "")
	c.Paint = function(self, w, h)
		draw.RoundedBox(math.floor(8 * s), 0, 0, w, h, CARTE)
		surface.SetDrawColor(d.fini and OR or BOUTON)
		surface.DrawRect(0, math.floor(8 * s), math.floor(3 * s), h - math.floor(16 * s))
		draw.SimpleText(entete, police("gras", 16 * s), 16 * s, 14 * s, TEXTE)
		if not d.fini then

			local reste = math.floor((d.reste or 0) - (RealTime() - E.RecuT))
			if reste ~= self.Reste then
				self.Reste = reste
				self.ResteTexte = "Analyse en cours au labo  ·  " .. minutes(reste)
			end
			draw.SimpleText(self.ResteTexte, police("texte", 15 * s), w - 16 * s, 15 * s, DOUX, TEXT_ALIGN_RIGHT)
		else
			draw.SimpleText(d.motif == "meurtre" and "MEURTRE" or "TIRS", police("gras", 14 * s), w - 16 * s, 15 * s,
				d.motif == "meurtre" and ROUGE or OR, TEXT_ALIGN_RIGHT)
		end
	end
	if not d.fini then
		c:SetTall(math.floor(58 * s))
		return c
	end
	local h = 46 * s
	for _, r in ipairs(d.resultat or {}) do
		local l = vgui.Create("DPanel", c)
		l:Dock(TOP)
		local lignes = istable(r.lignes) and r.lignes or {}
		local hl = math.floor((24 + 19 * #lignes) * s)
		l:SetTall(hl)
		h = h + hl
		local tete = "Scellé " .. (r.n or "?") .. "  ·  " .. (r.titre or "") .. "  ·  " .. (r.lieu or "")
		l.Paint = function(_, w, hh)
			surface.SetDrawColor(LIGNE)
			surface.DrawRect(0, 0, w, 1)
			draw.SimpleText(tete, police("fort", 14 * s), 0, 5 * s, OR)
			for k, t in ipairs(lignes) do
				draw.SimpleText(t, police("texte", 14 * s), 12 * s, (5 + 19 * k) * s, TEXTE)
			end
		end
	end
	local suspects = istable(d.suspects) and d.suspects or {}
	local titre = vgui.Create("DPanel", c)
	titre:Dock(TOP)
	titre:SetTall(math.floor(30 * s))
	h = h + 30 * s
	local tt = #suspects == 0 and "Aucun profil identifié." or
		((suspects[1].score or 0) >= seuil and "Suspect principal et pistes" or "Pistes (aucune preuve forte)")
	titre.Paint = function(_, w)
		surface.SetDrawColor(LIGNE)
		surface.DrawRect(0, 0, w, 1)
		draw.SimpleText(tt, police("gras", 15 * s), 0, 8 * s, TEXTE)
	end
	for k, sp in ipairs(suspects) do
		local l = vgui.Create("DPanel", c)
		l:Dock(TOP)
		l:SetTall(math.floor(34 * s))
		h = h + 34 * s
		local fort = (sp.score or 0) >= seuil
		local pc = (sp.score or 0) .. " %"
		l.Paint = function(_, w, hh)
			local bx, bw = 250 * s, w - 250 * s - 190 * s
			draw.SimpleText(sp.nom or "?", police(k == 1 and "gras" or "fort", 15 * s), 0, hh / 2, k == 1 and TEXTE or DOUX, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.RoundedBox(math.floor(3 * s), bx, hh / 2 - 4 * s, bw, 8 * s, GRIS)
			draw.RoundedBox(math.floor(3 * s), bx, hh / 2 - 4 * s, math.max(4, bw * (sp.score or 0) / 100), 8 * s, fort and ROUGE or OR)
			draw.SimpleText(pc, police("gras", 14 * s), bx + bw + 10 * s, hh / 2, fort and ROUGE or OR, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		if sp.ville then
			local b = bouton(l, "Avis de recherche", s, function()
				KvnPolice.Envoyer(OP.ENQ_AVIS, { dossier = d.id, suspect = sp.sid })
			end)
			b:Dock(RIGHT)
			b:SetWide(math.floor(130 * s))
			b:DockMargin(0, math.floor(3 * s), 0, math.floor(3 * s))
		end
	end
	c:SetTall(math.floor(h + 14 * s))
	return c
end

local function remplir(p)
	local d = E.Donnees
	if not IsValid(p) or not d then return end
	local s = p.Echelle
	p.TextePoche = "Scellés en poche  " .. #(istable(d.poche) and d.poche or {}) .. " / " .. (tonumber(d.max) or E.Config.PocheMax)
	p.Gauche:Clear()
	p.Droite:Clear()
	local poche = istable(d.poche) and d.poche or {}
	for _, sc in ipairs(poche) do
		local l = vgui.Create("DPanel", p.Gauche)
		l:Dock(TOP)
		l:SetTall(math.floor(46 * s))
		l:DockMargin(0, 0, 0, math.floor(6 * s))
		local num = "n° " .. (sc.n or "?")
		l.Paint = function(self, w, h)
			draw.RoundedBox(math.floor(6 * s), 0, 0, w, h, self:IsHovered() and CARTE_H or CARTE)
			draw.SimpleText(num, police("gras", 13 * s), 12 * s, 8 * s, OR)
			draw.SimpleText(sc.titre or "", police("fort", 14 * s), 62 * s, 7 * s, TEXTE)
			draw.SimpleText(sc.lieu or "", police("texte", 13 * s), 62 * s, 25 * s, DOUX)
		end
	end
	if #poche == 0 then
		local l = vgui.Create("DLabel", p.Gauche)
		l:Dock(TOP)
		l:SetTall(math.floor(60 * s))
		l:SetWrap(true)
		l:SetFont(police("texte", 14 * s))
		l:SetTextColor(DOUX)
		l:SetText("Aucun scellé. Mallette en main, vise un indice et tiens le clic gauche.")
	end
	p.Deposer.Actif = #poche > 0 and d.labo == true
	p.Deposer.Texte = d.labo and "Déposer au labo" or "Labo : au commissariat"
	local l = istable(d.dossiers) and d.dossiers or {}
	for _, x in ipairs(l) do carteDossier(p.Droite, x, s, tonumber(d.seuil) or 60) end
	if #l == 0 then
		local v = vgui.Create("DLabel", p.Droite)
		v:Dock(TOP)
		v:SetTall(math.floor(40 * s))
		v:SetFont(police("texte", 15 * s))
		v:SetTextColor(DOUX)
		v:SetText("Aucun dossier en cours à la compagnie.")
	end
end

R[OP.ENQ_DOSSIER] = function(t)
	E.Donnees = t
	E.RecuT = RealTime()
	if IsValid(E.Panneau) then remplir(E.Panneau) end
end

function E.FermerDossier()
	if IsValid(E.Panneau) then E.Panneau:Remove() end
end


function E.OuvrirDossier()
	if IsValid(E.Panneau) then return E.FermerDossier() end

	local M = KAVEN and KAVEN.Menus
	if M and M.Enregistrer and M.FermerAutres then
		M.Enregistrer("enquete", function() return IsValid(E.Panneau) end, E.FermerDossier)
		M.FermerAutres("enquete")
	end
	local s = echelle()
	local p = vgui.Create("EditablePanel")
	E.Panneau = p
	p.Echelle = s
	p.TextePoche = "Scellés en poche"
	local w, h = math.floor(1040 * s), math.floor(680 * s)
	p:SetSize(w, h)
	p:Center()
	p:MakePopup()
	p:SetKeyboardInputEnabled(false)
	p.Paint = function(_, pw, ph)
		draw.RoundedBox(math.floor(12 * s), 0, 0, pw, ph, FOND)

		surface.SetDrawColor(BLEU_GN)
		surface.DrawRect(math.floor(12 * s), 0, pw - math.floor(24 * s), math.floor(4 * s))
		draw.SimpleText("DOSSIER D'ENQUÊTE", police("titre", 30 * s), 28 * s, 22 * s, TEXTE)
		draw.SimpleText("Gendarmerie de Kaven  ·  police technique et scientifique", police("texte", 15 * s), 30 * s, 60 * s, DOUX)
		draw.SimpleText(p.TextePoche, police("gras", 15 * s), 28 * s, 100 * s, OR)
		draw.SimpleText("Dossiers de la compagnie", police("gras", 15 * s), 340 * s, 100 * s, OR)
		surface.SetDrawColor(LIGNE)
		surface.DrawRect(math.floor(324 * s), math.floor(96 * s), 1, ph - math.floor(120 * s))
	end

	local fermer = vgui.Create("DButton", p)
	fermer:SetText("")
	fermer:SetSize(math.floor(36 * s), math.floor(36 * s))
	fermer:SetPos(w - math.floor(52 * s), math.floor(20 * s))
	fermer.Paint = function(self, bw, bh)
		draw.RoundedBox(math.floor(6 * s), 0, 0, bw, bh, self:IsHovered() and ROUGE or CARTE)
		draw.SimpleText("×", police("gras", 22 * s), bw / 2, bh / 2 - 1, TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	fermer.DoClick = E.FermerDossier

	local g = vgui.Create("DScrollPanel", p)
	g:SetPos(math.floor(24 * s), math.floor(128 * s))
	g:SetSize(math.floor(284 * s), h - math.floor(210 * s))
	p.Gauche = g

	local dep = bouton(p, "Déposer au labo", s, function() KvnPolice.Envoyer(OP.ENQ_ANALYSER, {}) end, false)
	dep:SetPos(math.floor(24 * s), h - math.floor(70 * s))
	dep:SetSize(math.floor(284 * s), math.floor(44 * s))
	p.Deposer = dep

	local d = vgui.Create("DScrollPanel", p)
	d:SetPos(math.floor(340 * s), math.floor(128 * s))
	d:SetSize(w - math.floor(364 * s), h - math.floor(150 * s))
	p.Droite = d


	p.Think = function(self)
		local t = RealTime()
		if (self.ProchainT or 0) > t then return end
		self.ProchainT = t + 1
		local don = E.Donnees
		if not don then return end
		for _, x in ipairs(istable(don.dossiers) and don.dossiers or {}) do
			if not x.fini and (x.reste or 0) - (t - E.RecuT) <= 0 then
				KvnPolice.Envoyer(OP.ENQ_DOSSIER_DEMANDER, {})
				self.ProchainT = t + 3
				return
			end
		end
	end

	remplir(p)
	KvnPolice.Envoyer(OP.ENQ_DOSSIER_DEMANDER, {})
end

concommand.Add("kvn_enquete_dossier", function()
	if E.PeutEnqueter(LocalPlayer()) then E.OuvrirDossier() end
end)

