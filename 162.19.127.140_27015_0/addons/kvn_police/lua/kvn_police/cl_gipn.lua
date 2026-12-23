-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_gipn.lua

















if SERVER then return end

KvnPolice = KvnPolice or {}
local K = KvnPolice
local P = K.Pages or {}
K.Pages = P
P.Defs = P.Defs or {}
P.Demos = P.Demos or {}

local function C() return K.Config or {} end



local LF, HF = 1280, 700
local CW, CH, ECART = 290, 520, 16
local CX0 = (LF - (4 * CW + 3 * ECART)) / 2
local CY0 = 108
local PAD = 24
local T2, T3 = 168, 117

local ORDRE_DEFAUT = { "assaut", "tireur", "brecheur", "medecin" }
local PICTOS = { assaut = "spe_assaut", tireur = "spe_tireur", brecheur = "spe_brecheur", medecin = "spe_medecin" }
local NOMS_DEFAUT = { assaut = "Assaut", tireur = "Tireur d'élite", brecheur = "Brécheur", medecin = "Médecin" }
local PLACES_DEFAUT = { assaut = 2, tireur = 1, brecheur = 1, medecin = 1 }


local PHRASES = {
	assaut = "Tu passes la porte en premier et tu tiens la pièce.",
	tireur = "Tu couvres l'équipe de loin. Un tir, au bon moment.",
	brecheur = "Tu ouvres la voie, bouclier devant. Les autres te suivent.",
	medecin = "Tu gardes l'équipe debout et tu relèves ceux qui tombent.",
}




local ICONES = {
	arc9_go_fiveseven = "c2_pistolet", arc9_go_deagle = "c2_pistolet",
	arc9_go_usp = "c2_pistolet", arc9_go_glock = "c2_pistolet",
	arc9_go_ump = "c2_pm", arc9_go_mp5sd = "c2_pm", arc9_go_mp5 = "c2_pm", arc9_go_p90 = "c2_pm", arc9_go_mp7 = "c2_pm",
	arc9_go_mp9 = "c2_pm",
	arc9_go_m4a1 = "c2_fusil", arc9_go_m4a4 = "c2_fusil", arc9_go_famas = "c2_fusil", arc9_go_aug = "c2_fusil",
	arc9_go_sg553 = "c2_fusil",
	arc9_go_nova = "c2_pompe", arc9_go_m3 = "c2_pompe", arc9_go_xm1014 = "c2_pompe", arc9_go_mag7 = "c2_pompe",
	arc9_go_awp = "c2_precision", arc9_go_ssg08 = "c2_precision",
	kvn_police_bouclier = "c2_bouclier", kvn_police_bouclier_leger = "c2_bouclier",
}
local PROPORTIONS = { c2_pistolet = 1.333, c2_pm = 1.667, c2_fusil = 1.889, c2_pompe = 1.889, c2_precision = 2,
	c2_grenade = 1, c2_bouclier = 1, c2_trousse = 1.111, c2_defib = 1.111 }


local function iconeDe(classe)
	if ICONES[classe] then return ICONES[classe] end
	local c = string.lower(classe)
	local function a(m) return string.find(c, m, 1, true) ~= nil end
	if a("nade") or a("grenade") or a("flash") or a("smoke") then return "c2_grenade" end
	if a("defib") then return "c2_defib" end
	if a("med") or a("trousse") or a("soin") or a("heal") or a("kit") then return "c2_trousse" end
	if a("bouclier") or a("shield") then return "c2_bouclier" end
	if a("awp") or a("sniper") or a("ssg") then return "c2_precision" end
	if a("xm1014") or a("nova") or a("shotgun") or a("pompe") then return "c2_pompe" end
	if a("p2000") or a("glock") or a("usp") or a("deagle") or a("seven") or a("pist") then return "c2_pistolet" end
	if a("mp5") or a("ump") or a("p90") or a("smg") then return "c2_pm" end
	return "c2_fusil"
end

local function estGrenade(classe)
	local g = C().Grenades
	return (istable(g) and g[classe]) or iconeDe(classe) == "c2_grenade"
end

