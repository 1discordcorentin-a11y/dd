-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/cl_menu.lua














local C = KvnPompiers.Config
local D = KvnPompiers.Dessin

KvnPompiers.Menu = KvnPompiers.Menu or {}
local M = KvnPompiers.Menu

local LF, HF = 1240, 780
local ONGLETS = { "Carrière", "Interventions", "Réglages" }
local CRAIE, CLAIR = D.CRAIE, D.CLAIR
local A66, A46 = 168, 117

local BLANC = Color(255, 255, 255)
local NOIR = Color(0, 0, 0)
local FILET = Color(255, 236, 230)
local VOILE = Color(4, 2, 2)
local LUEUR_FEN = Color(255, 74, 44)
local LUEUR_FEN2 = Color(255, 120, 60)
local BRAISE = Color(255, 80, 50)
local ROUGE_LUEUR = Color(255, 90, 60)
local ROUGE_PLEIN = Color(239, 65, 54)
local ROUGE_BAS = Color(255, 106, 77)
local ICI_BRAISE = Color(255, 86, 56)
local NOEUD = Color(255, 110, 80)
local REFLET = Color(255, 200, 170)
local VERROU = Color(217, 217, 217)
local EAU_LUEUR = Color(80, 190, 255)




local X0, Y0, K = 0, 0, 1
local function px(u) return u * K end
local function ex(u) return X0 + u * K end
local function ey(u) return Y0 + u * K end


local MET = { titre = { 1.145, 0.970, 0.175 }, moyen = { 1.251, 0.974, 0.236 }, fort = { 1.251, 0.974, 0.236 },
	gras = { 1.251, 0.974, 0.236 } }


local function base(haut, css, fam, lh)
	local m = MET[fam]
	lh = lh or m[1] * css
	return haut + (lh - (m[2] + m[3]) * css) / 2 + m[2] * css
end


local function T(texte, fam, css, x, haut, c, align, a, lh)
	return D.Texte(texte, fam, css, ex(x), ey(base(haut, css, fam, lh)), c, align, a) / K
end
local function L(texte, fam, css) return D.Largeur(texte, fam, css) / K end
local function Cap(texte, css, x, haut, c, em, align, a)
	return D.Capitales(texte, css, ex(x), ey(base(haut, css, "titre")), c, em, align, a) / K
end
local function Neuf(nom, x, y, w, h, a) D.Neuf(nom, ex(x), ey(y), px(w), px(h), a) end
local function Img(nom, x, y, w, h, c, a, rot) D.Image(nom, ex(x), ey(y), px(w), px(h), c, a, rot) end
local function Barre(nom, x, y, w, h, a) D.Barre(nom, ex(x), ey(y), px(w), px(h), a) end
local function Rect(x, y, w, h, c, a) D.Rect(ex(x), ey(y), px(w), math.max(1, px(h)), c, a) end



local VB = { flamme = { 24, 26 }, voiture = { 26, 26 }, goutte = { 22, 24 }, radio = { 24, 20 }, fleche = { 24, 24 } }
local function Icone(nom, x, y, w, h, c, a)
	local vb = VB[nom] or { 16, 16 }
	local s = math.min(w / vb[1], h / vb[2]) * math.max(vb[1], vb[2])
	Img("ic_" .. nom, x + (w - s) / 2, y + (h - s) / 2, s, s, c or CRAIE, a)
end


