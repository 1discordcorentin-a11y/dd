-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/cl_tablette.lua
















local G = KvnGangs
local D = G.Dessin
local OP = G.OP

G.Tablette = G.Tablette or {}
local TB = G.Tablette
TB.Pages = TB.Pages or {}
local T = TB.T or {}
TB.T = T


local L_TAB, H_TAB = 1240, 800
local CADRE = 16
local R_TAB, R_ECRAN = 34, 22
local MARGE = 14
local L_COTE = 250
local H_ENTETE = 74

local BLANC = Color(255, 255, 255)
local NOIR = Color(0, 0, 0)
local CADRE_C = Color(13, 15, 19)
local CADRE_FILET = Color(190, 200, 214)
local VOILE = Color(4, 8, 10)
local ROUGE = Color(240, 106, 90)
local OR = Color(255, 209, 102)




function TB.AjouterPage(p)
	for i, q in ipairs(TB.Pages) do
		if q.id == p.id then table.remove(TB.Pages, i) break end
	end
	TB.Pages[#TB.Pages + 1] = p
	table.sort(TB.Pages, function(a, b) return (a.ordre or 99) < (b.ordre or 99) end)
end

local function visibles(etat)
	local t = {}
	if not etat then return t end
	for _, p in ipairs(TB.Pages) do
		local ok, oui = pcall(p.pour or function() return true end, etat)
		if ok and oui then t[#t + 1] = p end
	end
	return t
end

local function pageParId(id)
	for _, p in ipairs(TB.Pages) do if p.id == id then return p end end
end

local function dansListe(liste, id)
	for _, p in ipairs(liste) do if p.id == id then return true end end
	return false
end



local fond = {}


local function preparerFond()
	local w, h = math.ceil(ScrW() / 4), math.ceil(ScrH() / 4)
	local nom = "kvn_gangs_fond_" .. w .. "x" .. h
	if fond.rt and fond.taille == nom then return end
	fond.rt = GetRenderTargetEx(nom, w, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 12, 0, IMAGE_FORMAT_RGB888)
	fond.mat = CreateMaterial(nom .. "_mat", "UnlitGeneric", { ["$basetexture"] = fond.rt:GetName(), ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
	fond.jeu = fond.jeu or CreateMaterial("kvn_gangs_ecran_jeu", "UnlitGeneric", { ["$basetexture"] = "_rt_FullFrameFB" })
	fond.taille = nom
end

local function photographier()
	preparerFond()
	render.UpdateScreenEffectTexture()
	render.PushRenderTarget(fond.rt)
		cam.Start2D()
			surface.SetMaterial(fond.jeu)
			surface.SetDrawColor(255, 255, 255)
			surface.DrawTexturedRect(0, 0, fond.rt:Width(), fond.rt:Height())
		cam.End2D()
	render.PopRenderTarget()
	render.BlurRenderTarget(fond.rt, 3, 3, 2)
	fond.pret = true
end




T.champs = T.champs or setmetatable({}, { __mode = "k" })

local function debutApres(s, n)
	return utf8.offset(s, n + 1)
end






function TB.Champ(x, y, w, h, opts)
	opts = opts or {}
	if not IsValid(T.cadre) then return nil end
	local S = D.S
	local css = opts.css or 16
	local multi = opts.multiligne == true
	local boite = vgui.Create("EditablePanel", T.cadre)
	boite:SetPos(x, y)
	boite:SetSize(w, h)
	local e = vgui.Create("DTextEntry", boite)
	e:Dock(FILL)
	if multi then e:DockMargin(math.floor(S(10)), math.floor(S(8)), math.floor(S(8)), math.floor(S(8)))
	else e:DockMargin(math.floor(S(10)), 0, math.floor(S(10)), 0) end
	e:SetFont(D.Police("moyen", css))
	e:SetMultiline(multi)
	if multi then e:SetVerticalScrollbarEnabled(false) end
	e:SetPaintBackground(false)
	e:SetDrawLanguageID(false)
	boite.Entree = e
	boite.kvnMax, boite.kvnN = opts.max or 120, 0
	e.AllowInput = function() if boite.kvnN >= boite.kvnMax then return true end end
	e.OnChange = function(self)
		local v = self:GetValue()
		local n = utf8.len(v) or #v
		if n > boite.kvnMax then
			local fin = debutApres(v, boite.kvnMax)
			if fin then v = string.sub(v, 1, fin - 1) end
			self:SetText(v)
			self:SetCaretPos(utf8.len(v) or #v)
			n = boite.kvnMax
		end
		boite.kvnN = n
		if boite.kvnChange then boite.kvnChange(v, n) end
	end
	if opts.surEntree then e.OnEnter = function(self) opts.surEntree(self:GetValue()) end end
	local cTexte, cSel, cCurseur = Color(255, 255, 255), Color(255, 255, 255), Color(255, 255, 255)
	e.Paint = function(self)
		local t = D.T
		local a = D.Fondu
		local c = t.texte
		cTexte.r, cTexte.g, cTexte.b, cTexte.a = c.r, c.g, c.b, 255 * a
		cSel.r, cSel.g, cSel.b, cSel.a = t.accent.r, t.accent.g, t.accent.b, 90
		cCurseur.r, cCurseur.g, cCurseur.b, cCurseur.a = t.accent.r, t.accent.g, t.accent.b, 255 * a
		self:DrawTextEntryText(cTexte, cSel, cCurseur)
	end
	local indication = opts.indication or ""
	boite.Paint = function(self, pw, ph)
		local t = D.T
		local focus = e:HasFocus()
		local a = D.Fondu
		D.Boite(0, 0, pw, ph, 14, NOIR, 62 * a)
		D.Filet(0, 0, pw, ph, 14, focus and t.accent or t.filet, (focus and 150 or 46) * a)
		if boite.kvnN == 0 and indication ~= "" then

			local ix = S(10) + 3
			local base = multi and (S(8) + 2 + css * 0.999 * D.k) or (ph / 2 + css * 0.36 * D.k)
			D.Texte(indication, "moyen", css, ix, base, t.texte, 0, D.T3 * a)
		end
	end
	boite.GetValue = function() return e:GetValue() end
	boite.SetValue = function(_, v) e:SetText(tostring(v or "")) e:OnChange() end
	boite.SetText = boite.SetValue
	boite.RequestFocus = function() e:RequestFocus() end
	boite.HasFocus = function() return e:HasFocus() end
	T.champs[boite] = true
	return boite
end

function TB.Placer(e, x, y, w, h)
	if not IsValid(e) then return end
	e:SetPos(x, y)
	e:SetSize(w, h)
end




function TB.Message(texte, ok)
	T.toast = { texte = tostring(texte or ""), ok = ok ~= false, t = RealTime() }
	D.Son(ok == false and "erreur" or "ok")
end


function TB.Modale(titre, texte, boutons)
	T.modale = { titre = titre, texte = texte, boutons = boutons or { { texte = "Fermer", style = "verre" } }, t = RealTime() }
	for e in pairs(T.champs) do
		if IsValid(e) then
			e:SetMouseInputEnabled(false)
			e:SetKeyboardInputEnabled(false)
			if IsValid(e.Entree) then e.Entree:SetMouseInputEnabled(false) e.Entree:SetKeyboardInputEnabled(false) end
		end
	end
	D.Son("ouvrir")
end

local function fermerModale()
	T.modale = nil
	for e in pairs(T.champs) do
		if IsValid(e) then
			e:SetMouseInputEnabled(true)
			e:SetKeyboardInputEnabled(true)
			if IsValid(e.Entree) then e.Entree:SetMouseInputEnabled(true) e.Entree:SetKeyboardInputEnabled(true) end
		end
	end
end



function TB.Ouverte() return IsValid(T.cadre) and T.ouvert == true end

local function retirerCrochets()
	hook.Remove("RenderScreenspaceEffects", "kvn_gangs_fond")
	hook.Remove("RenderScene", "kvn_gangs_fond")
	hook.Remove("player_hurt", "kvn_gangs_coup")
end

local function sortirPage()
	local p = T.page and pageParId(T.page)
	if p and p.Sortie then pcall(p.Sortie, p) end
	for e in pairs(T.champs) do if IsValid(e) then e:Remove() end end
end


function TB.Aller(id)
	if T.page == id then return end
	sortirPage()
	T.page = id
	T.pageA = RealTime()
	T.defile = 0
	local p = pageParId(id)
	if p and p.Entree and TB.Etat then
		local ok, err = pcall(p.Entree, p, TB.Etat)
		if not ok then ErrorNoHalt("[Kaven Gangs] page " .. id .. " : " .. tostring(err) .. "\n") end
	end
end

function TB.Fermer()
	if not IsValid(T.cadre) then T.ouvert = false retirerCrochets() return end
	if not T.ouvert then return end
	T.ouvert, T.opaque = false, false
	T.fermetureA = RealTime()
	T.modale = nil
	T.cadre:SetMouseInputEnabled(false)
	T.cadre:SetKeyboardInputEnabled(false)
	D.Son("fermer")
	G.Envoyer(OP.FERMER, {})
	local cadre = T.cadre
	timer.Simple(0.2, function()
		if T.ouvert then return end
		sortirPage()
		T.page = nil
		if IsValid(cadre) then cadre:Remove() end
		retirerCrochets()
	end)
end

local construire

function TB.Ouvrir()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() or not G.APage(ply) then return end
	if TB.Ouverte() then return end
	if IsValid(T.cadre) then T.cadre:Remove() end
	T.ouvert, T.opaque = true, false
	T.ouvertA, T.fermetureA = RealTime(), nil
	T.toast, T.modale, T.page = nil, nil, nil
	fond.pret = false
	T.photo = true


	local o = G.OrgaDe(ply)
	if TB.Etat and (not o or not TB.Etat.orga or TB.Etat.orga.id ~= o.id) then TB.Etat = nil end
	G.Envoyer(OP.OUVRIR, {})

	hook.Add("RenderScreenspaceEffects", "kvn_gangs_fond", function()
		if T.photo then T.photo = false photographier() end
	end)
	hook.Add("RenderScene", "kvn_gangs_fond", function()
		if T.ouvert and T.opaque and fond.pret then
			render.Clear(0, 0, 0, 255, true, true)
			return true
		end
	end)
	gameevent.Listen("player_hurt")
	hook.Add("player_hurt", "kvn_gangs_coup", function(d)
		if TB.Ouverte() and IsValid(LocalPlayer()) and d.userid == LocalPlayer():UserID() then TB.Fermer() end
	end)
	construire()
	D.Son("ouvrir")
end



T.Z = T.Z or D.NouvellesZones()
T.Zm = T.Zm or D.NouvellesZones()


local R = { x = 0, y = 0, w = 0, h = 0, sx = 0, sy = 0, sw = 0, sh = 0, cx = 0, cy = 0, cw = 0, ch = 0, lx = 0, ly = 0, lw = 0, lh = 0 }
TB.R = R

local function mesurer(glisse)
	local S = D.S
	R.w, R.h = S(L_TAB), S(H_TAB)
	R.x, R.y = math.floor((ScrW() - R.w) / 2), math.floor((ScrH() - R.h) / 2 + S(glisse))
	R.sx, R.sy, R.sw, R.sh = R.x + S(CADRE), R.y + S(CADRE), R.w - 2 * S(CADRE), R.h - 2 * S(CADRE)
	R.lx, R.ly, R.lw, R.lh = R.sx + S(MARGE), R.sy + S(MARGE), S(L_COTE), R.sh - 2 * S(MARGE)
	R.cx = R.lx + R.lw + S(MARGE + 10)
	R.cy = R.sy + S(MARGE)
	R.cw = R.sx + R.sw - S(MARGE + 10) - R.cx
	R.ch = R.sh - 2 * S(MARGE)
end


local function role(etat)
	local f = etat.famille
	if f and f.moi and f.moi.gradeNom then return f.moi.gradeNom end
	if etat.moi and etat.moi.chef then return etat.orga.genre == "gang" and "Chef du gang" or "Chef" end
	return "Membre"
end

local pastilleC = { r = 0, g = 0, b = 0 }

local function dessinerColonne(etat, t, Z)
	local S = D.S
	local x, y, w, h = R.lx, R.ly, R.lw, R.lh
	D.Verre(x, y, w, h, 20, 9, 30)

	local o = etat and etat.orga
	local d = S(70)
	local cxl = x + w / 2
	if o then
		D.Lueur(cxl, y + S(62), S(220), S(150), t.lueur, 40)
		D.Embleme(o.sigle, cxl - d / 2, y + S(22), d, t)
		local nom = D.Tronquer(o.nom, "titre", D.Ajuster(o.nom, "titre", 22, w - S(28), 17), w - S(28))
		D.Texte(nom, "titre", D.Ajuster(o.nom, "titre", 22, w - S(28), 17), cxl, y + S(132), t.texte, 1)
		local cle = o.genre .. (o.presents or 0)
		if T.sousCle ~= cle then
			T.sousCle = cle
			T.sous = (o.genre == "gang" and "Gang" or "Famille") .. " · " .. (o.presents or 0) .. " en ville"
		end
		D.Texte(T.sous, "moyen", 14, cxl, y + S(154), t.texte, 1, D.T2)
	end
	D.Rect(x + S(18), y + S(176), w - S(36), math.max(1, S(1)), t.filet, 28)

	local py = y + S(192)
	local hp = S(48)
	for _, p in ipairs(visibles(etat)) do
		local actif = T.page == p.id
		p.zid = p.zid or ("page_" .. p.id)
		local id = p.zid
		local sv = Z:Survol(id)
		if actif then
			D.Lueur(x + S(30), py + hp / 2, S(160), S(70), t.lueur, 26)
			D.Boite(x + S(10), py, w - S(20), hp, 14, t.verre, 22)
			D.Filet(x + S(10), py, w - S(20), hp, 14, t.filet, 52)
		elseif sv > 0 then
			D.Boite(x + S(10), py, w - S(20), hp, 14, t.verre, 10 * sv)
		end
		D.Icone(p.icone or "info", x + S(26), py + (hp - S(22)) / 2, S(22), actif and t.accent or t.texte, actif and 255 or (150 + 70 * sv))
		local nom = D.Tronquer(p.nom or p.id, "fort", 16, w - S(96))
		D.Texte(nom, "fort", 16, x + S(60), py + hp / 2 + 16 * 0.36 * D.k, t.texte, 0, actif and D.T1 or (D.T2 + 50 * sv))

		if p.pastille then
			local ok, c = pcall(p.pastille, etat)
			if ok and c then
				local r = S(5)
				local pulse = 0.65 + 0.35 * math.abs(math.sin(RealTime() * 2.6))
				D.Lueur(x + w - S(30), py + hp / 2, S(26), S(26), c, 120 * pulse, true)
				D.Image("disque", x + w - S(30) - r, py + hp / 2 - r, 2 * r, 2 * r, c, 255)
			end
		end
		Z:Ajouter(id, x + S(10), py, w - S(20), hp, function() TB.Aller(p.id) D.Son("clic") end)
		py = py + hp + S(6)
	end

	local by = y + h - S(92)
	D.Rect(x + S(18), by, w - S(36), math.max(1, S(1)), t.filet, 28)
	if etat then
		local nom = D.Tronquer(etat.moi and etat.moi.nom or LocalPlayer():Nick(), "fort", 15, w - S(36))
		D.Texte(nom, "fort", 15, x + S(18), by + S(30), t.texte, 0, D.T1)
		D.Texte(D.Tronquer(role(etat), "moyen", 13, w - S(36)), "moyen", 13, x + S(18), by + S(50), t.accent, 0, 230)
	end
	local tw = D.Touche("Échap", x + S(18), by + S(62), 12, 22, 200)
	D.Texte("pour fermer", "moyen", 13, x + S(18) + tw + S(8), by + S(62) + S(15), t.texte, 0, D.T3)
end

local function dessinerChargement(t)
	local cx, cy = R.cx + R.cw / 2, R.cy + R.ch / 2
	D.Image("anneau", cx - D.S(18), cy - D.S(40), D.S(36), D.S(36), t.accent, 200, (RealTime() * 240) % 360)
	D.Texte("Chargement…", "moyen", 16, cx, cy + D.S(22), t.texte, 1, D.T2)
end

local function dessinerEntete(p, etat, t)
	local S = D.S
	local titre = p.titre and p.titre(etat) or p.nom or ""
	local css = D.Ajuster(titre, "titre", 30, R.cw * 0.62, 22)
	D.Texte(D.Tronquer(titre, "titre", css, R.cw * 0.62), "titre", css, R.cx, R.cy + S(36), t.texte, 0)
	local sous = p.sousTitre and p.sousTitre(etat)
	if sous and sous ~= "" then
		D.Texte(D.Tronquer(sous, "moyen", 15, R.cw * 0.7), "moyen", 15, R.cx, R.cy + S(60), t.texte, 0, D.T2)
	end
end

local function dessinerToast(t)
	local m = T.toast
	if not m then return end
	local age = RealTime() - m.t
	if age > 2.8 then T.toast = nil return end
	local a = math.min(1, age / 0.16) * math.Clamp((2.8 - age) / 0.3, 0, 1)
	local S = D.S
	local w = math.min(R.cw, D.Largeur(m.texte, "fort", 15) + S(64))
	local h = S(42)
	local x, y = R.cx + (R.cw - w) / 2, R.sy + R.sh - S(MARGE) - h - S(8) + (1 - a) * S(8)
	local c = m.ok and D.VERT or D.ROUGE
	D.Fondu = a
	D.Ombre(x, y, w, h, 20, 140, 4)
	D.Boite(x, y, w, h, 20, t.fond, 245)
	D.Boite(x, y, w, h, 20, c, 30)
	D.Filet(x, y, w, h, 20, c, 120)
	D.Icone(m.ok and "coche" or "alerte", x + S(16), y + (h - S(18)) / 2, S(18), c, 255)
	D.Texte(D.Tronquer(m.texte, "fort", 15, w - S(56)), "fort", 15, x + S(42), y + h / 2 + 15 * 0.36 * D.k, t.texte, 0)
	D.Fondu = 1
end

local function dessinerModale(t)
	local m = T.modale
	if not m then return end
	local Z = T.Zm
	Z:Debut()
	local S = D.S
	local a = math.min(1, (RealTime() - m.t) / 0.18)
	local ea = D.Sortie(a)
	D.Fondu = ea
	D.Boite(R.sx, R.sy, R.sw, R.sh, R_ECRAN, VOILE, 150)
	local w = S(540)
	local lignes = D.Couper(m.texte or "", "moyen", 16, w - S(56))
	local h = S(88) + #lignes * S(22) + S(70)
	local x, y = R.sx + (R.sw - w) / 2, R.sy + (R.sh - h) / 2 + (1 - ea) * S(10)
	D.Ombre(x, y, w, h, 20, 200, 10, true)
	D.Boite(x, y, w, h, 20, t.fond, 252)
	D.Masque(x, y, w, h, 20)
	D.Degrade(x, y, w, h * 0.6, t.fondHaut, 255, true)
	D.Lueur(x + w * 0.2, y, w * 0.9, h * 0.9, t.lueur, 30)
	D.FinMasque()
	D.Filet(x, y, w, h, 20, t.filet, 60)
	D.Texte(D.Tronquer(m.titre or "", "titre", 22, w - S(56)), "titre", 22, x + S(28), y + S(46), t.texte, 0)
	for i, l in ipairs(lignes) do
		D.Texte(l, "moyen", 16, x + S(28), y + S(78) + (i - 1) * S(22), t.texte, 0, D.T2)
	end
	local bx = x + w - S(28)
	local by = y + h - S(28) - S(42)
	for i = #m.boutons, 1, -1 do
		local b = m.boutons[i]
		local bw = math.max(S(120), D.Largeur(b.texte, "titre", 15) + S(44))
		bx = bx - bw
		b.zid = b.zid or ("modale_" .. i)
		D.Bouton(Z, b.zid, bx, by, bw, S(42), b.texte, t, b.style or "verre", true, function()
			fermerModale()
			if b.action then b.action() end
		end)
		bx = bx - S(10)
	end
	D.Fondu = 1
	Z:Fin(T.cadre)
end

construire = function()
	local c = vgui.Create("EditablePanel")
	T.cadre = c
	TB.Cadre = c
	c:SetPos(0, 0)
	c:SetSize(ScrW(), ScrH())
	c:MakePopup()
	c:SetKeyboardInputEnabled(true)

	c.Paint = function(self, w, h)
		local tr = RealTime()
		local a = D.Sortie(math.Clamp((tr - T.ouvertA) / 0.28, 0, 1))
		if T.fermetureA then
			local f = math.Clamp((tr - T.fermetureA) / 0.2, 0, 1)
			a = 1 - f * f
		end
		T.opaque = T.ouvert and a >= 1
		T.alpha = a

		if fond.pret then
			surface.SetMaterial(fond.mat)
			surface.SetDrawColor(255, 255, 255, 255 * a)
			surface.DrawTexturedRect(0, 0, w, h)
		end
		surface.SetDrawColor(VOILE.r, VOILE.g, VOILE.b, 170 * a)
		surface.DrawRect(0, 0, w, h)

		local etat = TB.Etat
		local o = etat and etat.orga
		local t = D.PoserTheme(o and D.ThemeOrga(o.id) or D.ThemeOrga(G.IdDe(LocalPlayer())))
		mesurer((1 - a) * 14)
		D.Fondu = a
		local Z = T.Z
		Z:Debut()


		D.Ombre(R.x, R.y, R.w, R.h, R_TAB, 210, 16, true)
		D.Boite(R.x, R.y, R.w, R.h, R_TAB, CADRE_C, 255)
		D.Filet(R.x, R.y, R.w, R.h, R_TAB, CADRE_FILET, 60)
		D.Image("disque", R.x + R.w / 2 - D.S(3), R.y + D.S(5), D.S(6), D.S(6), CADRE_FILET, 70)

		D.Fenetre(R.sx, R.sy, R.sw, R.sh, t, R_ECRAN)

		dessinerColonne(etat, t, Z)
		if not etat then
			dessinerChargement(t)
		else
			local liste = visibles(etat)
			if not T.page or not dansListe(liste, T.page) then
				if liste[1] then TB.Aller(liste[1].id) end
			end
			local p = T.page and pageParId(T.page)
			if p then
				local entree = D.Sortie(math.Clamp((tr - (T.pageA or 0)) / 0.18, 0, 1))
				D.Fondu = a * entree
				local plein = p.pleinePage == true
				if not plein then dessinerEntete(p, etat, t) end
				local hy = plein and 0 or D.S(H_ENTETE + 10)
				local ok, err = pcall(p.Dessiner, p, R.cx, R.cy + hy + (1 - entree) * D.S(6), R.cw, R.ch - hy, etat, Z)
				if not ok then
					if not T.erreurVue then ErrorNoHalt("[Kaven Gangs] page " .. p.id .. " : " .. tostring(err) .. "\n") end
					T.erreurVue = true
				end
				D.Fondu = a
			end
		end
		dessinerToast(t)
		D.Fondu = 1
		if not T.modale then Z:Fin(self) end
	end


	c.PaintOver = function(self)
		if T.modale then
			local etat = TB.Etat
			local o = etat and etat.orga
			dessinerModale(D.PoserTheme(o and D.ThemeOrga(o.id) or D.THEME_STAFF))
		end
	end

	c.OnMousePressed = function(self, code)
		if code ~= MOUSE_LEFT or not T.ouvert then return end
		if T.modale then
			if not T.Zm:Clic() then

				local m = T.modale
				if m and RealTime() - m.t > 0.2 then fermerModale() end
			end
			return
		end
		T.Z:Clic()
	end

	c.OnMouseWheeled = function(self, delta)
		if T.modale then return end
		local p = T.page and pageParId(T.page)
		if p and p.Molette then pcall(p.Molette, p, delta) end
	end


	c.Think = function(self)
		local a = T.alpha or 1
		for e in pairs(T.champs) do if IsValid(e) then e:SetAlpha(255 * a) end end
		local tr = RealTime()
		if (self.kvnProchain or 0) > tr then return end
		self.kvnProchain = tr + 0.5
		local p = LocalPlayer()
		if T.ouvert and (not IsValid(p) or not p:Alive() or not G.APage(p)) then TB.Fermer() end
	end
end



local function recu(t, partie)
	TB.Etat = t
	if t.orga and t.orga.couleur then t.orga.couleurC = Color(t.orga.couleur[1], t.orga.couleur[2], t.orga.couleur[3]) end
	hook.Run("KvnGangsTablette", t, partie)

	local p = T.page and pageParId(T.page)
	if p and p.Maj then pcall(p.Maj, p, t, partie) end
end

G.Recevoir[OP.PAGES] = function(t)
	if not TB.Ouverte() then return end
	recu(t, nil)
end

G.Recevoir[OP.PAGE_MAJ] = function(t)
	if not TB.Ouverte() or not TB.Etat then return end
	local e = TB.Etat
	local parties = {}
	for k, v in pairs(t) do
		e[k] = v
		parties[#parties + 1] = k
	end
	recu(e, table.concat(parties, ","))
end


function TB.Action(op, tbl)
	G.Envoyer(op, tbl or {})
end



hook.Add("OnPauseMenuShow", "kvn_gangs_tablette", function()
	if TB.Ouverte() then
		if T.modale then fermerModale() return false end
		TB.Fermer()
		return false
	end
end)

hook.Add("OnScreenSizeChanged", "kvn_gangs_tablette", function()
	if IsValid(T.cadre) then
		sortirPage()
		T.cadre:Remove()
	end
	T.ouvert, T.page = false, nil
	retirerCrochets()
	fond.rt = nil
end)













local E3 = TB.Ecran3D or {}
TB.Ecran3D = E3
local RTW, RTH = 928, 608


local function creerEcran()
	if E3.rt then return end
	E3.rt = GetRenderTargetEx("kvn_gangs_ecran3d", RTW, RTH, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, bit.bor(4, 8, 16), 0, IMAGE_FORMAT_RGBA8888)
	E3.mat = CreateMaterial("kvn_gangs_ecran3d_mat", "UnlitGeneric", { ["$basetexture"] = E3.rt:GetName() })
	surface.CreateFont("KvnGangs.E3Titre", { font = "Kaven Titre", size = math.floor(64 * 1.145), weight = 400, antialias = true, extended = true })
	surface.CreateFont("KvnGangs.E3Sigle", { font = "Kaven Titre", size = math.floor(92 * 1.145), weight = 400, antialias = true, extended = true })
	surface.CreateFont("KvnGangs.E3Texte", { font = "Kaven Texte Moyen", size = math.floor(28 * 1.251), weight = 400, antialias = true, extended = true })
end

local function peindreEcran()
	hook.Remove("PreRender", "kvn_gangs_ecran")
	local ply = LocalPlayer()
	local o = IsValid(ply) and G.OrgaDe(ply)
	if not o then return end
	creerEcran()
	local t = D.ThemeOrga(o.id)
	render.PushRenderTarget(E3.rt)
		render.Clear(t.fond.r, t.fond.g, t.fond.b, 255)
		cam.Start2D()

			local mL, mB = D.Mat.lueur, D.Mat.blason
			if mL then
				surface.SetMaterial(mL)
				surface.SetDrawColor(t.lueur.r, t.lueur.g, t.lueur.b, 70)
				surface.DrawTexturedRect(RTW / 2 - 420, 20, 840, 420)
			end
			if mB then
				surface.SetMaterial(mB)
				surface.SetDrawColor(t.accent2.r, t.accent2.g, t.accent2.b, 255)
				surface.DrawTexturedRect(RTW / 2 - 90, 70, 180, 209)
				local mF = D.Mat.blason_filet
				if mF then
					surface.SetMaterial(mF)
					surface.SetDrawColor(t.boutonHaut.r, t.boutonHaut.g, t.boutonHaut.b, 255)
					surface.DrawTexturedRect(RTW / 2 - 90, 70, 180, 209)
				end
			end
			draw.SimpleText(G.Sigle(o.id), "KvnGangs.E3Sigle", RTW / 2, 70 + 209 * 0.47, t.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(o.nom, "KvnGangs.E3Titre", RTW / 2, 360, t.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("Clic gauche : ouvrir", "KvnGangs.E3Texte", RTW / 2, 450, t.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End2D()
	render.PopRenderTarget()
	E3.peintA = RealTime()
	E3.orga = o.id
end


local function demanderPeinture()
	if E3.demande then return end
	E3.demande = true
	hook.Add("PreRender", "kvn_gangs_ecran", function() E3.demande = nil peindreEcran() end)
end




local function maillageEcran()
	if E3.maillage then return E3.maillage end
	local MM = 1 / 25.4
	local EL = 268.6 * MM
	local EH = EL * 608 / 928
	local ER = 17 * MM - (281.6 * MM - EL) / 2
	local KC3 = KavenCapital and KavenCapital.Tablette3D
	local z = ((KC3 and KC3.E) or 5.1 * MM) / 2 + 0.006
	local pts = {}
	for _, c in ipairs({ { EL / 2, EH / 2, 0 }, { -EL / 2, EH / 2, 90 }, { -EL / 2, -EH / 2, 180 }, { EL / 2, -EH / 2, 270 } }) do
		local sx = (c[3] == 0 or c[3] == 270) and -1 or 1
		local sy = (c[3] == 0 or c[3] == 90) and -1 or 1
		local ox, oy = c[1] + sx * ER, c[2] + sy * ER
		for i = 0, 8 do
			local a = math.rad(c[3] + 90 * i / 8)
			pts[#pts + 1] = { ox + math.cos(a) * ER, oy + math.sin(a) * ER }
		end
	end
	local function v(x, y)
		return { pos = Vector(x, y, z), normal = Vector(0, 0, 1), u = (x + EL / 2) / EL, v = (EH / 2 - y) / EH, color = color_white }
	end
	local tris = {}
	for i = 1, #pts do
		local a, b = pts[i], pts[i % #pts + 1]
		tris[#tris + 1] = v(0, 0)
		tris[#tris + 1] = v(b[1], b[2])
		tris[#tris + 1] = v(a[1], a[2])
	end
	local m = Mesh()
	m:BuildFromTriangles(tris)
	E3.maillage = m
	return m
end

local function detenteur(o)
	local cle = o and o.cle
	if cle == "vue" then return LocalPlayer() end
	if isentity(cle) and IsValid(cle) and cle:IsPlayer() then return cle end
	return nil
end

TB.Origines = TB.Origines or {}
local O = TB.Origines
local AIDE, AIDE_OMBRE = Color(244, 247, 243), Color(7, 17, 21)
local aidePolice

function TB.Intercepter()
	local KC = KavenCapital
	if not KC then return end


	if not O.branche and KC.OuvrirTablette and KC.FermerTablette and KC.TabletteOuverte then
		O.branche = true
		O.Ouvrir, O.Fermer, O.Ouverte = KC.OuvrirTablette, KC.FermerTablette, KC.TabletteOuverte

		KC.OuvrirTablette = function(ecran)
			if G.APage(LocalPlayer()) then return TB.Ouvrir() end
			return O.Ouvrir(ecran)
		end
		KC.FermerTablette = function(...)
			if TB.Ouverte() then TB.Fermer() end
			return O.Fermer(...)
		end
		KC.TabletteOuverte = function(...)
			if TB.Ouverte() then return true end
			return O.Ouverte(...)
		end
	end





	if KC.TabletteKavenCapital and not O.TabletteKC then
		O.TabletteKC = KC.TabletteKavenCapital
		KC.TabletteKavenCapital = function(ply, ...)
			if G.APage(ply) then return false end
			return O.TabletteKC(ply, ...)
		end
	end

	local T3 = KC.Tablette3D
	if T3 and T3.AideHUD and not O.Aide then
		O.Aide = T3.AideHUD
		T3.AideHUD = function(w)
			if not G.APage(LocalPlayer()) then return O.Aide(w) end
			local PP = T3.P
			if not PP or PP.etat ~= "bas" or not PP.aideA then return end
			local a = math.Clamp(1 - (RealTime() - PP.aideA - 6) / 1.5, 0, 1)
			if a <= 0 then return end
			if not aidePolice then
				aidePolice = true
				surface.CreateFont("KvnGangs.Aide", { font = "Kaven Texte Moyen", size = math.max(14, math.floor(ScrH() / 1080 * 18)), weight = 400, antialias = true, extended = true })
			end
			AIDE.a, AIDE_OMBRE.a = 215 * a, 170 * a
			draw.SimpleTextOutlined("Clic gauche : ouvrir la tablette de la famille", "KvnGangs.Aide", ScrW() / 2, ScrH() - 74, AIDE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, AIDE_OMBRE)
		end
	end
	if T3 and T3.Dessiner and not O.Dessiner then
		O.Dessiner = T3.Dessiner
		T3.Dessiner = function(m, o)

			local ply = o and o.ecran == "proprio" and detenteur(o)
			if not (ply and ply == LocalPlayer() and G.APage(ply)) then return O.Dessiner(m, o) end
			local id = G.IdDe(ply)
			local pret = E3.peintA and E3.orga == id
			if E3.orga ~= id or RealTime() - (E3.peintA or -100) >= 30 then demanderPeinture() end


			local ecran, matiere, reflet = o.ecran, o.ecranMat, o.reflet
			o.ecran, o.reflet = "noir", 0
			if pret and T3.EcranMat then
				o.ecranMat = E3.mat
			elseif pret then
				cam.PushModelMatrix(m, true)
					render.SetMaterial(E3.mat)
					maillageEcran():Draw()
				cam.PopModelMatrix()
			end
			local ok, err = pcall(O.Dessiner, m, o)
			o.ecran, o.ecranMat, o.reflet = ecran, matiere, reflet
			if not ok then error(err, 0) end
		end
	end
end

TB.Intercepter()

hook.Add("InitPostEntity", "kvn_gangs_tablette", function() TB.Intercepter() end)









local POLICES = {
	{ "titre", 22 }, { "moyen", 14 }, { "fort", 16 }, { "fort", 15 }, { "moyen", 13 }, { "titre", 12 },
	{ "moyen", 16 }, { "titre", 30 }, { "moyen", 15 }, { "titre", 36 }, { "gras", 16 }, { "moyen", 12.5 },
	{ "titre", 10.5 }, { "gras", 14.5 }, { "titre", 10 }, { "fort", 12.5 }, { "fort", 14 }, { "titre", 16 },
}

local ETAPES = {
	function() creerEcran() return true end,
	function() local T3 = KavenCapital and KavenCapital.Tablette3D return not (T3 and T3.Preparer) or T3.Preparer() end,
	function() preparerFond() return true end,
}
for i = 1, #POLICES, 3 do
	ETAPES[#ETAPES + 1] = function()
		for j = i, math.min(i + 2, #POLICES) do
			surface.SetFont(D.Police(POLICES[j][1], POLICES[j][2]))
			surface.GetTextSize("Aé")
		end
		return true
	end
end

local etape = 1
timer.Create("kvn_gangs_preparation", 1, 0, function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not G.APage(ply) then return end
	if E3.rt and E3.orga ~= G.IdDe(ply) then demanderPeinture() end
	local f = ETAPES[etape]
	if f and f() then etape = etape + 1 end
end)
hook.Add("OnScreenSizeChanged", "kvn_gangs_preparation", function()

	etape = math.min(etape, 3)
end)


concommand.Add("kvn_tablette_famille", function() TB.Ouvrir() end)

