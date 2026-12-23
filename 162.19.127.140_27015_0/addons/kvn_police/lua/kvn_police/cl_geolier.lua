-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_geolier.lua


















if SERVER then return end

KvnPolice = KvnPolice or {}
local K = KvnPolice
local P = K.Pages or {}
K.Pages = P
P.Defs = P.Defs or {}
P.Demos = P.Demos or {}

local function C() return K.Config or {} end
local function DD() return K.Dessin end

local APERCU = KVN_POLICE_APERCU == true
local E = "\194\160"
local T2, T3 = 168, 117







local LF, HF = 1680, 830
local G = { x = 28, y = 106, w = 340, h = HF - 106 - 26 }
local X0, X1 = 392, LF - 28
local ECART_COL = 24
local COL_W = (X1 - X0 - 2 * ECART_COL) / 3
local RANG, PAS, ENTETE, ECART_CAT = 30, 33, 26, 8


local COLONNES = { { "ordre", "autorite" }, { "vols" }, { "armes", "grand" } }



local function geolierProche()
	local p = LocalPlayer()
	local meilleur, dm
	for _, e in ipairs(ents.FindByClass("kvn_police_geolier")) do
		local d = e:GetPos():DistToSqr(p:GetPos())
		if not dm or d < dm then meilleur, dm = e, d end
	end
	return meilleur
end

local function suspect(s)
	return istable(s.donnees.suspect) and s.donnees.suspect or {}
end


local function etatSuspect(s)
	if s.etatDemo then return s.etatDemo end
	local sus = suspect(s)
	local e = tonumber(sus.e) and Entity(tonumber(sus.e))
	if IsValid(e) and e.GetNW2Entity and e:GetNW2Entity("kvn_escorte_par") == LocalPlayer() then return "Menotté, tu l'escortes." end
	local par = isstring(sus.menottePar) and sus.menottePar or nil
	local depuis = tonumber(sus.depuis)
	if par and depuis then
		local ecart = math.max(0, P.Maintenant() - depuis)
		local quand = ecart < 60 and "à l'instant" or ("il y a " .. math.floor(ecart / 60) .. E .. "min")
		return "Menotté par " .. (IsValid(LocalPlayer()) and par == LocalPlayer():Nick() and "toi" or par) .. ", " .. quand .. "."
	end
	return "Menotté."
end


local function ilYa(t)
	local ecart = math.max(0, P.Maintenant() - (tonumber(t) or 0))
	if ecart < 3600 then return "il y a " .. math.max(1, math.floor(ecart / 60)) .. E .. "min" end
	if ecart < 2 * 86400 then return "il y a " .. math.floor(ecart / 3600) .. E .. "h" end
	return "il y a " .. math.floor(ecart / 86400) .. E .. "j"
end

local function minutesTexte(m) return m .. E .. "min" end

local function dureeTexte(s)
	if KvnPolice and KvnPolice.TempsPeine then return KvnPolice.TempsPeine(s) end
	return math.floor((tonumber(s) or 0) / 60) .. E .. "min"
end

local function pourcent(v) return math.floor((tonumber(v) or 0) * 100 + 0.5) .. E .. "%" end