local NOMS_REPLI = { arc9_go_xm1014 = "XM1014", kvn_police_bouclier = "Bouclier", kvn_police_bouclier_leger = "Bouclier léger" }
local function nomArme(classe)
	local n = C().NomsArmes and C().NomsArmes[classe]
	if isstring(n) then return n end
	if NOMS_REPLI[classe] then return NOMS_REPLI[classe] end
	local w = weapons.GetStored(classe)
	if w and isstring(w.PrintName) and w.PrintName ~= "" then return language.GetPhrase(w.PrintName) end
	return classe
end

local function defBranche(id)
	local b = C().Branches
	return istable(b) and b[id] or nil
end


local function auGrade(v, grade)
	if isfunction(v) then
		local ok, r = pcall(v, grade)
		return ok and r or nil
	end
	if istable(v) and v[1] == nil and next(v) ~= nil then
		local mieux, gm = nil, -1
		for g, x in pairs(v) do
			if isnumber(g) and g <= grade and g > gm then mieux, gm = x, g end
		end
		if gm >= 0 then return mieux end
	end
	return v
end



local REMPLACEES = { arc9_go_p2000 = "arc9_go_usp" }
local function recue(classe)
	if K.ClasseArme then
		local ok, r = pcall(K.ClasseArme, classe)
		if ok and isstring(r) then return r end
	end
	local r = (istable(C().Remplacees) and C().Remplacees[classe]) or REMPLACEES[classe]
	return isstring(r) and r or classe
end