local coupes, nCoupes = {}, 0
local function couper(texte, fam, css, largeur)
	local cle = texte .. "\1" .. fam .. "\1" .. css .. "\1" .. largeur .. "\1" .. K
	local l = coupes[cle]
	if l then return l end
	l = {}
	local ligne = ""
	for mot in string.gmatch(texte, "%S+") do
		local essai = ligne == "" and mot or (ligne .. " " .. mot)
		if ligne ~= "" and L(essai, fam, css) > largeur then
			l[#l + 1] = ligne
			ligne = mot
		else
			ligne = essai
		end
	end
	if ligne ~= "" then l[#l + 1] = ligne end
	nCoupes = nCoupes + 1
	if nCoupes > 500 then coupes, nCoupes = {}, 1 end
	coupes[cle] = l
	return l
end


local function tronquer(texte, fam, css, largeur)
	if L(texte, fam, css) <= largeur then return texte end
	local t = texte
	while #t > 4 and L(t .. "…", fam, css) > largeur do
		t = string.gsub(string.sub(t, 1, -2), "[\192-\255]$", "")
	end
	return string.TrimRight(t) .. "…"
end




local zones, nZones = {}, 0
local function zone(id, x, y, w, h, action, arg)
	nZones = nZones + 1
	local z = zones[nZones]
	if not z then z = {} zones[nZones] = z end
	z.id, z.x, z.y, z.w, z.h, z.action, z.arg = id, ex(x), ey(y), px(w), px(h), action, arg
end
local function sous(mx, my)
	for i = nZones, 1, -1 do
		local z = zones[i]
		if mx >= z.x and mx <= z.x + z.w and my >= z.y and my <= z.y + z.h then return z end
	end
end


local survolId = nil
local survols = {}
local dtImage = 0
local function survol(id)
	local v = survols[id] or 0
	v = D.Vers(v, survolId == id and 1 or 0, 18, dtImage)
	survols[id] = v
	return v
end



local function moi() return KvnPompiers.Moi or {} end


local function secondes()
	local m = moi()
	local s = tonumber(m.secondes) or 0
	if m.service and m.recu then s = s + math.min(90, RealTime() - m.recu) end
	return s
end

local function gradeDe(g) return C.Grades[math.Clamp(math.floor(tonumber(g) or 1), 1, #C.Grades)] end


local MOTS = { lance = "Lance", extincteur = "Extincteur", hache = "Hache", diffuse = "Jet diffusé",
	ari = "Appareil respiratoire", grosseLance = "Lance grand débit" }
local ICONES = { lance = "lance", extincteur = "extincteur", hache = "hache", diffuse = "diffuse", ari = "ari",
	grosseLance = "lance" }
local COURTS = { ari = "ARI", grosseLance = "Grand débit" }
local DEBLOQUE, MATERIEL = {}, {}
for _, d in ipairs(C.Deblocages) do
	DEBLOQUE[d.grade] = DEBLOQUE[d.grade] or {}
	table.insert(DEBLOQUE[d.grade], MOTS[d.cle] or d.nom)
	MATERIEL[#MATERIEL + 1] = { nom = COURTS[d.cle] or MOTS[d.cle] or d.nom, icone = ICONES[d.cle] or "lance", grade = d.grade }
end
for _, v in ipairs(C.Vehicules) do
	local g = v.grade or 1
	DEBLOQUE[g] = DEBLOQUE[g] or {}
	table.insert(DEBLOQUE[g], v.court or v.nom)
	MATERIEL[#MATERIEL + 1] = { nom = v.court or v.nom, icone = "camion", grade = g }
end

DEBLOQUE[4] = DEBLOQUE[4] or {}
table.insert(DEBLOQUE[4], "casque orange")
DEBLOQUE[8] = DEBLOQUE[8] or {}
table.insert(DEBLOQUE[8], "casque blanc")

for i, it in ipairs(MATERIEL) do it.ordre = i end
table.sort(MATERIEL, function(a, b) if a.grade ~= b.grade then return a.grade < b.grade end return a.ordre < b.ordre end)


local feux, prochainFeux = {}, 0
local historiques = setmetatable({}, { __mode = "k" })

local function ampleurDe(ent)
	local chaine = ent:GetNW2String("kvnp_f", "")
	local n = #chaine
	if n == 0 then return 0 end
	local s = 0
	for i = 1, n do s = s + KvnPompiers.IntensiteDe(chaine, i) end
	return s / n
end

local function lireFeux()
	local maintenant = RealTime()
	if maintenant < prochainFeux then return feux end
	prochainFeux = maintenant + 0.25
	for i = #feux, 1, -1 do feux[i] = nil end
	local p = LocalPlayer()
	if not IsValid(p) then return feux end
	local ici = p:GetPos()
	for ent in pairs(KvnPompiers.Feux or {}) do
		if IsValid(ent) and ent:GetNW2Int("kvnp_fin", 0) == 0 then
			local voiture = ent:GetNW2Int("kvnp_genre", 1) == 2
			local lieu = not voiture and KvnPompiers.Lieu(ent:GetNW2String("kvnp_lieu", "")) or nil
			local pos, rayon = ent:GetPos(), 200
			if lieu then
				pos, rayon = lieu.centre, lieu.rayon + 200
			elseif voiture then
				local v = ent:GetNW2Entity("kvnp_veh")
				if IsValid(v) then pos = v:WorldSpaceCenter() end
			end
			local ampleur = ampleurDe(ent)

			local h = historiques[ent]
			if not h then h = { t = 0, n = 0 } historiques[ent] = h end
			if maintenant - h.t >= 1 then
				h.t = maintenant
				h.n = h.n + 1
				h[h.n % 4] = ampleur
			end
			local avant = h.n >= 4 and h[(h.n - 3) % 4] or nil
			local surPlace = 0
			for _, m in ipairs(KvnPompiers.Effectif or {}) do
				local q = Entity(m.e or 0)
				if IsValid(q) and q:GetPos():DistToSqr(pos) < (rayon + 700) ^ 2 then surPlace = surPlace + 1 end
			end
			local alerte = KvnPompiers.Alertes and KvnPompiers.Alertes[ent:GetNW2Int("kvnp_id", 0)]
			feux[#feux + 1] = {
				ent = ent, voiture = voiture, pos = pos, rayon = rayon, ampleur = ampleur,
				tendance = avant and (ampleur - avant) or 0,
				nom = (alerte and alerte.nom) or (lieu and lieu.nom) or (voiture and "Voiture en feu" or "Incendie"),
				type = (lieu and lieu.type) or (voiture and "Feu de véhicule" or "Incendie"),
				depuis = math.max(0, CurTime() - ent:GetNW2Float("kvnp_debut", CurTime())),
				surPlace = surPlace, dist = ici:Distance(pos),
			}
		end
	end
	table.sort(feux, function(a, b) return a.dist < b.dist end)
	return feux
end



local function touche(texte, x, y, css, h, a)
	return D.Touche(texte, ex(x), ey(y), css, h, false, a) / K
end

local largeursOnglets = {}
local function entete()

	Img("blason", 28 - 20, 20 - 20, 86, 86)
	Icone("flamme", 28 + 11, 20 + 9, 24, 28, BLANC)
	Cap("Sapeurs-pompiers", 21, 88, 21, CRAIE, 0.04)
	local n = #(KvnPompiers.Effectif or {})
	T("Caserne de Kaven · " .. n .. " en service", "fort", 14, 89, 48, CRAIE, 0, A66)

	local nFeux = #lireFeux()
	local total = 8
	for i, nom in ipairs(ONGLETS) do
		local w = L(nom, "gras", 15.5) + 36
		if i == 2 and nFeux > 0 then w = w + 7 + 20 end
		largeursOnglets[i] = w
		total = total + w + (i > 1 and 4 or 0)
	end
	Neuf("plateau", 470, 23, total, 40)
	local x = 470 + 4
	for i, nom in ipairs(ONGLETS) do
		local w = largeursOnglets[i]
		local actif = M.onglet == i
		local s = survol("onglet" .. i)
		if actif then
			Neuf("onglet", x, 27, w, 32)
		elseif s > 0.01 then
			Neuf("onglet", x, 27, w, 32, 0.35 * s)
		end
		local wt = T(nom, "gras", 15.5, x + 18, 27, CRAIE, 0, actif and 255 or (A66 + (230 - A66) * s), 32)
		if i == 2 and nFeux > 0 then
			local bx = x + 18 + wt + 7
			Img("disque_rouge", bx, 27 + 5, 20, 20)
			T(tostring(nFeux), "titre", 11.5, bx + 10, 27 + 5 - 1, BLANC, 1, 255, 20)
		end
		zone("onglet" .. i, x, 27, w, 32, M.Onglet, i)
		x = x + w + 4
	end

	local nomTouche = KvnPolice and KvnPolice.ToucheMenuNom and KvnPolice.ToucheMenuNom() or "F2"
	local wf = L("pour fermer", "fort", 13)
	T("pour fermer", "fort", 13, LF - 78, 31 + 16.77 - 12.93, CRAIE, 2, A46)
	local wk = D.LargeurTouche(nomTouche, 12, 24) / K
	touche(nomTouche, LF - 78 - wf - 6 - wk, 31, 12, 24)
	local s = survol("fermer")
	Neuf("fermer", LF - 26 - 40, 23, 40, 40)
	if s > 0.01 then Neuf("onglet", LF - 26 - 40, 23, 40, 40, 0.4 * s) end
	local cx, cy = ex(LF - 26 - 20), ey(23 + 20)
	draw.NoTexture()
	D.Couleur(CRAIE, A66 + (235 - A66) * s)
	surface.DrawTexturedRectRotated(cx, cy, px(14), math.max(1, px(2)), 45)
	surface.DrawTexturedRectRotated(cx, cy, px(14), math.max(1, px(2)), -45)
	zone("fermer", LF - 26 - 40, 23, 40, 40, M.Fermer)

	Rect(0, 85, LF, 1, FILET, 18)
end



local function largeurPuce(it, verrou)
	local w = 9 + 16 + 7 + L(it.nom, "gras", 13.5) + 12
	if verrou then w = w + 4 + L(gradeDe(it.grade).nom, "moyen", 12) end
	return w
end

local function puce(it, x, y, verrou, w)
	Neuf("puce", x, y, w, 32, verrou and 0.55 or 1)
	Icone(it.icone, x + 9, y + 8, 16, 16, CRAIE, verrou and 0.46 or 1)
	local wn = T(it.nom, "gras", 13.5, x + 9 + 16 + 7, y, CRAIE, 0, verrou and A46 or 255, 32)
	if verrou then T(gradeDe(it.grade).nom, "moyen", 12, x + 9 + 16 + 7 + wn + 4, y, CRAIE, 0, A46, 32) end
end

local function heros(maintenant, ouverture)
	local m = moi()
	local sec = secondes()
	local g = KvnPompiers.Grade(sec)
	local def = gradeDe(g)
	local suivant = C.Grades[g + 1]
	local hx, hy = 28, 108

	local respire = 0.92 + 0.08 * math.sin(maintenant * 1.3)
	Img("lumiere", hx + 76, hy - 10, 300, 260, BRAISE, 0.40 * respire)
	Img("lumiere", hx + 146 - 24, hy + 30 - 6, 208, 208, NOIR, 0.45)
	Img("galon_" .. g, hx + 146, hy + 30, 160, 160)
	Cap("Ton grade", 12, hx + 226, hy + 208, CLAIR, 0.10, 1)
	local nomG = KvnPompiers.Majuscules(def.nom)
	local css = 42
	while css > 28 and L(nomG, "titre", css) > 410 do css = css - 2 end
	T(nomG, "titre", css, hx + 226, hy + 228, CRAIE, 1, 255, 48)

	local px0, pw = hx + 32, 388
	local frac = 1
	if suivant then
		frac = math.Clamp((sec - def.seuil) / math.max(1, suivant.seuil - def.seuil), 0, 1)
		local w1 = T(suivant.nom .. " dans ", "gras", 18, px0, hy + 300, CRAIE)
		T(KvnPompiers.Temps(math.max(0, suivant.seuil - sec)), "gras", 18, px0 + w1, hy + 300, CLAIR)
		T(math.floor(frac * 100) .. " %", "titre", 15, px0 + pw, hy + 300 + 17.9 - 14.55, CRAIE, 2, A66)
	else
		T("Tu es au sommet de la caserne", "gras", 18, px0, hy + 300, CRAIE)
	end
	local by = hy + 334.5
	Barre("piste", px0, by, pw, 12)
	local wf = math.max(12, pw * frac * D.Sortie(ouverture / 0.6))
	Img("lumiere", px0 - 14, by - 14, wf + 28, 40, ROUGE_LUEUR, 0.30)
	Barre("barre_rouge", px0, by, wf, 12)

	local t = ((maintenant % 4) - 1.2) / 1.1
	if t > 0 and t < 1 then
		render.SetScissorRect(ex(px0), ey(by), ex(px0 + wf), ey(by + 12), true)
		Img("lumiere", px0 - 40 + (wf + 80) * t, by - 6, 40, 24, BLANC, 0.30 * math.sin(t * math.pi))
		render.SetScissorRect(0, 0, 0, 0, false)
	end
	Img("lumiere", px0 + wf - 20, by - 5, 22, 22, REFLET, 0.85)
	T(KvnPompiers.Temps(sec) .. " de service", "moyen", 13.5, px0, by + 22, CRAIE, 0, A46)
	T("salaire " .. KvnPompiers.Argent(KvnPompiers.SalaireHeure(g)) .. " de l'heure", "moyen", 13.5, px0 + pw, by + 22, CRAIE, 2, A46)

	local st = m.stats or {}
	local tuiles = {
		{ KvnPompiers.Nombre(st.feux or 0), (st.feux or 0) > 1 and "feux éteints" or "feu éteint" },
		{ KvnPompiers.Nombre(st.voitures or 0), (st.voitures or 0) > 1 and "voitures" or "voiture" },
		{ KvnPompiers.Argent(st.primes or 0), "de primes" },
	}
	local lt = (pw - 20) / 3
	for i, tu in ipairs(tuiles) do
		local tx = px0 + (i - 1) * (lt + 10)
		Neuf("tuile", tx, hy + 392, lt, 86)
		local c2 = 26
		while c2 > 16 and L(tu[1], "titre", c2) > lt - 28 do c2 = c2 - 2 end
		T(tu[1], "titre", c2, tx + 14, hy + 392 + 14, CRAIE, 0, 255, 30)
		T(tu[2], "fort", 13, tx + 14, hy + 392 + 50, CRAIE, 0, A66)
	end

	Cap("Ton matériel", 12, px0, hy + 504, CLAIR, 0.10)
	local cx, cy = px0, hy + 504 + 13.74 + 8
	local verrous = 0
	for _, it in ipairs(MATERIEL) do
		local verrou = it.grade > g
		if verrou then verrous = verrous + 1 end
		if verrous > 2 then break end
		local w = largeurPuce(it, verrou)
		if cx + w > px0 + pw + 0.5 then cx, cy = px0, cy + 40 end
		if cy + 32 > hy + 640 then break end
		puce(it, cx, cy, verrou, w)
		cx = cx + w + 8
	end
	return g, frac
end

local function echelle(maintenant, ouverture, g, frac)
	local sec = secondes()
	local lx, ly = 500, 108
	Cap("Ton échelle", 12, lx + 28, ly + 22 + 12.93 - 11.64, CLAIR, 0.10)
	T("+" .. KvnPompiers.Argent(C.SalaireParGrade) .. " de l'heure à chaque grade · l'AFK ne compte pas", "moyen", 13,
		lx + 712 - 28, ly + 22, CRAIE, 2, A46)
	local y0, pas = 60, 57.6
	local function haut(n) return ly + y0 + (10 - n) * pas end

	local rail0, rail1 = ly + y0 + 10, ly + y0 + 9 * pas + 46
	local rempli = (rail1 - (haut(g) + 27)) * D.Sortie(ouverture / 0.7)
	local fondu = math.min(rempli, (rail1 - rail0) * 0.18)
	for _, mx in ipairs({ 36, 58 }) do
		Rect(lx + mx, rail0, 3, rail1 - rail0, BLANC, 20)
		if rempli > 1 then
			Img("lumiere", lx + mx - 9, rail1 - rempli - 8, 21, rempli + 16, ROUGE_LUEUR, 0.30)

			D.Degrade(ex(lx + mx), ey(rail1 - rempli), px(3), px(fondu), ROUGE_PLEIN, 255, true)
			Rect(lx + mx, rail1 - rempli + fondu, 3, rempli - fondu, ROUGE_PLEIN)
			D.Degrade(ex(lx + mx), ey(rail1 - rempli + fondu), px(3), px(rempli - fondu), ROUGE_BAS, 255, true)
		end
	end
	for n = 1, 10 do
		local by = haut(n) + 27
		local fait = n <= g and (rail1 - by) <= rempli + 1
		if fait then Img("lumiere", lx + 36 - 6, by - 6, 37, 15, ROUGE_LUEUR, 0.45) end
		Rect(lx + 36, by, 25, 3, fait and ROUGE_PLEIN or BLANC, fait and 255 or 26)
	end

	local bat = 0.65 + 0.35 * math.sin(maintenant * 2.6)
	Img("lumiere", lx + 31, haut(g) + 28 - 16.5, 33, 33, NOEUD, 0.55 * bat)

	local rw = 712 - 80 - 22
	for n = 10, 1, -1 do
		local gd = C.Grades[n]
		local rx, ry = lx + 80, haut(n)
		local etat = n < g and "fait" or (n == g and "ici" or "verrou")
		local s = survol("marche" .. n)
		if etat == "ici" then

			Neuf("ici_fond", rx, ry, rw, 56)
			D.Masque(ex(rx), ey(ry), px(rw), px(56), px(14))
			D.Degrade(ex(rx), ey(ry), px(rw), px(56), ICI_BRAISE, 0.16 * 255)
			D.FinMasque()
		elseif s > 0.01 then
			Neuf("tuile", rx, ry, rw, 56, 0.6 * s)
		end
		zone("marche" .. n, rx, ry, rw, 56)
		Img("galon_" .. n, rx + 10, ry + 8, 40, 40, etat == "verrou" and VERROU or nil, etat == "verrou" and 0.55 or 1)
		local deb = DEBLOQUE[n]
		local tx = rx + 10 + 40 + 14
		local cssNom = etat == "ici" and 18 or 17
		local topNom = deb and (ry + 6) or (ry + 18)
		local an = etat == "fait" and A66 or (etat == "verrou" and A46 or 255)
		local wn = T(gd.nom, "gras", cssNom, tx, topNom, CRAIE, 0, an, 20)
		if etat == "ici" then T("tu es ici", "fort", 12.5, tx + wn + 8, topNom, CLAIR, 0, 255, 20) end
		if deb then
			local cx = tx
			for _, mot in ipairs(deb) do
				local w = L(mot, "fort", 12) + 16
				Neuf("puce", cx, ry + 30, w, 20, etat == "verrou" and 0.45 or 0.85)
				T(mot, "fort", 12, cx + 8, ry + 30, CRAIE, 0, etat == "verrou" and A46 or A66, 20)
				cx = cx + w + 6
			end
		end
		if etat == "ici" then
			if C.Grades[n + 1] then
				Barre("seg_vide", rx + rw - 16 - 150, ry + 25, 150, 6)
				Barre("barre_rouge", rx + rw - 16 - 150, ry + 25, math.max(6, 150 * frac * D.Sortie(ouverture / 0.6)), 6)
			else
				T("sommet", "titre", 15, rx + rw - 16, ry + 19.4, CLAIR, 2)
			end
		elseif etat == "fait" then
			Img("disque_rouge", rx + rw - 16 - 22, ry + 17, 22, 22, nil, 0.22)
			Icone("coche", rx + rw - 16 - 22 + 3, ry + 17 + 3, 16, 16, CLAIR)
			T(n == 1 and "départ" or KvnPompiers.Temps(gd.seuil), "titre", 15, rx + rw - 16 - 22 - 16, ry + 19.4, CRAIE, 2, A46)
		else

			local h = s > 0.5
			T(KvnPompiers.Temps(gd.seuil), "titre", 15, rx + rw - 16, ry + (h and 10 or 19.4), CRAIE, 2, A46)
			if h then
				T("encore " .. KvnPompiers.Temps(math.max(0, gd.seuil - sec)), "fort", 12, rx + rw - 16, ry + 30, CLAIR, 2, 255 * s)
			end
		end
	end
end



local function etiquette(texte, xDroite, y, rouge)
	local w = L(texte, "gras", 12) + 20
	Neuf(rouge and "etiq_rouge" or "puce", xDroite - w, y, w, 24, rouge and 1 or 0.9)
	T(texte, "gras", 12, xDroite - w + 10, y, rouge and CLAIR or CRAIE, 0, rouge and 255 or A66, 24)
	return w
end

local function interventions()
	local liste = lireFeux()

	local fx, fy = 28, 108
	Cap("Feux en cours", 12, fx + 24, fy + 22 + 12.93 - 11.64, CLAIR, 0.10)
	T(#liste == 0 and "aucun" or (#liste .. " en ville"), "moyen", 13, fx + 740 - 24, fy + 22, CRAIE, 2, A46)
	if #liste == 0 then
		Img("lumiere", fx + 270, fy + 190, 200, 200, BRAISE, 0.14)
		Icone("flamme", fx + 346, fy + 240, 48, 52, CRAIE, 0.22)
		T("Aucun feu en ville", "gras", 20, fx + 370, fy + 318, CRAIE, 1)
		T("Ton bip sonnera au prochain départ de feu.", "fort", 14.5, fx + 370, fy + 346, CRAIE, 1, A66)
	end
	for i, f in ipairs(liste) do
		if i > 4 then break end
		local cx, cy = fx + 20, fy + 60 + (i - 1) * 146
		Neuf("tuile", cx, cy, 700, 132)
		Img("lumiere", cx + 20 - 16, cy + 22 - 8, 84, 84, ROUGE_PLEIN, 0.30)
		Img("disque_rouge", cx + 20, cy + 22, 52, 52)
		Icone(f.voiture and "voiture" or "flamme", cx + 20 + 13, cy + 22 + 12, 26, 28, BLANC)
		T(tronquer(f.nom, "gras", 20, 440), "gras", 20, cx + 88, cy + 22, CRAIE)
		T(f.type .. " · il y a " .. KvnPompiers.Temps(f.depuis), "fort", 14, cx + 88, cy + 50, CRAIE, 0, A66)
		T(KvnPompiers.Distance(f.dist), "titre", 26, cx + 700 - 22, cy + 20, CLAIR, 2)
		T("d'ici", "fort", 12.5, cx + 700 - 22, cy + 20 + 29.77, CRAIE, 2, A46)

		local gagne = f.tendance > 0.004 or (f.surPlace == 0 and f.ampleur > 0.85)
		local segs = math.Clamp(math.ceil(f.ampleur * 8 - 0.001), 1, 8)
		for sgm = 1, 8 do
			local sx = cx + 88 + (sgm - 1) * 38
			if sgm <= segs then
				Barre(gagne and "barre_rouge" or "barre_ambre", sx, cy + 92.1, 34, 8)
			else
				Barre("seg_vide", sx, cy + 92.1, 34, 8)
			end
		end
		local etat
		if gagne then etat = "le feu gagne"
		elseif f.tendance < -0.004 then etat = f.surPlace > 0 and "maîtrisé" or "il faiblit"
		else etat = "stable" end
		T(etat, "fort", 13, cx + 88 + 300 + 12, cy + 88, CRAIE, 0, A66)
		local qui = f.surPlace == 0 and "personne sur place"
			or (f.surPlace == 1 and "1 pompier sur place" or (f.surPlace .. " pompiers sur place"))
		T(qui, "fort", 13, cx + 700 - 22, cy + 88, CRAIE, 2, A66)
	end
	if #liste > 0 then
		local l = couper("Un feu éteint paie " .. KvnPompiers.Argent(C.Feux.prime.batiment) .. " (une voiture " ..
			KvnPompiers.Argent(C.Feux.prime.voiture) .. "), partagés selon l'eau que chacun a mise.", "moyen", 13, 690)
		for j, ligne in ipairs(l) do T(ligne, "moyen", 13, fx + 24, fy + 644 - 24 - (#l - j + 1) * 18, CRAIE, 0, A46, 18) end
	end


	local qx, qy = 788, 108
	local eff = KvnPompiers.Effectif or {}
	Cap("En service", 12, qx + 24, qy + 22 + 12.93 - 11.64, CLAIR, 0.10)

	local job = TEAM_POMPIER ~= nil and RPExtraTeams and RPExtraTeams[TEAM_POMPIER]
	local places = job and tonumber(job.max) or C.Places
	if places and places > 0 then T(#eff .. " sur " .. places, "moyen", 13, qx + 424 - 24, qy + 22, CRAIE, 2, A46) end
	local p = LocalPlayer()
	local caserne = KvnPompiers.Caserne()
	for i, mbr in ipairs(eff) do
		if i > 6 then break end
		local ry = qy + 60 + (i - 1) * 60
		local q = Entity(mbr.e or 0)
		local gn = math.Clamp(math.floor(tonumber(mbr.grade) or 1), 1, #C.Grades)
		local gd = gradeDe(gn)
		Img("galon_" .. gn, qx + 30, ry + 10, 36, 36)
		local etat, sousT, rouge = "En ville", "", false
		if IsValid(q) then
			local pos = q:GetPos()
			for _, f in ipairs(liste) do
				if pos:DistToSqr(f.pos) < (f.rayon + 700) ^ 2 then etat, sousT, rouge = "Sur un feu", f.nom, true break end
			end
			if not rouge then
				if caserne and pos:WithinAABox(caserne.mins, caserne.maxs) then
					etat, sousT = "Caserne", "à la caserne"
				elseif KvnTel and KvnTel.LieuPlusProche then
					local ok, l = pcall(KvnTel.LieuPlusProche, pos, 2500)
					if ok and istable(l) and l.nom then sousT = l.nom end
				end
			end
		end
		if q == p then sousT = "toi" end
		local we = etiquette(etat, qx + 424 - 20 - 12, ry + 16, rouge)
		local nom = tronquer((gd.court or gd.nom) .. " " .. (mbr.nom or ""), "gras", 15.5, 424 - 78 - 20 - 12 - we - 10)
		T(nom, "gras", 15.5, qx + 78, ry + 10.5, CRAIE)
		if sousT ~= "" then T(tronquer(sousT, "fort", 12.5, 230), "fort", 12.5, qx + 78, ry + 10.5 + 19.39, CRAIE, 0, A46) end
	end

	local camion, sien = p:GetNW2Entity("kvnp_camion"), true
	if not IsValid(camion) then
		local v = p:GetVehicle()
		if IsValid(v) and IsValid(v:GetParent()) then v = v:GetParent() end
		camion = (IsValid(v) and KvnPompiers.Engin(v)) and v or nil
	end
	if not IsValid(camion) then
		sien = false
		local mieux, d2 = nil, 2000 * 2000
		for e in pairs(KvnPompiers.CamionsVus or {}) do
			if IsValid(e) and e:GetNW2Int("kvnp_citerne", 0) > 0 then
				local dd = e:GetPos():DistToSqr(p:GetPos())
				if dd < d2 then mieux, d2 = e, dd end
			end
		end
		camion = mieux
	end
	local bx, by = qx + 20, qy + 644 - 20 - 168
	Neuf("tuile", bx, by, 384, 168)
	local eng = IsValid(camion) and KvnPompiers.Engin(camion)
	if eng and camion:GetNW2Int("kvnp_citerne", 0) > 0 then
		local eau, max = camion:GetNW2Int("kvnp_eau", 0), math.max(1, camion:GetNW2Int("kvnp_citerne", 3000))
		T((sien and "Ton " or "") .. eng.court .. (sien and "" or " le plus proche"), "gras", 17, bx + 20, by + 18 + 17.46 - 16.9, CRAIE)
		T(KvnPompiers.Litres(eau), "titre", 18, bx + 384 - 20, by + 18, CRAIE, 2)
		Barre("piste", bx + 20, by + 53.3, 344, 12)
		local w = math.max(12, 344 * math.Clamp(eau / max, 0, 1))
		Img("lumiere", bx + 20 - 12, by + 53.3 - 12, w + 24, 36, EAU_LUEUR, 0.25)
		Barre("barre_eau", bx + 20, by + 53.3, w, 12)
	else
		T("Pas d'engin près de toi", "gras", 17, bx + 20, by + 18 + 17.46 - 16.9, CRAIE, 0, A66)
		Barre("piste", bx + 20, by + 53.3, 344, 12)
	end
	local l = couper("Le plein se fait garé dans la caserne, ou branché sur une borne à incendie (E sur la borne).", "moyen", 13.5, 344)
	for j, ligne in ipairs(l) do T(ligne, "moyen", 13.5, bx + 20, by + 79.3 + (j - 1) * 19, CRAIE, 0, A66, 19) end
end



local capture = false
local function cvEffets() return GetConVar("kvn_pompiers_effets") end
local function cvBip() return GetConVar("kvn_pompiers_bip") end


local INTERDITES = { [KEY_ESCAPE] = true, [KEY_F1] = true, [KEY_F2] = true, [KEY_F3] = true, [KEY_F4] = true,
	[KEY_ENTER] = true, [KEY_PAD_ENTER] = true, [KEY_BACKQUOTE] = true, [KEY_TAB] = true, [MOUSE_LEFT] = true,
	[MOUSE_RIGHT] = true }

local function indice(texte)
	if KvnPolice and KvnPolice.Hud and KvnPolice.Hud.Indice then KvnPolice.Hud.Indice(texte, 2.5) end
end

local function poserTouche(code)
	capture = false
	if INTERDITES[code] then indice("Cette touche est réservée : prends-en une autre.") return end
	local lien = input.LookupKeyBinding(code)
	if isstring(lien) and string.Trim(lien) ~= "" and code ~= KvnPompiers.ToucheRadio() then
		indice("Cette touche sert déjà (" .. string.Trim(lien) .. ") : prends-en une autre.")
		return
	end
	RunConsoleCommand(C.ConvarRadio, tostring(code))
	if KvnPompiers.Son then KvnPompiers.Son("clic") end
end

local NOMS_TOUCHES = { SPACE = "Espace", SHIFT = "Maj", LSHIFT = "Maj", RSHIFT = "Maj", CTRL = "Ctrl", LCONTROL = "Ctrl",
	RCONTROL = "Ctrl", ALT = "Alt", LALT = "Alt", RALT = "Alt", MOUSE3 = "Molette", MOUSE4 = "Souris 4",
	MOUSE5 = "Souris 5", CAPSLOCK = "Verr. maj", BACKSPACE = "Retour" }
local function nomTouche(code)
	local n = input.GetKeyName(code)
	if not isstring(n) or n == "" then return "?" end
	n = string.upper(n)
	return NOMS_TOUCHES[n] or n
end

local function basculerCapture() capture = not capture end
local function poserEffets(v)
	RunConsoleCommand("kvn_pompiers_effets", tostring(v))
	if KvnPompiers.Son then KvnPompiers.Son("clic") end
end
local function basculerBip()
	local cv = cvBip()
	local on = not (cv and cv:GetBool())
	RunConsoleCommand("kvn_pompiers_bip", on and "1" or "0")

	if on and KvnPompiers.Son then KvnPompiers.Son("alerte", true) end
end

local CARTES = {
	{ "Radio de la caserne", "Maintiens la touche pour parler à tous les pompiers en service, où qu'ils soient. Ceux qui sont près de toi t'entendent aussi." },
	{ "Effets des incendies", "Les flammes, la fumée et la lumière des feux. Réduis-les si ton jeu ralentit près d'un grand feu." },
	{ "Bip d'alerte", "Le bip qui sonne quand un feu se déclare en ville." },
}
local SEGMENTS = { { 2, "Complets" }, { 1, "Réduits" }, { 0, "Fumée seule" } }
local GESTES = { "Prends un engin au PNJ de la caserne", "[E] à l'arrière du fourgon : la lance",
	"Vise le pied des flammes, clic gauche", "Citerne vide : caserne ou borne" }
local largeursSeg = {}

local function reglages(maintenant)
	for i, c in ipairs(CARTES) do
		local cy = 108 + (i - 1) * 168
		local droite = LF - 28 - 28
		T(c[1], "gras", 19, 28 + 28, cy + 26, CRAIE)
		for j, ligne in ipairs(couper(c[2], "moyen", 14, 560)) do
			T(ligne, "moyen", 14, 28 + 28, cy + 56 + (j - 1) * 20, CRAIE, 0, A66, 20)
		end
		if i == 1 then
			local s = survol("radio")
			local texte = capture and "Appuie sur une touche…" or "Changer la touche"
			local wb = L(texte, "gras", 15) + 44
			if capture then
				Neuf("seg_rouge", droite - wb, cy + 52, wb, 44)
			else
				Neuf("bouton", droite - wb, cy + 52, wb, 44)
				if s > 0.01 then Neuf("onglet", droite - wb, cy + 52, wb, 44, 0.45 * s) end
			end
			T(texte, "gras", 15, droite - wb / 2, cy + 52, capture and BLANC or CRAIE, 1, 255, 44)
			zone("radio", droite - wb, cy + 52, wb, 44, basculerCapture)

			local nom = nomTouche(KvnPompiers.ToucheRadio())
			local wt = D.LargeurTouche(nom, 28, 58, true) / K
			local a = capture and (0.55 + 0.45 * (0.5 + 0.5 * math.sin(maintenant * 6))) or 1
			D.Touche(nom, ex(LF - 28 - 220 - wt), ey(cy + 44), 28, 58, true, a)
		elseif i == 2 then
			local cv = cvEffets()
			local val = cv and cv:GetInt() or 2
			local total = 8
			for j, o in ipairs(SEGMENTS) do
				largeursSeg[j] = L(o[2], "gras", 14.5) + 36
				total = total + largeursSeg[j] + (j > 1 and 4 or 0)
			end
			local sx = droite - total
			Neuf("plateau2", sx, cy + 50, total, 48)
			local x = sx + 4
			for j, o in ipairs(SEGMENTS) do
				local w = largeursSeg[j]
				local actif = val == o[1]
				local s = survol("eff" .. j)
				if actif then
					Neuf("seg_rouge", x, cy + 54, w, 40)
				elseif s > 0.01 then
					Neuf("onglet", x, cy + 54, w, 40, 0.35 * s)
				end
				T(o[2], "gras", 14.5, x + w / 2, cy + 54, actif and BLANC or CRAIE, 1, actif and 255 or (A66 + (230 - A66) * s), 40)
				zone("eff" .. j, x, cy + 54, w, 40, poserEffets, o[1])
				x = x + w + 4
			end
		else
			local cv = cvBip()
			local on = cv == nil or cv:GetBool()

			M.bip = D.Vers(M.bip or (on and 1 or 0), on and 1 or 0, 22, dtImage)
			local ix = droite - 58
			Neuf("inter_gris", ix, cy + 56, 58, 34)
			if M.bip > 0.01 then Neuf("inter_rouge", ix, cy + 56, 58, 34, M.bip) end
			Img("bouton_blanc", ix + 4 + 24 * M.bip - 8, cy + 56 + 4 - 8, 26 + 16, 26 + 16)
			zone("bip", ix, cy + 56, 58, 34, basculerBip)
		end
	end

	local gy = 612
	Cap("Le métier en quatre gestes", 12, 28 + 28, gy + 24, CLAIR, 0.10)
	for i, texte in ipairs(GESTES) do
		local gx = 28 + 28 + (i - 1) * 288
		Neuf("num_rouge", gx, gy + 58, 30, 30)
		T(tostring(i), "titre", 15, gx + 15, gy + 58, CLAIR, 1, 255, 30)
		local tx = gx + 30 + 12
		local t2 = texte
		local decal = 0
		if string.sub(t2, 1, 3) == "[E]" then
			decal = touche("E", tx, gy + 58 + 5 - 1, 11, 22) + 4
			t2 = string.sub(t2, 5)
		end

		local l = couper(t2, "fort", 14.5, 226 - decal)
		local premiere = l[1] or ""
		T(premiere, "fort", 14.5, tx + decal, gy + 58 + 5, CRAIE, 0, A66, 20)
		if #l > 1 then
			for j, ligne in ipairs(couper(string.sub(t2, #premiere + 2), "fort", 14.5, 226)) do
				T(ligne, "fort", 14.5, tx, gy + 58 + 5 + j * 20, CRAIE, 0, A66, 20)
			end
		end
	end
end





local FONDS = {
	function() Neuf("verre", 28, 108, 452, 644) Neuf("verre", 500, 108, 712, 644) end,
	function() Neuf("verre", 28, 108, 740, 644) Neuf("verre", 788, 108, 424, 644) end,
	function()
		for i = 1, 3 do Neuf("verre", 28, 108 + (i - 1) * 168, LF - 56, 150) end
		Neuf("verre", 28, 612, LF - 56, 140)
	end,
}

local function carriere(maintenant, ouverture)
	local g, frac = heros(maintenant, ouverture)
	echelle(maintenant, ouverture, g, frac)
end



local flou = Material("pp/blurscreen")


local function flouJeu(w, h, t)
	surface.SetMaterial(flou)
	surface.SetDrawColor(255, 255, 255, 255 * t)
	for i = 1, 3 do
		flou:SetFloat("$blur", i * 2.2 * t)
		flou:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(0, 0, w, h)
	end
end

local function essai(fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok then ErrorNoHalt("[Kaven Pompiers] menu : " .. tostring(err) .. "\n") end
end

local function peindre(self, w, h)
	local maintenant = RealTime()
	dtImage = math.Clamp(maintenant - (M.derniere or maintenant), 0, 0.1)
	M.derniere = maintenant
	local k = math.min(w / 1920, h / 1080)

	local t, glisse
	if M.fermeture then
		local f = math.Clamp((maintenant - M.fermeture) / 0.2, 0, 1)
		if f >= 1 then M.Detruire() return end
		t = 1 - f * f
		glisse = 8 * f
	else
		t = D.Sortie((maintenant - M.t0) / 0.28)
		glisse = 14 * (1 - t)
	end
	local ouverture = maintenant - M.t0


	local Menus = KAVEN and KAVEN.Menus
	if Menus and Menus.Fond then Menus.Fond(w, h, t, flouJeu, M.Ouvert) else flouJeu(w, h, t) end
	D.k, D.Fondu = k, t
	surface.SetDrawColor(VOILE.r, VOILE.g, VOILE.b, 0.35 * 255 * t)
	surface.DrawRect(0, 0, w, h)
	D.Image("vignette", -w * 0.1, -h * 0.1, w * 1.2, h * 1.2, VOILE, 0.5)

	K = k
	X0 = math.floor((w - LF * k) / 2)
	Y0 = math.floor((h - HF * k) / 2 + glisse * k)
	nZones = 0
	Neuf("fen", 0, 0, LF, HF)

	local ft = math.Clamp((maintenant - (M.tOnglet or 0)) / 0.15, 0, 1)
	D.Fondu = t * ft
	essai(FONDS[M.onglet] or FONDS[1])

	D.Fondu = t
	D.Masque(ex(0), ey(0), px(LF), px(HF), px(28))
	Img("lumiere", -630, -364, 1260, 728, LUEUR_FEN, 0.24)
	Img("lumiere", LF - 490, HF - 350, 980, 700, LUEUR_FEN2, 0.08)
	D.FinMasque()
	essai(entete)
	D.Fondu = t * ft
	local y0 = Y0
	Y0 = Y0 + math.floor((1 - D.Sortie(ft)) * 6 * k)
	if M.onglet == 2 then
		essai(interventions)
	elseif M.onglet == 3 then
		essai(reglages, maintenant)
	else
		essai(carriere, maintenant, ouverture)
	end
	Y0 = y0
	D.Fondu = 1

	local mx, my = gui.MousePos()
	local z = sous(mx, my)
	local nouveau = z and z.id or nil
	if nouveau ~= survolId then
		survolId = nouveau
		if z and z.action and KvnPompiers.Son then KvnPompiers.Son("survol") end
	end
	self:SetCursor(z and z.action and "hand" or "arrow")
end

function M.Onglet(i)
	if M.onglet == i then return end
	M.onglet, M.tOnglet = i, RealTime()
	capture = false
	if KvnPompiers.Son then KvnPompiers.Son("clic") end
end

function M.Ouvert() return IsValid(M.panel) and not M.fermeture end

function M.Ouvrir(onglet)
	if IsValid(M.panel) then M.panel:Remove() end


	local Menus = KAVEN and KAVEN.Menus
	if Menus and isfunction(Menus.FermerAutres) then
		Menus.FermerAutres("pompiers")
		if isfunction(Menus.Enregistrer) then Menus.Enregistrer("pompiers", M.Ouvert, M.Fermer) end
	end

	for k in pairs(historiques) do historiques[k] = nil end
	M.onglet = onglet or M.onglet or 1
	M.t0, M.tOnglet, M.fermeture, M.derniere = RealTime(), 0, nil, nil
	capture = false
	survolId = nil
	local p = vgui.Create("EditablePanel")
	p:SetSize(ScrW(), ScrH())
	p:SetPos(0, 0)
	p:MakePopup()
	p:SetKeyboardInputEnabled(true)
	p.Paint = peindre
	p.OnMousePressed = function(self, code)

		if capture and code ~= MOUSE_LEFT then poserTouche(code) return end
		if code ~= MOUSE_LEFT then return end
		local z = sous(gui.MousePos())
		if z and z.action then z.action(z.arg) end
	end
	p.OnKeyCodePressed = function(self, code)
		if capture then
			if code == KEY_ESCAPE then capture = false return end
			poserTouche(code)
			return
		end
		local codeMenu = KvnPolice and KvnPolice.ToucheMenuCode and KvnPolice.ToucheMenuCode() or KEY_F2
		if code == KEY_ESCAPE or code == codeMenu then M.Fermer() end
	end
	M.panel = p
	if KvnPompiers.Son then KvnPompiers.Son("ouvrir") end

	KvnPompiers.Envoyer(KvnPompiers.OP.ETAT_DEMANDE, {})
end

function M.Fermer()
	if not IsValid(M.panel) or M.fermeture then return end
	M.fermeture = RealTime()
	capture = false
	M.panel:SetMouseInputEnabled(false)
	M.panel:SetKeyboardInputEnabled(false)
	if KvnPompiers.Son then KvnPompiers.Son("fermer") end
end

function M.Detruire()
	if IsValid(M.panel) then M.panel:Remove() end
	M.panel, M.fermeture = nil, nil
	D.Fondu, D.k = 1, math.min(ScrW() / 1920, ScrH() / 1080)
end

function KvnPompiers.MenuOuvert() return IsValid(M.panel) end


hook.Add("OnPauseMenuShow", "KvnPompiers_Menu", function()
	if M.Ouvert() then M.Fermer() return false end
end)


hook.Add("HUDShouldDraw", "KvnPompiers_Menu", function(nom)
	if nom == "KvnPolice" and IsValid(M.panel) then return false end
end)





hook.Add("PlayerBindPress", "KvnPompiers_Menu", function(ply, bind, presse)

	if not presse or not IsValid(ply) or not ply:Alive() or not KvnPompiers.EnService() then return end
	local estMenu
	if KvnPolice and KvnPolice.EstToucheMenu then
		estMenu = KvnPolice.EstToucheMenu(bind)
	else
		estMenu = isstring(bind) and string.find(string.lower(bind), "gm_showteam", 1, true) ~= nil
	end
	if not estMenu then return end
	if KvnPolice and KvnPolice.ToucheMenuPourPorte and KvnPolice.ToucheMenuPourPorte() then return end
	if M.Ouvert() then M.Fermer() else M.Ouvrir() end
	return true
end)


hook.Add("Think", "KvnPompiers_Menu", function()
	if M.panel and not M.fermeture then
		local p = LocalPlayer()
		if not KvnPompiers.EnService() or (IsValid(p) and not p:Alive()) then M.Fermer() end
	end
end)


local POLICES = { { "titre", 21 }, { "fort", 14 }, { "gras", 15.5 }, { "titre", 11.5 }, { "fort", 13 }, { "titre", 12 },
	{ "titre", 42 }, { "gras", 18 }, { "titre", 15 }, { "moyen", 13.5 }, { "titre", 26 }, { "gras", 13.5 },
	{ "moyen", 12 }, { "moyen", 13 }, { "gras", 17 }, { "fort", 12 }, { "fort", 12.5 }, { "gras", 20 },
	{ "gras", 12 }, { "titre", 18 }, { "gras", 19 }, { "moyen", 14 }, { "gras", 15 }, { "titre", 28 },
	{ "gras", 14.5 }, { "fort", 14.5 }, { "titre", 11 }, { "gras", 15.5 } }
hook.Add("KvnPompiers_Etat", "KvnPompiers_MenuPolices", function(t)



	if M.polices or not (istable(t) and t.service) then return end
	M.polices = true

	D.ChaufferImages()
	local i = 0
	timer.Create("KvnPompiers_Polices", 0.05, #POLICES, function()
		i = i + 1
		local p = POLICES[i]
		if p then D.Chauffer(D.Police(p[1], p[2])) end
	end)
end)

