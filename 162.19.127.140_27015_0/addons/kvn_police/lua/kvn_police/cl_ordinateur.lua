-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_ordinateur.lua























KvnPolice = KvnPolice or {}
local K = KvnPolice
local P = K.Pages or {}
K.Pages = P
P.Demos = P.Demos or {}

local API = K.Ordinateur or {}
K.Ordinateur = API

local O = { file = {} }

local DUREE = 0.6
local FOV = 60
local REMPLI_H, REMPLI_L = 0.86, 0.9
local PAGE_L, PAGE_H = 1440, 900
local PORTRAITS_MAX = 40

local function C() return K.Config or {} end
local function son(nom) if P.Son then P.Son(nom) end end






local function dalle(ent)
	local R = K.Rendu
	if R and R.EcranOrdinateur then
		local ok, o, a, l, h = pcall(R.EcranOrdinateur, ent)
		if ok and isvector(o) and isangle(a) and tonumber(l) and tonumber(h) and l > 0 and h > 0 then
			local X, Y, N = a:Forward(), a:Right(), a:Up()
			return { o = o, X = X, Y = Y, N = N, l = l, h = h, centre = o + X * (l / 2) + Y * (h / 2) }
		end
	end

	local mi, ma = ent:OBBMins(), ent:OBBMaxs()
	local l, h = (ma.y - mi.y) * 0.78, (ma.z - mi.z) * 0.62
	local X, Y, N = -ent:GetRight(), -ent:GetUp(), ent:GetForward()
	local centre = ent:LocalToWorld(Vector(ma.x, (mi.y + ma.y) / 2, mi.z + (ma.z - mi.z) * 0.58))
	return { o = centre - X * (l / 2) - Y * (h / 2), X = X, Y = Y, N = N, l = l, h = h, centre = centre }
end


local function tangentes(fov)
	local tv = math.tan(math.rad(fov / 2)) * 0.75
	return tv * ScrW() / ScrH(), tv
end


local function vueCible(d)
	local th, tv = tangentes(FOV)
	local dist = math.max((d.h / 2) / (REMPLI_H * tv), (d.l / 2) / (REMPLI_L * th))
	local ang = (-d.N):Angle()

	local r0, u0 = ang:Right(), ang:Up()
	local roulis = math.deg(math.atan2(d.X:Dot(u0), d.X:Dot(r0)))
	local a1 = Angle(ang.p, ang.y, ang.r)
	a1:RotateAroundAxis(a1:Forward(), roulis)
	if a1:Right():Dot(d.X) < 0.99 then
		a1 = Angle(ang.p, ang.y, ang.r)
		a1:RotateAroundAxis(a1:Forward(), -roulis)
	end
	return { pos = d.centre + d.N * dist, ang = a1, fov = FOV }
end

local function coins(d)
	return { d.o, d.o + d.X * d.l, d.o + d.Y * d.h, d.o + d.X * d.l + d.Y * d.h }
end


local function rectCalcule(d, vue)
	local th, tv = tangentes(vue.fov)
	local F, R, U = vue.ang:Forward(), vue.ang:Right(), vue.ang:Up()
	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
	for _, p in ipairs(coins(d)) do
		local v = p - vue.pos
		local z = v:Dot(F)
		if z <= 0.1 then return nil end
		local x = ScrW() / 2 * (1 + v:Dot(R) / (z * th))
		local y = ScrH() / 2 * (1 - v:Dot(U) / (z * tv))
		x0, y0, x1, y1 = math.min(x0, x), math.min(y0, y), math.max(x1, x), math.max(y1, y)
	end
	return { x0, y0, x1 - x0, y1 - y0 }
end


local function rectMesure(d)
	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
	for _, p in ipairs(coins(d)) do
		local s = p:ToScreen()
		if not s.visible then return nil end
		x0, y0, x1, y1 = math.min(x0, s.x), math.min(y0, s.y), math.max(x1, s.x), math.max(y1, s.y)
	end
	return { x0, y0, x1 - x0, y1 - y0 }
end



