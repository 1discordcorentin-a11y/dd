-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_pages.lua






























KvnPolice = KvnPolice or {}
local K = KvnPolice
K.Recevoir = K.Recevoir or {}

local P = K.Pages or {}
K.Pages = P
P.Defs = P.Defs or {}




local DEFAUT_OP = {
	APPEL_PRENDRE = 3, APPEL_ABANDONNER = 4, GIPN_CHOISIR = 10, FIN_BAC = 11, BAC_CHOISIR = 12, BAC_DE = 13,
	GEOLIER_ECROUER = 20, GEOLIER_FERMER = 21, ORDI_ACTION = 30, ORDI_FERMER = 31, MENU_DEMANDER = 40,
	MENU = 160, GIPN_OUVRIR = 170, BAC_OUVRIR = 171, GEOLIER_OUVRIR = 180, ORDI_OUVRIR = 190, ORDI_DONNEES = 191,
}
function P.OP(nom) return (K.OP and K.OP[nom]) or DEFAUT_OP[nom] end


function P.Recepteur(nom, f)
	local op = P.OP(nom)
	if not op then return end
	K.Recevoir[op] = function(t)
		local ok, err = pcall(f, istable(t) and t or {})
		if not ok then ErrorNoHalt("[Kaven Police] page, réception " .. nom .. " : " .. tostring(err) .. "\n") end
	end
end


function P.Envoyer(nom, t, demo)
	if demo then
		MsgC(Color(140, 200, 255), "[Kaven Police] (démo) ", color_white, nom .. " " .. (util.TableToJSON(t or {}) or "") .. "\n")
		return
	end
	local op = P.OP(nom)
	if op and K.Envoyer then K.Envoyer(op, t or {}) end
end



P.C = function() return K.Config or {} end

function P.Maintenant()
	if K.Maintenant then return K.Maintenant() end
	if K.Hud and K.Hud.Horloge then return K.Hud.Horloge() end
	return os.time()
end


function P.Texte(v, max)
	if K.Texte then return K.Texte(v, max) end
	if type(v) ~= "string" then return nil end
	v = string.gsub(string.sub(v, 1, max * 4), "[%z\1-\31\127]", " ")
	v = string.Trim(v)
	return v ~= "" and v or nil
end

function P.Entier(v, min, max)
	v = tonumber(v)
	if not v or v ~= v or v == math.huge or v == -math.huge then return nil end
	return math.Clamp(math.floor(v), min, max)
end


