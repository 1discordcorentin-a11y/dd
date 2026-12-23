-- oink.industries
-- lua source: addons/kvn_menu_armes/lua/kvn_menu_armes/cl_arme.lua













KVN_MA = KVN_MA or {}
local M = KVN_MA
M.Arme = M.Arme or {}
local A = M.Arme
local V = M.Vignettes
local D = M.Dessin
local K = M.Couleurs

M.Reglages({








	["arme.x"] = 0.51, ["arme.y"] = 0.68, ["arme.l"] = 0.60, ["arme.h"] = 0.40,
	["arme.repos.y"] = 0.54, ["arme.repos.l"] = 0.72, ["arme.repos.h"] = 0.50,
	["cam.echelle.max"] = 74,
	["cam.echelle.repos"] = 104,
	["cam.tour"] = -9,
	["cam.penche"] = 0,
	["cam.roule"] = 0,
	["cam.balance"] = 1.6,
	["cam.balance.periode"] = 9,


	["cam.temps"] = 0.13,
	["cam.active"] = 1,




	["fond.voile"] = 0,


	["fond.vignette"] = 235,
	["fond.haut"] = 130,
	["fond.coin"] = 150,
	["fond.bas"] = 215,
	["fond.bas.h"] = 330,
	["lum.vitrine"] = 1,
	["lum.vitrine.force"] = 0.32,
	["lum.vitrine.expo"] = 0.7,
	["lum.vitrine.ton"] = 0,



	["lum.vitrine.contre"] = 1.8,

	["lum.vitrine.pieces"] = 1,




	["apercu.wm"] = 0,
})
local R = M.R

local ang0 = Angle(0, 0, 0)



local function cats(c)
	if isstring(c) then return { c } end
	return istable(c) and c or {}
end
A.cats = cats

local function contient(liste, x)
	for _, v in ipairs(liste) do if v == x then return true end end
	return false
end


function A.Gere(arme)
	if not (IsValid(arme) and istable(arme.Attachments)) then return false end
	local classe = arme:GetClass()
	if M.ArmesGerees[classe] then return true end
	return M.Toutes == true and string.sub(classe, 1, 8) == "arc9_go_"
end

local function nomPiece(att, at)
	if M.Noms[att] then return M.Noms[att] end
	local n
	if ARC9.GetPhraseForAtt then n = ARC9:GetPhraseForAtt(att, "CompactName") or ARC9:GetPhraseForAtt(att, "PrintName") end
	n = n or at.CompactName or at.PrintName or att


	if isstring(n) and #n >= 6 and not string.find(n, "%l") and not string.find(n, "%d") and string.find(n, "%u%u%u") then
		n = string.sub(n, 1, 1) .. string.lower(string.sub(n, 2))
	end
	return n
end

local function estPorteur(att, at)


	return istable(at.Attachments) and #at.Attachments > 0 and isstring(at.Model)
		and (string.find(att, "rail", 1, true) ~= nil or string.find(att, "tube", 1, true) ~= nil)
end

local function etatKaven(att, arme)
	local AR = KAVEN and KAVEN.Armes
	if AR and isfunction(AR.Etat) then return AR.Etat(LocalPlayer(), att, arme) end
	return "libre"
end





local function copier(s)
	local n = { Installed = s.Installed or nil, ToggleNum = s.ToggleNum, SubAttachments = {} }
	local at = n.Installed and ARC9.GetAttTable(n.Installed)
	if at and at.Attachments then
		for k = 1, #at.Attachments do
			local sub = s.SubAttachments and s.SubAttachments[k]
			n.SubAttachments[k] = sub and copier(sub) or { SubAttachments = {} }
		end
	end
	return n
end

local function arbre(arme)
	local t = {}
	for i, s in ipairs(arme.Attachments or {}) do t[i] = copier(s) end
	return t
end
A.Arbre = arbre

local function installer(n, att)
	n.Installed = att or nil
	n.ToggleNum = 1
	n.SubAttachments = {}
	local at = att and ARC9.GetAttTable(att)
	if at and at.Attachments then
		for k = 1, #at.Attachments do n.SubAttachments[k] = { SubAttachments = {} } end
	end
end



local function modifier(m, t, e, p)
	local n = t[e.i]
	if not n then return end
	if not p or not p.att then
		installer(n, e.origine or nil)
		return
	end
	if p.via then

		if n.Installed ~= p.via then installer(n, p.via) end
		if n.SubAttachments[1] then installer(n.SubAttachments[1], p.att) end
	else
		installer(n, p.att)
	end


	for _, j in ipairs(e.exclus or {}) do
		if t[j] and t[j].Installed then installer(t[j], m.origines and m.origines[j] or nil) end
	end
end


function A.Posee(m, e)
	local t = m.vrai
	local n = t and t[e.i] or (m.arme.Attachments and m.arme.Attachments[e.i])
	if not n then return nil end
	local att = n.Installed or nil
	if att and e.porteurs and e.porteurs[att] then
		local sub = n.SubAttachments and n.SubAttachments[1]
		if sub and sub.Installed then return sub.Installed, att end


		return att
	end
	return att
end


function A.PiecePosee(m, e)
	local att = A.Posee(m, e)
	if not att then return nil end
	for _, p in ipairs(e.pieces) do
		if p.att == att then return p end
	end
	return nil, att
end


function A.Retirable(m, e)
	local att, porteur = A.Posee(m, e)
	if not att and not porteur then return false end
	return att ~= e.origine
end



