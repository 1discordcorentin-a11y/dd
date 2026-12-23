-- oink.industries
-- lua source: addons/kvn_menu_armes/lua/kvn_menu_armes/cl_menu.lua




















KVN_MA = KVN_MA or {}
local M = KVN_MA
local D = M.Dessin
local A = M.Arme
local V = M.Vignettes
local K = M.Couleurs

M.Reglages({

	["quai.l"] = 132, ["quai.h"] = 96, ["quai.ecart"] = 4, ["quai.bas"] = 22,

	["tuile.l"] = 176, ["tuile.h"] = 174, ["tuile.ecart"] = 10,
	["skin.l"] = 252,
	["pre.l"] = 248,
	["bande.tete"] = 52, ["bande.marge"] = 40,



	["fiche.x"] = 36, ["fiche.y"] = 26, ["fiche.l"] = 372, ["stats.pas"] = 23, ["stats.barre"] = 136,
	["stats.marge"] = 4,


	["verre.passes"] = 3, ["verre.force"] = 5, ["verre.teinte"] = 0.72, ["verre.teinte.bande"] = 0.80,
	["anneau"] = 1,

	["photo.ombre"] = 0.5,
	["photo.ombre.dx"] = 2, ["photo.ombre.dy"] = 6,
	["tuile.lueur"] = 0.16,
	["tuile.scene"] = 0,
	["skin.icone"] = 0,
})
local R = M.R

local ENCRE_TURQUOISE = Color(6, 48, 46)
local MEDAILLON = Color(22, 150, 142)
local POSEE_HAUT, POSEE_BAS = Color(26, 92, 100), Color(12, 48, 58)
local SCENE_SKIN = Color(16, 22, 30)
local PANNEAU_HAUT, PANNEAU_BAS = Color(15, 38, 48), Color(8, 22, 30)



M.Menu = M.Menu or nil


function M.MenuDe(arme)
	local m = M.Menu
	if m and IsValid(m.panneau) and m.arme == arme then return m end
	return nil
end

local function demo() return GetGlobalBool("kvn_menu_armes_demo", false) end
M.Demo = demo

local function solde()
	if demo() then return LocalPlayer():GetNWInt("kvn_menu_armes_kristaux", 0) end
	local C = KAVEN and KAVEN.Credits
	return C and C.Etat and tonumber(C.Etat.solde) or nil
end



local zones = {}