function P.Bodygroups(ent)
	if not IsValid(ent) or not ent.GetNumBodyGroups then return "" end
	local t = {}
	for i = 0, ent:GetNumBodyGroups() - 1 do
		local v = ent:GetBodygroup(i)
		t[#t + 1] = v < 10 and tostring(v) or string.char(87 + math.min(v, 35))
	end
	return table.concat(t)
end


function P.NomsArmes()
	local noms = P.C().NomsArmes
	if not istable(noms) then return nil end
	local t = {}
	for classe, nom in pairs(noms) do
		if isstring(classe) and isstring(nom) then t[classe] = { nom = nom } end
	end
	return t
end



local SONS = {
	clic = { "garrysmod/ui_click.wav", 0.5 },
	onglet = { "garrysmod/ui_hover.wav", 0.5 },
	survol = { "garrysmod/ui_hover.wav", 0.18 },
	coche = { "buttons/lightswitch2.wav", 0.3 },
	de = { "physics/wood/wood_box_impact_soft1.wav", 0.5 },
	ok = { "garrysmod/ui_return.wav", 0.35 },
	erreur = { "common/wpn_denyselect.wav", 0.4 },
	ouvrir = { "garrysmod/ui_return.wav", 0.3 },
	fermer = { "garrysmod/ui_click.wav", 0.3 },
}

function P.Son(nom)
	local s = SONS[nom]
	local p = LocalPlayer()
	if s and IsValid(p) then p:EmitSound(s[1], 60, 100, s[2], CHAN_STATIC) end
end




K.Web = K.Web or {}
for _, f in ipairs(file.Find("kvn_police/cl_web_*.lua", "LUA") or {}) do
	if string.match(f, "^cl_web_.+_%d+%.lua$") then include("kvn_police/" .. f) end
end

local pagesEnCache = {}
local function recoller(nom)
	local w = K.Web[nom]
	if not istable(w) or not tonumber(w.n) then return nil end
	local t = {}
	for i = 1, w.n do
		if not isstring(w[i]) then return nil end
		t[i] = w[i]
	end
	return table.concat(t)
end

function K.PageHTML(nom)
	if pagesEnCache[nom] then return pagesEnCache[nom] end
	local tete, corps = recoller("commun"), recoller(nom)
	if not tete or not corps then return nil end
	pagesEnCache[nom] = tete .. corps
	return pagesEnCache[nom]
end

local PAGE_ABSENTE = "<body style='margin:0;background:transparent;color:#F4F7F3;font:22px sans-serif'>"
	.. "<div style='position:absolute;left:50%;top:45%;transform:translate(-50%,-50%);padding:24px 30px;border-radius:18px;"
	.. "background:#0F2A33'>Page absente. Préviens le staff.</div></body>"




function P.CodeJS(type_, data)
	local json = data ~= nil and util.TableToJSON({ data }) or "[null]"
	return "if(window.KP)KP.recevoir(" .. string.format("%q", type_) .. "," .. (json or "[null]") .. "[0])"
end




if P.session and IsValid(P.session.fond) then P.session.fond:Remove() end
P.session = nil

local S = nil
local compteur = 0
local derniereFermeture = { nom = nil, t = 0 }

function P.Session() return S end
function P.Ouverte(nom) return S ~= nil and (nom == nil or S.nom == nom) end
function P.DerniereFermeture() return derniereFermeture end

function P.VersPage(s, type_, data)
	if not s or s ~= S then return end
	local code = P.CodeJS(type_, data)
	if IsValid(s.html) and s.pret then s.html:RunJavascript(code) else s.file[#s.file + 1] = code end
end


function P.Echelle()
	local w, h = ScrW(), ScrH()
	local z = math.min(w / 1920, h / 1080)
	return z, (w - 1920 * z) / 2, (h - 1080 * z) / 2
end

local function envoyerTaille(s)
	if not IsValid(s.html) or not s.pret then return end
	local z = P.Echelle()
	s.html:RunJavascript(string.format("if(window.KP)KP.taille(%.2f,%.2f,%.5f)", ScrW() / z, ScrH() / z, z))
end

local function montrer(s)
	if s ~= S or s.visible or not IsValid(s.html) or not s.pret then return end
	s.visible = true
	s.html:SetPaintedManually(false)
	s.html:SetMouseInputEnabled(true)
	s.html:SetKeyboardInputEnabled(true)
	s.html:RequestFocus()
	P.VersPage(s, "afficher", {})
end

local function pret(s)
	if s ~= S or s.pret or not IsValid(s.html) then return end
	s.pret = true
	envoyerTaille(s)
	for _, code in ipairs(s.file) do s.html:RunJavascript(code) end
	s.file = {}
	montrer(s)
end


local function peindreVoile(s, w, h)
	local v = s.def.voile
	if isfunction(v) then
		local ok, err = pcall(v, s, w, h)
		if not ok and not s.erreurPeinture then
			s.erreurPeinture = true
			ErrorNoHalt("[Kaven Police] page " .. s.nom .. ", peinture : " .. tostring(err) .. "\n")
		end
		return
	end
	local haut, bas = (v and v[1]) or Color(7, 17, 22, 179), (v and v[2]) or (v and v[1]) or Color(7, 17, 22, 179)
	local a = math.Clamp((RealTime() - s.ouvertA) / 0.15, 0, 1)
	surface.SetDrawColor(haut.r, haut.g, haut.b, haut.a * a)
	surface.DrawRect(0, 0, w, h)
	if bas.a > haut.a then

		local k = 1 - (1 - bas.a / 255) / math.max(0.001, 1 - haut.a / 255)
		surface.SetMaterial(P.MatDegrade())
		surface.SetDrawColor(bas.r, bas.g, bas.b, math.Clamp(k, 0, 1) * 255 * a)
		surface.DrawTexturedRectUV(0, 0, w, h, 0, 1, 1, 0)
	end
end


local matDegrade
function P.MatDegrade()
	matDegrade = matDegrade or Material("gui/gradient_down")
	return matDegrade
end

local CACHES = {
	CHudHealth = true, CHudBattery = true, CHudAmmo = true, CHudSecondaryAmmo = true, CHudCrosshair = true,
	CHudWeaponSelection = true, CHudDamageIndicator = true, CHudZoom = true, CHudHintDisplay = true,
	DarkRP_HUD = true, DarkRP_EntityDisplay = true, DarkRP_LocalPlayerHUD = true, DarkRP_Agenda = true,
	DarkRP_Hungermod = true, DarkRP_LockdownHUD = true, DarkRP_ChatReceivers = true, DarkRP_ArrestedHUD = true,
}

local surveiller

local function poserHooks()
	hook.Add("HUDShouldDraw", "KvnPolice_Page", function(nom)
		if S and CACHES[nom] then return false end
	end)
	hook.Add("OnPauseMenuShow", "KvnPolice_Page", function()
		if S then
			P.Fermer("echap")
			return false
		end
	end)
	hook.Add("OnScreenSizeChanged", "KvnPolice_Page", function()
		if not S then return end
		if IsValid(S.fond) then S.fond:SetSize(ScrW(), ScrH()) end
		if IsValid(S.html) then S.html:SetSize(ScrW(), ScrH()) end
		envoyerTaille(S)
	end)
	timer.Create("KvnPolice_Page", 0.25, 0, function() surveiller() end)
end

local function retirerHooks()
	hook.Remove("HUDShouldDraw", "KvnPolice_Page")
	hook.Remove("OnPauseMenuShow", "KvnPolice_Page")
	hook.Remove("OnScreenSizeChanged", "KvnPolice_Page")
	timer.Remove("KvnPolice_Page")
end

function surveiller()
	local s = S
	if not s then retirerHooks() return end
	local p = LocalPlayer()
	local raison
	if not IsValid(p) or not p:Alive() then raison = "mort"
	elseif p:InVehicle() then raison = "vehicule"
	elseif gui.IsGameUIVisible() then raison = "menu"
	elseif not IsValid(s.fond) then raison = "panneau"
	elseif s.def.surveiller then
		local ok, r = pcall(s.def.surveiller, s)
		if ok then raison = r else ErrorNoHalt("[Kaven Police] page " .. s.nom .. " : " .. tostring(r) .. "\n") end
	end
	if raison then P.Fermer(raison) return end

	if not s.pret and RealTime() - s.ouvertA > 3 and IsValid(s.html) then pret(s) end
end

local function actionPage(s, nom, json)
	if s ~= S then return end
	nom = tostring(nom)
	if nom == "pret" then pret(s) return end
	if nom == "fermer" then P.Fermer("page") return end

	local t = RealTime()
	s.rythme = s.rythme or {}
	for i = #s.rythme, 1, -1 do if t - s.rythme[i] > 1 then table.remove(s.rythme, i) end end
	if #s.rythme >= 12 then return end
	s.rythme[#s.rythme + 1] = t
	local d = isstring(json) and util.JSONToTable(json) or {}
	if s.def.action then s.def.action(s, nom, istable(d) and d or {}) end
end




function P.Ouvrir(nom, donnees, opts)
	local def = P.Defs[nom]
	if not def then ErrorNoHalt("[Kaven Police] page inconnue : " .. tostring(nom) .. "\n") return end
	local p = LocalPlayer()
	if not IsValid(p) then return end
	if S and S.nom == nom then
		S.serveur = istable(donnees) and donnees or S.serveur
		if def.maj then def.maj(S, donnees, opts or {}) else P.VersPage(S, "donnees", def.donnees(S)) end
		return S
	end
	if S then P.Fermer("autre", true) end
	if K.Ordinateur and K.Ordinateur.EstOuvert and K.Ordinateur.EstOuvert() then K.Ordinateur.Fermer() end



	if KAVEN and KAVEN.Menus then KAVEN.Menus.FermerAutres("police") end

	compteur = compteur + 1
	local s = { nom = nom, def = def, id = compteur, file = {}, pret = false, visible = false, ouvertA = RealTime(),
		serveur = istable(donnees) and donnees or {} }
	for k, v in pairs(opts or {}) do s[k] = v end
	S = s
	P.session = s

	local fond = vgui.Create("EditablePanel")
	fond:SetPos(0, 0)
	fond:SetSize(ScrW(), ScrH())
	fond:SetZPos(32000)
	fond.Paint = function(_, w, h) peindreVoile(s, w, h) end

	local toucheMenu = def.toucheMenu or def.toucheF3
	local codeMenu = (K.ToucheMenuCode and K.ToucheMenuCode()) or KEY_F2
	fond.OnKeyCodePressed = function(_, k) if k == KEY_ESCAPE or (toucheMenu and k == codeMenu) then P.Fermer("echap") end end
	fond.Think = function()
		if s ~= S then return end
		if def.penser then
			local ok, err = pcall(def.penser, s, FrameTime())
			if not ok and not s.erreurPenser then
				s.erreurPenser = true
				ErrorNoHalt("[Kaven Police] page " .. nom .. " : " .. tostring(err) .. "\n")
			end
		end

		if toucheMenu then
			local bas = input.IsKeyDown(codeMenu)
			if bas and not s.f3 and RealTime() - s.ouvertA > 0.4 then P.Fermer("f3") return end
			s.f3 = bas
		end
	end

	local html = vgui.Create("DHTML", fond)
	html:SetAllowLua(false)
	html:SetPos(0, 0)
	html:SetSize(ScrW(), ScrH())
	html:SetPaintedManually(true)
	html:SetMouseInputEnabled(false)
	html:AddFunction("gmod", "action", function(n, json)
		local ok, err = pcall(actionPage, s, n, json)
		if not ok then ErrorNoHalt("[Kaven Police] page " .. nom .. ", action " .. tostring(n) .. " : " .. tostring(err) .. "\n") end
	end)
	html:AddFunction("gmod", "son", function(n) P.Son(tostring(n)) end)
	html.OnDocumentReady = function() pret(s) end
	s.fond, s.html = fond, html


	local ok, d = pcall(def.donnees, s)
	if ok and d then P.VersPage(s, "donnees", d) elseif not ok then ErrorNoHalt("[Kaven Police] page " .. nom .. " : " .. tostring(d) .. "\n") end
	html:SetHTML(K.PageHTML(nom) or PAGE_ABSENTE)

	fond:MakePopup()
	fond:SetKeyboardInputEnabled(true)
	poserHooks()
	if def.ouverte then def.ouverte(s) end
	P.Son("ouvrir")
	return s
end


function P.Fermer(raison, silencieux)
	local s = S
	if not s then return end
	S = nil
	P.session = nil
	derniereFermeture = { nom = s.nom, t = RealTime() }
	if IsValid(s.fond) then s.fond:Remove() end
	s.fond, s.html = nil, nil
	retirerHooks()
	if s.def.fermee then
		local ok, err = pcall(s.def.fermee, s, raison or "page")
		if not ok then ErrorNoHalt("[Kaven Police] page " .. s.nom .. ", fermeture : " .. tostring(err) .. "\n") end
	end
	if not silencieux then P.Son("fermer") end
end


function P.Portrait(s, cle, modele, skin, bg, l, h, mode)
	if not K.Rendu or not K.Rendu.PortraitDataURL or not isstring(modele) or modele == "" then return end
	K.Rendu.PortraitDataURL(modele, skin, bg, function(url)
		if url and s == S then P.VersPage(s, "portrait", { cle = cle, url = url }) end
	end, l, h, mode)
end



















local N = P.N or {}
P.N = N
local NX, NY, NK = 0, 0, 1
local NZ = nil

local function nex(u) return NX + u * NK end
local function ney(u) return NY + u * NK end
local function npx(u) return u * NK end
local function DD() return K.Dessin end

function N.Origine() return NX, NY, NK end

function N.Decaler(dx, dy) local x, y = NX, NY NX, NY = NX + dx * NK, NY + dy * NK return x, y end
function N.Remettre(x, y) NX, NY = x, y end
function N.X(u) return nex(u) end
function N.Y(u) return ney(u) end
function N.P(u) return npx(u) end


function N.T(texte, fam, css, x, haut, c, align, a, lh)
	local D = DD()
	return D.Texte(texte, fam, css, nex(x), D.Base(ney(haut), css, fam, lh), c, align, a) / NK
end
function N.L(texte, fam, css) return DD().Largeur(texte, fam, css) / NK end
function N.Cap(texte, css, x, haut, c, em, align, a)
	local D = DD()
	return D.Capitales(texte, css, nex(x), D.Base(ney(haut), css, "titre"), c, em, align, a) / NK
end
function N.LCap(texte, css, em) return DD().LargeurCapitales(texte, css, em) / NK end
function N.Couper(texte, fam, css, largeur) return DD().Couper(texte, fam, css, npx(largeur)) end
function N.Tronquer(texte, fam, css, largeur) return DD().Tronquer(texte, fam, css, npx(largeur)) end
function N.Ajuster(texte, fam, css, largeur, cssMin) return DD().Ajuster(texte, fam, css, npx(largeur), cssMin) end


function N.Verre(x, y, w, h, r, aFond, aFilet, teinte, aOmbre) DD().Verre(nex(x), ney(y), npx(w), npx(h), r, aFond, aFilet, teinte, aOmbre) end
function N.Boite(x, y, w, h, r, c, a) DD().Boite(nex(x), ney(y), npx(w), npx(h), r, c, a) end
function N.Filet(x, y, w, h, r, c, a) DD().Filet(nex(x), ney(y), npx(w), npx(h), r, c, a) end
function N.Ombre(x, y, w, h, r, a, dy, large, c) DD().Ombre(nex(x), ney(y), npx(w), npx(h), r, a, dy, large, c) end
function N.Lueur(cx, cy, w, h, c, a, additif) DD().Lueur(nex(cx), ney(cy), npx(w), npx(h), c, a, additif) end
function N.Rect(x, y, w, h, c, a) DD().Rect(nex(x), ney(y), npx(w), npx(h), c, a) end
function N.Degrade(x, y, w, h, c, a, vertical, inverse) DD().Degrade(nex(x), ney(y), npx(w), npx(h), c, a, vertical, inverse) end
function N.Barre(x, y, w, h, frac, c, a, aPiste, fine) DD().Barre(nex(x), ney(y), npx(w), npx(h), frac, c, a, aPiste, fine) end
function N.Img(nom, x, y, w, h, c, a, rot) DD().Image(nom, nex(x), ney(y), npx(w), npx(h), c, a, rot) end
function N.Icone(nom, x, y, d, c, a, rot) DD().Icone(nom, nex(x), ney(y), npx(d), c, a, rot) end
function N.Insigne(grade, x, y, h, a, verrou) DD().Insigne(grade, nex(x), ney(y), npx(h), a, verrou) end
function N.Embleme(cle, x, y, d, a) DD().Embleme(cle, nex(x), ney(y), npx(d), a) end
function N.Medaille(n, x, y, h, a, verrou) DD().Medaille(n, nex(x), ney(y), npx(h), a, verrou) end
function N.Masque(x, y, w, h, r) DD().Masque(nex(x), ney(y), npx(w), npx(h), r) end
function N.FinMasque() DD().FinMasque() end
function N.Touche(texte, x, y, css, h, a) return DD().Touche(texte, nex(x), ney(y), css, h, a) / NK end
function N.LargeurTouche(texte, css, h) return DD().LargeurTouche(texte, css, h) / NK end

function N.Bouton(id, x, y, w, h, texte, style, actif, action, arg, css)
	return DD().Bouton(action and NZ or nil, id, nex(x), ney(y), npx(w), npx(h), texte, DD().T, style, actif, action, arg, css)
end


function N.Zone(id, x, y, w, h, action, arg) if NZ then NZ:Ajouter(id, nex(x), ney(y), npx(w), npx(h), action, arg) end end
function N.Survol(id) return NZ and NZ:Survol(id) or 0 end
function N.Appui(id) return NZ and NZ:Appui(id) or 0 end




local NS = nil

function P.NatifOuvert(nom)
	return NS ~= nil and IsValid(NS.panel) and not NS.fermeture and (nom == nil or NS.nom == nom)
end
function P.NatifSession() return NS end

local function essai(s, quoi, fn, ...)
	if not fn then return nil end
	local ok, r = pcall(fn, ...)
	if not ok then
		s.erreurs = s.erreurs or {}
		if not s.erreurs[quoi] then
			s.erreurs[quoi] = true
			ErrorNoHalt("[Kaven Police] page " .. tostring(s.nom) .. ", " .. quoi .. " : " .. tostring(r) .. "\n")
		end
		return nil
	end
	return r
end
P.NatifEssai = essai

local function son(nom) local D = K.Dessin if D and D.Son then D.Son(nom) end end

local function detruireNatif(s)
	if IsValid(s.panel) then s.panel:Remove() end
	s.panel = nil
	if NS == s then NS = nil end
	local D = K.Dessin
	if D then D.Fondu = 1 end
end


function P.NatifFermer(raison, silencieux)
	local s = NS
	if not s or s.fermeture then return end
	s.fermeture = RealTime()
	s.raison = raison or "page"
	if IsValid(s.panel) then
		s.panel:SetMouseInputEnabled(false)
		s.panel:SetKeyboardInputEnabled(false)
		for _, e in ipairs(s.panel:GetChildren() or {}) do if IsValid(e) then e:SetVisible(false) end end
	end
	essai(s, "fermeture", s.def.fermee, s, s.raison)
	if not silencieux then son("fermer") end
	derniereFermeture = { nom = s.nom, t = RealTime() }
end


function P.NatifEntete(s, maintenant)
	local def, th = s.def, s.th
	local x = 28
	if def.embleme ~= false then
		N.Embleme(def.theme, 26, 18, 50)
		x = 26 + 50 + 14
	end
	N.Cap(def.titre or "", 21, x, 21, th.texte, 0.04)
	local sous = def.sousTitre and essai(s, "sous-titre", def.sousTitre, s) or nil
	if sous and sous ~= "" then N.T(sous, "fort", 14, x + 1, 48, th.texte, 0, 168) end

	local LF = def.LF
	local wf = N.L("pour fermer", "fort", 13)
	N.T("pour fermer", "fort", 13, LF - 78, 31 + 16.77 - 12.93, th.texte, 2, 117)
	local wk = N.LargeurTouche("Échap", 12, 24)
	N.Touche("Échap", LF - 78 - wf - 6 - wk, 31, 12, 24)
	local sv = N.Bouton("fermer", LF - 26 - 40, 23, 40, 40, nil, "verre", true, function() P.NatifFermer("croix") end)
	N.Icone("croix", LF - 26 - 20 - 9, 23 + 20 - 9, 18, th.texte, 168 + 87 * (sv or 0))
	N.Rect(0, 85, LF, 1, th.filet, 18)
end

local function peindreNatif(s, panel, w, h)
	local D = K.Dessin
	if not D then return end
	local maintenant = RealTime()
	local k = math.min(w / 1920, h / 1080)
	local t, glisse
	if s.fermeture then
		local f = math.Clamp((maintenant - s.fermeture) / 0.2, 0, 1)
		if f >= 1 then detruireNatif(s) return end
		t = 1 - f * f
		glisse = 8 * f
	else
		t = D.Sortie((maintenant - s.t0) / 0.28)
		glisse = 14 * (1 - t)
	end
	local ouverture = maintenant - s.t0
	local def = s.def
	local th = D.PoserTheme(D.Theme(def.theme))
	s.th = th
	NZ = s.Z
	NZ:Debut()

	D.Fondu = 1
	D.FlouMonde(w, h, t)
	D.k, D.Fondu = k, t
	surface.SetDrawColor(th.fond.r, th.fond.g, th.fond.b, 0.45 * 255 * t)
	surface.DrawRect(0, 0, w, h)
	D.Image("vignette", -w * 0.1, -h * 0.1, w * 1.2, h * 1.2, th.fond, 150)

	NX = math.floor((w - def.LF * k) / 2)
	NY = math.floor((h - def.HF * k) / 2 + glisse * k)
	NK = k
	D.Fenetre(NX, NY, def.LF * k, def.HF * k, th, 28)
	essai(s, "en-tête", P.NatifEntete, s, maintenant)
	essai(s, "fonds", def.fonds, s, maintenant, ouverture)
	essai(s, "contenu", def.contenu, s, maintenant, ouverture)
	D.Fondu = 1
	if not s.fermeture then NZ:Fin(panel) end
end



function P.NatifOuvrir(nom, def, donnees, opts)
	local D = K.Dessin
	if not D or not D.NouvellesZones then
		ErrorNoHalt("[Kaven Police] page " .. tostring(nom) .. " : KvnPolice.Dessin absent (cl_dessin.lua)\n")
		return nil
	end
	local p = LocalPlayer()
	if not IsValid(p) then return nil end
	if NS and NS.nom == nom and not NS.fermeture then

		NS.donnees = istable(donnees) and donnees or NS.donnees
		for k, v in pairs(opts or {}) do NS[k] = v end
		essai(NS, "mise à jour", def.maj, NS, donnees)
		return NS
	end
	if NS then detruireNatif(NS) end
	if S then P.Fermer("autre", true) end
	if K.Ordinateur and K.Ordinateur.EstOuvert and K.Ordinateur.EstOuvert() then K.Ordinateur.Fermer() end
	if KAVEN and KAVEN.Menus and isfunction(KAVEN.Menus.FermerAutres) then KAVEN.Menus.FermerAutres("police") end
	local s = { nom = nom, def = def, donnees = istable(donnees) and donnees or {}, t0 = RealTime(), Z = D.NouvellesZones(),
		th = D.Theme(def.theme) }
	for k, v in pairs(opts or {}) do s[k] = v end
	NS = s
	local panel = vgui.Create("EditablePanel")
	panel:SetPos(0, 0)
	panel:SetSize(ScrW(), ScrH())
	panel:SetZPos(32000)
	panel:MakePopup()
	panel:SetKeyboardInputEnabled(true)
	panel.Paint = function(self, w, h) peindreNatif(s, self, w, h) end
	panel.OnMousePressed = function(self, code)
		if s.fermeture or code ~= MOUSE_LEFT then return end
		NZ = s.Z
		essai(s, "clic", s.Z.Clic, s.Z)
	end
	panel.OnKeyCodePressed = function(self, code)
		if s.fermeture then return end
		if def.touche and essai(s, "touche", def.touche, s, code) then return end
		local codeMenu = (K.ToucheMenuCode and K.ToucheMenuCode()) or KEY_F2
		if code == KEY_ESCAPE or code == codeMenu then P.NatifFermer("echap") end
	end
	panel.Think = function()
		if s ~= NS or s.fermeture then return end
		essai(s, "penser", def.penser, s, FrameTime())
	end
	s.panel = panel
	essai(s, "ouverture", def.ouverte, s)
	essai(s, "panneaux", def.panneaux, s, panel)
	son("ouvrir")
	return s
end


timer.Create("KvnPolice_PageNative", 0.25, 0, function()
	local s = NS
	if not s or s.fermeture then return end
	local p = LocalPlayer()
	local raison
	if not IsValid(s.panel) then detruireNatif(s) return end
	if not IsValid(p) or not p:Alive() then raison = "mort"
	elseif p:InVehicle() then raison = "vehicule"
	elseif gui.IsGameUIVisible() then raison = "menu"
	elseif s.def.surveiller then raison = essai(s, "surveiller", s.def.surveiller, s) end
	if raison then P.NatifFermer(raison) end
end)


hook.Add("OnPauseMenuShow", "KvnPolice_PageNative", function()
	if P.NatifOuvert() then
		P.NatifFermer("echap")
		return false
	end
end)

hook.Add("OnScreenSizeChanged", "KvnPolice_PageNative", function()
	if NS and IsValid(NS.panel) then
		NS.panel:SetSize(ScrW(), ScrH())
		if NS.def.ecran then essai(NS, "écran", NS.def.ecran, NS) end
	end
end)



function K.PageOuverte()
	if S ~= nil then return true end
	if P.NatifOuvert() then return true end
	return K.Ordinateur ~= nil and K.Ordinateur.EstOuvert ~= nil and K.Ordinateur.EstOuvert() == true
end

function K.FermerPage()
	if S then P.Fermer("externe") end
	if P.NatifOuvert() then P.NatifFermer("externe", true) end
	if K.Ordinateur and K.Ordinateur.EstOuvert and K.Ordinateur.EstOuvert() then K.Ordinateur.Fermer() end
end


gameevent.Listen("entity_killed")
hook.Add("entity_killed", "KvnPolice_Page", function(d)
	if IsValid(LocalPlayer()) and d.entindex_killed == LocalPlayer():EntIndex() then
		if S then P.Fermer("mort") end
		if P.NatifOuvert() then P.NatifFermer("mort", true) end
	end
end)





for _, f in pairs(P.Installer or {}) do
	local ok, err = pcall(f)
	if not ok then ErrorNoHalt("[Kaven Police] pages, installation : " .. tostring(err) .. "\n") end
end





P.Demos = P.Demos or {}