local function versPage(type_, data)
	local code = P.CodeJS and P.CodeJS(type_, data) or ("if(window.KP)KP.recevoir(" .. string.format("%q", type_) .. "," .. (util.TableToJSON({ data }) or "[null]") .. "[0])")
	if IsValid(O.html) and O.pret then O.html:RunJavascript(code) else O.file[#O.file + 1] = code end
end


local function envoyerTaille()
	if not IsValid(O.html) or not O.pret then return end
	local w, h = O.html:GetWide(), O.html:GetTall()
	local z = math.min(h / PAGE_H, w / PAGE_L)
	if z <= 0 then return end
	O.html:RunJavascript(string.format("if(window.KP)KP.taille(%.2f,%.2f,%.5f)", w / z, h / z, z))
end

local function poserPage(r)
	if not IsValid(O.html) or not r then return end
	local x, y = math.floor(r[1] + 0.5), math.floor(r[2] + 0.5)
	local w, h = math.floor(r[3] + 0.5), math.floor(r[4] + 0.5)
	if w < 64 or h < 40 then return end
	local ox, oy = O.html:GetPos()
	if ox ~= x or oy ~= y then O.html:SetPos(x, y) end
	if math.abs(O.html:GetWide() - w) > 1 or math.abs(O.html:GetTall() - h) > 1 then
		O.html:SetSize(w, h)
		envoyerTaille()
	end
end




local function portrait(cle, ent)
	if not K.Rendu or not K.Rendu.PortraitDataURL or not IsValid(ent) then return end
	local modele = ent:GetModel()
	if not isstring(modele) or modele == "" or O.portraits[cle] == modele then return end
	if O.nPortraits >= PORTRAITS_MAX and not O.portraits[cle] then return end
	if not O.portraits[cle] then O.nPortraits = O.nPortraits + 1 end
	O.portraits[cle] = modele
	K.Rendu.PortraitDataURL(modele, ent:GetSkin(), P.Bodygroups and P.Bodygroups(ent) or "", function(url)
		if url and O.phase and O.phase ~= "retour" then versPage("portrait", { cle = cle, url = url }) end
	end, 128, 128, "buste")
end

local function entiteDe(sid)
	for _, x in ipairs(O.enLigne or {}) do
		if x.sid == sid then
			local e = tonumber(x.e) and Entity(tonumber(x.e))
			if IsValid(e) and e:IsPlayer() then return e end
		end
	end
	return nil
end




local function lieuLocal(ply)
	if not IsValid(ply) or ply:IsDormant() then return "en ville" end
	local pos = ply:GetPos()
	if K.PresDuCommissariat and K.PresDuCommissariat(pos) then return "au commissariat" end
	local lieu = K.Lieu and K.Lieu(pos)
	return lieu and ("patrouille · " .. lieu) or "en patrouille"
end

local function relayerLive(l)
	if not istable(l) then return end
	local liste = {}
	for _, x in ipairs(istable(l.enLigne) and l.enLigne or {}) do
		if istable(x) and isstring(x.sid) then
			if x.metier then
				local e = tonumber(x.e) and Entity(tonumber(x.e))
				x.lieu = lieuLocal(e)
				if IsValid(e) then portrait("agent:" .. x.sid, e) end
			end
			liste[#liste + 1] = x
		end
	end
	l.enLigne = liste
	O.enLigne = liste
	versPage("live", l)
end


local function morceau(m)
	if not istable(m) or not isstring(m.cle) or not tonumber(m.version) then return end
	local n, i = tonumber(m.n) or 1, tonumber(m.i) or 1
	if n < 1 or n > 400 or i < 1 or i > n then return end
	local a = O.assemblage[m.cle]
	if not a or a.version ~= m.version then
		a = { version = m.version, n = n, parts = {}, recus = 0 }
		O.assemblage[m.cle] = a
	end
	if a.parts[i] then return end
	a.parts[i] = istable(m.lignes) and m.lignes or {}
	a.recus = a.recus + 1
	for k, v in pairs(m) do
		if k ~= "lignes" and k ~= "i" and k ~= "n" and k ~= "cle" and k ~= "version" then a[k] = v end
	end
	if a.recus < a.n then return end
	O.assemblage[m.cle] = nil
	local lignes = {}
	for j = 1, a.n do
		for _, l in ipairs(a.parts[j] or {}) do lignes[#lignes + 1] = l end
	end
	versPage(m.cle, { lignes = lignes, total = a.total, demande = a.demande, plus = a.plus })
end

local RELAIS = { "dossier", "ligne", "casier", "casierFiche", "ceremonies" }

local function recevoir(t)
	if istable(t.morceau) then morceau(t.morceau) end
	if istable(t.live) then relayerLive(t.live) end
	for _, cle in ipairs(RELAIS) do
		if t[cle] ~= nil then versPage(cle, t[cle]) end
	end
	if istable(t.dossier) and isstring(t.dossier.sid) then portrait("agent:" .. t.dossier.sid, entiteDe(t.dossier.sid)) end
	local r = t.resultat
	if istable(r) and isstring(r.action) then
		versPage("retour", { action = r.action, ok = r.ok ~= false, message = isstring(r.message) and r.message or nil,
			cible = isstring(r.cible) and r.cible or nil })
	end
end



local function texte(v, max) return P.Texte and P.Texte(v, max) or (isstring(v) and string.Trim(string.sub(v, 1, max * 4)) or nil) end


local function sid(v)
	if not isstring(v) or #v ~= 17 or not string.match(v, "^7656119%d+$") then return nil end
	return v
end

local function motif(v) return texte(v, C().MotifMax or 120) end

local function dans(v, liste)
	v = tonumber(v)
	for _, x in ipairs(liste or {}) do if x == v then return v end end
	return nil
end

local function surAgent(d) return { cible = sid(d.cible), motif = motif(d.motif) } end


local NETTOYER = {
	dossier = function(d) return { cible = sid(d.cible) } end,
	registre = function() return {} end,
	journal = function(d) return { n = P.Entier and P.Entier(d.n, 20, 400) or 80 } end,
	casier = function(d) return { q = texte(d.q, 40) or "" } end,
	casier_fiche = function(d) return { cible = sid(d.cible) } end,
	promouvoir = surAgent, retrograder = surAgent, avertir = surAgent, renvoyer = surAgent,
	lever_blacklist = surAgent,
	radier = function(d)
		local t = surAgent(d)
		t.confirme = d.confirme == true
		t.duree = dans(d.duree, C().Blacklist)
		return t
	end,
	offrir = function(d) local t = surAgent(d) t.secondes = dans(d.secondes, { 1800, 3600, 7200 }) return t end,
	raid = function(d) local t = surAgent(d) t.oui = d.oui == true return t end,
	psig = function(d) local t = surAgent(d) t.oui = d.oui == true return t end,
	convoquer = function(d)
		local lieu = isstring(d.lieu) and string.sub(d.lieu, 1, 32) or nil
		local qui = (d.qui == "gipn" or d.qui == "bac") and d.qui or "tous"

		return { texte = texte(d.texte, C().MotifMax or 120), lieu = lieu,
			delai = dans(d.delai, C().Convocation and C().Convocation.delais or { 60, 120, 300 }), qui = qui }
	end,
	note = function(d) return { texte = texte(d.texte, C().NoteMax or 300) } end,
	ceremonie = function(d)
		local cc = K.CeremonieConfig or {}
		return { lieu = isstring(d.lieu) and string.sub(d.lieu, 1, 32) or nil, delai = dans(d.delai, cc.delais or { 300, 600, 900, 1800 }) }
	end,
	ceremonie_annuler = function() return {} end,
}
local LECTURES = { dossier = true, registre = true, journal = true, casier = true, casier_fiche = true }


local envois = {}
local function peutEnvoyer()
	local t = RealTime()
	for i = #envois, 1, -1 do if t - envois[i] > 1 then table.remove(envois, i) end end
	if #envois >= 6 then return false end
	envois[#envois + 1] = t
	return true
end

local function envoyer(propre)
	if O.demo then
		if API.Demo and API.Demo.action then API.Demo.action(propre.action, propre) end
		return
	end
	if P.Envoyer then P.Envoyer("ORDI_ACTION", propre) end
end

local function actionPage(nom, json)
	nom = tostring(nom)
	if nom == "fermer" then API.Fermer() return end
	if nom == "pret" then return end
	local f = NETTOYER[nom]
	if not f or O.phase ~= "ouvert" then return end
	local d = isstring(json) and #json <= 4096 and util.JSONToTable(json) or {}
	local propre = f(istable(d) and d or {})
	propre.action = nom
	if not peutEnvoyer() then
		if LECTURES[nom] then
			O.lectureEnAttente = propre
		else
			versPage("retour", { action = nom, ok = false, message = "Doucement : une action à la fois.", cible = propre.cible })
		end
		return
	end
	envoyer(propre)
end



local montrerPage

local function creerPage()
	local fond = vgui.Create("EditablePanel")
	fond:SetPos(0, 0)
	fond:SetSize(ScrW(), ScrH())
	fond.Paint = function() end

	fond.OnMousePressed = function() if O.phase == "ouvert" then API.Fermer() end end
	fond.OnKeyCodePressed = function(_, k) if k == KEY_ESCAPE then API.Fermer() end end

	local html = vgui.Create("DHTML", fond)
	html:SetAllowLua(false)
	html:SetPaintedManually(true)
	html:SetMouseInputEnabled(false)
	html:SetPos(0, 0)
	html:SetSize(math.floor(ScrW() * 0.8), math.floor(ScrH() * 0.8))
	html:AddFunction("gmod", "action", function(nom, json)
		local ok, err = pcall(actionPage, nom, json)
		if not ok then ErrorNoHalt("[Kaven Gendarmerie] PC, action " .. tostring(nom) .. " : " .. tostring(err) .. "\n") end
	end)
	html:AddFunction("gmod", "son", function(nom) son(tostring(nom)) end)
	html.OnDocumentReady = function(self)
		if O.html ~= self or O.pret then return end
		O.pret = true
		envoyerTaille()
		for _, code in ipairs(O.file) do self:RunJavascript(code) end
		O.file = {}
		montrerPage()
	end
	O.pret = false
	O.file = {}
	html:SetHTML(K.PageHTML and K.PageHTML("ordi") or "<body style='background:#0B1424;color:#EEF2F8;font:20px sans-serif'>Page absente. Préviens le staff.</body>")

	fond:MakePopup()
	fond:SetKeyboardInputEnabled(true)
	O.fond, O.html = fond, html
end


function montrerPage()

	if O.visible or not IsValid(O.html) or not O.pret or O.phase ~= "ouvert" then return end
	O.rect = rectCalcule(O.dalle, O.cible)
	if not O.rect then return end
	poserPage(O.rect)
	O.html:SetPaintedManually(false)
	O.html:SetMouseInputEnabled(true)
	O.html:SetKeyboardInputEnabled(true)
	O.html:RequestFocus()
	O.visible = true
	versPage("afficher", {})
end



local function sortie(x) x = 1 - math.Clamp(x, 0, 1) return 1 - x * x * x end

local finirRetour

hook.Add("CalcView", "KvnPolice_Ordinateur", function(ply, origine, angles, fov)
	if not O.phase then return end
	local c = O.cible
	if not c then return end
	local vue
	local k = sortie((RealTime() - O.debut) / DUREE)
	if O.phase == "aller" then
		local d = O.depart or { pos = origine, ang = angles, fov = fov }
		vue = { pos = LerpVector(k, d.pos, c.pos), ang = LerpAngle(k, d.ang, c.ang), fov = Lerp(k, d.fov, c.fov) }
		if k >= 1 then
			O.phase = "ouvert"
			montrerPage()
		end
	elseif O.phase == "ouvert" then
		vue = c
	else
		local d = O.depart or c
		vue = { pos = LerpVector(k, d.pos, origine), ang = LerpAngle(k, d.ang, angles), fov = Lerp(k, d.fov, fov) }
		if k >= 1 then finirRetour() end
	end
	O.derniere = { pos = vue.pos, ang = vue.ang, fov = vue.fov }
	return { origin = vue.pos, angles = vue.ang, fov = vue.fov, drawviewer = false }
end)



local CACHES = {
	CHudHealth = true, CHudBattery = true, CHudAmmo = true, CHudSecondaryAmmo = true, CHudCrosshair = true,
	CHudWeaponSelection = true, CHudDamageIndicator = true, CHudZoom = true,
	DarkRP_HUD = true, DarkRP_EntityDisplay = true, DarkRP_LocalPlayerHUD = true, DarkRP_Agenda = true,
	DarkRP_Hungermod = true, DarkRP_LockdownHUD = true, DarkRP_ChatReceivers = true,
}

local function estToujoursAutorise()
	if O.demo then return true end
	local p = LocalPlayer()
	if IsValid(p) and p:IsSuperAdmin() then return true end
	local m = K.Moi
	if m == nil then return true end
	return m.service ~= nil and (m.service.metier == "commissaire" or O.acces == true)
end

local tic = 0
local function surveiller()
	if O.phase ~= "aller" and O.phase ~= "ouvert" then return end
	local p = LocalPlayer()
	local ent = O.ent
	local raison
	if not IsValid(ent) then raison = "entite"
	elseif not IsValid(p) or not p:Alive() then raison = "mort"
	elseif p:InVehicle() then raison = "vehicule"
	elseif not O.demo and p:GetPos():DistToSqr(ent:GetPos()) > ((C().DistanceOrdinateur or 150) + 40) ^ 2 then raison = "loin"
	elseif not estToujoursAutorise() then raison = "fin du service"
	elseif gui.IsGameUIVisible() then raison = "menu"
	elseif not O.demo and ent.GetUtilisateur and RealTime() - O.ouvertA > 2 then
		local u = ent:GetUtilisateur()
		if u ~= p then raison = "verrou" end
	end
	if raison then API.Fermer() return end
	if O.phase == "ouvert" and not O.visible then montrerPage() end

	if O.lectureEnAttente and O.phase == "ouvert" and peutEnvoyer() then
		local t = O.lectureEnAttente
		O.lectureEnAttente = nil
		envoyer(t)
	end
	tic = tic + 1
	if tic % 8 == 0 and IsValid(p) then portrait("moi", p) end
end

local function poserHooks()
	hook.Add("HUDShouldDraw", "KvnPolice_Ordinateur", function(nom)
		if CACHES[nom] then return false end
	end)
	hook.Add("PreDrawViewModel", "KvnPolice_Ordinateur", function() return true end)
	hook.Add("PreDrawPlayerHands", "KvnPolice_Ordinateur", function() return true end)
	hook.Add("PrePlayerDraw", "KvnPolice_Ordinateur", function(p) if p == LocalPlayer() then return true end end)
	hook.Add("OnPauseMenuShow", "KvnPolice_Ordinateur", function()
		if O.phase == "aller" or O.phase == "ouvert" then
			API.Fermer()
			return false
		end
	end)

	hook.Add("PostDrawHUD", "KvnPolice_Ordinateur", function()
		if O.phase ~= "ouvert" or not O.visible then return end
		local r = rectMesure(O.dalle)
		if r then poserPage(r) end
	end)
	hook.Add("OnScreenSizeChanged", "KvnPolice_Ordinateur", function()
		if not O.phase or not O.dalle then return end
		if IsValid(O.fond) then O.fond:SetSize(ScrW(), ScrH()) end
		O.cible = vueCible(O.dalle)
		if O.visible then poserPage(rectCalcule(O.dalle, O.cible)) end
	end)
	timer.Create("KvnPolice_Ordinateur", 0.25, 0, surveiller)
end

local function retirerHooks()
	for _, h in ipairs({ "HUDShouldDraw", "PreDrawViewModel", "PreDrawPlayerHands", "PrePlayerDraw", "OnPauseMenuShow",
		"PostDrawHUD", "OnScreenSizeChanged" }) do
		hook.Remove(h, "KvnPolice_Ordinateur")
	end
	timer.Remove("KvnPolice_Ordinateur")
end

function finirRetour()
	O.phase = nil
	O.depart, O.derniere, O.cible, O.dalle = nil, nil, nil, nil
	if O.demo and API.Demo and API.Demo.fin then API.Demo.fin() end
	O.ent, O.demo = nil, nil
	retirerHooks()
end



function API.EstOuvert() return O.phase == "aller" or O.phase == "ouvert" end
function API.Entite() return O.ent end

function API.Ouvrir(ent, donnees, demo)
	if isnumber(ent) then ent = Entity(ent) end
	if not IsValid(ent) then return end
	if P.Fermer and P.Ouverte and P.Ouverte() then P.Fermer("ordinateur", true) end
	if KAVEN and KAVEN.Menus and KAVEN.Menus.FermerAutres then pcall(KAVEN.Menus.FermerAutres, "police") end
	if O.phase == "aller" or O.phase == "ouvert" then

		if istable(donnees) then
			versPage("donnees", donnees)
			if istable(donnees.enLigne) then relayerLive({ enLigne = donnees.enLigne, tableau = donnees.tableau, ceremonie = donnees.ceremonie, maintenant = donnees.maintenant }) end
		end
		return
	end
	O.demo = demo == true

	O.acces = istable(donnees) and istable(donnees.moi) and donnees.moi.acces == true

	O.depart = O.phase == "retour" and O.derniere or nil
	O.ent = ent
	O.dalle = dalle(ent)
	O.cible = vueCible(O.dalle)
	O.phase = "aller"
	O.debut = RealTime()
	O.ouvertA = RealTime()
	O.visible = false
	O.assemblage = {}
	O.portraits, O.nPortraits = {}, 0
	O.lectureEnAttente = nil
	O.enLigne = istable(donnees) and istable(donnees.enLigne) and donnees.enLigne or {}
	retirerHooks()
	poserHooks()
	creerPage()
	if istable(donnees) then
		versPage("donnees", donnees)
		relayerLive({ enLigne = O.enLigne, tableau = donnees.tableau, ceremonie = donnees.ceremonie, maintenant = donnees.maintenant })
	end
	son("ouvrir")
end

function API.Fermer()
	if O.phase ~= "aller" and O.phase ~= "ouvert" then return end
	if IsValid(O.fond) then O.fond:Remove() end
	O.fond, O.html, O.pret, O.visible = nil, nil, false, false
	O.file = {}
	O.assemblage = {}
	O.lectureEnAttente = nil
	O.depart = O.derniere or O.cible
	O.phase = "retour"
	O.debut = RealTime()
	timer.Remove("KvnPolice_Ordinateur")
	if not O.demo and P.Envoyer then P.Envoyer("ORDI_FERMER", {}) end
	son("fermer")

	timer.Create("KvnPolice_OrdiRetour", DUREE + 0.5, 1, function() if O.phase == "retour" then finirRetour() end end)
end



P.Installer = P.Installer or {}
P.Installer.ordinateur = function()
	P.Recepteur("ORDI_OUVRIR", function(t)
		API.Ouvrir(tonumber(t.ent) or t.ent, istable(t.donnees) and t.donnees or {})
	end)
	P.Recepteur("ORDI_DONNEES", function(t)
		if not API.EstOuvert() then return end
		recevoir(t)
	end)
end
if P.Recepteur then P.Installer.ordinateur() end


gameevent.Listen("entity_killed")
hook.Add("entity_killed", "KvnPolice_Ordinateur", function(d)
	if API.EstOuvert() and IsValid(LocalPlayer()) and d.entindex_killed == LocalPlayer():EntIndex() then API.Fermer() end
end)






API.Demo = API.Demo or {}
local support

function API.Demo.fin()
	hook.Remove("PostDrawOpaqueRenderables", "KvnPolice_OrdiDemo")
	hook.Remove("PostDrawTranslucentRenderables", "KvnPolice_OrdiDemo")
	if IsValid(support) then support:Remove() end
	support = nil
end

local DEMO_NOMS = {
	{ "Julien Martin", 2.3 }, { "Hugo Garnier", 12.1 }, { "Samir Dubois", 4.8 }, { "Rémi Faure", 16.2 }, { "Thomas Laurent", 0.8 },
	{ "Lucas Bernard", 1.6 }, { "Inès Haddad", 9.4 }, { "Nadia Kacem", 41.5 }, { "Marc Lefèvre", 7.2 }, { "Kevin Roux", 3.6 },
	{ "Sofiane Mansouri", 31 }, { "Baptiste Lemaire-Delacroix", 62 }, { "Yacine Traoré", 0.4 }, { "Léa Morel", 5.1 },
}

local function demoSid(i) return "765611980000" .. string.format("%05d", i) end

local function donneesDemo()
	local m = P.Maintenant and P.Maintenant() or os.time()
	local p = LocalPlayer()
	local lignes = {}
	for i, x in ipairs(DEMO_NOMS) do
		local sec = math.floor(x[2] * 3600)
		lignes[i] = { sid = demoSid(i), nom = x[1], sec = sec, grade = K.Grade and K.Grade(sec) or 1, vu = m - i * 1800,
			avert = (i == 5 and 2) or (i == 8 and 1) or nil, radie = i == 10 and 1 or nil, raid = (i == 2 or i == 7) and 1 or nil,
			susp = i == 13 and (m + 5 * 3600) or nil, med = (i % 4 == 0) and 2 or nil }
	end
	local enLigne = {
		{ sid = demoSid(1), e = IsValid(p) and p:EntIndex() or 1, metier = "policier" }, { sid = demoSid(2), metier = "gipn", branche = "brecheur" },
		{ sid = demoSid(3), metier = "policier" }, { sid = demoSid(4), metier = "bac", civil = "Karim Benali" }, { sid = demoSid(6), metier = "policier" },
		{ sid = demoSid(7), metier = "gipn", branche = "assaut" }, { sid = demoSid(9) }, { sid = demoSid(14) },
	}
	local base = {}
	base.maintenant = m
	base.moi = { id = IsValid(p) and p:SteamID64() or "", nom = "Paul Morel", commissaire = true }
	base.tableau = {
		unites = { policier = 4, gipn = 2, bac = 1, commissaire = 1 }, appels = { attente = 1, pris = 2 }, arrestationsJour = 7,
		alertes = { { id = 3, genre = "braquage", niveau = 3, titre = "Braquage de la bijouterie", lieu = "Bijouterie", debut = m - 140 } },
		note = { texte = "Contrôles renforcés autour de la banque jusqu'à minuit.", auteur = "Paul Morel", t = m - 3400 },
		agenda = "Couvre-feu à 23 h dans le centre.",
		derniereConvocation = { t = m - 29 * 60, lieu = "Salle de briefing", venus = 5, total = 7, absents = { "Thomas Laurent", "Nadia Kacem" } },
	}
	base.enLigne = enLigne
	base.ceremonie = { id = 4, lieu = "briefing", nom = "Salle de briefing", sous = "commissariat, 1er étage", debut = m + 8 * 60, fin = m + 23 * 60, par = "Paul Morel", phase = "attente" }
	base.ceremonies = {
		{ id = 3, debut = m - 26 * 3600, nom = "Hall d'accueil", par = "Paul Morel", etat = "finie", presents = 7, promotions = 2, medailles = 1 },
		{ id = 2, debut = m - 50 * 3600, nom = "Parking", par = "Marc Lefèvre", etat = "annulee", presents = 0, promotions = 0, medailles = 0 },
	}
	return base, lignes
end

local function journalDemo()
	local m = P.Maintenant and P.Maintenant() or os.time()
	return {
		{ t = m - 300, genre = "avertissement", texte = "Thomas Laurent averti par Paul Morel : tir sur un civil qui n'était pas recherché (2/3)", sid = demoSid(5) },
		{ t = m - 1500, genre = "promotion", texte = "Hugo Garnier passe Aspirant (Paul Morel)", sid = demoSid(2) },
		{ t = m - 2600, genre = "ceremonie", texte = "Paul Morel programme une cérémonie : Salle de briefing, à 21 h 40." },
		{ t = m - 3480, genre = "arrestation", texte = "Yanis Moreau écroué 5 min par Samir Dubois (braquage, tirs en ville)" },
		{ t = m - 5200, genre = "raid", texte = "Inès Haddad entre sur la liste du GIGN (Paul Morel)", sid = demoSid(7) },
		{ t = m - 7700, genre = "radiation", texte = "Kevin Roux radié par Paul Morel : corruption", sid = demoSid(10) },
		{ t = m - 9000, genre = "note", texte = "Paul Morel : contrôles renforcés autour de la banque jusqu'à minuit." },
	}
end

local function dossierDemo(s)
	local base, lignes = donneesDemo()
	for i, l in ipairs(lignes) do
		if l.sid == s then
			local g = l.grade
			local gs = C().Grades and C().Grades[g + 1]
			local en = nil
			for _, x in ipairs(base.enLigne) do if x.sid == s then en = x end end
			return {
				sid = s, nom = l.nom, grade = g, gradeNom = C().Grades and C().Grades[g] and C().Grades[g].nom or "", secondes = l.sec,
				prochain = gs and { grade = gs.id, nom = gs.nom, seuil = gs.seuil, reste = math.max(0, gs.seuil - l.sec) } or nil,
				enLigne = en ~= nil, enService = en ~= nil and en.metier ~= nil, metier = en and en.metier, branche = en and en.branche, civil = en and en.civil,
				vu = l.vu, stats = { arrestations = 3 * i, appels = 2 * i, braquages = i % 3, amendes = i, ceremonies = i % 2 },
				medailles = i % 4 == 0 and { { id = "arrestation_1", nom = "Première arrestation", t = base.maintenant - 86400 }, { id = "citation", nom = "Citation à l'ordre", t = base.maintenant - 3600 } } or {},
				avertissements = l.avert or 0, suspendu = l.susp or 0, renvoye = 0, radie = l.radie == 1, raid = l.raid == 1,
				commissaire = false, offert = 0, test = true, sanctions = {}, historique = journalDemo(),
			}
		end
	end
end


function API.Demo.action(nom, d)
	timer.Simple(0.25, function()
		if not API.EstOuvert() then return end
		if nom == "dossier" then
			local x = dossierDemo(d.cible)
			if x then recevoir({ dossier = x }) else recevoir({ resultat = { action = nom, ok = false, message = "Cet agent n'a pas de dossier." } }) end
		elseif nom == "registre" then
			local _, lignes = donneesDemo()
			versPage("registre", { lignes = lignes, total = #lignes })
		elseif nom == "journal" then
			versPage("journal", { lignes = journalDemo(), demande = d.n })
		elseif nom == "casier" then
			local m = os.time()
			recevoir({ casier = { q = d.q, resultats = { { sid = "76561190000000001", nom = "Yanis Moreau", n = 4, dernier = m - 3480, total = 1260, enLigne = true, recherche = true },
				{ sid = "76561190000000002", nom = "Léo Marchand", n = 1, dernier = m - 90000, total = 120 } } } })
		elseif nom == "casier_fiche" then
			local m = os.time()
			recevoir({ casierFiche = { sid = d.cible, nom = "Yanis Moreau", enLigne = true, recherche = true, motif = "Braquage de la bijouterie",
				passages = { { t = m - 3480, ids = { "braquage", "tirs" }, secondes = 300, agent = "Samir Dubois" }, { t = m - 86000, ids = { "refus" }, secondes = 120, agent = "Julien Martin" } } } })
		else
			local x = d.cible and dossierDemo(d.cible) or nil
			recevoir({ resultat = { action = nom, ok = true, message = "C'est fait (démonstration).", cible = d.cible }, dossier = x })
		end
	end)
end

P.Demos.ordi = function(args)
	local p = LocalPlayer()
	local ent
	for _, e in ipairs(ents.FindByClass("kvn_police_ordinateur")) do
		if e:GetPos():DistToSqr(p:GetPos()) < 1200 * 1200 then ent = e break end
	end
	if not ent then
		API.Demo.fin()
		support = ClientsideModel("models/hunter/blocks/cube025x025x025.mdl", RENDERGROUP_OPAQUE)
		if not IsValid(support) then return end
		support:SetNoDraw(true)
		local yaw = p:EyeAngles().y
		local devant = Angle(0, yaw, 0):Forward()
		support:SetPos(p:EyePos() + devant * 42 - Vector(0, 0, 26))
		support:SetAngles(Angle(0, yaw + 180, 0))
		ent = support
		hook.Add("PostDrawOpaqueRenderables", "KvnPolice_OrdiDemo", function(profondeur, ciel, ciel3d)
			if profondeur or ciel3d or not IsValid(support) then return end
			local R = K.Rendu
			if R and R.Ordinateur then R.Ordinateur.Dessiner(support) end
		end)
		hook.Add("PostDrawTranslucentRenderables", "KvnPolice_OrdiDemo", function(profondeur, ciel)
			if profondeur or ciel or not IsValid(support) then return end
			local R = K.Rendu
			if R and R.Ordinateur then R.Ordinateur.DessinerTranslucide(support) end
		end)
	end
	local base, lignes = donneesDemo()

	local cfg = C()
	base.config = { motifMax = cfg.MotifMax or 120, noteMax = cfg.NoteMax or 300, motifMin = cfg.MotifMin or 3, avertissementsSuspension = 3,
		suspensionHeures = 24, renvoiMinutes = 30, offrir = { 1800, 3600, 7200 }, offertMax = cfg.BonusMax or 7200, promotionDelai = 86400,
		blacklist = cfg.Blacklist, blacklistMax = cfg.BlacklistMax, blacklistPerte = cfg.BlacklistPerte,
		convocationMax = cfg.MotifMax or 120, gradeRaid = cfg.GradeRAID or 4, ceremonie = K.CeremonieConfig }
	base.grades = {}
	for i, g in ipairs(cfg.Grades or {}) do base.grades[i] = { id = g.id or i, nom = g.nom, court = g.court, seuil = g.seuil } end
	base.medailles = {}
	for _, m in ipairs(K.Medailles or {}) do
		base.medailles[#base.medailles + 1] = { id = m.id, nom = m.nom, texte = m.texte, famille = m.famille, metal = m.metal, main = m.main }
	end
	base.lieux = {}
	for _, l in ipairs(K.LieuxCeremonie and K.LieuxCeremonie() or {}) do base.lieux[#base.lieux + 1] = { id = l.id, nom = l.nom, sous = l.sous } end
	base.delais = cfg.Convocation and cfg.Convocation.delais or { 60, 120, 300 }
	base.delaisCeremonie = K.CeremonieConfig and K.CeremonieConfig.delais or { 300, 600, 900, 1800 }
	base.unites = { policier = { nom = "Gendarme", places = 10 }, gipn = { nom = "GIGN", places = 5 }, bac = { nom = "BAC", places = 2 }, commissaire = { nom = "Commissaire", places = 2 } }
	base.infractions = {}
	for id, inf in pairs(cfg.InfractionParId or {}) do base.infractions[id] = inf.nom end
	base.registreAttendu = true
	API.Ouvrir(ent, base, true)
	timer.Simple(0.4, function()
		if not API.EstOuvert() then return end
		versPage("registre", { lignes = lignes, total = #lignes })
		versPage("journal", { lignes = journalDemo(), demande = 80 })
	end)
	if args[1] then
		local onglet = args[1]
		timer.Simple(0.9, function() if API.EstOuvert() then versPage("onglet", onglet) end end)
	end
end

