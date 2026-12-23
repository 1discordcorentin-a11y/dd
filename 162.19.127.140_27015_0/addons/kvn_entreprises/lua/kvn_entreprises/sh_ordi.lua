-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/sh_ordi.lua







KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
E.Ordi = E.Ordi or {}
local O = E.Ordi




O.PagesDomaine = {
	logistique = { id = "quais", nom = "Quais et flotte", ic = "quais" },
	boite = { id = "soirees", nom = "Soirées", ic = "eclair" },
	auto = { id = "showroom", nom = "Showroom et livraisons", ic = "vehicule" },
}



O.CommandeDePage = { boite = "boite_soiree_vip", auto = "auto_exclusif" }



O.SoireeNiveaux = { soiree = 38, theme = 47 }



O.TablesDomaine = { logistique = "Logistique", btp = "BTP", boite = "Boite", immo = "Immo", hotel = "Hotel", auto = "Auto" }


O.Vitrine = {
	logistique = { lieu = "Ton entrepôt au port", quoi = "Charger, livrer, conduire tes convois, puis le cargo." },
	btp = { lieu = "Ton dépôt en zone industrielle", quoi = "Réparer, rénover, puis les grands chantiers de la ville." },
	immo = { lieu = "Ton agence", quoi = "Faire visiter, vendre et louer des biens." },
	boite = { lieu = "Le Bar, puis le Club", quoi = "Servir au bar, programmer les soirées, tenir le club." },
	hotel = { lieu = "L'Hôtel Castelmar", quoi = "Accueillir, servir les chambres, organiser les galas." },
	auto = { lieu = "La concession", quoi = "Préparer, vendre, livrer les clients VIP." },
}


local function copie(v, prof)
	local t = type(v)
	if t == "string" or t == "number" or t == "boolean" then return v end
	if t ~= "table" or (prof or 0) > 6 then return nil end
	local out = {}
	for k, x in pairs(v) do
		if type(k) == "string" or type(k) == "number" then out[k] = copie(x, (prof or 0) + 1) end
	end
	return out
end
O.Copie = copie





O.MultXPQuetes = 2


local function quetesPourPage(q)
	local t = copie(q)
	if istable(t) then
		for _, k in ipairs({ "xp", "coffre_xp" }) do
			if tonumber(t[k]) then t[k] = math.floor(t[k] * (O.MultXPQuetes or 1) + 0.5) end
		end
	end
	return t
end




local function auCoef(liste, id, prix)
	local out = {}
	for i, v in ipairs(liste or {}) do
		out[i] = prix and E.PrixDomaine(id, v) or (tonumber(v) or 0) * E.CoefDomaine(id)
	end
	return out
end



local function gainAuCoef(liste, id)
	local out = {}
	local k = E.CoefDomaine(id) * E.BonusRentabilite()
	for i, v in ipairs(liste or {}) do out[i] = (tonumber(v) or 0) * k end
	return out
end
local function prixAuCoef(liste, id, champs)
	local out = copie(liste) or {}
	for _, x in pairs(out) do
		if istable(x) then for _, c in ipairs(champs) do if x[c] then x[c] = E.PrixDomaine(id, x[c]) end end end
	end
	return out
end


