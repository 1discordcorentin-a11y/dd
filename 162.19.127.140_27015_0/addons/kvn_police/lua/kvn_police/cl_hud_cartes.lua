-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_hud_cartes.lua
















if SERVER then return end

local K = KvnPolice
local H = K.Hud
local C = H.C
local E = "\194\160"

local function cfg() return K.Config or {} end


local STYLE = { r = 16, contour = 3, ombre = 5, douceY = 12, douceFlou = 26, douceA = 0.35 }
local STYLE_MISSION = { r = 16, contour = 3, ombre = 5, douceY = 12, douceFlou = 26, douceA = 0.35, haut = H.Hex("1C4B5B"), bas = H.Hex("163E4B") }
local STYLE_ATTENTE = { r = 16, contour = 3, ombre = 5, douceY = 12, douceFlou = 26, douceA = 0.35, haut = H.Hex("173C48"), bas = H.Hex("12323D") }
local STYLE_PILULE = { r = 26, contour = 3, ombre = 5, douceY = 12, douceFlou = 26, douceA = 0.35 }
local MG = { 16, 4, 16, 30 }


local CRAIE = C.craie
local CRAIE88, CRAIE85, CRAIE72, CRAIE70, CRAIE65, CRAIE60, CRAIE55 =
	H.A(CRAIE, 224), H.A(CRAIE, 217), H.A(CRAIE, 184), H.A(CRAIE, 179), H.A(CRAIE, 166), H.A(CRAIE, 153), H.A(CRAIE, 140)
local SEPARATEUR = Color(127, 232, 220, 31)
local HALO_BLEU = Color(61, 139, 255, 64)

local LARGEUR = 404
local X0, Y0, YMAX, ECART = 40, 300, 800, 14


local function base(yHaut, lh, style, css) return yHaut + H.LigneDeBase(style, css, lh) end



local function ilYa(sec)
	sec = math.max(0, math.floor(sec))
	if sec < 10 then return "à l'instant" end
	if sec < 60 then return "il y a " .. sec .. " s" end
	return "il y a " .. H.Temps(sec)
end

local function minuteur(sec)
	sec = math.max(0, math.ceil(sec))
	return string.format("%02d:%02d", math.floor(sec / 60), sec % 60)
end



function H.PosDe(d)
	if not d then return nil end
	local src = d.suivre and d.suivre() or d.pos
	if src == nil then return nil end
	if isvector(src) then return src end
	if d._posSrc ~= src then d._posSrc, d._posV = src, H.Vecteur(src) end
	return d._posV
end

local function distanceA(pos)
	if not isvector(pos) then pos = H.Vecteur(pos) end
	local p = LocalPlayer()
	if not pos or not IsValid(p) then return nil end
	return p:GetPos():Distance(pos)
end







local function styleUnite(haut, bas)
	return { r = 16, contour = 3, ombre = 5, douceY = 12, douceFlou = 26, douceA = 0.35, haut = H.Hex(haut), bas = H.Hex(bas) }
end
local UNITES = {
	gendarmerie = { st = styleUnite("192D50", "12223D"), texte = H.Hex("A3C2F7"), b1 = H.Hex("EEF2F8"), b2 = H.Hex("86ABEE") },
	raid = { st = styleUnite("24221E", "171613"), texte = H.Hex("E4C47C"), b1 = H.Hex("F8E1A4"), b2 = H.Hex("CC9C40") },
	bac = { st = styleUnite("292D34", "1D2025"), texte = H.Hex("A4BEDA"), b1 = H.Hex("C2D4E8"), b2 = H.Hex("5E82AA") },
	commissaire = { st = styleUnite("192D50", "12223D"), texte = H.Hex("E8C980"), b1 = H.Hex("FFEBB8"), b2 = H.Hex("D6AF52") },

	psig = { st = styleUnite("1D2542", "131A31"), texte = H.Hex("EFA7AB"), b1 = H.Hex("F6D9DB"), b2 = H.Hex("C2404C") },
}
local NOMS_UNITES = { gipn = "GIGN", bac = "BAC", psig = "PSIG" }

local dS = { titre = "", sous = "", frac = 0, ep = 1, tailleTitre = 16, cle = "", unite = "gendarmerie", majuscules = true }


local function etatService()
	if H.Demo and H.Demo.etat then return H.Demo.etat end
	return K.Moi
end

