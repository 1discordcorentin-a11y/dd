-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/58f-boutique-jeu.lua








































local N = KAVEN.Net

KAVEN.BoutiqueJeu = KAVEN.BoutiqueJeu or {}
local BJ = KAVEN.BoutiqueJeu

local actifCvar = CreateClientConVar("kaven_boutique_jeu", "1", true, false, "La boutique dans le jeu (0 = dans le navigateur, comme avant)")
local pauseCvar = CreateClientConVar("kaven_boutique_jeu_pause", "1", true, false, "Boutique ouverte : le monde n'est plus dessine (1 = oui)")

BJ.DelaiPret = 12
BJ.Prechauffe = 45

local page, fond, chargeur
local ouvert, pret = false, false
local base

local lieu = "boutique"
local CHEMINS = { boutique = "/boutique?jeu=1", createurs = "/createurs?jeu=1" }
local NOMS = { boutique = "Boutique", createurs = "Créateurs KAVEN" }


local function lieuDe(source)
	return string.match(source or "", "^createurs") and "createurs" or "boutique"
end


local function lieuDeLAdresse(url)
	if not (base and isstring(url) and string.StartWith(url, base .. "/")) then return nil end
	local chemin = string.match(string.sub(url, #base + 1), "^(/[^?#]*)") or ""
	if chemin == "/createurs" or string.StartWith(chemin, "/createurs/") then return "createurs" end
	if chemin == "/boutique" or string.StartWith(chemin, "/boutique/") then return "boutique" end
	return nil
end
local saisie = false
local enAttente
local derniere
local fermeture, veille = 0, 0


local dernierAchat, dernierLien, derniereVue = 0, 0, 0

local function js(code)
	if IsValid(page) then page:QueueJavascript(code) end
end



local JS_DORT = "(function(){var d=document,e=d.documentElement;if(!d.getElementById('kv-dort')){var s=d.createElement('style');"
	.. "s.id='kv-dort';s.textContent='html.kv-dort *,html.kv-dort *::before,html.kv-dort *::after{animation-play-state:paused!important;"
	.. "transition:none!important}';(d.head||e).appendChild(s)}e.classList.add('kv-dort');try{var l=(d.getAnimations?d.getAnimations():[])"
	.. ".filter(function(a){return a.playState==='running'&&!(window.CSSAnimation&&a instanceof CSSAnimation)&&!(window.CSSTransition&&"
	.. "a instanceof CSSTransition)});l.forEach(function(a){a.pause()});window.kvDortes=(window.kvDortes||[]).concat(l)}catch(x){}})()"
local JS_REVEIL = "(function(){document.documentElement.classList.remove('kv-dort');var l=window.kvDortes||[];window.kvDortes=null;"
	.. "l.forEach(function(a){try{a.play()}catch(x){}})})()"


local function dormir()
	if IsValid(page) and not ouvert then page:RunJavascript(JS_DORT) end
end

local function reveiller()
	if IsValid(page) then page:RunJavascript(JS_REVEIL) end
end
BJ.Dormir, BJ.Reveiller = dormir, reveiller

function BJ.Actif() return actifCvar:GetBool() end

function BJ.Ouvert() return ouvert and IsValid(page) end

function BJ.Prete() return pret and IsValid(page) end

function BJ.Lieu() return lieu end

function BJ.Saisie() return saisie and ouvert and IsValid(page) end




local function demandeDe(modules, source)
	local p = { s = string.gsub(source or "f7", "[^%w_:%-]", "") }
	if istable(modules) and #modules > 0 then p.c = table.concat(modules, ",") end

	if string.match(p.s, "^credits") then p.o = "kristaux" end

	local caisse, n = string.match(p.s, "^caisses:([%w_]+):?(%d*)")
	if caisse then p.o, p.f = "caisses", caisse end
	if n and n ~= "" then p.n = n end
	if string.match(p.s, "perm") then p.perm = true end


	local fiche = string.match(p.s, "^affiche:([%w_]+)$")
	if fiche then p.f = fiche end
	return p
end

local function aller(modules, source)

	if lieu ~= "boutique" then return end
	local p = demandeDe(modules, source)

	js("window.kavenJeu&&kavenJeu.aller&&kavenJeu.aller(" .. util.TableToJSON(p) .. ")")
end




local function creerFond()
	local C = KAVEN.Caisses
	if C and isfunction(C.FondFlou) then return C.FondFlou() end
	local f = vgui.Create("DPanel")
	f:SetPos(0, 0)
	f:SetSize(ScrW(), ScrH())
	f:SetMouseInputEnabled(false)
	f:SetKeyboardInputEnabled(false)
	f.debut = SysTime()
	function f:Paint(w, h)
		local p = self.fin and (1 - math.Clamp((SysTime() - self.fin) / 0.16, 0, 1)) or math.Clamp((SysTime() - self.debut) / 0.2, 0, 1)
		surface.SetDrawColor(5, 14, 18, 230 * p)
		surface.DrawRect(0, 0, w, h)
	end
	return f
end





local function fondPour(l)
	if l == "createurs" then
		if IsValid(fond) then fond:Remove() end
		fond = nil
	elseif not IsValid(fond) then
		fond = creerFond()
	end
end



local function creerChargeur()
	local c = vgui.Create("DPanel")
	c:SetPos(0, 0)
	c:SetSize(ScrW(), ScrH())
	c:SetMouseInputEnabled(false)
	c:SetKeyboardInputEnabled(false)
	function c:Paint(w, h)
		local n = math.floor(SysTime() * 3) % 4
		draw.SimpleText(NOMS[lieu] or "Boutique", "F4.Ti23", w / 2, h / 2 - 16, Color(244, 247, 243), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Chargement" .. string.rep(".", n), "F4.F14", w / 2, h / 2 + 14, Color(244, 247, 243, 160), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	return c
end

local function retirerChargeur()
	if IsValid(chargeur) then chargeur:Remove() end
	chargeur = nil
end




local function poserPont(h)
	h:AddFunction("kaven", "fermer", function() BJ.Fermer() end)
	h:AddFunction("kaven", "pret", function() BJ.SurPret() end)
	h:AddFunction("kaven", "lien", function(url)
		url = tostring(url or "")
		if #url < 1000 and string.match(url, "^https://") then gui.OpenURL(url) end
	end)
	h:AddFunction("kaven", "payer", function(url)
		url = tostring(url or "")

		if #url < 2500 and string.match(url, "^https://checkout%.stripe%.com/") then
			gui.OpenURL(url)
		end
	end)

	h:AddFunction("kaven", "connexion", function() BJ.Charger(nil, lieu == "createurs" and "createurs" or "connexion") end)
	h:AddFunction("kaven", "achat", function()
		if RealTime() - dernierAchat < 2 then return end
		dernierAchat = RealTime()
		N.Envoyer("kvn.boutique.jeu.achat", {})
	end)



	h:AddFunction("kaven", "copier", function(texte)
		texte = tostring(texte or "")
		if texte ~= "" and #texte <= 500 then SetClipboardText(texte) end
	end)


	h:AddFunction("kaven", "saisie", function(oui) saisie = oui == true or oui == "true" or oui == 1 end)
end


local function creerPage(prechauffe)
	local h = vgui.Create("DHTML")
	h:SetPos(0, 0)
	h:SetSize(ScrW(), ScrH())
	h:SetAllowLua(false)
	function h:OnDocumentReady(url)

		lieu = lieuDeLAdresse(url) or lieu
		if ouvert then fondPour(lieu) end
		saisie = false
		poserPont(self)

		self:QueueJavascript("window.kavenJeu&&kavenJeu.pont&&kavenJeu.pont()")



		local z = math.Clamp(ScrH() / 1080, 0.75, 2)
		if math.abs(z - 1) > 0.12 then
			self:QueueJavascript(string.format("var d=document.documentElement;d.style.zoom='%.3f';d.style.setProperty('--hauteur-jeu','%dpx')", z, math.floor(ScrH() / z)))
		end
	end

	function h:OnChildViewCreated(_, cible)
		if isstring(cible) and string.match(cible, "^https://") then gui.OpenURL(cible) end
	end

	function h:OnBeginLoadingDocument(url)

		if not (base and isstring(url) and string.match(url, "^https?://")) or url == base or string.StartWith(url, base .. "/") then
			lieu = lieuDeLAdresse(url) or lieu
			return
		end
		self:StopLoading()
		if string.match(url, "^https://") then gui.OpenURL(url) end

		timer.Simple(0, function() if IsValid(self) then self:OpenURL(base .. (CHEMINS[lieu] or CHEMINS.boutique)) end end)
	end
	h.prechauffe = prechauffe or nil
	if prechauffe then
		h:SetAlpha(0)
		h:SetMouseInputEnabled(false)
		h:SetKeyboardInputEnabled(false)
	else
		h:SetVisible(false)
	end
	page = h
	pret = false
	return h
end


function BJ.Charger(modules, source)
	if RealTime() - dernierLien < 1.5 then return end
	dernierLien = RealTime()

	if source ~= "connexion" then lieu = lieuDe(source) end
	if IsValid(page) then page.attendu = lieu end
	N.Envoyer("kvn.boutique.jeu", { modules = table.concat(istable(modules) and modules or {}, ","), source = source or "f7" })
end

N.Recevoir("kvn.boutique.jeu.lien", function(d)
	if not (IsValid(page) and isstring(d.url) and string.match(d.url, "^https?://")) then return end
	base = string.match(d.url, "^(https?://[^/]+)")
	pret = false
	page:OpenURL(d.url)
	BJ.Surveiller()
end)


function BJ.Surveiller()
	veille = veille + 1
	local jeton = veille
	timer.Simple(BJ.DelaiPret, function()
		if jeton ~= veille or pret or not IsValid(page) then return end
		local d = derniere or {}
		local etaitOuvert = ouvert
		BJ.Detruire()
		if etaitOuvert then
			local B = KAVEN.Boutique
			if B and B.OuvrirNavigateur then B.OuvrirNavigateur(d.modules or {}, d.source or "f7") end
		end
	end)
end



local function changerDeLieu(voulu, modules, source)
	lieu = voulu
	pret = false
	if not IsValid(chargeur) then chargeur = creerChargeur() end
	page:Stop()
	page:SetAlpha(0)
	page.changeLieu = true
	page.attendu = voulu
	page:OpenURL(base .. CHEMINS[voulu])
	enAttente = { modules = modules, source = source }
	BJ.Surveiller()
end


function BJ.SurPret()
	if not IsValid(page) then return end



	local voulu = page.attendu
	page.attendu = nil
	if ouvert and voulu and voulu ~= lieu and base and not page.corrige then
		page.corrige = true
		changerDeLieu(voulu, derniere.modules or {}, derniere.source)
		return
	end
	local premiere = not pret
	pret = true
	retirerChargeur()
	if page.prechauffe then
		page.prechauffe = nil
		if not ouvert then
			page:SetVisible(false)
			page:SetAlpha(255)
		end
	end

	if ouvert and page.changeLieu then
		page.changeLieu = nil
		page:AlphaTo(255, 0.12, 0)
	end
	if premiere and ouvert and enAttente then aller(enAttente.modules, enAttente.source) end
	enAttente = nil

	dormir()
end


local function montrer(voulu)
	fermeture = fermeture + 1
	if IsValid(fond) then fond:Remove() end
	fond = nil
	fondPour(voulu or lieu)
	if not pret and not IsValid(chargeur) then chargeur = creerChargeur() end
	page.prechauffe = nil
	reveiller()
	page:SetVisible(true)
	page:SetAlpha(0)
	page:AlphaTo(255, 0.12, 0)
	page:MakePopup()
	page:SetMouseInputEnabled(true)
	page:SetKeyboardInputEnabled(true)
	ouvert = true
end



function BJ.Ouvrir(modules, source)
	modules = istable(modules) and modules or {}

	source = string.gsub(source or "f7", ":18$", "")
	derniere = { modules = modules, source = source }

	if IsValid(page) and (page:GetWide() ~= ScrW() or page:GetTall() ~= ScrH()) then BJ.Detruire() end
	if not IsValid(page) then
		creerPage(false)


		enAttente = string.match(source, "^affiche:") and { modules = modules, source = source } or nil
		montrer(lieuDe(source))
		BJ.Charger(modules, source)
		BJ.Surveiller()
		return
	end


	local voulu = lieuDe(source)
	local change = voulu ~= lieu and base ~= nil
	if change then
		lieu = voulu
		pret = false
	end
	montrer(voulu)

	if RealTime() - derniereVue >= 2 then
		derniereVue = RealTime()
		N.Envoyer("kvn.boutique.jeu.vue", { modules = table.concat(modules, ","), source = source })
	end
	page.corrige = nil
	if change then
		changerDeLieu(voulu, modules, source)
		return
	end

	if not pret then
		lieu = voulu
		page.attendu = voulu
		BJ.Surveiller()
	end
	if pret then

		if #modules > 0 or not string.match(source, "^touche:") then aller(modules, source) end
		js("window.kavenJeu&&kavenJeu.reveil&&kavenJeu.reveil()")
	else
		enAttente = { modules = modules, source = source }
	end
end


function BJ.Fermer()
	if not ouvert then return end
	ouvert = false
	saisie = false
	fermeture = fermeture + 1
	local jeton = fermeture
	local f = fond
	if IsValid(f) then f.fin = SysTime() end
	retirerChargeur()
	if IsValid(page) then
		page:SetMouseInputEnabled(false)
		page:SetKeyboardInputEnabled(false)
		page:KillFocus()
		page:AlphaTo(0, 0.14, 0)
	end
	timer.Simple(0.16, function()
		if IsValid(f) then f:Remove() end
		if fond == f then fond = nil end
		if jeton ~= fermeture or ouvert then return end
		if IsValid(page) then
			page:SetVisible(false)
			page:SetAlpha(255)
			dormir()
		end
	end)
end


function BJ.Detruire()
	ouvert = false
	veille = veille + 1
	retirerChargeur()
	if IsValid(fond) then fond:Remove() end
	if IsValid(page) then page:Remove() end
	fond, page, pret, enAttente = nil, nil, false, nil
end


function BJ.Panneau() return IsValid(page) and page or nil end





hook.Add("OnPauseMenuShow", "kaven_boutique_jeu", function()
	if not BJ.Ouvert() then return end
	if pret then

		page:QueueJavascript("if(!(window.kavenJeu&&kavenJeu.echap&&kavenJeu.echap())){kaven.fermer();}")
	else
		BJ.Fermer()
	end
	return false
end)



hook.Add("RenderScene", "kaven_boutique_jeu", function()
	if ouvert and pret and IsValid(page) and IsValid(fond) and fond.fige and pauseCvar:GetBool() then return true end
end)


hook.Add("InitPostEntity", "kaven_boutique_jeu", function()
	timer.Simple(BJ.Prechauffe, function()
		if not BJ.Actif() or IsValid(page) then return end
		if not (jit and jit.arch == "x64") then return end
		creerPage(true)
		BJ.Charger({}, "prechauffe")
	end)
end)


concommand.Add("kaven_boutique_jeu_ouvrir", function(_, _, args)
	local modules = {}
	for id in string.gmatch(args[1] or "", "[^,]+") do modules[#modules + 1] = id end
	BJ.Ouvrir(modules, args[2] or "essai")
end)

