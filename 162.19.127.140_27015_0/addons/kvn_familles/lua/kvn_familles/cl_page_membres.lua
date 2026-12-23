-- oink.industries
-- lua source: addons/kvn_familles/lua/kvn_familles/cl_page_membres.lua













local F = KvnFamilles
local C = F.Config
local OP = C.OP
local G = KvnGangs
local D = G.Dessin
local TB = G.Tablette
local CL = F.CL
if not (TB and TB.AjouterPage and D) then
	ErrorNoHalt("[Kaven Familles] page Membres : la tablette de kvn_gangs (cl_tablette.lua) est absente\n")
	return
end

local P = { id = "membres", nom = "Membres", icone = "groupe", ordre = 20, pleinePage = true }

local ENTETE = 84
local LIGNE = 58
local LIGNE_C = 46
local LIGNE_G = 52

local ORDRE_GRADES = { "chef", "bras_droit", "lieutenant", "membre", "recrue" }

local etat = {
	mode = "fiche",
	recherche = "",
	cand = nil,
	form = false,
	raison = "",
	grade = nil,
	nom = "",
	attente = nil,
}
local defil = {
	liste = { cible = 0, vu = 0, max = 0, x = 0, y = 0, w = 0, h = 0 },
	cand = { cible = 0, vu = 0, max = 0, x = 0, y = 0, w = 0, h = 0 },
}
local cache = {}



local champs = {}
local poses = { recherche = {}, raison = {}, nom = {} }

local function retirerChamp(cle)
	local c = champs[cle]
	if IsValid(c) then c:Remove() end
	champs[cle] = nil
	local m = poses[cle]
	if m then m.x, m.y, m.w, m.h = nil, nil, nil, nil end
end


local function placer(cle, x, y, w, h)
	local c = champs[cle]
	if not IsValid(c) then return end
	x, y, w, h = math.floor(x), math.floor(y), math.floor(w), math.floor(h)
	local m = poses[cle]
	if m.x ~= x or m.y ~= y or m.w ~= w or m.h ~= h then
		m.x, m.y, m.w, m.h = x, y, w, h
		TB.Placer(c, x, y, w, h)
	end
	if not c:IsVisible() then c:SetVisible(true) end
end



local function famille(etat_) return F.Donnees(etat_) end


local function choisi(fam)
	local m = CL.choix and fam.parSid[CL.choix]
	if not m then
		CL.choix = nil
		m = fam.parSid[fam.moi.s or ""] or fam.membres[1]
	end
	return m
end


