-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/99j-manga.lua














local M = KAVEN.Manga
local N = KAVEN.Net
local B = {}
M.Bandeau = B

local LARGEUR, HAUTEUR = 1200, 300
local CARTE_W, CARTE_H = 1100, 230
local TAILLE = 0.8
local RANG = 6
local DUREE = 25

local page, pret, attente, yPage = nil, false, {}, nil
local visible, variante, ouvertA = false, nil, nil

local function echelle() return math.Clamp(ScrH() / 1080, 0.7, 1.5) * TAILLE end

local function js(code)
	if IsValid(page) and pret then page:QueueJavascript(code) else attente[#attente + 1] = code end
end

local function hautVoulu()
	local s = echelle()
	local y = math.floor(10 * s)
	local Z = KAVEN.Zones
	if Z and Z.Sous then
		local w = math.floor(CARTE_W * s)
		y = Z.Sous("manga", math.floor((ScrW() - w) / 2), y, w, math.floor(CARTE_H * s), RANG, math.floor(8 * s))
	end
	return y
end

local function placer()
	if not IsValid(page) then return end
	local s = echelle()
	local w, h = math.floor(LARGEUR * s), math.floor(HAUTEUR * s)
	yPage = hautVoulu()
	page:SetSize(w, h)
	page:SetPos(math.floor((ScrW() - w) / 2), yPage)
	if pret then page:QueueJavascript(string.format("document.body.style.zoom = '%.3f';", s)) end
end




local function reste() return ouvertA and math.max(0, math.ceil(ouvertA - CurTime())) or 0 end

local VIOLET, CREME = Color(204, 38, 214), Color(248, 244, 250)
local function dire(...) chat.AddText(VIOLET, "[Demon Slayer RP] ", CREME, ...) end

local function duree(s)
	local h, m = math.floor(s / 3600), math.floor((s % 3600) / 60)
	if h > 0 then return string.format("%d h %02d", h, m) end
	if m > 0 then return string.format("%d min", m) end
	return string.format("%d s", s)
end

local function partir()
	surface.PlaySound("garrysmod/ui_click.wav")
	if permissions and isfunction(permissions.AskToConnect) then
		permissions.AskToConnect(M.Adresse)
	else
		gui.OpenURL("steam://connect/" .. M.Adresse)
	end
end




surface.CreateFont("KvnManga.Titre", { font = "Titan One", size = 34, weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnManga.Texte", { font = "Fredoka", size = 21, weight = 500, antialias = true, extended = true })
surface.CreateFont("KvnManga.Bouton", { font = "Titan One", size = 22, weight = 400, antialias = true, extended = true })
local PRUNE, ENCRE, ROSE = Color(30, 9, 45), Color(18, 5, 28), Color(247, 176, 247)
local fenetre

local function bouton(parent, texte, plein, x, y, w, h, quand)
	local b = vgui.Create("DButton", parent)
	b:SetPos(x, y)
	b:SetSize(w, h)
	b:SetText("")
	b.Paint = function(s, pw, ph)
		local survol = s:IsHovered()
		local y = survol and 1 or 0
		draw.RoundedBox(ph / 2, 0, 3, pw, ph - 3, ENCRE)
		if plein then
			draw.RoundedBox(ph / 2, 0, y, pw, ph - 3, survol and Color(238, 90, 246) or VIOLET)
		else
			draw.RoundedBox(ph / 2, 0, y, pw, ph - 3, VIOLET)
			draw.RoundedBox(ph / 2 - 3, 3, y + 3, pw - 6, ph - 9, survol and Color(60, 20, 84) or PRUNE)
		end
		draw.SimpleText(texte, "KvnManga.Bouton", pw / 2, (ph - 3) / 2 + y, CREME, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	b.DoClick = quand
	return b
end

function B.Confirmer()
	if IsValid(fenetre) then fenetre:Remove() end
	local w, h = 580, 250
	local f = vgui.Create("EditablePanel")
	fenetre = f
	f:SetSize(ScrW(), ScrH())
	f:SetPos(0, 0)
	f:MakePopup()
	f:SetKeyboardInputEnabled(true)
	local x0, y0 = (ScrW() - w) / 2, (ScrH() - h) / 2
	f.Paint = function(_, pw, ph)
		surface.SetDrawColor(12, 3, 20, 200)
		surface.DrawRect(0, 0, pw, ph)
		draw.RoundedBox(18, x0 - 4, y0 - 4, w + 8, h + 8, ENCRE)
		draw.RoundedBox(16, x0, y0, w, h, PRUNE)
		draw.RoundedBoxEx(16, x0, y0, w, 8, VIOLET, true, true, false, false)
		draw.SimpleText("DEMON SLAYER RP", "KvnManga.Titre", pw / 2, y0 + 50, CREME, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Tu vas quitter KAVEN pour rejoindre le Demon Slayer RP.", "KvnManga.Texte", pw / 2, y0 + 98, CREME, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Tu peux revenir quand tu veux : tout ici reste à toi.", "KvnManga.Texte", pw / 2, y0 + 126, ROSE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	local fermer = function() if IsValid(f) then f:Remove() end end
	bouton(f, "Y ALLER", true, x0 + 40, y0 + 168, 240, 54, function() fermer() partir() end)
	bouton(f, "RESTER ICI", false, x0 + w - 280, y0 + 168, 240, 54, fermer)
	f.OnKeyCodePressed = function(_, k)
		if k == KEY_ESCAPE then fermer()
		elseif k == KEY_ENTER or k == KEY_PAD_ENTER then fermer() partir() end
	end

	f.Think = function() if input.IsKeyDown(KEY_ESCAPE) then fermer() gui.HideGameUI() end end
	surface.PlaySound("garrysmod/ui_hover.wav")
end


function B.Rejoindre()
	if reste() > 0 then
		return dire("Ouverture à 17h, dans " .. duree(reste()) .. ". Reviens taper ", VIOLET, "!manga", CREME, " à l'heure !")
	end
	B.Confirmer()
end



local toucheActive = false
local function touche()
	local t = input.LookupBinding("gm_showspare1", true)
	return t and string.upper(t) or "F3"
end

local function prendreTouche(oui)
	if oui == toucheActive then return end
	toucheActive = oui
	if oui then

		hook.Add("PlayerBindPress", "kaven_manga", function(_, bind, presse)
			if not presse or not string.find(string.lower(bind), "gm_showspare1", 1, true) then return end
			B.Rejoindre()
			return true
		end)
	else
		hook.Remove("PlayerBindPress", "kaven_manga")
	end
end



local function creer()
	if IsValid(page) then return end
	pret, attente = false, attente or {}
	page = vgui.Create("DHTML")
	page:SetPaintedManually(false)
	page:SetMouseInputEnabled(false)
	page:SetKeyboardInputEnabled(false)
	page:SetAllowLua(false)
	page:AddFunction("kaven", "rejoindre", function() B.Rejoindre() end)
	page.OnDocumentReady = function()
		pret = true
		placer()
		for _, code in ipairs(attente) do page:QueueJavascript(code) end
		attente = {}
	end
	local P = KAVEN.PolicesWeb
	local html = table.concat(KAVEN.MangaWeb or {})
	page:SetHTML(P and P.Page and P.Page(html) or html)
	page:SetVisible(false)
	placer()
end

local function fermer()
	if not visible then return end
	visible = false
	prendreTouche(false)
	timer.Remove("kaven_manga_ouvrir")
	js("window.kavenManga && kavenManga.fermer();")
	timer.Create("kaven_manga_cacher", 0.8, 1, function()
		if IsValid(page) and not visible then page:SetVisible(false) end
		if KAVEN.Zones and KAVEN.Zones.Retirer then KAVEN.Zones.Retirer("manga") end
	end)
end


function B.Montrer(v, secondes)
	creer()
	timer.Remove("kaven_manga_cacher")
	variante, visible = v, true
	page:SetVisible(true)
	placer()
	js(string.format("window.kavenManga && kavenManga.montrer(%s);", util.TableToJSON({
		variante = v, secondes = secondes, kristaux = M.Kristaux, commande = "!manga", touche = touche() })))
	surface.PlaySound("garrysmod/save_load4.wav")
	prendreTouche(v == "ouvert")

	timer.Remove("kaven_manga_ouvrir")
	if v == "jour" and secondes > 0 and secondes < DUREE then
		timer.Create("kaven_manga_ouvrir", secondes, 1, function()
			if not visible then return end
			variante = "ouvert"
			js("window.kavenManga && kavenManga.ouvrir && kavenManga.ouvrir();")
			prendreTouche(true)
		end)
	end
	timer.Create("kaven_manga_fin", DUREE, 1, fermer)
end

N.Recevoir("kvn.manga.annonce", function(d)
	ouvertA = CurTime() + (d.secondes or 0)
	local v = M.Variantes[d.variante]
	if v == "rappel" then
		return dire("C'est ouvert ! 1 h de jeu là-bas = ", Color(255, 209, 102), M.Kristaux .. " Kristaux", CREME,
			", valables sur les 2 serveurs. Tape ", VIOLET, "!manga", CREME, " pour y aller.")
	end
	if v then B.Montrer(v, d.secondes or 0) end
end)

N.Recevoir("kvn.manga.rejoindre", function(d)
	ouvertA = CurTime() + (d.secondes or 0)
	B.Rejoindre()
end)


hook.Add("HUDPaint", "kaven_manga", function()
	if not (visible and IsValid(page) and page:IsVisible()) then return end
	local Z = KAVEN.Zones
	if not (Z and Z.Poser) then return end
	local s = echelle()
	local w = math.floor(CARTE_W * s)
	local y = hautVoulu()
	if y ~= yPage then placer() end
	Z.Poser("manga", math.floor((ScrW() - w) / 2), yPage + math.floor(8 * s), w, math.floor(CARTE_H * s), RANG)
end)

hook.Add("OnScreenSizeChanged", "kaven_manga", function() placer() end)


local hud = GetConVar("cl_drawhud")
timer.Create("kaven_manga_hud", 0.5, 0, function()
	if not IsValid(page) or not visible then return end
	local montre = not hud or hud:GetBool()
	if page:IsVisible() ~= montre then page:SetVisible(montre) end
end)


concommand.Add("kvn_manga_demo", function(_, _, args)
	local v = args[1] or "ouvert"
	if not M.VarianteNum[v] or v == "rappel" then return end
	local s = tonumber(args[2]) or (v == "ouvert" and 0 or 3 * 3600)
	ouvertA = CurTime() + s
	B.Montrer(v, s)
end)

