-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_tablette.lua




































KvnTueur = KvnTueur or {}
KvnTueur.Tab = KvnTueur.Tab or {}
KvnTueur.Tab.Page = KvnTueur.Tab.Page or {}
local TB = KvnTueur.Tab
local P = TB.Page


if IsValid(P.cadre) then P.cadre:Remove() end
P.cadre, P.html = nil, nil
P.pret, P.ouvert, P.montree, P.clavier, P.carteVisible = false, false, false, false, false
P.file, P.envoye, P.portraits, P.attentes = {}, {}, {}, {}
timer.Remove("KvnTueurTab_Page_Preparation")
timer.Remove("KvnTueurTab_Page_Secours")
timer.Remove("KvnTueurTab_Page_Suivi")
hook.Remove("CreateMove", "KvnTueurTab_Page")
hook.Remove("PlayerBindPress", "KvnTueurTab_Page")

local ARME = "kvn_tueur_tablette"
local SECOURS = 6
local REPOS = 300
local LIMITE_JSON = 16000


local PORTRAIT = 448
local ECRAN_REPLI = { x = 300, y = 100, l = 1320, h = 880 }


local RELACHE = "document.dispatchEvent(new MouseEvent('mouseup',{clientX:-99999,clientY:-99999}))"

local SONS = {
	clic = "garrysmod/ui_click.wav", ok = "buttons/button14.wav", erreur = "buttons/button10.wav",
	notif = "buttons/blip1.wav",
}


local LIBRES = { ["+voicerecord"] = true, ["-voicerecord"] = true, ["toggleconsole"] = true, ["jpeg"] = true, ["screenshot"] = true }



local function chaine(s) return '"' .. string.JavascriptSafe(tostring(s)) .. '"' end