local function classesKit(def, grade)
	if istable(def.kit) then
		local l = {}
		for _, e in ipairs(def.kit) do
			if istable(e) and isstring(e.classe) and grade >= (tonumber(e.min) or 1) and grade <= (tonumber(e.max) or 99) then
				l[#l + 1] = e.classe
			end
		end
		return l
	end
	local a = def.armes
	local mt = istable(a) and getmetatable(a)
	if isfunction(a) or (mt and mt.__call) then
		local ok, r = pcall(a, grade)
		return ok and istable(r) and r or {}
	end
	local r = auGrade(a, grade)
	return istable(r) and r or {}
end




local function ligneGrenades(g, grade)
	g = auGrade(g, grade)
	if isnumber(g) then return g > 0 and (g .. (g > 1 and " grenades" or " grenade")) or nil end
	if not istable(g) then return nil end
	local noms = C().NomsGrenades or {}
	local ordre = C().ArmesGrenades or {}
	local morceaux, vus = {}, {}
	local function ajouter(classe, n)
		n = tonumber(n) or 0
		if n <= 0 or vus[classe] then return end
		vus[classe] = true
		local nm = noms[classe]
		local mot = istable(nm) and (n > 1 and nm[2] or nm[1]) or string.lower(nomArme(classe))
		morceaux[#morceaux + 1] = n .. " " .. mot
	end
	for _, classe in ipairs(ordre) do if g[classe] then ajouter(classe, g[classe]) end end
	for classe, n in SortedPairs(g) do ajouter(classe, n) end
	return #morceaux > 0 and table.concat(morceaux, " · ") or nil
end


local kits = {}
local function equipement(id, grade)
	local cle = id .. ":" .. grade
	local k = kits[cle]
	if k then return k.armes, k.grenades end
	local def = defBranche(id) or {}
	local armes, types, vues = {}, 0, {}
	for _, classe in ipairs(classesKit(def, grade)) do
		if isstring(classe) then
			if estGrenade(classe) then types = types + 1
			else
				classe = recue(classe)
				if not vues[classe] then
					vues[classe] = true
					armes[#armes + 1] = { classe = classe, nom = nomArme(classe), icone = iconeDe(classe) }
				end
			end
		end
	end
	local g = ligneGrenades(def.grenades, grade)
	if g == nil and types > 0 then g = types .. (types > 1 and " grenades" or " grenade") end
	kits[cle] = { armes = armes, grenades = g }
	return armes, g
end


P.IconeArme = function(classe)
	local ic = iconeDe(classe)
	return ic, PROPORTIONS[ic] or 1
end
P.NomArme = nomArme
P.ArmeRecue = recue
P.LigneGrenades = ligneGrenades

local function nombreGrades()
	local g = C().Grades
	return istable(g) and #g > 0 and #g or 10
end

local function nomGrade(g)
	if K.InfoGrade then
		local ok, i = pcall(K.InfoGrade, g)
		if ok and istable(i) and isstring(i.nom) then return i.nom end
	end
	local d = C().Grades and C().Grades[g]
	return d and d.nom or ("grade " .. g)
end


local function prochaine(id, grade)
	local actuel = {}
	for _, a in ipairs((equipement(id, grade))) do actuel[a.classe] = true end
	for g = grade + 1, nombreGrades() do
		for _, a in ipairs((equipement(id, g))) do
			if not actuel[a.classe] then return a, g end
		end
	end
	return nil
end



local function ordreBranches()
	local cfg = C()
	local l = {}
	for _, id in ipairs(cfg.OrdreBranches or ORDRE_DEFAUT) do
		if not cfg.Branches or cfg.Branches[id] then l[#l + 1] = id end
	end
	if #l == 0 then l = ORDRE_DEFAUT end
	return l
end

local function placesDe(id)
	local d = defBranche(id)
	return math.max(1, math.floor(tonumber(d and d.places) or PLACES_DEFAUT[id] or 1))
end

local function nomBranche(id)
	local d = defBranche(id)
	return (d and isstring(d.nom) and d.nom) or NOMS_DEFAUT[id] or id
end


local function nomCourt(nom, grade)
	nom = tostring(nom or "")
	local famille = string.match(nom, "%s(%S+)$") or nom
	local g = tonumber(grade)
	local d = g and C().Grades and C().Grades[g]
	return d and d.court and (d.court .. " " .. famille) or nom
end

local function monNom()
	local p = LocalPlayer()
	return IsValid(p) and p:Nick() or ""
end


local function placesServeur(d)
	local t = {}
	local grades = istable(d.prisGrade) and d.prisGrade or {}
	for _, id in ipairs(ordreBranches()) do
		local b = istable(d.branches) and istable(d.branches[id]) and d.branches[id] or nil
		local autres, sautee = {}, false
		local pris = b and b.prisPar
		if isstring(pris) then pris = { pris } end
		for _, nom in ipairs(istable(pris) and pris or {}) do
			if isstring(nom) then
				if nom == monNom() and not sautee then sautee = true
				else autres[#autres + 1] = nomCourt(nom, grades[nom]) end
			end
		end
		t[id] = { autres = autres, libresServeur = b and tonumber(b.libres) or nil }
	end
	return t
end


local function placesEffectif()
	local t = {}
	local moi = IsValid(LocalPlayer()) and LocalPlayer():EntIndex()
	for _, id in ipairs(ordreBranches()) do t[id] = { autres = {} } end
	for _, a in ipairs(K.Effectif or {}) do
		if istable(a) and a.metier == "gipn" and t[a.branche] and tonumber(a.e) ~= moi then
			local l = t[a.branche].autres
			l[#l + 1] = nomCourt(a.nom, a.grade)
		end
	end
	return t
end

local function actuelle(s)
	if s.choisi then return s.choisi end
	if isstring(s.donnees.actuelle) then return s.donnees.actuelle end
	if s.actuelleDemo then return s.actuelleDemo end
	local m = K.Moi and K.Moi.service
	if m and m.metier == "gipn" and isstring(m.branche) then return m.branche end
	return nil
end


local function poste(s, id)
	local pl = s.places and s.places[id] or { autres = {} }
	local places = placesDe(id)
	local moiIci = actuelle(s) == id
	local libres = places - #pl.autres - (moiIci and 1 or 0)

	if pl.libresServeur and not s.choisi then libres = math.min(libres, pl.libresServeur) end
	libres = math.max((s.donnees.horsPlaces and not moiIci) and 1 or 0, libres)
	local etat
	if moiIci then etat = "moi"
	elseif libres <= 0 then etat = "complet"
	elseif s.bloque then etat = "bloque"
	else etat = "libre" end
	return { id = id, places = places, libres = libres, autres = pl.autres, moi = moiIci, etat = etat }
end



local function resteLibre(s)
	if s.demo and s.resteDemo then return s.resteDemo end
	return math.max(0, (s.libreJusqua or 0) - RealTime())
end


local function auCommissariat(s)
	if s.demo and s.commissariatDemo ~= nil then return s.commissariatDemo end
	local p = LocalPlayer()
	if not IsValid(p) then return nil end
	if K.PresDuCommissariat then
		local ok, v = pcall(K.PresDuCommissariat, p:GetPos())
		if ok and isbool(v) then return v end
	end
	local cfg = C()
	local centre = cfg.Commissariat and cfg.Commissariat[game.GetMap()]
	if not isvector(centre) then return nil end
	local r = tonumber(cfg.RayonCommissariat) or 800
	return p:GetPos():DistToSqr(centre) <= r * r
end


local function auVehicule(s)
	if s.demo then return false end
	local p = LocalPlayer()
	if not (IsValid(p) and K.PresVehiculeGIGN) then return false end
	local ok, v = pcall(K.PresVehiculeGIGN, p)
	return ok and v == true
end

local E = "\194\160"
local function delai(sec)
	sec = math.max(0, math.floor(sec))
	local m, r = math.floor(sec / 60), sec % 60
	if m == 0 then return r .. E .. "s" end
	return m .. E .. "min" .. E .. string.format("%02d", r)
end



local function choisir(s, id)
	if s.choisi or s.fermeture then return end
	s.choisi, s.tChoix = id, RealTime()
	if K.Dessin.Son then K.Dessin.Son("ok") end
	P.Envoyer("GIPN_CHOISIR", { branche = id }, s.demo)
	timer.Simple(0.8, function()
		if P.NatifSession() == s and not s.fermeture then P.NatifFermer("choisi", true) end
	end)
end


local function entree(s, ouverture, i)
	local e = K.Dessin.Sortie(math.Clamp((ouverture - 0.05 - (i - 1) * 0.05) / 0.32, 0, 1))
	return e, (1 - e) * 10
end

local function texteEtat(p)
	if p.etat == "moi" then return "Ton poste" end
	if p.libres <= 0 then return "Complet" end
	if p.places == 1 then return "Libre" end
	return p.libres .. (p.libres > 1 and " places libres" or " place libre")
end

local function qui(p)
	local l = p.autres
	if #l == 0 then return nil end
	if p.moi then return "Avec toi : " .. table.concat(l, " et ") end
	return "Tenu par " .. table.concat(l, " et ")
end

local function carteFond(s, i, id, ouverture)
	local N, D, th = P.N, K.Dessin, s.th
	local e, dy = entree(s, ouverture, i)
	local x, y = CX0 + (i - 1) * (CW + ECART), CY0 + dy
	local p = poste(s, id)
	local fondu = D.Fondu
	D.Fondu = fondu * e
	local sv = (p.etat == "libre" and not s.choisi) and N.Survol("poste" .. id) or 0
	if p.etat == "complet" or p.etat == "bloque" then
		N.Verre(x, y, CW, CH, 22, 7, 24)
	else
		N.Verre(x, y, CW, CH, 22, 12 + 8 * sv, 38 + 26 * sv, nil, 60)
	end

	if p.etat == "moi" then
		local a = s.tChoix and math.Clamp((RealTime() - s.tChoix) / 0.25, 0, 1) or 1
		N.Boite(x, y, CW, CH, 22, th.accent, 9 * a)
		N.Filet(x, y, CW, CH, 22, th.accent, 150 * a)
	end
	D.Fondu = fondu
end

local function ligneKit(s, x, y, icone, texte, eteinte)
	local N, th = P.N, s.th
	local pr = PROPORTIONS[icone] or 1
	local h = 14
	local w = h * pr

	N.Img(icone, x + (30 - w) / 2, y + 4, w, h, th.texte, eteinte and 90 or 196)

	local css = N.Ajuster(texte, "gras", 15, CW - 2 * PAD - 40, 12.5)
	N.T(texte, "gras", css, x + 40, y, th.texte, 0, eteinte and T2 or 255, 22)
end

local function carte(s, i, id, maintenant, ouverture, grade)
	local N, D, th = P.N, K.Dessin, s.th
	local e, dy = entree(s, ouverture, i)
	local x, y = CX0 + (i - 1) * (CW + ECART), CY0 + dy
	local p = poste(s, id)
	local fondu = D.Fondu
	D.Fondu = fondu * e
	local libre = p.etat == "libre" and not s.choisi
	local sv = libre and N.Survol("poste" .. id) or 0
	local eteinte = p.etat == "complet" or p.etat == "bloque"
	local cx = x + CW / 2

	local respire = 0.93 + 0.07 * math.sin(maintenant * 1.3 + i * 1.7)
	N.Masque(x, y, CW, CH, 22)
	N.Lueur(cx, y + 58, 300, 230, th.lueur, (eteinte and 10 or (p.etat == "moi" and 46 or 26 + 20 * sv)) * respire)

	if s.choisi == id and s.tChoix then
		local t = (RealTime() - s.tChoix) / 0.6
		if t > 0 and t < 1 then
			N.Lueur(x - 60 + (CW + 120) * t, y + CH / 2, 150, CH * 1.2, th.accent, 40 * math.sin(t * math.pi))
		end
	end
	N.FinMasque()

	N.Img(PICTOS[id] or "spe_assaut", cx - 30, y + 30, 60, 60, eteinte and th.texte or th.accent, eteinte and 70 or 255)
	local nom = K.Dessin.Majuscules(nomBranche(id))
	local css = N.Ajuster(nom, "titre", 25, CW - 2 * PAD, 18)
	N.T(N.Tronquer(nom, "titre", css, CW - 2 * PAD), "titre", css, cx, y + 106, th.texte, 1, eteinte and T2 or 255, 30)
	local etat = texteEtat(p)
	local wp = p.places * 16 - 6
	local we = N.L(etat, "fort", 14)
	local x0 = cx - (wp + 9 + we) / 2
	local tenues = p.places - p.libres
	for j = 1, p.places do
		local px = x0 + (j - 1) * 16
		if j <= tenues then
			local mienne = p.moi and j == tenues
			N.Img("disque", px, y + 147, 10, 10, mienne and th.accent or th.texte, mienne and 255 or 80)
		else
			N.Img("anneau", px, y + 147, 10, 10, th.accent, 240)
		end
	end
	N.T(etat, "fort", 14, x0 + wp + 9, y + 142, p.etat == "libre" and th.accent or th.texte, 0,
		p.etat == "libre" and 255 or T2, 20)

	local lignes = N.Couper(PHRASES[id] or "", "moyen", 14.5, CW - 2 * PAD)
	for j = 1, math.min(2, #lignes) do
		N.T(lignes[j], "moyen", 14.5, cx, y + 177 + (j - 1) * 20, th.texte, 1, eteinte and T3 or T2, 20)
	end

	local fy = y + 238
	N.Rect(x + PAD, fy, CW - 2 * PAD, 1, th.filet, 16)
	local wc = N.Cap("Ton équipement", 11.5, x + PAD, fy + 17, th.accent, 0.10, 0, eteinte and T2 or 255)

	local g = nomGrade(grade)
	if wc + 12 + N.L(g, "fort", 12.5) > CW - 2 * PAD then
		local d = C().Grades and C().Grades[grade]
		g = d and d.court or g
	end
	N.T(g, "fort", 12.5, x + CW - PAD, fy + 15, th.texte, 2, T3, 16)
	local armes, grenades = equipement(id, grade)
	local kit = {}
	for _, a in ipairs(armes) do kit[#kit + 1] = { a.icone, a.nom } end
	if grenades then kit[#kit + 1] = { "c2_grenade", grenades } end


	local largeur = CW - 2 * PAD

	local q = qui(p)
	local lignesQui = q and N.Couper(q, "fort", 13, largeur) or {}
	local basQui = y + CH - PAD - 44 - 8
	local hautQui = basQui - math.min(2, #lignesQui) * 18
	for j = 1, math.min(2, #lignesQui) do
		N.T(lignesQui[j], "fort", 13, cx, hautQui + (j - 1) * 18, th.texte, 1, T3, 18)
	end

	local suiv, gSuiv = prochaine(id, grade)
	local verrou
	if suiv then
		local apres = "au " .. nomGrade(gSuiv)
		local w1 = N.L(suiv.nom, "gras", 13.5)
		verrou = { suiv.nom, apres, w1 = w1, deux = 40 + w1 + 5 + N.L(apres, "moyen", 13.5) > largeur }
	end
	local ly = fy + 42
	local hVerrou = verrou and (verrou.deux and 44 or 27) or 0
	local nMax = math.max(0, math.floor((hautQui - 6 - ly - hVerrou + 5) / 27))
	local n = math.min(nMax, #kit)
	for j = 1, n do ligneKit(s, x + PAD, ly + (j - 1) * 27, kit[j][1], kit[j][2], eteinte) end
	if verrou then
		local iy = ly + n * 27
		N.Icone("cadenas", x + PAD + 8, iy + 4, 14, th.texte, 100)
		N.T(verrou[1], "gras", 13.5, x + PAD + 40, iy, th.texte, 0, T3, 22)
		if verrou.deux then
			N.T(verrou[2], "moyen", 13.5, x + PAD + 40, iy + 19, th.texte, 0, T3, 22)
		else
			N.T(verrou[2], "moyen", 13.5, x + PAD + 40 + verrou.w1 + 5, iy, th.texte, 0, T3, 22)
		end
	end

	local bx, by, bw, bh = x + PAD, y + CH - PAD - 44, CW - 2 * PAD, 44
	if p.etat == "libre" then
		if s.choisi then
			N.Bouton("b" .. id, bx, by, bw, bh, "Prendre ce poste", "verre", false)
		else
			local f = D.Fondu
			if sv < 0.99 then
				D.Fondu = f * (1 - sv)
				N.Bouton("b" .. id, bx, by, bw, bh, "Prendre ce poste", "verre", true)
			end
			if sv > 0.01 then
				D.Fondu = f * sv
				N.Bouton("b" .. id, bx, by, bw, bh, "Prendre ce poste", "plein", true)
			end
			D.Fondu = f
			N.Zone("poste" .. id, x, y, CW, CH, function() choisir(s, id) end)
		end
	elseif p.etat == "moi" then
		N.Bouton("b" .. id, bx, by, bw, bh, nil, "verre", true)
		local t = "C'est ton poste"
		local wt = N.L(t, "titre", 15)
		local ix = bx + bw / 2 - (16 + 8 + wt) / 2
		N.Icone("coche", ix, by + 14, 16, th.accent)
		N.T(t, "titre", 15, ix + 24, by, th.accent, 0, 255, bh)
	elseif p.etat == "bloque" then
		N.Bouton("b" .. id, bx, by, bw, bh, nil, "verre", false)
		local t = "Indisponible ici"
		local wt = N.L(t, "titre", 15)
		local ix = bx + bw / 2 - (14 + 8 + wt) / 2
		N.Icone("cadenas", ix, by + 15, 14, th.texte, T3)
		N.T(t, "titre", 15, ix + 22, by, th.texte, 0, T3, bh)
	else
		N.T("Complet", "titre", 15, bx + bw / 2, by, th.texte, 1, T3, bh)
	end
	D.Fondu = fondu
end


local function pied(s)
	local N, th = P.N, s.th
	local morceaux
	local reste = resteLibre(s)
	if reste > 0 then
		morceaux = { { "Tu peux changer encore ", th.texte, T2 }, { delai(reste), th.accent, 255 },
			{ ". Ensuite, au commissariat ou à un véhicule du GIGN.", th.texte, T2 } }
	elseif auCommissariat(s) then
		morceaux = { { "Tu es au commissariat : tu peux changer de poste.", th.texte, T2 } }
	elseif auVehicule(s) then
		morceaux = { { "Tu es au véhicule du GIGN : tu peux changer de poste.", th.texte, T2 } }
	else
		morceaux = { { "Pour changer de poste, passe au commissariat ou à un véhicule du GIGN.", th.texte, T2 } }
	end
	local total = 0
	for _, m in ipairs(morceaux) do total = total + N.L(m[1], "fort", 14) end
	local x = LF / 2 - total / 2
	for _, m in ipairs(morceaux) do x = x + N.T(m[1], "fort", 14, x, CY0 + CH + 22, m[2], 0, m[3], 20) end
end

local function sousTitre(s)
	local libres, total = 0, 0
	for _, id in ipairs(ordreBranches()) do
		local p = poste(s, id)
		total = total + p.places
		libres = libres + p.libres
	end
	return "GIGN · " .. libres .. (libres > 1 and " places libres" or " place libre") .. " sur " .. total
end

local function gradeJoueur(s)
	local g = tonumber(s.donnees.grade) or (K.Moi and tonumber(K.Moi.grade))
	if not g and K.Hud and K.Hud.Grade then g = K.Hud.Grade() end
	return math.Clamp(math.floor(g or 4), 1, nombreGrades())
end

local function recompter(s)
	if s.placesDemo then s.places = s.placesDemo
	elseif istable(s.donnees.branches) then s.places = placesServeur(s.donnees)
	else s.places = placesEffectif() end

	s.bloque = (not s.choisi) and resteLibre(s) <= 0 and auCommissariat(s) == false and not auVehicule(s)
end

local DEF = {
	theme = "raid", LF = LF, HF = HF, titre = "Choisis ton poste",
	sousTitre = sousTitre,

	ouverte = function(s)
		s.libreJusqua = RealTime() + math.max(0, tonumber(s.donnees.libreJusqua) or 0)
		kits = {}
		recompter(s)
	end,

	maj = function(s, d)

		s.choisi, s.tChoix = nil, nil
		if istable(d) and tonumber(d.libreJusqua) then s.libreJusqua = RealTime() + math.max(0, tonumber(d.libreJusqua)) end
		recompter(s)
	end,

	fonds = function(s, maintenant, ouverture)
		for i, id in ipairs(ordreBranches()) do
			if i > 4 then break end
			carteFond(s, i, id, ouverture)
		end
	end,

	contenu = function(s, maintenant, ouverture)
		if (s.prochainCompte or 0) < maintenant then
			s.prochainCompte = maintenant + 0.5
			recompter(s)
		end
		local grade = gradeJoueur(s)
		for i, id in ipairs(ordreBranches()) do
			if i > 4 then break end
			carte(s, i, id, maintenant, ouverture, grade)
		end
		pied(s)
	end,

	surveiller = function(s)
		if s.demo then return nil end

		local m = K.Moi
		if m and m.service and m.service.metier ~= "gipn" and RealTime() - s.t0 > 2 then return "hors service" end
		if m and not m.service and RealTime() - s.t0 > 4 then return "hors service" end
		return nil
	end,
}
P.Defs.gipnNatif = DEF


function P.OuvrirGIPN(donnees, opts)
	return P.NatifOuvrir("gipn", DEF, donnees or {}, opts or {})
end


function P.OuvrirGIPNLocal(demo)





	local m = K.Moi and K.Moi.service
	if demo ~= true and istable(m) and m.metier == "gipn" and m.branche == "commandement" then
		return P.OuvrirGIPN({ horsPlaces = true, actuelle = isstring(m.kit) and m.kit or nil }, { prise = false })
	end
	return P.OuvrirGIPN({}, { prise = false, demo = demo == true })
end


hook.Add("KvnPolice_Effectif", "KvnPolice_RaidPostes", function()
	local s = P.NatifSession and P.NatifSession()
	if s and s.nom == "gipn" and not istable(s.donnees.branches) then recompter(s) end
end)

P.Installer = P.Installer or {}
P.Installer.gipn = function()
	P.Recepteur("GIPN_OUVRIR", function(t)
		P.OuvrirGIPN(t, { prise = t.prise ~= false })
	end)
end
if P.Recepteur then P.Installer.gipn() end


P.Demos.gipn = function(args)
	local mode = args[1] or "prise"
	P.OuvrirGIPN({ grade = tonumber(args[2]) or 6 }, {
		demo = true, prise = mode ~= "changer",
		actuelleDemo = (mode == "changer" or mode == "commissariat") and "tireur" or nil,
		resteDemo = (mode == "prise" or mode == "complet") and 252 or nil,
		commissariatDemo = mode == "changer" and true or (mode == "commissariat" and false or nil),
		placesDemo = {
			assaut = { autres = mode == "complet" and { "CMD Roux", "LTN Garnier" } or { "CMD Roux" } },
			tireur = { autres = {} },
			brecheur = { autres = { "MAJ Lefèvre" } },
			medecin = { autres = mode == "complet" and { "ASP Benali" } or {} },
		},
	})
end

