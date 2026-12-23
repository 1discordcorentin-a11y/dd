-- oink.industries
-- lua source: addons/kvn_chasseur/lua/kvn_chasseur/cl_hud_moments.lua












if SERVER then return end

local K = KvnChasseur
local HC = K.Hud
local C = HC.C
local E = "\194\160"
local H

local STYLE = HC.Style
local MG_BAS = { 18, 4, 18, 34 }
local MG_PETIT = { 6, 4, 6, 8 }
local MG_INSIGNE = { 4, 4, 4, 4 }

local CRAIE = C.craie
local CRAIE80, CRAIE72, CRAIE66, CRAIE62 = Color(244, 247, 243, 204), Color(244, 247, 243, 184), Color(244, 247, 243, 168),
	Color(244, 247, 243, 158)
local SEPARATEUR = Color(7, 17, 27, 153)
local FOND_ASTUCE = Color(8, 22, 27, 214)
local ENCRE_TOUCHE = HC.Hex("0F2A33")



local function heure()
	if KAVEN and KAVEN.Temps and KAVEN.Temps.Lisible then
		local ok, s = pcall(KAVEN.Temps.Lisible, nil, "%H h %M")
		if ok and isstring(s) then return s end
	end
	return os.date("%H h %M")
end

local function primesReussies(n)
	n = math.floor(tonumber(n) or 0)
	return n .. (n > 1 and " primes réussies" or " prime réussie")
end



local TAU = math.pi * 2
local TAUX = 22050


local function echantillonCaisse(i)
	local s = i / TAUX
	local v = 0
	if s < 0.025 then v = v + ((math.sin(i * 12.9898) * 43758.5453) % 1 - 0.5) * (1 - s / 0.025) * 0.9 end
	local t = s - 0.05
	if t > 0 then
		local e = math.exp(-t / 0.24) * math.min(1, t / 0.004)
		v = v + e * (0.6 * math.sin(TAU * 2637 * t) + 0.35 * math.sin(TAU * 3951 * t) + 0.18 * math.sin(TAU * 5274 * t))
	end
	return v * 0.3
end

local caisseId
local function caisse()

	local U = KvnUrssaf and KvnUrssaf.Sons
	if U and isfunction(U.Jouer) and KvnUrssaf.SonsDonnees and KvnUrssaf.SonsDonnees.caisse then
		if pcall(U.Jouer, "caisse") then return end
	end
	if caisseId == nil then
		caisseId = false
		if sound and sound.Generate and pcall(sound.Generate, "kvn_chasseur_caisse", TAUX, 0.9, echantillonCaisse) then
			caisseId = "kvn_chasseur_caisse"
		end
	end
	surface.PlaySound(caisseId or "buttons/bell1.wav")
end

local function jouerSon(m)
	if m.type == "prime" then
		caisse()
	elseif H and isfunction(H.Son) then
		pcall(H.Son, m.type == "promotion" and "promotion" or "prise")
	end
end



local file = {}
local courant = nil
local version = 0

function HC.MomentsEnCours()
	return courant ~= nil or #file > 0
end


function HC.ViderMoments()
	for i = #file, 1, -1 do file[i] = nil end
	courant = nil
end