function O.Statique(id)
	local C = E.Config or {}
	local d = E.DomaineDe and E.DomaineDe(id)
	local ce = C.Entreprises and C.Entreprises[id]
	if not (d and ce) then return nil end
	local P = C.Progression or {}
	local actions = {}

	for _, a in ipairs(d.actionsListe or {}) do
		actions[#actions + 1] = { id = a.id, nom = a.nom, minutes_ref = a.minutes_ref, niveau = a.niveau, rang = a.rang,
			resume = a.resume, braquable = a.braquable or nil, depart = a.depart, variantes = copie(a.variantes) }
	end
	local td = E[O.TablesDomaine[id] or ""]
	local fx = d.effets or (istable(td) and td.Effets) or nil
	local dom = {
		id = id, nom = d.nom or ce.nom, rangs = copie(d.rangs), niveaux = copie(d.niveaux), materiel = copie(d.materiel),
		employes = copie(d.employes), tenues = copie(d.tenues), vehicules = copie(d.vehicules), deco = copie(d.deco),
		stock = copie(d.stock), actions = actions, effets = copie(fx), page = O.PagesDomaine[id], cassable = d.cassable == true,
	}
	local Q, S, PR, ST, M, EM = C.Quetes or {}, C.Series or {}, C.Prestige or {}, C.Stock or {}, C.Materiel or {}, C.Employes or {}
	local paliersM = {}
	for l, liste in pairs(M.paliers or {}) do paliersM[l] = prixAuCoef(liste, id, { "prix" }) end
	local grades = copie(EM.grades) or {}
	for _, g in ipairs(grades) do
		g.ca_h = (tonumber(g.ca_h) or 0) * E.CoefDomaine(id) * E.BonusRentabilite()
		g.salaire_h = (tonumber(g.salaire_h) or 0) * E.CoefDomaine(id)
	end
	local cfg = {
		prix = auCoef(P.prix, id, true), xp = P.xp_cumulee, xp_total = P.xp_total, valeur_minute = gainAuCoef(P.valeur_minute, id),
		objectif_actif = gainAuCoef(P.objectif_actif_h, id), objectif_inactif = gainAuCoef(P.objectif_inactif_h, id), tenues_vehicules = P.tenues_vehicules,
		xp_minute = C.Actions and C.Actions.xp_par_minute_ref, kristaux_minute = M.kristaux_par_minute,
		materiel = { bonus = M.bonus_par_palier, paliers = paliersM },
		employes = { postes = prixAuCoef(EM.postes, id, { "embauche", "formation_2", "formation_3" }), grades = grades,
			bras_droit = gainAuCoef(EM.bras_droit_benefice_h, id) },
		quetes = { jour = quetesPourPage(Q.jour), semaine = quetesPourPage(Q.semaine), part_argent = Q.part_argent, relances = copie(Q.relances) },

		recalage = C.Commandes and tonumber(C.Commandes.recalage_valeur_minute) or 1,
		series = { paliers = copie(S.paliers), joker = S.joker_par_mois, minimum = S.minimum_minutes_actives },
		prestige = { max = PR.max, bonus = PR.bonus_par_prestige, paliers = prixAuCoef(PR.paliers, id, { "prix" }), recompenses = copie(PR.recompenses) },
		stock = { prix_unite = ST.prix_unite, ca_par_unite = ST.ca_par_unite, capacite = copie(ST.capacite_par_palier), alerte = ST.alerte_sous,
			telephone = ST.commande_telephone_niveau, auto = ST.commande_auto_niveau, auto_seuil = ST.commande_auto_seuil,
			livraison_s = ST.livraison_fournisseur_s },
		kristaux = copie(C.Kristaux), revente = { part = ce.revente_part }, contrats = copie(C.Interactions and C.Interactions.contrats),
		caisse = { plafond = C.Caisse and C.Caisse.plafond_encaissement, plafond_jour = C.Caisse and C.Caisse.plafond_encaissement_jour },
		bureaux = copie(C.ModelesBureau), bureau_niveaux = copie(ce.modeles_bureau_niveaux),
	}

	local KS = id == "boite" and C.Boite and C.Boite.soiree
	if KS then
		local themes = {}
		for i, t in ipairs(KS.themes or {}) do themes[i] = { id = t.id, nom = t.nom } end
		dom.soiree = { themes = themes, dans_min = copie(KS.dans_min), dans_defaut = KS.dans_defaut, duree = KS.duree,
			niveaux = copie(O.SoireeNiveaux) }
	end
	dom.commande_page = O.CommandeDePage[id]
	local noms = {}
	for k, v in pairs(C.Entreprises or {}) do noms[k] = v.nom end
	return { domaine = dom, cfg = cfg, noms = noms }
end


local function avantParenthese(s) return isstring(s) and (string.match(s, "^(.-)%s*%(") or s) or nil end






function O.Domaines()
	local C = E.Config or {}
	local R = C.Reperes or {}
	local P = C.Progression or {}
	local ba, bi = R.benefice_actif_h or {}, R.benefice_inactif_h or {}
	local obj, heures = P.objectif_actif_h or {}, P.heures_cumulees or {}
	local nmax = P.niveaux or 50
	local V = C.Vehicules or {}
	local out = {}
	for i, id in ipairs(C.Ordre or {}) do
		local ce = (C.Entreprises or {})[id]
		local d = E.DomaineDe and E.DomaineDe(id)
		if ce then
			local rangs, route = {}, {}

			local k = E.CoefDomaine(id) * E.BonusRentabilite()
			for _, r in ipairs(d and d.rangs or {}) do
				rangs[#rangs + 1] = r.nom
				local n = tonumber(r.niveau) or 1
				route[#route + 1] = { nom = r.nom, niveau = n, revenu = obj[n] and obj[n] * k, heures = heures[n] }
			end
			local v = O.Vitrine[id] or {}
			local tn = C.TenuesEntreprise and C.TenuesEntreprise[id]
			local tenue = istable(tn) and tn[#tn] or nil
			local vp = V.Paliers and V.Paliers[id]
			local vm = istable(vp) and V.Modeles and V.Modeles[vp[#vp]] or nil
			local bureaux = C.ModelesBureau or {}
			out[#out + 1] = { id = id, index = i, nom = ce.nom, argent = ce.achat and ce.achat.argent or nil,
				kristaux = ce.achat and ce.achat.kristaux or nil, local_type = ce.lieu_type, rangs = rangs, lieu = v.lieu, quoi = v.quoi,
				repere = { actif_min = (ba[1] or 0) * k, actif_max = ce.gain_max_h and ce.gain_max_h * E.BonusRentabilite() or (ba[2] or 0) * k,
					inactif_min = (bi[1] or 0) * k, inactif_max = (bi[2] or 0) * k },
				route = route, niveaux = nmax, revenu_max = obj[nmax] and obj[nmax] * k, heures_max = heures[nmax],


				sommet = { rang = rangs[#rangs], rang_niveau = route[#route] and route[#route].niveau or nil,
					tenue = tenue and tenue.nom or nil, tenue_niveau = tenue and tenue.niveau or nil,
					vehicule = vm and vm.nom or nil, vehicule_niveau = istable(P.tenues_vehicules) and P.tenues_vehicules[#P.tenues_vehicules] or nil,
					bureau = avantParenthese(bureaux[#bureaux]) } }
		end
	end
	return out
end