local function js(code)
	if IsValid(P.html) and P.pret then
		P.html:RunJavascript(code)
	else
		P.file[#P.file + 1] = code
		if #P.file > 200 then table.remove(P.file, 1) end
	end
end



P.pannes = P.pannes or {}
local function sur(nom, f, ...)
	local t = P.pannes[nom]
	if t and t > RealTime() then return false end
	local ok, err = pcall(f, ...)
	if not ok then
		P.pannes[nom] = RealTime() + 2
		render.SetScissorRect(0, 0, 0, 0, false)
		surface.SetAlphaMultiplier(1)
		ErrorNoHalt("[Kaven Tueur] tablette, " .. nom .. " : " .. tostring(err) .. "\n")
		return false
	end
	return true
end



function P.Envoyer(genre, donnees)
	if not isstring(genre) then return end
	local json = istable(donnees) and util.TableToJSON(donnees) or "null"
	js("try{KTT.recevoir(" .. chaine(genre) .. ",JSON.parse(" .. chaine(json or "null") .. "))}catch(e){console.log('KTT " .. genre .. " : '+e)}")
end
local envoyer = P.Envoyer

local function tabletteEnPlace()
	if TB.Ouverte then
		local ok, v = pcall(TB.Ouverte)
		if ok then return v == true end
	end
	return true
end

local function page1080()
	if TB.Page1080 then
		local ok, x, y, z = pcall(TB.Page1080)
		if ok and isnumber(z) and z > 0 then return x, y, z end
	end
	local z = math.min(ScrW() / 1920, ScrH() / 1080)
	return math.floor((ScrW() - 1920 * z) / 2 + 0.5), math.floor((ScrH() - 1080 * z) / 2 + 0.5), z
end




local function rectEcran()
	if TB.Rect then
		local ok, x, y, l, h = pcall(TB.Rect)
		if ok and isnumber(l) and isnumber(h) and l >= 16 then return x, y, l, h end
	end
	local px, py, z = page1080()
	local e = TB.ECRAN or ECRAN_REPLI
	return px + math.floor(e.x * z + 0.5), py + math.floor(e.y * z + 0.5), math.floor(e.l * z + 0.5), math.floor(e.h * z + 0.5)
end



local function envoyerMoi(force)
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local argent = isfunction(ply.getDarkRPVar) and tonumber(ply:getDarkRPVar("money")) or 0
	local nom = ply:Nick()
	if not force and P.moiArgent == argent and P.moiNom == nom then return end
	P.moiArgent, P.moiNom = argent, nom
	envoyer("moi", { nom = nom, argent = argent })
end



local DEMANDE_INITIALE = { tueur = "tueur.etat", gadgets = "tueur.gadgets" }
local function envoyerDernier(nom)
	local d = KvnTueur.Derniere and KvnTueur.Derniere[nom]
	if istable(d) then
		if P.envoye[nom] ~= d then
			P.envoye[nom] = d
			envoyer(nom, d)
		end
		return
	end
	if P.attentes[nom] or not KvnTueur.Demander then return end
	P.attentes[nom] = true
	KvnTueur.Demander(DEMANDE_INITIALE[nom], {}, function(ok, r)
		P.attentes[nom] = nil
		if not ok or not istable(r) then return end

		if istable(KvnTueur.Derniere[nom]) then envoyerDernier(nom) return end
		P.envoye[nom] = r
		envoyer(nom, r)
	end)
end



local function envoyerPhotos()
	P.photosSales = false
	local l = {}
	local Ph = KvnTueur.Photos
	if Ph and isfunction(Ph.Liste) then
		local ok, liste = pcall(Ph.Liste)
		if ok and istable(liste) then
			for _, p in ipairs(liste) do
				if istable(p) and isstring(p.fichier) then
					local c = {}
					for k, v in pairs(p) do c[k] = v end
					c.url = "asset://garrysmod/data/" .. p.fichier
					l[#l + 1] = c
				end
			end
		end
	end
	envoyer("photos", l)
end



local function envoyerCarte()
	local T = KvnTel
	if not (T and isfunction(T.CarteDataURL) and istable(T.CarteLimites)) then
		if not P.carteSignalee then
			P.carteSignalee = true
			MsgN("[Kaven Tueur] tablette : plan du téléphone absent (kvn_telephone), pas de carte")
		end
		return
	end
	local ok, url = pcall(T.CarteDataURL)
	local b = T.CarteLimites
	if not ok or not isstring(url) or #url < 100 then return end
	P.carteEnvoyee = true
	envoyer("carte", { url = url, minX = b.minx, maxX = b.maxx, minY = b.miny, maxY = b.maxy })
end

local function envoyerPosition()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local p = ply:GetPos()
	envoyer("position", { x = math.floor(p.x), y = math.floor(p.y), cap = math.floor(ply:EyeAngles().y * 10) / 10 })
end

local function envoyerEcran()
	local e = TB.ECRAN or ECRAN_REPLI




	local md = TB.Modele
	local coins = md and md.AR and md.AL and math.floor(md.AR / md.AL * e.l + 0.5) or nil
	envoyer("ecran", { x = 0, y = 0, l = e.l, h = e.h, coins = coins })
end

local function appliquerZoom()
	if not IsValid(P.html) then return end
	local _, _, z = page1080()
	P.html:RunJavascript("document.documentElement.style.zoom='" .. string.format("%.5f", z) .. "';")
end


local function rafraichir()
	envoyerMoi(true)


	if P.carteVisible then envoyerPosition() end
	envoyerDernier("tueur")
	envoyerDernier("gadgets")
	if P.photosSales or not P.photosEnvoyees then
		P.photosEnvoyees = true
		envoyerPhotos()
	end
	if not P.carteEnvoyee then envoyerCarte() end



	if P.executeAttente then
		if RealTime() - P.executeAttente.t < 60 then envoyer("execute", P.executeAttente.d) end
		P.executeAttente = nil
	end
end

hook.Add("KvnTueur_Poussee", "KvnTueurTab_Page", function(nom, d)
	if nom == "tueur" or nom == "gadgets" then
		if P.ouvert and P.pret then
			P.envoye[nom] = d
			envoyer(nom, d)
		end
	elseif nom == "execute" then
		if P.ouvert and P.pret then
			envoyer("execute", d)
		elseif P.ouvert or (TB.Etat and TB.Etat() ~= "ferme") then



			P.executeAttente = { d = d, t = RealTime() }
		end
	end
end)

hook.Add("KvnTueur_Photo", "KvnTueurTab_Page", function()
	if P.ouvert and P.pret then envoyerPhotos() else P.photosSales = true end
end)





local function portrait(cle, modele, skin, bg)
	if not isstring(cle) or #cle == 0 or #cle > 200 then return end
	if not isstring(modele) or #modele > 200 or not string.find(string.lower(modele), "%.mdl$") then return end
	bg = isstring(bg) and bg or ""
	if #bg > 64 or not string.find(bg, "^[%w]*$") then bg = "" end
	skin = math.Clamp(math.floor(tonumber(skin) or 0), 0, 63)
	local deja = P.portraits[cle]
	if isstring(deja) then envoyer("portrait", { cle = cle, url = deja }) return end
	if deja == "attente" or deja == "rate" then return end
	local faire = KvnTueur.RecettePortrait and KvnTueur.RecettePortrait()
	if not isfunction(faire) then return end

	P.nbPortraits = (P.nbPortraits or 0) + 1
	if P.nbPortraits > 80 then P.portraits, P.nbPortraits = {}, 1 end
	P.portraits[cle] = "attente"
	local ok, err = pcall(faire, modele, skin, bg, function(url)
		if isstring(url) and url ~= "" then
			P.portraits[cle] = url
			if IsValid(P.html) then envoyer("portrait", { cle = cle, url = url }) end
		else
			P.portraits[cle] = "rate"
		end
	end, PORTRAIT, PORTRAIT)
	if not ok then
		P.portraits[cle] = "rate"
		ErrorNoHalt("[Kaven Tueur] tablette, portrait : " .. tostring(err) .. "\n")
	end
end




local function donnerClavier()
	if not (P.ouvert and IsValid(P.cadre) and IsValid(P.html)) then return end
	if P.clavier then return end
	P.clavier = true
	P.cadre:SetKeyboardInputEnabled(true)
	P.html:RequestFocus()
	envoyer("clavier", { actif = true })
end


local function reprendreClavier(dire)
	local avait = P.clavier
	P.clavier = false
	if IsValid(P.cadre) then P.cadre:SetKeyboardInputEnabled(false) end
	if dire and avait then envoyer("clavier", { actif = false }) end
end



local function pageHTML()
	local f = KvnTueur.PageHTML
	if not isfunction(f) then return nil end
	local ok, html = pcall(f)
	if not ok or not isstring(html) or #html < 64 then return nil end
	return html, tostring(KvnTueur.PageVersion or "") .. ":" .. #html
end

local function detruire()
	if IsValid(P.cadre) then P.cadre:Remove() end
	P.cadre, P.html = nil, nil
	P.pret, P.ouvert, P.montree, P.clavier, P.carteVisible = false, false, false, false, false
	P.file, P.envoye, P.attentes = {}, {}, {}
	P.carteEnvoyee, P.photosEnvoyees, P.moiArgent = false, false, nil
	timer.Remove("KvnTueurTab_Page_Secours")
	timer.Remove("KvnTueurTab_Page_Suivi")
	hook.Remove("CreateMove", "KvnTueurTab_Page")
	hook.Remove("PlayerBindPress", "KvnTueurTab_Page")
end

local function peindreRepli(w, h)

	local x, y, l, hh = 0, 0, w, h
	if TB.Rect then x, y, l, hh = TB.Rect() end
	surface.SetDrawColor(4, 4, 6, 236)
	surface.DrawRect(0, 0, w, h)
	local b = math.floor(l * 0.034)
	draw.RoundedBox(math.floor(l * 0.05), x - b, y - b, l + b * 2, hh + b * 2, color_black)
end


local function poserFonctions(html)
	html:AddFunction("gmod", "demander", function(req, nom, json)
		req = tonumber(req)
		if not req or not isstring(nom) or #nom > 40 then return end
		req = math.floor(req)
		local function repondre(ok, d)
			if not IsValid(P.html) then return end
			envoyer("reponse", { req = req, ok = ok == true, donnees = d })
		end
		local R = KvnTueur.Reseau
		if string.sub(nom, 1, 6) ~= "tueur." or not (R and R.NumeroDemande and R.NumeroDemande[nom]) then
			repondre(false, "Demande inconnue.")
			return
		end
		if not KvnTueur.Demander then repondre(false, "Liaison indisponible.") return end
		if not isstring(json) then json = "{}" end
		if #json > LIMITE_JSON then repondre(false, "Trop long.") return end
		local args = util.JSONToTable(json) or {}
		KvnTueur.Demander(nom, istable(args) and args or {}, repondre)
	end)
	html:AddFunction("gmod", "fermer", function() P.DemanderFermeture() end)
	html:AddFunction("gmod", "clavier", function(actif)
		if actif == true or actif == "true" or actif == 1 then donnerClavier() else reprendreClavier(false) end
	end)
	html:AddFunction("gmod", "son", function(nom)
		local s = SONS[tostring(nom)]
		local t = RealTime()
		if s and t - (P.sonA or 0) > 0.05 then
			P.sonA = t
			surface.PlaySound(s)
		end
	end)
	html:AddFunction("gmod", "gps", function(nom, x, y, z)
		x, y, z = tonumber(x), tonumber(y), tonumber(z)
		if not x or not y or math.abs(x) > 32768 or math.abs(y) > 32768 then return end
		local T = KvnTel
		if not (T and isfunction(T.Destination)) then
			notification.AddLegacy("Le GPS du téléphone n'est pas disponible.", NOTIFY_ERROR, 4)
			return
		end
		nom = isstring(nom) and string.sub(nom, 1, 60) or "Destination"

		local pos = { x = x, y = y, z = (z and z ~= 0 and math.abs(z) <= 32768) and z or nil }
		if sur("gps", T.Destination, nom, pos) then surface.PlaySound(SONS.clic) end
	end)
	html:AddFunction("gmod", "photoSupprimer", function(fichier)
		if not isstring(fichier) or #fichier > 120 or string.find(fichier, "..", 1, true) then return end
		if not string.find(fichier, "^kvn_tueur/photos/[%w_%-]+%.jpg$") then return end
		local Ph = KvnTueur.Photos
		if Ph and isfunction(Ph.Supprimer) then sur("photo", Ph.Supprimer, fichier) end
		envoyerPhotos()
	end)
	html:AddFunction("gmod", "portrait", function(cle, modele, skin, bg) portrait(cle, modele, skin, bg) end)
	html:AddFunction("gmod", "carteVisible", function(oui)
		P.carteVisible = oui == true or oui == "true" or oui == 1
		if P.carteVisible and P.ouvert then envoyerPosition() end
	end)
	html:AddFunction("gmod", "pret", function()
		if P.pret or not IsValid(P.html) then return end
		P.pret = true
		timer.Remove("KvnTueurTab_Page_Secours")
		local f = P.file
		P.file = {}
		envoyerEcran()
		for _, code in ipairs(f) do P.html:RunJavascript(code) end
		envoyerCarte()
		P.photosEnvoyees = true
		envoyerPhotos()
		if P.ouvert then rafraichir() end
	end)
end

local function creer()
	if IsValid(P.cadre) then return true end
	local page, version = pageHTML()
	if not page then return false end

	P.pret, P.montree, P.version, P.carteVisible = false, false, version, false
	P.file, P.envoye, P.attentes = {}, {}, {}
	P.carteEnvoyee, P.photosEnvoyees = false, false

	local c = vgui.Create("EditablePanel")
	c:SetPos(0, 0)
	c:SetSize(ScrW(), ScrH())
	c:SetVisible(false)
	c:SetKeyboardInputEnabled(false)
	c.Paint = function(_, w, h)
		if TB.DessinerOuverte then

			if P.ouvert or not TB.Etat or TB.Etat() ~= "ferme" then
				if not sur("tablette 3D", TB.DessinerOuverte) then peindreRepli(w, h) end
			end
		else
			peindreRepli(w, h)
		end
	end
	c.Think = function(self)
		if not IsValid(P.html) then return end
		if P.ouvert then

			local x, y, l, h = rectEcran()
			local _, _, z = page1080()
			if x ~= P.rx or y ~= P.ry or l ~= P.rl or h ~= P.rh or z ~= P.pz then
				P.rx, P.ry, P.rl, P.rh, P.pz = x, y, l, h, z
				P.html:SetPos(x, y)
				P.html:SetSize(l, h)
				appliquerZoom()
			end


			local enPlace = tabletteEnPlace() and P.pret
			if enPlace ~= P.montree then
				P.montree = enPlace
				P.html:SetVisible(enPlace)
				if enPlace then

					P.html:Stop()
					P.html:SetAlpha(0)
					P.html:AlphaTo(255, 0.14, 0)
				end
			end
		else

			local reste = false
			if TB.Progression then
				local ok, v = pcall(TB.Progression)
				reste = ok and isnumber(v) and v > 0.001
			end
			if not reste or RealTime() - (P.fermeA or 0) > 1.2 then self:SetVisible(false) end
		end
	end



	c.OnMousePressed = function()
		if P.clavier then reprendreClavier(true) end
	end
	c.OnMouseReleased = function()
		if IsValid(P.html) and P.pret then P.html:RunJavascript(RELACHE) end
	end

	local html = vgui.Create("DHTML", c)
	html:SetVisible(false)
	html:SetAllowLua(false)
	local x, y, l, h = rectEcran()
	local _, _, z = page1080()
	P.rx, P.ry, P.rl, P.rh, P.pz = x, y, l, h, z
	html:SetPos(x, y)
	html:SetSize(l, h)
	html.ConsoleMessage = function(_, msg)
		if isstring(msg) and #msg > 0 then MsgN("[Kaven Tueur] tablette, page : " .. string.sub(msg, 1, 300)) end
	end

	html.OnDocumentReady = function(self)
		poserFonctions(self)
		appliquerZoom()
		self:RunJavascript("if(window.KTT&&typeof KTT.hote=='function')KTT.hote();")
	end
	P.cadre, P.html = c, html
	html:SetHTML(page)
	return true
end



function P.Ouverte() return P.ouvert == true end
function P.Prete() return P.pret == true end


local function inscrireMenu()
	if TB.Ouvrir then return nil end
	local M = KAVEN and KAVEN.Menus
	if M and M.Enregistrer then
		M.Enregistrer("tablette_tueur", function() return P.ouvert == true end, function() P.DemanderFermeture() end)
	end
	return M
end

function P.Ouvrir()
	if IsValid(P.cadre) then
		local _, version = pageHTML()
		if version and version ~= P.version then detruire() end
	end
	if not creer() then

		notification.AddLegacy("La tablette n'a pas fini de charger. Réessaie dans un instant.", NOTIFY_ERROR, 4)
		return false
	end
	if P.ouvert then return true end
	local M = inscrireMenu()
	if M and M.FermerAutres then M.FermerAutres("tablette_tueur") end
	P.ouvert, P.montree, P.clavier = true, false, false
	P.html:Stop()
	P.html:SetVisible(false)
	P.cadre:SetVisible(true)
	P.cadre:MakePopup()
	P.cadre:SetKeyboardInputEnabled(false)
	P.cadre:SetMouseInputEnabled(true)

	hook.Add("CreateMove", "KvnTueurTab_Page", function(cmd)
		cmd:ClearMovement()
		cmd:ClearButtons()
	end)

	hook.Add("PlayerBindPress", "KvnTueurTab_Page", function(_, bind)
		if not P.ouvert then return end
		if LIBRES[string.lower(tostring(bind))] then return end
		return true
	end)
	timer.Create("KvnTueurTab_Page_Suivi", 0.5, 0, function()
		if not P.ouvert or not P.pret then return end
		if P.carteVisible then envoyerPosition() end
		envoyerMoi(false)
	end)
	if P.pret then
		rafraichir()
	else

		timer.Create("KvnTueurTab_Page_Secours", SECOURS, 1, function()
			if P.pret or not P.ouvert then return end
			notification.AddLegacy("La tablette ne répond pas. Range-la puis reprends-la.", NOTIFY_ERROR, 5)
			P.DemanderFermeture()
			detruire()
		end)
	end
	return true
end


function P.Fermer()
	if not P.ouvert then return end
	reprendreClavier(true)



	P.ouvert, P.montree = false, false
	P.fermeA = RealTime()
	timer.Remove("KvnTueurTab_Page_Secours")
	timer.Remove("KvnTueurTab_Page_Suivi")
	hook.Remove("CreateMove", "KvnTueurTab_Page")
	hook.Remove("PlayerBindPress", "KvnTueurTab_Page")
	if IsValid(P.cadre) then
		P.cadre:SetKeyboardInputEnabled(false)
		P.cadre:SetMouseInputEnabled(false)

		local h = P.html
		if IsValid(h) then
			h:Stop()
			h:AlphaTo(0, TB.PAUSE_FERMER or 0.07, 0, function()
				if IsValid(h) and not P.ouvert then h:SetVisible(false) end
			end)
		end
	end
end


function P.DemanderFermeture()
	if TB.Fermer then
		sur("tablette, fermeture", TB.Fermer)

		timer.Simple(0, function() if P.ouvert and not (TB.Ouverte and TB.Ouverte()) then P.Fermer() end end)
	else
		P.Fermer()
	end
end

hook.Add("KvnTueurTab_Ouverture", "KvnTueurTab_Page", function() P.Ouvrir() end)
hook.Add("KvnTueurTab_Fermeture", "KvnTueurTab_Page", function() P.Fermer() end)



local dernierEchap = 0
local function echap()
	if RealTime() - dernierEchap < 0.15 then return end
	dernierEchap = RealTime()
	if P.clavier then reprendreClavier(true) return end
	P.DemanderFermeture()
end

hook.Add("KvnTueurTab_Echap", "KvnTueurTab_Page", function()
	if not P.ouvert then return end
	echap()
	return true
end)

hook.Add("OnPauseMenuShow", "KvnTueurTab_Page", function()
	if not P.ouvert then return end
	echap()
	return false
end)

hook.Add("OnScreenSizeChanged", "KvnTueurTab_Page", function()
	if P.ouvert then P.DemanderFermeture() end
	detruire()
end)

inscrireMenu()


local sansTablette = 0
timer.Create("KvnTueurTab_Page_Preparation", 2, 0, function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if ply:HasWeapon(ARME) then
		sansTablette = 0
		if not IsValid(P.cadre) then creer() end
	elseif IsValid(P.cadre) and not P.ouvert then
		sansTablette = sansTablette + 2
		if sansTablette >= REPOS then detruire() end
	end
end)

