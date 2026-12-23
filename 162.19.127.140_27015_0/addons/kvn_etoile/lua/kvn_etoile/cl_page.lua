-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/cl_page.lua














local E = KvnEtoile
local C = E.Config
local T = E.T
local P = E.Page


E.Web = {}
do
	local n = 1
	while file.Exists("kvn_etoile/cl_web_" .. n .. ".lua", "LUA") do
		include("kvn_etoile/cl_web_" .. n .. ".lua")
		n = n + 1
	end
end

local ACTIVE = CreateClientConVar("kvn_etoile_page", "1", true, false,
	"Les écrans du casse de L'Étoile en page (1) ou dessinés en Lua (0), si la page pose problème.")

local page, pret = nil, false
local file_js = {}
local montres = {}
local ctx = {}
local generation = 0
local focus = nil
local cerveauOuvert = false
local evenements = {}
local montreA = {}

function E.PageActive()
	return pret and ACTIVE:GetBool() and IsValid(page)
end


function E.PagePanneau() return page end



local function js(code)
	if IsValid(page) and pret then page:QueueJavascript(code) else file_js[#file_js + 1] = code end
end

local function json(t) return util.TableToJSON(t or {}) or "{}" end

local function montrer(ecran, d) js("Etoile.montrer(" .. string.format("%q", ecran) .. "," .. json(d) .. ")") end
local function maj(ecran, d) js("Etoile.maj(" .. string.format("%q", ecran) .. "," .. json(d) .. ")") end
local function cacher(ecran) js("Etoile.cacher(" .. string.format("%q", ecran) .. ")") end
E.PageMontrer, E.PageMaj, E.PageCacher = montrer, maj, cacher



local function signature(d, ecran)
	local s = {}
	for k, v in pairs(d) do
		if (k == "reste" or k == "objectifReste") and isnumber(v) then
			s[k] = math.floor((CurTime() + v) * 2 + 0.5) / 2
		elseif k == "duree" and ecran == "nego" and isnumber(v) then
			s[k] = math.floor((CurTime() - v) * 2 + 0.5) / 2
		elseif k ~= "depuis" then
			s[k] = v
		end
	end
	return util.TableToJSON(s) or ""
end






local U = "kvn_etoile/ui_"
local SONS = {
	chiffre_change = U .. "chiffre.mp3", tic = U .. "tic.mp3", assaut = U .. "assaut.mp3",
	objectif_fait = U .. "objectif.mp3", minute_gagnee = U .. "minute.mp3",
	equipier_tombe = U .. "tombe.mp3", equipier_abord = U .. "abord.mp3",
	prise_liasse = false, prise_lingot = false, sac_plein = U .. "plein.mp3", etoile_prise = false,
	tenir_debut = false, tenir_lache = false, tenir_fait = U .. "tenir.mp3",
	radio_bip = U .. "radio.mp3", bandes = U .. "bandes.mp3", alarme_coup = false,
	masque_pose = U .. "masque.mp3", carte_pose = U .. "carte.mp3", carte_refus = U .. "refus.mp3",
	equipe_prete = U .. "prete.mp3", on_y_va = U .. "go.mp3", fige_coup = false, titre_coup = U .. "titre.mp3",
	verrou_choc = false, coffre_ouvre = false, coffre_montant = U .. "montant.mp3",
	vol_compte = U .. "compte.mp3", vol_total = U .. "montant.mp3", part_tombe = U .. "part.mp3",
	fin_reussi = false, tampon = U .. "tampon.mp3", fin_rate = false, fin_police = false,
	police_alerte = U .. "police.mp3", saisie = U .. "saisie.mp3",
	tel_sonne = false, tel_decroche = U .. "decroche.mp3", tel_raccroche = U .. "raccroche.mp3",
	nego_propose = U .. "propose.mp3", nego_accord = U .. "accord.mp3", nego_refus = U .. "non.mp3",
	meche_souffle = false, meche_tic = U .. "meche.mp3", ville_alerte = false, journal_tombe = U .. "journal.mp3",
}
local dernierSon = {}
local function jouer(id)
	id = tostring(id or "")
	local f = SONS[id]
	if f == nil and string.sub(id, 1, 7) == "carton_" then f = U .. "carton.mp3" end
	if not f then return end

	if (dernierSon[id] or 0) > RealTime() - 0.08 then return end
	dernierSon[id] = RealTime()
	E.Son2D(f, 0.8)
end



local ouvrirCerveau, fermerCerveau, finFocus

local ACTIONS = {
	cerveau_carte = function(id)
		for n, m in ipairs(C.Masques) do if m.id == id then E.Action("masque", { n = n }) return end end
	end,
	cerveau_lancer = function() E.Action("lancer") end,
	cerveau_quitter = function() E.Action("quitter") fermerCerveau() end,
	cerveau_fermer = function() fermerCerveau() end,
	nego_prendre = function() E.Action("nego_appeler") end,
	nego_decrocher = function() E.Action("nego_decrocher") end,
	nego_raccrocher = function() E.Action("nego_raccrocher") finFocus("nego") end,
	nego_proposer = function(quoi) if quoi == "otage" or quoi == "reddition" then E.Action("nego_proposer", { quoi = quoi }) end end,
	nego_accepter = function() E.Action("nego_repondre", { oui = true }) finFocus("nego") end,
	nego_refuser = function() E.Action("nego_repondre", { oui = false }) finFocus("nego") end,
	fin_fermer = function() cacher("fin") evenements.fin = nil end,
	journal_fermer = function() cacher("journal") evenements.journal = nil end,
	police_gps = function() E.PageGPS = { pos = E.Lieux.casino.centre, fin = CurTime() + 60 } end,
}



local function zoom()
	return math.min(ScrW() / 1920, ScrH() / 1080)
end

local function creer()
	if IsValid(page) then page:Remove() end
	pret, montres = false, {}
	if not E.Web or #E.Web == 0 then return end


	local h = vgui.Create("DHTML")
	h:SetPos(0, 0)
	h:SetSize(ScrW(), ScrH())
	h:SetZPos(-100)
	h:SetMouseInputEnabled(false)
	h:SetKeyboardInputEnabled(false)
	h:SetAllowLua(false)
	h:AddFunction("kaven", "action", function(nom, a, b)
		if nom == "pret" then
			if pret then return end
			pret = true
			h:QueueJavascript("document.documentElement.style.zoom='" .. string.format("%.5f", zoom()) .. "';")
			for _, code in ipairs(file_js) do h:QueueJavascript(code) end
			file_js = {}
			return
		end
		local f = ACTIONS[tostring(nom)]
		if f then
			local ok, err = pcall(f, a, b)
			if not ok then ErrorNoHalt("[KAVEN] Étoile, page " .. tostring(nom) .. " : " .. tostring(err) .. "\n") end
		end
	end)
	h:AddFunction("kaven", "son", function(id) jouer(id) end)
	h:SetHTML(table.concat(E.Web))
	page = h
end

hook.Add("OnScreenSizeChanged", "KvnEtoile_Page", function()
	if not IsValid(page) then return end
	page:SetSize(ScrW(), ScrH())
	if pret then page:QueueJavascript("document.documentElement.style.zoom='" .. string.format("%.5f", zoom()) .. "';") end
end)



hook.Add("InitPostEntity", "KvnEtoile_Page", function() timer.Simple(3, function() (KvnAccueil and KvnAccueil.ApresArrivee or function(_, f) f() end)("Étoile", function() if ACTIVE:GetBool() and not IsValid(page) then creer() end end) end) end)
cvars.AddChangeCallback("kvn_etoile_page", function(_, _, nouveau)
	if nouveau == "0" then
		if IsValid(page) then page:Remove() end
		page, pret = nil, false
	else
		creer()
	end
end, "KvnEtoile_Page")



local function poserFocus(quoi)
	focus = quoi
	if IsValid(page) then
		if quoi then

			page:MakePopup()
			page:SetKeyboardInputEnabled(false)
			page:SetMouseInputEnabled(true)
		else
			page:SetMouseInputEnabled(false)
			page:SetKeyboardInputEnabled(false)
		end
	end
	gui.EnableScreenClicker(quoi ~= nil)
end

finFocus = function(quoi)
	if focus == quoi then poserFocus(nil) end
end



local portrait = nil
local function chercherPortrait()

	local F = KvnFerrailleur and KvnFerrailleur.Photos
	if portrait or not (F and F.Portrait) then return end
	local mdl = E.Modele("cerveau")
	if not mdl then return end
	pcall(F.Portrait, mdl, function(url) if url then portrait = url end end)
end

local function donneesCerveau()
	local v = E.Voix and (E.Voix[E.CerveauReplique or "equipe"] or E.Voix.equipe)
	return P.Cerveau(LocalPlayer(), E.Etat, v and v.t, v and v.d, portrait)
end

ouvrirCerveau = function()
	if not E.PageActive() then return false end
	chercherPortrait()
	cerveauOuvert = true
	montres.cerveau = nil
	poserFocus("cerveau")
	return true
end
E.PageOuvrirCerveau = ouvrirCerveau

fermerCerveau = function()
	if not cerveauOuvert then return end
	cerveauOuvert = false
	cacher("cerveau")
	montres.cerveau = nil
	finFocus("cerveau")
end




function E.PageRadio(v)
	if not E.PageActive() or not v then return end
	montrer("radio", { qui = "Le Cerveau", canal = "radio", texte = v.t, duree = v.d or 2 })
	local g = generation
	timer.Create("KvnEtoile_PageRadio", (v.d or 2) + 1, 1, function() if g == generation then cacher("radio") end end)
end



local PERSISTANTS = { "chiffre", "equipe", "sac", "invite", "banniere", "nego" }


local CINEMA = { fige = true, coffre = true, vol = true, fin = true, journal = true }
local SOUS_CINEMA = { chiffre = true, equipe = true, sac = true, invite = true, banniere = true, nego = true }
local prochain = 0
local assautVu = nil

local function rafraichir()
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local et = E.Etat
	local donnees, role = P.Persistants(moi, et, ctx)
	local cinema = false
	for ecran in pairs(CINEMA) do if evenements[ecran] then cinema = true end end
	for _, ecran in ipairs(PERSISTANTS) do
		local d = donnees[ecran]
		if cinema and SOUS_CINEMA[ecran] then d = false end


		if ecran == "nego" and d and d.mode == "libre" then d = false end
		if d then
			local s = signature(d, ecran)
			if montres[ecran] ~= s then


				montrer(ecran, d)
				montres[ecran] = s
			end
		elseif montres[ecran] ~= nil then
			cacher(ecran)
			montres[ecran] = nil
		end
	end

	local n = donnees.nego
	ctx.negoMode = n and n.mode or nil
	if (not n or n.mode == "libre") and focus == "nego" then poserFocus(nil) end

	if role == "police" and et.phase == "casse" and et.assautA and not et.assautDonne then
		if CurTime() >= et.assautA and assautVu ~= et.assautA then
			assautVu = et.assautA
			if et.ouvertureA then
				montrer("carton", { ton = "bleu", picto = "sirene", titre = "Assaut !", ligne = T.pol_assaut })
				timer.Create("KvnEtoile_PageAssaut", 2.5, 1, function() cacher("carton") end)
			end
		end
	end

	if cerveauOuvert then
		if et.phase ~= "equipe" or not E.Equipier(moi) then
			fermerCerveau()
		else
			local d = donneesCerveau()
			local s = signature(d, "cerveau")
			if montres.cerveau ~= s then
				montrer("cerveau", d)
				montres.cerveau = s
			end
		end
	end
end

local DESSIN_HUD = GetConVar("cl_drawhud")
hook.Add("Think", "KvnEtoile_Page", function()
	if not E.PageActive() then return end

	local visible = not gui.IsGameUIVisible() and (not DESSIN_HUD or DESSIN_HUD:GetBool())
	if page:IsVisible() ~= visible then page:SetVisible(visible) end
	if RealTime() < prochain then return end
	prochain = RealTime() + 0.2
	rafraichir()

	if focus and gui.IsGameUIVisible() then
		if focus == "cerveau" then fermerCerveau() else poserFocus(nil) end
		gui.HideGameUI()
	end
end)



local function jouerGestes(liste)
	local g = generation
	for i, x in ipairs(liste) do
		local function faire()
			if g ~= generation then return end
			if x.geste == "montrer" then montrer(x.ecran, x.d) evenements[x.ecran] = true montreA[x.ecran] = RealTime()
			elseif x.geste == "maj" then maj(x.ecran, x.d)
			else cacher(x.ecran) evenements[x.ecran] = nil end
			if CINEMA[x.ecran] then rafraichir() end
		end
		if (x.apres or 0) <= 0 then faire() else timer.Create("KvnEtoile_Page_" .. g .. "_" .. i .. "_" .. x.ecran, x.apres, 1, faire) end
	end
end

hook.Add("KvnEtoile_Moment", "KvnEtoile_Page", function(quoi, t)
	if not E.PageActive() then return end
	if quoi == "menu_equipe" then return end
	local ok, liste = pcall(P.Moment, quoi, t, LocalPlayer(), E.Etat, ctx)
	if ok and liste then jouerGestes(liste) elseif not ok then ErrorNoHalt("[KAVEN] Étoile, page " .. quoi .. " : " .. tostring(liste) .. "\n") end
end)


E.SurEtat.page = function(et, ancien)
	if et.phase == "equipe" and ancien and ancien.phase ~= "equipe" then
		generation = generation + 1
		ctx = {}
		assautVu = nil
		if pret then js("Etoile.toutCacher();") end
		montres = {}
	end
end



local TOUCHES = { ["+use"] = "E", ["+reload"] = "R", slot1 = "1", slot2 = "2", slot3 = "3", slot4 = "4", slot5 = "5", slot6 = "6" }

hook.Add("PlayerBindPress", "KvnEtoile_Page", function(ply, bind, appui)
	if not appui or not E.PageActive() then return end
	local t = TOUCHES[bind]
	if not t then return end
	local passer, prendre = false, false
	if focus == "cerveau" then
		passer, prendre = true, true
	elseif focus == "nego" then
		passer = true
		prendre = t == "E" or t == "R" or t == "1" or t == "2"
	elseif ctx.negoMode == "propose" or ctx.negoMode == "sonne" then


		passer = (t == "E" and ply:GetNW2String("KvnEtoileInvite", "") == "") or t == "R"
	elseif t == "E" and ((evenements.fin and RealTime() - (montreA.fin or 0) > 3) or (evenements.journal and RealTime() - (montreA.journal or 0) > 3)) then


		passer = true
	end
	if passer then js("Etoile.touche(" .. string.format("%q", t) .. ",true);") end
	if prendre then return true end
end)


local nAvant = false
hook.Add("Think", "KvnEtoile_PageN", function()
	if not E.PageActive() then return end
	local appui = input.IsKeyDown(KEY_N) and not vgui.GetKeyboardFocus() and not gui.IsGameUIVisible()
		and not LocalPlayer():IsTyping()
	if appui and not nAvant then
		local n = P.Persistants(LocalPlayer(), E.Etat, {}).nego
		if n and (n.mode == "libre" or montres.nego) then

			if n.mode == "libre" then E.Action("nego_appeler")
			elseif n.mode == "sonne" then if n.camp == "braqueur" then js("Etoile.touche('E',true);") end
			else poserFocus(focus == "nego" and nil or "nego") end
		end
	end
	nAvant = appui
end)



concommand.Add("kvn_etoile_page_recharger", function() creer() end)


if IsValid(LocalPlayer()) then timer.Simple(1, function() if ACTIVE:GetBool() then creer() end end) end

