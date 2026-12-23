-- oink.industries
-- lua source: addons/kvn_gn_tablette/lua/kvn_gn_tablette/cl_tablette.lua






































KvnGnTab = KvnGnTab or {}
KvnGnTab.Page = KvnGnTab.Page or {}
local P = KvnGnTab.Page


if IsValid(P.cadre) then P.cadre:Remove() end
P.cadre, P.html = nil, nil
P.pret, P.ouvert, P.montree, P.clavier = false, false, false, false
P.file, P.dernier, P.pannes = {}, {}, {}
timer.Remove("KvnGnTab_Page_Preparation")
timer.Remove("KvnGnTab_Page_Secours")
hook.Remove("CreateMove", "KvnGnTab_Page")

local PAGE_L, PAGE_H = 1440, 960
local POUSSEES = { "moi", "inter", "avis", "casier" }
local SECOURS = 6
local REPOS = 300

local SONS = {
	clic = "garrysmod/ui_click.wav", page = "garrysmod/ui_hover.wav", ouvrir = "garrysmod/ui_return.wav",
	retour = "garrysmod/ui_hover.wav", valider = "buttons/button14.wav", refus = "buttons/button10.wav",
}



local inscrireMenu

local function chaine(s) return '"' .. string.JavascriptSafe(tostring(s)) .. '"' end



local function json(d)
	if d == nil then return "null" end
	if isstring(d) then return d end
	if istable(d) then return util.TableToJSON(d) or "null" end
	return "null"
end