local function majService()
	local m = etatService()
	if not m then return nil end
	local grades = cfg().Grades or {}
	local n = #grades > 0 and #grades or 10
	local g = math.Clamp(math.floor(tonumber(m.grade) or 1), 1, n)
	local metier = m.service and m.service.metier or "policier"
	local branche = m.service and m.service.branche
	local secondes = tonumber(m.secondes) or 0
	if m.service and m.recu then secondes = secondes + math.min(90, RealTime() - m.recu) end
	local prochain = tonumber(m.prochain)
	local compte = #(K.Effectif or {})
	local seau = math.floor(secondes / 20)

	local code = metier == "gipn" and isstring(m.nomCode) and m.nomCode ~= "" and m.nomCode or nil
	if dS.version and dS.g == g and dS.metier == metier and dS.branche == branche and dS.seau == seau
		and dS.compte == compte and dS.prochain == prochain and dS.m == m and dS.code == code then
		return dS
	end
	dS.g, dS.metier, dS.branche, dS.seau, dS.compte, dS.prochain, dS.m, dS.code = g, metier, branche, seau, compte, prochain, m, code
	dS.insigne = nil
	local def = grades[g] or H.DefGrade(g)
	local titre, sous, frac = def.nom, "", 0
	local psig = metier == "policier" and branche == "psig"
	dS.unite = (cfg().Themes or {})[psig and "psig" or metier] or "gendarmerie"
	if not UNITES[dS.unite] then dS.unite = "gendarmerie" end
	local colonel = metier == "gipn" and branche == "commandement"
	if colonel then

		titre, frac = (cfg().NomsMetiers or {}).colonel or "Commandant du GIGN", 1
		dS.insigne = (cfg().Colonel or {}).insigne or "grade_8"
		local n = 0
		for _, a in ipairs(K.Effectif or {}) do if istable(a) and a.metier == "gipn" then n = n + 1 end end
		local autres = math.max(0, n - 1)
		sous = autres == 0 and "Aucun GIGN en service" or (autres == 1 and "1 GIGN en service" or (autres .. " GIGN en service"))
		dS.plein = true
	elseif metier == "commissaire" then
		titre, frac = (cfg().NomsMetiers or {}).commissaire or "Commissaire", 1
		local autres = math.max(0, compte - 1)
		sous = autres == 0 and "Aucun agent en service" or (autres == 1 and "1 agent en service" or (autres .. " agents en service"))
		dS.plein = true
	elseif g < n and (grades[g + 1] or H.DefGrade(g + 1)).nomination and not prochain then

		local suivant = grades[g + 1] or H.DefGrade(g + 1)
		frac = 1
		sous = suivant.nom .. " : sur nomination"
		if H.Largeur(sous, "fort", 13.5) > 228 then sous = (suivant.court or suivant.nom) .. " : sur nomination" end
		dS.plein = true
	elseif g >= n or not prochain then
		frac = 1
		sous = "Au sommet de la gendarmerie"
		dS.plein = true
	else
		dS.plein = false
		local suivant = grades[g + 1] or H.DefGrade(g + 1)

		local depart = tonumber(m.depart) or tonumber(def.seuil) or 0
		local reste = math.max(0, prochain - secondes)
		frac = math.Clamp((secondes - depart) / math.max(1, prochain - depart), 0, 1)
		sous = suivant.nom .. " dans " .. H.Temps(reste)
		if H.Largeur(sous, "fort", 13.5) > 228 then sous = (suivant.court or suivant.nom) .. " dans " .. H.Temps(reste) end

		if suivant.ceremonie and reste <= 0 then
			sous = suivant.nom .. " : en cérémonie"
			if H.Largeur(sous, "fort", 13.5) > 228 then sous = (suivant.court or suivant.nom) .. " : en cérémonie" end
		end
	end

	if code then
		local grade = colonel and titre or def.nom
		local avec = sous ~= "" and (grade .. " · " .. sous) or grade
		if H.Largeur(avec, "fort", 13.5) > 228 then avec = sous ~= "" and ((colonel and grade or (def.court or grade)) .. " · " .. sous) or grade end
		if H.Largeur(avec, "fort", 13.5) > 228 then avec = grade end
		titre, sous = code, avec
	end

	if m.instructeur and metier ~= "bac" then
		local CI = cfg().Instructeur or {}
		local avec = (sous ~= "" and (sous .. " · ") or "") .. (CI.court or "Instructeur")
		if H.Largeur(avec, "fort", 13.5) <= 228 then sous = avec end
	end


	local T = H.Majuscules(titre)
	local unite = NOMS_UNITES[psig and "psig" or metier]
	if colonel and not code then unite = nil end
	local taille, maj = 16, true
	if unite and H.LargeurEspacee(T .. " · " .. unite, "titre", 16, 0.06) <= 228 then
		T = T .. " · " .. unite
	elseif unite and H.LargeurEspacee(T .. " · " .. unite, "titre", 14, 0.06) <= 228 then
		T, taille = T .. " · " .. unite, 14
	end
	while taille > 13 and H.LargeurEspacee(T, "titre", taille, 0.06) > 228 do taille = taille - 1 end
	if H.LargeurEspacee(T, "titre", taille, 0.06) > 228 then
		T, maj, taille = titre, false, 16
		while taille > 12 and H.Largeur(T, "titre", taille) > 228 do taille = taille - 1 end
		if H.Largeur(T, "titre", taille) > 228 then T, maj, taille = H.Majuscules(def.court or titre), true, 16 end
	end
	dS.titre, dS.sous, dS.frac, dS.ep, dS.tailleTitre, dS.majuscules = T, sous, frac, g, taille, maj
	dS.version = (dS.version or 0) + 1
	return dS
end

local function dessinerService(ox, oy, u, d)
	local un = UNITES[d.unite] or UNITES.gendarmerie
	H.FondCarte(ox, oy, 307 * u, 76 * u, u, un.st)
	local Dd = K.Dessin
	if Dd and Dd.Insigne then
		local f = Dd.Fondu
		Dd.Fondu = 1

		if Dd.Lueur then Dd.Lueur(ox + 32 * u, oy + 38 * u, 74 * u, 74 * u, un.texte, 46) end
		if d.unite == "commissaire" then
			Dd.Embleme("commissaire", ox + 8 * u, oy + 14 * u, 48 * u, 1)
		elseif d.insigne and Dd.Mat and Dd.Mat[d.insigne] then
			Dd.Image(d.insigne, ox + 16.5 * u, oy + 7 * u, 31 * u, 62 * u)
		else

			Dd.Insigne(d.ep, ox + 16.5 * u, oy + 7 * u, 62 * u, 1)
		end
		Dd.Fondu = f
	else
		H.Epaulette(math.min(d.ep, 8), ox + 17 * u, oy + 13 * u, 31 * u, 50 * u, 30)
	end
	local x = ox + 60 * u
	if d.majuscules then
		H.TexteEspace(d.titre, "titre", d.tailleTitre, x, oy + base(11.5, 18, "titre", d.tailleTitre) * u, CRAIE, 0.06, u)
	else
		H.Texte(d.titre, "titre", d.tailleTitre, x, oy + base(11.5, 18, "titre", d.tailleTitre) * u, CRAIE, 0, u)
	end
	H.Texte(d.sous, "fort", 13.5, x, oy + base(34.5, 15, "fort", 13.5) * u, un.texte, 0, u)
	H.Boite(x, oy + 51.5 * u, 228 * u, 8 * u, 4 * u, C.piste)
	if d.frac > 0 then
		local w = math.max(8, 228 * d.frac)
		H.BoiteDegrade(x, oy + 51.5 * u, w * u, 8 * u, 4 * u, un.b1, un.b2)
	end
end



local dA = { lignes = {}, h = 0, texte = nil, version = 0 }




local agendaBrut, agendaTexte = nil, ""
function H.TexteAgenda()
	local p = LocalPlayer()
	if not IsValid(p) or not p.getDarkRPVar then return "" end
	local t = p:getDarkRPVar("agenda") or ""
	if agendaBrut == nil or t ~= agendaBrut then
		agendaBrut = t
		t = string.gsub(string.gsub(t, "//", "\n"), "\\n", "\n")
		agendaTexte = string.Trim(t)
	end
	return agendaTexte
end