local function zone(x, y, w, h, quoi, a, b)
	zones[#zones + 1] = { x = x, y = y, w = w, h = h, quoi = quoi, a = a, b = b }
end

local function sous(mx, my)
	for i = #zones, 1, -1 do
		local z = zones[i]
		if mx >= z.x and mx <= z.x + z.w and my >= z.y and my <= z.y + z.h then return z end
	end
	return nil
end
M.Zones = function() return zones end
M.Sous = sous



local function curseur(menu)
	local p = menu.pilote

	if p and system.HasFocus() then
		menu.pilote = nil
		p = nil
	end
	if p then
		local b = p.balai
		if b then
			local k = (RealTime() - b.t0) / b.duree
			if k >= b.allers then
				p.balai = nil
				k = b.allers
			end
			local seg = math.min(math.floor(k), b.allers - 1)
			local f = k - seg
			if seg % 2 == 1 then f = 1 - f end
			p.x, p.y = Lerp(f, b.x0, b.x1), Lerp(f, b.y0, b.y1)
		elseif p.suit then

			p.x, p.y = -1, -1
			for _, z in ipairs(zones) do

				if z.quoi == p.suit.quoi and z.a == p.suit.a then p.x, p.y = z.x + z.w / 2, z.y + z.h * ((z.quoi == "piece") and 0.28 or 0.6) end
			end
		end
		return p.x or -1, p.y or -1
	end
	if not system.HasFocus() then return -1, -1 end
	return input.GetCursorPos()
end


local function glisser(menu, cle, cible, vitesse)
	local t = menu.anim
	local v = t[cle]
	if v == nil then v = cible end
	v = v + (cible - v) * math.min(1, FrameTime() * (vitesse or 16))
	if math.abs(cible - v) < 0.002 then v = cible end
	t[cle] = v
	return v
end




local function quaiDe(menu)
	local m = menu.m

	if menu.quaiListe and menu.quaiVersion == m.casesVersion then return menu.quaiListe end
	local l = {}
	for _, e in ipairs(m.emps) do
		if not e.ferme then l[#l + 1] = { genre = "case", e = e, nom = e.nom } end
	end
	local autres = 0
	for _, e in ipairs(m.autres) do
		if not e.ferme then autres = autres + 1 end
	end
	if autres > 0 then l[#l + 1] = { genre = "autres", nom = "Autres" } end
	if isfunction(menu.arme.GetPresets) then l[#l + 1] = { genre = "pre", nom = "Préréglages", apart = true } end
	menu.quaiListe, menu.quaiVersion = l, m.casesVersion

	for k = 1, 24 do menu.anim["case" .. k], menu.anim["caseS" .. k] = nil, nil end
	return l
end

local function filtresDe(e)
	local f = M.Filtres[e.genre]
	if not f or #e.pieces <= M.SeuilFiltres then return nil end
	return f
end



local function bandeDe(menu)
	local c = menu.bandeCache
	if c and c.e == menu.e and c.filtre == menu.filtre and c.vue == menu.vue and c.pre == menu.pre then return c.l end
	local l = {}
	if menu.vue == "pre" then
		l[1] = { enregistrer = true }
		for _, pr in ipairs(menu.pre or {}) do l[#l + 1] = { pr = pr } end
	elseif menu.e then
		local e = menu.e
		local test
		for _, f in ipairs(filtresDe(e) or {}) do
			if f.id == menu.filtre then test = f.test end
		end
		for _, p in ipairs(e.pieces) do
			if not test or (p.t and test(p.t, p.att)) then l[#l + 1] = { p = p } end
		end
	end
	menu.bandeCache = { e = menu.e, filtre = menu.filtre, vue = menu.vue, pre = menu.pre, l = l }
	return l
end

local function fermerBande(menu, son)
	if not (menu.vue or menu.carte) then return end
	A.AnnulerApercu(menu.m)
	menu.e, menu.vue, menu.carte, menu.cible, menu.horsDepuis = nil, nil, nil, nil, nil
	menu.tBande = RealTime()
	menu.util = { tour = 0, roule = 0, zoom = 0 }

	zones = {}
	if son then M.Son("clic") end
end
M.FermerBande = fermerBande
M.FermerPlateau = fermerBande

local function ouvrir(menu, vue, e)
	A.AnnulerApercu(menu.m)
	menu.vue, menu.e = vue, e
	menu.carte = nil
	menu.tBande = RealTime()
	menu.cible, menu.horsDepuis = nil, nil
	menu.filtre = "tous"
	menu.defil, menu.defilCible = 0, 0
	menu.bandeCache = nil
	menu.util = { tour = 0, roule = 0, zoom = 0 }
	zones = {}
	M.Son("tiroir")

	menu.montrerPosee = true
end


local function ouvrirCase(menu, e)
	if menu.vue == "case" and menu.e == e and not menu.carte then
		fermerBande(menu, true)
		return
	end
	ouvrir(menu, e.autres and "autres" or "case", e)
	if e.autres then menu.dernierAutre = e end
end
M.OuvrirCase = ouvrirCase







local function photoDePrereglage(menu, pr)
	local m = menu.m
	local classe = IsValid(m.arme) and m.arme:GetClass() or "?"
	local skin = ""
	for _, e in ipairs(m.emps) do
		if e.genre == "skin" then skin = tostring(A.Posee(m, e)) end
	end
	pr.vig = A.PhotoArbre(m, "config:" .. classe .. ":" .. pr.fichier .. ":" .. util.CRC(pr.code or "") .. ":" .. skin, function() return A.ArbreAvecSkin(m, pr) end)
end

local function chargerPrereglages(menu)
	local m = menu.m
	local l = {}
	for _, pr in ipairs(A.Prereglages(m)) do
		pcall(A.ArbreDePrereglage, m, pr)
		if pr.defaut or pr.perso or (pr.nombre or 0) > 0 then
			photoDePrereglage(menu, pr)
			l[#l + 1] = pr
		end
	end
	menu.pre = l
	menu.bandeCache = nil
end


local function ouvrirVue(menu, vue)
	if menu.vue == vue and not menu.carte then
		fermerBande(menu, true)
		return
	end
	if vue == "autres" then
		local e = menu.dernierAutre
		if not e or e.ferme then
			e = nil
			for _, e2 in ipairs(menu.m.autres) do
				if not e2.ferme then
					e = e2
					break
				end
			end
		end
		if not e then return end
		ouvrir(menu, "autres", e)
		menu.dernierAutre = e
	elseif vue == "pre" then
		ouvrir(menu, "pre", nil)
		chargerPrereglages(menu)
	end
end
M.OuvrirVue = ouvrirVue

local function message(menu, texte, bon)
	menu.message = { texte = texte, t0 = RealTime(), bon = bon }
end






local function suivreSurvol(menu, survol)
	local m = menu.m
	if not menu.vue or menu.carte or menu.fermeture or menu.fermant then return end

	if menu.cadrage then return end
	local e = menu.e
	local dessus
	if survol and survol.quoi == "piece" and survol.b == e then dessus = survol.a end
	if survol and (survol.quoi == "pre" or survol.quoi == "pre_suppr") and menu.vue == "pre" then dessus = survol.a end
	if dessus then
		if menu.cible ~= dessus then
			menu.cible = dessus
			M.Son("survol")
		end
		menu.horsDepuis = nil
	elseif survol and (survol.quoi == "bande" or survol.quoi == "filtre" or survol.quoi == "onglet" or survol.quoi == "fleche" or survol.quoi == "enregistrer"
			or survol.quoi == "mode") then
		menu.horsDepuis = nil
	else
		menu.horsDepuis = menu.horsDepuis or RealTime()
		if menu.cible and RealTime() - menu.horsDepuis > 0.15 then menu.cible = nil end
	end
	local c = menu.cible

	if c and c.bloque then c = nil end


	if menu.muet then
		if not menu.cible or (dessus and dessus ~= menu.muet) then menu.muet = nil elseif c == menu.muet then c = nil end
	end
	local skin = e and e.genre == "skin"
	if not skin and RealTime() - (m.dernierRebuild or 0) < A.PAS then return end
	if c and menu.vue == "pre" then
		A.PrereglageApercu(m, c)
	elseif c and e then
		A.Apercu(m, e, c)
	elseif m.vrai or m.apercuSkin then
		A.AnnulerApercu(m)
	else
		m.apercu = nil
	end
end



local function ouvrirCarte(menu, e, p)

	A.Apercu(menu.m, e, p)
	menu.cible = p
	menu.carte = { e = e, p = p, t0 = RealTime() }
	M.Son("clic")
end
M.OuvrirCarte = ouvrirCarte



local function debloquer(menu)
	local c = menu.carte
	if not c or c.attente then return end
	local el = c.p.elite
	if not el then return end
	c.attente = RealTime()
	M.Son("clic")
	if demo() then
		net.Start("kvn_menu_armes_demo")
		net.WriteString("debloquer")
		net.WriteString(el.id)
		net.SendToServer()
		return
	end
	local N = KAVEN and KAVEN.Net
	if N and N.Envoyer and el.article then
		N.Envoyer("kvn.credits.acheter", { genre = "vie", quoi = el.article, source = "menu_arme", majeur = false })
	end
end
M.Debloquer = debloquer

local function recharger(menu)
	M.Son("clic")
	if demo() then
		net.Start("kvn_menu_armes_demo")
		net.WriteString("recharger")
		net.WriteString("")
		net.SendToServer()
		return
	end
	local C = KAVEN and KAVEN.Credits
	if C and C.Ouvrir then C.Ouvrir({}) elseif KAVEN and KAVEN.Boutique and KAVEN.Boutique.Ouvrir then KAVEN.Boutique.Ouvrir({}, "menu_arme") end
end

local function reussite(att)
	local menu = M.Menu
	if not (menu and IsValid(menu.panneau)) then return end
	local c = menu.carte
	local e, p = c and c.e, c and c.p
	if not p then

		for _, e2 in ipairs(menu.m.tous) do
			for _, p2 in ipairs(e2.pieces) do
				if p2.att == att then e, p = e2, p2 end
			end
		end
	end
	if c then c.attente = nil end
	M.Son("debloque")
	menu.carte = nil
	if not p then return end

	p.verrou, p.etat, p.prix = nil, "libre", nil
	menu.fete = { t0 = RealTime(), i = e.i }
	A.Poser(menu.m, e, p)
	menu.eclair = { p = p, t0 = RealTime() }
end

net.Receive("kvn_menu_armes_demo", function()
	local quoi = net.ReadString()
	local att = net.ReadString()
	local menu = M.Menu
	if quoi == "debloque" then
		reussite(att)
	elseif quoi == "refus" and menu and menu.carte then
		menu.carte.attente = nil
		M.Son("manque")
	elseif quoi == "solde" and menu and menu.carte then
		menu.carte.attente = nil
		M.Son("pose")
	end
end)

hook.Add("KavenCreditsResultat", "kvn_menu_armes", function(r)
	if not (istable(r) and r.source == "menu_arme") then return end
	local menu = M.Menu
	if r.etat == "paye" then
		for _, e in ipairs(M.Elites) do
			if e.article == r.quoi then
				reussite(e.id)
				return
			end
		end
	elseif menu and menu.carte then
		menu.carte.attente = nil
		M.Son("manque")
	end
end)



local RARETE_SON = { S = "mythique", M = "mythique", L = "legendaire", E = "epique", R = "rare" }



local function photo(menu, p, cx, cy, mw, mh, s, alpha, ombre)
	if p.image and p.icone and not p.icone:IsError() then
		local c = math.min(mw, mh) * 0.94
		surface.SetMaterial(p.icone)
		surface.SetDrawColor(255, 255, 255, alpha)
		surface.DrawTexturedRect(math.floor(cx - c / 2), math.floor(cy - c / 2), math.floor(c), math.floor(c))
		return true
	end
	if p.skin and p.att and R["skin.icone"] == 1 and p.icone and not p.icone:IsError() then


		local h = math.min(mh, mw * 0.6)
		local w = h / 0.6
		surface.SetMaterial(p.icone)
		surface.SetDrawColor(255, 255, 255, alpha)
		surface.DrawTexturedRectUV(cx - w / 2, cy - h / 2, w, h, 0, 0.2, 1, 0.8)
		return true
	end
	if p.vig and R["vig.active"] == 1 then
		local e = V.Demander(p.vig)
		if e.pret then

			if e.quand then alpha = math.floor(alpha * math.Clamp((RealTime() - e.quand) / 0.18, 0, 1)) end
			if ombre ~= false and R["photo.ombre"] > 0 then
				V.PoserOmbre(e, cx + R["photo.ombre.dx"] * s, cy + R["photo.ombre.dy"] * s, mw, mh, math.floor(alpha * R["photo.ombre"]))
			end
			V.Poser(e, cx, cy, mw, mh, alpha)
			return true
		end
		if e.essais < 3 then

			for i = -1, 1 do D.disque(cx + i * 14 * s, cy, 3.5 * s, K.clair, math.floor(alpha * 0.35)) end
			return false
		end

		if p.icone and not p.icone:IsError() then
			D.imageDans(p.icone, cx, cy, mw * 0.8, mh * 0.8, math.floor(alpha * 0.8))
			return true
		end
	end

	local r = math.min(mw, mh) * 0.4
	D.disque(cx, cy + 3 * s, r + 3 * s, K.encre, alpha)
	D.disque(cx, cy, r + 3 * s, K.encre, alpha)
	D.disque(cx, cy, r, K.accentFonce, alpha)
	D.disque(cx, cy - r * 0.08, r * 0.86, MEDAILLON, alpha)
	if p.icone and not p.icone:IsError() then
		surface.SetMaterial(p.icone)
		surface.SetDrawColor(244, 247, 243, alpha)
		local t = r * 1.36
		surface.DrawTexturedRect(cx - t / 2, cy - t / 2, t, t)
	end
	return true
end



local function nombre(v, decimales)
	if not v then return "-" end
	if decimales and decimales > 0 then
		return (string.gsub(string.format("%." .. decimales .. "f", v), "%.", ","))
	end
	return tostring(math.floor(v + 0.5))
end
















local MAJ = { degats = "DÉGÂTS", cadence = "CADENCE", portee = "PORTÉE", recul = "RECUL", visee = "VISÉE", chargeur = "CHARGEUR", recharge = "RECHARGE" }


local largeurs = {}
local function texteEspace(t, police, x, y, c, esp, alpha, ay)

	if largeurs.h ~= ScrH() then largeurs = { h = ScrH() } end
	local l = largeurs[police]
	if not l then
		l = {}
		largeurs[police] = l
	end
	local x0 = x
	for car in string.gmatch(t, "[%z\1-\127\194-\244][\128-\191]*") do
		local w = l[car]
		if not w then
			w = D.largeur(car, police)
			l[car] = w
		end
		D.texte(car, police, x, y, c, TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_CENTER, alpha)
		x = x + w + esp
	end
	return x - x0 - esp
end

local function geometrieFiche(menu, W, H, s)
	local m = menu.m
	local st = A.Stats(m)

	local deja = menu.ficheGeo
	if deja and deja.st == st and deja.H == H and deja.version == M.ReglagesVersion then return deja end
	local lignes = {}
	for _, d in ipairs(A.Lignes) do
		local reel, vu = st.reel[d.id], st.vu[d.id]
		if reel or vu then
			local change = reel and vu and math.abs(vu - reel) > (d.decimales and 0.04 or 0.4)

			lignes[#lignes + 1] = { d = d, reel = reel, vu = vu, change = change,
				ka = "fiche.a." .. d.id, kb = "fiche.b." .. d.id, kc = "fiche.c." .. d.id, km = "fiche.m." .. d.id }
		end
	end
	local x, y, w = math.floor(R["fiche.x"] * s), math.floor(R["fiche.y"] * s), math.floor(R["fiche.l"] * s)
	local yStats = y + math.floor(104 * s)
	local pas = R["stats.pas"] * s
	local h = yStats - y + #lignes * pas + math.floor(13 * s)
	menu.ficheGeo = { x = x, y = y, w = w, h = h, lignes = lignes, st = st, yStats = yStats, pas = pas, H = H, version = M.ReglagesVersion }
	return menu.ficheGeo
end



local function mesuresDe(menu, li, lb, mx, s)
	local d = li.d
	local seuil = d.decimales and 0.04 or 0.4
	local reel = li.reel or li.vu
	local vu = li.change and li.vu or reel
	local nue = mx and mx.base[d.id] or nil
	local sommet = mx and mx.max[d.id] or nil

	local pose = nue ~= nil and math.abs(reel - nue) > seuil

	local echelle = A.Echelle(d, reel, nue, sommet)
	local wa, wb, wc = lb * A.Barre(d, pose and nue or reel, echelle), lb * A.Barre(d, reel, echelle), lb * A.Barre(d, vu, echelle)
	local mini = 3 * s
	if pose and math.abs(wb - wa) < mini then wb = wa + (((reel - nue) * d.sens > 0) and mini or -mini) end
	if li.change and math.abs(wc - wb) < mini then wc = wb + (((vu - reel) * d.sens > 0) and mini or -mini) end
	local wm = math.max(sommet and lb * A.Barre(d, sommet, echelle) or 0, wa, wb, wc)
	wa, wb, wc = glisser(menu, li.ka, wa, 14), glisser(menu, li.kb, wb, 14), glisser(menu, li.kc, wc, 18)
	wm = math.max(glisser(menu, li.km, wm, 14), wa, wb, wc)
	return { d = d, reel = reel, vu = vu, nue = nue, sommet = sommet, pose = pose, change = li.change, wa = wa, wb = wb, wc = wc, wm = wm,
		connu = nue ~= nil and sommet ~= nil, aGagner = nue ~= nil and sommet ~= nil and math.abs(sommet - nue) > seuil,
		atteint = sommet ~= nil and not M.Max.Mieux(d, sommet, vu) }
end







local function jauge(menu, v, x, y, lb, hb, alpha, kf, s)
	local r = hb / 2
	local wa, wb, wc, wm = v.wa, v.wb, v.wc, v.wm

	if v.connu then
		D.boite(x, y, math.max(hb, wm), hb, r, K.craie, math.floor(alpha * (0.08 + 0.15 * kf)))
	else
		D.boite(x, y, lb, hb, r, K.craie, math.floor(alpha * 0.08))
	end

	local souffle = 0.8 + 0.2 * math.sin(RealTime() * 5.2)
	local haut = math.max(wb, wc)

	if wc > wb + 0.5 then

		D.boite(x, y, math.max(hb, wc), hb, r, K.clair, math.floor(alpha * souffle))
	elseif wc < wb - 0.5 then

		D.boite(x, y, math.max(hb, wb), hb, r, K.mal, math.floor(alpha * souffle))
	end

	local acquis = math.min(wb, wc)
	if wb > wa + 0.5 and acquis > wa + 0.5 then D.boite(x, y, math.max(hb, acquis), hb, r, K.accent, alpha) end

	D.boite(x, y, math.max(hb, math.min(wa, wb, wc)), hb, r, K.craie, alpha)

	if wa > haut + 0.5 then
		local hf = math.max(2, math.floor(hb * 0.34 + 0.5))
		D.rect(x + haut + 2 * s, y + (hb - hf) / 2, math.max(1, wa - haut - 2 * s), hf, K.mal, math.floor(alpha * 0.85))
	end
	return haut
end




local function ecartDe(v)
	local d = v.d
	if v.change then
		local e = v.vu - v.reel
		return (e > 0 and "+" or "–") .. nombre(math.abs(e), d.decimales), (e * d.sens > 0) and K.clair or K.mal, 1
	elseif v.pose then
		local e = v.reel - v.nue
		return (e > 0 and "+" or "–") .. nombre(math.abs(e), d.decimales), (e * d.sens > 0) and K.accent or K.mal, 0.95
	end
	return nil
end



local function lignesDeLaFiche(menu, g, px, dedans, alpha, kf, mx, p, st, s)
	local xb = px + 92 * s
	local lb = R["stats.barre"] * s
	local hb = math.max(4, math.floor(6 * s + 0.5))
	local xn = px + dedans - 40 * s
	for i, li in ipairs(g.lignes) do
		local v = mesuresDe(menu, li, lb, mx, s)
		local d = v.d
		local cy = math.floor(g.yStats + (i - 1) * g.pas + g.pas / 2)
		texteEspace(MAJ[d.id] or d.nom, "KvnMA.Etiq", px, cy, K.gris, 1 * s, math.floor(alpha * 0.9))
		local by = cy - math.floor(hb / 2)
		local haut = jauge(menu, v, xb, by, lb, hb, alpha, kf, s)

		if d.id == "degats" and (st.bonusVu or 0) > 0 then
			local c = p and p.palier and p.palier.couleur or K["or"]
			D.disque(xb + haut + 6 * s, cy, 3 * s, c, math.floor(alpha * (st.bonusVuALui and 1 or 0.55)))
		end
		local couleur = K.craie
		if v.change then couleur = ((v.vu - v.reel) * d.sens > 0) and K.clair or K.mal end
		local unite = d.unite and string.Trim(d.unite) or nil
		if d.id == "degats" and st.vu.plombs then unite = "×" .. st.vu.plombs end
		local xc = xn
		if unite then
			local wu = D.largeur(unite, "KvnMA.Unite")
			D.texte(unite, "KvnMA.Unite", xn, cy + 2 * s, K.gris, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, math.floor(alpha * 0.8))
			xc = xn - wu - 3 * s
		end
		D.texteOmbre(nombre(v.vu, d.decimales), "KvnMA.Chiffre", xc, cy - 1 * s, couleur, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1.5 * s, alpha)
		local e, ce, ae = ecartDe(v)
		if e then
			D.texte(e, "KvnMA.Ecart", px + dedans, cy, ce, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, math.floor(alpha * ae))
		elseif d.id == "degats" and (st.bonusVu or 0) > 0 then
			local c = p and p.palier and p.palier.couleur or K["or"]
			D.texte("+" .. st.bonusVu .. " %", "KvnMA.Ecart", px + dedans, cy, c, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, math.floor(alpha * (st.bonusVuALui and 1 or 0.6)))
		end
	end
end

local function dessinerFiche(menu, W, H, s, a0, g)
	local m = menu.m
	local st = g.st
	local te = D.ease((RealTime() - menu.t0 - 0.04) / 0.32)
	local alpha = math.floor(255 * te * a0)
	if alpha <= 0 then return end
	local x, y, w, h = g.x + (1 - te) * -34 * s, g.y, g.w, g.h
	D.verre(x, y, w, h, 20 * s, alpha)
	local px = x + 20 * s
	local dedans = w - 40 * s

	menu.policeNom = menu.policeNom or ((D.largeur(m.nom, "KvnMA.Arme") <= dedans) and "KvnMA.Arme" or "KvnMA.ArmePetit")
	D.texteOmbre(m.nom, menu.policeNom, px, y + 10 * s, K.craie, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 4 * s, alpha)

	local p = A.SkinMontre(m)
	local ys = y + 64 * s
	local teinte = K.craie
	if p and p.att then
		local c = p.palier and p.palier.couleur or K.clair
		teinte = c
		D.disque(px + 7 * s, ys + 11 * s, 6 * s, c, alpha)
		local rarete = p.palier and p.palier.nom or nil
		local wr = rarete and (D.largeur(rarete, "KvnMA.Puce") + 10 * s) or 0
		local wn = D.texte(D.couper(p.nom, "KvnMA.Skin", dedans - 22 * s - wr), "KvnMA.Skin", px + 22 * s, ys - 1 * s, K.craie, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, alpha)
		if rarete then D.texte(rarete, "KvnMA.Puce", px + 22 * s + wn + 10 * s, ys + 2 * s, c, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, alpha) end
	else
		D.texte("Sans skin", "KvnMA.Skin", px, ys - 1 * s, K.gris, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, alpha)
	end

	D.rect(px, g.yStats - 8 * s, dedans, math.max(1, math.floor(1.5 * s)), K.craie, math.floor(alpha * 0.12))


	local mx = (R["max.actif"] == 1) and A.Max(m) or nil
	local kf = glisser(menu, "fiche.max", mx and 1 or 0, 7)
	lignesDeLaFiche(menu, g, px, dedans, alpha, kf, mx, p, st, s)
end









local function geometrieQuai(menu, W, H, s)
	local l = quaiDe(menu)
	local n = #l
	local cw, ch, ecart, bord = R["quai.l"] * s, R["quai.h"] * s, R["quai.ecart"] * s, 8 * s
	local apart = 0
	for _, q in ipairs(l) do if q.apart then apart = apart + 18 * s end end

	local dispo = W - 2 * 40 * s - apart - 2 * bord
	if n * cw + (n - 1) * ecart > dispo then cw = math.floor((dispo - (n - 1) * ecart) / n) end
	local total = n * cw + (n - 1) * ecart + apart + 2 * bord
	local g = { x = math.floor((W - total) / 2), y = math.floor(H - R["quai.bas"] * s - ch - 2 * bord), w = math.floor(total), h = math.floor(ch + 2 * bord),
		cw = cw, ch = ch, cellules = {} }
	local x = g.x + bord
	for k, q in ipairs(l) do
		if q.apart then x = x + 18 * s end
		g.cellules[k] = { x = x, y = g.y + bord, w = cw, h = ch, q = q }
		x = x + cw + ecart
	end
	return g
end


local function caseOuverte(menu, q)
	if not menu.vue then return false end
	if q.genre == "case" then return menu.vue == "case" and menu.e == q.e end
	return menu.vue == q.genre
end



local function fantome(spec, cx, cy, mw, mh, c, alpha)
	if not spec or R["vig.active"] ~= 1 then return false end
	local v = V.Demander(spec)
	if not v.pret then return false end
	if v.quand then alpha = math.floor(alpha * math.Clamp((RealTime() - v.quand) / 0.18, 0, 1)) end
	V.Poser(v, cx, cy, mw, mh, alpha, c)
	return true
end

local function dessinerQuai(menu, W, H, s, survol, a0, g)
	local m = menu.m
	menu.quai = {}

	local t = RealTime() - menu.t0 - 0.10
	local dy = (1 - D.rebond(t / 0.36)) * 46 * s
	local entre = math.Clamp(t / 0.2, 0, 1)
	local alpha = math.floor(255 * entre * a0)
	if alpha > 0 then D.verre(g.x, g.y + dy, g.w, g.h, 24 * s, alpha) end

	local autresPoses = 0
	for _, e in ipairs(m.autres) do
		if A.PiecePosee(m, e) then autresPoses = autresPoses + 1 end
	end
	for k, c in ipairs(g.cellules) do
		local q = c.q
		local ouverte = caseOuverte(menu, q)
		local estSurvol = survol and survol.quoi == "case" and survol.a == k
		local choisie = glisser(menu, "case" .. k, ouverte and 1 or 0, 16)
		local dessus = glisser(menu, "caseS" .. k, (estSurvol and not ouverte) and 1 or 0, 18)
		local x, w, h = c.x, c.w, c.h
		local y = c.y + dy - choisie * 4 * s
		if alpha > 0 then
			if q.apart then D.rect(x - 11 * s, g.y + dy + 18 * s, math.max(1, math.floor(1.5 * s)), g.h - 36 * s, K.craie, math.floor(alpha * 0.14)) end
			if choisie > 0.01 then
				local ac = math.floor(alpha * choisie)
				D.boite(x, y + 4 * s, w, h, 16 * s, K.encre, math.floor(ac * 0.55))
				D.degrade(x, y, w, h, 16 * s, POSEE_HAUT, POSEE_BAS, ac)
				D.cadre(x, y, w, h, 16 * s, K.clair, ac)
			end
			if dessus > 0.01 then
				D.boite(x, y, w, h, 16 * s, K.craie, math.floor(alpha * 0.08 * dessus))
				D.cadre(x, y, w, h, 16 * s, K.craie, math.floor(alpha * 0.34 * dessus))
			end
			local actif = ouverte or estSurvol
			local e = q.e
			local p = e and A.PiecePosee(m, e) or nil
			local icx, icy = x + w / 2, y + 9 * s + 28 * s
			local plein = true
			if p then

				local c2 = (p.skin and p.palier and p.palier.couleur) or K.clair
				D.lueur(icx, icy + 4 * s, w * 0.9, 70 * s, c2, math.floor(alpha * 0.14))
				photo(menu, p, icx, icy, w - 22 * s, 56 * s, s, alpha)
				if p.skin and p.palier then D.boite(x + 26 * s, y + h - 6 * s, w - 52 * s, 3 * s, 1.5 * s, p.palier.couleur, alpha) end
			elseif q.genre == "case" then

				plein = false
				local cf = actif and K.clair or K.accentFonce
				if not fantome(e.fantome, icx, icy, w - 14 * s, 60 * s, cf, math.floor(alpha * (actif and 0.95 or 0.85))) then
					D.picto("ui/plus", icx, icy, 24 * s, cf, math.floor(alpha * 0.7))
				end
			else
				local picto = (q.genre == "autres") and "ui/points" or "ui/liste"
				local cp = actif and K.clair or K.accent
				D.picto(picto, icx, icy, 30 * s, cp, math.floor(alpha * (actif and 1 or 0.8)))
				if q.genre == "autres" and autresPoses > 0 then

					D.disque(x + w - 20 * s, y + 18 * s, 11 * s, K.clair, alpha)
					D.texte(tostring(autresPoses), "KvnMA.Pastille", x + w - 20 * s, y + 17 * s, ENCRE_TURQUOISE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha)
				end
			end

			q.police = q.police or ((D.largeur(q.nom, "KvnMA.Case") <= w - 12 * s) and "KvnMA.Case" or "KvnMA.CasePetit")
			local cn = (actif or plein) and K.craie or K.gris
			D.texteOmbre(D.couper(q.nom, q.police, w - 8 * s), q.police, x + w / 2, y + h - 22 * s, cn, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2 * s, alpha)
		end
		menu.quai[k] = { x = c.x, y = g.y, w = c.w, h = g.h, cx = c.x + c.w / 2, q = q }
		if entre > 0.5 then zone(c.x, g.y, c.w, g.h, "case", k) end
	end
end



local function cadreDeTuile(menu, x, ty, w, h, s, alpha, leve, contour, haut, bas, epais)

	D.boite(x, ty + (3 + leve * 4) * s, w, h, 16 * s, K.encre, alpha)
	D.carte(x, ty, w, h, 16 * s, { contour = contour, ep = epais, haut = haut, bas = bas, alpha = alpha })
end

local function dessinerTuile(menu, e, p, x, y, w, h, s, alpha)
	local m = menu.m
	local pose = A.Posee(m, e)
	local posee = p.att == pose
	local survol = menu.cible == p and not p.bloque
	local leve = glisser(menu, "t" .. tostring(p.att), survol and 1 or 0, 18)
	local ty = y - leve * 5 * s

	if p.bloque then alpha = math.floor(alpha * 0.5) end
	local skin = p.skin
	local contour, haut, bas, epais = K.filet, K.sombre1, K.sombre2, nil
	if survol then haut, bas, contour = K.sombreS1, K.sombreS2, K.craie end
	if posee then
		contour, haut, bas, epais = K.clair, POSEE_HAUT, POSEE_BAS, math.max(2, math.floor(3 * s + 0.5))
	elseif p.verrou and p.elite and not survol then
		contour = K["or"]
	end
	cadreDeTuile(menu, x, ty, w, h, s, alpha, leve, contour, haut, bas, epais)

	local ec = menu.eclair
	if ec and ec.p == p then
		local t = (RealTime() - ec.t0) / 0.3
		if t >= 1 then menu.eclair = nil else D.boite(x + 3 * s, ty + 3 * s, w - 6 * s, h - 6 * s, 13 * s, K.craie, math.floor(alpha * 0.4 * (1 - t))) end
	end

	local ih = skin and 96 * s or 116 * s
	local icx, icy = x + w / 2, ty + 7 * s + ih / 2
	if skin and p.palier then

		p.scene1 = p.scene1 or D.melange(SCENE_SKIN, p.palier.couleur, 0.44)
		p.scene2 = p.scene2 or D.melange(K.sombre2, p.palier.couleur, 0.14)
		D.degrade(x + 6 * s, ty + 6 * s, w - 12 * s, ih + 6 * s, 11 * s, p.scene1, p.scene2, alpha)
	elseif not skin and R["tuile.scene"] > 0 then
		D.degrade(x + 6 * s, ty + 6 * s, w - 12 * s, ih + 2 * s, 11 * s, K.scene1, K.scene2, math.floor(alpha * math.min(1, R["tuile.scene"])))
	end
	if not skin then

		D.lueur(icx, icy + 6 * s, w * 0.98, ih * 1.05, K.clair, math.floor(alpha * (R["tuile.lueur"] + leve * 0.06)))
	end
	local zoom = 1 + leve * 0.04

	local modes = posee and not skin and A.Modes(m, e) or nil
	if modes then
		photo(menu, p, icx, icy - 12 * s, (w - 16 * s) * zoom, (ih - 26 * s) * zoom, s, alpha)
	else
		photo(menu, p, icx, icy, (w - 16 * s) * zoom, ih * zoom, s, alpha)
	end



	local retirer = posee and survol and not menu.survolMode and A.Retirable(m, e)
	local ny = ty + 7 * s + ih + (h - 7 * s - ih) / 2 - 2 * s
	if retirer then
		D.texte("Retirer", "KvnMA.Nom", x + w / 2, ny, K.mal, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha)
	elseif skin then
		p.nomCoupe = p.nomCoupe or D.couper(p.nom, "KvnMA.Nom", w - 20 * s)
		D.texte(p.nomCoupe, "KvnMA.Nom", x + w / 2, ny - 11 * s, K.craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha)
		if p.palier then
			D.texte(p.palier.nom, "KvnMA.Mini", x + w / 2, ny + 9 * s, p.palier.couleur, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha)
			D.boite(x + 22 * s, ty + h - 9 * s, w - 44 * s, 4 * s, 2 * s, p.palier.couleur, alpha)
		end
	elseif p.verrou and p.elite and p.prix then
		p.nomCoupe = p.nomCoupe or D.couper(p.nom, "KvnMA.NomPetit", w - 16 * s)
		D.texte(p.nomCoupe, "KvnMA.NomPetit", x + w / 2, ny - 10 * s, K.craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha)
		local pt = D.milliers(p.prix)
		local tw = D.largeur(pt, "KvnMA.Prix")
		local ks = 20 * s
		local px = x + w / 2 - (ks + 5 * s + tw) / 2
		D.image("kristal", px, ny, ks, ks, nil, alpha)
		D.texteOmbre(pt, "KvnMA.Prix", px + ks + 5 * s, ny + 10 * s, K["or"], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2 * s, alpha)
	else
		if p.nom1 == nil then p.nom1, p.nom2 = D.deuxLignes(p.nom, "KvnMA.Nom", w - 16 * s) end
		if p.nom2 then
			D.texte(p.nom1, "KvnMA.NomPetit", x + w / 2, ny - 8 * s, K.craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha)
			D.texte(p.nom2, "KvnMA.NomPetit", x + w / 2, ny + 9 * s, K.craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha)
		else
			D.texte(p.nom1, "KvnMA.Nom", x + w / 2, ny, K.craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha)
		end
	end

	local mention = p.mention
	local cm = K.gris
	if skin and p.att then
		local bonus = A.BonusDe(p.att)
		if bonus > 0 then mention, cm = "+" .. bonus .. " %", p.palier and p.palier.couleur or K["or"] end
	end
	if mention then
		local tw = D.largeur(mention, "KvnMA.Mini")
		D.boite(x + 9 * s, ty + 9 * s, tw + 16 * s, 24 * s, 12 * s, K.encre, math.floor(alpha * 0.8))
		D.texte(mention, "KvnMA.Mini", x + 9 * s + (tw + 16 * s) / 2, ty + 9 * s + 11 * s, cm, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha)
	end


	local pastilleMode
	if modes then
		do
			local points = math.min(modes.n, 4)
			local texte = D.couper(modes.nom, "KvnMA.Mini", w - 16 * s - (points * 7 + 30) * s)
			local tw = D.largeur(texte, "KvnMA.Mini")
			local pw, ph = tw + (points * 7 + 30) * s, 26 * s
			local pxx, pyy = x + (w - pw) / 2, ty + 7 * s + ih - ph - 1 * s
			local sv = menu.survolMode == true
			D.boite(pxx, pyy + 2 * s, pw, ph, ph / 2, K.encre, math.floor(alpha * 0.7))
			D.boite(pxx, pyy, pw, ph, ph / 2, sv and K.clair or K.accentFonce, alpha)
			D.boite(pxx + 2 * s, pyy + 2 * s, pw - 4 * s, ph - 4 * s, ph / 2 - 2 * s, sv and K.clair or K.sombre2, alpha)

			local xp = pxx + 14 * s
			for i = 1, points do
				D.disque(xp + (i - 1) * 7 * s, pyy + ph / 2, 2.5 * s, (i == modes.i) and (sv and ENCRE_TURQUOISE or K.clair) or K.gris, math.floor(alpha * ((i == modes.i) and 1 or 0.45)))
			end
			local xt = xp + points * 7 * s + 2 * s
			D.texte(texte, "KvnMA.Mini", xt, pyy + ph / 2 - 1 * s, sv and ENCRE_TURQUOISE or K.craie, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, alpha)
			pastilleMode = { x = pxx, y = pyy, w = pw, h = ph }
		end
	end


	local bx, by = x + w - 16 * s, ty + 16 * s
	if posee then
		local pop = 1
		if ec and ec.p == p then pop = 0.6 + 0.4 * D.rebond((RealTime() - ec.t0) / 0.26) end
		if retirer then
			D.pastille(bx, by, 14 * s, K.alerte, "ui/croix", K.craie, alpha)
		else
			D.pastille(bx, by, 14 * s * pop, K.clair, "ui/coche", ENCRE_TURQUOISE, alpha)
		end
	elseif p.verrou then
		D.pastille(bx, by, 14 * s, p.elite and K["or"] or K.craie, "ui/cadenas", K.encre, alpha)
	end
	return pastilleMode
end





local function dessinerPrereglage(menu, pr, x, y, w, h, s, alpha, survol)
	local dessus = menu.cible == pr
	local leve = glisser(menu, "pr" .. pr.fichier, dessus and 1 or 0, 18)
	local ty = y - leve * 5 * s
	local applique = menu.preApplique == pr.fichier
	local contour, haut, bas, epais = K.filet, K.sombre1, K.sombre2, nil
	if dessus then haut, bas, contour = K.sombreS1, K.sombreS2, K.craie end
	if applique then contour, haut, bas, epais = K.clair, POSEE_HAUT, POSEE_BAS, math.max(2, math.floor(3 * s + 0.5)) end
	cadreDeTuile(menu, x, ty, w, h, s, alpha, leve, contour, haut, bas, epais)
	local ih = 116 * s
	local icx, icy = x + w / 2, ty + 7 * s + ih / 2
	D.lueur(icx, icy + 6 * s, w * 0.98, ih * 1.05, K.clair, math.floor(alpha * (R["tuile.lueur"] + leve * 0.06)))
	local v = pr.vig and R["vig.active"] == 1 and V.Demander(pr.vig) or nil
	if v and v.pret then
		local al = alpha
		if v.quand then al = math.floor(alpha * math.Clamp((RealTime() - v.quand) / 0.18, 0, 1)) end
		local zoom = 1 + leve * 0.04
		local lw, lh = (w - 16 * s) * zoom, 96 * s * zoom
		if R["photo.ombre"] > 0 then V.PoserOmbre(v, icx + R["photo.ombre.dx"] * s, icy + R["photo.ombre.dy"] * s, lw, lh, math.floor(al * R["photo.ombre"])) end
		V.Poser(v, icx, icy, lw, lh, al)
	elseif v and v.essais < 3 then

		for i = -1, 1 do D.disque(icx + i * 14 * s, icy, 3.5 * s, K.clair, math.floor(alpha * 0.35)) end
	else
		local r = 26 * s
		D.disque(icx, icy, r, K.filet, alpha)
		D.disque(icx, icy, r - 2.5 * s, bas, alpha)
		D.picto("ui/liste", icx, icy, r * 1.05, K.gris, alpha)
	end
	local ny = ty + 7 * s + ih + (h - 7 * s - ih) / 2 - 2 * s
	local arme_ = pr.armeSuppr and RealTime() - pr.armeSuppr < 2.5
	if arme_ then
		D.texte("Supprimer ?", "KvnMA.Nom", x + w / 2, ny, K.mal, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha)
	else
		pr.nomCoupe = pr.nomCoupe or D.couper(pr.nom, "KvnMA.Nom", w - 18 * s)
		local sousTitre = (pr.defaut and "arme nue") or ((pr.nombre or 0) > 0 and (pr.nombre .. (pr.nombre > 1 and " pièces" or " pièce"))) or nil
		D.texte(pr.nomCoupe, "KvnMA.Nom", x + w / 2, ny - (sousTitre and 9 * s or 0), K.craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha)
		if sousTitre then D.texte(sousTitre, "KvnMA.Mini", x + w / 2, ny + 10 * s, K.gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha) end
	end
	local bx, by = x + w - 16 * s, ty + 16 * s
	if applique and not dessus then
		D.pastille(bx, by, 14 * s, K.clair, "ui/coche", ENCRE_TURQUOISE, alpha)
	elseif pr.perso and (dessus or arme_) then
		local sv = survol and survol.quoi == "pre_suppr" and survol.a == pr
		D.pastille(bx, by, 14 * s, (sv or arme_) and K.alerte or K.sombreS1, "ui/croix", (sv or arme_) and K.craie or K.alerte, alpha)
	end
end


local function dessinerEnregistrer(menu, x, y, w, h, s, alpha, survol)
	local dessus = survol and survol.quoi == "enregistrer"
	local leve = glisser(menu, "enregistrer", dessus and 1 or 0, 18)
	local ty = y - leve * 5 * s
	D.carte(x, ty, w, h, 16 * s, { contour = dessus and K.clair or K.accentFonce, haut = dessus and K.sombreS1 or K.sombre1, bas = dessus and K.sombreS2 or K.sombre2,
		ombre = (3 + leve * 4) * s, alpha = alpha })
	local ih = 116 * s
	local icx, icy = x + w / 2, ty + 7 * s + ih / 2
	local fait = menu.enregistre and RealTime() - menu.enregistre < 1.6
	local r = 30 * s
	D.disque(icx, icy + 3 * s, r + 2 * s, K.encre, alpha)
	D.disque(icx, icy, r + 2 * s, K.encre, alpha)
	D.disque(icx, icy, r, fait and K.bien or K.clair, alpha)
	D.picto(fait and "ui/coche" or "ui/plus", icx, icy, r * 1.1, ENCRE_TURQUOISE, alpha)
	local ny = ty + 7 * s + ih + (h - 7 * s - ih) / 2 - 2 * s
	D.texte(fait and "Enregistré" or "Enregistrer", "KvnMA.Nom", x + w / 2, ny - 9 * s, K.craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha)
	D.texte("cette arme", "KvnMA.Mini", x + w / 2, ny + 10 * s, K.gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha)
end




local function pucesDe(menu)
	if menu.vue == "autres" then
		local l = {}
		for _, e in ipairs(menu.m.autres) do
			if not e.ferme then l[#l + 1] = { quoi = "onglet", a = e, nom = e.nom, actif = menu.e == e } end
		end
		return l
	end
	if menu.vue == "case" and menu.e then
		local l = {}
		for _, f in ipairs(filtresDe(menu.e) or {}) do l[#l + 1] = { quoi = "filtre", a = f.id, nom = f.nom, actif = menu.filtre == f.id } end
		return l
	end
	return {}
end

local function titreDe(menu)
	if menu.vue == "autres" then return "Autres" end
	if menu.vue == "pre" then return "Préréglages" end
	return menu.e and menu.e.nom or ""
end



local function largeurDeTete(menu, s)
	local m = menu.m
	local cle = tostring(menu.vue) .. "|" .. tostring(menu.e and menu.e.id) .. "|" .. tostring(m.casesVersion) .. "|" .. #(menu.pre or {}) .. "|" .. tostring(s)
	local c = menu.teteCache
	if c and c.cle == cle then return c.l end
	local l = 22 * s + D.largeur(titreDe(menu), "KvnMA.Section") + 14 * s + D.largeur("00 pièces", "KvnMA.Puce") + 22 * s
	for _, pu in ipairs(pucesDe(menu)) do l = l + D.largeur(pu.nom, "KvnMA.Puce") + 38 * s end
	local indice = D.largeur("Clic : mode suivant", "KvnMA.Puce")
	local function voir(e2)
		for _, p in ipairs(e2.pieces) do
			if p.nomLong and p.nomLong ~= p.nom then indice = math.max(indice, D.largeur(p.nomLong, "KvnMA.Puce")) end
			if p.demande then indice = math.max(indice, D.largeur(p.demande, "KvnMA.Puce")) end
		end
	end
	if menu.vue == "case" and menu.e then
		voir(menu.e)
	elseif menu.vue == "autres" then
		for _, e2 in ipairs(m.autres) do
			if not e2.ferme then voir(e2) end
		end
	end
	l = l + 24 * s + math.min(indice, 460 * s) + 40 * s
	menu.teteCache = { cle = cle, l = l }
	return l
end

local function geometrieBande(menu, W, H, s)
	local items = bandeDe(menu)
	local skin = menu.e and menu.e.genre == "skin"
	local tw, th = ((menu.vue == "pre" and R["pre.l"]) or (skin and R["skin.l"]) or R["tuile.l"]) * s, R["tuile.h"] * s
	local ecart, bord, tete = R["tuile.ecart"] * s, 18 * s, R["bande.tete"] * s
	local marge = R["bande.marge"] * s
	local fl = 52 * s
	local n = #items
	local contenu = n * tw + math.max(0, n - 1) * ecart
	local pwMax = W - marge * 2
	local defile = contenu > pwMax - bord * 2





	local nMax = n
	if menu.vue == "case" and menu.e then
		nMax = math.max(n, #menu.e.pieces)
	elseif menu.vue == "autres" then
		for _, e2 in ipairs(menu.m.autres) do
			if not e2.ferme then nMax = math.max(nMax, #e2.pieces) end
		end
	end
	local contenuMax = nMax * tw + math.max(0, nMax - 1) * ecart
	local pw, vue = pwMax, contenu
	if contenuMax <= pwMax - bord * 2 then
		pw = math.min(pwMax, math.max(contenuMax + bord * 2 + 2 * 22 * s, largeurDeTete(menu, s), 560 * s))
	end
	if defile then


		local k = math.max(1, math.floor((pw - bord * 2 - fl * 2 + ecart) / (tw + ecart)))
		vue = k * tw + (k - 1) * ecart
	end
	local ph = tete + th + bord + 10 * s
	local gq = menu.geoQuai or geometrieQuai(menu, W, H, s)
	local cx = W / 2
	for _, c in ipairs(menu.quai or {}) do
		if caseOuverte(menu, c.q) then cx = c.cx end
	end
	local px = math.floor((W - pw) / 2)
	local py = gq.y - 14 * s - ph
	return {
		px = px, py = py, pw = pw, ph = ph, tw = tw, th = th, ecart = ecart, bord = bord, tete = tete, fl = fl, n = n,
		contenu = contenu, vue = vue, defile = defile, cx = cx, items = items, max = math.max(0, contenu - vue),
		gx = px + (pw - vue) / 2, gy = py + tete, pas = tw + ecart,
	}
end
M.GeometrieBande = geometrieBande


local function montrer(menu, i)
	local g = menu.geo
	if not g then return end
	local gauche = (i - 1) * (g.tw + g.ecart)
	local d = menu.defilCible or 0
	if gauche < d then d = gauche end
	if gauche + g.tw > d + g.vue then d = gauche + g.tw - g.vue end
	menu.defilCible = math.Clamp(d, 0, g.max)
end
M.Montrer = montrer

local function dessinerBande(menu, W, H, s, survol, g)
	local e = menu.e
	menu.geo = g

	local tp = D.rebond((RealTime() - (menu.tBande or 0)) / 0.24)
	local ta = math.Clamp((RealTime() - (menu.tBande or 0)) / 0.14, 0, 1)
	local dy = (1 - tp) * 22 * s
	local alpha = math.floor(255 * ta)
	local px, py, pw, ph = g.px, g.py + dy, g.pw, g.ph

	D.verre(px, py, pw, ph, 24 * s, alpha, R["verre.teinte.bande"])



	if g.cx >= px + 36 * s and g.cx <= px + pw - 36 * s then
		local bx = g.cx
		local by = py + ph - 1 * s
		draw.NoTexture()
		surface.SetDrawColor(K.verre2.r, K.verre2.g, K.verre2.b, math.floor(alpha * 0.92))
		surface.DrawPoly({ { x = bx - 12 * s, y = by }, { x = bx + 12 * s, y = by }, { x = bx, y = by + 11 * s } })
	end
	zone(px, py, pw, ph, "bande")

	local tx = px + g.bord + 4 * s
	local tyy = py + g.tete / 2 + 2 * s
	local wt = D.texteOmbre(titreDe(menu), "KvnMA.Section", tx, tyy, K.craie, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 3 * s, alpha)
	tx = tx + wt + 14 * s
	local compte
	if menu.vue == "pre" then
		local nb = #(menu.pre or {})
		compte = nb .. (nb > 1 and " configs" or " config")
	elseif e and menu.vue == "case" then
		local nb = #e.pieces
		compte = nb .. (e.genre == "skin" and (nb > 1 and " skins" or " skin") or (nb > 1 and " pièces" or " pièce"))
	end
	if compte then
		tx = tx + D.texte(compte, "KvnMA.Puce", tx, tyy + 3 * s, K.gris, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, alpha) + 22 * s
	end
	for _, pu in ipairs(pucesDe(menu)) do
		local fw = D.largeur(pu.nom, "KvnMA.Puce") + 30 * s
		local fh = 36 * s
		local sv = survol and survol.quoi == pu.quoi and survol.a == pu.a
		local fy = tyy - fh / 2 + 1 * s
		if pu.actif then
			D.boite(tx, fy + 3 * s, fw, fh, fh / 2, K.encre, alpha)
			D.boite(tx, fy, fw, fh, fh / 2, K.encre, alpha)
			D.boite(tx + 2 * s, fy + 2 * s, fw - 4 * s, fh - 4 * s, fh / 2 - 2 * s, K.clair, alpha)
			D.texte(pu.nom, "KvnMA.Puce", tx + fw / 2, fy + fh / 2 - 1 * s, ENCRE_TURQUOISE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha)
		else
			D.boite(tx, fy, fw, fh, fh / 2, K.encre, math.floor(alpha * 0.55))
			D.boite(tx + 2 * s, fy + 2 * s, fw - 4 * s, fh - 4 * s, fh / 2 - 2 * s, sv and K.sombreS1 or K.sombre1, alpha)
			D.texte(pu.nom, "KvnMA.Puce", tx + fw / 2, fy + fh / 2 - 1 * s, sv and K.craie or K.gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha)
		end
		zone(tx, fy, fw, fh, pu.quoi, pu.a)
		tx = tx + fw + 8 * s
	end

	local vue = menu.cible
	local glisse = glisser(menu, "nomLong", (menu.survolMode or (vue and (vue.bloque or (vue.nomLong and vue.nomLong ~= vue.nom)))) and 1 or 0, 14)
	if menu.survolMode then

		menu.nomLong = "Clic : mode suivant"
	elseif vue and vue.bloque then

		menu.nomLong = vue.demande or "Ne va pas avec une autre pièce posée"
	elseif vue and vue.nomLong then
		menu.nomLong = vue.nomLong
	end
	if glisse > 0.02 and menu.nomLong then
		local dispo = px + pw - g.bord - 22 * s - tx
		if dispo > 160 * s then
			D.texte(D.couper(menu.nomLong, "KvnMA.Puce", dispo), "KvnMA.Puce", px + pw - g.bord - 18 * s, tyy + 3 * s, K.craie, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, math.floor(alpha * glisse * 0.85))
		end
	end

	if menu.montrerPosee then
		menu.montrerPosee = nil
		menu.defilCible = 0
		if e then
			local pose = A.Posee(menu.m, e)
			for i, it in ipairs(g.items) do
				if pose and it.p and it.p.att == pose then

					local visibles = math.floor((g.vue + g.ecart) / g.pas)
					menu.defilCible = math.Clamp((i - 1 - math.floor((visibles - 1) / 2)) * g.pas, 0, g.max)
				end
			end
		end
		menu.defil = menu.defilCible
	end
	menu.defilCible = math.Clamp(math.floor((menu.defilCible or 0) / g.pas + 0.5) * g.pas, 0, g.max)
	menu.defil = D.vers(menu.defil or 0, menu.defilCible, 14)
	if math.abs(menu.defil - menu.defilCible) < 0.5 then menu.defil = menu.defilCible end

	local gy = g.gy + dy
	D.decouper(g.gx - 2 * s, gy - 8 * s, g.vue + 4 * s, g.th + 18 * s)
	for i, it in ipairs(g.items) do
		local x = g.gx + (i - 1) * (g.tw + g.ecart) - menu.defil
		if x + g.tw > g.gx - 4 * s and x < g.gx + g.vue + 4 * s then

			local rang = math.Clamp(math.floor((x - g.gx) / (g.tw + g.ecart)), 0, 12)
			local td = math.Clamp((RealTime() - (menu.tBande or 0) - 0.03 - rang * 0.016) / 0.16, 0, 1)
			local ty = gy + (1 - D.ease(td)) * 12 * s
			local al = math.floor(alpha * td)

			local zx = math.max(x, g.gx)
			local zw = math.min(x + g.tw, g.gx + g.vue) - zx
			if it.p then
				local pm = dessinerTuile(menu, e, it.p, x, ty, g.tw, g.th, s, al)
				if zw > 10 * s and td > 0.5 then
					zone(zx, gy, zw, g.th, "piece", it.p, e)

					if pm and pm.x >= g.gx and pm.x + pm.w <= g.gx + g.vue + 2 * s then zone(pm.x, pm.y - 3 * s, pm.w, pm.h + 6 * s, "mode") end
				end
			elseif it.pr then
				dessinerPrereglage(menu, it.pr, x, ty, g.tw, g.th, s, al, survol)
				if zw > 10 * s and td > 0.5 then
					zone(zx, gy, zw, g.th, "pre", it.pr)

					if it.pr.perso and x + g.tw - 34 * s >= g.gx and x + g.tw <= g.gx + g.vue + 2 * s then
						zone(x + g.tw - 34 * s, gy, 34 * s, 34 * s, "pre_suppr", it.pr)
					end
				end
			elseif it.enregistrer then
				dessinerEnregistrer(menu, x, ty, g.tw, g.th, s, al, survol)
				if zw > 10 * s and td > 0.5 then zone(zx, gy, zw, g.th, "enregistrer") end
			end
		end
	end
	D.finDecouper()
	if g.defile then

		for _, cote in ipairs({ -1, 1 }) do
			local actif = (cote == -1 and menu.defil > 1) or (cote == 1 and menu.defil < g.max - 1)
			local fcx = cote == -1 and (px + g.bord + g.fl / 2 - 4 * s) or (px + pw - g.bord - g.fl / 2 + 4 * s)
			local fcy = gy + g.th / 2
			local sv = actif and survol and survol.quoi == "fleche" and survol.a == cote
			local r = 21 * s
			local al = math.floor(alpha * (actif and 1 or 0.3))
			D.disque(fcx, fcy + 3 * s, r + 2 * s, K.encre, al)
			D.disque(fcx, fcy, r + 2 * s, K.encre, al)
			D.disque(fcx, fcy, r, sv and K.clair or K.sombreS1, al)
			local mat = M.Image("ui/fleche")
			if mat then
				surface.SetMaterial(mat)
				local c = sv and ENCRE_TURQUOISE or K.clair
				surface.SetDrawColor(c.r, c.g, c.b, al)
				surface.DrawTexturedRectRotated(fcx, fcy, r * 1.15, r * 1.15, cote == -1 and 180 or 0)
			end
			if actif then zone(fcx - r - 6 * s, fcy - r - 6 * s, r * 2 + 12 * s, r * 2 + 12 * s, "fleche", cote) end
		end

		local lx, ll = g.gx, g.vue
		local ly = gy + g.th + 8 * s
		D.boite(lx, ly, ll, 4 * s, 2 * s, K.piste, alpha)
		local part = g.vue / g.contenu
		local lt = math.max(40 * s, ll * part)
		D.boite(lx + (ll - lt) * (menu.defil / g.max), ly, lt, 4 * s, 2 * s, K.accent, alpha)
	end
	menu.maxDefil = g.max
end



local function dessinerCarte(menu, W, H, s, survol)
	local c = menu.carte
	local p = c.p
	local skin = p.skin
	local cb = skin and (p.palier and p.palier.couleur or K.craie) or K["or"]
	local cw, chh = 740 * s, 330 * s
	local tp = D.rebond((RealTime() - c.t0) / 0.26)
	local ta = math.Clamp((RealTime() - c.t0) / 0.14, 0, 1)
	local alpha = math.floor(255 * ta)



	local haut = (menu.vue and menu.geo) and menu.geo.py or (H - 400 * s)
	local bas = menu.geoQuai and (menu.geoQuai.y + menu.geoQuai.h) or (H - 22 * s)
	D.rect(0, haut - 10 * s, W, H - haut + 10 * s, K.nuit, math.floor(185 * ta))
	D.rampe(0, haut - 10 * s - 46 * s, W, 46 * s, K.nuit, math.floor(185 * ta))
	local cx = (W - cw) / 2
	local cy = haut + (bas - haut - chh) / 2 + (1 - tp) * 30 * s
	D.carte(cx, cy, cw, chh, 30 * s, { contour = K.encre, haut = PANNEAU_HAUT, bas = PANNEAU_BAS, ombre = 8 * s, douce = 0.55, alpha = alpha })

	D.boite(cx + 30 * s, cy + 3 * s, cw - 60 * s, 5 * s, 2.5 * s, cb, alpha)
	zone(0, 0, W, H, "voile")
	zone(cx, cy, cw, chh, "carte")

	local pxx, pyy, pww, phh = cx + 26 * s, cy + 30 * s, 250 * s, 188 * s
	D.carte(pxx, pyy, pww, phh, 20 * s, { contour = K.encre, haut = K.sombreS1, bas = K.sombre2, alpha = alpha })
	D.lueur(pxx + pww / 2, pyy + phh / 2, pww * 0.98, phh * 0.98, cb, math.floor(alpha * 0.26))
	photo(menu, p, pxx + pww / 2, pyy + phh / 2 - 2 * s, pww - 26 * s, phh - 30 * s, s, alpha)

	local tx = pxx + pww + 24 * s
	local largeur = cx + cw - 26 * s - tx
	local etiquette = skin and ("Skin" .. (p.palier and (" " .. string.lower(p.palier.nom)) or "")) or "Viseur d'élite"
	local ew = D.largeur(etiquette, "KvnMA.Pastille") + 26 * s
	D.boite(tx, cy + 34 * s + 2 * s, ew, 30 * s, 15 * s, K.encre, alpha)
	D.boite(tx, cy + 34 * s, ew, 30 * s, 15 * s, cb, alpha)
	D.texte(etiquette, "KvnMA.Pastille", tx + ew / 2, cy + 34 * s + 14 * s, K.encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha)
	D.texteOmbre(D.couper(p.nomVrai or p.nom or "", "KvnMA.CarteNom", largeur), "KvnMA.CarteNom", tx, cy + 76 * s, K.craie, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 4 * s, alpha)
	local l1, l2
	if skin then
		if p.niveau then l1, l2 = "Se débloque " .. tostring(p.ou or ""), "dans le menu des niveaux."
		elseif p.fini then l1, l2 = "Exclusivité " .. tostring(p.ou or ""), "Ce skin ne se gagne plus."
		elseif p.caisse then l1, l2 = "Se gagne dans la", tostring(p.ou or "caisse")
		else l1, l2 = "Se gagne dans les caisses.", "Ouvre-les avec F9." end
	else
		l1, l2 = "À toi pour toujours,", "sur toutes tes armes."
	end
	D.texte(l1, "KvnMA.Phrase", tx, cy + 136 * s, K.craie, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, math.floor(alpha * 0.92))
	D.texte(D.couper(l2, "KvnMA.Phrase", largeur), "KvnMA.Phrase", tx, cy + 164 * s, K.craie, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, math.floor(alpha * 0.92))

	local fy = cy + chh - 26 * s - 68 * s
	local bh = 68 * s
	if skin then
		if p.caisse and not p.fini then
			local bw = 300 * s
			local bx = cx + cw - 26 * s - bw
			local sv = survol and survol.quoi == "bouton"
			D.bouton(bx, fy, bw, bh, "Voir la caisse", "turquoise", sv, alpha)
			zone(bx, fy, bw, bh, "bouton", "caisse")
		end
	else
		local prix = p.prix or (p.elite and p.elite.prix) or 0
		D.image("kristal", tx, fy + bh / 2 - 21 * s, 42 * s, 42 * s, nil, alpha)
		D.texteOmbre(D.milliers(prix), "KvnMA.PrixGrand", tx + 50 * s, fy + bh / 2 - 2 * s, K["or"], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 3 * s, alpha)
		local sol = solde()
		local manque = sol ~= nil and sol < prix
		local bw = 224 * s
		local bx = cx + cw - 26 * s - bw
		local sv = survol and survol.quoi == "bouton"
		local mot = manque and "Recharger" or "Débloquer"
		if c.attente then mot = "…" end
		D.bouton(bx, fy, bw, bh, mot, manque and "turquoise" or "or", sv, alpha)
		zone(bx, fy, bw, bh, "bouton", manque and "recharger" or "debloquer")

		if sol ~= nil then
			local t = manque and ("Il te manque " .. D.milliers(prix - sol) .. " Kristaux") or ("Tu as " .. D.milliers(sol) .. " Kristaux")
			D.texte(t, "KvnMA.Mini", pxx + pww / 2, pyy + phh + 20 * s, manque and K.mal or K.gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha)
		end
	end

	local fx, fy2 = cx + cw - 6 * s, cy + 6 * s
	local svx = survol and survol.quoi == "fermerCarte"
	D.pastille(fx, fy2, 20 * s, svx and K.alerte or K.sombreS1, "ui/croix", svx and K.craie or K.alerte, alpha)
	zone(fx - 24 * s, fy2 - 24 * s, 48 * s, 48 * s, "fermerCarte")
end



local function dessinerCroix(menu, W, H, s, survol, a0)
	local w = 60 * s
	local te = D.rebond((RealTime() - menu.t0 - 0.06) / 0.34)
	local x = W - 40 * s - w
	local y = 36 * s + (1 - te) * -30 * s
	local sv = survol and survol.quoi == "croix"
	local alpha = math.floor(255 * math.Clamp((RealTime() - menu.t0 - 0.06) / 0.2, 0, 1) * a0)
	local dy = sv and -2 * s or 0
	D.carte(x, y + dy, w, w, 18 * s, { contour = K.encre, haut = sv and K.alerte or K.sombreS1, bas = sv and K.alerteFonce or K.sombre2, ombre = (5 - dy / s) * s, alpha = alpha })
	D.picto("ui/croix", x + w / 2, y + dy + w / 2, 30 * s, sv and K.craie or K.alerte, alpha)
	zone(x, y, w, w, "croix")

	local montre = false
	if menu.e and menu.vue == "case" then
		for _, p in ipairs(menu.e.pieces) do
			if p.verrou and p.elite then
				montre = true
				break
			end
		end
	end
	local sol = solde()

	local gauche = x
	if montre and sol ~= nil then gauche = x - 14 * s - (D.largeur(D.milliers(sol), "KvnMA.Valeur") + 76 * s) end
	menu.croix = menu.croix or {}
	menu.croix.x, menu.croix.y, menu.croix.h = gauche, 36 * s, w
	local vis = glisser(menu, "solde", (montre and sol ~= nil) and 1 or 0, 12)
	if vis > 0.02 and sol ~= nil then
		local t = D.milliers(sol)
		local tw = D.largeur(t, "KvnMA.Valeur")
		local pw, ph = tw + 76 * s, 50 * s
		local px, py = x - 14 * s - pw, y + (w - ph) / 2 + (1 - vis) * -10 * s
		local al = math.floor(alpha * vis)
		D.carte(px, py, pw, ph, ph / 2, { contour = K.encre, haut = K.sombreS1, bas = K.sombre2, ombre = 4 * s, alpha = al })
		D.image("kristal", px + 16 * s, py + ph / 2 - 15 * s, 30 * s, 30 * s, nil, al)
		D.texteOmbre(t, "KvnMA.Valeur", px + 54 * s, py + ph / 2 - 1 * s, K["or"], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2 * s, al)
	end
end


local function dessinerAnneau(menu, s, survol)
	local m = menu.m
	local mat = M.Image("ui/anneau")
	if not mat then return end
	local k = (R["anneau"] == 1 and not menu.vue and survol and survol.quoi == "case") and survol.a or nil
	if menu.anneauK ~= k then menu.anneauK, menu.anneauT = k, RealTime() end
	if k then
		local q = menu.quai and menu.quai[k] and menu.quai[k].q
		local e = q and q.e
		local p = e and e.genre ~= "skin" and menu.ecran and menu.ecran[e.i]
		if p then
			local t = D.rebond((RealTime() - menu.anneauT) / 0.32)
			local a = math.Clamp((RealTime() - menu.anneauT) / 0.2, 0, 1)
			local taille = 104 * s * (1.9 - 0.9 * t)
			surface.SetMaterial(mat)
			surface.SetDrawColor(255, 255, 255, math.floor(255 * a))
			surface.DrawTexturedRect(p.x - taille / 2, p.y - taille / 2, taille, taille)
		end
	end
	local o = menu.onde
	if o then
		local t = (RealTime() - o.t0) / 0.45
		local p = menu.ecran and menu.ecran[o.i]
		if t >= 1 or not p then
			menu.onde = nil
		else
			local taille = 90 * s * (0.5 + 1.9 * D.ease(t))
			surface.SetMaterial(mat)
			surface.SetDrawColor(o.c.r, o.c.g, o.c.b, math.floor(255 * (1 - t)))
			surface.DrawTexturedRect(p.x - taille / 2, p.y - taille / 2, taille, taille)
		end
	end
end


local function dessinerFete(menu, s)
	local f = menu.fete
	if not f then return end
	local t = (RealTime() - f.t0) / 0.8
	if t >= 1 then
		menu.fete = nil
		return
	end
	local p = menu.ecran and menu.ecran[f.i]
	local fx, fy = p and p.x or ScrW() / 2, p and p.y or ScrH() * 0.3
	local m = M.Image("ui/anneau")
	if m then
		local k = D.ease(t)
		local taille = 140 * s * (0.25 + 2.25 * k)
		local a = t < 0.18 and t / 0.18 or (1 - (t - 0.18) / 0.82)
		surface.SetMaterial(m)
		surface.SetDrawColor(255, 209, 102, math.floor(255 * a))
		surface.DrawTexturedRect(fx - taille / 2, fy - taille / 2, taille, taille)
	end
	draw.NoTexture()
	for i = 1, 14 do
		local ang = math.rad(i * (360 / 14) + 7)
		local d = (40 + 150 * D.ease(t)) * s
		local a = t < 0.14 and t / 0.14 or (1 - (t - 0.14) / 0.86)
		local x, y = fx + math.sin(ang) * d, fy - math.cos(ang) * d
		surface.SetDrawColor(255, 209, 102, math.floor(255 * a))
		surface.DrawTexturedRectRotated(x, y, 10 * s, 34 * s * (1 - 0.5 * t), -math.deg(ang))
	end
end

local function dessinerMessage(menu, W, H, s)
	local msg = menu.message
	if not msg then return end
	local t = RealTime() - msg.t0
	if t > 2.4 then
		menu.message = nil
		return
	end
	local a = math.Clamp(t / 0.15, 0, 1) * math.Clamp((2.4 - t) / 0.3, 0, 1)
	local tw = D.largeur(msg.texte, "KvnMA.Puce")
	local w, h = tw + 44 * s, 46 * s
	local x, y = (W - w) / 2, (menu.geo and menu.vue and (menu.geo.py - h - 16 * s)) or (H * 0.7)
	D.carte(x, y, w, h, h / 2, { contour = K.encre, haut = msg.bon and K.accent or K.alerte, bas = msg.bon and K.accentFonce or K.alerteFonce, ombre = 4 * s, alpha = math.floor(255 * a) })
	D.texte(msg.texte, "KvnMA.Puce", x + w / 2, y + h / 2 - 1 * s, K.craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, math.floor(255 * a))
end



local function cliquerPiece(menu, e, p, droit)
	local m = menu.m
	if p.bloque then
		M.Son("manque")

		message(menu, p.demande or "Ne va pas avec une autre pièce posée")
		return
	end
	local pose = A.Posee(m, e)
	local dejaLa = p.att == pose
	if dejaLa then


		if not A.Retirable(m, e) or RealTime() - (m.envoye or 0) < 0.25 then return end
		A.Poser(m, e, nil)
		menu.muet = p
		m.secousse = RealTime()
		menu.onde = { i = e.i, t0 = RealTime(), c = K.mal }
		M.Son("retire")
		return
	end
	if droit then return end
	if p.verrou then
		ouvrirCarte(menu, e, p)
		return
	end
	A.Poser(m, e, p)
	menu.cible = p
	menu.eclair = { p = p, t0 = RealTime() }
	m.secousse = RealTime()
	local c = K.clair
	if p.skin and p.palier then c = p.palier.couleur elseif p.elite then c = K["or"] end
	menu.onde = { i = e.i, t0 = RealTime(), c = c }
	if p.skin then
		M.Son("skin_" .. ((p.palier and RARETE_SON[p.palier.id]) or "commun"))
	else
		M.Son("pose")
	end
end

local function cliquerPrereglage(menu, pr)
	if A.PrereglagePoser(menu.m, pr) then
		menu.preApplique = pr.fichier
		menu.cible = pr
		menu.m.secousse = RealTime()

		for _, autre in ipairs(menu.pre or {}) do photoDePrereglage(menu, autre) end
		M.Son("pose")
	else
		M.Son("manque")
	end
end


local function enregistrer(menu, nom)
	local f, n = A.PrereglageEnregistrer(menu.m, nom)
	if not f then
		M.Son("manque")
		message(menu, "Impossible d'enregistrer")
		return
	end
	menu.enregistre = RealTime()
	chargerPrereglages(menu)
	menu.preApplique = f
	M.Son("debloque")
	message(menu, "« " .. tostring(n) .. " » enregistré", true)
end
M.Enregistrer = enregistrer

local function supprimer(menu, pr)
	if not pr.perso then return end
	if not (pr.armeSuppr and RealTime() - pr.armeSuppr < 2.5) then

		pr.armeSuppr = RealTime()
		M.Son("clic")
		return
	end
	A.AnnulerApercu(menu.m)
	if A.PrereglageSupprimer(menu.m, pr) then
		chargerPrereglages(menu)
		menu.cible = nil
		M.Son("retire")
	end
end
M.Supprimer = supprimer

local function cliquer(menu, z, droit)
	if droit then
		if z and z.quoi == "piece" and z.b == menu.e and not menu.carte then cliquerPiece(menu, menu.e, z.a, true) end
		return
	end
	if not z then

		if menu.carte then
			menu.carte = nil
			M.Son("clic")
			return
		end
		fermerBande(menu, true)
		return
	end
	if z.quoi == "croix" then

		menu.arme:ToggleCustomize(false)
	elseif z.quoi == "voile" or z.quoi == "fermerCarte" then
		menu.carte = nil
		M.Son("clic")
	elseif z.quoi == "case" then
		local q = quaiDe(menu)[z.a]
		if q then
			menu.carte = nil
			if q.genre == "case" then ouvrirCase(menu, q.e) else ouvrirVue(menu, q.genre) end
		end
	elseif z.quoi == "filtre" then
		if menu.filtre ~= z.a then
			menu.filtre = z.a
			menu.bandeCache = nil
			menu.defil, menu.defilCible = 0, 0
			menu.cible = nil
			M.Son("onglet")
		end
	elseif z.quoi == "onglet" then
		if menu.e ~= z.a then
			ouvrir(menu, "autres", z.a)
			menu.dernierAutre = z.a
		end
	elseif z.quoi == "fleche" then
		local g = menu.geo
		if g then

			local page = math.max(g.pas, (math.floor((g.vue + g.ecart) / g.pas) - 1) * g.pas)
			menu.defilCible = math.Clamp((menu.defilCible or 0) + z.a * page, 0, g.max)
			M.Son("onglet")
		end
	elseif z.quoi == "mode" then

		if menu.e and RealTime() - (menu.m.envoye or 0) > 0.2 and A.ModeSuivant(menu.m, menu.e) then
			menu.m.secousse = RealTime()
			M.Son("onglet")
		end
	elseif z.quoi == "piece" then
		if menu.e and z.b == menu.e then cliquerPiece(menu, menu.e, z.a, false) end
	elseif z.quoi == "pre" then
		if menu.vue == "pre" then cliquerPrereglage(menu, z.a) end
	elseif z.quoi == "pre_suppr" then
		if menu.vue == "pre" then supprimer(menu, z.a) end
	elseif z.quoi == "enregistrer" then
		if menu.vue == "pre" then enregistrer(menu) end
	elseif z.quoi == "bouton" then
		if z.a == "debloquer" then debloquer(menu)
		elseif z.a == "recharger" then recharger(menu)
		elseif z.a == "caisse" then
			local c = menu.carte and menu.carte.p.caisse
			local Cs = KAVEN and KAVEN.Caisses
			M.Son("clic")
			menu.arme:ToggleCustomize(false)
			if c and Cs and Cs.Ouvrir then timer.Simple(0.15, function() Cs.Ouvrir(c.id) end) end
		end
	end
end
M.Cliquer = cliquer





hook.Add("HUDShouldDraw", "kvn_menu_armes", function(nom)
	local m = M.Menu
	if not (m and IsValid(m.panneau)) or m.fermeture or not isstring(nom) then return end
	if string.sub(nom, 1, 5) == "Kaven" or string.sub(nom, 1, 3) == "Kvn" then return false end
end)

local function molette(menu, d, mx, my)
	local z = sous(mx, my)
	if menu.vue and not menu.carte and z and (z.quoi == "bande" or z.quoi == "piece" or z.quoi == "filtre" or z.quoi == "onglet"
		or z.quoi == "pre" or z.quoi == "pre_suppr" or z.quoi == "enregistrer" or z.quoi == "fleche") then
		local g = menu.geo
		if g and g.max > 0 then

			menu.defilCible = math.Clamp((menu.defilCible or 0) - d * 2 * (g.tw + g.ecart), 0, g.max)
		end
		return
	end

	menu.util.zoom = math.Clamp((menu.util.zoom or 0) - d * 2, -22, 26)
end
M.Molette = molette

function M.CreerPanneau(arme)
	D.polices()

	arme.CustomizePanX, arme.CustomizePanY, arme.CustomizePitch, arme.CustomizeYaw, arme.CustomizeRoll = 0, 0, 0, 0, 0
	arme.CustomizeZoom = 0
	local modele = A.Modele(arme)

	if #modele.emps == 0 then return nil end
	modele.t0 = RealTime()
	local panneau = vgui.Create("DPanel")
	panneau:SetPos(0, 0)
	panneau:SetSize(ScrW(), ScrH())
	panneau:SetMouseInputEnabled(true)
	panneau:SetKeyboardInputEnabled(false)
	local menu = { arme = arme, m = modele, panneau = panneau, t0 = RealTime(), anim = {}, util = { tour = 0, roule = 0, zoom = 0 } }
	M.Menu = menu
	zones = {}
	gui.EnableScreenClicker(true)
	M.Son("ouvre")

	if M.R["vig.active"] == 1 then
		for _, e in ipairs(modele.tous) do
			for _, p in ipairs(e.pieces) do
				if p.vig then V.Demander(p.vig, true) end
			end
		end
	end

	local function dessiner(self2, W, H)
		local debut = SysTime()
		local s = H / 1080
		D.s = s
		local a0 = 1
		if menu.fermeture then a0 = math.Clamp(1 - (RealTime() - menu.fermeture) / 0.12, 0, 1) end

		local mx, my = curseur(menu)
		local survol = not menu.fermeture and sous(mx, my) or nil
		zones = {}


		if (survol and survol.quoi == "case") or menu.onde or menu.fete or menu.pilote or not menu.ecran then
			menu.ecran = A.PointsEcran(modele)
		end
		if menu.e and menu.e.ferme and not menu.m.vrai then fermerBande(menu, false) end
		menu.survolMode = survol ~= nil and survol.quoi == "mode"
		suivreSurvol(menu, survol)
		if survol and survol.quoi == "case" and menu.dernierCase ~= survol.a then M.Son("survol") end
		menu.dernierCase = survol and survol.quoi == "case" and survol.a or nil



		local fiche = geometrieFiche(menu, W, H, s)
		local gq = geometrieQuai(menu, W, H, s)
		menu.geoQuai, menu.quaiY = gq, gq.y
		menu.plaque = { x1 = fiche.x + fiche.w, y1 = fiche.y + fiche.h }
		local gb = menu.vue and geometrieBande(menu, W, H, s) or nil


		if system.HasFocus() and (M.FlouMoins or 0) < R["verre.passes"] then
			local ft = RealFrameTime()
			menu.imgLisse = (menu.imgLisse or ft) + (ft - (menu.imgLisse or ft)) * math.min(1, ft * 2)
			if menu.imgLisse > 1 / 45 and RealTime() - menu.t0 > 2 then
				menu.lentDepuis = menu.lentDepuis or RealTime()
				if RealTime() - menu.lentDepuis > 1.5 then
					M.FlouMoins = (M.FlouMoins or 0) + 1
					menu.lentDepuis, menu.imgLisse = nil, nil
				end
			else
				menu.lentDepuis = nil
			end
		end
		local passes = math.floor(R["verre.passes"]) - (M.FlouMoins or 0)
		if passes >= 1 and not menu.planche then
			local rf = menu.rectsFlou or { {}, {}, {} }
			menu.rectsFlou = rf
			local te = D.ease((RealTime() - menu.t0 - 0.04) / 0.32)
			local r1, r2, r3 = rf[1], rf[2], rf[3]
			r1.x, r1.y, r1.w, r1.h, r1.r, r1.k = fiche.x + (1 - te) * -34 * s, fiche.y, fiche.w, fiche.h, 20 * s, te * a0
			local tq = RealTime() - menu.t0 - 0.10
			r2.x, r2.y, r2.w, r2.h, r2.r, r2.k = gq.x, gq.y + (1 - D.rebond(tq / 0.36)) * 46 * s, gq.w, gq.h, 24 * s, math.Clamp(tq / 0.2, 0, 1) * a0
			if gb then
				local tb = RealTime() - (menu.tBande or 0)
				r3.x, r3.y, r3.w, r3.h, r3.r, r3.k = gb.px, gb.py + (1 - D.rebond(tb / 0.24)) * 22 * s, gb.pw, gb.ph, 24 * s, math.Clamp(tb / 0.14, 0, 1) * a0
			else
				r3.k = 0
			end
			D.flou(rf, R["verre.force"] * passes / math.max(1, math.floor(R["verre.passes"])), passes)
		end
		dessinerFiche(menu, W, H, s, a0, fiche)
		dessinerAnneau(menu, s, survol)
		dessinerQuai(menu, W, H, s, survol, a0, gq)
		if gb then dessinerBande(menu, W, H, s, survol, gb) end
		dessinerCroix(menu, W, H, s, survol, a0)
		if menu.carte then dessinerCarte(menu, W, H, s, survol) end
		dessinerFete(menu, s)
		dessinerMessage(menu, W, H, s)

		if menu.planche and M.Planche then M.Planche(menu, W, H, s) end


		if menu.tourne then
			if not input.IsMouseDown(MOUSE_RIGHT) then
				menu.tourne = nil
				menu.util.enMain = nil
			else
				local cx, cy = input.GetCursorPos()
				local dx, dy = cx - menu.tourne.x, cy - menu.tourne.y
				menu.util.tour = (menu.util.tour or 0) - (dx / (4 * s * 2.6)) * 3
				menu.util.roule = (menu.util.roule or 0) + (dy / (8 * s * 2.6)) * 3
				menu.tourne.x, menu.tourne.y = cx, cy
			end
		end


		local zc = menu.zoneCam or { interdits = { { 0, 0, 0, 0 }, { 0, 0, 0, 0 } } }
		menu.zoneCam = zc

		zc.etat = menu.cadrageEtat or ((menu.vue or menu.carte) and "bande" or "repos")
		zc.cx, zc.x0, zc.x1, zc.y0 = math.floor(W * R["arme.x"]), math.floor(30 * s), math.floor(W - 30 * s), math.floor(56 * s)
		zc.yQuai = math.floor(gq.y - 18 * s)

		zc.yBande = math.floor(gq.y - 14 * s - (R["bande.tete"] + R["tuile.h"] + 18 + 10) * s - 16 * s)

		zc.interdits[1][3] = math.floor(fiche.x + fiche.w - R["stats.marge"] * s)
		zc.interdits[1][4] = math.floor(fiche.y + fiche.h - R["stats.marge"] * s)


		local cr = menu.croix
		if cr then
			local i2 = zc.interdits[2]
			i2[1], i2[2], i2[3], i2[4] = math.floor(cr.x), 0, W, math.floor(cr.y + cr.h)
		end
		A.Camera(modele, menu.e, menu.util, zc)

		if menu.pilote or menu.cadrage then
			local okc, errc = pcall(function()
				menu.cadreMesure = A.Depassement(A.BoitesEcran(modele), zc, zc.etat == "bande" and zc.yBande or zc.yQuai)
				if menu.cadrage and M.CadragePas then M.CadragePas(menu, zc) end
			end)
			if not okc then M.ErreurCadre = tostring(errc) end
		end


		local dt = SysTime() - debut
		menu.cout = (menu.cout or dt) * 0.95 + dt * 0.05
		menu.coutMax = math.max(menu.coutMax or 0, dt)
		if system.HasFocus() then
			local ft = RealFrameTime()
			menu.imgN = (menu.imgN or 0) + 1
			menu.imgSomme = (menu.imgSomme or 0) + ft
			menu.imgPire = math.max(menu.imgPire or 0, ft)
		end
	end

	panneau.Paint = function(self2, W, H)
		if not IsValid(arme) or LocalPlayer():GetActiveWeapon() ~= arme then



			self2:Remove()
			gui.EnableScreenClicker(false)
			A.Remettre(arme)
			return
		end



		local ok, err = pcall(dessiner, self2, W, H)
		if ok then return end
		render.SetScissorRect(0, 0, 0, 0, false)
		render.OverrideBlend(false)
		render.SetStencilEnable(false)
		menu.erreurs = (menu.erreurs or 0) + 1
		M.ErreurMenu = tostring(err)
		if menu.erreurs == 1 then
			ErrorNoHalt("[KAVEN] menu des armes : " .. tostring(err) .. "\n")
			if demo() and M.Rapport then M.Rapport("ERREUR du menu : " .. tostring(err)) end
		end
		if menu.erreurs >= 3 then
			M.Panne = true
			self2:Remove()
			arme.CustomizeHUD = nil
			local origine = M.Origines and M.Origines.CreateCustomizeHUD
			if origine and arme.GetCustomize and arme:GetCustomize() then pcall(origine, arme) end
		end
	end

	panneau.OnMousePressed = function(self2, code)
		if menu.pilote then return end
		local mx, my = input.GetCursorPos()
		if code == MOUSE_LEFT then

			local z = sous(mx, my)
			if not z and not menu.vue then
				if RealTime() - (menu.clicVide or 0) < 0.35 then menu.util = { tour = 0, roule = 0, zoom = 0 } end
				menu.clicVide = RealTime()
			end
			cliquer(menu, z, false)
		elseif code == MOUSE_RIGHT then
			local z = sous(mx, my)
			if z and z.quoi == "piece" then
				cliquer(menu, z, true)
			elseif not z or z.quoi == "bande" then
				menu.tourne = { x = mx, y = my }
				menu.util.enMain = true
			end
		end
	end

	panneau.OnMouseWheeled = function(self2, d)
		if menu.pilote then return true end
		local mx, my = input.GetCursorPos()
		molette(menu, d, mx, my)
		return true
	end

	panneau.OnRemove = function()
		A.AnnulerApercu(modele)
		if M.Menu == menu then M.Menu = nil end
	end
	return panneau
end