local function lignesCasier(N, ids, largeur)
	local par = C().InfractionParId or {}
	local noms = {}
	for _, id in ipairs(istable(ids) and ids or {}) do
		local inf = par[id]
		noms[#noms + 1] = inf and inf.nom or tostring(id)
	end
	if #noms == 0 then return { "Infraction inconnue" } end
	for n = #noms, 1, -1 do
		local reste = #noms - n
		local t = table.concat(noms, ", ", 1, n)
		if reste > 0 then t = t .. " et " .. reste .. (reste > 1 and " autres" or " autre") end
		local l = N.Couper(t, "fort", 14, largeur)
		if #l <= 2 or n == 1 then
			if #l > 2 then l = { l[1], l[2] } end
			return l
		end
	end
	return { noms[1] }
end




local function peine(s)
	local total, ids = 0, {}
	for _, inf in ipairs(C().Infractions or {}) do
		local id = inf[1]
		if s.coches[id] then
			total = total + (tonumber(inf[4]) or 0)
			ids[#ids + 1] = id
		end
	end
	local max = tonumber(s.donnees.maxSecondes) or C().PeineMax or 300
	if K.CalculPeine then
		local secondes, d = K.CalculPeine(total, s.donnees.recidive == true, s.cooperation == true)
		return secondes, total, ids, max, d
	end
	return math.min(total, max), total, ids, max, { base = total, plafonne = total > max }
end

local function argent(n)
	if K.Argent then
		local ok, r = pcall(K.Argent, n)
		if ok and isstring(r) then return r end
	end
	local s = tostring(math.floor(n))
	local k
	repeat s, k = string.gsub(s, "^(%d+)(%d%d%d)", "%1" .. E .. "%2") until k == 0
	return s .. E .. "$"
end



local function dossier(s, maintenant)
	local N, D, th = P.N, DD(), s.th
	local sus = suspect(s)
	N.Verre(G.x, G.y, G.w, G.h, 20, 10, 30)

	local pw, ph = 150, 180
	local px, py = G.x + (G.w - pw) / 2, G.y + 22
	N.Boite(px, py, pw, ph, 14, Color(8, 13, 22), 255)
	local mat = (not APERCU) and P.PortraitCarte and P.PortraitCarte(s.modele, s.skin) or nil
	if mat then
		surface.SetMaterial(mat)
		surface.SetDrawColor(255, 255, 255, 255 * D.Fondu)
		surface.DrawTexturedRect(N.X(px + 2), N.Y(py + 2), N.P(pw - 4), N.P(ph - 4))
	else
		N.Icone("personne", px + 25, py + 40, 100, th.texte, 0.14)
	end
	N.Filet(px, py, pw, ph, 14, th.filet, 40)
	local cx = G.x + G.w / 2
	local nom = isstring(sus.nom) and sus.nom ~= "" and sus.nom or "Suspect"
	local css = N.Ajuster(nom, "titre", 24, G.w - 40, 19)
	N.T(N.Tronquer(nom, "titre", css, G.w - 40), "titre", css, cx, py + ph + 14, th.texte, 1, 255, 30)

	local etat = N.Couper(etatSuspect(s), "fort", 14, G.w - 40)
	for i = 1, math.min(2, #etat) do
		N.T(etat[i], "fort", 14, cx, py + ph + 46 + (i - 1) * 19, th.texte, 1, T2, 20)
	end

	local y = py + ph + 84 + (#etat > 1 and 19 or 0)
	local recherche = sus.recherche
	if isstring(recherche) and recherche ~= "" then
		local wc = N.LCap("Avis de recherche", 11, 0.14)
		N.Icone("alerte", cx - (wc + 20) / 2, y - 1, 14, D.ROUGE, 230)
		N.Cap("Avis de recherche", 11, cx - (wc + 20) / 2 + 20, y, D.ROUGE, 0.14)
		local lignes = N.Couper(recherche, "fort", 14.5, G.w - 48)
		for i = 1, math.min(2, #lignes) do
			N.T(lignes[i], "fort", 14.5, cx, y + 20 + (i - 1) * 20, th.texte, 1, 240, 20)
		end
		y = y + 20 + math.min(2, #lignes) * 20
	else
		N.T("Pas d'avis de recherche.", "fort", 14, cx, y - 3, th.texte, 1, T3, 20)
		y = y + 20
	end

	y = y + 22
	N.Rect(G.x + 24, y, G.w - 48, 1, th.filet, 16)
	N.Cap("Casier", 11.5, G.x + 24, y + 16, th.accent, 0.14)

	if s.passagesTexte then
		N.T(s.passagesTexte, "fort", 12.5, G.x + G.w - 24, y + 14, s.donnees.recidive == true and th.accent or th.texte, 2,
			s.donnees.recidive == true and 255 or T3, 17)
	end
	local casier = istable(sus.casier) and sus.casier or {}
	local ly = y + 42
	local largeur = G.w - 48
	if #casier == 0 then
		N.T("Rien. C'est sa première fois.", "fort", 14, G.x + 24, ly, th.texte, 0, T3, 20)
		return
	end
	local fin = G.y + G.h - 16
	for _, c in ipairs(casier) do
		local lignes = s.lignesCasier[c]
		if not lignes then
			lignes = lignesCasier(N, c.ids, largeur)
			s.lignesCasier[c] = lignes
		end
		if ly + 17 + #lignes * 20 > fin then break end
		N.T(ilYa(c.date or c.t), "fort", 12.5, G.x + 24, ly, th.texte, 0, T3, 17)
		for i, l in ipairs(lignes) do
			N.T(l, "fort", 14, G.x + 24, ly + 17 + (i - 1) * 20, th.texte, 0, T2 + 20, 20)
		end
		ly = ly + 17 + #lignes * 20 + 10
	end
end



local function basculer(s, id)
	if s.ecroue then return end
	s.coches[id] = not s.coches[id] or nil
	local D = DD()
	if D and D.Son then D.Son("clic") end
end

local function ligne(s, inf, x, y)
	local N, D, th = P.N, DD(), s.th
	local id = inf.id
	local coche = s.coches[id] == true
	local sv = N.Survol("inf_" .. id)
	if coche then
		N.Boite(x, y, COL_W, RANG, 10, th.accent2, 52)
		N.Filet(x, y, COL_W, RANG, 10, th.accent2, 110)
	elseif sv > 0.01 then
		N.Boite(x, y, COL_W, RANG, 10, th.verre, 12 * sv)
	end

	if coche then
		N.Boite(x + 10, y + 6, 18, 18, 6, th.accent2, 255)
		N.Icone("coche", x + 12, y + 8, 14, D.BLANC, 1)
	else
		N.Boite(x + 10, y + 6, 18, 18, 6, th.verre, 10 + 8 * sv)
		N.Filet(x + 10, y + 6, 18, 18, 6, th.texte, 70 + 50 * sv)
	end
	local m = dureeTexte(inf.secondes)
	local wm = N.L(m, "fort", 13)
	N.T(N.Tronquer(inf.nom, "fort", 14, COL_W - 38 - wm - 24), "fort", 14, x + 38, y, th.texte, 0, coche and 255 or (T2 + 40), RANG)
	N.T(m, "fort", 13, x + COL_W - 12, y, coche and th.accent or th.texte, 2, coche and 255 or T3, RANG)
	N.Zone("inf_" .. id, x, y, COL_W, RANG, function() basculer(s, id) end)
end

local function infractions(s)
	local N, th = P.N, s.th
	N.Cap("Infractions", 12, X0, 108, th.accent, 0.14)
	if s.suggerees > 0 then
		N.T("Cochées d'avance : ce qu'on sait déjà de lui.", "fort", 13, X1, 104, th.texte, 2, T3, 18)
	end

	local parCat = s.parCategorie
	local nomsCat = s.nomsCat
	if not nomsCat then
		nomsCat = {}
		for _, c in ipairs(C().Categories or {}) do nomsCat[c.id] = c.nom end
		s.nomsCat = nomsCat
	end
	for ci, liste in ipairs(s.colonnes) do
		local x = X0 + (ci - 1) * (COL_W + ECART_COL)
		local y = 136
		for _, cat in ipairs(liste) do
			local l = parCat[cat]
			if l and #l > 0 then
				N.Cap(nomsCat[cat] or cat, 10.5, x + 2, y + 4, th.texte, 0.12, 0, T3 + 10)
				y = y + ENTETE
				for _, inf in ipairs(l) do
					ligne(s, inf, x, y)
					y = y + PAS
				end
				y = y + ECART_CAT
			end
		end
	end
end



local function ecrouer(s)
	if s.ecroue then return end
	local _, _, ids = peine(s)
	if #ids == 0 then return end
	local sus = suspect(s)
	P.Envoyer("GEOLIER_ECROUER", { suspect = tonumber(sus.e) or sus.e, infractions = ids, cooperation = s.cooperation == true },
		s.demo)
	s.ecroue = RealTime()
	local D = DD()
	if D and D.Son then D.Son("ok") end
end


local function basculerCooperation(s)
	if s.ecroue then return end
	s.cooperation = not s.cooperation
	local D = DD()
	if D and D.Son then D.Son("clic") end
end

local COOP_W = 240

local function caseCooperation(s, x, y)
	local N, D, th = P.N, DD(), s.th
	local on = s.cooperation == true
	local sv = N.Survol("cooperation")
	if on then
		N.Boite(x, y, COOP_W, 52, 12, th.accent2, 52)
		N.Filet(x, y, COOP_W, 52, 12, th.accent2, 110)
		N.Boite(x + 14, y + 17, 18, 18, 6, th.accent2, 255)
		N.Icone("coche", x + 16, y + 19, 14, D.BLANC, 1)
	else
		N.Boite(x, y, COOP_W, 52, 12, th.verre, 10 + 12 * sv)
		N.Filet(x, y, COOP_W, 52, 12, th.texte, 26 + 30 * sv)
		N.Boite(x + 14, y + 17, 18, 18, 6, th.verre, 10 + 8 * sv)
		N.Filet(x + 14, y + 17, 18, 18, 6, th.texte, 70 + 50 * sv)
	end
	N.T("Le suspect coopère (aveux)", "fort", 14, x + 42, y + 7, th.texte, 0, on and 255 or (T2 + 40), 20)
	N.T(s.coopTexte or "", "fort", 12.5, x + 42, y + 27, on and th.accent or th.texte, 0, on and 255 or T3, 17)
	N.Zone("cooperation", x, y, COOP_W, 52, s.basculerCoop)
end

local function pied(s)
	local N, D, th = P.N, DD(), s.th
	local secondes, brut, ids, max, d = peine(s)
	local y = HF - 26 - 56
	N.Rect(X0, y - 16, X1 - X0, 1, th.filet, 16)
	local plafond = d.plafonne == true


	N.Cap("Peine · " .. minutesTexte(math.floor(max / 60)) .. " au plus", 10.5, X0, y + 2, th.texte, 0.12, 0, T3 + 10)
	local wP = N.T(#ids > 0 and dureeTexte(secondes) or "aucune", "titre", 26, X0, y + 18, th.texte, 0,
		#ids > 0 and 255 or T3, 34)

	local prime = math.floor((tonumber(s.donnees.prime) or C().PrimeParMinute or 150) * secondes / 60)
	local xp = X0 + math.max(170, wP + 36)
	N.Cap("Ta prime", 10.5, xp, y + 2, th.texte, 0.12, 0, T3 + 10)
	local wA = N.T(argent(prime), "titre", 26, xp, y + 18, prime > 0 and th.accent or th.texte, 0, prime > 0 and 255 or T3, 34)
	local bw = 230
	local xc = X1 - bw - 20 - COOP_W
	caseCooperation(s, xc, y + 2)


	local xn = xp + math.max(110, wA + 36)
	local largeur = math.floor(xc - 24 - xn)

	local dt = s.detail
	if not dt or dt.brut ~= brut or dt.r ~= (d.recidive == true) or dt.c ~= (d.cooperation == true) or dt.p ~= plafond
		or dt.l ~= largeur or dt.k ~= D.k or dt.n ~= #ids then
		dt = { brut = brut, r = d.recidive == true, c = d.cooperation == true, p = plafond, l = largeur, k = D.k, n = #ids,
			lignes = {} }
		s.detail = dt
		if #ids > 0 and (dt.r or dt.c) then
			local t = "Base " .. dureeTexte(brut)
			if dt.r then t = t .. " · Récidive +" .. pourcent(C().RecidiveBonus) end
			if dt.c then t = t .. " · Coopération −" .. pourcent(C().CooperationRemise) end
			for _, l in ipairs(N.Couper(t, "fort", 13.5, largeur)) do dt.lignes[#dt.lignes + 1] = l end
		end
		if plafond then
			local long = "Plafond atteint : " .. minutesTexte(math.floor(max / 60)) .. " au plus, même si tu en coches davantage."
			local court = "Plafond atteint : " .. minutesTexte(math.floor(max / 60)) .. " au plus."
			for _, l in ipairs(N.Couper(#dt.lignes == 0 and long or court, "fort", 13.5, largeur)) do dt.lignes[#dt.lignes + 1] = l end
		end
	end
	local lignes = dt.lignes
	local n = math.min(2, #lignes)
	for i = 1, n do
		N.T(lignes[i], "fort", 13.5, xn, y + 10 + (i - 1) * 19 + (n == 1 and 9 or 0), th.texte, 0, T2, 19)
	end
	N.Bouton("ecrouer", X1 - bw, y + 2, bw, 52, s.ecroue and "C'est fait" or "Écrouer", "plein", #ids > 0 and not s.ecroue,
		function() ecrouer(s) end, nil, 17)
end



local DEF = {
	theme = "gendarmerie", LF = LF, HF = HF, titre = "Mise en cellule",
	sousTitre = function(s)
		local nom = suspect(s).nom
		return "Geôlier · ce que tu reproches à " .. (isstring(nom) and nom ~= "" and nom or "ton suspect")
	end,

	ouverte = function(s)
		local d = s.donnees
		local gi = tonumber(d.geolier)
		local g = gi and gi > 0 and Entity(gi)
		s.geolier = IsValid(g) and g or geolierProche()
		local sus = suspect(s)
		local e = tonumber(sus.e) and Entity(tonumber(sus.e))
		s.modele = isstring(sus.modele) and sus.modele or (IsValid(e) and e:GetModel()) or nil
		s.skin = tonumber(sus.skin) or (IsValid(e) and e:GetSkin()) or 0
		s.lignesCasier = setmetatable({}, { __mode = "k" })

		s.parCategorie = {}
		local connues = {}
		for _, l in ipairs(COLONNES) do for _, c in ipairs(l) do connues[c] = true end end
		s.colonnes = {}
		for i, l in ipairs(COLONNES) do s.colonnes[i] = table.Copy(l) end
		for _, inf in ipairs(C().Infractions or {}) do
			local cat = inf[2]
			s.parCategorie[cat] = s.parCategorie[cat] or {}
			table.insert(s.parCategorie[cat], { id = inf[1], nom = inf[3], secondes = tonumber(inf[4]) or 0 })
			if not connues[cat] then
				connues[cat] = true
				table.insert(s.colonnes[#s.colonnes], cat)
			end
		end

		s.cooperation = false
		s.detail = nil
		s.basculerCoop = function() basculerCooperation(s) end
		s.coopTexte = "Peine réduite de " .. pourcent(C().CooperationRemise or 0.25)
		local n = math.max(0, math.floor(tonumber(d.passages) or 0))
		local texte = n > 0 and (n .. E .. (n > 1 and "passages" or "passage") .. " cette semaine") or nil
		if texte and d.recidive == true then texte = "Récidive · " .. texte end
		s.passagesTexte = texte

		s.coches, s.suggerees = {}, 0
		local valides = C().InfractionParId or {}
		for _, id in ipairs(istable(d.suggestions) and d.suggestions or {}) do
			if isstring(id) and valides[id] and not s.coches[id] then
				s.coches[id] = true
				s.suggerees = s.suggerees + 1
			end
		end
	end,


	maj = function(s, t)
		local avant, coopAvant = s.coches, s.cooperation
		s.donnees = istable(t) and t or s.donnees
		s.def.ouverte(s)
		if avant and tonumber(suspect(s).e) == s.e then s.coches, s.cooperation = avant, coopAvant end
		s.e = tonumber(suspect(s).e)
	end,

	contenu = function(s, maintenant)
		dossier(s, maintenant)
		infractions(s)
		pied(s)
	end,


	touche = function(s, code)
		if code == KEY_ENTER or code == KEY_PAD_ENTER then ecrouer(s) return true end
		return false
	end,

	surveiller = function(s)
		if s.ecroue and RealTime() - s.ecroue > 0.5 then return "ecroue" end
		if s.demo then return nil end
		local p = LocalPlayer()
		local max = (C().DistancePNJ or 250) + 40
		if IsValid(s.geolier) and p:GetPos():DistToSqr(s.geolier:GetPos()) > max * max then return "loin" end
		local sus = suspect(s)
		local e = tonumber(sus.e) and Entity(tonumber(sus.e))
		if tonumber(sus.e) and RealTime() - s.t0 > 1 and not IsValid(e) then return "suspect" end
		return nil
	end,

	fermee = function(s)
		if not s.ecroue and not s.demo then P.Envoyer("GEOLIER_FERMER", {}) end
	end,
}
P.Defs.geolierNatif = DEF


function P.OuvrirGeolier(donnees, opts)
	local s = P.NatifOuvrir("geolier", DEF, donnees or {}, opts or {})
	if s then s.e = tonumber(suspect(s).e) end
	return s
end

P.Installer = P.Installer or {}
P.Installer.geolier = function()
	P.Recepteur("GEOLIER_OUVRIR", function(t)
		if not istable(t.suspect) then return end
		P.OuvrirGeolier(t, {})
	end)
end
if P.Recepteur then P.Installer.geolier() end


P.Demos.geolier = function(args)
	local maintenant = P.Maintenant()
	local plafond = args[1] == "plafond"
	local recidive = args[1] == "recidive"
	local p = LocalPlayer()
	P.OuvrirGeolier({
		suspect = { nom = "Yanis Moreau", modele = IsValid(p) and p:GetModel() or nil, skin = 0, bodygroups = "",
			recherche = not plafond and "Braquage de la bijouterie" or nil,
			casier = { { ids = { "vehicule" }, date = maintenant - 26 * 3600 }, { ids = { "port", "refus" }, date = maintenant - 3 * 86400 - 3600 } } },
		suggestions = plafond and { "braquage", "tirs", "otage", "refus" } or (recidive and { "recel", "rebellion" } or { "braquage", "tirs" }),
		maxSecondes = C().PeineMax or 300,
		passages = 2, recidive = recidive or plafond,
	}, { demo = true, etatDemo = "Menotté, tu l'escortes." })
end

