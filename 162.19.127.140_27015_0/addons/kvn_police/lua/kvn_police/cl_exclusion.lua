-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_exclusion.lua















if SERVER then return end

KvnPolice = KvnPolice or {}
local K = KvnPolice
local D = K.Dessin
if not D then return end
K.Exclusion = K.Exclusion or {}
local E = K.Exclusion

local NBSP = "\194\160"
local function CFG() return K.ExclusionConfig or {} end
local function OPde(nom) return K.OP and K.OP[nom] end



local VIFS_REPLI = {
	gendarmerie = Color(132, 172, 244), raid = Color(222, 186, 104), bac = Color(132, 164, 200),
	commissaire = Color(226, 190, 104),
}
local function vifDe(th)
	local vifs = (K.Menu and K.Menu.VIFS) or VIFS_REPLI
	return vifs[th.cle] or vifs.gendarmerie or VIFS_REPLI.gendarmerie
end

E.Form = E.Form or { recherche = "", raison = "" }
local F = E.Form



local function quote(s) return "«" .. NBSP .. s .. NBSP .. "»" end


local function preparerVote(v)
	local c, p = v.cible or {}, v.par or {}
	v.txtTitre = v.role == "demandeur" and "Ta demande d'exclusion" or "Vote d'exclusion"
	if v.role == "cible" then
		v.txtQ1, v.txtNom, v.txtQ2 = "Tes collègues votent ton exclusion", nil, nil
	else
		v.txtQ1, v.txtNom, v.txtQ2 = "Exclure ", c.nom or "?", NBSP .. "?"
	end
	local g = {}
	if (c.grade or "") ~= "" then g[#g + 1] = c.grade end
	if (c.unite or "") ~= "" then g[#g + 1] = c.unite end
	v.txtGrade = table.concat(g, " · ")
	v.txtRaison = quote(v.raison or "")
	v.txtPar = v.role == "demandeur" and "Demandé par toi" or ("Demandé par " .. (((p.grade or "") ~= "") and (p.grade .. " ") or "") .. (p.nom or "?"))
	v.txtRegle = (v.min or 3) .. " voix Exclure et la majorité"
	v.txtRegleCourte = (v.min or 3) .. " voix et la majorité"
	if v.role == "cible" or v.role == "demandeur" then
		v.txtLecture = "Tu ne votes pas."
	elseif v.role == "temoin" then

		v.txtLecture = "Arrivé trop tard" .. NBSP .. ": tu" .. NBSP .. "ne" .. NBSP .. "votes" .. NBSP .. "pas."
	end
end

local function preparerFin(f)
	local nom = f.cible or "Ce collègue"
	if f.resultat == "exclu" then
		f.txtTitre, f.couleur = "Exclusion votée", D.ROUGE_CLAIR
		f.txtLigne = f.role == "cible" and "Tu es exclu de la gendarmerie pendant 1" .. NBSP .. "h." or (nom .. " quitte la gendarmerie pour 1" .. NBSP .. "h.")
	elseif f.resultat == "garde" then
		f.txtTitre, f.couleur = "Exclusion refusée", D.VERT
		f.txtLigne = f.role == "cible" and "Tes collègues te gardent en service." or (nom .. " reste en service.")
	else
		f.txtTitre, f.couleur = "Vote annulé", nil
		f.txtLigne = f.motif == "colonel" and ("Le Commandant du GIGN vient d'arriver" .. NBSP .. ": c'est à lui de trancher.")
			or ("Un chef de la gendarmerie vient d'arriver" .. NBSP .. ": c'est à lui de trancher.")
	end
	f.txtCompte = (f.pour or 0) .. " Exclure · " .. (f.contre or 0) .. " Garder · " .. (f.sans or 0) .. " sans vote"
	f.txtRaison = (f.role == "cible" and f.resultat == "exclu" and f.raison) and quote(f.raison) or nil
end



local function envoyer(nom, t)
	if E.Demo then return end
	local op = OPde(nom)
	if op and K.Envoyer then K.Envoyer(op, t or {}) end
end

local function recepteur(nom, f)
	local op = OPde(nom)
	if not op then return end
	K.Recevoir = K.Recevoir or {}
	K.Recevoir[op] = function(t)
		local ok, err = pcall(f, istable(t) and t or {})
		if not ok then ErrorNoHalt("[Kaven Gendarmerie] exclusion, réception " .. nom .. " : " .. tostring(err) .. "\n") end
	end
end

local function lireVote(t, ancien)
	local id = tonumber(t.id)
	if not id then return nil end
	local v = (ancien and ancien.id == id) and ancien or { t0 = RealTime() }
	v.id, v.role = id, isstring(t.role) and t.role or "temoin"
	if t.vote == true or t.vote == false then v.vote = t.vote elseif not v.envoye or RealTime() - v.envoye > 2 then v.vote = nil end
	v.pour, v.contre = math.max(0, tonumber(t.pour) or 0), math.max(0, tonumber(t.contre) or 0)
	v.votants, v.min, v.duree = tonumber(t.votants) or 0, tonumber(t.min) or (CFG().MinExclure or 3), tonumber(t.duree) or 60
	v.raison = isstring(t.raison) and t.raison or ""
	v.cible = istable(t.cible) and t.cible or {}
	v.par = istable(t.par) and t.par or {}
	v.finT = RealTime() + math.Clamp(tonumber(t.reste) or 0, 0, 600)
	preparerVote(v)
	return v
end

recepteur("EXCL_ETAT", function(t)
	if E.Demo then return end
	local v = lireVote(t, E.Vote)
	if not v then return end
	if not E.Vote or E.Vote.id ~= v.id then
		E.Fin = nil
		D.Son("ouvrir")
	end
	E.Vote = v
end)

recepteur("EXCL_FIN", function(t)
	if E.Demo then return end
	local f = {
		id = tonumber(t.id), resultat = isstring(t.resultat) and t.resultat or "annule", pour = tonumber(t.pour) or 0,
		contre = tonumber(t.contre) or 0, sans = tonumber(t.sans) or 0, cible = isstring(t.cible) and t.cible or nil,
		raison = isstring(t.raison) and t.raison or nil, role = t.role, motif = isstring(t.motif) and t.motif or nil, t = RealTime(),
	}
	preparerFin(f)
	E.Fin, E.Vote = f, nil
	if f.role == "cible" and f.resultat == "exclu" and chat and chat.AddText then
		chat.AddText(D.ROUGE_CLAIR, "[Gendarmerie] ", D.T.texte, "Tu es exclu de la gendarmerie pendant 1 h. Raison : " .. (f.raison or ""))
	end
end)

recepteur("EXCL_REPONSE", function(t)
	local ok = t.ok == true
	local message = isstring(t.message) and t.message or (ok and "Vote ouvert." or "Refusé.")
	F.retour = { ok = ok, message = message, t = RealTime() }
	F.envoye, F.confirmer = nil, nil
	if ok then
		F.cible, F.raison = nil, ""
		if F.champRaison and IsValid(F.champRaison) then F.champRaison:SetText("") end
		F.demande = 0
	elseif not (K.Menu and K.Menu.Ouvert and K.Menu.Ouvert()) and chat and chat.AddText then

		chat.AddText(D.ROUGE_CLAIR, "[Gendarmerie] ", D.T.texte, message)
	end
	D.Son(ok and "ok" or "erreur")
end)

recepteur("EXCL_SITUATION", function(t)
	E.Sit = t
	E.SitT = RealTime()
	if istable(t.vote) and not E.Demo then
		local v = lireVote(t.vote, E.Vote)
		if v then E.Vote = v end
	end
end)


function E.Voter(exclure)
	local v = E.Vote
	if not v or v.role ~= "votant" or v.vote ~= nil then return end
	v.vote, v.envoye = exclure, RealTime()
	if exclure then v.pour = v.pour + 1 else v.contre = v.contre + 1 end
	D.Son("clic")
	envoyer("EXCL_VOTER", { id = v.id, exclure = exclure })
end
local function voterExclure() E.Voter(true) end
local function voterGarder() E.Voter(false) end




local O = { x = 0, y = 0, k = 1 }
local function ux(u) return O.x + u * O.k end
local function uy(u) return O.y + u * O.k end
local function TX(texte, fam, css, x, base, c, align, a) return D.Texte(texte, fam, css, ux(x), uy(base), c, align, a) / O.k end
local function LX(texte, fam, css) return D.Largeur(texte, fam, css) / O.k end


local fondus = {}
local function chiffre(id, n, x, base, c, a)
	local f = fondus[id]
	if not f then f = { n = n, ancien = n, t = 0 } fondus[id] = f end
	if f.n ~= n then f.ancien, f.n, f.t = f.n, n, RealTime() end
	local p = math.Clamp((RealTime() - f.t) / 0.15, 0, 1)
	if p < 1 then TX(tostring(f.ancien), "titre", 18, x, base, c, 2, a * (1 - p)) end
	TX(tostring(n), "titre", 18, x, base, c, 2, a * p)
end

local tempsTexte, tempsN = "", -1
local function texteTemps(s)
	if s ~= tempsN then tempsN, tempsTexte = s, s .. NBSP .. "s" end
	return tempsTexte
end


local function boutonVote(ctx, id, x, y, w, h, mot, motChoisi, n, danger, etat, action)
	local th, vif = ctx.th, ctx.vif
	local sv = etat == "actif" and ctx.survol(id) or 0
	local ap = etat == "actif" and ctx.appui(id) or 0

	local r = 3 * ap / 200
	local bx, by, bw, bh = ux(x + w * r), uy(y + h * r), (w * (1 - 2 * r)) * O.k, (h * (1 - 2 * r)) * O.k
	local aa = etat == "eteint" and 0.4 or 1
	local texte, couleur, ac = mot, th.texte, 255 * aa
	if etat == "choisi" then
		if danger then
			D.Boite(bx, by, bw, bh, 14, D.ROUGE, 210)
			D.Filet(bx, by, bw, bh, 14, D.ROUGE_CLAIR, 150)
			couleur = D.BLANC
		else
			D.Boite(bx, by, bw, bh, 14, vif, 150)
			D.Filet(bx, by, bw, bh, 14, vif, 220)
		end
		texte = motChoisi
	elseif etat == "lecture" then
		D.Boite(bx, by, bw, bh, 14, th.verre, 9)
		D.Filet(bx, by, bw, bh, 14, th.filet, 22)
		couleur, ac = danger and D.ROUGE_CLAIR or th.texte, D.T2
	elseif danger then

		D.Boite(bx, by, bw, bh, 14, D.ROUGE, (40 + 44 * sv) * aa)
		D.Filet(bx, by, bw, bh, 14, D.ROUGE_CLAIR, (90 + 165 * sv) * aa)
		couleur = D.ROUGE_CLAIR
	else
		D.Boite(bx, by, bw, bh, 14, th.verre, (16 + 22 * sv - 6 * ap) * aa)
		D.Filet(bx, by, bw, bh, 14, th.filet, (44 + 130 * sv) * aa)
	end
	local base = y + h / 2 + 16 * 0.3975
	local tx = x + 18
	if etat == "choisi" then
		D.Icone("coche", ux(tx), uy(y + h / 2 - 8), 16 * O.k, couleur, 1)
		tx = tx + 22
	end
	local place = w - (tx - x) - 18 - 30
	local css = 16
	while css > 14 and LX(texte, "titre", css) > place do css = css - 0.5 end
	TX(D.Tronquer(texte, "titre", css, place * O.k), "titre", css, tx, base, couleur, 0, ac)
	chiffre(id, n, x + w - 18, y + h / 2 + 18 * 0.3975, couleur, ac)
	if etat == "actif" and ctx.zone then ctx.zone(id, ux(x), uy(y), w * O.k, h * O.k, action) end
end


local P = {}
local function plan(v, fin, W)
	local l = W - 48
	if fin then
		P.lignes = D.Couper(fin.txtLigne, "gras", 18, l * O.k)
		P.raison = fin.txtRaison and D.Couper(fin.txtRaison, "moyen", 15.5, l * O.k) or nil
		local y = 64 + (#P.lignes - 1) * 24
		P.baseLigne = 64
		if P.raison then
			P.baseRaison = y + 26
			y = P.baseRaison + (#P.raison - 1) * 21
		end
		P.baseCompte = y + 26
		P.h = P.baseCompte + 22
		return P
	end
	P.raison = D.Couper(v.txtRaison, "moyen", 15.5, l * O.k)
	P.baseRaison = 117
	local der = P.baseRaison + (#P.raison - 1) * 21
	P.basePar = der + 23
	P.yBoutons = P.basePar + 16
	P.rang = P.yBoutons + 46 + 19
	P.h = P.rang + 19
	return P
end




local function fond(ctx, x, y, w, h)
	if ctx.fond then
		local th = ctx.th
		D.Ombre(x, y, w, h, 20, 150, 8)
		D.Boite(x, y, w, h, 20, th.fond, 252)
		D.Masque(x, y, w, h, 20)
		D.Degrade(x, y, w, h * 0.55, th.fondHaut, 230, true)
		D.Lueur(x + w * 0.12, y - h * 0.05, w * 0.95, h * 0.9, th.lueur, 26)
		D.FinMasque()
		D.Filet(x, y, w, h, 20, th.filet, 46)
	else
		D.Boite(x, y, w, h, 20, ctx.th.verre, 10)
		D.Filet(x, y, w, h, 20, ctx.th.filet, 28)
	end
end

local pastilles = { 0, 0, 0 }


local function carte(v, fin, W, ctx, hauteur)
	local p = plan(v, fin, W)
	local h = hauteur or p.h
	local th, vif = ctx.th, ctx.vif
	local x0, y0 = ux(0), uy(0)
	fond(ctx, x0, y0, W * O.k, h * O.k)
	local maint = RealTime()

	if fin then
		local a = math.Clamp((maint - fin.t) / 0.2, 0, 1) * 255
		TX(fin.txtTitre, "gras", 15, 24, 36, fin.couleur or th.texte, 0, fin.couleur and a or D.T2 * a / 255)
		for i, li in ipairs(p.lignes) do TX(li, "gras", 18, 24, p.baseLigne + (i - 1) * 24, th.texte, 0, a) end
		if p.raison then
			for i, li in ipairs(p.raison) do TX(li, "moyen", 15.5, 24, p.baseRaison + (i - 1) * 21, th.texte, 0, D.T1 * a / 255) end
		end
		TX(fin.txtCompte, "moyen", 14, 24, p.baseCompte, th.texte, 0, D.T3 * a / 255)
		return p.h
	end


	local reste = v.resteFige or math.max(0, v.finT - maint)
	local frac = math.Clamp(reste / math.max(1, v.duree), 0, 1)
	D.Masque(x0, y0, W * O.k, h * O.k, 20)

	local hf = math.max(3, math.floor(3 * O.k + 0.5))
	D.Rect(x0, y0, W * O.k, hf, th.texte, 30)
	if frac > 0 then D.Rect(x0, y0, W * frac * O.k, hf, vif, 255) end
	D.FinMasque()
	local s = math.ceil(reste)
	TX(v.txtTitre, "gras", 15.5, 24, 36, th.texte, 0, 230)
	TX(texteTemps(s), "titre", 18, W - 24, 37, s <= 10 and D.ROUGE_CLAIR or vif, 2, 255)


	local place = W - 48
	if v.txtNom then
		local css = 21
		local function largeur(c) return LX(v.txtQ1, "fort", c) + LX(v.txtNom, "gras", c) + LX(v.txtQ2, "fort", c) end
		while css > 17 and largeur(css) > place do css = css - 0.5 end
		local w1 = TX(v.txtQ1, "fort", css, 24, 68, th.texte, 0, D.T1)
		local wq = LX(v.txtQ2, "fort", css)
		local nom = D.Tronquer(v.txtNom, "gras", css, (place - w1 - wq) * O.k)
		local wn = TX(nom, "gras", css, 24 + w1, 68, th.texte, 0, 255)
		TX(v.txtQ2, "fort", css, 24 + w1 + wn, 68, th.texte, 0, D.T1)
	else
		TX(D.Tronquer(v.txtQ1, "fort", 21, place * O.k), "fort", 21, 24, 68, th.texte, 0, 255)
	end
	if v.txtGrade ~= "" then TX(D.Tronquer(v.txtGrade, "moyen", 14, place * O.k), "moyen", 14, 24, 90, th.texte, 0, D.T3) end


	for i, li in ipairs(p.raison) do TX(li, "moyen", 15.5, 24, p.baseRaison + (i - 1) * 21, th.texte, 0, D.T1) end
	TX(D.Tronquer(v.txtPar, "moyen", 14, place * O.k), "moyen", 14, 24, p.basePar, th.texte, 0, D.T3)



	local bw = (W - 48 - 12) / 2
	local by = p.yBoutons
	local cy = p.rang
	local dt = ctx.dt or 0.016
	if v.role == "votant" then
		local etatE, etatG = "actif", "actif"
		if v.vote == true then etatE, etatG = "choisi", "eteint"
		elseif v.vote == false then etatE, etatG = "eteint", "choisi" end


		boutonVote(ctx, "excl_oui", 24, by, bw, 46, "Exclure", "Exclure", v.pour, true, etatE, voterExclure)
		boutonVote(ctx, "excl_non", 24 + bw + 12, by, bw, 46, "Garder", "Garder", v.contre, false, etatG, voterGarder)
	else
		local base = by + 23 + 18 * 0.3975
		local x = 24
		x = x + TX("Exclure", "fort", 18, x, base, D.ROUGE_CLAIR, 0, 255) + 8
		x = x + TX(tostring(v.pour), "titre", 18, x, base, D.ROUGE_CLAIR, 0, 255) + 12
		x = x + TX("·", "fort", 18, x, base, th.texte, 0, D.T3) + 12
		x = x + TX("Garder", "fort", 18, x, base, th.texte, 0, D.T1) + 8
		x = x + TX(tostring(v.contre), "titre", 18, x, base, th.texte, 0, D.T1)

		local placeL = W - 24 - (x + 20)
		local l = D.Couper(v.txtLecture or "", "moyen", 14, placeL * O.k)
		local b0 = #l > 1 and (by + 23 - 9.5 + 5) or (by + 23 + 5)
		for i = 1, math.min(2, #l) do TX(l[i], "moyen", 14, W - 24, b0 + (i - 1) * 19, th.texte, 2, D.T2) end
	end


	for i = 1, 3 do
		pastilles[i] = D.Vers(pastilles[i], v.pour >= i and 1 or 0, 22, dt)
		local px = 24 + (i - 1) * 13
		D.Image("anneau", ux(px), uy(cy - 3.5), 7 * O.k, 7 * O.k, D.ROUGE_CLAIR, 0.55 * (1 - pastilles[i]))
		if pastilles[i] > 0.01 then D.Image("disque", ux(px), uy(cy - 3.5), 7 * O.k, 7 * O.k, D.ROUGE_CLAIR, pastilles[i]) end
	end
	local xr = 24 + 3 * 13 + 6

	local droite, wd = nil, 0
	local touche = ctx.touche or "C"
	local wt = D.LargeurTouche(touche, 12, 22) / O.k



	local ouverture = ctx.fond and v.t0 ~= nil and RealTime() - v.t0 < 10
	if v.role == "votant" and v.vote == nil and (ouverture or not ctx.curseur) then
		droite = "aide"
		wd = LX("Maintiens", "moyen", 14) + 6 + wt + 6 + LX("pour voter", "moyen", 14)
	elseif v.role == "votant" and v.vote ~= nil then
		droite = v.vote and "Ton vote" .. NBSP .. ": Exclure" or "Ton vote" .. NBSP .. ": Garder"
		wd = LX(droite, "fort", 14)
	end
	local regle = v.txtRegle
	if droite and xr + LX(regle, "moyen", 14) + 16 + wd > W - 24 then regle = v.txtRegleCourte end
	TX(regle, "moyen", 14, xr, cy + 5, th.texte, 0, D.T3)
	if droite == "aide" then
		local xd = W - 24 - wd
		xd = xd + TX("Maintiens", "moyen", 14, xd, cy + 5, th.texte, 0, D.T1) + 6
		D.Touche(touche, ux(xd), uy(cy - 11), 12, 22, 255)
		TX("pour voter", "moyen", 14, xd + wt + 6, cy + 5, th.texte, 0, D.T1)
	elseif droite then
		TX(droite, "fort", 14, W - 24, cy + 5, v.vote and D.ROUGE_CLAIR or ctx.vif, 2, 255)
	end
	return p.h
end
E.Carte = carte



local zonesHud, nZones = {}, 0
local survols, appuis = {}, {}
local surId, clicAvant = nil, false
local CTX = { fond = true }
local hLisse = nil

local function zoneHud(id, x, y, w, h, action)
	nZones = nZones + 1
	local z = zonesHud[nZones]
	if not z then z = {} zonesHud[nZones] = z end
	z.id, z.x, z.y, z.w, z.h, z.action = id, x, y, w, h, action
	if id == "excl_oui" then E.ZoneExclure = z end
end
local function survolHud(id) return survols[id] or 0 end
local function appuiHud(id) return appuis[id] or 0 end
CTX.zone, CTX.survol, CTX.appui = zoneHud, survolHud, appuiHud

local function toucheMenuC()
	local t = input.LookupBinding("+menu_context", true)
	return t and string.upper(t) or "C"
end

local function dessinerEncart(maint, dt)
	local v, fin = E.Vote, E.Fin
	local duree = CFG().Resultat or 5
	if fin and maint - fin.t > duree + 0.2 and not fin.fige then E.Fin, fin = nil, nil end
	if not v and not fin then hLisse = nil return end
	if v and not v.resteFige and v.finT < maint - 3 then E.Vote, v = nil, nil end
	if not v and not fin then return end
	if K.Menu and K.Menu.Ouvert and K.Menu.Ouvert() then return end

	local ke = math.max(D.k, 0.8)
	local W = 440
	local th = D.ThemeDe(LocalPlayer())
	local kAvant, tAvant, fAvant = D.k, D.T, D.Fondu
	D.k = ke
	D.PoserTheme(th)
	CTX.th, CTX.vif, CTX.dt = th, vifDe(th), dt
	CTX.curseur = vgui.CursorVisible()

	if E.Demo and E.Demo.curseur ~= nil then CTX.curseur = E.Demo.curseur end
	CTX.touche = toucheMenuC()
	O.k = ke


	local h = plan(v, fin, W).h
	hLisse = hLisse and D.Vers(hLisse, h, 18, dt) or h
	if math.abs(hLisse - h) < 0.5 then hLisse = h end


	local wpx, hpx = W * ke, hLisse * ke
	local x = math.floor((ScrW() - wpx) / 2)
	local y = math.floor(24 * ke)
	local Zr = KAVEN and KAVEN.Zones
	if Zr and Zr.Sous then
		y = Zr.Sous("police_exclusion", x, y, wpx, hpx, 24, math.floor(12 * ke))
		Zr.Poser("police_exclusion", x, y, wpx, hpx, 24)
	end


	local a = 1
	if v then
		a = D.Sortie((maint - v.t0) / 0.2)
		y = y - math.floor(8 * ke * (1 - a))
	elseif fin and not fin.fige then
		a = math.Clamp(1 - (maint - fin.t - duree) / 0.2, 0, 1)
	end
	O.x, O.y = x, y
	D.Fondu = a
	nZones = 0
	local ok, err = pcall(carte, v, fin, W, CTX, hLisse)
	D.k, D.Fondu = kAvant, fAvant
	D.PoserTheme(tAvant)
	if not ok then
		render.SetStencilEnable(false)
		error(err)
	end


	local mx, my = 0, 0
	if CTX.curseur then mx, my = gui.MousePos() end
	local nouveau = nil
	if CTX.curseur then
		for i = nZones, 1, -1 do
			local z = zonesHud[i]
			if mx >= z.x and mx <= z.x + z.w and my >= z.y and my <= z.y + z.h then nouveau = z break end
		end
	end
	local id = nouveau and nouveau.id or nil
	if id ~= surId then
		surId = id
		if id then D.Son("survol") end
	end
	local bas = CTX.curseur and input.IsMouseDown(MOUSE_LEFT) or false
	if E.Demo and E.Demo.survol then surId = E.Demo.survol end
	for _, cle in ipairs({ "excl_oui", "excl_non" }) do
		survols[cle] = D.Vers(survols[cle] or 0, surId == cle and 1 or 0, 18, dt)
		appuis[cle] = D.Vers(appuis[cle] or 0, (surId == cle and bas) and 1 or 0, 26, dt)
	end
	if bas and not clicAvant and nouveau and nouveau.action then nouveau.action() end
	clicAvant = bas
end



local function poserCouche()
	local H = K.Hud
	if not (H and H.Couche) then return false end
	H.Couche("exclusion", 35, dessinerEncart, { sousMenuC = true })
	return true
end
if not poserCouche() then timer.Simple(0, poserCouche) end
hook.Add("InitPostEntity", "KvnPolice_Exclusion", function() poserCouche() end)



local function sansAccents(s)
	s = string.lower(s or "")
	s = string.gsub(s, "[\195][\160-\165]", "a")
	s = string.gsub(s, "[\195][\168-\171]", "e")
	s = string.gsub(s, "[\195][\172-\175]", "i")
	s = string.gsub(s, "[\195][\178-\182]", "o")
	s = string.gsub(s, "[\195][\185-\188]", "u")
	s = string.gsub(s, "\195\167", "c")
	s = string.gsub(s, "[\195][\128-\143]", "a")
	return s
end

local function situation() return (E.Demo and E.Demo.sit) or E.Sit end

local listeVue, listeCle = {}, nil
local function collegues()
	local sit = situation()
	local brut = sit and istable(sit.collegues) and sit.collegues or nil
	if not brut then return nil end
	local cle = tostring(brut) .. "\1" .. (F.recherche or "")
	if cle == listeCle then return listeVue end
	listeCle, listeVue = cle, {}
	local r = sansAccents(F.recherche)
	for _, c in ipairs(brut) do
		if istable(c) and tonumber(c.e) and (r == "" or string.find(sansAccents(c.nom), r, 1, true)) then
			listeVue[#listeVue + 1] = c
		end
	end
	return listeVue
end

local function choisi()
	local sit = situation()
	for _, c in ipairs(sit and sit.collegues or {}) do
		if istable(c) and c.e == F.cible then return c end
	end
	return nil
end

local function choisir(e)
	F.cible = (F.cible ~= e) and e or nil
	F.confirmer = nil
end


local function longueurRaison()
	local s = string.gsub(F.raison or "", "[%z\1-\31\127]", " ")
	s = string.gsub(s, "%s+", " ")
	s = string.match(s, "^%s*(.-)%s*$") or ""
	return K.Longueur and K.Longueur(s) or #s
end

local function demander()
	local c = choisi()
	if not c then return end
	if not F.confirmer or RealTime() - F.confirmer > 4 then
		F.confirmer = RealTime()
		return
	end
	F.confirmer = nil
	F.envoye = RealTime()
	if E.Demo then
		F.retour = { ok = true, message = "Vote ouvert.", t = RealTime() }
		return
	end
	envoyer("EXCL_DEMANDER", { cible = c.e, raison = F.raison or "" })
end

local REGLES = {
	"Le vote dure 60" .. NBSP .. "s, sur l'écran des agents en service.",
	"Il faut 3 voix Exclure et la majorité des votants.",
	"Exclu" .. NBSP .. ": aucun métier de la gendarmerie pendant 1" .. NBSP .. "h.",
	"Ni toi ni lui ne votez.",
}

local CTXM = { fond = false }


function E.DessinerOnglet(U, maint)
	local demo = U.demo()
	if not demo and RealTime() - (F.demande or 0) > 2 then
		F.demande = RealTime()
		envoyer("EXCL_INFO", {})
	end
	local TH, VIF = U.theme(), U.vif()
	local L, Label = U.L, U.Label



	local PL = math.max(1, 0.8 / U.kk())
	local function T(texte, fam, css, ...) return U.T(texte, fam, css * PL, ...) end
	local function Tronq(texte, fam, css, w) return U.Tronq(texte, fam, css * PL, w) end
	local function milieu(y, h, css, fam) return U.milieu(y, h, css * PL, fam) end
	local CY, CH = U.CY, U.CH
	local sit = situation()
	local v = (E.Demo and E.Demo.vote) or E.Vote
	local cfg = CFG()


	local xl, wl = 28, 600
	local xr, wr = 644, 608
	U.Panneau(xl, CY, wl, CH)
	U.Panneau(xr, CY, wr, CH)

	if sit and sit.chef then

		local cx = xl + wl / 2
		U.Icone("cadenas", cx - 14, CY + 236, 28, TH.texte, D.T3)
		T(Tronq("Un chef est en ligne" .. NBSP .. ": " .. sit.chef .. ".", "gras", 17, wl - 64), "gras", 17, cx, CY + 300, TH.texte, 1, 255)
		T("Les renvois passent par lui, sur son PC du commissariat.", "moyen", 14, cx, CY + 326, TH.texte, 1, D.T2)
	else
		local bloque = v ~= nil
		Label("Qui ?", xl + 24, CY + 38)
		local cr = U.creerChamp("excl_recherche", 24, function(t) F.recherche = t end)
		if IsValid(cr) and not cr.kvnExcl then cr.kvnExcl = true cr:SetText(F.recherche or "") end
		local c = U.champ("excl_recherche", xl + 24, CY + 52, wl - 48, 40)
		if IsValid(c) and c:GetText() == "" then
			T("Cherche un collègue", "moyen", 15, xl + 24 + 14 + 3 / U.kk(), milieu(CY + 52, 40, 15, "moyen"), TH.texte, 0, D.T3)
		end
		local l = collegues()
		local ly, lh, rh = CY + 102, CH - 102 - 24, 46
		local xa, cw = xl + 24, wl - 48
		if l then
			local off, max = U.debutListe("excl_collegues", xa, ly, cw, lh, #l * rh)
			for i, j in ipairs(l) do
				local ry = ly + (i - 1) * rh - off
				if ry + rh > ly and ry < ly + lh then
					local id = "exc" .. j.e
					local s = bloque and 0 or U.survol(id)
					local estChoisi = F.cible == j.e
					local aL = bloque and 0.45 or 1
					if estChoisi then
						U.Boite(xa, ry, cw, rh - 4, 12, VIF, 26 * aL)
						U.Filet(xa, ry, cw, rh - 4, 12, VIF, 120 * aL)
					elseif s > 0.01 then
						U.Boite(xa, ry, cw, rh - 4, 12, TH.verre, 12 * s)
					end
					local droite = j.colonel and "colonel en ligne" or ((tonumber(j.protege) and j.protege > 0) and ("protégé encore " .. D.Duree(j.protege)) or nil)
					local wd = droite and L(droite, "fort", 14 * PL) or 0
					local mid = milieu(ry, rh - 4, 15, "gras")
					local wNom = T(Tronq(j.nom or "?", "gras", 15, cw - 28 - wd - 90), "gras", 15, xa + 14, mid, TH.texte, 0, 255 * aL)
					local sous = ((j.grade or "") ~= "" and (j.grade .. " · ") or "") .. (j.unite or "")
					T(Tronq(sous, "moyen", 14, cw - 28 - wd - wNom - 20), "moyen", 14, xa + 14 + wNom + 10, mid, TH.texte, 0, D.T3 * aL)
					if droite then T(droite, "fort", 14, xa + cw - 14, milieu(ry, rh - 4, 14, "fort"), TH.texte, 2, D.T3 * aL) end
					if not bloque then U.zoneListe(id, xa, ry, cw, rh - 4, ly, lh, choisir, j.e) end
				end
			end
			U.finListe(xa, ly, cw, lh, off, max)
			if #l == 0 then
				local vide = (F.recherche or "") ~= "" and "Personne ne porte ce nom." or "Aucun collègue en service."
				T(vide, "moyen", 14, xa + cw / 2, ly + 40, TH.texte, 1, D.T3)
			end
		else
			T("La liste arrive.", "moyen", 14, xa + cw / 2, ly + 40, TH.texte, 1, D.T3)
		end
	end


	local ax, ay, aw, ah = xr + 24, CY + 24, wr - 48, 84
	U.Boite(ax, ay, aw, ah, 14, D.ROUGE, 14)
	U.Filet(ax, ay, aw, ah, 14, D.ROUGE, 90)
	U.Icone("alerte", ax + 20, ay + ah / 2 - 11, 22, D.ROUGE_CLAIR, 1)
	T("Tout abus sera lourdement sanctionné.", "gras", 18, ax + 58, ay + 37, D.ROUGE_CLAIR, 0, 255)

	T("Ta demande, ta raison et chaque vote sont lus par le staff.", "moyen", 14, ax + 58, ay + 63, TH.texte, 0, D.T2)

	local function regles(y0)
		for i, r in ipairs(REGLES) do
			local base = y0 + (i - 1) * 30 * PL
			U.Img("disque", xr + 26, base - 7.5 * PL, 5, 5, TH.texte, D.T3)
			T(r, "moyen", 14, xr + 40, base, TH.texte, 0, D.T2)
		end
	end

	if sit and sit.chef then
		Label("Le vote, sans chef en ligne", xr + 24, CY + 150)
		regles(CY + 184)
		return
	end

	if v then

		Label("Vote en cours", xr + 24, CY + 150)

		local kk = U.kk()
		local ke = math.max(kk, 0.8)
		O.x, O.y, O.k = U.ex(xr + 24), U.ey(CY + 164), ke
		CTXM.th, CTXM.vif, CTXM.dt = TH, VIF, 0.016
		CTXM.curseur = true
		CTXM.zone, CTXM.survol, CTXM.appui = U.zoneEcran, U.survol, U.appui
		local kAvant = D.k
		D.k = ke
		local ok, err = pcall(carte, v, nil, (wr - 48) * kk / ke, CTXM)
		D.k = kAvant
		if not ok then error(err) end
		T("Un vote est déjà en cours.", "fort", 14, xl + 24, milieu(CY + CH - 24 - 46, 46, 14, "fort"), TH.texte, 0, D.T2)
		return
	end


	Label("Pourquoi ?", xr + 24, CY + 148)
	local cz = U.creerChamp("excl_raison", cfg.RaisonMax or 120, function(t) F.raison = t F.confirmer = nil end)
	if IsValid(cz) and not cz.kvnExcl then
		cz.kvnExcl = true
		cz:SetMultiline(true)
		cz:SetText(F.raison or "")
		F.champRaison = cz
	end

	local fy, fh = CY + 162, 176
	local champRaison = U.champ("excl_raison", xr + 24, fy, wr - 48, fh)
	if IsValid(champRaison) then
		local police = D.Police("moyen", 15 * PL)
		if champRaison.kvnExclPolice ~= police then champRaison:SetFont(police) champRaison.kvnExclPolice = police end
	end
	if IsValid(champRaison) and champRaison:GetText() == "" then
		T("Ce qu'il a fait, quand, devant qui. Tes collègues le liront.", "moyen", 15, xr + 24 + 14 + 3 / U.kk(), fy + 24, TH.texte, 0, D.T3)
	end
	local n = longueurRaison()
	local min, max = cfg.RaisonMin or 10, cfg.RaisonMax or 120
	T(n .. " / " .. max, "moyen", 14, xr + wr - 24, fy + fh + 22, n >= min and VIF or TH.texte, 2, n >= min and 255 or D.T3)


	regles(fy + fh + 58)


	local bw, bh = 220, 46
	local by = CY + CH - 24 - bh
	local c = choisi()
	local enService = tonumber(sit and sit.enService) or 0
	local liste = sit and istable(sit.collegues) and sit.collegues or {}
	local votants = math.max(0, #liste - 1)
	local etat, ce, ae = nil, TH.texte, D.T3
	local pret = false
	local r = F.retour
	if r and RealTime() - r.t < 6 then
		etat, ce, ae = r.message, r.ok and VIF or D.ROUGE_CLAIR, 255
	elseif not sit then
		etat = "Choisis un collègue et écris la raison."
	elseif tonumber(sit.delai) and sit.delai > 0 then
		etat, ae = "Tu pourras demander un autre vote dans " .. math.max(1, math.ceil(sit.delai / 60)) .. NBSP .. "min.", D.T2
	elseif enService < (cfg.MinService or 3) then
		etat, ae = "Il faut au moins " .. (cfg.MinService or 3) .. " agents en service pour ouvrir un vote (vous êtes " .. enService .. ").", D.T2
	elseif c and c.colonel then
		etat, ae = "Le Commandant du GIGN est en ligne" .. NBSP .. ": c'est à lui de décider pour " .. (c.nom or "lui") .. ".", D.T2
	elseif c and tonumber(c.protege) and c.protege > 0 then
		etat, ae = (c.nom or "Ce collègue") .. " a été gardé il y a moins de " .. math.floor((cfg.Protection or 600) / 60) .. NBSP .. "min.", D.T2
	elseif not c then
		etat = n >= min and "Choisis un collègue." or "Choisis un collègue et écris la raison."
	elseif n < min then
		local reste = min - n
		etat, ae = "Encore " .. reste .. " caractère" .. (reste > 1 and "s" or "") .. ".", D.T2
	elseif n > max then
		etat, ae = "La raison fait au plus " .. max .. " caractères.", D.T2
	elseif F.confirmer and RealTime() - F.confirmer < 4 then
		etat, ce, ae = "Clique encore pour ouvrir le vote contre " .. (c.nom or "lui") .. ".", D.ROUGE_CLAIR, 255
		pret = true
	else
		pret = true
		if votants < (cfg.MinExclure or 3) then
			etat, ae = (c.nom or "?") .. " · " .. votants .. " collègue" .. (votants > 1 and "s voteront" or " votera") .. NBSP .. ": l'exclusion ne pourra pas passer.", D.T2
		else
			etat, ae = (c.nom or "?") .. " · " .. votants .. " collègues voteront", D.T1
		end
	end
	if F.envoye and RealTime() - F.envoye < 1.5 then pret = false end
	local confirmer = pret and F.confirmer and RealTime() - F.confirmer < 4
	U.Bouton("excl_ouvrir", xr + wr - 24 - bw, by, bw, bh, confirmer and "Confirmer" or "Ouvrir le vote", "danger", pret, demander, nil, 16)
	local largeurEtat = wr - 48 - bw - 20
	local lignes = D.Couper(etat, "fort", 14 * PL, U.px(largeurEtat))
	if #lignes <= 1 then
		T(etat, "fort", 14, xr + 24, milieu(by, bh, 14, "fort"), ce, 0, ae)
	else

		local b0 = milieu(by, bh, 14, "fort") - 9.5 * PL
		for i = 1, math.min(2, #lignes) do T(lignes[i], "fort", 14, xr + 24, b0 + (i - 1) * 19 * PL, ce, 0, ae) end
	end
end




local RAISON = "Tire sur ses collègues depuis la prise de service, deux morts au commissariat à 21" .. NBSP .. "h" .. NBSP .. "40."
local RAISON_LONGUE = "Refuse tous les ordres, sort le fourgon sans appel et a tué deux collègues au commissariat devant témoins vers 21" .. NBSP .. "h" .. NBSP .. "40."


local function nomGrade(n)
	local g = K.InfoGrade and K.InfoGrade(n)
	return g and g.nom or ""
end
local function colleguesDemo()
	return {
		{ e = 3, nom = "Raven", grade = nomGrade(2), unite = "Gendarmerie" },
		{ e = 4, nom = "Nyxa", grade = nomGrade(6), unite = "GIGN" },
		{ e = 5, nom = "Kenzo", grade = nomGrade(7), unite = "BAC" },
		{ e = 6, nom = "Sly", grade = nomGrade(1), unite = "Gendarmerie" },
		{ e = 7, nom = "Akira", grade = nomGrade(3), unite = "Gendarmerie" },
		{ e = 8, nom = "Wolfie", grade = nomGrade(4), unite = "Gendarmerie" },
		{ e = 9, nom = "Blaze", grade = nomGrade(8), unite = "GIGN" },
	}
end
local CIBLE, DEMANDEUR, NOM_LONG = "Raven", "Tango", "LeFantômeDuQuaiNord_77"

local function voteDemo(role, vote, pour, contre, raison, nom)
	local v = lireVote({ id = 1, role = role, vote = vote, pour = pour, contre = contre, votants = 7, min = 3, duree = 60, reste = 47,
		raison = raison or RAISON, cible = { nom = nom or CIBLE, grade = nomGrade(2), unite = "Gendarmerie" },
		par = { nom = DEMANDEUR, grade = nomGrade(4) } }, nil)
	v.resteFige = 47
	v.t0 = RealTime() - 1
	return v
end

local function finDemo(resultat, role)
	local f = { id = 1, resultat = resultat, pour = resultat == "exclu" and 4 or 2, contre = resultat == "exclu" and 1 or 3,
		sans = 2, cible = CIBLE, raison = RAISON, role = role, t = RealTime() - 1, fige = true }
	preparerFin(f)
	return f
end


function E.Demonstrer(quoi)
	quoi = quoi or "v1"
	E.Demo, E.Vote, E.Fin = nil, nil, nil
	F.retour, F.confirmer, F.envoye = nil, nil, nil
	if quoi == "stop" then
		if K.Menu and K.Menu.Ouvert and K.Menu.Ouvert() then K.Menu.Fermer() end
		return
	end
	local encarts = {
		v1 = function() return voteDemo("votant", nil, 2, 1) end,
		survol = function() return voteDemo("votant", nil, 2, 1) end,
		v3 = function() return voteDemo("votant", true, 3, 1) end,
		garder = function() return voteDemo("votant", false, 2, 2) end,
		cible = function() return voteDemo("cible", nil, 2, 1) end,
		demandeur = function() return voteDemo("demandeur", nil, 2, 1) end,
		temoin = function() return voteDemo("temoin", nil, 2, 1) end,
		long = function() return voteDemo("votant", nil, 2, 1, RAISON_LONGUE) end,
		nomlong = function() return voteDemo("votant", nil, 2, 1, nil, NOM_LONG) end,
	}
	local fins = { exclu = { "exclu" }, garde = { "garde" }, annule = { "annule" }, exclu_cible = { "exclu", "cible" } }
	if encarts[quoi] then

		local curseur
		if quoi == "survol" then curseur = true elseif quoi == "v1" then curseur = false end
		E.Demo = { encart = true, curseur = curseur, survol = quoi == "survol" and "excl_oui" or nil }
		E.Vote = encarts[quoi]()
		return
	end
	if fins[quoi] then
		E.Demo = { encart = true }
		E.Fin = finDemo(fins[quoi][1], fins[quoi][2])
		return
	end

	local liste = colleguesDemo()
	local sit = { enService = 1 + #liste, collegues = liste }
	F.recherche, F.cible, F.raison = "", 3, RAISON
	local d = { sit = sit }
	if quoi == "court" then F.raison = "Tire sur"
	elseif quoi == "vide" then F.cible, F.raison = nil, ""
	elseif quoi == "confirmer" then F.confirmer = RealTime() + 3600
	elseif quoi == "chef" then sit.chef = DEMANDEUR
	elseif quoi == "peu" then sit.enService, sit.collegues = 2, { liste[1] }
	elseif quoi == "encours" then d.vote = voteDemo("votant", nil, 2, 1)
	elseif quoi == "delai" then sit.delai = 7 * 60 - 20
	elseif quoi == "protege" then
		liste[1].protege = 8 * 60
	elseif quoi == "chargement" then d.sit = nil F.cible = nil
	end
	E.Demo = d
	if IsValid(F.champRaison) then F.champRaison:SetText(F.raison) end
	local demos = K.Pages and K.Pages.Demos
	if demos and demos.menu then
		local M = demos.menu({ "exclusion", "policier" })

		if M and M.demo and quoi ~= "peu" then
			local eff = { { e = 1, nom = "Nox", grade = 4, metier = "policier" } }
			for _, c in ipairs(liste) do eff[#eff + 1] = { e = c.e, nom = c.nom, grade = 2, metier = "policier" } end
			M.demo.effectif = eff
		end

		if quoi == "peu" and M and M.demo then
			M.demo.effectif = { { e = 1, nom = "Nox", grade = 4, metier = "policier" }, { e = 3, nom = "Raven", grade = 2, metier = "policier" } }
		end

		F.champRaison = nil
	end
end


hook.Add("Think", "KvnPolice_ExclusionDemo", function()
	if E.Demo and not E.Demo.encart and not (K.Menu and K.Menu.panel) then E.Demo = nil end
end)