local function groupesDe(arme, att, at)

	local el = arme.AttachmentElements
	if not istable(el) then return nil end
	local g = {}
	local function ajouter(nom)
		local e = el[nom]
		if istable(e) and istable(e.Bodygroups) then
			for _, b in ipairs(e.Bodygroups) do
				if istable(b) and isnumber(b[1]) then g[#g + 1] = { b[1], b[2] or 0 } end
			end
		end
	end
	ajouter(att)
	for _, n in pairs(istable(at.ActivateElements) and at.ActivateElements or {}) do ajouter(n) end
	return #g > 0 and g or nil
end

local function matieresDe(at)
	local t
	for i = 0, 31 do
		local v = at["SubMaterial" .. i]
		if isstring(v) then
			t = t or {}
			t[i] = v
		end
	end
	return t
end


local function clarteDe(matieres)
	local T = KVN_MA_CLARTES
	if not (T and matieres) then return nil end
	local somme, n = 0, 0
	for _, m in pairs(matieres) do
		local c = T[string.lower(string.gsub(m, "\\", "/"))]
		if c then somme, n = somme + c, n + 1 end
	end
	return n > 0 and somme / n or nil
end
A.ClarteDe = clarteDe


local function angleDe(slot, at, sous)
	local a = slot.Ang or ang0
	local r = Angle(a.p, a.y, a.r)
	if sous and sous.Ang then r = r + sous.Ang end
	if at and at.ModelAngleOffset then r = r + at.ModelAngleOffset end
	return r
end

local function specPiece(m, e, slot, att, at, sous)
	if isstring(at.CharmModel) and at.CharmModel ~= "" then

		return { cle = "c:" .. att, format = "piece", genre = "piece", arme = m.arme, modele = at.CharmModel, libre = true, emplacement = e.genre }
	end
	if not isstring(at.Model) then return nil end

	if KVN_MA_BORNES and KVN_MA_BORNES[string.lower(at.Model)] == false then return nil end




	local rep = V.Repere(m.arme)
	local o = rep and rep.os[string.lower(slot.Bone or "")]
	local angle = angleDe(slot, at, sous)
	local a = V.AngleMontee(o and o.ang or (rep and rep.angle) or ang0, angle)
	local cle = string.format("p:%s:%s:%s:%s:%d,%d,%d:%s:%d", string.lower(at.Model), tostring(at.ModelBodygroups or ""), tostring(at.ModelSkin or ""),
		tostring(at.ModelMaterial or ""), math.Round(math.NormalizeAngle(a.p) / 5) * 5, math.Round(math.NormalizeAngle(a.y) / 5) * 5, math.Round(math.NormalizeAngle(a.r) / 5) * 5,
		e.genre, e.loin and -1 or 1)
	return {
		cle = cle, format = "piece", genre = "piece", arme = m.arme,
		modele = at.Model, corps = at.ModelBodygroups, peau = at.ModelSkin, matiere = at.ModelMaterial,
		verre = at.RTScopeSubmatIndex, os = slot.Bone, angle = angle, cote = e.loin and -1 or 1,
		emplacement = e.genre,
	}
end



local function rangDe(at)
	return tonumber(at.KavenSortOrder) or tonumber(at.SortOrder) or 0
end

local function piecesDeSkin(m, e, slot)
	local arme = m.arme
	local Cs = KAVEN and KAVEN.Caisses
	local SS = KAVEN and KAVEN.SkinsService
	local l = {}
	for _, att in ipairs(ARC9.GetAttsForCats(slot.Category or "")) do
		local at = ARC9.GetAttTable(att)
		if at and not at.Hidden and not (slot.RejectAttachments or {})[att] then
			local etat = etatKaven(att, arme)
			local service = SS and isfunction(SS.Unite) and SS.Unite(att)

			local montre = etat ~= "interdit" and (not service or etat == "libre")
			if montre then
				local id = Cs and Cs.IdDe and Cs.IdDe(att)
				local s = id and Cs.Skins and Cs.Skins[id]
				local palier = s and Cs.Palier and Cs.Palier[s.palier]
				local p = {
					att = att, t = at, skin = true, skinId = id, palier = palier,
					nom = (s and s.nom) or nomPiece(att, at),
					verrou = etat ~= "libre", etat = etat ~= "libre" and "skin" or "libre",
					rang = palier and palier.rang or 9,
					matieres = matieresDe(at),
				}
				if p.verrou and Cs and Cs.OuSortir then
					local caisse, libelle, fini, mot, niveau = Cs.OuSortir(att)
					p.caisse, p.ou, p.fini, p.mot, p.niveau = caisse, libelle, fini, mot, niveau
				end
				p.clarte = clarteDe(p.matieres)
				p.vig = { cle = "s:" .. m.classe .. ":" .. att, format = "arme", genre = "arme", arme = arme, matieres = p.matieres, clarte = p.clarte }
				p.icone = at.Icon
				l[#l + 1] = p
			end
		end
	end
	table.sort(l, function(a, b)
		if a.verrou ~= b.verrou then return not a.verrou end
		if a.rang ~= b.rang then return a.rang < b.rang end
		return a.nom < b.nom
	end)
	return l
end

local function ajouterPiece(m, e, slot, l, vus, att, via, sous)
	if vus[att] then return end
	local at = ARC9.GetAttTable(att)
	if not at or at.Hidden then return end
	if (slot.RejectAttachments or {})[att] then return end
	if at.AdminOnly and not LocalPlayer():IsAdmin() then return end

	if istable(at.Attachments) and #at.Attachments > 0 and not at.Model then return end
	local etat, quoi = etatKaven(att, m.arme)
	if etat == "interdit" then return end
	vus[att] = true
	local p = { att = att, via = via, t = at, nom = nomPiece(att, at), rang = rangDe(at) + (via and 1000 or 0), etat = "libre" }

	p.nomLong = (ARC9.GetPhraseForAtt and ARC9:GetPhraseForAtt(att, "PrintName")) or at.PrintName
	local el = M.EliteParId[att]
	if etat == "kristaux" then
		local VS = KAVEN and KAVEN.Viseurs
		p.etat, p.verrou, p.elite = "kristaux", true, el or { id = att, nom = p.nom, article = quoi and quoi.article, prix = 0 }
		p.prix = (VS and VS.Prix and quoi and VS.Prix(quoi)) or (el and el.prix) or 0
	elseif etat ~= "libre" then

		vus[att] = nil
		return
	elseif el then
		p.elite = el
	end


	if e.genre == "chargeur" and not M.Noms[att] and isstring(p.nomLong) then
		local n = string.match(p.nomLong, "(%d+)%s*coups") or string.match(p.nomLong, "(%d+)%s*cartouches") or string.match(p.nomLong, "(%d+)%s*balles")
			or string.match(p.nomLong, "(%d+)%-[Rr]ound")
		if n then
			local bas = string.lower(p.nomLong)
			if string.find(bas, "tube", 1, true) then
				p.nom = "Tube " .. n .. " coups"
			elseif string.find(bas, "boîte", 1, true) or string.find(bas, "boite", 1, true) or string.find(bas, "box", 1, true) then
				p.nom = "Boîte " .. n .. " coups"
			elseif string.find(bas, "tambour", 1, true) or string.find(bas, "drum", 1, true) then
				p.nom = "Tambour " .. n
			else
				p.nom = n .. " balles"
			end
		end
	end
	p.mention = M.Mention(e.genre, at)
	p.vig = specPiece(m, e, slot, att, at, sous)
	if not p.vig then
		local g = groupesDe(m.arme, att, at)
		if g then
			p.groupes = g



			local forme = false
			for _, b in ipairs(g) do
				if V.BornesChoix(m.arme.ViewModel, b[1], b[2] or 0) then forme = true end
			end
			if forme then
				p.vig = { cle = "g:" .. m.classe .. ":" .. e.i .. ":" .. att, format = "piece", genre = "arme", arme = m.arme,
					groupes = g, seul = true, emplacement = e.genre }
			end
		end
	end
	p.icone = at.Icon

	if e.image then p.image, p.vig = true, nil end
	l[#l + 1] = p
end




local function piecesDe(m, e, slot)
	if e.genre == "skin" then return piecesDeSkin(m, e, slot) end
	local arme = m.arme
	local l, vus = {}, {}
	local porteursVus = {}
	for _, att in ipairs(ARC9.GetAttsForCats(slot.Category or "")) do
		local at = ARC9.GetAttTable(att)
		if at and estPorteur(att, at) and not at.Hidden and etatKaven(att, arme) ~= "interdit" then
			porteursVus[#porteursVus + 1] = att
		else
			ajouterPiece(m, e, slot, l, vus, att)
		end
	end

	table.sort(porteursVus)
	e.porteurs = {}
	for _, por in ipairs(porteursVus) do
		e.porteurs[por] = true
		local pat = ARC9.GetAttTable(por)
		local sous = pat.Attachments[1]
		if sous then
			for _, att in ipairs(ARC9.GetAttsForCats(sous.Category or "")) do
				ajouterPiece(m, e, slot, l, vus, att, por, sous)
			end
		end
	end


	local nu = slot.Installed
	if nu and e.porteurs[nu] and not (slot.SubAttachments and slot.SubAttachments[1] and slot.SubAttachments[1].Installed) then
		ajouterPiece(m, e, slot, l, vus, nu)
	end
	table.sort(l, function(a, b)
		if a.rang ~= b.rang then return a.rang < b.rang end
		return a.nom < b.nom
	end)
	return l
end




local function fantomeDe(m, e)
	if e.genre == "skin" then
		return { cle = "sil:arme:" .. m.classe, format = "arme", genre = "arme", arme = m.arme, silhouette = true }
	end
	local choisie
	for _, p in ipairs(e.pieces) do
		if p.vig and not p.image then
			choisie = choisie or p
			if e.genre == "bouche" and p.t and p.t.Silencer == true then
				choisie = p
				break
			end
		end
	end
	if not choisie then return nil end
	local spec = {}
	for k, v in pairs(choisie.vig) do spec[k] = v end
	spec.cle = "sil:" .. tostring(choisie.vig.cle)
	spec.silhouette = true
	return spec
end



function A.Modele(arme)
	local classe = arme:GetClass()
	local stocke = weapons.GetStored(classe) or {}
	local m = { arme = arme, classe = classe, emps = {}, autres = {}, tous = {}, origines = {}, nom = stocke.PrintName or arme.PrintName or classe }

	m.nom = string.Trim((string.gsub(tostring(m.nom), "%s*|.*$", "")))
	local classeArme = tostring(stocke.Class or arme.Class or "")
	m.pistolet = string.find(string.lower(arme.ViewModel or ""), "c_pist_", 1, true) ~= nil or string.find(string.lower(classeArme), "pist", 1, true) ~= nil
	local parGenre = {}
	for i, slot in ipairs(arme.Attachments or {}) do
		local so = istable(stocke.Attachments) and stocke.Attachments[i] or {}
		m.origines[i] = (isstring(so.Installed) and so.Installed) or (isstring(slot.Integral) and slot.Integral) or nil
		local cs = cats(slot.Category)
		local genre = M.GenreDe(cs)
		local g = genre and M.GenreParId[genre]
		if g and not g.cache and not slot.Hidden then
			local e = { i = i, genre = genre, cats = cs, autres = g.autres == true, image = g.image == true }
			e.nom = g.nom or slot.PrintName or "?"
			e.origine = m.origines[i]

			e.loin = slot.Pos ~= nil and slot.Pos.x < -0.3
			e.pieces = piecesDe(m, e, slot)

			if #e.pieces > 0 then
				parGenre[genre] = (parGenre[genre] or 0) + 1
				e.rang = parGenre[genre]
				e.id = genre .. (e.rang > 1 and tostring(e.rang) or "")
				m.tous[#m.tous + 1] = e
			end
		end
	end




	local fournis = {}
	local function fournir(x)
		if isstring(x) then
			fournis[x] = true
		elseif istable(x) then
			for _, y in pairs(x) do
				if isstring(y) then fournis[y] = true end
			end
		end
	end
	fournir(arme.DefaultElements)
	for _, slot in ipairs(arme.Attachments or {}) do
		fournir(slot.UnInstalledElements)
		if slot.Installed then
			fournir(slot.Installed)
			fournir(slot.InstalledElements)
			local at = ARC9.GetAttTable(slot.Installed)
			if at then fournir(at.ActivateElements) end
		end
	end
	for _, e in ipairs(m.tous) do
		fournir(arme.Attachments[e.i].InstalledElements)
		for _, p in ipairs(e.pieces) do
			fournir(p.att)
			fournir(p.via)
			if p.t then fournir(p.t.ActivateElements) end
		end
	end
	for k = #m.tous, 1, -1 do
		local e = m.tous[k]
		for i = #e.pieces, 1, -1 do
			local demande = e.pieces[i].t and e.pieces[i].t.RequireElements
			if istable(demande) and #demande > 0 then

				local possible = false
				for _, groupe in ipairs(demande) do
					local tout = true
					for _, el in ipairs(istable(groupe) and groupe or { groupe }) do
						if not fournis[el] then tout = false end
					end
					if tout then possible = true end
				end
				if not possible then table.remove(e.pieces, i) end
			end
		end
		if #e.pieces == 0 then table.remove(m.tous, k) end
	end


	m.parSlot = {}
	for _, e in ipairs(m.tous) do
		e.nomBase = e.nom
		m.parSlot[e.i] = e
	end
	table.sort(m.tous, function(a, b)
		local ra, rb = M.GenreRang[a.genre] or 99, M.GenreRang[b.genre] or 99
		if ra ~= rb then return ra < rb end
		return a.i < b.i
	end)
	for _, e in ipairs(m.tous) do
		local l = e.autres and m.autres or m.emps
		l[#l + 1] = e
		if not e.autres then e.fantome = fantomeDe(m, e) end
	end

	for _, e in ipairs(m.tous) do
		local slot = arme.Attachments[e.i]
		local ex = {}
		for _, el in ipairs(istable(slot.ExcludeElements) and slot.ExcludeElements or {}) do if isstring(el) then ex[el] = true end end
		if next(ex) then
			e.exclus = {}
			for j, s2 in ipairs(arme.Attachments) do
				if j ~= e.i then
					local touche = false
					for _, c in ipairs(cats(s2.Category)) do if ex[c] then touche = true end end
					for _, el in ipairs(istable(s2.InstalledElements) and s2.InstalledElements or {}) do if isstring(el) and ex[el] then touche = true end end
					if touche then e.exclus[#e.exclus + 1] = j end
				end
			end
		end
	end
	A.Rafraichir(m)
	return m
end








local function caseFermee(m, e)
	local arme = m.arme
	local slot = arme.Attachments[e.i]
	if not slot or slot.Installed then return false end
	local ok, bloque = pcall(arme.GetSlotBlocked, arme, slot)
	if not ok or not bloque then return false end
	local ok2, eles = pcall(arme.GetElements, arme)
	if not ok2 or not istable(eles) then return false end
	local function liste(g) return istable(g) and g or { g } end

	for _, groupe in ipairs(istable(slot.RequireElements) and slot.RequireElements or {}) do
		for _, el in ipairs(liste(groupe)) do
			if not eles[el] then return true end
		end
	end

	local sansCase = {}
	for _, j in ipairs(e.exclus or {}) do
		local s2 = arme.Attachments[j]
		if s2 and s2.Installed and not (m.parSlot and m.parSlot[j]) then
			for _, c in ipairs(cats(s2.Category)) do sansCase[c] = true end
			for _, el in ipairs(istable(s2.InstalledElements) and s2.InstalledElements or {}) do sansCase[el] = true end
		end
	end
	for _, groupe in ipairs(istable(slot.ExcludeElements) and slot.ExcludeElements or {}) do
		local tous, resoluble = true, false
		for _, el in ipairs(liste(groupe)) do
			if not eles[el] then tous = false end
			if sansCase[el] then resoluble = true end
		end
		if tous and not resoluble then return true end
	end
	return false
end



local function ceQuIlFaut(m, p, elements)
	local demande = p.t and p.t.RequireElements
	if not (istable(demande) and #demande > 0 and istable(elements)) then return nil end
	local function liste(g) return istable(g) and g or { g } end
	for _, groupe in ipairs(demande) do
		local tout = true
		for _, el in ipairs(liste(groupe)) do
			if not elements[el] then tout = false end
		end

		if tout then return nil end
	end
	for _, groupe in ipairs(demande) do
		for _, el in ipairs(liste(groupe)) do
			if not elements[el] then
				for _, e2 in ipairs(m.tous) do
					for _, q in ipairs(e2.pieces) do
						local active = q.t and q.t.ActivateElements
						if q ~= p and (q.att == el or (istable(active) and contient(active, el))) then
							return "Il faut d'abord : " .. tostring(q.nom) .. " (" .. tostring(e2.nomBase or e2.nom) .. ")"
						end
					end
				end
			end
		end
	end
	return "Il faut d'abord une autre pièce"
end

function A.Rafraichir(m)
	local arme = m.arme
	if not IsValid(arme) or m.vrai then return end
	local okEl, elements = pcall(arme.GetElements, arme)
	if not okEl then elements = nil end

	local compte, rang = {}, {}
	for _, e in ipairs(m.tous) do
		e.ferme = caseFermee(m, e)
		if not e.ferme then compte[e.genre] = (compte[e.genre] or 0) + 1 end
	end
	for _, e in ipairs(m.tous) do
		if not e.ferme and (compte[e.genre] or 0) > 1 then
			rang[e.genre] = (rang[e.genre] or 0) + 1
			e.nom = e.nomBase .. " " .. rang[e.genre]
		else
			e.nom = e.nomBase or e.nom
		end
	end
	m.casesVersion = (m.casesVersion or 0) + 1
	for _, e in ipairs(m.tous) do
		local slot = arme.Attachments[e.i]
		local pose = A.Posee(m, e)

		local conflit = false
		for _, j in ipairs(e.exclus or {}) do
			local n = arme.Attachments[j]
			if n and n.Installed and n.Installed ~= (m.origines and m.origines[j]) then conflit = true end
		end
		for _, p in ipairs(e.pieces) do
			p.bloque, p.demande = nil, nil
			if not conflit and p.att and not p.via and not p.verrou and p.att ~= pose and slot and slot.Address then
				local ok, peut = pcall(arme.CanAttach, arme, slot.Address, p.att, slot, true)
				if ok and peut == false then
					p.bloque = true
					p.demande = ceQuIlFaut(m, p, elements)
				end
			end
		end
	end
	m.stats = nil
end







local function poserLocal(arme, t, complet)
	local P = M.Profil
	local t0 = P and SysTime()
	arme:DoInvalidateCache()
	arme:BuildSubAttachments(table.Copy(t))
	arme:DoInvalidateCache()
	local t1 = P and SysTime()
	local t2 = t1
	if R["apercu.wm"] == 0 and not complet then

		arme:SetupModel(false)
	else
		arme:KillModel()
		arme:SetupModel(true)
		t2 = P and SysTime()
		arme:SetupModel(false)
	end
	if arme.CheckPPs then arme:CheckPPs() end
	M.Refaites = (M.Refaites or 0) + 1
	if P then

		local t3 = SysTime()
		P.n, P.somme, P.pire = P.n + 1, P.somme + (t3 - t0), math.max(P.pire, t3 - t0)
		P.arbre, P.wm, P.vm = P.arbre + (t1 - t0), P.wm + (t2 - t1), P.vm + (t3 - t2)
	end
end


local function noter(m, quoi)
	local j = m.journal or {}
	m.journal = j
	j[#j + 1] = string.format("%.2f %s", RealTime() - (m.t0 or 0), quoi)
	if #j > 80 then table.remove(j, 1) end
end
A.Noter = noter


function A.AnnulerApercu(m)
	m.apercuSkin = nil
	if m.vrai and IsValid(m.arme) then

		poserLocal(m.arme, m.vrai, true)
		m.dernierRebuild = RealTime()
		noter(m, "posee")
	end
	m.vrai, m.apercu = nil, nil
	m.stats = nil
end



function A.Apercu(m, e, p)
	local arme = m.arme
	if not IsValid(arme) then return end
	local cle = e.id .. ":" .. tostring(p.att)
	if m.apercu == cle then return end
	if e.genre == "skin" then


		if m.vrai then A.AnnulerApercu(m) end
		local pose = A.Posee(m, e)
		if p.att == pose then m.apercuSkin = nil else m.apercuSkin = { att = p.att, matieres = p.matieres, e = e, p = p } end
		m.apercu = cle
		m.stats = nil
		noter(m, cle)
		return
	end
	m.apercuSkin = nil
	local pose = A.Posee(m, e)
	if p.att == pose then

		if m.vrai then A.AnnulerApercu(m) end
		m.apercu = cle
		return
	end
	m.vrai = m.vrai or arbre(arme)
	local t = table.Copy(m.vrai)
	modifier(m, t, e, p)
	poserLocal(arme, t)
	m.apercu = cle
	m.dernierRebuild = RealTime()
	m.stats = nil
	noter(m, cle)
end
A.PAS = 0.12







function A.Poser(m, e, p)
	local arme = m.arme
	if not IsValid(arme) then return end
	local t = table.Copy(m.vrai or arbre(arme))
	m.vrai, m.apercu, m.apercuSkin = nil, nil, nil
	modifier(m, t, e, p)
	arme:DoInvalidateCache()
	arme:BuildSubAttachments(t)
	arme:DoInvalidateCache()
	arme:PostModify()
	m.apercu = e.id .. ":" .. tostring(p and p.att)
	m.dernierRebuild = RealTime()
	m.stats = nil
	m.envoye = RealTime()
	m.arbreVersion = (m.arbreVersion or 0) + 1
	noter(m, (p and "POSE " or "RETIRE ") .. e.id .. ":" .. tostring(p and p.att))
	A.Rafraichir(m)
end










local function dossierPrereglages(arme)
	return (ARC9.PresetPath or "arc9_presets/") .. arme:GetPresetBase()
end



function A.Prereglages(m)
	local arme = m.arme
	local l = {}
	if not (IsValid(arme) and isfunction(arme.GetPresets)) then return l end
	local ok, fichiers = pcall(arme.GetPresets, arme)
	if not ok or not istable(fichiers) then return l end
	local dossier = dossierPrereglages(arme) .. "/"
	local function ajouter(f, defaut)
		local texte = file.Read(dossier .. f .. ".txt", "DATA")
		if not isstring(texte) or texte == "" then return end
		local nom, code = f, texte
		if string.sub(texte, 1, 5) == "name=" then
			local fin = string.find(texte, "\n", 1, true)
			nom = string.sub(texte, 6, fin and fin - 1 or -1)
			code = fin and string.sub(texte, fin + 1) or ""
		end
		nom = string.Trim(nom)

		if nom == "ignore" then return end
		l[#l + 1] = { fichier = f, nom = defaut and "Par défaut" or nom, code = string.Trim(code), defaut = defaut, perso = not defaut and tonumber(f) ~= nil }
	end
	ajouter("default", true)
	table.sort(fichiers)
	for _, f in ipairs(fichiers) do
		if f ~= "autosave" and f ~= "default" then ajouter(f, false) end
	end
	return l
end



local function arbreDePrereglage(m, pr)
	if pr.arbre ~= nil then return pr.arbre or nil end
	local arme = m.arme
	local ok, t = pcall(arme.ImportPresetCode, arme, pr.code)
	if not ok or not istable(t) then
		pr.arbre = false
		return nil
	end
	local function nettoyer(n)
		if not istable(n) then return { SubAttachments = {} } end
		local att = n.Installed
		local at = isstring(att) and ARC9.GetAttTable(att)
		if not at then return { SubAttachments = {} } end
		local etat = etatKaven(att, arme)
		local skin = string.sub(att, 1, 15) == "moka_csgo_skin_"
		if etat == "interdit" or (etat ~= "libre" and not skin) then return { SubAttachments = {} } end
		local r = { Installed = att, ToggleNum = n.ToggleNum, SubAttachments = {} }
		local porte = false
		for k = 1, #(at.Attachments or {}) do
			r.SubAttachments[k] = nettoyer(n.SubAttachments and n.SubAttachments[k])
			if r.SubAttachments[k].Installed then porte = true end
		end

		if not porte and estPorteur(att, at) then return { SubAttachments = {} } end
		return r
	end
	local a = {}
	local n = 0
	for i = 1, #(arme.Attachments or {}) do
		a[i] = nettoyer(t[i])

		if a[i].Installed and string.sub(a[i].Installed, 1, 15) ~= "moka_csgo_skin_" then n = n + 1 end
	end
	pr.arbre, pr.nombre = a, n
	return a
end
A.ArbreDePrereglage = arbreDePrereglage





local function skinGarde(m, noeud)
	local sien = istable(noeud) and noeud.Installed or nil
	if sien and etatKaven(sien, m.arme) == "libre" then return nil end
	for _, e in ipairs(m.emps or {}) do
		if e.genre == "skin" then return e, A.Posee(m, e) end
	end
	return nil
end



local function arbreAvecSkin(m, pr)
	local t = arbreDePrereglage(m, pr)
	if not t then return nil end
	local a = table.Copy(t)
	for _, e in ipairs(m.emps or {}) do
		if e.genre == "skin" and a[e.i] then
			local es, actuel = skinGarde(m, a[e.i])
			if es then a[e.i] = { Installed = actuel or nil, ToggleNum = 1, SubAttachments = {} } end
		end
	end
	return a
end
A.ArbreAvecSkin = arbreAvecSkin


function A.PrereglageApercu(m, pr)
	local arme = m.arme
	if not IsValid(arme) then return end
	local cle = "pre:" .. pr.fichier
	if m.apercu == cle then return end

	local t = arbreAvecSkin(m, pr)
	if not t then return end
	m.apercuSkin = nil
	m.vrai = m.vrai or arbre(arme)
	poserLocal(arme, t)
	m.apercu = cle
	m.dernierRebuild = RealTime()
	m.stats = nil
	noter(m, cle)
end



function A.PrereglagePoser(m, pr)
	local arme = m.arme
	if not IsValid(arme) then return false end



	local okT, tbl = pcall(arme.ImportPresetCode, arme, pr.code)
	if okT and istable(tbl) and isfunction(arme.LoadPresetFromTable) then
		for i = 1, #(arme.Attachments or {}) do
			if not istable(tbl[i]) then tbl[i] = { SubAttachments = {} } end
		end
		for _, e in ipairs(m.emps or {}) do
			if e.genre == "skin" then
				local es, actuel = skinGarde(m, tbl[e.i])
				if es then tbl[e.i] = { Installed = actuel or nil, ToggleNum = 1, SubAttachments = {} } end
			end
		end

		for i = 1, #(arme.Attachments or {}) do
			local att = tbl[i].Installed
			local at = isstring(att) and ARC9.GetAttTable(att)
			if at and estPorteur(att, at) then
				local porte = false
				for _, sous in pairs(istable(tbl[i].SubAttachments) and tbl[i].SubAttachments or {}) do
					if istable(sous) and sous.Installed then porte = true end
				end
				if not porte then tbl[i] = { SubAttachments = {} } end
			end
		end
	else
		tbl = nil
	end

	m.vrai, m.apercu, m.apercuSkin = nil, nil, nil
	local ok, err
	if tbl then ok, err = pcall(arme.LoadPresetFromTable, arme, tbl) else ok, err = pcall(arme.LoadPreset, arme, pr.fichier) end
	if not ok then
		M.ErreurMenu = "pre-reglage : " .. tostring(err)
		return false
	end
	arme:DoInvalidateCache()
	arme:KillModel()
	arme:SetupModel(true)
	arme:SetupModel(false)
	m.apercu = "pre:" .. pr.fichier
	m.dernierRebuild = RealTime()
	m.stats = nil
	m.envoye = RealTime()
	m.arbreVersion = (m.arbreVersion or 0) + 1
	noter(m, "PREREGLAGE " .. pr.fichier)
	A.Rafraichir(m)
	return true
end



function A.PrereglageEnregistrer(m, nom)
	local arme = m.arme
	if not (IsValid(arme) and isfunction(arme.GeneratePresetExportCode)) then return nil end
	A.AnnulerApercu(m)
	local ok, code = pcall(arme.GeneratePresetExportCode, arme)
	if not ok or not isstring(code) or code == "" then return nil end
	local dossier = dossierPrereglages(arme)
	if not nom or nom == "" then
		local plus = 0
		for _, pr in ipairs(A.Prereglages(m)) do
			local n = tonumber(string.match(pr.nom, "^Config (%d+)$"))
			if n and n > plus then plus = n end
		end
		nom = "Config " .. (plus + 1)
	end
	nom = string.sub((string.gsub(nom, "[\r\n]", " ")), 1, 40)
	file.CreateDir(dossier)
	local f = os.time()
	while file.Exists(dossier .. "/" .. f .. ".txt", "DATA") do f = f + 1 end
	file.Write(dossier .. "/" .. f .. ".txt", "name=" .. nom .. "\n" .. code)
	if not file.Exists(dossier .. "/" .. f .. ".txt", "DATA") then return nil end
	noter(m, "ENREGISTRE " .. nom)
	return tostring(f), nom
end


function A.PrereglageSupprimer(m, pr)
	local arme = m.arme
	if not (IsValid(arme) and pr and pr.perso and isfunction(arme.DeletePreset)) then return false end
	local ok = pcall(arme.DeletePreset, arme, pr.fichier)
	noter(m, "SUPPRIME " .. tostring(pr.nom))
	return ok
end








local function noeudDeLaPiece(t, e)
	local n = t and t[e.i]
	if not (n and n.Installed) then return nil end
	if e.porteurs and e.porteurs[n.Installed] then
		local sous = n.SubAttachments and n.SubAttachments[1]
		if sous and sous.Installed then return sous end
	end
	return n
end




local function nomDuMode(ts, i)
	local md = ts[i]
	if not istable(md) then return "Mode " .. i end
	local lasers, lampes = 0, 0
	for _, autre in ipairs(ts) do
		if istable(autre) then
			if autre.Laser and not autre.Flashlight then lasers = lasers + 1 end
			if autre.Flashlight then lampes = lampes + 1 end
		end
	end
	if lasers > 0 or lampes > 0 then
		if md.Laser and md.Flashlight then return "Laser + lampe" end
		if md.Flashlight then return "Lampe" end
		if md.Laser then
			local c = md.LaserColor
			if lasers > 1 and c then
				if c.r > 180 and c.g < 110 and c.b < 110 then return "Laser rouge" end
				if c.g > 180 and c.r < 110 and c.b < 110 then return "Laser vert" end
				if c.b > 180 and c.r < 110 and c.g < 110 then return "Laser bleu" end
			end
			return "Laser"
		end
		return "Éteint"
	end
	local nom = md.PrintName
	if isstring(nom) and ARC9.GetPhrase then nom = ARC9:GetPhrase(nom) or nom end
	if not isstring(nom) or nom == "" then return "Mode " .. i end

	if #nom >= 5 and not string.find(nom, "%l") then nom = string.sub(nom, 1, 1) .. string.lower(string.sub(nom, 2)) end
	return nom
end


function A.Modes(m, e)
	local n = noeudDeLaPiece(m.vrai or m.arme.Attachments, e)
	local at = n and ARC9.GetAttTable(n.Installed)
	local ts = at and at.ToggleStats
	if not (istable(ts) and #ts > 1) then return nil end
	local i = math.Clamp(math.floor(tonumber(n.ToggleNum) or 1), 1, #ts)
	return { n = #ts, i = i, nom = nomDuMode(ts, i) }
end


function A.ModeSuivant(m, e)
	local arme = m.arme
	if not IsValid(arme) then return false end
	local t = table.Copy(m.vrai or arbre(arme))
	local n = noeudDeLaPiece(t, e)
	local at = n and ARC9.GetAttTable(n.Installed)
	local ts = at and at.ToggleStats
	if not (istable(ts) and #ts > 1) then return false end
	n.ToggleNum = (math.Clamp(math.floor(tonumber(n.ToggleNum) or 1), 1, #ts) % #ts) + 1
	m.vrai, m.apercu, m.apercuSkin = nil, nil, nil
	arme:DoInvalidateCache()
	arme:BuildSubAttachments(t)
	arme:DoInvalidateCache()
	arme:PostModify()
	m.dernierRebuild = RealTime()
	m.stats = nil
	m.envoye = RealTime()
	m.arbreVersion = (m.arbreVersion or 0) + 1
	noter(m, "MODE " .. e.id .. ":" .. tostring(n.Installed) .. " -> " .. tostring(n.ToggleNum))
	return true
end


function A.RetourServeur(m)
	m.vrai, m.apercu = nil, nil
	m.dernierRebuild = RealTime()
	m.stats = nil
	m.arbreVersion = (m.arbreVersion or 0) + 1
	A.Rafraichir(m)
end











A.Lignes = M.Lignes








M.Reglages({
	["max.actif"] = 1,
	["max.budget"] = 2,
})
M.MaxCache = M.MaxCache or {}


local function casesDuMax(m)
	local l = {}
	for _, e in ipairs(m.tous) do
		if e.genre ~= "skin" and not e.image and e.genre ~= "breloque" then l[#l + 1] = e end
	end
	return l
end

local function cleDuMax(m)
	local n = 0
	for _, e in ipairs(casesDuMax(m)) do n = n + #e.pieces * 31 + e.i end
	return m.classe .. "|" .. n
end



function A.Max(m)
	if m.max == nil and not m.maxCherche then

		m.maxCherche = true
		local garde = M.MaxCache[cleDuMax(m)]
		if garde and not garde.echec then m.max = garde end
	end
	return m.max
end



function A.MaxAvancer(m, budget)
	local arme = m.arme
	if m.max or m.maxEchec then return true end
	if not (IsValid(arme) and M.Max and isfunction(M.Max.Calculer)) then return true end
	local cle = cleDuMax(m)
	local garde = M.MaxCache[cle]
	if garde then
		if garde.echec then m.maxEchec = garde.echec else m.max = garde end
		return true
	end
	local tr = m.maxTravail
	if not tr then
		local cases, origines = casesDuMax(m), m.origines
		tr = { debut = 0, budget = 0, depart = SysTime(), tranches = 0 }
		tr.co = coroutine.create(function()

			return M.Max.Calculer(arme, cases, origines, function()
				if SysTime() - tr.debut > tr.budget then coroutine.yield() end
			end)
		end)
		m.maxTravail = tr
	end


	local avant = M.Max.Garder(arme)
	tr.debut, tr.budget, tr.tranches = SysTime(), budget, tr.tranches + 1
	local ok, res = coroutine.resume(tr.co)
	pcall(M.Max.Rendre, arme, avant)
	if not ok then

		M.MaxCache[cle] = { echec = tostring(res) }
		m.maxEchec, m.maxTravail = tostring(res), nil
		return true
	end
	if coroutine.status(tr.co) == "dead" then
		if istable(res) then
			res.duree, res.tranches = SysTime() - tr.depart, tr.tranches
			M.MaxCache[cle] = res
			m.max = res
		else
			m.maxEchec = "sans resultat"
		end
		m.maxTravail = nil
		return true
	end
	return false
end



function A.MaxPoser(m, id)
	local arme = m.arme
	local t = m.max and m.max.arbres and m.max.arbres[id]
	if not (IsValid(arme) and t) then return false end
	t = table.Copy(t)
	for _, e in ipairs(m.emps or {}) do
		if e.genre == "skin" and t[e.i] then t[e.i] = { Installed = A.Posee(m, e) or nil, ToggleNum = 1, SubAttachments = {} } end
	end
	m.vrai, m.apercu, m.apercuSkin = nil, nil, nil
	arme:DoInvalidateCache()
	arme:BuildSubAttachments(t)
	arme:DoInvalidateCache()
	arme:PostModify()
	m.dernierRebuild = RealTime()
	m.stats = nil
	m.envoye = RealTime()
	m.arbreVersion = (m.arbreVersion or 0) + 1
	noter(m, "MAX " .. tostring(id))
	A.Rafraichir(m)
	return true
end


hook.Add("Think", "kvn_menu_armes_max", function()
	local menu = M.Menu
	if not (menu and IsValid(menu.panneau)) or menu.fermeture or menu.fermant then return end
	local m = menu.m
	if not m or m.max or m.maxEchec or R["max.actif"] ~= 1 then return end
	if RealTime() - (menu.t0 or 0) < 0.4 then return end
	if LocalPlayer():GetActiveWeapon() ~= m.arme then return end

	local ok, err = pcall(A.MaxAvancer, m, R["max.budget"] / 1000)
	if not ok then m.maxEchec, m.maxTravail = tostring(err), nil end
end)



function A.Barre(d, v, echelle)
	if not v then return 0 end
	local f = math.max(0, v) / (echelle or d.max)
	if d.sens ~= 1 then f = 1 - f end
	return math.Clamp(f, 0.04, 1)
end





function A.Echelle(d, ...)
	local grand = 0
	for k = 1, select("#", ...) do
		local v = select(k, ...)
		if v and v > grand then grand = v end
	end
	return math.max(d.max, grand * 1.08)
end


local function lire(arme) return M.Max.Lire(arme) end



local function bonusDe(att)
	if not att then return 0, true end
	local Cs = KAVEN and KAVEN.Caisses
	local id = Cs and Cs.IdDe and Cs.IdDe(att)
	if id and Cs.Skins and Cs.Skins[id] and Cs.BonusSkin then
		local moi = LocalPlayer()
		local NV = KAVEN.Niveaux
		local a = (Cs.APossede and Cs.APossede(moi, att)) or (NV and NV.SkinPossede and NV.SkinPossede(moi, att)) or false
		return Cs.BonusSkin(id) or 0, a and true or false
	end
	local SS = KAVEN and KAVEN.SkinsService
	if SS and isfunction(SS.Unite) and SS.Unite(att) then
		local a = isfunction(SS.Disponible) and SS.Disponible(LocalPlayer(), att) or false
		return tonumber(SS.BonusDegats) or 0, a and true or false
	end
	return 0, true
end
A.BonusDe = bonusDe

local function skinPose(m)
	for _, e in ipairs(m.emps) do
		if e.genre == "skin" then return (A.Posee(m, e)), e end
	end
	return nil
end



function A.Stats(m)
	if m.stats then return m.stats end
	local arme = m.arme
	local st = { }
	st.vu = lire(arme)
	if m.vrai then

		st.reel = m.statsReel or st.vu
	else
		st.reel = st.vu
		m.statsReel = st.vu
	end
	local att, e = skinPose(m)
	st.bonus, st.bonusALui = bonusDe(att)
	if not st.bonusALui then st.bonus = 0 end
	if m.apercuSkin then
		st.bonusVu, st.bonusVuALui = bonusDe(m.apercuSkin.att or nil)
		st.skinVu = m.apercuSkin.p
	else
		st.bonusVu, st.bonusVuALui = st.bonus, true
	end
	m.stats = st
	return st
end


function A.SkinMontre(m)
	if m.apercuSkin then return m.apercuSkin.p end
	local att, e = skinPose(m)
	if not (att and e) then return nil end
	for _, p in ipairs(e.pieces) do if p.att == att then return p end end
	return nil
end





function A.PointsEcran(m)
	local arme = m.arme
	local res = {}
	local ok = pcall(function()
		cam.Start3D(nil, nil, arme:WidescreenFix(arme:GetViewModelFOV()))
		for i, slot in ipairs(arme.Attachments or {}) do
			if slot.Pos and slot.Bone then
				local p = arme:GetAttachmentPos(slot, false, false, true)
				if p then
					local e = p:ToScreen()
					if e.visible ~= false then res[i] = { x = e.x, y = e.y } end
				end
			end
		end
		cam.End3D()
	end)
	if not ok then return {} end
	return res
end











local function repereCamera(m)
	local c = m.camRepere
	if c then return c end
	local arme = m.arme
	local rep = V.Repere(arme)
	if not rep or next(rep.os) == nil then return nil end
	c = { angle = rep.angle, os = rep.os, points = {} }
	for i, slot in ipairs(arme.Attachments or {}) do
		local o = slot.Bone and rep.os[string.lower(slot.Bone)]
		if o and slot.Pos then

			local w = LocalToWorld(Vector(slot.Pos.x, -slot.Pos.y, slot.Pos.z), ang0, o.pos, o.ang)
			c.points[i] = WorldToLocal(w, ang0, vector_origin, rep.angle)
		end
	end
	m.camRepere = c
	return c
end

local function focale(arme)
	local fov = arme:WidescreenFix(arme:GetViewModelFOV() or 60)
	return (ScrW() / 2) / math.tan(math.rad(fov) / 2)
end







local function placeARC9(arme)
	local cp, ancre
	pcall(function()
		cp = arme:GetProcessedValue("CustomizePos", true)
		ancre = arme:GetProcessedValue("CustomizeRotateAnchor", true)
	end)
	if not isvector(cp) then cp = arme.CustomizePos or Vector(0, 30, 0) end
	if not isvector(ancre) then ancre = arme.CustomizeRotateAnchor or vector_origin end
	return cp, ancre
end



local function poseVitrine(m, c)
	local arme = m.arme
	local rep = repereCamera(m)
	if not rep then return nil end
	local cp, ancre = placeARC9(arme)
	local pos = Vector(cp.y - 15 + c.zoom, -(cp.x + c.x), cp.z + 1.5 - c.y)
	local ang = Angle(rep.angle.p, rep.angle.y, rep.angle.r)
	if c.tour ~= 0 or c.roule ~= 0 or c.penche ~= 0 then
		pos, ang = arme:RotateAroundPoint2(pos, ang, ancre, vector_origin, Angle(c.penche, c.tour, c.roule))
	end
	return pos, ang
end
A.PoseVitrine = poseVitrine



local function projeter(m, pLocal, c)
	local pos, ang = poseVitrine(m, c)
	if not pos then return nil end
	local q = LocalToWorld(pLocal, ang0, pos, ang)
	if q.x <= 1 then return nil end
	local f = focale(m.arme)
	return ScrW() / 2 - q.y / q.x * f, ScrH() / 2 - q.z / q.x * f, q.x, f
end
A.Projeter = projeter

local COINS = { { 1, 2, 3 }, { 4, 2, 3 }, { 1, 5, 3 }, { 4, 5, 3 }, { 1, 2, 6 }, { 4, 2, 6 }, { 1, 5, 6 }, { 4, 5, 6 } }


local function choixPoses(arme, t)
	local choix = {}
	local defaut = arme.DefaultBodygroups
	if isstring(defaut) then
		for i = 1, #defaut do choix[i - 1] = tonumber(string.sub(defaut, i, i)) or 0 end
	end
	local el = istable(arme.AttachmentElements) and arme.AttachmentElements or {}
	local function element(nom)
		local e = el[nom]
		for _, g in ipairs(istable(e) and istable(e.Bodygroups) and e.Bodygroups or {}) do
			if istable(g) and isnumber(g[1]) then choix[g[1]] = g[2] or 0 end
		end
	end
	local function noeud(n, slot)
		local att = n and n.Installed
		if not att then return end
		local at = ARC9.GetAttTable(att)
		if not at then return end
		element(att)
		for _, nom in pairs(istable(at.ActivateElements) and at.ActivateElements or {}) do element(nom) end
		for _, nom in ipairs(slot and istable(slot.InstalledElements) and slot.InstalledElements or {}) do element(nom) end
		for k, sub in ipairs(n.SubAttachments or {}) do noeud(sub, nil) end
	end
	for i, n in ipairs(t or {}) do noeud(n, arme.Attachments[i]) end
	return choix
end








local function boiteDePiece(rep, slot, at, sous, point)
	local B = isstring(at.Model) and KVN_MA_BORNES and KVN_MA_BORNES[string.lower(at.Model)]
	local o = slot and slot.Bone and rep.os[string.lower(slot.Bone)]
	if not (B and B.e and o and slot.Pos) then return end
	local aang = V.AngleMontee(o.ang, angleDe(slot, at, sous))
	local ou = LocalToWorld(Vector(slot.Pos.x, -slot.Pos.y, slot.Pos.z), ang0, o.pos, o.ang)
	local echelle = (tonumber(slot.Scale) or 1) * (tonumber(at.Scale) or 1)
	local mo = at.ModelOffset
	if mo then ou = ou + (aang:Forward() * mo.x + aang:Right() * mo.y + aang:Up() * mo.z) * (tonumber(slot.Scale) or 1) end
	local be = B.e
	for _, c in ipairs(COINS) do point(LocalToWorld(Vector(be[c[1]], be[c[2]], be[c[3]]) * echelle, ang0, ou, aang)) end
end



local function pointsDePiece(m, e, p)
	if p.ptsCam ~= nil then return p.ptsCam or nil end
	p.ptsCam = false
	local arme = m.arme
	local rep = repereCamera(m)
	local slot = arme.Attachments[e.i]
	if not (rep and slot) or e.genre == "skin" then return nil end
	local pts = {}
	local function point(w)
		local v = WorldToLocal(w, ang0, vector_origin, rep.angle)
		pts[#pts + 1] = { v.x, v.y, v.z }
	end

	local groupes = p.vig and p.vig.genre == "arme" and p.vig.groupes
	if groupes then
		local _, nomOs = V.Bornes(arme.ViewModel, nil)
		local osArme = nomOs and rep.os[string.lower(nomOs)]
		for _, g in ipairs(osArme and groupes or {}) do
			local b = isnumber(g[1]) and V.BornesChoix(arme.ViewModel, g[1], g[2] or 0)
			if b then
				for _, c in ipairs(COINS) do point(LocalToWorld(Vector(b[c[1]], b[c[2]], b[c[3]]), ang0, osArme.pos, osArme.ang)) end
			end
		end
	end
	if p.via then
		local vat = ARC9.GetAttTable(p.via)
		if vat then
			boiteDePiece(rep, slot, vat, nil, point)
			if p.t then boiteDePiece(rep, slot, p.t, istable(vat.Attachments) and vat.Attachments[1] or nil, point) end
		end
	elseif p.t then
		boiteDePiece(rep, slot, p.t, nil, point)
	end
	if #pts > 0 then p.ptsCam = pts end
	return p.ptsCam or nil
end

local function etendue(m, nue)
	local arme = m.arme
	local rep = repereCamera(m)
	local pts = {}
	if not rep then return pts end
	local t = arme.Attachments
	local function point(w)
		local v = WorldToLocal(w, ang0, vector_origin, rep.angle)
		pts[#pts + 1] = { v.x, v.y, v.z }
	end
	local choix = choixPoses(arme, not nue and t or nil)
	local _, nomOs = V.Bornes(arme.ViewModel, choix)
	local osArme = nomOs and rep.os[string.lower(nomOs)]
	local T = KVN_MA_BORNES and KVN_MA_BORNES[string.lower(arme.ViewModel or "")]
	if osArme then
		for g = 1, T and #T.g or 0 do
			local b = V.BornesChoix(arme.ViewModel, g - 1, choix[g - 1] or 0)
			if b then
				for _, c in ipairs(COINS) do point(LocalToWorld(Vector(b[c[1]], b[c[2]], b[c[3]]), ang0, osArme.pos, osArme.ang)) end
			end
		end
	end
	if nue then return pts end
	local function piece(slot, at, sous) boiteDePiece(rep, slot, at, sous, point) end
	for i, n in ipairs(t or {}) do
		local slot = arme.Attachments[i]
		local at = n.Installed and ARC9.GetAttTable(n.Installed)
		if at and slot and not slot.Hidden then
			piece(slot, at, nil)
			for k, sub in ipairs(n.SubAttachments or {}) do
				local sat = sub.Installed and ARC9.GetAttTable(sub.Installed)
				if sat then piece(slot, sat, istable(at.Attachments) and at.Attachments[k] or nil) end
			end
		end
	end
	return pts
end












M.Reglages({
	["cadre.reel"] = 1,
	["cadre.marge"] = 14,
})







local function pieceDessinee(mdl)
	return IsValid(mdl) and not mdl.NoDraw and not mdl.IsAnimationProxy and not mdl.charmparent and not mdl.hidden and istable(mdl.slottbl)
		and not mdl:IsEffectActive(EF_BONEMERGE)
end


local function osDe(mdl)
	local slot = mdl.slottbl
	local nom = slot.Bone
	if mdl.Duplicate then
		local d = istable(slot.DuplicateModels) and slot.DuplicateModels[mdl.Duplicate]
		if d and d.Bone then nom = d.Bone end
	end
	return isstring(nom) and nom or nil
end













local function boiteDuModele(mdl)
	local nom = mdl:GetModel()
	local B = isstring(nom) and KVN_MA_BORNES and KVN_MA_BORNES[string.lower(nom)]
	if B == false then return nil, "sans maillage" end
	local be
	if istable(B) and istable(B.g) then
		local defaut, montre = true, false
		for g = 1, #B.g do
			local choix = mdl:GetBodygroup(g - 1) or 0
			if choix ~= 0 then defaut = false end
			if B.g[g][choix + 1] then montre = true end
		end
		if not montre then return nil, "groupes eteints" end
		if not defaut and istable(B.ge) then

			for g = 1, #B.ge do
				local b = B.ge[g][(mdl:GetBodygroup(g - 1) or 0) + 1]
				if b then
					if not be then
						be = { b[1], b[2], b[3], b[4], b[5], b[6] }
					else
						be[1], be[2], be[3] = math.min(be[1], b[1]), math.min(be[2], b[2]), math.min(be[3], b[3])
						be[4], be[5], be[6] = math.max(be[4], b[4]), math.max(be[5], b[5]), math.max(be[6], b[6])
					end
				end
			end
		end
		be = be or B.e
	end
	if not be then

		local mn, mx = mdl:GetModelBounds()
		if not (mn and mx) then return nil, "sans bornes" end
		be = { mn.x, mn.y, mn.z, mx.x, mx.y, mx.z }
	end
	local e = mdl.Scale
	if isvector(e) then return be, e.x, e.y, e.z end
	return be, 1, 1, 1
end




local function mesurerReel(m, arme, vm)
	local rep = repereCamera(m)
	if not rep then return end
	local pts, n, signe = {}, 0, 0
	local ignores
	local function point(w)
		local v = WorldToLocal(w, ang0, vector_origin, rep.angle)
		n = n + 1
		pts[n] = { v.x, v.y, v.z }

		signe = signe + (math.floor(v.x * 4 + 0.5) * 31 + math.floor(v.y * 4 + 0.5) * 17 + math.floor(v.z * 4 + 0.5)) * (n % 89 + 1)
	end

	local T = KVN_MA_BORNES and KVN_MA_BORNES[string.lower(arme.ViewModel or "")]
	local osArme = istable(T) and T.os and rep.os[string.lower(T.os)]
	if osArme then
		for g = 1, #T.g do
			local b = V.BornesChoix(arme.ViewModel, g - 1, vm:GetBodygroup(g - 1) or 0)
			if b then
				for _, c in ipairs(COINS) do point(LocalToWorld(Vector(b[c[1]], b[c[2]], b[c[3]]), ang0, osArme.pos, osArme.ang)) end
			end
		end
	end
	local corps = n


	for _, mdl in ipairs(arme.VModel or {}) do
		if pieceDessinee(mdl) then
			local nomOs = osDe(mdl)
			local o = nomOs and rep.os[string.lower(nomOs)]
			local io = nomOs and vm:LookupBone(nomOs)
			local mo = io and vm:GetBoneMatrix(io)
			if o and mo then
				local be, ex, ey, ez = boiteDuModele(mdl)
				if be then
					local lp, la = WorldToLocal(mdl:GetPos(), mdl:GetAngles(), mo:GetTranslation(), mo:GetAngles())
					local wp, wa = LocalToWorld(lp, la, o.pos, o.ang)
					for _, c in ipairs(COINS) do point(LocalToWorld(Vector(be[c[1]] * ex, be[c[2]] * ey, be[c[3]] * ez), ang0, wp, wa)) end
				else

					ignores = ignores or {}
					ignores[#ignores + 1] = tostring(mdl.slottbl.Installed or mdl:GetModel()) .. " (" .. tostring(ex) .. ")"
				end
			end
		end
	end
	if n == 0 then return end
	local r = m.reel
	if not r or r.signe ~= signe or r.n ~= n then m.reelVersion = (m.reelVersion or 0) + 1 end
	m.reel = { pts = pts, n = n, corps = corps, signe = signe, vm = arme.VModel, image = FrameNumber(), ignores = ignores }
end
A.MesurerReel = mesurerReel




local function boitesAffichees(m)
	local r = m.reel
	if R["cadre.reel"] == 1 and r and r.n > 0 then return r.pts, true end
	return etendue(m, false), false
end








local function poseDe(m, c)
	local arme = m.arme
	local po = m.poseMemo
	if not (po and po.cache == arme.StatCache and po.x == c.x and po.y == c.y and po.zoom == c.zoom and po.tour == c.tour
			and po.roule == c.roule and po.penche == c.penche and po.w == ScrW()) then
		local pos, ang = poseVitrine(m, c)
		if not pos then return nil end

		local av, dr, ha = ang:Forward(), ang:Right(), ang:Up()
		po = { cache = arme.StatCache, x = c.x, y = c.y, zoom = c.zoom, tour = c.tour, roule = c.roule, penche = c.penche, w = ScrW(),
			ox = pos.x, oy = pos.y, oz = pos.z, ax = av.x, ay = av.y, az = av.z, gx = -dr.x, gy = -dr.y, gz = -dr.z,
			hx = ha.x, hy = ha.y, hz = ha.z, f = focale(arme) }
		m.poseMemo = po
	end
	return po
end

local function cadreDe(m, pts, c, interdits)
	local po = poseDe(m, c)
	if not po then return nil end
	local f = po.f
	local W, H = ScrW() / 2, ScrH() / 2
	local ox, oy, oz = po.ox, po.oy, po.oz
	local ax, ay, az, gx, gy, gz, hx, hy, hz = po.ax, po.ay, po.az, po.gx, po.gy, po.gz, po.hx, po.hy, po.hz
	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
	local glisse, glisseBas = 0, 0
	for i = 1, #pts do
		local p = pts[i]
		local qx = ox + ax * p[1] + gx * p[2] + hx * p[3]
		if qx > 1 then
			local x = W - (oy + ay * p[1] + gy * p[2] + hy * p[3]) / qx * f
			local y = H - (oz + az * p[1] + gz * p[2] + hz * p[3]) / qx * f
			if x < x0 then x0 = x end
			if x > x1 then x1 = x end
			if y < y0 then y0 = y end
			if y > y1 then y1 = y end
			if interdits then
				for _, r in ipairs(interdits) do
					if x > r[1] and x < r[3] and y > r[2] and y < r[4] then
						if r[3] - x > glisse then glisse = r[3] - x end
						if r[4] - y > glisseBas then glisseBas = r[4] - y end
					end
				end
			end
		end
	end
	if x0 == math.huge then return nil end
	return x0, y0, x1, y1, glisse, glisseBas
end





local function gestes(m, c)
	local arme = m.arme
	local cp = placeARC9(arme)
	local f = focale(arme)
	local g = {}
	function g.distance() return cp.y - 15 + c.zoom end

	function g.grossir(k) c.zoom = math.Clamp(g.distance() / k - (cp.y - 15), -14, 90) end
	function g.glisser(dx, dy)
		local parPixel = f / math.max(1, g.distance())
		c.x, c.y = c.x + dx / parPixel, c.y + dy / parPixel
	end

	function g.plafonner(pixelsParUnite)
		local dMin = f / math.max(10, pixelsParUnite * ScrH() / 1080)
		if g.distance() < dMin then c.zoom = dMin - (cp.y - 15) end
	end
	return g
end








local function taillePourTenir(m, pts, c, place, zone)
	local po = poseDe(m, c)
	if not po then return 1 end
	local marge = R["cadre.marge"] * ScrH() / 1080

	local X0, X1, Y0, Y1 = zone.x0 + 2, zone.x1 - 2, zone.y0 + 2, place.yBas - 2
	local cx, cy = place.cx, place.cy
	local f = po.f
	local W, H = ScrW() / 2, ScrH() / 2
	local ox, oy, oz = po.ox, po.oy, po.oz
	local ax, ay, az, gx, gy, gz, hx, hy, hz = po.ax, po.ay, po.az, po.gx, po.gy, po.gz, po.hx, po.hy, po.hz
	local interdits = zone.interdits
	local k = math.huge
	for i = 1, #pts - 7, 8 do
		local bx0, by0, bx1, by1 = math.huge, math.huge, -math.huge, -math.huge
		for j = i, i + 7 do
			local p = pts[j]
			local qx = ox + ax * p[1] + gx * p[2] + hx * p[3]
			if qx > 1 then
				local x = W - (oy + ay * p[1] + gy * p[2] + hy * p[3]) / qx * f
				local y = H - (oz + az * p[1] + gz * p[2] + hz * p[3]) / qx * f
				if x < bx0 then bx0 = x end
				if x > bx1 then bx1 = x end
				if y < by0 then by0 = y end
				if y > by1 then by1 = y end
			end
		end
		if bx0 ~= math.huge then

			if cx - bx0 > 1 and cx > X0 then k = math.min(k, (cx - X0) / (cx - bx0)) end
			if bx1 - cx > 1 and cx < X1 then k = math.min(k, (X1 - cx) / (bx1 - cx)) end
			if cy - by0 > 1 and cy > Y0 then k = math.min(k, (cy - Y0) / (cy - by0)) end
			if by1 - cy > 1 and cy < Y1 then k = math.min(k, (Y1 - cy) / (by1 - cy)) end


			if interdits then
				for _, r in ipairs(interdits) do
					if r[3] > r[1] and r[4] > r[2] then
						local rx0, ry0, rx1, ry1 = r[1] - marge, r[2] - marge, r[3] + marge, r[4] + marge
						local kx, ky
						if cx > rx1 then
							if cx - bx0 > 1 then kx = (cx - rx1) / (cx - bx0) end
						elseif cx < rx0 then
							if bx1 - cx > 1 then kx = (rx0 - cx) / (bx1 - cx) end
						else
							kx = 0
						end
						if cy > ry1 then
							if cy - by0 > 1 then ky = (cy - ry1) / (cy - by0) end
						elseif cy < ry0 then
							if by1 - cy > 1 then ky = (ry0 - cy) / (by1 - cy) end
						else
							ky = 0
						end


						if kx and ky and (kx > 0 or ky > 0) then k = math.min(k, math.max(kx, ky)) end
					end
				end
			end
		end
	end
	return k
end













local function placeDeLArmeNue(m, zone, etat)
	local interdit = zone.interdits and zone.interdits[1]
	local bande = etat == "bande"
	local yBas = bande and zone.yBande or zone.yQuai
	local interdit2 = zone.interdits and zone.interdits[2]
	local cle = string.format("%d,%d,%d,%d,%d|%d,%d|%d,%d|%dx%d|%s|%s", zone.cx, zone.x0, zone.x1, zone.y0, yBas,
		interdit and interdit[3] or 0, interdit and interdit[4] or 0, interdit2 and interdit2[1] or 0, interdit2 and interdit2[4] or 0,
		ScrW(), ScrH(), tostring(M.ReglagesVersion), bande and "-" or (tostring(m.arbreVersion) .. "." .. tostring(m.reelVersion)))
	m.places = m.places or {}
	local deja = m.places[etat]
	if deja and deja.cle == cle then return deja end
	local nue = m.ptsNue
	if not nue or #nue == 0 then return nil end
	local debutProfil = M.Profil and SysTime()
	local c = { x = 0, y = 0, zoom = 0, tour = R["cam.tour"], roule = R["cam.roule"], penche = R["cam.penche"] }
	local g = gestes(m, c)
	local lMax = ScrW() * R[bande and "arme.l" or "arme.repos.l"]
	local hMax = ScrH() * R[bande and "arme.h" or "arme.repos.h"]
	local plafond = R[bande and "cam.echelle.max" or "cam.echelle.repos"]
	local cyVoulu = zone.y0 + (yBas - zone.y0) * R[bande and "arme.y" or "arme.repos.y"]
	local function centrer()
		for _ = 1, 2 do
			local x0, y0, x1, y1 = cadreDe(m, nue, c)
			if not x0 then return end
			g.glisser(zone.cx - (x0 + x1) / 2, cyVoulu - (y0 + y1) / 2)
		end
	end

	for _ = 1, 3 do
		local x0, y0, x1, y1 = cadreDe(m, nue, c)
		if not x0 then return nil end
		g.grossir(math.min(lMax / math.max(1, x1 - x0), hMax / math.max(1, y1 - y0)))
		g.plafonner(plafond)
		centrer()
	end

	local liste = { nue }
	if bande then
		for _, e in ipairs(m.tous or {}) do

			if not e.loin then
				for _, p in ipairs(e.pieces) do
					local pts = pointsDePiece(m, e, p)
					if pts then liste[#liste + 1] = pts end
				end
			end
		end
	else
		liste[2] = boitesAffichees(m)
	end


	local function contraintes()
		local descendre, monter = -math.huge, -math.huge
		local haut, bas = math.huge, -math.huge
		for _, pts in ipairs(liste) do
			local x0, y0, x1, y1, sous, sousBas = cadreDe(m, pts, c, zone.interdits)

			if x0 and x0 >= zone.x0 - 1 and x1 <= zone.x1 + 1 then
				descendre = math.max(descendre, zone.y0 - y0)
				if sous and sous > 0 then descendre = math.max(descendre, sousBas) end
				monter = math.max(monter, y1 - yBas)
				haut, bas = math.min(haut, y0), math.max(bas, y1)
			end
		end
		return descendre, monter, math.max(1, bas - haut)
	end
	for _ = 1, 10 do
		local descendre, monter, hauteur = contraintes()
		if descendre == -math.huge or (descendre <= 0.5 and monter <= 0.5) then break end
		if descendre > 0.5 and descendre + monter <= 0 then
			g.glisser(0, descendre + 2)
		elseif monter > 0.5 and descendre + monter <= 0 then
			g.glisser(0, -(monter + 2))
		else

			g.grossir(math.max(0.5, 1 - (descendre + monter + 6) / hauteur))
			centrer()
		end
	end
	local x0, y0, x1, y1 = cadreDe(m, nue, c)
	if not x0 then return nil end
	local place = { cle = cle, cx = (x0 + x1) / 2, cy = (y0 + y1) / 2, l = x1 - x0, h = y1 - y0, yBas = yBas }
	m.places[etat] = place
	if debutProfil and M.Profil then
		M.Profil.placeN, M.Profil.placeSomme = M.Profil.placeN + 1, M.Profil.placeSomme + (SysTime() - debutProfil)
	end
	return place
end





local function cibleCamera(m, e, zone)
	local loin = (e and e.loin and e.genre ~= "skin") and true or false
	local interdit = zone.interdits and zone.interdits[1]
	local etat = zone.etat or "repos"
	local interdit2 = zone.interdits and zone.interdits[2]
	local cle = string.format("%s|%s|%s|%d.%d|%d,%d,%d,%d,%d,%d,%d,%d,%d,%d|%dx%d|%s", etat, loin and "loin" or "-", tostring(m.apercu or ""),
		m.arbreVersion or 0, m.reelVersion or 0, zone.cx, zone.x0, zone.x1, zone.y0, zone.yQuai, zone.yBande, interdit and interdit[3] or 0,
		interdit and interdit[4] or 0, interdit2 and interdit2[1] or 0, interdit2 and interdit2[4] or 0, ScrW(), ScrH(), tostring(M.ReglagesVersion))
	if m.camCle == cle and m.camCible then return m.camCible end
	local rep = repereCamera(m)
	if not rep then return nil end
	local c = { x = 0, y = 0, zoom = 0, tour = R["cam.tour"] + (loin and 180 or 0), roule = R["cam.roule"], penche = R["cam.penche"] }
	local g = gestes(m, c)
	local grossir, glisser = g.grossir, g.glisser

	local nue = m.ptsNue
	if not nue then
		nue = etendue(m, true)
		m.ptsNue = nue
	end
	if #nue == 0 then return nil end
	local place = placeDeLArmeNue(m, zone, etat)
	if not place then return nil end
	local function centrerNue()
		for _ = 1, 2 do
			local x0, y0, x1, y1 = cadreDe(m, nue, c)
			if not x0 then return end
			glisser(place.cx - (x0 + x1) / 2, place.cy - (y0 + y1) / 2)
		end
	end
	for _ = 1, 3 do
		local x0, y0, x1, y1 = cadreDe(m, nue, c)
		if not x0 then return nil end
		grossir(math.min(place.l / math.max(1, x1 - x0), place.h / math.max(1, y1 - y0)))
		centrerNue()
	end





	local tout, mesure = boitesAffichees(m)
	c.mesure = mesure
	if #tout > 0 then





		local bal = R["cam.balance"]
		local function tient()
			local k = taillePourTenir(m, tout, c, place, zone)
			if bal ~= 0 then
				local t0 = c.tour
				c.tour = t0 + bal
				k = math.min(k, taillePourTenir(m, tout, c, place, zone))
				c.tour = t0 - bal
				k = math.min(k, taillePourTenir(m, tout, c, place, zone))
				c.tour = t0
			end
			return k
		end
		local taille = 1
		for _ = 1, 6 do
			local k = math.min(tient(), 1 / taille)
			if math.abs(k - 1) < 0.0015 then break end
			k = math.max(k, 0.25 / taille)
			grossir(k)
			taille = taille * k
			centrerNue()
		end
		c.taille = taille
	end
	local x0, y0, x1, y1 = cadreDe(m, nue, c)
	c.cadre = x0 and { x0, y0, x1, y1 } or nil
	m.camCle, m.camCible = cle, c
	return c
end


function A.CameraVoulue(m, e, util, zone)
	local base = cibleCamera(m, e, zone)
	local c = { x = 0, y = 0, zoom = 0, tour = R["cam.tour"], roule = R["cam.roule"], penche = R["cam.penche"] }
	if base then c.x, c.y, c.zoom, c.tour, c.roule, c.penche = base.x, base.y, base.zoom, base.tour, base.roule, base.penche end
	c.cadre = base and base.cadre or nil
	if util then
		c.tour = c.tour + (util.tour or 0)
		c.roule = c.roule + (util.roule or 0)
		c.zoom = c.zoom + (util.zoom or 0)
	end
	return c
end




local function amortir(actuel, cible, vitesse, temps, dt)
	local omega = 2 / math.max(0.001, temps)
	local x = omega * dt
	local e = 1 / (1 + x + 0.48 * x * x + 0.235 * x * x * x)
	local ecart = actuel - cible
	local t = (vitesse + omega * ecart) * dt
	vitesse = (vitesse - omega * t) * e
	local sortie = cible + (ecart + t) * e

	if (cible - actuel > 0) == (sortie > cible) then return cible, 0 end
	return sortie, vitesse
end



function A.Camera(m, e, util, zone)
	local arme = m.arme
	if R["cam.active"] ~= 1 or not IsValid(arme) then return end
	local v = A.CameraVoulue(m, e, util, zone)
	m.cadre = v.cadre
	local c = m.cam
	if not c then
		c = { x = v.x, y = v.y, zoom = v.zoom, tour = v.tour, roule = v.roule, penche = v.penche }
		m.cam = c
	end



	local cp, ancre = placeARC9(arme)
	local signature = string.format("%.3f %.3f %.3f|%.3f %.3f %.3f", cp.x, cp.y, cp.z, ancre.x, ancre.y, ancre.z)
	if m.camSignature and m.camSignature ~= signature and m.camPose then

		for _ = 1, 2 do
			local p = poseVitrine(m, c)
			if p then
				local d = p - m.camPose
				c.zoom, c.x, c.y = c.zoom - d.x, c.x + d.y, c.y + d.z
			end
		end
	end
	m.camSignature = signature





	local dt = math.min(FrameTime(), 0.1)

	local T = (util and util.enMain) and 0.045 or R["cam.temps"]
	local vit = m.camVit
	if not vit then
		vit = { x = 0, y = 0, zoom = 0, tour = 0, roule = 0, penche = 0, cx = 0, cy = 0 }
		m.camVit = vit
	end

	if m.camImmediat then
		T = 0.0005
		vit.zoom, vit.tour, vit.roule, vit.penche, vit.cx, vit.cy, vit.x, vit.y = 0, 0, 0, 0, 0, 0, 0, 0
	end
	c.zoom, vit.zoom = amortir(c.zoom, v.zoom, vit.zoom, T, dt)
	c.tour, vit.tour = amortir(c.tour, c.tour + math.AngleDifference(v.tour, c.tour), vit.tour, T, dt)
	c.roule, vit.roule = amortir(c.roule, c.roule + math.AngleDifference(v.roule, c.roule), vit.roule, T, dt)
	c.penche, vit.penche = amortir(c.penche, c.penche + math.AngleDifference(v.penche, c.penche), vit.penche, T, dt)
	local nue = m.ptsNue
	if v.cadre and nue and #nue > 0 then
		local vcx, vcy = (v.cadre[1] + v.cadre[3]) / 2, (v.cadre[2] + v.cadre[4]) / 2
		if not c.cx then

			local x0, y0, x1, y1 = cadreDe(m, nue, c)
			c.cx, c.cy = x0 and (x0 + x1) / 2 or vcx, y0 and (y0 + y1) / 2 or vcy
		end
		c.cx, vit.cx = amortir(c.cx, vcx, vit.cx, T, dt)
		c.cy, vit.cy = amortir(c.cy, vcy, vit.cy, T, dt)

		local f = focale(arme)
		for _ = 1, 2 do
			local x0, y0, x1, y1 = cadreDe(m, nue, c)
			if not x0 then break end
			local parPixel = f / math.max(1, cp.y - 15 + c.zoom)
			c.x = c.x + (c.cx - (x0 + x1) / 2) / parPixel
			c.y = c.y + (c.cy - (y0 + y1) / 2) / parPixel
		end
	else

		c.x, vit.x = amortir(c.x, v.x, vit.x, T, dt)
		c.y, vit.y = amortir(c.y, v.y, vit.y, T, dt)
	end
	m.camPose = poseVitrine(m, c)
	local balance = 0

	if R["cam.balance"] ~= 0 and not (util and util.enMain) and not m.camImmediat then
		balance = math.sin((RealTime() - (m.t0 or 0)) * 2 * math.pi / math.max(1, R["cam.balance.periode"])) * R["cam.balance"]
	end
	local secousse = 0
	if m.secousse then
		local t = (RealTime() - m.secousse) / 0.32
		if t >= 1 then m.secousse = nil else secousse = math.sin(t * math.pi) * (1 - t) * 1.6 end
	end

	arme.BottomBarMode = 0
	arme.CustomizePanX = c.x
	arme.CustomizePanY = c.y
	arme.CustomizeZoom = c.zoom - secousse
	arme.CustomizePitch = c.tour + balance
	arme.CustomizeYaw = c.roule
	arme.CustomizeRoll = c.penche
end


function A.Remettre(arme)
	if not IsValid(arme) then return end
	arme.BottomBarMode = 0
	arme.CustomizeDelta = 0
	arme.CustomizePanX, arme.CustomizePanY = 0, 0
	arme.CustomizePitch, arme.CustomizeYaw, arme.CustomizeRoll = 0, 0, 0
	arme.CustomizePitchSmooth, arme.CustomizeYawSmooth, arme.CustomizeRollSmooth = 0, 0, 0
	arme.CustomizeZoom = 0
	if arme.CustomizeHUD and (M.Mes[arme.CustomizeHUD] or not IsValid(arme.CustomizeHUD)) then arme.CustomizeHUD = nil end
	arme.RemovingCustHud = nil
end












function A.PhotoArbre(m, cle, arbreDe)
	local arme = m.arme
	local function monter(a)
		arme:DoInvalidateCache()
		arme:BuildSubAttachments(table.Copy(a))
		arme:DoInvalidateCache()
	end
	local function scene()
		if not (IsValid(arme) and LocalPlayer():GetActiveWeapon() == arme) then error("l'arme n'est plus en main", 0) end
		local t = arbreDe()
		local rep = repereCamera(m)
		if not (istable(t) and rep) then error("arbre ou repere absent", 0) end

		local avant = arbre(arme)
		local camAvant = ARC9.PresetCam
		local sc = {}
		local fini = false
		function sc.finir()
			if fini then return end
			fini = true
			ARC9.PresetCam = camAvant
			if not IsValid(arme) then return end
			pcall(arme.KillModel, arme, true)
			pcall(monter, avant)
		end
		local ok, err = pcall(function()
			monter(t)

			local echelle = (istable(arme.WorldModelOffset) and tonumber(arme.WorldModelOffset.Scale)) or 1
			local pts = {}
			for i, p in ipairs(etendue(m, false)) do
				pts[i] = LocalToWorld(Vector(p[1], p[2], p[3]) * echelle, ang0, vector_origin, rep.angle)
			end
			sc.points = pts

			local matieres
			for _, n in ipairs(t) do
				local at = n.Installed and ARC9.GetAttTable(n.Installed)
				local mm = at and matieresDe(at)
				if mm then matieres = mm end
			end
			sc.clarte = clarteDe(matieres) or V.Clarte(arme.ViewModel)
			arme:SetupModel(true, 0, true)
			local cm = arme.CModel
			if not (istable(cm) and IsValid(cm[1])) then error("ARC9 n'a pas monte le modele", 0) end
			for i, v in pairs(matieres or {}) do cm[1]:SetSubMaterial(i, v) end
			V.CacherOs(cm[1], arme)

			if arme.HasSightsPoseparam then
				cm[1]:SetPoseParameter("sights", 1)
				cm[1]:InvalidateBoneCache()
			end
		end)
		if not ok then
			sc.finir()
			error(err, 0)
		end
		function sc.dessiner(reflets)
			for _, mdl in ipairs(arme.CModel or {}) do
				if IsValid(mdl) then mdl.m_Arc9EnvMapTint = reflets end
			end

			ARC9.PresetCam = true
			arme:DrawCustomModel(true, vector_origin, rep.angle)
			ARC9.PresetCam = camAvant
		end
		function sc.alpha(opaque, invisible)
			for _, mdl in ipairs(arme.CModel or {}) do
				if IsValid(mdl) and not mdl.NoDraw and not mdl.hidden and not mdl.IsAnimationProxy and not mdl.charmparent then
					for i, chemin in ipairs(mdl:GetMaterials() or {}) do
						local mat = Material(chemin)
						local drapeaux = (mat and not mat:IsError() and mat:GetInt("$flags")) or 0

						mdl:SetSubMaterial(i - 1, bit.band(drapeaux, 2097152 + 16384 + 256) ~= 0 and invisible or opaque)
					end
					mdl:DrawModel()
				end
			end
		end
		return sc
	end
	return { cle = cle, genre = "scene", format = "arme", arme = arme, scene = scene }
end








local dernierFond = 0




function A.CorpsDuFond(menu, a0)
	local W, H = ScrW(), ScrH()
	local s = H / 1080
	if R["fond.voile"] > 0 then D.rect(0, 0, W, H, K.nuit, math.floor(R["fond.voile"] * a0)) end
	D.vignette(0, 0, W, H, K.encre, R["fond.vignette"] * a0)

	if R["fond.coin"] > 0 then D.lueur(0, 0, W * 0.9, H * 1.1, K.encre, R["fond.coin"] * a0) end
	if R["fond.haut"] > 0 then D.rampe(0, 0, W, 170 * s, K.encre, R["fond.haut"] * a0, true) end
	local hb = R["fond.bas.h"] * s
	D.rampe(0, H - hb, W, hb, K.encre, math.min(255, R["fond.bas"] * a0))
end

local function dessinerFond(menu, arme)
	if dernierFond == FrameNumber() then return end
	dernierFond = FrameNumber()
	local a0 = math.Clamp((arme.CustomizeDelta or 0), 0, 1)
	if menu.fermeture then a0 = a0 * math.Clamp(1 - (RealTime() - menu.fermeture) / 0.15, 0, 1) end
	if a0 <= 0 then return end

	cam.Start2D()
	local ok, err = pcall(A.CorpsDuFond, menu, a0)
	cam.End2D()
	if not ok then M.ErreurFond = tostring(err) end
end

local function appliquerSkinEssaye(m, arme, vm)
	local ap = m.apercuSkin
	if not ap then return end

	for _, e in ipairs(m.emps) do
		if e.genre == "skin" then
			local pose = A.Posee(m, e)
			local at = pose and ARC9.GetAttTable(pose)
			local mat = at and matieresDe(at)
			for i in pairs(mat or {}) do vm:SetSubMaterial(i, nil) end
		end
	end
	for i, mat in pairs(ap.matieres or {}) do vm:SetSubMaterial(i, mat) end


	local slot = arme.Attachments[ap.e.i]
	local elements = table.Copy(arme:GetElements() or {})
	local marque = istable(slot.InstalledElements) and slot.InstalledElements or {}
	if ap.att then
		for _, n in ipairs(marque) do elements[n] = true end
		hook.Run("ARC9_Hook_ModifyBodygroups", arme, { model = vm, elements = elements })
	else
		for _, n in ipairs(marque) do elements[n] = nil end
		for _, ele in ipairs(arme:GetAttachmentElements() or {}) do
			for _, j in pairs(istable(ele.Bodygroups) and ele.Bodygroups or {}) do
				if istable(j) and isnumber(j[1]) then vm:SetBodygroup(j[1], j[2] or 0) end
			end
		end
		if isfunction(arme.Hook_ModifyBodygroups) then arme.Hook_ModifyBodygroups(arme, { model = vm, elements = elements }) end
	end
end

local lumiere = false
local tonAvant




local function forceVitrine(m, arme)
	local p = A.SkinMontre(m)
	local clarte = (p and p.clarte) or V.Clarte(arme.ViewModel)
	local cible = R["lum.vitrine.force"] * (V.Pose(clarte) ^ math.Clamp(R["lum.vitrine.expo"], 0, 1))
	m.forceLum = m.forceLum and (m.forceLum + (cible - m.forceLum) * math.min(1, FrameTime() * 8)) or cible
	return m.forceLum
end





local function forcePieces(m, arme)
	local cle = tostring(m.arbreVersion) .. "|" .. tostring(m.apercu) .. "|" .. tostring(M.ReglagesVersion)
	if m.forcePiecesCle ~= cle then
		m.forcePiecesCle = cle
		local somme, n = 0, 0
		local function noeud(s)
			local at = s.Installed and ARC9.GetAttTable(s.Installed)
			local c = at and isstring(at.Model) and V.Clarte(at.Model)
			if c then somme, n = somme + math.log(V.Pose(c)), n + 1 end
			for _, sous in ipairs(s.SubAttachments or {}) do noeud(sous) end
		end
		for _, s in ipairs(arme.Attachments or {}) do noeud(s) end
		m.forcePiecesCible = R["lum.vitrine.force"] * (math.exp(n > 0 and somme / n or 0) ^ math.Clamp(R["lum.vitrine.expo"], 0, 1))
	end
	local cible = m.forcePiecesCible
	m.forcePieces = m.forcePieces and (m.forcePieces + (cible - m.forcePieces) * math.min(1, FrameTime() * 8)) or cible
	return m.forcePieces
end

local function eteindre()
	if not lumiere then return end
	lumiere = false
	V.FinEclairer()
	if tonAvant then
		render.SetToneMappingScaleLinear(tonAvant)
		tonAvant = nil
	end
end

hook.Add("PreDrawHUD", "kvn_menu_armes_lumiere", eteindre)
hook.Add("PostRender", "kvn_menu_armes_lumiere", eteindre)







function A.BoitesEcran(m)
	local arme = m.arme
	local vm = IsValid(arme) and arme.GetVM and arme:GetVM()
	if not IsValid(vm) then return {} end

	local listes = {}
	local T = KVN_MA_BORNES and KVN_MA_BORNES[string.lower(arme.ViewModel or "")]
	local io = istable(T) and T.os and vm:LookupBone(T.os)
	local mo = io and vm:GetBoneMatrix(io)
	if mo then
		local pos, ang = mo:GetTranslation(), mo:GetAngles()
		for g = 1, #T.g do
			local b = V.BornesChoix(arme.ViewModel, g - 1, vm:GetBodygroup(g - 1) or 0)
			if b then
				local l = { nom = "corps" .. (g - 1) }
				for _, c in ipairs(COINS) do l[#l + 1] = LocalToWorld(Vector(b[c[1]], b[c[2]], b[c[3]]), ang0, pos, ang) end
				listes[#listes + 1] = l
			end
		end
	end
	for _, mdl in ipairs(arme.VModel or {}) do
		if pieceDessinee(mdl) then
			local be, ex, ey, ez = boiteDuModele(mdl)
			if be then
				local pos, ang = mdl:GetPos(), mdl:GetAngles()
				local l = { nom = tostring(mdl.slottbl.Installed or mdl:GetModel()) }
				for _, c in ipairs(COINS) do l[#l + 1] = LocalToWorld(Vector(be[c[1]] * ex, be[c[2]] * ey, be[c[3]] * ez), ang0, pos, ang) end
				listes[#listes + 1] = l
			end
		end
	end

	local fov = arme:WidescreenFix(arme:GetViewModelFOV() or 60)
	local boites = {}
	cam.Start3D(nil, nil, fov)
	for k, l in ipairs(listes) do
		local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
		for i = 1, #l do
			local e = l[i]:ToScreen()
			if e.x < x0 then x0 = e.x end
			if e.x > x1 then x1 = e.x end
			if e.y < y0 then y0 = e.y end
			if e.y > y1 then y1 = e.y end
		end
		boites[k] = { x0, y0, x1, y1, l.nom }
	end
	cam.End3D()
	return boites
end





function A.Depassement(boites, zone, yBas)
	local res = { bord = -math.huge, panneau = -math.huge }
	local function bord(d, ou, nom)
		if d > res.bord then res.bord, res.bordOu, res.bordNom = d, ou, nom end
	end
	for _, b in ipairs(boites) do
		bord(zone.x0 - b[1], "gauche", b[5])
		bord(b[3] - zone.x1, "droite", b[5])
		bord(zone.y0 - b[2], "haut", b[5])
		bord(b[4] - yBas, "bas", b[5])
		for k, r in ipairs(zone.interdits or {}) do
			if r[3] > r[1] and r[4] > r[2] then

				local d = math.min(math.min(b[3] - r[1], r[3] - b[1]), math.min(b[4] - r[2], r[4] - b[2]))
				if d > res.panneau then res.panneau, res.panneauOu, res.panneauNom = d, k == 1 and "fiche" or "croix", b[5] end
			end
		end
	end
	return res
end


function A.ApercuArbre(m, t, cle)
	local arme = m.arme
	if not IsValid(arme) then return end
	m.apercuSkin = nil
	m.vrai = m.vrai or arbre(arme)
	poserLocal(arme, t)
	m.apercu = cle
	m.dernierRebuild = RealTime()
	m.stats = nil
	noter(m, cle)
end

local function pdvmEnveloppe(precedent)
	return function(self, vm, weapon, ply, flags)
		local menu = M.MenuDe(self)
		local f = flags or STUDIO_RENDER
		local profondeur = bit.band(f, STUDIO_SSAODEPTHTEXTURE) ~= 0 or bit.band(f, STUDIO_SHADOWDEPTHTEXTURE) ~= 0
		if not menu or (ARC9 and (ARC9.RTScopeRender or ARC9.PresetCam)) then return precedent(self, vm, weapon, ply, flags) end
		if not profondeur then dessinerFond(menu, self) end
		local cd = self.CustomizeDelta or 0
		self.CustomizeDelta = 0
		local ok, r = pcall(precedent, self, vm, weapon, ply, flags)
		self.CustomizeDelta = cd
		local v = self.GetVM and self:GetVM()
		if cd > 0 then
			cam.IgnoreZ(true)
			if self.HasSightsPoseparam and IsValid(v) then
				v:SetPoseParameter("sights", math.max(self:GetSightAmount() or 0, self.GetBipodAmount and self:GetBipodAmount() or 0, cd))
				v:InvalidateBoneCache()
			end
		end
		if not ok then ErrorNoHalt("[KAVEN] menu des armes, PreDrawViewModel : " .. tostring(r) .. "\n") return end
		if not profondeur and IsValid(v) then

			V.CacherOs(v, self)
			if menu.m and menu.m.apercuSkin then
				local ok2, err = pcall(appliquerSkinEssaye, menu.m, self, v)
				if not ok2 then M.ErreurSkin = tostring(err) end
			end


			if R["lum.vitrine"] == 1 and cd > 0.5 and not menu.fermeture then
				if R["lum.vitrine.ton"] == 1 then
					tonAvant = render.GetToneMappingScaleLinear()
					render.SetToneMappingScaleLinear(Vector(1, 1, 1))
				end
				local ok3, force = pcall(forceVitrine, menu.m, self)
				V.Eclairer(EyeAngles(), ok3 and force or R["lum.vitrine.force"], R["lum.vitrine.contre"])
				lumiere = true
			end
		end
		return r
	end
end



local function piecesEnveloppe(precedent)
	return function(self, ...)
		local menu = M.MenuDe(self)
		if lumiere and R["lum.vitrine.pieces"] == 1 then
			if menu and menu.m then
				local ok, force = pcall(forcePieces, menu.m, self)
				if ok and force then V.Eclairer(EyeAngles(), force, R["lum.vitrine.contre"]) end
			end
		end
		local r = precedent(self, ...)



		local m = menu and menu.m
		if m and R["cadre.reel"] == 1 and not (ARC9 and (ARC9.RTScopeRender or ARC9.PresetCam)) then
			local image = FrameNumber()
			if m.reelImage ~= image and (not m.reel or m.reel.vm ~= self.VModel or image - (m.reel.image or 0) >= 6) then
				m.reelImage = image
				local vm = self.GetVM and self:GetVM()
				if IsValid(vm) then
					local ok, err = pcall(mesurerReel, m, self, vm)
					if not ok then M.ErreurCadre = tostring(err) end
				end
			end
		end
		return r
	end
end

local function postEnveloppe(precedent)
	return function(self, ...)
		local ok, r = pcall(precedent, self, ...)
		eteindre()
		if not ok then ErrorNoHalt("[KAVEN] menu des armes, PostDrawViewModel : " .. tostring(r) .. "\n") return end
		return r
	end
end



local function creerEnveloppe(precedent)
	return function(self, ...)


		if M.Arret or M.Panne or not A.Gere(self) then return precedent(self, ...) end
		if not IsValid(self) then return end
		local ok, p = pcall(M.CreerPanneau, self)

		if ok and not p then return precedent(self, ...) end
		if not ok then

			ErrorNoHalt("[KAVEN] menu des armes : " .. tostring(p) .. "\n")
			if M.Menu and IsValid(M.Menu.panneau) then M.Menu.panneau:Remove() end
			M.Menu = nil
			gui.EnableScreenClicker(false)
			return precedent(self, ...)
		end
		M.Mes[p] = true
		self.CustomizeHUD = p
	end
end

local function retirerEnveloppe(precedent)
	return function(self, ...)
		local hud = self.CustomizeHUD
		if not (hud and M.Mes[hud]) then return precedent(self, ...) end
		if self.RemovingCustHud then return end
		local menu = M.MenuDe(self)
		if not menu then

			self.CustomizeHUD = nil
			gui.EnableScreenClicker(false)
			return
		end
		self.RemovingCustHud = true
		A.AnnulerApercu(menu.m)
		menu.fermeture = RealTime()
		gui.EnableScreenClicker(false)
		M.Son("ferme")
		self.BottomBarMode = 0
		timer.Simple(0.12, function()
			if IsValid(menu.panneau) then menu.panneau:Remove() end
			if IsValid(self) then
				self.CustomizeHUD = nil
				self.RemovingCustHud = nil
			end
		end)
	end
end


local function muetEnveloppe(precedent)
	return function(self, ...)
		if M.MenuDe(self) then return end
		return precedent(self, ...)
	end
end


local function rafraichirEnveloppe(precedent)
	return function(self, ...)
		local menu = M.MenuDe(self)
		if menu then
			A.RetourServeur(menu.m)
			menu.retour = RealTime()
			return
		end
		return precedent(self, ...)
	end
end



local function basculeEnveloppe(precedent)
	return function(self, on, ...)
		local menu = M.MenuDe(self)
		if menu and on == false then
			menu.fermant = true
			A.AnnulerApercu(menu.m)
		end
		return precedent(self, on, ...)
	end
end

local ENVELOPPES = {
	CreateCustomizeHUD = creerEnveloppe,
	RemoveCustomizeHUD = retirerEnveloppe,
	PreDrawViewModel = pdvmEnveloppe,
	ViewModelDrawn = piecesEnveloppe,
	PostDrawViewModel = postEnveloppe,
	CreateHUD_Bottom = muetEnveloppe,
	CycleSelectedAtt = muetEnveloppe,
	RollRandomAtts = muetEnveloppe,
	RefreshCustomizeMenu = rafraichirEnveloppe,
	ToggleCustomize = basculeEnveloppe,
}
M.Origines = M.Origines or {}

M.Mes = M.Mes or setmetatable({}, { __mode = "k" })
M.Miennes = M.Miennes or {}



function M.Envelopper()
	local base = weapons.GetStored("arc9_base")
	if not base then return false end
	for nom, fabrique in pairs(ENVELOPPES) do
		local actuelle = base[nom]
		if isfunction(actuelle) and actuelle ~= M.Miennes[nom] then
			M.Origines[nom] = actuelle
			M.Miennes[nom] = fabrique(actuelle)
			base[nom] = M.Miennes[nom]
		end
	end

	local moi = LocalPlayer()
	for _, e in ipairs(IsValid(moi) and moi:GetWeapons() or {}) do
		if e.ARC9 and A.Gere(e) then
			for nom in pairs(ENVELOPPES) do
				if M.Miennes[nom] and e[nom] ~= M.Miennes[nom] then e[nom] = M.Miennes[nom] end
			end
		end
	end
	return true
end

hook.Add("InitPostEntity", "kvn_menu_armes", function() timer.Simple(2.5, function() M.Envelopper() end) end)
timer.Create("kvn_menu_armes_veille", 2, 0, function() M.Envelopper() end)

