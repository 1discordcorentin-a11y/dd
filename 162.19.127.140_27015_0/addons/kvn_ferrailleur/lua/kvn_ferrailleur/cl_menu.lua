-- oink.industries
-- lua source: addons/kvn_ferrailleur/lua/kvn_ferrailleur/cl_menu.lua








KvnFerrailleur = KvnFerrailleur or {}
local F = KvnFerrailleur
local OP = F.OP
F.Menu = F.Menu or {}
local MN = F.Menu


local n = 1
while file.Exists("kvn_ferrailleur/cl_web_" .. n .. ".lua", "LUA") do
	include("kvn_ferrailleur/cl_web_" .. n .. ".lua")
	n = n + 1
end

local page
local ouvert, pret = false, false
local file_js = {}
local attendPrise = false
local visite = 0

local function js(code)
	if IsValid(page) and pret then page:QueueJavascript(code) else file_js[#file_js + 1] = code end
end

local function versPage(genre, t)
	js("KavenFerrailleur.recevoir(" .. string.format("%q", genre) .. "," .. util.TableToJSON(t or {}) .. ")")
end



function MN.Ouvert() return ouvert and IsValid(page) end

function MN.Fermer()
	if not ouvert then return end
	ouvert = false
	attendPrise = false
	if IsValid(page) then
		page:SetMouseInputEnabled(false)
		page:SetKeyboardInputEnabled(false)
		page:KillFocus()
		page:RunJavascript("if(window.KavenFerrailleur)KavenFerrailleur.recevoir('sortir',{});")
	end
	F.Envoyer(OP.FERMER, {})
	timer.Simple(0.16, function()
		if ouvert then return end
		if IsValid(page) then page:SetVisible(false) end
	end)
end

local function creer()
	local h = vgui.Create("DHTML")
	h:SetPos(0, 0)
	h:SetSize(ScrW(), ScrH())
	h:SetAllowLua(false)
	h:AddFunction("kaven", "pret", function()
		pret = true
		for _, code in ipairs(file_js) do h:QueueJavascript(code) end
		file_js = {}
	end)
	h:AddFunction("kaven", "prendre", function(json)
		local d = util.JSONToTable(json or "") or {}
		local id = tonumber(d.id)
		if not id then return end
		attendPrise = true
		F.Envoyer(OP.PRENDRE, { id = math.floor(id) })
	end)
	h:AddFunction("kaven", "abandonner", function() F.Envoyer(OP.ABANDONNER, {}) end)
	h:AddFunction("kaven", "acheter", function() F.Envoyer(OP.ACHETER, {}) end)
	h:AddFunction("kaven", "fermer", function() MN.Fermer() end)
	h:SetHTML(table.concat(F.Web or {}))
	h:MakePopup()
	page = h
	return h
end


local function photos(t)
	visite = visite + 1
	local v = visite
	local liste = {}
	for _, c in ipairs(t.commandes or {}) do liste[#liste + 1] = c end
	if t.enCours then liste[#liste + 1] = t.enCours end
	for _, c in ipairs(liste) do
		local a, id = c.apparence, c.id
		c.apparence = nil
		if F.Photos and a then
			F.Photos.Voiture(a, function(url)
				if v == visite and url then versPage("photo", { id = id, url = url }) end
			end)
		end
	end
	local pnj = MN.Pnj
	if F.Photos and IsValid(pnj) then
		F.Photos.Portrait(pnj:GetModel(), function(url)
			if v == visite and url then versPage("portrait", { url = url }) end
		end)
	end
end


function MN.Ouvrir(t)
	if not F.Web or #F.Web == 0 then return end
	if t.enCours then t.enCours.reste = math.max(0, (tonumber(t.enCours.fin) or 0) - CurTime()) end
	t.recharge = tonumber(t.recharge) or 0
	if KAVEN and KAVEN.Menus and KAVEN.Menus.FermerAutres then pcall(KAVEN.Menus.FermerAutres, "ferrailleur") end
	if IsValid(page) and (page:GetWide() ~= ScrW() or page:GetTall() ~= ScrH()) then
		page:Remove()
		page, pret = nil, false
	end
	if not ouvert then
		if IsValid(page) then
			page:SetVisible(true)
			page:MakePopup()
			page:SetMouseInputEnabled(true)
			page:SetKeyboardInputEnabled(true)
			page:QueueJavascript("KavenFerrailleur.recevoir('reveiller',{});")
		else
			creer()
		end
		ouvert = true
		MN.Pnj = MN.PnjProche()
	end
	photos(t)
	versPage("menu", t)
end


function MN.PnjProche()
	local moi = LocalPlayer()
	local meilleur, dm
	for _, e in ipairs(ents.FindByClass("kvn_ferrailleur_pnj")) do
		local d = e:GetPos():DistToSqr(moi:GetPos())
		if not dm or d < dm then meilleur, dm = e, d end
	end
	return meilleur
end


function MN.Etat(t)
	if ouvert and attendPrise and t.contrat then
		attendPrise = false
		versPage("pris", { id = t.contrat.id, nom = t.contrat.nom, reste = math.max(0, t.contrat.fin - CurTime()) })
	end
end

F.Recevoir[OP.MENU] = function(t) MN.Ouvrir(t) end

F.Recevoir[OP.VENTE] = function(t) if ouvert then versPage("crochet", t) end end


hook.Add("OnPauseMenuShow", "KvnFerrailleur_Menu", function()
	if ouvert then
		MN.Fermer()
		return false
	end
end)


timer.Create("KvnFerrailleur_Menu", 0.25, 0, function()
	if not ouvert then return end
	local moi = LocalPlayer()
	if not IsValid(moi) or not moi:Alive() then return MN.Fermer() end
	local p = MN.Pnj
	if IsValid(p) and p:GetPos():DistToSqr(moi:GetPos()) > 260 * 260 then MN.Fermer() end
end)

if KAVEN and KAVEN.Menus and KAVEN.Menus.Enregistrer then
	KAVEN.Menus.Enregistrer("ferrailleur", function() return MN.Ouvert() end, function() MN.Fermer() end)
end
hook.Add("InitPostEntity", "KvnFerrailleur_MenuListe", function()
	if KAVEN and KAVEN.Menus and KAVEN.Menus.Enregistrer then
		KAVEN.Menus.Enregistrer("ferrailleur", function() return MN.Ouvert() end, function() MN.Fermer() end)
	end
end)

