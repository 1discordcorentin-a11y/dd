-- oink.industries
-- lua source: addons/kvn_combat/lua/kvn_combat/cl_telephone.lua















KvnCombat = KvnCombat or {}
local K = KvnCombat

local COTE_PORTRAIT = 160
local faits = {}
local pageVue
local signatureRing
local demandeA = 0


local function etatTel()
	local T = KvnTel
	return T and type(T.Etat) == "table" and T.Etat or nil
end


local function suivrePage()
	local E = etatTel()
	local p = E and E.html
	if p ~= pageVue then pageVue = p faits = {} end
	return E ~= nil and IsValid(p)
end

local function appliActive()
	local T, E = KvnTel, etatTel()
	if T and T.AppliActive then return T.AppliActive() end
	return E and E.appli
end

local function versPage(genre, donnees)
	local T, E = KvnTel, etatTel()
	if not (T and T.VersPage and suivrePage()) then return end
	if not E.pret then

		if genre == "combat_direct" then return end

		if type(E.file) == "table" then
			local debut = "KT.recevoir(" .. string.format("%q", genre) .. ","
			for i = #E.file, 1, -1 do
				if isstring(E.file[i]) and string.sub(E.file[i], 1, #debut) == debut then table.remove(E.file, i) end
			end
		end
	end
	T.VersPage(genre, donnees)
end


local function envoyer(nom, t)
	local op = K.OP and K.OP[nom]
	if op and K.Envoyer then K.Envoyer(op, t or {}) end
end


local function demanderEtat()
	local t = RealTime()
	if t - demandeA >= 1 then
		demandeA = t
		envoyer("ETAT_DEMANDE")
	elseif not timer.Exists("KvnCombat_TelEtat") then
		timer.Create("KvnCombat_TelEtat", 1.05 - (t - demandeA), 1, function()
			demandeA = RealTime()
			envoyer("ETAT_DEMANDE")
		end)
	end
end



local function texteBG(bg)
	if isstring(bg) then return bg end
	if type(bg) ~= "table" then return "" end
	local t = {}
	for i, v in ipairs(bg) do
		v = math.Clamp(math.floor(tonumber(v) or 0), 0, 35)
		t[i] = v < 10 and tostring(v) or string.char(87 + v)
	end
	return table.concat(t)
end

local function bodygroupsDe(p)
	if K.Bodygroups then
		local ok, s = pcall(K.Bodygroups, p)
		if ok and isstring(s) then return s end
	end
	local t = {}
	for i = 0, p:GetNumBodyGroups() - 1 do
		local v = p:GetBodygroup(i) or 0
		t[#t + 1] = v < 10 and tostring(v) or string.char(87 + math.min(v, 35))
	end
	return table.concat(t)
end


local function clePortrait(modele, skin, bg)
	if not isstring(modele) or modele == "" then return nil end
	return string.lower(modele) .. "|" .. math.max(0, math.floor(tonumber(skin) or 0)) .. "|" .. bg
end

local function fairePortrait(cle, modele, skin, bg)
	if not cle or faits[cle] then return end
	local faire = (KvnPolice and KvnPolice.Rendu and KvnPolice.Rendu.PortraitDataURL) or (KvnPolice and KvnPolice.PortraitDataURL)
		or (KvnMairie and KvnMairie.PortraitDataURL)
	if not faire then return end
	faits[cle] = "attente"
	local page = pageVue
	local ok, err = pcall(faire, modele, math.max(0, math.floor(tonumber(skin) or 0)), bg, function(url)
		if pageVue ~= page then return end
		if isstring(url) and url ~= "" then
			faits[cle] = "envoye"
			versPage("combat_portrait", { cle = cle, url = url })
		else
			faits[cle] = "rate"
		end
	end, COTE_PORTRAIT, COTE_PORTRAIT)
	if not ok then
		faits[cle] = "rate"
		ErrorNoHalt("[Kaven Combat] portrait : " .. tostring(err) .. "\n")
	end
end


local function copie(t)
	local c = {}
	for k, v in pairs(t) do c[k] = v end
	return c
end

local function versPageEtat(t)
	if type(t) ~= "table" or not suivrePage() then return end
	local d, moi = copie(t), LocalPlayer()
	d.heure = CurTime()
	local ring = K.Ring and K.Ring()
	d.lieu = ring and isstring(ring.gps) and ring.gps or nil
	if IsValid(moi) and moi.getDarkRPVar then d.argent = tonumber(moi:getDarkRPVar("money")) end
	local visages = {}

	if type(t.combat) == "table" then
		local c = copie(t.combat)
		for _, coin in ipairs({ "rouge", "bleu" }) do
			if type(c[coin]) == "table" then
				local f = copie(c[coin])
				f.bodygroups = texteBG(f.bodygroups)
				c[coin] = f
				if IsValid(moi) and tonumber(f.ent) == moi:EntIndex() then d.monCoin = coin end
				local cle = clePortrait(f.modele, f.skin, f.bodygroups)
				if cle then
					if isstring(f.nom) then visages[f.nom] = cle end
					fairePortrait(cle, f.modele, f.skin, f.bodygroups)
				end
			end
		end
		d.combat = c
	end

	local joueurs
	local function visage(nom)
		if not isstring(nom) or nom == "" or visages[nom] then return end
		if not joueurs then
			joueurs = {}
			for _, p in ipairs(player.GetAll()) do joueurs[p:Nick()] = p end
		end
		local p = joueurs[nom]
		if not IsValid(p) then return end
		local bg = bodygroupsDe(p)
		local cle = clePortrait(p:GetModel(), p:GetSkin(), bg)
		if not cle then return end
		visages[nom] = cle
		fairePortrait(cle, p:GetModel(), p:GetSkin(), bg)
	end
	if type(t.orga) == "table" then visage(t.orga.nom) end
	if type(t.historique) == "table" then
		local n = 0
		for _, h in pairs(t.historique) do
			if type(h) == "table" and n < 8 then
				n = n + 1
				if h.vainqueur == "bleu" then visage(h.bleu) elseif h.vainqueur == "rouge" then visage(h.rouge) end
			end
		end
	end
	d.visages = visages
	versPage("combat", d)
end

hook.Add("KvnCombat_Etat", "KvnCombat_Telephone", function(t)
	versPageEtat(t)
end)


hook.Add("KvnCombat_Direct", "KvnCombat_Telephone", function(t)
	if type(t) ~= "table" or appliActive() ~= "combat" then return end
	versPage("combat_direct", { id = t.id, pv = t.pv, fin = t.fin, heure = CurTime() })
end)


hook.Add("KvnCombat_Retour", "KvnCombat_Telephone", function(t)
	if type(t) ~= "table" or (t.action ~= "parier" and t.action ~= "repondre") then return end
	versPage("combat_retour", { ok = t.ok == true, texte = isstring(t.texte) and t.texte or "", action = t.action })
end)


hook.Add("KvnCombat_Ring", "KvnCombat_Telephone", function(t)
	if type(t) ~= "table" or not suivrePage() then return end
	local r = type(t.rouge) == "table" and t.rouge or {}
	local b = type(t.bleu) == "table" and t.bleu or {}


	local s = table.concat({ tostring(t.etat), tostring(t.id), tostring(r.ent), tostring(b.ent), tostring(t.fermeture), tostring(t.gong), tostring(t.fin), tostring(t.prochain) }, "|")
	if s == signatureRing then return end
	signatureRing = s

	if appliActive() == "combat" then return end
	demanderEtat()
end)


local ACTIONS = {

	combat_ouverte = function()
		envoyer("APPLI", { ouverte = true })
		demandeA = RealTime()
		envoyer("ETAT_DEMANDE")
	end,
	combat_fermee = function()
		K.VideoRect = nil
		envoyer("APPLI", { ouverte = false })
	end,

	combat_etat = function()
		if not (K.Ring and K.Ring() and K.Envoyer and K.OP) then
			versPage("combat", { indisponible = true })
			return
		end
		demanderEtat()
	end,
	combat_parier = function(d)
		local mise = math.floor(tonumber(d.mise) or 0)
		if (d.coin ~= "rouge" and d.coin ~= "bleu") or mise <= 0 then return end
		envoyer("PARIER", { coin = d.coin, mise = mise })
	end,
	combat_repondre = function(d) envoyer("REPONDRE", { accepte = d.accepte == true }) end,
	combat_prevenir = function(d) envoyer("PREVENIR", { actif = d.actif == true }) end,

	combat_video = function(d)
		local x, y, l, h = tonumber(d.x), tonumber(d.y), tonumber(d.l), tonumber(d.h)
		if x and y and l and h and l > 0 and h > 0 then
			K.VideoRect = { x = math.Clamp(x, 0, 390), y = math.Clamp(y, 0, 844), l = math.Clamp(l, 1, 390), h = math.Clamp(h, 1, 844) }
		else
			K.VideoRect = nil
		end
	end,
}


local function brancher()
	local T = KvnTel
	if not T then return end
	T.ActionsClient = T.ActionsClient or {}
	for nom, f in pairs(ACTIONS) do T.ActionsClient[nom] = f end
end
brancher()
timer.Simple(0, brancher)
hook.Add("InitPostEntity", "KvnCombat_Telephone", function() brancher() end)

