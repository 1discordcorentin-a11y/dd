-- oink.industries
-- lua source: addons/kvn_menu_armes/lua/kvn_menu_armes/cl_pilote.lua




























KVN_MA = KVN_MA or {}
local M = KVN_MA
local A = M.Arme
local V = M.Vignettes

local function rapport(texte)

	net.Start("kvn_menu_armes_trace")
	net.WriteString(string.sub(texte, 1, 4000))
	net.SendToServer()
end
M.Rapport = rapport



function M.Planche(menu, W, H, s)
	local D, K = M.Dessin, M.Couleurs
	D.rect(0, 0, W, H, K.verre, 255)
	local cles = {}
	for cle, e in pairs(V.Entrees) do
		if e.pret then cles[#cles + 1] = cle end
	end
	table.sort(cles)
	local cols, lw, lh = 9, 208 * s, 150 * s
	local parPage = cols * 7
	local debut = (math.max(1, menu.planche) - 1) * parPage
	for i = 1, parPage do
		local cle = cles[debut + i]
		if not cle then break end
		local e = V.Entrees[cle]
		local x = 20 * s + ((i - 1) % cols) * lw
		local y = 10 * s + math.floor((i - 1) / cols) * lh
		D.degrade(x, y, lw - 8 * s, lh - 8 * s, 12 * s, K.sombre1, K.sombre2, 255)
		D.lueur(x + (lw - 8 * s) / 2, y + 64 * s, lw, 120 * s, K.clair, 40)
		V.PoserOmbre(e, x + (lw - 8 * s) / 2 + 2 * s, y + 62 * s + 6 * s, lw - 12 * s, 116 * s, 120)
		V.Poser(e, x + (lw - 8 * s) / 2, y + 62 * s, lw - 12 * s, 116 * s, 255)
		local nom = string.match(cle, "([^:]+)$") or cle
		D.texte(D.couper(nom, "KvnMA.Mini", lw - 14 * s), "KvnMA.Mini", x + (lw - 8 * s) / 2, y + lh - 20 * s, K.gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 255)
	end
	D.texte(#cles .. " photos, page " .. menu.planche, "KvnMA.Puce", W - 20 * s, H - 18 * s, K.craie, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 255)
end

local function zoneDe(quoi, a)
	for _, z in ipairs(M.Zones()) do
		if z.quoi == quoi and z.a == a then return z end
	end
	return nil
end


local function elementN(menu, n)
	local g = menu.geo
	local it = g and g.items and g.items[n]
	if not it then return nil end
	if it.p then return { quoi = "piece", a = it.p }, n end
	if it.pr then return { quoi = "pre", a = it.pr }, n end
	return { quoi = "enregistrer" }, n
end

local function prereglage(menu, nom)
	for _, pr in ipairs(menu.pre or A.Prereglages(menu.m)) do
		if pr.nom == nom then return pr end
	end
	return nil
end

local function etatDuMenu(menu)
	local m = menu.m
	local lignes = {}
	local function l(t) lignes[#lignes + 1] = t end
	l(system.HasFocus() and "JEU AU PREMIER PLAN : il s'en sert peut-etre, ne pas piloter" or "jeu en arriere-plan")
	if M.ErreurMenu then l("derniere erreur du menu : " .. M.ErreurMenu) end
	l(string.format("vue %s, case %s, cible %s, montre %s, reconstructions %d", tostring(menu.vue), tostring(menu.e and menu.e.id),
		tostring(menu.cible and (menu.cible.att or menu.cible.nom)), tostring(m.apercu or "posee"), M.Refaites or 0))
	local cases = {}
	for _, e in ipairs(m.tous) do
		local att = A.Posee(m, e)

		cases[#cases + 1] = (e.ferme and "~" or "") .. (e.autres and "(" or "") .. e.id .. "=" .. #e.pieces .. (att and ("[" .. att .. "]") or "") .. (e.autres and ")" or "")
	end
	l("cases : " .. table.concat(cases, " "))

	local modes = {}
	for _, e in ipairs(m.tous) do
		local md = A.Modes(m, e)
		if md then modes[#modes + 1] = string.format("%s %d/%d « %s »", e.id, md.i, md.n, md.nom) end
	end
	if #modes > 0 then l("modes : " .. table.concat(modes, " ; ")) end
	if (M.FlouMoins or 0) > 0 then l("flou : " .. M.FlouMoins .. " passe(s) retiree(s), PC trop lent") end

	local mx = A.Max(m)
	if mx then
		local t2 = {}
		for _, d in ipairs(A.Lignes) do
			if mx.base[d.id] then t2[#t2 + 1] = string.format("%s %.3f/%.3f", d.id, mx.base[d.id], mx.max[d.id] or -1) end
		end
		l(string.format("max (nue/mieux) : %s ; %d arbres, %.0f ms, %d tranches", table.concat(t2, ", "), mx.n or 0, (mx.duree or 0) * 1000, mx.tranches or 0))
		for _, d in ipairs(A.Lignes) do
			if #(mx.pieces[d.id] or {}) > 0 then l("max " .. d.id .. " : " .. table.concat(mx.pieces[d.id], " ")) end
		end
	elseif m.maxEchec then
		l("max : ECHEC " .. tostring(m.maxEchec))
	elseif m.maxTravail then
		l("max : calcul en cours (" .. tostring(m.maxTravail.tranches) .. " tranches)")
	end
	if menu.geo and menu.vue then
		local g = menu.geo
		l(string.format("bande : %d elements, %s, defilement %d / %d, filtre %s", #g.items, g.defile and "defile" or "tient en entier",
			math.floor(menu.defil or 0), math.floor(g.max or 0), tostring(menu.filtre)))
	end
	if menu.vue == "pre" then
		local noms = {}
		for _, pr in ipairs(menu.pre or {}) do
			local v = pr.vig and V.Entrees[pr.vig.cle]
			noms[#noms + 1] = pr.nom .. (pr.perso and "*" or "") .. (pr.nombre and ("(" .. pr.nombre .. ")") or "")
				.. ((v and v.pret) and "" or (" SANS PHOTO" .. ((v and v.erreur) and (" [" .. v.erreur .. "]") or "")))
		end
		l("pre-reglages (* = au joueur) : " .. table.concat(noms, ", "))
	end
	local st = A.Stats(m)
	local t = {}
	for _, d in ipairs(A.Lignes) do
		local a, b = st.reel[d.id], st.vu[d.id]
		if a or b then t[#t + 1] = string.format("%s %.2f>%.2f", d.id, a or -1, b or -1) end
	end
	l("chiffres : " .. table.concat(t, ", ") .. string.format(" ; bonus %s (vu %s)", tostring(st.bonus), tostring(st.bonusVu)))

	if m.apercuSkin and m.apercuSkin.matieres then
		local mm = {}
		for i, chemin in pairs(m.apercuSkin.matieres) do
			local mat = Material(chemin)
			mm[#mm + 1] = i .. "=" .. chemin .. ((not mat or mat:IsError()) and " ABSENTE" or " ok")
		end
		l("skin essaye : " .. table.concat(mm, " ; "))
	end
	local pretes, total, enErreur = 0, 0, 0
	for _, e in pairs(V.Entrees) do
		total = total + 1
		if e.pret and e.generation == V.Generation then pretes = pretes + 1 end
		if e.erreur then enErreur = enErreur + 1 end
	end
	l(string.format("photos : %d pretes sur %d, %d en erreur, generation %d%s", pretes, total, enErreur, V.Generation, V.Erreur and (" ; derniere erreur : " .. V.Erreur) or ""))
	l(string.format("cout du menu : %.2f ms par image (pire %.2f ms)", (menu.cout or 0) * 1000, (menu.coutMax or 0) * 1000))
	if (menu.imgN or 0) > 0 then
		l(string.format("cadence au premier plan : %.0f images/s en moyenne, pire image %.1f ms, sur %d images", menu.imgN / menu.imgSomme, (menu.imgPire or 0) * 1000, menu.imgN))
	else
		l(string.format("jeu en arriere-plan : %.0f images/s en ce moment", 1 / math.max(0.0001, RealFrameTime())))
	end
	local P = M.Profil
	if P then


		local function ms(b) return string.format("%d images, moyenne %.2f ms, pire %.2f ms", b.n, b.n > 0 and b.somme / b.n * 1000 or 0, b.pire * 1000) end
		if P.placeN > 0 then l(string.format("profil, place de l'arme : %d calculs, %.2f ms en moyenne", P.placeN, P.placeSomme / P.placeN * 1000)) end
		l("profil, images sans reconstruction : " .. ms(P.sans))
		l("profil, images AVEC reconstruction : " .. ms(P.avec))
		l("profil, image d'apres (premier dessin) : " .. ms(P.apres))
		if P.n > 0 then
			l(string.format("profil, reconstructions : %d, moyenne %.2f ms, pire %.2f ms ; en moyenne : arbre et caches %.2f, modele exterieur %.2f, modele vu %.2f",
				P.n, P.somme / P.n * 1000, P.pire * 1000, P.arbre / P.n * 1000, P.wm / P.n * 1000, P.vm / P.n * 1000))
		end
		if P.photoN > 0 then
			l(string.format("profil, photos : %d, moyenne %.2f ms, pire %.2f ms, %d de plus de 8 ms", P.photoN, P.photoSomme / P.photoN * 1000, P.photoPire * 1000, P.photoLentes))
		end
		M.NouveauProfil()
	end
	if M.ErreurFond then l("erreur du fond : " .. M.ErreurFond) end
	if M.ErreurCadre then l("erreur du cadre : " .. M.ErreurCadre) end



	if m.reel and m.reel.ignores then l("hors du cadre, rien de visible : " .. table.concat(m.reel.ignores, ", ")) end
	local cm = menu.cadreMesure
	if cm and cm.bord > -1e8 then
		l(string.format("cadre mesure (%s) : bord %+d px (%s, %s) ; panneau %+d px (%s, %s)", (m.camCible and m.camCible.mesure) and "boites relevees" or "boites calculees",
			math.floor(cm.bord + 0.5), tostring(cm.bordOu), tostring(cm.bordNom), math.floor(cm.panneau + 0.5), tostring(cm.panneauOu), tostring(cm.panneauNom)))
	end
	if M.ErreurSkin then l("erreur du skin essaye : " .. M.ErreurSkin) end

	local c = m.cam
	if c then
		local ecarts = {}
		local rep = m.camRepere
		for _, e in ipairs(m.emps) do
			local p = rep and rep.points[e.i]
			local vu = menu.ecran and menu.ecran[e.i]
			if p and vu then
				local x, y = A.Projeter(m, p, { x = c.x, y = c.y, zoom = c.zoom, tour = c.tour, roule = c.roule, penche = c.penche })
				if x then ecarts[#ecarts + 1] = string.format("%s %d,%d", e.id, math.floor(vu.x - x), math.floor(vu.y - y)) end
			end
		end
		local cadre = m.cadre and string.format("%d,%d a %d,%d", m.cadre[1], m.cadre[2], m.cadre[3], m.cadre[4]) or "?"
		l(string.format("camera : x %.2f y %.2f recul %.2f tour %.1f ; arme nue %s ; ecarts calcul/mesure : %s", c.x, c.y, c.zoom, c.tour, cadre, table.concat(ecarts, " | ")))
	end
	for _, j in ipairs(m.journal or {}) do l(j) end
	m.journal = {}
	return table.concat(lignes, "\n")
end





function M.NouveauProfil()
	local function seau() return { n = 0, somme = 0, pire = 0 } end
	M.Profil = { sans = seau(), avec = seau(), apres = seau(), n = 0, somme = 0, pire = 0, arbre = 0, wm = 0, vm = 0,
		photoN = 0, photoSomme = 0, photoPire = 0, photoLentes = 0, placeN = 0, placeSomme = 0, refaites = M.Refaites or 0 }
end

hook.Add("PreRender", "kvn_menu_armes_profil", function()
	local P = M.Profil
	if P then P.debut = SysTime() end
end)
hook.Add("PostRender", "kvn_menu_armes_profil", function()
	local P = M.Profil
	if not (P and P.debut) then return end
	local dt = SysTime() - P.debut
	P.debut = nil
	local refaite = (M.Refaites or 0) ~= P.refaites
	P.refaites = M.Refaites or 0
	local b = (refaite and P.avec) or (P.suivante and P.apres) or P.sans
	P.suivante = refaite
	b.n, b.somme, b.pire = b.n + 1, b.somme + dt, math.max(b.pire, dt)
end)

net.Receive("kvn_menu_armes_pilote", function()
	if not M.Demo() then return end
	local quoi = net.ReadString()
	local a = net.ReadString()
	local arg = {}
	for x in string.gmatch(a, "%S+") do arg[#arg + 1] = x end
	if quoi == "arc9" then
		M.Arret = arg[1] == "1"
		rapport("arc9 d'origine : " .. tostring(M.Arret))
		return
	elseif quoi == "toutes" then
		M.Toutes = arg[1] == "1"
		M.Envelopper()
		rapport("toutes les armes du pack : " .. tostring(M.Toutes))
		return
	elseif quoi == "regler" then
		local cle = arg[1]
		if cle and M.RDefauts[cle] ~= nil and tonumber(arg[2]) then
			M.R[cle] = tonumber(arg[2])
			M.ReglagesVersion = (M.ReglagesVersion or 0) + 1

			if string.sub(cle, 1, 4) == "vig." or string.sub(cle, 1, 4) == "lum." then V.Refaire() end
		else
			rapport("reglage inconnu : " .. tostring(cle))
		end
		return
	elseif quoi == "reglages" then
		local t = {}
		for k, v in pairs(M.R) do
			if v ~= M.RDefauts[k] then t[#t + 1] = k .. "=" .. tostring(v) end
		end
		table.sort(t)
		rapport("reglages changes : " .. (#t > 0 and table.concat(t, " ") or "aucun"))
		return
	elseif quoi == "vignettes" then
		V.Refaire()
		return
	elseif quoi == "profil" then
		if arg[1] == "1" then M.NouveauProfil() else M.Profil = nil end
		rapport("profil : " .. tostring(M.Profil ~= nil))
		return
	end
	local menu = M.Menu
	local premierPlan = system.HasFocus()
	if not (menu and IsValid(menu.panneau)) then
		if quoi == "rapport" then
			rapport("menu ferme, reconstructions " .. tostring(M.Refaites or 0) .. (premierPlan and " ; JEU AU PREMIER PLAN" or " ; jeu en arriere-plan")
				.. (M.ErreurMenu and (" ; derniere erreur du menu : " .. M.ErreurMenu) or "") .. (M.Panne and " ; MENU EN PANNE (celui d'ARC9 a pris la place)" or ""))
		end
		return
	end
	if quoi == "libre" then
		menu.pilote = nil
		timer.Remove("kvn_menu_armes_parcours")
		return
	end


	if premierPlan and quoi ~= "rapport" and quoi ~= "mesure" and quoi ~= "planche" then
		timer.Remove("kvn_menu_armes_parcours")
		rapport("JEU AU PREMIER PLAN : le pilote ne touche a rien (« " .. quoi .. " » ignore)")
		return
	end
	local W, H = ScrW(), ScrH()
	local sx, sy = W / 1920, H / 1080
	menu.pilote = menu.pilote or { x = -1, y = -1 }
	local p = menu.pilote
	if quoi == "souris" then
		p.balai, p.suit = nil, nil
		p.x, p.y = (tonumber(arg[1]) or 0) * sx, (tonumber(arg[2]) or 0) * sy
	elseif quoi == "sur" then
		p.balai, p.suit = nil, nil
		if arg[1] == "piece" or arg[1] == "att" then
			local suit, rang
			if arg[1] == "piece" then
				suit, rang = elementN(menu, tonumber(arg[2]) or 1)
			else
				for i, it in ipairs(menu.geo and menu.geo.items or {}) do
					if it.p and it.p.att == arg[2] then suit, rang = { quoi = "piece", a = it.p }, i end
				end
			end
			if suit then
				M.Montrer(menu, rang)
				p.suit = suit
			else
				rapport("element introuvable : " .. tostring(arg[2]))
			end
		elseif arg[1] == "case" then
			p.suit = { quoi = "case", a = tonumber(arg[2]) or 1 }
		elseif arg[1] == "filtre" then
			p.suit = { quoi = "filtre", a = arg[2] }
		elseif arg[1] == "onglet" then
			for _, e in ipairs(menu.m.autres) do
				if e.id == arg[2] then p.suit = { quoi = "onglet", a = e } end
			end
		elseif arg[1] == "fleche" then
			p.suit = { quoi = "fleche", a = tonumber(arg[2]) or 1 }
		elseif arg[1] == "mode" then
			p.suit = { quoi = "mode" }
		elseif arg[1] == "enregistrer" then
			p.suit = { quoi = "enregistrer" }
		elseif arg[1] == "bouton" then
			p.suit = { quoi = "bouton", a = arg[2] }
		end
	elseif quoi == "dehors" then
		p.balai, p.suit = nil, nil
		timer.Remove("kvn_menu_armes_parcours")
		p.x, p.y = W / 2, 60 * sy
	elseif quoi == "balayer" then
		p.suit = nil
		local s1, s2 = elementN(menu, tonumber(arg[1]) or 1), elementN(menu, tonumber(arg[2]) or 2)
		local z1, z2 = s1 and zoneDe(s1.quoi, s1.a), s2 and zoneDe(s2.quoi, s2.a)
		if z1 and z2 then
			p.balai = { t0 = RealTime(), duree = math.max(0.05, tonumber(arg[3]) or 1), allers = math.max(1, math.floor(tonumber(arg[4]) or 1)),
				x0 = z1.x + z1.w / 2, y0 = z1.y + z1.h / 2, x1 = z2.x + z2.w / 2, y1 = z2.y + z2.h / 2 }
		else
			rapport("balayage impossible : elements hors de l'ecran")
		end
	elseif quoi == "parcourir" then

		local pas = math.max(0.2, tonumber(arg[1]) or 0.6)
		local i = 0
		local n = menu.geo and #menu.geo.items or 0
		p.balai = nil
		timer.Create("kvn_menu_armes_parcours", pas, n + 1, function()
			local mn = M.Menu
			if not (mn and mn == menu and IsValid(mn.panneau) and mn.pilote) or system.HasFocus() then
				timer.Remove("kvn_menu_armes_parcours")
				return
			end
			i = i + 1
			local suit, rang = elementN(mn, i)
			if suit then
				M.Montrer(mn, rang)
				mn.pilote.suit = suit
			else
				mn.pilote.suit = nil
				mn.pilote.x, mn.pilote.y = W / 2, 60 * sy
			end
		end)
	elseif quoi == "clic" then
		M.Cliquer(menu, M.Sous(p.x or -1, p.y or -1), arg[1] == "droit")
	elseif quoi == "molette" then
		M.Molette(menu, tonumber(arg[1]) or -1, p.x or -1, p.y or -1)
	elseif quoi == "rapport" then
		rapport(etatDuMenu(menu))
	elseif quoi == "mesure" then
		menu.imgN, menu.imgSomme, menu.imgPire, menu.coutMax = 0, 0, 0, 0
	elseif quoi == "ouvrir" then
		p.suit, p.balai = nil, nil
		p.x, p.y = -1, -1
		if arg[1] == "autres" or arg[1] == "pre" then
			if menu.vue ~= arg[1] then M.OuvrirVue(menu, arg[1]) end
		else
			for _, e in ipairs(menu.m.tous) do
				if e.id == arg[1] and menu.e ~= e then M.OuvrirCase(menu, e) end
			end
		end
	elseif quoi == "fermer" then
		M.FermerBande(menu, false)
	elseif quoi == "carte" then
		local suit = elementN(menu, tonumber(arg[1]) or 1)
		if suit and suit.quoi == "piece" and menu.e then M.OuvrirCarte(menu, menu.e, suit.a) end
	elseif quoi == "debloquer" then
		M.Debloquer(menu)
	elseif quoi == "enregistrer" then

		if menu.vue ~= "pre" then M.OuvrirVue(menu, "pre") end
		M.Enregistrer(menu, table.concat(arg, " "))
	elseif quoi == "appliquer" then
		if menu.vue ~= "pre" then M.OuvrirVue(menu, "pre") end
		local pr = prereglage(menu, table.concat(arg, " "))
		if pr then
			M.Cliquer(menu, { quoi = "pre", a = pr }, false)
		else
			rapport("pre-reglage introuvable : " .. table.concat(arg, " "))
		end
	elseif quoi == "supprimer" then
		if menu.vue ~= "pre" then M.OuvrirVue(menu, "pre") end
		local pr = prereglage(menu, table.concat(arg, " "))
		if pr and pr.perso then

			pr.armeSuppr = RealTime()
			M.Supprimer(menu, pr)
		else
			rapport("pre-reglage introuvable, ou pas au joueur : " .. table.concat(arg, " "))
		end
	elseif quoi == "max" then


		for _ = 1, 400 do
			if A.MaxAvancer(menu.m, 0.05) then break end
		end
		if arg[1] == "poser" and arg[2] then
			if not A.MaxPoser(menu.m, arg[2]) then rapport("max : rien a poser pour « " .. tostring(arg[2]) .. " »") end
		end
	elseif quoi == "cadrage" then

		M.CadrageLancer(menu, arg[1])
	elseif quoi == "planche" then
		menu.planche = tonumber(arg[1])
	elseif quoi == "tourner" then
		menu.util.tour, menu.util.roule = tonumber(arg[1]) or 0, tonumber(arg[2]) or 0
	elseif quoi == "zoom" then
		menu.util.zoom = tonumber(arg[1]) or 0
	end
end)














local C
local TOLERANCE = 6

local function cadrageFin(pourquoi)
	local c = C
	C = nil
	if not c then return end
	local menu, m = c.menu, c.m
	menu.cadrage, menu.cadrageEtat = nil, nil
	m.camImmediat = nil
	pcall(A.AnnulerApercu, m)
	pcall(M.FermerBande, menu, false)
	local lignes = {}
	lignes[#lignes + 1] = string.format("cadrage %s : %d essais mesures (%d liste ouverte, %d au repos), %d sautes, %d sur des boites calculees ; %d DEPASSEMENT(S) ; pire bord %+d px (%s), pire panneau %+d px (%s) ; %.0f s ; %s",
		c.classe, c.mesures, c.nBande, c.nRepos, c.sautes, c.calculees, #c.depassements, math.floor(c.pireBord + 0.5), c.pireBordQuoi or "-",
		math.floor(c.pirePanneau + 0.5), c.pirePanneauQuoi or "-", RealTime() - c.t0, pourquoi)
	if c.long then lignes[#lignes + 1] = "cadrage " .. c.classe .. " : l'arme la plus encombree : " .. c.long end
	local horsCadre = {}
	for nom in pairs(c.ignores) do horsCadre[#horsCadre + 1] = nom end
	table.sort(horsCadre)
	if #horsCadre > 0 then lignes[#lignes + 1] = "cadrage " .. c.classe .. " : hors du cadre, rien de visible : " .. table.concat(horsCadre, ", ") end
	for k, d in ipairs(c.depassements) do
		if k <= 12 then lignes[#lignes + 1] = "cadrage " .. c.classe .. " : DEPASSE : " .. d end
	end
	lignes[#lignes + 1] = "cadrage " .. c.classe .. " : FIN"

	pcall(function()
		file.CreateDir("kvn_menu_armes")
		local t = { lignes[1] }
		if c.long then t[#t + 1] = "la plus encombree : " .. c.long end
		if #horsCadre > 0 then t[#t + 1] = "hors du cadre, rien de visible : " .. table.concat(horsCadre, ", ") end
		t[#t + 1] = "DEPASSEMENTS (" .. #c.depassements .. ") :"
		for _, d in ipairs(c.depassements) do t[#t + 1] = "  " .. d end
		t[#t + 1] = "TOUT (etat | essai | bord px, ou, quoi | panneau px, ou, quoi | boites) :"
		for _, d in ipairs(c.tout) do t[#t + 1] = "  " .. d end
		file.Write("kvn_menu_armes/cadrage_" .. c.classe .. ".txt", table.concat(t, "\n"))
	end)
	rapport(table.concat(lignes, "\n"))
end



local function encombrement(m)
	local r = m.reel
	if not (r and r.n > 0) then return 0 end
	local x0, y0, z0, x1, y1, z1 = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
	for i = 1, r.n do
		local p = r.pts[i]
		if p[1] < x0 then x0 = p[1] end
		if p[1] > x1 then x1 = p[1] end
		if p[2] < y0 then y0 = p[2] end
		if p[2] > y1 then y1 = p[2] end
		if p[3] < z0 then z0 = p[3] end
		if p[3] > z1 then z1 = p[3] end
	end
	return math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2 + (z1 - z0) ^ 2)
end


local function cadrageLong(c)
	local m, arme = c.m, c.m.arme

	local choix = {}
	for _, et in ipairs(c.etapes) do
		if et.e and et.p and et.taille and not et.saute then
			local x = choix[et.e]
			if not x or et.taille > x.taille then choix[et.e] = { p = et.p, taille = et.taille } end
		end
	end
	local ordre = {}
	for e, x in pairs(choix) do
		if x.taille > (c.tailleNue or 0) + 0.25 then ordre[#ordre + 1] = { e = e, p = x.p, taille = x.taille } end
	end
	table.sort(ordre, function(a, b)
		if a.taille ~= b.taille then return a.taille > b.taille end
		return a.e.i < b.e.i
	end)


	pcall(A.AnnulerApercu, m)
	local garde = M.Max.Garder(arme)
	local t = A.Arbre(arme)
	local noms = {}
	for _, x in ipairs(ordre) do
		local essai = table.Copy(t)
		M.Max.Poser(essai, x.e, x.p, m.origines)
		local reste = M.Max.Tenir(arme, essai, m.origines)
		if reste and M.Max.Porte(reste, x.e, x.p) then
			t = reste
			noms[#noms + 1] = x.e.id .. ":" .. tostring(x.p.att)
		end
	end
	M.Max.Rendre(arme, garde)
	c.long = #noms > 0 and table.concat(noms, " ") or nil
	if not c.long then return false end
	local E = {}
	E[1] = { arbre = t, cle = "cadrage:long", nom = "la plus encombree", repos = true }
	for _, e in ipairs(m.tous) do
		if e.genre ~= "skin" and not e.image and e.genre ~= "breloque" then
			for _, p in ipairs(e.pieces) do
				local t2 = table.Copy(t)
				M.Max.Poser(t2, e, p, m.origines)
				E[#E + 1] = { arbre = t2, e = e, cle = "cadrage:long:" .. e.id .. ":" .. tostring(p.att), nom = "encombree + " .. e.id .. ":" .. tostring(p.att) }
			end
		end
	end
	c.etapes, c.i, c.etape = E, 0, nil
	return true
end

local function cadrageNoter(c, et, etat, d)
	local m = c.m
	local mesure = m.camCible and m.camCible.mesure
	for _, nom in ipairs(m.reel and m.reel.ignores or {}) do c.ignores[nom] = true end
	c.mesures = c.mesures + 1
	if etat == "bande" then c.nBande = c.nBande + 1 else c.nRepos = c.nRepos + 1 end
	if not mesure then c.calculees = c.calculees + 1 end
	local nom = et.nom or et.cle or "?"
	local quoi = etat .. " | " .. nom
	if d.bord > c.pireBord then c.pireBord, c.pireBordQuoi = d.bord, quoi .. ", " .. tostring(d.bordOu) .. ", " .. tostring(d.bordNom) end
	if d.panneau > c.pirePanneau then c.pirePanneau, c.pirePanneauQuoi = d.panneau, quoi .. ", " .. tostring(d.panneauOu) .. ", " .. tostring(d.panneauNom) end
	local ligne = string.format("%s | bord %+d px, %s, %s | panneau %+d px, %s, %s | %s", quoi, math.floor(d.bord + 0.5), tostring(d.bordOu), tostring(d.bordNom),
		math.floor(d.panneau + 0.5), tostring(d.panneauOu), tostring(d.panneauNom), mesure and "mesurees" or "CALCULEES")
	c.tout[#c.tout + 1] = ligne
	if d.bord > TOLERANCE or d.panneau > 0 then c.depassements[#c.depassements + 1] = ligne end
end



function M.CadragePas(menu, zc)
	local c = C
	if not c or c.menu ~= menu then return end
	if system.HasFocus() then return cadrageFin("INTERROMPU : le jeu est au premier plan") end
	local m = c.m
	local arme = m.arme
	if not IsValid(arme) then return cadrageFin("INTERROMPU : plus d'arme") end
	c.image = c.image + 1
	local et = c.etape
	if not et then
		c.i = c.i + 1
		et = c.etapes[c.i]
		if not et then
			if c.partie == 1 and c.mode ~= "simple" then
				c.partie = 2
				local ok, suite = pcall(cadrageLong, c)
				if ok and suite then return end
				if not ok then c.long = "ERREUR " .. tostring(suite) end
			end
			return cadrageFin("complet")
		end
		c.etape = et
		et.image, et.etat = c.image, "bande"
		menu.cadrageEtat = nil

		if et.pr then
			if menu.vue ~= "pre" then M.OuvrirVue(menu, "pre") end
			A.PrereglageApercu(m, et.pr)
			et.cle, et.nom = "pre:" .. tostring(et.pr.fichier), "pre-reglage " .. tostring(et.pr.nom)
		elseif et.arbre then
			if et.e and menu.e ~= et.e then M.OuvrirCase(menu, et.e) end
			if not menu.vue and m.tous[1] then M.OuvrirCase(menu, m.tous[1]) end
			A.ApercuArbre(m, et.arbre, et.cle)
		else
			if menu.e ~= et.e or not menu.vue then M.OuvrirCase(menu, et.e) end
			et.cle = et.e.id .. ":" .. tostring(et.p.att)
			et.nom = et.cle
			if et.p.bloque or et.e.ferme then
				et.saute = true
				c.sautes = c.sautes + 1
				c.tout[#c.tout + 1] = "saute | " .. et.cle .. " | l'arme ne l'accepte pas en ce moment"
				c.etape = nil
			else
				A.Apercu(m, et.e, et.p)
			end
		end
		return
	end


	local age = c.image - et.image
	local releve = m.reel and m.reel.vm == arme.VModel
	if age < 3 or (not releve and age < 12) then return end
	local d = menu.cadreMesure
	if d then


		local stable = et.dernier and math.abs(et.dernier[1] - d.bord) < 0.6 and math.abs(et.dernier[2] - d.panneau) < 0.6
		et.dernier = { d.bord, d.panneau }
		if not stable and age < 40 then return end
		cadrageNoter(c, et, et.etat, d)
	end
	if et.etat == "bande" then
		et.taille = encombrement(m)
		if et.arbre == nil or et.repos then

			et.etat, et.image, et.dernier = "repos", c.image, nil
			menu.cadrageEtat = "repos"
			return
		end
	end
	menu.cadrageEtat = nil
	c.etape = nil
end

function M.CadrageLancer(menu, mode)
	if C then cadrageFin("relance") end
	local m = menu.m
	local c = { menu = menu, m = m, classe = m.classe, mode = mode or "tout", etapes = {}, i = 0, image = 0, partie = 1, t0 = RealTime(),
		mesures = 0, nBande = 0, nRepos = 0, sautes = 0, calculees = 0, depassements = {}, tout = {}, ignores = {}, pireBord = -math.huge, pirePanneau = -math.huge }
	pcall(A.AnnulerApercu, m)
	c.tailleNue = encombrement(m)
	for _, e in ipairs(m.tous) do
		if e.genre ~= "skin" and not e.image and e.genre ~= "breloque" then
			for _, p in ipairs(e.pieces) do c.etapes[#c.etapes + 1] = { e = e, p = p } end
		end
	end
	for _, pr in ipairs(A.Prereglages(m) or {}) do c.etapes[#c.etapes + 1] = { pr = pr } end
	menu.cadrage = true
	menu.pilote = menu.pilote or { x = -1, y = -1 }
	m.camImmediat = true
	C = c
	rapport(string.format("cadrage %s : %d essais a faire (%s)", c.classe, #c.etapes, c.mode))
end


hook.Add("Think", "kvn_menu_armes_cadrage", function()
	local c = C
	if not c then return end
	if M.Menu ~= c.menu or not IsValid(c.menu.panneau) then cadrageFin("INTERROMPU : le menu s'est ferme") end
end)