local candidats, candCle, candVersion = {}, nil, nil
local function filtrer(fam)
	local r = etat.recherche or ""
	if candCle == r and candVersion == fam.version then return candidats end
	candCle, candVersion = r, fam.version
	candidats = {}
	local cle = F.Cle(string.Trim(r))
	local sid = F.EstSteamID(r)
	if sid then candidats[1] = { s = sid, n = sid, j = "Inscrire ce SteamID", zid = "fc_steamid", steamid = true } end
	for _, c in ipairs(fam.candidats or {}) do
		if cle == "" or string.find(c.cle, cle, 1, true) or (sid and c.s == sid) then candidats[#candidats + 1] = c end
	end
	return candidats
end

local function nomCandidat(fam)
	for _, c in ipairs(filtrer(fam)) do if c.s == etat.cand then return c.steamid and "ce SteamID" or c.n end end
	return nil
end



local function attend() return etat.attente ~= nil and RealTime() - etat.attente < 2 end

local function envoyer(op, tbl)
	if attend() then return end
	etat.attente = RealTime()
	F.Action(op, tbl)
end

local function fermerFormulaire()
	etat.form, etat.raison = false, ""
	retirerChamp("raison")
end

local function fermerGrades()
	etat.grade, etat.nom, etat.nomT, etat.nomN = nil, "", "", 0
	retirerChamp("nom")
	if etat.mode == "grades" then etat.mode = "fiche" end
end

local function choisir(sid)
	if CL.choix ~= sid then fermerFormulaire() end
	CL.choix = sid
	if etat.mode == "recruter" then
		etat.mode = "fiche"
		retirerChamp("recherche")
	elseif etat.mode == "grades" then
		fermerGrades()
	end
end

local function ouvrirRecrutement()
	fermerFormulaire()
	fermerGrades()
	etat.mode, etat.cand = "recruter", nil
	defil.cand.cible, defil.cand.vu = 0, 0
	if not IsValid(champs.recherche) then
		local c = TB.Champ(0, 0, 10, 10, { css = 15, max = 40, indication = "Nom ou SteamID", surEntree = function()
			local l = candidats
			if #l == 1 or (l[1] and l[1].steamid) then etat.cand = l[1].s end
		end })
		if IsValid(c) then
			c:SetVisible(false)
			c:SetValue(etat.recherche or "")
			c.kvnChange = function(v) etat.recherche = v end
			c:RequestFocus()
			champs.recherche = c
		end
	end
end

local function fermerRecrutement()
	etat.mode, etat.cand = "fiche", nil
	retirerChamp("recherche")
end

local function choisirCandidat(sid) etat.cand = (etat.cand ~= sid) and sid or nil end

local function recruter()
	if etat.cand then envoyer(OP.RECRUTER, { s = etat.cand }) end
end

local function ouvrirFormulaire(sid)
	if etat.form then return end
	etat.form, etat.raison = true, ""
	if not IsValid(champs.raison) then
		local fam = famille(TB.Etat)
		local max = fam and fam.raisonMax or C.Avert.RaisonMax
		local c = TB.Champ(0, 0, 10, 10, { css = 15, max = max, indication = "Raison de l'avertissement" })
		if IsValid(c) then
			c:SetVisible(false)
			c.kvnChange = function(v) etat.raison = v end
			c:RequestFocus()
			champs.raison = c
		end
	end
end

local function avertir(sid)
	local fam = famille(TB.Etat)
	local m = fam and fam.parSid[sid]
	if not m then return end
	local raison = string.Trim(etat.raison or "")
	local max = fam.avMax or C.Avert.Max
	local function partir()
		envoyer(OP.AVERTIR, { s = sid, r = raison })
	end
	if m.a + 1 >= max then
		TB.Modale("Troisième avertissement", m.n .. " a déjà " .. m.a .. " avertissements : celui-ci le renvoie de la famille, tout de suite.",
			{ { texte = "Annuler", style = "verre" }, { texte = "Avertir et renvoyer", style = "danger", action = partir } })
	else
		partir()
	end
end

local function promouvoir(sid) envoyer(OP.GRADE, { s = sid, sens = 1 }) end
local function retrograder(sid) envoyer(OP.GRADE, { s = sid, sens = -1 }) end
local function retirerAvert(id) envoyer(OP.RETIRER_AVERT, { id = id }) end

local function brasDroit(sid)
	local fam = famille(TB.Etat)
	local m = fam and fam.parSid[sid]
	if not m then return end
	local ancien = fam.bd and fam.bd ~= sid and fam.parSid[fam.bd]

	local choisiBD = F.NomChoisi("bras_droit", fam.id)
	local texte = m.n .. " devient " .. (choisiBD or "ton bras droit")
		.. " : il recrute, il avertit, et il décide des guerres et des casses quand tu n'es pas en ville."
	if ancien then texte = texte .. " " .. ancien.n .. " redevient " .. (fam.txtLieutenant or "Lieutenant") .. "." end
	TB.Modale("Nommer " .. m.n .. " " .. (choisiBD or "bras droit") .. " ?", texte,
		{ { texte = "Annuler", style = "verre" }, { texte = "Nommer", style = "plein", action = function() envoyer(OP.BRAS_DROIT, { s = sid }) end } })
end








local function reposGrade(fam, cle)
	local le = istable(fam.nomsLe) and tonumber(fam.nomsLe[cle])
	if not le then return 0 end
	local maintenant = (tonumber(fam.maintenant) or 0) + (RealTime() - (fam.recuA or RealTime()))
	return math.max(0, le + (tonumber(fam.nomRepos) or C.NomGrade.Repos) - maintenant)
end

local function ouvrirGrades()
	fermerFormulaire()
	if etat.mode == "recruter" then fermerRecrutement() end
	etat.mode, etat.grade, etat.nom, etat.nomT, etat.nomN = "grades", nil, "", "", 0
	retirerChamp("nom")
end

local function enregistrerNom()
	if not etat.grade then return end
	envoyer(OP.NOM_GRADE, { g = etat.grade, n = etat.nomT or "" })
end

local function nomOrigine()
	if not etat.grade then return end
	envoyer(OP.NOM_GRADE, { g = etat.grade, n = "" })
end


local function taper(v)
	etat.nom = v or ""
	etat.nomT = string.Trim(etat.nom)
	etat.nomN = G.Longueur(etat.nomT)
end

local function choisirGrade(cle)
	if etat.grade == cle then return end
	local fam = famille(TB.Etat)
	if not fam then return end
	retirerChamp("nom")
	etat.grade = cle

	taper(F.NomChoisi(cle, fam.id) or "")
	local c = TB.Champ(0, 0, 10, 10, { css = 15, max = tonumber(fam.nomMax) or C.NomGrade.Max,
		indication = C.Grades[cle].nom, surEntree = function() enregistrerNom() end })
	if IsValid(c) then
		c:SetVisible(false)
		c:SetValue(etat.nom)
		c.kvnChange = function(v) taper(v) end
		c:RequestFocus()
		champs.nom = c
	end
end

local function renvoyer(sid)
	local fam = famille(TB.Etat)
	local m = fam and fam.parSid[sid]
	if not m then return end
	TB.Modale("Renvoyer " .. m.n .. " ?", "Il quitte la famille tout de suite : sa place sur la liste blanche, et son métier s'il le joue. Ses avertissements s'effacent avec lui.",
		{ { texte = "Annuler", style = "verre" }, { texte = "Renvoyer", style = "danger", action = function() envoyer(OP.RENVOYER, { s = sid }) end } })
end


local function quitter()
	local fam = famille(TB.Etat)
	if not fam or fam.moi.chef then return end
	TB.Modale("Quitter la famille ?", "Tu quittes " .. (isstring(fam.nom) and fam.nom or "la famille") .. " tout de suite : tu perds ton grade, tes avertissements sont soldés"
		.. " et tu repasses citoyen. Pour revenir, il faudra qu'on te recrute à nouveau.",
		{ { texte = "Annuler", style = "verre" }, { texte = "Quitter", style = "danger", action = function() envoyer(OP.QUITTER, { q = 1 }) end } })
end


CL.ecouteurs.membres = function(t)
	etat.attente = nil
	if not t.ok then return end
	if t.a == OP.RECRUTER then
		fermerRecrutement()
		etat.recherche = ""
		if isstring(t.s) then CL.choix = t.s end
	elseif t.a == OP.AVERTIR then
		fermerFormulaire()
	elseif t.a == OP.RENVOYER then
		CL.choix = nil
		fermerFormulaire()
	elseif t.a == OP.NOM_GRADE then

		etat.grade, etat.nom, etat.nomT, etat.nomN = nil, "", "", 0
		retirerChamp("nom")
	end
end



function P.pour(etat_) return F.PourFamille(etat_) end

function P.Entree(p, etat_)
	etat.mode, etat.cand, etat.attente = "fiche", nil, nil
	etat.recherche = ""
	fermerFormulaire()
	fermerGrades()
	defil.liste.cible, defil.liste.vu, defil.cand.cible, defil.cand.vu = 0, 0, 0, 0
	cache = {}
end

function P.Sortie(p)
	retirerChamp("recherche")
	retirerChamp("raison")
	retirerChamp("nom")
	etat.form, etat.mode, etat.grade = false, "fiche", nil
end

function P.Maj(p, etat_, partie)
	local fam = famille(etat_)
	if not fam then return end

	if CL.choix and not fam.parSid[CL.choix] then CL.choix = nil fermerFormulaire() end

	if not fam.moi.gerer then
		if etat.mode == "recruter" then fermerRecrutement() end
		fermerFormulaire()
	end

	if not fam.moi.chef and etat.mode == "grades" then fermerGrades() end
end

function P.Molette(p, delta)
	local mx, my = gui.MousePos()
	for _, d in pairs(defil) do
		if d.max > 0 and mx >= d.x and mx <= d.x + d.w and my >= d.y and my <= d.y + d.h then
			d.cible = math.Clamp(d.cible - delta * D.S(LIGNE), 0, d.max)
			return true
		end
	end
	return false
end



local function debutListe(d, x, y, w, h, contenu, Z)
	d.max = math.max(0, contenu - h)
	d.cible = math.Clamp(d.cible, 0, d.max)
	d.vu = D.Vers(d.vu, d.cible, 16, Z and Z.dt or 0.016)
	if math.abs(d.vu - d.cible) < 0.3 then d.vu = d.cible end
	d.x, d.y, d.w, d.h = x, y, w, h
	render.SetScissorRect(math.floor(x), math.floor(y), math.ceil(x + w), math.ceil(y + h), true)
	return d.vu
end

local function finListe(d, t)
	render.SetScissorRect(0, 0, 0, 0, false)
	if d.max > 0 then
		local S = D.S
		local hb = math.max(S(28), d.h * d.h / (d.h + d.max))
		D.Boite(d.x + d.w + S(6), d.y + (d.h - hb) * (d.vu / d.max), S(3), hb, 1.5, t.texte, 40)
	end
end


local function zoneListe(Z, id, x, y, w, h, d, action, arg)
	local y0, y1 = math.max(y, d.y), math.min(y + h, d.y + d.h)
	if y1 - y0 > 4 then Z:Ajouter(id, x, y0, w, y1 - y0, action, arg) end
end


local function pastilles(x, cy, n, max, d, t, a)
	local S = D.S
	for i = 1, max do
		local px = x + (i - 1) * (d + S(5))
		if i <= n then
			D.Image("disque", px, cy - d / 2, d, d, D.ROUGE_CLAIR, a or 255)
		else
			D.Image("anneau", px, cy - d / 2, d, d, t.texte, (a or 255) * 0.32)
		end
	end
	return max * d + (max - 1) * S(5)
end

local function label(texte, x, base, t)
	D.Capitales(texte, 11, x, base, t.accent, 0.12, 0, D.T2)
end



local function entete(x, y, w, fam, t, Z)
	local S = D.S
	D.Texte("Membres", "titre", 30, x, y + S(36), t.texte, 0)
	if cache.eN ~= fam.n or cache.eP ~= fam.places or cache.eV ~= fam.enVille or cache.eK ~= D.k then
		cache.eN, cache.eP, cache.eV, cache.eK = fam.n, fam.places, fam.enVille, D.k

		local s = fam.n .. (fam.n > 1 and " membres" or " membre") .. " · " .. fam.enVille .. " en ville"
		if fam.places > 0 then s = s .. " · " .. fam.places .. " places en jeu" end
		cache.eSous = D.Tronquer(s, "moyen", 15, w * 0.6)
	end
	D.Texte(cache.eSous, "moyen", 15, x, y + S(60), t.texte, 0, D.T2)
	if fam.moi.gerer then
		local bw, bh = S(176), S(44)
		local plein = fam.libres == 0
		D.Bouton(Z, "fm_recruter", x + w - bw, y + S(14), bw, bh, plein and "Complet" or "Recruter", t, "plein",
			not plein and etat.mode ~= "recruter", ouvrirRecrutement)

		if fam.moi.chef then
			local gw = S(132)
			D.Bouton(Z, "fm_grades", x + w - bw - S(10) - gw, y + S(14), gw, bh, "Grades", t, "verre",
				etat.mode ~= "grades", ouvrirGrades)
		end
	end
end



local function liste(x, y, w, h, fam, t, Z, choix)
	local S = D.S
	D.Verre(x, y, w, h, 20, 10, 32)

	local xNom, xDroite = x + S(40), x + w - S(22)
	local wPip = 3 * S(7) + 2 * S(5)
	local xPip = xDroite - S(64) - wPip
	D.Capitales("Membre", 10.5, x + S(22), y + S(30), t.texte, 0.12, 0, D.T3)
	D.Capitales("Avert.", 10.5, xPip + wPip / 2, y + S(30), t.texte, 0.12, 1, D.T3)
	D.Capitales("Depuis", 10.5, xDroite, y + S(30), t.texte, 0.12, 2, D.T3)
	D.Rect(x + S(16), y + S(42), w - S(32), math.max(1, S(1)), t.filet, 16)

	local ly, lh = y + S(46), h - S(46) - S(10)
	local rh = S(LIGNE)
	local d = defil.liste
	local v = debutListe(d, x + S(8), ly, w - S(16), lh, #fam.membres * rh, Z)
	local wNomMax = xPip - S(18) - xNom
	for i, m in ipairs(fam.membres) do
		local ry = ly + (i - 1) * rh - v
		if ry + rh > ly and ry < ly + lh then
			local sv = Z:Survol(m.zid)
			local actif = choix == m
			local bx, bw = x + S(8), w - S(16)
			if actif then
				D.Boite(bx, ry + S(3), bw, rh - S(6), 14, t.accent, 26)
				D.Filet(bx, ry + S(3), bw, rh - S(6), 14, t.accent, 110)
			elseif sv > 0.01 then
				D.Boite(bx, ry + S(3), bw, rh - S(6), 14, t.verre, 12 * sv)
			end
			local cy = ry + rh / 2

			local dp = S(8)
			if m.jv == 1 then
				D.Lueur(x + S(24), cy, S(26), S(26), t.lueur, 90)
				D.Image("disque", x + S(24) - dp / 2, cy - dp / 2, dp, dp, t.accent, 255)
			elseif m.jv == 2 then
				D.Image("disque", x + S(24) - dp / 2, cy - dp / 2, dp, dp, t.texte, D.T3)
			else
				D.Image("anneau", x + S(24) - dp / 2, cy - dp / 2, dp, dp, t.texte, D.T3)
			end

			if m.cw ~= wNomMax or m.ck ~= D.k or m.cn ~= m.n then
				m.cw, m.ck, m.cn = wNomMax, D.k, m.n
				m.toiW = D.LargeurCapitales("Toi", 9.5, 0.1) + S(12)
				m.nomAff = D.Tronquer(m.n, "gras", 15.5, wNomMax - (m.moi and (m.toiW + S(8)) or 0))
				m.gradeAff = D.Tronquer(m.gNom, "fort", 12.5, wNomMax * 0.6)
			end
			local wn = D.Texte(m.nomAff, "gras", 15.5, xNom, ry + S(26), t.texte, 0, m.jv == 0 and D.T2 or D.T1)
			if m.moi then
				local tw = m.toiW
				local tx, ty = xNom + wn + S(8), ry + S(13)
				D.Boite(tx, ty, tw, S(16), 8, t.accent, 40)
				D.Capitales("Toi", 9.5, tx + tw / 2, ty + S(11.5), t.texte, 0.1, 1, 255)
			end
			local cg = (m.chef or m.bd) and t.accent or t.texte
			local ag = (m.chef or m.bd) and 255 or D.T2
			D.Icone(m.icone, xNom, ry + S(35), S(13), cg, ag)
			local wg = D.Texte(m.gradeAff, "fort", 12.5, xNom + S(17), ry + S(45), cg, 0, ag)
			D.Texte("·", "moyen", 12.5, xNom + S(17) + wg + S(6), ry + S(45), t.texte, 0, D.T3)
			D.Texte(m.statut, "moyen", 12.5, xNom + S(17) + wg + S(14), ry + S(45), m.jv == 1 and t.accent or t.texte, 0, m.jv == 1 and 220 or D.T3)

			pastilles(xPip, cy, m.a, fam.avMax or C.Avert.Max, S(7), t, m.a > 0 and 255 or 200)
			D.Texte(m.depuis, "moyen", 12.5, xDroite, cy + 12.5 * 0.36 * D.k, t.texte, 2, D.T3)
			zoneListe(Z, m.zid, bx, ry + S(3), bw, rh - S(6), d, choisir, m.s)
		end
	end
	finListe(d, t)
end



local function carteAvert(x, y, w, a, t, Z, peutRetirer)
	local S = D.S
	local h = S(78)
	D.Boite(x, y, w, h, 14, D.ROUGE, 16)
	D.Filet(x, y, w, h, 14, D.ROUGE, 60)
	local bw = peutRetirer and S(86) or 0
	local tw = w - S(32) - (bw > 0 and (bw + S(12)) or 0)
	if a.cw ~= tw or a.ck ~= D.k then
		a.cw, a.ck = tw, D.k
		local l = D.Couper(a.r, "moyen", 14, tw)
		a.l1 = l[1] or ""
		a.l2 = l[2] and ((#l > 2) and D.Tronquer(l[2] .. " " .. (l[3] or ""), "moyen", 14, tw) or l[2]) or nil
		a.metaAff = D.Tronquer(a.meta, "moyen", 12, tw)
	end
	D.Texte(a.l1, "moyen", 14, x + S(16), y + S(24), t.texte, 0, D.T1)
	if a.l2 then D.Texte(a.l2, "moyen", 14, x + S(16), y + S(43), t.texte, 0, D.T1) end
	D.Texte(a.metaAff, "moyen", 12, x + S(16), y + h - S(14), t.texte, 0, D.T3)
	if peutRetirer then
		D.Bouton(Z, a.zid, x + w - S(16) - bw, y + (h - S(32)) / 2, bw, S(32), "Retirer", t, "verre", not attend(), retirerAvert, a.id, 13)
	end
	return h
end

local function fiche(x, y, w, h, fam, t, Z, m)
	local S = D.S
	D.Verre(x, y, w, h, 20, 10, 32)
	if not m then
		D.Texte("Personne dans la famille.", "moyen", 15, x + w / 2, y + h / 2, t.texte, 1, D.T3)
		return
	end

	local ix, iy, id = x + S(22), y + S(24), S(56)
	local fort = m.chef or m.bd
	D.Masque(x, y, w, h, 20)
	D.Lueur(ix + id / 2, iy + id / 2, S(200), S(150), t.lueur, fort and 60 or 34)
	D.FinMasque()
	D.Boite(ix, iy, id, id, 14, fort and t.accent or t.texte, fort and 56 or 16)
	D.Filet(ix, iy, id, id, 14, fort and t.accent or t.filet, fort and 140 or 40)
	D.Icone(m.icone, ix + (id - S(28)) / 2, iy + (id - S(28)) / 2, S(28), fort and t.accent or t.texte, fort and 255 or D.T2)
	local tx = ix + id + S(16)
	local tw = x + w - S(22) - tx
	if cache.fM ~= m or cache.fW ~= tw or cache.fK ~= D.k or cache.fV ~= fam.version then
		cache.fM, cache.fW, cache.fK, cache.fV = m, tw, D.k, fam.version
		cache.fCss = D.Ajuster(m.n, "titre", 24, tw, 17)
		cache.fNom = D.Tronquer(m.n, "titre", cache.fCss, tw)
		cache.fDepuis = D.Tronquer(m.depuisLong, "moyen", 12.5, w - S(44))
		local n, max = m.a, fam.avMax or C.Avert.Max
		cache.fCompte = n .. " sur " .. max
		cache.fSans = n > 0 and (n .. (n > 1 and " avertissements actifs" or " avertissement actif")) or "Aucun avertissement."
	end
	D.Texte(cache.fNom, "titre", cache.fCss, tx, y + S(52), t.texte, 0)
	local wg = D.Texte(m.gNom, "fort", 14.5, tx, y + S(74), fort and t.accent or t.texte, 0, fort and 255 or D.T1)
	D.Texte("·", "moyen", 14, tx + wg + S(7), y + S(74), t.texte, 0, D.T3)
	D.Texte(m.statut, "moyen", 14, tx + wg + S(16), y + S(74), m.jv == 1 and t.accent or t.texte, 0, m.jv == 1 and 230 or D.T2)
	D.Texte(cache.fDepuis, "moyen", 12.5, x + S(22), y + S(104), t.texte, 0, D.T3)
	D.Rect(x + S(18), y + S(118), w - S(36), math.max(1, S(1)), t.filet, 18)


	local ay = y + S(146)
	label("Avertissements", x + S(22), ay, t)
	D.Texte(cache.fCompte, "fort", 13, x + w - S(22), ay, m.a >= 2 and D.ROUGE_CLAIR or t.texte, 2, m.a > 0 and 255 or D.T3)
	local cy = ay + S(14)
	if istable(m.av) and #m.av > 0 then
		for _, a in ipairs(m.av) do
			cy = cy + carteAvert(x + S(18), cy, w - S(36), a, t, Z, fam.moi.chef and not m.moi) + S(8)
		end
	else
		D.Icone(m.a > 0 and "alerte" or "coche", x + S(22), cy + S(8), S(16), m.a > 0 and D.ROUGE_CLAIR or t.texte, m.a > 0 and 230 or D.T3)
		D.Texte(cache.fSans, "moyen", 14, x + S(46), cy + S(21), t.texte, 0, D.T3)
	end


	local bas = y + h - S(22)
	local bx, bw = x + S(22), w - S(44)
	local bh, gap = S(42), S(10)

	if m.moi and not m.chef and not fam.moi.chef then
		local mot = fam.moi.gerer and "C'est ta fiche." or "Le chef et son bras droit gèrent la famille."
		D.Texte(mot, "moyen", 13, x + w / 2, bas - bh - S(16), t.texte, 1, D.T3)
		D.Bouton(Z, "fm_quitter", bx, bas - bh, bw, bh, "Quitter la famille", t, "danger", not attend(), quitter)
		return
	end
	if not fam.moi.gerer then
		D.Texte("Le chef et son bras droit gèrent la famille.", "moyen", 13, x + w / 2, bas - S(6), t.texte, 1, D.T3)
		return
	end
	if m.moi then
		D.Texte("C'est ta fiche.", "moyen", 13, x + w / 2, bas - S(6), t.texte, 1, D.T3)
		return
	end
	if m.chef then
		D.Texte("Le chef est nommé par le staff.", "moyen", 13, x + w / 2, bas - S(6), t.texte, 1, D.T3)
		return
	end
	local occupe = attend()
	if etat.form then

		local fy = bas - bh - gap - S(44) - S(30)
		label("Raison de l'avertissement", bx, fy + S(14), t)
		local n = G.Longueur(etat.raison or "")
		local min = fam.raisonMin or C.Avert.RaisonMin
		if cache.rN ~= n then
			cache.rN = n
			cache.rCompte = n .. " / " .. (fam.raisonMax or C.Avert.RaisonMax)
		end
		D.Texte(cache.rCompte, "moyen", 12, bx + bw, fy + S(14), n >= min and t.texte or D.ROUGE_CLAIR, 2, n >= min and D.T3 or 220)
		placer("raison", bx, fy + S(22), bw, S(44))
		local by = bas - bh
		local demi = (bw - gap) / 2
		D.Bouton(Z, "fm_av_annuler", bx, by, demi, bh, "Annuler", t, "verre", true, fermerFormulaire)
		D.Bouton(Z, "fm_av_envoyer", bx + demi + gap, by, demi, bh, "Avertir", t, "danger", n >= min and not occupe, avertir, m.s)
		return
	end
	local rangs = fam.moi.chef and 3 or 1
	local top = bas - rangs * bh - (rangs - 1) * gap
	label("Gérer", bx, top - S(12), t)
	D.Bouton(Z, "fm_avertir", bx, top, bw, bh, "Avertir", t, "verre", not occupe, ouvrirFormulaire, m.s)
	if fam.moi.chef then
		local demi = (bw - gap) / 2
		local y2 = top + bh + gap
		D.Bouton(Z, "fm_promouvoir", bx, y2, demi, bh, "Promouvoir", t, "verre",
			not occupe and (m.g == "recrue" or m.g == "membre"), promouvoir, m.s)
		D.Bouton(Z, "fm_retrograder", bx + demi + gap, y2, demi, bh, "Rétrograder", t, "verre",
			not occupe and m.g ~= "recrue", retrograder, m.s)
		local y3 = y2 + bh + gap
		D.Bouton(Z, "fm_brasdroit", bx, y3, demi, bh, m.bd and (fam.txtBD or "Bras droit") or (fam.txtNommerBD or "Nommer bras droit"), t, "verre",
			not occupe and not m.bd, brasDroit, m.s)
		D.Bouton(Z, "fm_renvoyer", bx + demi + gap, y3, demi, bh, "Renvoyer", t, "danger", not occupe, renvoyer, m.s)
	end
end



local function recrutement(x, y, w, h, fam, t, Z)
	local S = D.S
	D.Verre(x, y, w, h, 20, 10, 32)
	D.Texte("Recruter", "titre", 22, x + S(22), y + S(44), t.texte, 0)

	local cb = S(36)
	local sv = D.Bouton(Z, "fm_rec_fermer", x + w - S(18) - cb, y + S(18), cb, cb, nil, t, "verre", true, fermerRecrutement)
	D.Icone("croix", x + w - S(18) - cb / 2 - S(8), y + S(18) + cb / 2 - S(8), S(16), t.texte, D.T2 + (255 - D.T2) * (sv or 0))

	if cache.rL ~= fam.libres or cache.rK ~= D.k or cache.rV ~= fam.version then
		cache.rL, cache.rK, cache.rV = fam.libres, D.k, fam.version
		local s
		local arrive = fam.txtRecrue or "Il arrive Recrue."
		if fam.libres == nil then s = arrive .. " Un joueur déjà dans une famille ne peut pas venir."
		elseif fam.libres == 0 then s = "Plus de place : " .. fam.places .. " places."
		else s = arrive .. " " .. (fam.libres > 1 and ("Encore " .. fam.libres .. " places libres.") or "Encore 1 place libre.") end
		cache.rLignes = D.Couper(s, "moyen", 13.5, w - S(44))
	end
	for i = 1, math.min(2, #cache.rLignes) do
		D.Texte(cache.rLignes[i], "moyen", 13.5, x + S(22), y + S(68) + (i - 1) * S(18), fam.libres == 0 and D.ROUGE_CLAIR or t.texte, 0,
			fam.libres == 0 and 255 or D.T2)
	end

	local fy = y + S(102)
	placer("recherche", x + S(22), fy, w - S(44), S(44))

	local by = y + h - S(22) - S(46)
	local ly, lh = fy + S(56), by - S(12) - (fy + S(56))
	local rh = S(LIGNE_C)
	local l = filtrer(fam)
	local d = defil.cand
	local v = debutListe(d, x + S(14), ly, w - S(28), lh, #l * rh, Z)
	for i, c in ipairs(l) do
		local ry = ly + (i - 1) * rh - v
		if ry + rh > ly and ry < ly + lh then
			local svc = Z:Survol(c.zid)
			local actif = etat.cand == c.s
			local bx, bw = x + S(14), w - S(28)
			if actif then
				D.Boite(bx, ry + S(2), bw, rh - S(4), 12, t.accent, 26)
				D.Filet(bx, ry + S(2), bw, rh - S(4), 12, t.accent, 110)
			elseif svc > 0.01 then
				D.Boite(bx, ry + S(2), bw, rh - S(4), 12, t.verre, 12 * svc)
			end
			if c.cw ~= bw or c.ck ~= D.k then
				c.cw, c.ck = bw, D.k
				c.jAff = D.Tronquer(c.j, "moyen", 12.5, bw * 0.4)
				c.nAff = D.Tronquer(c.n, c.steamid and "fort" or "gras", c.steamid and 14 or 15, bw - S(28) - D.Largeur(c.jAff, "moyen", 12.5) - S(14))
			end
			local base = ry + rh / 2 + 15 * 0.36 * D.k
			if c.steamid then D.Icone("info", bx + S(12), ry + (rh - S(16)) / 2, S(16), t.accent, 230) end
			D.Texte(c.nAff, c.steamid and "fort" or "gras", c.steamid and 14 or 15, bx + S(c.steamid and 36 or 14), base, t.texte, 0, D.T1)
			D.Texte(c.jAff, "moyen", 12.5, bx + bw - S(14), base, t.texte, 2, D.T3)
			zoneListe(Z, c.zid, bx, ry + S(2), bw, rh - S(4), d, choisirCandidat, c.s)
		end
	end
	finListe(d, t)
	if #l == 0 then
		local vide = (etat.recherche or "") ~= "" and "Personne ne porte ce nom en ville." or "Personne à recruter en ville."
		D.Texte(vide, "moyen", 14, x + w / 2, ly + S(40), t.texte, 1, D.T3)
		D.Texte("Un joueur hors ligne ? Colle son SteamID.", "moyen", 12.5, x + w / 2, ly + S(62), t.texte, 1, D.T3)
	end

	local nom = nomCandidat(fam)
	if nom ~= cache.rNom then
		cache.rNom = nom
		cache.rTexte = nom and ("Recruter " .. nom) or "Choisis un joueur"
	end
	D.Bouton(Z, "fm_rec_envoyer", x + S(22), by, w - S(44), S(46), cache.rTexte, t, "plein",
		nom ~= nil and fam.libres ~= 0 and not attend(), recruter, nil, 16)
end




local lignesG = {}
local function texteGrade(fam, cle, w, attente)
	local l = lignesG[cle]
	if not l then l = { zid = "fg_" .. cle } lignesG[cle] = l end
	local min = attente > 0 and math.ceil(attente / 60) or 0
	if l.v ~= fam.version or l.w ~= w or l.k ~= D.k or l.min ~= min then
		l.v, l.w, l.k, l.min = fam.version, w, D.k, min
		local perso = F.NomChoisi(cle, fam.id)
		local S = D.S
		if min > 0 then l.droite = "Dans " .. min .. " min"
		elseif perso then l.droite = "À l'origine : " .. C.Grades[cle].nom
		else l.droite = "Nom d'origine" end
		l.droiteAff = D.Tronquer(l.droite, "moyen", 12.5, w * 0.45)
		l.nomAff = D.Tronquer(F.NomGrade(cle, fam.id), "gras", 15.5, w - S(28 + 26 + 14) - D.Largeur(l.droiteAff, "moyen", 12.5))
	end
	return l
end

local function grades(x, y, w, h, fam, t, Z)
	local S = D.S
	D.Verre(x, y, w, h, 20, 10, 32)
	D.Texte("Grades", "titre", 22, x + S(22), y + S(44), t.texte, 0)

	local cb = S(36)
	local sv = D.Bouton(Z, "fm_gr_fermer", x + w - S(18) - cb, y + S(18), cb, cb, nil, t, "verre", true, fermerGrades)
	D.Icone("croix", x + w - S(18) - cb / 2 - S(8), y + S(18) + cb / 2 - S(8), S(16), t.texte, D.T2 + (255 - D.T2) * (sv or 0))

	if cache.gK ~= D.k or cache.gW ~= w then
		cache.gK, cache.gW = D.k, w
		cache.gLignes = D.Couper("Donne ton nom à chaque grade de la famille. Les droits ne changent pas.", "moyen", 13.5, w - S(44))
	end
	for i = 1, math.min(2, #cache.gLignes) do
		D.Texte(cache.gLignes[i], "moyen", 13.5, x + S(22), y + S(68) + (i - 1) * S(18), t.texte, 0, D.T2)
	end

	local occupe = attend()
	local rh = S(LIGNE_G)
	local bx, bw = x + S(14), w - S(28)
	local ly = y + S(108)
	for i, cle in ipairs(ORDRE_GRADES) do
		local ry = ly + (i - 1) * rh
		local d = C.Grades[cle]
		local l = texteGrade(fam, cle, bw, reposGrade(fam, cle))
		local svg = Z:Survol(l.zid)
		local actif = etat.grade == cle
		if actif then
			D.Boite(bx, ry + S(2), bw, rh - S(4), 12, t.accent, 26)
			D.Filet(bx, ry + S(2), bw, rh - S(4), 12, t.accent, 110)
		elseif svg > 0.01 then
			D.Boite(bx, ry + S(2), bw, rh - S(4), 12, t.verre, 12 * svg)
		end
		local fort = cle == "chef" or cle == "bras_droit"
		local base = ry + rh / 2 + 15.5 * 0.36 * D.k
		D.Icone(d.icone, bx + S(14), ry + (rh - S(16)) / 2, S(16), fort and t.accent or t.texte, fort and 255 or D.T2)
		D.Texte(l.nomAff, "gras", 15.5, bx + S(40), base, t.texte, 0, D.T1)
		D.Texte(l.droiteAff, "moyen", 12.5, bx + bw - S(14), base, l.min > 0 and D.ROUGE_CLAIR or t.texte, 2, l.min > 0 and 220 or D.T3)
		Z:Ajouter(l.zid, bx, ry + S(2), bw, rh - S(4), choisirGrade, cle)
	end

	local by = y + h - S(22) - S(46)
	local cle = etat.grade
	if not cle then
		D.Texte("Choisis un grade pour le nommer.", "moyen", 14, x + w / 2, by - S(40), t.texte, 1, D.T3)
		D.Bouton(Z, "fm_gr_enregistrer", x + S(22), by, w - S(44), S(46), "Choisis un grade", t, "plein", false, nil, nil, 16)
		return
	end
	local fy = by - S(12) - S(44)
	local n = etat.nomN or 0
	local min, max = tonumber(fam.nomMin) or C.NomGrade.Min, tonumber(fam.nomMax) or C.NomGrade.Max
	if cache.gNomK ~= cle or cache.gNomN ~= n or cache.gNomV ~= fam.version then
		cache.gNomK, cache.gNomN, cache.gNomV = cle, n, fam.version
		cache.gLabel = "Nom du grade " .. C.Grades[cle].nom
		cache.gCompte = n .. " / " .. max
	end
	label(cache.gLabel, x + S(22), fy - S(10), t)
	D.Texte(cache.gCompte, "moyen", 12, x + w - S(22), fy - S(10), (n == 0 or n >= min) and t.texte or D.ROUGE_CLAIR, 2,
		(n == 0 or n >= min) and D.T3 or 220)
	placer("nom", x + S(22), fy, w - S(44), S(44))
	local repos = reposGrade(fam, cle) > 0
	local perso = F.NomChoisi(cle, fam.id)
	local gap = S(10)
	local gw = math.floor((w - S(44) - gap) * 0.42)
	D.Bouton(Z, "fm_gr_origine", x + S(22), by, gw, S(46), "Nom d'origine", t, "verre",
		perso ~= nil and not repos and not occupe, nomOrigine)
	local change = (etat.nomT or "") ~= (perso or "")
	D.Bouton(Z, "fm_gr_enregistrer", x + S(22) + gw + gap, by, w - S(44) - gw - gap, S(46), repos and lignesG[cle].droite or "Enregistrer",
		t, "plein", n >= min and n <= max and change and not repos and not occupe, enregistrerNom, nil, 16)
end



function P.Dessiner(p, x, y, w, h, etat_, Z)
	local fam = famille(etat_)
	if not fam then return end
	local t = D.T
	local S = D.S
	F.Vivant(fam)
	if etat.attente and RealTime() - etat.attente > 2 then etat.attente = nil end
	entete(x, y, w, fam, t, Z)
	local y0, hb = y + S(ENTETE), h - S(ENTETE)
	local lw = math.floor(w * 0.555)
	local rx, rw = x + lw + S(14), w - lw - S(14)
	local m = choisi(fam)
	liste(x, y0, lw, hb, fam, t, Z, m)
	if etat.mode == "recruter" and fam.moi.gerer then
		recrutement(rx, y0, rw, hb, fam, t, Z)
	elseif etat.mode == "grades" and fam.moi.chef then
		grades(rx, y0, rw, hb, fam, t, Z)
	else
		fiche(rx, y0, rw, hb, fam, t, Z, m)
	end

	if IsValid(champs.recherche) and etat.mode ~= "recruter" then retirerChamp("recherche") end
	if IsValid(champs.raison) and not etat.form then retirerChamp("raison") end
	if IsValid(champs.nom) and (etat.mode ~= "grades" or not etat.grade) then retirerChamp("nom") end
end

TB.AjouterPage(P)

