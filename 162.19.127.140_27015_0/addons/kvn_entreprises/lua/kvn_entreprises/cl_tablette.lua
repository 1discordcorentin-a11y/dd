-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/cl_tablette.lua
















KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
E.Ordi = E.Ordi or {}
local API = E.Ordi
E.TabletteCl = E.TabletteCl or {}
local T = E.TabletteCl
local NET = "kvn_ent_tablette"
local CLASSE = "kvn_ent_tablette"


if IsValid(T.fond) then T.fond:Remove() end
T.fond, T.html, T.pret, T.file = nil, nil, false, {}
timer.Remove("KvnEnt_Tablette")
hook.Remove("OnPauseMenuShow", "KvnEnt_Tablette")
hook.Remove("HUDShouldDraw", "KvnEnt_Tablette")

local PAGE_L, PAGE_H = 1600, 900
local CADRE = 22



function T.Ouverte() return IsValid(T.fond) end
API.Tablette = T
function API.TabletteOuverte() return T.Ouverte() end


function T.Js(code)
	if IsValid(T.html) and T.pret then
		T.html:RunJavascript(code)
	else
		T.file[#T.file + 1] = code
		if #T.file > 200 then table.remove(T.file, 1) end
	end
end


local function rect()
	local h = math.floor(ScrH() * 0.84)
	local l = math.floor(h * PAGE_L / PAGE_H)
	if l > ScrW() * 0.9 then
		l = math.floor(ScrW() * 0.9)
		h = math.floor(l * PAGE_H / PAGE_L)
	end
	return math.floor((ScrW() - l) / 2), math.floor((ScrH() - h) / 2), l, h
end

local function envoyerTaille()
	if not (IsValid(T.html) and T.pret) then return end
	local w, h = T.html:GetWide(), T.html:GetTall()
	local z = math.min(h / PAGE_H, w / PAGE_L)
	if z > 0 then T.html:RunJavascript(string.format("if(window.KO&&KO.taille)KO.taille(%.2f,%.2f,%.5f)", w / z, h / z, z)) end
end

local actions = {}
local function actionPage(nom, json)
	nom = tostring(nom or "")
	if nom == "fermer" then T.Fermer() return end
	if not T.Ouverte() or #nom > 40 then return end
	local t = RealTime()
	for i = #actions, 1, -1 do if t - actions[i] > 1 then table.remove(actions, i) end end
	if #actions >= 5 then return end
	actions[#actions + 1] = t
	json = isstring(json) and json or ""
	if #json > 4000 then return end
	hook.Run("KvnEnt_OrdiAction", nom, json, nil)
end

local VOILE = Color(6, 14, 18, 150)
local COQUE = Color(16, 22, 26)
local COQUE_BORD = Color(52, 64, 70)

local function inscrireMenu()
	local Me = KAVEN and KAVEN.Menus
	if not (Me and Me.Enregistrer) then return nil end
	Me.Enregistrer("entreprise_tablette", function() return T.Ouverte() end, function() T.Fermer() end)
	return Me
end
hook.Add("InitPostEntity", "KvnEnt_TabletteMenu", function() inscrireMenu() end)





function T.PauseNotifs(oui)
	if oui then
		hook.Add("HUDShouldDraw", "KvnEnt_Tablette", function(nom) if nom == "KvnNotif" then return false end end)
	else
		hook.Remove("HUDShouldDraw", "KvnEnt_Tablette")
	end
end

local function surveiller()
	if not T.Ouverte() then timer.Remove("KvnEnt_Tablette") return end
	local p = LocalPlayer()
	local w = IsValid(p) and p:GetActiveWeapon()
	if not IsValid(p) or not p:Alive() or gui.IsGameUIVisible() or not (IsValid(w) and w:GetClass() == CLASSE) then T.Fermer() end
end



function T.Ouvrir(guide)
	if T.Ouverte() then return end
	if isfunction(API.EstOuvert) and API.EstOuvert() then return end
	local page = isfunction(API.PageHTML) and API.PageHTML()
	if not (isstring(page) and page ~= "") then

		net.Start(NET) net.WriteUInt(2, 2) net.SendToServer()
		return
	end
	local Me = inscrireMenu()
	if Me and Me.FermerAutres then Me.FermerAutres("entreprise_tablette") end
	local x, y, l, h = rect()
	local bord = math.max(10, math.floor(CADRE * ScrH() / 1080))
	local fond = vgui.Create("EditablePanel")
	fond:SetPos(0, 0)
	fond:SetSize(ScrW(), ScrH())
	fond.Paint = function(_, w, hh)
		surface.SetDrawColor(VOILE)
		surface.DrawRect(0, 0, w, hh)
		draw.RoundedBox(bord + 8, x - bord - 2, y - bord - 2, l + 2 * bord + 4, h + 2 * bord + 4, COQUE_BORD)
		draw.RoundedBox(bord + 6, x - bord, y - bord, l + 2 * bord, h + 2 * bord, COQUE)
	end
	fond.OnMousePressed = function() T.Fermer() end
	fond.OnKeyCodePressed = function(_, k) if k == KEY_ESCAPE then T.Fermer() end end
	local html = vgui.Create("DHTML", fond)
	html:SetAllowLua(false)
	html:SetPos(x, y)
	html:SetSize(l, h)
	html.OnDocumentReady = function(self)
		if T.html ~= self then return end
		self:AddFunction("gmod", "action", function(nom, json)
			local ok, err = pcall(actionPage, nom, json)
			if not ok then ErrorNoHalt("[Entreprises] tablette, action " .. tostring(nom) .. " : " .. tostring(err) .. "\n") end
		end)
		T.pret = true
		envoyerTaille()
		for _, code in ipairs(T.file) do self:RunJavascript(code) end
		T.file = {}
		if isfunction(API.VersPage) then API.VersPage("afficher", {}) end
	end
	T.pret, T.file = false, {}
	html:SetHTML(page)
	fond:MakePopup()
	fond:SetKeyboardInputEnabled(true)
	T.fond, T.html = fond, html

	hook.Add("OnPauseMenuShow", "KvnEnt_Tablette", function()
		if T.Ouverte() then
			T.Fermer()
			return false
		end
	end)
	timer.Create("KvnEnt_Tablette", 0.25, 0, surveiller)
	T.PauseNotifs(true)

	if guide and isfunction(API.VersPage) then API.VersPage("guide", { etape = "commande" }) end

	hook.Run("KvnEnt_OrdiOuvert", nil)
end


function T.Fermer(serveur)
	if not T.Ouverte() then return end
	T.fond:Remove()
	T.fond, T.html, T.pret, T.file = nil, nil, false, {}
	timer.Remove("KvnEnt_Tablette")
	hook.Remove("OnPauseMenuShow", "KvnEnt_Tablette")
	T.PauseNotifs(false)
	if not serveur then
		net.Start(NET)
		net.WriteUInt(2, 2)
		net.SendToServer()
	end
	hook.Run("KvnEnt_OrdiFerme")
end

net.Receive(NET, function()
	local op = net.ReadUInt(2)
	if op == 1 then T.Ouvrir(net.ReadBool()) elseif op == 2 then T.Fermer(true) end
end)

hook.Add("OnScreenSizeChanged", "KvnEnt_Tablette", function() if T.Ouverte() then T.Fermer() end end)











local function kc()
	local T3 = KavenCapital and KavenCapital.Tablette3D
	if not (T3 and istable(T3.Armes) and isfunction(T3.Dessiner) and isfunction(T3.PostVue) and isfunction(T3.PositionVue)
		and isfunction(T3.DessinerMonde)) then return nil end
	T3.Armes[CLASSE] = true



	if not T3.KvnEntEnveloppe then
		local avant = T3.Dessiner
		T3.KvnEntEnveloppe = true
		T3.Dessiner = function(m, o) return T.DessinerKC(avant, m, o) end
	end
	return T3
end
T.KC = kc







local RTW, RTH = 928, 608
T.Ecran = T.Ecran or { rt = {}, mat = {}, sig = {}, peint = {}, vu = {} }
local EC = T.Ecran
local C_FOND, C_BANDE, C_CRAIE, C_CRAIE2, C_SARCELLE = Color(10, 31, 38), Color(16, 44, 53), Color(244, 247, 243), Color(176, 196, 198), Color(34, 201, 190)
local polices = false
local function creerPolices()
	if polices then return end
	polices = true
	surface.CreateFont("KvnEnt.TabEcranNom", { font = "Kaven Titre", size = math.floor(58 * 1.145), weight = 400, antialias = true, extended = true })
	surface.CreateFont("KvnEnt.TabEcranHeure", { font = "Kaven Titre", size = math.floor(120 * 1.145), weight = 400, antialias = true, extended = true })
	surface.CreateFont("KvnEnt.TabEcranTexte", { font = "Kaven Texte Moyen", size = math.floor(30 * 1.251), weight = 400, antialias = true, extended = true })
	surface.CreateFont("KvnEnt.TabEcranPetit", { font = "Kaven Texte Fort", size = math.floor(22 * 1.251), weight = 400, antialias = true, extended = true })
end

local function cible(genre)
	if not EC.rt[genre] then
		EC.rt[genre] = GetRenderTargetEx("kvn_ent_tablette_" .. genre, RTW, RTH, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, bit.bor(4, 8, 16), 0, IMAGE_FORMAT_RGBA8888)
		EC.mat[genre] = CreateMaterial("kvn_ent_tablette_" .. genre .. "_mat", "UnlitGeneric", { ["$basetexture"] = EC.rt[genre]:GetName() })
	end
	return EC.rt[genre]
end



local function nomEntreprise()
	local m = E.Moi
	if istable(m) and isstring(m.nom) and m.nom ~= "" then return m.nom end
	local p = LocalPlayer()
	local cle = E.Monde and E.Monde.NW_NOM or "kvn_ent_nom"
	local nw = IsValid(p) and isfunction(p.GetNW2String) and p:GetNW2String(cle, "") or ""
	return nw ~= "" and nw or "Mon entreprise"
end

local function signature(genre)
	return genre == "proprio" and (nomEntreprise() .. os.date("%H%M")) or os.date("%H%M")
end

local function peindre(genre)
	creerPolices()
	render.PushRenderTarget(cible(genre))
		render.Clear(C_FOND.r, C_FOND.g, C_FOND.b, 255)
		cam.Start2D()
			surface.SetDrawColor(C_BANDE)
			surface.DrawRect(0, 0, RTW, 96)
			surface.SetDrawColor(C_SARCELLE)
			surface.DrawRect(0, 96, RTW, 4)
			draw.SimpleText("ENTREPRISE", "KvnEnt.TabEcranPetit", 48, 48, C_SARCELLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(os.date("%H:%M"), "KvnEnt.TabEcranPetit", RTW - 48, 48, C_CRAIE2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			if genre == "proprio" then
				local nom = nomEntreprise()
				surface.SetFont("KvnEnt.TabEcranNom")
				if surface.GetTextSize(nom) > RTW - 96 then nom = E.Couper(nom, 28) end
				draw.SimpleText(nom, "KvnEnt.TabEcranNom", RTW / 2, 286, C_CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("Clic gauche : ouvrir ta gestion", "KvnEnt.TabEcranTexte", RTW / 2, 400, C_SARCELLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				draw.SimpleText(os.date("%H:%M"), "KvnEnt.TabEcranHeure", RTW / 2, 300, C_CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("Tablette d'entreprise", "KvnEnt.TabEcranTexte", RTW / 2, 430, C_CRAIE2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		cam.End2D()
	render.PopRenderTarget()
end

local function peintre()
	local t = RealTime()
	local actif = false
	for _, genre in ipairs({ "proprio", "neutre" }) do
		if t - (EC.vu[genre] or -10) < 1 then
			actif = true
			local s = signature(genre)

			if s ~= EC.sig[genre] or t - (EC.peint[genre] or -100) >= 30 then
				EC.sig[genre] = s
				local ok, err = pcall(peindre, genre)
				if ok then EC.peint[genre] = t else ErrorNoHalt("[Entreprises] écran de la tablette : " .. tostring(err) .. "\n") end
			end
		end
	end
	if not actif then
		hook.Remove("PreRender", "KvnEnt_TabletteEcran")
		EC.actif = false
	end
end


local function ecran(genre)
	EC.vu[genre] = RealTime()
	if not EC.actif then
		EC.actif = true
		hook.Add("PreRender", "KvnEnt_TabletteEcran", peintre)
	end
	return EC.peint[genre] and EC.mat[genre] or nil
end

local function detenteur(o)
	local c = o and o.cle
	if c == "vue" then return LocalPlayer() end
	if isentity(c) and IsValid(c) and c:IsPlayer() then return c end
	return nil
end




function T.DessinerKC(avant, m, o)
	local ply = detenteur(o)
	local w = IsValid(ply) and ply:GetActiveWeapon()
	if not (IsValid(w) and w:GetClass() == CLASSE) then return avant(m, o) end
	local mat = ecran(ply == LocalPlayer() and "proprio" or "neutre")
	local e, em, r = o.ecran, o.ecranMat, o.reflet
	o.ecran, o.ecranMat, o.reflet = "noir", mat, 0
	local ok, err = pcall(avant, m, o)
	o.ecran, o.ecranMat, o.reflet = e, em, r
	if not ok then error(err, 0) end
end





function T.Preparer()
	local T3 = kc()
	if not (T3 and isfunction(T3.Preparer)) or timer.Exists("KvnEnt_TablettePrep") then return end
	timer.Create("KvnEnt_TablettePrep", 0.25, 0, function()
		local K = kc()
		if not K or K.Preparer() then timer.Remove("KvnEnt_TablettePrep") end
	end)
end

function T.Deploiement(w)
	T.aideA = RealTime()
	local T3 = kc()
	if T3 and isfunction(T3.Deploiement) then T3.Deploiement(w) end
end

function T.Rangement(w)
	T.aideA = nil
	local T3 = kc()
	if T3 and isfunction(T3.Rangement) then T3.Rangement(w) end
end



local L_, H_, EP = 11, 7.4, 0.3
local MINS, MAXS = Vector(-L_ / 2, -EP / 2, -H_ / 2), Vector(L_ / 2, EP / 2, H_ / 2)
local E_MINS, E_MAXS = Vector(-L_ / 2 + 0.35, -EP / 2 - 0.03, -H_ / 2 + 0.35), Vector(L_ / 2 - 0.35, -EP / 2, H_ / 2 - 0.35)
local F_MINS, F_MAXS = Vector(-L_ / 2 + 0.35, -EP / 2 - 0.05, H_ / 2 - 1.15), Vector(L_ / 2 - 0.35, -EP / 2 - 0.03, H_ / 2 - 0.75)
local C_COQUE, C_ECRAN, C_FILET = Color(22, 28, 32), Color(10, 31, 38), Color(34, 201, 190)
local POS, ANG, PLAT = Vector(), Angle(), Angle()

local function dalle(pos, ang)
	render.SetColorMaterial()
	render.DrawBox(pos, ang, MINS, MAXS, C_COQUE)
	render.DrawBox(pos, ang, E_MINS, E_MAXS, C_ECRAN)
	render.DrawBox(pos, ang, F_MINS, F_MAXS, C_FILET)
end

local function versLaVue(a, couche)
	ANG:Set(a)
	ANG:RotateAroundAxis(a:Up(), -90)
	ANG:RotateAroundAxis(a:Right(), -couche)
	return ANG
end



function T.PreVue(w, vm)
	local T3 = kc()
	if T3 then T3.PreVue(w, vm) return nil end
	if T.Ouverte() then return true end
	local o, a = EyePos(), EyeAngles()
	POS:Set(o)
	POS:Add(a:Forward() * 22)
	POS:Add(a:Up() * -7.5)
	dalle(POS, versLaVue(a, 35))
	return true
end

function T.PostVue(w, vm)
	local T3 = kc()
	if T3 then T3.PostVue(w, vm) end
end

function T.PositionVue(w, pos, ang)
	local T3 = kc()
	if T3 then return T3.PositionVue(w, pos, ang) end
	return pos, ang
end


function T.DessinerMonde(arme)
	local T3 = kc()
	if T3 then T3.DessinerMonde(arme) return end
	local p = arme:GetOwner()
	if not IsValid(p) then return end
	local os = p:LookupBone("ValveBiped.Bip01_R_Hand")
	if not os then return end
	local bp = p:GetBonePosition(os)
	if not bp then return end
	PLAT:SetUnpacked(0, p:EyeAngles().y, 0)
	POS:Set(bp)
	POS:Add(PLAT:Forward() * 3)
	POS:Add(PLAT:Right() * -3)
	POS.z = POS.z + 2
	dalle(POS, versLaVue(PLAT, 28))
end



surface.CreateFont("KvnEnt.TabletteAide", { font = "Kaven Texte Moyen", size = math.max(14, math.floor(ScrH() / 1080 * 18)), weight = 400, antialias = true, extended = true })
local AIDE_TEXTE, AIDE_OMBRE = Color(244, 247, 243), Color(7, 17, 21)
T.AIDE = "Clic gauche : ouvrir la tablette de ton entreprise"




function T.AideOpacite()
	if not T.aideA or T.Ouverte() or vgui.CursorVisible() then return 0 end
	local p = LocalPlayer()
	if not IsValid(p) or not p:Alive() or p:InVehicle() then return 0 end
	if isfunction(API.EstOuvert) and API.EstOuvert() then return 0 end
	local CM = E.Commandes
	if CM and isfunction(CM.PleinEcran) and CM.PleinEcran() then return 0 end
	return math.Clamp(1 - (RealTime() - T.aideA - 6) / 1.5, 0, 1)
end

function T.AideHUD()
	local a = T.AideOpacite()
	if a <= 0 then return end
	AIDE_TEXTE.a, AIDE_OMBRE.a = 215 * a, 170 * a
	draw.SimpleTextOutlined(T.AIDE, "KvnEnt.TabletteAide", ScrW() / 2, ScrH() - 74, AIDE_TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, AIDE_OMBRE)
end






T.ICONE = "kaven_f4/ent_tablette_v1.png"
local ICONE_PNG = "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"
local function poserIcone()
	local png = util.Base64Decode(ICONE_PNG)
	if not png or #png == 0 then return end
	if file.Size(T.ICONE, "DATA") ~= #png then
		file.CreateDir("kaven_f4")
		file.Write(T.ICONE, png)
	end
	KAVEN = KAVEN or {}
	KAVEN.F4IconesFichiers = KAVEN.F4IconesFichiers or {}
	local cmd = E.Config and E.Config.Tablette and E.Config.Tablette.commande or "tabletteentreprise"
	KAVEN.F4IconesFichiers["entity:" .. cmd] = T.ICONE
end
poserIcone()
