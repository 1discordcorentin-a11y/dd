-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/sh_domaines.lua










local E = KvnEntreprises
E.Domaines = E.Domaines or {}

local function cfgDe(id) return E.Config.Entreprises and E.Config.Entreprises[id] end



function E.Domaine(id, def)
	if not isstring(id) or not istable(def) then
		ErrorNoHalt("[Entreprises] E.Domaine : identifiant ou définition invalide\n")
		return nil
	end
	local cfg = cfgDe(id)
	if not cfg then
		ErrorNoHalt("[Entreprises] domaine « " .. id .. " » absent de sh_config.lua (outils/config.py)\n")
		return nil
	end
	def.id = id
	def.cfg = cfg
	def.nom = def.nom or cfg.nom

	def.actions = {}
	def.actionsListe = cfg.actions or {}
	for _, a in ipairs(def.actionsListe) do def.actions[a.id] = a end

	def.rangDe = {}
	local n = #(E.Config.Progression and E.Config.Progression.xp_cumulee or {})
	local rangs = cfg.rangs_niveaux or { 1 }
	for niv = 1, math.max(n, 1) do
		local r = 1
		for i, seuil in ipairs(rangs) do if niv >= seuil then r = i end end
		def.rangDe[niv] = r
	end
	def.niveaux = def.niveaux or {}



	if def.cassable == nil then
		def.cassable = false
		local casse = E.Config.Interactions and E.Config.Interactions.casse
		for _, d in ipairs(casse and casse.domaines or {}) do
			if d == cfg.json or d == id then def.cassable = true end
		end
	end
	E.Domaines[id] = def
	if hook and hook.Run then hook.Run("KvnEnt_Domaine", id, def) end
	return def
end

function E.DomaineDe(id) return E.Domaines[id] end


function E.Action(domaine, actionId)
	local d = E.Domaines[domaine]
	return d and d.actions[actionId] or nil
end

function E.Niveau(ent) return ent and tonumber(ent.niveau) or 1 end


function E.Rang(ent)
	local d = ent and E.Domaines[ent.domaine]
	return d and d.rangDe[E.Niveau(ent)] or 1
end

function E.RangNom(ent)
	local d = ent and E.Domaines[ent.domaine]
	local r = d and d.rangs and d.rangs[E.Rang(ent)]
	return r and r.nom or ""
end


function E.Prestige(ent)
	if not ent then return 0 end
	if istable(ent.j) then return tonumber(ent.j.prestige) or 0 end
	return tonumber(ent.prestige) or 0
end


function E.Palier(seuils, n)
	local p = 0
	for i, s in ipairs(seuils or {}) do if n >= s then p = i end end
	return p
end








E.ModelesPresents = {}
function E.ModeleValide(m)
	if not isstring(m) or m == "" then return false end
	if SERVER then return util.IsValidModel(m) end
	local p = E.ModelesPresents[m]
	if p == nil then
		p = util.IsValidModel(m) or file.Exists(m, "GAME") == true
		E.ModelesPresents[m] = p
	end
	return p
end



function E.Modele(liste, dernierEnRepli)
	if isstring(liste) then return liste end
	for _, m in ipairs(liste or {}) do
		if E.ModeleValide(m) then return m end
	end
	if not istable(liste) then return nil end
	return dernierEnRepli and liste[#liste] or liste[1]
end





function E.ConstruireDeblocages(def, bonus, enPlus)
	local t, cles = {}, {}
	local nPoste, nTenue, nVeh, nBureau, nDeco = 0, 0, 0, 0, 0
	bonus = bonus or {}
	for n, niv in ipairs(def.niveaux or {}) do
		local l = {}
		local function ajouter(genre, cle, texte)
			l[#l + 1] = { genre = genre, cle = cle, texte = texte }
			cles[cle] = n
		end
		if niv.action then
			local a = def.actions and def.actions[niv.action]
			ajouter("action", niv.action, a and a.nom or niv.action)
		end


		for i, v in ipairs(niv.variantes or {}) do ajouter("variante", "variante:" .. n .. ":" .. i, v) end
		for _, m in ipairs(niv.materiel or {}) do
			local lg = def.materiel and def.materiel[m.ligne]
			ajouter("materiel", "materiel:" .. m.ligne .. ":" .. m.palier, lg and lg.paliers and lg.paliers[m.palier] or "")
		end
		if niv.employe then nPoste = nPoste + 1 ajouter("employe", "poste:" .. nPoste, niv.employe) end
		for _, b in ipairs(niv.bureau or {}) do
			if string.find(b, "^Modèle %d") then
				nBureau = nBureau + 1
				ajouter("bureau", "bureau:" .. nBureau, b)
			else
				nDeco = nDeco + 1
				ajouter("deco", "deco:" .. nDeco, b)
			end
		end
		if niv.tenue then nTenue = nTenue + 1 ajouter("tenue", "tenue:" .. nTenue, niv.tenue) end
		if niv.vehicule then nVeh = nVeh + 1 ajouter("vehicule", "vehicule:" .. nVeh, niv.vehicule) end
		if niv.bonus then ajouter("bonus", bonus[n] or ("bonus:" .. n), niv.bonus) end
		if enPlus then enPlus(n, ajouter) end
		t[n] = l
	end
	return t, cles
end










function E.Debloque(ent, cle)
	if not ent or not isstring(cle) then return false end
	local n = E.Niveau(ent)
	local C = E.Config
	local a = E.Action(ent.domaine, cle)
	if a then return n >= (tonumber(a.niveau) or 99) end


	local genre, x, y = string.match(cle, "^([%a_]+):?(%w*):?(%w*)$")
	if genre == "materiel" then
		local p = C.Materiel.paliers[x] and C.Materiel.paliers[x][tonumber(y) or 0]
		return p ~= nil and n >= p.niveau
	elseif genre == "poste" then
		local seuil = C.Employes.niveaux_postes[tonumber(x) or 0]
		return seuil ~= nil and n >= seuil
	elseif genre == "tenue" or genre == "vehicule" then
		local seuil = C.Progression.tenues_vehicules[tonumber(x) or 0]
		return seuil ~= nil and n >= seuil
	elseif genre == "bureau" then
		local cfg = cfgDe(ent.domaine)
		local seuil = cfg and cfg.modeles_bureau_niveaux[tonumber(x) or 0]
		return seuil ~= nil and n >= seuil
	elseif genre == "telephone" then return n >= C.Stock.commande_telephone_niveau
	elseif genre == "auto_stock" then return n >= C.Stock.commande_auto_niveau
	elseif genre == "contrats" then return n >= (C.Interactions.contrats and C.Interactions.contrats.niveau or 20)
	elseif genre == "relance" then
		local seuil = C.Quetes.relances[tonumber(x) or 0]
		return seuil ~= nil and n >= seuil
	elseif genre == "prestige" then return n >= C.Progression.niveaux
	elseif genre == "variante" then return tonumber(x) ~= nil and n >= tonumber(x)
	end

	local d = E.Domaines[ent.domaine]
	if d and isfunction(d.debloque) then return d.debloque(ent, cle, n) == true end
	return false
end