local function js(code)
	if IsValid(P.html) and P.pret then
		P.html:RunJavascript(code)
	else
		P.file[#P.file + 1] = code
		if #P.file > 200 then table.remove(P.file, 1) end
	end
end



local function sur(nom, f, ...)
	local t = P.pannes[nom]
	if t and t > RealTime() then return false end
	local ok, err = pcall(f, ...)
	if not ok then
		P.pannes[nom] = RealTime() + 2
		render.SetScissorRect(0, 0, 0, 0, false)
		surface.SetAlphaMultiplier(1)
		ErrorNoHalt("[KvnGnTab] page, " .. nom .. " : " .. tostring(err) .. "\n")
		return false
	end
	return true
end


function P.Rect()
	local T = KvnGnTab.Tablette
	if T and T.Rect then
		local ok, x, y, l, h = pcall(T.Rect)
		if ok and isnumber(x) and isnumber(l) and l >= 16 then
			return math.floor(x), math.floor(y), math.floor(l), math.floor(isnumber(h) and h >= 16 and h or l * PAGE_H / PAGE_L)
		end
	end
	local h = math.floor(ScrH() * 0.82)
	local l = math.floor(h * 1.5)
	return math.floor((ScrW() - l) / 2), math.floor((ScrH() - h) / 2), l, h
end

local function tabletteEnPlace()
	local T = KvnGnTab.Tablette
	if T and T.Ouverte then
		local ok, v = pcall(T.Ouverte)
		if ok then return v == true end
	end
	return true
end




function P.Evenement(nom, donnees)
	if not isstring(nom) then return end
	local code = "GN.evenement(" .. chaine(nom) .. "," .. chaine(json(donnees)) .. ")"
	if P.ouvert and P.pret then
		js(code)
	else
		P.dernier[nom] = code
	end
end

local function viderDerniers()
	for nom, code in pairs(P.dernier) do
		js(code)
		P.dernier[nom] = nil
	end
end

local function envoyerBatiments()
	local B = KvnGnTab.Bat
	if not (B and istable(B.Index)) then return end
	if P.batimentsEnvoyes == #B.Index then return end
	local l = {}
	for _, b in ipairs(B.Index) do
		if istable(b) and b.id then l[#l + 1] = { id = tostring(b.id), nom = tostring(b.nom or b.id), quartier = tostring(b.quartier or "") } end
	end
	P.batimentsEnvoyes = #B.Index
	js("GN.evenement(\"batiments\"," .. chaine(util.TableToJSON(l) or "[]") .. ")")
end



local function brancher()
	if not KvnGnTab.EcouterBrut then return end
	for _, nom in ipairs(POUSSEES) do
		KvnGnTab.EcouterBrut(nom, "page", function(brut) P.Evenement(nom, brut) end)
	end
end





local function champActif(oui)
	if not (IsValid(P.cadre) and IsValid(P.html)) then return end
	P.clavier = oui and P.ouvert
	if not P.ouvert then return end
	P.cadre:SetKeyboardInputEnabled(true)
	P.html:RequestFocus()
	if oui then js("GN.clavierPret()") end
end


function P.RadioLibre() return P.ouvert == true and P.clavier ~= true end



local function pageHTML()
	local W = KvnGnTab.Web
	if not (istable(W) and W[1]) then return nil end
	return table.concat(W, "", 1, tonumber(W.morceaux) or #W), tostring(W.version or "")
end

local function detruire()
	if IsValid(P.cadre) then P.cadre:Remove() end
	P.cadre, P.html = nil, nil
	P.pret, P.ouvert, P.montree, P.clavier = false, false, false, false
	P.file, P.batimentsEnvoyes = {}, nil
	timer.Remove("KvnGnTab_Page_Secours")
	hook.Remove("CreateMove", "KvnGnTab_Page")
end

local function peindreRepli(w, h)

	local x, y, l, hh = P.Rect()
	surface.SetDrawColor(3, 6, 12, 236)
	surface.DrawRect(0, 0, w, h)
	draw.RoundedBox(math.floor(l * 0.028), x - math.floor(l * 0.012), y - math.floor(l * 0.012), l + math.floor(l * 0.024), hh + math.floor(l * 0.024), color_black)
end

local function creer()
	if IsValid(P.cadre) then return true end
	local page, version = pageHTML()
	if not page then return false end
	P.pret, P.montree, P.version = false, false, version
	brancher()

	local c = vgui.Create("EditablePanel")
	c:SetPos(0, 0)
	c:SetSize(ScrW(), ScrH())
	c:SetVisible(false)
	c.Paint = function(_, w, h)
		local T = KvnGnTab.Tablette
		if T and T.DessinerOuverte then

			if P.ouvert or not T.Etat or T.Etat() ~= "ferme" then
				if not sur("tablette", T.DessinerOuverte) then peindreRepli(w, h) end
			end
		else
			peindreRepli(w, h)
		end
		local S = KvnGnTab.Scene
		if S and S.Dessiner and P.ouvert then sur("scène", S.Dessiner) end
	end
	c.PaintOver = function()
		local S = KvnGnTab.Scene
		if S and S.DessinerDessus and P.ouvert then sur("scène, dessus", S.DessinerDessus) end
	end
	c.Think = function(self)
		if not IsValid(P.html) then return end
		if P.ouvert then

			local x, y, l, h = P.Rect()
			if x ~= P.rx or y ~= P.ry or l ~= P.rl or h ~= P.rh then
				P.rx, P.ry, P.rl, P.rh = x, y, l, h
				P.html:SetPos(x, y)
				P.html:SetSize(l, h)
			end
			local enPlace = tabletteEnPlace()
			if enPlace ~= P.montree then
				P.montree = enPlace
				P.html:SetVisible(enPlace)
				if enPlace then
					P.html:SetAlpha(0)
					P.html:AlphaTo(255, 0.12, 0)
					P.html:RequestFocus()
				end
			end
			local ply = LocalPlayer()
			if IsValid(ply) and not ply:Alive() then P.DemanderFermeture() end
		else

			local T = KvnGnTab.Tablette
			local reste = false
			if T and T.Progression then
				local ok, v = pcall(T.Progression)
				reste = ok and isnumber(v) and v > 0.001
			end
			if not reste or RealTime() - (P.fermeA or 0) > 1.2 then self:SetVisible(false) end
		end
	end

	local html = vgui.Create("DHTML", c)
	html:SetVisible(false)
	html:SetAllowLua(false)
	html.ConsoleMessage = function(_, msg)
		if isstring(msg) and #msg > 0 then MsgN("[Kaven Tablette GN] page : " .. string.sub(msg, 1, 300)) end
	end
	html:AddFunction("gn", "demander", function(id, nom, args)
		id = tonumber(id)
		if not id or not isstring(nom) or #nom > 40 then return end
		if not isstring(args) then args = "{}" end
		local function repondre(ok, d)
			if not IsValid(P.html) then return end
			js("GN.reponse(" .. math.floor(id) .. "," .. (ok and "true" or "false") .. "," .. chaine(isstring(d) and d or json(d)) .. ")")
		end
		if not KvnGnTab.DemanderBrut then repondre(false, "Liaison avec la gendarmerie indisponible.") return end
		KvnGnTab.DemanderBrut(nom, args, repondre)
	end)
	html:AddFunction("gn", "scene", function(nom, args)
		local S = KvnGnTab.Scene
		if not (S and S.Commande) or not isstring(nom) or #nom > 40 then return end
		local t = isstring(args) and #args <= 4096 and util.JSONToTable(args) or {}
		sur("scène, commande", S.Commande, nom, istable(t) and t or {})
	end)
	html:AddFunction("gn", "son", function(nom)
		local s = SONS[tostring(nom)]
		if s then surface.PlaySound(s) end
	end)
	html:AddFunction("gn", "fermer", function() P.DemanderFermeture() end)
	html:AddFunction("gn", "clavier", function(oui) champActif(oui == true or oui == "true" or oui == 1) end)
	html:AddFunction("gn", "pret", function()
		if P.pret then return end
		P.pret = true
		timer.Remove("KvnGnTab_Page_Secours")
		local f = P.file
		P.file = {}
		for _, code in ipairs(f) do html:RunJavascript(code) end
		envoyerBatiments()
		if P.ouvert then viderDerniers() end
		html:RunJavascript("GN.visible(" .. (P.ouvert and "true" or "false") .. ")")
	end)

	html.OnDocumentReady = function(self) self:RunJavascript("if(window.GN&&GN.hote)GN.hote()") end
	html:SetHTML(page)

	P.cadre, P.html = c, html
	P.rx = nil
	return true
end



function P.Ouverte() return P.ouvert == true end
function P.Prete() return P.pret == true end


function inscrireMenu()
	local T = KvnGnTab.Tablette
	if T and T.Ouvrir then return nil end
	local Menus = KAVEN and KAVEN.Menus
	if Menus and Menus.Enregistrer then
		Menus.Enregistrer("tablette_gn", function() return P.ouvert == true end, function() P.DemanderFermeture() end)
	end
	return Menus
end


function P.Ouvrir(appli)
	local W = KvnGnTab.Web
	if IsValid(P.cadre) and W and P.version ~= tostring(W.version or "") then detruire() end
	if not creer() then
		notification.AddLegacy("La tablette n'a pas fini de charger. Réessaie dans un instant.", NOTIFY_ERROR, 4)
		return false
	end
	brancher()
	if not P.ouvert then
		local Menus = inscrireMenu()
		if Menus and Menus.FermerAutres then Menus.FermerAutres("tablette_gn") end
		P.ouvert, P.montree, P.clavier = true, false, false
		P.rx = nil
		P.html:SetVisible(false)
		P.cadre:SetVisible(true)
		P.cadre:MakePopup()
		P.cadre:SetKeyboardInputEnabled(true)

		hook.Add("CreateMove", "KvnGnTab_Page", function(cmd)
			cmd:ClearMovement()
			cmd:ClearButtons()
		end)
		P.cadre:SetMouseInputEnabled(true)
		envoyerBatiments()
		if P.pret then viderDerniers() end
		local T = KvnGnTab.Tablette
		js("GN.coins(" .. ((T and T.RayonCoins) and 0 or 22) .. ")")
		js("GN.visible(true)")
		if not P.pret then

			timer.Create("KvnGnTab_Page_Secours", SECOURS, 1, function()
				if P.pret or not P.ouvert then return end
				notification.AddLegacy("La tablette ne répond pas. Range-la puis reprends-la.", NOTIFY_ERROR, 5)
				P.DemanderFermeture()
				detruire()
			end)
		end
	end
	if isstring(appli) and appli ~= "" then js("GN.ouvrir(" .. chaine(appli) .. ")") end
	return true
end


function P.Fermer()
	if not P.ouvert then return end
	P.ouvert, P.montree, P.clavier = false, false, false
	P.fermeA = RealTime()
	timer.Remove("KvnGnTab_Page_Secours")
	hook.Remove("CreateMove", "KvnGnTab_Page")
	if IsValid(P.cadre) then
		P.cadre:SetKeyboardInputEnabled(false)
		P.cadre:SetMouseInputEnabled(false)
		if IsValid(P.html) then P.html:SetVisible(false) end
	end
	js("GN.visible(false)")
	local S = KvnGnTab.Scene
	if S and S.Fermer then sur("scène, fermeture", S.Fermer) end
end


function P.DemanderFermeture()
	local T = KvnGnTab.Tablette
	if T and T.Fermer then
		sur("tablette, fermeture", T.Fermer)

		timer.Simple(0, function() if P.ouvert and not (T.Ouverte and T.Ouverte()) then P.Fermer() end end)
	else
		P.Fermer()
	end
end

hook.Add("KvnGnTab_Ouverture", "KvnGnTab_Page", function(appli) P.Ouvrir(appli) end)
hook.Add("KvnGnTab_Fermeture", "KvnGnTab_Page", function() P.Fermer() end)



local dernierEchap = 0
local function echap()
	if RealTime() - dernierEchap < 0.1 then return end
	dernierEchap = RealTime()
	if P.pret and IsValid(P.html) then
		P.html:RunJavascript("GN.echap()")
	else
		P.DemanderFermeture()
	end
end

hook.Add("KvnGnTab_Echap", "KvnGnTab_Page", function()
	if not P.ouvert then return end
	echap()
	return true
end)

hook.Add("OnPauseMenuShow", "KvnGnTab_Page", function()
	if not P.ouvert then return end
	echap()
	return false
end)

hook.Add("OnScreenSizeChanged", "KvnGnTab_Page", function()
	local ouvert = P.ouvert
	if ouvert then P.DemanderFermeture() end
	detruire()
end)

inscrireMenu()


local horsService = 0
timer.Create("KvnGnTab_Page_Preparation", 2, 0, function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local M = KvnGnTab.Moi
	local service = (istable(M) and M.service == true) or ply:HasWeapon("kvn_gn_tablette")
	if service then
		horsService = 0
		if not IsValid(P.cadre) then creer() end
	elseif IsValid(P.cadre) and not P.ouvert then
		horsService = horsService + 2
		if horsService >= REPOS then detruire() end
	end
end)


concommand.Add("kvn_gnt_page", function(ply, _, args)
	if not (IsValid(ply) and ply:IsSuperAdmin()) then return end
	local T = KvnGnTab.Tablette
	if T and T.Basculer and ply:HasWeapon("kvn_gn_tablette") then T.Basculer() return end
	if P.ouvert then P.DemanderFermeture() else P.Ouvrir(args[1]) end
end)