local function ajouter(m)
	version = version + 1
	m.version = version
	m.age = 0
	file[#file + 1] = m
	HC.MajCrochet()
end




local OBJETS = { { "r8", "R8", 34, 24 }, { "taser", "Taser", 30, 24 }, { "menottes", "Menottes", 32, 24 },
	{ "belier", "Bélier", 34, 22 }, { "kevlar", "Kevlar", 26, 26 } }
local OBJETS_W = 5 * 72 + 4 * 6


local FLECHE_TETE = { 16, 6.5, 22, 13.5, 10, 13.5 }
local FLECHE_CORPS = { 14.3, 12.5, 17.7, 12.5, 17.7, 21.5, 14.3, 21.5 }

local function dessinerGestes(ox, oy, u, g)
	local x = ox
	for _, a in ipairs(g.liste) do
		H.Boite(x, oy, a.w * u, 40 * u, 20 * u, FOND_ASTUCE)
		local wt = H.DessinerTouche(a.touche, x + 6 * u, oy + 6 * u, u)
		if a.fleche then
			H.PolyPlat(FLECHE_TETE, x + 6 * u, oy + 6 * u, u, u, ENCRE_TOUCHE)
			H.PolyPlat(FLECHE_CORPS, x + 6 * u, oy + 6 * u, u, u, ENCRE_TOUCHE)
		end
		H.Texte(a.texte, "fort", 15, x + (6 + wt + 9) * u, oy + H.LigneDeBase("fort", 15, 40) * u, CRAIE, 0, u)
		x = x + (a.w + 10) * u
	end
end

local function mesurerGestes()

	local f3 = isfunction(H.ToucheDe) and H.ToucheDe("gm_showteam", "F2") or "F2"
	local e = isfunction(H.ToucheDe) and H.ToucheDe("+use", "E") or "E"
	local g = { liste = {
		{ touche = "2", texte = "ton téléphone" .. E .. ": les primes" },
		{ touche = f3, texte = "ta carrière" },
		{ touche = e, texte = "sur un menotté" .. E .. ": l'escorter" },
	} }
	local total = 0
	for i, a in ipairs(g.liste) do
		a.w = 6 + H.LargeurTouche(a.touche) + 9 + H.Largeur(a.texte, "fort", 15) + 14
		total = total + a.w + (i > 1 and 10 or 0)
	end
	g.w = total
	return g
end

local function mesurerPrise(m)

	local w = 800
	local dispo = w - 6 - 46 - 72 - 40 - OBJETS_W

	local dispoNom = dispo + 16
	m.tailleNom, m.nomAffiche = 31, m.nom
	local trouve = false
	for taille = 31, 24, -1 do
		if H.Largeur(m.nom, "titre", taille) <= dispoNom then m.tailleNom, trouve = taille, true break end
	end
	if not trouve then

		local manque = H.Largeur(m.nom, "titre", 26) - dispoNom
		w = math.min(900, 800 + math.ceil(manque))
		dispo = dispo + (w - 800)
		m.tailleNom = 26
		m.nomAffiche = H.Tronquer(m.nom, "titre", 26, dispoNom + (w - 800))
	end
	m.ligneAffichee = H.Tronquer(m.ligne, "fort", 15, dispo)
	m.w, m.h = w, 150
	if m.premiere then m.gestes = mesurerGestes() end
end

local function dessinerPrise(ox, oy, u, m)
	H.FondCarte(ox, oy, m.w * u, 150 * u, u, STYLE)
	HC.Insigne(m.g, ox + 25 * u, oy + 39 * u, 72 * u, false, m.g == 8 and 5 * u or 0, 0.45)
	local x = ox + 117 * u
	local n14, n15 = H.Normale("titre", 14), H.Normale("fort", 15)
	local haut = (150 - (n14 + 4 + 34 + 4 + n15)) / 2
	H.TexteEspace("PRISE DE SERVICE", "titre", 14, x, oy + (haut + H.LigneDeBase("titre", 14)) * u, C.ambreClair, 0.06, u)
	H.Texte(m.nomAffiche, "titre", m.tailleNom, x, oy + (haut + n14 + 4 + H.LigneDeBase("titre", m.tailleNom, 34)) * u, CRAIE, 0, u)
	H.Texte(m.ligneAffichee, "fort", 15, x, oy + (haut + n14 + 4 + 34 + 4 + H.LigneDeBase("fort", 15)) * u, CRAIE66, 0, u)

	local bx = ox + (m.w - 3 - 24 - OBJETS_W) * u
	local by = oy + (150 - (44 + 6 + H.Normale("fort", 13))) / 2 * u
	for i, o in ipairs(OBJETS) do
		local x0 = bx + (i - 1) * 78 * u
		H.Boite(x0 + 8 * u, by, 56 * u, 44 * u, 12 * u, C.fondObjet)
		HC.Icone(o[1], x0 + (8 + (56 - o[3]) / 2) * u, by + (44 - o[4]) / 2 * u, o[3] * u, o[4] * u)
		H.Texte(i == 5 and m.kevlar or o[2], "fort", 13, x0 + 36 * u, by + (44 + 6 + H.LigneDeBase("fort", 13)) * u, CRAIE80, 1, u)
	end
end


function HC.MomentPrise(t)
	local g = HC.GradeDe(t)
	local p = LocalPlayer()
	local nom = (isstring(t.nom) and t.nom ~= "") and t.nom or (IsValid(p) and p:Nick() or "")
	local kevlar = math.floor(tonumber(K.Config and K.Config.Kevlar) or 100)
	ajouter({ type = "prise", duree = t.premiereFois == true and 6 or 4, y0 = 800, g = g, nom = nom,
		premiere = t.premiereFois == true, kevlar = "Kevlar " .. kevlar,
		ligne = HC.DefGrade(g).nom .. " · chasseur de primes · " .. heure(), mesurer = mesurerPrise, dessin = dessinerPrise })
end



local function mesurerPrime(m)
	local vivant = m.vivant
	m.w, m.h = 900, vivant and 150 or 130
	m.tailleMontant, m.lhMontant, m.hSep = vivant and 50 or 42, vivant and 54 or 46, vivant and 84 or 70
	m.lhNom = vivant and 30 or 28
	m.wMontant = H.Largeur(m.montant, "titre", m.tailleMontant)
	m.colX = 3 + 28 + m.wMontant + 26 + 3 + 26
	local dispo = 900 - 3 - 28 - m.colX
	m.tailleNom = vivant and 27 or 25
	while m.tailleNom > 20 and H.Largeur(m.titre, "titre", m.tailleNom) > dispo do m.tailleNom = m.tailleNom - 1 end
	m.titreAffiche = H.Tronquer(m.titre, "titre", m.tailleNom, dispo)
	m.ligneAffichee = H.Tronquer(m.ligne, "fort", 15.5, dispo)
end

local function dessinerPrime(ox, oy, u, m)
	H.FondCarte(ox, oy, 900 * u, m.h * u, u, STYLE)

	local x = ox + 31 * u
	local base = oy + ((m.h - m.lhMontant) / 2 + H.LigneDeBase("titre", m.tailleMontant, m.lhMontant)) * u
	H.Texte(m.montant, "titre", m.tailleMontant, x, base + 3 * u, C.contour, 0, u)
	H.Texte(m.montant, "titre", m.tailleMontant, x, base, m.vivant and C.ambre or C.ambreClair, 0, u)

	H.Boite(ox + (31 + m.wMontant + 26) * u, oy + (m.h - m.hSep) / 2 * u, 3 * u, m.hSep * u, 2 * u, SEPARATEUR)

	local cx = ox + m.colX * u
	local n14, n155 = H.Normale("titre", 14), H.Normale("fort", 15.5)
	local haut = (m.h - (n14 + 4 + m.lhNom + 4 + n155)) / 2
	H.TexteEspace(m.cap, "titre", 14, cx, oy + (haut + H.LigneDeBase("titre", 14)) * u, m.vivant and C.vert or C.ambreClair, 0.06, u)
	H.Texte(m.titreAffiche, "titre", m.tailleNom, cx, oy + (haut + n14 + 4 + H.LigneDeBase("titre", m.tailleNom, m.lhNom)) * u, CRAIE, 0, u)
	H.Texte(m.ligneAffichee, "fort", 15.5, cx, oy + (haut + n14 + 4 + m.lhNom + 4 + H.LigneDeBase("fort", 15.5)) * u, CRAIE72, 0, u)
end


function HC.MomentPrime(t)
	local vivant = t.vivant == true
	local nom = (isstring(t.nom) and t.nom ~= "") and t.nom or "Ta cible"
	local ligne
	if vivant then
		local morceaux = {}
		if tonumber(t.peine) and tonumber(t.peine) > 0 then morceaux[#morceaux + 1] = HC.Temps(t.peine) .. " de cellule" end
		if tonumber(t.primes) then
			morceaux[#morceaux + 1] = primesReussies(t.primes)
		elseif tonumber(t.total) then
			morceaux[#morceaux + 1] = HC.Argent(t.total) .. " de primes en tout"
		end
		ligne = table.concat(morceaux, " · ")
	else
		ligne = "Il t'a tiré dessus" .. E .. ": légitime défense."
	end
	ajouter({ type = "prime", vivant = vivant, duree = 4, y0 = vivant and 800 or 810,
		montant = "+" .. HC.Argent(math.max(0, tonumber(t.montant) or 0)),
		cap = vivant and "PRIME ENCAISSÉE" or "LA MOITIÉ DE LA PRIME",
		titre = nom .. (vivant and ", livré" or ", abattu"), ligne = ligne, mesurer = mesurerPrime, dessin = dessinerPrime })
end



local function mesurerPromotion(m)
	m.w, m.h = 900, 170
	local droite = 0
	if m.rang then droite = math.max(H.Largeur(m.rangTexte, "titre", 30), H.Largeur("chasseur de la ville", "fort", 14)) + 24 end
	local dispo = 900 - 3 - 26 - droite - 249
	m.tailleNom = 38
	while m.tailleNom > 28 and H.Largeur(m.nom, "titre", m.tailleNom) > dispo do m.tailleNom = m.tailleNom - 1 end
	m.nomAffiche = H.Tronquer(m.nom, "titre", m.tailleNom, dispo)
	m.phraseAffichee = H.Tronquer(m.phrase, "fort", 15.5, dispo)
end

local function dessinerPromotion(ox, oy, u, m)
	H.FondCarte(ox, oy, 900 * u, 170 * u, u, STYLE)

	local s = u * 22 / 24
	local fx, fy = ox + 89 * u, oy + 74 * u
	HC.Trait(fx, fy, s, 5, 12, 17, 12, 3, C.ambreClair, true)
	HC.Trait(fx, fy, s, 12, 6, 18, 12, 3, C.ambreClair, true)
	HC.Trait(fx, fy, s, 18, 12, 12, 18, 3, C.ambreClair, true)
	HC.Insigne(m.nouveau, ox + 121 * u, oy + 33 * u, 104 * u, true, 8 * u, m.nouveau == 8 and 0.45 or 0.35)
	local x = ox + 249 * u
	local n14, n155 = H.Normale("titre", 14), H.Normale("fort", 15.5)
	local haut = (170 - (n14 + 4 + 42 + 4 + n155)) / 2
	H.TexteEspace("PROMOTION", "titre", 14, x, oy + (haut + H.LigneDeBase("titre", 14)) * u, C.jaune, 0.06, u)
	H.Texte(m.nomAffiche, "titre", m.tailleNom, x, oy + (haut + n14 + 4 + H.LigneDeBase("titre", m.tailleNom, 42)) * u, CRAIE, 0, u)
	H.Texte(m.phraseAffichee, "fort", 15.5, x, oy + (haut + n14 + 4 + 42 + 4 + H.LigneDeBase("fort", 15.5)) * u, CRAIE72, 0, u)
	if m.rang then
		local rx = ox + (900 - 3 - 26) * u
		local yd = (170 - (32 + 4 + H.Normale("fort", 14))) / 2
		H.Texte(m.rangTexte, "titre", 30, rx, oy + (yd + H.LigneDeBase("titre", 30, 32)) * u, C.jaune, 2, u)
		H.Texte("chasseur de la ville", "fort", 14, rx, oy + (yd + 32 + 4 + H.LigneDeBase("fort", 14)) * u, CRAIE62, 2, u)
	end
end

local function dessinerAncien(ox, oy, u, m)
	HC.Insigne(m.ancien, ox, oy, 54 * u, false, 0)
end


function HC.MomentPromotion(t)
	local gr = HC.Grades()
	local nouveau = math.Clamp(math.floor(tonumber(t.nouveau) or 2), 1, #gr)
	local ancien = math.Clamp(math.floor(tonumber(t.ancien) or (nouveau - 1)), 1, #gr)
	local def = gr[nouveau]
	local phrase = primesReussies(tonumber(t.primes) or tonumber(def.seuil) or 0) .. "."
	local suivant = gr[nouveau + 1]
	if suivant then
		phrase = phrase .. " Prochain palier" .. E .. ": " .. suivant.nom .. ", à " .. (tonumber(suivant.seuil) or 0) .. "."
	else
		phrase = phrase .. " Tu es tout en haut."
	end
	local rang = tonumber(t.rang)
	if rang and rang < 1 then rang = nil end
	ajouter({ type = "promotion", duree = 5, y0 = 790, ancien = ancien, nouveau = nouveau, nom = def.nom, phrase = phrase,
		rang = rang, rangTexte = rang and HC.Rang(rang) or nil, mesurer = mesurerPromotion, dessin = dessinerPromotion })
end




function HC.DessinerMoments(outils, maintenant, dt)
	H = outils
	if not courant then
		courant = table.remove(file, 1)
		if not courant then return end
		courant.age = 0
		jouerSon(courant)
	end
	local m = courant
	m.age = m.age + dt
	if m.age > m.duree + 0.4 then
		courant = nil
		H.BasVisible = false
		return
	end
	if not m.mesure then
		m.mesurer(m)
		m.mesure = true
	end
	local entree = H.Sortie(m.age / 0.35)
	local alpha = math.min(math.Clamp(m.age / 0.25, 0, 1), math.Clamp((m.duree + 0.4 - m.age) / 0.4, 0, 1))
	local dy = (1 - entree) * 18
	local k = H.k
	local x0 = 960 - m.w / 2
	local sp = H.Sprite("chasseur_moment", m, 0, m.w, m.h, MG_BAS, m.dessin, m)
	H.Poser(sp, x0 * k, (m.y0 + dy) * k, alpha)
	if m.type == "promotion" then
		local spa = H.Sprite("chasseur_ancien", m, 0, 54, 54, MG_INSIGNE, dessinerAncien, m)
		H.Poser(spa, (x0 + 25) * k, (m.y0 + 58 + dy) * k, alpha * 0.45)
	elseif m.gestes then
		local g = m.gestes
		local spg = H.Sprite("chasseur_gestes", g, 0, g.w, 40, MG_PETIT, dessinerGestes, g)
		H.Poser(spg, (960 - g.w / 2) * k, (m.y0 + 168 + dy) * k, alpha)
	end

	H.BasVisible = true
	H.BasHaut = m.y0
end



local AMBRE = C.ambre

function HC.RepliMoments()
	while #file > 0 do
		local m = table.remove(file, 1)
		if m.type == "prime" then
			chat.AddText(AMBRE, "Chasseurs · ", CRAIE, (m.vivant and "Prime encaissée" or "La moitié de la prime") .. E .. ": "
				.. m.montant .. " (" .. m.titre .. ").")
		elseif m.type == "promotion" then
			chat.AddText(AMBRE, "Chasseurs · ", CRAIE, "Promotion" .. E .. ": " .. m.nom .. ".")
		end
	end
	courant = nil
end