local function majAgenda(texte)
	if texte == dA.texte then return dA end
	dA.texte = texte
	local lignes = {}
	for morceau in string.gmatch(texte .. "\n", "(.-)\n") do
		morceau = string.Trim(morceau)
		if morceau ~= "" then
			for _, l in ipairs(H.Couper(morceau, "moyen", 14, 271)) do lignes[#lignes + 1] = l end
		end
	end
	dA.lignes = H.Limiter(lignes, 3, "moyen", 14, 271)
	dA.h = 3 + 12 + 16 + 6 + 19 * #dA.lignes + 13 + 3
	dA.version = dA.version + 1
	return dA
end

local function dessinerAgenda(ox, oy, u, d)
	H.FondCarte(ox, oy, 307 * u, d.h * u, u, STYLE)
	local x = ox + 17 * u
	H.Icone("note", x, oy + 15 * u, 16 * u, 16 * u, C.lagon)
	H.Icone("note_lignes", x, oy + 15 * u, 16 * u, 16 * u, C.fondHaut)
	H.TexteEspace("CONSIGNES DE LA MAIRIE", "titre", 13, x + 24 * u, oy + base(15, 16, "titre", 13) * u, C.lagon, 0.06, u)
	for i, l in ipairs(d.lignes) do
		H.Texte(l, "moyen", 14, x, oy + base(15 + 16 + 6 + (i - 1) * 19, 19, "moyen", 14) * u, CRAIE85, 0, u)
	end
end

local function estMaireOuGarde()
	local p = LocalPlayer()
	if not IsValid(p) then return false end
	local t = p:Team()
	return (TEAM_MAYOR ~= nil and t == TEAM_MAYOR) or (TEAM_GARDE ~= nil and t == TEAM_GARDE)
end





local hautVu, hautA = 128, 0
local function hautCarte()
	local t = RealTime()
	if t < hautA then return hautVu end
	hautA = t + 1
	local NV = KAVEN and KAVEN.Niveaux
	local ok, n = false, 0
	if NV and isfunction(NV.EnAttente) then ok, n = pcall(NV.EnAttente) end
	hautVu = (ok and tonumber(n) and tonumber(n) > 0) and 164 or 128
	return hautVu
end

H.Couche("service", 10, function(maintenant)
	if H.EnService() then
		local d = majService()
		if not d then return end
		local sp = H.Sprite("service", d.version, 0, 307, 76, MG, dessinerService, d)
		H.Poser(sp, X0 * H.k, hautCarte() * H.k, 1)
		return
	end
	if H.Demo and H.Demo.agenda then
		local d = majAgenda(H.Demo.agenda)
		local sp = H.Sprite("agenda", d.version, 0, 307, d.h, MG, dessinerAgenda, d)
		H.Poser(sp, X0 * H.k, 128 * H.k, 1)
		return
	end
	if estMaireOuGarde() then
		local texte = H.TexteAgenda()
		if texte == "" then return end
		local d = majAgenda(texte)
		local sp = H.Sprite("agenda", d.version, 0, 307, d.h, MG, dessinerAgenda, d)
		H.Poser(sp, X0 * H.k, hautCarte() * H.k, 1)
	end
end)






local cartes = {}
local parCle = {}
local uid = 0
H.Colonne = cartes

local function cfgAlertes() return cfg().Alertes or { visiblesMax = 3, dureeInfo = 5, dureePrioritaire = 20 } end

local function nouvelleCarte(cle, typ, niveau, d)
	local c = parCle[cle]
	if c and not c.sortie then
		c.d, c.niveau = d, niveau or c.niveau
		c.version = c.version + 1
		return c, false
	end
	if c then
		for i, x in ipairs(cartes) do if x == c then table.remove(cartes, i) break end end
	end
	uid = uid + 1
	c = { cle = cle, type = typ, niveau = niveau or 1, ne = RealTime(), d = d, version = 1, uid = uid, a = 0, x = -30 }
	cartes[#cartes + 1] = c
	parCle[cle] = c
	return c, true
end

local function retirer(cle)
	local c = parCle[cle]
	if c and not c.sortie then c.sortie = RealTime() end
end

function H.CarteFin(cle) retirer(cle) end

function H.ViderColonne()
	for _, c in ipairs(cartes) do if not c.sortie then c.sortie = RealTime() end end
end

local SONS = { appel = "appel", braquage = "braquage", convocation = "convocation", avertissement = "avertissement",
	ceremonie = "convocation" }
local function jouer(nom) if H.Son then H.Son(nom) end end





local masques = {}
H.BraquagesMasques = masques
local function masque(cle)
	local t = cle and masques[cle]
	if not t then return false end
	if t < RealTime() then masques[cle] = nil return false end
	return true
end


local function memeBraquage(d1, d2)
	if d1.cle and d2.cle then return d1.cle == d2.cle end
	return d1.lieu ~= nil and d2.lieu ~= nil and string.lower(d1.lieu) == string.lower(d2.lieu)
end


function H.CarteAlerte(a, nouveau)
	local genre = a.genre or "info"
	local typ = (genre == "braquage" or genre == "convocation") and genre or "info"
	local niveau = tonumber(a.niveau) or (typ == "info" and 1 or 3)
	if typ == "braquage" and (masque("a" .. tostring(a.id)) or (a.cle and masque("k:" .. a.cle))) then return end

	if typ == "braquage" then
		for _, c in ipairs(cartes) do
			if c.locale and not c.sortie and c.d and memeBraquage(a, c.d) then
				c.sortie = RealTime()
			end
		end
	end
	local c, cree = nouvelleCarte("a" .. tostring(a.id), typ, niveau, a)
	if typ == "convocation" and cree then c.debutServeur = tonumber(a.debut) or H.Horloge() end
	if cree then jouer(SONS[genre] or (niveau >= 3 and "braquage") or (niveau == 2 and "appel") or "info") end
end



function H.AlerteLocale(t)

	if t.genre == "braquage" then
		if masque("l:" .. tostring(t.cle or t.titre)) or (t.cle and masque("k:" .. t.cle)) then return nil end
		for _, c in ipairs(cartes) do
			if not c.locale and not c.sortie and c.type == "braquage" and c.d and memeBraquage(c.d, t) then
				return nil
			end
		end
	end
	local typ = (t.genre == "braquage" or t.genre == "convocation") and t.genre or "info"
	local c, cree = nouvelleCarte("l:" .. tostring(t.cle or t.titre), typ, t.niveau or (typ == "info" and 1 or 3), t)
	c.locale = true
	if cree then jouer(SONS[t.genre] or (c.niveau >= 3 and "braquage") or (c.niveau == 2 and "appel") or "info") end
	return c
end

function H.FinAlerteLocale(cle) retirer("l:" .. tostring(cle)) end


function H.CarteAppel(a, nouveau)
	local cle = "p" .. tostring(a.id)
	local statut = a.statut or "attente"
	if statut == "clos" or statut == "expire" or statut == "annule" then
		retirer(cle)
		if K.Mission == nil then retirer("m") end
		return
	end
	if statut == "pris" then
		local c = parCle[cle]
		if K.Mission == a.id then
			retirer(cle)
			H.CarteMission(a)
		elseif c and not c.sortie then
			c.prisPar = a.agent or "un collègue"
			c.version = c.version + 1
			c.finForcee = RealTime() + 3
		end
		return
	end
	local c, cree = nouvelleCarte(cle, "appel", 2, a)
	if cree then jouer("appel") end
end


function H.CarteMission(a, suivi)
	retirer("p" .. tostring(a.id))
	if a.statut == "clos" or (suivi and suivi.statut == "clos") then
		retirer("m")
		return
	end
	local c = nouvelleCarte("m", "mission", 4, a)
	if a.suivi == "arrive" and not c.arrive then
		c.arrive = RealTime()
		c.version = c.version + 1
		c.finForcee = RealTime() + ((cfg().Appel and cfg().Appel.dureeArrive) or 20)
	end
end


local nAvert = 0
function H.CarteAvertissement(t)
	nAvert = nAvert + 1
	local max = cfg().AvertissementsSuspension or 3
	local total = tonumber(t.total) or 1
	local meta
	if total >= max then
		meta = "Au " .. max .. "e, c'est " .. (cfg().SuspensionHeures or 24) .. " h de suspension."
	else
		meta = (total == 1 and "1er" or (total .. "e")) .. " sur " .. max .. ". Au " .. max .. "e, " .. (cfg().SuspensionHeures or 24) .. " h de suspension."
	end
	local c = nouvelleCarte("v" .. nAvert, "info", 2, { genre = "avertissement", titre = "Avertissement", texte = t.motif or "",
		auteur = t.auteur, meta = meta })
	jouer("avertissement")
	return c
end



function H.PrendreAppel()
	if not H.EnService() or K.Mission ~= nil then return false end
	for _, c in ipairs(cartes) do
		if c.visible and not c.sortie and c.type == "appel" and not c.prisPar and not c.demande then
			c.demande = RealTime()
			c.version = c.version + 1
			H.Envoyer("APPEL_PRENDRE", { id = c.d.id })
			if H.Son then H.Son("prise") end
			return true
		end
	end
	return false
end

H.PrendreAppelF3 = H.PrendreAppel




local cibles = {}
function H.Cibles()
	local n = 0
	for _, c in ipairs(cartes) do
		if not c.sortie and (c.type == "mission" or c.type == "convocation") then
			local pos = H.PosDe(c.d)
			if pos then
				n = n + 1
				local t = cibles[n]
				if not t then t = {} cibles[n] = t end
				t.carte, t.pos, t.type = c, pos, c.type
				t.nom = c.type == "mission" and (c.d.nom or "Appel 17") or (c.type == "convocation" and (c.d.lieu or "Convocation") or (c.d.lieu or "Braquage"))
			end
		end
	end

	local cer = K.Ceremonie
	if istable(cer) and isvector(cer.pos) and (not K.PhaseCeremonie or K.PhaseCeremonie(cer, H.Horloge()) ~= "finie") then
		n = n + 1
		local t = cibles[n]
		if not t then t = {} cibles[n] = t end
		t.carte, t.pos, t.type, t.nom = nil, cer.pos, "convocation", cer.nom or "Cérémonie"
	end
	for i = n + 1, #cibles do cibles[i] = nil end
	return cibles
end



local INT = LARGEUR - 6 - 32

local function mesurer(c)
	if c.mesure == c.version then return c.h end
	c.mesure = c.version
	local d = c.d or {}
	local t = c.type
	if t == "appel" then
		local compact = K.Mission ~= nil
		c.compact = compact
		if compact then
			c.h = 3 + 11 + 36.5 + 11 + 3
		else
			c.lignes = H.Limiter(H.Couper(H.Citation(d.texte or ""), "moyen", 15.5, INT), 3, "moyen", 15.5, INT)
			c.h = 3 + 14 + 36 + 9 + 22 + 9 + 21 * #c.lignes + 9 + 3 + 28 + 14 + 3
		end
	elseif t == "mission" then
		c.droiteW = math.max(H.Largeur("1,4 km", "titre", 30), H.Largeur("il sait que tu arrives", "fort", 12.5))
		local gauche = INT - 12 - c.droiteW
		c.lignes = H.Limiter(H.Couper(H.Citation(d.texte or ""), "moyen", 15, gauche), 2, "moyen", 15, gauche)
		local hg = 22 + 4 + 20 * #c.lignes
		local hd = 30 + 15.2
		c.hRang = math.max(hg, hd)
		c.h = 3 + 14 + 17.2 + 8 + c.hRang + 8 + 6 + 8 + 17 + 14 + 3
	elseif t == "braquage" then


		c.lieuTexte = H.Tronquer(d.lieu or "Braquage", "titre", 26, INT)
		c.sousTexte = (d.sous and d.sous ~= "") and H.Tronquer(d.sous, "fort", 14.5, INT) or nil
		local texte = d.texte or ""
		c.lignes = texte ~= "" and H.Limiter(H.Couper(texte, "moyen", 15, INT), 2, "moyen", 15, INT) or {}
		c.hLieu = 30 + (c.sousTexte and 17.5 or 0)
		c.h = 3 + 47 + 12 + c.hLieu + (#c.lignes > 0 and (8 + 20 * #c.lignes) or 0) + 14 + 3
	elseif t == "convocation" then
		c.lignes = H.Limiter(H.Couper(H.Citation(d.texte or ""), "fort", 17, INT), 3, "fort", 17, INT)
		c.h = 3 + 47 + 13 + 23 * #c.lignes + 11 + 45.2 + 11 + 6 + 15 + 3
	else
		c.lignes = H.Limiter(H.Couper(d.texte or "", "moyen", 15.5, INT), 5, "moyen", 15.5, INT)
		c.h = 3 + 14 + 36 + 9 + 21 * #c.lignes + (d.meta and (9 + 17) or 0) + 14 + 3
	end
	return c.h
end




local function pastille(x, y, u, fond, icone, couleurIcone, tailleIcone)
	H.Boite(x, y, 36 * u, 36 * u, 16 * u, C.contour)
	H.Boite(x + 2 * u, y + 2 * u, 32 * u, 32 * u, 14 * u, fond)
	local ti = tailleIcone or 18
	H.Icone(icone, x + (18 - ti / 2) * u, y + (18 - ti / 2) * u, ti * u, ti * u, couleurIcone)
end


local function piste(x, y, w, h, frac, couleur, u)
	H.Boite(x, y, w * u, h * u, math.min(4, h / 2) * u, C.piste)
	if frac > 0 then H.Boite(x, y, math.max(h, w * frac) * u, h * u, math.min(4, h / 2) * u, couleur) end
end

local function carteAppel(ox, oy, u, c)
	local d = c.d
	H.FondCarte(ox, oy, LARGEUR * u, c.h * u, u, STYLE)
	local x, y = ox + 19 * u, oy + 17 * u

	pastille(x, y, u, C.bleu, "telephone", CRAIE)
	local lx = x + 46 * u
	H.TexteEspace("APPEL 17", "titre", 15, lx, y + base(0, 36, "titre", 15) * u, CRAIE, 0.06, u)
	lx = lx + (H.LargeurEspacee("APPEL 17", "titre", 15, 0.06) + 10) * u
	local depuis = c.depuis or "à l'instant"
	H.Texte(depuis, "moyen", 13, lx, y + base(0, 36, "moyen", 13) * u, CRAIE55, 0, u)
	if c.dist then
		local wd = H.Largeur(c.dist, "gras", 14) + 20
		local px = ox + (LARGEUR - 19 - wd) * u
		local hp = 3 + 16.9 + 3
		H.Boite(px, y + (18 - hp / 2) * u, wd * u, hp * u, 10 * u, C.contour)
		H.Texte(c.dist, "gras", 14, px + 10 * u, y + (18 - hp / 2 + base(3, 16.9, "gras", 14)) * u, C.bleuClair, 0, u)
	end

	y = y + (36 + 9) * u
	H.Texte(d.nom or "Anonyme", "gras", 20, x, y + base(0, 22, "gras", 20) * u, CRAIE, 0, u)

	y = y + (22 + 9) * u
	for i, l in ipairs(c.lignes) do
		H.Texte(l, "moyen", 15.5, x, y + base((i - 1) * 21, 21, "moyen", 15.5) * u, CRAIE88, 0, u)
	end

	y = y + (21 * #c.lignes + 9 + 3) * u
	if c.prisPar then
		H.Texte("Pris par " .. c.prisPar, "fort", 15.5, x, y + base(0, 28, "fort", 15.5) * u, CRAIE55, 0, u)
	elseif c.demande then
		H.Texte("On te le passe…", "fort", 15.5, x, y + base(0, 28, "fort", 15.5) * u, C.bleuClair, 0, u)
	else
		local tf3 = K.ToucheMenuNom()
		local wt = H.DessinerTouche(tf3, x, y, u)
		H.Texte("Prendre l'appel", "fort", 15.5, x + (wt + 10) * u, y + base(0, 28, "fort", 15.5) * u, CRAIE, 0, u)
		piste(ox + (LARGEUR - 19 - 96) * u, y + 11 * u, 96, 6, c.reste or 1, C.bleuClair, u)
	end
end

local function carteAttente(ox, oy, u, c)
	local d = c.d
	H.FondCarte(ox, oy, LARGEUR * u, c.h * u, u, STYLE_ATTENTE)
	local x = ox + 19 * u
	local cy = oy + (3 + 11 + 36.5 / 2) * u
	H.Icone("telephone", x, cy - 11 * u, 22 * u, 22 * u, C.bleuClair)
	local droite1, droite2 = "en attente", K.ToucheMenuNom() .. " pour voir"
	local wd = math.max(H.Largeur(droite1, "fort", 12.5), H.Largeur(droite2, "fort", 12.5))
	local tx = x + 34 * u
	local largeurTexte = INT - 34 - 12 - wd
	local haut = oy + (3 + 11) * u
	local nom = d.nom or "Anonyme"
	H.Texte(nom, "gras", 15, tx, haut + base(0, nil, "gras", 15) * u, CRAIE, 0, u)
	if c.dist then
		H.Texte(" · " .. c.dist, "moyen", 15, tx + H.Largeur(nom, "gras", 15) * u, haut + base(0, nil, "gras", 15) * u, CRAIE55, 0, u)
	end
	local parole = H.Tronquer(H.Citation(d.texte or ""), "moyen", 13.5, largeurTexte)
	H.Texte(parole, "moyen", 13.5, tx, haut + base(18.2 + 2, nil, "moyen", 13.5) * u, CRAIE70, 0, u)
	local rx = ox + (LARGEUR - 19) * u
	H.Texte(droite1, "fort", 12.5, rx, cy + base(-15.1, nil, "fort", 12.5) * u, CRAIE55, 2, u)
	H.Texte(droite2, "fort", 12.5, rx, cy + base(0, nil, "fort", 12.5) * u, CRAIE55, 2, u)
end

local function carteMission(ox, oy, u, c)
	local d = c.d
	H.FondCarte(ox, oy, LARGEUR * u, c.h * u, u, STYLE_MISSION)
	local x, y = ox + 19 * u, oy + 17 * u
	local arrive = c.arrive ~= nil

	local cy = y + 8.6 * u
	local teinte = arrive and C.vert or C.bleu
	H.Cercle(x + 6 * u, cy, 11 * u, arrive and Color(155, 225, 93, 64) or HALO_BLEU)
	H.Cercle(x + 6 * u, cy, 6 * u, teinte)
	local titre = arrive and "SUR PLACE" or "EN ROUTE"
	H.TexteEspace(titre, "titre", 15, x + 22 * u, y + base(0, 17.2, "titre", 15) * u, CRAIE, 0.06, u)
	H.Texte(c.depuis or "appel 17 pris à l'instant", "moyen", 13, x + (22 + H.LargeurEspacee(titre, "titre", 15, 0.06) + 10) * u,
		y + base(0, 17.2, "moyen", 13) * u, CRAIE55, 0, u)

	y = y + (17.2 + 8) * u
	local bas = y + c.hRang * u
	local hg = 22 + 4 + 20 * #c.lignes
	local gy = bas - hg * u
	H.Texte(d.nom or "Anonyme", "gras", 20, x, gy + base(0, 22, "gras", 20) * u, CRAIE, 0, u)
	for i, l in ipairs(c.lignes) do
		H.Texte(l, "moyen", 15, x, gy + base(26 + (i - 1) * 20, 20, "moyen", 15) * u, CRAIE85, 0, u)
	end
	local rx = ox + (LARGEUR - 19) * u
	if arrive then
		H.Texte("Tu y es", "titre", 26, rx, bas - 15.2 * u - 30 * u + base(0, 30, "titre", 26) * u, C.vert, 2, u)
		H.Texte("il t'attend", "fort", 12.5, rx, bas - 15.2 * u + base(0, 15.2, "fort", 12.5) * u, CRAIE60, 2, u)
	else
		H.Texte(c.dist or "…", "titre", 30, rx, bas - 45.2 * u + base(0, 30, "titre", 30) * u, C.bleuClair, 2, u)
		H.Texte("il sait que tu arrives", "fort", 12.5, rx, bas - 15.2 * u + base(0, 15.2, "fort", 12.5) * u, CRAIE60, 2, u)
	end

	y = bas + (8 + 2) * u
	H.Boite(x, y, INT * u, 2 * u, 0, SEPARATEUR)

	y = y + (2 + 2 + 8) * u
	if arrive then
		H.Texte("Parle-lui : l'appel se clôt tout seul.", "moyen", 14, x, y + base(0, 17, "moyen", 14) * u, CRAIE70, 0, u)
	else
		local prime = H.Argent(cfg().PrimeAppel or 1000)
		local debut = "Arrivé près de lui, l'appel se clôt : "
		H.Texte(debut, "moyen", 14, x, y + base(0, 17, "moyen", 14) * u, CRAIE70, 0, u)
		H.Texte("+" .. prime, "gras", 14, x + H.Largeur(debut, "moyen", 14) * u, y + base(0, 17, "gras", 14) * u, C.jaune, 0, u)
	end
end

local function bandeau(ox, oy, u, couleur)
	H.BoiteHaut(ox + 3 * u, oy + 3 * u, (LARGEUR - 6) * u, 44 * u, 13 * u, couleur)
	H.Boite(ox + 3 * u, oy + 47 * u, (LARGEUR - 6) * u, 3 * u, 0, C.contour)
end

local LUMIERE_BLEUE, LUMIERE_PALE = C.bleu, C.corailPale
local LUMIERE_ETEINTE = H.Hex("B04A3E")



local CROIX_T = 26
local CROIX_X, CROIX_Y = LARGEUR - 15 - CROIX_T, 3 + (44 - CROIX_T) / 2
local function barre(ax, ay, bx2, by2, e, c)
	local dx, dy = bx2 - ax, by2 - ay
	local l = math.sqrt(dx * dx + dy * dy)
	local nx, ny = dy / l * e, -dx / l * e
	local p = H.TamponPlat(8)
	p[1], p[2], p[3], p[4] = ax + nx, ay + ny, bx2 + nx, by2 + ny
	p[5], p[6], p[7], p[8] = bx2 - nx, by2 - ny, ax - nx, ay - ny
	H.PolyPlat(p, 0, 0, 1, 1, c)
end
local function dessinerCroix(x, y, u, survol)
	H.Boite(x, y, CROIX_T * u, CROIX_T * u, 8 * u, survol and CRAIE or C.contour)
	local coul = survol and C.contour or CRAIE
	local cx, cy, r, e = x + CROIX_T / 2 * u, y + CROIX_T / 2 * u, 5 * u, 1.4 * u
	barre(cx - r, cy - r, cx + r, cy + r, e, coul)
	barre(cx + r, cy - r, cx - r, cy + r, e, coul)
end

local function carteBraquage(ox, oy, u, c)
	local d = c.d
	H.FondCarte(ox, oy, LARGEUR * u, c.h * u, u, STYLE)
	bandeau(ox, oy, u, C.corail)

	local x = ox + 17 * u
	local cy = oy + (3 + 22) * u
	local phase = c.phase or 0
	H.Boite(x, cy - 8 * u, 16 * u, 16 * u, 6 * u, C.contour)
	H.Boite(x + 2 * u, cy - 6 * u, 12 * u, 12 * u, 4 * u, phase == 0 and LUMIERE_BLEUE or H.Hex("24508F"))
	H.Boite(x + 21 * u, cy - 8 * u, 16 * u, 16 * u, 6 * u, C.contour)
	H.Boite(x + 23 * u, cy - 6 * u, 12 * u, 12 * u, 4 * u, phase == 1 and LUMIERE_PALE or LUMIERE_ETEINTE)

	H.TexteEspace("BRAQUAGE", "titre", 16, x + 47 * u, oy + base(3, 44, "titre", 16) * u, C.contour, 0.06, u)
	H.Texte(c.depuis or "à l'instant", "gras", 13, ox + (CROIX_X - 10) * u, oy + base(3, 44, "gras", 13) * u, C.contour, 2, u)
	dessinerCroix(ox + CROIX_X * u, oy + CROIX_Y * u, u, c.survol == true)

	local bx, y = ox + 19 * u, oy + (3 + 47 + 12) * u
	H.Texte(c.lieuTexte or d.lieu or "Braquage", "titre", 26, bx, y + base(0, 30, "titre", 26) * u, CRAIE, 0, u)
	if c.sousTexte then
		H.Texte(c.sousTexte, "fort", 14.5, bx, y + (30 + H.LigneDeBase("fort", 14.5)) * u, CRAIE70, 0, u)
	end
	y = y + (c.hLieu + 8) * u
	for i, l in ipairs(c.lignes) do
		H.Texte(l, "moyen", 15, bx, y + base((i - 1) * 20, 20, "moyen", 15) * u, CRAIE85, 0, u)
	end
end


local MARGE_CROIX = 6
function H.SurCroix(c, mx, my, px, py, k)
	local x1 = px + (CROIX_X - MARGE_CROIX) * k
	local y1 = py + (CROIX_Y - MARGE_CROIX) * k
	local t = (CROIX_T + 2 * MARGE_CROIX) * k
	return mx >= x1 and mx <= x1 + t and my >= y1 and my <= y1 + t
end


function H.FermerBraquage(c)
	if not c or c.sortie then return end
	local jusqua = RealTime() + 15 * 60
	masques[c.cle] = jusqua
	if c.d and c.d.cle then masques["k:" .. c.d.cle] = jusqua end
	c.sortie = RealTime()
	if H.Son then H.Son("info") end
end

local function carteConvocation(ox, oy, u, c)
	local d = c.d
	H.FondCarte(ox, oy, LARGEUR * u, c.h * u, u, STYLE)
	bandeau(ox, oy, u, C.jaune)
	local x = ox + 17 * u
	local cy = oy + (3 + 22) * u
	H.Icone("megaphone", x, cy - 10 * u, 20 * u, 20 * u, C.contour)
	H.TexteEspace("CONVOCATION", "titre", 16, x + 30 * u, oy + base(3, 44, "titre", 16) * u, C.contour, 0.06, u)
	if d.auteur then
		H.Texte(H.Tronquer(d.auteur, "gras", 13, 170), "gras", 13, ox + (LARGEUR - 17) * u, oy + base(3, 44, "gras", 13) * u, C.contour, 2, u)
	end
	local bx, y = ox + 19 * u, oy + (3 + 47 + 13) * u
	for i, l in ipairs(c.lignes) do
		H.Texte(l, "fort", 17, bx, y + base((i - 1) * 23, 23, "fort", 17) * u, CRAIE, 0, u)
	end
	y = y + (23 * #c.lignes + 11) * u

	local rx = ox + (LARGEUR - 19) * u
	H.Texte(d.lieu or "Commissariat", "gras", 15, bx, y + base(5.5, nil, "gras", 15) * u, CRAIE, 0, u)
	local sous = d.sous or ""
	if c.dist then sous = (sous ~= "" and (sous .. " · ") or "") .. c.dist end
	H.Texte(H.Tronquer(sous, "moyen", 13.5, 250), "moyen", 13.5, bx, y + base(5.5 + 18.2, nil, "moyen", 13.5) * u, CRAIE65, 0, u)
	if c.present then
		H.Texte("Tu y es", "titre", 26, rx, y + base(0, 30, "titre", 26) * u, C.vert, 2, u)
		H.Texte("reste sur place", "fort", 12.5, rx, y + base(30, nil, "fort", 12.5) * u, CRAIE60, 2, u)
	else
		H.Texte(c.minuteur or "00:00", "titre", 30, rx, y + base(0, 30, "titre", 30) * u, C.jaune, 2, u)
		H.Texte("pour y être", "fort", 12.5, rx, y + base(30, nil, "fort", 12.5) * u, CRAIE60, 2, u)
	end
	y = y + (45.2 + 11) * u
	piste(bx, y, INT, 6, c.present and 1 or (c.frac or 0), c.present and C.vert or C.jaune, u)
end

local INFO = {
	note = { fond = C.lagon, icone = "note", titre = "NOTE DE SERVICE", fixe = true },
	agenda = { fond = C.lagon, icone = "note", titre = "CONSIGNES DE LA MAIRIE", fixe = true },
	avertissement = { fond = C.orange, icone = "attention", titre = "AVERTISSEMENT", fixe = true },
	promotion = { fond = C.jaune, icone = "etoile", titre = "PROMOTION" },
	appel = { fond = C.bleu, icone = "telephone", titre = "APPEL 17", clair = true },
	info = { fond = C.bleuClair, icone = "info", titre = "INFO" },

	piratage = { fond = C.corail, icone = "telephone", titre = "PIRATAGE", fixe = true },


	ceremonie = { fond = C.jaune, icone = "etoile", titre = "CÉRÉMONIE", fixe = true },
}

local function carteInfo(ox, oy, u, c)
	local d = c.d
	local st = INFO[d.genre] or INFO.info
	H.FondCarte(ox, oy, LARGEUR * u, c.h * u, u, STYLE)
	local x, y = ox + 19 * u, oy + 17 * u
	pastille(x, y, u, st.fond, st.icone, st.clair and CRAIE or C.contour)
	if st.icone == "note" then H.Icone("note_lignes", x + 9 * u, y + 9 * u, 18 * u, 18 * u, st.fond) end
	local titre = (not st.fixe and d.titre) and H.Majuscules(d.titre) or st.titre
	local lx = x + 46 * u
	local wTitre = H.LargeurEspacee(titre, "titre", 15, 0.06)
	H.TexteEspace(titre, "titre", 15, lx, y + base(0, 36, "titre", 15) * u, CRAIE, 0.06, u)
	H.Texte(c.depuis or "à l'instant", "moyen", 13, lx + (wTitre + 10) * u, y + base(0, 36, "moyen", 13) * u, CRAIE55, 0, u)
	if d.auteur and d.auteur ~= "" then
		local reste = INT - 46 - wTitre - 10 - H.Largeur(c.depuis or "à l'instant", "moyen", 13) - 12
		if reste > 60 then
			H.Texte(H.Tronquer(d.auteur, "gras", 13, reste), "gras", 13, ox + (LARGEUR - 19) * u, y + base(0, 36, "gras", 13) * u, CRAIE70, 2, u)
		end
	end
	y = y + (36 + 9) * u
	for i, l in ipairs(c.lignes) do
		H.Texte(l, "moyen", 15.5, x, y + base((i - 1) * 21, 21, "moyen", 15.5) * u, CRAIE88, 0, u)
	end
	if d.meta then
		y = y + (21 * #c.lignes + 9) * u
		H.Texte(d.meta, "fort", 13.5, x, y + base(0, 17, "fort", 13.5) * u, st.fond == C.orange and C.orange or CRAIE60, 0, u)
	end
end

local DESSINS = { appel = carteAppel, mission = carteMission, braquage = carteBraquage, convocation = carteConvocation, info = carteInfo }

local function dessinerCarte(ox, oy, u, c)
	if c.type == "appel" and c.compact then return carteAttente(ox, oy, u, c) end
	return (DESSINS[c.type] or carteInfo)(ox, oy, u, c)
end





local function rafraichir(c, maintenant)
	local d = c.d or {}
	local avant = c.etiquette
	local t = c.type
	local nouvelle
	if t == "appel" then
		local age = maintenant - c.ne
		if isnumber(d.t) then age = math.max(age, H.Horloge() - d.t) end
		c.depuis = ilYa(age)
		local u = distanceA(H.PosDe(d))
		c.dist = u and H.Distance(u) or nil
		local duree = cfgAlertes().dureePrioritaire or 20
		c.reste = c.vu and math.Clamp(1 - (maintenant - c.vu) / duree, 0, 1) or 1
		if H.Demo and H.Demo.fige then c.reste = 0.7 end
		nouvelle = c.depuis .. "|" .. tostring(c.dist) .. "|" .. math.floor(c.reste * 48) .. "|" .. tostring(K.Mission ~= nil)
		if (K.Mission ~= nil) ~= (c.compact == true) then c.version = c.version + 1 end
	elseif t == "mission" then
		local depuisPris = maintenant - (d.prisLocal or c.ne)
		c.depuis = "appel 17 pris " .. (depuisPris < 10 and "à l'instant" or ("il y a " .. H.Temps(depuisPris)))
		local u = distanceA(H.PosDe(d))
		c.dist = u and H.Distance(u) or nil
		nouvelle = c.depuis .. "|" .. tostring(c.dist)
	elseif t == "braquage" then

		c.depuis = ilYa(maintenant - c.ne)
		c.phase = math.floor(maintenant * 2.5) % 2
		nouvelle = c.depuis .. "|" .. c.phase
	elseif t == "convocation" then
		local fin = tonumber(d.fin)
		local reste = fin and (fin - H.Horloge()) or 0
		c.minuteur = minuteur(reste)
		local debut = c.debutServeur or (fin and fin - 120) or 0
		c.frac = fin and math.Clamp(reste / math.max(1, fin - debut), 0, 1) or 0
		local u = distanceA(H.PosDe(d))
		c.dist = u and H.Distance(u) or nil
		local rayon = (cfg().Convocation and cfg().Convocation.rayonPresence) or 600
		c.present = u ~= nil and u <= rayon
		nouvelle = c.minuteur .. "|" .. tostring(c.dist) .. "|" .. math.floor(c.frac * 64) .. "|" .. tostring(c.present)
	else
		c.depuis = ilYa(maintenant - c.ne)
		nouvelle = c.depuis
	end
	if nouvelle ~= avant then
		c.etiquette = nouvelle
		c.tic = (c.tic or 0) + 1
	end
end

local function priorite(a, b)
	local pa = a.type == "mission" and 9 or a.niveau
	local pb = b.type == "mission" and 9 or b.niveau
	if pa ~= pb then return pa > pb end
	return a.ne > b.ne
end

local ordre = {}
local prochainRafraichi = 0
local NOMS_CRENEAUX = {}
for i = 1, 8 do NOMS_CRENEAUX[i] = "colonne_" .. i end

local function expirer(c, maintenant)
	if c.sortie then return end
	if H.Demo and H.Demo.fige then return end
	local al = cfgAlertes()
	if c.finForcee and maintenant >= c.finForcee then c.sortie = maintenant return end
	if c.type == "mission" then
		if K.Mission == nil and not H.Demo then c.sortie = maintenant end
		return
	end
	local d = c.d or {}
	if c.type == "braquage" or c.type == "convocation" then
		local fin = tonumber(d.fin)
		if c.locale then
			if d.finLocale and maintenant >= d.finLocale then c.sortie = maintenant end
		elseif fin and H.Horloge() > fin + (c.type == "convocation" and 5 or 0) then
			c.sortie = maintenant
		end
		if not fin and not c.locale and maintenant - c.ne > 15 * 60 then c.sortie = maintenant end
		return
	end

	local duree = c.niveau >= 2 and (al.dureePrioritaire or 20) or (al.dureeInfo or 5)
	if c.dureeVisible then duree = c.dureeVisible end
	if c.vu and maintenant - c.vu > duree then c.sortie = maintenant return end
	if not c.vu and maintenant - c.ne > 90 then c.sortie = maintenant end
end

H.Couche("colonne", 20, function(maintenant, dt)
	if not H.EnService() then return end
	local k = H.k

	for i = #cartes, 1, -1 do
		local c = cartes[i]
		expirer(c, maintenant)
		if c.sortie and maintenant - c.sortie > 0.35 then
			table.remove(cartes, i)
			if parCle[c.cle] == c then parCle[c.cle] = nil end
		end
	end
	for i = #ordre, 1, -1 do ordre[i] = nil end
	for _, c in ipairs(cartes) do if not c.sortie then ordre[#ordre + 1] = c end end
	table.sort(ordre, priorite)
	if maintenant >= prochainRafraichi then
		prochainRafraichi = maintenant + 0.25
		for _, c in ipairs(cartes) do if not c.sortie then rafraichir(c, maintenant) end end
	end

	local maxi = cfgAlertes().visiblesMax or 3

	local ymax = YMAX
	local k = (H.k and H.k > 0) and H.k or 1
	local cx, cy = chat.GetChatBoxPos()
	local cw = select(1, chat.GetChatBoxSize())
	if cx and cy and cw and cx / k < X0 + LARGEUR and (cx + cw) / k > X0 and cy / k > Y0 then ymax = math.min(YMAX, cy / k - ECART) end
	local y = Y0
	local n = 0
	for _, c in ipairs(cartes) do c.cible = nil end
	for _, c in ipairs(ordre) do
		local h = mesurer(c)
		if n < maxi and (n == 0 or y + h <= ymax) then
			n = n + 1
			c.cible = y
			y = y + h + ECART
		end
	end
	H.BasColonne = n > 0 and (y - ECART) or Y0

	local slot = 0
	local NOMS = NOMS_CRENEAUX
	for _, c in ipairs(cartes) do
		local montre = c.cible ~= nil and not c.sortie
		if montre and not c.vu then c.vu = maintenant end
		c.visible = montre
		if montre then
			if not c.y then c.y = c.cible end
			c.y = H.Vers(c.y, c.cible, 14, dt)
			c.a = H.Vers(c.a, 1, 12, dt)
			c.x = H.Vers(c.x, 0, 12, dt)
		elseif c.sortie then
			local p = math.Clamp((maintenant - c.sortie) / 0.3, 0, 1)
			c.a = math.min(c.a, 1 - p)
			c.x = -24 * H.Sortie(p)
		else
			c.a = 0
		end
		if c.a > 0.01 and c.y and slot < #NOMS then
			slot = slot + 1
			local sp = H.Sprite(NOMS[slot], c, c.version * 100000 + (c.tic or 0) % 100000, LARGEUR, c.h, MG, dessinerCarte, c)
			H.Poser(sp, (X0 + c.x) * k, c.y * k, c.a)
		end
	end


	local curseur = vgui.CursorVisible()
	local mx, my = 0, 0
	if curseur then mx, my = gui.MousePos() end
	local bas = curseur and input.IsMouseDown(MOUSE_LEFT) or false
	local clic = bas and not H.ClicPrecedent
	H.ClicPrecedent = bas
	for _, c in ipairs(cartes) do
		if c.type == "braquage" then
			local survol = curseur and c.visible == true and not c.sortie and c.a > 0.5 and c.y ~= nil
				and H.SurCroix(c, mx, my, (X0 + c.x) * k, c.y * k, k) or false
			if survol ~= (c.survol == true) then
				c.survol = survol
				c.tic = (c.tic or 0) + 1
			end
			if survol and clic then
				H.FermerBraquage(c)
				clic = false
			end
		end
	end
end, { sousMenuC = true })



hook.Add("KvnPolice_Effectif", "KvnPolice_Cartes", function()
	for _, c in ipairs(cartes) do
		if c.type == "braquage" then c.version = c.version + 1 end
	end
end)



local dR = { nom = "", version = 0, barres = { 9, 18, 13, 6 }, w = 300 }

local function dessinerRadio(ox, oy, u, d)
	H.FondCarte(ox, oy, d.w * u, 52 * u, u, STYLE_PILULE)
	local x = ox + (3 + 12) * u
	local bas = oy + (26 + 10) * u
	for i = 1, 4 do
		local h = d.barres[i]
		H.Boite(x + (i - 1) * 7 * u, bas - h * u, 4 * u, h * u, 2 * u, C.bleu)
	end
	local lx = x + (25 + 12) * u
	H.TexteEspace("RADIO", "titre", 12, lx, oy + base(0, 52, "titre", 12) * u, C.bleuClair, 0.06, u)
	lx = lx + (H.LargeurEspacee("RADIO", "titre", 12, 0.06) + 12) * u
	H.Texte(d.nom, "gras", 16, lx, oy + base(0, 52, "gras", 16) * u, CRAIE, 0, u)
end

H.Couche("radio", 30, function(maintenant)
	if not H.EnService() then return end
	local parleurs = (H.Demo and H.Demo.radio) or K.Radio.parleurs
	local nom, n, moi, recent = nil, 0, false, -1
	for e, p in pairs(parleurs) do
		if p.moi then
			moi = true
		else
			n = n + 1
			if p.depuis > recent then recent, nom = p.depuis, p.nom end
		end
	end
	if H.RadioOuverte and H.RadioOuverte() then moi = true end
	if n == 0 and not moi then return end
	if nom ~= dR.srcNom or n ~= dR.srcN then
		dR.srcNom, dR.srcN = nom, n
		local texte = nom or "Tu parles"
		if n > 1 then texte = texte .. " +" .. (n - 1) end
		dR.nom = texte
		dR.version = dR.version + 1
		local w = 3 + 12 + 25 + 12 + H.LargeurEspacee("RADIO", "titre", 12, 0.06) + 12 + H.Largeur(texte, "gras", 16) + 16 + 3
		dR.w = math.Clamp(math.ceil(w), 300, LARGEUR)
		if w > LARGEUR then dR.nom = H.Tronquer(texte, "gras", 16, LARGEUR - (w - H.Largeur(texte, "gras", 16))) end
	end

	local tic = math.floor(maintenant * 10)
	local b = dR.barres
	b[1] = 6 + math.abs(math.sin(tic * 1.7)) * 6
	b[2] = 10 + math.abs(math.sin(tic * 2.3 + 1)) * 9
	b[3] = 8 + math.abs(math.sin(tic * 1.3 + 2)) * 8
	b[4] = 5 + math.abs(math.sin(tic * 2.9 + 3)) * 5
	local y = math.max(548, (H.BasColonne or Y0) + ECART)
	local sp = H.Sprite("radio", dR.version, tic % 100000, dR.w, 52, MG, dessinerRadio, dR)
	H.Poser(sp, X0 * H.k, y * H.k, 1)
end)

