-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_telephone.lua

















KvnTueur = KvnTueur or {}
local TT = KvnTueur.Tel or {}
KvnTueur.Tel = TT



local PORTRAIT_L, PORTRAIT_H = 192, 240



local PORTRAITS_EN_VOL = 12


local function etatTel()
	local T = KvnTel
	return T and type(T.Etat) == "table" and T.Etat or nil
end


local function pagePrete()
	local E = etatTel()
	return E ~= nil and IsValid(E.html) and E.pret == true and TT.page == E.html
end

local function versPage(genre, donnees)
	if not pagePrete() or not KvnTel.VersPage then return false end
	local ok, err = pcall(KvnTel.VersPage, genre, donnees)
	if not ok then ErrorNoHalt("[kvn_tueur] téléphone, envoi à la page : " .. tostring(err) .. "\n") end
	return ok
end


local function copie(t)
	local c = {}
	for k, v in pairs(t) do c[k] = v end
	return c
end



local function completer(d)
	d = type(d) == "table" and copie(d) or {}
	local C = KvnTueur.Config or {}
	local r = type(d.regles) == "table" and copie(d.regles) or {}
	r.miseMin = tonumber(r.miseMin) or C.MiseMin or 10000
	if type(r.delais) ~= "table" then r.delais = C.Delais or { 1, 3, 24 } end
	if type(r.conditions) ~= "table" then
		r.conditions = {}
		for i, c in ipairs(C.Conditions or {}) do r.conditions[i] = { id = c.id, nom = c.nom, aide = c.aide } end
	end
	r.conditionsMax = tonumber(r.conditionsMax) or C.ConditionsMax or 2
	r.ouvertsMax = tonumber(r.ouvertsMax) or C.OuvertsParClient or 3
	if type(r.textes) ~= "table" then r.textes = C.Textes or {} end
	d.regles = r
	if d.argent == nil then
		local p = LocalPlayer()
		if IsValid(p) and p.getDarkRPVar then d.argent = tonumber(p:getDarkRPVar("money")) or 0 end
	end
	return d
end

local function envoyerEtat(d)
	if type(d) ~= "table" then return end
	TT.dernier = d
	versPage("contrats", completer(d))
end

hook.Add("KvnTueur_Poussee", "KvnTueur_Telephone", function(nom, d)
	if nom ~= "client" then return end
	envoyerEtat(d)
end)


local function repondre(req, ok, r)
	local t = { req = req, ok = ok == true }
	if ok then
		t.donnees = type(r) == "table" and r or {}
	else
		t.message = isstring(r) and r ~= "" and r or "Impossible pour l'instant."
	end
	versPage("contrats_reponse", t)
end

local function texte(v, max)
	if not isstring(v) then return "" end
	return string.sub(v, 1, max * 4)
end
local function nombre(v)
	v = tonumber(v)
	if not v or v ~= v or v == math.huge or v == -math.huge then return nil end
	return v
end
local function entier(v)
	v = nombre(v)
	return v and math.floor(v) or nil
end


local FILTRES = {
	etat = function() return {} end,
	commander = function(d)
		local conds = {}
		if type(d.conditions) == "table" then
			for _, c in ipairs(d.conditions) do
				if #conds >= 4 then break end
				if type(c) == "table" and isstring(c.id) and #c.id <= 24 then conds[#conds + 1] = { id = c.id, bonus = entier(c.bonus) or 0 } end
			end
		end
		local t = {
			cible = entier(d.cible), description = texte(d.description, 600), raison = texte(d.raison, 300),
			infos = texte(d.infos, 600), message = texte(d.message, 140), mise = entier(d.mise) or 0,
			delai = entier(d.delai) or 0, conditions = conds, anonyme = d.anonyme == true,
		}
		if isstring(d.tueur) and d.tueur ~= "" then t.tueur = texte(d.tueur, 24) end
		return t
	end,
	annuler = function(d) return { id = entier(d.id) } end,
	offre = function(d) return { id = entier(d.id), accepter = d.accepter == true } end,
	message = function(d) return { id = entier(d.id), texte = texte(d.texte, 240) } end,
	rdv = function(d)
		return { id = entier(d.id), nom = texte(d.nom, 60), x = nombre(d.x), y = nombre(d.y), z = nombre(d.z) or 0, dans = entier(d.dans) }
	end,
	rdv_rep = function(d) return { id = entier(d.id), accepter = d.accepter == true } end,
	lu = function(d) return { id = entier(d.id) } end,
}

local function demande(nom, filtre)
	return function(d)
		local req = math.Clamp(entier(d.req) or 0, 0, 65535)
		local D = KvnTueur.Demander
		if not D then return repondre(req, false, "Les contrats sont indisponibles pour l'instant.") end
		local okF, args = pcall(filtre, d)
		if not okF then return repondre(req, false, "Demande illisible.") end
		D("client." .. nom, args, function(ok, r)
			if ok and nom == "etat" then envoyerEtat(r) end
			repondre(req, ok, r)
		end)
	end
end





local enVol = {}

local function portrait(d)
	local cle, modele = d.cle, d.modele
	if not isstring(cle) or cle == "" or #cle > 200 then return end


	if not isstring(modele) or #modele > 160 then
		versPage("contrats_portrait", { cle = cle, url = "" })
		return
	end
	local maintenant = RealTime()
	local n = 0
	for k, t in pairs(enVol) do
		if maintenant - t > 10 then enVol[k] = nil else n = n + 1 end
	end
	if enVol[cle] or n >= PORTRAITS_EN_VOL then return end
	local faire = KvnTueur.RecettePortrait and KvnTueur.RecettePortrait()
	if not faire or not string.match(modele, "^[%w_%-%./]+%.mdl$") then
		versPage("contrats_portrait", { cle = cle, url = "" })
		return
	end
	local bg = isstring(d.bg) and string.match(d.bg, "^%w*$") and string.sub(d.bg, 1, 32) or ""
	local page = TT.page
	enVol[cle] = maintenant
	local ok, err = pcall(faire, modele, math.max(0, entier(d.skin) or 0), bg, function(url)
		enVol[cle] = nil
		if TT.page ~= page then return end
		versPage("contrats_portrait", { cle = cle, url = isstring(url) and url or "" })
	end, PORTRAIT_L, PORTRAIT_H)
	if not ok then
		enVol[cle] = nil
		ErrorNoHalt("[kvn_tueur] téléphone, portrait : " .. tostring(err) .. "\n")
	end
end






local SONS = {
	sceau = { "buttons/button14.wav", 0.20 },
	accepte = { "buttons/button14.wav", 0.22 },
	etoile = { "buttons/blip1.wav", 0.16 },
	piece = { "ambient/levels/labs/coinslot1.wav", 0.45 },
	compte = { "buttons/button14.wav", 0.22 },
	erreur = { "buttons/button10.wav", 0.30 },
}
local dernierSon = 0

local function jouerSon(d)
	local s = isstring(d.nom) and SONS[d.nom]
	if not s then return end
	local E = etatTel()
	if not (E and type(E.reglages) == "table" and E.reglages.sons) then return end
	local p = LocalPlayer()
	if not IsValid(p) then return end

	local t = RealTime()
	if t - dernierSon < 0.045 then return end
	dernierSon = t
	p:EmitSound(s[1], 60, math.Clamp(math.floor(nombre(d.hauteur) or 100), 80, 160), s[2], CHAN_STATIC)
end


local function brancher()
	local T = KvnTel
	if not T then return end
	T.ActionsClient = T.ActionsClient or {}
	for nom, f in pairs(FILTRES) do T.ActionsClient["contrats_" .. nom] = demande(nom, f) end
	T.ActionsClient.contrats_portrait = function(d) portrait(d) end
	T.ActionsClient.contrats_son = function(d) jouerSon(d) end
end


local function injecter()
	local E = etatTel()
	if not (E and IsValid(E.html) and E.pret) then return end
	local js = KvnTueur.TelWeb
	if not isstring(js) or js == "" then return end
	brancher()
	if TT.page ~= E.html then enVol = {} end
	E.html:RunJavascript(js)
	TT.page = E.html
	local d = TT.dernier or (KvnTueur.Derniere and KvnTueur.Derniere.client)
	if type(d) == "table" then versPage("contrats", completer(d)) end
end

local function injecterSur()
	local ok, err = pcall(injecter)
	if not ok then ErrorNoHalt("[kvn_tueur] téléphone, injection : " .. tostring(err) .. "\n") end
end

hook.Add("KvnTel_PagePrete", "KvnTueur_Telephone", function() injecterSur() end)



brancher()
timer.Simple(0, function()
	brancher()
	injecterSur()
end)
hook.Add("InitPostEntity", "KvnTueur_Telephone", function() brancher() end)

